import React, { useId } from "react";
import { grundPose, type Pose } from "./typen";
import {
  VictorBlazerAermelOben,
  VictorBlazerAermelUnten,
  VictorBlazerTorso,
  blazerReversGesteArme,
} from "./Blazer";

/**
 * Ben (Victor) – Animierbare Figur in Stil B (Flächengrafik) für „Prototype V-1“.
 *
 * Rolle: Victor, der selbstbewusste und eitle Start-up-Gründer (Szenen 1, 2, 4).
 *
 * Outfits:
 * - "blazer": Dunkler Blazer (wiederverwendbar aus ./Blazer.tsx) über hellem Hemd
 * - "hemd": Variante ohne Blazer für Szene 4 (ab Shot 4.33, nachdem V-1 den Blazer abnimmt)
 *
 * Stilvorgaben (entwuerfe/stile/stil.md):
 * - Außenkonturen: 0 SVG-Einheiten Strichstärke (reine Flächengrafik).
 * - Geschlossene, einfarbige Flächen mit klaren Kanten; Schatten/Licht als eigene Flächen.
 * - Keine Verläufe, Rasterpunkte oder fotorealistischen Texturen.
 * - Geschlossenes Lid beim Blinzeln: 4 SVG-Einheiten Strichstärke im Kopfmodell.
 * - Kopf, Augenlider, Blick, Brauen, Mund und Arme separat steuerbar.
 */

export type BenOutfit = "blazer" | "hemd";

export type BenPose = Partial<Pose> & {
  /** Zeigt obere Zahnreihe beim Lächeln / Sprechen / Panik */
  zaehne?: boolean;
  /** Optionale asymmetrische Brauen-Steuerung (z. B. für arrogant / skeptisch) */
  braueLinksHoehe?: number;
  braueRechtsHoehe?: number;
  braueLinksWinkel?: number;
  braueRechtsWinkel?: number;
  /** Mund-Asymmetrie (-1 … 1) für selbstsicheres/arrogantes schiefes Grinsen */
  mundAsymmetrie?: number;
  /** Zeigt Bens markantes Wangengrübchen beim selbstbewussten/arroganten Grinsen */
  gruebchen?: boolean;
  /** Zeigt einen stilisierten Schweißtropfen an der Schläfe (z. B. Panik / Shot 1.11) */
  schweissTropfen?: boolean;
  /** Weg von der Schläfe bis zur Wange, relativ zum bewegten Kopf. */
  schweissWeg?: number;
  /** Iris-Skalierung (Standard 1; < 1 verstärkt Schock/Panik) */
  irisSkala?: number;
};

export const benMimik = {
  neutral: {
    augenOffen: 1,
    brauenHoehe: 0,
    brauenWinkel: 0,
    mundOffen: 0,
    mundBreite: 1,
    mundKurve: 0.08,
  },
  selbstbewusst: {
    augenOffen: 0.9,
    brauenHoehe: 0.16,
    brauenWinkel: -0.06,
    mundOffen: 0,
    mundBreite: 1.08,
    mundKurve: 0.52,
    mundAsymmetrie: 0.18,
    gruebchen: true,
  },
  arrogant: {
    augenOffen: 0.72,
    brauenHoehe: 0.04,
    brauenWinkel: -0.18,
    braueLinksHoehe: -0.14,
    braueRechtsHoehe: 0.44,
    braueLinksWinkel: -0.28,
    braueRechtsWinkel: 0.18,
    blickX: -0.22,
    mundOffen: 0,
    mundBreite: 1.06,
    mundKurve: 0.44,
    mundAsymmetrie: 0.72,
    gruebchen: true,
  },
  genervt: {
    augenOffen: 0.66,
    brauenHoehe: -0.44,
    brauenWinkel: -0.66,
    blickX: 0.2,
    mundOffen: 0,
    mundBreite: 0.92,
    mundKurve: -0.46,
    mundAsymmetrie: -0.35,
  },
  erschrocken: {
    augenOffen: 1.26,
    brauenHoehe: 0.94,
    brauenWinkel: 0.36,
    mundOffen: 0.48,
    mundBreite: 0.56,
    mundKurve: -0.22,
    zaehne: false,
    irisSkala: 0.86,
  },
  panisch: {
    augenOffen: 1.28,
    brauenHoehe: 0.98,
    brauenWinkel: 0.96,
    mundOffen: 0.52,
    mundBreite: 1.06,
    mundKurve: -0.92,
    zaehne: true,
    schweissTropfen: true,
    irisSkala: 0.78,
  },
  // Zusätzliche Drehbuch-Presets für alle Shots mit Victor
  wut: {
    augenOffen: 0.78,
    brauenHoehe: -0.64,
    brauenWinkel: -0.94,
    mundOffen: 0.38,
    mundBreite: 1.12,
    mundKurve: -0.58,
    zaehne: true,
  },
  kalt: {
    augenOffen: 0.74,
    brauenHoehe: -0.28,
    brauenWinkel: -0.34,
    mundOffen: 0,
    mundBreite: 0.94,
    mundKurve: -0.18,
  },
  traurig: {
    augenOffen: 0.74,
    brauenHoehe: 0.24,
    brauenWinkel: 0.86,
    blickY: 0.48,
    mundOffen: 0,
    mundBreite: 0.86,
    mundKurve: -0.7,
  },
  laecheln: {
    augenOffen: 0.96,
    brauenHoehe: 0.36,
    brauenWinkel: 0.14,
    mundOffen: 0.32,
    mundBreite: 1.18,
    mundKurve: 0.95,
    zaehne: true,
    gruebchen: true,
    schweissTropfen: true,
  },
} satisfies Record<string, BenPose>;

