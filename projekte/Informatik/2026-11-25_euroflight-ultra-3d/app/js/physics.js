// EuroFlight Ultra 3D – 6-DoF-Flugphysik, Bodenmodell und Autopilot
import * as THREE from 'three';
import { DEG, RAD, KT, FT, G0, clamp, lerp, smoothstep, damp, wrapDeg, angDiffDeg, vecHeading } from './util.js';

// ------------------------------------------------------------------ Standardatmosphäre (ISA)
export function atmosphere(h) {
  h = Math.max(h, -500);
  let T, rho;
  if (h < 11000) {
    T = 288.15 - 0.0065 * h;
    rho = 1.225 * Math.pow(T / 288.15, 4.2559);
  } else {
    T = 216.65;
    rho = 0.36392 * Math.exp(-(h - 11000) / 6341.6);
  }
  const a = Math.sqrt(1.4 * 287.05 * T);
  return { T, rho, a };
}

const _v1 = new THREE.Vector3(), _v2 = new THREE.Vector3(), _v3 = new THREE.Vector3();
const _q1 = new THREE.Quaternion(), _qi = new THREE.Quaternion();
const _e = new THREE.Euler(0, 0, 0, 'YXZ');
const AX = new THREE.Vector3();

export class FlightModel {
  constructor(spec) {
    this.pos = new THREE.Vector3();
    this.vel = new THREE.Vector3();
    this.quat = new THREE.Quaternion();
    this.omega = new THREE.Vector3(); // Körperachsen: x = Nicken (Nase hoch +), y = Gieren (Nase links +), z = Rollen (links +)
    this.fwd = new THREE.Vector3(0, 0, -1);
    this.up = new THREE.Vector3(0, 1, 0);
    this.right = new THREE.Vector3(1, 0, 0);
    this.ctrl = { pitch: 0, roll: 0, yaw: 0, throttle: 0 };
    this.listeners = {};
    this.setSpec(spec);
    this.reset();
  }

  on(ev, fn) { (this.listeners[ev] ||= []).push(fn); }
  emit(ev, data) { (this.listeners[ev] || []).forEach(f => f(data)); }

  setSpec(spec) {
    this.spec = spec;
    this.mass = spec.mass;
    this.qRef = 0.5 * 1.225 * Math.pow(spec.vapp * KT, 2);
    this.rollK = 2 + spec.roll / 40;
    this.betaMax = (spec.cockpit === 'fighter' ? 12 : 8) * DEG;
    this.gearTime = spec.cockpit === 'fighter' ? 5 : 9;
  }

  reset() {
    this.vel.set(0, 0, 0);
    this.omega.set(0, 0, 0);
    this.engine = 0.05;           // Triebwerksleistung 0..1 (träge)
    this.abLevel = 0;             // Nachbrenner 0..1
    this.flaps = 0;               // Stufe 0,1,2
    this.flapPos = 0;             // 0..2 (animiert)
    this.gearDown = true;
    this.gearPos = 1;
    this.spoilers = false;
    this.spoilerPos = 0;
    this.brakes = false;
    this.onGround = false;
    this.crashed = false;
    this.crashReason = '';
    this.alphaTrim = 0;
    this.stallWarn = false;
    this.stalled = false;
    this.overspeed = false;
    this.tailStrike = false;
    this.time = 0;
    this.alpha = 0; this.beta = 0; this.q = 0; this.mach = 0; this.ias = 0; this.tas = 0;
    this.nz = 1; this.agl = 0; this.groundH = 0; this.surface = 'land';
    this.wingDrop = 0;
    this.lastTouchdown = null;
    this.gust = new THREE.Vector3();
    this.lift = 0; this.drag = 0; this.thrust = 0;
    this.updateAxes();
  }

  updateAxes() {
    this.fwd.set(0, 0, -1).applyQuaternion(this.quat);
    this.up.set(0, 1, 0).applyQuaternion(this.quat);
    this.right.set(1, 0, 0).applyQuaternion(this.quat);
  }

