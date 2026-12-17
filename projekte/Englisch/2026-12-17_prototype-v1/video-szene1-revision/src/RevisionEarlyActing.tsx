// Szene 1 allein: feste Gelenke und Requisitenpunkte, mit den Originalköpfen.
import { BenKopf, benFarbenTag, type BenPose } from "./figuren/Ben";
import { VictorBlazerTorso, VictorBlazerAermelOben, VictorBlazerAermelUnten } from "./figuren/Blazer";
import { DucKopf, ducTag } from "./figuren/stilB/duc";
import { grundPose, type Pose } from "./figuren/typen";
import { kurve } from "./Regie";
type Pt = readonly [number, number];
type Hand = "release" | "pinch" | "open" | "support";
const TAU = Math.PI / 180;
const sin = (a:number) => Math.sin(a * TAU);
const cos = (a:number) => Math.cos(a * TAU);
export const ein = (f:number,a:number,b:number) => kurve(f,[a,0],[b,1]);
export const mix = (a:number,b:number,t:number) => a+(b-a)*t;
const bound = (value:number,a:number,b:number) => Math.max(a,Math.min(b,value));

// Positive Winkel zeigen hier vom hängenden Arm weg in Richtung x+; die
// auf verschiedenen Konventionen beruhenden alten Rigs werden unten adaptiert.
function glieder(dx:number,dy:number,ob:number,un:number,beug:1|-1) {
  const r=bound((dx*dx+dy*dy-ob*ob-un*un)/(2*ob*un),-.975,.975);
  const e=beug*Math.acos(r);
  const s=Math.atan2(dx,dy)-Math.atan2(un*Math.sin(e),ob+un*Math.cos(e));
  return [s/TAU,e/TAU] as const;
}
function imTorso(w:Pt, position:Pt, scale:number, tilt:number,pivot:number, lift=0):Pt {
  const x=(w[0]-position[0])/scale;
  const y=(w[1]-position[1])/scale-pivot-lift;
  return [cos(tilt)*x+sin(tilt)*y,pivot-sin(tilt)*x+cos(tilt)*y];
}

