// EuroFlight Ultra 3D – Bedienoberfläche: Touch-Steuerung, Tastatur, Karte, Hangar, Wetter
import { LAND, BOUNDS } from './data.js';
import { project, clamp, DEG, FT, KT, fmt, pad } from './util.js';

const $ = (s) => document.querySelector(s);

// ------------------------------------------------------------------ Eingabe
export class Input {
  constructor() {
    this.keys = new Set();
    this.stick = { x: 0, y: 0, active: false };
    this.throttle = 0;
    this.throttleTouched = false;
    this.invert = false;
    this.pitch = 0; this.roll = 0; this.yaw = 0;
    window.addEventListener('keydown', (e) => {
      if (e.target && (e.target.tagName === 'INPUT' || e.target.tagName === 'SELECT')) return;
      this.keys.add(e.code);
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space', 'PageUp', 'PageDown'].includes(e.code)) e.preventDefault();
      if (this.onKey) this.onKey(e);
    });
    window.addEventListener('keyup', (e) => this.keys.delete(e.code));
    window.addEventListener('blur', () => this.keys.clear());
  }
  has(...codes) { return codes.some(c => this.keys.has(c)); }

  /** liefert geglättete Steuereingaben */
  update(dt) {
    let kp = 0, kr = 0, ky = 0;
    if (this.has('KeyS', 'ArrowDown')) kp += 1;
    if (this.has('KeyW', 'ArrowUp')) kp -= 1;
    if (this.has('KeyA', 'ArrowLeft')) kr -= 1;
    if (this.has('KeyD', 'ArrowRight')) kr += 1;
    if (this.has('KeyQ')) ky -= 1;
    if (this.has('KeyE')) ky += 1;
    if (this.invert) kp = -kp;
    let sp = this.stick.active ? this.stick.y : 0, sr = this.stick.active ? this.stick.x : 0;
    if (this.invert) sp = -sp;
    const expo = (v) => Math.sign(v) * (0.35 * Math.abs(v) + 0.65 * v * v);
    const tp = clamp(kp + expo(sp), -1, 1), tr = clamp(kr + expo(sr), -1, 1);
    const rate = (cur, tgt, r) => cur + clamp(tgt - cur, -r * dt, r * dt);
    this.pitch = this.stick.active ? tp : rate(this.pitch, tp, kp ? 2.2 : 5);
    this.roll = this.stick.active ? tr : rate(this.roll, tr, kr ? 2.6 : 6);
    this.yaw = rate(this.yaw, ky, 3);
    let dThr = 0;
    if (this.has('ShiftLeft', 'ShiftRight', 'PageUp', 'Equal', 'NumpadAdd')) dThr += 0.45 * dt;
    if (this.has('ControlLeft', 'ControlRight', 'PageDown', 'Minus', 'NumpadSubtract')) dThr -= 0.45 * dt;
    return dThr;
  }
}