  /** Euler-Winkel (Grad): heading 0..360, pitch, bank (rechts positiv) */
  attitude() {
    _e.setFromQuaternion(this.quat, 'YXZ');
    return { heading: wrapDeg(-_e.y * RAD), pitch: _e.x * RAD, bank: -_e.z * RAD };
  }

  setAttitude(hdgDeg, pitchDeg = 0, bankDeg = 0) {
    _e.set(pitchDeg * DEG, -hdgDeg * DEG, -bankDeg * DEG, 'YXZ');
    this.quat.setFromEuler(_e);
    this.updateAxes();
  }

  get throttleMil() { return this.spec.Tab ? Math.min(this.ctrl.throttle / 0.85, 1) : this.ctrl.throttle; }
  get throttleAB() { return this.spec.Tab ? clamp((this.ctrl.throttle - 0.85) / 0.15, 0, 1) : 0; }
  get n1() { return 20 + 80 * Math.sqrt(clamp(this.engine, 0, 1)); }

  flapCL() { const t = this.flapPos, f = this.spec.flapCL; return t <= 1 ? lerp(f[0], f[1], t) : lerp(f[1], f[2], t - 1); }
  flapCD() { const t = this.flapPos, f = this.spec.flapCD; return t <= 1 ? lerp(f[0], f[1], t) : lerp(f[1], f[2], t - 1); }
  stallAlpha() { return (this.spec.aStall - this.flapPos * 0.8) * DEG; }

  liftCoef(a) {
    const s = this.spec;
    const c0 = s.cl0 + this.flapCL();
    const as = this.stallAlpha(), asn = -as * 0.75;
    if (a <= as && a >= asn) return c0 + s.cla * a;
    const flat = 1.15 * Math.sin(2 * a);
    if (a > as) {
      const peak = c0 + s.cla * as, x = a - as;
      const drop = peak * (1 - 0.42 * smoothstep(0, 5 * DEG, x));
      return lerp(drop, flat, smoothstep(8 * DEG, 30 * DEG, x));
    }
    const peakN = c0 + s.cla * asn, x = asn - a;
    const dropN = peakN * (1 - 0.42 * smoothstep(0, 5 * DEG, x));
    return lerp(dropN, flat, smoothstep(8 * DEG, 30 * DEG, x));
  }

  waveDrag(M) {
    const s = this.spec;
    if (s.sup) {
      if (M < s.mcrit) return 0;
      if (M < 1.08) return s.sup.peak * smoothstep(s.mcrit, 1.08, M);
      return s.sup.m2 + (s.sup.peak - s.sup.m2) * Math.exp(-(M - 1.08) * 1.6);
    }
    if (M < s.mcrit) return 0;
    const d = M - s.mcrit;
    return s.wave * d * d * d + (M > 1 ? (M - 1) * 0.1 : 0);
  }

  computeThrust(rho, V, M) {
    const s = this.spec;
    const sigma = rho / 1.225;
    if (s.engType === 'prop') {
      const p = this.engine;
      const Tst = s.Tstatic * p * Math.pow(sigma, s.sigExp);
      const Tp = 0.82 * s.power * p * Math.pow(sigma, s.sigExp) / Math.max(V, 1);
      return Math.min(Tst, Tp) * (M > 0.6 ? Math.max(0, 1 - (M - 0.6) * 4) : 1);
    }
    const dens = Math.pow(sigma, s.sigExp);
    const speedF = (1 - s.lapse * M) * (1 + s.ram * M * M);
    let T = s.T0 * this.engine * dens * speedF;
    if (s.Tab) T += (s.Tab - s.T0) * this.abLevel * dens * (1 + s.ram * M * M);
    return Math.max(T, 0);
  }

