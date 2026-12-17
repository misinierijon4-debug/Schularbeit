import React, { useId } from 'react';
import { straehne } from './formen';
import { grundPose, type Aussehen, type Outfit, type Pose } from './typen';

// Allgemeine Figur in Vorderansicht. Koordinaten: Fußmitte = (0,0), y nach oben negativ.
// Augenhöhe ca. -862, Kinn -759, Schultern -722, Hüfte -480.

type HaarKomponente = React.FC<{ a: Aussehen; dx: number }>;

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
  ganz: '-190 -1095 380 1110',
  kopf: '-132 -1090 264 345',
};

const ARM_OBEN = 150;
const KOPF_SKALA = 1.12;
const ARM_UNTEN = 140;

const Arm: React.FC<{
  a: Aussehen;
  o: Outfit;
  schulter: number;
  ellbogen: number;
}> = ({ a, o, schulter, ellbogen }) => {
  return (
    <g transform={`rotate(${schulter})`}>
      {/* Oberarm (sportlich, leichte Wölbung außen) */}
      <path
        d={`M -25,0 C -31,38 -28,92 -19,${ARM_OBEN} L 17,${ARM_OBEN} C 21,100 24,40 22,0 Z`}
        fill={a.haut}
      />
      <path d={`M 9,70 C 14,100 15,128 15,${ARM_OBEN} L 17,${ARM_OBEN} C 20,110 21,80 19,62 Z`} fill={a.hautSchatten} opacity={0.6} />
      {/* Ärmel */}
      <path d="M -32,6 C -32,-8 -16,-18 0,-18 C 14,-18 26,-10 26,2 L 27,68 L -33,68 C -35,40 -34,20 -32,6 Z" fill={o.shirt} />
      <path d="M -33,61 L 27,61 L 27,68 L -33,68 Z" fill={o.shirtSchatten} />
      <path d="M 14,-14 C 22,-10 26,-4 26,4 L 27,61 L 16,61 Z" fill={o.shirtSchatten} opacity={0.6} />
      <path d="M -29,70 L 23,70 C 20,76 -24,77 -29,70 Z" fill={a.hautSchatten} opacity={0.45} />
      {/* Unterarm */}
      <g transform={`translate(0,${ARM_OBEN}) rotate(${ellbogen})`}>
        <circle cx={-1} cy={0} r={18} fill={a.haut} />
        <path d={`M -18,0 C -19,48 -16,98 -13,${ARM_UNTEN} L 13,${ARM_UNTEN} C 15,98 18,48 17,0 Z`} fill={a.haut} />
        {/* Hand mit Daumen zur Körpermitte */}
        <g transform={`translate(0,${ARM_UNTEN - 4})`}>
          <path d="M -16,0 C -20,18 -18,38 -7,47 C 3,52 14,45 16,32 C 18,18 16,6 14,0 Z" fill={a.haut} />
          <path d="M 12,6 C 23,11 26,24 19,31 C 15,27 12,19 9,14 Z" fill={a.haut} />
          <g stroke={a.hautSchatten} strokeWidth={2} strokeLinecap="round" fill="none">
            <path d="M -9,30 L -8,42" />
            <path d="M -1,32 L 0,45" />
            <path d="M 7,30 L 8,41" />
          </g>
        </g>
      </g>
    </g>
  );
};

const Auge: React.FC<{
  a: Aussehen;
  x: number;
  offen: number;
  blickX: number;
  blickY: number;
  spiegeln: boolean;
  breite: number;
}> = ({ a, x, offen, blickX, blickY, spiegeln, breite }) => {
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');
  const form = 'M -15,0 C -9,-6.8 8,-7.2 15,-1.5 C 9,6 -9,6.5 -15,0 Z';
  const sy = Math.max(0.07, Math.min(1.25, offen));
  return (
    <g transform={`translate(${x},-862) scale(${(spiegeln ? -1 : 1) * breite * 1.1},${sy * 0.98})`}>
      <clipPath id={`auge${id}`}>
        <path d={form} />
      </clipPath>
      <path d={form} fill="#f7f3ef" />
      <g clipPath={`url(#auge${id})`}>
        <circle cx={1 + blickX * 4 * (spiegeln ? -1 : 1)} cy={-0.5 + blickY * 2.5} r={6.6} fill={a.iris} />
        <circle cx={1 + blickX * 4 * (spiegeln ? -1 : 1)} cy={-0.5 + blickY * 2.5} r={3.1} fill="#110906" />
        <circle cx={3 + blickX * 4 * (spiegeln ? -1 : 1)} cy={-3 + blickY * 2.5} r={1.6} fill="#ffffff" opacity={0.9} />
        {/* schweres Oberlid */}
        <path d="M -16,-9 L 16,-9 L 16,-5 C 8,-6.5 -8,-6.5 -16,-2 Z" fill={a.hautSchatten} opacity={0.55} />
      </g>
      {/* Wimpernlinie oben, außen etwas kräftiger */}
      <path d="M -15.5,0.5 C -9,-7.4 8,-7.8 15.5,-1.5 C 17,-1 18,0 18.5,1.5 C 14,-3 8,-5.2 0,-5.4 C -8,-5.2 -12,-2.6 -15.5,0.5 Z" fill="#1a110c" />
      <path d="M -11,4.6 C -4,6.4 5,6.2 11,3.6" fill="none" stroke={a.hautSchatten} strokeWidth={1.4} opacity={0.7} />
    </g>
  );
};

