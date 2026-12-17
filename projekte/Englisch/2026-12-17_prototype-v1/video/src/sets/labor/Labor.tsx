import { Ben, benMimik, blazerReversGesteArme } from "../../figuren/Ben";
import { Lewis, lewisMimik } from "../../figuren/Lewis";
import { DucFigur } from "../../figuren/stilB/duc";
import { ErijonFigur } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { Raum, Stuhl, tag, nacht, type Farben } from "./Raum";
import { Tisch, type Technik } from "./Tisch";

type Ort = { x: number; y: number; k: number };
type Rolle = "vance" | "victor" | "assistant" | "v1";
/** Pose plus figurenspezifische Zusätze (z. B. zaehne, schweissTropfen bei Ben) */
type RegiePose = Partial<Pose> & Record<string, number | boolean | undefined>;
type Regie = Partial<
  Record<
    Rolle,
    Partial<Ort> & {
      pose?: RegiePose;
      aus?: boolean;
      /** Drehung der ganzen Figur in Grad um ihre Hüfte (z. B. V-1 rutscht vom Stuhl) */
      r?: number;
    }
  >
>;
export type LaborProps = Partial<Technik> & {
  szene?: "1.01" | "4.07" | "4.32" | "leer";
  dunkel?: boolean;
  palette?: Farben;
  decke?: boolean;
  offen?: number;
  stuhl?: Partial<Ort> | false;
  kamera?: Partial<Ort>;
  figuren?: Regie;
  /** Zusätzliche Formen über allem, in Raumkoordinaten (z. B. Lichtreflexe) */
  vorne?: React.ReactNode;
};
const total = { x: 960, y: 540, k: 1 };
export function Labor({
  szene = "1.01",
  dunkel: n = szene.startsWith("4"),
  palette: p = n ? nacht : tag,
  decke = !n,
  offen = 0,
  stuhl = {},
  kamera,
  figuren = {},
  vorne,
  lampe = n,
  winkel = 0,
  kabel = szene !== "4.32",
  led = szene === "4.32" ? "aus" : n ? "an" : "blinken",
  display = szene === "4.32"
    ? "CONNECTION LOST"
    : szene === "4.07"
      ? "> _"
      : n
        ? "V-2 INITIALIZING... 64%"
        : "INITIALIZING PROTOTYPE V-1...",
  buch = szene === "4.07" || szene === "4.32",
}: LaborProps) {
  const cam = { ...total, ...kamera };
  const sitz = { x: 960, y: 0, k: 1, ...stuhl };
  const ende = szene === "4.32",
    start = szene === "1.01";
  const person = (rolle: Rolle, ort: Ort, inhalt: React.ReactNode) => {
    const { x, y, k, aus, r = 0 } = { ...ort, ...figuren[rolle] };
    return szene === "leer" || aus ? null : (
      <g transform={`translate(${x} ${y}) scale(${k}) rotate(${r} 0 -340)`}>
        <ellipse rx="139" ry="17" fill={p.schatten} opacity=".63" />
        {inhalt}
      </g>
    );
  };
  return (
    <svg
      width="1920"
      height="1080"
      viewBox={`${cam.x - 960 / cam.k} ${cam.y - 540 / cam.k} ${1920 / cam.k} ${1080 / cam.k}`}
      fontFamily="Arial"
    >
      <Raum p={p} decke={decke} offen={offen} />
      <path d="M1398 936H1920L1828 865H1473Z" fill={p.schatten} opacity=".63" />
      {lampe && (
        <path
          d="M1893 937L1719 976H1160L1514 881H1862Z"
          fill="#ffac51"
          opacity=".09"
        />
      )}
      {person(
        "assistant",
        { x: 1655, y: 893, k: 0.66 },
        <svg x="-245" y="-1050" width="490" height="1075" overflow="visible">
          <Lewis
            style={{ width: 490, height: 1075 }}
            nacht={n}
            pose={{
              ...(n ? lewisMimik.angst : {}),
              kopfNeigung: -6,
              blickX: -0.95,
              blickY: n ? 0 : 0.95,
              armLinksSchulter: 12,
              armRechtsSchulter: 7,
              armLinksEllbogen: -58,
              armRechtsEllbogen: -56,
              ...figuren.assistant?.pose,
            }}
          />
        </svg>,
      )}
      {person(
        "vance",
        { x: 257, y: 895, k: 0.86 },
        <g>
          <DucFigur
            outfit="vance"
            nacht={n}
            pose={{
              kopfNeigung: n ? 5 : 11,
              blickX: n ? 1 : 0.4,
              blickY: n ? 0 : 1,
              augenOffen: n ? 1.18 : 0.74,
              armLinksSchulter: n ? 10 : 17,
              armLinksEllbogen: n ? -10 : -134,
              armRechtsSchulter: n ? 7 : 13,
              armRechtsEllbogen: n ? -8 : -94,
              ...figuren.vance?.pose,
            }}
          />
        </g>,
      )}
      {stuhl && (
        <g
          transform={`translate(${sitz.x - 960 * sitz.k} ${sitz.y}) scale(${sitz.k})`}
        >
          <Stuhl p={p} />
        </g>
      )}
      {person(
        "victor",
        ende
          ? { x: sitz.x, y: sitz.y + 995 * sitz.k, k: 0.705 * sitz.k }
          : { x: 1279, y: 927, k: 0.72 },
        <svg x="-255" y="-1055" width="510" height="1080" overflow="visible">
          <Ben
            style={{ width: 510, height: 1080 }}
            nacht={n}
            sitzend={ende}
            pose={{
              ...(n
                ? benMimik.erschrocken
                : { ...benMimik.selbstbewusst, ...blazerReversGesteArme }),
              blickX: -0.9,
              kopfNeigung: ende ? -13 : -4,
              ...figuren.victor?.pose,
            }}
          />
        </svg>,
      )}
      {person(
        "v1",
        start
          ? { x: sitz.x, y: sitz.y + 995 * sitz.k, k: 0.93 * sitz.k }
          : { x: ende ? 691 : 605, y: 955, k: 0.96 },
        <ErijonFigur
          sitzend={start}
          nacht={n}
          pose={{
            ...(start
              ? {
                  augenOffen: 0,
                  kopfNeigung: -14,
                  koerperNeigung: -3,
                  armLinksSchulter: 3,
                  armRechtsSchulter: 9,
                  armRechtsEllbogen: -9,
                  armLinksEllbogen: -3,
                }
              : {
                  ...mimik.kalt,
                  blickX: 1,
                  kopfNeigung: ende ? 7 : 0,
                  blickY: ende ? 0.8 : 0,
                }),
            ...figuren.v1?.pose,
          }}
        />,
      )}
      <Tisch {...{ p, lampe, winkel, kabel, led, display, buch }} />
      {vorne}
    </svg>
  );
}

export const bilder: Record<string, LaborProps> = {
  "Tag-Gruppe": {},
  "Nacht-Gruppe": { szene: "4.07" },
  "Tag-Leer": { szene: "leer" },
  "Nacht-Leer": { szene: "leer", dunkel: true },
  "V1-Nahaufnahme": { kamera: { x: 915, y: 412, k: 4.45 } },
  Schreibtisch: {
    szene: "leer",
    dunkel: true,
    kamera: { x: 1536, y: 473, k: 2.5 },
  },
  Finale: { szene: "4.32" },
};
