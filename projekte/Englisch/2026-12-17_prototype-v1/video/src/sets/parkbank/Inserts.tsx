// Inserts und Spezial-Einstellung (3.25 von unten) für das Parkbank-Set in Stil B.
// Keine Konturen, keine Verläufe, keine Texturen; Licht konsistent von links.

import { ErijonFigur } from "../../figuren/stilB/erijon";
import { mimik, type Pose } from "../../figuren/typen";
import { clamp01, parkPalette } from "./Farben";

/** Shot 3.06: Abgegriffenes Buchcover „PARADISE LOST / John Milton“ in V-1s Händen. */
export function InsertBuch({ licht = 0 }: { licht?: number }) {
  const p = parkPalette(licht);
  const t = clamp01(licht);

  return (
    <g>
      {/* Warmer Park-Hintergrund (Banklatten und besonnte Wiese, stark vereinfacht) */}
      <rect x="-200" y="-100" width="2320" height="1280" fill={p.rasenMitte} />
      <path d="M-200 -100H2120V310H-200Z" fill={p.rasenFern} />
      <path d="M-200 120L2120 40V380L-200 470Z" fill={p.rasenLicht} opacity="0.34" />
      {/* Bank-Sitzfläche im unteren Hintergrund */}
      <rect x="-200" y="640" width="2320" height="135" fill={p.bankHolzHell} />
      <rect x="-200" y="775" width="2320" height="18" fill={p.bankHolzTief} />
      <rect x="-200" y="793" width="2320" height="155" fill={p.bankHolz} />
      <rect x="-200" y="948" width="2320" height="232" fill={p.bankHolzTief} />

      {/* Schatten des Buchs und der Hände auf die Bank nach rechts-unten */}
      <path
        d="M720 265L1330 235L1465 985L820 1040Z"
        fill={p.schatten}
        opacity="0.34"
      />

      {/* Bloße Unterarme von V-1 (Kurzarm-Shirt, Arme kommen sauber von unten links/rechts) */}
      <g>
        <path d="M95 1080L565 680L715 790L395 1080Z" fill="#e9ac86" />
        <path d="M250 1080L640 738L715 790L395 1080Z" fill="#c87c60" />

        <path d="M1825 1080L1355 680L1205 790L1525 1080Z" fill="#e9ac86" />
        <path d="M1825 1080L1355 680L1295 724L1705 1080Z" fill="#c87c60" />
      </g>

      {/* Finger hinter dem Buch (halten Buchrücken und Seitenblock) */}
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
        {/* Hinterer Deckel & Papierblock rechts (Seitenstärke) */}
        <rect x="-268" y="-382" width="566" height="786" rx="12" fill="#59201c" />
        <path d="M250 -366H288Q294 -366 294 -358V382Q294 390 286 390H250Z" fill="#f3ead2" />
        <rect x="262" y="-360" width="4" height="742" fill="#d9c8a5" />
        <rect x="274" y="-360" width="4" height="742" fill="#e5d7b8" />
        <rect x="284" y="-360" width="4" height="742" fill="#cbb68e" />
        <path d="M-252 380H286L278 396H-246Z" fill="#d8c59e" />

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

        {/* Abgegriffene Kanten und umgeknicktes Eselsohr oben rechts */}
        {/* Freigelegte helle Papierseite oben rechts */}
        <path d="M196 -396H262V-330Z" fill="#f3ead2" />
        {/* Schatten unter der umgeklappten Ecke */}
        <path d="M196 -396L262 -330L198 -314L184 -384Z" fill="#5e211c" opacity="0.55" />
        {/* Umgeklappte weinrote/helle Innenseite des Deckels */}
        <path d="M196 -396L262 -330H196Z" fill="#d9c39b" />

        {/* Abgewetzte Stellen an Ecken und Kanten */}
        <path d="M-278 352L-238 384H-284Z" fill="#c7a582" opacity="0.6" />
        <path d="M222 384L262 346V384Z" fill="#bfa17e" opacity="0.55" />
        <path d="M-140 374H30L18 384H-152Z" fill="#b36557" opacity="0.65" />
        <path d="M-192 -396H-72L-88 -385H-196Z" fill="#b36557" opacity="0.55" />

        {/* Goldener Rahmen (flache Balken, großzügig um die Typografie) */}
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

        {/* Titel: PARADISE LOST (sauber innerhalb des Rahmens mit Luft) */}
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

      {t > 0 && <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.22} />}
    </g>
  );
}

