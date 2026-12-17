// Gemeinsame Bauteile für die Figuren in Stil B (Haarumrisse, Arme).
import React from "react";

export type P = [number, number];

/**
 * Zotteliger Haarumriss: Die Punkte wechseln zwischen Kerbe (gerade Indizes) und Spitze
 * (ungerade). Jede Kante wird leicht gebogen, dadurch entstehen geschwungene Strähnen.
 * Umlauf im Uhrzeigersinn (auf dem Bildschirm).
 */
export function zotteln(punkte: P[], schwung = 0.22): string {
  let d = `M${punkte[0][0]} ${punkte[0][1]}`;
  for (let i = 0; i < punkte.length; i++) {
    const [ax, ay] = punkte[i];
    const [bx, by] = punkte[(i + 1) % punkte.length];
    const dx = bx - ax;
    const dy = by - ay;
    const n = Math.hypot(dx, dy) || 1;
    // Normale zeigt bei Umlauf im Uhrzeigersinn ins Haar hinein; negativ = nach außen gewölbt
    const k = (i % 2 === 0 ? -schwung : schwung * 0.5) * n;
    const cx = (ax + bx) / 2 + (-dy / n) * k;
    const cy = (ay + by) / 2 + (dx / n) * k;
    d += `Q${cx.toFixed(1)} ${cy.toFixed(1)} ${bx} ${by}`;
  }
  return d + "Z";
}

/**
 * Lockiger Umriss: jede Kante zwischen zwei Punkten wird zu einem runden Bogen nach außen
 * (Wölbung = dritter Wert, Anteil der Kantenlänge; negativ wölbt nach innen).
 * Umlauf im Uhrzeigersinn.
 */
export function locken(punkte: [number, number, number?][], woelbung = 0.3): string {
  let d = `M${punkte[0][0]} ${punkte[0][1]}`;
  for (let i = 0; i < punkte.length; i++) {
    const [ax, ay, w] = punkte[i];
    const [bx, by] = punkte[(i + 1) % punkte.length];
    const dx = bx - ax;
    const dy = by - ay;
    const n = Math.hypot(dx, dy) || 1;
    const k = -(w ?? woelbung) * n;
    const cx = (ax + bx) / 2 + (-dy / n) * k;
    const cy = (ay + by) / 2 + (dx / n) * k;
    d += `Q${cx.toFixed(1)} ${cy.toFixed(1)} ${bx} ${by}`;
  }
  return d + "Z";
}

export type ArmMasse = {
  /** Schulterpunkt (Abstand zur Mitte, Höhe über den Füßen als negative Zahl) */
  x: number;
  y: number;
  oberarm: number;
  unterarm: number;
  dicke: number;
};

export const armStandard: ArmMasse = { x: 78, y: -538, oberarm: 128, unterarm: 116, dicke: 46 };

/** Arm mit Ellbogen und Hand. seite 1 = rechts im Bild, -1 = links im Bild. */
export function Arm({
  seite,
  schulter,
  ellbogen,
  farbe,
  haut,
  manschette,
  kopfHand,
  hand,
  masse = armStandard,
  kurzarm,
  falte,
}: {
  seite: 1 | -1;
  schulter: number;
  ellbogen: number;
  farbe: string;
  haut: string;
  manschette?: string;
  hand?: React.ReactNode;
  kopfHand?: React.ReactNode;
  masse?: ArmMasse;
  /** Länge des kurzen Ärmels am Oberarm; dann sind Rest-Oberarm und Unterarm Haut */
  kurzarm?: number;
  /** Schattenfläche unter dem Ärmel, wenn der Arm vor dem eigenen Shirt liegt */
  falte?: { farbe: string; staerke: number };
}) {
  const { x, y, oberarm, unterarm, dicke } = masse;
  const unterDicke = dicke - 6;
  return (
    <g transform={`scale(${seite} 1) translate(${x} ${y}) rotate(${-schulter})`}>
      {kurzarm !== undefined ? (
        <>
          <path d={`M${(2 * kurzarm) / oberarm} ${kurzarm / 2}L4 ${oberarm}`} stroke={haut} strokeWidth={unterDicke} strokeLinecap="round" />
          {falte && falte.staerke > 0 && (
            <path
              d={`M${dicke / 2 - 8} -14Q${dicke / 2 + 1 + 13 * falte.staerke} ${kurzarm * 0.3} ${dicke / 2 + 1 + 9 * falte.staerke} ${kurzarm}H${dicke / 2 - 8}Z`}
              fill={falte.farbe}
            />
          )}
          <circle r={dicke / 2 + 1} fill={farbe} />
          <path d={`M0 0L${(4 * kurzarm) / oberarm} ${kurzarm}`} stroke={farbe} strokeWidth={dicke + 2} />
        </>
      ) : (
        <path d={`M0 0L4 ${oberarm}`} stroke={farbe} strokeWidth={dicke} strokeLinecap="round" />
      )}
      <g transform={`translate(4 ${oberarm}) rotate(${-ellbogen})`}>
        <path
          d={`M0 0L0 ${unterarm}`}
          stroke={kurzarm !== undefined ? haut : farbe}
          strokeWidth={kurzarm !== undefined ? unterDicke - 4 : unterDicke}
          strokeLinecap="round"
        />
        {manschette && <rect x={-19} y={unterarm - 10} width={38} height={14} fill={manschette} />}
        {hand ? <g transform={`translate(0 ${unterarm})`}>{hand}</g> : <ellipse cx={0} cy={unterarm + 24} rx={19} ry={26} fill={haut} />}
        {kopfHand}
      </g>
    </g>
  );
}