  /** Ein Physikschritt. env: { ground(x,z) → {h, water, nx,ny,nz}, wind:Vector3, turb:0..1 } */
  step(dt, env) {
    if (this.crashed) return;
    const s = this.spec;
    this.time += dt;
    const c = this.ctrl;

    // --- Systeme (Triebwerk, Klappen, Fahrwerk, Störklappen)
    const tgtEng = Math.max(0.05, this.throttleMil);
    this.engine = damp(this.engine, tgtEng, (tgtEng > this.engine ? 1.4 : 1.8) / s.spool, dt);
    this.abLevel = damp(this.abLevel, this.throttleAB, 4, dt);
    this.flapPos += clamp(this.flaps - this.flapPos, -dt / 6, dt / 6);
    if (!s.fixedGear) this.gearPos = clamp(this.gearPos + (this.gearDown ? 1 : -1) * dt / this.gearTime, 0, 1);
    else { this.gearPos = 1; this.gearDown = true; }
    this.spoilerPos = clamp(this.spoilerPos + (this.spoilers ? 1 : -1) * dt / 1.5, 0, 1);

    // --- Atmosphäre und Anströmung
    this.updateAxes();
    const atm = atmosphere(this.pos.y);
    const va = _v1.copy(this.vel).sub(env.wind || _v3.set(0, 0, 0));
    if (env.turb) {
      const t = this.time, k = env.turb;
      this.gust.set(Math.sin(t * 1.3) + Math.sin(t * 3.7 + 1) * 0.6, Math.sin(t * 2.1 + 2) + Math.sin(t * 5.3) * 0.5, Math.sin(t * 1.7 + 4) + Math.sin(t * 4.1 + 3) * 0.6).multiplyScalar(k * 3.5);
      va.sub(this.gust);
    }
    const V = va.length();
    _qi.copy(this.quat).invert();
    const vb = _v2.copy(va).applyQuaternion(_qi);
    const f = -vb.z, u = vb.y, sd = vb.x;
    const alpha = V > 2 ? Math.atan2(-u, Math.max(f, 0.1)) : 0;
    const beta = V > 2 ? Math.asin(clamp(sd / V, -1, 1)) : 0;
    const qbar = 0.5 * atm.rho * V * V;
    const M = V / atm.a;
    this.alpha = alpha; this.beta = beta; this.q = qbar; this.mach = M; this.tas = V;
    this.ias = Math.sqrt(atm.rho / 1.225) * V / KT;
    this.rho = atm.rho;

    // --- Boden
    const g = env.ground(this.pos.x, this.pos.z);
    this.groundH = g.h; this.surface = g.water ? 'water' : (g.runway ? 'runway' : 'land');
    const gearOk = this.gearPos > 0.95;
    const contactH = gearOk ? s.gearH : s.gearH * 0.45;
    this.agl = this.pos.y - contactH - g.h;

    // --- Aerodynamische Beiwerte
    const hb = Math.max(this.agl + contactH * 0.5, 0.1) / s.span;
    const ge = hb < 1 ? (Math.pow(16 * hb, 2) / (1 + Math.pow(16 * hb, 2))) : 1;
    let CL = this.liftCoef(alpha) * (1 + 0.1 * (1 - ge));
    CL *= (1 - 0.35 * this.spoilerPos * (this.onGround ? 1.5 : 1));
    const kEff = s.k * ge * (1 + Math.max(0, M - 1) * 0.6);
    const as = this.stallAlpha();
    const post = smoothstep(as, as + 12 * DEG, Math.abs(alpha));
    let CD = s.cd0 + this.flapCD() + s.gearCD * this.gearPos + s.spoilerCD * this.spoilerPos + kEff * CL * CL + this.waveDrag(M);
    CD += post * 1.1 * Math.pow(Math.sin(alpha), 2);
    const CY = -(s.cockpit === 'fighter' ? 0.7 : 0.9) * beta;

    // --- Kräfte (Welt)
    const F = new THREE.Vector3(0, -this.mass * G0, 0);
    let L = 0, D = 0;
    if (V > 0.5) {
      const vDir = _v3.copy(va).divideScalar(V);
      const liftDir = new THREE.Vector3().copy(this.up).addScaledVector(vDir, -this.up.dot(vDir));
      if (liftDir.lengthSq() > 1e-6) liftDir.normalize();
      const sideDir = new THREE.Vector3().copy(this.right).addScaledVector(vDir, -this.right.dot(vDir));
      if (sideDir.lengthSq() > 1e-6) sideDir.normalize();
      L = qbar * s.S * CL; D = qbar * s.S * CD;
      F.addScaledVector(liftDir, L);
      F.addScaledVector(vDir, -D);
      F.addScaledVector(sideDir, qbar * s.S * CY * 0.5);
    }
    const T = this.computeThrust(atm.rho, V, M);
    F.addScaledVector(this.fwd, T);
    this.lift = L; this.drag = D; this.thrust = T;
    // Lastvielfaches (Beschleunigungsmesser entlang Hochachse)
    const aero = new THREE.Vector3().copy(F).add(_v3.set(0, this.mass * G0, 0));
    this.nz = lerp(this.nz, aero.dot(this.up) / (this.mass * G0), 0.2);

    // --- Drehdynamik (Fly-by-Wire-ähnliche Regelung mit echter Aerodynamik)
    const eff = clamp(qbar / this.qRef, 0, 1);
    const effS = Math.sqrt(eff);
    const att = this.attitude();
    if (!this.onGround) {
      const bankC = Math.min(Math.abs(att.bank), 33) * DEG;
      const nReq = 1 / Math.cos(bankC);
      const clReq = nReq * this.mass * G0 / Math.max(qbar * s.S, 1);
      const aReq = (clReq - s.cl0 - this.flapCL()) / s.cla;
      this.alphaTrim = damp(this.alphaTrim, clamp(aReq, -6 * DEG, as - 1.5 * DEG), 1.2, dt);
    } else {
      this.alphaTrim = damp(this.alphaTrim, 0, 3, dt);
    }
    const aCmd = this.alphaTrim + c.pitch * s.aRange * DEG * (this.onGround ? 0.85 : 1);
    const wn = s.wn, zeta = 0.75;
    let qDot = wn * wn * eff * (aCmd - alpha) - 2 * zeta * wn * Math.max(effS, 0.15) * this.omega.x;
    this.stalled = alpha > as && !this.onGround;
    if (this.stalled) qDot -= (alpha - as) * 4 + 0.15; // Nase senkt sich beim Strömungsabriss
    // Gieren (Windfahnenstabilität + Seitenruder)
    const r = -this.omega.y;
    const betaCmd = -c.yaw * this.betaMax;
    const yw = s.yawWn;
    const rDot = yw * yw * Math.max(eff, 0.05) * (beta - betaCmd) * 1.0 - 2 * 0.8 * yw * Math.max(effS, 0.3) * r;
    // Rollen
    const p = -this.omega.z;
    if (this.stalled) this.wingDrop = damp(this.wingDrop, Math.sin(this.time * 0.7) * 0.6, 1, dt); else this.wingDrop = damp(this.wingDrop, 0, 2, dt);
    let pDot = this.rollK * ((c.roll * s.roll * DEG) * effS - p) + this.wingDrop * (this.stalled ? 1.2 : 0);
    if (s.cockpit === 'ga') pDot -= att.bank * DEG * 0.12; // V-Stellung (Kleinflugzeug)
    if (env.turb) pDot += Math.sin(this.time * 2.3) * env.turb * 0.25;

    this.omega.x += qDot * dt;
    this.omega.y += -rDot * dt;
    this.omega.z += -pDot * dt;

    // --- Translation integrieren
    const acc = F.divideScalar(this.mass);
    const prevVy = this.vel.y;
    this.vel.addScaledVector(acc, dt);

    // --- Bodenkontakt
    const wasOnGround = this.onGround;
    const groundY = g.h + contactH;
    if (this.pos.y + this.vel.y * dt <= groundY + 0.01) {
      // Aufprall/Aufsetzen auswerten
      if (!wasOnGround) {
        const nrm = _v3.set(g.nx ?? 0, g.ny ?? 1, g.nz ?? 0);
        const vn = this.vel.dot(nrm);
        this.touchdown(vn, att, g, gearOk);
        if (this.crashed) { this.pos.y = groundY; return; }
      }
      this.onGround = true;
    } else if (this.onGround && this.pos.y > groundY + 0.3) {
      this.onGround = false;
    }

    if (this.onGround) {
      if (this.vel.y < 0) this.vel.y = 0;
      // Abheben, wenn Auftrieb > Gewicht
      const liftUp = L * Math.max(this.up.y, 0);
      const nFrac = clamp(1 - liftUp / (this.mass * G0), 0, 1);
      if (nFrac <= 0.0 && this.vel.y >= 0) {
        this.vel.y = Math.max(this.vel.y, 0.05);
      }
      // Reibung: Längs (Roll/Bremse) und quer (Reifenhaftung)
      const fH = _v2.set(this.fwd.x, 0, this.fwd.z);
      if (fH.lengthSq() < 1e-6) fH.set(0, 0, -1);
      fH.normalize();
      const lat = _v3.set(-fH.z, 0, fH.x);
      let vf = this.vel.x * fH.x + this.vel.z * fH.z;
      let vl = this.vel.x * lat.x + this.vel.z * lat.z;
      const surfMu = g.runway ? 1 : 1.6;
      const gearMu = gearOk ? 1 : 12;
      let mu = (this.brakes ? 0.42 : 0.018 * surfMu) * gearMu;
      if (!gearOk) mu = 0.35;
      const decel = mu * G0 * Math.max(nFrac, 0.05) * dt;
      vf = Math.abs(vf) <= decel ? 0 : vf - Math.sign(vf) * decel;
      vl *= Math.exp(-(gearOk ? 7 : 2) * dt);
      this.vel.x = fH.x * vf + lat.x * vl;
      this.vel.z = fH.z * vf + lat.z * vl;
      // Bugradsteuerung
      const steerIn = clamp(c.yaw + c.roll * 0.7, -1, 1);
      const steerRate = gearOk ? lerp(0.45, 0.06, clamp(Math.abs(vf) / 70, 0, 1)) * clamp(Math.abs(vf) / 3, 0, 1) * Math.sign(vf || 1) : 0;
      _q1.setFromAxisAngle(AX.set(0, 1, 0), -steerIn * steerRate * dt);
      this.quat.premultiply(_q1);
      // Fluglage am Boden begrenzen
      _e.setFromQuaternion(this.quat, 'YXZ');
      let pitch = _e.x, roll = _e.z;
      roll = damp(roll, 0, 8, dt);
      const minPitch = gearOk ? -0.5 * DEG : -1 * DEG;
      const maxPitch = s.tailStrike * DEG;
      if (pitch < minPitch) { pitch = damp(pitch, minPitch, 10, dt); if (this.omega.x < 0) this.omega.x = 0; }
      this.tailStrike = pitch > maxPitch;
      if (pitch > maxPitch) { pitch = maxPitch; if (this.omega.x > 0) this.omega.x = 0; }
      _e.x = pitch; _e.z = roll;
      this.quat.setFromEuler(_e);
      this.omega.z = 0; this.omega.y *= Math.exp(-6 * dt);
      if (this.pos.y < groundY) this.pos.y = groundY;
    } else {
      this.tailStrike = false;
    }

    this.pos.addScaledVector(this.vel, dt);
    if (this.onGround && this.pos.y < groundY) this.pos.y = groundY;

    // --- Orientierung integrieren (Quaternion, kein Gimbal-Lock)
    const w = this.omega.length();
    if (w > 1e-9) {
      _q1.setFromAxisAngle(AX.copy(this.omega).divideScalar(w), w * dt);
      this.quat.multiply(_q1);
    }
    this.quat.normalize();
    this.updateAxes();

    // --- Warnungen
    this.stallWarn = !this.onGround && (alpha > as - 2.5 * DEG) && V > 5;
    this.overspeed = this.ias > s.vmo + 3 || M > s.mmo + 0.01;
    this.prevVy = prevVy;
  }