/** Shot 3.13: V-1s Hand liegt auf der Bank, fast an De Laceys Arm, berührt ihn aber nicht. */
export function InsertHandBank({ licht = 0 }: { licht?: number }) {
  const p = parkPalette(licht);
  const t = clamp01(licht);

  return (
    <g>
      {/* Warme Parkwiese im oberen Bildstreifen hinter der Bank */}
      <rect x="-200" y="-100" width="2320" height="340" fill={p.rasenFern} />
      <path d="M-200 95L2120 45V240H-200Z" fill={p.rasenMitte} />
      <path d="M-200 135L1150 92L1260 220H-200Z" fill={p.rasenLicht} opacity="0.34" />

      {/* Drei breite hölzerne Bankplanken (Aufsicht / schräg von oben) */}
      <rect x="-200" y="220" width="2320" height="225" fill={p.bankHolzHell} />
      <rect x="-200" y="418" width="2320" height="27" fill={p.bankHolz} />
      <rect x="-200" y="445" width="2320" height="26" fill={p.bankHolzTief} />

      {/* Mittlere Hauptplanke */}
      <rect x="-200" y="471" width="2320" height="290" fill={p.bankHolzHell} />
      {/* Warmer Sonnenfleck über die Holzmitte (betont die kleine Lücke zwischen Hand und Arm) */}
      <path d="M840 471H1160L1100 761H780Z" fill={p.sonneRing} opacity="0.24" />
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

      {/* Schlagschatten beider Arme auf das Holz (einheitlich nach rechts-vorn) */}
      <path
        d="M-40 658L740 622Q905 630 985 674Q1005 718 955 760L760 778L-40 818Z"
        fill={p.schatten}
        opacity="0.34"
      />
      <path
        d="M1125 660L2020 355V795L1255 835Q1120 792 1125 660Z"
        fill={p.schatten}
        opacity="0.36"
      />

      {/* LINKS: V-1s bloßer Unterarm und ruhige Hand auf der Bank (Fingerspitzen bei x ≈ 960) */}
      <g>
        <path d="M-40 464L605 512L595 696L-40 726Z" fill="#e9ac86" />
        <path d="M-40 648L598 634L595 696L-40 726Z" fill="#c87c60" />

        {/* Handrücken & entspannte Finger (stoppen kurz vor De Laceys Mantelarm) */}
        <path
          d="M575 510L752 504Q806 504 834 534L926 536Q954 538 954 562Q954 586 922 586L832 586L936 596Q960 600 958 624Q956 646 926 646L824 640L912 656Q938 662 934 684Q930 704 900 700L798 688L860 710Q880 720 872 740Q864 756 834 748L710 722Q636 712 575 698Z"
          fill="#e9ac86"
        />
        {/* Daumen leicht nach oben abgespreizt */}
        <path
          d="M632 516Q702 470 784 464Q820 462 824 488Q826 512 784 520L686 538Z"
          fill="#e9ac86"
        />
        {/* Flache Schatten an der Unterseite */}
        <path
          d="M575 666L718 688L832 720Q862 728 872 740Q864 756 834 748L710 722Q636 712 575 698Z"
          fill="#c87c60"
        />
        <path
          d="M818 576L924 576Q944 576 952 566Q950 586 922 586L822 588Z"
          fill="#c87c60"
        />
        <path
          d="M814 630L928 636Q948 636 956 626Q952 646 926 646L818 642Z"
          fill="#c87c60"
        />
        <path
          d="M790 678L902 690Q924 692 932 684Q926 704 900 700L792 690Z"
          fill="#c87c60"
        />
        <ellipse cx="934" cy="558" rx="12" ry="9" fill="#f5caad" />
        <ellipse cx="938" cy="618" rx="12" ry="9" fill="#f5caad" />
        <ellipse cx="914" cy="676" rx="11" ry="8" fill="#f5caad" />
      </g>

      {/* KLARE LÜCKE: x ≈ 960 bis x ≈ 1062 — fast berührt, aber nicht berührt */}

      {/* RECHTS: De Laceys Arm im Kamelmantel, ruht ruhig auf der Bank */}
      <g>
        {/* De Laceys entspannte Hand, ruht leicht abgewinkelt auf der vorderen Planke */}
        <path
          d="M1132 612L1086 672Q1070 698 1084 726L1112 778Q1124 798 1144 790Q1162 782 1154 758L1136 718L1168 784Q1180 806 1200 798Q1218 790 1208 764L1182 710L1214 774Q1226 794 1244 784Q1260 774 1250 748L1218 686L1246 738Q1258 756 1274 746Q1288 736 1278 712L1242 632Z"
          fill="#f2b08a"
        />
        {/* Daumen liegt entspannt seitlich Richtung Bankmitte */}
        <path
          d="M1118 634Q1074 662 1064 698Q1060 722 1082 726Q1104 728 1118 702L1142 664Z"
          fill="#f2b08a"
        />
        {/* Schattenfläche rechts/unten an den Fingern */}
        <path
          d="M1176 704L1214 774Q1226 792 1244 784Q1258 776 1250 748L1218 686L1246 738Q1258 754 1274 746Q1288 736 1278 712L1242 632L1208 648Z"
          fill="#d27b5c"
        />
        <path
          d="M1134 718L1168 784Q1178 802 1196 798Q1186 780 1168 742L1148 708Z"
          fill="#d27b5c"
        />

        {/* Kamel-Mantelärmel von De Lacey (liegt ruhig schräg von oben rechts auf der Bank) */}
        <path
          d="M1078 524L1980 218V516L1142 710Q1086 626 1078 524Z"
          fill="#b98a52"
        />
        {/* Obere sonnenbeschienene Kante des Mantels */}
        <path d="M1078 524L1980 218V306L1094 584Z" fill="#cca068" />
        {/* Untere Schattenseite des Mantelärmels */}
        <path d="M1114 646L1980 412V516L1142 710Z" fill="#946a3a" />
        {/* Klare Ärmelmanschette */}
        <path
          d="M1078 524L1136 504L1196 698L1142 710Q1086 626 1078 524Z"
          fill="#946a3a"
        />
        <path d="M1078 524L1136 504L1154 566L1094 584Z" fill="#b98a52" />
        {/* Mantelknopf */}
        <circle cx="1244" cy="616" r="14" fill="#5a3b28" />
        <circle cx="1240" cy="612" r="4.5" fill="#7c553b" />
      </g>

      {t > 0 && <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.22} />}
    </g>
  );
}

