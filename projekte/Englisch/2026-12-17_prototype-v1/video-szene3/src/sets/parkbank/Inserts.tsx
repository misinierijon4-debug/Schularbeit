// Inserts und Spezial-Einstellung (3.25 von unten) für das Parkbank-Set in Stil B.
// Keine Konturen, keine Verläufe, keine Texturen; Licht konsistent von links.

import { useId } from "react";
import { ErijonFigur } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { clamp01, parkPalette } from "./Farben";

/** Shot 3.06: Abgegriffenes Buchcover „PARADISE LOST / John Milton“ in V-1s Händen. */
export function InsertBuch({ licht = 0 }: { licht?: number }) {
  const p = parkPalette(licht);
  const t = clamp01(licht);
  const clipId = `buch-deckel-${useId().replace(/[^a-zA-Z0-9]/g, "")}`;

  // Diagonale Knicklinie für das Eselsohr oben rechts: (166, -396) -> (262, -296)
  const deckelUmriss =
    "M-274 -396H166L262 -296V374Q262 384 252 384H-274Q-284 384 -284 374V-386Q-284 -396 -274 -396Z";

  return (
    <g>
      {/* Warmer Park-Hintergrund (Banklatten und besonnte Wiese, stark vereinfacht) */}
      <rect x="-200" y="-100" width="2320" height="1280" fill={p.rasenMitte} />
      <path d="M-200 -100H2120V310H-200Z" fill={p.rasenFern} />
      <path d="M-200 120L2120 40V380L-200 470Z" fill={p.rasenLicht} opacity="0.34" />
      <rect x="-200" y="640" width="2320" height="135" fill={p.bankHolzHell} />
      <rect x="-200" y="775" width="2320" height="18" fill={p.bankHolzTief} />
      <rect x="-200" y="793" width="2320" height="155" fill={p.bankHolz} />
      <rect x="-200" y="948" width="2320" height="232" fill={p.bankHolzTief} />

      {/* Schatten des Buchs und der Hände auf die Bank nach rechts-unten */}
      <path d="M720 265L1330 235L1465 985L820 1040Z" fill={p.schatten} opacity="0.34" />

      {/* Bloße Unterarme von V-1 */}
      <g>
        <path d="M95 1080L565 680L715 790L395 1080Z" fill="#e9ac86" />
        <path d="M250 1080L640 738L715 790L395 1080Z" fill="#c87c60" />

        <path d="M1825 1080L1355 680L1205 790L1525 1080Z" fill="#e9ac86" />
        <path d="M1825 1080L1355 680L1295 724L1705 1080Z" fill="#c87c60" />
      </g>

      {/* Vier Finger je Hand hinter dem Buch */}
      <g fill="#c87c60">
        <rect x="615" y="545" width="76" height="44" rx="20" />
        <rect x="605" y="600" width="84" height="44" rx="20" />
        <rect x="612" y="655" width="82" height="44" rx="20" />
        <rect x="626" y="710" width="74" height="42" rx="19" />
        <rect x="1230" y="545" width="76" height="44" rx="20" />
        <rect x="1232" y="600" width="84" height="44" rx="20" />
        <rect x="1226" y="655" width="82" height="44" rx="20" />
        <rect x="1220" y="710" width="74" height="42" rx="19" />
      </g>

      {/* Das abgegriffene Buch: PARADISE LOST · John Milton */}
      <g transform="translate(960 535) rotate(-2.5)">
        {/* Hinterer Deckel & Papierblock rechts */}
        <rect x="-268" y="-382" width="566" height="786" rx="12" fill="#59201c" />
        <path d="M140 -392H286Q294 -392 294 -384V382Q294 390 286 390H250V-290H140Z" fill="#f3ead2" />
        {/* Feine Seitenschatten auf dem freigelegten Papier unter dem Eselsohr */}
        <path d="M166 -392H262V-296Z" fill="#f5edd8" />
        <path d="M166 -392L262 -296L262 -310L180 -392Z" fill="#dfd0b0" />
        {/* Papierblock rechts */}
        <rect x="262" y="-364" width="4" height="746" fill="#d9c8a5" />
        <rect x="274" y="-364" width="4" height="746" fill="#e5d7b8" />
        <rect x="284" y="-364" width="4" height="746" fill="#cbb68e" />
        <path d="M-252 380H286L278 396H-246Z" fill="#d8c59e" />

        {/* ClipPath schneidet Buchdeckel UND Goldrahmen exakt an der Knicklinie ab */}
        <defs>
          <clipPath id={clipId}>
            <path d={deckelUmriss} />
          </clipPath>
        </defs>

        <g clipPath={`url(#${clipId})`}>
          {/* Vorderer Buchdeckel (abgegriffenes Weinrot) */}
          <rect x="-284" y="-396" width="546" height="780" rx="10" fill="#8e3b34" />

          {/* Abgenutzter Buchrücken & Leseknick links */}
          <path
            d="M-284 -396H-220V384H-284Q-292 384 -292 374V-386Q-292 -396 -284 -396Z"
            fill="#6d2923"
          />
          <rect x="-226" y="-396" width="10" height="780" fill="#561e1a" />
          <rect x="-214" y="-396" width="7" height="780" fill="#a85046" />
          <rect x="-288" y="-210" width="68" height="6" fill="#a5544a" opacity="0.55" />
          <rect x="-288" y="180" width="68" height="5" fill="#a5544a" opacity="0.45" />

          {/* Licht- und Schattenfläche über den Deckel (Licht von links) */}
          <path d="M-207 -396H22L-48 384H-207Z" fill="#9c453d" opacity="0.48" />
          <path d="M170 -396H262V384H142Z" fill="#772e28" opacity="0.42" />

          {/* Abgewetzte Stellen an Ecken und Kanten */}
          <path d="M-278 352L-238 384H-284Z" fill="#c7a582" opacity="0.6" />
          <path d="M222 384L262 346V384Z" fill="#bfa17e" opacity="0.55" />
          <path d="M-140 374H30L18 384H-152Z" fill="#b36557" opacity="0.65" />
          <path d="M-192 -396H-72L-88 -385H-196Z" fill="#b36557" opacity="0.55" />

          {/* Goldener Rahmen (endet durch ClipPath sauber an der Knicklinie!) */}
          <rect x="-188" y="-342" width="414" height="7" fill="#dfc07b" />
          <rect x="-188" y="328" width="414" height="7" fill="#dfc07b" />
          <rect x="-188" y="-342" width="7" height="677" fill="#dfc07b" />
          <rect x="219" y="-342" width="7" height="677" fill="#dfc07b" />
          <rect x="-172" y="-326" width="382" height="3" fill="#c9a55e" />
          <rect x="-172" y="314" width="382" height="3" fill="#c9a55e" />
          <rect x="-172" y="-326" width="3" height="643" fill="#c9a55e" />
          <rect x="207" y="-326" width="3" height="643" fill="#c9a55e" />

          {/* Klassisches Rauten-Ornament oben */}
          <path d="M19 -276L35 -262L19 -248L3 -262Z" fill="#dfc07b" />
          <rect x="-82" y="-264" width="68" height="4" fill="#c9a55e" />
          <rect x="52" y="-264" width="68" height="4" fill="#c9a55e" />

          {/* Titel: PARADISE LOST (behält Serifenschrift) */}
          <text
            x="19"
            y="-118"
            textAnchor="middle"
            fontFamily="Georgia, 'Times New Roman', serif"
            fontSize="58"
            fontWeight="bold"
            letterSpacing="3"
            fill="#f6dfa4"
          >
            PARADISE
          </text>
          <text
            x="19"
            y="-18"
            textAnchor="middle"
            fontFamily="Georgia, 'Times New Roman', serif"
            fontSize="84"
            fontWeight="bold"
            letterSpacing="8"
            fill="#f6dfa4"
          >
            LOST
          </text>

          {/* Trennlinie & kleines Symbol */}
          <rect x="-86" y="42" width="210" height="5" fill="#dfc07b" />
          <path d="M19 68L29 78L19 88L9 78Z" fill="#c9a55e" />

          {/* Autor: John Milton */}
          <text
            x="19"
            y="166"
            textAnchor="middle"
            fontFamily="Georgia, 'Times New Roman', serif"
            fontSize="35"
            fontWeight="bold"
            letterSpacing="4"
            fill="#ecd294"
          >
            JOHN MILTON
          </text>
          <rect x="-46" y="214" width="130" height="3" fill="#c9a55e" opacity="0.8" />
        </g>

        {/* Umgeknickte Papierecke oben rechts (liegt ÜBER dem abgeschnittenen Goldrahmen) */}
        {/* Weicher flacher Schlagschatten unter der umgeklappten Ecke */}
        <path
          d="M166 -396L262 -296Q216 -278 164 -288Q152 -334 166 -396Z"
          fill="#4a1915"
          opacity="0.52"
        />
        {/* Umgeklappte Papier-Innenseite mit natürlicher leichter Papierkrümmung */}
        <path
          d="M166 -396L262 -296Q216 -292 176 -306Q174 -348 166 -396Z"
          fill="#e7d6b5"
        />
        {/* Schattenfalte entlang der gebogenen Kante der umgeklappten Ecke */}
        <path
          d="M166 -396L182 -318Q218 -304 262 -296Q216 -292 176 -306Q174 -348 166 -396Z"
          fill="#c9b48d"
        />
      </g>

      {/* V-1s Daumen und Handballen vorn auf den Buchkanten */}
      <g>
        <path
          d="M685 572Q772 566 806 608Q818 642 782 666L678 682Z"
          fill="#59201c"
          opacity="0.4"
        />
        <path
          d="M525 695Q558 602 642 565L748 552Q792 552 794 592Q796 632 742 648L674 666L678 790Q610 820 538 785Z"
          fill="#e9ac86"
        />
        <path
          d="M575 786Q628 796 678 784L676 664L746 646Q788 632 792 602Q764 624 720 632L632 646Q622 722 575 786Z"
          fill="#c87c60"
        />
        <path
          d="M744 568Q774 568 780 590Q778 612 746 614Q736 592 744 568Z"
          fill="#f4c7a9"
        />
      </g>

      <g>
        <path
          d="M1395 695Q1362 602 1278 565L1172 552Q1128 552 1126 592Q1124 632 1178 648L1246 666L1242 790Q1310 820 1382 785Z"
          fill="#e9ac86"
        />
        <path
          d="M1382 785Q1310 820 1242 790L1246 666L1178 648Q1132 634 1128 604Q1156 624 1204 634L1292 646Q1318 722 1382 785Z"
          fill="#c87c60"
        />
        <path
          d="M1176 568Q1146 568 1140 590Q1142 612 1174 614Q1184 592 1176 568Z"
          fill="#f4c7a9"
        />
      </g>

      {t > 0 && (
        <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.22} />
      )}
    </g>
  );
}

