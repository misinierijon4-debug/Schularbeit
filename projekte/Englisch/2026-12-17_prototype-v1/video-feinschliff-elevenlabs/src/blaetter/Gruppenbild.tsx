import React from "react";
import { AbsoluteFill } from "remotion";
import { Ben, BenKopf, benFarbenTag, type BenOutfit, type BenPose } from "../figuren/Ben";
import { Lewis, LewisKopf, lewisFarbenTag, type LewisPose, type LewisRolle } from "../figuren/Lewis";
import { DanielFigur, DanielKopf, danielTag } from "../figuren/stilB/daniel";
import { DucFigur, DucKopf, ducTag } from "../figuren/stilB/duc";
import { ErijonFigur, ErijonKopf, haut as erijonHaut } from "../figuren/stilB/erijon";

/**
 * Gemeinsame Vergleichs-Kompositionen für „Prototype V-1“ (Stil B – Flächengrafik):
 * - Gruppenbild: alle 5 Figuren nebeneinander in Originalkostümen
 * - Kopfvergleich: alle 5 Köpfe im exakt gleichen Maßstab, neutral, auf gemeinsamer Augenlinie
 * - AlleRollen: alle 8 Filmrollen nebeneinander (inkl. Doppelrollen)
 *
 * Technische Koordinaten-Normierung (ohne Veränderung der Figuren oder Erfindung von Körpergrößen):
 * - Erijon, Duc, Daniel (src/figuren/stilB): Standhöhe ca. 778 SVG-Einheiten (Füße y = 0, Kopf scale 0.74)
 * - Ben, Lewis (src/figuren): Standhöhe ca. 998 SVG-Einheiten (Füße y = 0, Kopf scale 1.12)
 * Beide Gruppen werden auf dieselbe Gesamthöhe normiert, sodass bestehende interne
 * Proportionsunterschiede (z. B. Kopf-Körper-Verhältnis) unverfälscht sichtbar bleiben.
 */

const SCHRIFT = "Arial, Helvetica, sans-serif";
const HG_WAND = "#EDEFE8";
const HG_BODEN = "#DCE2DF";
const SCHATTEN_BODEN = "#B8C4C2";
const TINTE = "#182230";
const SEKUNDAER = "#4A5D6E";
const LINIE = "#C7D1CE";

const HOEHE_STIL_B = 778;
const HOEHE_BEN_LEWIS = 998;

const skalenFuerHoehe = (zielHoehe: number) => ({
  stilB: zielHoehe / HOEHE_STIL_B,
  benLewis: zielHoehe / HOEHE_BEN_LEWIS,
});

const BenAufBoden: React.FC<{
  cx: number;
  footY: number;
  skala: number;
  outfit?: BenOutfit;
  pose?: BenPose;
}> = ({ cx, footY, skala, outfit = "blazer", pose }) => (
  <div
    style={{
      position: "absolute",
      left: cx - 255 * skala,
      top: footY - 1055 * skala,
      width: 510 * skala,
      height: 1080 * skala,
      pointerEvents: "none",
    }}
  >
    <Ben
      outfit={outfit}
      pose={pose}
      style={{ width: 510 * skala, height: 1080 * skala, display: "block" }}
    />
  </div>
);

const LewisAufBoden: React.FC<{
  cx: number;
  footY: number;
  skala: number;
  rolle: LewisRolle;
  pose?: LewisPose;
  mitTasche?: boolean;
}> = ({ cx, footY, skala, rolle, pose, mitTasche = true }) => (
  <div
    style={{
      position: "absolute",
      left: cx - 245 * skala,
      top: footY - 1050 * skala,
      width: 490 * skala,
      height: 1075 * skala,
      pointerEvents: "none",
    }}
  >
    <Lewis
      rolle={rolle}
      pose={pose}
      mitTasche={mitTasche}
      style={{ width: 490 * skala, height: 1075 * skala, display: "block" }}
    />
  </div>
);

