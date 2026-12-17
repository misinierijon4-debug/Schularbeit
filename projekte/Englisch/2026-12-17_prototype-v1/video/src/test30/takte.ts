// Zeitplan der Testszene (30 fps). Shots mit Dialog richten sich nach der Länge der
// Aufnahme („erst Ton, dann Bild“): Vorlauf + Zeile + Nachlauf.
import { laenge } from "./hilfen";

export const FPS = 30;

/** 1.05 (Ende): „Behold. Prototype V-1. Frictionless perfection.“ … „Hit the switch.“ */
export const A = {
  zeile1: 10,
  get zeile2() {
    return this.zeile1 + laenge("S1-04a") + 12;
  },
  get taste() {
    return this.zeile2 + laenge("S1-04b") + 9;
  },
  get dauer() {
    return this.taste + 4;
  },
};

/** 1.06 Insert Bildschirm (≈ 3 s laut Drehbuch, etwas Luft für den Titel) */
export const B = {
  dauer: 105,
  /** Bild, an dem der Ladebalken voll ist und der Startklang kommt */
  chime: 62,
};

/** 1.07 POV V-1 (≈ 5 s) */
export const C = { dauer: 150, glitch1: 12, glitch2: 30, licht: 40, haende: 66 };

/** 1.08 Totale: V-1 wacht auf und rutscht vom Stuhl (≈ 3 s + stille Pause) */
export const D = { dauer: 108, ruck: 8, kippen: 34, aufprall: 52 };

/** 1.09 Vance: „Magnificent. Truly the future of mankind.“ */
export const E = {
  zeile: 12,
  get dauer() {
    return this.zeile + laenge("S1-05") + 16;
  },
};

/** 1.10 Assistant: „Motor sync at four percent. That's… technically progress.“ */
export const F = {
  zeile: 10,
  get dauer() {
    return this.zeile + laenge("S1-06") + 12;
  },
};

/** 1.11 Victor: „Calibration! Classic newborn motor sync. Give him a second.“ */
export const G = {
  zeile: 12,
  get dauer() {
    return this.zeile + laenge("S1-07") + 26;
  },
};

/** Abspann der Testszene */
export const H = { dauer: 90 };

export const shots = [A, B, C, D, E, F, G, H];
export const anfang = (i: number) =>
  shots.slice(0, i).reduce((s, x) => s + x.dauer, 0);
export const gesamt = anfang(shots.length);
