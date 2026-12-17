import React, { useId } from 'react';
import type { Aussehen, Outfit } from './typen';

// Erijon spielt V-1.
// Merkmale aus den Referenzfotos (IMG_2844, IMG_3413):
// - Dunkelbraune, wuschelig-wellige bis lockige Haare: luftige, leicht asymmetrische
//   Silhouette (oben-links fluffiger ausladend, rechts etwas kompakter, oben sanft
//   gerundete Krone mit feinen abstehenden Wellen), natürliche offene Stirnmitte mit
//   locker fallenden C-/S-Stirnlocken, an den Schläfen sauber über den Ohren zulaufend.
// - Markantes Gesicht: hohe Wangenknochen, kantige Kieferwinkel, klar zulaufendes Kinn.
// - Kräftige, fast gerade, tief über den Augen sitzende dunkle Brauen.
// - Tiefliegende, schmale dunkelbraune Mandelaugen.
// - Gerade Nase, wohlgeformter Mund, sehr weicher jugendlicher Oberlippen-Bartschatten.
// - Sportliche Statur mit breiten Schultern und kräftigem Hals.

export const erijon: Aussehen = {
  hautLicht: '#f0c9b0',
  haut: '#e0b093',
  hautSchatten: '#c28c70',
  hautTief: '#98654d',
  wangen: '#d9897a',
  lippenOben: '#bc7d70',
  lippen: '#cb8c7f',
  lippenLinie: '#744238',
  haareSchatten: '#140e0a',
  haare: '#221812',
  haareMitte: '#33251c',
  haareLicht: '#5a4435',
  brauen: '#1b130e',
  iris: '#23140c',
  irisLicht: '#4e3120',
  kontur: '#3a251c',
  bartschatten: 0.72,
  kinnSchatten: 0.25,
  schulterBreite: 1.12,
  halsBreite: 1.07,
  armStaerke: 1.1,
  groesse: 1,
  gesicht: {
    breite: 66,
    kieferBreite: 52.5,
    kinnBreite: 15.5,
    augenY: -865,
    augenAbstand: 30,
    augenHoehe: 0.82,
    brauenAbstand: 11.6,
    brauenDicke: 1.08,
    nasenBreite: 16,
    mundBreite: 23,
    wangenSchatten: 0.65,
  },
};

export const outfitV1: Outfit = {
  name: 'V-1',
  shirtLicht: '#eceff3',
  shirt: '#dde2e8',
  shirtSchatten: '#b6bfc9',
  kragen: '#c2cad3',
  aufdruck: 'V-1',
  aufdruckFarbe: '#4c5664',
  hose: '#454b56',
  hoseSchatten: '#323740',
  schuh: '#f4f4f2',
  sohle: '#c5c9ce',
};

export const outfitAlltag: Outfit = {
  name: 'Alltag',
  shirtLicht: '#2d2f36',
  shirt: '#1d1f24',
  shirtSchatten: '#111216',
  kragen: '#282a31',
  hose: '#2e3139',
  hoseSchatten: '#202229',
  schuh: '#f2f2f0',
  sohle: '#cacdd2',
};

/**
 * Hinterer Teil der Haare (liegt hinter Kopf und Ohren):
 * dezente dunkle Tiefe im Nacken/hinter den Schläfen und einzelne abstehende Wellenspitzen.
 */
export const ErijonHaareHinten: React.FC<{ a: Aussehen; dx: number }> = ({ a, dx }) => {
  return (
    <g transform={`translate(${dx * 0.24},0)`}>
      <path
        d="M -69,-856
           C -78,-878 -94,-902 -100,-930
           C -104,-956 -84,-980 -52,-990
           C -22,-1000 22,-998 52,-986
           C 76,-974 86,-950 84,-924
           C 82,-898 75,-876 69,-856
           L 62,-860 L -62,-860 Z"
        fill={a.haareSchatten}
      />
      {/* Abstehende wuschelige Wellenspitzen am linken äußeren Rand (IMG_2844) */}
      <path
        d="M -92,-954 C -106,-960 -110,-944 -100,-932 C -106,-922 -98,-908 -84,-910 Z"
        fill={a.haare}
      />
      <path
        d="M 78,-946 C 89,-952 93,-938 85,-926 C 91,-916 85,-906 74,-910 Z"
        fill={a.haare}
      />
      {/* Nackenhaar dezent hinter den oberen Ohren */}
      <path d="M -67,-868 C -72,-858 -70,-850 -65,-846 L -60,-864 Z" fill={a.haareSchatten} />
      <path d="M 67,-868 C 72,-858 70,-850 65,-846 L 60,-864 Z" fill={a.haareSchatten} />
    </g>
  );
};