// Die Linse dreht nur mit dem Arm; Form, Zeiger und Modell bleiben die aus dem Film.
function Uhr(){
  return <g transform="translate(0 -6)">
    <rect x="-20" y="-8" width="40" height="15" rx="2" fill="#e1ae55"/>
    <circle r="11" fill="#fff8dc" stroke="#a9783f" strokeWidth="2"/>
    <path d="M0 -5V0L4 3" stroke="#141824" strokeWidth="2.4" fill="none" strokeLinecap="round"/>
  </g>;
}
function Handform({skin,shade,art,bend=1}:{skin:string,shade:string,art:Hand,bend?:number}){
  if(art==="open")return <>
    <path fill={skin} d="M-14-3H14Q22 5 24 17L27 28Q31 33 29 37Q27 41 22 37L15 31L14 50Q14 56 10 56Q6 56 6 52L5 38L2 55Q1 60-3 59Q-8 58-7 53L-5 39L-11 51Q-14 56-18 53Q-21 51-19 46L-15 36L-23 42Q-27 45-30 41Q-32 38-28 34L-18 19Z"/>
    <path fill={shade} opacity=".65" d="M-14 0Q-11 14-15 26L-24 37L-28 36L-17 19ZM-10 25Q1 34 13 25Q10 34-1 36Z"/>
    <path d="M-7 36L-4 30M6 38L6 33M14 34L12 28" fill="none" stroke={shade} strokeWidth="1.9" strokeLinecap="round" opacity=".72"/>
  </>;
  if(art==="pinch"||art==="support")return <>
    <path fill={skin} d="M-15-4H15L18 4Q24 5 26 14Q28 22 22 24L15 19Q18 27 16 31Q15 35 11 36Q11 41 6 42Q2 47-5 43Q-11 43-15 38Q-22 28-20 14Z"/>
    <path fill={shade} opacity=".76" d="M-15 0Q-15 16-12 26Q-8 35 4 40L-5 43Q-17 42-20 29L-20 14ZM11 8Q10 16 16 21L22 24L25 21Q16 17 17 11Z"/>
    <g fill="none" stroke={shade} strokeWidth="2" strokeLinecap="round" opacity=".82" transform={`translate(0 ${2*(1-bend)})`}>
      <path d="M-7 38Q-2 40 3 38M2 33Q7 35 11 31M8 26Q13 29 16 25"/>
    </g>
  </>;
  return <>
    <path fill={skin} d="M-15-3H15Q21 8 20 20Q24 26 20 30L15 28L12 41Q8 47 3 43Q-1 49-6 44Q-12 46-14 40Q-20 37-19 25L-18 12Z"/>
    <path fill={shade} opacity=".63" d="M-15 1Q-13 13-14 22Q-13 34-5 44Q-11 46-14 40Q-20 36-19 25L-18 12ZM4 42L8 32L10 25L11 24L10 41Z"/>
  </>;
}
function BenArm({s,angles,hand}:{s:1|-1,angles:Pt,hand:Hand}){
  const [a,e]=angles;
  return <g transform={`translate(${-s*114} -656) scale(${s} 1) rotate(${a})`}>
    <VictorBlazerAermelOben oberarmLaenge={138}/>
    <g transform={`translate(0 138) rotate(${e})`}>
      <VictorBlazerAermelUnten unterarmLaenge={130} mitManschette/>
      <g transform="translate(0 127)"><Handform skin={benFarbenTag.haut} shade={benFarbenTag.hautSchatten} art={hand}/></g>
    </g>
  </g>;
}
export function VictorEarly({x=1279,y=927,k=.72,pose,
  links="release",rechts="release",foot=0}:{x?:number,y?:number,k?:number,pose:BenPose,links?:Hand,rechts?:Hand,foot?:number}){
 const p={...grundPose,...pose};
 const w = pose.schweissWeg ?? 0;
 const sweat = Math.min(1,w*10,(1-w)*8)*.58;
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
   <ellipse rx="141" ry="16" fill="#294451" fillOpacity=".61"/>
   {([-1,1] as const).map(s=><g key={s} transform={`translate(${s*foot} 0) scale(${s} 1)`}>
     <path d="M-1 -448H82L79 -328L70 -34H15L7 -340Z" fill="#263042"/>
     <path d="M53 -446H82L73 -230L63 -34H49L51 -228Z" fill="#1a2230"/>
     <path d="M15 -38H72L102 -13V0H13Z" fill="#121824"/>
     <rect x="13" y="-7" width="89" height="7" rx="2" fill="#252e3e"/>
   </g>)}
   <g transform={`translate(0 ${-p.atem*4}) rotate(${p.koerperNeigung} 0 -445)`}>
     <path d="M-44-694H44L114-678Q130-672 128-652L92-436H-92L-128-652Q-130-672-114-678Z" fill="#faf7ee"/>
     <path d="M68-687L114-678L128-652L92-436H58Z" fill="#d9e0e6"/>
     <path d="M-44-694H44L0-636ZM-44-694L-10-656L-30-634L-62-670ZM44-694L10-656L30-634L62-670Z" fill="#fff"/>
     <rect x="-6" y="-671" width="12" height="224" fill="#d9e0e6" fillOpacity=".46"/>
     <VictorBlazerTorso mitEinstecktuch/>
     <BenArm s={1} angles={[p.armLinksSchulter,p.armLinksEllbogen]} hand={links}/>
     <BenArm s={-1} angles={[p.armRechtsSchulter,p.armRechtsEllbogen]} hand={rechts}/>
     <g transform={`rotate(${p.kopfNeigung} 0 -692)`}>
       <path d="M-36-762H36L43-690Q0-662-43-690Z" fill={benFarbenTag.haut}/>
       <path d="M-37-754H37L40-718L-6-695L-40-716Z" fill={benFarbenTag.hautSchatten}/>
       <g transform="translate(0 -846) scale(1.12)">
        <BenKopf pose={{...pose,schweissTropfen:false}}/>
        {pose.schweissTropfen && sweat>0 && <g transform={`translate(${54-3*w} ${-18+59*w})`}>
          <path d="M0-9Q5-3 4 2Q3 6-1 5Q-5 4-4 0Z" fill="#72b4b1" fillOpacity={sweat}/>
          <path d="M-1-3Q-3-1-2 1" stroke="#eff8e5" strokeWidth="1.2" opacity={sweat} fill="none"/>
        </g>}
       </g>
     </g>
   </g>
 </g>;
}

