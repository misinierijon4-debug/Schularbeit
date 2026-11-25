// EuroFlight Ultra 3D – prozedurales Europa-Terrain (Quadtree-LOD), Wasser, Stadtlichter
import * as THREE from 'three';
import { LAND, LAKES, MOUNTAINS, PLATEAUS, CITIES } from './data.js';
import { WORLD, project, DEG, clamp, lerp, smoothstep, fbm, ridged, vnoise, makeCanvas, canvasTexture, distSeg, mulberry32 } from './util.js';
import { SKY_GLSL } from './sky.js';

const N = 1024;                    // Rastergröße der Makro-Höhenkarte
const SIZE = 1100000;              // Kantenlänge der Welt in m
const HALF = SIZE / 2;
const CELL = SIZE / N;
const R = 32;                      // Segmente pro Quadtree-Knoten
const MAX_LEVEL = 8;               // feinste Stufe: 1100 km / 256 / 32 ≈ 134 m

export class Terrain {
  constructor(scene, airports, quality) {
    this.scene = scene;
    this.airports = airports;
    this.quality = quality;
    this.group = new THREE.Group();
    this.group.name = 'terrain';
    scene.add(this.group);
    this.nodes = new Map();
    this.queue = [];
    this.frame = 0;
    this.buildHeightmap();
    this.prepareAirports();
    this.buildTextures();
    this.buildMaterial();
    this.buildIndex();
    this.buildWater();
    this.buildCityLights();
  }

  // ---------------------------------------------------------------- Makro-Höhenkarte
  buildHeightmap() {
    const toGrid = (lon, lat) => { const p = project(lon, lat); return [(p.x + HALF) / CELL, (p.z + HALF) / CELL]; };
    const cv = makeCanvas(N, N);
    const ctx = cv.getContext('2d');
    ctx.fillStyle = '#000'; ctx.fillRect(0, 0, N, N);
    ctx.fillStyle = '#fff';
    for (const key in LAND) {
      const poly = LAND[key];
      ctx.beginPath();
      poly.forEach(([lo, la], i) => { const [x, y] = toGrid(lo, la); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); });
      ctx.closePath(); ctx.fill();
    }
    ctx.fillStyle = '#000';
    for (const [lo, la, rlo, rla, rot] of LAKES) {
      const [x, y] = toGrid(lo, la);
      const [x2] = toGrid(lo + rlo, la); const [, y2] = toGrid(lo, la + rla);
      ctx.beginPath(); ctx.ellipse(x, y, Math.max(Math.abs(x2 - x), 1.2), Math.max(Math.abs(y2 - y), 1.2), rot * DEG, 0, Math.PI * 2); ctx.fill();
    }
    const img = ctx.getImageData(0, 0, N, N).data;
    const land = new Float32Array(N * N);
    for (let i = 0; i < N * N; i++) land[i] = img[i * 4] / 255;
    this.landRaw = land;
    this.land = boxBlur(land, N, 1, 2);
    this.inland = boxBlur(land, N, 6, 3);

