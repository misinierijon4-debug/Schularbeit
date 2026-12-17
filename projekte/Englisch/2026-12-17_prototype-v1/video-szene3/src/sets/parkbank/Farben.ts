// Farbpaletten und Hilfen für das Parkbank-Set (Szene 3, Stil B – Flächengrafik).
// licht = 0: später Nachmittag, warmes Gold und Orange (wärmster Ort im Film).
// licht = 1: kühles Graublau nach dem Bruch in Shot 3.25.

export const gold = {
  himmelOben: "#e48a46",
  himmelMitte: "#f2ae54",
  himmelUnten: "#fccd6d",
  horizont: "#ffe79d",
  sonne: "#fff7d1",
  sonneRing: "#ffd97d",
  sonneHauch: "#f9bf62",
  ferneHuegel: "#c98348",
  ferneBuesche: "#a26436",
  mittelBuesche: "#83532f",
  rasenFern: "#b89040",
  rasenMitte: "#977f39",
  rasenVorn: "#766330",
  rasenLicht: "#cea44e",
  weg: "#e8bf7b",
  wegLicht: "#f4d498",
  wegRand: "#c49454",
  wegSchatten: "#ca9958",
  stamm: "#5b3727",
  stammLicht: "#8b5436",
  stammTief: "#3e241b",
  laubHell: "#e28d37",
  laubMitte: "#c46b2c",
  laubTief: "#7a4427",
  laubVornHell: "#d97e2f",
  laubVornMitte: "#9d5027",
  laubVornTief: "#572f20",
  bankHolzHell: "#cf8144",
  bankHolz: "#aa5f2f",
  bankHolzTief: "#703a1e",
  bankEisen: "#3b2c26",
  bankEisenLicht: "#5b443b",
  schatten: "#593524",
  stimmung: "#ffaa44",
};

export const kuehl = {
  himmelOben: "#566e85",
  himmelMitte: "#70889f",
  himmelUnten: "#8fa4b7",
  horizont: "#b4c4d0",
  sonne: "#dde7ef",
  sonneRing: "#c0cfd9",
  sonneHauch: "#9eb2c2",
  ferneHuegel: "#64788a",
  ferneBuesche: "#4c5f72",
  mittelBuesche: "#3b4d5e",
  rasenFern: "#5c707c",
  rasenMitte: "#4a5d6a",
  rasenVorn: "#394a56",
  rasenLicht: "#6e828f",
  weg: "#96a5b1",
  wegLicht: "#aebbc5",
  wegRand: "#758592",
  wegSchatten: "#7d8d9a",
  stamm: "#2d3845",
  stammLicht: "#465667",
  stammTief: "#1d2530",
  laubHell: "#617584",
  laubMitte: "#475968",
  laubTief: "#2f3e4b",
  laubVornHell: "#556876",
  laubVornMitte: "#3b4c5a",
  laubVornTief: "#23303b",
  bankHolzHell: "#6b7b88",
  bankHolz: "#50606d",
  bankHolzTief: "#35424d",
  bankEisen: "#212b36",
  bankEisenLicht: "#384756",
  schatten: "#1c2836",
  stimmung: "#2c4969",
};

export type ParkFarben = typeof gold;

export const clamp01 = (v: number) => Math.max(0, Math.min(1, v));

const hexZuRgb = (hex: string): [number, number, number] => {
  const n = parseInt(hex.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
};

const kanalHex = (v: number) =>
  Math.round(Math.max(0, Math.min(255, v)))
    .toString(16)
    .padStart(2, "0");

export function mischeFarbe(a: string, b: string, t: number): string {
  const k = clamp01(t);
  if (k <= 0) return a;
  if (k >= 1) return b;
  const [ar, ag, ab] = hexZuRgb(a);
  const [br, bg, bb] = hexZuRgb(b);
  return `#${kanalHex(ar + (br - ar) * k)}${kanalHex(ag + (bg - ag) * k)}${kanalHex(ab + (bb - ab) * k)}`;
}

export function parkPalette(licht: number): ParkFarben {
  const t = clamp01(licht);
  if (t <= 0) return gold;
  if (t >= 1) return kuehl;
  const out = {} as Record<keyof ParkFarben, string>;
  for (const key of Object.keys(gold) as (keyof ParkFarben)[]) {
    out[key] = mischeFarbe(gold[key], kuehl[key], t);
  }
  return out as ParkFarben;
}

/** Deterministisches Handkamera-Wackeln (nur über Frame, ohne Math.random). */
export function handkamera(frame: number, staerke: number) {
  const s = clamp01(staerke);
  if (s <= 0) return { x: 0, y: 0, r: 0 };
  const t = frame / 30;
  return {
    x: (Math.sin(t * 2.4) * 7.5 + Math.sin(t * 5.9) * 3.2) * s,
    y: (Math.sin(t * 1.85) * 5.2 + Math.sin(t * 4.4) * 2.4) * s,
    r: (Math.sin(t * 1.65) * 0.42 + Math.sin(t * 3.8) * 0.18) * s,
  };
}

/** Gemeinsamer Schattenfaktor für alle Schatten (von links nach rechts-vorn). */
export function schattenLaenge(sonnenstand: number) {
  return 1 + clamp01(sonnenstand) * 0.72;
}
