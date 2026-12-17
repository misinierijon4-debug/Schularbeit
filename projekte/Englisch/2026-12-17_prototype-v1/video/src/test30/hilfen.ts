import { Easing, interpolate } from "remotion";
import { stimmen, type StimmenId } from "./stimmen";

export const fest = {
  extrapolateLeft: "clamp",
  extrapolateRight: "clamp",
} as const;

/** Weicher Übergang zwischen zwei Werten in einem Bildbereich (mit Easing). */
export function weich(
  frame: number,
  [von, bis]: [number, number],
  [a, b]: [number, number],
  easing: (t: number) => number = Easing.inOut(Easing.cubic),
) {
  return interpolate(frame, [von, bis], [a, b], { ...fest, easing });
}

/**
 * Augenfaktor fürs Blinzeln (1 = offen, 0 = zu). Ein Lidschlag dauert 5 Bilder.
 * `starts` sind die Bilder, an denen ein Lidschlag beginnt.
 */
export function blinzeln(frame: number, starts: number[], dauer = 5) {
  for (const s of starts) {
    const d = frame - s;
    if (d >= 0 && d < dauer) {
      const mitte = (dauer - 1) / 2;
      return Math.min(1, Math.abs(d - mitte) / (mitte + 0.5)) * 0.9;
    }
  }
  return 1;
}

/**
 * Mundbewegung aus der Lautstärke der Aufnahme (Regel 5 im Drehbuch: der Mund öffnet
 * sich mit der Lautstärke der Stimme). `frame` zählt ab dem Start der Zeile.
 */
export function sprechen(id: StimmenId, frame: number, staerke = 0.75) {
  const h = stimmen[id].huelle;
  const i = Math.floor(frame);
  const v = i >= 0 && i < h.length ? h[i] : 0;
  // Kleine Breitenwechsel, damit nicht nur ein Kiefer auf und zu klappt
  const form = Math.sin(frame * 1.9) * 0.5 + Math.sin(frame * 0.7) * 0.5;
  return {
    mundOffen: v * staerke,
    mundBreite: 1 - v * 0.12 + form * v * 0.1,
  };
}

/** Dauer einer Zeile in Bildern. */
export const laenge = (id: StimmenId) => stimmen[id].bilder;

/** Kamerawackeln beim Aufprall (Regel 2: ca. 4 Bilder). Liefert Versatz in Raumeinheiten. */
export function wackeln(frame: number, start: number, staerke = 12) {
  const d = frame - start;
  if (d < 0 || d > 5) return { x: 0, y: 0 };
  const rest = 1 - d / 6;
  return {
    x: Math.sin(d * 2.7 + 0.4) * staerke * rest,
    y: Math.cos(d * 3.3) * staerke * rest,
  };
}

/** Pseudozufall ohne Math.random (gleiches Ergebnis in jedem Render). */
export function zufall(n: number) {
  const x = Math.sin(n * 127.1 + 311.7) * 43758.5453;
  return x - Math.floor(x);
}