// ------------------------------------------------------------------ Touch-Steuerknüppel & Schubregler
export function setupTouchControls(input, getAB) {
  const base = $('#stick'), knob = $('#stick-knob');
  let pid = null, cx = 0, cy = 0, R = 60;
  const move = (e) => {
    const dx = e.clientX - cx, dy = e.clientY - cy;
    const d = Math.hypot(dx, dy), k = d > R ? R / d : 1;
    const x = dx * k, y = dy * k;
    knob.style.transform = `translate(${x}px, ${y}px)`;
    input.stick.x = x / R; input.stick.y = y / R;
  };
  base.addEventListener('pointerdown', (e) => {
    e.preventDefault();
    pid = e.pointerId; base.setPointerCapture(pid);
    const r = base.getBoundingClientRect(); cx = r.left + r.width / 2; cy = r.top + r.height / 2; R = r.width * 0.38;
    input.stick.active = true; move(e);
  });
  base.addEventListener('pointermove', (e) => { if (e.pointerId === pid) move(e); });
  const end = (e) => { if (e.pointerId !== pid) return; pid = null; input.stick.active = false; input.stick.x = 0; input.stick.y = 0; knob.style.transform = 'translate(0,0)'; };
  base.addEventListener('pointerup', end); base.addEventListener('pointercancel', end);

  const track = $('#thr-track'), handle = $('#thr-handle');
  let tid = null;
  const setT = (e) => {
    const r = track.getBoundingClientRect();
    const v = clamp(1 - (e.clientY - r.top) / r.height, 0, 1);
    input.throttle = v; input.throttleTouched = true;
  };
  track.addEventListener('pointerdown', (e) => { e.preventDefault(); tid = e.pointerId; track.setPointerCapture(tid); setT(e); });
  track.addEventListener('pointermove', (e) => { if (e.pointerId === tid) setT(e); });
  track.addEventListener('pointerup', (e) => { if (e.pointerId === tid) tid = null; });
  track.addEventListener('pointercancel', () => { tid = null; });
  return {
    showThrottle(v, ab) {
      handle.style.bottom = `calc(${v * 100}% - 14px)`;
      $('#thr-val').textContent = ab && v > 0.85 ? 'NB' : Math.round((ab ? Math.min(v / 0.85, 1) : v) * 100) + '%';
      $('#thr-ab').style.display = ab ? 'block' : 'none';
      handle.classList.toggle('ab', ab && v > 0.85);
    }
  };
}

// ------------------------------------------------------------------ Kamera-Gesten auf der 3D-Fläche
export function setupCameraGestures(canvas, camSys) {
  const pts = new Map();
  let lastPinch = 0;
  canvas.addEventListener('pointerdown', (e) => { pts.set(e.pointerId, { x: e.clientX, y: e.clientY }); canvas.setPointerCapture(e.pointerId); });
  canvas.addEventListener('pointermove', (e) => {
    const p = pts.get(e.pointerId);
    if (!p) return;
    if (pts.size === 1) camSys.drag(e.clientX - p.x, e.clientY - p.y);
    else if (pts.size === 2) {
      const a = [...pts.values()];
      const d = Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y);
      if (lastPinch) camSys.wheel(lastPinch > d ? 1 : -1);
      lastPinch = d;
    }
    p.x = e.clientX; p.y = e.clientY;
  });
  const up = (e) => { pts.delete(e.pointerId); if (pts.size < 2) lastPinch = 0; };
  canvas.addEventListener('pointerup', up); canvas.addEventListener('pointercancel', up);
  canvas.addEventListener('wheel', (e) => { e.preventDefault(); camSys.wheel(e.deltaY); }, { passive: false });
  canvas.addEventListener('dblclick', () => camSys.resetLook());
}

// ------------------------------------------------------------------ Meldungen
let msgTimer = null;
export function toast(text, ms = 3200) {
  const el = $('#toast');
  el.textContent = text; el.classList.add('show');
  clearTimeout(msgTimer); msgTimer = setTimeout(() => el.classList.remove('show'), ms);
}

