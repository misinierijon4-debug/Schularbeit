// Wiederverwendbares Parkbank-Set (Szene 3) in Stil B – Flächengrafik.
// Vorbild für Aufbau, Props und Qualität: video/src/sets/labor/Labor.tsx.
//
// Koordinaten-Ausgleich der Figuren (wie in Labor.tsx):
// - Erijon (V-1) und Daniel (De Lacey): Standhöhe ca. 778
// - Lewis (Felix): Standhöhe ca. 998 -> Maßstab k * (778 / 998) ≈ 0.78

import { useCurrentFrame } from "remotion";
import { Lewis, lewisMimik, type LewisPose } from "../../figuren/Lewis";
import { DanielFigur } from "../../figuren/stilB/daniel";
import { ErijonFigur } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { clamp01, handkamera, parkPalette, schattenLaenge } from "./Farben";
import { InsertBuch, InsertHandBank, InsertHandgelenk, V1VonUnten } from "./Inserts";
import {
  Bank,
  Buch,
  Einkaufstasche,
  ParkHintergrund,
  VorderBaum,
  type RequisitOrt,
} from "./Kulisse";

type Ort = { x: number; y: number; k: number };
type Rolle = "v1" | "delacey" | "felix";

type FigurSteuerung = Partial<Ort> & {
  pose?: Partial<Pose> & Pick<LewisPose, "zaehne">;
  aus?: boolean;
  sitzend?: boolean;
  aufrecht?: boolean;
  buch?: boolean;
  mitTasche?: boolean;
  hinterBaum?: boolean;
};

export type ParkbankSzene =
  | "leer"
  | "3.01"
  | "3.06"
  | "3.09"
  | "3.13"
  | "3.17"
  | "3.25"
  | "3.26"
  | "3.30";

export type ParkbankProps = {
  szene?: ParkbankSzene;
  /** 0 = goldenes Nachmittagslicht, 1 = kühles Graublau (Wechsel in 3.25) */
  licht?: number;
  /** 0 bis 1: Sonne sinkt in der Montage, Schatten werden länger */
  sonnenstand?: number;
  /** Virtuelle Kamera (Mittelpunkt x, y und Zoom k) */
  kamera?: Partial<Ort>;
  /** 0 bis 1: Handkamera-Wackeln (deterministisch über useCurrentFrame) */
  wackeln?: number;
  /** Buch auf der Bank oder an eigener Position */
  buch?: boolean | RequisitOrt;
  /** Abgestellte Einkaufstasche am Boden */
  tasche?: boolean | RequisitOrt;
  /** Einzelsteuerung der Figuren (Position, Maßstab, Pose, Ausblenden) */
  figuren?: Partial<Record<Rolle, FigurSteuerung>>;
};

const total: Ort = { x: 960, y: 540, k: 1 };

const v1AngstPose: Partial<Pose> = {
  augenOffen: 1.18,
  brauenHoehe: 0.78,
  brauenWinkel: 0.88,
  mundOffen: 0.14,
  mundBreite: 0.82,
  mundKurve: -0.68,
  blickX: 0.92,
  kopfNeigung: 6,
  koerperNeigung: 13,
  armLinksSchulter: 6,
  armLinksEllbogen: -18,
  armRechtsSchulter: 4,
  armRechtsEllbogen: -14,
};

const v1OffenPose: Partial<Pose> = {
  augenOffen: 1.06,
  brauenHoehe: 0.42,
  brauenWinkel: 0.24,
  mundOffen: 0,
  mundBreite: 1.04,
  mundKurve: 0.62,
  blickX: 0.72,
  kopfNeigung: 3,
  koerperNeigung: 0,
  armLinksSchulter: 9,
  armLinksEllbogen: -14,
  armRechtsSchulter: 9,
  armRechtsEllbogen: -12,
};

const deLaceyWarmPose: Partial<Pose> = {
  brauenHoehe: 0.12,
  brauenWinkel: 0.08,
  mundOffen: 0.04,
  mundKurve: 0.36,
  kopfNeigung: -3,
  armLinksSchulter: 10,
  armLinksEllbogen: -28,
  armRechtsSchulter: 10,
  armRechtsEllbogen: -26,
};

