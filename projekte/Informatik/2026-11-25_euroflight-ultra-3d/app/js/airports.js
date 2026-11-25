// EuroFlight Ultra 3D – Flughäfen: Bahnen mit Markierungen, Rollwege, Terminals, Tower, Befeuerung, PAPI
import * as THREE from 'three';
import { DEG, clamp, lerp, makeCanvas, canvasTexture, mulberry32 } from './util.js';
import { makeLightPointsMaterial } from './terrain.js';
import { simpleAirlinerGeometry, simpleMaterial } from './models.js';

const BUILD_DIST = 42000, DROP_DIST = 60000;

// ------------------------------------------------------------------ Texturen
function asphalt(ctx, w, h, base = 58, seed = 1) {
  const rnd = mulberry32(seed);
  ctx.fillStyle = `rgb(${base},${base + 1},${base + 3})`; ctx.fillRect(0, 0, w, h);
  const id = ctx.getImageData(0, 0, w, h);
  for (let i = 0; i < id.data.length; i += 4) {
    const n = (rnd() - 0.5) * 22;
    id.data[i] += n; id.data[i + 1] += n; id.data[i + 2] += n;
  }
  ctx.putImageData(id, 0, 0);
  // Flickstellen
  for (let i = 0; i < 18; i++) { ctx.fillStyle = `rgba(${rnd() > 0.5 ? 40 : 80},${rnd() > 0.5 ? 42 : 82},${rnd() > 0.5 ? 46 : 85},0.25)`; ctx.fillRect(rnd() * w, rnd() * h, 10 + rnd() * w * 0.4, 6 + rnd() * h * 0.1); }
}

let bodyTex = null;
function runwayBodyTexture() {
  if (bodyTex) return bodyTex;
  const W = 256, H = 512, c = makeCanvas(W, H), ctx = c.getContext('2d');
  asphalt(ctx, W, H, 60, 3);
  const rnd = mulberry32(9);
  // Reifenspuren entlang der Mitte (gleichmäßig verteilt)
  for (let i = 0; i < 40; i++) {
    const x = W / 2 + (rnd() - 0.5) * W * 0.35;
    ctx.strokeStyle = `rgba(20,20,22,${0.05 + rnd() * 0.08})`; ctx.lineWidth = 2 + rnd() * 4;
    ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x + (rnd() - 0.5) * 6, H); ctx.stroke();
  }
  // Randlinien und Mittellinie (30 m Strich, 20 m Lücke pro 50 m)
  ctx.fillStyle = '#e8e8e2';
  ctx.fillRect(4, 0, 4, H); ctx.fillRect(W - 8, 0, 4, H);
  ctx.fillRect(W / 2 - 2.5, 0, 5, H * 0.6);
  bodyTex = canvasTexture(c, { repeat: true, aniso: 16 });
  return bodyTex;
}

