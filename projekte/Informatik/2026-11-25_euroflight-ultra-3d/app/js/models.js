// EuroFlight Ultra 3D – prozedurale 3D-Flugzeugmodelle (14 Typen) mit beweglichen Teilen
import * as THREE from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { DEG, clamp, lerp, makeCanvas, canvasTexture } from './util.js';
import { getFlameMaterial } from './effects.js';
import { makeLightPointsMaterial } from './terrain.js';

const matCache = new Map();
export const aircraftMaterials = new Set();
function M(key, params) {
  if (matCache.has(key)) return matCache.get(key);
  const m = new THREE.MeshStandardMaterial(params);
  matCache.set(key, m);
  aircraftMaterials.add(m);
  return m;
}
const mats = {
  white: () => M('white', { color: 0xf2f4f6, roughness: 0.35, metalness: 0.1 }),
  grey: () => M('grey', { color: 0x9aa2aa, roughness: 0.45, metalness: 0.35 }),
  metal: () => M('metal', { color: 0xc8ccd2, roughness: 0.25, metalness: 0.85 }),
  dark: () => M('dark', { color: 0x1d2024, roughness: 0.6, metalness: 0.2 }),
  black: () => M('black', { color: 0x0b0c0e, roughness: 0.75, metalness: 0.1 }),
  tire: () => M('tire', { color: 0x161616, roughness: 0.9, metalness: 0 }),
  gearM: () => M('gear', { color: 0xb8bcc0, roughness: 0.4, metalness: 0.7 }),
  glass: () => M('glass', { color: 0x10202c, roughness: 0.05, metalness: 0.9, envMapIntensity: 1.5 }),
  canopy: () => M('canopy', { color: 0x6a5a2a, roughness: 0.05, metalness: 0.6, transparent: true, opacity: 0.45, envMapIntensity: 1.8 }),
  intake: () => M('intake', { color: 0x050506, roughness: 0.9, metalness: 0 }),
  nozzle: () => M('nozzle', { color: 0x3a3632, roughness: 0.55, metalness: 0.8 })
};
function colorMat(hex, rough = 0.4, metal = 0.15) { return M('c' + hex + '_' + rough + '_' + metal, { color: hex, roughness: rough, metalness: metal }); }