// ------------------------------------------------------------------ Europa-Karte (Modal)
export class MapView {
  constructor(airports, actions) {
    this.airports = airports;
    this.actions = actions;
    this.canvas = $('#map-canvas');
    this.ctx = this.canvas.getContext('2d');
    this.scale = 0.0012; this.cx = 0; this.cz = 0;
    this.sel = null;
    this.player = null;
    this.dest = null;
    this.polys = Object.values(LAND).map(p => p.map(([lo, la]) => project(lo, la)));
    const pts = new Map();
    let last = 0, moved = false;
    const c = this.canvas;
    c.addEventListener('pointerdown', (e) => { pts.set(e.pointerId, { x: e.clientX, y: e.clientY, sx: e.clientX, sy: e.clientY }); c.setPointerCapture(e.pointerId); moved = false; });
    c.addEventListener('pointermove', (e) => {
      const p = pts.get(e.pointerId); if (!p) return;
      if (pts.size === 1) { this.cx -= (e.clientX - p.x) / this.scale; this.cz -= (e.clientY - p.y) / this.scale; if (Math.hypot(e.clientX - p.sx, e.clientY - p.sy) > 6) moved = true; }
      else if (pts.size === 2) { const a = [...pts.values()]; const d = Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y); if (last) this.zoomBy(d / last); last = d; moved = true; }
      p.x = e.clientX; p.y = e.clientY; this.draw();
    });
    const up = (e) => {
      const p = pts.get(e.pointerId);
      pts.delete(e.pointerId); if (pts.size < 2) last = 0;
      if (p && !moved && pts.size === 0) this.click(e.clientX, e.clientY);
    };
    c.addEventListener('pointerup', up); c.addEventListener('pointercancel', (e) => pts.delete(e.pointerId));
    c.addEventListener('wheel', (e) => { e.preventDefault(); this.zoomBy(e.deltaY > 0 ? 0.85 : 1.18); this.draw(); }, { passive: false });
    $('#map-zoom-in').onclick = () => { this.zoomBy(1.4); this.draw(); };
    $('#map-zoom-out').onclick = () => { this.zoomBy(0.7); this.draw(); };
    $('#map-center').onclick = () => { if (this.player) { this.cx = this.player.x; this.cz = this.player.z; this.draw(); } };
    $('#ap-dest').onclick = () => this.sel && this.actions.setDest(this.sel, $('#ap-rwy').value);
    $('#ap-takeoff').onclick = () => this.sel && this.actions.takeoff(this.sel, $('#ap-rwy').value);
    $('#ap-approach').onclick = () => this.sel && this.actions.approach(this.sel, $('#ap-rwy').value);
    $('#ap-close').onclick = () => { this.sel = null; $('#ap-panel').classList.remove('show'); this.draw(); };
  }

  zoomBy(f) { this.scale = clamp(this.scale * f, 0.0004, 0.05); }

  open(player, dest) {
    this.player = player; this.dest = dest;
    this.resize();
    this.cx = player.x; this.cz = player.z;
    if (this.scale < 0.0006) this.scale = 0.0012;
    this.draw();
  }

  resize() {
    const r = this.canvas.getBoundingClientRect();
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.canvas.width = r.width * dpr; this.canvas.height = r.height * dpr;
    this.dpr = dpr; this.W = r.width; this.H = r.height;
  }

  toScreen(x, z) { return [(x - this.cx) * this.scale + this.W / 2, (z - this.cz) * this.scale + this.H / 2]; }

  click(px, py) {
    const r = this.canvas.getBoundingClientRect();
    const x = px - r.left, y = py - r.top;
    let best = null, bd = 28;
    for (const ap of this.airports) {
      const [sx, sy] = this.toScreen(ap.pos.x, ap.pos.z);
      const d = Math.hypot(sx - x, sy - y);
      if (d < bd) { bd = d; best = ap; }
    }
    if (best) this.select(best);
  }

  select(ap) {
    this.sel = ap;
    $('#ap-name').textContent = `${ap.name}`;
    $('#ap-code').textContent = `${ap.icao} / ${ap.iata} · Höhe ${Math.round(ap.elev / FT)} ft · ${ap.runways.length} Bahnen`;
    const sel = $('#ap-rwy');
    sel.innerHTML = '';
    for (const e of ap.ends) {
      const o = document.createElement('option');
      o.value = e.id; o.textContent = `Bahn ${e.id} – ${Math.round(e.rwy.len)} m, Kurs ${pad(e.hdg, 3)}°`;
      sel.appendChild(o);
    }
    $('#ap-panel').classList.add('show');
    this.draw();
  }

  draw() {
    const ctx = this.ctx, dpr = this.dpr || 1;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.fillStyle = '#0e2a3f'; ctx.fillRect(0, 0, this.W, this.H);
    // Gradnetz
    ctx.strokeStyle = 'rgba(255,255,255,0.07)'; ctx.lineWidth = 1;
    for (let lon = -10; lon <= 40; lon += 5) { ctx.beginPath(); for (let lat = 34; lat <= 71; lat += 1) { const p = project(lon, lat); const [x, y] = this.toScreen(p.x, p.z); lat === 34 ? ctx.moveTo(x, y) : ctx.lineTo(x, y); } ctx.stroke(); }
    for (let lat = 35; lat <= 70; lat += 5) { ctx.beginPath(); for (let lon = -12; lon <= 40; lon += 1) { const p = project(lon, lat); const [x, y] = this.toScreen(p.x, p.z); lon === -12 ? ctx.moveTo(x, y) : ctx.lineTo(x, y); } ctx.stroke(); }
    // Land
    ctx.fillStyle = '#3f5d3a'; ctx.strokeStyle = '#a8c49a'; ctx.lineWidth = 1.2;
    for (const poly of this.polys) {
      ctx.beginPath();
      poly.forEach((p, i) => { const [x, y] = this.toScreen(p.x, p.z); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); });
      ctx.closePath(); ctx.fill(); ctx.stroke();
    }
    // Route
    if (this.player && this.dest) {
      const [a, b] = this.toScreen(this.player.x, this.player.z), [c, d] = this.toScreen(this.dest.thr.x, this.dest.thr.z);
      ctx.strokeStyle = '#ff4fe1'; ctx.lineWidth = 2.5; ctx.setLineDash([8, 6]);
      ctx.beginPath(); ctx.moveTo(a, b); ctx.lineTo(c, d); ctx.stroke(); ctx.setLineDash([]);
    }
    // Flughäfen
    ctx.font = 'bold 12px system-ui, sans-serif'; ctx.textBaseline = 'middle'; ctx.lineJoin = 'round';
    for (const ap of this.airports) {
      const [x, y] = this.toScreen(ap.pos.x, ap.pos.z);
      if (x < -40 || y < -40 || x > this.W + 40 || y > this.H + 40) continue;
      const isSel = this.sel === ap, isDest = this.dest && this.dest.airport === ap;
      ctx.fillStyle = isDest ? '#ff4fe1' : isSel ? '#ffd21f' : '#34d5ff';
      ctx.beginPath(); ctx.arc(x, y, isSel ? 7 : 5, 0, 6.29); ctx.fill();
      ctx.strokeStyle = '#06131d'; ctx.lineWidth = 2; ctx.stroke();
      if (this.scale > 0.004) {
        // Bahnen maßstäblich
        ctx.strokeStyle = '#ddd'; ctx.lineWidth = Math.max(1.5, 45 * this.scale);
        for (const r of ap.runways) { const [a1, b1] = this.toScreen(r.ends[0].thr.x, r.ends[0].thr.z), [a2, b2] = this.toScreen(r.ends[1].thr.x, r.ends[1].thr.z); ctx.beginPath(); ctx.moveTo(a1, b1); ctx.lineTo(a2, b2); ctx.stroke(); }
      }
      ctx.fillStyle = '#fff'; ctx.strokeStyle = 'rgba(0,0,0,0.7)'; ctx.lineWidth = 3;
      const label = this.scale > 0.0016 ? `${ap.icao} ${ap.city}` : ap.icao;
      ctx.strokeText(label, x + 9, y - 9); ctx.fillText(label, x + 9, y - 9);
    }
    // Spielerposition
    if (this.player) {
      const [x, y] = this.toScreen(this.player.x, this.player.z);
      ctx.save(); ctx.translate(x, y); ctx.rotate(this.player.hdg * DEG);
      ctx.fillStyle = '#ffd21f'; ctx.strokeStyle = '#000'; ctx.lineWidth = 1.5;
      ctx.beginPath(); ctx.moveTo(0, -12); ctx.lineTo(8, 9); ctx.lineTo(0, 5); ctx.lineTo(-8, 9); ctx.closePath(); ctx.fill(); ctx.stroke();
      ctx.restore();
    }
  }
}

