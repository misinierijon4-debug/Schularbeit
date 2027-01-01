// EuroFlight Ultra 3D – 3D-Cockpits und Live-Instrumente (PFD, ND/MFD, EICAS, HUD)
import * as THREE from 'three';
import { DEG, RAD, clamp, makeCanvas, wrapDeg, angDiffDeg, pad } from './util.js';

const C = {
  sky: '#2a6fd8', ground: '#7c4a1e', white: '#f2f2f2', yellow: '#ffd21f', green: '#29e35a', cyan: '#34d5ff',
  magenta: '#ff4fe1', amber: '#ffab1a', red: '#ff3030', grey: '#3a3f46', dark: '#0a0c10'
};

function displayTexture(size) {
  const cv = makeCanvas(size, size);
  const tex = new THREE.CanvasTexture(cv);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.anisotropy = 4;
  tex.generateMipmaps = false;
  tex.minFilter = THREE.LinearFilter;
  return { cv, ctx: cv.getContext('2d'), tex };
}

function panelTexture(w, h, kind) {
  const cv = makeCanvas(w, h), ctx = cv.getContext('2d');
  const base = kind === 'fighter' ? '#26292d' : '#3a4048';
  ctx.fillStyle = base; ctx.fillRect(0, 0, w, h);
  // Panel-Felder mit Knöpfen in geordneten Reihen
  let seed = 7;
  const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
  for (let px = 8; px < w - 40; px += 120 + Math.floor(rnd() * 60)) {
    const pw = 90 + Math.floor(rnd() * 50);
    ctx.fillStyle = 'rgba(0,0,0,0.18)'; ctx.fillRect(px, 10, pw, h - 20);
    ctx.strokeStyle = 'rgba(255,255,255,0.07)'; ctx.strokeRect(px + 0.5, 10.5, pw, h - 20);
    for (let y = 26; y < h - 26; y += 34) {
      for (let x = px + 14; x < px + pw - 10; x += 26) {
        const t = rnd();
        if (t < 0.45) { ctx.fillStyle = '#17191c'; ctx.beginPath(); ctx.arc(x, y, 6, 0, 6.3); ctx.fill(); ctx.fillStyle = '#8d939b'; ctx.fillRect(x - 1, y - 6, 2, 5); }
        else if (t < 0.75) { ctx.fillStyle = '#141619'; ctx.fillRect(x - 9, y - 6, 18, 12); ctx.fillStyle = rnd() < 0.1 ? '#3be36a' : rnd() < 0.08 ? '#ffb020' : '#d8dadc'; ctx.fillRect(x - 6, y - 1, 12, 2); }
      }
    }
  }
  const t = new THREE.CanvasTexture(cv);
  t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  return t;
}

export class Cockpit {
  constructor(spec, model) {
    this.spec = spec;
    this.model = model;
    this.type = spec.cockpit;
    this.group = new THREE.Group();
    this.group.position.copy(model.eye);
    this.group.visible = false;
    model.root.add(this.group);
    this.pfd = displayTexture(512);
    this.nd = displayTexture(512);
    this.eicas = displayTexture(512);
    this.hud = spec.hud ? displayTexture(512) : null;
    this.frame = 0;
    this.levers = [];
    this.build();
  }