  touchdown(vn, att, g, gearOk) {
    const s = this.spec;
    const fpm = vn / FT * 60;
    const info = { fpm, speed: this.vel.length(), bank: att.bank, pitch: att.pitch, gear: gearOk, water: g.water };
    this.lastTouchdown = info;
    const big = s.span > 30;
    if (g.water) return this.crash('Notwasserung – das Flugzeug ist ins Wasser gestürzt.');
    if (vn < -12) return this.crash(`Aufschlag mit ${Math.round(-fpm)} ft/min – Absturz.`);
    if (!gearOk) {
      if (vn < -3 || this.vel.length() > 110) return this.crash('Bauchlandung bei zu hoher Geschwindigkeit – Totalschaden.');
      this.emit('message', 'Bauchlandung! Fahrwerk war eingefahren.');
    } else {
      if (vn < -6.5) return this.crash(`Harte Landung mit ${Math.round(-fpm)} ft/min – Fahrwerk gebrochen.`);
      if (Math.abs(att.bank) > (big ? 12 : 25)) return this.crash('Flügel hat den Boden berührt – Absturz.');
      if (att.pitch < -6 && vn < -2) return this.crash('Aufsetzen mit dem Bugrad zuerst – Fahrwerk gebrochen.');
    }
    if (g.ny !== undefined && g.ny < 0.94 && this.vel.length() > 30) return this.crash('Kollision mit dem Gelände.');
    this.emit('touchdown', info);
  }

