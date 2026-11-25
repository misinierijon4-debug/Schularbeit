// EuroFlight Ultra 3D – Hauptprogramm: Initialisierung, Spielschleife, Spawns, Warnsysteme
import * as THREE from 'three';
import { AIRCRAFT, WEATHER_MODES } from './data.js';
import { DEG, RAD, KT, FT, NM, G0, clamp, lerp, damp, isMobile, pad, headingVec } from './util.js';
import { buildAirportLayouts, runwayEndById, longestEnd } from './layout.js';
import { Terrain } from './terrain.js';
import { Sky } from './sky.js';
import { AirportManager } from './airports.js';
import { buildAircraft, aircraftMaterials } from './models.js';
import { FlightModel, Autopilot, computeNav, atmosphere } from './physics.js';
import { Cockpit } from './cockpit.js';
import { CameraSystem, VIEW_NAMES } from './camera.js';
import { AudioEngine } from './audio.js';
import { Traffic } from './traffic.js';
import { Particles } from './effects.js';
import { Input, setupTouchControls, setupCameraGestures, toast, MapView, buildHangar, setThumb, openModal, closeModals, updateTopBar } from './ui.js';

const $ = (s) => document.querySelector(s);
const store = {
  get(k, d) { try { const v = localStorage.getItem('efu3d_' + k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } },
  set(k, v) { try { localStorage.setItem('efu3d_' + k, JSON.stringify(v)); } catch (e) { /* privater Modus */ } }
};

// ------------------------------------------------------------------ Renderer & Szene
const quality = store.get('quality', isMobile() ? 'mittel' : 'hoch');
const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance', logarithmicDepthBuffer: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, quality === 'hoch' ? 2 : quality === 'mittel' ? 1.5 : 1));
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.shadowMap.enabled = quality !== 'niedrig';
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
$('#app').appendChild(renderer.domElement);
renderer.domElement.id = 'gl';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(62, window.innerWidth / window.innerHeight, 0.05, 2.5e6);
scene.add(camera);
window.addEventListener('resize', () => {
  camera.aspect = window.innerWidth / window.innerHeight; camera.updateProjectionMatrix();
  renderer.setSize(window.innerWidth, window.innerHeight);
});

// ------------------------------------------------------------------ Zustand
const G = {
  running: false, paused: false, timeWarp: 1, simTime: 0, weather: store.get('weather', 'tag'),
  dest: null, nav: { active: false }, landingLights: false, showMini: store.get('mini', true),
  modelCache: new Map(), lastRa: 99999, calls: new Set(), nearest: null, fps: 60
};
let terrain, sky, airportsMgr, traffic, contrails, smoke, fire, layouts, mapView;
const input = new Input();
input.invert = store.get('invert', false);
const audio = new AudioEngine();
audio.enabled = store.get('sound', true);
const camSys = new CameraSystem(camera);
const player = { spec: null, model: null, cockpit: null, fm: null, ap: new Autopilot() };

// Landescheinwerfer & Nachbrennerlicht (bleiben dauerhaft in der Szene → keine Shader-Neukompilierung)
const landingLight = new THREE.SpotLight(0xfff4e0, 0, 2500, 0.28, 0.6, 1.6);
const landingTarget = new THREE.Object3D();
landingLight.target = landingTarget;
const abLight = new THREE.PointLight(0xff8a3a, 0, 60, 2);

// ------------------------------------------------------------------ Laden
async function step(text, fn) {
  $('#load-text').textContent = text;
  await new Promise(r => setTimeout(r, 30));
  fn();
}

async function init() {
  await step('Berechne Flughafen-Layouts …', () => { layouts = buildAirportLayouts(); });
  await step('Erzeuge Europa: Küsten, Alpen, Pyrenäen …', () => { terrain = new Terrain(scene, layouts, quality); });
  await step('Himmel, Wolken und Atmosphäre …', () => { sky = new Sky(scene, renderer, quality); terrain.linkSkyUniforms(sky.uniforms); sky.setShadowExtent(90); });
  await step('Flughäfen und Befeuerung …', () => { airportsMgr = new AirportManager(scene, layouts, terrain); });
  await step('Partikel und KI-Verkehr …', () => {
    contrails = new Particles(scene, quality === 'niedrig' ? 4000 : 9000, { renderOrder: 6 });
    smoke = new Particles(scene, 2500, { renderOrder: 7 });
    fire = new Particles(scene, 800, { additive: true, renderOrder: 8, sunLit: false });
    traffic = new Traffic(scene, layouts, terrain, contrails);
  });
  await step('Bereit.', () => {
    sky.setMode(G.weather, terrain, airportsMgr);
    sky.onThunder = (d) => audio.thunder(d);
    scene.add(landingLight); scene.add(landingTarget); scene.add(abLight);
    setupUI();
  });
  $('#loading').classList.add('hidden');
  $('#start').classList.add('open');
  requestAnimationFrame(loop);
}

// ------------------------------------------------------------------ Flugzeug wechseln
function getModel(spec) {
  let m = G.modelCache.get(spec.id);
  if (!m) {
    const model = buildAircraft(spec);
    const cockpit = new Cockpit(spec, model);
    m = { model, cockpit };
    G.modelCache.set(spec.id, m);
  }
  return m;
}

function setAircraft(spec, keepState = false) {
  const old = player.fm;
  if (player.model) scene.remove(player.model.root);
  const { model, cockpit } = getModel(spec);
  player.spec = spec; player.model = model; player.cockpit = cockpit;
  scene.add(model.root);
  const fm = new FlightModel(spec);
  if (keepState && old) {
    fm.pos.copy(old.pos); fm.vel.copy(old.vel); fm.quat.copy(old.quat); fm.onGround = old.onGround;
    fm.gearDown = old.gearDown || spec.fixedGear; fm.gearPos = fm.gearDown ? 1 : 0; fm.flaps = Math.min(old.flaps, 2); fm.flapPos = fm.flaps;
    fm.ctrl.throttle = old.ctrl.throttle; fm.engine = Math.max(old.engine, 0.05);
    if (fm.onGround) fm.pos.y = old.groundH + spec.gearH + 0.12;
    fm.updateAxes();
  }
  player.fm = fm;
  fm.on('touchdown', onTouchdown);
  fm.on('crash', onCrash);
  fm.on('message', (m) => toast(m));
  model.root.add(landingLight); model.root.add(landingTarget);
  landingLight.position.set(0, -1, -model.length * 0.35);
  landingTarget.position.set(0, -60, -model.length * 0.35 - 400);
  model.root.add(abLight);
  const ex = model.exhausts.length ? model.exhausts.reduce((a, b) => a.clone().add(b)).multiplyScalar(1 / model.exhausts.length) : new THREE.Vector3();
  abLight.position.copy(ex).add(new THREE.Vector3(0, 0, 7));
  sky.setShadowExtent(clamp(model.length * 0.9 + 12, 24, 95));
  applyEnvIntensity();
  player.ap.disengage();
  applyView();
  $('#btn-gear').classList.toggle('disabled', !!spec.fixedGear);
  store.set('aircraft', spec.id);
}

function applyEnvIntensity() { for (const m of aircraftMaterials) m.envMapIntensity = sky.envIntensity ?? 1; }

// ------------------------------------------------------------------ Spawns
function endDir(e) { return headingVec(e.hdg); }

function spawnRunway(ap, endId) {
  const e = endId ? runwayEndById(ap, endId) : longestEnd(ap);
  const fm = player.fm, s = player.spec;
  fm.reset();
  const d = endDir(e);
  fm.pos.set(e.thr.x + d.x * 70, ap.elev + 0.12 + s.gearH, e.thr.z + d.z * 70);
  fm.setAttitude(e.hdg, 0, 0);
  fm.onGround = true; fm.gearDown = true; fm.gearPos = 1;
  fm.flaps = s.cockpit === 'fighter' || s.id === 'concorde' || s.id === 'sr71' ? 0 : 1; fm.flapPos = fm.flaps;
  fm.ctrl.throttle = 0; input.throttle = 0; fm.engine = 0.05;
  player.ap.disengage();
  traffic.playerRunway = e.rwy;
  afterTeleport(ap);
  toast(`${ap.name} – Bahn ${e.id}. Schub erhöhen und bei ${s.vr} kn ziehen!`, 4500);
}

function spawnApproach(ap, endId, nm = 5) {
  const e = endId ? runwayEndById(ap, endId) : longestEnd(ap);
  const fm = player.fm, s = player.spec;
  fm.reset();
  const along = nm * NM;
  const d = endDir(e);
  const v = (s.vapp + 8) * KT;
  fm.pos.set(e.thr.x - d.x * along, ap.elev + (along + 300) * Math.tan(3 * DEG) + s.gearH * 0.6, e.thr.z - d.z * along);
  const atm = atmosphere(fm.pos.y);
  fm.flaps = 2; fm.flapPos = 2; fm.gearDown = true; fm.gearPos = 1; fm.onGround = false;
  const qbar = 0.5 * atm.rho * v * v;
  const clReq = fm.mass * G0 * Math.cos(3 * DEG) / (qbar * s.S);
  const aTrim = (clReq - s.cl0 - fm.flapCL()) / s.cla;
  fm.alphaTrim = aTrim;
  fm.setAttitude(e.hdg, aTrim * RAD - 3, 0);
  fm.vel.set(d.x * v * Math.cos(3 * DEG), -v * Math.sin(3 * DEG), d.z * v * Math.cos(3 * DEG));
  const thr = clamp(0.35 + (s.Tab ? 0 : 0.05), 0, 0.85);
  fm.ctrl.throttle = thr; input.throttle = thr; fm.engine = thr;
  setDest(ap, e.id, true);
  player.ap.disengage();
  traffic.playerRunway = e.rwy;
  afterTeleport(ap);
  toast(`Endanflug ${ap.icao} Bahn ${e.id}: ${nm} NM, auf dem 3°-Gleitpfad. Autopilot (Z) übernimmt auf Wunsch die Landung.`, 5500);
}

function afterTeleport(ap) {
  G.lastRa = 99999; G.calls.clear();
  contrails.clear(); smoke.clear(); fire.clear();
  updateModelTransform();
  camSys.snap = true; camSys.flyby = null;
  camSys.update(0.016, player.fm, player.model, camCtx());
  $('#busy').classList.add('show');
  terrain.prebuild(camera.position);
  if (ap) airportsMgr.ensureBuilt(ap);
  traffic.reset(player.fm.pos);
  $('#busy').classList.remove('show');
  $('#crash').classList.remove('open');
  G.paused = false;
}

function setDest(ap, endId, silent) {
  const e = runwayEndById(ap, endId);
  G.dest = { airport: ap, id: e.id, end: e, thr: e.thr, hdg: e.hdg, elev: ap.elev, len: e.rwy.len, name: `${e.id} ${ap.icao}` };
  G.nav = { active: false };
  if (player.ap.on && player.ap.lat === 'HDG') player.ap.lat = 'NAV';
  if (!silent) toast(`Ziel gesetzt: ${ap.name}, Bahn ${e.id} (ILS). Mit Autopilot (Z) direkt anfliegen.`, 4500);
}

// ------------------------------------------------------------------ Ereignisse
function onTouchdown(info) {
  const fm = player.fm;
  const strength = clamp(-info.fpm / 600, 0, 1);
  audio.touchdown(strength);
  const right = fm.right, m = player.model;
  for (const s of [-1, 1]) {
    const base = fm.pos.clone().addScaledVector(right, s * Math.max(2, player.spec.span * 0.09)).add(new THREE.Vector3(0, -player.spec.gearH + 0.3, 0));
    for (let i = 0; i < 26; i++) {
      smoke.emit(base.x + (Math.random() - 0.5) * 2, base.y, base.z + (Math.random() - 0.5) * 2,
        fm.vel.x * 0.25 + (Math.random() - 0.5) * 3, Math.random() * 1.5, fm.vel.z * 0.25 + (Math.random() - 0.5) * 3,
        2.5 + Math.random() * 2, 1.5, 9 + Math.random() * 7, 0.85, 0.85, 0.86, 0.55, G.simTime);
    }
  }
  void m;
  const fpm = Math.round(-info.fpm);
  const rating = fpm < 120 ? 'Butterweich!' : fpm < 300 ? 'Gute Landung.' : fpm < 600 ? 'Feste Landung.' : 'Harte Landung!';
  toast(`Aufgesetzt mit ${fpm} ft/min – ${rating}`, 4500);
}

function onCrash(reason) {
  audio.crash();
  const p = player.fm.pos;
  for (let i = 0; i < 160; i++) {
    fire.emit(p.x, p.y, p.z, (Math.random() - 0.5) * 30, Math.random() * 25, (Math.random() - 0.5) * 30, 1 + Math.random() * 2, 4, 25 + Math.random() * 20, 1, 0.5 + Math.random() * 0.3, 0.15, 0.9, G.simTime);
  }
  for (let i = 0; i < 220; i++) {
    smoke.emit(p.x + (Math.random() - 0.5) * 20, p.y, p.z + (Math.random() - 0.5) * 20, (Math.random() - 0.5) * 6, 4 + Math.random() * 10, (Math.random() - 0.5) * 6, 8 + Math.random() * 10, 8, 60 + Math.random() * 40, 0.12, 0.12, 0.13, 0.8, G.simTime + i * 0.02);
  }
  player.ap.disengage();
  $('#crash-reason').textContent = reason;
  setTimeout(() => $('#crash').classList.add('open'), 1500);
}

// ------------------------------------------------------------------ Hilfsfunktionen pro Frame
function updateModelTransform() {
  const fm = player.fm, root = player.model.root;
  root.position.copy(fm.pos);
  root.quaternion.copy(fm.quat);
  root.updateMatrixWorld(true);
}

function camCtx() {
  return { ground: (x, z) => terrain.groundAt(x, z), nearestAirport: G.nearest, turb: sky.turb };
}

function applyView() {
  const cockpit = camSys.mode === 'cockpit';
  player.model.setCockpitMode(cockpit);
  for (const [, m] of G.modelCache) m.cockpit.setVisible(false);
  player.cockpit.setVisible(cockpit);
  audio.setInside(cockpit || camSys.mode === 'wing');
  const mini = $('#mini-pfd');
  mini.classList.toggle('show', !cockpit && G.showMini);
  if (!cockpit && G.showMini && !mini.contains(player.cockpit.pfd.cv)) { mini.innerHTML = ''; mini.appendChild(player.cockpit.pfd.cv); }
  $('#t-view').textContent = VIEW_NAMES[camSys.mode];
}

function nearestAirport(pos) {
  let best = null, bd = Infinity;
  for (const ap of layouts) { const d = Math.hypot(ap.pos.x - pos.x, ap.pos.z - pos.z); if (d < bd) { bd = d; best = ap; } }
  return { ap: best, dist: bd };
}

function stallSpeedKt() {
  const fm = player.fm, s = player.spec;
  const clmax = s.cl0 + fm.flapCL() + s.cla * fm.stallAlpha();
  return Math.sqrt(2 * fm.mass * G0 / (1.225 * s.S * clmax)) / KT;
}

const clockBase = { tag: 13 * 60 + 20, abend: 19 * 60 + 45, nacht: 23 * 60 + 10, sturm: 15 * 60 + 30 };
function clockString() {
  const m = (clockBase[G.weather] + G.simTime / 60) % 1440;
  return `${pad(Math.floor(m / 60), 2)}:${pad(Math.floor(m % 60), 2)} LT`;
}

// ------------------------------------------------------------------ Warnsysteme (GPWS)
function gpws(raFt, fm) {
  const vs = fm.vsFpm;
  const calls = [[2500, 'twenty five hundred'], [1000, 'one thousand'], [500, 'five hundred'], [200, 'minimums'], [100, 'one hundred'], [50, 'fifty'], [40, 'forty'], [30, 'thirty'], [20, 'twenty'], [10, 'ten']];
  if (!fm.onGround && fm.gearDown && vs < 0) {
    for (const [h, t] of calls) {
      if (G.lastRa > h && raFt <= h && !G.calls.has(h)) { G.calls.add(h); audio.say(t); break; }
    }
    if (G.lastRa > 20 && raFt <= 20 && fm.ctrl.throttle > 0.15 && player.spec.cockpit === 'airbus') audio.say('retard', 'retard', 2000);
  }
  if (raFt > 2700 || vs > 500) G.calls.clear();
  G.lastRa = raFt;
}

// ------------------------------------------------------------------ Spielschleife
let last = performance.now(), fpsAcc = 0, fpsN = 0, uiT = 0, nearT = 0, trailD = 0;
const PHYS_DT = 1 / 120;
let physAcc = 0;
const tmpV = new THREE.Vector3();

function loop(now) {
  requestAnimationFrame(loop);
  const dt = Math.min((now - last) / 1000, 0.05);
  last = now;
  fpsAcc += dt; fpsN++;
  if (fpsAcc > 0.5) { G.fps = Math.round(fpsN / fpsAcc); fpsAcc = 0; fpsN = 0; }
  if (!G.running) { if (sky) { sky.update(dt, camera, camera.position, camera.position.y); renderer.render(scene, camera); } return; }
  const fm = player.fm, ap = player.ap, model = player.model;

  // --- Eingaben
  const dThr = input.update(dt);
  if (dThr !== 0 || input.throttleTouched) {
    if (ap.on && ap.athr) { ap.athr = false; toast('Autothrottle aus – manueller Schub'); }
    if (dThr !== 0) input.throttle = clamp((input.throttleTouched ? input.throttle : fm.ctrl.throttle) + dThr, 0, 1);
    input.throttleTouched = false;
    fm.ctrl.throttle = input.throttle;
  } else if (!(ap.on && ap.athr)) fm.ctrl.throttle = input.throttle;
  else input.throttle = fm.ctrl.throttle;
  if (ap.on && (Math.abs(input.pitch) > 0.35 || Math.abs(input.roll) > 0.35)) { ap.disengage(); audio.apDisconnect(); toast('Autopilot getrennt (Steuereingabe)'); }
  if (!ap.on) { fm.ctrl.pitch = input.pitch; fm.ctrl.roll = input.roll; fm.ctrl.yaw = input.yaw; }

  // --- Physik (fester Zeitschritt, Zeitraffer = mehr Schritte)
  const env = { ground: (x, z) => terrain.groundAt(x, z), wind: sky.wind, turb: sky.turb };
  if (!G.paused && !fm.crashed) {
    physAcc += dt * G.timeWarp;
    let n = 0;
    while (physAcc >= PHYS_DT && n < 160) {
      G.nav = computeNav(fm, G.dest, G.nav, PHYS_DT);
      ap.update(PHYS_DT, fm, G.nav, (m) => toast(m));
      fm.step(PHYS_DT, env);
      physAcc -= PHYS_DT; n++;
      G.simTime += PHYS_DT;
    }
    if (n >= 160) physAcc = 0;
  }
  const simDt = G.paused ? 0 : dt * G.timeWarp;
  if (G.timeWarp > 1 && (fm.onGround || fm.agl < 300)) { G.timeWarp = 1; toast('Zeitraffer in Bodennähe deaktiviert'); }

  // --- Modell & Kamera
  updateModelTransform();
  model.update(dt, fm, G.simTime, { landingLights: G.landingLights });
  if ((nearT -= dt) <= 0) { G.nearest = nearestAirport(fm.pos); nearT = 0.5; }
  camSys.update(dt, fm, model, camCtx());
  landingLight.intensity = G.landingLights ? 2.5e5 : 0;
  abLight.intensity = fm.abLevel * 350 * (0.8 + Math.random() * 0.4);

  // --- Welt
  sky.update(dt, camera, fm.pos, camera.position.y);
  sky.updateRain(G.simTime, camera.position, fm.vel);
  terrain.waterUniforms.uTime.value = G.simTime;
  terrain.update(camera.position, 4);
  airportsMgr.update(dt, camera.position, camera.position);
  traffic.update(simDt, G.simTime, fm.pos, sky.cfg.lights);

  // --- Kondensstreifen (oberhalb ~8 km)
  if (fm.pos.y > 8000 && !fm.crashed && fm.engine > 0.2 && sky.mode !== 'sturm') {
    trailD += fm.tas * simDt;
    if (trailD > 18) {
      trailD = 0;
      for (const ex of model.exhausts) {
        tmpV.copy(ex).applyMatrix4(model.root.matrixWorld);
        contrails.emit(tmpV.x, tmpV.y, tmpV.z, 0, 0.25, 0, 45, 1.2, 30, 1, 1, 1, 0.6, G.simTime);
      }
    }
  }
  const lc = sky.sun.color.clone().multiplyScalar(Math.min(1, sky.sun.intensity / 3 + sky.hemi.intensity * 0.35));
  contrails.update(G.simTime, lc); smoke.update(G.simTime, lc); fire.update(G.simTime);

  // --- Instrumente & Warnungen
  const att = fm.attitude();
  const raFt = Math.max(fm.agl, 0) / FT;
  const sinkFt = -fm.vsFpm;
  const pullUp = !fm.onGround && fm.agl < 700 && fm.vel.y < -6 && fm.agl / -fm.vel.y < (fm.gearDown && fm.flaps >= 1 ? 7 : 12);
  const gearWarn = !fm.onGround && !fm.gearDown && fm.agl < 250 && fm.vel.y < -1 && fm.ctrl.throttle < 0.4;
  const state = {
    fm, att, altFt: fm.pos.y / FT, vsFpm: fm.vsFpm, groundFt: fm.groundH / FT, raFt, vmo: player.spec.vmo, vstall: stallSpeedKt(),
    ap, nav: G.nav, dest: G.dest, airports: layouts, traffic: traffic.targets(), windFrom: sky.windFrom, windSpeed: sky.windSpeed,
    timeWarp: G.timeWarp, clock: clockString(), night: sky.cfg.night > 0.5, landingLights: G.landingLights, pullUp, gearWarn,
    viewName: VIEW_NAMES[camSys.mode], fps: G.fps
  };
  if (camSys.mode === 'cockpit') player.cockpit.update(dt, state, true);
  else if (G.showMini) player.cockpit.update(dt, state, false);
  if (!G.paused && !fm.crashed) {
    gpws(raFt, fm);
    if (pullUp) audio.say('pull up', 'pullup', 1800);
    else if (!fm.onGround && sinkFt > 4000 && fm.agl < 900) audio.say('sink rate', 'sink', 2500);
    if (gearWarn) audio.say('too low, gear', 'gear', 3000);
    if (fm.stallWarn) audio.say('stall', 'stall', 2500);
  }
  audio.update(dt, { fm, rain: sky.cfg.rain, paused: G.paused });
  if ((uiT -= dt) <= 0) { uiT = 0.1; updateTopBar(state); touch.showThrottle(fm.ctrl.throttle, !!player.spec.Tab); }

  renderer.render(scene, camera);
}

// ------------------------------------------------------------------ Bedienung
let touch;
function act(name) {
  const fm = player.fm;
  audio.click();
  switch (name) {
    case 'gear':
      if (player.spec.fixedGear) { toast('Die Cessna 172 hat ein festes Fahrwerk.'); break; }
      if (fm.onGround && fm.gearDown) { toast('Fahrwerk kann am Boden nicht eingefahren werden.'); break; }
      fm.gearDown = !fm.gearDown; audio.gearMotor(); toast(fm.gearDown ? 'Fahrwerk wird ausgefahren' : 'Fahrwerk wird eingefahren'); break;
    case 'flaps': fm.flaps = (fm.flaps + 1) % 3; toast(`Klappen ${[0, 15, 30][fm.flaps]}°`); break;
    case 'brake': fm.brakes = !fm.brakes; toast(fm.brakes ? 'Radbremse an' : 'Radbremse gelöst'); break;
    case 'spoiler': fm.spoilers = !fm.spoilers; toast(fm.spoilers ? 'Luftbremse / Störklappen ausgefahren' : 'Luftbremse eingefahren'); break;
    case 'view': camSys.next(); applyView(); toast(VIEW_NAMES[camSys.mode] + (camSys.mode === 'tower' ? ` (${camSys.towerInfo || 'Vorbeiflug'})` : ''), 1800); break;
    case 'ap':
      if (player.ap.on) { player.ap.disengage(); audio.apDisconnect(); toast('Autopilot aus'); }
      else if (fm.onGround) toast('Autopilot erst nach dem Abheben aktivieren.');
      else {
        G.nav = computeNav(fm, G.dest, null, 0);
        if (G.nav.active && G.nav.inCone && G.nav.dist < 30000 && Math.abs(G.nav.locDev) < 3 && Math.abs(G.nav.gsAngle - 3) < 1) { player.ap.engageApproach(fm); toast('Autopilot: ILS-Anflug (LOC + G/S) mit Autoland'); }
        else { player.ap.engage(fm, G.nav); toast(G.nav.active ? `Autopilot: Navigation zu ${G.dest.airport.icao} (Höhe & Kurs halten, automatischer Sinkflug)` : 'Autopilot: Kurs, Höhe und Geschwindigkeit halten'); }
        audio.chime();
      }
      break;
    case 'map': mapView.open({ x: fm.pos.x, z: fm.pos.z, hdg: fm.attitude().heading }, G.dest); openModal('#map-modal'); mapView.resize(); mapView.draw(); break;
    case 'hangar': openModal('#hangar-modal'); renderThumbs(); break;
    case 'weather': openModal('#weather-modal'); break;
    case 'warp':
      if (fm.onGround || fm.agl < 300) { toast('Zeitraffer erst ab 1000 ft über Grund'); break; }
      G.timeWarp = { 1: 2, 2: 4, 4: 8, 8: 1 }[G.timeWarp]; toast(`Zeitraffer ${G.timeWarp}×`); break;
    case 'lights': G.landingLights = !G.landingLights; toast(G.landingLights ? 'Landescheinwerfer an' : 'Landescheinwerfer aus'); break;
    case 'pause': G.paused = !G.paused; toast(G.paused ? 'Pause' : 'Weiter'); break;
    case 'help': openModal('#help-modal'); break;
    case 'aphdg-': player.ap.tgtHdg = (player.ap.tgtHdg + 355) % 360; player.ap.lat = 'HDG'; break;
    case 'aphdg+': player.ap.tgtHdg = (player.ap.tgtHdg + 5) % 360; player.ap.lat = 'HDG'; break;
    case 'apalt-': player.ap.tgtAlt = Math.max(player.ap.tgtAlt - 1000 * FT, 1000 * FT); player.ap.vert = 'ALT'; break;
    case 'apalt+': player.ap.tgtAlt += 1000 * FT; player.ap.vert = 'ALT'; break;
    case 'apspd-': player.ap.tgtSpd = Math.max(player.ap.tgtSpd - 10, player.spec.vapp - 10); player.ap.athr = true; break;
    case 'apspd+': player.ap.tgtSpd += 10; player.ap.athr = true; break;
  }
}

function setupUI() {
  touch = setupTouchControls(input, () => !!player.spec?.Tab);
  setupCameraGestures(renderer.domElement, camSys);
  document.querySelectorAll('[data-act]').forEach(b => b.addEventListener('click', (e) => { e.stopPropagation(); act(b.dataset.act); }));
  document.querySelectorAll('.modal .close').forEach(b => b.addEventListener('click', closeModals));
  input.onKey = (e) => {
    if (!G.running) return;
    const map = { KeyG: 'gear', KeyF: 'flaps', KeyB: 'brake', KeyX: 'spoiler', KeyC: 'view', KeyZ: 'ap', KeyM: 'map', KeyH: 'hangar', KeyV: 'weather', KeyT: 'warp', KeyL: 'lights', KeyP: 'pause', F1: 'help' };
    if (e.code === 'Escape') { closeModals(); return; }
    if (map[e.code] && !e.repeat) act(map[e.code]);
    if (e.code.startsWith('Digit')) { const i = +e.code.slice(5) - 1; if (WEATHER_MODES[i]) setWeather(WEATHER_MODES[i].id); }
  };
  // Startbildschirm
  const acSel = $('#start-ac'), apSel = $('#start-ap'), wxSel = $('#start-wx');
  for (const a of AIRCRAFT) acSel.add(new Option(`${a.name} (${a.cat})`, a.id));
  for (const ap of layouts.slice().sort((a, b) => a.city.localeCompare(b.city, 'de'))) apSel.add(new Option(`${ap.city} – ${ap.name} (${ap.icao})`, ap.icao));
  for (const w of WEATHER_MODES) wxSel.add(new Option(`${w.icon} ${w.name}`, w.id));
  acSel.value = store.get('aircraft', 'a350'); apSel.value = store.get('airport', 'EDDF'); wxSel.value = G.weather;
  $('#start-mode').value = store.get('startMode', 'runway');
  $('#start-go').onclick = () => {
    audio.init();
    const spec = AIRCRAFT.find(a => a.id === acSel.value);
    const ap = layouts.find(a => a.icao === apSel.value);
    store.set('airport', ap.icao); store.set('startMode', $('#start-mode').value);
    if (wxSel.value !== G.weather) setWeather(wxSel.value, true);
    setAircraft(spec);
    $('#start').classList.remove('open');
    G.running = true;
    if ($('#start-mode').value === 'approach') spawnApproach(ap); else spawnRunway(ap);
    $('#hud').classList.add('show');
  };
  // Karte
  mapView = new MapView(layouts, {
    setDest: (ap, id) => { setDest(ap, id); closeModals(); },
    takeoff: (ap, id) => { closeModals(); spawnRunway(ap, id); },
    approach: (ap, id) => { closeModals(); spawnApproach(ap, id); }
  });
  window.addEventListener('resize', () => { if ($('#map-modal').classList.contains('open')) { mapView.resize(); mapView.draw(); } });
  // Hangar
  buildHangar(AIRCRAFT, (spec) => {
    closeModals();
    const fm = player.fm;
    const inAir = !fm.onGround;
    setAircraft(spec, true);
    if (!inAir) { const n = nearestAirport(fm.pos); if (n.dist < 8000) spawnRunway(n.ap, null); }
    toast(`${spec.name} geladen`);
  });
  // Wetter & Einstellungen
  const wxBox = $('#wx-buttons');
  for (const w of WEATHER_MODES) {
    const b = document.createElement('button');
    b.className = 'wx-btn'; b.dataset.wx = w.id; b.innerHTML = `<span>${w.icon}</span>${w.name}`;
    b.onclick = () => { setWeather(w.id); closeModals(); };
    wxBox.appendChild(b);
  }
  const qSel = $('#opt-quality'); qSel.value = quality;
  qSel.onchange = () => { store.set('quality', qSel.value); toast('Grafikqualität wird nach dem Neuladen der Seite übernommen.'); };
  const inv = $('#opt-invert'); inv.checked = input.invert; inv.onchange = () => { input.invert = inv.checked; store.set('invert', inv.checked); };
  const snd = $('#opt-sound'); snd.checked = audio.enabled; snd.onchange = () => { audio.init(); audio.setEnabled(snd.checked); store.set('sound', snd.checked); };
  const mini = $('#opt-mini'); mini.checked = G.showMini; mini.onchange = () => { G.showMini = mini.checked; store.set('mini', mini.checked); applyView(); };
  $('#crash-restart').onclick = () => { const n = nearestAirport(player.fm.pos); spawnRunway(n.ap, null); };
  $('#crash-approach').onclick = () => { const n = G.dest ? G.dest.airport : nearestAirport(player.fm.pos).ap; spawnApproach(n, G.dest ? G.dest.id : null); };
  $('#crash-map').onclick = () => { $('#crash').classList.remove('open'); act('map'); };
  document.addEventListener('visibilitychange', () => { if (document.hidden && G.running) G.paused = true; });
  // iOS: Gesten-Zoom unterbinden
  document.addEventListener('gesturestart', (e) => e.preventDefault());
  document.addEventListener('touchmove', (e) => { if (e.target.closest && !e.target.closest('.scroll')) e.preventDefault(); }, { passive: false });
}

function setWeather(id, silent) {
  G.weather = id;
  store.set('weather', id);
  sky.setMode(id, terrain, airportsMgr);
  applyEnvIntensity();
  document.querySelectorAll('.wx-btn').forEach(b => b.classList.toggle('active', b.dataset.wx === id));
  if (!silent) toast(`Wetter: ${WEATHER_MODES.find(w => w.id === id).name}`);
  if (id === 'nacht' && !G.landingLights && G.running) { G.landingLights = true; }
}

// ------------------------------------------------------------------ Hangar-Vorschaubilder
let thumbsDone = false;
async function renderThumbs() {
  if (thumbsDone) return;
  thumbsDone = true;
  const W = 360, H = 200;
  const rt = new THREE.WebGLRenderTarget(W, H, { samples: 4 });
  rt.texture.colorSpace = THREE.SRGBColorSpace;
  const ts = new THREE.Scene();
  ts.background = new THREE.Color(0x1b2633);
  ts.environment = scene.environment;
  ts.add(new THREE.HemisphereLight(0xdde8ff, 0x445566, 1.4));
  const dl = new THREE.DirectionalLight(0xffffff, 3); dl.position.set(-30, 40, -20); ts.add(dl);
  const cam = new THREE.PerspectiveCamera(30, W / H, 0.5, 1000);
  const px = new Uint8Array(W * H * 4);
  const cv = document.createElement('canvas'); cv.width = W; cv.height = H;
  const ctx = cv.getContext('2d');
  for (const spec of AIRCRAFT) {
    await new Promise(r => setTimeout(r, 16));
    const m = buildAircraft(spec);
    m.update(0.016, { ctrl: { pitch: 0, roll: 0, yaw: 0, throttle: 0 }, flapPos: 0, gearPos: 1, spoilerPos: 0, engine: 0.1, abLevel: 0, ias: 100, gearDown: true }, 0, {});
    m.lightPoints.visible = false;
    ts.add(m.root);
    const L = Math.max(m.length, spec.span);
    cam.position.set(-L * 1.25, L * 0.45, -L * 1.1);
    cam.lookAt(0, -spec.gearH * 0.3, 0);
    renderer.setRenderTarget(rt);
    renderer.render(ts, cam);
    renderer.readRenderTargetPixels(rt, 0, 0, W, H, px);
    renderer.setRenderTarget(null);
    const id = ctx.createImageData(W, H);
    for (let y = 0; y < H; y++) id.data.set(px.subarray((H - 1 - y) * W * 4, (H - y) * W * 4), y * W * 4);
    ctx.putImageData(id, 0, 0);
    setThumb(spec.id, cv.toDataURL('image/jpeg', 0.85));
    ts.remove(m.root);
    m.root.traverse(o => { if (o.geometry) o.geometry.dispose(); });
  }
  rt.dispose();
}

init().catch((e) => {
  console.error(e);
  $('#load-text').textContent = 'Fehler beim Laden: ' + e.message;
});

// Zugriff für Tests und Konsole (z. B. window.EFU.spawnApproach(...))
window.EFU = {
  G, player, input, act, spawnRunway, spawnApproach, setWeather, setAircraft, setDest, camSys, AIRCRAFT,
  layouts: () => layouts, terrain: () => terrain,
  /** Physik synchron vorspulen (für Tests): ctrl = { pitch, roll, throttle } */
  simulate(seconds, ctrl = null) {
    const fm = player.fm, env = { ground: (x, z) => terrain.groundAt(x, z), wind: sky.wind, turb: sky.turb };
    for (let t = 0; t < seconds && !fm.crashed; t += PHYS_DT) {
      if (ctrl && !player.ap.on) { Object.assign(fm.ctrl, ctrl); if (ctrl.throttle !== undefined) input.throttle = ctrl.throttle; }
      G.nav = computeNav(fm, G.dest, G.nav, PHYS_DT);
      player.ap.update(PHYS_DT, fm, G.nav, () => {});
      fm.step(PHYS_DT, env);
      G.simTime += PHYS_DT;
    }
    const a = fm.attitude();
    return { ias: Math.round(fm.ias), alt: Math.round(fm.pos.y), agl: Math.round(fm.agl), onGround: fm.onGround, pitch: +a.pitch.toFixed(1), bank: +a.bank.toFixed(1), hdg: Math.round(a.heading), vs: Math.round(fm.vsFpm), crashed: fm.crashed, reason: fm.crashReason, ap: player.ap.on ? player.ap.lat + '/' + player.ap.vert : 'off' };
  }
};
