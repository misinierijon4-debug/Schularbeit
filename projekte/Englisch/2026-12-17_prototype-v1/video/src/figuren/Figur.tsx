import React, { useId } from 'react';
import { grundPose, type Aussehen, type Outfit, type Pose } from './typen';

// Allgemeine Figur in Vorderansicht im sauberen 2D-Animationsstil (Cel-Shading, weiche Konturen).
// Koordinaten: Fußmitte = (0,0), y nach oben negativ.
// Augenhöhe ca. -864, Kinn -764, Schultern -720, Hüfte -480.

export type HaarKomponente = React.FC<{ a: Aussehen; dx: number }>;

export type FigurProps = {
  aussehen: Aussehen;
  outfit: Outfit;
  HaareHinten: HaarKomponente;
  HaareVorne: HaarKomponente;
  pose?: Partial<Pose>;
  ausschnitt?: 'ganz' | 'kopf';
  style?: React.CSSProperties;
};

const VIEWBOX = {
  ganz: '-195 -1078 390 1098',
  kopf: '-128 -1042 256 312',
};

const ARM_OBEN = 148;
const ARM_UNTEN = 136;
const KOPF_SKALA = 1.12;

const Arm: React.FC<{
  a: Aussehen;
  o: Outfit;
  schulter: number;
  ellbogen: number;
  staerke: number;
}> = ({ a, o, schulter, ellbogen, staerke }) => {
  const sx = staerke;
  return (
    <g transform={`rotate(${schulter})`}>
      {/* Oberarm (sportlich, ohne harte Schnittlinie am Ellbogen) */}
      <g transform={`scale(${sx},1)`}>
        <path
          d={`M -23,8 C -30,42 -29,96 -19,${ARM_OBEN} L 17,${ARM_OBEN} C 22,100 24,44 21,8 Z`}
          fill={a.haut}
        />
        {/* Schatten innen */}
        <path
          d={`M 7,58 C 13,94 14,126 13,${ARM_OBEN} L 17,${ARM_OBEN} C 21,106 23,76 20,54 Z`}
          fill={a.hautSchatten}
          opacity={0.62}
        />
        {/* Feine Außen- und Innenkontur des Oberarms (offen am Gelenk) */}
        <path
          d={`M -25,68 C -29,98 -24,128 -19,${ARM_OBEN}`}
          fill="none"
          stroke={a.kontur}
          strokeWidth={1.5 / sx}
          strokeLinecap="round"
          opacity={0.78}
        />
        <path
          d={`M 21,68 C 22,100 20,128 17,${ARM_OBEN}`}
          fill="none"
          stroke={a.kontur}
          strokeWidth={1.5 / sx}
          strokeLinecap="round"
          opacity={0.78}
        />

        {/* Nahtloser Ärmel: füllt sauber über die Schulter, Kontur nur außen & am Saum */}
        <path
          d="M -31,10 C -30,-10 -14,-20 6,-20 C 18,-20 26,-10 26,6 L 28,74 C 10,78 -14,78 -33,74 C -35,44 -34,24 -31,10 Z"
          fill={o.shirt}
        />
        {/* Dezenter Achselfalten-Schatten statt harter vertikaler Fläche */}
        <path
          d="M 16,18 C 22,34 25,54 27,73 C 22,74 18,74 15,74 C 15,54 15,34 16,18 Z"
          fill={o.shirtSchatten}
          opacity={0.36}
        />
        {/* Ärmelkontur nur außen + unten (keine harte vertikale Naht über die Brust!) */}
        <path
          d="M -16,-16 C -26,-10 -31,0 -32,14 C -34,34 -35,54 -33,74 C -14,78 10,78 28,74 L 27,32"
          fill="none"
          stroke={a.kontur}
          strokeWidth={1.6 / sx}
          strokeLinecap="round"
          strokeLinejoin="round"
          opacity={0.75}
        />
        {/* Schlagschatten des Ärmels auf dem Oberarm */}
        <path
          d="M -27,75 C -10,79 10,79 23,75 C 19,84 -19,85 -27,75 Z"
          fill={a.hautSchatten}
          opacity={0.48}
        />
      </g>

      {/* Unterarm + Hand (nahtloser Ellbogen-Übergang) */}
      <g transform={`translate(0,${ARM_OBEN}) rotate(${ellbogen})`}>
        <g transform={`scale(${0.92 + (sx - 1) * 0.55},1)`}>
          {/* Gelenk-Abdeckung ohne Schnittlinie */}
          <circle cx={-1} cy={0} r={18.5} fill={a.haut} />
          <path
            d={`M -18,-2 C -21,38 -16,94 -12,${ARM_UNTEN} L 12,${ARM_UNTEN} C 15,94 20,38 17,-2 Z`}
            fill={a.haut}
          />
          <path
            d={`M 7,2 C 11,46 11,94 9,${ARM_UNTEN} L 12,${ARM_UNTEN} C 15,92 19,42 16,0 Z`}
            fill={a.hautSchatten}
            opacity={0.55}
          />
          {/* Außen-/Innenkontur Unterarm (oben offen am Ellbogen!) */}
          <path
            d={`M -18,0 C -21,40 -16,94 -12,${ARM_UNTEN}`}
            fill="none"
            stroke={a.kontur}
            strokeWidth={1.5}
            strokeLinecap="round"
            opacity={0.78}
          />
          <path
            d={`M 17,0 C 20,40 15,94 12,${ARM_UNTEN}`}
            fill="none"
            stroke={a.kontur}
            strokeWidth={1.5}
            strokeLinecap="round"
            opacity={0.78}
          />
          {/* Hand */}
          <g transform={`translate(0,${ARM_UNTEN - 3})`}>
            <path
              d="M -12,0 C -16,15 -15,34 -7,43 C -1,48 8,46 13,37 C 16,27 16,11 12,0 Z"
              fill={a.haut}
            />
            <path
              d="M -12,0 C -16,15 -15,34 -7,43 C -1,48 8,46 13,37 C 15,31 15,24 14,18"
              fill="none"
              stroke={a.kontur}
              strokeWidth={1.45}
              strokeLinecap="round"
              opacity={0.78}
            />
            <path
              d="M 10,5 C 19,10 21,21 16,29 C 12,25 10,19 8,14"
              fill={a.haut}
              stroke={a.kontur}
              strokeWidth={1.45}
              strokeLinecap="round"
              strokeLinejoin="round"
              opacity={0.85}
            />
            <g stroke={a.hautTief} strokeWidth={1.35} strokeLinecap="round" fill="none" opacity={0.62}>
              <path d="M -7,26 L -6,40" />
              <path d="M -1,28 L 0,43" />
              <path d="M 5,27 L 6,39" />
            </g>
          </g>
        </g>
      </g>
    </g>
  );
};