  crash(reason) {
    this.crashed = true;
    this.crashReason = reason;
    this.vel.set(0, 0, 0);
    this.omega.set(0, 0, 0);
    this.emit('crash', reason);
  }

  get vsFpm() { return this.vel.y / FT * 60; }
  get altFt() { return this.pos.y / FT; }
  get gsKt() { return Math.hypot(this.vel.x, this.vel.z) / KT; }
  get track() { return vecHeading(this.vel.x, this.vel.z); }
}

// ------------------------------------------------------------------ Autopilot
export class Autopilot {
  constructor() {
    this.on = false;
    this.athr = true;
    this.lat = 'HDG'; this.vert = 'ALT';
    this.tgtHdg = 0; this.tgtAlt = 3000; this.tgtSpd = 250; this.tgtVs = 0;
    this.iVs = 0; this.iSpd = 0.5;
    this.status = '';
    this.autoConfig = true;
  }

  engage(fm, nav) {
    const att = fm.attitude();
    this.on = true;
    this.tgtHdg = Math.round(att.heading);
    this.tgtAlt = Math.max(Math.round(fm.pos.y / FT / 100) * 100 * FT, fm.groundH + 300);
    this.tgtSpd = Math.max(Math.round(fm.ias), fm.spec.vapp + 20);
    this.lat = nav && nav.active ? 'NAV' : 'HDG';
    this.vert = 'ALT';
    this.iVs = fm.ctrl.pitch * 0.5; this.iSpd = fm.ctrl.throttle;
  }