/**
 * Vorderer Teil der Haare:
 * - Natürliche, asymmetrische Locken-Silhouette (links-oben ausladender, rechts etwas schmaler)
 * - Kein dunkler Stirnband-Streifen an der Stirn – nur zarte Einzelschatten direkt unter den Locken
 * - Fließende, spitz zulaufende Wellensträhnen und authentische asymmetrische Stirnlocken
 */
export const ErijonHaareVorne: React.FC<{ a: Aussehen; dx: number }> = ({ a, dx }) => {
  const id = useId().replace(/[^a-zA-Z0-9]/g, '');

  return (
    <g transform={`translate(${dx * 0.45},0)`}>
      <defs>
        <linearGradient id={`haarGrad${id}`} x1="0.3" y1="0" x2="0.7" y2="1">
          <stop offset="0%" stopColor={a.haareMitte} />
          <stop offset="52%" stopColor={a.haare} />
          <stop offset="100%" stopColor={a.haareSchatten} />
        </linearGradient>
      </defs>

      {/* 1. ZARTE EINZELSCHATTEN direkt unter den fallenden Stirnlocken (kein durchgehendes Band!) */}
      <g fill={a.hautTief} opacity={0.19}>
        <path d="M -38,-918 C -36,-904 -26,-894 -15,-898 C -23,-902 -28,-910 -29,-920 Z" />
        <path d="M 10,-920 C 14,-904 24,-892 36,-895 C 26,-899 20,-908 18,-920 Z" />
        <path d="M 38,-916 C 48,-904 54,-896 58,-898 C 56,-906 50,-914 44,-920 Z" />
        <path d="M -56,-914 C -58,-902 -50,-892 -40,-894 C -48,-898 -51,-906 -50,-916 Z" />
      </g>

      {/* 2. ORGANISCHE, ASYMMETRISCHE HAAR-GRUNDFORM
             Oben mittig sanft höher (-1000), links-oben fluffig ausladend (-102),
             rechts etwas schlanker (+84), Stirnmitte sauber offen bis ~-920 */}
      <path
        d="M -65,-864
           C -68,-878 -73,-890 -81,-902
           C -94,-914 -103,-930 -101,-948
           C -100,-964 -88,-976 -72,-980
           C -58,-990 -38,-996 -18,-996
           C -4,-1003 14,-1002 28,-995
           C 46,-994 64,-984 74,-970
           C 84,-958 87,-942 85,-924
           C 84,-908 79,-894 74,-884
           C 70,-874 67,-868 65,-864
           C 62,-874 60,-888 57,-900
           C 49,-906 40,-912 30,-916
           C 18,-920 6,-922 -6,-921
           C -18,-920 -30,-916 -41,-910
           C -49,-906 -54,-902 -58,-898
           C -60,-888 -62,-874 -65,-864 Z"
        fill={`url(#haarGrad${id})`}
      />

      {/* Feine Schläfen-Ausläufer sauber über dem oberen Ohr */}
      <path d="M -66,-886 C -67,-874 -65,-862 -62,-855 C -59,-862 -58,-874 -59,-886 Z" fill={a.haare} />
      <path d="M 66,-886 C 67,-874 65,-862 62,-855 C 59,-862 58,-874 59,-886 Z" fill={a.haare} />

      {/* 3. TIEFE SCHATTENTÄLER zwischen den Wellen (nur innen im Haarvolumen, nicht über die Stirn!) */}
      <g fill={a.haareSchatten}>
        <path d="M -52,-982 C -68,-970 -78,-950 -72,-928 C -64,-940 -56,-956 -40,-970 Z" opacity={0.82} />
        <path d="M -10,-994 C -20,-978 -22,-958 -12,-938 C -6,-952 -4,-972 2,-988 Z" opacity={0.74} />
        <path d="M 24,-990 C 44,-980 58,-962 60,-938 C 50,-950 38,-966 18,-978 Z" opacity={0.8} />
        <path d="M -82,-960 C -94,-946 -94,-924 -80,-906 C -80,-922 -78,-940 -70,-952 Z" opacity={0.72} />
        <path d="M 70,-954 C 81,-940 82,-918 70,-900 C 70,-916 68,-934 60,-946 Z" opacity={0.75} />
      </g>

      {/* 4. FLIESSENDE, SPITZ ZULAUFENDE WELLEN- & LOCKENSTRÄHNEN */}
      {/* Obere Krone links */}
      <path
        d="M -22,-994
           C -46,-996 -72,-982 -86,-960
           C -94,-948 -94,-934 -84,-926
           C -84,-938 -76,-950 -62,-958
           C -46,-966 -28,-972 -12,-982 Z"
        fill={a.haareMitte}
      />
      {/* Ausladende wuschelige Fluff-Welle links-außen (typisch für IMG_2844!) */}
      <path
        d="M -70,-976
           C -88,-972 -104,-956 -105,-938
           C -105,-924 -95,-914 -82,-914
           C -89,-924 -87,-936 -77,-946
           C -69,-954 -61,-960 -55,-968 Z"
        fill={a.haare}
      />
      {/* Obere geschwungene S-Welle in der Krone */}
      <path
        d="M 8,-999
           C -10,-996 -26,-984 -30,-964
           C -32,-950 -20,-938 -4,-936
           C -12,-946 -10,-960 4,-970
           C 18,-980 34,-978 46,-970
           C 38,-988 24,-1000 8,-999 Z"
        fill={a.haareMitte}
      />
      {/* Rechte obere Lockenwelle (etwas kompakter als links für natürliche Asymmetrie) */}
      <path
        d="M 26,-992
           C 50,-990 72,-976 82,-952
           C 86,-936 81,-920 70,-912
           C 74,-926 70,-940 59,-950
           C 46,-960 32,-966 18,-976 Z"
        fill={a.haareMitte}
      />
      {/* Mittlere geschwungene Welle links */}
      <path
        d="M -38,-966
           C -58,-960 -72,-944 -70,-924
           C -68,-910 -56,-902 -42,-906
           C -52,-912 -56,-924 -50,-936
           C -44,-946 -32,-952 -20,-956 Z"
        fill={a.haareMitte}
      />
      {/* Mittlere geschwungene Welle rechts */}
      <path
        d="M 24,-966
           C 44,-960 60,-946 64,-924
           C 66,-910 56,-900 44,-902
           C 52,-910 53,-922 46,-934
           C 38,-944 26,-950 14,-954 Z"
        fill={a.haare}
      />
      {/* Seitliche Locken-Ausläufer Richtung Schläfe */}
      <path d="M -78,-936 C -88,-920 -84,-898 -70,-884 C -72,-896 -72,-910 -66,-922 Z" fill={a.haareMitte} />
      <path d="M 73,-934 C 82,-918 79,-898 67,-884 C 69,-896 69,-910 64,-922 Z" fill={a.haareMitte} />

      {/* 5. ASYMMETRISCHE, NATÜRLICHE STIRNLOCKEN (wie auf IMG_2844 & IMG_3413!) */}
      {/* Linke Stirnlocke: weicher, leicht nach links-unten fallender C-Haken über der inneren linken Stirn */}
      <path
        d="M -20,-944
           C -32,-934 -37,-916 -30,-903
           C -25,-895 -16,-896 -14,-904
           C -19,-902 -23,-907 -23,-915
           C -23,-924 -16,-933 -8,-938 Z"
        fill={a.haare}
      />
      {/* Äußere linke Stirn-Strähne */}
      <path
        d="M -54,-930
           C -62,-918 -60,-902 -49,-896
           C -43,-893 -38,-896 -37,-901
           C -44,-900 -49,-906 -49,-915
           C -49,-921 -45,-927 -41,-931 Z"
        fill={a.haare}
      />
      {/* Rechte Haupt-Stirnlocke: fließt locker nach rechts-unten und krümmt sich leicht nach innen (wie IMG_3413 & IMG_2844) */}
      <path
        d="M 14,-946
           C 26,-938 34,-924 28,-908
           C 24,-898 16,-894 11,-896
           C 18,-899 22,-906 21,-915
           C 20,-926 12,-934 4,-940 Z"
        fill={a.haare}
      />
      {/* Zweite lockere Welle über dem rechten Stirnrand */}
      <path
        d="M 34,-942
           C 48,-934 56,-918 52,-902
           C 49,-894 42,-892 38,-897
           C 44,-898 46,-906 44,-916
           C 41,-924 34,-932 26,-936 Z"
        fill={a.haareMitte}
      />
      {/* Feine schmale Locke rechts-außen Richtung Schläfe */}
      <path
        d="M 54,-928 C 62,-916 62,-902 56,-892 C 58,-902 56,-914 49,-924 Z"
        fill={a.haare}
      />

      {/* 6. ZARTE STRÄHNEN-TEXTUR, WEICHE GLANZLICHTER & WUSCHELIGE FLYAWAYS */}
      <g fill="none" stroke={a.haareSchatten} strokeWidth={1.3} strokeLinecap="round" opacity={0.58}>
        <path d="M -50,-976 C -66,-966 -76,-948 -72,-930" />
        <path d="M -22,-980 C -36,-970 -44,-954 -40,-936" />
        <path d="M 8,-986 C 24,-980 38,-966 44,-948" />
        <path d="M 44,-976 C 60,-966 68,-948 64,-928" />
        <path d="M -26,-926 C -29,-915 -26,-904 -18,-901" />
        <path d="M 22,-930 C 26,-918 24,-905 16,-899" />
      </g>

      {/* Weiche Glanzreflexe entlang der Wellenbögen */}
      <g fill="none" stroke={a.haareLicht} strokeLinecap="round">
        <path d="M -52,-982 C -34,-992 -12,-994 4,-986" strokeWidth={2.7} opacity={0.5} />
        <path d="M 14,-988 C 30,-990 48,-982 58,-968" strokeWidth={2.5} opacity={0.46} />
        <path d="M -86,-956 C -94,-944 -92,-930 -82,-922" strokeWidth={2.0} opacity={0.42} />
        <path d="M -46,-958 C -56,-948 -58,-936 -52,-926" strokeWidth={1.8} opacity={0.38} />
        <path d="M 36,-962 C 48,-954 56,-942 56,-930" strokeWidth={1.8} opacity={0.36} />
        <path d="M -26,-924 C -28,-914 -24,-905 -18,-902" strokeWidth={1.35} opacity={0.38} />
        <path d="M 24,-926 C 27,-916 25,-906 18,-900" strokeWidth={1.35} opacity={0.36} />
      </g>

      {/* Feine wuschelige Einzelsträhnen am Umriss für luftiges Locken-Volumen */}
      <g fill="none" stroke={a.haare} strokeLinecap="round">
        <path d="M -16,-996 C -8,-1005 4,-1007 14,-1001" strokeWidth={1.7} />
        <path d="M 22,-996 C 32,-1002 42,-998 48,-990" strokeWidth={1.5} />
        <path d="M -68,-980 C -80,-987 -92,-982 -97,-970" strokeWidth={1.65} />
        <path d="M -98,-948 C -108,-942 -110,-930 -102,-922" strokeWidth={1.55} />
        <path d="M -92,-916 C -96,-906 -90,-898 -82,-896" strokeWidth={1.35} />
        <path d="M 64,-976 C 74,-978 82,-972 85,-962" strokeWidth={1.5} />
        <path d="M 83,-934 C 91,-926 91,-916 84,-910" strokeWidth={1.4} />
      </g>
    </g>
  );
};
