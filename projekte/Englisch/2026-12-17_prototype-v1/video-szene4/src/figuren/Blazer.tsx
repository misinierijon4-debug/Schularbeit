import React from "react";

/**
 * Wiederverwendbarer dunkler Blazer (Victors Blazer) in Stil B (Flächengrafik).
 *
 * Wird im Kurzfilm „Prototype V-1“ von Victor (Ben) in Szene 1, 2 und 4 (bis Shot 4.33)
 * getragen und ab Shot 4.34 von V-1 (Erijon) übernommen.
 *
 * Stilvorgaben (entwuerfe/stile/stil.md):
 * - Keine Außenkonturen (strokeWidth = 0), nur geschlossene einfarbige Flächen.
 * - Schatten und Revers als klare geometrische Flächen ohne Verläufe.
 * - Koordinatensystem identisch zu den Vollkörper-Figuren (Fußmitte = 0, 0;
 *   Schulterlinie ≈ y -694 bis -656; Hüfte ≈ y -430).
 */

export type BlazerFarben = {
  stoff: string;
  stoffSchatten: string;
  stoffTief: string;
  revers: string;
  reversSchatten: string;
  knopf: string;
  einstecktuch: string;
  manschette: string;
  manschetteSchatten: string;
};

export const blazerFarbenTag: BlazerFarben = {
  stoff: "#173A4F",
  stoffSchatten: "#0F2737",
  stoffTief: "#0A1A26",
  revers: "#295A75",
  reversSchatten: "#1D445A",
  knopf: "#0B1622",
  einstecktuch: "#EBF4F4",
  manschette: "#FAF6EB",
  manschetteSchatten: "#D9DFE4",
};

export const blazerFarbenNacht: BlazerFarben = {
  stoff: "#0F2338",
  stoffSchatten: "#081424",
  stoffTief: "#050C17",
  revers: "#1B3C57",
  reversSchatten: "#122B42",
  knopf: "#040A12",
  einstecktuch: "#7BC9CC",
  manschette: "#6BA8B8",
  manschetteSchatten: "#3A6B7D",
};

export type BlazerTorsoProps = {
  /** Nachtbeleuchtung (Szene 4) */
  nacht?: boolean;
  /** Optionale horizontale Skalierung für unterschiedliche Schulterbreiten (Standard 1 = Ben; z. B. 0.94 für V-1) */
  skalaX?: number;
  /** Optionale vertikale Skalierung (Standard 1) */
  skalaY?: number;
  /** Einstecktuch zeigen (Standard true – betont Victors Eitelkeit) */
  mitEinstecktuch?: boolean;
  /** Optionale benutzerdefinierte Farbpalette */
  farben?: BlazerFarben;
};

/**
 * Torso-Teil des dunklen Blazers (wird über dem Hemd / Shirt einer Figur gerendert).
 * Zeigt ein klares offenes V vorne, strukturierte Schultern, spitzes Revers,
 * Brusttasche mit Einstecktuch, Seitentaschen und Schließknopf.
 */
export const VictorBlazerTorso: React.FC<BlazerTorsoProps> = ({
  nacht = false,
  skalaX = 1,
  skalaY = 1,
  mitEinstecktuch = true,
  farben,
}) => {
  const c = farben ?? (nacht ? blazerFarbenNacht : blazerFarbenTag);

  return (
    <g transform={`scale(${skalaX} ${skalaY})`}>
      {/* Linke Blazer-Hälfte (Lichtseite, sauberer Cutaway-Saum unten) */}
      <path
        fill={c.stoff}
        d="
          M -43 -696
          L -116 -678
          Q -134 -672 -132 -650
          L -98 -414
          L -18 -414
          L -3 -444
          L -3 -536
          L -42 -696 Z
        "
      />

      {/* Rechte Blazer-Hälfte */}
      <path
        fill={c.stoff}
        d="
          M 43 -696
          L 116 -678
          Q 134 -672 132 -650
          L 98 -414
          L 18 -414
          L 3 -444
          L 3 -536
          L 42 -696 Z
        "
      />

      {/* Geschlossener Überlappungsbereich in der Mitte (taillierter 1-Knopf-Sitz) */}
      <polygon points="-14,-538 14,-538 8,-444 -8,-444" fill={c.stoff} />

      {/* Flache Stil-B-Schattenseite rechts */}
      <path
        fill={c.stoffSchatten}
        d="
          M 68 -689
          L 116 -678
          Q 134 -672 132 -650
          L 98 -414
          L 58 -414 Z
        "
      />

      {/* Feine Kante der Knopfleiste / Vorderkante */}
      <polygon points="-2,-540 4,-540 4,-444 -2,-444" fill={c.stoffSchatten} />

      {/* Linkes Revers (markantes Notched Lapel in Stil B) */}
      <polygon
        points="-43,-698 -68,-688 -77,-632 -55,-622 -70,-609 -2,-536 -43,-696"
        fill={c.revers}
      />
      {/* Rechtes Revers (etwas dunkler auf der Schattenseite) */}
      <polygon
        points="43,-698 68,-688 77,-632 55,-622 70,-609 2,-536 43,-696"
        fill={c.reversSchatten}
      />

      {/* Innerer Schatten unter dem Revers-Ausschnitt (V-Tiefe) */}
      <polygon points="-45,-696 -39,-696 0,-536 -6,-536" fill={c.stoffTief} opacity={0.45} />
      <polygon points="45,-696 39,-696 0,-536 6,-536" fill={c.stoffTief} opacity={0.55} />

      {/* Brusttasche (rechts im Bild = linke Brustseite des Trägers) + Einstecktuch */}
      {mitEinstecktuch && (
        <polygon points="34,-614 48,-626 62,-616 70,-622 74,-614" fill={c.einstecktuch} />
      )}
      <polygon points="32,-614 78,-614 76,-605 34,-605" fill={c.stoffTief} />

      {/* Seitliche Pattentaschen */}
      <polygon points="-86,-498 -38,-492 -40,-480 -88,-486" fill={c.stoffSchatten} />
      <polygon points="86,-498 38,-492 40,-480 88,-486" fill={c.stoffTief} />

      {/* Schließknopf */}
      <circle cx={0} cy={-516} r={6} fill={c.knopf} />
      <circle cx={-1.5} cy={-517.5} r={1.8} fill={c.revers} />
    </g>
  );
};