/** Shot 3.26: V-1s Hand packt Felix' Handgelenk, das Handy rutscht ihm aus den Fingern. */
export function InsertHandgelenk({ licht = 1 }: { licht?: number }) {
  const p = parkPalette(licht);
  const t = clamp01(licht);

  return (
    <g>
      {/* Kühler Park-Hintergrund (vereinfachtes Gras und Kiesweg) */}
      <rect x="-200" y="-100" width="2320" height="1280" fill={p.rasenMitte} />
      <path d="M-200 -100H2120V320H-200Z" fill={p.rasenFern} />
      <path d="M1260 -100H2120V1180H1080Z" fill={p.weg} opacity="0.58" />
      <path d="M-200 780H2120V1180H-200Z" fill={p.rasenVorn} />
      <path d="M-200 440L2120 350V660L-200 740Z" fill={p.schatten} opacity="0.24" />

      {/* RECHTS: Felix' Unterarm in olivgrüner Freizeitjacke (Farben wie Lewis.tsx) */}
      <g>
        <path d="M2020 270L1170 432L1210 645L2020 595Z" fill="#3b5249" />
        <path d="M2020 475L1192 566L1210 645L2020 595Z" fill="#273932" />
        <path d="M1170 432L1242 418L1280 638L1210 645Z" fill="#23332c" />

        {/* Felix' Handgelenk und geöffnete, erschrockene Hand (haut: #f3bca0 / #d5886d) */}
        <path d="M1195 456L842 505L858 648L1220 622Z" fill="#f3bca0" />
        <path d="M1208 564L850 594L858 648L1220 622Z" fill="#d5886d" />

        {/* Handfläche & abrutschende, gespreizte Finger von Felix */}
        <path
          d="M1040 508L1178 486Q1258 486 1304 544L1372 640Q1390 670 1364 686Q1338 700 1312 668L1254 590L1314 700Q1330 732 1302 746Q1274 758 1252 724L1194 624L1234 736Q1246 766 1218 776Q1190 784 1174 750L1126 642L1144 734Q1152 762 1126 768Q1102 774 1090 742L1044 626Z"
          fill="#f3bca0"
        />
        {/* Sanfte Schattenkante nur auf der Unterseite der Finger */}
        <path
          d="M1248 594L1312 668Q1338 698 1364 686Q1342 702 1316 680L1242 606Z"
          fill="#d5886d"
        />
        <path
          d="M1188 632L1252 724Q1274 754 1302 746Q1276 762 1244 732L1182 644Z"
          fill="#d5886d"
        />
        <path
          d="M1126 642L1174 750Q1190 780 1218 776Q1190 788 1166 756L1118 652Z"
          fill="#d5886d"
        />
      </g>

      {/* DAS HANDY: rutscht gerade aus Felix' gespreizten Fingern nach unten */}
      <g transform="translate(1224 832) rotate(22)">
        <rect x="-64" y="-128" width="152" height="274" rx="22" fill={p.schatten} opacity="0.28" />
        <rect x="-74" y="-142" width="152" height="278" rx="22" fill="#2a3548" />
        <rect x="-82" y="-146" width="150" height="278" rx="22" fill="#141824" />
        <rect x="-70" y="-130" width="126" height="244" rx="13" fill="#dce7f2" />
        <rect x="-26" y="-122" width="38" height="10" rx="5" fill="#141824" />
        <rect x="-46" y="-88" width="78" height="14" rx="5" fill="#8ea3b8" />
        <rect x="-34" y="-62" width="54" height="8" rx="4" fill="#b4c4d4" />
        {[0, 1, 2].map((row) =>
          [-34, 0, 34].map((cx) => (
            <circle
              key={`${row}-${cx}`}
              cx={cx - 6}
              cy={-20 + row * 34}
              r="11"
              fill="#b8c9d8"
            />
          )),
        )}
        <circle cx="-6" cy="84" r="15" fill="#46a36e" />
        <path d="M-70 -20L32 -130H56V-92L-70 34Z" fill="#ffffff" opacity="0.34" />
      </g>

      {/* LINKS: V-1s bloßer Unterarm und fester Griff um Felix' Handgelenk */}
      <g>
        <path d="M-40 390L790 462L774 662L-40 692Z" fill="#e9ac86" />
        <path d="M-40 588L782 582L774 662L-40 692Z" fill="#c87c60" />

        {/* V-1s Daumen greift von unten fest um Felix' Handgelenk */}
        <path
          d="M724 618L928 614Q976 614 980 652Q982 688 930 692L736 688Z"
          fill="#c87c60"
        />
        <path
          d="M744 624L922 622Q956 624 960 646Q932 650 746 648Z"
          fill="#e9ac86"
        />

        {/* V-1s Handrücken und vier Finger klammern sich von oben fest um das Handgelenk */}
        <path
          d="M694 456L846 426Q910 416 958 446L1042 462Q1078 474 1068 516L1044 624Q1034 660 998 654Q968 648 972 612L984 532L962 630Q952 666 916 660Q886 654 890 618L902 536L880 632Q870 668 834 662Q804 656 808 620L818 544L796 626Q786 660 752 652Q724 644 728 608L738 548Z"
          fill="#e9ac86"
        />
        <path d="M982 486L964 620Q966 646 984 650L1002 492Z" fill="#c87c60" />
        <path d="M900 492L882 624Q884 650 902 654L920 498Z" fill="#c87c60" />
        <path d="M816 500L798 626Q800 652 818 656L836 506Z" fill="#c87c60" />
        <path d="M1066 492L1086 496L1062 636L1038 638Z" fill="#b46a52" opacity="0.45" />
      </g>

      {t > 0 && <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.2} />}
    </g>
  );
}