// ------------------------------------------------------------------ Hangar
export function buildHangar(aircraft, onPick) {
  const grid = $('#hangar-grid');
  grid.innerHTML = '';
  for (const a of aircraft) {
    const card = document.createElement('button');
    card.className = 'ac-card';
    card.dataset.id = a.id;
    const rows = Object.entries(a.info).map(([k, v]) => `<tr><th>${k}</th><td>${v}</td></tr>`).join('');
    card.innerHTML = `<div class="ac-thumb" data-thumb="${a.id}"><span>${a.name}</span></div>
      <div class="ac-body"><div class="ac-name">${a.name}</div><div class="ac-cat">${a.cat}</div>
      <table>${rows}</table></div>`;
    card.onclick = () => onPick(a);
    grid.appendChild(card);
  }
}
export function setThumb(id, url) {
  const el = document.querySelector(`[data-thumb="${id}"]`);
  if (el) { el.style.backgroundImage = `url(${url})`; el.classList.add('has-img'); }
}

// ------------------------------------------------------------------ Modale Fenster
export function openModal(id) { document.querySelectorAll('.modal').forEach(m => m.classList.remove('open')); $(id).classList.add('open'); }
export function closeModals() { document.querySelectorAll('.modal').forEach(m => m.classList.remove('open')); }

