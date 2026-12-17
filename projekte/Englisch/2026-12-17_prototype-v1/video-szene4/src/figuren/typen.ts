// Aussehen einer Figur: alles, was eine Person wiedererkennbar macht.
export type Aussehen = {
  haut: string;
  hautLicht: string;
  hautSchatten: string;
  hautTief: string;
  wangen: string;
  lippen: string;
  lippenOben: string;
  lippenLinie: string;
  haare: string;
  haareMitte: string;
  haareSchatten: string;
  haareLicht: string;
  brauen: string;
  iris: string;
  irisLicht: string;
  kontur: string;
  /** Bartschatten über der Oberlippe (0 = keiner, 1 = deutlich) */
  bartschatten: number;
  /** Leichter Schatten an Kinn/Kiefer (0 = keiner) */
  kinnSchatten?: number;
  /** Breite der Schultern im Verhältnis zur Standardfigur */
  schulterBreite: number;
  /** Halsbreite im Verhältnis zur Standardfigur (1 = normal, >1 = sportlich kräftig) */
  halsBreite?: number;
  /** Armdicke / Muskulatur (1 = normal, >1 = sportlich) */
  armStaerke?: number;
  /** Körpergröße im Verhältnis zur Standardfigur */
  groesse: number;
  /** Gesichtsproportionen für individuelle Wiedererkennbarkeit der 5 Personen */
  gesicht?: {
    /** Breite an den Wangenknochen (Standard 63) */
    breite?: number;
    /** Breite an den Kieferwinkeln (Standard 52, kantiger = breiter) */
    kieferBreite?: number;
    /** Kinnbreite (Standard 21) */
    kinnBreite?: number;
    /** Augen-Y-Offset (Standard -864) */
    augenY?: number;
    /** Augenabstand von der Mitte (Standard 29) */
    augenAbstand?: number;
    /** Augenhöhe-Faktor (Standard 0.88 für schmale Mandelaugen, 1.0 normal) */
    augenHoehe?: number;
    /** Brauen-Abstand über Augenmitte (Standard 14 = tief & markant, 20 = höher) */
    brauenAbstand?: number;
    /** Brauendicke (Standard 1.0) */
    brauenDicke?: number;
    /** Nasenbreite an den Flügeln (Standard 15.5) */
    nasenBreite?: number;
    /** Mundbreite (Standard 23) */
    mundBreite?: number;
    /** Stärke der Wangenknochen-Schattierung (0..1) */
    wangenSchatten?: number;
  };
};

export type Outfit = {
  name: string;
  shirt: string;
  shirtLicht?: string;
  shirtSchatten: string;
  kragen: string;
  /** Optionaler Polo-Kragen statt Rundhals */
  polo?: boolean;
  poloLeiste?: string;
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
  armLinksSchulter: 6,
  armLinksEllbogen: -5,
  armRechtsSchulter: 6,
  armRechtsEllbogen: -5,
  atem: 0,
  koerperNeigung: 0,
};

export const mimik = {
  neutral: {},
  staunen: { brauenHoehe: 0.95, brauenWinkel: 0.25, mundOffen: 0.36, mundBreite: 0.68, augenOffen: 1.18 },
  traurig: { brauenHoehe: 0.2, brauenWinkel: 0.85, mundKurve: -0.75, blickY: 0.45, mundBreite: 0.88 },
  kalt: { brauenHoehe: -0.35, brauenWinkel: -0.35, augenOffen: 0.78, mundKurve: -0.12, mundBreite: 0.94 },
  laecheln: { mundKurve: 0.85, brauenHoehe: 0.18, augenOffen: 0.88, mundBreite: 1.06 },
  wut: { brauenHoehe: -0.65, brauenWinkel: -0.95, mundOffen: 0.28, mundBreite: 1.12, mundKurve: -0.45 },
} satisfies Record<string, Partial<Pose>>;

export type MimikName = keyof typeof mimik;