function runwayEndTexture(id, wid) {
  // Kanvas: unten = Schwelle, oben = Richtung Bahnmitte; deckt 420 m ab
  const W = 256, H = 2048, c = makeCanvas(W, H), ctx = c.getContext('2d');
  asphalt(ctx, W, H, 56, id.charCodeAt(0) * 7 + (id.charCodeAt(1) || 0));
  const pxM = H / 420, pxW = W / wid;
  const Y = (m) => H - m * pxM;
  const paint = '#ecece6';
  // Reifenabrieb im Aufsetzbereich (250–420 m)
  const rnd = mulberry32(id.length * 31 + id.charCodeAt(0));
  for (let i = 0; i < 260; i++) {
    const side = rnd() < 0.5 ? -1 : 1;
    const x = W / 2 + side * (5.5 + (rnd() - 0.5) * 4) * pxW + (rnd() - 0.5) * 3 * pxW;
    const y0 = Y(240 + rnd() * 180), len = (15 + rnd() * 60) * pxM;
    ctx.strokeStyle = `rgba(14,14,16,${0.08 + rnd() * 0.18})`; ctx.lineWidth = 2 + rnd() * 5;
    ctx.beginPath(); ctx.moveTo(x, y0); ctx.lineTo(x + (rnd() - 0.5) * 8, y0 - len); ctx.stroke();
  }
  for (let i = 0; i < 70; i++) { const x = W / 2 + (rnd() - 0.5) * 16 * pxW; ctx.fillStyle = `rgba(10,10,12,${0.05 + rnd() * 0.08})`; ctx.fillRect(x, Y(260 + rnd() * 160), 4 + rnd() * 10, 30 + rnd() * 120); }
  ctx.fillStyle = paint;
  // Randlinien
  ctx.fillRect(4, 0, 4, H); ctx.fillRect(W - 8, 0, 4, H);
  // Schwellenbalken
  ctx.fillRect(4, Y(1.8), W - 8, 1.8 * pxM);
  // Piano Keys (30 m lang, 1,8 m breit)
  const keys = wid >= 60 ? 8 : wid >= 45 ? 6 : 4;
  for (let i = 0; i < keys; i++) {
    for (const s of [-1, 1]) {
      const x = W / 2 + s * (3 + i * 3.6) * pxW - (s < 0 ? 1.8 * pxW : 0);
      ctx.fillRect(x, Y(36), 1.8 * pxW, 30 * pxM);
    }
  }
  // Bahnbezeichnung (Ziffern ~ 9 m hoch)
  const num = id.replace(/[LCR]/g, ''), letter = (id.match(/[LCR]/) || [''])[0];
  ctx.save(); ctx.textAlign = 'center'; ctx.textBaseline = 'alphabetic';
  ctx.font = `bold ${Math.round(9 * pxM * 1.25)}px "Arial Narrow", Arial, sans-serif`;
  ctx.translate(W / 2, Y(54)); ctx.scale(1.0, 1.0);
  ctx.fillText(num, 0, 0);
  ctx.restore();
  if (letter) { ctx.save(); ctx.textAlign = 'center'; ctx.font = `bold ${Math.round(9 * pxM * 1.25)}px Arial, sans-serif`; ctx.fillText(letter, W / 2, Y(42)); ctx.restore(); }
  // Mittellinie ab 80 m
  for (let m = 80; m < 420; m += 50) ctx.fillRect(W / 2 - 2.5, Y(m + 30), 5, 30 * pxM);
  // Aufsetzzonen-Markierungen (150 m: 3 Balken, 300 m: Zielpunkt, 360 m)
  const tdz = (m, n) => { for (const s of [-1, 1]) for (let i = 0; i < n; i++) { const x = W / 2 + s * (6 + i * 3) * pxW - (s < 0 ? 1.8 * pxW : 0); ctx.fillRect(x, Y(m + 22.5), 1.8 * pxW, 22.5 * pxM); } };
  tdz(150, 3); tdz(450 - 80, 2);
  for (const s of [-1, 1]) { const x = W / 2 + s * 9 * pxW - (s < 0 ? 10 * pxW : 0); ctx.fillRect(x, Y(345), 10 * pxW, 45 * pxM); }
  return canvasTexture(c, { aniso: 16 });
}

let taxiTex = null;
function taxiwayTexture() {
  if (taxiTex) return taxiTex;
  const c = makeCanvas(128, 256), ctx = c.getContext('2d');
  asphalt(ctx, 128, 256, 66, 5);
  ctx.fillStyle = '#e8b81c'; ctx.fillRect(62, 0, 4, 256);
  ctx.fillRect(3, 0, 3, 256); ctx.fillRect(122, 0, 3, 256);
  taxiTex = canvasTexture(c, { repeat: true, aniso: 8 });
  return taxiTex;
}
let apronTex = null;
function apronTexture() {
  if (apronTex) return apronTex;
  const c = makeCanvas(256, 256), ctx = c.getContext('2d');
  ctx.fillStyle = '#9a9c98'; ctx.fillRect(0, 0, 256, 256);
  const rnd = mulberry32(12);
  const id = ctx.getImageData(0, 0, 256, 256);
  for (let i = 0; i < id.data.length; i += 4) { const n = (rnd() - 0.5) * 14; id.data[i] += n; id.data[i + 1] += n; id.data[i + 2] += n; }
  ctx.putImageData(id, 0, 0);
  ctx.strokeStyle = 'rgba(60,60,60,0.35)'; ctx.lineWidth = 1;
  for (let i = 0; i <= 256; i += 32) { ctx.beginPath(); ctx.moveTo(i, 0); ctx.lineTo(i, 256); ctx.stroke(); ctx.beginPath(); ctx.moveTo(0, i); ctx.lineTo(256, i); ctx.stroke(); }
  for (let i = 0; i < 10; i++) { ctx.fillStyle = 'rgba(40,40,40,0.15)'; ctx.beginPath(); ctx.ellipse(rnd() * 256, rnd() * 256, 10 + rnd() * 25, 5 + rnd() * 10, rnd() * 3, 0, 6.3); ctx.fill(); }
  apronTex = canvasTexture(c, { repeat: true, aniso: 8 });
  return apronTex;
}
let facadeTex = null, facadeEm = null;
function facadeTextures() {
  if (facadeTex) return [facadeTex, facadeEm];
  const W = 512, H = 128;
  const c = makeCanvas(W, H), ctx = c.getContext('2d');
  const e = makeCanvas(W, H), ectx = e.getContext('2d');
  const g = ctx.createLinearGradient(0, 0, 0, H); g.addColorStop(0, '#5f7f95'); g.addColorStop(1, '#2d4352');
  ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  ectx.fillStyle = '#000'; ectx.fillRect(0, 0, W, H);
  const rnd = mulberry32(4);
  ctx.fillStyle = '#c8ccd0';
  for (let x = 0; x < W; x += 16) ctx.fillRect(x, 0, 2, H);
  for (let y = 0; y < H; y += 32) ctx.fillRect(0, y, W, 3);
  for (let x = 0; x < W; x += 16) for (let y = 0; y < H; y += 32) if (rnd() < 0.7) { ectx.fillStyle = `rgba(255,${200 + rnd() * 40 | 0},150,${0.5 + rnd() * 0.5})`; ectx.fillRect(x + 2, y + 3, 14, 29); }
  facadeTex = canvasTexture(c, { repeat: true, aniso: 8 });
  facadeEm = canvasTexture(e, { repeat: true, aniso: 8 });
  return [facadeTex, facadeEm];
}

