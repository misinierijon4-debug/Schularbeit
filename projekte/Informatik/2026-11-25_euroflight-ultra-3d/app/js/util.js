// EuroFlight Ultra 3D – Hilfsfunktionen (Mathe, Rauschen, Projektion, Canvas)
import * as THREE from 'three';

export const DEG = Math.PI / 180;
export const RAD = 180 / Math.PI;
export const KT = 0.514444;      // m/s pro Knoten
export const FT = 0.3048;        // m pro Fuß
export const NM = 1852;          // m pro nautischer Meile
export const G0 = 9.80665;

export const clamp = (v, a, b) => (v < a ? a : v > b ? b : v);
export const lerp = (a, b, t) => a + (b - a) * t;
export const smoothstep = (a, b, x) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
export const damp = (cur, target, rate, dt) => lerp(cur, target, 1 - Math.exp(-rate * dt));

/** Winkel in Grad auf 0..360 normalisieren */
export function wrapDeg(d) { d %= 360; if (d < 0) d += 360; return d; }
/** Winkel in Bogenmaß auf -PI..PI normalisieren */
export function wrapPi(a) { a = (a + Math.PI) % (2 * Math.PI); if (a < 0) a += 2 * Math.PI; return a - Math.PI; }
/** kürzeste Differenz b - a in Grad (-180..180) */
export function angDiffDeg(a, b) { let d = ((b - a) % 360 + 540) % 360 - 180; return d === -180 ? 180 : d; }

// ---------------------------------------------------------------- Weltprojektion
// Europa wird horizontal im Maßstab 1:5 gestaucht (Flughäfen selbst bleiben 1:1),
// damit Streckenflüge in angemessener Zeit möglich sind. Höhen bleiben real.
export const WORLD = { lon0: 11, lat0: 52.5, S: 0.2, K: 111320 * 0.2, SIZE: 1000000 };
export function project(lon, lat) {
  return { x: (lon - WORLD.lon0) * Math.cos(lat * DEG) * WORLD.K, z: -(lat - WORLD.lat0) * WORLD.K };
}
export function unproject(x, z) {
  const lat = WORLD.lat0 - z / WORLD.K;
  const lon = WORLD.lon0 + x / (WORLD.K * Math.cos(lat * DEG));
  return { lon, lat };
}
/** Kurs (Grad, rechtweisend, 0 = Nord) → Richtungsvektor in Weltkoordinaten (Nord = -Z) */
export function headingVec(hdgDeg, out = new THREE.Vector3()) {
  return out.set(Math.sin(hdgDeg * DEG), 0, -Math.cos(hdgDeg * DEG));
}
/** Richtung (x,z) → Kurs in Grad 0..360 */
export function vecHeading(x, z) { return wrapDeg(Math.atan2(x, -z) * RAD); }

// ---------------------------------------------------------------- Zufall & Rauschen
export function mulberry32(seed) {
  let a = seed >>> 0;
  return function () {
    a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
export function hash2(ix, iy) {
  let h = (Math.imul(ix | 0, 374761393) + Math.imul(iy | 0, 668265263)) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}
/** Value-Noise 0..1 mit Quintic-Fade */
export function vnoise(x, y) {
  const ix = Math.floor(x), iy = Math.floor(y);
  const fx = x - ix, fy = y - iy;
  const ux = fx * fx * fx * (fx * (fx * 6 - 15) + 10);
  const uy = fy * fy * fy * (fy * (fy * 6 - 15) + 10);
  const a = hash2(ix, iy), b = hash2(ix + 1, iy), c = hash2(ix, iy + 1), d = hash2(ix + 1, iy + 1);
  return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy;
}
export function fbm(x, y, oct = 4, lac = 2.03, gain = 0.5) {
  let s = 0, amp = 0.5, f = 1, n = 0;
  for (let i = 0; i < oct; i++) { s += amp * vnoise(x * f + i * 17.3, y * f - i * 9.1); n += amp; amp *= gain; f *= lac; }
  return s / n;
}
export function ridged(x, y, oct = 4) {
  let s = 0, amp = 0.5, f = 1, n = 0, w = 1;
  for (let i = 0; i < oct; i++) {
    let v = 1 - Math.abs(vnoise(x * f + i * 31.7, y * f + i * 11.3) * 2 - 1);
    v *= v; v *= w; w = clamp(v * 1.6, 0, 1);
    s += amp * v; n += amp; amp *= 0.5; f *= 2.1;
  }
  return s / n;
}

// ---------------------------------------------------------------- Canvas
export function makeCanvas(w, h) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  return c;
}
export function canvasTexture(canvas, { repeat = false, aniso = 8, srgb = true, mip = true, flipY = true } = {}) {
  const t = new THREE.CanvasTexture(canvas);
  if (repeat) { t.wrapS = t.wrapT = THREE.RepeatWrapping; }
  t.anisotropy = aniso;
  t.flipY = flipY;
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  if (!mip) { t.generateMipmaps = false; t.minFilter = THREE.LinearFilter; }
  return t;
}

// ---------------------------------------------------------------- Geometrie
/** Abstand eines Punktes zu einem Liniensegment (2D) */
export function distSeg(px, py, ax, ay, bx, by) {
  const dx = bx - ax, dy = by - ay;
  const l2 = dx * dx + dy * dy;
  let t = l2 > 0 ? ((px - ax) * dx + (py - ay) * dy) / l2 : 0;
  t = clamp(t, 0, 1);
  const qx = ax + t * dx - px, qy = ay + t * dy - py;
  return Math.sqrt(qx * qx + qy * qy);
}

export const isTouchDevice = () => ('ontouchstart' in window) || navigator.maxTouchPoints > 0;
export const isMobile = () => /iPad|iPhone|iPod|Android/i.test(navigator.userAgent) ||
  (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);

export function fmt(n, d = 0) { return Number.isFinite(n) ? n.toFixed(d) : '--'; }
export function pad(n, len) { const s = String(Math.round(Math.abs(n))); return s.padStart(len, '0'); }