const Auge: React.FC<{
  a: Aussehen;
  x: number;
  y: number;
  offen: number;
  blickX: number;
  blickY: number;
  spiegeln: boolean;
  breite: number;
  hoeheFaktor: number;
}> = ({ a, x, y, offen, blickX, blickY, spiegeln, breite, hoeheFaktor }) => {
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');
  const sx = (spiegeln ? -1 : 1) * breite;

  // Geschlossenes Auge beim Blinzeln als entspannte Wimpernlinie
  if (offen <= 0.14) {
    return (
      <g transform={`translate(${x},${y}) scale(${sx},1)`}>
        <path
          d="M -15.5,0.5 C -7.5,4.6 7.5,4.4 15,1"
          fill="none"
          stroke={a.kontur}
          strokeWidth={2.3}
          strokeLinecap="round"
        />
        <path
          d="M -13.5,-4.8 C -5.5,-7.0 5.5,-6.8 12.5,-4.2"
          fill="none"
          stroke={a.hautTief}
          strokeWidth={1.2}
          strokeLinecap="round"
          opacity={0.42}
        />
      </g>
    );
  }

  // Tiefliegende, schmale Mandelaugen mit geradem Oberlid (Hunter Eyes)
  const sy = Math.max(0.18, Math.min(1.28, offen)) * hoeheFaktor;
  // Lokal: -x = außen (Schläfe), +x = innen (Nase)
  const form = 'M -16.5,-0.8 C -9.5,-6.4 5.5,-6.8 15.5,0.8 C 8.8,5.8 -8.2,6.0 -16.5,-0.8 Z';
  const irisX = -0.2 + blickX * 3.6 * (spiegeln ? -1 : 1);
  const irisY = -0.3 + blickY * 2.1;

  return (
    <g transform={`translate(${x},${y}) scale(${sx},1)`}>
      {/* Tiefer weicher Augenhöhlenschatten zwischen Braue und Lid */}
      <path
        d="M -19,-6.5 C -9,-12.5 8,-12.5 18,-4.5 C 12,-2.2 -10,-2.5 -19,-6.5 Z"
        fill={a.hautSchatten}
        opacity={0.64}
      />
      {/* Oberlidfalte (dicht über dem Oberlid) */}
      <path
        d={`M -16,${-4.6 * sy - 1.4} C -7.5,${-8.0 * sy - 1.4} 6.5,${-7.6 * sy - 1.2} 14.5,${-2.6 * sy - 1.0}`}
        fill="none"
        stroke={a.hautTief}
        strokeWidth={1.2}
        strokeLinecap="round"
        opacity={0.55}
      />

      <g transform={`scale(1,${sy})`}>
        <clipPath id={`auge${id}`}>
          <path d={form} />
        </clipPath>
        {/* Augapfel (weich abgedunkelt, kein grelles Reinweiß) */}
        <path d={form} fill="#ebe4dc" />

        <g clipPath={`url(#auge${id})`}>
          {/* Schatten des Oberlids über dem oberen Augapfel */}
          <path d="M -18,-9 L 18,-9 L 18,-1.5 C 8,-3.4 -8,-3.4 -18,-1.0 Z" fill="#b4a296" opacity={0.68} />
          {/* Dunkelbraune Iris (etwas größer & tiefer für authentischen Blick) */}
          <circle cx={irisX} cy={irisY} r={7.3} fill={a.iris} />
          <path
            d={`M ${irisX - 4.4},${irisY + 2.2} A 5.2,5.2 0 0 0 ${irisX + 4.4},${irisY + 2.2} A 6.2,6.2 0 0 1 ${irisX - 4.4},${irisY + 2.2} Z`}
            fill={a.irisLicht}
            opacity={0.44}
          />
          <circle cx={irisX} cy={irisY} r={7.2} fill="none" stroke="#0f0906" strokeWidth={1.1} opacity={0.85} />
          {/* Pupille */}
          <circle cx={irisX} cy={irisY} r={3.8} fill="#0a0604" />
          {/* Dezenter realistischer Lichtpunkt */}
          <circle cx={irisX - 2.3 * (spiegeln ? -1 : 1)} cy={irisY - 1.8} r={1.3} fill="#ffffff" opacity={0.86} />
          {/* Oberlid-Schatten auf der Iris */}
          <path d="M -18,-8.5 L 18,-8.5 L 18,-3.5 C 7,-5.0 -7,-5.0 -18,-2.8 Z" fill="#160d09" opacity={0.46} />
        </g>

        {/* Kräftige, flache obere Wimpernlinie */}
        <path
          d="M -17.2,-0.4 C -10.5,-7.4 5.8,-7.8 16,0.9 C 11,-3.8 -6.5,-4.4 -14.8,0.0 C -16,0.4 -16.8,0.2 -17.2,-0.4 Z"
          fill="#160f0b"
        />
        {/* Zarte untere Lidkontur */}
        <path
          d="M -13,2.2 C -5.5,5.4 6,5.4 13,1.6"
          fill="none"
          stroke={a.kontur}
          strokeWidth={1.1}
          strokeLinecap="round"
          opacity={0.5}
        />
      </g>

      {/* Dezenter Schatten unter dem Unterlid */}
      <path
        d="M -12.5,5.8 C -3.5,8.0 6,7.8 12.5,5.2"
        fill="none"
        stroke={a.hautSchatten}
        strokeWidth={1.8}
        strokeLinecap="round"
        opacity={0.44}
      />
    </g>
  );
};

