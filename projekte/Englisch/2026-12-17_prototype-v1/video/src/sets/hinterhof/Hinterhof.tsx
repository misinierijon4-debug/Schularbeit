import type React from "react";
import { useCurrentFrame } from "remotion";
import { Ben, benMimik, type BenPose } from "../../figuren/Ben";
import { Lewis, lewisMimik, type LewisPose } from "../../figuren/Lewis";
import { DanielFigur } from "../../figuren/stilB/daniel";
import { DucFigur } from "../../figuren/stilB/duc";
import { ErijonFigur } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { GasseHintergrund, TuerFluegel, gasse, type GasseFarben } from "./Gasse";

export type Ort = { x: number; y: number; k: number };

export type HinterhofRolle =
  | "assistant"
  | "victor"
  | "v1"
  | "bystander1"
  | "bystander2";

type FigurOptionen<P = Partial<Pose>> = Partial<Ort> & {
  pose?: P;
  aus?: boolean;
  /** Bodenschatten unterdrücken (z. B. wenn Figur am Boden ab Brust angeschnitten ist) */
  schattenAus?: boolean;
};

type BystanderOptionen = FigurOptionen & {
  lachen?: number;
  schief?: number;
};

export type HinterhofRegie = {
  assistant?: FigurOptionen<LewisPose>;
  victor?: FigurOptionen<BenPose>;
  v1?: FigurOptionen;
  bystander1?: BystanderOptionen;
  bystander2?: BystanderOptionen;
};

export type HinterhofSzene = "leer" | "2.01" | "2.02" | "2.04" | "2.06" | "2.14";

export type HinterhofProps = {
  szene?: HinterhofSzene;
  palette?: GasseFarben;
  /** Metalltür offen (0 = geschlossen, 1 = voll gegen die Wand geöffnet) */
  offen?: number;
  /** Kamera-Ausschnitt (Mittelpunkt x, y und Zoom k) */
  kamera?: Partial<Ort>;
  /** Handkamera-Wackeln (0 bis 1), deterministisch über useCurrentFrame ohne Math.random */
  wackeln?: number;
  /** Optionale Kamera-Neigung in Grad (z. B. schiefer Blick in 2.05) */
  neigung?: number;
  /** Weiße Handylichter an/aus (oder explizit "gasse" / "nah") */
  handylicht?: boolean | "gasse" | "nah";
  /** Position, Maßstab, Pose und Ausblenden aller Figuren */
  figuren?: HinterhofRegie;
};

const TOTAL: Ort = { x: 960, y: 540, k: 1 };

/** Deterministische Handkamera-Drift ohne Math.random */
export function handkameraOffset(frame: number, staerke: number) {
  const w = Math.max(0, Math.min(1, staerke));
  if (w === 0) {
    return { dx: 0, dy: 0, rot: 0, overscale: 1 };
  }
  const t = frame / 30;
  const dx =
    (Math.sin(t * 2.3 + 0.4) * 7 +
      Math.sin(t * 5.7 + 1.9) * 3.5 +
      Math.cos(t * 1.1) * 4) *
    w;
  const dy =
    (Math.cos(t * 1.9 + 0.8) * 5 +
      Math.sin(t * 4.9 + 2.5) * 2.5 +
      Math.sin(t * 0.9) * 3) *
    w;
  const rot =
    (Math.sin(t * 1.7 + 0.6) * 0.65 + Math.cos(t * 4.3 + 1.2) * 0.25) * w;
  return { dx, dy, rot, overscale: 1 + 0.03 * w };
}

/** Berechnet den exakten Bildschirm-Mittelpunkt des Handys von Duc/Daniel (seite = -1) */
function handyPunkt(
  ort: Ort,
  pose: Partial<Pose>,
  armX: number,
): { x: number; y: number } {
  const schulter = ((pose.armRechtsSchulter ?? 6) * Math.PI) / 180;
  const ellbogen = ((pose.armRechtsEllbogen ?? -5) * Math.PI) / 180;
  const neigung = ((pose.koerperNeigung ?? 0) * Math.PI) / 180;
  const gesamt = schulter + ellbogen;
  // In teile.tsx: scale(-1 1) translate(armX -538) rotate(-schulter) -> (4, 128) -> rotate(-ellbogen) -> (0, 102)
  const ex = armX + 4 * Math.cos(schulter) + 128 * Math.sin(schulter);
  const ey = -538 - 4 * Math.sin(schulter) + 128 * Math.cos(schulter);
  const hxLocal = -(ex + 102 * Math.sin(gesamt));
  const hyLocal = ey + 102 * Math.cos(gesamt);
  // Körperneigung um (0, -340) berücksichtigen
  const rx = hxLocal * Math.cos(neigung) - (hyLocal + 340) * Math.sin(neigung);
  const ry = hxLocal * Math.sin(neigung) + (hyLocal + 340) * Math.cos(neigung) - 340;
  return {
    x: ort.x + rx * ort.k,
    y: ort.y + ry * ort.k,
  };
}