const Kopfzeile: React.FC<{ titel: string; untertitel: string; rechts: string }> = ({
  titel,
  untertitel,
  rechts,
}) => (
  <g>
    <text x={56} y={66} fontFamily={SCHRIFT} fontSize={38} fontWeight={800} fill={TINTE}>
      {titel}
    </text>
    <text x={56} y={98} fontFamily={SCHRIFT} fontSize={20} fontWeight={500} fill={SEKUNDAER}>
      {untertitel}
    </text>
    <text
      x={1864}
      y={66}
      textAnchor="end"
      fontFamily={SCHRIFT}
      fontSize={19}
      fontWeight={700}
      letterSpacing={2.2}
      fill={SEKUNDAER}
    >
      {rechts}
    </text>
    <line x1={56} y1={118} x2={1864} y2={118} stroke={LINIE} strokeWidth={2} />
  </g>
);

/**
 * 1. Gruppenbild (1920×1080)
 * Reihenfolge v. l. n. r.: Duc (Vance), Ben (Victor), Erijon (V-1, Mitte),
 * Lewis (Assistant), Daniel (De Lacey).
 */
export const Gruppenbild: React.FC = () => {
  const footY = 930;
  const { stilB, benLewis } = skalenFuerHoehe(726);
  const xPos = [240, 600, 960, 1320, 1680] as const;

  const beschriftung = [
    { x: xPos[0], name: "Duc", rolle: "als Vance" },
    { x: xPos[1], name: "Ben", rolle: "als Victor" },
    { x: xPos[2], name: "Erijon", rolle: "als V-1" },
    { x: xPos[3], name: "Lewis", rolle: "als Assistant" },
    { x: xPos[4], name: "Daniel", rolle: "als De Lacey" },
  ] as const;

  return (
    <AbsoluteFill style={{ background: HG_WAND, fontFamily: SCHRIFT }}>
      {/* Hintergrund, Bodenband, Bodenschatten und Kopfzeile */}
      <svg
        width={1920}
        height={1080}
        viewBox="0 0 1920 1080"
        style={{ position: "absolute", inset: 0, display: "block" }}
      >
        <rect width={1920} height={1080} fill={HG_WAND} />
        <rect y={860} width={1920} height={220} fill={HG_BODEN} />
        <line x1={0} y1={860} x2={1920} y2={860} stroke={LINIE} strokeWidth={2} />

        <Kopfzeile
          titel="PROTOTYPE V-1 · GRUPPENBILD"
          untertitel="Alle fünf Figuren auf gemeinsamer Standlinie · normierte Gesamthöhe (interne Proportionen unverändert)"
          rechts="STIL B · FLÄCHENGRAFIK"
        />

        {/* Bodenschatten */}
        {xPos.map((x) => (
          <ellipse key={x} cx={x} cy={footY + 2} rx={112} ry={18} fill={SCHATTEN_BODEN} />
        ))}

        {/* Duc als Vance */}
        <g transform={`translate(${xPos[0]} ${footY}) scale(${stilB})`}>
          <DucFigur
            outfit="vance"
            schief={0.35}
            pose={{
              augenOffen: 0.9,
              mundKurve: 0.25,
              kopfNeigung: 2,
              armRechtsSchulter: 8,
              armRechtsEllbogen: -10,
              armLinksSchulter: 15,
              armLinksEllbogen: -28,
            }}
          />
        </g>

        {/* Erijon als V-1 (Mitte) */}
        <g transform={`translate(${xPos[2]} ${footY}) scale(${stilB})`}>
          <ErijonFigur
            polo={false}
            pose={{
              augenOffen: 1,
              mundKurve: 0.22,
              brauenHoehe: 0.08,
              kopfNeigung: 0,
              armRechtsSchulter: 9,
              armRechtsEllbogen: -12,
              armLinksSchulter: 7,
              armLinksEllbogen: -8,
            }}
          />
        </g>

        {/* Daniel als De Lacey */}
        <g transform={`translate(${xPos[4]} ${footY}) scale(${stilB})`}>
          <DanielFigur
            outfit="delacey"
            pose={{
              mundKurve: 0.55,
              brauenHoehe: 0.14,
              kopfNeigung: -2,
              armRechtsSchulter: 9,
              armRechtsEllbogen: -12,
              armLinksSchulter: 6,
              armLinksEllbogen: -10,
            }}
          />
        </g>
      </svg>

      {/* Ben als Victor */}
      <BenAufBoden
        cx={xPos[1]}
        footY={footY}
        skala={benLewis}
        outfit="blazer"
        pose={{
          augenOffen: 0.95,
          mundKurve: 0.36,
          mundAsymmetrie: 0.14,
          gruebchen: true,
          kopfNeigung: -2,
          armLinksSchulter: 10,
          armLinksEllbogen: -14,
          armRechtsSchulter: 16,
          armRechtsEllbogen: -26,
        }}
      />

      {/* Lewis als Assistant */}
      <LewisAufBoden
        cx={xPos[3]}
        footY={footY}
        skala={benLewis}
        rolle="assistant"
        pose={{
          augenOffen: 1,
          mundKurve: 0.26,
          brauenHoehe: 0.08,
          kopfNeigung: 2,
          armLinksSchulter: 9,
          armLinksEllbogen: -12,
          armRechtsSchulter: 15,
          armRechtsEllbogen: -28,
        }}
      />

      {/* Beschriftungen sauber über allem */}
      <svg
        width={1920}
        height={1080}
        viewBox="0 0 1920 1080"
        style={{ position: "absolute", inset: 0, display: "block", pointerEvents: "none" }}
      >
        {beschriftung.map((b) => (
          <g key={b.name}>
            <text
              x={b.x}
              y={996}
              textAnchor="middle"
              fontFamily={SCHRIFT}
              fontSize={29}
              fontWeight={800}
              fill={TINTE}
            >
              {b.name}
            </text>
            <text
              x={b.x}
              y={1030}
              textAnchor="middle"
              fontFamily={SCHRIFT}
              fontSize={21}
              fontWeight={600}
              fill={SEKUNDAER}
            >
              {b.rolle}
            </text>
          </g>
        ))}
      </svg>
    </AbsoluteFill>
  );
};