const Braue: React.FC<{
  a: Aussehen;
  x: number;
  y: number;
  winkel: number;
  dicke: number;
  spiegeln: boolean;
}> = ({ a, x, y, winkel, dicke, spiegeln }) => {
  // Lokal: (0,0) = Innenende an der Nasenwurzel, -x = Außenende Richtung Schläfe.
  // Weicherer innerer Ansatz, gerade & kräftig über das Auge, sauberer Auslauf.
  const h = dicke;
  const d = `
    M 1.5,${2.0 * h}
    C -4,${2.4 * h} -16,${1.1 * h} -28,${0.1 * h}
    C -35,${-0.2 * h} -41,${1.4 * h} -45,${3.6 * h}
    C -42,${-1.4 * h} -35,${-4.6 * h} -25,${-5.3 * h}
    C -14,${-5.8 * h} -4,${-5.1 * h} 1.2,${-3.6 * h}
    C 3.2,${-2.2 * h} 3.2,${0.4 * h} 1.5,${2.0 * h} Z
  `;
  return (
    <g transform={`translate(${x},${y}) scale(${spiegeln ? -1 : 1},1) rotate(${-winkel * 9})`}>
      {/* Weicher Schatten direkt unter dem Brauenbogen */}
      <path
        d={`M 0,${2.8 * h} C -13,${2.2 * h} -27,${1.2 * h} -40,${3.2 * h}`}
        fill="none"
        stroke={a.hautSchatten}
        strokeWidth={3.6}
        strokeLinecap="round"
        opacity={0.48}
      />
      <path d={d} fill={a.brauen} />
      {/* Feine Strukturkante in der Braue */}
      <path
        d={`M -3,${-2.8 * h} C -14,${-3.6 * h} -24,${-3.2 * h} -34,${-1.4 * h}`}
        fill="none"
        stroke={a.haareMitte}
        strokeWidth={1.2}
        strokeLinecap="round"
        opacity={0.45}
      />
    </g>
  );
};

