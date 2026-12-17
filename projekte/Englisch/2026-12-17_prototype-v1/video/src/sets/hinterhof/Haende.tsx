import type React from "react";
import { useCurrentFrame } from "remotion";
import { gasse } from "./Gasse";

export type V1HaendePOVProps = {
  /** Straßenschmutz auf Handflächen und Fingern (Shot 2.13: true, Shot 1.07: false) */
  schmutzig?: boolean;
  /** Zittern der Hände (0 bis 1), deterministisch über useCurrentFrame ohne Math.random */
  zittern?: number;
  /** Anheben ins Bild (0 = tief am Rand, 1 = voll erhoben im Blickfeld) */
  heben?: number;
  /** Hintergrund hinter den Händen (2.13: <AsphaltPOV />, 1.07: helles Laborlicht) */
  hintergrund?: React.ReactNode;
  /** Hautfarbe (Standard: Erijons Tag-Farbe aus stilB/erijon.tsx) */
  haut?: string;
  /** Schattenfarbe der Haut */
  schatten?: string;
  /** Helle Hautfläche */
  licht?: string;
  /** Ärmelfarbe unten am Bildrand (Standard: V-1s helles Shirt) */
  aermel?: string;
  /** Ärmelschatten */
  aermelSchatten?: string;
};

/**
 * Nasser Asphalt aus der Ich-Perspektive nach unten (Hintergrund für Shot 2.13).
 * Reine Stil-B-Flächengrafik: einfarbige Flächen, keine Verläufe, keine Texturen.
 */
export function AsphaltPOV() {
  return (
    <g>
      <rect width="1920" height="1080" fill="#3a4554" />
      {/* Leicht abgedunkelte Zonen oben und unten */}
      <path d="M0 0H1920V250L0 310Z" fill="#313b48" />
      <path d="M0 840L1920 790V1080H0Z" fill="#2d3643" />

      {/* Flache Asphalt-Fuge / Regenrinne schräg im oberen Drittel */}
      <path d="M0 244L1920 198V212L0 258Z" fill="#252e3a" />
      <path d="M0 258L1920 212V220L0 266Z" fill="#4f5d70" opacity="0.6" />

      {/* Große flache Pfütze links-mittig mit kühler Himmelsspiegelung */}
      <path
        d="M170 390Q380 316 690 342Q960 364 1030 486Q985 636 690 658Q350 676 196 574Q110 500 170 390Z"
        fill={gasse.spiegelung}
      />
      <path
        d="M276 418Q496 364 764 402Q888 424 912 496Q762 562 490 546Q300 534 276 418Z"
        fill={gasse.spiegelungHell}
        opacity="0.7"
      />

      {/* Zweite flache Pfütze rechts */}
      <path
        d="M1240 432Q1490 378 1756 440Q1864 510 1796 636Q1662 720 1420 698Q1196 668 1170 554Q1156 474 1240 432Z"
        fill={gasse.spiegelung}
      />
      <path
        d="M1324 468Q1524 432 1696 488Q1710 564 1564 596Q1384 606 1310 538Z"
        fill={gasse.spiegelungHell}
        opacity="0.62"
      />

      {/* Wenige kleine flache Pfützensplitter & dunkle Steinchen (Stil B) */}
      <path
        d="M840 760Q965 734 1110 764Q1062 824 934 818Q844 812 840 760Z"
        fill={gasse.spiegelung}
        opacity="0.82"
      />
      <path
        d="M88 732Q188 712 296 742Q252 794 144 786Z"
        fill={gasse.spiegelung}
        opacity="0.68"
      />
      {[
        [390, 294, 14, 7],
        [1140, 312, 18, 8],
        [1560, 276, 12, 6],
        [635, 728, 16, 7],
        [1360, 810, 14, 7],
        [240, 858, 18, 8],
      ].map(([x, y, w, h], i) => (
        <rect
          key={i}
          x={x}
          y={y}
          width={w}
          height={h}
          rx="3"
          fill="#262f3b"
          opacity="0.72"
        />
      ))}
    </g>
  );
}

/**
 * Eine offene Hand in Ich-Perspektive (Standard: linke Hand, Daumen rechts / innen).
 * Für die rechte Hand spiegeln wir nur die Grundform; Schmutzflecken werden je Seite
 * asymmetrisch und streifig aufgetragen (Stil B, keine symmetrischen Kreise).
 */
