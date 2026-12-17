import React, { useId } from "react";
import { grundPose, type Pose } from "./typen";

/**
 * Lewis – Animierbare Figur in Stil B (Flächengrafik) für „Prototype V-1“.
 *
 * Rollen (identisches Gesicht, unterschiedliches Kostüm):
 * - "assistant": Hellblaues Hemd mit hochgekrempelten Ärmeln + Mitarbeiterausweis am Band
 * - "felix": Dunkelolivgrüne Freizeitjacke über hellem Shirt + Tragetasche
 *
 * Stilvorgaben (entwuerfe/stile/stil.md):
 * - Außenkonturen: 0 SVG-Einheiten Strichstärke (reine Flächengrafik).
 * - Geschlossene, einfarbige Flächen mit klaren Kanten; Schatten/Licht als eigene Flächen.
 * - Keine Verläufe, Rasterpunkte oder fotorealistischen Texturen.
 * - Geschlossenes Lid beim Blinzeln: 4 SVG-Einheiten Strichstärke im Kopfmodell.
 * - Kopf, Augenlider, Blick, Brauen, Mund und Arme separat steuerbar.
 */

export type LewisRolle = "assistant" | "felix";

export type LewisPose = Partial<Pose> & {
  /** Zeigt obere Zahnreihe beim Lächeln / Sprechen */
  zaehne?: boolean;
};

export const lewisMimik = {
  neutral: {
    augenOffen: 1,
    brauenHoehe: 0,
    brauenWinkel: 0,
    mundOffen: 0,
    mundBreite: 1,
    mundKurve: 0.08,
  },
  laecheln: {
    augenOffen: 0.9,
    brauenHoehe: 0.24,
    brauenWinkel: 0.14,
    mundOffen: 0.28,
    mundBreite: 1.06,
    mundKurve: 0.92,
    zaehne: true,
  },
  wut: {
    augenOffen: 0.78,
    brauenHoehe: -0.58,
    brauenWinkel: -0.9,
    mundOffen: 0.34,
    mundBreite: 1.08,
    mundKurve: -0.56,
  },
  angst: {
    augenOffen: 1.2,
    brauenHoehe: 0.88,
    brauenWinkel: 0.9,
    mundOffen: 0.24,
    mundBreite: 0.84,
    mundKurve: -0.85,
    zaehne: true,
  },
  traurig: {
    augenOffen: 0.76,
    brauenHoehe: 0.26,
    brauenWinkel: 0.88,
    blickY: 0.45,
    mundOffen: 0,
    mundBreite: 0.86,
    mundKurve: -0.72,
  },
  staunen: {
    augenOffen: 1.16,
    brauenHoehe: 0.92,
    brauenWinkel: 0.22,
    mundOffen: 0.44,
    mundBreite: 0.66,
    mundKurve: -0.1,
  },
  kalt: {
    augenOffen: 0.74,
    brauenHoehe: -0.32,
    brauenWinkel: -0.36,
    mundOffen: 0,
    mundBreite: 0.92,
    mundKurve: -0.18,
  },
  hoffnung: {
    augenOffen: 1.04,
    brauenHoehe: 0.52,
    brauenWinkel: 0.36,
    mundOffen: 0.08,
    mundBreite: 0.96,
    mundKurve: 0.42,
  },
  gelangweilt: {
    augenOffen: 0.56,
    brauenHoehe: -0.18,
    brauenWinkel: -0.1,
    mundOffen: 0,
    mundBreite: 0.9,
    mundKurve: -0.14,
  },
} satisfies Record<string, LewisPose>;

export type LewisMimikName = keyof typeof lewisMimik;

/** Voreinstellungen für Lippensynchronisation (Mundformen) */
export const lewisMundformen = {
  zu: { mundOffen: 0, mundBreite: 1, mundKurve: 0.06 },
  A: { mundOffen: 0.78, mundBreite: 0.96, mundKurve: 0.08 },
  E: { mundOffen: 0.34, mundBreite: 1.2, mundKurve: 0.42, zaehne: true },
  I: { mundOffen: 0.22, mundBreite: 1.14, mundKurve: 0.56, zaehne: true },
  O: { mundOffen: 0.68, mundBreite: 0.6, mundKurve: -0.05 },
  U: { mundOffen: 0.42, mundBreite: 0.46, mundKurve: -0.04 },
  F: { mundOffen: 0.16, mundBreite: 0.92, mundKurve: -0.05, zaehne: true },
} satisfies Record<string, LewisPose>;

export type LewisFarben = {
  haut: string;
  hautSchatten: string;
  hautTief: string;
  haare: string;
  haareSchatten: string;
  haareLicht: string;
  brauen: string;
  augenWeiss: string;
  iris: string;
  irisTief: string;
  pupille: string;
  lichtpunkt: string;
  ink: string;
  mundInnen: string;
  zaehne: string;
  zunge: string;
  ledLicht: string;
};