const Braue: React.FC<{ a: Aussehen; x: number; y: number; winkel: number; spiegeln: boolean }> = ({
  a,
  x,
  y,
  winkel,
  spiegeln,
}) => {
  // Innenende bei (0,0), Außenende nach links. Für die rechte Braue gespiegelt.
  const d = straehne([[0, -1], [-12, -5], [-26, -6], [-40, -2]], 10, 3.5);
  return (
    <g transform={`translate(${x},${y}) scale(${spiegeln ? -1 : 1},1) rotate(${-winkel * 9})`}>
      <path d={d} fill={a.brauen} />
    </g>
  );
};

const Mund: React.FC<{ a: Aussehen; offen: number; breite: number; kurve: number }> = ({ a, offen, breite, kurve }) => {
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');
  const w = 16 * breite;
  const ey = -kurve * 5; // Mundwinkel: Lächeln = nach oben
  const oben = -1.5 - offen * 3 + kurve * 1.5;
  const unten = 1.5 + offen * 17 + kurve * 3;
  if (offen < 0.06) {
    return (
      <g transform="translate(0,-791)">
        {/* Unterlippe, etwas voller */}
        <path d={`M ${-w * 0.72},${ey * 0.5 + 2} Q 0,${11 + kurve * 2} ${w * 0.72},${ey * 0.5 + 2} Q 0,${4 + kurve * 2} ${-w * 0.72},${ey * 0.5 + 2} Z`} fill={a.lippen} />
        <path d={`M ${-w},${ey} Q 0,${2 + kurve * 3} ${w},${ey}`} fill="none" stroke={a.lippenLinie} strokeWidth={3} strokeLinecap="round" />
        <path d={`M ${-w * 0.6},${ey * 0.6 - 1} Q 0,${-4} ${w * 0.6},${ey * 0.6 - 1}`} fill="none" stroke={a.lippen} strokeWidth={2} strokeLinecap="round" opacity={0.6} />
      </g>
    );
  }
  const innen = `M ${-w},${ey} Q 0,${oben * 2} ${w},${ey} Q 0,${unten * 2} ${-w},${ey} Z`;
  return (
    <g transform="translate(0,-791)">
      <clipPath id={`mund${id}`}>
        <path d={innen} />
      </clipPath>
      <path d={innen} fill="#4a1c1c" />
      <g clipPath={`url(#mund${id})`}>
        <rect x={-w} y={oben - 4} width={w * 2} height={7 + offen * 2} fill="#f4efe8" />
        <ellipse cx={0} cy={unten + 4} rx={w * 0.7} ry={8} fill="#b4524f" />
      </g>
      <path d={innen} fill="none" stroke={a.lippenLinie} strokeWidth={2.4} strokeLinejoin="round" />
      <path d={`M ${-w * 0.7},${unten * 0.9 + 3} Q 0,${unten + 6} ${w * 0.7},${unten * 0.9 + 3}`} fill="none" stroke={a.lippen} strokeWidth={3.2} strokeLinecap="round" />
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
  const hebung = -p.atem * 3; // Schultern und Kopf heben sich beim Einatmen
  const dx = p.kopfDrehung * 12;
  const augenAbstand = 30;
  const brauenY = -884 - p.brauenHoehe * 7;

  const gesicht =
    'M 0,-952 C 40,-952 70,-930 71,-888 C 72,-860 70,-842 66,-828 C 62,-812 56,-800 50,-790 C 42,-776 28,-762 14,-757 C 8,-755 -8,-755 -14,-757 C -28,-762 -42,-776 -50,-790 C -56,-800 -62,-812 -66,-828 C -70,-842 -72,-860 -71,-888 C -70,-930 -40,-952 0,-952 Z';

  const torso = `M -30,-738 C -55,-737 -90,-734 -108,-727 C -120,-721 -124,-706 -121,-690 L -96,-640 C -88,-600 -80,-560 -80,-530 C -82,-500 -86,-480 -88,-462 C -40,-455 40,-455 88,-462 C 86,-480 82,-500 80,-530 C 80,-560 88,-600 96,-640 L 121,-690 C 124,-706 120,-721 108,-727 C 90,-734 55,-737 30,-738 C 15,-731 -15,-731 -30,-738 Z`;

  return (
    <svg viewBox={VIEWBOX[ausschnitt]} style={{ overflow: 'visible', ...style }}>
      <g transform={`scale(${a.groesse})`}>
        {/* Beine und Hose */}
        <g>
          <path d="M -88,-486 L 88,-486 C 87,-450 86,-425 84,-402 L 0,-382 L -84,-402 C -86,-425 -87,-450 -88,-486 Z" fill={o.hose} />
          <path d="M -84,-412 L -3,-392 C -7,-262 -11,-152 -15,-46 L -67,-46 C -73,-152 -80,-282 -84,-412 Z" fill={o.hose} />
          <path d="M 84,-412 L 3,-392 C 7,-262 11,-152 15,-46 L 67,-46 C 73,-152 80,-282 84,-412 Z" fill={o.hose} />
          <path d="M 84,-412 L 70,-408 C 66,-280 60,-150 56,-46 L 67,-46 C 73,-152 80,-282 84,-412 Z" fill={o.hoseSchatten} />
          <path d="M -3,-392 L -15,-46 L -24,-46 L -12,-389 Z" fill={o.hoseSchatten} opacity={0.8} />
          <path d="M 3,-392 L 15,-46 L 24,-46 L 12,-389 Z" fill={o.hoseSchatten} opacity={0.8} />
          <rect x={-88} y={-490} width={176} height={14} fill={o.hoseSchatten} />
        </g>
        {/* Schuhe */}
        {[-41, 41].map((sx) => (
          <g key={sx} transform={`translate(${sx},0)`}>
            <path d="M -30,-14 C -32,-42 -19,-58 0,-58 C 19,-58 32,-42 30,-14 Z" fill={o.schuh} />
            <path d="M -12,-56 C -10,-44 10,-44 12,-56" fill="none" stroke={o.sohle} strokeWidth={3} />
            <rect x={-33} y={-16} width={66} height={16} rx={7} fill={o.sohle} />
          </g>
        ))}

        {/* Oberkörper (atmet) */}
        <g transform={`translate(0,${hebung}) scale(${s},1)`}>
          <clipPath id={`torso${id}`}>
            <path d={torso} />
          </clipPath>
          <path d={torso} fill={o.shirt} />
          <g clipPath={`url(#torso${id})`}>
            <path d="M 70,-700 C 92,-640 96,-560 98,-460 L 120,-460 L 120,-700 Z" fill={o.shirtSchatten} opacity={0.85} />
            <ellipse cx={0} cy={-466} rx={120} ry={12} fill={o.shirtSchatten} opacity={0.5} />
            <path d="M -26,-734 C -12,-722 12,-722 26,-734 C 14,-716 -14,-716 -26,-734 Z" fill={o.shirtSchatten} opacity={0.5} />
          </g>
          <path d="M -31,-738 C -15,-726 15,-726 31,-738" fill="none" stroke={o.kragen} strokeWidth={7} strokeLinecap="round" />
          {o.aufdruck ? (
            <text
              x={34}
              y={-648}
              fontFamily="JetBrains Mono, monospace"
              fontWeight={700}
              fontSize={22}
              fill={o.aufdruckFarbe}
              transform={`scale(${1 / s},1)`}
            >
              {o.aufdruck}
            </text>
          ) : null}
        </g>

        {/* Kopf mit Hals (neigt sich um den Halsansatz) */}
        <g transform={`translate(0,${hebung}) rotate(${p.kopfNeigung},0,-760) translate(0,-740) scale(${KOPF_SKALA}) translate(0,740)`}>
          <HaareHinten a={a} dx={dx} />
          {/* Hals */}
          <path d="M -25,-800 L 25,-800 L 27,-726 C 10,-718 -10,-718 -27,-726 Z" fill={a.haut} />
          <path d="M -25,-800 L 25,-800 L 26,-760 C 10,-748 -10,-748 -26,-760 Z" fill={a.hautSchatten} />
          {/* Ohren */}
          <g transform={`translate(${-dx * 0.35},0)`}>
            <ellipse cx={-76} cy={-856} rx={11} ry={19} fill={a.haut} />
            <ellipse cx={76} cy={-856} rx={11} ry={19} fill={a.haut} />
            <path d="M -79,-866 C -84,-858 -82,-848 -77,-845" fill="none" stroke={a.hautSchatten} strokeWidth={3} strokeLinecap="round" />
            <path d="M 79,-866 C 84,-858 82,-848 77,-845" fill="none" stroke={a.hautSchatten} strokeWidth={3} strokeLinecap="round" />
          </g>
          {/* Gesicht */}
          <clipPath id={`gesicht${id}`}>
            <path d={gesicht} />
          </clipPath>
          <path d={gesicht} fill={a.haut} />
          <g clipPath={`url(#gesicht${id})`}>
            <path transform={`translate(${-dx * 0.6},0)`} d="M 44,-950 C 66,-944 80,-920 80,-884 C 80,-850 74,-826 66,-808 C 56,-786 42,-768 26,-758 C 46,-790 58,-830 60,-870 C 62,-904 56,-932 44,-950 Z" fill={a.hautSchatten} opacity={0.32} />
          </g>
          {/* Gesichtszüge, verschieben sich bei Kopfdrehung */}
          <g transform={`translate(${dx},0)`}>
            {/* Wangenknochen: leichte Schatten darunter, macht das Gesicht schmal und kantig */}
            <path d="M 66,-842 C 60,-830 54,-814 49,-795 C 46,-803 46,-819 51,-832 C 55,-839 61,-843 66,-842 Z" fill={a.hautSchatten} opacity={0.3} />
            <path d="M -66,-842 C -60,-830 -54,-814 -49,-795 C -46,-803 -46,-819 -51,-832 C -55,-839 -61,-843 -66,-842 Z" fill={a.hautSchatten} opacity={0.12} />
            <Auge a={a} x={-augenAbstand} offen={p.augenOffen} blickX={p.blickX} blickY={p.blickY} spiegeln={false} breite={1 - Math.max(0, p.kopfDrehung) * 0.15} />
            <Auge a={a} x={augenAbstand} offen={p.augenOffen} blickX={p.blickX} blickY={p.blickY} spiegeln breite={1 + Math.min(0, p.kopfDrehung) * 0.15} />
            <Braue a={a} x={-12} y={brauenY} winkel={p.brauenWinkel} spiegeln={false} />
            <Braue a={a} x={12} y={brauenY} winkel={p.brauenWinkel} spiegeln />
            {/* Nase: gerade, Spitze leicht rund */}
            <g transform={`translate(${dx * 0.35},0)`}>
              <path d="M 5,-858 C 8,-845 12,-833 14,-823 L 8,-823 C 7,-836 5,-848 2,-858 Z" fill={a.hautSchatten} opacity={0.6} />
              <path d="M -13,-823 C -13,-814 -5,-810 0,-811 C 5,-810 13,-814 13,-823 C 9,-818 4,-817 0,-818 C -4,-817 -9,-818 -13,-823 Z" fill={a.hautSchatten} />
              <ellipse cx={-6} cy={-816} rx={3.2} ry={1.7} fill={a.lippenLinie} opacity={0.55} />
              <ellipse cx={6} cy={-816} rx={3.2} ry={1.7} fill={a.lippenLinie} opacity={0.55} />
              <circle cx={1} cy={-829} r={4} fill="#ffffff" opacity={0.16} />
            </g>
            {/* Bartschatten */}
            <path d="M -16,-799 C -8,-803 8,-803 16,-799 C 9,-798 -9,-798 -16,-799 Z" fill={a.haare} opacity={a.bartschatten * 0.35} />
            <Mund a={a} offen={p.mundOffen} breite={p.mundBreite} kurve={p.mundKurve} />
          </g>
          <HaareVorne a={a} dx={dx} />
        </g>

        {/* Arme */}
        <g transform={`translate(0,${hebung})`}>
          <g transform={`translate(${-100 * s},-712)`}>
            <Arm a={a} o={o} schulter={p.armLinksSchulter} ellbogen={p.armLinksEllbogen} />
          </g>
          <g transform={`translate(${100 * s},-712) scale(-1,1)`}>
            <Arm a={a} o={o} schulter={p.armRechtsSchulter} ellbogen={p.armRechtsEllbogen} />
          </g>
        </g>
      </g>
    </svg>
  );
};