export type BenMimikName = keyof typeof benMimik;

/** Voreinstellungen für Lippensynchronisation (Mundformen) */
export const benMundformen = {
  zu: { mundOffen: 0, mundBreite: 1, mundKurve: 0.08 },
  A: { mundOffen: 0.78, mundBreite: 0.98, mundKurve: 0.06 },
  E: { mundOffen: 0.34, mundBreite: 1.22, mundKurve: 0.4, zaehne: true },
  I: { mundOffen: 0.22, mundBreite: 1.16, mundKurve: 0.52, zaehne: true },
  O: { mundOffen: 0.68, mundBreite: 0.58, mundKurve: -0.05 },
  U: { mundOffen: 0.42, mundBreite: 0.45, mundKurve: -0.04 },
  F: { mundOffen: 0.16, mundBreite: 0.94, mundKurve: -0.05, zaehne: true },
} satisfies Record<string, BenPose>;

export type BenFarben = {
  haut: string;
  hautSchatten: string;
  hautTief: string;
  naseWarm: string;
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
  lippe: string;
  mundInnen: string;
  zaehne: string;
  zunge: string;
  schweiss: string;
  ledLicht: string;
};

/**
 * Farbpalette Tag für Ben (abgeleitet aus den lokalen Referenzfotos in Stil B):
 * - Heller, warmer Pfirsich-Hautton mit sportlich-gesunder Wärme an Nase/Wangen
 * - Dunkelbraunes Haar (Espresso/Kastanie, klar unterscheidbar von Erijons Blauschwarz & Lewis' Aschblond)
 * - Haselnuss-/Olivbraune Augen (charakteristisch auf Foto 2)
 */
export const benFarbenTag: BenFarben = {
  haut: "#F4C2A3",
  hautSchatten: "#D59071",
  hautTief: "#B46A50",
  naseWarm: "#DE8E74",
  haare: "#31221B",
  haareSchatten: "#1D1410",
  haareLicht: "#553E32",
  brauen: "#291C16",
  augenWeiss: "#FFF6E6",
  iris: "#7A6A46",
  irisTief: "#433822",
  pupille: "#171311",
  lichtpunkt: "#FFF9EE",
  ink: "#211A1B",
  lippe: "#CE8272",
  mundInnen: "#381921",
  zaehne: "#FFF9EE",
  zunge: "#C9605E",
  schweiss: "#8BE7F0",
  ledLicht: "#60EFD9",
};

/** Farbpalette Nacht (Szene 4 im Labor nach Stil-B-Nacht.png) */
export const benFarbenNacht: BenFarben = {
  haut: "#336A84",
  hautSchatten: "#19304C",
  hautTief: "#101E35",
  naseWarm: "#244D66",
  haare: "#111626",
  haareSchatten: "#070C19",
  haareLicht: "#25324B",
  brauen: "#090F1E",
  augenWeiss: "#B4F7EE",
  iris: "#4D7E78",
  irisTief: "#234242",
  pupille: "#070E1C",
  lichtpunkt: "#D6FFF8",
  ink: "#070F22",
  lippe: "#21465F",
  mundInnen: "#0C1528",
  zaehne: "#C6FAF2",
  zunge: "#33546A",
  schweiss: "#60EFD9",
  ledLicht: "#60EFD9",
};

export type BenKopfProps = {
  pose?: BenPose;
  nacht?: boolean;
};

/**
 * Kopfmodell von Ben in Stil B (Koordinaten kompatibel zu video/src/stile/B.tsx):
 * - Augenlinie y = 0, Augenmitten bei x = ±34
 * - Gesichtsbreite auf Augenhöhe ca. 154 Einheiten (-77 .. +77)
 * - Markant-athletischer, leicht eckig-ovaler Kiefer, breiteres definiertes Kinn bei y ≈ 104
 * - Kurz anliegend geschnittene Seiten + dunkelbrauner, strukturiert nach vorn fallender Pony
 */
