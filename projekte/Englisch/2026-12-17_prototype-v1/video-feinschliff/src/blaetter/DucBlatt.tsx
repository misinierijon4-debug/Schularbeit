// Figurenblatt Duc in Stil B: drei Kostüme, Mimik, Mundformen, Nachtfarben.
import React from "react";
import { DucFigur, DucHals, DucKopf, type KopfProps } from "../figuren/stilB/duc";
import { LaborMitVance } from "../stile/Bilder";

const schrift = "Carlito, sans-serif";
const tinte = "#17181f";

type Feld = { titel: string; kopf: KopfProps; nacht?: boolean };

const reihe1: Feld[] = [
  { titel: "neutral", kopf: {} },
  { titel: "grinsen (typisch Duc)", kopf: { lachen: 1, pose: { mundBreite: 1.12 } } },
  {
    titel: "gelangweilt (Vance)",
    kopf: { pose: { augenOffen: 0.5, blickX: 0.7, brauenHoehe: -0.25, mundKurve: -0.15, mundBreite: 0.85 } },
  },
  {
    titel: "überheblich (Vance)",
    kopf: { schief: 1, pose: { augenOffen: 0.62, mundKurve: 0.35, mundBreite: 0.95, kopfNeigung: -5 } },
  },
];

const reihe2: Feld[] = [
  {
    titel: "Angst / Panik",
    kopf: { pose: { brauenHoehe: 0.9, brauenWinkel: 0.8, augenOffen: 1.15, mundOffen: 0.32, mundBreite: 0.82, mundKurve: -0.5 } },
  },
  {
    titel: "staunen",
    kopf: { pose: { brauenHoehe: 0.95, brauenWinkel: 0.25, mundOffen: 0.36, mundBreite: 0.68, augenOffen: 1.18 } },
  },
  { titel: "blinzeln", kopf: { pose: { augenOffen: 0 } } },
  { titel: "Labor bei Nacht", kopf: { nacht: true }, nacht: true },
];

const mundformen: Feld[] = [
  { titel: "zu (M, B, P)", kopf: {} },
  { titel: "A", kopf: { pose: { mundOffen: 0.5, mundBreite: 0.95 } } },
  { titel: "E / I", kopf: { pose: { mundOffen: 0.18, mundBreite: 1.15, mundKurve: 0.2 } } },
  { titel: "O", kopf: { pose: { mundOffen: 0.38, mundBreite: 0.62 } } },
  { titel: "U / W", kopf: { pose: { mundOffen: 0.14, mundBreite: 0.5 } } },
];

function Kopfreihe({ felder, y, skala, x0, abstand }: { felder: Feld[]; y: number; skala: number; x0: number; abstand: number }) {
  return (
    <>
      {felder.map((f, i) => {
        const x = x0 + i * abstand;
        return (
          <g key={f.titel}>
            {f.nacht && (
              <rect x={x - 118} y={y - 140 * skala - 12} width={236} height={(140 + 182) * skala + 12} rx={22} fill="#101b38" />
            )}
            <g transform={`translate(${x} ${y}) scale(${skala})`}>
              <DucHals nacht={f.nacht} kragen={f.nacht ? "#0b1a33" : "#23263a"} />
              <DucKopf {...f.kopf} />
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

export const DucBlatt: React.FC = () => {
  return (
    <svg width={1920} height={1080} viewBox="0 0 1920 1080">
      <rect width={1920} height={1080} fill="#f7f6df" />

      {/* links: drei Kostüme */}
      <rect y={935} width={880} height={145} fill="#aeebea" />
      {[160, 440, 720].map((x) => (
        <ellipse key={x} cx={x} cy={985} rx={120} ry={20} fill="#57759448" />
      ))}
      <text x={48} y={86} fontFamily={schrift} fontSize={64} fontWeight={700} fill={tinte}>
        DUC
      </text>
      <text x={50} y={126} fontFamily={schrift} fontSize={27} fill="#3a4256">
        Stil B · spielt VANCE und BYSTANDER 1 · Figurenblatt v1
      </text>
      <g transform="translate(160 985) scale(0.92)">
        <DucFigur outfit="alltag" lachen={1} pose={{ mundBreite: 1.1 }} />
      </g>
      <g transform="translate(440 985) scale(0.92)">
        <DucFigur
          outfit="vance"
          schief={1}
          pose={{ augenOffen: 0.62, mundKurve: 0.3, armLinksSchulter: 12, armLinksEllbogen: -118 }}
        />
      </g>
      <g transform="translate(720 985) scale(0.92)">
        <DucFigur
          outfit="bystander"
          pose={{ blickY: 0.6, blickX: 0.3, mundOffen: 0.2, mundBreite: 0.8, armRechtsSchulter: 10, armRechtsEllbogen: -125 }}
        />
      </g>
      {[
        [160, "Alltag (Fotoabgleich)"],
        [440, "VANCE"],
        [720, "BYSTANDER 1"],
      ].map(([x, t]) => (
        <text key={t} x={x} y={1050} textAnchor="middle" fontFamily={schrift} fontSize={27} fontWeight={700} fill={tinte}>
          {t}
        </text>
      ))}

      {/* rechts: Mimik und Mundformen */}
      <rect x={890} y={28} width={1002} height={1024} rx={28} fill="#d5f3ef" />
      <Kopfreihe felder={reihe1} y={215} skala={0.82} x0={1020} abstand={248} />
      <Kopfreihe felder={reihe2} y={540} skala={0.82} x0={1020} abstand={248} />
      <text x={918} y={772} fontFamily={schrift} fontSize={25} fontWeight={700} fill="#3a4256">
        Mundformen
      </text>
      <Kopfreihe felder={mundformen} y={880} skala={0.58} x0={1000} abstand={196} />
    </svg>
  );
};

/** Große Köpfe (neutral und Grinsen) für den Abgleich mit den Fotos */
export const DucKopfBlatt: React.FC = () => (
  <svg width={1300} height={800} viewBox="0 0 1300 800">
    <rect width={1300} height={800} fill="#54d4d1" />
    {[
      { x: 340, kopf: {} },
      { x: 960, kopf: { lachen: 1, pose: { mundBreite: 1.12 } } },
    ].map(({ x, kopf }) => (
      <g key={x} transform={`translate(${x} 390) scale(2.25)`}>
        <DucHals kragen="#23263a" />
        <DucKopf {...kopf} />
      </g>
    ))}
  </svg>
);

/** Duc als VANCE im Labor (Stil B), Platzhalter ersetzt: prüft Größe und Farben in der Szene */
export const DucImLabor: React.FC = () => (
  <LaborMitVance
    s="B"
    vance={
      <g transform="translate(477 932) scale(0.92)">
        <DucFigur
          outfit="vance"
          schief={1}
          pose={{ augenOffen: 0.62, mundKurve: 0.3, blickX: 0.5, armLinksSchulter: 12, armLinksEllbogen: -118 }}
        />
      </g>
    }
  />
);