export const lewisFarbenTag: LewisFarben = {
  haut: "#F3BCA0",
  hautSchatten: "#D5886D",
  hautTief: "#B56750",
  haare: "#A68F72",
  haareSchatten: "#6E5A45",
  haareLicht: "#DAC5A4",
  brauen: "#544234",
  augenWeiss: "#FFF6E8",
  iris: "#6493A6",
  irisTief: "#3D6679",
  pupille: "#182230",
  lichtpunkt: "#FFF9EE",
  ink: "#231E2D",
  mundInnen: "#381B24",
  zaehne: "#FFF8EC",
  zunge: "#C9615E",
  ledLicht: "#60EFD9",
};

export const lewisFarbenNacht: LewisFarben = {
  haut: "#356C86",
  hautSchatten: "#1B3350",
  hautTief: "#101E36",
  haare: "#263348",
  haareSchatten: "#111A2B",
  haareLicht: "#4A667D",
  brauen: "#0F1828",
  augenWeiss: "#B4F7EE",
  iris: "#4EA4B8",
  irisTief: "#235368",
  pupille: "#081020",
  lichtpunkt: "#D4FFF8",
  ink: "#070F22",
  mundInnen: "#0E172A",
  zaehne: "#C6FAF2",
  zunge: "#37566B",
  ledLicht: "#60EFD9",
};

export type LewisKopfProps = {
  pose?: LewisPose;
  nacht?: boolean;
};

/**
 * Kopfmodell von Lewis in Stil B (Koordinaten wie video/src/stile/B.tsx):
 * Augenlinie y = 0, Gesichtsbreite auf Augenhöhe ca. 148 Einheiten, Kinn bei y ≈ 102.
 */