export const BenKopf: React.FC<BenKopfProps> = ({ pose, nacht = false }) => {
  const uid = useId().replace(/[^a-zA-Z0-9]/g, "");
  const p = { ...grundPose, ...pose };
  const f = nacht ? benFarbenNacht : benFarbenTag;

  const dx = p.kopfDrehung * 10;
  const offen = Math.max(0, Math.min(1.28, p.augenOffen));
  const mundOffen = Math.max(0, Math.min(1, p.mundOffen));
  const mundBreite = Math.max(0.42, Math.min(1.36, p.mundBreite));
  const mundKurve = Math.max(-1, Math.min(1, p.mundKurve));
  const asym = Math.max(-1, Math.min(1, pose?.mundAsymmetrie ?? 0));
  const irisSkala = Math.max(0.65, Math.min(1.15, pose?.irisSkala ?? 1));

  // Mundgeometrie (inkl. optionaler Asymmetrie für Bens typisches schiefes Grinsen)
  const mw = 24 * mundBreite;
  const eckeLinksY = -mundKurve * 6.8 + asym * 3.8;
  const eckeRechtsY = -mundKurve * 6.8 - asym * 5.2;
  const istOffen = mundOffen >= 0.08;
  const zeigtZaehne =
    pose?.zaehne === true ||
    (pose?.zaehne !== false && istOffen && mundOffen > 0.14 && mundKurve >= -0.1);

  const oberLippeMitteY = -1.8 - mundOffen * 3.4 + mundKurve * 2.8;
  const istAngstMund = mundKurve < -0.5 && istOffen;
  const unterLippeMitteY = istAngstMund
    ? 6.5 + mundOffen * 17
    : 3.5 + mundOffen * 27 + mundKurve * 2.6;
  const mundPfadOffen = istAngstMund
    ? `
      M ${-mw} ${eckeLinksY}
      Q 0 ${oberLippeMitteY - 4} ${mw} ${eckeRechtsY}
      Q ${mw * 0.72} ${unterLippeMitteY + 3} 0 ${unterLippeMitteY - 3}
      Q ${-mw * 0.72} ${unterLippeMitteY + 3} ${-mw} ${eckeLinksY} Z
    `
    : `
      M ${-mw} ${eckeLinksY}
      Q 0 ${oberLippeMitteY} ${mw} ${eckeRechtsY}
      Q ${mw * 0.62} ${unterLippeMitteY} 0 ${unterLippeMitteY}
      Q ${-mw * 0.62} ${unterLippeMitteY} ${-mw} ${eckeLinksY} Z
    `;

  return (
    <g>
      {/* 1. Hinterkopf-Haarsilhouette: sportlich kurz an den Seiten (moderner Taper), leicht breiter oben */}
      <path
        fill={f.haareSchatten}
        d={`
          M ${-76 - dx * 0.14} -2
          L ${-79 - dx * 0.16} -34
          C ${-83 - dx * 0.16} -72 ${-64 - dx * 0.14} -108 ${-24 - dx * 0.1} -118
          L ${28 - dx * 0.1} -118
          C ${66 - dx * 0.14} -106 ${84 - dx * 0.16} -70 ${80 - dx * 0.16} -32
          L ${76 - dx * 0.14} -2
          L ${66 - dx * 0.1} 8
          L ${-66 - dx * 0.1} 8 Z
        `}
      />

      {/* 2. Ohren: nah anliegend, sauber sichtbar durch die kurzen Seiten */}
      {[-1, 1].map((s) => (
        <g key={s} transform={`translate(${-dx * 0.24} 0) scale(${s} 1)`}>
          <path
            fill={s > 0 ? f.hautSchatten : f.haut}
            d="M 72 -5 C 85 -7 89 5 86 19 C 83 29 76 32 69 26 Z"
          />
          <path
            fill={f.hautTief}
            opacity={s > 0 ? 0.5 : 0.4}
            d="M 75 3 C 80 3 81 11 78 19 C 77 22 74 22 73 18 Z"
          />
        </g>
      ))}

      {/* 3. Gesicht: athletisch-langes, markant rechteckig-ovales Gesicht mit kräftigem Kiefer & festem Kinn (wie Fotos 1 & 2) */}
      <path
        fill={f.haut}
        d="
          M -75 -78
          L 75 -78
          L 76 14
          Q 75 44 68 65
          Q 62 82 44 95
          Q 28 106 16 108
          L -16 108
          Q -28 106 -44 95
          Q -62 82 -68 65
          Q -75 44 -76 14 Z
        "
      />

      {/* Flache Stil-B-Schattenzone an rechter Wange & kräftiger Kieferkante */}
      <path
        fill={f.hautSchatten}
        opacity={nacht ? 0.56 : 0.3}
        d="
          M 75 -58
          L 76 14
          Q 75 44 68 65
          Q 62 82 44 95
          Q 28 106 16 108
          L 4 108
          Q 26 98 50 70
          Q 62 44 64 -48 Z
        "
      />

      {/* Nachtlicht-Reflex: schmale Lichtkante am Kiefer wie bei V-1. Nicht bis zum Mund ziehen, sonst wirkt sie wie ein Bart. */}
      {nacht && (
        <path
          fill={f.ledLicht}
          d="
            M -64 74
            L -38 92
            Q 0 104 24 92
            Q 46 82 56 58
            L 75 26
            Q 74.5 47 68 65
            Q 62 82 44 95
            Q 28 106 16 108
            L -16 108
            Q -28 106 -44 95
            Q -57 86 -64 74 Z
          "
        />
      )}

      {/* 4. Luftiger, weicher Pony-Schlagschatten auf der oberen Stirn (lässt Stirn über den Brauen atmen) */}
      <path
        fill={f.hautSchatten}
        opacity={0.36}
        d={`
          M -75 -46
          L ${-52 + dx * 0.28} -35
          L ${-26 + dx * 0.28} -44
          L ${-4 + dx * 0.28} -33
          L ${22 + dx * 0.28} -43
          L ${46 + dx * 0.28} -34
          L 75 -44
          L 75 -78
          L -75 -78 Z
        `}
      />

      {/* 5. Augen + Brauen + Nase + Mund */}
      <g transform={`translate(${dx * 0.55} 0)`}>
        {[-1, 1].map((s) => {
          const istLinks = s < 0;
          const eyeId = `benEye${uid}_${s > 0 ? "r" : "l"}`;
          const irisX = s * p.blickX * 7.5;
          const irisY = p.blickY * 2.4 - 0.2;
          // Fokussierte, athletische Mandelaugen (leicht tiefer unter geraden Brauen)
          const augePfad = "M -21 2.5 Q -5 -13.5 19 -3.5 Q 13 11.5 -21 2.5 Z";

          const bHoehe = istLinks
            ? (pose?.braueLinksHoehe ?? p.brauenHoehe)
            : (pose?.braueRechtsHoehe ?? p.brauenHoehe);
          const bWinkel = istLinks
            ? (pose?.braueLinksWinkel ?? p.brauenWinkel)
            : (pose?.braueRechtsWinkel ?? p.brauenWinkel);

          return (
            <g key={s} transform={`scale(${s} 1)`}>
              {/* Augenhöhlenschatten unter der Braue */}
              <path
                fill={f.hautSchatten}
                opacity={0.38}
                d="M 13 -15 L 57 -12 L 53 -1 L 15 -3 Z"
              />

              {offen < 0.2 ? (
                /* Blinzel-Linie exakt 4 SVG-Einheiten stark (stil.md) */
                <path
                  d="M 15 2 Q 35 8 54 1"
                  fill="none"
                  stroke={f.ink}
                  strokeWidth="4"
                  strokeLinecap="round"
                />
              ) : (
                <g transform={`translate(34 0) scale(1 ${offen})`}>
                  <clipPath id={eyeId}>
                    <path d={augePfad} />
                  </clipPath>
                  <path fill={f.augenWeiss} d={augePfad} />
                  <g clipPath={`url(#${eyeId})`}>
                    {/* Haselnuss-/Olivbraune Iris (wie auf Foto 2) */}
                    <circle cx={irisX} cy={irisY} r={8.0 * irisSkala} fill={f.irisTief} />
                    <circle cx={irisX} cy={irisY + 0.3} r={6.4 * irisSkala} fill={f.iris} />
                    <circle cx={irisX} cy={irisY} r={3.4 * irisSkala} fill={f.pupille} />
                    {/* Klarer Lichtpunkt */}
                    <circle
                      cx={irisX + (s > 0 ? 2.2 : -2.2)}
                      cy={irisY - 2.1}
                      r={1.9}
                      fill={f.lichtpunkt}
                    />
                    {/* Dezenter Oberlidschatten */}
                    <path
                      fill={f.ink}
                      opacity={0.22}
                      d="M -24 -15 L 24 -15 L 24 -6 Q -2 -10 -24 -5 Z"
                    />
                  </g>
                  {/* Klare, gefüllte Oberlid-Kante */}
                  <path
                    fill={f.ink}
                    d="M -22 2.5 Q -5 -15 20 -3.5 L 18.5 -0.8 Q -5 -10.5 -20 3.2 Z"
                  />
                </g>
              )}

              {/* Gerade, markante, dunkelbraune Brauen */}
              <path
                fill={f.brauen}
                transform={`translate(34 ${-17.5 - bHoehe * 9.5}) rotate(${bWinkel * 24})`}
                d="M -23 -2.5 L 14 -5.5 L 26 1.5 L 22 5.2 L -21 4.8 Z"
              />
            </g>
          );
        })}

        {/* Nase: gerade, markant geformte Stil-B-Schattenfläche + dezente warme Nasenspitze */}
        <path fill={f.naseWarm} opacity={nacht ? 0.32 : 0.42} d="M 3 6 L -10 34 L 11 34 Z" />
        <path fill={f.hautSchatten} d="M 3 5 L -9 34 L 10 34 Z" />
        <path fill={f.hautTief} opacity={0.46} d="M -9 34 L 10 34 L 5 39 L -5 39 Z" />

        {/* Mund (Lippensynchronisation + ausdrucksstarke Mimik + optionales Grübchen) */}
        <g transform="translate(0 62)">
          {/* Unterlippen-Schatten */}
          <path
            fill={f.hautSchatten}
            d={`M ${-mw * 0.56} ${istOffen ? unterLippeMitteY + 4 : 7 + mundKurve * 1.4} H ${mw * 0.56} Q 0 ${istOffen ? unterLippeMitteY + 13 : 16 + mundKurve * 1.4} ${-mw * 0.56} ${istOffen ? unterLippeMitteY + 4 : 7 + mundKurve * 1.4} Z`}
          />

          {!istOffen ? (
            <>
              {/* Oberlippen-Tonfläche */}
              <path
                fill={f.lippe}
                opacity={0.78}
                d={`M ${-mw * 0.86} ${eckeLinksY} Q 0 ${-4.5 + mundKurve * 1.8} ${mw * 0.86} ${eckeRechtsY} Q 0 ${1.4 + mundKurve * 1.8} ${-mw * 0.86} ${eckeLinksY} Z`}
              />
              {/* Unterlippen-Tonfläche */}
              <path
                fill={f.lippe}
                opacity={0.62}
                d={`M ${-mw * 0.72} ${eckeLinksY + 1} Q 0 ${8.2 + mundKurve * 1.5} ${mw * 0.72} ${eckeRechtsY + 1} Q 0 ${2.2 + mundKurve * 2.2} ${-mw * 0.72} ${eckeLinksY + 1} Z`}
              />
              {/* Mundspalte */}
              <path
                fill={f.ink}
                d={`M ${-mw} ${eckeLinksY} Q 0 ${-1.4 + mundKurve * 3.6} ${mw} ${eckeRechtsY} Q 0 ${3.4 + mundKurve * 3.8} ${-mw} ${eckeLinksY} Z`}
              />
            </>
          ) : (
            <>
              <clipPath id={`benMund${uid}`}>
                <path d={mundPfadOffen} />
              </clipPath>
              <path fill={f.mundInnen} d={mundPfadOffen} />
              <g clipPath={`url(#benMund${uid})`}>
                {zeigtZaehne && (
                  <path
                    fill={f.zaehne}
                    d={`M ${-mw * 0.86} ${oberLippeMitteY - 4} H ${mw * 0.86} L ${mw * 0.76} ${oberLippeMitteY + 6.8 + mundOffen * 2.2} Q 0 ${oberLippeMitteY + 8.6 + mundOffen * 2.2} ${-mw * 0.76} ${oberLippeMitteY + 6.8 + mundOffen * 2.2} Z`}
                  />
                )}
                {mundOffen > 0.34 && (
                  <ellipse
                    cx={0}
                    cy={unterLippeMitteY + 2}
                    rx={mw * 0.56}
                    ry={8.6}
                    fill={f.zunge}
                  />
                )}
              </g>
            </>
          )}

          {/* Markantes Wangengrübchen (wie auf Foto 1 beim selbstbewussten/arroganten Grinsen) */}
          {pose?.gruebchen && (
            <>
              <path
                fill={f.hautSchatten}
                opacity={0.78}
                d={`M ${mw + 7} ${eckeRechtsY - 5} Q ${mw + 12} ${eckeRechtsY + 1} ${mw + 6} ${eckeRechtsY + 7} Q ${mw + 8.5} ${eckeRechtsY + 1} ${mw + 7} ${eckeRechtsY - 5} Z`}
              />
              {Math.abs(asym) < 0.35 && (
                <path
                  fill={f.hautSchatten}
                  opacity={0.55}
                  d={`M ${-mw - 7} ${eckeLinksY - 4} Q ${-mw - 11} ${eckeLinksY + 1} ${-mw - 6} ${eckeLinksY + 6} Q ${-mw - 8} ${eckeLinksY + 1} ${-mw - 7} ${eckeLinksY - 4} Z`}
                />
              )}
            </>
          )}
        </g>

        {/* Optionaler Schweißtropfen an der Schläfe (Stil B, einfarbig – für Panik / Shot 1.11) */}
        {pose?.schweissTropfen && (
          <path
            fill={f.schweiss}
            transform={`translate(${-4 * (pose.schweissWeg ?? 0)} ${62 * (pose.schweissWeg ?? 0)})`}
            opacity={pose.schweissWeg === undefined ? 1 : Math.min(1, pose.schweissWeg * 10, (1 - pose.schweissWeg) * 8)}
            d="M 59 -28 C 64 -17 67 -10 64 -4 C 61 1 54 1 52 -4 C 50 -10 54 -17 59 -28 Z"
          />
        )}
      </g>

      {/* 6. Vorderes Haar: strukturierter, locker-welliger French Crop (Fotos 1–3, nicht haubenartig!) */}
      <g transform={`translate(${dx * 0.22} 0)`}>
        {/* Dezenter Tiefen-Layer an Schläfen & zwischen den lockeren Stirnsträhnen */}
        <path
          fill={f.haareSchatten}
          d="
            M -75 -6
            L -78 -34
            L -80 -64
            C -74 -96 -46 -116 -4 -120
            C 38 -122 68 -100 78 -66
            L 78 -34
            L 75 -6
            L 70 -36
            L 56 -40
            L 40 -48
            L 20 -38
            L -2 -48
            L -24 -36
            L -46 -46
            L -68 -36 Z
          "
        />

        {/* Haupt-Haarmasse: eng getaperte Seiten + locker-texturierte Oberkopf-Wellen + asymmetrische geschwungene Ponylocken */}
        <path
          fill={f.haare}
          d="
            M -75 -6
            L -77 -26
            L -84 -52
            C -88 -68 -84 -86 -74 -96
            L -78 -102
            C -66 -116 -46 -122 -28 -120
            C -18 -132 4 -134 20 -124
            C 34 -134 52 -128 60 -114
            C 74 -112 84 -96 86 -78
            C 90 -64 87 -46 80 -32
            L 77 -24
            L 75 -6
            L 70 -36
            C 66 -32 61 -30 56 -31
            C 60 -42 56 -56 48 -64
            C 44 -48 36 -36 25 -32
            C 28 -46 24 -60 15 -68
            C 9 -50 -2 -37 -14 -33
            C -10 -46 -14 -60 -23 -66
            C -30 -50 -39 -38 -51 -35
            C -47 -48 -51 -58 -58 -64
            C -62 -52 -67 -44 -71 -40 Z
          "
        />

        {/* Zwei markante, locker nach vorn-rechts/links geschwungene Ponylocken (typisch wie auf Fotos 1 & 2) */}
        <path
          fill={f.haare}
          d="M 18 -64 C 24 -44 16 -30 6 -28 C 12 -40 12 -52 6 -62 Z"
        />
        <path
          fill={f.haare}
          d="M 46 -64 C 54 -46 47 -32 37 -30 C 43 -42 42 -54 36 -62 Z"
        />
        <path
          fill={f.haare}
          d="M -26 -64 C -20 -46 -27 -33 -37 -32 C -31 -42 -32 -53 -38 -60 Z"
        />

        {/* Kleiner wuscheliger Wirbel-Akzent oben rechts (wie auf Foto 2) */}
        <path
          fill={f.haare}
          d="M 32 -124 C 44 -138 56 -134 58 -120 C 50 -122 40 -120 34 -116 Z"
        />

        {/* Stil-B-Lichtflächen im texturierten dunkelbraunen Deckhaar */}
        <path
          fill={f.haareLicht}
          d="
            M -60 -86
            C -46 -110 -12 -120 24 -114
            C 46 -110 60 -98 66 -82
            C 50 -96 26 -102 0 -100
            C -24 -98 -40 -90 -50 -78 Z
          "
        />
        <path
          fill={f.haareLicht}
          d="
            M -38 -68
            C -22 -82 2 -86 24 -78
            C 40 -72 52 -62 58 -52
            C 44 -60 28 -62 14 -52
            C 2 -64 -14 -64 -26 -48
            C -30 -56 -34 -62 -38 -68 Z
          "
        />
      </g>
    </g>
  );
};