// ------------------------------------------------------------------ Geometrie-Generatoren
/** Rumpf aus Querschnittsringen; prof(t) → {w,h,y}; t = 0 Nase … 1 Heck */
function fuselageGeo(L, prof, segs = 28, rings = 56, power = 2) {
  const pos = [], uv = [], idx = [];
  for (let i = 0; i <= rings; i++) {
    const t = i / rings;
    const p = prof(t);
    const z = -L / 2 + t * L;
    for (let k = 0; k <= segs; k++) {
      const th = k / segs * Math.PI * 2;
      const s = Math.sin(th), c = Math.cos(th);
      const e = 2 / power;
      const x = p.w * Math.sign(s) * Math.pow(Math.abs(s), e);
      const y = p.y + p.h * Math.sign(c) * Math.pow(Math.abs(c), e) * (c < 0 && p.flat ? (1 - p.flat) : 1);
      pos.push(x, y, z);
      uv.push(t, k / segs);
    }
  }
  const S = segs + 1;
  for (let i = 0; i < rings; i++) for (let k = 0; k < segs; k++) {
    const a = i * S + k, b = a + 1, c = a + S, d = c + 1;
    idx.push(a, b, c, b, d, c);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

function naca(x, t) { return 5 * t * (0.2969 * Math.sqrt(Math.max(x, 0)) - 0.126 * x - 0.3516 * x * x + 0.2843 * x * x * x - 0.1036 * x * x * x * x); }

/**
 * Tragfläche/Leitwerk aus Stationen.
 * st: [{s, le, off, c, t}] – s Spannweitenkoordinate, le Vorderkante (z), off Höhe (bzw. x bei vertikal), c Profiltiefe, t Dickenverhältnis
 */
function surfaceGeo(st, { vertical = false, x0 = 0, x1 = 1, mirror = false, ns = 10, cant = 0 } = {}) {
  const pos = [], idx = [];
  const ring = [];
  for (let i = 0; i < ns; i++) { const f = i / (ns - 1); ring.push(x0 + (x1 - x0) * (0.5 - 0.5 * Math.cos(f * Math.PI))); }
  const P = ring.length * 2;
  const pt = (s, a, z) => {
    if (!vertical) return [mirror ? -s : s, a, z];
    // vertikal: s → y (mit Neigung cant), a → x
    const cy = Math.cos(cant), sx = Math.sin(cant);
    return [(a + s * sx) * (mirror ? -1 : 1), s * cy, z];
  };
  for (const S of st) {
    for (let i = 0; i < ring.length; i++) { const x = ring[i]; pos.push(...pt(S.s, S.off + naca(x, S.t) * S.c, S.le + x * S.c)); }
    for (let i = ring.length - 1; i >= 0; i--) { const x = ring[i]; pos.push(...pt(S.s, S.off - naca(x, S.t) * S.c, S.le + x * S.c)); }
  }
  for (let j = 0; j < st.length - 1; j++) for (let i = 0; i < P; i++) {
    const a = j * P + i, b = j * P + (i + 1) % P, c = a + P, d = b + P;
    idx.push(a, c, b, b, c, d);
  }
  // Endkappen
  const cap = (j, flip) => {
    const base = pos.length / 3;
    let cx = 0, cy = 0, cz = 0;
    for (let i = 0; i < P; i++) { cx += pos[(j * P + i) * 3]; cy += pos[(j * P + i) * 3 + 1]; cz += pos[(j * P + i) * 3 + 2]; }
    pos.push(cx / P, cy / P, cz / P);
    for (let i = 0; i < P; i++) { const a = j * P + i, b = j * P + (i + 1) % P; flip ? idx.push(base, b, a) : idx.push(base, a, b); }
  };
  cap(0, false); cap(st.length - 1, true);
  const flipAll = vertical ? mirror : mirror;
  if (flipAll) for (let i = 0; i < idx.length; i += 3) { const t = idx[i + 1]; idx[i + 1] = idx[i + 2]; idx[i + 2] = t; }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

function interpStation(st, s) {
  for (let i = 0; i < st.length - 1; i++) {
    const a = st[i], b = st[i + 1];
    if (s >= a.s - 1e-6 && s <= b.s + 1e-6) {
      const f = (s - a.s) / (b.s - a.s || 1);
      return { s, le: lerp(a.le, b.le, f), off: lerp(a.off, b.off, f), c: lerp(a.c, b.c, f), t: lerp(a.t, b.t, f) };
    }
  }
  return { ...st[st.length - 1], s };
}
function subStations(st, s0, s1) {
  const out = [interpStation(st, s0)];
  for (const S of st) if (S.s > s0 + 1e-3 && S.s < s1 - 1e-3) out.push(S);
  out.push(interpStation(st, s1));
  return out;
}

/** Ruderfläche als drehbare Gruppe an der Scharnierlinie. ref: 'down' oder 'right' – Richtung für positiven Ausschlag */
function controlSurface(parent, st, s0, s1, hinge, material, opts = {}) {
  const sub = subStations(st, s0, s1);
  const geo = surfaceGeo(sub, { ...opts, x0: hinge, x1: 1, ns: 6 });
  const A = sub[0], B = sub[sub.length - 1];
  const P = (S) => {
    if (!opts.vertical) return new THREE.Vector3(opts.mirror ? -S.s : S.s, S.off, S.le + hinge * S.c);
    const cy = Math.cos(opts.cant || 0), sx = Math.sin(opts.cant || 0);
    return new THREE.Vector3((S.off + S.s * sx) * (opts.mirror ? -1 : 1), S.s * cy, S.le + hinge * S.c);
  };
  const pa = P(A), pb = P(B);
  const axis = pb.clone().sub(pa).normalize();
  const pivot = new THREE.Group();
  pivot.position.copy(pa);
  pivot.quaternion.setFromUnitVectors(new THREE.Vector3(1, 0, 0), axis);
  pivot.updateMatrix();
  geo.applyMatrix4(pivot.matrix.clone().invert());
  const mesh = new THREE.Mesh(geo, material);
  mesh.castShadow = true;
  pivot.add(mesh);
  parent.add(pivot);
  // Vorzeichen bestimmen
  const te = new THREE.Vector3(0, 0, 1);
  const dTe = te.clone().cross(axis).multiplyScalar(-1); // Bewegung der Hinterkante bei +Drehung ≈ axis × te
  const mv = axis.clone().cross(te);
  const refDir = opts.ref === 'right' ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, -1, 0);
  const sgn = mv.dot(refDir) >= 0 ? 1 : -1;
  void dTe;
  return { pivot, base: pivot.quaternion.clone(), sgn, axisX: new THREE.Vector3(1, 0, 0), set(angle) { _qa.setFromAxisAngle(this.axisX, angle * this.sgn); this.pivot.quaternion.copy(this.base).multiply(_qa); } };
}
const _qa = new THREE.Quaternion();

function nacelleGeo(r, len, { lip = 0.92, exhaust = 0.6 } = {}) {
  const pts = [];
  // Profil von hinten (h=0) nach vorn (h=len)
  pts.push(new THREE.Vector2(r * exhaust * 0.55, -0.15 * len));
  pts.push(new THREE.Vector2(r * exhaust, 0));
  pts.push(new THREE.Vector2(r * 0.95, len * 0.35));
  pts.push(new THREE.Vector2(r, len * 0.7));
  pts.push(new THREE.Vector2(r * 0.98, len * 0.92));
  pts.push(new THREE.Vector2(r * lip, len));
  pts.push(new THREE.Vector2(r * lip * 0.92, len * 0.97));
  const g = new THREE.LatheGeometry(pts, 28);
  g.rotateX(-Math.PI / 2);
  return g;
}

let fanTex = null;
function getFanTexture() {
  if (fanTex) return fanTex;
  const c = makeCanvas(256, 256), ctx = c.getContext('2d');
  ctx.fillStyle = '#0d0e10'; ctx.fillRect(0, 0, 256, 256);
  ctx.translate(128, 128);
  for (let i = 0; i < 22; i++) {
    ctx.rotate(Math.PI * 2 / 22);
    const g = ctx.createLinearGradient(0, 0, 120, 0);
    g.addColorStop(0, '#5a5f66'); g.addColorStop(1, '#2b2e33');
    ctx.fillStyle = g;
    ctx.beginPath(); ctx.moveTo(18, -4); ctx.quadraticCurveTo(70, -16, 124, -6); ctx.lineTo(124, 5); ctx.quadraticCurveTo(70, 2, 18, 6); ctx.fill();
  }
  ctx.fillStyle = '#c9ccd0'; ctx.beginPath(); ctx.arc(0, 0, 22, 0, 6.29); ctx.fill();
  ctx.fillStyle = '#222'; ctx.beginPath(); ctx.moveTo(0, 0); ctx.arc(0, 0, 22, 0, 0.6); ctx.fill();
  fanTex = canvasTexture(c);
  return fanTex;
}

function makeEngine(r, len, mat, { fan = true, ab = false } = {}) {
  const g = new THREE.Group();
  const nac = new THREE.Mesh(nacelleGeo(r, len), mat);
  nac.castShadow = true;
  g.add(nac);
  let fanMesh = null;
  if (fan) {
    fanMesh = new THREE.Mesh(new THREE.CircleGeometry(r * 0.86, 28), M('fan', { map: getFanTexture(), roughness: 0.5, metalness: 0.6 }));
    fanMesh.position.z = -len * 0.9;
    fanMesh.rotation.y = Math.PI;
    g.add(fanMesh);
    const spin = new THREE.Mesh(new THREE.ConeGeometry(r * 0.25, r * 0.5, 16), mats.metal());
    spin.rotation.x = -Math.PI / 2; spin.position.z = -len * 0.9 - r * 0.2;
    g.add(spin);
  }
  const noz = new THREE.Mesh(new THREE.CylinderGeometry(r * 0.38, r * 0.5, len * 0.25, 18, 1, true), mats.nozzle());
  noz.rotation.x = Math.PI / 2; noz.position.z = len * 0.05;
  g.add(noz);
  return { group: g, fan: fanMesh, exhaust: new THREE.Vector3(0, 0, len * 0.2) };
}

function makeProp(r, blades, mat) {
  const g = new THREE.Group();
  const hub = new THREE.Mesh(new THREE.ConeGeometry(r * 0.16, r * 0.45, 16), mats.metal());
  hub.rotation.x = -Math.PI / 2; g.add(hub);
  const bladeGeo = new THREE.BoxGeometry(r * 0.13, r, r * 0.03);
  bladeGeo.translate(0, r / 2, 0);
  for (let i = 0; i < blades; i++) {
    const b = new THREE.Mesh(bladeGeo, mat);
    b.rotation.z = i / blades * Math.PI * 2;
    b.rotation.y = 0.35;
    g.add(b);
  }
  const disc = new THREE.Mesh(new THREE.CircleGeometry(r, 32), M('propdisc', { color: 0x222222, transparent: true, opacity: 0.12, depthWrite: false, side: THREE.DoubleSide }));
  disc.visible = false;
  g.add(disc);
  return { group: g, disc };
}

/** Fahrwerksbein; Rad unten bei y = -len */
function gearLeg(len, wheelR, nWheels, { bogie = false, track = 0.9, rows = 1 } = {}) {
  const g = new THREE.Group();
  const strut = new THREE.Mesh(new THREE.CylinderGeometry(wheelR * 0.22, wheelR * 0.28, len - wheelR, 10), mats.gearM());
  strut.position.y = -(len - wheelR) / 2; g.add(strut);
  const wheelGeo = new THREE.CylinderGeometry(wheelR, wheelR, wheelR * 0.7, 18);
  wheelGeo.rotateZ(Math.PI / 2);
  const hubGeo = new THREE.CylinderGeometry(wheelR * 0.55, wheelR * 0.55, wheelR * 0.72, 12);
  hubGeo.rotateZ(Math.PI / 2);
  const perRow = Math.max(1, Math.round(nWheels / rows));
  for (let rI = 0; rI < rows; rI++) {
    const zr = rows > 1 ? (rI - (rows - 1) / 2) * wheelR * 2.3 : 0;
    for (let w = 0; w < perRow; w++) {
      const xw = perRow > 1 ? (w - (perRow - 1) / 2) * wheelR * track * 1.1 : 0;
      const wh = new THREE.Mesh(wheelGeo, mats.tire()); wh.position.set(xw, -len + wheelR, zr); wh.castShadow = true; g.add(wh);
      const hb = new THREE.Mesh(hubGeo, mats.gearM()); hb.position.copy(wh.position); g.add(hb);
    }
  }
  if (bogie && rows > 1) {
    const bb = new THREE.Mesh(new THREE.BoxGeometry(wheelR * 0.3, wheelR * 0.3, wheelR * 2.3 * (rows - 1) + wheelR), mats.gearM());
    bb.position.y = -len + wheelR; g.add(bb);
  }
  return g;
}

// ------------------------------------------------------------------ Lackierung (Rumpftextur)
const liveryCache = new Map();
function liveryTexture(key, { L, body = '#f4f6f8', belly = '#d9dde2', cheat = '#1d4f91', cheat2 = null, windows = [0.22], cockpit = true, text = 'EUROFLIGHT', textColor = '#1d4f91', military = false, beluga = false, doors = true }) {
  if (liveryCache.has(key)) return liveryCache.get(key);
  const W = 2048, H = 512;
  const c = makeCanvas(W, H), ctx = c.getContext('2d');
  // v (Canvas-y): 0 oben, 0.25 rechts, 0.5 unten, 0.75 links
  ctx.fillStyle = body; ctx.fillRect(0, 0, W, H);
  if (military) {
    // Tarnflecken
    for (let i = 0; i < 260; i++) {
      ctx.fillStyle = `rgba(${60 + Math.random() * 30},${66 + Math.random() * 30},${74 + Math.random() * 30},0.08)`;
      ctx.beginPath(); ctx.ellipse(Math.random() * W, Math.random() * H, 30 + Math.random() * 90, 15 + Math.random() * 40, Math.random() * 3, 0, 6.29); ctx.fill();
    }
  } else {
    ctx.fillStyle = belly; ctx.fillRect(0, H * 0.4, W, H * 0.2);
    if (cheat) {
      ctx.fillStyle = cheat;
      ctx.fillRect(W * 0.06, H * 0.31, W * 0.9, H * 0.025); ctx.fillRect(W * 0.06, H * 0.665, W * 0.9, H * 0.025);
      if (cheat2) { ctx.fillStyle = cheat2; ctx.fillRect(W * 0.06, H * 0.34, W * 0.9, H * 0.01); ctx.fillRect(W * 0.06, H * 0.65, W * 0.9, H * 0.01); }
    }
    // Fensterreihen (beide Seiten)
    const wpx = Math.max(3, Math.round(W / L * 0.28)), hpx = Math.round(H * 0.022);
    for (const wv of windows) {
      for (const side of [1, -1]) {
        const y = side > 0 ? H * wv : H * (1 - wv);
        for (let x = W * 0.09; x < W * 0.84; x += W / L * 0.53) {
          if (doors && Math.abs((x / W) * 7 % 1 - 0.5) < 0.012) continue;
          ctx.fillStyle = '#1b2430';
          ctx.fillRect(x, y - hpx / 2, wpx, hpx);
        }
      }
    }
    // Türen
    if (doors) {
      ctx.strokeStyle = 'rgba(80,90,100,0.7)'; ctx.lineWidth = 2;
      for (let k = 1; k < 7; k++) {
        const x = W * k / 7;
        if (x < W * 0.08 || x > W * 0.86) continue;
        for (const side of [1, -1]) { const y = side > 0 ? H * windows[0] : H * (1 - windows[0]); ctx.strokeRect(x - 6, y - hpx * 2, 12, hpx * 4.2); }
      }
    }
    // Schriftzug
    if (text) {
      ctx.font = `bold ${Math.round(H * 0.05)}px Arial, sans-serif`;
      ctx.fillStyle = textColor; ctx.textBaseline = 'middle';
      const tx = W * 0.24, yR = H * (windows[windows.length - 1] - 0.06), yL = H * (1 - windows[windows.length - 1] + 0.06);
      ctx.save(); ctx.translate(tx + ctx.measureText(text).width, yR); ctx.scale(-1, 1); ctx.fillText(text, 0, 0); ctx.restore();
      ctx.save(); ctx.translate(tx, yL); ctx.scale(1, -1); ctx.fillText(text, 0, 0); ctx.restore();
    }
  }
  if (beluga) {
    // freundliches Gesicht an der Nase
    for (const side of [1, -1]) {
      const yEye = side > 0 ? H * 0.12 : H * 0.88;
      ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.ellipse(W * 0.075, yEye, 26, 34, 0, 0, 6.29); ctx.fill();
      ctx.fillStyle = '#1d2a4a'; ctx.beginPath(); ctx.ellipse(W * 0.072, yEye, 14, 18, 0, 0, 6.29); ctx.fill();
      ctx.strokeStyle = '#1d4f91'; ctx.lineWidth = 7; ctx.beginPath();
      const ys = side > 0 ? H * 0.28 : H * 0.72;
      ctx.arc(W * 0.03, ys, 40, side > 0 ? -0.9 : 0.9 - 0.0, side > 0 ? 0.9 : -0.9, side < 0); ctx.stroke();
    }
  }
  if (cockpit) {
    // Cockpitfenster (oben vorn, um v=0 bzw. 1)
    ctx.fillStyle = '#0c141c';
    const x0 = W * 0.022, x1 = W * 0.047;
    for (const [ya, yb] of [[0, 0.12], [0.88, 1]]) {
      ctx.beginPath(); ctx.moveTo(x0, H * ya); ctx.lineTo(x1, H * ya); ctx.lineTo(x1 + 6, H * yb); ctx.lineTo(x0 + 10, H * yb); ctx.closePath(); ctx.fill();
    }
    ctx.fillStyle = body;
    for (const y of [0.02, 0.06, 0.94, 0.98]) ctx.fillRect(x0, H * y, x1 - x0 + 8, 3);
  }
  const t = canvasTexture(c, { flipY: false, aniso: 8 });
  liveryCache.set(key, t);
  return t;
}

// ------------------------------------------------------------------ Flugzeug-Basisklasse
class AircraftModel {
  constructor(spec) {
    this.spec = spec;
    this.root = new THREE.Group();
    this.root.name = spec.id;
    this.ailerons = []; this.elevators = []; this.rudders = []; this.flaps = []; this.spoilers = [];
    this.gears = []; this.props = []; this.fans = []; this.flames = []; this.hideInCockpit = [];
    this.exhausts = []; this.lightDefs = []; this.droop = null;
    this.eye = new THREE.Vector3(0, 1, -10);
    this.cabin = { pos: new THREE.Vector3(5, 1, 0), look: new THREE.Vector3(15, 0, 5) };
    this.length = 30;
  }
  add(mesh, hide = false) { mesh.castShadow = true; mesh.receiveShadow = true; this.root.add(mesh); if (hide) this.hideInCockpit.push(mesh); return mesh; }
  light(type, x, y, z) { this.lightDefs.push({ type, p: new THREE.Vector3(x, y, z) }); }

  finalize() {
    // Lichtpunkte (Navigation, Blitz, Beacon, Landescheinwerfer)
    const n = this.lightDefs.length;
    const pos = new Float32Array(n * 3), col = new Float32Array(n * 3), sz = new Float32Array(n);
    this.lightDefs.forEach((l, i) => {
      pos.set([l.p.x, l.p.y, l.p.z], i * 3);
      const c = l.type === 'red' ? [1, 0.1, 0.08] : l.type === 'green' ? [0.1, 1, 0.25] : l.type === 'beacon' ? [1, 0.1, 0.05] : [1, 1, 1];
      col.set(c, i * 3);
      sz[i] = 1;
    });
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
    this.lightSize = new THREE.BufferAttribute(sz, 1);
    geo.setAttribute('psize', this.lightSize);
    const m = makeLightPointsMaterial({ size: 1.2, minPx: 2, maxPx: 22 });
    m.defines = { USE_PSIZE: '' };
    this.lightPoints = new THREE.Points(geo, m);
    this.lightPoints.frustumCulled = false;
    this.root.add(this.lightPoints);
    this.root.traverse(o => { if (o.isMesh && !o.material.transparent) { o.castShadow = true; } });
  }

  /** Animation: Ruder, Klappen, Fahrwerk, Propeller, Lichter */
  update(dt, fm, t, opts = {}) {
    const c = fm.ctrl;
    const ail = c.roll * 18 * DEG, ele = -c.pitch * 20 * DEG, rud = c.yaw * 22 * DEG;
    for (const a of this.ailerons) a.set(a.left ? ail : -ail);
    for (const e of this.elevators) e.set((e.inv ? -1 : 1) * (e.stab ? ele * 0.6 : ele));
    for (const r of this.rudders) r.set(rud);
    const flapA = (fm.flapPos <= 1 ? fm.flapPos * 15 : 15 + (fm.flapPos - 1) * 15) * DEG * 1.1;
    for (const f of this.flaps) f.set(flapA);
    for (const s of this.spoilers) s.set(-fm.spoilerPos * 45 * DEG);
    // Fahrwerk
    const gp = fm.gearPos;
    for (const g of this.gears) {
      g.group.visible = gp > 0.02;
      if (g.fold === 'fwd') g.group.rotation.x = (1 - gp) * 1.6;
      else if (g.fold === 'aft') g.group.rotation.x = -(1 - gp) * 1.6;
      else if (g.fold === 'in') g.group.rotation.z = -(g.side || 1) * (1 - gp) * 1.55;
    }
    if (this.droop) this.droop.rotation.x = (fm.gearPos > 0.5 && fm.ias < 280 ? -12.5 : 0) * DEG * 0.5 + this.droop.rotation.x * 0.5;
    // Triebwerke
    const rpm = fm.engine;
    for (const p of this.props) {
      p.group.rotation.z += dt * (8 + rpm * 160) * (p.dir || 1);
      p.disc.visible = rpm > 0.3;
    }
    for (const f of this.fans) f.rotation.z += dt * (5 + rpm * 90);
    const ab = fm.abLevel;
    const fl = getFlameMaterial();
    fl.uniforms.uTime.value = t; fl.uniforms.uPower.value = ab;
    for (const f of this.flames) f.visible = ab > 0.03;
    // Lichter: Navigation dauerhaft, Strobe 2×/s Doppelblitz, Beacon 1/s
    const strobe = (t % 1.2) < 0.06 || ((t % 1.2) > 0.14 && (t % 1.2) < 0.2);
    const beacon = (t % 1.0) < 0.12;
    this.lightDefs.forEach((l, i) => {
      let s = 1;
      if (l.type === 'strobe') s = strobe ? 2.2 : 0;
      else if (l.type === 'beacon') s = beacon ? 1.5 : 0;
      else if (l.type === 'landing') s = opts.landingLights ? 3 : 0;
      this.lightSize.array[i] = s;
    });
    this.lightSize.needsUpdate = true;
  }

  setCockpitMode(on) { for (const m of this.hideInCockpit) m.visible = !on; }
}

// ------------------------------------------------------------------ Verkehrsflugzeuge
function buildAirliner(spec, cfg) {
  const A = new AircraftModel(spec);
  const L = cfg.L, R = cfg.R, Ry = cfg.Ry || R;
  A.length = L;
  const bodyMat = new THREE.MeshStandardMaterial({ map: liveryTexture(spec.id, { L, ...cfg.livery }), roughness: 0.32, metalness: 0.15 });
  aircraftMaterials.add(bodyMat);
  const nl = cfg.noseLen, tl = cfg.tailLen;
  const prof = cfg.prof || ((t) => {
    const z = t * L;
    let w = R, h = Ry, y = 0;
    if (z < nl) { const f = z / nl; const e = Math.sqrt(1 - Math.pow(1 - f, 2.2)); w = R * e; h = Ry * e; y = -Ry * 0.12 * (1 - f); }
    else if (z > L - tl) { const f = (z - (L - tl)) / tl; w = R * (1 - f * 0.88); h = Ry * (1 - f * 0.82); y = Ry * (cfg.upsweep ?? 0.55) * f; }
    if (cfg.hump) { const hz = cfg.hump; if (z > nl * 0.4 && z < hz.end) { const f = z < hz.start ? (z - nl * 0.4) / (hz.start - nl * 0.4) : z > hz.end - hz.fade ? (hz.end - z) / hz.fade : 1; const k = Math.sin(clamp(f, 0, 1) * Math.PI / 2); h += hz.h * k * 0.5; y += hz.h * k * 0.5; } }
    if (cfg.bubble) { const b = cfg.bubble; if (z > b.start && z < L - tl * 0.25) { const f = clamp((z - b.start) / b.ramp, 0, 1); const f2 = clamp((L - tl * 0.25 - z) / b.rampEnd, 0, 1); const k = Math.sin(Math.min(f, f2) * Math.PI / 2); w = lerp(w, b.w, k); h = lerp(h, b.h, k); y = lerp(y, b.y, k); } }
    return { w: Math.max(w, 0.02), h: Math.max(h, 0.02), y };
  });
  const fus = new THREE.Mesh(fuselageGeo(L, prof, 32, 72), bodyMat);
  A.add(fus, true);

  // Flügel
  const wg = cfg.wing;
  const tan = Math.tan(wg.sweep * DEG);
  const wst = [];
  const dih = Math.tan((wg.dihedral || 0) * DEG);
  const sRoot = R * 0.6;
  wst.push({ s: sRoot, le: wg.z, off: wg.y, c: wg.root, t: wg.t });
  if (wg.kink) { const sk = wg.kink.s; wst.push({ s: sk, le: wg.z + (sk - sRoot) * tan, off: wg.y + (sk - sRoot) * dih, c: wg.kink.c, t: wg.t * 0.85 }); }
  wst.push({ s: wg.half, le: wg.z + (wg.half - sRoot) * tan, off: wg.y + (wg.half - sRoot) * dih, c: wg.tip, t: wg.t * 0.7 });
  const wingMat = cfg.wingMat || mats.white();
  const hinge = 0.72;
  for (const mirror of [false, true]) {
    A.add(new THREE.Mesh(surfaceGeo(wst, { mirror, x1: hinge }), wingMat));
    const inner = wst[0].s, outer = wg.half;
    const span = outer - inner;
    const flapEnd = inner + span * (wg.flapEnd || 0.62);
    const ailEnd = outer - span * 0.04;
    // feste Hinterkante (nahe Rumpf/zwischen Klappe und Querruder)
    const f1 = controlSurface(A.root, wst, inner, flapEnd, hinge, wingMat, { mirror, ref: 'down' });
    A.flaps.push(f1);
    const a1 = controlSurface(A.root, wst, flapEnd, ailEnd, hinge, wingMat, { mirror, ref: 'down' });
    a1.left = mirror; A.ailerons.push(a1);
    A.root.add(new THREE.Mesh(surfaceGeo(subStations(wst, ailEnd, outer), { mirror, x0: hinge, ns: 4 }), wingMat));
    // Störklappen (Spoiler) auf der Oberseite
    const sp = controlSurface(A.root, wst.map(s => ({ ...s, off: s.off + naca(0.6, s.t) * s.c * 0.9, t: 0.01 })), inner + span * 0.15, flapEnd, 0.55, mats.grey(), { mirror, ref: 'down' });
    sp.pivot.children[0].scale.set(1, 1, 0.75);
    A.spoilers.push(sp);
    // Winglet / Sharklet
    if (wg.winglet) {
      const tip = wst[wst.length - 1];
      const ws = [{ s: 0, le: tip.le, off: tip.c * 0.05, c: tip.c * 0.95, t: 0.08 }, { s: wg.winglet, le: tip.le + wg.winglet * 0.9, off: 0, c: tip.c * 0.4, t: 0.08 }];
      const wl = new THREE.Mesh(surfaceGeo(ws, { vertical: true, mirror, cant: 0.25 }), cfg.tailMat || wingMat);
      wl.position.set((mirror ? -1 : 1) * (tip.s - 0.05), tip.off, 0);
      A.add(wl);
    }
    const tipS = wst[wst.length - 1];
    A.light(mirror ? 'red' : 'green', (mirror ? -1 : 1) * (tipS.s + 0.1), tipS.off + 0.1, tipS.le + 0.3);
    A.light('strobe', (mirror ? -1 : 1) * (tipS.s + 0.12), tipS.off + 0.1, tipS.le + tipS.c * 0.9);
  }

  // Höhenleitwerk
  const ht = cfg.htail;
  const htan = Math.tan(ht.sweep * DEG);
  const hst = [{ s: ht.s0 ?? R * 0.35, le: ht.z, off: ht.y, c: ht.root, t: 0.1 }, { s: ht.half, le: ht.z + (ht.half - (ht.s0 ?? R * 0.35)) * htan, off: ht.y + (ht.dihedral || 0) * ht.half, c: ht.tip, t: 0.09 }];
  const tailMat = cfg.tailMat || colorMat(0x1d4f91, 0.35, 0.1);
  const htGroup = new THREE.Group();
  A.root.add(htGroup);
  for (const mirror of [false, true]) {
    htGroup.add(new THREE.Mesh(surfaceGeo(hst, { mirror, x1: 0.7 }), cfg.htMat || mats.white()));
    const e = controlSurface(htGroup, hst, hst[0].s, ht.half, 0.7, cfg.htMat || mats.white(), { mirror, ref: 'down' });
    A.elevators.push(e);
    if (cfg.endplates) {
      const tip = hst[1];
      const ep = new THREE.Mesh(surfaceGeo([{ s: -2.2, le: tip.le - 0.5, off: 0, c: tip.c * 1.3, t: 0.08 }, { s: 4.5, le: tip.le + 1.2, off: 0, c: tip.c * 0.8, t: 0.08 }], { vertical: true }), tailMat);
      ep.position.set((mirror ? -1 : 1) * tip.s, tip.off, 0);
      htGroup.add(ep);
    }
  }
  // Seitenleitwerk(e)
  const vt = cfg.vtail;
  const vtan = Math.tan(vt.sweep * DEG);
  const fins = cfg.twinTail ? [ht.half * 0.98, -ht.half * 0.98] : [0];
  for (const fx of fins) {
    const base = cfg.twinTail ? ht.y - vt.h * 0.35 : vt.y;
    const vst = [{ s: 0, le: vt.z, off: 0, c: vt.root, t: 0.1 }, { s: vt.h, le: vt.z + vt.h * vtan, off: 0, c: vt.tip, t: 0.09 }];
    const fin = new THREE.Group();
    fin.position.set(fx, base, 0);
    fin.add(new THREE.Mesh(surfaceGeo(vst, { vertical: true, x1: 0.7 }), tailMat));
    A.rudders.push(controlSurface(fin, vst, 0, vt.h * 0.97, 0.7, tailMat, { vertical: true, ref: 'right' }));
    A.root.add(fin);
    if (cfg.tTail) { htGroup.position.set(0, base + vt.h * 0.96 - ht.y, (vt.z + vt.h * vtan) - ht.z + vt.tip * 0.15); }
    A.light('strobe', fx, base + vt.h * 0.2, vt.z + vt.root + 0.4);
  }
  A.light('strobe', 0, Ry * 0.3, L / 2 + 0.2);
  A.light('beacon', 0, Ry + (cfg.hump ? cfg.hump.h : 0) + (cfg.bubble ? cfg.bubble.h * 0.7 : 0) + 0.15, 0);
  A.light('beacon', 0, -Ry - 0.15, 2);

  // Triebwerke
  const engMat = cfg.engMat || mats.white();
  for (const e of cfg.engines || []) {
    for (const mirror of [false, true]) {
      const S = interpStation(wst, e.s);
      const x = (mirror ? -1 : 1) * e.s;
      if (e.type === 'prop') {
        const nac = new THREE.Mesh(nacelleGeo(e.r, e.len, { lip: 0.6, exhaust: 0.5 }), engMat);
        nac.position.set(x, S.off + (e.dy ?? -e.r * 0.4), S.le - e.len * 0.55);
        A.add(nac);
        const pr = makeProp(e.prop, e.blades || 8, mats.dark());
        pr.group.position.set(x, nac.position.y, nac.position.z - e.len * 0.85);
        pr.dir = mirror ? -1 : 1;
        A.root.add(pr.group); A.props.push(pr);
        A.exhausts.push(new THREE.Vector3(x, nac.position.y, nac.position.z + e.len * 0.1));
      } else {
        const en = makeEngine(e.r, e.len, engMat);
        const ey = S.off - e.r - (e.drop ?? 0.35);
        const ez = S.le - e.len * (e.fwd ?? 0.55);
        en.group.position.set(x, ey, ez);
        A.add(en.group);
        if (en.fan) A.fans.push(en.fan);
        // Pylon
        const py = new THREE.Mesh(new THREE.BoxGeometry(e.r * 0.25, (S.off - ey) * 0.9, e.len * 0.75), engMat);
        py.position.set(x, (S.off + ey) / 2 + e.r * 0.3, ez + e.len * 0.1);
        A.add(py);
        A.exhausts.push(new THREE.Vector3(x, ey, ez + e.len * 0.3));
      }
    }
  }
  for (const e of cfg.rearEngines || []) {
    for (const mirror of [false, true]) {
      const en = makeEngine(e.r, e.len, engMat);
      const x = (mirror ? -1 : 1) * e.x;
      en.group.position.set(x, e.y, e.z);
      A.add(en.group);
      if (en.fan) A.fans.push(en.fan);
      const py = new THREE.Mesh(new THREE.BoxGeometry(Math.abs(e.x) - R * 0.7, e.r * 0.3, e.len * 0.5), engMat);
      py.position.set((mirror ? -1 : 1) * (Math.abs(e.x) + R * 0.7) / 2, e.y, e.z + e.len * 0.1);
      A.add(py);
      A.exhausts.push(new THREE.Vector3(x, e.y, e.z + e.len * 0.3));
    }
  }
  if (cfg.strut) {
    for (const mirror of [false, true]) {
      const sx = (mirror ? -1 : 1) * cfg.strut.s;
      const S = interpStation(wst, cfg.strut.s);
      const from = new THREE.Vector3((mirror ? -1 : 1) * R * 0.9, -Ry * 0.6, S.le + S.c * 0.3);
      const to = new THREE.Vector3(sx, S.off - 0.05, S.le + S.c * 0.3);
      const len = from.distanceTo(to);
      const st = new THREE.Mesh(new THREE.BoxGeometry(0.06, len, 0.18), wingMat);
      st.position.copy(from).add(to).multiplyScalar(0.5);
      st.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), to.clone().sub(from).normalize());
      A.add(st);
    }
  }

  // Fahrwerk
  const gh = spec.gearH;
  const gcfg = cfg.gear;
  const ng = gearLeg(gh - Ry * 0.75 + 0.2, gcfg.noseWheel, 2, { track: 1.1 });
  ng.position.set(0, -Ry * 0.75 + 0.2, gcfg.noseZ);
  A.root.add(ng); A.gears.push({ group: ng, fold: gcfg.fixed ? null : 'fwd' });
  for (const m of gcfg.mains) {
    for (const mirror of [false, true]) {
      if (m.center && mirror) continue;
      const topY = m.topY ?? -Ry * 0.6;
      const leg = gearLeg(gh + topY, m.wheelR, m.wheels, { bogie: m.rows > 1, rows: m.rows || 1, track: m.track || 1.0 });
      leg.position.set(m.center ? 0 : (mirror ? -1 : 1) * m.x, topY, m.z);
      A.root.add(leg); A.gears.push({ group: leg, fold: gcfg.fixed ? null : (m.fold || 'in'), side: mirror ? -1 : 1 });
    }
  }
  if (gcfg.fairing) {
    for (const mirror of [false, true]) {
      const f = new THREE.Mesh(new THREE.CapsuleGeometry(gcfg.fairing.r, gcfg.fairing.len, 6, 14), cfg.wingMat || mats.white());
      f.rotation.x = Math.PI / 2;
      f.position.set((mirror ? -1 : 1) * gcfg.fairing.x, gcfg.fairing.y, gcfg.fairing.z);
      A.add(f, false);
    }
  }
  A.light('landing', 0, -Ry * 0.6, gcfg.noseZ);
  A.eye.set(cfg.eye[0], cfg.eye[1], cfg.eye[2]);
  // Kabinenfenster: knapp außerhalb der Rumpfwand über der Flügelhinterkante, Blick Richtung Flügelspitze
  const wy = wg.y, above = wy > 0;
  A.cabin.pos.set(R * 1.04, above ? wy - Ry * 0.55 : Ry * 0.28, wg.z + wg.root * (above ? 0.15 : 0.95));
  const ls = wg.half * 0.62;
  A.cabin.look.set(ls, above ? wy - 1.5 : wy + 0.4, wg.z + ls * tan + wg.tip * 0.5);
  A.finalize();
  return A;
}