  screen(tex, w, h, x, y, z, tilt = 0.18) {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: tex, toneMapped: false }));
    m.position.set(x, y, z); m.rotation.x = -tilt;
    this.group.add(m);
    const bezel = new THREE.Mesh(new THREE.BoxGeometry(w + 0.025, h + 0.025, 0.02), this.bezelMat);
    bezel.position.set(x, y, z - 0.012); bezel.rotation.x = -tilt;
    this.group.add(bezel);
    return m;
  }

  box(w, h, d, mat, x, y, z, rx = 0, ry = 0, rz = 0) {
    const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat);
    m.position.set(x, y, z); m.rotation.set(rx, ry, rz);
    this.group.add(m);
    return m;
  }

  /** Strebe zwischen zwei Punkten */
  strut(a, b, r, mat) {
    const va = new THREE.Vector3(...a), vb = new THREE.Vector3(...b);
    const len = va.distanceTo(vb);
    const m = new THREE.Mesh(new THREE.BoxGeometry(r, len, r * 1.2), mat);
    m.position.copy(va).add(vb).multiplyScalar(0.5);
    m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), vb.clone().sub(va).normalize());
    this.group.add(m);
    return m;
  }

  build() {
    const t = this.type;
    this.bezelMat = new THREE.MeshStandardMaterial({ color: 0x15171a, roughness: 0.6, metalness: 0.3 });
    const frameMat = new THREE.MeshStandardMaterial({ color: t === 'fighter' ? 0x2b2e33 : 0x5c636c, roughness: 0.7, metalness: 0.2 });
    const panelMat = new THREE.MeshStandardMaterial({ map: panelTexture(1024, 256, t), roughness: 0.75, metalness: 0.1 });
    const darkMat = new THREE.MeshStandardMaterial({ color: 0x22262b, roughness: 0.8, metalness: 0.1 });
    const leverMat = new THREE.MeshStandardMaterial({ color: 0x9aa0a8, roughness: 0.35, metalness: 0.7 });
    const knobMat = new THREE.MeshStandardMaterial({ color: 0x1a1a1a, roughness: 0.5 });
    this.frameMat = frameMat;

    if (t === 'airbus' || t === 'boeing') {
      const cx = -this.model.eye.x;   // Cockpit-Mitte relativ zum Kapitänsauge
      // Instrumentenbrett und Blendschutz
      this.box(2.1, 0.42, 0.06, panelMat, cx, -0.47, -0.9, -0.18);
      this.box(2.15, 0.05, 0.3, darkMat, cx, -0.2, -1.0);
      // Displays: Kapitän PFD + ND, Mitte EICAS, Kopilot ND + PFD
      const sy = -0.37, sz = -0.86, ss = 0.22;
      this.screen(this.pfd.tex, ss, ss, -0.14, sy, sz);
      this.screen(this.nd.tex, ss, ss, 0.12, sy, sz);
      this.screen(this.eicas.tex, ss, ss, cx, sy, sz);
      this.screen(this.nd.tex, ss, ss, 2 * cx - 0.12, sy, sz);
      this.screen(this.pfd.tex, ss, ss, 2 * cx + 0.14, sy, sz);
      this.screen(this.eicas.tex, 0.17, 0.17, cx, -0.58, -0.66, 0.9);
      // Fensterrahmen / Streben
      const top = 0.42;
      this.strut([cx, -0.18, -1.12], [cx, top, -0.62], 0.05, frameMat);
      for (const s of [-1, 1]) {
        this.strut([cx + s * 0.62, -0.18, -1.06], [cx + s * 0.55, top, -0.58], 0.06, frameMat);
        this.strut([cx + s * 1.08, -0.15, -0.6], [cx + s * 0.95, top, -0.3], 0.08, frameMat);
        this.strut([cx + s * 1.18, -0.12, 0.1], [cx + s * 1.0, top, 0.15], 0.08, frameMat);
        // Seitenwand unterhalb der Fenster
        this.box(0.05, 0.6, 1.6, darkMat, cx + s * 1.2, -0.45, -0.1);
        // Fensterbank
        this.box(0.25, 0.04, 1.6, darkMat, cx + s * 1.1, -0.16, -0.15);
      }
      // oberer Fensterrahmen
      this.strut([cx - 0.62, top, -0.55], [cx + 0.62, top, -0.55], 0.06, frameMat);
      this.strut([cx - 1.0, -0.17, -1.12], [cx + 1.0, -0.17, -1.12], 0.04, frameMat);
      // Overhead-Panel
      const oh = this.box(1.3, 0.04, 1.3, panelMat, cx, top + 0.03, 0.1, 0.08);
      void oh;
      this.box(2.3, 0.04, 1.6, darkMat, cx, top + 0.06, 0.2);
      // Boden
      this.box(2.4, 0.04, 2.2, darkMat, cx, -0.85, -0.2);
      this.box(2.2, 0.5, 0.05, darkMat, cx, -0.7, -1.0);
      // Mittelkonsole (Pedestal) mit Schubhebeln
      this.box(0.42, 0.28, 0.9, panelMat, cx, -0.66, -0.3);
      const n = Math.min(this.spec.engines, 4);
      for (let i = 0; i < n; i++) {
        const piv = new THREE.Group();
        piv.position.set(cx + (i - (n - 1) / 2) * 0.07, -0.52, -0.35);
        const arm = new THREE.Mesh(new THREE.BoxGeometry(0.025, 0.16, 0.025), leverMat); arm.position.y = 0.08; piv.add(arm);
        const grip = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.035, 0.045), knobMat); grip.position.y = 0.17; piv.add(grip);
        this.group.add(piv); this.levers.push(piv);
      }
      // Klappenhebel
      this.flapLever = new THREE.Group(); this.flapLever.position.set(cx + 0.14, -0.52, -0.15);
      const fl = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.1, 0.02), leverMat); fl.position.y = 0.05; this.flapLever.add(fl);
      const fk = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.02, 0.03), new THREE.MeshStandardMaterial({ color: 0xdddddd })); fk.position.y = 0.1; this.flapLever.add(fk);
      this.group.add(this.flapLever);
      // Fahrwerkshebel
      this.gearLever = new THREE.Group(); this.gearLever.position.set(cx + 0.33, -0.45, -0.78);
      const gl = new THREE.Mesh(new THREE.BoxGeometry(0.015, 0.08, 0.015), leverMat); gl.position.y = 0.04; this.gearLever.add(gl);
      const gk = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.02, 0.03, 12), new THREE.MeshStandardMaterial({ color: 0xffffff })); gk.rotation.z = Math.PI / 2; gk.position.y = 0.085; this.gearLever.add(gk);
      this.group.add(this.gearLever);
      if (t === 'airbus') {
        // Sidestick links
        this.stick = new THREE.Group(); this.stick.position.set(-0.48, -0.5, -0.2);
        const base = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.06, 0.03, 16), knobMat); this.stick.add(base);
        const grip = new THREE.Mesh(new THREE.CapsuleGeometry(0.022, 0.1, 4, 10), knobMat); grip.position.y = 0.07; grip.rotation.x = -0.25; this.stick.add(grip);
        this.group.add(this.stick);
        this.box(0.3, 0.12, 0.6, panelMat, -0.5, -0.6, -0.2);
      } else {
        // Steuerhorn (Yoke)
        this.stick = new THREE.Group(); this.stick.position.set(0, -0.82, -0.5);
        const col = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.3, 0.05), darkMat); col.position.y = 0.15; this.stick.add(col);
        this.yoke = new THREE.Group(); this.yoke.position.y = 0.32;
        const hub = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.05, 0.04), knobMat); this.yoke.add(hub);
        for (const s of [-1, 1]) {
          const h = new THREE.Mesh(new THREE.BoxGeometry(0.035, 0.11, 0.035), knobMat); h.position.set(s * 0.12, 0.03, 0); h.rotation.z = s * 0.2; this.yoke.add(h);
          const a = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.03, 0.03), knobMat); a.position.set(s * 0.07, -0.01, 0); this.yoke.add(a);
        }
        this.stick.add(this.yoke);
        this.group.add(this.stick);
        if (cx > 0.2) { const s2 = this.stick.clone(); s2.position.x = 2 * cx; this.group.add(s2); this.stick2 = s2; }
      }
      if (this.hud) this.addHud(0, -0.02, -0.62, 0.3);
    } else if (t === 'ga') {
      const cx = -this.model.eye.x;
      this.box(1.15, 0.36, 0.05, panelMat, cx, -0.32, -0.68, -0.12);
      this.box(1.2, 0.08, 0.3, darkMat, cx, -0.12, -0.72);
      this.screen(this.pfd.tex, 0.24, 0.24, 0.0, -0.3, -0.64, 0.12);
      this.screen(this.nd.tex, 0.24, 0.24, cx + 0.2, -0.3, -0.64, 0.12);
      this.screen(this.eicas.tex, 0.12, 0.12, cx - 0.02, -0.38, -0.63, 0.12);
      for (const s of [-1, 1]) {
        this.strut([cx + s * 0.52, -0.1, -0.78], [cx + s * 0.5, 0.42, -0.3], 0.05, frameMat);
        this.strut([cx + s * 0.6, -0.1, 0.25], [cx + s * 0.55, 0.42, 0.25], 0.06, frameMat);
        this.box(0.04, 0.5, 1.2, darkMat, cx + s * 0.6, -0.38, -0.15);
      }
      this.box(1.2, 0.04, 1.1, darkMat, cx, 0.46, 0.15);
      this.strut([cx - 0.5, 0.42, -0.3], [cx + 0.5, 0.42, -0.3], 0.07, frameMat);
      this.box(1.2, 0.04, 1.4, darkMat, cx, -0.62, -0.2);
      this.stick = new THREE.Group(); this.stick.position.set(0, -0.4, -0.62);
      const col = new THREE.Mesh(new THREE.CylinderGeometry(0.015, 0.015, 0.2, 8), leverMat); col.rotation.x = Math.PI / 2; col.position.z = 0.1; this.stick.add(col);
      this.yoke = new THREE.Group(); this.yoke.position.z = 0.2;
      for (const s of [-1, 1]) { const h = new THREE.Mesh(new THREE.BoxGeometry(0.03, 0.09, 0.03), knobMat); h.position.set(s * 0.1, 0.02, 0); this.yoke.add(h); }
      const bar = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.03, 0.03), knobMat); this.yoke.add(bar);
      this.stick.add(this.yoke); this.group.add(this.stick);
      const piv = new THREE.Group(); piv.position.set(cx, -0.42, -0.6);
      const knob = new THREE.Mesh(new THREE.CylinderGeometry(0.018, 0.018, 0.03, 12), knobMat); knob.rotation.x = Math.PI / 2; knob.position.z = 0.05; piv.add(knob);
      this.group.add(piv); this.levers.push(piv); this.gaThrottle = true;
    } else {
      // Kampfjet: Glaskanzel-Rahmen, MFDs, Steuerknüppel, HUD
      this.box(0.75, 0.28, 0.05, panelMat, 0, -0.38, -0.66, -0.25);
      this.box(0.3, 0.05, 0.2, darkMat, 0, -0.2, -0.68);
      this.screen(this.nd.tex, 0.19, 0.19, -0.2, -0.38, -0.62, 0.25);
      this.screen(this.eicas.tex, 0.19, 0.19, 0.2, -0.38, -0.62, 0.25);
      this.screen(this.pfd.tex, 0.12, 0.12, 0, -0.33, -0.6, 0.25);
      for (const s of [-1, 1]) this.box(0.22, 0.12, 0.8, panelMat, s * 0.36, -0.5, 0.0);
      // Kanzelbogen und Rahmen
      const arc = new THREE.Mesh(new THREE.TorusGeometry(0.48, 0.025, 8, 32, Math.PI), frameMat);
      arc.position.set(0, -0.14, -0.72); arc.scale.set(1, 0.85, 1);
      this.group.add(arc);
      const arc2 = arc.clone(); arc2.position.z = 0.35; arc2.scale.set(1.05, 0.95, 1); this.group.add(arc2);
      for (const s of [-1, 1]) this.strut([s * 0.47, -0.15, -0.72], [s * 0.5, -0.15, 0.4], 0.035, frameMat);
      this.stick = new THREE.Group();
      const side = (this.spec.id === 'f22' || this.spec.id === 'f35');
      this.stick.position.set(side ? 0.36 : 0, side ? -0.42 : -0.62, side ? -0.2 : -0.38);
      const sg = new THREE.Mesh(new THREE.CapsuleGeometry(0.02, side ? 0.08 : 0.24, 4, 10), knobMat); sg.position.y = side ? 0.05 : 0.14; this.stick.add(sg);
      this.group.add(this.stick);
      const piv = new THREE.Group(); piv.position.set(-0.36, -0.44, -0.15);
      const arm = new THREE.Mesh(new THREE.BoxGeometry(0.03, 0.1, 0.03), leverMat); arm.position.y = 0.05; piv.add(arm);
      const grip = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.05, 0.07), knobMat); grip.position.y = 0.1; piv.add(grip);
      this.group.add(piv); this.levers.push(piv);
      if (this.hud) this.addHud(0, -0.02, -0.62, 0.3);
      // HUD-Glasscheibe (Combiner)
      const comb = new THREE.Mesh(new THREE.PlaneGeometry(0.2, 0.16), new THREE.MeshBasicMaterial({ color: 0x9fd8ff, transparent: true, opacity: 0.07, depthWrite: false }));
      comb.position.set(0, -0.06, -0.58); comb.rotation.x = 0.25; this.group.add(comb);
    }
    // Innenbeleuchtung (wirkt auf Cockpitflächen)
    this.light = new THREE.PointLight(0xffe2c0, 0.6, 3.5, 2);
    this.light.position.set(-this.model.eye.x * (t === 'fighter' ? 0 : 1), 0.3, -0.3);
    this.group.add(this.light);
  }

  addHud(x, y, z, width) {
    this.hudDist = -z; this.hudHalf = width / 2;
    const m = new THREE.Mesh(new THREE.PlaneGeometry(width, width), new THREE.MeshBasicMaterial({ map: this.hud.tex, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, depthTest: false, toneMapped: false }));
    m.position.set(x, y, z);
    m.renderOrder = 20;
    this.group.add(m);
    this.hudMesh = m;
    this.hudY = y;
  }

  setVisible(v) { this.group.visible = v; }

  /** s: Zustandsobjekt aus main.js */
  update(dt, s, drawAll) {
    this.frame++;
    const fm = s.fm;
    // Bewegliche Teile
    if (this.stick) {
      if (this.yoke) { this.yoke.rotation.z = -fm.ctrl.roll * 0.6; this.stick.position.z = (this.type === 'ga' ? -0.62 : -0.5) + fm.ctrl.pitch * 0.06; if (this.stick2) { this.stick2.children[1].rotation.z = -fm.ctrl.roll * 0.6; this.stick2.position.z = this.stick.position.z; } }
      else { this.stick.rotation.x = -fm.ctrl.pitch * 0.3; this.stick.rotation.z = -fm.ctrl.roll * 0.3; }
    }
    for (const l of this.levers) {
      if (this.gaThrottle) l.position.z = -0.6 + fm.ctrl.throttle * 0.06 - 0.03;
      else l.rotation.x = -0.5 + fm.ctrl.throttle * 1.0;
    }
    if (this.flapLever) this.flapLever.rotation.x = -fm.flaps * 0.35;
    if (this.gearLever) this.gearLever.rotation.x = fm.gearDown ? 0.5 : -0.5;
    this.light.intensity = s.night ? 0.9 : 0.25;

    drawPFD(this.pfd.ctx, s); this.pfd.tex.needsUpdate = true;
    if (drawAll && this.frame % 3 === 0) {
      drawND(this.nd.ctx, s); this.nd.tex.needsUpdate = true;
      drawEICAS(this.eicas.ctx, s); this.eicas.tex.needsUpdate = true;
    }
    if (drawAll && this.hud) { drawHUD(this.hud.ctx, s, this.hudDist, this.hudHalf, this.hudY); this.hud.tex.needsUpdate = true; }
  }
}