export const LewisKopf: React.FC<LewisKopfProps> = ({ pose, nacht = false }) => {
  const uid = useId().replace(/[^a-zA-Z0-9]/g, "");
  const p = { ...grundPose, ...pose };
  const f = nacht ? lewisFarbenNacht : lewisFarbenTag;

  const dx = p.kopfDrehung * 10;
  const offen = Math.max(0, Math.min(1.25, p.augenOffen));
  const mundOffen = Math.max(0, Math.min(1, p.mundOffen));
  const mundBreite = Math.max(0.42, Math.min(1.38, p.mundBreite));
  const mundKurve = Math.max(-1, Math.min(1, p.mundKurve));

  // Mundgeometrie
  const mw = 23 * mundBreite;
  const eckeY = -mundKurve * 6.5;
  const istOffen = mundOffen >= 0.08;
  const zeigtZaehne = pose?.zaehne || (istOffen && mundOffen > 0.14);

  const oberLippeMitteY = -1.6 - mundOffen * 3.2 + mundKurve * 2.2;
  const unterLippeMitteY = 3.2 + mundOffen * 27 + mundKurve * 3.0;
  const mundPfadOffen = `M ${-mw} ${eckeY} Q 0 ${oberLippeMitteY} ${mw} ${eckeY} Q ${mw * 0.62} ${unterLippeMitteY} 0 ${unterLippeMitteY} Q ${-mw * 0.62} ${unterLippeMitteY} ${-mw} ${eckeY} Z`;

  return (
    <g>
      {/* 1. Hinterkopf- & Nacken-Haarsträhnen (leicht wuschelig-fransig hinter den Ohren wie auf den Fotos) */}
      <path
        fill={f.haareSchatten}
        d={`
          M ${-76 - dx * 0.2} 14
          L ${-86 - dx * 0.2} 4
          L ${-82 - dx * 0.2} -14
          L ${-90 - dx * 0.2} -44
          C ${-92 - dx * 0.2} -82 ${-66 - dx * 0.2} -114 ${-26 - dx * 0.15} -122
          L ${28 - dx * 0.15} -122
          C ${68 - dx * 0.2} -112 ${92 - dx * 0.2} -80 ${90 - dx * 0.2} -42
          L ${82 - dx * 0.2} -12
          L ${86 - dx * 0.2} 4
          L ${76 - dx * 0.2} 15
          L ${64 - dx * 0.15} 22
          L ${-64 - dx * 0.15} 22 Z
        `}
      />

      {/* 2. Ohren (anliegend, mittelgroß, natürlich proportioniert) */}
      {[-1, 1].map((s) => (
        <g key={s} transform={`translate(${-dx * 0.25} 0) scale(${s} 1)`}>
          <path
            fill={s > 0 ? f.hautSchatten : f.haut}
            d="M 69 -5 C 83 -7 87 5 84 18 C 81 28 74 31 67 26 Z"
          />
          <path
            fill={f.hautTief}
            opacity={s > 0 ? 0.52 : 0.42}
            d="M 72 3 C 78 3 79 11 76 19 C 75 22 72 22 71 18 Z"
          />
        </g>
      ))}

      {/* 3. Gesicht: schlank-athletische, markant definierte Kieferlinie & schmales, klares Kinn */}
      <path
        fill={f.haut}
        d="M -73 -76 L 73 -76 L 74 4 Q 73 24 68 38 L 58 60 Q 44 82 21 97 Q 0 106 -21 97 Q -44 82 -58 60 L -68 38 Q -73 24 -74 4 Z"
      />

      {/* Dezente, weiche Schattenzone an der rechten Wangen-/Kieferkante (Stil-B-Fläche) */}
      <path
        fill={f.hautSchatten}
        opacity={nacht ? 0.55 : 0.3}
        d="M 73 -60 L 74 4 Q 73 24 68 38 L 58 60 Q 44 82 21 97 Q 8 103 -2 103 Q 16 96 44 62 Q 58 34 61 -48 Z"
      />

      {/* Nachtlicht-Reflex: schmale Lichtkante am Kiefer wie bei V-1. Nicht bis zum Mund ziehen, sonst wirkt sie wie ein Bart. */}
      {nacht && (
        <path
          fill={f.ledLicht}
          d="M -60 56 L -26 86 Q 0 97 18 87 Q 38 76 49 55 L 73 22 Q 72 29 68 38 L 58 60 Q 44 82 21 97 Q 0 106 -21 97 Q -44 82 -58 60 Z"
        />
      )}

      {/* 4. Weicher Pony-Schlagschatten auf der Stirn */}
      <path
        fill={f.hautSchatten}
        opacity={0.48}
        d={`
          M -74 -34
          L ${-56 + dx * 0.35} -22
          L ${-34 + dx * 0.35} -30
          L ${-12 + dx * 0.35} -20
          L ${14 + dx * 0.35} -31
          L ${38 + dx * 0.35} -23
          L ${56 + dx * 0.35} -32
          L 74 -36
          L 74 -76
          L -74 -76 Z
        `}
      />

      {/* 5. Augen + Brauen + Nase + Mund */}
      <g transform={`translate(${dx * 0.55} 0)`}>
        {[-1, 1].map((s) => {
          const eyeId = `lewisEye${uid}_${s > 0 ? "r" : "l"}`;
          const irisX = s * p.blickX * 7.5;
          const irisY = p.blickY * 2.4 - 0.3;
          // Fokussierte Mandelaugen mit gerader Oberkante und weicher Unterkante
          const augePfad = "M -21 2 Q -7 -13 18 -4 Q 13 11 -21 2 Z";

          return (
            <g key={s} transform={`scale(${s} 1)`}>
              {/* Augenhöhlenschatten unter der tief sitzenden Braue */}
              <path
                fill={f.hautSchatten}
                opacity={0.38}
                d="M 12 -14 L 55 -11 L 51 -1 L 14 -3 Z"
              />

              {offen < 0.2 ? (
                /* Blinzel-Linie exakt 4 SVG-Einheiten stark (stil.md) */
                <path
                  d="M 15 2 Q 34 8 53 1"
                  fill="none"
                  stroke={f.ink}
                  strokeWidth="4"
                  strokeLinecap="round"
                />
              ) : (
                <g transform={`translate(33 0) scale(1 ${offen})`}>
                  <clipPath id={eyeId}>
                    <path d={augePfad} />
                  </clipPath>
                  <path fill={f.augenWeiss} d={augePfad} />
                  <g clipPath={`url(#${eyeId})`}>
                    {/* Helle blaugraue Iris (Markenzeichen von Lewis) */}
                    <circle cx={irisX} cy={irisY} r="8.2" fill={f.irisTief} />
                    <circle cx={irisX} cy={irisY + 0.4} r="6.8" fill={f.iris} />
                    <circle cx={irisX} cy={irisY} r="3.4" fill={f.pupille} />
                    {/* Klarer Lichtreflex */}
                    <circle
                      cx={irisX + (s > 0 ? 2.3 : -2.3)}
                      cy={irisY - 2.2}
                      r="1.9"
                      fill={f.lichtpunkt}
                    />
                    {/* Dezenter Oberlidschatten */}
                    <path
                      fill={f.ink}
                      opacity={0.24}
                      d="M -24 -14 L 24 -14 L 24 -6 Q -2 -10 -24 -5 Z"
                    />
                  </g>
                  {/* Klare, gefüllte Oberlid-Kante */}
                  <path
                    fill={f.ink}
                    d="M -22 2 Q -7 -15 19 -4 L 18 -1 Q -6 -10 -20 3 Z"
                  />
                </g>
              )}

              {/* Gerade, kräftige, tief sitzende mittelbraune Brauen */}
              <path
                fill={f.brauen}
                transform={`translate(33 ${-17 - p.brauenHoehe * 9}) rotate(${p.brauenWinkel * 24})`}
                d="M -23 -2 L 15 -5 L 25 2 L 21 5 L -21 5 Z"
              />
            </g>
          );
        })}

        {/* Nase: schlank, gerade, geometrischer Stil-B-Schattenkeil */}
        <path fill={f.hautSchatten} d="M 2 4 L -8 33 L 9 33 Z" />
        <path fill={f.hautTief} opacity={0.42} d="M -8 33 L 9 33 L 4 37 L -4 37 Z" />

        {/* Mund (Lippensynchronisation + natürliche Mimik) */}
        <g transform="translate(0 60)">
          {/* Unterlippen-Schatten */}
          <path
            fill={f.hautSchatten}
            d={`M ${-mw * 0.54} ${istOffen ? unterLippeMitteY + 4 : 6 + mundKurve * 1.5} H ${mw * 0.54} Q 0 ${istOffen ? unterLippeMitteY + 13 : 15 + mundKurve * 1.5} ${-mw * 0.54} ${istOffen ? unterLippeMitteY + 4 : 6 + mundKurve * 1.5} Z`}
          />

          {!istOffen ? (
            <>
              <path
                fill={f.hautSchatten}
                opacity={0.72}
                d={`M ${-mw * 0.84} ${eckeY} Q 0 ${-4 + mundKurve * 2} ${mw * 0.84} ${eckeY} Q 0 ${1 + mundKurve * 2} ${-mw * 0.84} ${eckeY} Z`}
              />
              <path
                fill={f.ink}
                d={`M ${-mw} ${eckeY} Q 0 ${-2 + mundKurve * 4} ${mw} ${eckeY} Q 0 ${3.0 + mundKurve * 4.2} ${-mw} ${eckeY} Z`}
              />
            </>
          ) : (
            <>
              <clipPath id={`lewisMund${uid}`}>
                <path d={mundPfadOffen} />
              </clipPath>
              <path fill={f.mundInnen} d={mundPfadOffen} />
              <g clipPath={`url(#lewisMund${uid})`}>
                {zeigtZaehne && (
                  <path
                    fill={f.zaehne}
                    d={`M ${-mw * 0.85} ${oberLippeMitteY - 4} H ${mw * 0.85} L ${mw * 0.76} ${oberLippeMitteY + 6.5 + mundOffen * 2.2} Q 0 ${oberLippeMitteY + 8.5 + mundOffen * 2.2} ${-mw * 0.76} ${oberLippeMitteY + 6.5 + mundOffen * 2.2} Z`}
                  />
                )}
                {mundOffen > 0.34 && (
                  <ellipse
                    cx={0}
                    cy={unterLippeMitteY + 2}
                    rx={mw * 0.56}
                    ry={8.5}
                    fill={f.zunge}
                  />
                )}
              </g>
            </>
          )}
        </g>
      </g>

      {/* 6. Vorderes Haar: wenige große, dynamisch-wuschelige Stil-B-Flächen (wie Fotos 1–3 & stil.md) */}
      <g transform={`translate(${dx * 0.22} 0)`}>
        {/* Tiefen-Layer unter den vorderen Ponysträhnen */}
        <path
          fill={f.haareSchatten}
          d="
            M -73 -6
            L -81 -34
            L -78 -70
            C -70 -106 -42 -124 4 -126
            C 48 -128 76 -102 80 -64
            L 81 -32
            L 73 -4
            L 64 -26
            L 50 -20
            L 36 -36
            L 18 -18
            L 0 -34
            L -22 -16
            L -40 -34
            L -58 -20 Z
          "
        />

        {/* Haupt-Haarmasse: locker-wuscheliger, leicht nach links-vorn fallender Schopf */}
        <path
          fill={f.haare}
          d="
            M -73 -5
            L -82 -26
            C -92 -42 -94 -66 -80 -82
            C -86 -104 -68 -126 -38 -126
            C -22 -142 12 -144 34 -132
            C 56 -140 80 -122 82 -98
            C 96 -86 96 -62 84 -48
            C 90 -36 86 -20 78 -12
            L 73 -5
            L 67 -34
            C 62 -25 56 -21 48 -19
            C 52 -33 48 -46 40 -56
            C 32 -36 22 -24 9 -19
            C 13 -35 10 -50 1 -60
            C -10 -38 -23 -23 -39 -17
            C -34 -34 -37 -48 -45 -56
            C -53 -39 -61 -27 -71 -22
            L -66 -42 Z
          "
        />

        {/* Zwei große, fließende hellblonde Stil-B-Lichtflächen in Wuchsrichtung (sauber & ikonisch) */}
        <path
          fill={f.haareLicht}
          d="
            M -68 -80
            C -56 -116 -12 -134 32 -124
            C 52 -120 68 -106 74 -84
            C 56 -102 32 -112 2 -110
            C -24 -108 -44 -96 -56 -78
            C -60 -82 -64 -82 -68 -80 Z
          "
        />
        <path
          fill={f.haareLicht}
          d="
            M -46 -56
            C -30 -76 -4 -84 22 -74
            C 40 -68 54 -56 62 -42
            C 46 -52 30 -54 14 -42
            C 4 -58 -14 -58 -28 -36
            C -32 -46 -38 -52 -46 -56 Z
          "
        />

        {/* Kleine fransige Seiten-Spitzen über den Ohren */}
        <path
          fill={f.haare}
          d="M -75 -38 L -87 -24 L -73 -18 Z M 75 -38 L 87 -24 L 73 -18 Z"
        />
      </g>
    </g>
  );
};