// ------------------------------------------------------------------ Kampfjets und Sonderformen
function fighterBody(A, L, prof, mat, hide = true) {
  const g = fuselageGeo(L, prof, 24, 48, 2.6);
  const m = new THREE.Mesh(g, mat);
  A.add(m, hide);
  return m;
}
function canopy(A, z, y, len, w, h) {
  const g = new THREE.SphereGeometry(1, 24, 12, 0, Math.PI * 2, 0, Math.PI / 2);
  const m = new THREE.Mesh(g, mats.canopy());
  m.scale.set(w, h, len);
  m.position.set(0, y, z);
  A.add(m, true);
  const frame = new THREE.Mesh(new THREE.TorusGeometry(1, 0.035, 6, 24, Math.PI), mats.dark());
  frame.scale.set(w, h, 1); frame.position.set(0, y, z + len * 0.15); frame.rotation.y = 0;
  A.add(frame, true);
}
function nozzle(A, x, y, z, r, len, abLen) {
  const n = new THREE.Mesh(new THREE.CylinderGeometry(r * 0.88, r, len, 20, 1, true), mats.nozzle());
  n.rotation.x = Math.PI / 2; n.position.set(x, y, z);
  A.add(n);
  const inner = new THREE.Mesh(new THREE.CircleGeometry(r * 0.85, 20), M('nozzleIn', { color: 0x1a1210, emissive: 0x401808, roughness: 0.8 }));
  inner.position.set(x, y, z - len * 0.2); inner.rotation.y = Math.PI;
  A.add(inner);
  if (abLen) {
    const fg = new THREE.CylinderGeometry(r * 0.15, r * 0.82, abLen, 20, 8, true);
    fg.translate(0, -abLen / 2, 0);
    // uv.y: 1 an der Düse
    const fl = new THREE.Mesh(fg, getFlameMaterial());
    fl.rotation.x = -Math.PI / 2; fl.position.set(x, y, z + len / 2);
    fl.visible = false; fl.renderOrder = 7; fl.castShadow = false;
    A.root.add(fl); A.flames.push(fl);
  }
  A.exhausts.push(new THREE.Vector3(x, y, z + len / 2));
}