// Voreinstellungen pro Shot: Ben & Lewis (~998 hoch) werden über den Maßstab (~0,78×)
// gegenüber Erijon/Duc/Daniel (~778 hoch) an Bildtiefe und Türhöhe (606 Einheiten) angeglichen.
type SzenenVorgabe = {
  offen: number;
  kamera: Ort;
  handylicht: boolean | "gasse" | "nah";
  wackeln: number;
  assistant: { ort: Ort; aus: boolean; pose: LewisPose };
  victor: { ort: Ort; aus: boolean; pose: BenPose };
  v1: { ort: Ort; aus: boolean; schattenAus?: boolean; pose: Partial<Pose> };
  bystander1: {
    ort: Ort;
    aus: boolean;
    lachen: number;
    schief: number;
    pose: Partial<Pose>;
  };
  bystander2: {
    ort: Ort;
    aus: boolean;
    lachen: number;
    schief: number;
    pose: Partial<Pose>;
  };
};

// V-1s angestrengtes Lächeln mit weit aufgerissenen, ängstlichen Augen (Shot 2.06)
export const v1AngstLaecheln: Partial<Pose> = {
  augenOffen: 1.32,
  brauenHoehe: 1.0,
  brauenWinkel: 0.96,
  blickX: 0.34,
  blickY: -0.05,
  mundKurve: 1.0,
  mundBreite: 1.24,
  mundOffen: 0.16,
  kopfNeigung: -3,
  armLinksSchulter: 8,
  armLinksEllbogen: -14,
  armRechtsSchulter: 8,
  armRechtsEllbogen: -14,
};

// V-1 am Boden, traurig, Blick nach unten (Shot 2.14)
export const v1TraurigUnten: Partial<Pose> = {
  ...mimik.traurig,
  augenOffen: 0.62,
  brauenHoehe: 0.32,
  brauenWinkel: 0.98,
  blickX: 0,
  blickY: 1.65,
  mundKurve: -0.9,
  mundBreite: 0.84,
  mundOffen: 0,
  kopfNeigung: 8,
  koerperNeigung: 3,
  armLinksSchulter: 8,
  armLinksEllbogen: -14,
  armRechtsSchulter: 8,
  armRechtsEllbogen: -14,
};

// Standard-Armhaltung für Bystander, die mit erhobenem Handy nach links Richtung V-1 filmen
const BYSTANDER1_FILM_POSE: Partial<Pose> = {
  blickX: -0.78,
  blickY: 0.04,
  kopfNeigung: -4,
  koerperNeigung: -2,
  armRechtsSchulter: 42,
  armRechtsEllbogen: 102,
  armLinksSchulter: 8,
  armLinksEllbogen: -14,
};

const BYSTANDER2_FILM_POSE: Partial<Pose> = {
  augenOffen: 0.78,
  mundKurve: 0.38,
  blickX: -0.86,
  blickY: 0.08,
  kopfNeigung: -6,
  koerperNeigung: -3,
  armRechtsSchulter: 46,
  armRechtsEllbogen: 98,
  armLinksSchulter: 10,
  armLinksEllbogen: -12,
};