const shared = {};
function sharedMats() {
  if (shared.ok) return shared;
  shared.ok = true;
  shared.taxi = new THREE.MeshStandardMaterial({ map: taxiwayTexture(), roughness: 0.92 });
  shared.apron = new THREE.MeshStandardMaterial({ map: apronTexture(), roughness: 0.9 });
  const [f, fe] = facadeTextures();
  shared.facade = new THREE.MeshStandardMaterial({ map: f, emissiveMap: fe, emissive: 0xffffff, emissiveIntensity: 0, roughness: 0.15, metalness: 0.6 });
  shared.roof = new THREE.MeshStandardMaterial({ color: 0xb4b8bc, roughness: 0.8, metalness: 0.2 });
  shared.concrete = new THREE.MeshStandardMaterial({ color: 0xd2d0c8, roughness: 0.85 });
  shared.hangar = new THREE.MeshStandardMaterial({ color: 0x8f9aa4, roughness: 0.6, metalness: 0.4 });
  shared.bridge = new THREE.MeshStandardMaterial({ color: 0xc6cacc, roughness: 0.5, metalness: 0.4 });
  shared.glass = new THREE.MeshStandardMaterial({ color: 0x1d3a4a, roughness: 0.05, metalness: 0.9, emissive: 0x335544, emissiveIntensity: 0 });
  shared.radar = new THREE.MeshStandardMaterial({ color: 0xeeeeee, roughness: 0.5, metalness: 0.3 });
  shared.tree = new THREE.MeshStandardMaterial({ color: 0x2f4f2a, roughness: 0.95 });
  shared.trunk = new THREE.MeshStandardMaterial({ color: 0x4a3626, roughness: 0.95 });
  shared.papiBox = new THREE.MeshStandardMaterial({ color: 0x333333, roughness: 0.6 });
  shared.simpleRwy = new THREE.MeshStandardMaterial({ color: 0x3e4044, roughness: 0.95 });
  return shared;
}

// ------------------------------------------------------------------ Manager
export class AirportManager {
  constructor(scene, airports, terrain) {
    this.scene = scene;
    this.airports = airports;
    this.terrain = terrain;
    this.built = new Map();
    this.night = 0;
    this.time = 0;
    sharedMats();
    this.buildFarObjects();
  }