const ducSuit="#33274a";
const ducShade="#251b38";
const ducCuff="#fff5e3";
function DucArm({s,angles,hand}:{s:1|-1,angles:Pt,hand:Hand}){
  const [a,e]=angles;
  return <g transform={`scale(${s} 1) translate(78 -538) rotate(${-a})`}>
    <path d="M0 0L4 128" stroke={s>0?ducSuit:ducShade} strokeWidth="46" strokeLinecap="round"/>
    <g transform={`translate(4 128) rotate(${-e})`}>
      <path d="M0 0V110" stroke={s>0?ducSuit:ducShade} strokeWidth="39" strokeLinecap="round"/>
      <path d="M12 9V96" stroke={ducShade} strokeOpacity=".37" strokeWidth="9" strokeLinecap="round"/>
      <rect x="-18" y="104" width="36" height="13" rx="2" fill={ducCuff}/>
      <g transform="translate(0 114)">
        <Handform skin={ducTag.haut} shade={ducTag.schatten} art={hand}/>
        {s===1&&<Uhr/>}
      </g>
    </g>
  </g>;
}
export function VanceEarly({x=257,y=895,k=.86,pose,schief=0,links="release",rechts="release"}:{
 x?:number,y?:number,k?:number,pose:Partial<Pose>,schief?:number,links?:Hand,rechts?:Hand}){
 const p={...grundPose,...pose};
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
   <ellipse rx="139" ry="17" fill="#294451" fillOpacity=".61"/>
   {([-1,1] as const).map(s=><g key={s} transform={`scale(${s} 1)`}>
     <path d="M4-352H64L56-30H14Z" fill={ducShade}/><path d="M8-38H62L86-16Q90 0 74 0H6Z" fill="#161824"/>
     <rect x="6" y="-8" width="78" height="8" rx="2" fill="#252739"/>
   </g>)}
   <g transform={`rotate(${p.koerperNeigung} 0 -340)`}>
    <path d="M-70-330L-86-536Q-82-556-60-562L-24-572H24L60-562Q82-556 86-536L70-330Z" fill={ducSuit}/>
    <path d="M-24-612L-26-566Q0-552 26-566L24-612Z" fill={ducTag.haut}/>
    <path d="M-24-598Q0-580 24-598L25-584Q0-566-25-584Z" fill={ducTag.schatten}/>
    <path d="M-30-572H30L0-470Z" fill={ducCuff}/>
    <path d="M-9-566H9L5-546L12-486L0-462L-12-486L-5-546Z" fill="#be5445"/>
    <path d="M28-574L52-532L36-524L50-516L0-446L24-572ZM-28-574L-52-532L-36-524L-50-516L0-446L-24-572Z" fill={ducShade}/>
    <circle cx="0" cy="-415" r="4" fill={ducShade}/>
    <DucArm s={-1} angles={[p.armRechtsSchulter,p.armRechtsEllbogen]} hand={rechts}/>
    <g transform={`translate(0 ${-676-p.atem*4}) rotate(${p.kopfNeigung} 0 90) scale(.74)`}>
      <DucKopf pose={p} schief={schief}/>
    </g>
    <DucArm s={1} angles={[p.armLinksSchulter,p.armLinksEllbogen]} hand={links}/>
   </g>
 </g>;
}

// Lewis: reference in the established day-lab. Keep cuffs beyond the laptop-screen
// occluder in a believable reach envelope; alternate contact and recovery on the keyboard.
export function lewisTasten(f:number,{tilt=-2.4,breath=.44,release=0}:{
 tilt?:number,breath?:number,release?:number}={}):Partial<Pose>{
 const hit=(peaks:number[])=>Math.max(0,...peaks.map(t=>kurve(f,[t-2,0],[t,1],[t+3,0])));
 const a=hit([4,10,15,28,33,45,57,63,69,87,92,97,111]),b=hit([7,20,24,36,49,54,76,80,89,101,108,116]);
 const west:Pt=[1534+9*sin(4.8*f)+3*a,617+4*a-9*release];
 const east:Pt=[1634-4*sin(5.5*f)-12*release,617+4*b-2*release];
 const w=imTorso(west,[1655,893],.66,tilt,-445,-breath*4),e=imTorso(east,[1655,893],.66,tilt,-445,-breath*4);
 const l=glieder(-(w[0]+108),w[1]+656,136,143,-1);
 const r=glieder(e[0]-108,e[1]+656,136,143,1);
 return {armLinksSchulter:l[0],armLinksEllbogen:l[1],armRechtsSchulter:r[0],armRechtsEllbogen:r[1]};
}

export function v1Arm(side:1|-1,target:Pt,position:Pt,tilt:number,k=.93,atem=.4){
 const p=imTorso(target,position,k,tilt,-330,-atem*4);
 const x=p[0]*side-85,y=p[1]+536;
 const a=glieder(x,y,130,139,side===1?1:-1);
 return a;
}

// In der Präsentationspose 1.05 stehen die Handflächen in freiem Raum:
 // Victor berührt weder das Shirt auf dem Stuhl noch das Keyboard.
export function victorPraesentation(links:Pt,rechts:Pt,pose:BenPose,blend:number):BenPose{
 const a=(s:1|-1,world:Pt)=>{
   const L=imTorso(world,[1325,927],.72,pose.koerperNeigung??0,-445,-4*(pose.atem??0));
   return glieder(-(L[0]+s*114)*s,L[1]+656,138,130,1);
 };
 const al=a(1,links),ar=a(-1,rechts);
 return {
  ...pose,
  armLinksSchulter:mix(pose.armLinksSchulter??0,al[0],blend),
  armLinksEllbogen:mix(pose.armLinksEllbogen??0,al[1],blend),
  armRechtsSchulter:mix(pose.armRechtsSchulter??0,ar[0],blend),
  armRechtsEllbogen:mix(pose.armRechtsEllbogen??0,ar[1],blend),
 };
}