// --- Vollkörper-Komponente in Stil B ---

const ARM_OBEN = 163;
const ARM_UNTEN = 148;

const LewisArm: React.FC<{
  rolle: LewisRolle;
  seite: "links" | "rechts";
  schulter: number;
  ellbogen: number;
  f: LewisFarben;
  nacht: boolean;
  mitTasche: boolean;
}> = ({ rolle, seite, schulter, ellbogen, f, nacht, mitTasche }) => {
  const istAssistant = rolle === "assistant";
  const aermel = istAssistant
    ? nacht
      ? "#1F4F66"
      : "#78D2D7"
    : nacht
      ? "#1B2E36"
      : "#3B5249";
  const aermelSchatten = istAssistant
    ? nacht
      ? "#14374A"
      : "#56B2BC"
    : nacht
      ? "#111E25"
      : "#273932";
  const umschlag = istAssistant
    ? nacht
      ? "#2E6A82"
      : "#B6ECEE"
    : nacht
      ? "#111E25"
      : "#23332C";

  const sign = seite === "links" ? 1 : -1;
  const gesamtWinkel = schulter + ellbogen;

  return (
    <g transform={`scale(${sign} 1) rotate(${schulter})`}>
      {/* Oberarm (athletische Breite, sauber in die Schulter integriert) */}
      <g>
        <circle cx={0} cy={4} r={27} fill={aermel} />

        {istAssistant ? (
          <>
            {/* Hochgekrempeltes Hemd: sportlicher Unterarm darunter sichtbar */}
            <path
              fill={f.haut}
              d={`M -21 98 L 21 98 L 19 ${ARM_OBEN} L -19 ${ARM_OBEN} Z`}
            />
            <path
              fill={f.hautSchatten}
              d={`M 7 98 L 21 98 L 19 ${ARM_OBEN} L 9 ${ARM_OBEN} Z`}
            />
            {/* Hemd-Oberarm */}
            <path fill={aermel} d="M -27 4 L 27 4 L 25 110 L -26 110 Z" />
            <path fill={aermelSchatten} d="M 10 4 L 27 4 L 25 110 L 12 110 Z" />
            {/* Hochgekrempelter Ärmelumschlag */}
            <rect x={-27} y={92} width={54} height={22} rx={5} fill={umschlag} />
            <rect x={-26} y={111} width={52} height={6} fill={aermelSchatten} />
            <rect x={-21} y={117} width={42} height={8} fill={f.hautSchatten} />
          </>
        ) : (
          <>
            {/* Felix: Lange Freizeitjacken-Ärmel */}
            <path
              fill={aermel}
              d={`M -28 4 L 27 4 L 24 ${ARM_OBEN} L -24 ${ARM_OBEN} Z`}
            />
            <path
              fill={aermelSchatten}
              d={`M 10 4 L 27 4 L 24 ${ARM_OBEN} L 11 ${ARM_OBEN} Z`}
            />
          </>
        )}
      </g>

      {/* Unterarm + Hand */}
      <g transform={`translate(0 ${ARM_OBEN}) rotate(${ellbogen})`}>
        {istAssistant ? (
          <>
            <circle cx={0} cy={0} r={19} fill={f.haut} />
            <path
              fill={f.haut}
              d={`M -19 0 L 19 0 L 14.5 ${ARM_UNTEN} L -14.5 ${ARM_UNTEN} Z`}
            />
            <path
              fill={f.hautSchatten}
              d={`M 6 0 L 19 0 L 14.5 ${ARM_UNTEN} L 6 ${ARM_UNTEN} Z`}
            />
          </>
        ) : (
          <>
            <circle cx={0} cy={0} r={23} fill={aermel} />
            <path
              fill={aermel}
              d={`M -23 0 L 23 0 L 18 ${ARM_UNTEN - 12} L -18 ${ARM_UNTEN - 12} Z`}
            />
            <path
              fill={aermelSchatten}
              d={`M 8 0 L 23 0 L 18 ${ARM_UNTEN - 12} L 7 ${ARM_UNTEN - 12} Z`}
            />
            <rect
              x={-19}
              y={ARM_UNTEN - 22}
              width={38}
              height={18}
              rx={4}
              fill={umschlag}
            />
          </>
        )}

        {/* Hand */}
        <g transform={`translate(0 ${ARM_UNTEN - 2})`}>
          {/* Tragetasche für Felix (hängt per Gegenrotation realistisch senkrecht) */}
          {!istAssistant && mitTasche && seite === "rechts" && (
            <g transform={`translate(0 28) rotate(${-gesamtWinkel}) scale(${sign} 1)`}>
              {/* Hinterer Henkel */}
              <path
                d="M -26 40 C -26 -6 26 -6 26 40"
                fill="none"
                stroke={nacht ? "#3B312B" : "#7E522E"}
                strokeWidth="7"
                strokeLinecap="round"
              />
              {/* Kraftpapier-Tragetasche (Flächengrafik ohne Kontur) */}
              <polygon
                points="-62,38 62,38 70,192 -70,192"
                fill={nacht ? "#4A3A30" : "#C9915B"}
              />
              {/* Seitliche Faltfläche */}
              <polygon
                points="38,38 62,38 70,192 44,192"
                fill={nacht ? "#322620" : "#A46F3F"}
              />
              {/* Umgeschlagener oberer Rand */}
              <polygon
                points="-62,38 62,38 63,56 -63,56"
                fill={nacht ? "#5D4A3D" : "#DDA874"}
              />
              {/* Minimalistischer Grafik-Aufdruck */}
              <rect
                x={-44}
                y={94}
                width={72}
                height={14}
                fill={nacht ? "#2A3E44" : "#3B5249"}
              />
              <rect
                x={-44}
                y={116}
                width={46}
                height={8}
                fill={nacht ? "#322620" : "#A46F3F"}
              />
              {/* Vorderer Henkel */}
              <path
                d="M -20 46 C -20 0 20 0 20 46"
                fill="none"
                stroke={nacht ? "#59473A" : "#9E6A3C"}
                strokeWidth="7"
                strokeLinecap="round"
              />
            </g>
          )}

          {/* Handfläche + Daumen in Stil B */}
          <path
            fill={f.haut}
            d="M -14.5 0 L 14.5 0 C 18.5 14 17.5 34 8 44 C 0 50 -10 48 -15.5 38 C -19.5 26 -17.5 12 -14.5 0 Z"
          />
          <path
            fill={f.hautSchatten}
            d="M 4 0 L 14.5 0 C 17.5 14 16.5 32 8 44 L 2 44 C 8 30 9 14 4 0 Z"
          />
          <path
            fill={f.haut}
            d="M 11 6 C 22 10 24 22 17 30 C 12 27 10 20 8 14 Z"
          />
        </g>
      </g>
    </g>
  );
};