  /** Vereinfachte Bahnen + Fernbefeuerung für alle Flughäfen (sichtbar aus großer Entfernung) */
  buildFarObjects() {
    const pos = [], col = [];
    this.simple = [];
    for (const ap of this.airports) {
      const g = new THREE.Group();
      for (const r of ap.runways) {
        const m = new THREE.Mesh(new THREE.PlaneGeometry(r.w, r.len), shared.simpleRwy);
        m.rotation.x = -Math.PI / 2;
        const holder = new THREE.Group();
        holder.position.set(r.center.x, ap.elev + 0.05, r.center.z);
        holder.rotation.y = -r.hdg * DEG;
        holder.add(m);
        g.add(holder);
        for (let d = -r.len / 2; d <= r.len / 2; d += 150) {
          for (const s of [-1, 1]) {
            pos.push(r.center.x + r.dir.x * d + r.dir.z * s * r.w / 2, ap.elev + 1.5, r.center.z + r.dir.z * d - r.dir.x * s * r.w / 2);
            col.push(1, 0.92, 0.75);
          }
        }
        // Anflugbefeuerung grob
        for (const e of r.ends) {
          const ex = Math.sin(e.hdg * DEG), ez = -Math.cos(e.hdg * DEG);
          for (let d = 60; d <= 900; d += 60) { pos.push(e.thr.x - ex * d, ap.elev + 2, e.thr.z - ez * d); col.push(1, 1, 1); }
        }
      }
      // Leuchtfeuer
      pos.push(ap.tower.x, ap.elev + ap.tower.h + 6, ap.tower.z); col.push(0.4, 1, 0.5);
      this.scene.add(g);
      this.simple.push(g);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    this.farMat = makeLightPointsMaterial({ size: 3, minPx: 1.6, maxPx: 6 });
    this.far = new THREE.Points(geo, this.farMat);
    this.far.frustumCulled = false;
    this.scene.add(this.far);
  }

  setNight(f) {
    this.night = f;
    this.farMat.uniforms.uIntensity.value = 0.25 + f * 0.9;
    shared.facade.emissiveIntensity = f * 1.2;
    shared.glass.emissiveIntensity = f * 1.5;
    for (const b of this.built.values()) {
      b.lightMat.uniforms.uIntensity.value = 0.35 + f * 0.85;
      b.lightMat.uniforms.uMinPx.value = 1.2 + f * 1.3;
    }
  }

  update(dt, camPos, eye) {
    this.time += dt;
    // Detailstufe nachladen/entladen (max. ein Aufbau pro Frame)
    let builtOne = false;
    for (const ap of this.airports) {
      const d = Math.hypot(camPos.x - ap.pos.x, camPos.z - ap.pos.z) - ap.extent;
      const b = this.built.get(ap.icao);
      if (!b && d < BUILD_DIST && !builtOne) { this.build(ap); builtOne = true; }
      else if (b && d > DROP_DIST) this.unbuild(ap);
    }
    this.far.visible = true;
    for (const b of this.built.values()) this.animate(b, dt, eye);
  }

  ensureBuilt(ap) { if (!this.built.has(ap.icao)) this.build(ap); }

  unbuild(ap) {
    const b = this.built.get(ap.icao);
    if (!b) return;
    this.scene.remove(b.group);
    b.group.traverse(o => { if (o.geometry && !o.userData.sharedGeo) o.geometry.dispose(); });
    b.textures.forEach(t => t.dispose());
    b.lightMat.dispose();
    this.built.delete(ap.icao);
    this.simple[ap.index].visible = true;
  }

  build(ap) {
    const S = sharedMats();
    const root = new THREE.Group();
    root.position.set(ap.pos.x, ap.elev, ap.pos.z);
    root.name = 'airport-' + ap.icao;
    const L = (x, z) => [x - ap.pos.x, z - ap.pos.z]; // lokale Koordinaten
    const textures = [];
    const lights = { pos: [], col: [], size: [] };
    const addLight = (x, y, z, r, g, b, s = 1) => { const [lx, lz] = L(x, z); lights.pos.push(lx, y, lz); lights.col.push(r, g, b); lights.size.push(s); };
    const rnd = mulberry32(ap.index * 97 + 13);
    const term = ap.terminal;
    const papis = [];
    const rabbits = [];

    // --- Bahnen
    for (const r of ap.runways) {
      const g = new THREE.Group();
      const [lx, lz] = L(r.center.x, r.center.z);
      g.position.set(lx, r.y, lz);
      g.rotation.y = -r.hdg * DEG;
      const endLen = 420;
      const bodyLen = r.len - 2 * endLen;
      const bodyGeo = new THREE.PlaneGeometry(r.w, bodyLen);
      const uv = bodyGeo.getAttribute('uv');
      for (let i = 0; i < uv.count; i++) uv.setY(i, uv.getY(i) * bodyLen / 50);
      bodyGeo.rotateX(-Math.PI / 2);
      const body = new THREE.Mesh(bodyGeo, new THREE.MeshStandardMaterial({ map: runwayBodyTexture(), roughness: 0.88 }));
      body.receiveShadow = true;
      g.add(body);
      r.ends.forEach((e, k) => {
        const tex = runwayEndTexture(e.id, r.w);
        textures.push(tex);
        const geo = new THREE.PlaneGeometry(r.w, endLen);
        geo.rotateX(-Math.PI / 2);
        const m = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({ map: tex, roughness: 0.88 }));
        m.receiveShadow = true;
        if (k === 0) { m.position.z = r.len / 2 - endLen / 2; }
        else { m.position.z = -r.len / 2 + endLen / 2; m.rotation.y = Math.PI; }
        g.add(m);
      });
      root.add(g);

      // --- Befeuerung
      const dx = r.dir.x, dz = r.dir.z, nx = dz, nz = -dx; // n: rechts der ersten Richtung
      const P = (al, cr) => [r.center.x + dx * al + nx * cr, r.center.z + dz * al + nz * cr];
      const ly = r.y + 0.35;
      for (let al = -r.len / 2; al <= r.len / 2 + 1; al += 60) {
        const caution = (r.len / 2 - Math.abs(al)) < 600;
        for (const s of [-1, 1]) { const [x, z] = P(al, s * (r.w / 2 + 1.5)); addLight(x, ly, z, 1, caution ? 0.75 : 0.95, caution ? 0.3 : 0.8, 1); }
      }
      for (let al = -r.len / 2 + 15; al < r.len / 2; al += 30) {
        const toEnd = r.len / 2 - Math.abs(al);
        const red = toEnd < 300 || (toEnd < 900 && Math.round(al / 30) % 2 === 0);
        const [x, z] = P(al, 0); addLight(x, r.y + 0.12, z, 1, red ? 0.2 : 0.95, red ? 0.15 : 0.85, 0.7);
      }
      r.ends.forEach((e) => {
        const ex = Math.sin(e.hdg * DEG), ez = -Math.cos(e.hdg * DEG);
        const enx = -ez, enz = ex; // rechts der Landerichtung
        // Schwelle grün / Bahnende rot (gegenüberliegend sichtbar)
        for (let c2 = -r.w / 2; c2 <= r.w / 2; c2 += 3) {
          addLight(e.thr.x + enx * c2 - ex * 1, ly, e.thr.z + enz * c2 - ez * 1, 0.2, 1, 0.35, 1.1);
          addLight(e.thr.x + enx * c2 - ex * 4, ly, e.thr.z + enz * c2 - ez * 4, 1, 0.12, 0.1, 0.9);
        }
        // Aufsetzzonenbefeuerung
        for (let d = 60; d <= 900; d += 60) for (const s of [-1, 1]) for (let q = 0; q < 3; q++) addLight(e.thr.x + ex * d + enx * s * (9 + q * 1.5), r.y + 0.12, e.thr.z + ez * d + enz * s * (9 + q * 1.5), 1, 0.95, 0.85, 0.55);
        // Anflugbefeuerung (ALS) 900 m mit Querbalken
        for (let d = 30; d <= 900; d += 30) {
          const hgt = 0.6 + d * 0.004;
          for (let q = -2; q <= 2; q++) addLight(e.thr.x - ex * d + enx * q * 1.0, hgt, e.thr.z - ez * d + enz * q * 1.0, 1, 0.97, 0.9, 1.0);
          if (d === 300) for (let q = -15; q <= 15; q += 1.5) if (Math.abs(q) > 3) addLight(e.thr.x - ex * d + enx * q, hgt, e.thr.z - ez * d + enz * q, 1, 0.97, 0.9, 1.0);
        }
        // Lauflicht ("Rabbit")
        const rb = [];
        for (let d = 330; d <= 900; d += 30) rb.push(L(e.thr.x - ex * d, e.thr.z - ez * d).concat([2 + d * 0.004]));
        rabbits.push(rb);
        // PAPI links der Bahn, 330 m hinter der Schwelle
        const pd = 330;
        const papi = { lights: [], end: e };
        for (let i = 0; i < 4; i++) {
          const off = -(r.w / 2 + 15 + i * 9);
          const x = e.thr.x + ex * pd + enx * off, z = e.thr.z + ez * pd + enz * off;
          const angle = [3.5, 3.1667, 2.8333, 2.5][i];
          papi.lights.push({ x, z, y: ap.elev + 1.0, angle });
          const box = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.9, 1.0), S.papiBox);
          const [bx, bz] = L(x, z); box.position.set(bx, 0.45, bz); box.rotation.y = -e.hdg * DEG;
          root.add(box);
        }
        papis.push(papi);
      });