/** Shot 3.13: V-1s Hand liegt auf der Bank, fast an De Laceys Arm/Hand, berührt ihn aber nicht. */
export function InsertHandBank({ licht = 0, abstand=0 }: { licht?: number, abstand?:number }) {
  const p = parkPalette(licht);
  const t = clamp01(licht);

  return (
    <g>
      {/* Warme Parkwiese im oberen Bildstreifen hinter der Bank */}
      <rect x="-200" y="-100" width="2320" height="340" fill={p.rasenFern} />
      <path d="M-200 95L2120 45V240H-200Z" fill={p.rasenMitte} />
      <path d="M-200 135L1150 92L1260 220H-200Z" fill={p.rasenLicht} opacity="0.34" />

      {/* Drei breite hölzerne Bankplanken */}
      <rect x="-200" y="220" width="2320" height="225" fill={p.bankHolzHell} />
      <rect x="-200" y="418" width="2320" height="27" fill={p.bankHolz} />
      <rect x="-200" y="445" width="2320" height="26" fill={p.bankHolzTief} />

      {/* Mittlere Hauptplanke */}
      <rect x="-200" y="471" width="2320" height="290" fill={p.bankHolzHell} />
      {/* Warmer Sonnenfleck auf der freien Holzstelle zwischen beiden Händen */}
      <path d="M845 471H1115L1065 761H795Z" fill={p.sonneRing} opacity="0.24" />
      <rect x="-200" y="732" width="2320" height="29" fill={p.bankHolz} />
      <rect x="-200" y="761" width="2320" height="28" fill={p.bankHolzTief} />

      {/* Untere Planke & vordere Bankkante */}
      <rect x="-200" y="789" width="2320" height="225" fill={p.bankHolz} />
      <rect x="-200" y="789" width="2320" height="40" fill={p.bankHolzHell} opacity="0.55" />
      <rect x="-200" y="1014" width="2320" height="166" fill={p.bankHolzTief} />

      {/* Flache Holzmaserungs-Streifen */}
      <rect x="140" y="290" width="520" height="10" rx="5" fill={p.bankHolz} opacity="0.35" />
      <rect x="1180" y="340" width="490" height="10" rx="5" fill={p.bankHolz} opacity="0.35" />
      <rect x="260" y="885" width="640" height="12" rx="6" fill={p.bankHolzTief} opacity="0.32" />
      <rect x="1220" y="920" width="540" height="12" rx="6" fill={p.bankHolzTief} opacity="0.32" />

      {/* Einheitliche Schlagschatten beider Arme/Hände nach rechts-vorn */}
      <path
        d="M-40 658L710 622Q870 630 946 672Q964 716 918 758L730 778L-40 818Z"
        fill={p.schatten}
        opacity="0.34"
      />
      <path
        d="M1040 650Q1100 620 1290 612L2020 520V776L1280 780Q1125 766 1052 732Q1022 694 1040 650Z"
        fill={p.schatten}
        opacity="0.35"
      />

      {/* LINKS: V-1s bloßer Unterarm und ruhige Hand auf der Bank (4 Finger + Daumen, endet bei x ≈ 920) */}
      <g transform={`translate(${-abstand} 0)`}>
        <path d="M-40 468L572 512L562 694L-40 724Z" fill="#e9ac86" />
        <path d="M-40 648L566 634L562 694L-40 724Z" fill="#c87c60" />

        {/* Handrücken & vier entspannte Finger */}
        <path
          d="M542 510L716 504Q770 504 798 534L888 536Q916 538 916 562Q916 586 884 586L796 586L898 596Q922 600 920 624Q918 646 888 646L788 640L874 656Q900 662 896 684Q892 704 862 700L762 688L824 710Q844 720 836 740Q828 756 798 748L676 722Q602 712 542 698Z"
          fill="#e9ac86"
        />
        {/* Daumen */}
        <path
          d="M598 516Q668 470 748 464Q784 462 788 488Q790 512 748 520L652 538Z"
          fill="#e9ac86"
        />
        {/* Flache Schatten an Unterseite und Fingern */}
        <path
          d="M542 666L684 688L796 720Q826 728 836 740Q828 756 798 748L676 722Q602 712 542 698Z"
          fill="#c87c60"
        />
        <path d="M782 576L886 576Q906 576 914 566Q912 586 884 586L786 588Z" fill="#c87c60" />
        <path d="M778 630L890 636Q910 636 918 626Q914 646 888 646L782 642Z" fill="#c87c60" />
        <path d="M754 678L864 690Q886 692 894 684Q888 704 862 700L756 690Z" fill="#c87c60" />
        <ellipse cx="896" cy="558" rx="12" ry="9" fill="#f5caad" />
        <ellipse cx="900" cy="618" rx="12" ry="9" fill="#f5caad" />
        <ellipse cx="876" cy="676" rx="11" ry="8" fill="#f5caad" />
      </g>

      {/* DEUTLICHE LÜCKE: x ≈ 920 bis x ≈ 1012 — fast berührt, aber nicht berührt */}

      {/* RECHTS: De Laceys Arm im Kamelmantel; Hand kommt gerade in Verlängerung aus dem Bündchen */}
      <g transform="translate(1310 598) rotate(-7)">
        {/* Handgelenk & ruhig liegende Hand in exakter Verlängerung des Ärmels (4 Finger + Daumen) */}
        <path
          d="M36 -66L-114 -68Q-162 -68 -190 -42L-268 -38Q-296 -36 -296 -12Q-296 10 -266 10L-184 10L-278 20Q-304 24 -302 46Q-300 68 -270 68L-178 62L-254 76Q-280 82 -276 102Q-272 122 -242 118L-152 104L-206 122Q-228 130 -220 148Q-212 162 -184 156L-78 130Q-20 116 36 104Z"
          fill="#f2b08a"
        />
        {/* Daumen liegt entspannt oben entlang der Bankplanke */}
        <path
          d="M-38 -62Q-104 -102 -178 -106Q-212 -108 -216 -84Q-218 -62 -178 -56L-88 -40Z"
          fill="#f2b08a"
        />
        {/* Schattenkanten an Unterseite und Fingern */}
        <path
          d="M36 74L-82 98L-186 128Q-214 138 -220 148Q-212 162 -184 156L-78 130Q-20 116 36 104Z"
          fill="#d27b5c"
        />
        <path d="M-178 2L-268 0Q-286 0 -294 -10Q-292 10 -266 10L-180 12Z" fill="#d27b5c" />
        <path d="M-174 54L-274 58Q-292 58 -300 48Q-296 68 -270 68L-176 64Z" fill="#d27b5c" />
        <path d="M-150 96L-246 108Q-266 110 -274 102Q-268 122 -242 118L-150 106Z" fill="#d27b5c" />
        {/* Dezente Fingernägel */}
        <ellipse cx="-276" cy="-14" rx="11" ry="8" fill="#fbd1b5" />
        <ellipse cx="-280" cy="44" rx="11" ry="8" fill="#fbd1b5" />
        <ellipse cx="-254" cy="98" rx="10" ry="7.5" fill="#fbd1b5" />
        {/* Leichter Manschettenschatten auf dem Handgelenk */}
        <path d="M-6 -70H34V108H-4Q-14 20 -6 -70Z" fill="#d27b5c" opacity="0.42" />

        {/* Kamel-Mantelärmel (Farben wie daniel.tsx: #b98a52 / #946a3a) */}
        <path d="M4 -98L740 -142V150L12 128Q-6 14 4 -98Z" fill="#b98a52" />
        {/* Obere sonnenbeschienene Fläche */}
        <path d="M4 -98L740 -142V-54L8 -26Z" fill="#cca068" />
        {/* Untere Schattenseite des Ärmels */}
        <path d="M10 54L740 44V150L12 128Z" fill="#946a3a" />
        {/* Sauberes Ärmelbündchen senkrecht zur Ärmelachse */}
        <path d="M4 -98H64L72 130L12 128Q-6 14 4 -98Z" fill="#946a3a" />
        <path d="M4 -98H64L66 -28L8 -26Z" fill="#b98a52" />
        {/* Mantelknopf am Ärmel */}
        <circle cx="118" cy="76" r="14" fill="#5a3b28" />
        <circle cx="114" cy="72" r="4.5" fill="#7c553b" />
      </g>

      {t > 0 && (
        <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.22} />
      )}
    </g>
  );
}