function buildFighter(spec, cfg) {
  const A = new AircraftModel(spec);
  const L = cfg.L; A.length = L;
  const body = cfg.bodyMat || colorMat(0x7d858e, 0.55, 0.2);
  const dark = colorMat(0x5d646c, 0.6, 0.2);
  fighterBody(A, L, cfg.prof, body);
  // Lufteinläufe
  for (const it of cfg.intakes) {
    for (const mirror of (it.center ? [false] : [false, true])) {
      const box = new THREE.Mesh(new THREE.BoxGeometry(it.w, it.h, it.len), body);
      box.position.set(it.center ? 0 : (mirror ? -1 : 1) * it.x, it.y, it.z);
      box.rotation.z = it.center ? 0 : (mirror ? -1 : 1) * (it.roll || 0);
      A.add(box);
      const mouth = new THREE.Mesh(new THREE.PlaneGeometry(it.w * 0.85, it.h * 0.8), mats.intake());
      mouth.position.set(box.position.x, it.y, it.z - it.len / 2 - 0.01); mouth.rotation.y = Math.PI;
      A.add(mouth);
    }
  }
  // Flügel
  const wst = cfg.wing;
  for (const mirror of [false, true]) {
    A.add(new THREE.Mesh(surfaceGeo(wst, { mirror, x1: 0.8, ns: 8 }), body));
    const s0 = wst[0].s, s1 = wst[wst.length - 1].s;
    const fl = controlSurface(A.root, wst, s0 + 0.1, s0 + (s1 - s0) * 0.5, 0.8, dark, { mirror, ref: 'down' });
    A.flaps.push(fl);
    const al = controlSurface(A.root, wst, s0 + (s1 - s0) * 0.5, s1 - 0.05, 0.8, dark, { mirror, ref: 'down' });
    al.left = mirror; A.ailerons.push(al);
    const tip = wst[wst.length - 1];
    A.light(mirror ? 'red' : 'green', (mirror ? -1 : 1) * tip.s, tip.off, tip.le + tip.c * 0.4);
    A.light('strobe', (mirror ? -1 : 1) * tip.s, tip.off, tip.le + tip.c * 0.9);
  }
  // Canards
  if (cfg.canard) for (const mirror of [false, true]) {
    const cg = controlSurface(A.root, cfg.canard, cfg.canard[0].s, cfg.canard[1].s, 0.0, body, { mirror, ref: 'down' });
    cg.stab = true; cg.inv = true; A.elevators.push(cg);
  }
  // Höhenleitwerk (Pendelruder)
  if (cfg.stab) for (const mirror of [false, true]) {
    const st = controlSurface(A.root, cfg.stab, cfg.stab[0].s, cfg.stab[1].s, 0.0, body, { mirror, ref: 'down' });
    st.stab = true; A.elevators.push(st);
  }
  // Seitenleitwerke
  for (const f of cfg.fins) {
    const sides = f.x ? [false, true] : [false];
    for (const mirror of sides) {
      const g = new THREE.Group();
      g.position.set(f.x ? (mirror ? -1 : 1) * f.x : 0, f.y, 0);
      const vst = [{ s: 0, le: f.z, off: 0, c: f.root, t: 0.06 }, { s: f.h, le: f.z + f.h * Math.tan(f.sweep * DEG), off: 0, c: f.tip, t: 0.05 }];
      g.add(new THREE.Mesh(surfaceGeo(vst, { vertical: true, mirror, cant: f.cant || 0, x1: 0.72 }), body));
      A.rudders.push(controlSurface(g, vst, 0.1, f.h * 0.95, 0.72, dark, { vertical: true, mirror, cant: f.cant || 0, ref: 'right' }));
      A.root.add(g);
      A.light('strobe', g.position.x, f.y + f.h * 0.95, f.z + f.h * Math.tan(f.sweep * DEG) + f.tip);
    }
  }
  canopy(A, cfg.canopy.z, cfg.canopy.y, cfg.canopy.len, cfg.canopy.w, cfg.canopy.h);
  for (const n of cfg.nozzles) nozzle(A, n.x, n.y, n.z, n.r, n.len, n.ab);
  // Fahrwerk
  const gh = spec.gearH;
  const ng = gearLeg(gh + cfg.gear.noseTop, 0.32, 1);
  ng.position.set(0, cfg.gear.noseTop, cfg.gear.noseZ); A.root.add(ng); A.gears.push({ group: ng, fold: 'fwd' });
  for (const mirror of [false, true]) {
    const mg = gearLeg(gh + cfg.gear.mainTop, 0.42, 1);
    mg.position.set((mirror ? -1 : 1) * cfg.gear.mainX, cfg.gear.mainTop, cfg.gear.mainZ); A.root.add(mg);
    A.gears.push({ group: mg, fold: 'in', side: mirror ? -1 : 1 });
  }
  A.light('beacon', 0, cfg.prof(0.5).h + 0.1, 0);
  A.light('landing', 0, cfg.gear.noseTop, cfg.gear.noseZ);
  A.eye.set(0, cfg.eye[1], cfg.eye[2]);
  A.cabin.pos.set(cfg.cabin[0], cfg.cabin[1], cfg.cabin[2]);
  A.cabin.look.set(cfg.cabinLook[0], cfg.cabinLook[1], cfg.cabinLook[2]);
  A.finalize();
  return A;
}

