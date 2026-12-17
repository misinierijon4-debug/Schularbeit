import type React from 'react';
import {useId} from 'react';
import {useCurrentFrame} from 'remotion';
import {Alley, Door} from './Root';
import {ErijonKopf} from './figuren/stilB/erijon';
import type {Pose} from './figuren/typen';
import {DucKopf} from './figuren/stilB/duc';
import {DanielKopf} from './figuren/stilB/daniel';

// Standalone snapshot of the production's paired 1.07/2.13 hand asset.
// Keep even the asymmetry of the silhouettes: the visual rhyme is the point.
const gasse={spiegelung:'#5e7084',spiegelungHell:'#798da2'};
export type V1HaendePOVProps = {
  localFrame?:number;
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

      {/* Patches of dust follow the drag direction. Keep their edges broken:
          these are rubbed-in streaks on closed skin, not paired dark circles. */}
      {schmutzig && <g clipPath={`url(#${clipId})`}>
        {seite==="links"?<>
          <path d="M-91 -49Q-79 -50 -65 -61L-43 -72L-52 -62L-29 -74L-37 -65Q-28 -65 -22 -67Q-33 -55 -50 -49L-43 -49L-72 -35L-68 -37L-88 -30Z M-82 -27L-65 -32L-72 -26Z M-55 -41L-32 -54L-38 -47Z" fill="#746760" opacity=".52"/>
          <path d="M-87 -40L-66 -48L-75 -40L-61 -45L-80 -32Z M-53 -55L-39 -61L-45 -56Z M-19 -73L-13 -76L-14 -73Z" fill="#534e4d" opacity=".50"/>
          <path d="M-42 -154Q-11 -163 17 -157L-4 -155L26 -152L13 -151L30 -148Q0 -154 -21 -151L-42 -149Z M-58 -316L-41 -324L-46 -318L-35 -321L-40 -313L-57 -307Z M0 -363L19 -374L14 -367L25 -369L8 -355Z" fill="#756761" opacity=".41"/>
        </>:<>
          <path d="M15 -22Q34 -32 51 -47L73 -62L65 -49L86 -60L78 -50L91 -54Q88 -42 66 -32L71 -33L50 -21L53 -25L33 -14Z M38 -9L65 -23L56 -16Z M73 -62L85 -71L79 -63Z" fill="#76675e" opacity=".48"/>
          <path d="M48 -33L73 -47L65 -39L76 -43L69 -37L45 -26Z M27 -20L39 -26L32 -20Z" fill="#57504e" opacity=".48"/>
          <path d="M-45 -137Q-20 -143 -4 -140L-11 -137L12 -136L-19 -133Z M-85 -312L-65 -324L-69 -317L-58 -320L-66 -311L-79 -305Z M-22 -348L-4 -357L-10 -350L4 -353L-6 -344L-20 -339Z M-2 29Q15 25 27 25L17 30L23 30L1 35Z" fill="#746761" opacity=".42"/>
        </>}
      </g>}

    </g>
  );
}

/**
 * Wiederverwendbare POV-Hände von V-1 (Shot 2.13 im Hinterhof UND später Shot 1.07 im Labor).
 * Gleicher Bildausschnitt, über `schmutzig` und `hintergrund` für beide Szenen nutzbar.
 */