/**
 * Neutraler Hals-/Schulteransatz in einheitlichen Kopf-Koordinaten,
 * damit alle 5 Porträts sauber gerahmt sind ohne das Gesicht zu verändern.
 */
const NeutralerHals: React.FC<{ haut: string; schatten: string }> = ({ haut, schatten }) => (
  <g>
    <path
      fill="#2B3545"
      d="M-126 196Q-120 156 -90 148L-34 136Q0 160 34 136L90 148Q120 156 126 196Z"
    />
    <path fill={haut} d="M-30 72L-33 144Q0 164 33 144L30 72Z" />
    <path fill={schatten} d="M-30 88Q0 124 30 88L31 114Q0 142 -31 114Z" />
  </g>
);

/**
 * 2. Kopfvergleich (1920×1080)
 * Alle fünf Köpfe nebeneinander im exakt gleichen Maßstab (scale 1.30),
 * neutraler Gesichtsausdruck, gemeinsame Augenlinie.
 */
export const Kopfvergleich: React.FC = () => {
  const skala = 1.22;
  const augenY = 490;
  const xPos = [224, 592, 960, 1328, 1696] as const;

  const koepfe = [
    {
      x: xPos[0],
      name: "Duc",
      rollen: "Vance · Bystander 1",
      mass: "Breite 142 · Kinn +113 · Kopfskala 0,74",
      haut: ducTag.haut,
      schatten: ducTag.schatten,
      element: <DucKopf pose={{}} />,
    },
    {
      x: xPos[1],
      name: "Ben",
      rollen: "Victor",
      mass: "Breite 152 · Kinn +108 · Kopfskala 1,12",
      haut: benFarbenTag.haut,
      schatten: benFarbenTag.hautSchatten,
      element: <BenKopf pose={{}} />,
    },
    {
      x: xPos[2],
      name: "Erijon",
      rollen: "V-1 (Hauptrolle)",
      mass: "Breite 138 · Kinn +106 · Kopfskala 0,74",
      haut: erijonHaut,
      schatten: "#c87c60",
      element: <ErijonKopf pose={{}} />,
    },
    {
      x: xPos[3],
      name: "Lewis",
      rollen: "Assistant · Felix",
      mass: "Breite 148 · Kinn +106 · Kopfskala 1,12",
      haut: lewisFarbenTag.haut,
      schatten: lewisFarbenTag.hautSchatten,
      element: <LewisKopf pose={{}} />,
    },
    {
      x: xPos[4],
      name: "Daniel",
      rollen: "Bystander 2 · De Lacey",
      mass: "Breite 140 · Kinn +117 · Kopfskala 0,74",
      haut: danielTag.haut,
      schatten: danielTag.schatten,
      element: <DanielKopf pose={{}} />,
    },
  ] as const;

  const kinnRefY = augenY + 110 * skala;
  const scheitelRefY = augenY - 125 * skala;

  return (
    <svg width={1920} height={1080} viewBox="0 0 1920 1080" fontFamily={SCHRIFT}>
      <rect width={1920} height={1080} fill={HG_WAND} />

      <Kopfzeile
        titel="PROTOTYPE V-1 · KOPFVERGLEICH"
        untertitel="Alle fünf Köpfe im exakt gleichen Maßstab (1,22× Kopfkoordinaten) · neutraler Ausdruck · gemeinsame Augenlinie"
        rechts="STIL B · 1:1 VERGLEICH"
      />

      {/* Legende der Hilfslinien sauber über den Karten (keine Überlappung mit den Köpfen) */}
      <g transform="translate(56 176)">
        <line
          x1={0}
          y1={0}
          x2={34}
          y2={0}
          stroke="#7E9EA6"
          strokeWidth={2.5}
          strokeDasharray="8 6"
        />
        <text x={44} y={5} fontSize={15} fontWeight={700} fill="#4D6A73">
          Augenlinie (y = 0)
        </text>
        <line
          x1={232}
          y1={0}
          x2={266}
          y2={0}
          stroke="#B5C3C0"
          strokeWidth={2}
          strokeDasharray="5 6"
        />
        <text x={276} y={5} fontSize={15} fontWeight={600} fill="#6C7D8A">
          Referenz Scheitel (−125) &amp; Kinn (+110)
        </text>
      </g>

      {/* Helle Vergleichskarten hinter den Köpfen */}
      {koepfe.map((k) => (
        <rect
          key={k.name}
          x={k.x - 171}
          y={216}
          width={342}
          height={560}
          rx={22}
          fill="#F9FAF7"
          stroke="#DCE3E0"
          strokeWidth={2}
        />
      ))}

      {/* Dezente Referenzlinien (Scheitel, Augenlinie, Kinn) für direkten Vergleich */}
      <line
        x1={42}
        y1={scheitelRefY}
        x2={1878}
        y2={scheitelRefY}
        stroke="#C5D1CE"
        strokeWidth={1.5}
        strokeDasharray="6 8"
      />
      <line
        x1={42}
        y1={augenY}
        x2={1878}
        y2={augenY}
        stroke="#88A4AB"
        strokeWidth={2}
        strokeDasharray="10 8"
      />
      <line
        x1={42}
        y1={kinnRefY}
        x2={1878}
        y2={kinnRefY}
        stroke="#C5D1CE"
        strokeWidth={1.5}
        strokeDasharray="6 8"
      />

      {/* Die fünf Köpfe im exakt gleichen Maßstab */}
      {koepfe.map((k) => (
        <g key={k.name}>
          <g transform={`translate(${k.x} ${augenY}) scale(${skala})`}>
            <NeutralerHals haut={k.haut} schatten={k.schatten} />
            {k.element}
          </g>
          <text
            x={k.x}
            y={842}
            textAnchor="middle"
            fontSize={31}
            fontWeight={800}
            fill={TINTE}
          >
            {k.name}
          </text>
          <text
            x={k.x}
            y={878}
            textAnchor="middle"
            fontSize={20}
            fontWeight={600}
            fill={SEKUNDAER}
          >
            {k.rollen}
          </text>
          <text
            x={k.x}
            y={912}
            textAnchor="middle"
            fontSize={15}
            fontWeight={500}
            fill="#6C7D8A"
          >
            {k.mass}
          </text>
        </g>
      ))}

      {/* Fußhinweis */}
      <text x={960} y={1006} textAnchor="middle" fontSize={17} fontWeight={500} fill={SEKUNDAER}>
        Hinweis: Alle fünf Kopfkomponenten teilen y = 0 als Augenlinie. Im Ganzkörper-Rig nutzen Ben &amp; Lewis
        Kopfskala 1,12 (Höhe 998), Erijon, Duc &amp; Daniel Kopfskala 0,74 (Höhe 778).
      </text>
    </svg>
  );
};