// ------------------------------------------------------------------ Typdefinitionen
const st = (s, le, off, c, t) => ({ s, le, off, c, t });

const BUILDERS = {
  a380: (spec) => buildAirliner(spec, {
    L: 72.7, R: 3.57, Ry: 4.2, noseLen: 9, tailLen: 16, upsweep: 0.4,
    livery: { windows: [0.205, 0.135], cheat: '#1d4f91', cheat2: '#c8102e', text: 'EUROFLIGHT A380' },
    wing: { half: 39.9, root: 17.5, tip: 4.2, kink: { s: 14, c: 10.5 }, sweep: 33.5, dihedral: 5.5, z: -9, y: -2.6, t: 0.13, winglet: 2.2 },
    htail: { half: 15.2, root: 9, tip: 3.2, sweep: 35, z: 26, y: 0.6 },
    vtail: { h: 13.5, root: 13, tip: 4.5, sweep: 42, z: 22, y: 3.2 },
    engines: [{ s: 15.4, r: 1.55, len: 6.4 }, { s: 25.7, r: 1.5, len: 6.2 }],
    gear: { noseZ: -28, noseWheel: 0.65, mains: [{ x: 5.5, z: 1.5, wheelR: 0.7, wheels: 4, rows: 2 }, { x: 2.0, z: 4.5, wheelR: 0.7, wheels: 6, rows: 3 }] },
    eye: [-0.55, 0.6, -31.2], cabin: [3.0, 1.0, -2.0], cabinLook: [16, -2.5, 6]
  }),
  b748: (spec) => buildAirliner(spec, {
    L: 76.3, R: 3.25, Ry: 3.45, noseLen: 9, tailLen: 15, upsweep: 0.5,
    hump: { start: 9, end: 30, fade: 6, h: 2.6 },
    livery: { windows: [0.21], cheat: '#c8102e', cheat2: '#1d2a4a', text: 'EUROFLIGHT 747-8', textColor: '#1d2a4a' },
    tailMat: colorMat(0x1d2a4a, 0.35, 0.1),
    wing: { half: 34.2, root: 15, tip: 4.0, kink: { s: 12, c: 9.5 }, sweep: 37.5, dihedral: 7, z: -9, y: -2.2, t: 0.12 },
    htail: { half: 11.1, root: 8, tip: 2.8, sweep: 37, z: 28, y: 0.6 },
    vtail: { h: 11.5, root: 12, tip: 4, sweep: 45, z: 24, y: 2.8 },
    engines: [{ s: 12.3, r: 1.45, len: 6.2 }, { s: 21.2, r: 1.4, len: 6.0 }],
    gear: { noseZ: -30, noseWheel: 0.6, mains: [{ x: 5.0, z: 1.5, wheelR: 0.68, wheels: 4, rows: 2 }, { x: 1.8, z: 4.8, wheelR: 0.68, wheels: 4, rows: 2 }] },
    eye: [-0.55, 3.6, -33.0], cabin: [2.9, 0.9, -2.5], cabinLook: [16, -2.5, 6]
  }),
  a350: (spec) => buildAirliner(spec, {
    L: 73.8, R: 2.98, Ry: 3.05, noseLen: 8.5, tailLen: 15, upsweep: 0.5,
    livery: { windows: [0.21], cheat: null, text: 'EUROFLIGHT', textColor: '#0b3d6e' },
    tailMat: colorMat(0x0b3d6e, 0.35, 0.1),
    wing: { half: 32.4, root: 14, tip: 3.0, kink: { s: 11, c: 8.8 }, sweep: 32, dihedral: 6, z: -8, y: -1.9, t: 0.12, winglet: 3.0 },
    htail: { half: 9.8, root: 7, tip: 2.5, sweep: 32, z: 27, y: 0.5 },
    vtail: { h: 10.5, root: 11, tip: 3.8, sweep: 40, z: 23, y: 2.6 },
    engines: [{ s: 9.6, r: 1.65, len: 7.2, fwd: 0.6 }],
    gear: { noseZ: -30, noseWheel: 0.58, mains: [{ x: 5.4, z: 2.5, wheelR: 0.66, wheels: 6, rows: 3 }] },
    eye: [-0.55, 0.65, -32.6], cabin: [2.6, 0.9, -1.5], cabinLook: [16, -2.5, 6]
  }),
  an225: (spec) => buildAirliner(spec, {
    L: 84, R: 3.3, Ry: 3.9, noseLen: 9, tailLen: 18, upsweep: 0.7,
    livery: { windows: [0.17], cheat: '#2b6cb0', cheat2: '#f2c94c', text: 'MRIJA', textColor: '#2b6cb0', doors: false },
    tailMat: colorMat(0xe9edf0, 0.35, 0.1),
    wing: { half: 44.2, root: 14.5, tip: 4.5, kink: { s: 16, c: 9.5 }, sweep: 30, dihedral: -3, z: -10, y: 3.2, t: 0.13 },
    htail: { half: 16.3, root: 8, tip: 5, sweep: 15, z: 33, y: 2.8, s0: 0.3 },
    vtail: { h: 10, root: 8, tip: 4.5, sweep: 30, z: 33.5, y: 2.8 }, twinTail: true,
    engines: [{ s: 8.5, r: 1.2, len: 5.8, drop: 0.2 }, { s: 15, r: 1.2, len: 5.8, drop: 0.2 }, { s: 21.5, r: 1.2, len: 5.8, drop: 0.2 }],
    gear: { noseZ: -32, noseWheel: 0.62, mains: [{ x: 2.6, z: -6, wheelR: 0.62, wheels: 2, rows: 1, topY: -3.2, fold: 'aft' }, { x: 2.6, z: -2, wheelR: 0.62, wheels: 2, topY: -3.2, fold: 'aft' }, { x: 2.6, z: 2, wheelR: 0.62, wheels: 2, topY: -3.2, fold: 'aft' }, { x: 2.6, z: 6, wheelR: 0.62, wheels: 2, topY: -3.2, fold: 'aft' }],
      fairing: { r: 1.0, len: 15, x: 3.2, y: -2.9, z: 0 } },
    eye: [-0.6, 1.2, -36.8], cabin: [3.0, 1.6, -9], cabinLook: [16, 3.0, -2]
  }),
  beluga: (spec) => buildAirliner(spec, {
    L: 63.1, R: 2.82, Ry: 2.82, noseLen: 7, tailLen: 15, upsweep: 0.75,
    bubble: { start: 4.5, ramp: 9, rampEnd: 10, w: 4.1, h: 4.7, y: 2.0 },
    livery: { windows: [], cheat: null, text: 'BELUGA XL', textColor: '#1d4f91', beluga: true, doors: false },
    tailMat: colorMat(0x1d4f91, 0.35, 0.1),
    wing: { half: 30.15, root: 11, tip: 2.6, kink: { s: 10, c: 7 }, sweep: 30, dihedral: 5.5, z: -6.5, y: -1.8, t: 0.12, winglet: 2.0 },
    htail: { half: 10.5, root: 6, tip: 2.5, sweep: 30, z: 24.5, y: 1.2 }, endplates: true,
    vtail: { h: 9.0, root: 9, tip: 4, sweep: 38, z: 21, y: 4.5 },
    engines: [{ s: 9.4, r: 1.45, len: 6.2 }],
    gear: { noseZ: -25.5, noseWheel: 0.55, mains: [{ x: 5.3, z: 2.0, wheelR: 0.62, wheels: 4, rows: 2 }] },
    eye: [-0.5, 0.55, -27.3], cabin: [2.4, 0.4, -3.5], cabinLook: [14, -2.2, 4]
  }),
  g650: (spec) => buildAirliner(spec, {
    L: 30.4, R: 1.3, Ry: 1.35, noseLen: 4.5, tailLen: 8, upsweep: 0.6,
    livery: { windows: [0.22], cheat: '#7a1f2b', cheat2: '#c9a24a', text: 'G650', textColor: '#7a1f2b', doors: false },
    tailMat: colorMat(0xf4f6f8, 0.3, 0.1),
    wing: { half: 15.2, root: 5.6, tip: 1.4, sweep: 36, dihedral: 4, z: -2.5, y: -0.75, t: 0.11, winglet: 1.5 },
    htail: { half: 5.2, root: 2.6, tip: 1.2, sweep: 33, z: 12.0, y: 0.5 }, tTail: true,
    vtail: { h: 4.8, root: 5, tip: 2.8, sweep: 48, z: 9.5, y: 0.9 },
    rearEngines: [{ x: 2.35, y: 0.75, z: 7.2, r: 0.72, len: 4.2 }],
    gear: { noseZ: -11.5, noseWheel: 0.32, mains: [{ x: 2.0, z: 0.8, wheelR: 0.42, wheels: 2, topY: -0.6 }] },
    eye: [-0.42, 0.42, -12.6], cabin: [1.05, 0.25, -1.5], cabinLook: [8, -1.0, 2]
  }),
  c172: (spec) => buildAirliner(spec, {
    L: 8.3, R: 0.56, Ry: 0.72, noseLen: 1.6, tailLen: 4.6, upsweep: 0.35,
    prof: (t) => {
      const z = t * 8.3;
      if (z < 1.4) { const f = z / 1.4; return { w: 0.25 + 0.31 * Math.sqrt(f), h: 0.3 + 0.42 * Math.sqrt(f), y: -0.1 }; }
      if (z < 3.4) return { w: 0.56, h: 0.72, y: 0.0 };
      const f = (z - 3.4) / 4.9; return { w: 0.56 * (1 - f * 0.85), h: 0.72 * (1 - f * 0.72), y: 0.18 * f };
    },
    livery: { windows: [], cheat: '#b22222', cheat2: '#1d2a4a', text: 'D-EUFL', textColor: '#1d2a4a', cockpit: false, doors: false },
    tailMat: colorMat(0xf4f6f8, 0.35, 0.05),
    wing: { half: 5.5, root: 1.62, tip: 1.15, sweep: 0, dihedral: 1.7, z: -1.15, y: 0.78, t: 0.13, flapEnd: 0.5 },
    htail: { half: 1.7, root: 1.2, tip: 0.8, sweep: 8, z: 3.25, y: 0.12, s0: 0.15 },
    vtail: { h: 1.45, root: 1.5, tip: 0.85, sweep: 38, z: 2.85, y: 0.35 },
    engines: [], strut: { s: 2.6 },
    gear: { fixed: true, noseZ: -3.2, noseWheel: 0.19, mains: [{ x: 1.15, z: -0.6, wheelR: 0.24, wheels: 1, topY: -0.55 }] },
    eye: [-0.22, 0.38, -1.0], cabin: [0.3, 0.42, -0.4], cabinLook: [5, 0.75, -1]
  }),
  a400m: (spec) => buildAirliner(spec, {
    L: 45.1, R: 2.6, Ry: 2.75, noseLen: 6.5, tailLen: 14, upsweep: 0.85,
    livery: { military: true, windows: [], cockpit: true, text: '', body: '#7c858c', doors: false },
    wingMat: colorMat(0x7c858c, 0.6, 0.15), tailMat: colorMat(0x7c858c, 0.6, 0.15), htMat: colorMat(0x7c858c, 0.6, 0.15), engMat: colorMat(0x737b82, 0.6, 0.2),
    wing: { half: 21.2, root: 6.2, tip: 2.6, sweep: 14, dihedral: -1.5, z: -3.2, y: 2.35, t: 0.15 },
    htail: { half: 9.7, root: 4.4, tip: 2.3, sweep: 32, z: 20, y: 0.5 }, tTail: true,
    vtail: { h: 8.2, root: 8, tip: 4.2, sweep: 38, z: 14, y: 2.2 },
    engines: [{ s: 7.2, type: 'prop', r: 0.85, len: 6.2, prop: 2.65, blades: 8 }, { s: 13.0, type: 'prop', r: 0.85, len: 6.0, prop: 2.65, blades: 8 }],
    gear: { noseZ: -18, noseWheel: 0.5, mains: [{ x: 2.4, z: -1.5, wheelR: 0.6, wheels: 2, topY: -1.8, fold: 'aft' }, { x: 2.4, z: 1.5, wheelR: 0.6, wheels: 2, topY: -1.8, fold: 'aft' }, { x: 2.4, z: 4.5, wheelR: 0.6, wheels: 2, topY: -1.8, fold: 'aft' }], fairing: { r: 0.95, len: 8, x: 2.6, y: -1.8, z: 1.5 } },
    eye: [-0.55, 1.3, -19.2], cabin: [2.2, 1.6, -3], cabinLook: [12, 2.5, 0]
  }),
  concorde: (spec) => {
    const A = new AircraftModel(spec);
    const L = 61.7; A.length = L;
    const bodyMat = new THREE.MeshStandardMaterial({ map: liveryTexture('concorde', { L, windows: [0.2], cheat: '#1d2a4a', cheat2: '#c8102e', text: 'EUROFLIGHT CONCORDE', textColor: '#1d2a4a' }), roughness: 0.28, metalness: 0.15 });
    aircraftMaterials.add(bodyMat);
    const R = 1.45;
    const prof = (t) => {
      const z = t * L;
      if (z < 13) { const f = z / 13; const e = Math.pow(f, 0.62); return { w: R * e, h: R * 1.05 * e, y: -0.2 * (1 - f) }; }
      if (z > L - 9) { const f = (z - (L - 9)) / 9; return { w: R * (1 - f * 0.9), h: R * 1.05 * (1 - f * 0.85), y: 0.5 * f }; }
      return { w: R, h: R * 1.05, y: 0 };
    };
    // Rumpf ohne Nase, Nase separat (absenkbar)
    const fus = new THREE.Mesh(fuselageGeo(L, prof, 28, 80), bodyMat);
    A.add(fus, true);
    const noseLen = 7.5;
    const ng = fuselageGeo(noseLen, (t) => { const f = t; const e = Math.pow(Math.max(f, 0.001), 0.62) * Math.pow(noseLen / 13, 0.62); return { w: R * e * 1.01, h: R * 1.05 * e * 1.01, y: -0.2 * (1 - f * noseLen / 13) }; }, 20, 20);
    ng.translate(0, 0, noseLen / 2);
    const droop = new THREE.Group();
    droop.position.set(0, -0.35, -L / 2 + noseLen);
    const nm = new THREE.Mesh(ng, colorMat(0xf2f4f6, 0.3, 0.1));
    nm.position.z = -noseLen;
    droop.add(nm);
    A.root.add(droop); A.droop = droop; A.hideInCockpit.push(nm);
    const wst = [st(1.35, -18, -0.9, 33.3, 0.03), st(3, -8, -0.95, 23.5, 0.03), st(6, 0, -0.95, 15.5, 0.03), st(9, 5.2, -0.9, 10.3, 0.028), st(12.8, 11.5, -0.8, 4.1, 0.025)];
    const wm = mats.white();
    for (const mirror of [false, true]) {
      A.add(new THREE.Mesh(surfaceGeo(wst, { mirror, x1: 0.86, ns: 12 }), wm));
      const e1 = controlSurface(A.root, wst, 1.6, 6, 0.86, wm, { mirror, ref: 'down' }); A.elevators.push(e1);
      const e2 = controlSurface(A.root, wst, 6, 12.6, 0.86, wm, { mirror, ref: 'down' }); e2.left = mirror; A.ailerons.push(e2);
      // Triebwerksgondel (2 Triebwerke)
      const gx = (mirror ? -1 : 1) * 4.6;
      const box = new THREE.Mesh(new THREE.BoxGeometry(3.3, 1.55, 11.5), wm);
      box.position.set(gx, -1.85, 9.0); A.add(box);
      const mouth = new THREE.Mesh(new THREE.PlaneGeometry(3.1, 1.3), mats.intake());
      mouth.position.set(gx, -1.85, 3.24); mouth.rotation.y = Math.PI; A.add(mouth);
      for (const dx of [-0.8, 0.8]) nozzle(A, gx + dx, -1.85, 15.0, 0.62, 1.4, 6.5);
      const tip = wst[wst.length - 1];
      A.light(mirror ? 'red' : 'green', (mirror ? -1 : 1) * tip.s, tip.off, tip.le + 1.5);
      A.light('strobe', (mirror ? -1 : 1) * tip.s, tip.off, tip.le + 3.5);
    }
    const vst = [st(0, 16.2, 0, 13.5, 0.04), st(8.8, 25.6, 0, 4.1, 0.035)];
    const fin = new THREE.Group(); fin.position.set(0, 1.1, 0);
    fin.add(new THREE.Mesh(surfaceGeo(vst, { vertical: true, x1: 0.72 }), wm));
    A.rudders.push(controlSurface(fin, vst, 0.3, 8.5, 0.72, wm, { vertical: true, ref: 'right' }));
    A.root.add(fin);
    const gh = spec.gearH;
    const ngr = gearLeg(gh - 1.0, 0.45, 2); ngr.position.set(0, -1.0, -17); A.root.add(ngr); A.gears.push({ group: ngr, fold: 'fwd' });
    for (const mirror of [false, true]) { const mg = gearLeg(gh - 1.0, 0.55, 4, { rows: 2, bogie: true }); mg.position.set((mirror ? -1 : 1) * 3.8, -1.0, 6.0); A.root.add(mg); A.gears.push({ group: mg, fold: 'in', side: mirror ? -1 : 1 }); }
    A.light('beacon', 0, 1.6, 0); A.light('beacon', 0, -1.6, 3); A.light('landing', 0, -1, -17);
    A.eye.set(-0.45, 0.55, -L / 2 + 9.0);
    A.cabin.pos.set(1.25, 0.4, -6); A.cabin.look.set(8, -1.5, 6);
    A.finalize();
    return A;
  },
  typhoon: (spec) => buildFighter(spec, {
    L: 15.96,
    prof: (t) => { const z = t * 15.96; if (z < 4) { const f = z / 4; return { w: 0.7 * Math.pow(f, 0.6), h: 0.65 * Math.pow(f, 0.6), y: -0.05 }; } if (z > 13) { const f = (z - 13) / 2.96; return { w: 0.95 * (1 - f * 0.25), h: 0.7 * (1 - f * 0.4), y: 0 }; } return { w: 0.7 + (z - 4) / 9 * 0.25, h: 0.7, y: 0.02 }; },
    intakes: [{ center: true, w: 1.5, h: 0.75, len: 5.2, y: -0.85, z: -1.2 }],
    wing: [st(0.8, -1.6, -0.25, 7.2, 0.045), st(5.47, 4.3, -0.15, 1.4, 0.035)],
    canard: [st(0.65, -5.4, 0.05, 1.7, 0.04), st(2.6, -4.4, 0.05, 0.7, 0.035)],
    fins: [{ x: 0, y: 0.5, z: 3.0, root: 4.4, tip: 1.2, h: 3.4, sweep: 50 }],
    canopy: { z: -4.6, y: 0.55, len: 1.9, w: 0.55, h: 0.62 },
    nozzles: [{ x: 0.5, y: -0.1, z: 7.55, r: 0.48, len: 1.0, ab: 5.5 }, { x: -0.5, y: -0.1, z: 7.55, r: 0.48, len: 1.0, ab: 5.5 }],
    gear: { noseTop: -0.7, noseZ: -4.2, mainTop: -0.6, mainX: 1.2, mainZ: 0.6 },
    eye: [0, 0.82, -4.75], cabin: [0.75, 0.95, -2.0], cabinLook: [4, 0.0, 1.5]
  }),
  f22: (spec) => buildFighter(spec, {
    L: 18.9, bodyMat: colorMat(0x8a9198, 0.6, 0.15),
    prof: (t) => { const z = t * 18.9; if (z < 4.5) { const f = z / 4.5; return { w: 0.8 * Math.pow(f, 0.6), h: 0.62 * Math.pow(f, 0.6), y: 0 }; } if (z > 16) { const f = (z - 16) / 2.9; return { w: 1.5 * (1 - f * 0.3), h: 0.62 * (1 - f * 0.4), y: 0 }; } return { w: 0.8 + Math.min((z - 4.5) / 4, 1) * 0.7, h: 0.62, y: 0 }; },
    intakes: [{ x: 1.35, w: 0.9, h: 1.1, len: 5.0, y: -0.15, z: -2.6, roll: 0.25 }],
    wing: [st(1.5, -2.6, -0.05, 8.8, 0.04), st(6.8, 2.4, 0.0, 1.7, 0.03)],
    stab: [st(1.6, 6.1, -0.05, 3.4, 0.035), st(4.3, 7.6, -0.02, 1.1, 0.03)],
    fins: [{ x: 1.5, y: 0.35, z: 4.1, root: 3.6, tip: 1.3, h: 2.9, sweep: 42, cant: 0.48 }],
    canopy: { z: -5.6, y: 0.5, len: 2.4, w: 0.6, h: 0.62 },
    nozzles: [{ x: 0.62, y: 0.0, z: 9.1, r: 0.52, len: 1.0, ab: 6.0 }, { x: -0.62, y: 0.0, z: 9.1, r: 0.52, len: 1.0, ab: 6.0 }],
    gear: { noseTop: -0.55, noseZ: -5.2, mainTop: -0.55, mainX: 1.6, mainZ: 1.2 },
    eye: [0, 0.78, -5.8], cabin: [0.95, 0.85, -2.5], cabinLook: [5, 0.0, 1.5]
  }),
  f35: (spec) => buildFighter(spec, {
    L: 15.7, bodyMat: colorMat(0x6e757c, 0.62, 0.12),
    prof: (t) => { const z = t * 15.7; if (z < 4) { const f = z / 4; return { w: 0.75 * Math.pow(f, 0.6), h: 0.68 * Math.pow(f, 0.6), y: 0 }; } if (z > 13.5) { const f = (z - 13.5) / 2.2; return { w: 1.3 * (1 - f * 0.4), h: 0.75 * (1 - f * 0.35), y: 0 }; } return { w: 0.75 + Math.min((z - 4) / 3, 1) * 0.55, h: 0.75, y: 0 }; },
    intakes: [{ x: 1.15, w: 0.75, h: 1.0, len: 4.2, y: -0.05, z: -2.4, roll: 0.2 }],
    wing: [st(1.3, -1.1, -0.05, 6.4, 0.045), st(5.35, 2.7, 0.0, 1.6, 0.035)],
    stab: [st(1.3, 5.1, 0.0, 2.6, 0.035), st(3.3, 6.4, 0.02, 1.0, 0.03)],
    fins: [{ x: 1.15, y: 0.4, z: 3.6, root: 3.0, tip: 1.2, h: 2.4, sweep: 40, cant: 0.42 }],
    canopy: { z: -4.3, y: 0.58, len: 2.2, w: 0.55, h: 0.62 },
    nozzles: [{ x: 0, y: 0.0, z: 7.6, r: 0.62, len: 1.2, ab: 6.0 }],
    gear: { noseTop: -0.6, noseZ: -4.6, mainTop: -0.6, mainX: 1.3, mainZ: 1.0 },
    eye: [0, 0.86, -4.5], cabin: [0.9, 0.95, -2.0], cabinLook: [4.5, 0.0, 1.5]
  }),
  sr71: (spec) => {
    const A = buildFighter(spec, {
      L: 32.7, bodyMat: colorMat(0x16171b, 0.62, 0.25),
      prof: (t) => { const z = t * 32.7; if (z < 9) { const f = z / 9; return { w: 0.85 * Math.pow(f, 0.7), h: 0.75 * Math.pow(f, 0.7), y: 0, flat: 0.3 }; } if (z > 28) { const f = (z - 28) / 4.7; return { w: 0.85 * (1 - f * 0.7), h: 0.75 * (1 - f * 0.7), y: 0, flat: 0.3 }; } return { w: 0.85, h: 0.78, y: 0, flat: 0.3 }; },
      intakes: [],
      wing: [st(0.6, -12, -0.1, 27, 0.02), st(3.2, 0, -0.05, 15, 0.025), st(5.6, 5, 0, 10, 0.025), st(8.45, 12, 0, 3.5, 0.02)],
      fins: [{ x: 4.4, y: 1.0, z: 10.5, root: 4.8, tip: 2.4, h: 3.6, sweep: 40, cant: -0.26 }],
      canopy: { z: -9.5, y: 0.55, len: 3.4, w: 0.5, h: 0.5 },
      nozzles: [{ x: 4.4, y: 0.0, z: 15.4, r: 0.95, len: 1.6, ab: 7.5 }, { x: -4.4, y: 0.0, z: 15.4, r: 0.95, len: 1.6, ab: 7.5 }],
      gear: { noseTop: -0.6, noseZ: -8.5, mainTop: -0.4, mainX: 2.9, mainZ: 4.5 },
      eye: [0, 0.78, -9.8], cabin: [1.0, 0.9, -5.0], cabinLook: [6, 0, 2]
    });
    const mat = colorMat(0x16171b, 0.62, 0.25);
    for (const mirror of [false, true]) {
      const x = (mirror ? -1 : 1) * 4.4;
      const nac = new THREE.Mesh(new THREE.CylinderGeometry(1.25, 1.1, 20, 24), mat);
      nac.rotation.x = Math.PI / 2; nac.position.set(x, 0, 4.5); A.add(nac);
      const spike = new THREE.Mesh(new THREE.ConeGeometry(0.85, 4.2, 20), mat);
      spike.rotation.x = -Math.PI / 2; spike.position.set(x, 0, -7.4); A.add(spike);
      const lip = new THREE.Mesh(new THREE.TorusGeometry(1.2, 0.08, 6, 24), mats.metal());
      lip.position.set(x, 0, -5.5); A.add(lip);
    }
    // Chines (seitliche Rumpfkanten)
    const chine = [st(0.4, -15, -0.05, 6, 0.015), st(1.6, -11, -0.05, 12, 0.015), st(2.6, -5, -0.05, 8, 0.015)];
    for (const mirror of [false, true]) A.add(new THREE.Mesh(surfaceGeo(chine, { mirror, ns: 6 }), mat));
    return A;
  },
  b2: (spec) => {
    const A = new AircraftModel(spec);
    A.length = 21;
    const mat = colorMat(0x3b3f45, 0.7, 0.15);
    const wst = [st(0, -10.5, 0, 21, 0.13), st(3.2, -8.4, 0, 16.2, 0.11), st(6.8, -6.1, 0, 10.5, 0.08), st(12.5, -2.4, 0, 11.0, 0.065), st(17.6, 0.9, 0, 4.6, 0.06), st(26.2, 6.5, 0, 1.2, 0.05)];
    for (const mirror of [false, true]) {
      A.add(new THREE.Mesh(surfaceGeo(wst, { mirror, x1: 0.82, ns: 12 }), mat), mirror === false ? false : false);
      const e1 = controlSurface(A.root, wst, 6.9, 12.4, 0.82, mat, { mirror, ref: 'down' }); A.elevators.push(e1);
      const e2 = controlSurface(A.root, wst, 12.6, 17.5, 0.82, mat, { mirror, ref: 'down' }); e2.left = mirror; A.ailerons.push(e2);
      const e3 = controlSurface(A.root, wst, 17.7, 25.8, 0.82, mat, { mirror, ref: 'down' }); e3.left = mirror; A.ailerons.push(e3);
      A.root.add(new THREE.Mesh(surfaceGeo(subStations(wst, 0, 6.8), { mirror, x0: 0.82, ns: 4 }), mat));
      // Triebwerkshöcker mit Einläufen
      const hump = new THREE.Mesh(new THREE.SphereGeometry(1, 20, 10, 0, Math.PI * 2, 0, Math.PI / 2), mat);
      hump.scale.set(1.6, 0.9, 6.5); hump.position.set((mirror ? -1 : 1) * 4.6, 0.6, -1.5); A.add(hump);
      const inl = new THREE.Mesh(new THREE.PlaneGeometry(2.2, 0.5), mats.intake());
      inl.position.set((mirror ? -1 : 1) * 4.6, 1.15, -5.6); inl.rotation.set(-0.35, Math.PI, 0); A.add(inl);
      const exh = new THREE.Mesh(new THREE.PlaneGeometry(2.6, 2.0), M('b2exh', { color: 0x201c18, roughness: 0.6, metalness: 0.5 }));
      exh.rotation.x = -Math.PI / 2 + 0.12; exh.position.set((mirror ? -1 : 1) * 4.6, 0.45, 5.0); A.add(exh);
      A.exhausts.push(new THREE.Vector3((mirror ? -1 : 1) * 4.0, 0.5, 6.5), new THREE.Vector3((mirror ? -1 : 1) * 5.2, 0.5, 6.5));
      const tip = wst[wst.length - 1];
      A.light(mirror ? 'red' : 'green', (mirror ? -1 : 1) * tip.s, 0.05, tip.le + 0.5);
    }
    // Cockpit-Höcker
    const ck = new THREE.Mesh(new THREE.SphereGeometry(1, 20, 10, 0, Math.PI * 2, 0, Math.PI / 2), mat);
    ck.scale.set(1.9, 1.0, 5.0); ck.position.set(0, 1.1, -5.5); A.add(ck, true);
    for (const sx of [-1, 1]) {
      const w = new THREE.Mesh(new THREE.PlaneGeometry(0.7, 0.45), mats.glass());
      w.position.set(sx * 0.45, 1.88, -8.1); w.rotation.set(-0.95, 0, sx * -0.1); A.add(w, true);
    }
    const gh = spec.gearH;
    const ng = gearLeg(gh - 1.2, 0.48, 2); ng.position.set(0, -1.2, -6.5); A.root.add(ng); A.gears.push({ group: ng, fold: 'fwd' });
    for (const mirror of [false, true]) { const mg = gearLeg(gh - 0.8, 0.6, 4, { rows: 2, bogie: true }); mg.position.set((mirror ? -1 : 1) * 6.0, -0.8, -0.5); A.root.add(mg); A.gears.push({ group: mg, fold: 'in', side: mirror ? -1 : 1 }); }
    A.light('beacon', 0, 1.6, -2); A.light('landing', 0, -1.2, -6.5);
    A.eye.set(-0.45, 1.55, -7.0);
    A.cabin.pos.set(2.0, 1.4, -4.5); A.cabin.look.set(14, -0.5, 4);
    A.finalize();
    return A;
  }
};

