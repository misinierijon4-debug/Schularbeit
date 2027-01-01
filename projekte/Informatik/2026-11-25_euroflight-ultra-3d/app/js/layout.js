// EuroFlight Ultra 3D – Flughafen-Layout (Bahnen, Schwellen, Terminal-Platzierung)
import { AIRPORTS } from './data.js';
import { project, DEG } from './util.js';

function rwyDir(hdg) { return { x: Math.sin(hdg * DEG), z: -Math.cos(hdg * DEG) }; }

/** Prüft, ob Punkt (x,z) eine Bahn inkl. Sicherheitsstreifen berührt */
function hitsRunway(ap, x, z, clear = 140) {
  for (const r of ap.runways) {
    const dx = x - r.center.x, dz = z - r.center.z;
    const al = dx * r.dir.x + dz * r.dir.z;
    const cr = dx * r.dir.z - dz * r.dir.x;
    if (Math.abs(al) < r.len / 2 + 300 && Math.abs(cr) < r.w / 2 + clear) return true;
  }
  return false;
}

export function buildAirportLayouts() {
  return AIRPORTS.map((a, ai) => {
    const p = project(a.lon, a.lat);
    const ap = { ...a, index: ai, pos: { x: p.x, z: p.z }, runways: [], ends: [] };
    a.rwys.forEach((r, ri) => {
      const [name, hdg, len, w, oe, on] = r;
      const dir = rwyDir(hdg);
      const center = { x: p.x + oe, z: p.z - on };
      const [n1, n2] = name.split('/');
      const rw = { name, hdg, len, w, dir, center, idx: ri, y: 0.1 + ri * 0.035, ends: [] };
      const e1 = { id: n1, rwy: rw, hdg, thr: { x: center.x - dir.x * len / 2, z: center.z - dir.z * len / 2 }, airport: ap };
      const e2 = { id: n2, rwy: rw, hdg: (hdg + 180) % 360, thr: { x: center.x + dir.x * len / 2, z: center.z + dir.z * len / 2 }, airport: ap };
      rw.ends = [e1, e2];
      ap.runways.push(rw);
      ap.ends.push(e1, e2);
    });
    // Ausdehnung
    let ext = 0;
    for (const r of ap.runways) {
      for (const e of r.ends) ext = Math.max(ext, Math.hypot(e.thr.x - p.x, e.thr.z - p.z));
    }
    ap.extent = ext;
    ap.r1 = ext + 1800;
    ap.r2 = ap.r1 + 4500;
    // Terminal-Platzierung (parallel zur längsten Bahn, kollisionsfrei)
    const main = ap.runways.slice().sort((a, b) => b.len - a.len)[0];
    const n = { x: main.dir.z, z: -main.dir.x };     // Normale (links der Bahnrichtung)
    const TL = Math.min(900, Math.max(520, main.len * 0.2)), TD = 110, AD = 300;
    let best = null;
    const offs = [600, -600, 800, -800, 1000, -1000, 1250, -1250, 1500, -1500, 1800, -1800, 2200, -2200, 2700, -2700];
    const shifts = [0, 700, -700, 1400, -1400];
    outer: for (const d of offs) {
      for (const s of shifts) {
        const tx = main.center.x + n.x * d + main.dir.x * s, tz = main.center.z + n.z * d + main.dir.z * s;
        const toRwy = -Math.sign(d);
        let ok = true;
        for (let i = -1; i <= 1 && ok; i += 0.25) {
          for (let j = -0.6; j <= 1; j += 0.2) {
            // j<0: Gebäude hinter dem Vorfeld, j>0: Vorfeld Richtung Bahn
            const off = j < 0 ? j * TD : j * (AD + 40);
            const x = tx + main.dir.x * i * TL / 2 + n.x * toRwy * off;
            const z = tz + main.dir.z * i * TL / 2 + n.z * toRwy * off;
            if (hitsRunway(ap, x, z, 120)) { ok = false; break; }
          }
        }
        if (ok) { best = { x: tx, z: tz, toRwy, d, s }; break outer; }
      }
    }
    if (!best) best = { x: main.center.x + n.x * 3000, z: main.center.z + n.z * 3000, toRwy: -1, d: 3000, s: 0 };
    ap.terminal = {
      x: best.x, z: best.z, len: TL, depth: TD, apron: AD, hdg: main.hdg, dir: main.dir,
      n: { x: n.x * best.toRwy, z: n.z * best.toRwy }, // zeigt vom Terminal Richtung Bahn
      main
    };
    // Kontrollturm hinter dem Terminal-Ende
    ap.tower = {
      x: best.x - ap.terminal.n.x * (TD + 90) + main.dir.x * (TL / 2 + 80),
      z: best.z - ap.terminal.n.z * (TD + 90) + main.dir.z * (TL / 2 + 80),
      h: 75
    };
    if (hitsRunway(ap, ap.tower.x, ap.tower.z, 200)) {
      ap.tower.x = best.x - ap.terminal.n.x * (TD + 160);
      ap.tower.z = best.z - ap.terminal.n.z * (TD + 160);
    }
    // Abstand Terminal ↔ Hauptbahn für Rollweg-Verbindung
    ap.terminal.distMain = Math.abs(best.d);
    ap.r1 = Math.max(ap.r1, Math.hypot(best.x - p.x, best.z - p.z) + 900);
    ap.r2 = ap.r1 + 4500;
    return ap;
  });
}

export function runwayEndById(airport, id) {
  return airport.ends.find(e => e.id === id) || airport.ends[0];
}

/** Bahnende, das am besten zu einem Kurs passt (für Start/Anflug-Vorauswahl) */
export function bestEndForHeading(airport, hdg) {
  let best = airport.ends[0], bd = 999;
  for (const e of airport.ends) {
    const d = Math.abs(((e.hdg - hdg + 540) % 360) - 180);
    if (d < bd || (Math.abs(d - bd) < 1 && e.rwy.len > best.rwy.len)) { bd = d; best = e; }
  }
  return best;
}

export function longestEnd(airport) {
  const r = airport.runways.slice().sort((a, b) => b.len - a.len)[0];
  return r.ends[0];
}
