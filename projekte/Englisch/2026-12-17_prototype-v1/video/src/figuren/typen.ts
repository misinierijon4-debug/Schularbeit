// Aussehen einer Figur: alles, was eine Person wiedererkennbar macht.
export type Aussehen = {
  haut: string;
  hautSchatten: string;
  wangen: string;
  lippen: string;
  lippenLinie: string;
  haare: string;
  haareSchatten: string;
  haareLicht: string;
  brauen: string;
  iris: string;
  /** Bartschatten über der Lippe, 0 = keiner */
  bartschatten: number;
  /** Breite der Schultern im Verhältnis zur Standardfigur */
  schulterBreite: number;
  /** Körpergröße im Verhältnis zur Standardfigur */
  groesse: number;
};

export type Outfit = {
  name: string;
  shirt: string;
  shirtSchatten: string;
  kragen: string;
  aufdruck?: string;
  aufdruckFarbe?: string;
  hose: string;
  hoseSchatten: string;
  schuh: string;
  sohle: string;
};

/** Haltung und Mimik für ein einzelnes Bild. Alle Werte haben Standardwerte. */
export type Pose = {
  /** Augen: 1 = offen, 0 = zu */
  augenOffen: number;
  /** Blickrichtung -1 … 1 */
  blickX: number;
  blickY: number;
  /** Brauen: Höhe (-1 tief … 1 hoch) und Winkel (-1 böse … 1 traurig/besorgt) */
  brauenHoehe: number;
  brauenWinkel: number;
  /** Mund: Öffnung 0 … 1, Breite 0.6 … 1.3, Kurve -1 (traurig) … 1 (Lächeln) */
  mundOffen: number;
  mundBreite: number;
  mundKurve: number;
  /** Kopf: Neigung in Grad, Drehung -1 … 1 (leichte 3/4-Ansicht) */
  kopfNeigung: number;
  kopfDrehung: number;
  /** Arme: Schulter- und Ellbogenwinkel in Grad. 0 = hängt gerade, positiv = vom Körper weg */
  armLinksSchulter: number;
  armLinksEllbogen: number;
  armRechtsSchulter: number;
  armRechtsEllbogen: number;
  /** Atmen 0 … 1 */
  atem: number;
  /** Oberkörper neigen (Grad) */
  koerperNeigung: number;
};

export const grundPose: Pose = {
  augenOffen: 1,
  blickX: 0,
  blickY: 0,
  brauenHoehe: 0,
  brauenWinkel: 0,
  mundOffen: 0,
  mundBreite: 1,
  mundKurve: 0,
  kopfNeigung: 0,
  kopfDrehung: 0,
  armLinksSchulter: 7,
  armLinksEllbogen: -6,
  armRechtsSchulter: 7,
  armRechtsEllbogen: -6,
  atem: 0,
  koerperNeigung: 0,
};

export const mimik = {
  neutral: {},
  staunen: { brauenHoehe: 0.9, brauenWinkel: 0.3, mundOffen: 0.35, mundBreite: 0.65, augenOffen: 1.15 },
  traurig: { brauenHoehe: 0.2, brauenWinkel: 0.9, mundKurve: -0.8, blickY: 0.6, mundBreite: 0.85 },
  kalt: { brauenHoehe: -0.5, brauenWinkel: -0.5, augenOffen: 0.72, mundKurve: -0.15, mundBreite: 0.9 },
  laecheln: { mundKurve: 0.9, brauenHoehe: 0.15, augenOffen: 0.85, mundBreite: 1.05 },
  wut: { brauenHoehe: -0.7, brauenWinkel: -1, mundOffen: 0.3, mundBreite: 1.15, mundKurve: -0.4 },
} satisfies Record<string, Partial<Pose>>;

export type MimikName = keyof typeof mimik;