function OffeneHandPOV({
  haut,
  schatten,
  licht,
  aermel,
  aermelSchatten,
  schmutzig,
  seite,
}: {
  haut: string;
  schatten: string;
  licht: string;
  aermel: string;
  aermelSchatten: string;
  schmutzig: boolean;
  seite: "links" | "rechts";
}) {
  const gespiegelt = seite === "rechts";
  return (
    <g>
      <g transform={gespiegelt ? "scale(-1 1)" : undefined}>
        {/* Unterarm */}
        <path
          d="M-74 320L-64 38Q-60 -6 -44 -26H52Q68 -6 72 40L92 320Z"
          fill={haut}
        />
        {/* Seitlicher Unterarmschatten */}
        <path
          d="M28 -24H52Q68 -6 72 40L92 320H46L34 42Z"
          fill={schatten}
        />
        {/* T-Shirt-Ärmelansatz am unteren Bildrand */}
        <path d="M-110 248L116 234L136 380H-126Z" fill={aermel} />
        <path d="M36 238L116 234L136 380H54Z" fill={aermelSchatten} />

        {/* Handfläche (geöffnet, leicht nach innen gedreht) */}
        <path
          d="M-66 16
             C-94 -28 -106 -96 -98 -166
             C-92 -200 -72 -214 -44 -220
             L56 -214
             C86 -204 100 -176 98 -130
             C96 -74 86 -22 62 22
             Q4 40 -66 16Z"
          fill={haut}
        />

        {/* Kleiner Finger (außen, schlanker) */}
        <path
          d="M-98 -162
             L-124 -296
             Q-128 -324 -105 -326
             Q-84 -326 -80 -300
             L-62 -174Z"
          fill={haut}
        />
        {/* Ringfinger */}
        <path
          d="M-65 -194
             L-76 -372
             Q-76 -404 -50 -404
             Q-26 -404 -24 -374
             L-20 -200Z"
          fill={haut}
        />
        {/* Mittelfinger */}
        <path
          d="M-22 -206
             L-14 -398
             Q-12 -432 14 -430
             Q40 -428 38 -396
             L28 -206Z"
          fill={haut}
        />
        {/* Zeigefinger */}
        <path
          d="M28 -202
             L56 -370
             Q62 -400 88 -394
             Q110 -388 104 -360
             L76 -186Z"
          fill={haut}
        />
        {/* Daumen (innen, sanft gewölbt) */}
        <path
          d="M70 -116
             L144 -202
             Q164 -226 182 -208
             Q196 -192 178 -166
             L100 -52
             Q84 -30 62 -40Z"
          fill={haut}
        />

        {/* Dezente Stil-B-Schatten zwischen den Fingern & in der Handfläche */}
        <path
          d="M-74 -182Q-70 -170 -56 -176L-64 -202Z
             M-26 -204Q-18 -188 -8 -200L-16 -220Z
             M24 -202Q34 -186 46 -196L34 -216Z"
          fill={schatten}
        />
        {/* Handflächen-Linien & Daumenballen-Schatten */}
        <path
          d="M-58 -150Q-6 -166 52 -142Q14 -146 -58 -150Z"
          fill={schatten}
          opacity="0.65"
        />
        <path
          d="M-40 -106Q14 -116 58 -84Q20 -94 -40 -106Z"
          fill={schatten}
          opacity="0.58"
        />
        <path
          d="M64 -114C88 -98 94 -50 72 -10L56 12C66 -28 66 -74 50 -104Z"
          fill={schatten}
          opacity="0.62"
        />
        {/* Helle Fingerkanten */}
        <path
          d="M-54 -388Q-42 -390 -36 -374L-42 -328L-56 -330Z
             M10 -416Q22 -414 26 -398L22 -348L8 -350Z
             M78 -382Q90 -378 92 -362L80 -318L66 -322Z"
          fill={licht}
          opacity="0.58"
        />
      </g>

      {/* Asymmetrischer Straßenschmutz für Shot 2.13 (streifige, schräge Schürfspuren statt runder Punkte) */}
      {schmutzig && seite === "links" && (
        <g>
          {/* Schräger Asphalt-Abrieb quer über den Handballen außen */}
          <path
            d="M-84 -68L-20 -116L6 -92L-42 -38L-66 4L-92 -28Z"
            fill="#4b4e57"
            opacity="0.68"
          />
          <path
            d="M-76 -44L-34 -78L-18 -64L-54 -22Z"
            fill="#343842"
            opacity="0.58"
          />
          {/* Leichte Schmutzspur oben an der Handfläche Richtung Zeige-/Mittelfinger */}
          <path
            d="M-8 -188L58 -174L48 -144L-22 -156Z"
            fill="#5c5956"
            opacity="0.52"
          />
          {/* Vereinzelte Abriebspuren an 3 Fingern (nicht an allen wie Nagellack) */}
          <path
            d="M-68 -314L-32 -326L-28 -282L-64 -268Z"
            fill="#4f515a"
            opacity="0.6"
          />
          <path
            d="M-12 -368L34 -378L30 -326L-16 -318Z"
            fill="#464952"
            opacity="0.62"
          />
          <path
            d="M52 -316L94 -304L84 -264L46 -278Z"
            fill="#5a5856"
            opacity="0.52"
          />
          {/* Schmaler Kratzer/Streifen am Daumenballen */}
          <path
            d="M116 -146L156 -178L164 -162L126 -128Z"
            fill="#52535b"
            opacity="0.54"
          />
        </g>
      )}

      {schmutzig && seite === "rechts" && (
        <g>
          {/* Schräger Abrieb am unteren rechten Handballen & Innenfläche (anders als links!) */}
          <path
            d="M-14 -138L66 -156L82 -118L18 -86L-24 -104Z"
            fill="#4e5058"
            opacity="0.64"
          />
          <path
            d="M18 -58L82 -82L92 -42L44 10L12 -14Z"
            fill="#3d414b"
            opacity="0.62"
          />
          <path
            d="M36 -38L72 -52L64 -20L34 -8Z"
            fill="#2f333c"
            opacity="0.55"
          />
          {/* Leichte Schmutzspuren an Zeigefinger, Mittelfinger und kleinem Finger */}
          <path
            d="M-92 -310L-56 -324L-46 -278L-80 -266Z"
            fill="#4b4d55"
            opacity="0.6"
          />
          <path
            d="M-32 -356L12 -366L16 -322L-26 -312Z"
            fill="#585654"
            opacity="0.56"
          />
          <path
            d="M78 -254L114 -266L108 -232L74 -222Z"
            fill="#4b4d55"
            opacity="0.55"
          />
          {/* Kurze Staubspur am Handgelenk */}
          <path
            d="M-26 32L24 18L30 42L-18 54Z"
            fill="#555453"
            opacity="0.45"
          />
        </g>
      )}
    </g>
  );
}