// ------------------------------------------------------------------ Zeichenhilfen
function txt(ctx, s, x, y, col, size = 18, align = 'center', font = 'Arial') {
  ctx.fillStyle = col; ctx.font = `bold ${size}px ${font}, sans-serif`; ctx.textAlign = align; ctx.textBaseline = 'middle'; ctx.fillText(s, x, y);
}
function line(ctx, x1, y1, x2, y2, col, w = 2) { ctx.strokeStyle = col; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke(); }

// ------------------------------------------------------------------ PFD
export function drawPFD(ctx, s) {
  const W = 512;
  const fm = s.fm, att = s.att;
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, W);
  const cx = 236, cy = 236, k = 6.2;
  // Künstlicher Horizont
  ctx.save();
  ctx.beginPath(); ctx.roundRect ? ctx.roundRect(cx - 125, cy - 125, 250, 250, 18) : ctx.rect(cx - 125, cy - 125, 250, 250); ctx.clip();
  ctx.translate(cx, cy); ctx.rotate(-att.bank * DEG); ctx.translate(0, att.pitch * k);
  ctx.fillStyle = C.sky; ctx.fillRect(-400, -1200, 800, 1200);
  ctx.fillStyle = C.ground; ctx.fillRect(-400, 0, 800, 1200);
  line(ctx, -400, 0, 400, 0, C.white, 2);
  ctx.lineWidth = 2; ctx.strokeStyle = C.white;
  for (let p = -90; p <= 90; p += 2.5) {
    if (p === 0) continue;
    const y = -p * k;
    if (Math.abs(p - att.pitch) > 22) continue;
    const major = p % 10 === 0, mid = p % 5 === 0;
    const w = major ? 46 : mid ? 26 : 12;
    line(ctx, -w, y, w, y, C.white, 2);
    if (major) { txt(ctx, String(Math.abs(p)), -w - 16, y, C.white, 14); txt(ctx, String(Math.abs(p)), w + 16, y, C.white, 14); }
  }
  ctx.restore();
  // Rollskala
  ctx.save(); ctx.translate(cx, cy);
  ctx.strokeStyle = C.white; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.arc(0, 0, 112, -Math.PI / 2 - 60 * DEG, -Math.PI / 2 + 60 * DEG); ctx.stroke();
  for (const a of [-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60]) {
    const r1 = 112, r2 = Math.abs(a) % 30 === 0 ? 126 : 120;
    const an = -Math.PI / 2 + a * DEG;
    line(ctx, Math.cos(an) * r1, Math.sin(an) * r1, Math.cos(an) * r2, Math.sin(an) * r2, C.white, 2);
  }
  ctx.rotate(-att.bank * DEG);
  ctx.fillStyle = Math.abs(att.bank) > 35 ? C.amber : C.yellow;
  ctx.beginPath(); ctx.moveTo(0, -110); ctx.lineTo(-9, -96); ctx.lineTo(9, -96); ctx.closePath(); ctx.fill();
  ctx.restore();
  // Flugzeugsymbol
  ctx.fillStyle = '#000'; ctx.strokeStyle = C.yellow; ctx.lineWidth = 3;
  for (const sx of [-1, 1]) { ctx.fillRect(cx + sx * 40 - (sx > 0 ? 0 : 40), cy - 4, 40, 8); ctx.strokeRect(cx + sx * 40 - (sx > 0 ? 0 : 40), cy - 4, 40, 8); }
  ctx.fillRect(cx - 5, cy - 5, 10, 10); ctx.strokeRect(cx - 5, cy - 5, 10, 10);
  // Flugbahnvektor
  if (fm.tas > 20) {
    const fpvY = cy + (att.pitch - fm.vel.y / fm.tas * RAD) * k * 0.0 + (fm.alpha * RAD) * k;
    const trackOff = angDiffDeg(att.heading, fm.track) * k;
    const x = cx + clamp(trackOff, -100, 100), y = clamp(fpvY, cy - 100, cy + 100);
    ctx.strokeStyle = C.green; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(x, y, 7, 0, 6.29); ctx.stroke();
    line(ctx, x - 16, y, x - 7, y, C.green); line(ctx, x + 7, y, x + 16, y, C.green); line(ctx, x, y - 7, x, y - 13, C.green);
  }
  // Geschwindigkeitsband
  const ias = fm.ias, sx0 = 28, sw = 70, st = 105, sh = 262;
  ctx.fillStyle = C.grey; ctx.fillRect(sx0, st, sw, sh);
  ctx.save(); ctx.beginPath(); ctx.rect(sx0, st, sw, sh); ctx.clip();
  const ks = 3.0;
  for (let v = Math.floor((ias - 50) / 10) * 10; v <= ias + 50; v += 10) {
    if (v < 0) continue;
    const y = cy - (v - ias) * ks;
    line(ctx, sx0 + sw - 14, y, sx0 + sw, y, C.white, 2);
    if (v % 20 === 0) txt(ctx, String(v), sx0 + sw - 20, y, C.white, 15, 'right');
  }
  // Überdrehzahl (rot/schwarz) und Stall-Band
  const vmoY = cy - (s.vmo - ias) * ks;
  for (let y = vmoY; y > st - 20; y -= 12) { ctx.fillStyle = C.red; ctx.fillRect(sx0 + sw - 8, y - 6, 8, 6); }
  const vsY = cy - (s.vstall - ias) * ks;
  for (let y = vsY; y < st + sh + 20; y += 12) { ctx.fillStyle = C.red; ctx.fillRect(sx0 + sw - 8, y, 8, 6); }
  if (s.ap.on && s.ap.athr) { const y = cy - (s.ap.tgtSpd - ias) * ks; ctx.fillStyle = C.magenta; ctx.beginPath(); ctx.moveTo(sx0 + sw, y); ctx.lineTo(sx0 + sw - 10, y - 7); ctx.lineTo(sx0 + sw - 10, y + 7); ctx.fill(); }
  ctx.restore();
  ctx.fillStyle = '#000'; ctx.fillRect(sx0 - 4, cy - 17, sw + 2, 34);
  ctx.strokeStyle = C.yellow; ctx.lineWidth = 2; ctx.strokeRect(sx0 - 4, cy - 17, sw + 2, 34);
  txt(ctx, String(Math.round(ias)), sx0 + sw - 8, cy, C.green, 24, 'right');
  if (fm.mach > 0.4) txt(ctx, 'M' + fm.mach.toFixed(2).replace(/^0/, ''), sx0 + sw / 2, st + sh + 18, C.green, 18);
  txt(ctx, 'IAS', sx0 + sw / 2, st - 12, C.cyan, 13);
  // Höhenband
  const alt = s.altFt, ax0 = 382, aw = 82;
  ctx.fillStyle = C.grey; ctx.fillRect(ax0, st, aw, sh);
  ctx.save(); ctx.beginPath(); ctx.rect(ax0, st, aw, sh); ctx.clip();
  const ka = 0.11;
  for (let a = Math.floor((alt - 1300) / 100) * 100; a <= alt + 1300; a += 100) {
    const y = cy - (a - alt) * ka;
    line(ctx, ax0, y, ax0 + (a % 500 === 0 ? 16 : 9), y, C.white, 2);
    if (a % 500 === 0) txt(ctx, String(a), ax0 + 20, y, C.white, 14, 'left');
  }
  // Boden
  const gY = cy - (s.groundFt - alt) * ka;
  if (gY < st + sh) { ctx.fillStyle = '#8a4b14'; ctx.fillRect(ax0, gY, aw, st + sh - gY + 10); }
  ctx.restore();
  if (s.ap.on) { const y = clamp(cy - (s.ap.tgtAlt / 0.3048 - alt) * ka, st, st + sh); ctx.fillStyle = C.cyan; ctx.fillRect(ax0, y - 3, 10, 6); txt(ctx, String(Math.round(s.ap.tgtAlt / 0.3048 / 100) * 100), ax0 + aw / 2, st - 12, C.cyan, 15); }
  else txt(ctx, 'STD', ax0 + aw / 2, st - 12, C.cyan, 14);
  ctx.fillStyle = '#000'; ctx.fillRect(ax0, cy - 17, aw + 8, 34);
  ctx.strokeStyle = C.yellow; ctx.strokeRect(ax0, cy - 17, aw + 8, 34);
  txt(ctx, String(Math.round(alt / 10) * 10), ax0 + aw + 4, cy, C.green, 21, 'right');
  // Variometer
  const vx = 476, vs = s.vsFpm;
  ctx.fillStyle = '#20242a'; ctx.fillRect(vx, 140, 30, 192);
  for (const v of [-6000, -2000, -1000, 0, 1000, 2000, 6000]) {
    const y = cy - Math.sign(v) * Math.min(Math.sqrt(Math.abs(v) / 6000), 1) * 90;
    line(ctx, vx, y, vx + 8, y, C.white, 2);
  }
  const vy = cy - Math.sign(vs) * Math.min(Math.sqrt(Math.abs(vs) / 6000), 1) * 90;
  line(ctx, vx + 28, cy, vx + 4, vy, C.green, 3);
  if (Math.abs(vs) > 150) txt(ctx, String(Math.round(vs / 100) * 100), vx + 15, vs > 0 ? 128 : 345, C.green, 13);
  // Kursband
  const hdg = att.heading, hx = 236, hy = 410;
  ctx.fillStyle = C.grey; ctx.fillRect(hx - 130, hy - 18, 260, 40);
  ctx.save(); ctx.beginPath(); ctx.rect(hx - 130, hy - 18, 260, 40); ctx.clip();
  for (let h = Math.floor((hdg - 30) / 5) * 5; h <= hdg + 30; h += 5) {
    const x = hx + angDiffDeg(hdg, wrapDeg(h)) * 4.2;
    line(ctx, x, hy - 18, x, hy - 18 + (h % 10 === 0 ? 12 : 7), C.white, 2);
    if (h % 10 === 0) txt(ctx, pad(wrapDeg(h) / 10, 2), x, hy + 6, C.white, 15);
  }
  if (s.ap.on && s.ap.lat === 'HDG') { const x = hx + clamp(angDiffDeg(hdg, s.ap.tgtHdg) * 4.2, -128, 128); ctx.fillStyle = C.cyan; ctx.fillRect(x - 3, hy - 18, 6, 12); }
  ctx.restore();
  line(ctx, hx, hy - 24, hx, hy - 6, C.yellow, 3);
  txt(ctx, pad(hdg, 3) + '°', hx, hy + 38, C.green, 16);
  // FMA-Zeile
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, 34);
  line(ctx, 0, 34, W, 34, '#444', 1);
  const fma = s.ap.on ? s.ap.status.split(' | ') : ['MAN THR', 'MAN', 'MAN'];
  fma.forEach((f, i) => { line(ctx, (i + 1) * 128, 2, (i + 1) * 128, 32, '#444', 1); txt(ctx, f, i * 128 + 64, 17, s.ap.on ? C.green : C.white, 15); });
  txt(ctx, s.ap.on ? 'AP1' : '', 448, 10, C.white, 13); txt(ctx, s.ap.on && s.ap.athr ? 'A/THR' : '', 448, 26, C.white, 13);
  // ILS-Ablagen
  const nav = s.nav;
  if (nav && nav.active && nav.inCone) {
    txt(ctx, `ILS ${nav.name}`, 40, 52, C.magenta, 15, 'left');
    txt(ctx, `${(nav.dist / 1852).toFixed(1)} NM`, 40, 70, C.white, 14, 'left');
    // Gleitpfad rechts
    const gx = cx + 140;
    for (const d of [-2, -1, 1, 2]) { ctx.strokeStyle = C.white; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(gx, cy + d * 40, 4, 0, 6.29); ctx.stroke(); }
    line(ctx, gx - 8, cy, gx + 8, cy, C.yellow, 2);
    const gsDots = clamp(-(nav.gsAngle - 3) / 0.35, -2.4, 2.4);
    const gy = cy - gsDots * 40;
    ctx.fillStyle = C.magenta; ctx.beginPath(); ctx.moveTo(gx, gy - 10); ctx.lineTo(gx + 7, gy); ctx.lineTo(gx, gy + 10); ctx.lineTo(gx - 7, gy); ctx.closePath(); ctx.fill();
    // Landekurs unten
    const ly = cy + 140;
    for (const d of [-2, -1, 1, 2]) { ctx.beginPath(); ctx.arc(cx + d * 40, ly, 4, 0, 6.29); ctx.stroke(); }
    line(ctx, cx, ly - 8, cx, ly + 8, C.yellow, 2);
    const locDots = clamp(-nav.locDev / 1.25, -2.4, 2.4);
    const lx = cx + locDots * 40;
    ctx.beginPath(); ctx.moveTo(lx - 10, ly); ctx.lineTo(lx, ly - 7); ctx.lineTo(lx + 10, ly); ctx.lineTo(lx, ly + 7); ctx.closePath(); ctx.fill();
  }
  // Radiohöhe
  const ra = s.raFt;
  if (ra < 2500 && !fm.onGround) txt(ctx, String(ra < 50 ? Math.round(ra) : Math.round(ra / 10) * 10), cx, cy + 100, ra < 200 ? C.amber : C.green, 22);
  // Warnungen
  const blink = (performance.now() % 600) < 350;
  let warn = null;
  if (fm.stallWarn) warn = ['STALL', C.red];
  else if (s.pullUp) warn = ['PULL UP', C.red];
  else if (fm.overspeed) warn = ['OVERSPEED', C.red];
  else if (s.gearWarn) warn = ['GEAR', C.red];
  if (warn && blink) { ctx.fillStyle = 'rgba(0,0,0,0.6)'; ctx.fillRect(cx - 80, cy - 62, 160, 32); txt(ctx, warn[0], cx, cy - 46, warn[1], 24); }
  // Statuszeile unten
  txt(ctx, `FLAPS ${[0, 15, 30][fm.flaps]}`, 70, 468, C.cyan, 14);
  txt(ctx, fm.gearDown ? (fm.gearPos > 0.98 ? 'GEAR DN' : 'GEAR ↕') : (fm.gearPos < 0.02 ? 'GEAR UP' : 'GEAR ↕'), 70, 488, fm.gearPos > 0.98 ? C.green : fm.gearPos < 0.02 ? C.white : C.amber, 14);
  txt(ctx, `G ${fm.nz.toFixed(1)}`, 410, 468, C.white, 14);
  txt(ctx, `AOA ${(fm.alpha * RAD).toFixed(1)}`, 410, 488, fm.stallWarn ? C.red : C.white, 14);
  if (fm.brakes) txt(ctx, 'BRAKE', 236, 488, C.amber, 14);
  if (fm.spoilerPos > 0.1) txt(ctx, 'SPD BRK', 236, 468, C.amber, 14);
}