const deLaceySuchendPose: Partial<Pose> = {
  brauenHoehe: 0.65,
  brauenWinkel: 0.85,
  mundOffen: 0.24,
  mundBreite: 0.88,
  mundKurve: -0.58,
  kopfNeigung: -7,
  koerperNeigung: -3,
  // Rechter Arm (im Bild links) greift blind ins Leere Richtung V-1
  armRechtsSchulter: 68,
  armRechtsEllbogen: -10,
  armLinksSchulter: 14,
  armLinksEllbogen: -24,
};

const felixErschrockenPose: LewisPose = {
  ...lewisMimik.angst,
  mundOffen: 0.34,
  blickX: -0.95,
  kopfNeigung: 5,
  koerperNeigung: 4,
  // Linker Arm (im Bild links) zuckt erschrocken leicht hoch/zur Seite, rechts hält die Tasche
  armLinksSchulter: 24,
  armLinksEllbogen: 44,
  armRechtsSchulter: 12,
  armRechtsEllbogen: -8,
};

const felixDanebenPose: LewisPose = {
  ...lewisMimik.traurig,
  augenOffen: 1.05,
  brauenHoehe: 0.52,
  brauenWinkel: 0.68,
  mundOffen: 0.08,
  mundKurve: -0.46,
  blickX: -0.9,
  kopfNeigung: -4,
  koerperNeigung: -2,
  armLinksSchulter: 14,
  armLinksEllbogen: -6,
  armRechtsSchulter: 10,
  armRechtsEllbogen: -10,
};

