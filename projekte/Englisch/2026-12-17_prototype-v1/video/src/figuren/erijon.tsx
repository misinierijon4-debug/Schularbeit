import React from 'react';
import { linie, straehne } from './formen';
import type { Aussehen, Outfit } from './typen';

// Erijon spielt V-1.
// Merkmale aus den Fotos: dunkelbraune, wellig-lockige Haare mit Mittel- bzw. leichtem
// Seitenscheitel, die nach beiden Seiten fallen; einzelne Locken hängen in die Stirn.
// Schmales, kantiges Gesicht mit Wangenknochen, dunkle gerade Brauen, dunkelbraune
// Augen mit etwas schweren Lidern, gerade Nase, leichter Bartschatten über der Lippe,
// warmer heller Hautton, schlank und sportlich mit breiten Schultern.

export const erijon: Aussehen = {
  haut: '#e4b08f',
  hautSchatten: '#c98e6e',
  wangen: '#e0867a',
  lippen: '#c27a6c',
  lippenLinie: '#7c4236',
  haare: '#261913',
  haareSchatten: '#110a07',
  haareLicht: '#4d3426',
  brauen: '#1e130e',
  iris: '#3b2416',
  bartschatten: 0.32,
  schulterBreite: 1.06,
  groesse: 1,
};

export const outfitV1: Outfit = {
  name: 'V-1',
  shirt: '#dfe3e8',
  shirtSchatten: '#b8bfc9',
  kragen: '#c3c9d1',
  aufdruck: 'V-1',
  aufdruckFarbe: '#56606d',
  hose: '#4b515b',
  hoseSchatten: '#3a3f47',
  schuh: '#f3f3f1',
  sohle: '#c7cace',
};

export const outfitAlltag: Outfit = {
  name: 'Alltag',
  shirt: '#1f1f23',
  shirtSchatten: '#121215',
  kragen: '#2b2b30',
  hose: '#33363d',
  hoseSchatten: '#26282e',
  schuh: '#f1f1ef',
  sohle: '#cfd1d4',
};

// Scheitel leicht links von der Mitte (vom Betrachter aus).
const SCHEITEL_X = -10;

/** Hinterer Teil der Haare (liegt hinter dem Gesicht): Volumen an Seiten und Hinterkopf. */
export const ErijonHaareHinten: React.FC<{ a: Aussehen; dx: number }> = ({ a, dx }) => {
  return (
    <g transform={`translate(${dx * 0.3},0)`}>
      <path
        d="M -96,-852 C -114,-920 -112,-994 -48,-1014 C 10,-1032 98,-1012 108,-936 C 112,-898 102,-868 94,-852 C 96,-840 88,-834 82,-842 L -82,-842 C -88,-834 -96,-840 -96,-852 Z"
        fill={a.haare}
      />
    </g>
  );
};

type Pt = [number, number];
type Buschel = { p: Pt[]; w0: number; w1: number };

// Haarbüschel vom Scheitel nach außen. Jedes Büschel ist dick am Ansatz und läuft spitz
// zu; die Spitzen ergeben den welligen Rand.
const buschelRechts: Buschel[] = [
  { p: [[-4, -1000], [30, -1014], [66, -1004], [92, -976], [100, -950]], w0: 36, w1: 6 },
  { p: [[0, -978], [34, -986], [68, -970], [90, -942], [97, -912], [100, -892]], w0: 38, w1: 5 },
  { p: [[4, -960], [30, -958], [56, -944], [76, -920], [84, -894], [92, -876], [98, -866], [95, -857]], w0: 32, w1: 4 },
  { p: [[20, -948], [50, -940], [66, -922], [72, -902], [68, -888], [74, -880]], w0: 24, w1: 3 },
  { p: [[0, -950], [18, -940], [32, -924], [37, -906], [33, -895], [40, -890]], w0: 24, w1: 3 },
];
const buschelLinks: Buschel[] = [
  { p: [[-16, -1000], [-48, -1014], [-82, -1002], [-102, -972], [-106, -944]], w0: 36, w1: 6 },
  { p: [[-18, -978], [-52, -986], [-84, -968], [-101, -936], [-104, -906], [-106, -888]], w0: 38, w1: 5 },
  { p: [[-20, -960], [-46, -956], [-70, -940], [-86, -916], [-92, -890], [-98, -874], [-104, -864], [-100, -856]], w0: 32, w1: 4 },
  { p: [[-34, -948], [-62, -936], [-76, -914], [-80, -896], [-74, -886]], w0: 24, w1: 3 },
  { p: [[-18, -950], [-36, -938], [-47, -920], [-50, -904], [-44, -896]], w0: 22, w1: 3 },
];

/** Vorderer Teil der Haare: Mittelscheitel, wellige Büschel nach beiden Seiten, Locke in der Stirn. */
export const ErijonHaareVorne: React.FC<{ a: Aussehen; dx: number }> = ({ a, dx }) => {
  const s = SCHEITEL_X;
  const alle = [...buschelRechts, ...buschelLinks];
  return (
    <g transform={`translate(${dx * 0.55},0)`}>
      {/* Grundfläche, damit zwischen den Büscheln keine Lücken bleiben */}
      <path
        d={`M ${s},-1006 C 30,-1020 78,-1008 98,-974 C 108,-950 100,-912 90,-892 L 66,-904 C 50,-916 30,-922 14,-934
            C 6,-940 0,-946 ${s + 2},-950 C -18,-946 -26,-940 -34,-934 C -50,-922 -66,-912 -80,-900 L -94,-892
            C -106,-912 -112,-952 -102,-974 C -82,-1008 -40,-1020 ${s},-1006 Z`}
        fill={a.haare}
      />
      {alle.map((b, i) => (
        <path key={i} d={straehne(b.p, b.w0, b.w1)} fill={a.haare} />
      ))}
      {/* kleine Wellenspitzen am Rand */}
      <path d={straehne([[98, -934], [111, -920], [109, -904]], 12, 3)} fill={a.haare} />
      <path d={straehne([[-100, -934], [-113, -918], [-111, -902]], 12, 3)} fill={a.haare} />
      {/* einzelne Locke in der Stirn */}
      <path d={straehne([[-2, -946], [9, -928], [6, -912], [13, -901]], 12, 3)} fill={a.haare} />

      {/* Scheitel */}
      <path d={`M ${s},-1010 C ${s + 1},-988 ${s + 2},-966 ${s + 2},-950`} fill="none" stroke={a.haareSchatten} strokeWidth={3} strokeLinecap="round" />

      {/* Struktur: dunkle Linien entlang der Büschel */}
      <g fill="none" stroke={a.haareSchatten} strokeWidth={2.4} strokeLinecap="round" opacity={0.6}>
        {[buschelRechts[1], buschelRechts[2], buschelLinks[1], buschelLinks[2]].map((b, i) => (
          <path key={i} d={linie(b.p.slice(1, b.p.length - 2).map(([x, y]) => [x * 0.97, y + 6] as Pt))} />
        ))}
      </g>
      {/* Glanz auf den oberen Büscheln */}
      <g fill="none" stroke={a.haareLicht} strokeWidth={4} strokeLinecap="round" opacity={0.85}>
        <path d={linie([[8, -1008], [34, -1018], [60, -1010]])} />
        <path d={linie([[-24, -1008], [-50, -1018], [-76, -1008]])} />
      </g>
    </g>
  );
};