// --- Vollkörper-Komponente in Stil B ---

const ARM_OBEN = 165;
const ARM_UNTEN = 150;

const BenArm: React.FC<{
  outfit: BenOutfit;
  seite: "links" | "rechts";
  schulter: number;
  ellbogen: number;
  f: BenFarben;
  nacht: boolean;
}> = ({ outfit, seite, schulter, ellbogen, f, nacht }) => {
  const mitBlazer = outfit === "blazer";
  const hemd = nacht ? "#4A7D94" : "#FAF7EE";
  const hemdSchatten = nacht ? "#2B536A" : "#D9E0E6";
  const hemdManschette = nacht ? "#6AA0B5" : "#FFFFFF";
  const sign = seite === "links" ? 1 : -1;

  return (
    <g transform={`scale(${sign} 1) rotate(${schulter})`}>
      {/* Oberarm */}
      {mitBlazer ? (
        <VictorBlazerAermelOben oberarmLaenge={ARM_OBEN} nacht={nacht} />
      ) : (
        <g>
          <circle cx={0} cy={4} r={28} fill={hemd} />
          <path
            fill={hemd}
            d={`M -28 4 L 28 4 L 24 ${ARM_OBEN} L -24 ${ARM_OBEN} Z`}
          />
          <path
            fill={hemdSchatten}
            d={`M 10 4 L 28 4 L 24 ${ARM_OBEN} L 11 ${ARM_OBEN} Z`}
          />
        </g>
      )}

      {/* Unterarm + Hand */}
      <g transform={`translate(0 ${ARM_OBEN}) rotate(${ellbogen})`}>
        {mitBlazer ? (
          <VictorBlazerAermelUnten
            unterarmLaenge={ARM_UNTEN}
            nacht={nacht}
            mitManschette
          />
        ) : (
          <g>
            <circle cx={0} cy={0} r={23.5} fill={hemd} />
            <path
              fill={hemd}
              d={`M -23.5 0 L 23.5 0 L 18.5 ${ARM_UNTEN - 18} L -18.5 ${ARM_UNTEN - 18} Z`}
            />
            <path
              fill={hemdSchatten}
              d={`M 8 0 L 23.5 0 L 18.5 ${ARM_UNTEN - 18} L 7 ${ARM_UNTEN - 18} Z`}
            />
            {/* Geknöpfte Hemdmanschette */}
            <rect
              x={-18.5}
              y={ARM_UNTEN - 22}
              width={37}
              height={20}
              rx={3}
              fill={hemdManschette}
            />
            <rect
              x={6}
              y={ARM_UNTEN - 22}
              width={12.5}
              height={20}
              rx={2}
              fill={hemdSchatten}
            />
            <circle cx={-10} cy={ARM_UNTEN - 12} r={2.4} fill={nacht ? "#1A374C" : "#9AA9B6"} />
          </g>
        )}

        {/* Hand (kräftig-athletisch in Stil B) */}
        <g transform={`translate(0 ${ARM_UNTEN - 2})`}>
          <path
            fill={f.haut}
            d="M -15 0 L 15 0 C 19 14 18 35 8 45 C 0 51 -10 49 -16 39 C -20 26 -18 12 -15 0 Z"
          />
          <path
            fill={f.hautSchatten}
            d="M 4 0 L 15 0 C 18 14 17 33 8 45 L 2 45 C 8 31 9 14 4 0 Z"
          />
          <path
            fill={f.haut}
            d="M 11 6 C 23 10 25 22 18 31 C 12 28 10 20 8 14 Z"
          />
        </g>
      </g>
    </g>
  );
};