const szeneVorgabe = (szene: ParkbankSzene) => {
  switch (szene) {
    case "3.01":
      return {
        licht: 0,
        sonnenstand: 0.18,
        kamera: total,
        buch: { x: 1064, y: 716, winkel: -5, k: 1.06 } as RequisitOrt,
        tasche: false as boolean | RequisitOrt,
        v1: {
          x: 322,
          y: 924,
          k: 0.8,
          aus: false,
          sitzend: false,
          aufrecht: false,
          buch: false,
          hinterBaum: true,
          pose: v1AngstPose,
        },
        delacey: {
          x: 1064,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: true,
          buch: false,
          pose: deLaceyWarmPose,
        },
        felix: {
          x: 1540,
          y: 926,
          k: 0.625,
          aus: true,
          mitTasche: true,
          pose: felixErschrockenPose,
        },
      };
    case "3.09":
      return {
        licht: 0,
        sonnenstand: 0.56,
        kamera: { x: 960, y: 618, k: 1.24 },
        buch: { x: 960, y: 702, winkel: -4, k: 0.94 } as RequisitOrt,
        tasche: false as boolean | RequisitOrt,
        v1: {
          x: 816,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: true,
          aufrecht: true,
          buch: false,
          hinterBaum: false,
          pose: v1OffenPose,
        },
        delacey: {
          x: 1104,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: true,
          buch: false,
          pose: { ...deLaceyWarmPose, kopfNeigung: -4 },
        },
        felix: {
          x: 1540,
          y: 926,
          k: 0.625,
          aus: true,
          mitTasche: true,
          pose: felixErschrockenPose,
        },
      };
    case "3.17":
      return {
        licht: 0,
        sonnenstand: 0.64,
        kamera: { x: 1185, y: 602, k: 1.26 },
        buch: { x: 960, y: 702, winkel: -4, k: 0.94 } as RequisitOrt,
        tasche: false as boolean | RequisitOrt,
        v1: {
          x: 816,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: true,
          aufrecht: true,
          buch: false,
          hinterBaum: false,
          pose: { ...v1AngstPose, blickX: 1, kopfNeigung: 4, koerperNeigung: -2 },
        },
        delacey: {
          x: 1104,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: true,
          buch: false,
          pose: { ...deLaceyWarmPose, kopfNeigung: 5, mundOffen: 0.12, mundKurve: 0.1 },
        },
        felix: {
          x: 1568,
          y: 928,
          k: 0.625,
          aus: false,
          mitTasche: true,
          pose: felixErschrockenPose,
        },
      };
    case "3.30":
      return {
        licht: 1,
        sonnenstand: 0.84,
        kamera: total,
        buch: false as boolean | RequisitOrt,
        tasche: { x: 1548, y: 926, winkel: 0, k: 0.9 } as RequisitOrt,
        v1: {
          x: 126,
          y: 938,
          k: 0.81,
          aus: false,
          sitzend: false,
          aufrecht: true,
          buch: true,
          hinterBaum: false,
          pose: {
            ...mimik.kalt,
            blickX: -0.9,
            kopfNeigung: 0,
            koerperNeigung: 0,
            armRechtsSchulter: 5,
            armRechtsEllbogen: -5,
            armLinksSchulter: 11,
            armLinksEllbogen: -10,
          },
        },
        delacey: {
          x: 1018,
          y: 924,
          k: 0.8,
          aus: false,
          sitzend: false,
          buch: false,
          pose: deLaceySuchendPose,
        },
        felix: {
          x: 1308,
          y: 928,
          k: 0.625,
          aus: false,
          mitTasche: false,
          pose: felixDanebenPose,
        },
      };
    case "3.25":
      return {
        licht: 1,
        sonnenstand: 0.8,
        kamera: total,
        buch: false as boolean | RequisitOrt,
        tasche: false as boolean | RequisitOrt,
        v1: {
          x: 960,
          y: 932,
          k: 0.8,
          aus: false,
          sitzend: false,
          aufrecht: true,
          buch: false,
          hinterBaum: false,
          pose: mimik.kalt,
        },
        delacey: {
          x: 1064,
          y: 932,
          k: 0.8,
          aus: true,
          sitzend: true,
          buch: false,
          pose: deLaceyWarmPose,
        },
        felix: {
          x: 1540,
          y: 926,
          k: 0.625,
          aus: true,
          mitTasche: true,
          pose: felixErschrockenPose,
        },
      };
    case "leer":
    default:
      return {
        licht: 0,
        sonnenstand: 0.2,
        kamera: total,
        buch: false as boolean | RequisitOrt,
        tasche: false as boolean | RequisitOrt,
        v1: {
          x: 816,
          y: 932,
          k: 0.8,
          aus: true,
          sitzend: true,
          aufrecht: true,
          buch: false,
          hinterBaum: false,
          pose: v1OffenPose,
        },
        delacey: {
          x: 1104,
          y: 932,
          k: 0.8,
          aus: true,
          sitzend: true,
          buch: false,
          pose: deLaceyWarmPose,
        },
        felix: {
          x: 1538,
          y: 928,
          k: 0.625,
          aus: true,
          mitTasche: true,
          pose: felixErschrockenPose,
        },
      };
  }
};

/** Einheitlicher Bodenschatten einer Figur (streckt sich nach rechts-vorn). */
function FigurSchatten({
  farbe,
  sonnenstand,
  breite = 110,
}: {
  farbe: string;
  sonnenstand: number;
  breite?: number;
}) {
  const sl = schattenLaenge(sonnenstand);
  const dx = 185 * sl;
  const dy = 36 * sl;
  return (
    <path
      d={`M${-breite * 0.72} -6L${breite * 0.72} -6L${breite * 0.52 + dx} ${dy}L${-breite * 0.4 + dx * 0.72} ${dy + 14}Z`}
      fill={farbe}
      opacity="0.34"
    />
  );
}