    // Gebirge auf halber Auflösung (Abstand zu Kammlinien)
    const M = N / 2, mc = SIZE / M;
    const mPot = new Float32Array(M * M), mH = new Float32Array(M * M);
    const ranges = MOUNTAINS.map(m => ({ h: m.h, w: m.w * 1000 * 0.3, pts: m.pts.map(([lo, la]) => project(lo, la)) }));
    for (const rg of ranges) {
      let minX = 1e9, maxX = -1e9, minZ = 1e9, maxZ = -1e9;
      for (const p of rg.pts) { minX = Math.min(minX, p.x); maxX = Math.max(maxX, p.x); minZ = Math.min(minZ, p.z); maxZ = Math.max(maxZ, p.z); }
      const pad = rg.w * 2.2;
      const i0 = Math.max(0, Math.floor((minX - pad + HALF) / mc)), i1 = Math.min(M - 1, Math.ceil((maxX + pad + HALF) / mc));
      const j0 = Math.max(0, Math.floor((minZ - pad + HALF) / mc)), j1 = Math.min(M - 1, Math.ceil((maxZ + pad + HALF) / mc));
      for (let j = j0; j <= j1; j++) {
        const z = j * mc - HALF;
        for (let i = i0; i <= i1; i++) {
          const x = i * mc - HALF;
          let d = 1e9;
          for (let k = 0; k < rg.pts.length - 1; k++) d = Math.min(d, distSeg(x, z, rg.pts[k].x, rg.pts[k].z, rg.pts[k + 1].x, rg.pts[k + 1].z));
          const f = Math.exp(-Math.pow(d / rg.w, 2) * 1.6);
          const idx = j * M + i;
          if (f * rg.h > mPot[idx] * mH[idx] || f > mPot[idx]) { if (f * rg.h >= mPot[idx] * mH[idx]) { mPot[idx] = Math.max(mPot[idx], f); mH[idx] = rg.h; } }
        }
      }
    }
    this.mPot = mPot; this.mH = mH; this.M = M;
    // Hochebenen
    const plat = new Float32Array(N * N);
    for (const [lo, la, rx, rz, h] of PLATEAUS) {
      const c = project(lo, la);
      const RX = rx * 1000 * WORLD.S * 1.2, RZ = rz * 1000 * WORLD.S * 1.2;
      const i0 = Math.max(0, Math.floor((c.x - RX * 1.5 + HALF) / CELL)), i1 = Math.min(N - 1, Math.ceil((c.x + RX * 1.5 + HALF) / CELL));
      const j0 = Math.max(0, Math.floor((c.z - RZ * 1.5 + HALF) / CELL)), j1 = Math.min(N - 1, Math.ceil((c.z + RZ * 1.5 + HALF) / CELL));
      for (let j = j0; j <= j1; j++) for (let i = i0; i <= i1; i++) {
        const x = i * CELL - HALF, z = j * CELL - HALF;
        const r = Math.hypot((x - c.x) / RX, (z - c.z) / RZ);
        const f = 1 - smoothstep(0.55, 1.3, r);
        plat[j * N + i] = Math.max(plat[j * N + i], f * h);
      }
    }
    this.plat = plat;
  }

  sampleGrid(arr, n, cell, x, z) {
    let u = (x + HALF) / cell, v = (z + HALF) / cell;
    u = clamp(u, 0, n - 1.001); v = clamp(v, 0, n - 1.001);
    const i = Math.floor(u), j = Math.floor(v), fu = u - i, fv = v - j;
    const k = j * n + i;
    const a = arr[k], b = arr[k + 1], c = arr[k + n], d = arr[k + n + 1];
    return a + (b - a) * fu + (c - a) * fv + (a - b - c + d) * fu * fv;
  }

  // ---------------------------------------------------------------- Flughäfen einebnen
  prepareAirports() {
    this.apFlat = this.airports.map(ap => {
      const corridors = [];
      for (const e of ap.ends) {
        corridors.push({ x: e.thr.x, z: e.thr.z, dx: Math.sin(e.hdg * DEG), dz: -Math.cos(e.hdg * DEG) });
      }
      return { x: ap.pos.x, z: ap.pos.z, elev: ap.elev, r1: ap.r1, r2: ap.r2, rOut: ap.r2 + 26000, corridors };
    });
  }

  /** natürliche Geländehöhe ohne Flughäfen */
  naturalHeight(x, z) {
    if (x < -HALF || x > HALF || z < -HALF || z > HALF) return -120;
    const land = this.sampleGrid(this.land, N, CELL, x, z);
    if (land < 0.5) {
      const inl = this.sampleGrid(this.inland, N, CELL, x, z);
      return -3 - (0.5 - land) * 60 - (1 - inl) * 140;
    }
    const c = smoothstep(0.5, 0.78, land);
    const plat = this.sampleGrid(this.plat, N, CELL, x, z);
    const mp = this.sampleGrid(this.mPot, this.M, SIZE / this.M, x, z);
    const mh = this.sampleGrid(this.mH, this.M, SIZE / this.M, x, z);
    let h = 1.5 + c * (25 + plat);
    const hills = fbm(x / 11000, z / 11000, 4);
    h += Math.max(0, hills - 0.42) * 520 * c;
    h += (fbm(x / 2600 + 3.1, z / 2600 - 1.7, 2) - 0.5) * 50 * c;
    if (mp > 0.015) {
      const r = ridged(x / 8500, z / 8500, 5);
      h += mh * Math.pow(mp, 1.15) * (0.18 + 0.82 * r) * c;
    }
    return h;
  }

  /** Geländehöhe inkl. eingeebneter Flughäfen und hindernisfreier Anflugschneisen */
  heightAt(x, z) {
    let h = this.naturalHeight(x, z);
    for (let i = 0; i < this.apFlat.length; i++) {
      const a = this.apFlat[i];
      const dx = x - a.x, dz = z - a.z;
      if (Math.abs(dx) > a.rOut || Math.abs(dz) > a.rOut) continue;
      const d = Math.sqrt(dx * dx + dz * dz);
      if (d > a.rOut) continue;
      // Anflugschneisen frei halten (≤ 2° über Schwelle)
      for (const c of a.corridors) {
        const px = x - c.x, pz = z - c.z;
        const along = -(px * c.dx + pz * c.dz);
        if (along < 0 || along > 26000) continue;
        const cr = Math.abs(px * c.dz - pz * c.dx);
        const wdt = 900 + along * 0.12;
        if (cr > wdt * 1.6) continue;
        const maxH = a.elev + along * Math.tan(2 * DEG) - 15;
        if (h > maxH) h = lerp(maxH, h, smoothstep(wdt, wdt * 1.6, cr));
      }
      if (d < a.r2) {
        const w = 1 - smoothstep(a.r1, a.r2, d);
        h = lerp(h, a.elev, w);
        if (d < a.r1) h = a.elev;
      }
    }
    return h;
  }

  /** Flughafen-Bereich (für Bodenhöhe der Bahnen) */
  airportAt(x, z) {
    for (const a of this.apFlat) {
      const dx = x - a.x, dz = z - a.z;
      if (dx * dx + dz * dz < a.r1 * a.r1) return a;
    }
    return null;
  }

  /** Bodenhöhe passend zum gerenderten Gitter der feinsten Stufe + Oberflächeninfo */
  groundAt(x, z) {
    const ap = this.airportAt(x, z);
    if (ap) return { h: ap.elev + 0.12, water: false, runway: this.onRunway(x, z), nx: 0, ny: 1, nz: 0 };
    const sp = SIZE / Math.pow(2, MAX_LEVEL) / R;
    const gx = (x + HALF) / sp, gz = (z + HALF) / sp;
    const i = Math.floor(gx), j = Math.floor(gz), fu = gx - i, fv = gz - j;
    const x0 = i * sp - HALF, z0 = j * sp - HALF;
    const h00 = this.heightAt(x0, z0), h10 = this.heightAt(x0 + sp, z0), h01 = this.heightAt(x0, z0 + sp), h11 = this.heightAt(x0 + sp, z0 + sp);
    let h, nx, nz;
    // Dreiecksaufteilung wie im Index-Puffer (Diagonale von (1,0) nach (0,1))
    if (fu + fv <= 1) { h = h00 + (h10 - h00) * fu + (h01 - h00) * fv; nx = -(h10 - h00) / sp; nz = -(h01 - h00) / sp; }
    else { h = h11 + (h01 - h11) * (1 - fu) + (h10 - h11) * (1 - fv); nx = -(h11 - h01) / sp; nz = -(h11 - h10) / sp; }
    const len = Math.hypot(nx, 1, nz);
    if (h < 0) return { h: 0, water: true, runway: false, nx: 0, ny: 1, nz: 0 };
    return { h, water: false, runway: false, nx: nx / len, ny: 1 / len, nz: nz / len };
  }

  onRunway(x, z) {
    for (const ap of this.airports) {
      if (Math.abs(x - ap.pos.x) > ap.r1 || Math.abs(z - ap.pos.z) > ap.r1) continue;
      for (const r of ap.runways) {
        const dx = x - r.center.x, dz = z - r.center.z;
        const al = dx * r.dir.x + dz * r.dir.z, cr = dx * r.dir.z - dz * r.dir.x;
        if (Math.abs(al) < r.len / 2 + 60 && Math.abs(cr) < r.w / 2 + 8) return true;
      }
    }
    return false;
  }

  // ---------------------------------------------------------------- Texturen
  buildTextures() {
    const TS = this.quality === 'niedrig' ? 512 : 1024;
    const cv = makeCanvas(TS, TS);
    const ctx = cv.getContext('2d');
    const id = ctx.createImageData(TS, TS);
    const px = id.data;
    const cities = CITIES.map(c => { const p = project(c[1], c[2]); return { x: p.x, z: p.z, r: 900 + c[3] * 420 }; });
    const tc = SIZE / TS;
    for (let j = 0; j < TS; j++) {
      const z = (j + 0.5) * tc - HALF;
      const lat = WORLD.lat0 - z / WORLD.K;
      for (let i = 0; i < TS; i++) {
        const x = (i + 0.5) * tc - HALF;
        const land = this.sampleGrid(this.land, N, CELL, x, z);
        let r, g, b;
        if (land < 0.47) { r = 24; g = 52; b = 72; }
        else {
          const mp = this.sampleGrid(this.mPot, this.M, SIZE / this.M, x, z);
          const n1 = fbm(x / 9000, z / 9000, 3), n2 = vnoise(x / 2500, z / 2500), n3 = fbm(x / 40000 + 7, z / 40000, 2);
          // Grundfarbe nach Klimazone
          if (lat < 41.5) { // mediterran: Olivgrün/Ocker
            const t = clamp(n1 * 1.3 - 0.1, 0, 1);
            r = lerp(118, 158, t); g = lerp(118, 138, t); b = lerp(70, 88, t);
            if (n2 > 0.6) { r -= 30; g -= 18; b -= 20; }
          } else if (lat < 56) { // Mitteleuropa: Felder & Wald
            const forest = n1 > 0.56;
            if (forest) { r = 46; g = 82; b = 40; }
            else {
              const f = n2;
              r = lerp(96, 152, f); g = lerp(128, 148, f); b = lerp(58, 82, f);
              if (n3 > 0.62) { r += 12; g += 4; }
            }
          } else if (lat < 64) { // Skandinavien: Nadelwald
            const t = clamp(n1, 0, 1);
            r = lerp(38, 70, t); g = lerp(66, 90, t); b = lerp(44, 58, t);
            if (n2 > 0.7) { r = 92; g = 104; b = 84; }
          } else { // Tundra
            r = lerp(96, 120, n1); g = lerp(100, 112, n1); b = lerp(76, 86, n1);
          }
          // Strände
          const beach = 1 - smoothstep(0.5, 0.56, land);
          r = lerp(r, 194, beach); g = lerp(g, 180, beach); b = lerp(b, 140, beach);
          // Gebirge: Almwiesen → Fels
          if (mp > 0.08) {
            const t = smoothstep(0.1, 0.65, mp);
            r = lerp(r, 120 + n2 * 20, t); g = lerp(g, 114 + n2 * 14, t); b = lerp(b, 98 + n2 * 10, t);
          }
          // Städte
          for (const c of cities) {
            const d = Math.hypot(x - c.x, z - c.z);
            if (d < c.r) { const t = (1 - d / c.r) * 0.85 * (0.6 + 0.4 * n2); r = lerp(r, 128, t); g = lerp(g, 122, t); b = lerp(b, 112, t); }
          }
          // Flughafengelände: gemähter Rasen
          for (const a of this.apFlat) {
            const d = Math.hypot(x - a.x, z - a.z);
            if (d < a.r1 + 600) { const t = 1 - smoothstep(a.r1 - 400, a.r1 + 600, d); r = lerp(r, 106, t); g = lerp(g, 140, t); b = lerp(b, 70, t); }
          }
        }
        const k = (j * TS + i) * 4;
        px[k] = r; px[k + 1] = g; px[k + 2] = b; px[k + 3] = 255;
      }
    }
    ctx.putImageData(id, 0, 0);
    this.colorCanvas = cv;
    this.colorTex = canvasTexture(cv, { aniso: 8 });
    this.colorTex.wrapS = this.colorTex.wrapT = THREE.ClampToEdgeWrapping;

    // Detailtextur (kachelbar): Feldstrukturen, Rauschen
    const DS = 512;
    const dc = makeCanvas(DS, DS), dctx = dc.getContext('2d');
    const did = dctx.createImageData(DS, DS);
    const rnd = mulberry32(7);
    const fields = [];
    for (let k = 0; k < 90; k++) fields.push({ x: rnd() * DS, y: rnd() * DS, v: rnd() });
    for (let y = 0; y < DS; y++) for (let x = 0; x < DS; x++) {
      // Voronoi-Felder (periodisch)
      let best = 1e9, bv = 0;
      for (const f of fields) {
        let dx = Math.abs(x - f.x), dy = Math.abs(y - f.y);
        dx = Math.min(dx, DS - dx); dy = Math.min(dy, DS - dy);
        const d = dx * dx + dy * dy;
        if (d < best) { best = d; bv = f.v; }
      }
      const per = (fx, fy, s) => { // periodisches Rauschen
        const a = vnoise((fx / DS) * s, (fy / DS) * s), b2 = vnoise(((fx - DS) / DS) * s, (fy / DS) * s);
        const c2 = vnoise((fx / DS) * s, ((fy - DS) / DS) * s), d2 = vnoise(((fx - DS) / DS) * s, ((fy - DS) / DS) * s);
        const u = fx / DS, v = fy / DS;
        return lerp(lerp(a, b2, u), lerp(c2, d2, u), v);
      };
      const nA = per(x, y, 16), nB = per(x, y, 64);
      const k = (y * DS + x) * 4;
      did.data[k] = clamp(90 + bv * 120 + (nB - 0.5) * 60, 0, 255);
      did.data[k + 1] = clamp(128 + (nA - 0.5) * 140 + (nB - 0.5) * 60, 0, 255);
      did.data[k + 2] = clamp(128 + (per(x, y, 8) - 0.5) * 160, 0, 255);
      did.data[k + 3] = 255;
    }
    dctx.putImageData(did, 0, 0);
    this.detailTex = canvasTexture(dc, { repeat: true, srgb: false, aniso: 8 });

    // Nachtlichter (Emissionstextur)
    const LS = this.quality === 'niedrig' ? 1024 : 2048;
    const lc = makeCanvas(LS, LS), lctx = lc.getContext('2d');
    lctx.fillStyle = '#000'; lctx.fillRect(0, 0, LS, LS);
    lctx.globalCompositeOperation = 'lighter';
    const lr = mulberry32(42);
    const toL = (x, z) => [(x + HALF) / SIZE * LS, (z + HALF) / SIZE * LS];
    for (const c of CITIES) {
      const p = project(c[1], c[2]);
      const [cx, cy] = toL(p.x, p.z);
      const rad = (500 + c[3] * 330) / SIZE * LS;
      const g = lctx.createRadialGradient(cx, cy, 0, cx, cy, rad * 1.6);
      g.addColorStop(0, 'rgba(255,190,110,0.7)'); g.addColorStop(0.4, 'rgba(255,160,80,0.22)'); g.addColorStop(1, 'rgba(255,140,60,0)');
      lctx.fillStyle = g; lctx.beginPath(); lctx.arc(cx, cy, rad * 1.6, 0, Math.PI * 2); lctx.fill();
      const dots = 40 + c[3] * 40;
      for (let k = 0; k < dots; k++) {
        const a = lr() * Math.PI * 2, rr = Math.pow(lr(), 0.7) * rad * 2.4;
        lctx.fillStyle = `rgba(255,${170 + lr() * 60 | 0},${90 + lr() * 60 | 0},${0.25 + lr() * 0.5})`;
        lctx.fillRect(cx + Math.cos(a) * rr, cy + Math.sin(a) * rr, 1.2, 1.2);
      }
    }
    for (const a of this.apFlat) {
      const [cx, cy] = toL(a.x, a.z);
      const g = lctx.createRadialGradient(cx, cy, 0, cx, cy, 3);
      g.addColorStop(0, 'rgba(255,230,180,0.9)'); g.addColorStop(1, 'rgba(255,200,120,0)');
      lctx.fillStyle = g; lctx.beginPath(); lctx.arc(cx, cy, 3, 0, Math.PI * 2); lctx.fill();
    }
    this.lightsTex = canvasTexture(lc, { aniso: 4 });
    this.lightsTex.wrapS = this.lightsTex.wrapT = THREE.ClampToEdgeWrapping;
  }

  buildMaterial() {
    const mat = new THREE.MeshStandardMaterial({
      map: this.colorTex, roughness: 0.96, metalness: 0,
      emissiveMap: this.lightsTex, emissive: new THREE.Color(0xffc890), emissiveIntensity: 0
    });
    const uniforms = { uDetail: { value: this.detailTex }, uLat0: { value: WORLD.lat0 }, uK: { value: WORLD.K }, uWet: { value: 0 } };
    this.terrainUniforms = uniforms;
    mat.onBeforeCompile = (sh) => {
      Object.assign(sh.uniforms, uniforms);
      sh.vertexShader = sh.vertexShader
        .replace('#include <common>', '#include <common>\nvarying vec3 vTW;\nvarying vec3 vTN;')
        .replace('#include <begin_vertex>', '#include <begin_vertex>\nvTW = (modelMatrix * vec4(transformed, 1.0)).xyz;\nvTN = normalize(mat3(modelMatrix) * objectNormal);');
      sh.fragmentShader = sh.fragmentShader
        .replace('#include <common>', '#include <common>\nvarying vec3 vTW;\nvarying vec3 vTN;\nuniform sampler2D uDetail;\nuniform float uLat0;\nuniform float uK;\nuniform float uWet;')
        .replace('#include <map_fragment>', `#include <map_fragment>
        {
          vec2 wp = vTW.xz;
          vec3 d1 = texture2D(uDetail, wp / 1900.0).rgb;
          vec3 d2 = texture2D(uDetail, wp / 260.0 + 0.37).rgb;
          vec3 d3 = texture2D(uDetail, wp / 11000.0 + 0.71).rgb;
          float fieldTone = d1.r * 0.55 + d2.g * 0.25 + d3.b * 0.35;
          diffuseColor.rgb *= 0.62 + 0.62 * fieldTone;
          diffuseColor.rgb = mix(diffuseColor.rgb, diffuseColor.rgb * vec3(1.08, 1.02, 0.86), smoothstep(0.55, 0.8, d1.r));
          float slope = 1.0 - clamp(vTN.y, 0.0, 1.0);
          float lat = uLat0 - vTW.z / uK;
          float snowH = 2750.0 - max(lat - 44.0, 0.0) * 100.0;
          float hN = vTW.y + (d2.b - 0.5) * 260.0 + (d3.g - 0.5) * 300.0;
          float rock = smoothstep(0.28, 0.5, slope) * smoothstep(snowH - 2200.0, snowH - 900.0, vTW.y + 600.0);
          vec3 rockCol = vec3(0.32, 0.30, 0.28) * (0.75 + 0.5 * d2.r);
          diffuseColor.rgb = mix(diffuseColor.rgb, rockCol, clamp(rock, 0.0, 1.0));
          float snow = smoothstep(snowH - 120.0, snowH + 260.0, hN) * (1.0 - smoothstep(0.42, 0.72, slope));
          diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.93, 0.95, 0.98), snow);
          diffuseColor.rgb *= 1.0 - uWet * 0.25;
        }`);
    };
    mat.customProgramCacheKey = () => 'terrain-v1';
    this.material = mat;
  }

  // ---------------------------------------------------------------- gemeinsamer Indexpuffer
  buildIndex() {
    const V = R + 1;
    const idx = [];
    for (let j = 0; j < R; j++) for (let i = 0; i < R; i++) {
      const a = j * V + i, b = a + 1, c = a + V, d = c + 1;
      idx.push(a, c, b, b, c, d);   // Diagonale b–c entspricht groundAt()
    }
    // Schürzen: 4 Kanten, zusätzliche Vertices ab Index V*V
    const base = V * V;
    const edge = (k) => { // k-ter Schürzen-Vertex
      return base + k;
    };
    // Reihenfolge der Kantenpunkte: oben (j=0), rechts (i=R), unten (j=R), links (i=0)
    const ring = [];
    for (let i = 0; i <= R; i++) ring.push(0 * V + i);
    for (let j = 0; j <= R; j++) ring.push(j * V + R);
    for (let i = R; i >= 0; i--) ring.push(R * V + i);
    for (let j = R; j >= 0; j--) ring.push(j * V + 0);
    this.skirtRing = ring;
    for (let k = 0; k < ring.length - 1; k++) {
      const a = ring[k], b = ring[k + 1], sa = edge(k), sb = edge(k + 1);
      idx.push(a, sa, b, b, sa, sb);
      idx.push(a, b, sa, b, sb, sa); // beidseitig, damit Schürzen aus jeder Richtung Lücken schließen
    }
    this.vertCount = base + ring.length;
    this.index = new THREE.BufferAttribute(new Uint32Array(idx), 1);
  }

  nodeKey(l, i, j) { return l * 1e8 + j * 1e4 + i; }

  buildNode(l, i, j) {
    const size = SIZE / Math.pow(2, l);
    const sp = size / R;
    const x0 = -HALF + i * size, z0 = -HALF + j * size;
    const cx = x0 + size / 2, cz = z0 + size / 2;
    const V = R + 1, E = V + 2;
    // Höhen inkl. Rand für Normalen
    const hs = new Float32Array(E * E);
    for (let b = 0; b < E; b++) for (let a = 0; a < E; a++) {
      hs[b * E + a] = this.heightAt(x0 + (a - 1) * sp, z0 + (b - 1) * sp);
    }
    const pos = new Float32Array(this.vertCount * 3);
    const nrm = new Float32Array(this.vertCount * 3);
    const uv = new Float32Array(this.vertCount * 2);
    let minY = 1e9, maxY = -1e9;
    for (let b = 0; b < V; b++) for (let a = 0; a < V; a++) {
      const k = b * V + a;
      const x = x0 + a * sp, z = z0 + b * sp;
      const h = Math.max(hs[(b + 1) * E + a + 1], -150);
      pos[k * 3] = x - cx; pos[k * 3 + 1] = h; pos[k * 3 + 2] = z - cz;
      const hl = hs[(b + 1) * E + a], hr = hs[(b + 1) * E + a + 2], hd = hs[b * E + a + 1], hu = hs[(b + 2) * E + a + 1];
      let nx = (hl - hr) / (2 * sp), nz = (hd - hu) / (2 * sp);
      const len = Math.hypot(nx, 1, nz);
      nrm[k * 3] = nx / len; nrm[k * 3 + 1] = 1 / len; nrm[k * 3 + 2] = nz / len;
      uv[k * 2] = (x + HALF) / SIZE; uv[k * 2 + 1] = 1 - (z + HALF) / SIZE;
      if (h < minY) minY = h; if (h > maxY) maxY = h;
    }
    const drop = sp * 0.5 + 30;
    const base = V * V;
    this.skirtRing.forEach((src, k) => {
      const t = base + k;
      pos[t * 3] = pos[src * 3]; pos[t * 3 + 1] = pos[src * 3 + 1] - drop; pos[t * 3 + 2] = pos[src * 3 + 2];
      nrm[t * 3] = nrm[src * 3]; nrm[t * 3 + 1] = nrm[src * 3 + 1]; nrm[t * 3 + 2] = nrm[src * 3 + 2];
      uv[t * 2] = uv[src * 2]; uv[t * 2 + 1] = uv[src * 2 + 1];
    });
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('normal', new THREE.BufferAttribute(nrm, 3));
    geo.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
    geo.setIndex(this.index);
    geo.boundingBox = new THREE.Box3(new THREE.Vector3(-size / 2, minY - drop, -size / 2), new THREE.Vector3(size / 2, maxY, size / 2));
    geo.boundingSphere = new THREE.Sphere(new THREE.Vector3(0, (minY + maxY) / 2, 0), Math.hypot(size / 2, size / 2, (maxY - minY) / 2 + drop));
    const mesh = new THREE.Mesh(geo, this.material);
    mesh.position.set(cx, 0, cz);
    mesh.receiveShadow = true;
    mesh.matrixAutoUpdate = false;
    mesh.updateMatrix();
    mesh.visible = false;
    this.group.add(mesh);
    return { mesh, l, i, j, cx, cz, size, minY, maxY, used: 0 };
  }

  getNode(l, i, j, build) {
    const k = this.nodeKey(l, i, j);
    let n = this.nodes.get(k);
    if (!n && build) { n = this.buildNode(l, i, j); this.nodes.set(k, n); }
    return n;
  }

  /** Quadtree aktualisieren; budgetMs begrenzt Neuaufbau pro Frame */
  update(camPos, budgetMs = 5) {
    this.frame++;
    const t0 = performance.now();
    const want = [];
    const need = [];
    const split = (l, i, j) => {
      const size = SIZE / Math.pow(2, l);
      const cx = -HALF + (i + 0.5) * size, cz = -HALF + (j + 0.5) * size;
      const dx = Math.max(Math.abs(camPos.x - cx) - size / 2, 0), dz = Math.max(Math.abs(camPos.z - cz) - size / 2, 0);
      const dy = Math.max(camPos.y - 1500, 0);
      const d = Math.sqrt(dx * dx + dz * dz + dy * dy);
      return l < MAX_LEVEL && d < size * 1.25;
    };
    const visit = (l, i, j) => {
      if (split(l, i, j)) {
        const kids = [[l + 1, i * 2, j * 2], [l + 1, i * 2 + 1, j * 2], [l + 1, i * 2, j * 2 + 1], [l + 1, i * 2 + 1, j * 2 + 1]];
        const ready = kids.every(([a, b, c]) => this.nodes.has(this.nodeKey(a, b, c)));
        if (ready) { kids.forEach(k => visit(...k)); return; }
        kids.forEach(k => need.push(k));
      }
      want.push([l, i, j]);
    };
    // Wurzel in 4×4 Knoten der Stufe 2 aufteilen (bessere Grundauflösung)
    for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) {
      if (!this.nodes.has(this.nodeKey(2, i, j))) this.getNode(2, i, j, true);
      visit(2, i, j);
    }
    for (const n of this.nodes.values()) n.mesh.visible = false;
    for (const [l, i, j] of want) { const n = this.getNode(l, i, j, true); n.mesh.visible = true; n.used = this.frame; }
    // fehlende Kinder bauen (nächste zuerst)
    need.sort((a, b) => b[0] - a[0]);
    for (const k of need) {
      if (performance.now() - t0 > budgetMs) break;
      this.getNode(k[0], k[1], k[2], true).used = this.frame;
    }
    // Aufräumen
    if (this.nodes.size > 700) {
      for (const [k, n] of this.nodes) {
        if (n.l > 2 && this.frame - n.used > 300) { this.group.remove(n.mesh); n.mesh.geometry.dispose(); this.nodes.delete(k); }
      }
    }
    // Wasser folgt der Kamera
    this.water.position.set(camPos.x, 0, camPos.z);
    this.cityLights.visible = this.nightFactor > 0.05;
  }

  /** Alle für eine Position benötigten Knoten sofort erzeugen (beim Spawnen) */
  prebuild(camPos) {
    for (let k = 0; k < 12; k++) this.update(camPos, 1e9);
  }

  // ---------------------------------------------------------------- Wasser
  buildWater() {
    const NS = 256;
    const c = makeCanvas(NS, NS), ctx = c.getContext('2d');
    const id = ctx.createImageData(NS, NS);
    const hgt = new Float32Array(NS * NS);
    const waves = [];
    const rnd = mulberry32(3);
    for (let k = 0; k < 24; k++) waves.push({ kx: Math.round((rnd() - 0.5) * 16), ky: Math.round((rnd() - 0.5) * 16), a: 0.4 + rnd(), p: rnd() * 6.28 });
    for (let y = 0; y < NS; y++) for (let x = 0; x < NS; x++) {
      let h = 0;
      for (const w of waves) h += Math.sin((w.kx * x + w.ky * y) / NS * Math.PI * 2 + w.p) * w.a / (1 + Math.hypot(w.kx, w.ky) * 0.25);
      hgt[y * NS + x] = h;
    }
    for (let y = 0; y < NS; y++) for (let x = 0; x < NS; x++) {
      const l = hgt[y * NS + (x - 1 + NS) % NS], r = hgt[y * NS + (x + 1) % NS];
      const d = hgt[((y - 1 + NS) % NS) * NS + x], u = hgt[((y + 1) % NS) * NS + x];
      const nx = (l - r) * 0.5, ny = (d - u) * 0.5, nz = 1;
      const len = Math.hypot(nx, ny, nz);
      const k = (y * NS + x) * 4;
      id.data[k] = (nx / len * 0.5 + 0.5) * 255; id.data[k + 1] = (ny / len * 0.5 + 0.5) * 255; id.data[k + 2] = (nz / len * 0.5 + 0.5) * 255; id.data[k + 3] = 255;
    }
    ctx.putImageData(id, 0, 0);
    const ntex = canvasTexture(c, { repeat: true, srgb: false, aniso: 8 });
    this.waterUniforms = {
      uNormal: { value: ntex }, uTime: { value: 0 }, uChop: { value: 1 }, uDeep: { value: new THREE.Color(0x0b2a3c) },
      uWaterLight: { value: 1 }
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
      vertexShader: `
        #include <common>
        #include <fog_pars_vertex>
        #include <logdepthbuf_pars_vertex>
        varying vec3 vWPos;
        void main() {
          vec4 wp = modelMatrix * vec4(position, 1.0);
          vWPos = wp.xyz;
          vec4 mvPosition = viewMatrix * wp;
          gl_Position = projectionMatrix * mvPosition;
          #include <logdepthbuf_vertex>
          #include <fog_vertex>
        }`,
      fragmentShader: `
        #include <common>
        #include <fog_pars_fragment>
        #include <logdepthbuf_pars_fragment>
        uniform sampler2D uNormal;
        uniform float uTime;
        uniform float uChop;
        uniform vec3 uDeep;
        uniform float uWaterLight;
        varying vec3 vWPos;
        ${SKY_GLSL}
        void main() {
          #include <logdepthbuf_fragment>
          vec3 toCam = cameraPosition - vWPos;
          float dist = length(toCam);
          vec3 V = toCam / dist;
          vec2 uv = vWPos.xz;
          vec3 n1 = texture2D(uNormal, uv / 210.0 + uTime * vec2(0.011, 0.007)).xyz * 2.0 - 1.0;
          vec3 n2 = texture2D(uNormal, uv / 53.0 - uTime * vec2(0.017, 0.023)).xyz * 2.0 - 1.0;
          vec3 n3 = texture2D(uNormal, uv / 1300.0 + uTime * vec2(-0.002, 0.003)).xyz * 2.0 - 1.0;
          vec2 nxy = (n1.xy + n2.xy * 0.55 + n3.xy * 0.9) * uChop;
          float flatK = 2.2 + dist / 2500.0;
          vec3 n = normalize(vec3(nxy.x, flatK, nxy.y));
          float fres = 0.02 + 0.98 * pow(1.0 - max(dot(n, V), 0.0), 5.0);
          vec3 Rf = reflect(-V, n);
          Rf.y = abs(Rf.y);
          vec3 sky = skyColor(Rf);
          vec3 col = mix(uDeep * uWaterLight, sky, clamp(fres, 0.0, 1.0));
          float sd = max(dot(Rf, uSunDir), 0.0);
          col += uSunColor * uSunVis * (pow(sd, 900.0) * 6.0 + pow(sd, 90.0) * 0.35);
          float md = max(dot(Rf, uMoonDir), 0.0);
          col += vec3(0.6, 0.7, 0.9) * uNight * pow(md, 300.0) * 2.0;
          gl_FragColor = vec4(col, 1.0);
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
          #include <fog_fragment>
        }`,
      fog: true
    });
    this.waterMat = mat;
    const geo = new THREE.PlaneGeometry(2.6e6, 2.6e6, 1, 1);
    geo.rotateX(-Math.PI / 2);
    this.water = new THREE.Mesh(geo, mat);
    this.water.frustumCulled = false;
    this.water.renderOrder = -1;
    this.scene.add(this.water);
  }

  linkSkyUniforms(skyUniforms) {
    Object.assign(this.waterMat.uniforms, skyUniforms, this.waterUniforms);
  }

  // ---------------------------------------------------------------- Stadtlichter (Punkte)
  buildCityLights() {
    const rnd = mulberry32(11);
    const pts = [], cols = [];
    const count = this.quality === 'niedrig' ? 0.4 : 1;
    const cityP = CITIES.map(c => ({ ...project(c[1], c[2]), s: c[3] }));
    const add = (x, z, warm) => {
      const h = this.naturalHeight(x, z);
      if (h < 0) return;
      pts.push(x, h + 25, z);
      const w = warm ? [1.0, 0.72 + rnd() * 0.15, 0.38 + rnd() * 0.2] : [0.95, 0.95, 1.0];
      cols.push(...w);
    };
    for (const c of cityP) {
      const n = Math.floor((120 + c.s * 260) * count);
      const rad = 650 + c.s * 480;
      for (let k = 0; k < n; k++) {
        const a = rnd() * Math.PI * 2, r = Math.pow(rnd(), 0.65) * rad * 1.8;
        add(c.x + Math.cos(a) * r, c.z + Math.sin(a) * r, rnd() > 0.12);
      }
    }
    // Straßennetz zwischen benachbarten Städten
    for (let a = 0; a < cityP.length; a++) for (let b = a + 1; b < cityP.length; b++) {
      const A = cityP[a], B = cityP[b];
      const d = Math.hypot(A.x - B.x, A.z - B.z);
      if (d > 60000) continue;
      const n = Math.floor(d / 700 * count);
      const wob = (rnd() - 0.5) * 0.15;
      for (let k = 0; k < n; k++) {
        const t = k / n;
        const off = Math.sin(t * Math.PI) * d * wob;
        const nx = -(B.z - A.z) / d, nz = (B.x - A.x) / d;
        add(lerp(A.x, B.x, t) + nx * off, lerp(A.z, B.z, t) + nz * off, true);
      }
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
    geo.setAttribute('color', new THREE.Float32BufferAttribute(cols, 3));
    this.cityLightsMat = makeLightPointsMaterial({ size: 60, minPx: 1.2, maxPx: 3.5 });
    this.cityLights = new THREE.Points(geo, this.cityLightsMat);
    this.cityLights.frustumCulled = false;
    this.cityLights.visible = false;
    this.scene.add(this.cityLights);
    this.nightFactor = 0;
  }

  setNight(f, wet, glow = f) {
    this.nightFactor = glow;
    this.material.emissiveIntensity = glow * 1.1;
    this.cityLightsMat.uniforms.uIntensity.value = glow;
    this.terrainUniforms.uWet.value = wet ? 1 : 0;
  }
}