/**
 * Wiederverwendbare POV-Hände von V-1 (Shot 2.13 im Hinterhof UND später Shot 1.07 im Labor).
 * Gleicher Bildausschnitt, über `schmutzig` und `hintergrund` für beide Szenen nutzbar.
 */
export function V1HaendePOV({
  schmutzig = true,
  zittern = 0,
  heben = 1,
  hintergrund,
  haut = "#e9ac86",
  schatten = "#c87c60",
  licht = "#f3c09f",
  aermel = "#fffbe1",
  aermelSchatten = "#dedcca",
}: V1HaendePOVProps) {
  const frame = useCurrentFrame();
  const z = Math.max(0, Math.min(1, zittern));
  const t = frame / 30;
  // Deterministisches Zittern ohne Math.random
  const lx = z > 0 ? Math.sin(t * 21 + 0.4) * 5.5 * z : 0;
  const ly = z > 0 ? Math.cos(t * 17 + 1.1) * 4.5 * z : 0;
  const rx = z > 0 ? Math.sin(t * 19 + 2.2) * 5.5 * z : 0;
  const ry = z > 0 ? Math.cos(t * 23 + 0.7) * 4.5 * z : 0;
  const yOffset = (1 - Math.max(0, Math.min(1, heben))) * 440;

  return (
    <svg width="1920" height="1080" viewBox="0 0 1920 1080">
      {hintergrund ?? <AsphaltPOV />}

      {/* Linke Hand von unten links */}
      <g
        transform={`translate(${(620 + lx).toFixed(1)} ${(868 + ly + yOffset).toFixed(1)}) rotate(13) scale(1.16)`}
      >
        <OffeneHandPOV
          haut={haut}
          schatten={schatten}
          licht={licht}
          aermel={aermel}
          aermelSchatten={aermelSchatten}
          schmutzig={schmutzig}
          seite="links"
        />
      </g>

      {/* Rechte Hand von unten rechts */}
      <g
        transform={`translate(${(1300 + rx).toFixed(1)} ${(874 + ry + yOffset).toFixed(1)}) rotate(-13) scale(1.16)`}
      >
        <OffeneHandPOV
          haut={haut}
          schatten={schatten}
          licht={licht}
          aermel={aermel}
          aermelSchatten={aermelSchatten}
          schmutzig={schmutzig}
          seite="rechts"
        />
      </g>
    </svg>
  );
}

