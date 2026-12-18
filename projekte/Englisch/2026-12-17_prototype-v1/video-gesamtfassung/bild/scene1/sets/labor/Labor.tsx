import { useId } from "react";
import { Fensterlicht, Streiflicht, morgen } from "./Licht";
import {
  type BenPose,
  Ben,
  benMimik,
  blazerReversGesteArme,
} from "../../figuren/Ben";
import { Lewis, lewisMimik } from "../../figuren/Lewis";
import { DucFigur } from "../../figuren/stilB/duc";
import { ErijonFigur, type Sitzbeine } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { Raum, Stuhl, tag, nacht, type Farben } from "./Raum";
import { Tisch, type Technik } from "./Tisch";

type Ort = { x: number; y: number; k: number };
type Rolle = "vance" | "victor" | "assistant" | "v1";
type Regie = {
  [R in Rolle]?: Partial<Ort> & {
    pose?: R extends "victor" ? BenPose : Partial<Pose>;
    aus?: boolean;
  } & (R extends "v1"
      ? {
          knie?: number;
          sitzend?: boolean;
          beine?: Sitzbeine;
          spreizung?: number;
          nah?: number;
          locke?: number;
          falte?: number;
          bodenY?: number;
          /** Optionale eigene Ganzkörperzeichnung um den vorhandenen Figurenfußpunkt. */
          einlage?: React.ReactNode;
        }
      : R extends "vance"
        ? { schief?: number; einlage?: React.ReactNode }
        : unknown);
};
export type LaborProps = Partial<Technik> & {
  szene?: "1.01" | "4.07" | "4.32" | "leer";
  tageslicht?: boolean;
  dunkel?: boolean;
  palette?: Farben;
  decke?: boolean;
  offen?: number;
  stuhl?: Partial<Ort> | false;
  vanceVorn?: boolean;
  /** Mit vanceVorn: V-1s rechter Arm bleibt trotzdem vor Vance */
  v1ArmVorn?: boolean;
  tisch?: boolean;
  hinterFiguren?: React.ReactNode;
  vorne?: React.ReactNode;
  kamera?: Partial<Ort>;
  figuren?: Regie;
};
const total = { x: 960, y: 540, k: 1 };
export function Labor({
  szene = "1.01",
  dunkel: n = szene.startsWith("4"),
  tageslicht = false,
  palette: p = n ? nacht : tageslicht ? morgen : tag,
  decke = !n,
  offen = 0,
  stuhl = {},
  vanceVorn = false,
  v1ArmVorn = false,
  tisch = true,
  hinterFiguren,
  vorne,
  kamera,
  figuren = {},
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
  const id = useId().replace(/:/g, "");
  const cam = { ...total, ...kamera };
  const sitz = { x: 960, y: 0, k: 1, ...stuhl };
  const ende = szene === "4.32",
    start = szene === "1.01";
  const person = (
    rolle: Rolle,
    ort: Ort,
    inhalt: React.ReactNode,
    schatten = true,
  ) => {
    const { x, y, k } = { ...ort, ...figuren[rolle] };
    const beine = rolle === "v1" ? figuren.v1?.beine : undefined;
    return szene === "leer" || figuren[rolle]?.aus ? null : (
      <g transform={`translate(${x} ${y}) scale(${k})`}>
        {beine ? (
          <g fill={p.schatten} opacity=".63">
            {([-1, 1] as const).map((seite) => {
              const bein = seite < 0 ? beine.links : beine.rechts;
              const boden = figuren.v1?.bodenY ?? 0;
              const abstand = Math.max(0, boden - bein.fussY);
              return (
                <ellipse
                  key={seite}
                  cx={seite * 57 + bein.fussX}
                  cy={Math.max(boden, bein.fussY) + 2}
                  rx={71 + abstand * 0.36}
                  ry="13"
                  opacity={1 - abstand / 77}
                />
              );
            })}
          </g>
        ) : (
          schatten && (
            <ellipse rx="139" ry="17" fill={p.schatten} opacity=".63" />
          )
        )}
        {inhalt}
      </g>
    );
  };
  const vance = person(
    "vance",
    { x: 257, y: 895, k: 0.86 },
    figuren.vance?.einlage ?? (
      <g>
        <DucFigur
          outfit="vance"
          schief={figuren.vance?.schief}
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
      </g>
    ),
  );
  const v1 = (nurArm = false) =>
    nurArm && figuren.v1?.einlage != null
      ? null
      : person(
          "v1",
          start
            ? { x: sitz.x, y: sitz.y + 995 * sitz.k, k: 0.93 * sitz.k }
            : { x: ende ? 691 : 605, y: 955, k: 0.96 },
          figuren.v1?.einlage ?? (
            <ErijonFigur
              nurArm={nurArm}
              falte={figuren.v1?.falte}
              knie={figuren.v1?.knie}
              sitzend={figuren.v1?.sitzend ?? start}
              beine={figuren.v1?.beine}
              spreizung={figuren.v1?.spreizung}
              nah={figuren.v1?.nah}
              locke={figuren.v1?.locke}
              licht={tageslicht}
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
            />
          ),
          !nurArm,
        );
  const focus = tageslicht && cam.k >= 1.33 && cam.k <= 10;
  const buehne = (
    <>
      <Raum p={p} decke={decke} offen={offen} tageslicht={tageslicht} />
      {tageslicht && <Streiflicht />}
    </>
  );
  return (
    <svg
      width="1920"
      height="1080"
      viewBox={`${cam.x - 960 / cam.k} ${cam.y - 540 / cam.k} ${1920 / cam.k} ${1080 / cam.k}`}
      fontFamily="Arial"
    >
      {focus ? (
        <>
          <Fensterlicht id={id} zoom={cam.k} x={cam.x} y={cam.y} />
          <defs>
            <g id={`${id}-buehne`}>{buehne}</g>
          </defs>
          {/* Identische opake Grundplatte verhindert dunkle Transparenz an Zoomrändern. */}
          <use href={`#${id}-buehne`} />
          <use href={`#${id}-buehne`} filter={`url(#${id}-fokus)`} />
        </>
      ) : (
        buehne
      )}
      {hinterFiguren}
      {tageslicht ? (
        tisch && (
          <>
            <path
              d="M1383 939H1920V916L1868 872H1502Z"
              fill={p.schatten}
              fillOpacity=".25"
            />
            <path
              d="M1404 928H1492L1510 936H1397ZM1829 927H1911L1920 936H1818Z"
              fill={p.schatten}
              fillOpacity=".44"
            />
          </>
        )
      ) : (
        <path
          d="M1398 936H1920L1828 865H1473Z"
          fill={p.schatten}
          opacity=".63"
        />
      )}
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
      {!vanceVorn && vance}
      {stuhl && (
        <g
          transform={`translate(${sitz.x - 960 * sitz.k} ${sitz.y}) scale(${sitz.k})`}
        >
          <Stuhl p={p} tageslicht={tageslicht} />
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
      {v1()}
      {vanceVorn && vance}
      {v1ArmVorn && v1(true)}
      {tisch && (
        <Tisch
          {...{ p, lampe, winkel, kabel, led, display, buch, tageslicht }}
        />
      )}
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