export type BlazerAermelProps = {
  /** Länge des Oberarms (Standard 138) */
  oberarmLaenge?: number;
  /** Länge des Unterarms (Standard 130) */
  unterarmLaenge?: number;
  /** Nachtbeleuchtung (Szene 4) */
  nacht?: boolean;
  /** Zeigt weiße Hemdmanschette am Handgelenk (Standard true) */
  mitManschette?: boolean;
  /** Optionale benutzerdefinierte Farbpalette */
  farben?: BlazerFarben;
};

/**
 * Oberarm-Ärmel des wiederverwendbaren Blazers (lokal: Schultergelenk = 0,0, Arm zeigt nach +y).
 */
export const VictorBlazerAermelOben: React.FC<BlazerAermelProps> = ({
  oberarmLaenge = 138,
  nacht = false,
  farben,
}) => {
  const c = farben ?? (nacht ? blazerFarbenNacht : blazerFarbenTag);
  return (
    <g>
      {/* Strukturierte Blazer-Schulterkappe */}
      <circle cx={0} cy={4} r={30} fill={c.stoff} />
      <path
        fill={c.stoff}
        d={`M -30 4 L 30 4 L 26 ${oberarmLaenge} L -25 ${oberarmLaenge} Z`}
      />
      <path
        fill={c.stoffSchatten}
        d={`M 10 4 L 30 4 L 26 ${oberarmLaenge} L 11 ${oberarmLaenge} Z`}
      />
    </g>
  );
};

/**
 * Unterarm-Ärmel des wiederverwendbaren Blazers inkl. weißer Hemdmanschette
 * (lokal: Ellbogengelenk = 0,0, Unterarm zeigt nach +y).
 */
export const VictorBlazerAermelUnten: React.FC<BlazerAermelProps> = ({
  unterarmLaenge = 130,
  nacht = false,
  mitManschette = true,
  farben,
}) => {
  const c = farben ?? (nacht ? blazerFarbenNacht : blazerFarbenTag);
  const aermelEnde = mitManschette ? unterarmLaenge - 15 : unterarmLaenge - 6;

  return (
    <g>
      <circle cx={0} cy={0} r={25} fill={c.stoff} />
      <path
        fill={c.stoff}
        d={`M -25 0 L 25 0 L 19.5 ${aermelEnde} L -19.5 ${aermelEnde} Z`}
      />
      <path
        fill={c.stoffSchatten}
        d={`M 9 0 L 25 0 L 19.5 ${aermelEnde} L 7 ${aermelEnde} Z`}
      />
      {/* Zwei kleine Ärmelknöpfe als edles Blazer-Detail */}
      <circle cx={-12} cy={aermelEnde - 18} r={2.6} fill={c.knopf} />
      <circle cx={-12} cy={aermelEnde - 9} r={2.6} fill={c.knopf} />
      {/* Weiße Hemdmanschette am Handgelenk */}
      {mitManschette && (
        <>
          <rect
            x={-16.5}
            y={aermelEnde}
            width={33}
            height={14}
            rx={2}
            fill={c.manschette}
          />
          <rect
            x={5}
            y={aermelEnde}
            width={11.5}
            height={14}
            rx={2}
            fill={c.manschetteSchatten}
          />
        </>
      )}
    </g>
  );
};

/**
 * Wiederverwendbare Arm-Pose für das ikonische Revers-Glätten
 * (Victor in Shot 1.01 & 4.03, gespiegelt von V-1 in Shot 4.34).
 */
export const blazerReversGesteArme = {
  armLinksSchulter: 28,
  armLinksEllbogen: -136,
  armRechtsSchulter: 28,
  armRechtsEllbogen: -136,
} as const;