// ------------------------------------------------------------------ Hilfen
function boxBlur(src, n, radius, passes) {
  let a = Float32Array.from(src), b = new Float32Array(src.length);
  for (let p = 0; p < passes; p++) {
    for (let y = 0; y < n; y++) {
      let acc = 0;
      for (let x = -radius; x <= radius; x++) acc += a[y * n + clamp(x, 0, n - 1)];
      for (let x = 0; x < n; x++) {
        b[y * n + x] = acc / (2 * radius + 1);
        acc += a[y * n + clamp(x + radius + 1, 0, n - 1)] - a[y * n + clamp(x - radius, 0, n - 1)];
      }
    }
    for (let x = 0; x < n; x++) {
      let acc = 0;
      for (let y = -radius; y <= radius; y++) acc += b[clamp(y, 0, n - 1) * n + x];
      for (let y = 0; y < n; y++) {
        a[y * n + x] = acc / (2 * radius + 1);
        acc += b[clamp(y + radius + 1, 0, n - 1) * n + x] - b[clamp(y - radius, 0, n - 1) * n + x];
      }
    }
  }
  return a;
}

/** Punktlicht-Material mit Mindest-Pixelgröße (für Lichter, die aus großer Distanz sichtbar bleiben) */
export function makeLightPointsMaterial({ size = 4, minPx = 2, maxPx = 40, additive = true, intensity = 1 } = {}) {
  return new THREE.ShaderMaterial({
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {
      uSize: { value: size }, uMinPx: { value: minPx }, uMaxPx: { value: maxPx }, uScale: { value: 600 }, uIntensity: { value: intensity }
    }]),
    vertexShader: `
      #include <common>
      #include <fog_pars_vertex>
      #include <logdepthbuf_pars_vertex>
      attribute vec3 color;
      attribute float psize;
      varying vec3 vCol;
      uniform float uSize, uMinPx, uMaxPx, uScale;
      void main() {
        vCol = color;
        vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
        gl_Position = projectionMatrix * mvPosition;
        float s = uSize;
        #ifdef USE_PSIZE
          s *= psize;
        #endif
        gl_PointSize = clamp(s * uScale / max(-mvPosition.z, 0.1), uMinPx, uMaxPx);
        #ifdef USE_PSIZE
          if (psize <= 0.0) gl_PointSize = 0.0;
        #endif
        #include <logdepthbuf_vertex>
        #include <fog_vertex>
      }`,
    fragmentShader: `
      #include <common>
      #include <fog_pars_fragment>
      #include <logdepthbuf_pars_fragment>
      varying vec3 vCol;
      uniform float uIntensity;
      void main() {
        #include <logdepthbuf_fragment>
        vec2 c = gl_PointCoord - 0.5;
        float d = length(c) * 2.0;
        float a = smoothstep(1.0, 0.0, d);
        a = a * a;
        if (a < 0.01) discard;
        gl_FragColor = vec4(vCol * uIntensity * (0.6 + 1.4 * a), a * uIntensity);
        #include <fog_fragment>
      }`,
    transparent: true, depthWrite: false, fog: true,
    blending: additive ? THREE.AdditiveBlending : THREE.NormalBlending
  });
}

export { SIZE as WORLD_SIZE, HALF as WORLD_HALF };