export function V1HaendePOV({
  localFrame,
  schmutzig = true,
  zittern = 0,
  heben = 1,
  hintergrund,
  haut = "#e9ac86",
  schatten = "#c87c60",
  licht = "#f3c09f",
}: V1HaendePOVProps) {
  const sceneFrame=useCurrentFrame(); const frame = localFrame ?? sceneFrame;
  const z = Math.max(0, Math.min(1, zittern));
  const t = frame / 24;
  // Deterministisches Zittern ohne Math.random
  const lx = z > 0 ? Math.sin(t * 21 + 0.4) * 5.5 * z : 0;
  const ly = z > 0 ? Math.cos(t * 17 + 1.1) * 4.5 * z : 0;
  const rx = z > 0 ? Math.sin(t * 19 + 2.2) * 5.5 * z : 0;
  const ry = z > 0 ? Math.cos(t * 23 + 0.7) * 4.5 * z : 0;
  const h = Math.max(0, Math.min(1, heben));
  const yOffset=(1-h)*690, lag=schmutzig?Math.sin(h*Math.PI):0;
  const hesitate=schmutzig?pulse(frame,38,51,67):0;

  return (
    <svg width="1920" height="1080" viewBox="0 0 1920 1080">
      {hintergrund ?? <AsphaltPOV />}

      {/* Linke Hand von unten links */}
      <g
        transform={`translate(${(620 + lx).toFixed(1)} ${(868 + ly + yOffset + 70*lag + 14*hesitate).toFixed(1)}) rotate(${13+7*lag-2.8*hesitate}) scale(1.16)`}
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
        transform={`translate(${(1300 + rx).toFixed(1)} ${(874 + ry + yOffset - 65*lag).toFixed(1)}) rotate(${-13-6*lag+.7*hesitate}) scale(1.16)`}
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


/** 2.11 → 2.14. Speech inset below is from shot start; provide a per-shot envelope. */
export const ENDING_SHOT_FRAMES = [74, 250, 72, 228] as const;
export const ENDING_AUDIO_IN = {'S2-09': 10, 'S2-10': 6, 'S2-11': 10} as const;
type Envelope=(line:string,localFrame:number)=>number;
export type EndingProps={durations?:readonly number[]; mouthOpen?:Envelope};
const clip=(n:number)=>Math.max(0,Math.min(1,n));
function e(f:number,a:number,b:number){const n=clip((f-a)/(b-a));return n*n*(3-2*n);}
const pulse=(f:number,a:number,b:number,c:number)=>e(f,a,b)-e(f,b,c);
const rad=(a:number)=>a*Math.PI/180;
const spin=(x:number,y:number,a:number)=>[x*Math.cos(rad(a))-y*Math.sin(rad(a)),x*Math.sin(rad(a))+y*Math.cos(rad(a))] as const;
const amb=(f:number)=>Math.sin(f*.075);
function Plate(){return <><Alley/><Door open={0}/></>;}
function V1Shadow(){return <g fill="#293946">
 <path opacity=".65" d="M432 948Q501 919 635 922Q706 921 753 924L889 931Q921 940 889 946Q739 954 707 967Q604 981 468 972Q421 963 432 948Z"/>
 <path opacity=".7" d="M634 946Q699 931 794 938Q805 947 755 954Q695 962 644 957Z"/>
 </g>;}
function ReturnedPhone(){return <g>
 <rect x="-18" y="-40" width="37" height="72" rx="6" fill="#121b28"/>
 <rect x="-15" y="-38" width="31" height="66" rx="4" fill="#334050"/>
 <path d="M-13 -35H14L6 -28H-13Z" fill="#667b8a"/>
 <rect x="-12" y="-33" width="13" height="19" rx="4" fill="#1b2734"/>
 <circle cx="-7.5" cy="-28" r="3.1" fill="#91b0bc"/><circle cx="-7.5" cy="-20" r="2.8" fill="#5b7c8c"/>
 </g>;}
type P=[number,number];
const at=(a:P,b:P,t:number):P=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t];
type SeatedProps={hip:P;lean:number;breath:number;look:Partial<Pose>;left:P;right:P;plant:number;grip:number;flinch:number;handRot?:number};
const shoulder=(hip:P,side:1|-1,lean:number,breath:number):P=>{const [x,y]=spin(80*side,-207-breath,lean);return [hip[0]+x,hip[1]+y];};
const angles=(a:P,b:P)=>Math.atan2(b[1]-a[1],b[0]-a[0])*180/Math.PI-90;
// A limb's cross-section has a shoulder bulge, elbow joint and tapered wrist;
// round endpoints overlap at every pose rather than leaving cut cards at the hinge.
function Limb({a,b,r,t,fill,shade,cloth=false}:{a:P;b:P;r:number;t:number;fill:string;shade?:string;cloth?:boolean}){
 const l=Math.max(2,Math.hypot(b[0]-a[0],b[1]-a[1]));
 return <g transform={`translate(${a}) rotate(${angles(a,b)})`}>
  <path d={`M${-r} 0Q${-r} ${-r*.9} 0 ${-r*.9}Q${r} ${-r*.9} ${r} 0C${r*1.08} ${l*.3} ${t*.88} ${l*.77} ${t} ${l}Q${t} ${l+t*.72} 0 ${l+t*.72}Q${-t} ${l+t*.72} ${-t} ${l}C${-t*1.02} ${l*.67} ${-r*1.12} ${l*.4} ${-r} 0Z`} fill={fill}/>
  {shade&&<path d={`M${r*.9} ${l*.06}Q${r*.99} ${l*.32} ${t*.86} ${l*.65}L${t*.87} ${l*.98}Q${t*.35} ${l*.87} ${t*.42} ${l*.75}Q${r*.70} ${l*.53} ${r*.9} ${l*.06}Z`} fill={shade}/>}
  {cloth&&<path d={`M${-t*.79} ${l*.84}q${t*.68} ${-t*.14} ${t*1.22} ${t*.33}q${-t*.6} 0 ${-t*1.22} ${-t*.33}Z`} fill={shade}/>}
 </g>;
}
function ProtectiveHand({w,rot}:{w:P;rot:number}){
 return <g transform={`translate(${w}) rotate(${rot})`}>
  {/* The four differently flexed fingers belong to ONE contour. Palm creases stay interior. */}
  <path d="M-11 5Q-14 -3 -15 -10L-15 -25Q-15 -30 -12 -30Q-9 -30 -8 -25L-6 -20L-8 -38Q-9 -44 -5 -44Q-2 -45 0 -38L4 -28L2 -47Q2 -52 6 -51Q9 -51 10 -46L15 -28L14 -40Q14 -46 18 -45Q21 -45 22 -39L26 -20Q28 -13 26 -6L31 -9Q40 -17 42 -11Q43 -7 33 2L22 11Q16 15 7 11L-3 10Z" fill="#e9ac86"/>
  <path d="M24 -15Q25 -7 23 -4Q17 -2 17 2Q21 0 25 0Q29 -3 32 -7L27 -5Z M-9 -10Q-6 -2 1 4L-1 6Q-8 2 -9 -10Z" fill="#cb8667"/>
 </g>;
}
function GripHand({w}:{w:P}){
 return <g transform={`translate(${w})`}><path d="M-12 5Q-16 -2 -17 -11L-15 -30Q-14 -35 -10 -35L-6 -31L1 -40Q4 -44 9 -41L14 -34L23 -34Q33 -32 31 -21L27 -6Q23 3 12 10L0 13Z" fill="#e9ac86"/><path d="M-12 -7Q-8 3 5 5L0 9Q-10 7 -12 -7Z" fill="#c87c60"/></g>;
}
function Planted({w}:{w:P}){
 return <g transform={`translate(${w})`}><path d="M-10 -10Q-16 -2 -25 0L-41 3Q-46 5 -43 8Q-45 11 -39 13L-31 13Q-32 16 -26 17L-8 17Q4 17 13 12Q18 7 14 -1L10 -10Z" fill="#e9ac86"/><path d="M-40 9Q-29 10 -18 6Q-26 12 -37 12Z M-29 14L-11 10Q-19 15 -27 16Z" fill="#c87c60"/></g>;
}
function Elbow({s,w,side,plant,grip,handRot}:{s:P;w:P;side:1|-1;plant:number;grip:number;handRot:number}){
 const dx=w[0]-s[0],dy=w[1]-s[1],d=Math.max(.1,Math.hypot(dx,dy)),u=dx/d,v=dy/d;
 const along=Math.min(d*.63,Math.max(d*.36,(124**2-130**2+d*d)/(2*d))),h=Math.sqrt(Math.max(0,124**2-along**2));
 const elbow:P=side===1?[s[0]+54+.13*dx+12*grip,s[1]+105+.08*dy]:[s[0]+along*u-v*h,s[1]+along*v+u*h];
 const cuff=at(s,elbow,.52);
 return <g>
  <Limb a={s} b={elbow} r={25} t={19.5} fill={side===1?'#dc9977':'#dfa37e'} shade="#c98163"/>
  <Limb a={elbow} b={w} r={18.5} t={11.5} fill="#e9ac86" shade="#ce896b"/>
  <g transform={`translate(${s}) rotate(${angles(s,elbow)})`}><path d={`M-28 1Q-28 -29 0 -29Q26 -29 29 0L30 ${Math.hypot(cuff[0]-s[0],cuff[1]-s[1])-1}Q12 ${Math.hypot(cuff[0]-s[0],cuff[1]-s[1])+6} -28 ${Math.hypot(cuff[0]-s[0],cuff[1]-s[1])+2}Z`} fill="#fffbe1"/></g>
  {side===-1?<><g opacity={plant}><Planted w={w}/></g>{plant<1&&<g opacity={1-plant}><g transform={`translate(${w}) scale(-1 1)`}><ProtectiveHand w={[0,0]} rot={-27}/></g></g>}</>:<>
   {grip>.36&&<g opacity={e(grip,.36,.83)}><GripHand w={w}/></g>}
   {grip<.83&&<g opacity={1-e(grip,.36,.83)}><ProtectiveHand w={w} rot={handRot}/></g>}</>}
 </g>;
}
function SeatedV1({hip,lean,breath,look,left,right,plant,grip,flinch,handRot=-55}:SeatedProps){
 const [x,y]=hip,hL=shoulder(hip,-1,lean,breath),hR=shoulder(hip,1,lean,breath);
 // From a low sitting height, the near thigh foreshortens into an upturned
 // knee. The far leg stretches along the ground, never splitting into a V.
 return <g>
  <g transform={`translate(${x} ${y})`}>
   {/* Far leg lies along the pavement. The second knee points out of the picture plane.
       A visible seat and a dark crotch fold hold the two thighs together under the shirt. */}
   <path d="M-50 -43Q-16 -57 17 -38Q49 -29 76 -14Q93 -7 110 -4Q141 1 173 1L196 4L202 29Q169 36 123 31L93 30Q77 32 55 27L5 23Q-32 30 -49 17Q-63 2 -50 -43Z" fill="#343a50"/>
   <path d="M-42 9Q-19 19 10 14Q37 11 67 19Q86 26 113 23Q148 23 196 21L202 29Q162 34 122 30Q89 33 63 29L4 23Q-26 30 -42 17Z" fill="#292f43"/>
   <g transform="translate(192 15) rotate(4)"><path d="M-19 -15Q-10 -18 3 -16L13 -12L23 -14Q28 -13 32 -6Q41 0 56 1Q68 3 68 10Q66 16 53 16H-15Q-23 13 -21 5Z" fill="#e1e4dc"/><path d="M-22 8Q1 13 27 11L67 8L67 13Q62 17 51 18L-18 17Q-22 15 -22 8Z" fill="#98aab1"/><path d="M11 -8L21 -6M18 -3L27 -2" stroke="#adbac0" strokeWidth="2" strokeLinecap="round"/></g>
   <g transform={`rotate(${-2.6*flinch} 0 -7)`}>
   <path d="M-58 -36Q-33 -52 -2 -39Q9 -37 18 -46Q44 -76 66 -95Q78 -104 92 -102Q110 -100 116 -82Q125 -53 132 -20L148 34Q150 43 138 47L124 48Q114 47 111 36Q101 5 88 -18Q80 -36 79 -46Q60 -30 39 -5Q15 26 -20 27Q-47 29 -59 17Q-68 -1 -58 -36Z" fill="#414960"/>
   <path d="M-59 8Q-29 23 -6 15Q13 11 34 -12L67 -48Q77 -58 84 -61Q87 -57 87 -48Q90 -22 105 3L117 35L114 42Q106 24 95 -1L79 -46Q61 -31 39 -5Q8 32 -32 26Q-55 27 -61 14Z" fill="#2d344a"/>
   <path d="M65 -85Q76 -98 86 -96Q96 -96 104 -85Q94 -90 88 -89Q80 -89 74 -81Q81 -87 88 -84L79 -77Z" fill="#555e72"/>
   <path d="M102 -39Q107 -32 118 -28L121 -22Q114 -25 110 -24L118 -16Q106 -23 102 -39Z" fill="#353c51"/>
   <path d="M112 30Q124 33 146 25L149 37Q131 45 116 44Z" fill="#31394c"/>
   <g transform="translate(139 44) rotate(7)"><path d="M-24 -15Q-19 -20 -10 -18Q-1 -14 9 -17Q17 -20 22 -12L29 -5Q37 -1 51 1Q66 4 67 11Q65 17 54 19L-17 19Q-26 17 -27 9Z" fill="#f3f0e2"/><path d="M-26 10Q11 18 42 13L67 9L67 15Q45 23 -17 20Q-24 19 -26 16Z" fill="#a2b1b8"/><path d="M3 -9L15 -7M9 -5L22 -3M15 -1L29 0" stroke="#bac4c6" strokeWidth="2" strokeLinecap="round"/></g>
   </g>

  </g>
  {plant>=.56&&<Elbow s={hL} w={left} side={-1} plant={plant} grip={0} handRot={-144+147*plant}/>}
  <g transform={`translate(${x} ${y}) rotate(${lean}) translate(0 ${-breath})`}>
   <path d="M-70 0Q-68 -34 -73 -81L-94 -215Q-82 -236 -35 -244L-20 -248H29L76 -233Q94 -229 91 -207L64 -68L67 -5Q18 19 -29 14Z" fill="#fffbe1"/>
   <path d="M-85 -182L-59 -70L-56 -10Q-27 4 8 7Q-32 19 -69 1L-73 -81Z" fill="#dedcca"/>
   <path d={`M-32 -294H24L31 -244Q5 -219 -29 -242Z`} fill="#e9ac86"/>
   <path d="M-30 -285H24L28 -266L-8 -246L-31 -260Z" fill="#c87c60"/>
   <path d="M-31 -245Q0 -217 33 -243" stroke="#dedcca" strokeWidth="6" fill="none"/>
   <text x="20" y="-168" fontFamily="Arial" fontSize="20" fontWeight="bold" fill="#363951">V-1</text>
   <path d="M29 -57Q44 -51 57 -62L44 -49Z M-62 -25Q-46 -16 -37 -17L-58 -21Z" fill="#e6e2cb"/>
  </g>
  {plant<.56&&<Elbow s={hL} w={left} side={-1} plant={plant} grip={0} handRot={-144+147*plant}/>}
  <Elbow s={hR} w={right} side={1} plant={0} grip={grip} handRot={handRot}/>
  <g transform={`translate(${x} ${y}) rotate(${lean}) translate(0 ${-307-breath}) rotate(${look.kopfNeigung??0} 0 78) scale(.74)`}>
   <ErijonKopf licht pose={look} locke={1.7*flinch}/>
  </g>
 </g>;
}
/** Low-camera action. The prop first tracks V-1's actual wrist joint, then the
 * incoming hand. The grip closes before the independently timed extraction. */
function GroundHit({frames,f}:{frames:number;f:number}){
 const beat=Math.max(20,Math.min(32,Math.round(frames*.40)));
 const t=clip(f/10),impact=pulse(f,10,13,22),brace=e(f,0,9),shrink=e(f,beat+6,beat+24);
 const take=e(f,beat-11,beat),yank=e(f,beat+3,beat+14),flinch=pulse(f,beat+1,beat+6,beat+20);
 const hip:P=[664+42*(1-t)-4*impact,900-159*(1-t*t)+10*impact];
 const left:P=[487+36*(1-brace),932-177*(1-brace)];
 const right:P=[811+21*(1-t)+26*flinch-139*shrink,692-99*(1-t)-19*flinch+74*shrink];
 const lean=-8+15*(1-t)-5*impact-4*flinch,breath=2+.8*amb(f);
 const wx=right[0]+7,wy=right[1]-28;
 const retreat=e(f,beat+11,beat+26);
 const px=wx+232*yank+190*retreat,py=wy-93*yank-47*retreat;
 const camHit=pulse(f,10,11,15)-.4*pulse(f,15,16,19);
 const z=2.90+.13*e(f,14,frames),cx=715+17*yank,cy=528+107*e(f,1,16)+7*camHit;
 const c=e(f,beat-3,beat+2),gx=px+300*(1-take),gy=py-94*(1-take);
 return <svg width="1920" height="1080" viewBox={`${cx-960/z} ${cy-540/z} ${1920/z} ${1080/z}`}>
 <Plate/><V1Shadow/>
 <SeatedV1 hip={hip} lean={lean} breath={breath} left={left} right={right} plant={brace} grip={1-.86*shrink} handRot={-7-51*shrink} flinch={impact}
 look={{kopfNeigung:-8+14*brace+6*impact-6*flinch,kopfDrehung:.22+.51*take-.46*shrink,
 blickX:.65+.33*take-.75*shrink,blickY:-.65+.25*brace+1.25*shrink,
 augenOffen:.96-.95*pulse(f,7,10,18)-.83*pulse(f,beat+3,beat+5,beat+11),
 brauenHoehe:.25+.42*take-.62*shrink,brauenWinkel:.55+.25*shrink,
 mundOffen:.30*pulse(f,5,12,25)+.13*flinch,mundKurve:-.59-.15*shrink,mundBreite:.85}}/>
 <g transform={`translate(${px} ${py}) rotate(${-22+12*brace+24*yank})`}><ReturnedPhone/></g>
 {/* His fingertips overlap the casing before it leaves his grip. */}
 <g transform={`translate(${wx} ${wy}) rotate(-10)`} opacity={1-e(f,beat,beat+4)}>
  <path fill="#e9ac86" d="M-20 -6Q-14 -9 -8 -2L-5 3Q-5 8 -10 8L-19 3Z M-15 8Q-11 6 -6 11L-4 15Q-6 19 -10 17L-16 13Z"/>
 </g>
 {/* Daniel's red cuff and hand break the right frame edge on the matching diagonal. */}
 <g transform={`translate(${gx} ${gy}) rotate(${-13+6*yank})`}>
  <path fill="#86352e" d="M93 -49L469 -144L493 -45L91 -1Z"/>
  <path fill="#a8473d" d="M92 -51L460 -148L474 -84L99 -17Z"/>
  <path fill="#73312e" d="M82 -48L104 -53L112 -3L89 4Z"/>
  <path fill="#f2b08a" d="M92 -43L96 -2L65 2Q45 10 30 12L10 14Q3 14 1 8L6 2L26 -10L39 -23L25 -18L7 -9Q2 -8 0 -12Q-1 -16 4 -20L28 -37Q43 -48 59 -44Z"/>
  <g transform={`rotate(${21*(1-c)} 12 -12)`}>
   <path fill="#f2b08a" d="M35 -31Q20 -26 6 -19L-13 -14Q-19 -15 -18 -21Q-17 -25 -10 -27L16 -39Q29 -46 43 -43Z"/>
   <path fill="#bf7b60" d="M24 -22L-5 -11Q-13 -10 -16 -15L-12 -20L1 -22L23 -29Z"/>
   <path fill="#f2b08a" d="M29 -23L2 -11L-10 -9Q-15 -11 -13 -16L10 -27L25 -30Z"/>
  </g>
 </g>
 </svg>;
}
/** A shoe is locked to the asphalt during stance: relative x changes by
 * exactly -travelled distance. Recovery accelerates and plants heel first.
 * Only hips/torso bob; the supporting ankle never inherits that translation. */
function StepLeg({phase,side,dark,red,step,cycle,rise}:{phase:number;side:number;dark:boolean;red:boolean;step:number;cycle:number;rise:number}){
 const q=((phase%1)+1)%1,off=.58,u=clip((q-off)/(1-off)),swing=Math.sin(Math.PI*u);
 const ankleX=side*17+(.29-q+u*u*(3-2*u))*cycle;
 const lift=(51*swing*swing+8*Math.sin(2*Math.PI*u))*step;
 const heel=clip(1-q/.1),toe=clip((q-.47)/.11)*(1-e(q,.58,.78));
 const rotate=(-9*heel+16*toe-6*swing)*step;
 const hip:P=[side*26,-343+rise],ank:P=[ankleX,-25-lift],dx=ank[0]-hip[0],dy=ank[1]-hip[1],d=Math.hypot(dx,dy);
 const bend=Math.sqrt(Math.max(0,164**2-d*d/4))*(.81+.12*swing);
 const kn:P=[(hip[0]+ank[0])/2+dy/d*bend,(hip[1]+ank[1])/2-dx/d*bend];
 const trouser=red?(dark?'#313d54':'#414d67'):(dark?'#354156':'#4a5570'),shade=dark?'#2a354a':'#38445a';
 return <g>
  <path d={`M${hip[0]-32} ${hip[1]-8}Q${hip[0]-3} ${hip[1]-15} ${hip[0]+33} ${hip[1]-8}Q${(hip[0]+kn[0])/2+28} ${(hip[1]+kn[1])/2} ${kn[0]+24} ${kn[1]-12}Q${kn[0]+29} ${kn[1]} ${kn[0]+22} ${kn[1]+24}Q${(kn[0]+ank[0])/2+17} ${(kn[1]+ank[1])/2+8} ${ank[0]+17} ${ank[1]+8}Q${ank[0]} ${ank[1]+14} ${ank[0]-22} ${ank[1]+8}Q${(kn[0]+ank[0])/2-19} ${(kn[1]+ank[1])/2} ${kn[0]-24} ${kn[1]+13}Q${kn[0]-26} ${kn[1]+6} ${kn[0]-25} ${kn[1]-4}Z`} fill={trouser}/>
  <path d={`M${kn[0]-24} ${kn[1]-8}q15 9 28 10q-11 0 -16 -2q4 5 13 9q-13 -2 -21 -9Z`} fill={shade}/>
  <g transform={`translate(${ank[0]} ${ank[1]}) rotate(${rotate} ${rotate<0?-24:47} 24)`}>
  <path d="M-25 -14L13 -12L27 1Q33 5 44 6Q55 7 59 17Q58 23 47 24H-27Z" fill={dark?'#dce0d9':'#f2efe4'}/>
  <path d="M-27 18Q10 22 59 16L58 22Q20 28 -28 24Z" fill={dark?'#aab7bf':'#c6cfd2'}/>
  <path d="M0 -7L12 -4M5 -2L17 1" stroke="#bbc5c8" strokeWidth="2"/>
  </g></g>;
}
function SpectatorArm({s,el,w,phone,red,tilt,front=false}:{s:P;el:P;w:P;phone:boolean;red:boolean;tilt:number;front?:boolean}){
 const fabric=red?(front?'#a8473d':'#933d35'):(front?'#d98b3a':'#c47b31'),fold=red?'#86352e':'#ac662a';
 const skin=red?'#f2b08a':'#e59c66',shade=red?'#cb805f':'#bd774e';
 const cuff=at(el,w,.89);
 return <g><Limb a={s} b={el} r={29} t={22} fill={fabric} shade={fold}/>
  <Limb a={el} b={cuff} r={22} t={15.5} fill={fabric} shade={fold} cloth/>
  <Limb a={cuff} b={w} r={13.6} t={10.2} fill={skin} shade={shade}/>
  <g transform={`translate(${w}) rotate(${tilt}) scale(${phone?(red?.63:.72):1} 1)`}>
  {phone?<><path d="M-10 5Q-16 -2 -17 -14L-16 -30Q-15 -36 -11 -34L-7 -29L6 -34L14 -29L20 -21Q25 -15 20 -2Q17 5 10 8L0 10Z" fill={skin}/>
  <g transform="translate(-1 -29) rotate(-5) skewY(10)"><path d="M-16 -27L-20 -24V28L-14 32L-13 22Z" fill="#75858b"/><rect x="-16" y="-30" width="34" height="62" rx="6" fill="#192230"/><rect x="-12" y="-26" width="26" height="54" rx="4" fill="#435561"/><rect x="-10" y="-23" width="10" height="16" rx="3" fill="#202c39"/><circle cx="-5.5" cy="-19" r="2.7" fill="#8ca7b1"/><circle cx="-5.5" cy="-12" r="2.1" fill="#8ca7b1"/></g>
  <path d="M-14 -7Q-19 -9 -19 -15L-21 -23Q-22 -28 -18 -29Q-14 -30 -12 -24L-7 -16Q-3 -10 -6 -7Z M13 -27Q17 -34 21 -34Q25 -33 24 -28L20 -19Q17 -16 13 -18Z M14 -15Q18 -22 22 -21Q26 -20 23 -15L18 -9Q15 -7 12 -9Z" fill={skin}/></>:
  <><path d="M-10 -4Q-16 5 -14 14L-11 30Q-10 35 -7 34L-6 28Q-4 40 1 36L2 30Q6 38 9 32L10 26Q13 31 16 24L18 15Q20 9 15 3L8 -3Z" fill={skin}/><path d="M-9 10Q-10 16 -7 23L-5 24L-5 16Z" fill={shade}/></>}
  </g></g>;
}
// A modest cheek-to-cheek perspective turn of the actual model sheet. We remap
// short strips along the convex face, so the far eye foreshortens while the
// near ear and jaw keep their volume. No new or generic profile is substituted.
function FaceAngle({yaw,children}:{yaw:number;children:React.ReactNode}){
 const id=useId().replace(/:/g,''),bounds=[-180,-112,-68,-36,-12,12,36,68,112,180];
 const warp=(x:number)=>x*(1-.09*Math.abs(yaw))+yaw*25*Math.max(0,1-(x/115)**2);
 return <g><defs><g id={id+'master'}>{children}</g>
 {bounds.slice(0,-1).map((lo,i)=><clipPath key={i} id={id+'c'+i}><rect x={lo-4.5} y="-230" width={bounds[i+1]-lo+9} height="410"/></clipPath>)}</defs>
 {bounds.slice(0,-1).map((lo,i)=>{const hi=bounds[i+1],scale=(warp(hi)-warp(lo))/(hi-lo),t=warp(lo)-scale*lo;return <g key={i} transform={`translate(${t} 0) scale(${scale} 1)`}><g clipPath={`url(#${id+'c'+i})`}><use href={`#${id}master`} xlinkHref={`#${id}master`}/></g></g>;})}</g>;
}
function ExitActor({x,y,k,f,phase,travel,isDaniel,mouth,look,cycle}:{x:number;y:number;k:number;f:number;phase:number;travel:number;isDaniel:boolean;mouth:number;look:number;cycle:number}){
 const w=e(travel,0,.07),p=phase,cs=Math.cos(p*Math.PI*2),rise=-5.4*Math.sin((p-.12)*Math.PI*2)**2*w;
 const beat=mouth*.18,turn=e(travel,.03,.45),breath=Math.sin(f*.10)*1.5;
 const pivot=e(f,isDaniel?8:28,isDaniel?48:78),heading=(isDaniel?.12:.32)+turn*(isDaniel?.81:.59);
 const check=isDaniel?pulse(f,4,14,30):pulse(f,35,51,74),yaw=-(isDaniel?.14:.88)*look+(isDaniel?-.76:.54)*pivot+(isDaniel?1.32:-.79)*check;
 const pose={kopfNeigung:(isDaniel?10:-7)+1.4*cs*w-3*look+1.6*beat-4*pivot,kopfDrehung:yaw,blickX:Math.max(-1,Math.min(1,yaw+(isDaniel?.2:-.2))),blickY:(isDaniel?.96:.63)-.52*pivot+.14*check,
 mundOffen:mouth*(isDaniel?.47:.43),mundKurve:isDaniel?.20:.13,mundBreite:isDaniel?.94:.90,brauenWinkel:-.25,brauenHoehe:isDaniel?.23:.07,
 augenOffen:.90-.12*beat-.8*pulse(f,isDaniel?30:48,isDaniel?32:50,isDaniel?36:55)};
 const shoulderFar:P=[52-16*heading,-533+breath],elFar:P=[96+18*cs*w+(isDaniel?13:-2),-429-(isDaniel?7:0)],wrFar:P=[112+25*cs*w+(isDaniel?20:-1),-334-23*Math.max(0,cs)*w];
 const shoulderNear:P=[-61+5*heading,-533+breath];
 // Daniel snatched his phone and lifts it to film back past his near shoulder.
 // Duc is already filming: his device stays lower, then tilts as he looks at Daniel.
 const elNear:P=isDaniel?[-113+8*cs*w,-442-30*pivot]:[-102+5*cs*w,-445-8*pivot];
 const wrNear:P=isDaniel?[-130-12*pivot+6*cs*w,-482-90*pivot]:[-161+3*cs*w,-516-30*pivot+5*check];
 const red=isDaniel,top=red?'#a8473d':'#d98b3a',fold=red?'#86352e':'#b86e27',skin=red?'#f2b08a':'#e59c66';
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
  <ellipse cx="-8" cy="0" rx="109" ry="8" fill="#263741" opacity=".29"/>
  {[-1,1].map(s=>{const q=((p+(s===1?.5:0))%1+1)%1,u=clip((q-.58)/.42),ax=s*17+(.29-q+u*u*(3-2*u))*cycle;return <ellipse key={s} cx={ax+8} cy=".5" rx={42-15*Math.sin(Math.PI*u)} ry="3.5" fill="#223444" opacity={.35-.26*Math.sin(Math.PI*u)}/>;})}
  <StepLeg phase={p} side={-1} dark red={red} step={w} cycle={cycle} rise={rise}/>
  <StepLeg phase={p+.5} side={1} dark={false} red={red} step={w} cycle={cycle} rise={rise}/>
  <g transform={`translate(0 ${rise}) skewX(${-2.6*turn}) scale(${1-.31*heading} 1)`}>
   <SpectatorArm s={shoulderFar} el={elFar} w={wrFar} phone={false} tilt={-8+9*cs*w} red={red}/>
   <g transform={`translate(0 ${breath})`}>
    <path d="M-66 -550Q-81 -584 -49 -595Q-17 -608 23 -602Q58 -602 73 -581Q80 -567 67 -551Z" fill={fold}/>
    <path d="M-33 -573Q-49 -571 -68 -562Q-81 -557 -83 -539Q-86 -507 -77 -466Q-69 -417 -76 -369Q-81 -343 -68 -331Q-30 -318 16 -323Q48 -322 74 -328Q80 -352 70 -392Q64 -435 78 -483Q90 -532 76 -550Q57 -568 25 -573Z" fill={top}/>
    <path d="M-70 -401Q-65 -385 -59 -377L-63 -391Q-56 -382 -50 -379Q-62 -396 -70 -401Z M55 -410Q62 -419 67 -440L65 -411L56 -392Z M-70 -340Q-11 -326 75 -340L73 -328Q11 -314 -67 -330Z" fill={fold}/>
    <path d="M-39 -401Q-8 -407 50 -399Q50 -380 62 -364Q36 -351 -49 -355Q-37 -372 -39 -401Z" fill={fold}/>
    <path d="M-26 -609L-27 -568Q-5 -543 26 -564L26 -611Z" fill={skin}/>
    <path d="M-26 -600Q0 -577 26 -601L25 -588Q-1 -565 -26 -581Z" fill={red?'#d27b5c':'#bf6443'}/>
    <path d="M-38 -573Q-8 -548 31 -572L29 -556Q1 -533 -27 -549Z" fill={fold}/>
    <path d="M-13 -554Q-15 -533 -12 -509M12 -555Q16 -535 17 -517" fill="none" stroke="#fff9e8" strokeWidth="4" strokeLinecap="round"/>
   </g>
   <SpectatorArm s={shoulderNear} el={elNear} w={wrNear} phone tilt={(isDaniel?-7:-18)+11*pivot+5*cs*w} red={red} front/>
   <g transform={`translate(${10*yaw+8*turn} ${-676+breath}) rotate(${pose.kopfNeigung} 0 90) scale(${.74+.10*heading} .74)`}><FaceAngle yaw={Math.max(-1,Math.min(1,yaw))}>
    {red?<DanielKopf pose={pose} lachen={beat} schief={.30*look} kappe/>:
     <><DucKopf pose={pose} lachen={beat} schief={.21*look}/><path d="M-100 -96Q-96 -168 0 -170Q96 -168 100 -96Q50 -110 0 -110Q-50 -110 -100 -96Z" fill="#20253a"/><path d="M-22 -104Q0 -128 22 -104Z" fill="#17181f"/><rect x="-30" y="-110" width="60" height="7" rx="3" fill="#3a4256"/></>}
   </FaceAngle></g>
  </g></g>;
}
function Leave({f,frames,mouthOpen}:{f:number;frames:number;mouthOpen?:Envelope}){
 // He finishes the jab while reducing them to a silhouette at the right.
 // Daniel leaves slightly earlier. Distance travelled, not elapsed time, advances the feet.
 const depart=(wait:number,stop:number)=>{const u=clip((f-wait)/(stop-wait));return .54*u+.46*u*u*(3-2*u);};
 const b=depart(9,frames*.89), a=depart(16,frames*.96);
 const mDuc=clip(mouthOpen?.('S2-10',f)??0);
 const mx1=clip(mouthOpen?.('S2-X1',f)??0),mx2=clip(mouthOpen?.('S2-X2',f)??0);
 const away=e(f,frames*.23,frames*.72), atHands=e(f,frames*.53,frames*.88);
 const camera=e(f,5,frames-1),zoom=1.02-.02*camera,cx=954+15*camera,cy=543;
 return <svg xmlnsXlink="http://www.w3.org/1999/xlink" width="1920" height="1080" viewBox={`${cx-960/zoom} ${cy-540/zoom} ${1920/zoom} ${1080/zoom}`}>
 <Plate/><V1Shadow/>
 <SeatedV1 hip={[660,900]} lean={-8-4*atHands} breath={1+.85*amb(f)}
  left={at([487,932],[588,785],e(f,frames*.57,frames*.92))}
  right={at([672,766],[682,747],e(f,frames*.46,frames*.78))}
  plant={1-e(f,frames*.57,frames*.67)} grip={.27-.18*atHands} flinch={0} handRot={-58+10*atHands}
  look={{kopfNeigung:5-5*away+9*atHands,kopfDrehung:.53-.68*atHands,
  blickX:.95-.76*atHands,blickY:-.77+.22*away+1.98*atHands,
  augenOffen:.85-.68*pulse(f,32,34,40)-.15*atHands,brauenWinkel:.76,brauenHoehe:-.07,
  mundKurve:-.59,mundBreite:.89,mundOffen:0}}/>
 <ExitActor isDaniel x={1340+912*b} y={994+7*b} k={.9} f={f} cycle={249} phase={.24+912*b/(249*.9)} travel={b} look={1-.83*e(f,frames*.31,frames*.62)}
 mouth={mx2}/>
 <ExitActor isDaniel={false} x={1047+1173*a} y={1028+8*a} k={.96} f={f} cycle={252} phase={.035+1173*a/(252*.96)} travel={a} look={1-.84*e(f,frames*.39,frames*.73)}
 mouth={Math.max(mDuc,mx1)}/>
 </svg>;
}
function Hands({f,frames}:{f:number;frames:number}){
 const rising=e(f,1,Math.min(35,frames*.52)),drop=e(f,frames*.70,frames);
 return <V1HaendePOV localFrame={f} schmutzig zittern={.08+.55*rising-.09*drop}
  heben={.01+.99*rising-.038*drop} haut="#e2a486" schatten="#bd7963" licht="#ecb49a"/>;
}
function Why({f,frames,mouthOpen}:{f:number;frames:number;mouthOpen?:Envelope}){
 // Infer the actual four spoken groups from the current recording. New takes
 // need no change to these acting keys: merge within-word pauses ≤4 frames.
 const spans:[number,number][]=[];
 if(mouthOpen)for(let i=0;i<frames;i++)if(mouthOpen('S2-11',i)>.09){
   const last=spans[spans.length-1]; if(last&&i-last[1]<=5)last[1]=i;else spans.push([i,i]);
 }
 const end=spans[spans.length-1]?.[1]??(frames-99), lastStart=spans[spans.length-1]?.[0]??end-12;
 const first=spans[0]?.[0]??10, second=spans[Math.min(1,spans.length-1)]?.[0]??Math.round(end*.4);
 const glance=e(f,lastStart-7,lastStart+1), headFollows=e(f,lastStart-2,end+3);
 const letGo=e(f,end+11,end+42),flinch=pulse(f,second-4,second+3,second+19),inhale=pulse(f,lastStart-14,lastStart-5,lastStart+3);
 const blink=.91*pulse(f,second-8,second-6,second-1)+.79*pulse(f,end+22,end+24,end+31);
 const fade=e(f,Math.max(end+48,frames-49),frames-1);
 const open=clip(mouthOpen?.('S2-11',f)??0),active=e(f,first-5,first+2)*(1-e(f,end+5,end+11));
 const lens=e(f,5,end+11),z=3.78+1.95*lens,cx=648-15*lens,cy=615-20*lens;
 const breath=.96*inhale+.55*Math.sin(f*.066)*(1-letGo);
 return <svg width="1920" height="1080" viewBox={`${cx-960/z} ${cy-540/z} ${1920/z} ${1080/z}`}>
 <rect x="240" y="270" width="1000" height="620" fill="#506170"/>
 <path fill="#485968" d="M240 325H1240V414L1052 409L848 421L589 406L240 431Z"/>
 <path fill="#657a8a" d="M240 486L465 466L421 475L534 473L442 483L480 484L356 496L240 501Z M850 710L1086 679L1044 688L1150 679L1052 694L1084 695L907 713Z"/>
 <path fill="#8295a2" d="M276 489L434 477L362 485Z M904 704L1046 687L1009 695Z"/>
 <path fill="#415461" d="M240 670L383 628L445 623L387 632L267 673Z M970 429L1045 413L1128 412L1044 420Z"/>
 <SeatedV1 hip={[660,900]} lean={-11.9+.9*inhale+2.6*headFollows-1.6*letGo} breath={breath}
  left={[588-4*letGo,777+21*letGo]} right={[686+5*letGo,739+18*letGo-4*inhale]} plant={0} grip={.16+.30*flinch-.08*letGo}
  handRot={-48+3*flinch+6*letGo} flinch={.16*flinch}
  look={{kopfNeigung:10+3.3*flinch-6.1*headFollows+3.2*letGo,kopfDrehung:-.17+.28*headFollows-.06*letGo,
   blickX:-.28+.18*e(f,first+2,first+5)+.57*glance-.28*e(f,end+9,end+13),blickY:1.55+.18*flinch-.99*glance+.67*letGo,
   augenOffen:Math.max(.05,.81-.12*flinch+.13*glance-.22*letGo-blink),brauenWinkel:.71+.21*flinch+.12*glance,
   brauenHoehe:.02+.16*active+.32*glance-.27*letGo,mundOffen:open*(.71+.12*headFollows),
   mundBreite:.81-.13*open*glance+.10*open*(1-glance),mundKurve:-.59-.14*flinch-.14*letGo}}/>
 <rect x="-2000" y="-2000" width="6000" height="6000" fill="#000" opacity={fade}/></svg>;
}
/** Each callback's localFrame is measured from the START OF THE SHOT (not the take).
 * Offscreen S2-09 intentionally has no synthetic speaking face. The timeline should
 * mix it beginning at +10, S2-10 at +6, S2-11 at +10. For 2.14 size to 10+take+96. */
export function EndingShots({durations=ENDING_SHOT_FRAMES,mouthOpen}:EndingProps){
 const frame=useCurrentFrame();
 return <EndingFrame frame={frame} durations={durations} mouthOpen={mouthOpen}/>;
}
export function EndingFrame({frame,durations=ENDING_SHOT_FRAMES,mouthOpen}:EndingProps & {frame:number}){
 let f=frame,shot=0;
 while(shot<3 && f>=(durations[shot]??ENDING_SHOT_FRAMES[shot])){f-=durations[shot]??ENDING_SHOT_FRAMES[shot];shot++;}
 const n=durations[shot]??ENDING_SHOT_FRAMES[shot];
 if(shot===0)return <GroundHit f={f} frames={n}/>;
 if(shot===1)return <Leave f={f} frames={n} mouthOpen={mouthOpen}/>;
 if(shot===2)return <Hands f={f} frames={n}/>;
 return <Why f={f} frames={n} mouthOpen={mouthOpen}/>;
}