  engageApproach(fm) {
    this.on = true; this.lat = 'LOC'; this.vert = 'GS';
    this.tgtSpd = fm.spec.vapp; this.iVs = 0; this.iSpd = fm.ctrl.throttle;
  }

  disengage() { this.on = false; this.vert = 'ALT'; }

  /** nav: { active, thr:{x,z}, elev, hdg (Bahnkurs), dist (m bis Schwelle), xte (m, rechts +), gsDev (m, über Pfad +) } */
  update(dt, fm, nav, notify) {
    if (!this.on || fm.crashed) return;
    const s = fm.spec, c = fm.ctrl;
    const att = fm.attitude();
    const vs = fm.vel.y;
    let hdgCmd = this.tgtHdg;
    const agl = fm.agl;

    // ---- Lateral
    if (this.lat === 'NAV' && nav && nav.active) {
      // Direktflug zum Endanflugpunkt (FAF, 16 km vor der Schwelle), dann Landekurs
      const fafD = 16000;
      const fx = nav.thr.x - Math.sin(nav.hdg * DEG) * fafD, fz = nav.thr.z + Math.cos(nav.hdg * DEG) * fafD;
      const dx = fx - fm.pos.x, dz = fz - fm.pos.z;
      const dFaf = Math.hypot(dx, dz);
      hdgCmd = vecHeading(dx, dz);
      const hErr = Math.abs(angDiffDeg(att.heading, nav.hdg));
      if ((nav.dist < 26000 && Math.abs(nav.xte) < 2500 && hErr < 70 && nav.along > 0) || dFaf < 1500) {
        this.lat = 'LOC'; notify && notify('Autopilot: Landekurssender (LOC) erfasst');
        if (this.autoConfig && fm.flaps < 1) fm.flaps = 1;
      }
    }
    if (this.lat === 'LOC' && nav && nav.active) {
      const gsMs = Math.max(fm.gsKt * KT, 30);
      this.iXte = Math.abs(nav.xte) < 120 ? clamp((this.iXte || 0) + nav.xte * dt * 0.01, -40, 40) : (this.iXte || 0) * Math.exp(-dt * 0.5);
      const vlatDes = clamp(-(nav.xte + this.iXte * 0.3) / 22, -gsMs * 0.5, gsMs * 0.5);
      hdgCmd = wrapDeg(nav.hdg + Math.asin(clamp(vlatDes / gsMs, -0.5, 0.5)) * RAD);
      if (this.vert === 'ALT' && nav.gsDev < 5 && nav.dist < 30000) {
        this.vert = 'GS'; notify && notify('Autopilot: Gleitpfad (G/S) erfasst');
      }
      if (this.vert === 'ALT') this.tgtAlt = Math.min(this.tgtAlt, nav.elev + Math.max(nav.dist, 9000) * Math.tan(3 * DEG) + 20);
    }
    if (this.lat === 'NAV' && nav && nav.active && this.vert === 'ALT') {
      // Sinkflug rechtzeitig beginnen (Top of Descent)
      const appAlt = nav.elev + 16000 * Math.tan(3 * DEG) + 60;
      const need = (fm.pos.y - appAlt) / Math.tan(3.2 * DEG);
      if (nav.dist - 16000 < need && this.tgtAlt > appAlt) { this.tgtAlt = appAlt; notify && notify('Autopilot: Sinkflug eingeleitet'); }
    }

    const hdgErr = angDiffDeg(att.heading, hdgCmd);
    const maxBank = this.lat === 'LOC' ? 20 : 25;
    let tgtBank = clamp(hdgErr * (this.lat === 'LOC' ? 2.2 : 1.6), -maxBank, maxBank);
    if (fm.onGround) tgtBank = 0;
    const p = -fm.omega.z * RAD;
    c.roll = clamp((tgtBank - att.bank) * 0.045 - p * 0.03, -1, 1) * (s.roll > 100 ? 0.25 : 1);
    c.yaw = 0;

    // ---- Vertikal
    let vsT;
    if (this.vert === 'GS' && nav && nav.active) {
      const gsVs = -fm.gsKt * KT * Math.tan(3 * DEG);
      vsT = gsVs - clamp(nav.gsDev * 0.12, -6, 6);
      if (this.autoConfig) {
        if (fm.flaps < 2 && nav.dist < 14000) fm.flaps = 2;
        if (!fm.gearDown && nav.dist < 12000) { fm.gearDown = true; notify && notify('Autopilot: Fahrwerk ausgefahren'); }
      }
      this.tgtSpd = s.vapp;
      const flareH = clamp(s.gearH * 2.4, 8, 18);
      if (agl < flareH && agl > 0) { this.vert = 'FLARE'; notify && notify('Autopilot: Abfangen (FLARE)'); }
    } else if (this.vert === 'FLARE') {
      vsT = -0.6 - Math.max(agl, 0) * 0.12;
      this.tgtSpd = s.vapp - 10;
      if (agl < 6) c.throttle = Math.max(0, c.throttle - dt * 0.6);
    } else {
      const err = this.tgtAlt - fm.pos.y;
      const vsMax = (s.cockpit === 'fighter' ? 60 : 15);
      vsT = clamp(err * 0.08, -vsMax, vsMax);
      if (Math.abs(err) < 4) vsT = err * 0.15;
    }
    const vsErr = vsT - vs;
    this.iVs = clamp(this.iVs + vsErr * dt * 0.012, -0.5, 0.5);
    let pitchCmd = vsErr * 0.05 + this.iVs - fm.omega.x * 0.8;
    if (fm.alpha > fm.stallAlpha() - 3 * DEG) pitchCmd = Math.min(pitchCmd, -0.05);
    c.pitch = clamp(pitchCmd, -0.6, 0.6);

    // ---- Schub (Autothrottle, PI-Regler mit Beschleunigungsdämpfung)
    const iasRate = this.lastIas === undefined ? 0 : (fm.ias - this.lastIas) / Math.max(dt, 1e-4);
    this.lastIas = fm.ias;
    this.iasRate = damp(this.iasRate || 0, iasRate, 3, dt);
    if (this.athr && this.vert !== 'FLARE') {
      const spdErr = this.tgtSpd - fm.ias;
      const maxThr = s.Tab ? (this.tgtSpd > s.vmo * 0.95 ? 1 : 0.85) : 1;
      this.iSpd = clamp(this.iSpd + spdErr * dt * 0.006, 0, maxThr);
      c.throttle = clamp(this.iSpd + spdErr * 0.035 - this.iasRate * 0.35, 0, maxThr);
    }

    if (fm.onGround && this.vert === 'FLARE') {
      this.on = false; c.throttle = 0; fm.spoilers = true; fm.brakes = true; c.pitch = 0; c.roll = 0;
      notify && notify('Aufgesetzt – Autopilot aus, Störklappen und Autobremse aktiv');
    }
    this.status = `${this.athr ? 'SPD ' + Math.round(this.tgtSpd) : 'MAN THR'} | ${this.lat === 'HDG' ? 'HDG ' + String(Math.round(this.tgtHdg)).padStart(3, '0') : this.lat} | ${this.vert === 'ALT' ? 'ALT ' + Math.round(this.tgtAlt / FT) : this.vert === 'GS' ? 'G/S' : 'FLARE'}`;
  }
}