export type BenProps = {
  sitzend?: boolean;
  /** "blazer" (Szene 1, 2, 4 Anfang) oder "hemd" (Szene 4 ohne Blazer ab Shot 4.33) */
  outfit?: BenOutfit;
  pose?: BenPose;
  /** Einstecktuch im Blazer (Standard true) */
  mitEinstecktuch?: boolean;
  nacht?: boolean;
  ausschnitt?: "ganz" | "oberkoerper" | "kopf";
  style?: React.CSSProperties;
};

const VIEWBOX: Record<NonNullable<BenProps["ausschnitt"]>, string> = {
  ganz: "-255 -1055 510 1080",
  oberkoerper: "-230 -1045 460 595",
  kopf: "-129 -1023 258 292",
};

/**
 * Vollständige, animierbare Ben-Figur (Victor) im verbindlichen Stil B (Flächengrafik).
 * Koordinaten: Fußmitte = (0, 0), y nach oben negativ.
 */
export const Ben: React.FC<BenProps> = ({
  sitzend = false,
  outfit = "blazer",
  pose,
  mitEinstecktuch = true,
  nacht = false,
  ausschnitt = "ganz",
  style,
}) => {
  const p = { ...grundPose, ...pose };
  const f = nacht ? benFarbenNacht : benFarbenTag;
  const mitBlazer = outfit === "blazer";
  // Sitzend liegt die Hüfte 24 Einheiten tiefer (Oberkörper sinkt in das Sitzpolster)
  const hebung = (sitzend ? 24 : 0) - p.atem * 4;

  // Hemd-, Hosen- & Schuhfarben (Tag / Nacht)
  const hemd = nacht ? "#4A7D94" : "#FAF7EE";
  const hemdSchatten = nacht ? "#2B536A" : "#D9E0E6";
  const hemdKragen = nacht ? "#6EA7BD" : "#FFFFFF";
  const hose = nacht ? "#121C2E" : "#263042";
  const hoseSchatten = nacht ? "#0A111F" : "#1A2230";
  const guertel = nacht ? "#080E1A" : "#171D28";
  const schnalle = nacht ? "#5D7F94" : "#B0BEC9";
  const schuh = nacht ? "#070D19" : "#121824";
  const schuhSohle = nacht ? "#142033" : "#252E3E";

  return (
    <svg
      viewBox={VIEWBOX[ausschnitt]}
      style={{ overflow: "visible", ...style }}
      xmlns="http://www.w3.org/2000/svg"
    >
      {/* 1. Beine & elegante dunkle Schuhe */}
      <g>
        {sitzend ? [-1,1].map(s => (
          <g key={s} transform={`scale(${s} 1)`}>
            <path fill={hose} d="M-2 -424H88L112 -369L79 -35H17L26 -327L-2 -349Z"/>
            <path fill={hoseSchatten} d="M-2 -349H84L43 -314L18 -38L26 -327Z"/>
            <path fill="#23314a" d="M19 -367L82 -394L98 -359H23Z"/>
          </g>
        )) : <>
        {/* Linkes Bein (Lichtseite) */}
        <polygon
          points="-82,-448 2,-448 0,-360 -8,-340 -16,-34 -71,-34 -80,-328"
          fill={hose}
        />
        {/* Rechtes Bein */}
        <polygon
          points="-2,-448 82,-448 80,-328 71,-34 16,-34 8,-340 0,-360"
          fill={hose}
        />
        {/* Flache Schatten innerhalb der Hosenbeine */}
        <polygon points="48,-448 82,-448 80,-328 71,-34 48,-34" fill={hoseSchatten} />
        <polygon points="-16,-34 -26,-34 -18,-344 -8,-340" fill={hoseSchatten} opacity={0.55} />
        <polygon points="16,-34 26,-34 18,-344 8,-340" fill={hoseSchatten} opacity={0.55} />

        </>}
        {/* Elegante dunkle Business-Schuhe */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`scale(${s} 1)`}>
            <path fill={schuh} d="M 15 -38 L 72 -38 L 102 -13 L 102 0 L 13 0 Z" />
            <rect x={13} y={-8} width={89} height={8} rx={2} fill={schuhSohle} />
          </g>
        ))}
      </g>

      {/* 2. Athletischer Oberkörper (breite Schultern) + wiederverwendbarer Blazer + Arme + Kopf */}
      <g transform={`translate(0 ${hebung}) rotate(${p.koerperNeigung} 0 -445)`}>
        {/* Basis-Hemd (sichtbar im V-Ausschnitt unter dem Blazer UND allein in Szene 4) */}
        <g>
          <path
            fill={hemd}
            d="M -44 -741 L 44 -741 L 114 -722 Q 130 -715 128 -691 L 92 -436 L -92 -436 L -128 -691 Q -130 -715 -114 -722 Z"
          />
          <path
            fill={hemdSchatten}
            d="M 68 -733 L 114 -722 Q 130 -715 128 -691 L 92 -436 L 58 -436 Z"
          />

          {/* Knopfleiste & dezente Hemdknöpfe */}
          <rect x={-7} y={-715} width={14} height={267} fill={hemdSchatten} opacity={0.5} />
          {[-649, -592, -535, -481].map((cy) => (
            <circle key={cy} cx={0} cy={cy} r={3.4} fill={nacht ? "#23475C" : "#9AA9B6"} />
          ))}

          {/* Dezente Brusttasche (sichtbar wenn Blazer ausgezogen) */}
          {!mitBlazer && (
            <polygon
              points="32,-637 78,-637 76,-578 55,-568 34,-578"
              fill={hemdSchatten}
              opacity={0.55}
            />
          )}

          {/* Offener Business-Hemdkragen (Start-up-Gründer ohne Krawatte) */}
          <polygon points="-44,-741 44,-741 0,-672" fill={hemdKragen} />
          <polygon points="-44,-741 -10,-696 -30,-670 -62,-713" fill={hemdKragen} />
          <polygon points="44,-741 10,-696 30,-670 62,-713" fill={hemdKragen} />

          {/* Gürtel (sichtbar bei Hemd-Variante in Szene 4) */}
          <rect x={-92} y={-458} width={184} height={22} fill={guertel} />
          <rect x={-16} y={-456} width={32} height={18} rx={3} fill={schnalle} />
        </g>

        {/* Wiederverwendbarer dunkler Blazer (kann identisch auch von V-1 getragen werden) */}
        {mitBlazer && (
          <VictorBlazerTorso
            nacht={nacht}
            mitEinstecktuch={mitEinstecktuch}
          />
        )}

        {/* Bewegliche Arme (Schulter- & Ellbogengelenke separat animierbar) */}
        <g transform="translate(-114 -696)">
          <BenArm
            outfit={outfit}
            seite="links"
            schulter={p.armLinksSchulter}
            ellbogen={p.armLinksEllbogen}
            f={f}
            nacht={nacht}
          />
        </g>
        <g transform="translate(114 -696)">
          <BenArm
            outfit={outfit}
            seite="rechts"
            schulter={p.armRechtsSchulter}
            ellbogen={p.armRechtsEllbogen}
            f={f}
            nacht={nacht}
          />
        </g>

        {/* Kräftig-athletischer Hals & Kopf */}
        <g transform={`rotate(${p.kopfNeigung} 0 -739)`}>
          <path
            fill={f.haut}
            d="M -36 -809 L 36 -809 L 43 -737 Q 0 -709 -43 -737 Z"
          />
          {/* Kantiger Kinn-Schlagschatten auf dem Hals (wie Stil-B-Kopf.png) */}
          <polygon
            fill={f.hautSchatten}
            points="-37,-801 37,-801 40,-765 -6,-742 -40,-763"
          />
          <polygon
            fill={f.hautTief}
            opacity={0.4}
            points="-37,-801 37,-801 30,-781 -8,-763 -38,-781"
          />

          {/* Kopf-Körper-Verhältnis wie stilB/ (Kopfskala 0,74 bei Höhe 778 ≙ 0,95 bei 998) */}
          <g transform="translate(0 -867) scale(0.95)">
            <BenKopf pose={pose} nacht={nacht} />
          </g>
        </g>
      </g>
    </svg>
  );
};

export { blazerReversGesteArme };