// ------------------------------------------------------------------ ND / MFD
export function drawND(ctx, s) {
  const W = 512;
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, W);
  const fm = s.fm, hdg = s.att.heading;
  const ox = 256, oy = 410, Rr = 330;
  const ranges = [5, 10, 20, 40, 80, 160, 320];
  let range = 40;
  if (s.nav && s.nav.active) { const d = s.nav.dist / 1852; range = ranges.find(r => r >= d * 1.15) || 320; if (d < 3) range = 5; }
  else if (fm.pos.y < 1500) range = 20;
  const scale = Rr / (range * 1852);
  ctx.save();
  ctx.beginPath(); ctx.rect(0, 36, W, W - 36); ctx.clip();
  // Kompassrose
  ctx.strokeStyle = C.white; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.arc(ox, oy, Rr, -Math.PI, 0); ctx.stroke();
  ctx.setLineDash([6, 8]); ctx.strokeStyle = '#8a8f96';
  ctx.beginPath(); ctx.arc(ox, oy, Rr / 2, -Math.PI, 0); ctx.stroke(); ctx.setLineDash([]);
  for (let h = 0; h < 360; h += 5) {
    const a = (h - hdg - 90) * DEG;
    const r2 = h % 10 === 0 ? Rr - 14 : Rr - 8;
    line(ctx, ox + Math.cos(a) * Rr, oy + Math.sin(a) * Rr, ox + Math.cos(a) * r2, oy + Math.sin(a) * r2, C.white, 2);
    if (h % 30 === 0) txt(ctx, String(h / 10), ox + Math.cos(a) * (Rr - 30), oy + Math.sin(a) * (Rr - 30), C.white, 16);
  }
  const toScreen = (x, z) => {
    const dx = x - fm.pos.x, dz = z - fm.pos.z;
    const h = -hdg * DEG;
    const rx = dx * Math.cos(h) + dz * Math.sin(h);
    const rz = -dx * Math.sin(h) + dz * Math.cos(h);
    return [ox + rx * scale, oy + rz * scale];
  };
  // Flughäfen
  for (const ap of s.airports) {
    const [x, y] = toScreen(ap.pos.x, ap.pos.z);
    if (x < -20 || x > W + 20 || y < 20 || y > W + 20) continue;
    const isDest = s.dest && s.dest.airport === ap;
    ctx.strokeStyle = isDest ? C.magenta : C.cyan; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(x, y, 6, 0, 6.29); ctx.stroke();
    txt(ctx, ap.icao, x + 10, y - 10, isDest ? C.magenta : C.cyan, 13, 'left');
  }
  // Route
  if (s.dest) {
    const t = s.dest.thr;
    const [tx, ty] = toScreen(t.x, t.z);
    const h = s.dest.hdg * DEG;
    const [fx, fy] = toScreen(t.x - Math.sin(h) * 16000, t.z + Math.cos(h) * 16000);
    ctx.strokeStyle = C.magenta; ctx.lineWidth = 3;
    ctx.beginPath(); ctx.moveTo(ox, oy); ctx.lineTo(fx, fy); ctx.lineTo(tx, ty); ctx.stroke();
    ctx.setLineDash([10, 8]); ctx.lineWidth = 1.5;
    const [ex, ey] = toScreen(t.x - Math.sin(h) * 30000, t.z + Math.cos(h) * 30000);
    ctx.beginPath(); ctx.moveTo(fx, fy); ctx.lineTo(ex, ey); ctx.stroke(); ctx.setLineDash([]);
    ctx.fillStyle = C.magenta; ctx.beginPath(); ctx.arc(fx, fy, 4, 0, 6.29); ctx.fill();
    txt(ctx, 'FAF', fx + 8, fy + 10, C.magenta, 11, 'left');
    // Landebahn
    const [rx2, ry2] = toScreen(t.x + Math.sin(h) * s.dest.len, t.z - Math.cos(h) * s.dest.len);
    line(ctx, tx, ty, rx2, ry2, C.white, 5);
  }
  // Verkehr (TCAS)
  for (const tr of s.traffic) {
    const [x, y] = toScreen(tr.pos.x, tr.pos.z);
    if (x < 0 || x > W || y < 36 || y > W) continue;
    const dAlt = (tr.pos.y - fm.pos.y) / 0.3048 / 100;
    const close = Math.abs(dAlt) < 12 && Math.hypot(tr.pos.x - fm.pos.x, tr.pos.z - fm.pos.z) < 11000;
    ctx.fillStyle = close ? C.amber : C.white; ctx.strokeStyle = ctx.fillStyle;
    ctx.beginPath(); ctx.moveTo(x, y - 7); ctx.lineTo(x + 6, y); ctx.lineTo(x, y + 7); ctx.lineTo(x - 6, y); ctx.closePath();
    close ? ctx.fill() : ctx.stroke();
    txt(ctx, (dAlt >= 0 ? '+' : '−') + pad(Math.abs(dAlt), 2), x, y + (dAlt >= 0 ? -16 : 16), ctx.fillStyle, 11);
    if (Math.abs(tr.vs) > 2) txt(ctx, tr.vs > 0 ? '↑' : '↓', x + 11, y, ctx.fillStyle, 13);
  }
  ctx.restore();
  // Flugzeugsymbol
  ctx.strokeStyle = C.yellow; ctx.lineWidth = 3;
  line(ctx, ox, oy - 18, ox, oy + 18, C.yellow, 3); line(ctx, ox - 15, oy - 4, ox + 15, oy - 4, C.yellow, 3); line(ctx, ox - 7, oy + 14, ox + 7, oy + 14, C.yellow, 3);
  // Kursmarke
  ctx.fillStyle = '#000'; ctx.fillRect(ox - 34, 38, 68, 28); ctx.strokeStyle = C.white; ctx.lineWidth = 2; ctx.strokeRect(ox - 34, 38, 68, 28);
  txt(ctx, pad(hdg, 3), ox, 52, C.green, 20);
  // Kopfzeile
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, 34);
  txt(ctx, `GS ${Math.round(fm.gsKt)}  TAS ${Math.round(fm.tas / 0.514444)}`, 10, 18, C.white, 15, 'left');
  if (s.dest) {
    txt(ctx, `${s.dest.airport.icao} ${s.dest.id}`, 502, 12, C.magenta, 15, 'right');
    const dNm = s.nav.dist / 1852;
    const eta = fm.gsKt > 30 ? dNm / fm.gsKt * 60 : 0;
    txt(ctx, `${dNm.toFixed(dNm < 100 ? 1 : 0)} NM  ${eta ? Math.round(eta) + ' MIN' : ''}`, 502, 28, C.white, 14, 'right');
  } else txt(ctx, 'KEIN ZIEL', 502, 18, C.amber, 14, 'right');
  txt(ctx, `${range} NM`, ox + Rr / 2 + 10, oy - Rr / 2 + 20, '#9aa', 12, 'left');
  // Wind
  if (s.windSpeed > 0.5) {
    const a = (s.windFrom + 180 - hdg - 90) * DEG;
    txt(ctx, `${pad(s.windFrom, 3)}°/${Math.round(s.windSpeed / 0.514444)}`, 12, 488, C.white, 14, 'left');
    line(ctx, 40, 455, 40 + Math.cos(a) * 18, 455 + Math.sin(a) * 18, C.green, 3);
  }
  txt(ctx, `${s.timeWarp}×`, 500, 490, s.timeWarp > 1 ? C.amber : '#777', 14, 'right');
}