// ------------------------------------------------------------------ ILS-/Navigationsdaten
/** dest: { thr:{x,z}, hdg, elev, len } → Abweichungen für Instrumente und Autopilot */
export function computeNav(fm, dest, prev, dt) {
  if (!dest) return { active: false };
  const h = dest.hdg * DEG;
  const dx = fm.pos.x - dest.thr.x, dz = fm.pos.z - dest.thr.z;
  const along = -(dx * Math.sin(h) - dz * Math.cos(h));     // Distanz vor der Schwelle (+ = im Anflug)
  const xte = dx * Math.cos(h) + dz * Math.sin(h);           // rechts der Anfluggrundlinie +
  const dist = Math.hypot(dx, dz);
  const pathH = dest.elev + Math.max(along + 300, 0) * Math.tan(3 * DEG);
  const ant = fm.pos.y - fm.spec.gearH * 0.6;
  const gsDev = ant - pathH;
  const xteRate = prev && prev.active && dt > 0 ? (xte - prev.xte) / dt : 0;
  const gsAngle = Math.atan2(ant - dest.elev, Math.max(along + 300, 1)) / DEG;
  const locDev = Math.atan2(xte, Math.max(along + dest.len, 100)) / DEG;   // Grad, rechts +
  const inCone = along > -dest.len && along < 46000 && Math.abs(locDev) < 10;
  return { active: true, along, xte, dist, gsDev, xteRate: prev && prev.xteRate !== undefined ? prev.xteRate * 0.9 + xteRate * 0.1 : xteRate,
    gsAngle, locDev, inCone, hdg: dest.hdg, elev: dest.elev, thr: dest.thr, len: dest.len, name: dest.name };
}