// ------------------------------------------------------------------ Kopfzeile
export function updateTopBar(s) {
  $('#t-ias').textContent = Math.round(s.fm.ias);
  $('#t-mach').textContent = s.fm.mach > 0.3 ? 'M ' + s.fm.mach.toFixed(2) : '';
  $('#t-alt').textContent = Math.round(s.altFt).toLocaleString('de-DE');
  $('#t-vs').textContent = (s.vsFpm >= 0 ? '+' : '') + Math.round(s.vsFpm / 10) * 10;
  $('#t-hdg').textContent = pad(s.att.heading, 3) + '°';
  $('#t-gs').textContent = Math.round(s.fm.gsKt);
  $('#t-ap').textContent = s.ap.on ? 'AP ' + s.ap.lat + '/' + s.ap.vert : 'AP AUS';
  $('#t-ap').classList.toggle('on', s.ap.on);
  $('#t-dest').textContent = s.dest ? `${s.dest.airport.icao} ${s.dest.id} · ${(s.nav.dist / 1852).toFixed(0)} NM` : 'Kein Ziel';
  $('#t-warp').textContent = s.timeWarp + '×';
  $('#t-warp').classList.toggle('on', s.timeWarp > 1);
  $('#t-fps').textContent = s.fps + ' FPS';
  $('#t-view').textContent = s.viewName;
  const flags = [];
  flags.push(`<span class="${s.fm.gearPos > 0.98 ? 'ok' : s.fm.gearPos < 0.02 ? '' : 'warn'}">FW ${s.fm.gearPos > 0.98 ? 'AUS' : s.fm.gearPos < 0.02 ? 'EIN' : '↕'}</span>`);
  flags.push(`<span>KL ${[0, 15, 30][s.fm.flaps]}°</span>`);
  if (s.fm.brakes) flags.push('<span class="warn">BREMSE</span>');
  if (s.fm.spoilerPos > 0.1) flags.push('<span class="warn">SPOILER</span>');
  if (s.landingLights) flags.push('<span class="ok">LICHT</span>');
  $('#t-flags').innerHTML = flags.join('');
  const w = $('#warn');
  let warn = '';
  if (s.fm.stallWarn) warn = 'STALL – Strömungsabriss droht!';
  else if (s.pullUp) warn = 'PULL UP – Bodennähe!';
  else if (s.fm.overspeed) warn = 'OVERSPEED – zu schnell!';
  else if (s.fm.tailStrike) warn = 'TAIL STRIKE – Heck berührt die Bahn!';
  w.textContent = warn; w.classList.toggle('show', !!warn);
}