const Mund: React.FC<{
  a: Aussehen;
  basisBreite: number;
  yCenter: number;
  offen: number;
  breite: number;
  kurve: number;
}> = ({ a, basisBreite, yCenter, offen, breite, kurve }) => {
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');
  const w = basisBreite * breite;
  const ey = -kurve * 4.2;

  if (offen < 0.06) {
    const midY = 1.2 + kurve * 2.0;
    return (
      <g transform={`translate(0,${yCenter})`}>
        {/* Oberlippe mit weichem Amorbogen */}
        <path
          d={`M ${-w},${ey}
              C ${-w * 0.56},${ey - 3.2} ${-w * 0.24},${-4.6} ${-w * 0.13},${-4.0}
              Q 0,${-2.6} ${w * 0.13},${-4.0}
              C ${w * 0.24},${-4.6} ${w * 0.56},${ey - 3.2} ${w},${ey}
              Q 0,${midY} ${-w},${ey} Z`}
          fill={a.lippenOben}
          opacity={0.88}
        />
        {/* Volle, natürliche Unterlippe */}
        <path
          d={`M ${-w * 0.86},${ey + 0.4}
              Q 0,${midY + 0.5} ${w * 0.86},${ey + 0.4}
              C ${w * 0.56},${7.6 + kurve * 1.3} ${w * 0.22},${9.2 + kurve * 1.5} 0,${9.2 + kurve * 1.5}
              C ${-w * 0.22},${9.2 + kurve * 1.5} ${-w * 0.56},${7.6 + kurve * 1.3} ${-w * 0.86},${ey + 0.4} Z`}
          fill={a.lippen}
        />
        {/* Subtiler Lichtreflex */}
        <path
          d={`M ${-w * 0.3},${4.8 + kurve * 0.8} Q 0,${6.2 + kurve * 1.0} ${w * 0.3},${4.8 + kurve * 0.8}`}
          fill="none"
          stroke={a.hautLicht}
          strokeWidth={1.6}
          strokeLinecap="round"
          opacity={0.32}
        />
        {/* Mundspalte */}
        <path
          d={`M ${-w},${ey} C ${-w * 0.44},${midY + 0.3} ${-w * 0.12},${midY + 0.7} 0,${midY + 0.2} C ${w * 0.12},${midY + 0.7} ${w * 0.44},${midY + 0.3} ${w},${ey}`}
          fill="none"
          stroke={a.lippenLinie}
          strokeWidth={2.0}
          strokeLinecap="round"
        />
        <circle cx={-w} cy={ey} r={1.15} fill={a.lippenLinie} opacity={0.78} />
        <circle cx={w} cy={ey} r={1.15} fill={a.lippenLinie} opacity={0.78} />
        {/* Weiche Schattenmulde unter der Unterlippe */}
        <path
          d={`M ${-w * 0.44},${12.6 + kurve * 1.1} Q 0,${15.0 + kurve * 1.1} ${w * 0.44},${12.6 + kurve * 1.1}`}
          fill="none"
          stroke={a.hautSchatten}
          strokeWidth={2.4}
          strokeLinecap="round"
          opacity={0.65}
        />
      </g>
    );
  }

  const oben = -1.8 - offen * 2.6 + kurve * 1.1;
  const unten = 1.8 + offen * 15.8 + kurve * 2.0;
  const innen = `M ${-w * 0.92},${ey} Q 0,${oben * 1.85} ${w * 0.92},${ey} C ${w * 0.6},${unten * 1.5} ${-w * 0.6},${unten * 1.5} ${-w * 0.92},${ey} Z`;

  return (
    <g transform={`translate(0,${yCenter})`}>
      <path
        d={`M ${-w},${ey}
            C ${-w * 0.52},${oben - 4.0} ${-w * 0.22},${oben - 4.8} ${-w * 0.12},${oben - 4.2}
            Q 0,${oben - 3.0} ${w * 0.12},${oben - 4.2}
            C ${w * 0.22},${oben - 4.8} ${w * 0.52},${oben - 4.0} ${w},${ey}
            Q 0,${oben * 1.85} ${-w},${ey} Z`}
        fill={a.lippenOben}
      />
      <clipPath id={`mund${id}`}>
        <path d={innen} />
      </clipPath>
      <path d={innen} fill="#3f1719" />
      <g clipPath={`url(#mund${id})`}>
        <rect x={-w * 0.84} y={oben - 3.2} width={w * 1.68} height={6.4 + offen * 1.7} rx={2.4} fill="#f2ede6" />
        <ellipse cx={0} cy={unten * 1.12 + 2.8} rx={w * 0.6} ry={7.2} fill="#b55553" />
      </g>
      <path d={innen} fill="none" stroke={a.lippenLinie} strokeWidth={1.8} strokeLinejoin="round" />
      <path
        d={`M ${-w * 0.7},${unten * 1.1 + 1.4} Q 0,${unten * 1.35 + 4.2} ${w * 0.7},${unten * 1.1 + 1.4}`}
        fill="none"
        stroke={a.lippen}
        strokeWidth={3.8}
        strokeLinecap="round"
      />
      <path
        d={`M ${-w * 0.4},${unten * 1.4 + 6.0} Q 0,${unten * 1.48 + 7.8} ${w * 0.4},${unten * 1.4 + 6.0}`}
        fill="none"
        stroke={a.hautSchatten}
        strokeWidth={2.2}
        strokeLinecap="round"
        opacity={0.58}
      />
    </g>
  );
};

