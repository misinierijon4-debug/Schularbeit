// EuroFlight Ultra 3D – KI-Flugverkehr: Starts, Reiseflug, Warteschleifen, Landungen
import * as THREE from 'three';
import { DEG, RAD, clamp, lerp, damp, angDiffDeg, vecHeading, wrapDeg, mulberry32 } from './util.js';
import { simpleAirlinerGeometry, simpleMaterial } from './models.js';
import { makeLightPointsMaterial } from './terrain.js';

const VARIANTS = ['narrow', 'narrow', 'wide', 'quad', 'narrow', 'wide'];
const TAILS = [0x1d4f91, 0xc8102e, 0x0b6e4f, 0xf2a900, 0x5b2a86, 0x0f8bb5, 0x333333];
const COUNT = 14;

export class Traffic {
  constructor(scene, airports, terrain, contrails) {
    this.scene = scene;
    this.airports = airports;
    this.terrain = terrain;
    this.contrails = contrails;
    this.rnd = mulberry32(2026);
    this.list = [];
    for (let i = 0; i < COUNT; i++) {
      const info = simpleAirlinerGeometry(VARIANTS[i % VARIANTS.length], TAILS[i % TAILS.length]);
      const mesh = new THREE.Mesh(info.geo, simpleMaterial);
      mesh.castShadow = true;
      const gear = new THREE.Mesh(info.gearGeo, simpleMaterial);
      mesh.add(gear);
      mesh.visible = false;
      mesh.matrixAutoUpdate = true;
      scene.add(mesh);
      this.list.push({ id: i, info, mesh, gear, pos: new THREE.Vector3(), hdg: 0, pitch: 0, bank: 0, speed: 0, vs: 0, state: 'idle', timer: Math.random() * 20, trailT: 0 });
    }
    // Positions-, Blitz- und Landelichter aller KI-Flugzeuge in einem Punktobjekt
    const n = COUNT * 6;
    const geo = new THREE.BufferGeometry();
    this.lp = new THREE.BufferAttribute(new Float32Array(n * 3), 3);
    this.lc = new THREE.BufferAttribute(new Float32Array(n * 3), 3);
    this.ls = new THREE.BufferAttribute(new Float32Array(n), 1);
    for (const a of [this.lp, this.lc, this.ls]) a.setUsage(THREE.DynamicDrawUsage);
    geo.setAttribute('position', this.lp); geo.setAttribute('color', this.lc); geo.setAttribute('psize', this.ls);
    const mat = makeLightPointsMaterial({ size: 1.6, minPx: 1.8, maxPx: 20 });
    mat.defines = { USE_PSIZE: '' };
    this.lights = new THREE.Points(geo, mat);
    this.lights.frustumCulled = false;
    scene.add(this.lights);
    this.time = 0;
    this.playerRunway = null;
  }

  nearestAirports(pos, n = 4) {
    return this.airports.map(a => ({ a, d: Math.hypot(a.pos.x - pos.x, a.pos.z - pos.z) })).sort((x, y) => x.d - y.d).slice(0, n);
  }

  reset(player) {
    for (const ai of this.list) { ai.state = 'idle'; ai.mesh.visible = false; ai.timer = this.rnd() * 6; }
    this.spawnAll(player);
  }

  spawnAll(player) { for (const ai of this.list) if (ai.state === 'idle' && ai.timer <= 0) this.spawn(ai, player); }

  pickEnd(ap) {
    const ends = ap.ends.filter(e => e.rwy !== this.playerRunway);
    const list = ends.length ? ends : ap.ends;
    return list[Math.floor(this.rnd() * list.length)];
  }