export type V1HaendeHandyProps = {
  /** Leichter Straßenschmutz an V-1s Händen (Standard true) */
  schmutzig?: boolean;
  /** Leichtes Zittern (0 bis 1) */
  zittern?: number;
  /** Optionaler eigener Hintergrund */
  hintergrund?: React.ReactNode;
};

/**
 * Shot 2.09 · INSERT: V-1s Hände halten das aufgehobene Handy vorsichtig hin wie ein Geschenk.
 * Beide Hände schalen sich geschlossen von unten und den Seiten um das Smartphone –
 * reine Stil-B-Flächengrafik (keine Konturen, keine Verläufe, keine Texturen).
 */
export function V1HaendeHandy({
  schmutzig = true,
  zittern = 0,
  hintergrund,
}: V1HaendeHandyProps) {
  const frame = useCurrentFrame();
  const z = Math.max(0, Math.min(1, zittern));
  const t = frame / 30;
  const dx = z > 0 ? Math.sin(t * 16 + 0.3) * 4 * z : 0;
  const dy = z > 0 ? Math.cos(t * 13 + 0.9) * 3.5 * z : 0;

  const haut = "#e9ac86";
  const schatten = "#c87c60";
  const licht = "#f3c09f";
  const aermel = "#fffbe1";
  const aermelSchatten = "#dedcca";

  return (
    <svg width="1920" height="1080" viewBox="0 0 1920 1080">
      {/* Hintergrund: stark vereinfachter, ruhiger Hinterhof im Ausschnitt */}
      {hintergrund ?? (
        <g>
          <rect width="1920" height="680" fill={gasse.wand} />
          <rect width="460" height="680" fill={gasse.metallHell} opacity="0.45" />
          <rect x="460" width="28" height="680" fill={gasse.metall} opacity="0.45" />
          <rect y="590" width="1920" height="90" fill={gasse.sockel} />
          <rect y="680" width="1920" height="400" fill={gasse.asphalt} />
          <path
            d="M220 790Q740 742 1340 784Q1640 810 1720 864Q1320 924 720 904Q310 886 220 790Z"
            fill={gasse.spiegelung}
            opacity="0.72"
          />
          <rect width="1920" height="1080" fill="#1b2432" opacity="0.22" />
        </g>
      )}

      <g transform={`translate(${dx.toFixed(1)} ${dy.toFixed(1)})`}>
        {/* 1. Unterarme & geöffnete, stützende Hände hinter dem Handy (wie eine Schale) */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`translate(960 0) scale(${s} 1)`}>
            {/* Unterarm */}
            <path d="M-560 1120L-296 710L-158 766L-368 1120Z" fill={haut} />
            <path d="M-212 744L-158 766L-368 1120H-436Z" fill={schatten} />
            {/* T-Shirt-Ärmel unten am Rand */}
            <path d="M-680 1016L-446 864L-308 1120H-680Z" fill={aermel} />
            <path d="M-474 934L-446 864L-308 1120H-384Z" fill={aermelSchatten} />

            {/* Geschlossene, weich geschwungene Handfläche hinter & unter der Handyecke */}
            <path
              d="M-304 724
                 C-330 662 -322 578 -278 516
                 L-148 446
                 L-108 754
                 C-164 786 -248 784 -304 724Z"
              fill={haut}
            />
            {/* Schattenkante an der Handaußenseite */}
            <path
              d="M-304 724C-266 766 -196 782 -128 764L-108 754L-146 720C-202 742 -260 738 -304 724Z"
              fill={schatten}
            />

            {/* Gestaffelte Finger, die behutsam hinter der Handyseite ruhen */}
            <path
              d="M-282 544L-246 430Q-236 404 -212 412Q-188 420 -196 446L-220 554Z"
              fill={haut}
            />
            <path
              d="M-244 510L-202 388Q-192 362 -166 372Q-144 380 -152 406L-184 522Z"
              fill={haut}
            />
            <path
              d="M-204 494L-156 382Q-146 358 -124 368Q-104 378 -114 402L-154 508Z"
              fill={haut}
            />
            {/* Sanfter Schatten zwischen den Fingerrücken */}
            <path
              d="M-228 492L-206 436L-196 442L-218 498Z
                 M-188 470L-164 408L-154 414L-178 476Z"
              fill={schatten}
              opacity="0.55"
            />
          </g>
        ))}

        {/* 2. Das aufgehobene Smartphone – leicht angewinkelt, wie ein zerbrechliches Geschenk dargeboten */}
        <g transform="translate(960 476) rotate(-3)">
          {/* Flacher Schlagschatten auf den Handflächen */}
          <rect
            x="-178"
            y="-266"
            width="368"
            height="574"
            rx="38"
            fill="#1b2330"
            opacity="0.32"
          />
          {/* Gehäuse-Unterkante (Tiefe) */}
          <rect
            x="-186"
            y="-282"
            width="372"
            height="580"
            rx="38"
            fill="#2d3848"
          />
          {/* Hauptgehäuse */}
          <rect
            x="-182"
            y="-292"
            width="364"
            height="574"
            rx="34"
            fill="#151c27"
          />
          {/* Helles, kühles Display (Akzent im graublauen Hinterhof) */}
          <rect
            x="-164"
            y="-268"
            width="328"
            height="526"
            rx="22"
            fill="#dceaf4"
          />
          {/* Flache diagonale Display-Lichtstreifen (Stil B, keine Verläufe) */}
          <polygon
            points="-164,-120 40,-268 124,-268 -164,-44"
            fill="#ffffff"
            opacity="0.68"
          />
          <polygon
            points="-164,18 164,-218 164,-176 -164,60"
            fill="#ffffff"
            opacity="0.45"
          />
          {/* Kleines REC-Symbol oben links auf dem laufenden Handy */}
          <rect
            x="-148"
            y="-250"
            width="88"
            height="28"
            rx="8"
            fill="#141c28"
            opacity="0.72"
          />
          <circle cx="-132" cy="-236" r="6" fill="#e63946" />
          <rect x="-118" y="-240" width="44" height="8" rx="3" fill="#ffffff" />
          {/* Kleiner Riss unten rechts vom Sturz auf den Asphalt */}
          <path
            d="M84 148L142 192L118 228"
            stroke="#8ea4b8"
            strokeWidth="3.5"
            fill="none"
            strokeLinecap="round"
          />
          {/* Obere Lautsprecher-Kerbe */}
          <rect x="-42" y="-282" width="84" height="8" rx="4" fill="#2c3747" />
        </g>

        {/* 3. Daumen & untere Handballen greifen sauber und nahtlos vor die unteren Handyecken */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`translate(960 0) scale(${s} 1)`}>
            {/* Daumen und unterer Handrand als eine zusammenhängende, anatomisch klare Form */}
            <path
              d="M-292 732
                 C-294 676 -268 624 -222 590
                 C-184 562 -140 558 -120 578
                 C-104 594 -110 624 -138 646
                 C-164 666 -196 680 -208 708
                 L-108 718
                 Q-84 720 -82 742
                 Q-80 766 -108 770
                 L-224 776
                 C-260 778 -286 760 -292 732Z"
              fill={haut}
            />
            {/* Flache Schattenzone unten am stützenden Finger und Daumenansatz */}
            <path
              d="M-254 746Q-184 756 -104 748Q-90 748 -84 756Q-94 768 -110 770L-224 776C-252 776 -274 764 -284 746Z"
              fill={schatten}
              opacity="0.72"
            />
            {/* Helle Daumenkuppe & weißer Bildschirmschein */}
            <path
              d="M-164 574C-142 568 -124 578 -126 596C-140 606 -158 606 -170 594Z"
              fill={licht}
              opacity="0.72"
            />
            <path
              d="M-196 594C-160 572 -130 578 -122 596C-138 624 -168 644 -200 658Z"
              fill="#ffffff"
              opacity="0.2"
            />
          </g>
        ))}

        {/* Dezenter, asymmetrischer Straßenschmutz (streifige Stil-B-Flächen) */}
        {schmutzig && (
          <g>
            <path
              d="M686 686L736 654L748 674L702 710Z"
              fill="#51535c"
              opacity="0.52"
            />
            <path
              d="M1184 724L1238 696L1248 718L1196 746Z"
              fill="#4d5058"
              opacity="0.5"
            />
            <path
              d="M788 738L834 734L830 752L784 754Z"
              fill="#595755"
              opacity="0.45"
            />
          </g>
        )}
      </g>
    </svg>
  );
}