export type LewisProps = {
  rolle?: LewisRolle;
  pose?: LewisPose;
  /** Zeigt bei Rolle "felix" die Tragetasche in der rechten Hand (Standard: true) */
  mitTasche?: boolean;
  nacht?: boolean;
  ausschnitt?: "ganz" | "oberkoerper" | "kopf";
  style?: React.CSSProperties;
};

const VIEWBOX: Record<NonNullable<LewisProps["ausschnitt"]>, string> = {
  ganz: "-245 -1050 490 1075",
  oberkoerper: "-220 -1040 440 585",
  kopf: "-126 -1019 252 288",
};

/**
 * Vollständige, animierbare Lewis-Figur im verbindlichen Stil B (Flächengrafik).
 * Koordinaten: Fußmitte = (0, 0), y nach oben negativ.
 */
export const Lewis: React.FC<LewisProps> = ({
  rolle = "assistant",
  pose,
  mitTasche = true,
  nacht = false,
  ausschnitt = "ganz",
  style,
}) => {
  const p = { ...grundPose, ...pose };
  const f = nacht ? lewisFarbenNacht : lewisFarbenTag;
  const istAssistant = rolle === "assistant";
  const hebung = -p.atem * 4;

  // Kostümfarben (Tag / Nacht)
  const hemd = nacht ? "#1F4F66" : "#78D2D7";
  const hemdSchatten = nacht ? "#14374A" : "#56B2BC";
  const hemdKragen = nacht ? "#35748F" : "#C2F0F2";
  const jacke = nacht ? "#1B2E36" : "#3B5249";
  const jackeSchatten = nacht ? "#111E25" : "#273932";
  const jackeDetail = nacht ? "#2B4752" : "#5C786C";
  const innenShirt = nacht ? "#32495E" : "#F5EFE2";
  const innenShirtSchatten = nacht ? "#213345" : "#DAD0BD";
  const hose = istAssistant
    ? nacht
      ? "#152033"
      : "#313E52"
    : nacht
      ? "#131C2B"
      : "#273242";
  const hoseSchatten = istAssistant
    ? nacht
      ? "#0C1422"
      : "#222C3D"
    : nacht
      ? "#0B111C"
      : "#1B2330";
  const schuh = nacht ? "#09101E" : "#151C2B";
  const schuhSohle = istAssistant
    ? nacht
      ? "#152033"
      : "#273142"
    : nacht
      ? "#4C6378"
      : "#F5EFE2";

  return (
    <svg
      viewBox={VIEWBOX[ausschnitt]}
      style={{ overflow: "visible", ...style }}
      xmlns="http://www.w3.org/2000/svg"
    >
      {/* 1. Beine & Schuhe (saubere Trennung zwischen den Beinen, kein Artefakt im Zwischenraum) */}
      <g>
        {/* Linkes Bein (Lichtseite) */}
        <polygon points="-78,-448 2,-448 0,-362 -8,-342 -16,-34 -68,-34 -76,-330" fill={hose} />
        {/* Rechtes Bein */}
        <polygon points="-2,-448 78,-448 76,-330 68,-34 16,-34 8,-342 0,-362" fill={hose} />
        {/* Flache Schatten nur INNERHALB der Hosenbeine */}
        <polygon points="46,-448 78,-448 76,-330 68,-34 46,-34" fill={hoseSchatten} />
        <polygon points="-16,-34 -26,-34 -18,-346 -8,-342" fill={hoseSchatten} opacity={0.55} />
        <polygon points="16,-34 26,-34 18,-346 8,-342" fill={hoseSchatten} opacity={0.55} />

        {/* Schuhe */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`scale(${s} 1)`}>
            <path fill={schuh} d="M 15 -38 L 69 -38 L 96 -14 L 96 0 L 13 0 Z" />
            <rect x={13} y={-10} width={83} height={10} rx={3} fill={schuhSohle} />
          </g>
        ))}
      </g>

      {/* 2. Oberkörper (sportlich-breite Schultern, schmale Taille) + Arme + Kopf */}
      <g transform={`translate(0 ${hebung}) rotate(${p.koerperNeigung} 0 -445)`}>
        {/* Torso */}
        {istAssistant ? (
          <g>
            {/* Hemd-Grundform mit sauber abgerundetem Schulterübergang */}
            <path
              fill={hemd}
              d="M -40 -741 L 40 -741 L 106 -722 Q 124 -717 124 -694 L 88 -438 L -88 -438 L -124 -694 Q -124 -717 -106 -722 Z"
            />
            {/* Schattenseite rechts */}
            <path
              fill={hemdSchatten}
              d="M 66 -732 L 106 -722 Q 124 -717 124 -694 L 88 -438 L 56 -438 Z"
            />
            {/* Gürtel & Bund */}
            <rect x={-88} y={-458} width={176} height={22} fill={nacht ? "#0A1220" : "#1C2434"} />
            <rect x={-14} y={-456} width={28} height={18} rx={3} fill={nacht ? "#486378" : "#9BB0C2"} />

            {/* Knopfleiste & Brusttasche */}
            <rect x={-8} y={-722} width={16} height={264} fill={hemdSchatten} opacity={0.45} />
            {[-646, -590, -533, -481].map((cy) => (
              <circle key={cy} cx={0} cy={cy} r={3.5} fill={nacht ? "#3F7D96" : "#25677B"} />
            ))}
            <polygon
              points="30,-639 76,-639 74,-578 53,-568 32,-578"
              fill={hemdSchatten}
              opacity={0.5}
            />

            {/* Hemdkragen (offenes V am Hals) */}
            <polygon points="-40,-741 40,-741 0,-680" fill={hemdKragen} />
            <polygon points="-40,-741 -10,-698 -28,-675 -58,-715" fill={hemdKragen} />
            <polygon points="40,-741 10,-698 28,-675 58,-715" fill={hemdKragen} />

            {/* Mitarbeiterausweis am Band (Lanyard + ID-Badge wie in Stil-B-Labor.png) */}
            <path
              d="M -35 -739 L 0 -578 L 35 -739"
              fill="none"
              stroke={nacht ? "#0B243B" : "#134567"}
              strokeWidth="10"
              strokeLinejoin="round"
            />
            <rect x={-7} y={-584} width={14} height={16} rx={3} fill={nacht ? "#58788E" : "#9BB2C4"} />
            <g transform="translate(0 -568)">
              <rect x={-26} y={4} width={56} height={74} rx={5} fill={hemdSchatten} />
              <rect
                x={-28}
                y={0}
                width={56}
                height={74}
                rx={5}
                fill={nacht ? "#C9E9EC" : "#FFFDF6"}
              />
              <rect
                x={-28}
                y={0}
                width={56}
                height={18}
                rx={5}
                fill={nacht ? "#0E728A" : "#00A0BC"}
              />
              <rect
                x={-28}
                y={10}
                width={56}
                height={8}
                fill={nacht ? "#0E728A" : "#00A0BC"}
              />
              <rect x={-21} y={26} width={18} height={22} rx={2} fill={nacht ? "#598396" : "#80A9B8"} />
              <rect x={3} y={28} width={19} height={5} rx={2} fill={nacht ? "#23495C" : "#176580"} />
              <rect x={3} y={38} width={15} height={4} rx={2} fill={nacht ? "#598396" : "#92B4C2"} />
              <rect x={-21} y={56} width={42} height={5} rx={2} fill={nacht ? "#23495C" : "#134567"} />
            </g>
          </g>
        ) : (
          <g>
            {/* Felix: Helles T-Shirt unter offener Freizeitjacke */}
            <polygon
              points="-40,-741 40,-741 94,-708 84,-438 -84,-438 -94,-708"
              fill={innenShirt}
            />
            <polygon
              points="-40,-741 40,-741 36,-710 0,-698 -36,-710"
              fill={innenShirtSchatten}
            />

            {/* Offene Jacken-Hälften mit glattem, athletischem Schulterübergang */}
            <path
              fill={jacke}
              d="M -40 -741 L -24 -741 L -32 -432 L -94 -432 L -126 -694 Q -126 -717 -106 -722 Z"
            />
            <path
              fill={jacke}
              d="M 40 -741 L 24 -741 L 32 -432 L 94 -432 L 126 -694 Q 126 -717 106 -722 Z"
            />
            {/* Schattenseite rechts an der Jacke */}
            <path
              fill={jackeSchatten}
              d="M 74 -729 L 106 -722 Q 126 -717 126 -694 L 94 -432 L 62 -432 Z"
            />
            {/* Jackenkragen / Revers */}
            <polygon points="-44,-743 -24,-741 -28,-670 -64,-698" fill={jackeSchatten} />
            <polygon points="44,-743 24,-741 28,-670 64,-698" fill={jackeSchatten} />
            {/* Reißverschluss-Kante & Seitentaschen */}
            <rect x={-35} y={-732} width={5} height={300} fill={jackeDetail} />
            <rect x={30} y={-732} width={5} height={300} fill={jackeDetail} />
            <polygon points="-76,-540 -42,-531 -44,-516 -78,-526" fill={jackeSchatten} />
            <polygon points="76,-540 42,-531 44,-516 78,-526" fill={jackeSchatten} />
            {/* Jackenbund unten */}
            <rect x={-94} y={-446} width={62} height={16} fill={jackeSchatten} />
            <rect x={32} y={-446} width={62} height={16} fill={jackeSchatten} />
          </g>
        )}

        {/* Arme (nahtlos in die breiten Schultern integriert) */}
        <g transform="translate(-108 -696)">
          <LewisArm
            rolle={rolle}
            seite="links"
            schulter={p.armLinksSchulter}
            ellbogen={p.armLinksEllbogen}
            f={f}
            nacht={nacht}
            mitTasche={mitTasche}
          />
        </g>
        <g transform="translate(108 -696)">
          <LewisArm
            rolle={rolle}
            seite="rechts"
            schulter={p.armRechtsSchulter}
            ellbogen={p.armRechtsEllbogen}
            f={f}
            nacht={nacht}
            mitTasche={mitTasche}
          />
        </g>

        {/* Hals & Kopf (kompakter, kräftig-athletischer Hals wie auf Fotos 1 & 2) */}
        <g transform={`rotate(${p.kopfNeigung} 0 -739)`}>
          <path
            fill={f.haut}
            d="M -32 -809 L 32 -809 L 39 -737 Q 0 -711 -39 -737 Z"
          />
          {/* Kantiger Kinn-Schlagschatten auf dem Hals (wie in Stil-B-Kopf.png) */}
          <polygon
            fill={f.hautSchatten}
            points="-33,-801 33,-801 36,-765 -6,-743 -36,-763"
          />
          <polygon
            fill={f.hautTief}
            opacity={0.42}
            points="-33,-801 33,-801 27,-781 -8,-763 -34,-781"
          />

          {/* Kopf-Körper-Verhältnis wie stilB/ (Kopfskala 0,74 bei Höhe 778 ≙ 0,95 bei 998) */}
          <g transform="translate(0 -866) scale(0.95)">
            <LewisKopf pose={pose} nacht={nacht} />
          </g>
        </g>
      </g>
    </svg>
  );
};