  spawn(ai, player) {
    const r = this.rnd();
    const near = this.nearestAirports(player, 3);
    const home = near[Math.floor(this.rnd() * Math.min(2, near.length))].a;
    const H = (h) => [Math.sin(h * DEG), -Math.cos(h * DEG)];
    if (r < 0.32) {
      // Start
      const e = this.pickEnd(home);
      const [dx, dz] = H(e.hdg);
      ai.state = 'takeoff'; ai.ap = home; ai.end = e;
      ai.pos.set(e.thr.x + dx * 40, home.elev + ai.info.gearH, e.thr.z + dz * 40);
      ai.hdg = e.hdg; ai.speed = 0; ai.pitch = 0; ai.bank = 0; ai.vs = 0;
      ai.cruiseAlt = 7000 + this.rnd() * 4500;
    } else if (r < 0.62) {
      // Anflug
      const e = this.pickEnd(home);
      const [dx, dz] = H(e.hdg);
      const d = 14000 + this.rnd() * 12000;
      ai.state = 'approach'; ai.ap = home; ai.end = e;
      ai.pos.set(e.thr.x - dx * d, home.elev + (d + 300) * Math.tan(3 * DEG) + 3, e.thr.z - dz * d);
      ai.hdg = e.hdg; ai.speed = 72; ai.pitch = 2; ai.bank = 0;
    } else if (r < 0.8) {
      // Warteschleife über einem Flughafen
      ai.state = 'hold'; ai.ap = home;
      ai.center = new THREE.Vector3(home.pos.x + (this.rnd() - 0.5) * 20000, 0, home.pos.z + (this.rnd() - 0.5) * 20000);
      ai.radius = 5000 + this.rnd() * 5000;
      ai.angle = this.rnd() * Math.PI * 2;
      ai.dir = this.rnd() < 0.5 ? 1 : -1;
      ai.pos.set(ai.center.x + Math.cos(ai.angle) * ai.radius, home.elev + 2500 + this.rnd() * 4000, ai.center.z + Math.sin(ai.angle) * ai.radius);
      ai.speed = 110 + this.rnd() * 30;
      ai.holdTime = 120 + this.rnd() * 240;
    } else {
      // Reiseflug mit Kondensstreifen
      const a = this.rnd() * Math.PI * 2, d = 15000 + this.rnd() * 50000;
      ai.state = 'cruise';
      ai.pos.set(player.x + Math.cos(a) * d, 8500 + this.rnd() * 3500, player.z + Math.sin(a) * d);
      ai.hdg = this.rnd() * 360; ai.speed = 220 + this.rnd() * 30;
      ai.target = this.airports[Math.floor(this.rnd() * this.airports.length)];
      ai.cruiseAlt = ai.pos.y;
    }
    ai.mesh.visible = true;
    ai.trailT = 0;
  }

  /** zum Ziel drehen (max. 3°/s) und Querneigung ableiten */
  steer(ai, tgtHdg, dt, rate = 3) {
    const d = angDiffDeg(ai.hdg, tgtHdg);
    const turn = clamp(d, -rate * dt, rate * dt);
    ai.hdg = wrapDeg(ai.hdg + turn);
    ai.bank = damp(ai.bank, clamp(d * 1.5, -25, 25), 1.5, dt);
  }