export type HandgelenkProps = {
  griff?:number; fall?:number;
  licht?: number;
  /** Optionaler eigener Hintergrund (z. B. für Labor in Shot 1.13) */
  hintergrund?: React.ReactNode;
  /** Ärmelfarben der gegriffenen Person (Standard: Felix' olivgrüne Jacke) */
  aermelFarbe?: string;
  aermelSchatten?: string;
  buendchenFarbe?: string;
  /** Hautfarben der gegriffenen Person (Standard: Felix / Lewis) */
  hautFarbe?: string;
  hautSchatten?: string;
  /** Hautfarben des greifenden Arms (Standard: V-1 / Erijon) */
  greiferHaut?: string;
  greiferSchatten?: string;
  /** Gegenstand: "handy" (3.26), "uhr" (1.13 Vance), "keins" oder eigenes SVG */
  gegenstand?: "handy" | "uhr" | "keins" | React.ReactNode;
};

/**
 * Wiederverwendbares Insert für den festen Griff ums Handgelenk:
 * - Shot 3.26: Felix' Arm von rechts oben, V-1 packt das Handgelenk, Handy rutscht heraus.
 * - Shot 1.13: Derselbe Ausschnitt für Vance (Anzugärmel, Hautfarbe, gegenstand="uhr").
 */