/**
 * Shot 3.25: V-1 von unten gesehen, vollkommen aufrecht, kalter Blick, kühles Licht.
 * Niedriger Horizont und asymmetrische Bäume links (wie im Parkset) erzeugen eine echte Untersicht.
 */
export function V1VonUnten({
  licht = 1,
  sonnenstand = 0.8,
  pose,
}: {
  licht?: number;
  sonnenstand?: number;
  pose?: Partial<Pose>;
}) {
  const p = parkPalette(licht);
  const t = clamp01(licht);
  const s = clamp01(sonnenstand);

  return (
    <g>
      {/* Hoher, kühler Himmel (über 75 % des Bildes -> echte Untersicht) */}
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
      {/* Ferne Baumkrone rechts (wie im Parkset) */}
      <path
        d="M1530 920Q1545 770 1685 735Q1815 705 1965 765V1080H1530Z"
        fill={p.mittelBuesche}
      />

      {/* Vorderer Baum links kippt in der Untersicht leicht nach innen, Krone ragt über V-1 */}
      <path d="M-40 1080L88 -60H290L184 1080Z" fill={p.stamm} />
      <path d="M-40 1080L88 -60H148L36 1080Z" fill={p.stammLicht} />
      <path d="M236 -60H290L184 1080H136Z" fill={p.stammTief} />
      {/* Großer Ast und asymmetrische Krone von links oben ins Bild */}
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
      <g transform="translate(960 1835) scale(2.14)">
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

      {/* Kühle Gesamtstimmung nach 3.25 */}
      {t > 0 && <rect x="-200" y="-100" width="2320" height="1280" fill={p.stimmung} opacity={t * 0.2} />}
    </g>
  );
}