export const Figur: React.FC<FigurProps> = ({
  aussehen: a,
  outfit: o,
  HaareHinten,
  HaareVorne,
  pose,
  ausschnitt = 'ganz',
  style,
}) => {
  const p: Pose = { ...grundPose, ...pose };
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');

  const s = a.schulterBreite;
  const halsS = a.halsBreite ?? 1;
  const armS = a.armStaerke ?? 1;
  const hebung = -p.atem * 3;
  const dx = p.kopfDrehung * 10;

  // Individuelle Gesichtsmaße (exakt am Foto abgeglichen)
  const g = a.gesicht ?? {};
  const fw = g.breite ?? 66; // Wangenknochen-Halbbreite
  const jw = g.kieferBreite ?? 52; // Kieferwinkel-Halbbreite
  const cw = g.kinnBreite ?? 15; // Kinn-Halbbreite (markant spitz-gerundet)
  const augenY = g.augenY ?? -865;
  const augenAbstand = g.augenAbstand ?? 30;
  const augenHoehe = g.augenHoehe ?? 0.84;
  const brauenAbstand = g.brauenAbstand ?? 12;
  const brauenDicke = g.brauenDicke ?? 1.08;
  const nasenBreite = g.nasenBreite ?? 16;
  const mundBasisBreite = g.mundBreite ?? 23;
  const wangenSchatten = g.wangenSchatten ?? 0.6;
  const brauenY = augenY - brauenAbstand - p.brauenHoehe * 6.5;

  const kinnY = -764;
  const mundY = -798;

  // Skulptierte, definierte Gesichtsform: breite Wangenknochen, kantige Kieferwinkel,
  // klar zum definierten Kinn zulaufend (kein langer Kasten!)
  const gesicht = `
    M 0,-948
    C ${fw * 0.65},-948 ${fw * 1.01},-926 ${fw * 0.97},-890
    C ${fw * 1.01},-868 ${fw * 1.02},-850 ${fw * 0.99},-837
    C ${fw * 0.95},-822 ${jw * 1.03},-808 ${jw},-797
    C ${jw * 0.84},-783 ${cw * 1.68},-770 ${cw},-765.5
    C ${cw * 0.45},-763.5 ${-cw * 0.45},-763.5 ${-cw},-765.5
    C ${-cw * 1.68},-770 ${-jw * 0.84},-783 ${-jw},-797
    C ${-jw * 1.03},-808 ${-fw * 0.95},-822 ${-fw * 0.99},-837
    C ${-fw * 1.02},-850 ${-fw * 1.01},-868 ${-fw * 0.97},-890
    C ${-fw * 1.01},-926 ${-fw * 0.65},-948 0,-948 Z
  `;

  // Sportlicher Oberkörper mit sauber abfallenden Schultern
  const torso = `
    M -36,-734
    C -62,-733 -92,-728 -110,-716
    C -120,-708 -123,-692 -119,-674
    L -95,-624
    C -88,-592 -83,-554 -83,-520
    C -84,-496 -86,-478 -88,-460
    C -42,-453 42,-453 88,-460
    C 86,-478 84,-496 83,-520
    C 83,-554 88,-592 95,-624
    L 119,-674
    C 123,-692 120,-708 110,-716
    C 92,-728 62,-733 36,-734
    C 18,-724 -18,-724 -36,-734 Z
  `;

  // Eine durchgehende Hosen-Silhouette (keine hässliche waagerechte Linie im Schritt!)
  const hosePfad = `
    M -88,-486
    L 88,-486
    C 87,-452 86,-426 84,-404
    C 79,-278 73,-152 67,-48
    L 16,-48
    C 12,-152 8,-260 4,-388
    L 0,-384
    L -4,-388
    C -8,-260 -12,-152 -16,-48
    L -67,-48
    C -73,-152 -79,-278 -84,-404
    C -86,-426 -87,-452 -88,-486 Z
  `;

  return (
    <svg viewBox={VIEWBOX[ausschnitt]} style={{ overflow: 'visible', ...style }}>
      <defs>
        <linearGradient id={`hautGrad${id}`} x1="0.16" y1="0.06" x2="0.86" y2="0.92">
          <stop offset="0%" stopColor={a.hautLicht} />
          <stop offset="54%" stopColor={a.haut} />
          <stop offset="100%" stopColor={a.hautSchatten} />
        </linearGradient>
        <linearGradient id={`shirtGrad${id}`} x1="0.15" y1="0.1" x2="0.85" y2="0.9">
          <stop offset="0%" stopColor={o.shirtLicht ?? o.shirt} />
          <stop offset="55%" stopColor={o.shirt} />
          <stop offset="100%" stopColor={o.shirtSchatten} />
        </linearGradient>
        {/* Weicher, randloser Verlauf für den natürlichen Oberlippen-Bartschatten */}
        <radialGradient id={`bartGrad${id}`} cx="50%" cy="55%" r="52%">
          <stop offset="0%" stopColor={a.haare} stopOpacity={0.32} />
          <stop offset="68%" stopColor={a.haare} stopOpacity={0.22} />
          <stop offset="100%" stopColor={a.haare} stopOpacity={0} />
        </radialGradient>
      </defs>

      <g transform={`scale(${a.groesse})`}>
        {/* Beine und Hose (durchgehend ohne Schnittlinien) */}
        <g>
          <clipPath id={`hose${id}`}>
            <path d={hosePfad} />
          </clipPath>
          <path d={hosePfad} fill={o.hose} />
          <g clipPath={`url(#hose${id})`}>
            <path
              d="M 86,-486 L 68,-486 C 66,-350 60,-180 54,-46 L 86,-46 Z"
              fill={o.hoseSchatten}
              opacity={0.78}
            />
            <path d="M -3,-388 L -16,-48 L -26,-48 L -13,-386 Z" fill={o.hoseSchatten} opacity={0.68} />
            <path d="M 3,-388 L 16,-48 L 26,-48 L 13,-386 Z" fill={o.hoseSchatten} opacity={0.68} />
            {/* Dezente Schritt- & Kniefalten */}
            <path d="M -2,-432 L -2,-384" stroke={o.hoseSchatten} strokeWidth={2.2} strokeLinecap="round" opacity={0.72} />
            <path d="M -58,-230 Q -42,-224 -26,-230" fill="none" stroke={o.hoseSchatten} strokeWidth={2.2} strokeLinecap="round" opacity={0.65} />
            <path d="M 26,-230 Q 42,-224 58,-230" fill="none" stroke={o.hoseSchatten} strokeWidth={2.2} strokeLinecap="round" opacity={0.65} />
            <rect x={-90} y={-490} width={180} height={15} fill={o.hoseSchatten} opacity={0.85} />
          </g>
          <path d={hosePfad} fill="none" stroke={a.kontur} strokeWidth={1.65} strokeLinejoin="round" opacity={0.78} />
        </g>

        {/* Moderne Sneaker */}
        {[-41, 41].map((sx) => (
          <g key={sx} transform={`translate(${sx},0)`}>
            <path
              d="M -30,-14 C -32,-42 -19,-56 0,-56 C 19,-56 32,-42 30,-14 Z"
              fill={o.schuh}
              stroke={a.kontur}
              strokeWidth={1.55}
              strokeLinejoin="round"
              opacity={0.95}
            />
            <path d="M -11,-52 C -9,-42 9,-42 11,-52" fill="none" stroke={o.sohle} strokeWidth={2.5} strokeLinecap="round" />
            <path d="M -10,-40 L 10,-40 M -11,-33 L 11,-33" stroke={o.sohle} strokeWidth={2.1} strokeLinecap="round" />
            <rect
              x={-33}
              y={-15}
              width={66}
              height={15}
              rx={7}
              fill={o.sohle}
              stroke={a.kontur}
              strokeWidth={1.45}
            />
          </g>
        ))}

        {/* Arme HINTER dem Torso-Rand rendern? Nein: erst Torso, dann nahtlose Arme ohne Brust-Trennlinie */}
        {/* Oberkörper (atmet) */}
        <g transform={`translate(0,${hebung}) rotate(${p.koerperNeigung},0,-480) scale(${s},1)`}>
          <clipPath id={`torso${id}`}>
            <path d={torso} />
          </clipPath>
          <path d={torso} fill={`url(#shirtGrad${id})`} />
          <g clipPath={`url(#torso${id})`}>
            <path
              d="M 66,-716 C 88,-645 92,-555 94,-455 L 126,-455 L 126,-716 Z"
              fill={o.shirtSchatten}
              opacity={0.72}
            />
            <path
              d="M -64,-632 C -32,-623 -14,-625 -4,-632"
              fill="none"
              stroke={o.shirtSchatten}
              strokeWidth={2.4}
              strokeLinecap="round"
              opacity={0.35}
            />
            <path
              d="M 64,-632 C 32,-623 14,-625 4,-632"
              fill="none"
              stroke={o.shirtSchatten}
              strokeWidth={2.4}
              strokeLinecap="round"
              opacity={0.44}
            />
            <path
              d="M -74,-512 C -44,-505 -20,-509 -6,-516"
              fill="none"
              stroke={o.shirtSchatten}
              strokeWidth={2.1}
              strokeLinecap="round"
              opacity={0.32}
            />
            <ellipse cx={0} cy={-462} rx={120} ry={13} fill={o.shirtSchatten} opacity={0.5} />
            <path
              d="M -38,-734 C -18,-716 18,-716 38,-734 C 20,-710 -20,-710 -38,-734 Z"
              fill={o.shirtSchatten}
              opacity={0.58}
            />
          </g>
          {/* Kontur an den Seiten, unten und oben (nicht in die Ärmel hinein) */}
          <path
            d="M -95,-624 C -88,-592 -83,-554 -83,-520 C -84,-496 -86,-478 -88,-460 C -42,-453 42,-453 88,-460 C 86,-478 84,-496 83,-520 C 83,-554 88,-592 95,-624"
            fill="none"
            stroke={a.kontur}
            strokeWidth={1.65 / s}
            strokeLinecap="round"
            opacity={0.76}
          />
          <path
            d="M -110,-716 C -92,-728 -62,-733 -36,-734 M 36,-734 C 62,-733 92,-728 110,-716"
            fill="none"
            stroke={a.kontur}
            strokeWidth={1.65 / s}
            strokeLinecap="round"
            opacity={0.76}
          />

          {/* Kragen */}
          {o.polo ? (
            <g>
              <path
                d="M -13,-724 L 13,-724 L 9,-658 L -9,-658 Z"
                fill={o.poloLeiste ?? '#dcd8ce'}
                stroke={a.kontur}
                strokeWidth={1.3 / s}
              />
              <circle cx={0} cy={-696} r={2.8} fill={o.kragen} />
              <circle cx={0} cy={-674} r={2.8} fill={o.kragen} />
              <path
                d="M -37,-734 L -11,-722 L -25,-704 L -46,-722 Z"
                fill={o.kragen}
                stroke={a.kontur}
                strokeWidth={1.45 / s}
                strokeLinejoin="round"
              />
              <path
                d="M 37,-734 L 11,-722 L 25,-704 L 46,-722 Z"
                fill={o.kragen}
                stroke={a.kontur}
                strokeWidth={1.45 / s}
                strokeLinejoin="round"
              />
            </g>
          ) : (
            <path
              d="M -36,-734 C -18,-720 18,-720 36,-734"
              fill="none"
              stroke={o.kragen}
              strokeWidth={7}
              strokeLinecap="round"
            />
          )}

          {o.aufdruck ? (
            <text
              x={36}
              y={-646}
              fontFamily="JetBrains Mono, monospace"
              fontWeight={700}
              fontSize={22}
              letterSpacing={1}
              fill={o.aufdruckFarbe}
              transform={`scale(${1 / s},1)`}
            >
              {o.aufdruck}
            </text>
          ) : null}
        </g>

        {/* Arme (nahtlos an den Schultern angesetzt) */}
        <g transform={`translate(0,${hebung}) rotate(${p.koerperNeigung},0,-480)`}>
          <g transform={`translate(${-99 * s},-702)`}>
            <Arm a={a} o={o} schulter={p.armLinksSchulter} ellbogen={p.armLinksEllbogen} staerke={armS} />
          </g>
          <g transform={`translate(${99 * s},-702) scale(-1,1)`}>
            <Arm a={a} o={o} schulter={p.armRechtsSchulter} ellbogen={p.armRechtsEllbogen} staerke={armS} />
          </g>
        </g>

        {/* Kopf mit Hals */}
        <g
          transform={`translate(0,${hebung}) rotate(${p.kopfNeigung},0,-760) translate(0,-740) scale(${KOPF_SKALA}) translate(0,740)`}
        >
          <HaareHinten a={a} dx={dx} />

          {/* Kräftiger Hals */}
          <g>
            <path
              d={`M ${-31 * halsS},-804 L ${31 * halsS},-804 C ${33 * halsS},-764 ${37 * halsS},-742 ${43 * halsS},-731 C ${18 * halsS},-718 ${-18 * halsS},-718 ${-43 * halsS},-731 C ${-37 * halsS},-742 ${-33 * halsS},-764 ${-31 * halsS},-804 Z`}
              fill={a.haut}
            />
            {/* Weicher Schlagschatten des Kinns auf dem Hals */}
            <path
              d={`M ${-31 * halsS},-796 L ${31 * halsS},-796 L ${32 * halsS},-756 C ${14 * halsS},-744 ${-14 * halsS},-744 ${-32 * halsS},-756 Z`}
              fill={a.hautSchatten}
              opacity={0.76}
            />
            {/* Seitliche Halskonturen (fein) */}
            <path
              d={`M ${-31 * halsS},-786 C ${-33 * halsS},-760 ${-36 * halsS},-742 ${-42 * halsS},-731`}
              fill="none"
              stroke={a.kontur}
              strokeWidth={1.55}
              strokeLinecap="round"
              opacity={0.78}
            />
            <path
              d={`M ${31 * halsS},-786 C ${33 * halsS},-760 ${36 * halsS},-742 ${42 * halsS},-731`}
              fill="none"
              stroke={a.kontur}
              strokeWidth={1.55}
              strokeLinecap="round"
              opacity={0.78}
            />
            {/* Dezente Halsmuskel-Linien */}
            <path
              d={`M ${-21 * halsS},-754 C ${-17 * halsS},-742 ${-11 * halsS},-734 ${-5 * halsS},-728`}
              fill="none"
              stroke={a.hautTief}
              strokeWidth={1.3}
              strokeLinecap="round"
              opacity={0.34}
            />
            <path
              d={`M ${21 * halsS},-754 C ${17 * halsS},-742 ${11 * halsS},-734 ${5 * halsS},-728`}
              fill="none"
              stroke={a.hautTief}
              strokeWidth={1.3}
              strokeLinecap="round"
              opacity={0.42}
            />
          </g>

          {/* Ohren (nah anliegend, natürlich proportioniert) */}
          <g transform={`translate(${-dx * 0.35},0)`}>
            {[-1, 1].map((side) => (
              <g key={side} transform={`translate(${side * (fw + 0.5)},-849) scale(${side},1)`}>
                <path
                  d="M -2,-19 C 7,-21 11.5,-11 10.5,2 C 9.5,13 5,19 -1,18 C -4,17 -4,11 -3,4 Z"
                  fill={side > 0 ? a.hautSchatten : a.haut}
                  stroke={a.kontur}
                  strokeWidth={1.45}
                  strokeLinejoin="round"
                  opacity={0.95}
                />
                <path
                  d="M 1.5,-11 C 6,-9 7,-1 4.5,7.5 C 2.8,11 1,11.8 0,10"
                  fill="none"
                  stroke={a.hautTief}
                  strokeWidth={1.7}
                  strokeLinecap="round"
                  opacity={0.58}
                />
              </g>
            ))}
          </g>

          {/* Gesicht mit Cel-Shading & skulptierter Wangen-/Kieferstruktur */}
          <clipPath id={`gesicht${id}`}>
            <path d={gesicht} />
          </clipPath>
          <path d={gesicht} fill={`url(#hautGrad${id})`} />

          <g clipPath={`url(#gesicht${id})`}>
            {/* Seitliche 3D-Schattenzone rechts */}
            <path
              transform={`translate(${-dx * 0.5},0)`}
              d={`M ${fw * 0.66},-948 C ${fw * 1.04},-938 ${fw * 1.08},-890 ${fw * 1.04},-842 C ${fw * 0.95},-810 ${jw * 1.02},-788 ${cw + 12},${kinnY} L ${cw * 0.3},${kinnY} C ${jw * 0.68},-784 ${fw * 0.78},-820 ${fw * 0.82},-868 C ${fw * 0.84},-904 ${fw * 0.78},-932 ${fw * 0.66},-948 Z`}
              fill={a.hautSchatten}
              opacity={0.38}
            />
            {/* Zarter Schatten links am Kieferrand */}
            <path
              transform={`translate(${-dx * 0.5},0)`}
              d={`M ${-fw * 0.98},-860 C ${-fw * 0.86},-828 ${-jw * 0.88},-802 ${-cw - 6},${kinnY} L ${-fw * 1.1},${kinnY} L ${-fw * 1.1},-860 Z`}
              fill={a.hautSchatten}
              opacity={0.2}
            />
            {/* Wangenknochen-Modellierung (hollow cheeks) */}
            {wangenSchatten > 0 ? (
              <g transform={`translate(${dx * 0.5},0)`}>
                <path
                  d={`M ${fw * 0.94},-838 C ${fw * 0.72},-832 ${fw * 0.56},-818 ${jw * 0.76},-798 C ${jw * 0.94},-806 ${fw * 0.95},-822 ${fw * 0.94},-838 Z`}
                  fill={a.hautSchatten}
                  opacity={wangenSchatten * 0.5}
                />
                <path
                  d={`M ${-fw * 0.94},-838 C ${-fw * 0.72},-832 ${-fw * 0.56},-818 ${-jw * 0.76},-798 C ${-jw * 0.94},-806 ${-fw * 0.95},-822 ${-fw * 0.94},-838 Z`}
                  fill={a.hautSchatten}
                  opacity={wangenSchatten * 0.28}
                />
                <ellipse cx={-fw * 0.58} cy={-845} rx={12} ry={4.8} fill={a.hautLicht} opacity={0.3} />
                <ellipse cx={fw * 0.56} cy={-845} rx={10} ry={4.2} fill={a.hautLicht} opacity={0.16} />
              </g>
            ) : null}
            {/* Sehr dezenter Kinn-/Kieferschatten */}
            {(a.kinnSchatten ?? 0) > 0 ? (
              <path
                d={`M ${-jw * 0.78},-788 C ${-cw * 1.15},-768 ${cw * 1.15},-768 ${jw * 0.78},-788 C ${cw * 1.15},-758 ${-cw * 1.15},-758 ${-jw * 0.78},-788 Z`}
                fill={a.haare}
                opacity={(a.kinnSchatten ?? 0) * 0.1}
              />
            ) : null}
          </g>

          {/* Feine Gesichtskontur */}
          <path d={gesicht} fill="none" stroke={a.kontur} strokeWidth={1.5} strokeLinejoin="round" opacity={0.82} />

          {/* Gesichtszüge */}
          <g transform={`translate(${dx},0)`}>
            {/* Augen */}
            <Auge
              a={a}
              x={-augenAbstand}
              y={augenY}
              offen={p.augenOffen}
              blickX={p.blickX}
              blickY={p.blickY}
              spiegeln={false}
              breite={1 - Math.max(0, p.kopfDrehung) * 0.14}
              hoeheFaktor={augenHoehe}
            />
            <Auge
              a={a}
              x={augenAbstand}
              y={augenY}
              offen={p.augenOffen}
              blickX={p.blickX}
              blickY={p.blickY}
              spiegeln
              breite={1 + Math.min(0, p.kopfDrehung) * 0.14}
              hoeheFaktor={augenHoehe}
            />

            {/* Brauen */}
            <Braue a={a} x={-10} y={brauenY} winkel={p.brauenWinkel} dicke={brauenDicke} spiegeln={false} />
            <Braue a={a} x={10} y={brauenY} winkel={p.brauenWinkel} dicke={brauenDicke} spiegeln />

            {/* Nase: natürlich skulptiert, weiche Flügel ohne harte Klammerlinien */}
            <g transform={`translate(${dx * 0.3},0)`}>
              {/* Weicher Nasenrücken-Schatten rechts */}
              <path
                d={`M 6,${augenY - 6} C 8.5,-852 11.5,-839 ${nasenBreite * 0.88},-828 L 5.5,-826 C 6.5,-839 5.0,-852 3.5,${augenY - 4} Z`}
                fill={a.hautSchatten}
                opacity={0.5}
              />
              {/* Zarter Schatten links oben an der Nasenwurzel für Tiefe */}
              <path
                d={`M -6,${augenY - 6} C -7.5,-854 -8,-846 -7,-838 L -5,-842 C -5,-850 -4.5,-856 -4,${augenY - 4} Z`}
                fill={a.hautSchatten}
                opacity={0.22}
              />
              {/* Sanfter Lichtakzent auf Nasenrücken & runder Spitze */}
              <path
                d="M -1,-862 C -1,-850 -0.5,-839 0,-831"
                fill="none"
                stroke={a.hautLicht}
                strokeWidth={4.2}
                strokeLinecap="round"
                opacity={0.38}
              />
              <ellipse cx={-0.5} cy={-830} rx={5.2} ry={3.4} fill={a.hautLicht} opacity={0.38} />
              {/* Schatten unter der Nasenspitze */}
              <path
                d={`M ${-nasenBreite * 0.94},-828 C ${-nasenBreite * 0.72},-820 -5,-818 0,-818.5 C 5,-818 ${nasenBreite * 0.72},-820 ${nasenBreite * 0.94},-828 C ${nasenBreite * 0.56},-823.5 3.5,-822.5 0,-823 C -3.5,-822.5 ${-nasenBreite * 0.56},-823.5 ${-nasenBreite * 0.94},-828 Z`}
                fill={a.hautTief}
                opacity={0.5}
              />
              {/* Zarte Flügel-Andeutung */}
              <path
                d={`M ${-nasenBreite * 0.92},-830 C ${-nasenBreite * 1.02},-825 ${-nasenBreite * 0.78},-822 ${-nasenBreite * 0.48},-822`}
                fill="none"
                stroke={a.hautTief}
                strokeWidth={1.3}
                strokeLinecap="round"
                opacity={0.62}
              />
              <path
                d={`M ${nasenBreite * 0.92},-830 C ${nasenBreite * 1.02},-825 ${nasenBreite * 0.78},-822 ${nasenBreite * 0.48},-822`}
                fill="none"
                stroke={a.hautTief}
                strokeWidth={1.3}
                strokeLinecap="round"
                opacity={0.7}
              />
              {/* Nasenlöcher */}
              <ellipse cx={-nasenBreite * 0.44} cy={-824} rx={3.3} ry={1.45} transform="rotate(13,-7,-824)" fill={a.kontur} opacity={0.56} />
              <ellipse cx={nasenBreite * 0.44} cy={-824} rx={3.3} ry={1.45} transform="rotate(-13,7,-824)" fill={a.kontur} opacity={0.56} />
              {/* Feines Philtrum */}
              <path
                d="M -3.2,-818 C -2.6,-812 -2.2,-809 -2,-806 M 3.2,-818 C 2.6,-812 2.2,-809 2,-806"
                fill="none"
                stroke={a.hautSchatten}
                strokeWidth={1.1}
                strokeLinecap="round"
                opacity={0.16}
              />
            </g>

            {/* Ultra-weicher, randloser Bartschatten über der Oberlippe (kein harter Balken!) */}
            {a.bartschatten > 0 ? (
              <g opacity={a.bartschatten}>
                <ellipse cx={-mundBasisBreite * 0.56} cy={mundY - 5.2} rx={mundBasisBreite * 0.56} ry={4.6} fill={`url(#bartGrad${id})`} />
                <ellipse cx={mundBasisBreite * 0.56} cy={mundY - 5.2} rx={mundBasisBreite * 0.56} ry={4.6} fill={`url(#bartGrad${id})`} />
                <ellipse cx={0} cy={mundY - 5.8} rx={mundBasisBreite * 0.62} ry={3.4} fill={`url(#bartGrad${id})`} opacity={0.65} />
              </g>
            ) : null}

            {/* Mund */}
            <Mund
              a={a}
              basisBreite={mundBasisBreite}
              yCenter={mundY}
              offen={p.mundOffen}
              breite={p.mundBreite}
              kurve={p.mundKurve}
            />

            {/* Dezentes Kinn-Licht */}
            <ellipse cx={-1} cy={kinnY + 10} rx={9.5} ry={4} fill={a.hautLicht} opacity={0.28} />
          </g>

          {/* Haare vorne */}
          <HaareVorne a={a} dx={dx} />
        </g>
      </g>
    </svg>
  );
};