export function buildAircraft(spec) {
  const fn = BUILDERS[spec.id];
  const model = fn(spec);
  model.root.traverse(o => { if (o.isMesh) o.matrixAutoUpdate = true; });
  return model;
}

// ------------------------------------------------------------------ vereinfachte Modelle (KI-Verkehr, geparkte Flugzeuge)
const simpleCache = new Map();
/** variant: 'narrow' | 'wide' | 'quad'; tail: Farbe */
export function simpleAirlinerGeometry(variant = 'narrow', tail = 0x1d4f91) {
  const key = variant + tail;
  if (simpleCache.has(key)) return simpleCache.get(key);
  const cfg = variant === 'wide' ? { L: 58, R: 2.8, half: 30, root: 11, tip: 2.6, eng: [9.5], er: 1.4, ht: 9.5, vt: 9.5 } :
    variant === 'quad' ? { L: 64, R: 3.0, half: 31, root: 12, tip: 3, eng: [10.5, 18.5], er: 1.25, ht: 10, vt: 10.5 } :
      { L: 37.5, R: 1.98, half: 17.0, root: 6.3, tip: 1.6, eng: [5.8], er: 1.05, ht: 6.2, vt: 6.0 };
  const parts = [];
  const add = (geo, color, m) => {
    const g = geo.index ? geo.toNonIndexed() : geo.clone();
    if (m) g.applyMatrix4(m);
    g.deleteAttribute('uv');
    if (!g.getAttribute('normal')) g.computeVertexNormals();
    const c = new THREE.Color(color);
    const n = g.getAttribute('position').count;
    const col = new Float32Array(n * 3);
    for (let i = 0; i < n; i++) col.set([c.r, c.g, c.b], i * 3);
    g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    parts.push(g);
  };
  const L = cfg.L, R = cfg.R;
  const prof = (t) => {
    const z = t * L, nl = L * 0.12, tl = L * 0.22;
    if (z < nl) { const f = z / nl, e = Math.sqrt(1 - Math.pow(1 - f, 2.2)); return { w: R * e, h: R * e, y: -R * 0.1 * (1 - f) }; }
    if (z > L - tl) { const f = (z - (L - tl)) / tl; return { w: R * (1 - f * 0.88), h: R * (1 - f * 0.82), y: R * 0.55 * f }; }
    return { w: R, h: R, y: 0 };
  };
  add(fuselageGeo(L, prof, 16, 24), 0xf0f2f4);
  // Fensterband
  const band = new THREE.CylinderGeometry(R * 1.003, R * 1.003, L * 0.62, 16, 1, true, Math.PI * 0.42, Math.PI * 0.16);
  band.rotateX(Math.PI / 2); add(band, 0x26303a, new THREE.Matrix4().makeTranslation(0, R * 0.05, -L * 0.03));
  const band2 = band.clone(); band2.rotateZ(Math.PI * 0.0); add(band2, 0x26303a, new THREE.Matrix4().makeRotationZ(Math.PI * 0.84).premultiply(new THREE.Matrix4().makeTranslation(0, 0, -L * 0.03)));
  const sw = Math.tan(30 * DEG);
  const wst = [st(R * 0.6, -L * 0.1, -R * 0.55, cfg.root, 0.12), st(cfg.half, -L * 0.1 + (cfg.half - R * 0.6) * sw, -R * 0.55 + cfg.half * 0.09, cfg.tip, 0.09)];
  add(surfaceGeo(wst, {}), 0xe4e7ea); add(surfaceGeo(wst, { mirror: true }), 0xe4e7ea);
  const hst = [st(R * 0.3, L * 0.38, R * 0.25, cfg.ht * 0.65, 0.1), st(cfg.ht, L * 0.38 + cfg.ht * 0.6, R * 0.3, cfg.ht * 0.28, 0.09)];
  add(surfaceGeo(hst, {}), 0xe4e7ea); add(surfaceGeo(hst, { mirror: true }), 0xe4e7ea);
  const vst = [st(0, L * 0.33, 0, cfg.vt * 1.05, 0.1), st(cfg.vt, L * 0.33 + cfg.vt * 0.85, 0, cfg.vt * 0.38, 0.09)];
  add(surfaceGeo(vst, { vertical: true }), tail, new THREE.Matrix4().makeTranslation(0, R * 0.8, 0));
  for (const s of cfg.eng) for (const sx of [1, -1]) {
    const S = interpStation(wst, s);
    const ng = nacelleGeo(cfg.er, cfg.er * 3.8);
    add(ng, 0xd8dbe0, new THREE.Matrix4().makeTranslation(sx * s, S.off - cfg.er - 0.3, S.le - cfg.er * 2.2));
    const fan = new THREE.CircleGeometry(cfg.er * 0.85, 12); fan.rotateY(Math.PI);
    add(fan, 0x15171a, new THREE.Matrix4().makeTranslation(sx * s, S.off - cfg.er - 0.3, S.le - cfg.er * 2.2 - cfg.er * 3.8 * 0.9));
  }
  const geo = mergeGeometries(parts, false);
  geo.computeBoundingSphere();
  const gearParts = [];
  const gl = gearLeg(R + 1.8, 0.55, 2);
  gl.updateMatrixWorld(true);
  const gearGeoms = [];
  gl.traverse(o => { if (o.isMesh) { const g = o.geometry.clone().applyMatrix4(o.matrixWorld); const gg = g.index ? g.toNonIndexed() : g; gg.deleteAttribute('uv'); gearGeoms.push(gg); } });
  const legGeo = mergeGeometries(gearGeoms, false);
  for (const [x, z] of [[0, -L * 0.36], [R * 1.4, 0.0], [-R * 1.4, 0.0]]) gearParts.push(legGeo.clone().applyMatrix4(new THREE.Matrix4().makeTranslation(x, -R * 0.4, z)));
  const gearGeo = mergeGeometries(gearParts, false);
  const out = { geo, gearGeo, length: L, gearH: R * 0.4 + R + 1.8, span: cfg.half * 2, engines: cfg.eng.length * 2,
    exhausts: cfg.eng.flatMap(s => [1, -1].map(sx => new THREE.Vector3(sx * s, -R * 0.55 - cfg.er - 0.3, -L * 0.1 + (s - R * 0.6) * sw + cfg.er * 1.5))) };
  simpleCache.set(key, out);
  return out;
}

export const simpleMaterial = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.4, metalness: 0.15 });
export const simpleGearMaterial = new THREE.MeshStandardMaterial({ color: 0x333333, roughness: 0.7, metalness: 0.3 });
aircraftMaterials.add(simpleMaterial);