// ------------------------------------------------------------------ EICAS / Triebwerksanzeige
export function drawEICAS(ctx, s) {
  const W = 512, fm = s.fm;
  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, W);
  const n = fm.spec.engines;
  const cols = Math.min(n, 4), rows = n > 4 ? 2 : 1;
  const n1 = fm.n1;
  const r = n > 4 ? 42 : 52;
  for (let i = 0; i < n; i++) {
    const col = i % cols, row = Math.floor(i / cols);
    const x = (col + 0.5) * W / cols, y = 80 + row * 110;
    ctx.strokeStyle = C.white; ctx.lineWidth = 3;
    ctx.beginPath(); ctx.arc(x, y, r, Math.PI * 0.75, Math.PI * 2.25); ctx.stroke();
    const a = Math.PI * 0.75 + clamp(n1 / 110, 0, 1) * Math.PI * 1.5;
    ctx.fillStyle = 'rgba(80,90,100,0.6)';
    ctx.beginPath(); ctx.moveTo(x, y); ctx.arc(x, y, r - 3, Math.PI * 0.75, a); ctx.closePath(); ctx.fill();
    line(ctx, x, y, x + Math.cos(a) * (r - 2), y + Math.sin(a) * (r - 2), C.green, 3);
    const redA = Math.PI * 0.75 + (104 / 110) * Math.PI * 1.5;
    line(ctx, x + Math.cos(redA) * (r - 8), y + Math.sin(redA) * (r - 8), x + Math.cos(redA) * (r + 6), y + Math.sin(redA) * (r + 6), C.red, 3);
    txt(ctx, n1.toFixed(1), x + 6, y + r * 0.55, C.green, n > 4 ? 15 : 19);
  }
  txt(ctx, fm.spec.engType === 'prop' ? 'TQ %' : 'N1 %', 30, 18, C.cyan, 14, 'left');
  if (fm.spec.Tab) {
    const ab = fm.abLevel;
    txt(ctx, ab > 0.05 ? `NACHBRENNER ${Math.round(ab * 100)}%` : 'MIL', W / 2, rows > 1 ? 300 : 170, ab > 0.05 ? C.amber : C.white, 20);
  }
  const by = rows > 1 ? 330 : 210;
  // Klappen
  txt(ctx, 'KLAPPEN', 80, by, C.cyan, 15);
  const fp = fm.flapPos / 2;
  ctx.strokeStyle = C.white; ctx.lineWidth = 2; ctx.strokeRect(30, by + 18, 100, 14);
  ctx.fillStyle = C.green; ctx.fillRect(30, by + 18, 100 * fp, 14);
  txt(ctx, ['0', '15', '30'][fm.flaps], 80, by + 50, C.green, 18);
  // Fahrwerk
  txt(ctx, 'FAHRWERK', 256, by, C.cyan, 15);
  const gp = fm.gearPos;
  const gc = gp > 0.98 ? C.green : gp < 0.02 ? '#444' : C.red;
  const gt = gp > 0.98 ? 'DN' : gp < 0.02 ? 'UP' : '↕';
  for (const [dx, dy] of [[0, -0], [-36, 30], [36, 30]]) {
    ctx.fillStyle = gc; ctx.fillRect(256 + dx - 18, by + 18 + dy, 36, 24);
    txt(ctx, gt, 256 + dx, by + 30 + dy, '#000', 15);
  }
  if (fm.spec.fixedGear) txt(ctx, 'FEST', 256, by + 82, '#888', 12);
  // Bremsen / Spoiler
  txt(ctx, 'BREMSE', 430, by, C.cyan, 15);
  txt(ctx, fm.brakes ? 'EIN' : 'AUS', 430, by + 26, fm.brakes ? C.amber : C.green, 18);
  txt(ctx, 'SPOILER', 430, by + 56, C.cyan, 15);
  txt(ctx, fm.spoilerPos > 0.1 ? 'AUS' : 'EIN', 430, by + 80, fm.spoilerPos > 0.1 ? C.amber : C.green, 16);
  // Unterer Bereich
  const ly = 450;
  line(ctx, 0, ly - 30, W, ly - 30, '#333', 1);
  const isa = 288.15 - 0.0065 * Math.min(fm.pos.y, 11000) - 273.15;
  txt(ctx, `SAT ${Math.round(isa)}°C`, 20, ly, C.white, 15, 'left');
  txt(ctx, `GW ${Math.round(fm.mass / 1000)} t`, 20, ly + 26, C.white, 15, 'left');
  txt(ctx, `ZEIT ${s.timeWarp}×`, 256, ly, s.timeWarp > 1 ? C.amber : C.white, 15);
  txt(ctx, s.clock, 256, ly + 26, C.white, 15);
  txt(ctx, `SCHUB ${Math.round(fm.ctrl.throttle * 100)}%`, 492, ly, C.white, 15, 'right');
  txt(ctx, `${Math.round(fm.thrust / 1000)} kN`, 492, ly + 26, C.green, 15, 'right');
  // Hinweise
  const memo = [];
  if (s.ap.on) memo.push(['AUTOPILOT EIN', C.green]);
  if (fm.tailStrike) memo.push(['TAIL STRIKE', C.red]);
  if (s.landingLights) memo.push(['LANDESCHEINWERFER', C.green]);
  if (fm.overspeed) memo.push(['OVERSPEED', C.red]);
  memo.forEach((m, i) => txt(ctx, m[0], 256, (rows > 1 ? 250 : 145) + i * 20 - (rows > 1 ? 0 : 0), m[1], 14));
}

