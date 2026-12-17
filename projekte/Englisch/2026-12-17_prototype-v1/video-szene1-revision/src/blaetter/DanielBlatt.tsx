// Figurenblatt Daniel in Stil B: drei Kostüme, Mimik für Bystander 2 und De Lacey, Mundformen.
import React from "react";
import { DanielFigur, DanielHals, DanielKopf, type DanielKopfProps } from "../figuren/stilB/daniel";
import { DucFigur } from "../figuren/stilB/duc";

const schrift = "Carlito, sans-serif";
const tinte = "#17181f";

type Feld = { titel: string; kopf: DanielKopfProps; kragen?: string };

const mantel = "#b98a52";

const reihe1: Feld[] = [
  { titel: "neutral", kopf: {} },
  {
    titel: "spöttisch",
    kopf: { schief: 1, pose: { augenOffen: 0.7, mundKurve: 0.35, blickX: 0.4 } },
  },
  { titel: "lacht aus", kopf: { lachen: 1, pose: { kopfNeigung: 6 } } },
  {
    titel: "erschrocken",
    kopf: { pose: { brauenHoehe: 1, brauenWinkel: 0.3, augenOffen: 1.2, mundOffen: 0.3, mundBreite: 0.75 } },
  },
];

const reihe2: Feld[] = [
  {
    titel: "De Lacey: warm",
    kopf: { dunkleBrille: true, pose: { mundKurve: 0.8, brauenHoehe: 0.2 } },
    kragen: mantel,
  },
  {
    titel: "De Lacey: suchend",
    kopf: { dunkleBrille: true, pose: { brauenHoehe: 0.7, brauenWinkel: 0.8, mundOffen: 0.16, mundBreite: 0.8, mundKurve: -0.4, kopfNeigung: -7 } },
    kragen: mantel,
  },
  {
    titel: "De Lacey: ganz leise",
    kopf: { dunkleBrille: true, pose: { brauenWinkel: 0.6, mundKurve: -0.25, mundBreite: 0.85, kopfNeigung: 5 } },
    kragen: mantel,
  },
  { titel: "blinzeln", kopf: { pose: { augenOffen: 0 } } },
];

const mundformen: Feld[] = [
  { titel: "zu (M, B, P)", kopf: {} },
  { titel: "A", kopf: { pose: { mundOffen: 0.45, mundBreite: 0.95 } } },
  { titel: "E / I", kopf: { pose: { mundOffen: 0.16, mundBreite: 1.15, mundKurve: 0.2 } } },
  { titel: "O", kopf: { pose: { mundOffen: 0.34, mundBreite: 0.62 } } },
  { titel: "U / W", kopf: { pose: { mundOffen: 0.12, mundBreite: 0.52 } } },
];

function Kopfreihe({ felder, y, skala, x0, abstand }: { felder: Feld[]; y: number; skala: number; x0: number; abstand: number }) {
  return (
    <>
      {felder.map((f, i) => {
        const x = x0 + i * abstand;
        return (
          <g key={f.titel}>
            <g transform={`translate(${x} ${y}) scale(${skala})`}>
              <DanielHals kragen={f.kragen ?? "#1f2230"} />
              <DanielKopf {...f.kopf} />
            </g>
            <text x={x} y={y + 182 * skala + 34} textAnchor="middle" fontFamily={schrift} fontSize={25} fontWeight={700} fill={tinte}>
              {f.titel}
            </text>
          </g>
        );
      })}
    </>
  );
}