      // --- Parallelrollweg Richtung Terminal
      const tside = Math.sign((term.x - r.center.x) * nx + (term.z - r.center.z) * nz) || 1;
      const off = tside * (r.w / 2 + 160);
      const tw = 23;
      const tg = new THREE.Group();
      const [tlx, tlz] = L(...P(0, off));
      tg.position.set(tlx, 0.05 + r.idx * 0.01, tlz); tg.rotation.y = -r.hdg * DEG;
      const tgeo = new THREE.PlaneGeometry(tw, r.len);
      const tuv = tgeo.getAttribute('uv'); for (let i = 0; i < tuv.count; i++) tuv.setY(i, tuv.getY(i) * r.len / 25);
      tgeo.rotateX(-Math.PI / 2);
      const tm = new THREE.Mesh(tgeo, S.taxi); tm.receiveShadow = true; tg.add(tm);
      // Verbindungen
      for (let al = -r.len / 2 + 12; al <= r.len / 2 - 12; al += Math.max(600, r.len / 5)) {
        const cg = new THREE.PlaneGeometry(tw, Math.abs(off) - r.w / 2 + 2);
        cg.rotateX(-Math.PI / 2); cg.rotateY(Math.PI / 2);
        const cm = new THREE.Mesh(cg, S.taxi);
        const [cx2, cz2] = L(...P(al, tside * (r.w / 2 + (Math.abs(off) - r.w / 2) / 2)));
        cm.position.set(cx2, 0.04 + r.idx * 0.01, cz2); cm.rotation.y = -r.hdg * DEG;
        root.add(cm);
      }
      root.add(tg);
      for (let al = -r.len / 2; al <= r.len / 2; al += 60) for (const s of [-1, 1]) { const [x, z] = P(al, off + s * (tw / 2 + 1)); addLight(x, 0.4, z, 0.15, 0.35, 1, 0.8); }
    }

    // --- Vorfeld & Terminal
    const tdir = term.dir, tn = term.n; // tn zeigt zur Bahn
    const [tx, tz] = L(term.x, term.z);
    const rotY = -term.hdg * DEG;
    const apron = new THREE.Mesh(new THREE.PlaneGeometry(term.len + 260, term.apron + 40), S.apron);
    const auv = apron.geometry.getAttribute('uv'); for (let i = 0; i < auv.count; i++) auv.setXY(i, auv.getX(i) * (term.len + 260) / 40, auv.getY(i) * (term.apron + 40) / 40);
    apron.geometry.rotateX(-Math.PI / 2); apron.geometry.rotateY(Math.PI / 2);
    apron.position.set(tx + tn.x * (term.apron / 2 + 10), 0.07, tz + tn.z * (term.apron / 2 + 10));
    apron.rotation.y = rotY; apron.receiveShadow = true;
    root.add(apron);
    // Verbindung Vorfeld → Hauptbahn-Rollweg
    {
      const len = Math.max(term.distMain - term.apron - 200, 40);
      const lg = new THREE.PlaneGeometry(30, len); lg.rotateX(-Math.PI / 2);
      const lm = new THREE.Mesh(lg, S.taxi);
      lm.position.set(tx + tn.x * (term.apron + 20 + len / 2), 0.065, tz + tn.z * (term.apron + 20 + len / 2));
      lm.rotation.y = Math.atan2(-tn.x, -tn.z);
      root.add(lm);
    }
    const tb = new THREE.Mesh(new THREE.BoxGeometry(term.len, 22, term.depth), [S.facade, S.facade, S.roof, S.concrete, S.facade, S.facade]);
    // BoxGeometry: Länge entlang x → entlang Bahnrichtung drehen
    tb.geometry.rotateY(Math.PI / 2);
    const fuv = tb.geometry.getAttribute('uv'); for (let i = 0; i < fuv.count; i++) fuv.setX(i, fuv.getX(i) * term.len / 60);
    tb.position.set(tx - tn.x * term.depth * 0.1, 11, tz - tn.z * term.depth * 0.1);
    tb.rotation.y = rotY; tb.castShadow = true; tb.receiveShadow = true;
    root.add(tb);
    // Dachaufbauten
    for (let i = 0; i < 6; i++) {
      const hv = new THREE.Mesh(new THREE.BoxGeometry(12, 4, 8), S.roof);
      const a = (i / 5 - 0.5) * term.len * 0.8;
      hv.position.set(tx + tdir.x * a, 24, tz + tdir.z * a); hv.rotation.y = rotY; root.add(hv);
    }
    // Fluggastbrücken & geparkte Flugzeuge
    const stands = Math.floor(term.len / 78);
    const parked = [];
    for (let i = 0; i < stands; i++) {
      const a = (i - (stands - 1) / 2) * 78;
      const fx = tx + tdir.x * a + tn.x * term.depth / 2, fz = tz + tdir.z * a + tn.z * term.depth / 2;
      const bl = 28;
      const br = new THREE.Mesh(new THREE.BoxGeometry(3.6, 3.4, bl), S.bridge);
      br.position.set(fx + tn.x * bl / 2, 5.5, fz + tn.z * bl / 2);
      br.rotation.y = Math.atan2(tn.x, tn.z);
      br.castShadow = true; root.add(br);
      const col = new THREE.Mesh(new THREE.CylinderGeometry(0.5, 0.5, 4, 8), S.bridge);
      col.position.set(fx + tn.x * bl * 0.8, 2, fz + tn.z * bl * 0.8); root.add(col);
      if (rnd() < 0.8) {
        const variant = rnd() < 0.55 ? 'narrow' : rnd() < 0.7 ? 'wide' : 'quad';
        const geoInfo = simpleAirlinerGeometry(variant, [0x1d4f91, 0xc8102e, 0x0b6e4f, 0xf2a900, 0x5b2a86][Math.floor(rnd() * 5)]);
        const nose = geoInfo.length * 0.5 + bl - 4;
        parked.push({ geo: geoInfo, x: fx + tn.x * nose, z: fz + tn.z * nose, rot: Math.atan2(tn.x, tn.z) });
      }
    }
    // Geparkte Flugzeuge je Variante instanziert
    const byGeo = new Map();
    for (const p of parked) { if (!byGeo.has(p.geo)) byGeo.set(p.geo, []); byGeo.get(p.geo).push(p); }
    for (const [gi, list] of byGeo) {
      const im = new THREE.InstancedMesh(gi.geo, simpleMaterial, list.length);
      im.userData.sharedGeo = true;
      const gm = new THREE.InstancedMesh(gi.gearGeo, simpleMaterial, list.length);
      gm.userData.sharedGeo = true;
      const m4 = new THREE.Matrix4(), q = new THREE.Quaternion();
      list.forEach((p, i) => {
        q.setFromAxisAngle(new THREE.Vector3(0, 1, 0), p.rot);
        m4.compose(new THREE.Vector3(p.x, gi.gearH, p.z), q, new THREE.Vector3(1, 1, 1));
        im.setMatrixAt(i, m4); gm.setMatrixAt(i, m4);
      });
      im.castShadow = true; im.receiveShadow = true;
      root.add(im); root.add(gm);
    }
    // Vorfeld-Flutlichter
    for (let i = 0; i <= 4; i++) {
      const a = (i / 4 - 0.5) * term.len;
      const x = term.x + tdir.x * a + tn.x * (term.apron + 30), z = term.z + tdir.z * a + tn.z * (term.apron + 30);
      const [mx, mz] = L(x, z);
      const mast = new THREE.Mesh(new THREE.CylinderGeometry(0.4, 0.6, 28, 6), S.concrete); mast.position.set(mx, 14, mz); root.add(mast);
      addLight(x, 28.5, z, 1, 0.85, 0.6, 4);
    }
    // Hangars
    for (let i = 0; i < 3; i++) {
      const a = term.len / 2 + 160 + i * 110;
      const hx = tx - tdir.x * a, hz = tz - tdir.z * a;
      const hgeo = new THREE.CylinderGeometry(38, 38, 70, 18, 1, false, -Math.PI / 2, Math.PI);
      hgeo.rotateX(-Math.PI / 2);
      const h = new THREE.Mesh(hgeo, S.hangar);
      h.scale.set(1, 0.5, 1); h.castShadow = true;
      const hg = new THREE.Group(); hg.position.set(hx, 0, hz); hg.rotation.y = rotY + Math.PI / 2;
      hg.add(h);
      const wall = new THREE.Mesh(new THREE.BoxGeometry(76, 19, 1), S.roof); wall.position.set(0, 9.5, 35); hg.add(wall);
      root.add(hg);
    }

    // --- Kontrollturm mit rotierendem Radar
    const [twx, twz] = L(ap.tower.x, ap.tower.z);
    const H = ap.tower.h;
    const shaft = new THREE.Mesh(new THREE.CylinderGeometry(3.2, 4.5, H - 8, 16), S.concrete);
    shaft.position.set(twx, (H - 8) / 2, twz); shaft.castShadow = true; root.add(shaft);
    const cab = new THREE.Mesh(new THREE.CylinderGeometry(8.5, 6.5, 6, 8), S.glass);
    cab.position.set(twx, H - 5, twz); root.add(cab);
    const roofT = new THREE.Mesh(new THREE.CylinderGeometry(9.2, 9.2, 1.2, 8), S.roof);
    roofT.position.set(twx, H - 1.4, twz); root.add(roofT);
    const ped = new THREE.Mesh(new THREE.CylinderGeometry(0.8, 1, 3, 8), S.roof); ped.position.set(twx, H + 0.7, twz); root.add(ped);
    const radar = new THREE.Group(); radar.position.set(twx, H + 2.6, twz);
    const dish = new THREE.Mesh(new THREE.BoxGeometry(9, 1.6, 0.5), S.radar); dish.rotation.x = -0.25; radar.add(dish);
    root.add(radar);
    addLight(ap.tower.x, H + 4.5, ap.tower.z, 1, 0.1, 0.1, 1.5);

    // --- Bäume rund um den Flughafen (instanziert)
    const treeCount = 450;
    const cone = new THREE.ConeGeometry(4, 13, 7); cone.translate(0, 9, 0);
    const trees = new THREE.InstancedMesh(cone, S.tree, treeCount);
    const trunkG = new THREE.CylinderGeometry(0.5, 0.6, 3, 5); trunkG.translate(0, 1.5, 0);
    const trunks = new THREE.InstancedMesh(trunkG, S.trunk, treeCount);
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), sc = new THREE.Vector3();
    let placed = 0;
    for (let k = 0; k < treeCount * 4 && placed < treeCount; k++) {
      const a = rnd() * Math.PI * 2, rr = ap.r1 * (0.55 + rnd() * 0.7);
      const x = ap.pos.x + Math.cos(a) * rr, z = ap.pos.z + Math.sin(a) * rr;
      if (this.clearOf(ap, x, z, 220)) {
        const h = this.terrain.heightAt(x, z);
        if (h < 0.5) continue;
        const s = 0.7 + rnd() * 0.8;
        q.setFromAxisAngle(new THREE.Vector3(0, 1, 0), rnd() * 6.28);
        sc.set(s, s * (0.8 + rnd() * 0.5), s);
        m4.compose(new THREE.Vector3(x - ap.pos.x, h - ap.elev, z - ap.pos.z), q, sc);
        trees.setMatrixAt(placed, m4); trunks.setMatrixAt(placed, m4);
        placed++;
      }
    }
    trees.count = placed; trunks.count = placed;
    trees.castShadow = true;
    root.add(trees); root.add(trunks);

    // --- Lichter als ein Punktobjekt
    const lg = new THREE.BufferGeometry();
    lg.setAttribute('position', new THREE.Float32BufferAttribute(lights.pos, 3));
    lg.setAttribute('color', new THREE.Float32BufferAttribute(lights.col, 3));
    lg.setAttribute('psize', new THREE.Float32BufferAttribute(lights.size, 1));
    const lightMat = makeLightPointsMaterial({ size: 1.6, minPx: 1.2, maxPx: 26 });
    lightMat.defines = { USE_PSIZE: '' };
    const lp = new THREE.Points(lg, lightMat); lp.frustumCulled = false;
    root.add(lp);
    // PAPI und Lauflicht dynamisch
    const pn = papis.length * 4, rn = rabbits.reduce((s, r) => s + r.length, 0);
    const dg = new THREE.BufferGeometry();
    const dpos = new Float32Array((pn + rn) * 3), dcol = new Float32Array((pn + rn) * 3), dsz = new Float32Array(pn + rn);
    let k = 0;
    for (const p of papis) for (const l of p.lights) { const [x, z] = L(l.x, l.z); dpos.set([x, 1.0, z], k * 3); dcol.set([1, 1, 1], k * 3); dsz[k] = 2.2; k++; }
    for (const rb of rabbits) for (const [x, z, y] of rb) { dpos.set([x, y, z], k * 3); dcol.set([1, 1, 1], k * 3); dsz[k] = 0; k++; }
    dg.setAttribute('position', new THREE.BufferAttribute(dpos, 3));
    const dcolA = new THREE.BufferAttribute(dcol, 3), dszA = new THREE.BufferAttribute(dsz, 1);
    dg.setAttribute('color', dcolA); dg.setAttribute('psize', dszA);
    const dmat = makeLightPointsMaterial({ size: 1.8, minPx: 2.2, maxPx: 30 });
    dmat.defines = { USE_PSIZE: '' };
    const dp = new THREE.Points(dg, dmat); dp.frustumCulled = false;
    root.add(dp);

    this.scene.add(root);
    this.simple[ap.index].visible = false;
    const b = { ap, group: root, textures, lightMat, radar, papis, rabbits, dcolA, dszA, pn, dmat };
    lightMat.uniforms.uIntensity.value = 0.35 + this.night * 0.85;
    lightMat.uniforms.uMinPx.value = 1.2 + this.night * 1.3;
    this.built.set(ap.icao, b);
    return b;
  }

  clearOf(ap, x, z, margin) {
    for (const r of ap.runways) {
      const dx = x - r.center.x, dz = z - r.center.z;
      const al = dx * r.dir.x + dz * r.dir.z, cr = dx * r.dir.z - dz * r.dir.x;
      if (Math.abs(al) < r.len / 2 + 1200 && Math.abs(cr) < r.w / 2 + margin + (Math.abs(al) > r.len / 2 ? 300 : 0)) return false;
    }
    const t = ap.terminal;
    if (Math.hypot(x - t.x, z - t.z) < t.len * 0.8 + 300) return false;
    if (Math.hypot(x - ap.tower.x, z - ap.tower.z) < 120) return false;
    return true;
  }

  animate(b, dt, eye) {
    b.radar.rotation.y += dt * 2.6;
    // PAPI: Farbe je nach Beobachterwinkel (rot unterhalb, weiß oberhalb der Einstellung)
    let k = 0;
    for (const p of b.papis) {
      for (const l of p.lights) {
        const d = Math.hypot(eye.x - l.x, eye.z - l.z);
        const ang = Math.atan2(eye.y - l.y, d) / DEG;
        const white = ang > l.angle;
        const behind = ((eye.x - l.x) * Math.sin(p.end.hdg * DEG) - (eye.z - l.z) * Math.cos(p.end.hdg * DEG)) > 0;
        b.dcolA.setXYZ(k, 1, white ? 1 : 0.08, white ? 1 : 0.05);
        b.dszA.setX(k, behind ? 0 : 2.4);
        k++;
      }
    }
    // Lauflicht: zweimal pro Sekunde Richtung Schwelle
    const phase = (this.time * 2) % 1;
    for (const rb of b.rabbits) {
      const n = rb.length;
      const active = Math.floor((1 - phase) * n);
      for (let i = 0; i < n; i++) b.dszA.setX(k + i, i === active ? 3.5 : 0);
      k += n;
    }
    b.dcolA.needsUpdate = true; b.dszA.needsUpdate = true;
    b.dmat.uniforms.uIntensity.value = 0.8 + this.night * 0.4;
  }
}