const VORGABEN: Record<HinterhofSzene, SzenenVorgabe> = {
  leer: {
    offen: 0,
    kamera: TOTAL,
    handylicht: false,
    wackeln: 0,
    assistant: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    victor: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    v1: { ort: { x: 625, y: 856, k: 0.82 }, aus: true, pose: {} },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: true,
      lachen: 0.8,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: true,
      lachen: 0,
      schief: 0.85,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
  // 2.01: Tür offen, Assistant in der Tür, V-1 vorne am Boden (ab Brust, tief im Bild)
  "2.01": {
    offen: 0.86,
    kamera: { x: 855, y: 540, k: 1.12 },
    handylicht: false,
    wackeln: 0.35,
    assistant: {
      ort: { x: 626, y: 766, k: 0.545 },
      aus: false,
      pose: {
        ...lewisMimik.gelangweilt,
        blickX: 0.42,
        blickY: 0.85,
        mundKurve: -0.24,
        kopfNeigung: 6,
        armLinksSchulter: 14,
        armLinksEllbogen: -42,
        armRechtsSchulter: 16,
        armRechtsEllbogen: -48,
      },
    },
    victor: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    v1: {
      // Fußpunkt tief unterhalb des Rahmens: nur Oberkörper ab Brust + Kopf im unteren Bildteil sichtbar
      ort: { x: 1020, y: 1598, k: 1.18 },
      aus: false,
      schattenAus: true,
      pose: {
        augenOffen: 1.18,
        brauenHoehe: 0.82,
        brauenWinkel: 0.88,
        blickX: -0.75,
        blickY: -0.65,
        mundOffen: 0.14,
        mundKurve: -0.58,
        mundBreite: 0.86,
        kopfNeigung: -10,
        koerperNeigung: -6,
        armLinksSchulter: 18,
        armLinksEllbogen: -10,
        armRechtsSchulter: 24,
        armRechtsEllbogen: -12,
      },
    },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
  // 2.02: Victor in der Tür, kalter Blick auf V-1 am Boden (Totale / Wide Shot)
  "2.02": {
    offen: 0.72,
    kamera: TOTAL,
    handylicht: false,
    wackeln: 0,
    assistant: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    victor: {
      ort: { x: 628, y: 766, k: 0.545 },
      aus: false,
      pose: {
        ...benMimik.kalt,
        blickX: 0.45,
        blickY: 0.9,
        kopfNeigung: 4,
        armLinksSchulter: 5,
        armLinksEllbogen: -8,
        armRechtsSchulter: 6,
        armRechtsEllbogen: -10,
      },
    },
    v1: {
      // V-1 tief im Vordergrund rechts, ab Brust angeschnitten
      ort: { x: 1060, y: 1648, k: 1.2 },
      aus: false,
      schattenAus: true,
      pose: {
        ...mimik.traurig,
        augenOffen: 1.08,
        brauenHoehe: 0.65,
        brauenWinkel: 0.92,
        blickX: -0.82,
        blickY: -0.75,
        mundKurve: -0.68,
        kopfNeigung: -12,
        koerperNeigung: -5,
        armLinksSchulter: 16,
        armLinksEllbogen: -8,
        armRechtsSchulter: 20,
        armRechtsEllbogen: -10,
      },
    },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
  // 2.04: Beide Bystander kommen von rechts, Handylichter treffen V-1 an der Tür
  "2.04": {
    offen: 0,
    kamera: TOTAL,
    handylicht: "gasse",
    wackeln: 0.25,
    assistant: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    victor: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    v1: {
      ort: { x: 618, y: 856, k: 0.82 },
      aus: false,
      pose: {
        augenOffen: 1.22,
        brauenHoehe: 0.88,
        brauenWinkel: 0.9,
        blickX: 0.88,
        blickY: 0,
        mundOffen: 0.14,
        mundKurve: -0.48,
        mundBreite: 0.84,
        kopfNeigung: -5,
        koerperNeigung: -3,
        // Arme angespannt nah am Körper (nicht vor dem Schoß gekreuzt)
        armLinksSchulter: 10,
        armLinksEllbogen: -18,
        armRechtsSchulter: 12,
        armRechtsEllbogen: -22,
      },
    },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: false,
      lachen: 0.78,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: false,
      lachen: 0,
      schief: 0.9,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
  // 2.06: Nahaufnahme von V-1, Mund lächelt, Augen weit und ängstlich, Handylichter von rechts
  "2.06": {
    offen: 0,
    kamera: { x: 622, y: 312, k: 3.35 },
    handylicht: "nah",
    wackeln: 0.2,
    assistant: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    victor: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    v1: {
      ort: { x: 618, y: 856, k: 0.82 },
      aus: false,
      pose: v1AngstLaecheln,
    },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
  // 2.14: Nahaufnahme von V-1 am Boden, traurig, Blick nach unten (tief im Bild, ab Brust)
  "2.14": {
    offen: 0,
    kamera: { x: 745, y: 695, k: 1.95 },
    handylicht: false,
    wackeln: 0.15,
    assistant: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    victor: { ort: { x: 626, y: 766, k: 0.545 }, aus: true, pose: {} },
    v1: {
      // Tief im Bild: oberer Rahmen zeigt viel kalten Hinterhof/Asphalt, V-1 sitzt unten ab Brust im Bild
      ort: { x: 745, y: 1555, k: 1.15 },
      aus: false,
      schattenAus: true,
      pose: v1TraurigUnten,
    },
    bystander1: {
      ort: { x: 1215, y: 904, k: 0.86 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER1_FILM_POSE,
    },
    bystander2: {
      ort: { x: 1625, y: 948, k: 0.92 },
      aus: true,
      lachen: 0,
      schief: 0,
      pose: BYSTANDER2_FILM_POSE,
    },
  },
};

export function Hinterhof({
  szene = "leer",
  palette: p = gasse,
  offen,
  kamera,
  wackeln,
  neigung = 0,
  handylicht,
  figuren = {},
}: HinterhofProps) {
  const frame = useCurrentFrame();
  const base = VORGABEN[szene];

  const tuerOffen = offen ?? base.offen;
  const wackelWert = wackeln ?? base.wackeln;
  const lichtModus = handylicht ?? base.handylicht;
  const camBase: Ort = { ...base.kamera, ...kamera };
  const drift = handkameraOffset(frame, wackelWert);
  const kEff = camBase.k * drift.overscale * (neigung !== 0 ? 1.06 : 1);
  const camX = camBase.x + drift.dx / camBase.k;
  const camY = camBase.y + drift.dy / camBase.k;
  const gesamtRot = neigung + drift.rot;

  const assistantOrt: Ort = { ...base.assistant.ort, ...figuren.assistant };
  const assistantAus = figuren.assistant?.aus ?? base.assistant.aus;
  const assistantPose: LewisPose = {
    ...base.assistant.pose,
    ...figuren.assistant?.pose,
  };

  const victorOrt: Ort = { ...base.victor.ort, ...figuren.victor };
  const victorAus = figuren.victor?.aus ?? base.victor.aus;
  const victorPose: BenPose = { ...base.victor.pose, ...figuren.victor?.pose };

  const v1Ort: Ort = { ...base.v1.ort, ...figuren.v1 };
  const v1Aus = figuren.v1?.aus ?? base.v1.aus;
  const v1SchattenAus = figuren.v1?.schattenAus ?? base.v1.schattenAus ?? false;
  const v1Pose: Partial<Pose> = { ...base.v1.pose, ...figuren.v1?.pose };

  const b1Ort: Ort = { ...base.bystander1.ort, ...figuren.bystander1 };
  const b1Aus = figuren.bystander1?.aus ?? base.bystander1.aus;
  const b1Pose: Partial<Pose> = {
    ...base.bystander1.pose,
    ...figuren.bystander1?.pose,
  };
  const b1Lachen = figuren.bystander1?.lachen ?? base.bystander1.lachen;
  const b1Schief = figuren.bystander1?.schief ?? base.bystander1.schief;

  const b2Ort: Ort = { ...base.bystander2.ort, ...figuren.bystander2 };
  const b2Aus = figuren.bystander2?.aus ?? base.bystander2.aus;
  const b2Pose: Partial<Pose> = {
    ...base.bystander2.pose,
    ...figuren.bystander2?.pose,
  };
  const b2Lachen = figuren.bystander2?.lachen ?? base.bystander2.lachen;
  const b2Schief = figuren.bystander2?.schief ?? base.bystander2.schief;

  const person = (
    ort: Ort,
    aus: boolean,
    schattenAus: boolean,
    inhalt: React.ReactNode,
  ) => {
    if (aus) return null;
    return (
      <g transform={`translate(${ort.x} ${ort.y}) scale(${ort.k})`}>
        {!schattenAus && (
          <ellipse rx="134" ry="17" fill={p.schatten} opacity="0.56" />
        )}
        {inhalt}
      </g>
    );
  };

  // Handylicht-Modus automatisch wählen, wenn einfach `handylicht={true}` gesetzt ist
  const effektivesLicht: false | "gasse" | "nah" =
    lichtModus === false
      ? false
      : lichtModus === true
        ? !b1Aus || !b2Aus
          ? "gasse"
          : "nah"
        : lichtModus;

  // Ursprungspunkte der beiden Handys für die halbtransparenten Lichtflächen
  const p1 = handyPunkt(b1Ort, b1Pose, 78);
  const p2 = handyPunkt(b2Ort, b2Pose, 86);
  const zielX = v1Ort.x;
  const zielY = v1Ort.y - 460 * v1Ort.k;

  return (
    <svg
      width="1920"
      height="1080"
      viewBox={`${camX - 960 / kEff} ${camY - 540 / kEff} ${1920 / kEff} ${1080 / kEff}`}
      fontFamily="Arial, sans-serif"
    >
      <g
        transform={
          gesamtRot !== 0
            ? `rotate(${gesamtRot.toFixed(2)} ${camX} ${camY})`
            : undefined
        }
      >
        {/* 1. Hintergrund-Architektur (Ziegelwand, Türrahmen/Innenraum, Asphalt, Pfützen, Tonnen) */}
        <GasseHintergrund p={p} offen={tuerOffen} />

        {/* 2. Figuren in der Türöffnung (sichtbar, sobald die Tür einen Spalt offen ist) */}
        {tuerOffen > 0.08 &&
          person(
            assistantOrt,
            assistantAus,
            figuren.assistant?.schattenAus ?? false,
            <svg x="-245" y="-1050" width="490" height="1075" overflow="visible">
              <Lewis
                rolle="assistant"
                style={{ width: 490, height: 1075 }}
                pose={assistantPose}
              />
            </svg>,
          )}
        {tuerOffen > 0.08 &&
          person(
            victorOrt,
            victorAus,
            figuren.victor?.schattenAus ?? false,
            <svg x="-255" y="-1055" width="510" height="1080" overflow="visible">
              <Ben
                outfit="blazer"
                style={{ width: 510, height: 1080 }}
                pose={victorPose}
              />
            </svg>,
          )}

        {/* 3. Beweglicher Metall-Türflügel */}
        <TuerFluegel p={p} offen={tuerOffen} />

        {/* 4. Figuren im Hinterhof (nach Tiefe geordnet: V-1, Bystander 1, Bystander 2) */}
        {person(v1Ort, v1Aus, v1SchattenAus, <ErijonFigur pose={v1Pose} />)}

        {person(
          b1Ort,
          b1Aus,
          figuren.bystander1?.schattenAus ?? false,
          <DucFigur
            outfit="bystander"
            lachen={b1Lachen}
            schief={b1Schief}
            pose={b1Pose}
          />,
        )}

        {person(
          b2Ort,
          b2Aus,
          figuren.bystander2?.schattenAus ?? false,
          <DanielFigur
            outfit="bystander"
            lachen={b2Lachen}
            schief={b2Schief}
            pose={b2Pose}
          />,
        )}

        {/* 5. Weiße Handylichter (Stil B: ein bis zwei halbtransparente, klare Flächen, keine Verläufe) */}
        {effektivesLicht === "gasse" && (
          <g>
            {!b1Aus && (
              <>
                <polygon
                  points={`${p1.x},${p1.y} ${zielX - 185},${zielY - 220} ${zielX - 185},${zielY + 295}`}
                  fill="#eef6ff"
                  opacity="0.14"
                />
                <polygon
                  points={`${p1.x},${p1.y} ${zielX - 145},${zielY - 110} ${zielX - 145},${zielY + 150}`}
                  fill="#ffffff"
                  opacity="0.18"
                />
                <circle cx={p1.x} cy={p1.y} r="10" fill="#ffffff" opacity="0.9" />
              </>
            )}
            {!b2Aus && (
              <>
                <polygon
                  points={`${p2.x},${p2.y} ${zielX - 165},${zielY - 170} ${zielX - 165},${zielY + 325}`}
                  fill="#eef6ff"
                  opacity="0.11"
                />
                <polygon
                  points={`${p2.x},${p2.y} ${zielX - 125},${zielY - 70} ${zielX - 125},${zielY + 185}`}
                  fill="#ffffff"
                  opacity="0.15"
                />
                <circle cx={p2.x} cy={p2.y} r="10" fill="#ffffff" opacity="0.9" />
              </>
            )}
          </g>
        )}

        {effektivesLicht === "nah" && (
          <g>
            {/* Zwei klare, halbtransparente weiße Handylicht-Flächen von außerhalb des rechten Rands bis über den linken Rand */}
            <polygon
              points={`${camX + 420},${camY - 90} ${camX - 420},${camY - 265} ${camX - 420},${camY + 145}`}
              fill="#f0f7ff"
              opacity="0.16"
            />
            <polygon
              points={`${camX + 420},${camY + 55} ${camX - 420},${camY - 120} ${camX - 420},${camY + 250}`}
              fill="#ffffff"
              opacity="0.18"
            />
          </g>
        )}
      </g>
    </svg>
  );
}