export const DanielBlatt: React.FC = () => (
  <svg width={1920} height={1080} viewBox="0 0 1920 1080">
    <rect width={1920} height={1080} fill="#f7f6df" />
    <rect y={935} width={880} height={145} fill="#aeebea" />
    {[160, 440, 720].map((x) => (
      <ellipse key={x} cx={x} cy={985} rx={124} ry={20} fill="#57759448" />
    ))}
    <text x={48} y={86} fontFamily={schrift} fontSize={64} fontWeight={700} fill={tinte}>
      DANIEL
    </text>
    <text x={50} y={126} fontFamily={schrift} fontSize={27} fill="#3a4256">
      Stil B · spielt BYSTANDER 2 und DE LACEY · Figurenblatt v1
    </text>
    <g transform="translate(160 985) scale(0.92)">
      <DanielFigur outfit="alltag" schief={0.6} pose={{ augenOffen: 0.8, mundKurve: 0.35, kopfNeigung: 4 }} />
    </g>
    <g transform="translate(440 985) scale(0.92)">
      <DanielFigur
        outfit="bystander"
        lachen={1}
        pose={{ armRechtsSchulter: 10, armRechtsEllbogen: -125, koerperNeigung: -3 }}
      />
    </g>
    <g transform="translate(720 985) scale(0.92)">
      <DanielFigur
        outfit="delacey"
        pose={{ mundKurve: 0.7, brauenHoehe: 0.2, armLinksSchulter: 4, armLinksEllbogen: -8 }}
      />
    </g>
    {[
      [160, "Alltag (Fotoabgleich)"],
      [440, "BYSTANDER 2"],
      [720, "DE LACEY"],
    ].map(([x, t]) => (
      <text key={t} x={x} y={1050} textAnchor="middle" fontFamily={schrift} fontSize={27} fontWeight={700} fill={tinte}>
        {t}
      </text>
    ))}

    <rect x={890} y={28} width={1002} height={1024} rx={28} fill="#d5f3ef" />
    <Kopfreihe felder={reihe1} y={215} skala={0.82} x0={1020} abstand={248} />
    <Kopfreihe felder={reihe2} y={540} skala={0.82} x0={1020} abstand={248} />
    <text x={918} y={772} fontFamily={schrift} fontSize={25} fontWeight={700} fill="#3a4256">
      Mundformen
    </text>
    <Kopfreihe felder={mundformen} y={880} skala={0.58} x0={1000} abstand={196} />
  </svg>
);

/** Große Köpfe (neutral und spöttisch) für den Abgleich mit den Fotos */
export const DanielKopfBlatt: React.FC = () => (
  <svg width={1300} height={800} viewBox="0 0 1300 800">
    <rect width={1300} height={800} fill="#54d4d1" />
    {[
      { x: 340, kopf: {} },
      { x: 960, kopf: { schief: 1, pose: { augenOffen: 0.7, mundKurve: 0.35 } } },
    ].map(({ x, kopf }) => (
      <g key={x} transform={`translate(${x} 390) scale(2.25)`}>
        <DanielHals kragen="#1f2230" />
        <DanielKopf {...kopf} />
      </g>
    ))}
  </svg>
);

/** Bystander 1 (Duc) und Bystander 2 (Daniel) nebeneinander in der Gasse: gut unterscheidbar? */
export const ZweiBystander: React.FC = () => (
  <svg width={1920} height={1080} viewBox="0 0 1920 1080">
    <rect width={1920} height={1080} fill="#5d6b82" />
    <rect x={120} y={0} width={420} height={820} fill="#53617a" />
    <rect x={1380} y={0} width={420} height={820} fill="#53617a" />
    <rect y={820} width={1920} height={260} fill="#3e4a5e" />
    {[700, 1220].map((x) => (
      <ellipse key={x} cx={x} cy={952} rx={150} ry={24} fill="#2c3648" />
    ))}
    <g transform="translate(700 952) scale(1.02)">
      <DucFigur
        outfit="bystander"
        lachen={1}
        pose={{ armRechtsSchulter: 10, armRechtsEllbogen: -125 }}
      />
    </g>
    <g transform="translate(1220 952) scale(1.02)">
      <DanielFigur
        outfit="bystander"
        schief={1}
        pose={{ augenOffen: 0.7, mundKurve: 0.35, blickX: -0.5, armRechtsSchulter: 10, armRechtsEllbogen: -125 }}
      />
    </g>
    {[
      [700, "BYSTANDER 1 · Duc"],
      [1220, "BYSTANDER 2 · Daniel"],
    ].map(([x, t]) => (
      <text key={t} x={x} y={1040} textAnchor="middle" fontFamily={schrift} fontSize={32} fontWeight={700} fill="#f7f6df">
        {t}
      </text>
    ))}
  </svg>
);