export function Parkbank({
  szene = "leer",
  licht,
  sonnenstand,
  kamera,
  wackeln = 0,
  buch,
  tasche,
  figuren = {},
}: ParkbankProps) {
  const frame = useCurrentFrame();
  const v = szeneVorgabe(szene);
  const l = clamp01(licht ?? v.licht);
  const s = clamp01(sonnenstand ?? v.sonnenstand);
  const p = parkPalette(l);
  const cam = { ...v.kamera, ...kamera };
  const drift = handkamera(frame, wackeln);

  const viewBox = `${cam.x + drift.x - 960 / cam.k} ${cam.y + drift.y - 540 / cam.k} ${1920 / cam.k} ${1080 / cam.k}`;

  const schrift = "Arial, Helvetica, sans-serif";

  // Dedizierte Inserts (3.06, 3.13, 3.26) und Untersicht (3.25)
  if (szene === "3.06") {
    return (
      <svg width="1920" height="1080" viewBox={viewBox} fontFamily={schrift}>
        <g transform={drift.r ? `rotate(${drift.r} 960 540)` : undefined}>
          <InsertBuch licht={l} />
        </g>
      </svg>
    );
  }
  if (szene === "3.13") {
    return (
      <svg width="1920" height="1080" viewBox={viewBox} fontFamily={schrift}>
        <g transform={drift.r ? `rotate(${drift.r} 960 540)` : undefined}>
          <InsertHandBank licht={l} />
        </g>
      </svg>
    );
  }
  if (szene === "3.26") {
    return (
      <svg width="1920" height="1080" viewBox={viewBox} fontFamily={schrift}>
        <g transform={drift.r ? `rotate(${drift.r} 960 540)` : undefined}>
          <InsertHandgelenk licht={licht ?? 1} />
        </g>
      </svg>
    );
  }
  if (szene === "3.25") {
    return (
      <svg width="1920" height="1080" viewBox={viewBox} fontFamily={schrift}>
        <g transform={drift.r ? `rotate(${drift.r} 960 540)` : undefined}>
          <V1VonUnten licht={l} sonnenstand={s} pose={figuren.v1?.pose} />
        </g>
      </svg>
    );
  }

  const v1 = { ...v.v1, ...figuren.v1, pose: { ...v.v1.pose, ...figuren.v1?.pose } };
  const dl = {
    ...v.delacey,
    ...figuren.delacey,
    pose: { ...v.delacey.pose, ...figuren.delacey?.pose },
  };
  const fx = {
    ...v.felix,
    ...figuren.felix,
    pose: { ...v.felix.pose, ...figuren.felix?.pose },
  };

  const buchProp = buch !== undefined ? buch : v.buch;
  const buchOrt: RequisitOrt | null =
    buchProp === true
      ? { x: 960, y: 702, winkel: -4, k: 0.94 }
      : buchProp === false
        ? null
        : buchProp;

  const tascheProp = tasche !== undefined ? tasche : v.tasche;
  const tascheOrt: RequisitOrt | null =
    tascheProp === true
      ? { x: 1525, y: 924, winkel: -14, k: 0.88 }
      : tascheProp === false
        ? null
        : tascheProp;

  const renderV1 = () =>
    v1.aus ? null : (
      <g transform={`translate(${v1.x} ${v1.y}) scale(${v1.k})`}>
        <FigurSchatten farbe={p.schatten} sonnenstand={s} breite={106} />
        <ErijonFigur sitzend={v1.sitzend} aufrecht={v1.aufrecht} pose={v1.pose} />
        {v1.buch && (
          <Buch x={94} y={-274} winkel={6} k={1.06} liegend={false} />
        )}
      </g>
    );

  return (
    <svg width="1920" height="1080" viewBox={viewBox} fontFamily={schrift}>
      <g transform={drift.r ? `rotate(${drift.r} ${cam.x} ${cam.y})` : undefined}>
        {/* 1. Hintergrund: Himmel, Sonne, ferne Bäume, Wiese, Weg rechts, hintere Bäume links */}
        <ParkHintergrund p={p} sonnenstand={s} />

        {/* 2. V-1 hinter dem vorderen Baum (z. B. Shot 3.01) */}
        {v1.hinterBaum && renderV1()}

        {/* 3. Parkbank in der Mitte */}
        <Bank p={p} sonnenstand={s} />

        {/* 4. Buch auf der Bank (hinter De Laceys Schoß nur wenn auf der freien Bankfläche) */}
        {buchOrt && szene !== "3.01" && (
          <Buch {...buchOrt} schattenFarbe={p.schatten} />
        )}

        {/* 5. De Lacey (Daniel, outfit="delacey", immer mit dunkler Brille) */}
        {!dl.aus && (
          <g transform={`translate(${dl.x} ${dl.y}) scale(${dl.k})`}>
            <FigurSchatten farbe={p.schatten} sonnenstand={s} breite={112} />
            <DanielFigur
              outfit="delacey"
              sitzend={dl.sitzend}
              buch={dl.buch}
              pose={dl.pose}
            />
          </g>
        )}

        {/* 6. Buch auf De Laceys Knie (Shot 3.01) */}
        {buchOrt && szene === "3.01" && (
          <Buch {...buchOrt} schattenFarbe={p.schatten} />
        )}

        {/* 7. V-1 vor der Bank / auf der Bank / im Vordergrund */}
        {!v1.hinterBaum && !v1.aus && v1.x >= 380 && renderV1()}

        {/* 8. Abgestellte Einkaufstasche am Boden (nach 3.20) */}
        {tascheOrt && (
          <Einkaufstasche
            {...tascheOrt}
            schattenFarbe={p.schatten}
            sonnenstand={s}
            kuehlAnteil={l}
          />
        )}

        {/* 9. Felix (Lewis, rolle="felix", kommt über den Weg von rechts) */}
        {!fx.aus && (
          <g transform={`translate(${fx.x} ${fx.y}) scale(${fx.k})`}>
            <FigurSchatten farbe={p.schatten} sonnenstand={s} breite={135} />
            <svg x="-245" y="-1050" width="490" height="1075" overflow="visible">
              <Lewis
                rolle="felix"
                mitTasche={fx.mitTasche}
                pose={fx.pose}
                style={{ width: 490, height: 1075 }}
              />
            </svg>
          </g>
        )}

        {/* 10. Vorderer Baum links als eigene Ebene (V-1 kann sich dahinter verstecken) */}
        <VorderBaum p={p} sonnenstand={s} />

        {/* 10b. V-1s vorsichtige Hand an der rechten Stammkante, wenn er dahinter hervorschaut */}
        {v1.hinterBaum && !v1.aus && (
          <g transform="translate(338 564)">
            {/* Schatten der Finger auf der dunklen Rinde */}
            <path d="M-24 -8H4V34H-20Q-28 12 -24 -8Z" fill={p.stammTief} opacity="0.55" />
            {/* Vier Finger, die sich vorn an der rechten Stammkante festhalten */}
            <rect x="-24" y="-16" width="30" height="10" rx="5" fill="#e9ac86" />
            <rect x="-28" y="-4" width="34" height="10" rx="5" fill="#e9ac86" />
            <rect x="-26" y="8" width="32" height="10" rx="5" fill="#e9ac86" />
            <rect x="-20" y="20" width="26" height="9" rx="4.5" fill="#e9ac86" />
            {/* Rechte Schattenseite der Finger an der Kante */}
            <rect x="-4" y="-16" width="10" height="45" rx="4" fill="#c87c60" />
          </g>
        )}

        {/* 11. V-1 ganz links vor dem Baum (z. B. beim Abgang in 3.30) */}
        {!v1.hinterBaum && !v1.aus && v1.x < 380 && renderV1()}

        {/* 12. Kühle Gesamtstimmung nach dem Lichtwechsel in 3.25 */}
        {l > 0 && (
          <rect
            x="-400"
            y="-400"
            width="2720"
            height="1880"
            fill={p.stimmung}
            opacity={l * 0.2}
          />
        )}
      </g>
    </svg>
  );
}

/** Alle zehn Standbilder für den Remotion-Ordner „Parkbank“. */
export const parkbankBilder: Record<string, ParkbankProps> = {
  "Leer-Gold": { szene: "leer", licht: 0, sonnenstand: 0.2 },
  "Leer-Kuehl": { szene: "leer", licht: 1, sonnenstand: 0.72 },
  "3-01": { szene: "3.01" },
  "3-09": { szene: "3.09" },
  "3-06": { szene: "3.06" },
  "3-13": { szene: "3.13" },
  "3-17": { szene: "3.17" },
  "3-25": { szene: "3.25" },
  "3-26": { szene: "3.26" },
  "3-30": { szene: "3.30" },
};
