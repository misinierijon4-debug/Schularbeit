import type React from "react";
import { useId } from "react";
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
};

/**
 * Nasser Asphalt aus der Ich-Perspektive nach unten (Hintergrund für Shot 2.13).
 * Reine Stil-B-Flächengrafik: einfarbige Flächen, keine Verläufe, keine Texturen.
 */
export function AsphaltPOV() {
  return (
    <g>
      <rect width="1920" height="1080" fill="#3a4554" />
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

// Gemeinsame Hand-Umrisspfade für Basisform UND ClipPath (damit Schmutz nie über den Handrand ragt)
const HAND_PFADE = [
  "M-74 360L-64 38Q-60 -6 -44 -26H52Q68 -6 72 40L96 360Z",
  "M-66 16C-94 -28 -106 -96 -98 -166C-92 -200 -72 -214 -44 -220L56 -214C86 -204 100 -176 98 -130C96 -74 86 -22 62 22Q4 40 -66 16Z",
  "M-98 -162L-124 -296Q-128 -324 -105 -326Q-84 -326 -80 -300L-62 -174Z",
  "M-65 -194L-76 -372Q-76 -404 -50 -404Q-26 -404 -24 -374L-20 -200Z",
  "M-22 -206L-14 -398Q-12 -432 14 -430Q40 -428 38 -396L28 -206Z",
  "M28 -202L56 -370Q62 -400 88 -394Q110 -388 104 -360L76 -186Z",
  "M70 -116L144 -202Q164 -226 182 -208Q196 -192 178 -166L100 -52Q84 -30 62 -40Z",
];

/**
 * Eine offene Hand in Ich-Perspektive (Standard: linke Hand, Daumen rechts / innen).
 * Schmutzspuren werden auf die exakte Handsilhouette geclippt und folgen den Ballen und Falten.
 */
function OffeneHandPOV({
  haut,
  schatten,
  licht,
  schmutzig,
  seite,
}: {
  haut: string;
  schatten: string;
  licht: string;
  schmutzig: boolean;
  seite: "links" | "rechts";
}) {
  const clipId = useId().replace(/:/g, "");
  const gespiegelt = seite === "rechts";

  return (
    <g>
      <defs>
        <clipPath id={clipId}>
          {HAND_PFADE.map((d, i) => (
            <path
              key={i}
              d={d}
              transform={gespiegelt ? "scale(-1 1)" : undefined}
            />
          ))}
        </clipPath>
      </defs>

      <g transform={gespiegelt ? "scale(-1 1)" : undefined}>
        {/* Nackter Unterarm & offene Hand (T-Shirt-Ärmel sind in der Nahaufnahme außerhalb des Bildes) */}
        {HAND_PFADE.map((d, i) => (
          <path key={i} d={d} fill={haut} />
        ))}
        {/* Seitlicher Unterarmschatten */}
        <path d="M28 -24H52Q68 -6 72 40L96 360H48L34 42Z" fill={schatten} />

        {/* Dezente Stil-B-Schatten zwischen den Fingern & in der Handfläche */}
        <path
          d="M-74 -182Q-70 -170 -56 -176L-64 -202Z
             M-26 -204Q-18 -188 -8 -200L-16 -220Z
             M24 -202Q34 -186 46 -196L34 -216Z"
          fill={schatten}
        />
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

      {/* Organische, unregelmäßige Schmutz- und Schürfspuren – streng innerhalb der Hand geclippt */}
      {schmutzig && (
        <g clipPath={`url(#${clipId})`}>
          {seite === "links" ? (
            <>
              {/* Schürfspur am linken Handballen, folgt dem gerundeten Außenballen */}
              <path
                d="M-86 -72C-70 -96 -36 -102 -12 -86C2 -74 -4 -52 -24 -36C-44 -20 -68 -6 -82 -18C-94 -30 -96 -54 -86 -72Z"
                fill="#59504d"
                opacity="0.56"
              />
              <path
                d="M-74 -58C-60 -74 -38 -74 -26 -62C-18 -54 -28 -38 -46 -30C-64 -22 -78 -36 -74 -58Z"
                fill="#3d3a3f"
                opacity="0.52"
              />
              {/* Feine Schmutzspur entlang der oberen Handflächenfalte */}
              <path
                d="M-44 -156Q2 -170 46 -150Q60 -140 44 -132Q4 -144 -38 -142Q-56 -144 -44 -156Z"
                fill="#625853"
                opacity="0.46"
              />
              {/* Leichte Abriebspuren an Ring- und Mittelfinger, der Fingerform folgend */}
              <path
                d="M-64 -322Q-46 -336 -34 -316Q-32 -294 -46 -284Q-64 -286 -64 -322Z"
                fill="#5a524f"
                opacity="0.48"
              />
              <path
                d="M-6 -372Q12 -390 28 -372Q32 -346 16 -334Q-4 -336 -6 -372Z"
                fill="#4c4749"
                opacity="0.5"
              />
              {/* Kurze Staubspur innen am Daumenballen */}
              <path
                d="M94 -128Q122 -154 146 -164Q154 -154 136 -134Q110 -114 94 -128Z"
                fill="#615752"
                opacity="0.42"
              />
            </>
          ) : (
            <>
              {/* Asymmetrische Schürfspur am rechten Handballen & äußeren Rand */}
              <path
                d="M22 -78C46 -96 80 -88 92 -62C100 -42 88 -14 66 2C44 16 18 6 12 -18C6 -42 8 -64 22 -78Z"
                fill="#564e4c"
                opacity="0.54"
              />
              <path
                d="M40 -54C56 -66 76 -58 78 -40C80 -22 64 -8 48 -10C34 -12 30 -40 40 -54Z"
                fill="#3a383e"
                opacity="0.5"
              />
              {/* Unregelmäßiger Schmutzwisch quer über die mittlere Handfläche */}
              <path
                d="M-28 -142Q14 -160 54 -146Q68 -134 48 -118Q12 -114 -24 -126Q-42 -134 -28 -142Z"
                fill="#615752"
                opacity="0.44"
              />
              {/* Leichte Schürfspuren an Zeigefinger und Mittelfinger */}
              <path
                d="M-86 -312Q-70 -330 -56 -312Q-52 -288 -66 -278Q-82 -282 -86 -312Z"
                fill="#544d4b"
                opacity="0.48"
              />
              <path
                d="M-22 -356Q-4 -372 10 -354Q10 -330 -4 -322Q-20 -326 -22 -356Z"
                fill="#5c5350"
                opacity="0.44"
              />
              {/* Dezente Spur am Handgelenk */}
              <path
                d="M-12 24Q16 16 38 30Q30 48 4 46Q-18 42 -12 24Z"
                fill="#625854"
                opacity="0.38"
              />
            </>
          )}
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

// Vordere Daumen-/Handrandform für 2.09 (als Basisform UND ClipPath für den Schmutz)
const HANDY_VORNE_PFAD =
  "M-292 732C-294 676 -268 624 -222 590C-184 562 -140 558 -120 578C-104 594 -110 624 -138 646C-164 666 -196 680 -208 708L-108 718Q-84 720 -82 742Q-80 766 -108 770L-224 776C-260 778 -286 760 -292 732Z";

/**
 * Shot 2.09 · INSERT: V-1s Hände halten das aufgehobene Handy vorsichtig hin wie ein Geschenk.
 * Nackte Unterarme bis zum Bildrand (V-1 trägt ein T-Shirt), organischer Schmutz in der Hand.
 */
export function V1HaendeHandy({
  schmutzig = true,
  zittern = 0,
  hintergrund,
}: V1HaendeHandyProps) {
  const frame = useCurrentFrame();
  const clipId = useId().replace(/:/g, "");
  const z = Math.max(0, Math.min(1, zittern));
  const t = frame / 30;
  const dx = z > 0 ? Math.sin(t * 16 + 0.3) * 4 * z : 0;
  const dy = z > 0 ? Math.cos(t * 13 + 0.9) * 3.5 * z : 0;

  const haut = "#e9ac86";
  const schatten = "#c87c60";
  const licht = "#f3c09f";

  return (
    <svg width="1920" height="1080" viewBox="0 0 1920 1080">
      <defs>
        <clipPath id={`${clipId}-l`}>
          <path d={HANDY_VORNE_PFAD} transform="translate(960 0)" />
          <path
            d="M-580 1140L-296 710L-158 766L-384 1140Z"
            transform="translate(960 0)"
          />
        </clipPath>
        <clipPath id={`${clipId}-r`}>
          <path d={HANDY_VORNE_PFAD} transform="translate(960 0) scale(-1 1)" />
          <path
            d="M-580 1140L-296 710L-158 766L-384 1140Z"
            transform="translate(960 0) scale(-1 1)"
          />
        </clipPath>
      </defs>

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
        {/* 1. Nackte Unterarme bis zum Bildrand & geöffnete, stützende Hände hinter dem Handy */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`translate(960 0) scale(${s} 1)`}>
            {/* Nackter Unterarm durchgehend bis unter den Bildrand (y = 1140) */}
            <path d="M-580 1140L-296 710L-158 766L-384 1140Z" fill={haut} />
            <path d="M-212 744L-158 766L-384 1140H-454Z" fill={schatten} />
            {/* Dezente helle Kante oben am Unterarm */}
            <path d="M-580 1140L-296 710L-270 722L-546 1140Z" fill={licht} opacity="0.42" />

            {/* Geschlossene, weich geschwungene Handfläche hinter & unter der Handyecke */}
            <path
              d="M-304 724
                 C-330 662 -322 578 -278 516
                 L-148 446
                 L-108 754
                 C-164 786 -248 784 -304 724Z"
              fill={haut}
            />
            <path
              d="M-304 724C-266 766 -196 782 -128 764L-108 754L-146 720C-202 742 -260 738 -304 724Z"
              fill={schatten}
            />

            {/* Gestaffelte Finger hinter der Handyseite */}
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
            <path
              d="M-228 492L-206 436L-196 442L-218 498Z
                 M-188 470L-164 408L-154 414L-178 476Z"
              fill={schatten}
              opacity="0.55"
            />
          </g>
        ))}

        {/* 2. Das aufgehobene Smartphone – vorsichtig dargeboten wie ein Geschenk */}
        <g transform="translate(960 476) rotate(-3)">
          <rect
            x="-178"
            y="-266"
            width="368"
            height="574"
            rx="38"
            fill="#1b2330"
            opacity="0.32"
          />
          <rect
            x="-186"
            y="-282"
            width="372"
            height="580"
            rx="38"
            fill="#2d3848"
          />
          <rect
            x="-182"
            y="-292"
            width="364"
            height="574"
            rx="34"
            fill="#151c27"
          />
          <rect
            x="-164"
            y="-268"
            width="328"
            height="526"
            rx="22"
            fill="#dceaf4"
          />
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
          <path
            d="M84 148L142 192L118 228"
            stroke="#8ea4b8"
            strokeWidth="3.5"
            fill="none"
            strokeLinecap="round"
          />
          <rect x="-42" y="-282" width="84" height="8" rx="4" fill="#2c3747" />
        </g>

        {/* 3. Daumen & untere Handballen vor den unteren Handyecken */}
        {[-1, 1].map((s) => (
          <g key={s} transform={`translate(960 0) scale(${s} 1)`}>
            <path d={HANDY_VORNE_PFAD} fill={haut} />
            <path
              d="M-254 746Q-184 756 -104 748Q-90 748 -84 756Q-94 768 -110 770L-224 776C-252 776 -274 764 -284 746Z"
              fill={schatten}
              opacity="0.72"
            />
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

        {/* Wenige organische, der Handform folgende Schmutzspuren – streng innerhalb der Hände geclippt */}
        {schmutzig && (
          <>
            <g clipPath={`url(#${clipId}-l)`}>
              <path
                d="M684 686C700 662 732 652 748 666C758 676 742 700 718 712C694 722 676 706 684 686Z"
                fill="#59514e"
                opacity="0.46"
              />
              <path
                d="M782 742Q814 734 838 746Q826 762 794 760Q772 756 782 742Z"
                fill="#4d484a"
                opacity="0.42"
              />
            </g>
            <g clipPath={`url(#${clipId}-r)`}>
              <path
                d="M1194 698C1216 684 1244 696 1246 720C1246 742 1222 752 1200 744C1182 736 1180 710 1194 698Z"
                fill="#554e4c"
                opacity="0.44"
              />
              <path
                d="M1110 738Q1138 730 1158 742Q1146 756 1118 754Q1102 748 1110 738Z"
                fill="#605652"
                opacity="0.38"
              />
            </g>
          </>
        )}
      </g>
    </svg>
  );
}