  update(dt, time, player, nightF) {
    this.time = time;
    for (const ai of this.list) {
      if (ai.state === 'idle') { ai.timer -= dt; if (ai.timer <= 0) this.spawn(ai, player); continue; }
      const H = [Math.sin(ai.hdg * DEG), -Math.cos(ai.hdg * DEG)];
      let landing = false;
      if (ai.state === 'takeoff') {
        const onRwy = ai.pos.y <= ai.ap.elev + ai.info.gearH + 0.5;
        if (ai.speed < 78) { ai.speed += 2.3 * dt; ai.pitch = 0; }
        else { ai.pitch = damp(ai.pitch, 9, 1.2, dt); ai.vs = damp(ai.vs, 12, 0.6, dt); }
        ai.pos.y += ai.vs * dt;
        if (onRwy && ai.vs <= 0) ai.pos.y = ai.ap.elev + ai.info.gearH;
        else ai.speed = Math.min(ai.speed + 1.2 * dt, 140);
        landing = true;
        if (ai.pos.y > ai.ap.elev + 900) { ai.state = 'cruise'; ai.target = this.airports[Math.floor(this.rnd() * this.airports.length)]; }
      } else if (ai.state === 'cruise') {
        if (ai.target) this.steer(ai, vecHeading(ai.target.pos.x - ai.pos.x, ai.target.pos.z - ai.pos.z), dt, 1.5);
        const err = ai.cruiseAlt - ai.pos.y;
        ai.vs = damp(ai.vs, clamp(err * 0.02, -12, 12), 0.5, dt);
        ai.pos.y += ai.vs * dt;
        ai.pitch = damp(ai.pitch, 2 + ai.vs * 0.4, 1, dt);
        ai.speed = damp(ai.speed, ai.pos.y > 6000 ? 235 : 150, 0.05, dt);
      } else if (ai.state === 'hold') {
        ai.angle += ai.dir * ai.speed / ai.radius * dt;
        const tx = ai.center.x + Math.cos(ai.angle) * ai.radius, tz = ai.center.z + Math.sin(ai.angle) * ai.radius;
        const tangent = vecHeading(-Math.sin(ai.angle) * ai.dir, Math.cos(ai.angle) * ai.dir);
        const pull = vecHeading(tx - ai.pos.x, tz - ai.pos.z);
        const dist = Math.hypot(tx - ai.pos.x, tz - ai.pos.z);
        this.steer(ai, dist > 600 ? pull : tangent, dt, 3);
        ai.pitch = damp(ai.pitch, 2, 1, dt);
        ai.holdTime -= dt;
        if (ai.holdTime < 0) {
          ai.state = 'approachJoin'; ai.end = this.pickEnd(ai.ap);
        }
      } else if (ai.state === 'approachJoin') {
        const e = ai.end, [ex, ez] = [Math.sin(e.hdg * DEG), -Math.cos(e.hdg * DEG)];
        const fx = e.thr.x - ex * 18000, fz = e.thr.z - ez * 18000;
        this.steer(ai, vecHeading(fx - ai.pos.x, fz - ai.pos.z), dt, 3);
        const tgtAlt = ai.ap.elev + 18300 * Math.tan(3 * DEG);
        ai.vs = damp(ai.vs, clamp((tgtAlt - ai.pos.y) * 0.02, -10, 6), 0.5, dt);
        ai.pos.y += ai.vs * dt;
        ai.speed = damp(ai.speed, 85, 0.1, dt);
        if (Math.hypot(fx - ai.pos.x, fz - ai.pos.z) < 1500) ai.state = 'approach';
      } else if (ai.state === 'approach') {
        const e = ai.end;
        const ex = Math.sin(e.hdg * DEG), ez = -Math.cos(e.hdg * DEG);
        const px = ai.pos.x - e.thr.x, pz = ai.pos.z - e.thr.z;
        const along = -(px * ex + pz * ez);
        const xte = px * -ez + pz * ex;
        this.steer(ai, wrapDeg(e.hdg + clamp(-xte * 0.02, -30, 30) * -1 * -1), dt, 3);
        const gs = ai.ap.elev + ai.info.gearH + Math.max(along + 300, 0) * Math.tan(3 * DEG);
        const groundY = ai.ap.elev + ai.info.gearH;
        if (along > 0 || ai.pos.y > groundY + 0.5) {
          const tgt = Math.max(gs, groundY);
          ai.vs = damp(ai.vs, clamp((tgt - ai.pos.y) * 0.5 - ai.speed * Math.tan(3 * DEG), -8, 3), 2, dt);
          if (ai.pos.y - groundY < 12) ai.vs = Math.max(ai.vs, -1.2);
          ai.pos.y = Math.max(ai.pos.y + ai.vs * dt, groundY);
          ai.speed = damp(ai.speed, 70, 0.2, dt);
          ai.pitch = damp(ai.pitch, ai.pos.y - groundY < 12 ? 5 : 2.5, 1, dt);
        } else {
          ai.pos.y = groundY;
          ai.speed = Math.max(ai.speed - 2.2 * dt, 8);
          ai.pitch = damp(ai.pitch, 0, 1, dt);
          if (ai.speed <= 8.5) { ai.state = 'rollout'; ai.timer = 15; }
        }
        landing = true;
      } else if (ai.state === 'rollout') {
        ai.timer -= dt;
        if (ai.timer < 0) { ai.state = 'idle'; ai.mesh.visible = false; ai.timer = 10 + this.rnd() * 25; }
      }
      // Bewegung
      if (ai.state !== 'rollout') {
        const cp = Math.cos(ai.pitch * DEG * 0.3);
        ai.pos.x += H[0] * ai.speed * cp * dt;
        ai.pos.z += H[1] * ai.speed * cp * dt;
      }
      // Weit entfernte Flugzeuge neu verteilen
      const dP = Math.hypot(ai.pos.x - player.x, ai.pos.z - player.z);
      if (dP > 130000 && ai.state !== 'idle') { ai.state = 'idle'; ai.mesh.visible = false; ai.timer = 2 + this.rnd() * 10; }
      ai.mesh.position.copy(ai.pos);
      ai.mesh.rotation.set(ai.pitch * DEG, -ai.hdg * DEG, -ai.bank * DEG, 'YXZ');
      const agl = ai.pos.y - (ai.ap ? ai.ap.elev : 0);
      ai.gear.visible = landing && agl < 700;
      ai.landing = landing;
      ai.vsOut = ai.vs;
      // Kondensstreifen
      if (ai.pos.y > 8000 && this.contrails && ai.mesh.visible) {
        ai.trailT += dt * ai.speed;
        if (ai.trailT > 30) {
          ai.trailT = 0;
          ai.mesh.updateMatrixWorld();
          for (const ex of ai.info.exhausts) {
            const w = ex.clone().applyMatrix4(ai.mesh.matrixWorld);
            this.contrails.emit(w.x, w.y, w.z, 0, 0.3, 0, 38, 2, 26, 1, 1, 1, 0.5, time);
          }
        }
      }
    }
    // Lichter
    const strobe = (time % 1.3) < 0.07, beacon = (time % 1.0) < 0.15;
    const v = new THREE.Vector3();
    this.list.forEach((ai, i) => {
      const vis = ai.mesh.visible && ai.state !== 'idle';
      ai.mesh.updateMatrixWorld();
      const span = ai.info.span / 2, L = ai.info.length;
      const pts = [[span, -1.2, 2, [0.1, 1, 0.25], 1], [-span, -1.2, 2, [1, 0.1, 0.08], 1], [0, 1, L / 2, [1, 1, 1], strobe ? 2 : 0],
        [span, -1.2, 3, [1, 1, 1], strobe ? 2 : 0], [0, 3.5, 0, [1, 0.1, 0.05], beacon ? 1.6 : 0], [0, -2, -L * 0.36, [1, 1, 0.95], ai.landing ? 3 : 0]];
      pts.forEach((p, k) => {
        v.set(p[0], p[1], p[2]).applyMatrix4(ai.mesh.matrixWorld);
        this.lp.setXYZ(i * 6 + k, v.x, v.y, v.z);
        this.lc.setXYZ(i * 6 + k, ...p[3]);
        this.ls.setX(i * 6 + k, vis ? p[4] : 0);
      });
    });
    this.lp.needsUpdate = true; this.lc.needsUpdate = true; this.ls.needsUpdate = true;
    this.lights.material.uniforms.uIntensity.value = 0.6 + nightF * 0.6;
  }

  /** Für TCAS-Anzeige */
  targets() { return this.list.filter(a => a.mesh.visible && a.state !== 'idle').map(a => ({ pos: a.pos, vs: a.vsOut || 0 })); }
}