export function InsertHandgelenk({
  licht = 1,
  hintergrund,
  aermelFarbe = "#3b5249",
  aermelSchatten = "#273932",
  buendchenFarbe = "#23332c",
  hautFarbe = "#f3bca0",
  hautSchatten = "#d5886d",
  greiferHaut = "#e9ac86",
  greiferSchatten = "#c87c60",
  gegenstand = "handy", griff=1, fall=.64,
}: HandgelenkProps) {
  const p = parkPalette(licht);
  const t = clamp01(licht);

  return (
    <g>
      {/* Hintergrund (Standard: kühler Park; in 1.13 durch Labor-Hintergrund ersetzbar) */}
      {hintergrund ?? (
        <>
          <rect x="-200" y="-100" width="2320" height="1280" fill={p.rasenMitte} />
          <path d="M-200 -100H2120V300H-200Z" fill={p.rasenFern} />
          <path d="M1260 -100H2120V1180H1080Z" fill={p.weg} opacity="0.58" />
          <path d="M-200 790H2120V1180H-200Z" fill={p.rasenVorn} />
          <path d="M-200 440L2120 330V650L-200 740Z" fill={p.schatten} opacity="0.22" />
        </>
      )}

      {/* === EBENE 1: HINTERE TEILE VON V-1s GRIFF (Daumenbasis hinter dem Handgelenk) === */}
      <g transform={`translate(${1070-900*(1-griff)} ${430+120*(1-griff)}) rotate(36)`}>
        <path
          d="M-92 -106L62 -108Q90 -106 90 -84Q90 -64 62 -64L-92 -66Z"
          fill={greiferSchatten}
        />
      </g>

      {/* === EBENE 2: GEGRIFFENER ARM (Felix / Vance) VON RECHTS OBEN SCHRÄG ZUR MITTE === */}
      {/* Lokales System: -y = Richtung Schulter (rechts oben), +y = Richtung Hand (links unten) */}
      <g transform="translate(1070 430) rotate(36)">
        {/* 2a. Unterarm im Ärmel (kommt von rechts oben) */}
        <path d="M-116 -920H116L102 -136H-102Z" fill={aermelFarbe} />
        <path d="M32 -920H116L102 -136H26Z" fill={aermelSchatten} />
        {/* Ärmelbündchen sauber oberhalb des Handgelenks */}
        <rect x="-106" y="-198" width="212" height="64" rx="12" fill={buendchenFarbe} />
        <rect x="26" y="-198" width="80" height="64" rx="8" fill={aermelSchatten} opacity="0.55" />

        {/* 2b. Nacktes Handgelenk (y = -136 bis +135): genau hier greift V-1 zu */}
        <path d="M-76 -136H76L72 135H-72Z" fill={hautFarbe} />
        <path d="M22 -136H76L72 135H18Z" fill={hautSchatten} />
        <rect x="-76" y="-136" width="152" height="18" fill={hautSchatten} opacity="0.45" />

        {/* Optionaler Gegenstand „uhr“ (für Vance in Shot 1.13, sitzt am Handgelenk) */}
        {gegenstand === "uhr" && (
          <g transform="translate(0 -92)">
            <rect x="-80" y="-22" width="160" height="44" rx="8" fill="#8b96a6" />
            <rect x="20" y="-22" width="60" height="44" rx="6" fill="#636e7e" />
            <circle cx="-4" cy="0" r="36" fill="#d8b466" />
            <circle cx="-4" cy="0" r="28" fill="#f7f4e8" />
            <path d="M-4 0L-4 -18M-4 0L12 8" stroke="#242938" strokeWidth="4" strokeLinecap="round" />
            <path
              d="M-26 -24L-21 -38L-16 -24L-2 -19L-16 -14L-21 0L-26 -14L-40 -19Z"
              fill="#fff9dd"
            />
          </g>
        )}

        {/* 2c. Felix' Hand hängt sauber unterhalb des Griffs nach links unten (4 Finger + 1 Daumen) */}
        <path
          d="M-72 118H72Q88 162 84 224L74 260H-74L-84 218Q-86 164 -72 118Z"
          fill={hautFarbe}
        />
        <path d="M20 118H72Q88 162 84 224L74 260H18Z" fill={hautSchatten} />

        {/* Daumen (links an der Handfläche, spreizt sich nach außen ab) */}
        <g opacity="0"><path
          d="M-76 144Q-124 176 -152 228Q-166 254 -142 268Q-118 280 -100 248L-66 206Z"
          fill={hautFarbe}
        />
        <path
          d="M-100 248L-66 206L-74 234L-108 264Q-124 274 -140 268Q-122 272 -100 248Z"
          fill={hautSchatten}
        />

        </g>{/* Vier gespreizte Finger (Zeige-, Mittel-, Ring- und kleiner Finger hängen nach links unten) */}
        <path
          d="M-74 242L-106 374Q-112 400 -88 406Q-66 410 -58 384L-34 252Z"
          fill={hautFarbe}
        />
        <path
          d="M-46 250L-74 388Q-80 404 -88 406Q-66 410 -58 384L-34 252Z"
          fill={hautSchatten}
        />
        <path
          d="M-32 252L-38 406Q-38 432 -14 432Q10 432 10 406L12 252Z"
          fill={hautFarbe}
        />
        <path
          d="M-2 252L-4 414Q-6 430 -14 432Q10 432 10 406L12 252Z"
          fill={hautSchatten}
        />
        <path
          d="M16 250L34 390Q38 414 62 410Q84 406 78 380L54 244Z"
          fill={hautFarbe}
        />
        <path
          d="M42 246L64 386Q68 404 62 410Q84 406 78 380L54 244Z"
          fill={hautSchatten}
        />
        <path
          d="M52 238L92 344Q102 366 122 358Q140 350 132 326L82 220Z"
          fill={hautFarbe}
        />
        <path
          d="M72 226L116 334Q124 352 122 358Q140 350 132 326L82 220Z"
          fill={hautSchatten}
        />
        <path
          d="M-36 252L-34 268L-26 252ZM10 250L14 266L20 250ZM50 242L56 258L60 240Z"
          fill={hautSchatten}
          opacity="0.55"
        />

        {/* Druckschatten unter V-1s Griff auf Felix' Handgelenk */}
        <path d="M-74 70H74L72 98H-72Z" fill={hautSchatten} opacity="0.55" />
      </g>

      {/* === EBENE 3: FALLENDES HANDY (rutscht aus Felix' gespreizten Fingern nach unten) === */}
      {gegenstand === "handy" && (
        <g transform={`translate(${901-99*fall} ${663+745*fall*fall}) rotate(${34-56*fall})`}>
          <rect x="-56" y="-116" width="140" height="250" rx="22" fill={p.schatten} opacity="0.28" />
          <rect x="-66" y="-130" width="140" height="252" rx="22" fill="#2a3548" />
          <rect x="-74" y="-134" width="138" height="252" rx="22" fill="#141824" />
          <rect x="-62" y="-118" width="114" height="218" rx="13" fill="#dce7f2" />
          <rect x="-24" y="-110" width="36" height="9" rx="4.5" fill="#141824" />
          <rect x="-40" y="-78" width="68" height="12" rx="5" fill="#8ea3b8" />
          <rect x="-28" y="-56" width="44" height="7" rx="3.5" fill="#b4c4d4" />
          {[0, 1, 2].map((row) =>
            [-30, 0, 30].map((cx) => (
              <circle
                key={`${row}-${cx}`}
                cx={cx - 5}
                cy={-20 + row * 31}
                r="9.5"
                fill="#b8c9d8"
              />
            )),
          )}
          <circle cx="-5" cy="76" r="13.5" fill="#46a36e" />
          <path d="M-62 -18L28 -118H52V-82L-62 30Z" fill="#ffffff" opacity="0.34" />
        </g>
      )}
      {typeof gegenstand !== "string" && gegenstand}

      {gegenstand==="handy"&&<g transform="translate(1070 430) rotate(36)"><g transform={`rotate(${(1-Math.min(1,fall*4))*-61} -78 148)`}><path d="M-76 144Q-124 176 -152 228Q-166 254 -142 268Q-118 280 -100 248L-66 206Z" fill={hautFarbe}/></g></g>}
      <g transform={`translate(${-900*(1-griff)} ${120*(1-griff)})`}>
      {/* === EBENE 4: V-1s NACKTER ARM VON LINKS & NAHTLOSER GRIFF UMS HANDGELENK === */}
      {/* 4a. Ein durchgehender Unterarm + Handrücken: läuft exakt an die Knöchellinie (1046,329)->(963,441) */}
      <g>
        <path
          d="M-40 374L845 338Q946 330 1044 328L964 442Q895 496 810 510L-40 584Z"
          fill={greiferHaut}
        />
        {/* Flache Schattenkante an der Unterseite von Arm und Handgelenk */}
        <path
          d="M-40 508L816 446Q904 438 972 412L964 442Q895 496 810 510L-40 584Z"
          fill={greiferSchatten}
        />
      </g>

      {/* 4b. V-1s Daumen (oben, klar getrennt) und vier Finger fest um Felix' Handgelenk */}
      <g transform="translate(1070 430) rotate(36)">
        {/* Deutlicher Daumen oben am Handgelenk (klar oberhalb des Zeigefingers) */}
        <path
          d="M-118 -72Q-82 -118 -8 -114L62 -108Q90 -104 90 -84Q90 -66 60 -66L-44 -70L-106 -52Z"
          fill={greiferHaut}
        />
        <path
          d="M-46 -78L60 -74Q84 -74 90 -84Q88 -66 60 -66L-44 -70Z"
          fill={greiferSchatten}
        />
        <ellipse cx="68" cy="-86" rx="11" ry="8.5" fill="#f5caad" />

        {/* Nahtloser Knöchel-Übergang zwischen Handrücken und den vier Fingern */}
        <rect x="-94" y="-66" width="28" height="138" rx="12" fill={greiferHaut} />

        {/* Schattenfuge zwischen Daumen und Zeigefinger */}
        <path d="M-74 -68H76V-62H-74Z" fill={greiferSchatten} opacity="0.55" />

        {/* Vier klar getrennte Finger um die Vorderseite des Handgelenks */}
        {/* 1. Zeigefinger */}
        <rect x="-82" y="-64" width="166" height="32" rx="16" fill={greiferHaut} />
        <path d="M-74 -41H78Q82 -32 68 -32H-70Z" fill={greiferSchatten} />
        {/* 2. Mittelfinger */}
        <rect x="-84" y="-29" width="172" height="33" rx="16" fill={greiferHaut} />
        <path d="M-76 -5H82Q86 4 72 4H-72Z" fill={greiferSchatten} />
        {/* 3. Ringfinger */}
        <rect x="-82" y="7" width="166" height="32" rx="16" fill={greiferHaut} />
        <path d="M-74 30H78Q82 39 68 39H-70Z" fill={greiferSchatten} />
        {/* 4. Kleiner Finger */}
        <rect x="-78" y="42" width="154" height="30" rx="15" fill={greiferHaut} />
        <path d="M-70 63H70Q74 72 60 72H-66Z" fill={greiferSchatten} />

        {/* Schattenseite an den Fingerspitzen rechts (wo sie sich ums Handgelenk biegen) */}
        <path
          d="M64 -62H76Q86 -62 86 -46V54Q86 70 70 72H58Q70 4 64 -62Z"
          fill={greiferSchatten}
          opacity="0.4"
        />
      </g></g>

      {t > 0 && (
        <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.2} />
      )}
    </g>
  );
}