const DARSTELLER_FARBE: Record<string, string> = {
  Ben: "#173A4F",
  Erijon: "#176580",
  Duc: "#C67B2B",
  Lewis: "#3B6B64",
  Daniel: "#9E463C",
};

/**
 * 3. Alle Rollen (1920×1080)
 * Alle acht Filmrollen nebeneinander mit ihren Originalkostümen:
 * Victor, V-1, Vance, Assistant, Bystander 1, Bystander 2, Felix, De Lacey.
 */
export const AlleRollen: React.FC = () => {
  const footY = 898;
  const { stilB, benLewis } = skalenFuerHoehe(636);
  // 8 Positionen über 1920 px; Felix & De Lacey mit leichtem Extra-Abstand für Tragetasche & Buch
  const xPos = [142, 372, 600, 828, 1056, 1286, 1518, 1764] as const;

  const rollenMeta = [
    { x: xPos[0], rolle: "Victor", person: "Ben", szenen: "Sz. 1, 2, 4" },
    { x: xPos[1], rolle: "V-1", person: "Erijon", szenen: "Sz. 1–4" },
    { x: xPos[2], rolle: "Vance", person: "Duc", szenen: "Sz. 1, 4" },
    { x: xPos[3], rolle: "Assistant", person: "Lewis", szenen: "Sz. 1, 2, 4" },
    { x: xPos[4], rolle: "Bystander 1", person: "Duc", szenen: "Sz. 2" },
    { x: xPos[5], rolle: "Bystander 2", person: "Daniel", szenen: "Sz. 2" },
    { x: xPos[6], rolle: "Felix", person: "Lewis", szenen: "Sz. 3" },
    { x: xPos[7], rolle: "De Lacey", person: "Daniel", szenen: "Sz. 3" },
  ] as const;

  return (
    <AbsoluteFill style={{ background: HG_WAND, fontFamily: SCHRIFT }}>
      <svg
        width={1920}
        height={1080}
        viewBox="0 0 1920 1080"
        style={{ position: "absolute", inset: 0, display: "block" }}
      >
        <rect width={1920} height={1080} fill={HG_WAND} />
        <rect y={836} width={1920} height={244} fill={HG_BODEN} />
        <line x1={0} y1={836} x2={1920} y2={836} stroke={LINIE} strokeWidth={2} />

        <Kopfzeile
          titel="PROTOTYPE V-1 · ALLE ACHT ROLLEN"
          untertitel="Komplette Besetzung mit Originalkostümen · Doppelrollen farblich nach Darsteller markiert"
          rechts="STIL B · ROLLENÜBERSICHT"
        />

        {/* Bodenschatten */}
        {xPos.map((x) => (
          <ellipse key={x} cx={x} cy={footY + 2} rx={84} ry={14} fill={SCHATTEN_BODEN} />
        ))}

        {/* 2. V-1 (Erijon) */}
        <g transform={`translate(${xPos[1]} ${footY}) scale(${stilB})`}>
          <ErijonFigur
            polo={false}
            pose={{
              mundKurve: 0.14,
              armRechtsSchulter: 8,
              armRechtsEllbogen: -10,
              armLinksSchulter: 7,
              armLinksEllbogen: -8,
            }}
          />
        </g>

        {/* 3. Vance (Duc) */}
        <g transform={`translate(${xPos[2]} ${footY}) scale(${stilB})`}>
          <DucFigur
            outfit="vance"
            schief={0.45}
            pose={{
              augenOffen: 0.82,
              mundKurve: 0.25,
              armRechtsSchulter: 8,
              armRechtsEllbogen: -10,
              armLinksSchulter: 12,
              armLinksEllbogen: -115,
            }}
          />
        </g>

        {/* 5. Bystander 1 (Duc) */}
        <g transform={`translate(${xPos[4]} ${footY}) scale(${stilB})`}>
          <DucFigur
            outfit="bystander"
            lachen={0.8}
            pose={{
              armRechtsSchulter: 10,
              armRechtsEllbogen: -124,
              armLinksSchulter: 8,
              armLinksEllbogen: -10,
            }}
          />
        </g>

        {/* 6. Bystander 2 (Daniel) */}
        <g transform={`translate(${xPos[5]} ${footY}) scale(${stilB})`}>
          <DanielFigur
            outfit="bystander"
            schief={0.8}
            pose={{
              augenOffen: 0.8,
              mundKurve: 0.35,
              armRechtsSchulter: 10,
              armRechtsEllbogen: -124,
              armLinksSchulter: 8,
              armLinksEllbogen: -10,
            }}
          />
        </g>

        {/* 8. De Lacey (Daniel) */}
        <g transform={`translate(${xPos[7]} ${footY}) scale(${stilB})`}>
          <DanielFigur
            outfit="delacey"
            pose={{
              mundKurve: 0.55,
              brauenHoehe: 0.16,
              armRechtsSchulter: 8,
              armRechtsEllbogen: -10,
              armLinksSchulter: 5,
              armLinksEllbogen: -8,
            }}
          />
        </g>
      </svg>

      {/* 1. Victor (Ben) */}
      <BenAufBoden
        cx={xPos[0]}
        footY={footY}
        skala={benLewis}
        outfit="blazer"
        pose={{
          augenOffen: 0.94,
          mundKurve: 0.36,
          gruebchen: true,
          armLinksSchulter: 9,
          armLinksEllbogen: -12,
          armRechtsSchulter: 16,
          armRechtsEllbogen: -26,
        }}
      />

      {/* 4. Assistant (Lewis) */}
      <LewisAufBoden
        cx={xPos[3]}
        footY={footY}
        skala={benLewis}
        rolle="assistant"
        pose={{
          mundKurve: 0.24,
          armLinksSchulter: 8,
          armLinksEllbogen: -10,
          armRechtsSchulter: 12,
          armRechtsEllbogen: -24,
        }}
      />

      {/* 7. Felix (Lewis mit Tragetasche) */}
      <LewisAufBoden
        cx={xPos[6]}
        footY={footY}
        skala={benLewis}
        rolle="felix"
        mitTasche
        pose={{
          mundKurve: 0.06,
          armLinksSchulter: 8,
          armLinksEllbogen: -10,
          armRechtsSchulter: 7,
          armRechtsEllbogen: -4,
        }}
      />

      {/* Beschriftungen & Darsteller-Badges */}
      <svg
        width={1920}
        height={1080}
        viewBox="0 0 1920 1080"
        style={{ position: "absolute", inset: 0, display: "block", pointerEvents: "none" }}
      >
        {rollenMeta.map((r) => {
          const badgeFarbe = DARSTELLER_FARBE[r.person];
          return (
            <g key={r.rolle}>
              <text
                x={r.x}
                y={954}
                textAnchor="middle"
                fontFamily={SCHRIFT}
                fontSize={24}
                fontWeight={800}
                fill={TINTE}
              >
                {r.rolle}
              </text>
              <rect
                x={r.x - 54}
                y={968}
                width={108}
                height={30}
                rx={15}
                fill={badgeFarbe}
              />
              <text
                x={r.x}
                y={989}
                textAnchor="middle"
                fontFamily={SCHRIFT}
                fontSize={16}
                fontWeight={700}
                fill="#FFFFFF"
              >
                {r.person}
              </text>
              <text
                x={r.x}
                y={1024}
                textAnchor="middle"
                fontFamily={SCHRIFT}
                fontSize={15}
                fontWeight={600}
                fill={SEKUNDAER}
              >
                {r.szenen}
              </text>
            </g>
          );
        })}
      </svg>
    </AbsoluteFill>
  );
};
