// Anschlüsse zwischen den Shots: Was nach einem Shot gilt, muss im nächsten gleich aussehen.
import { mimik } from "../figuren/typen";

/**
 * Victor steht etwas weiter rechts als im Set-Standbild (1279), damit seine große
 * Präsentiergeste V-1 nicht berührt (Drehbuch-Regel 7: Victor berührt V-1 nie freiwillig).
 */
export const VICTOR_X = 1310;

/** „Behold“: Arm zum Stuhl hoch erhoben, die andere Hand offen neben dem Körper */
export const beholdArme = {
  armLinksSchulter: 136,
  armLinksEllbogen: -26,
  armRechtsSchulter: 34,
  armRechtsEllbogen: -58,
};

/** Wie weit V-1 in 1.08 nach unten rutscht (Raumeinheiten) und wie stark er kippt */
export const FALL = { y: 345, x: 40, r: -16 };

/** V-1 nach dem Rutschen: halb unter der Bildkante, ein Arm ragt nach oben (ab 1.08) */
export const v1Unten = (f: number) => ({
  x: 960 + FALL.x,
  y: 995 + FALL.y,
  r: FALL.r,
  pose: {
    ...mimik.staunen,
    augenOffen: 1.1,
    blickY: -0.7,
    blickX: 0.3,
    kopfNeigung: -24 + Math.sin(f * 0.16) * 3,
    armRechtsSchulter: 143 + Math.sin(f * 0.16) * 4,
    armRechtsEllbogen: 10,
    armLinksSchulter: 33,
    armLinksEllbogen: -89,
  },
});