/**
 * Shot 3.25: V-1 von unten gesehen, vollkommen aufrecht, kalter Blick, kühles Licht.
 * Niedriger Horizont und asymmetrische Bäume links (wie im Parkset) erzeugen eine echte Untersicht.
 */
export function V1VonUnten({
  hub=1,
  licht = 1,
  sonnenstand = 0.8,
  pose,
}: {
  licht?: number;
  sonnenstand?: number;
  pose?: Partial<Pose>; hub?:number;
}) {
  const p = parkPalette(licht);
  const t = clamp01(licht);
  const s = clamp01(sonnenstand);

  return (
    <g>
      {/* Hoher, kühler Himmel */}
      <rect x="-200" y="-100" width="2320" height="1280" fill={p.himmelOben} />
      <rect x="-200" y="255" width="2320" height="275" fill={p.himmelMitte} />
      <rect x="-200" y="510" width="2320" height="255" fill={p.himmelUnten} />
      <rect x="-200" y="740" width="2320" height="160" fill={p.horizont} />

      {/* Blasse tiefe Sonne links hinter den Bäumen */}
      <circle cx="440" cy={705 + s * 55} r="165" fill={p.sonneHauch} opacity="0.28" />
      <circle cx="440" cy={705 + s * 55} r="102" fill={p.sonneRing} opacity="0.45" />
      <circle cx="440" cy={705 + s * 55} r="58" fill={p.sonne} />

      {/* Ferne Park-Silhouetten tief im Bild */}
      <path
        d="M-200 842Q260 792 540 832Q920 784 1340 828Q1650 788 2120 822V1180H-200Z"
        fill={p.ferneHuegel}
      />
      <path
        d="M-200 906Q380 864 780 902Q1260 860 2120 896V1180H-200Z"
        fill={p.ferneBuesche}
      />
      <path
        d="M1530 920Q1545 770 1685 735Q1815 705 1965 765V1080H1530Z"
        fill={p.mittelBuesche}
      />

      {/* Vorderer Baum links kippt in der Untersicht leicht nach innen */}
      <path d="M-40 1080L88 -60H290L184 1080Z" fill={p.stamm} />
      <path d="M-40 1080L88 -60H148L36 1080Z" fill={p.stammLicht} />
      <path d="M236 -60H290L184 1080H136Z" fill={p.stammTief} />
      <path d="M250 180Q460 110 735 12L752 46Q475 162 246 250Z" fill={p.stamm} />
      <path
        d="M-60 -60H960Q850 135 635 208Q395 292 140 264L-60 220Z"
        fill={p.laubVornTief}
      />
      <path
        d="M-60 -60H810Q700 105 495 162Q260 226 -60 164Z"
        fill={p.laubVornMitte}
      />
      <path
        d="M-40 -60H620Q510 66 325 106Q130 144 -40 94Z"
        fill={p.laubVornHell}
      />

      {/* Oberkante der Parkbank ganz tief im Bild als Bodenanker */}
      <rect x="440" y="962" width="1040" height="44" rx="6" fill={p.bankHolz} />
      <rect x="440" y="962" width="1040" height="12" rx="3" fill={p.bankHolzHell} />
      <rect x="440" y="1022" width="1040" height="62" fill={p.bankHolzTief} />

      {/* V-1 steht vollkommen aufrecht, ragt groß in den kalten Himmel */}
      <g transform={`translate(960 ${1835+352*(1-hub)}) scale(2.14)`}>
        <ErijonFigur
          pose={{
            ...mimik.kalt,
            blickX: 0,
            blickY: 0.72,
            kopfNeigung: 0,
            koerperNeigung: 0,
            armLinksSchulter: 4,
            armRechtsSchulter: 4,
            armLinksEllbogen: -2,
            armRechtsEllbogen: -2,
            ...pose,
          }}
        />
      </g>

      {t > 0 && (
        <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.2} />
      )}
    </g>
  );
}