// ------------------------------------------------------------------ HUD (Kampfjet)
export function drawHUD(ctx, s, dist, half, yOff) {
  const W = 512;
  ctx.clearRect(0, 0, W, W);
  const fm = s.fm, att = s.att;
  const f = (W / 2) / (half / dist);          // Pixel pro tan(Winkel)
  const cx = W / 2, cy = W / 2 + (yOff / dist) * f; // Blickachse
  const G = '#3dff7a';
  ctx.strokeStyle = G; ctx.fillStyle = G; ctx.lineWidth = 2.2;
  ctx.shadowColor = G; ctx.shadowBlur = 4;
  ctx.font = 'bold 15px Consolas, monospace';
  // Nickleiter
  ctx.save();
  ctx.translate(cx, cy); ctx.rotate(-att.bank * DEG);
  for (let p = -90; p <= 90; p += 5) {
    const rel = (p - att.pitch) * DEG;
    if (Math.abs(rel) > 0.45) continue;
    const y = -Math.tan(rel) * f;
    if (p === 0) { line(ctx, -230, y, -40, y, G, 2.2); line(ctx, 40, y, 230, y, G, 2.2); continue; }
    const w = 70;
    if (p > 0) { line(ctx, -w - 30, y, -30, y, G); line(ctx, 30, y, w + 30, y, G); line(ctx, -w - 30, y, -w - 30, y + 8, G); line(ctx, w + 30, y, w + 30, y + 8, G); }
    else { ctx.setLineDash([10, 7]); line(ctx, -w - 30, y, -30, y, G); line(ctx, 30, y, w + 30, y, G); ctx.setLineDash([]); line(ctx, -w - 30, y, -w - 30, y - 8, G); line(ctx, w + 30, y, w + 30, y - 8, G); }
    ctx.textAlign = 'right'; ctx.fillText(String(Math.abs(p)), -w - 36, y + 5);
    ctx.textAlign = 'left'; ctx.fillText(String(Math.abs(p)), w + 36, y + 5);
  }
  ctx.restore();
  // Waterline-Symbol
  ctx.beginPath(); ctx.moveTo(cx - 30, cy); ctx.lineTo(cx - 14, cy); ctx.lineTo(cx - 7, cy + 9); ctx.lineTo(cx, cy); ctx.lineTo(cx + 7, cy + 9); ctx.lineTo(cx + 14, cy); ctx.lineTo(cx + 30, cy); ctx.stroke();
  // Flugbahnvektor (Flight Path Vector)
  if (fm.tas > 15) {
    const inv = fm.quat.clone().invert();
    const vb = fm.vel.clone().applyQuaternion(inv);
    const fwd = Math.max(-vb.z, 1);
    const x = cx + clamp(vb.x / fwd * f, -200, 200), y = cy - clamp(vb.y / fwd * f, -200, 200);
    ctx.beginPath(); ctx.arc(x, y, 9, 0, 6.29); ctx.stroke();
    line(ctx, x - 24, y, x - 9, y, G); line(ctx, x + 9, y, x + 24, y, G); line(ctx, x, y - 9, x, y - 18, G);
    // ILS-Kreuz
    const nav = s.nav;
    if (nav && nav.active && nav.inCone) {
      const gx = x + clamp(-nav.locDev * 18, -90, 90), gy = y + clamp((nav.gsAngle - 3) * 40, -90, 90);
      ctx.setLineDash([6, 5]);
      line(ctx, gx, y - 60, gx, y + 60, G, 2); line(ctx, x - 60, gy, x + 60, gy, G, 2);
      ctx.setLineDash([]);
    }
  }
  // Kursband oben
  const hdg = att.heading;
  ctx.save(); ctx.beginPath(); ctx.rect(cx - 150, 18, 300, 44); ctx.clip();
  for (let h = Math.floor((hdg - 20) / 5) * 5; h <= hdg + 20; h += 5) {
    const x = cx + angDiffDeg(hdg, wrapDeg(h)) * 7;
    line(ctx, x, 50, x, h % 10 === 0 ? 38 : 44, G);
    if (h % 10 === 0) { ctx.textAlign = 'center'; ctx.fillText(pad(wrapDeg(h) / 10, 2), x, 32); }
  }
  ctx.restore();
  line(ctx, cx, 54, cx, 64, G);
  // Geschwindigkeit / Höhe
  ctx.strokeRect(40, cy - 16, 82, 30); ctx.textAlign = 'right'; ctx.font = 'bold 20px Consolas, monospace'; ctx.fillText(String(Math.round(fm.ias)), 116, cy + 7);
  ctx.font = 'bold 15px Consolas, monospace';
  ctx.textAlign = 'left'; ctx.fillText('M ' + fm.mach.toFixed(2), 42, cy + 36); ctx.fillText('G ' + fm.nz.toFixed(1), 42, cy + 58);
  ctx.fillText('α ' + (fm.alpha * RAD).toFixed(1), 42, cy + 80);
  ctx.strokeRect(W - 132, cy - 16, 96, 30); ctx.textAlign = 'right'; ctx.font = 'bold 20px Consolas, monospace'; ctx.fillText(String(Math.round(s.altFt)), W - 40, cy + 7);
  ctx.font = 'bold 15px Consolas, monospace';
  ctx.fillText(`${Math.round(s.vsFpm)} VS`, W - 36, cy + 36);
  if (s.raFt < 3000) ctx.fillText(`${Math.round(s.raFt)} R`, W - 36, cy + 58);
  // Schub / Status
  ctx.textAlign = 'left';
  ctx.fillText(`THR ${Math.round(fm.ctrl.throttle * 100)}${fm.abLevel > 0.05 ? ' AB' : ''}`, 42, W - 70);
  ctx.fillText(fm.gearPos > 0.98 ? 'GEAR DN' : fm.gearPos < 0.02 ? '' : 'GEAR', 42, W - 48);
  if (s.ap.on) { ctx.textAlign = 'center'; ctx.fillText('AP ' + s.ap.lat + ' ' + s.ap.vert, cx, W - 40); }
  if (fm.stallWarn && (performance.now() % 500) < 300) { ctx.textAlign = 'center'; ctx.font = 'bold 26px Consolas, monospace'; ctx.fillText('STALL', cx, cy + 110); }
  if (s.pullUp && (performance.now() % 500) < 300) { ctx.textAlign = 'center'; ctx.font = 'bold 26px Consolas, monospace'; ctx.fillText('PULL UP', cx, cy + 140); }
  // Querneigungsskala unten
  ctx.save(); ctx.translate(cx, W - 105);
  for (const a of [-30, -20, -10, 0, 10, 20, 30]) { const an = Math.PI / 2 + a * DEG; line(ctx, Math.cos(an) * 60, Math.sin(an) * 60 - 60, Math.cos(an) * 68, Math.sin(an) * 68 - 60, G); }
  const ba = Math.PI / 2 - clamp(att.bank, -45, 45) * DEG;
  ctx.beginPath(); ctx.moveTo(Math.cos(ba) * 56, Math.sin(ba) * 56 - 60); ctx.lineTo(Math.cos(ba) * 46 - 5, Math.sin(ba) * 46 - 60); ctx.lineTo(Math.cos(ba) * 46 + 5, Math.sin(ba) * 46 - 60); ctx.closePath(); ctx.fill();
  ctx.restore();
  ctx.shadowBlur = 0;
}
