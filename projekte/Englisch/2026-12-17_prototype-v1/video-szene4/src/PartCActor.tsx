import React from "react";
import { ErijonKopf } from "./figuren/stilB/erijon";
import { grundPose, type Pose } from "./figuren/typen";
import { VictorBlazerTorso, blazerFarbenNacht as cloth } from "./figuren/Blazer";
import { Laptop } from "./sets/labor/Tisch";

/** Actor-space origin = planted feet, eye-line = y -676, same proportions as the approved rig. */
export type CPoint = readonly [number, number];
type Hand = "rest"|"touch"|"grip"|"support"|"lapel"|"sleeve";
export type CArmTarget = {at:CPoint; hand?:Hand; turn?:number; bend?:number; depth?:number};
const ink="#18324e", skin="#28607a", skinLit="#41809a";
const mix=(a:number,b:number,t:number)=>a+(b-a)*t;
const P=(a:CPoint,b:CPoint,t:number):CPoint=>[mix(a[0],b[0],t),mix(a[1],b[1],t)];
const dir=(a:CPoint,b:CPoint)=>Math.atan2(b[1]-a[1],b[0]-a[0])*180/Math.PI-90;
const stage=(a:CPoint,r:number)=>`translate(${a[0]} ${a[1]}) rotate(${r})`;
function joint(base:CPoint,t:CPoint,side:number,bend:number,depth=1){
  const dx=t[0]-base[0],dy=t[1]-base[1],d0=Math.hypot(dx,dy)||1;
  const scale=Math.min(1,Math.max(depth,(d0+.08)/236)),u=124*scale,v=112*scale;
  const d=Math.min(u+v-.08,Math.max(Math.abs(u-v)+.08,d0)), nx=dx/d0,ny=dy/d0;
  const a=(u*u-v*v+d*d)/(2*d),h=Math.sqrt(Math.max(0,u*u-a*a))*-side*bend;
  return {e:[base[0]+a*nx-h*ny,base[1]+a*ny+h*nx] as CPoint,w:[base[0]+d*nx,base[1]+d*ny] as CPoint};
}
function CHand({s,kind}:{s:number;kind:Hand}){
  if(kind==="support")return <g transform={`scale(${-s} 1)`}>
    <path fill={skin} d="M-12 -4Q-4 -9 5 -9L17 -13Q23 -17 29 -15Q31 -13 26 -9L22 -6L40 -8Q48 -8 48 -3Q47 -1 42 0L45 1Q46 5 41 6L23 10Q12 15 1 11L-12 8Z"/>
    <path fill={skinLit} d="M6 -8L21 -15Q27 -17 29 -14L23 -9L15 -7Z"/>
    <path fill={ink} d="M14 9L40 3Q44 2 46 2Q46 5 40 6L24 10Q16 13 9 12Z"/>
  </g>;
  if(kind==="sleeve")return <g transform={`scale(${-s} 1)`}>
    <path d="M-14 -7Q-5 -14 6 -13L13 -12L19 -15Q24 -17 27 -14Q29 -11 24 -7L17 -3L23 -4Q31 -3 32 2Q32 5 26 6L20 6Q29 5 29 10Q28 14 21 14H16Q23 14 22 17Q21 20 14 20L3 17Q-5 15 -12 7Z" fill={skin}/>
    <path d="M8 -11L18 -15Q24 -18 27 -14L23 -11L16 -9Z M24 0Q29 0 31 2L27 3Z" fill={skinLit}/>
    <path d="M8 16Q17 18 22 15Q24 19 17 20L7 18Z" fill={ink}/>
  </g>;
  if(kind==="grip"||kind==="touch")return <g transform={`scale(${-s} 1)`}>
    <path fill={skin} d="M-11 -7L2 -12Q11 -15 20 -11L31 -9Q38 -6 35 -2Q34 0 29 0L18 -2L23 2L38 4Q42 6 40 9Q39 11 34 10L37 12Q38 15 34 17L29 16Q30 20 24 20L13 16L1 14Q-7 12 -12 7Z"/>
    <path fill={ink} d="M13 14Q23 19 29 17Q28 21 24 20L8 16Z"/>
    <path fill={skinLit} d="M-2 -10L10 -13Q17 -14 22 -11L30 -8L18 -9L9 -10Z"/>
  </g>;
  if(kind==="lapel")return <g transform={`scale(${-s} 1)`}>
    <path fill={skin} d="M-10 5Q-10 -2 -5 -8L5 -18L14 -23Q18 -23 18 -19L13 -12L23 -18Q27 -19 28 -15L22 -8L29 -12Q34 -14 33 -9L27 -2Q32 -5 34 -2Q35 1 31 5L19 15Q11 19 2 16L-10 12Z"/>
    <path fill={skinLit} d="M-5 -7L6 -18L14 -23L17 -22L11 -17L1 -6Z"/>
    <path fill={ink} d="M4 16Q15 16 24 9L32 2Q33 5 28 8L19 15Q11 19 4 17Z"/>
  </g>;
  return <g transform={`scale(${s} 1)`}>
    <path fill={skin} d="M-13 -6Q-3 -9 11 -5L14 3Q18 7 19 13Q18 17 15 17L12 12L15 25Q15 30 12 30L9 28Q10 35 6 36L2 34Q0 38 -3 34Q-7 36 -9 31L-15 17Q-18 8 -13 -6Z"/>
    <path fill={ink} d="M1 34Q5 32 4 24L8 30L9 27L12 29Q15 28 15 23Q17 32 12 31L9 29Q10 35 6 36L2 34Q0 36 -2 35Z"/>
  </g>;
}
function ArmC({s,target,jacket,handsOnly=false}:{s:-1|1;target:CArmTarget;jacket:boolean;handsOnly?:boolean}){
  const base:CPoint=[s*85,-537],{e,w}=joint(base,target.at,s,target.bend??1,target.depth??1),
    a=dir(base,e),b=dir(e,w),ul=Math.hypot(e[0]-base[0],e[1]-base[1]),ll=Math.hypot(w[0]-e[0],w[1]-e[1]);
  return <g>
   {!handsOnly&&<> <g transform={stage(base,a)}>
    <path fill={jacket?cloth.stoff:skin} d={`M-24 0Q-25 -22 0 -25Q25 -24 25 0L21 ${ul}Q17 ${ul+13} 0 ${ul+16}Q-17 ${ul+14} -20 ${ul}Z`}/>
    {!jacket&&<path fill={s<0?"#507a90":"#547f95"} d="M-28 1Q-28 -27 -1 -29Q26 -29 30 -1L28 63Q0 68 -27 62Z"/>}
    {!jacket&&<path fill="#355b72" opacity=".70" d="M-26 57Q-3 63 28 57L28 63Q3 69 -27 62Z"/>}
    <path fill={jacket?cloth.stoffSchatten:ink} opacity={jacket?.8:.3} d={`M17 ${jacket?2:67}L23 ${jacket?2:66}L20 ${ul}Q16 ${ul+12} 9 ${ul+12}L13 ${ul-13}Z`}/>
   </g>
   <g transform={stage(e,b)}>
    <path fill={jacket?cloth.stoff:skin} d={`M-20 1Q-21 -18 -3 -20Q16 -24 21 -3Q20 ${ll*.5} 14 ${ll+1}H-13Q-18 ${ll*.53} -20 1Z`}/>
    <path fill={jacket?cloth.stoffSchatten:ink} opacity={jacket?.85:.35} d={`M12 1L20 -3Q20 ${ll*.5} 14 ${ll+1}H8Q13 ${ll*.37} 12 1Z`}/>
    {jacket&&<><path fill={cloth.manschette} d={`M-14 ${ll-8}L15 ${ll-9}L14 ${ll+2}L-13 ${ll+3}Z`}/><circle cx="-8" cy={ll-19} r="2" fill={cloth.knopf}/><circle cx="-8" cy={ll-25} r="2" fill={cloth.knopf}/></>}
   </g>
   </>}
   <g transform={stage(w,target.turn??((target.hand==="support"||target.hand==="lapel"||target.hand==="touch"||target.hand==="grip")?0:b))}><CHand s={s} kind={target.hand??"rest"}/></g>
  </g>;
}
export const CCarry:{left:CPoint;right:CPoint}={left:[-113,-382],right:[120,-383]};
function defaultTarget(s:-1|1,hold:number,lapel:number):CArmTarget {
 const loose:CPoint=[s*112,-307], dest=s===-1?CCarry.left:CCarry.right;
 if(lapel>0)return {at:P(loose,[s*60,-506],lapel),hand:lapel>.4?"lapel":"rest",turn:0};
 return {at:P(loose,dest,hold),hand:hold>.3?"support":"rest",turn:hold>.3?0:undefined,bend:hold>.3?-1:1,depth:hold>.3?.74:1};
}
export function BlazerV1({pose={},lapel=0,hold=0,lamp=0,jacket=true,left,right,hideLeft=false,hideRight=false,onlyArms=false,handsOnly=false,locke=0}:
 {pose?:Partial<Pose>;lapel?:number;hold?:number;lamp?:number;jacket?:boolean;left?:CArmTarget;right?:CArmTarget;hideLeft?:boolean;hideRight?:boolean;onlyArms?:boolean;handsOnly?:boolean;locke?:number}){
 const p={...grundPose,...pose}, l=left??defaultTarget(-1,hold,lapel),r=right??defaultTarget(1,hold,lapel);
 return <g>
  {!onlyArms&&([-1,1] as const).map(s=><g key={s} transform={`scale(${s} 1)`}>
    <path fill="#192a42" d="M-1 -348H65L62 -186L58 -20H13L9 -184L0 -262Z"/>
    <path fill="#202539" d="M56 -330H65L62 -186L58 -20H45L51 -186Z"/>
    <path fill="#668799" d="M12 -37H59L81 -20Q87 -16 85 -4H10Z"/><path fill="#93a6b0" d="M10 -9H85V0H10Z"/>
  </g>)}
  <g transform={`translate(0 ${-p.atem*4}) rotate(${p.koerperNeigung} 0 -330)`}>
   {!onlyArms&&<>
    <path fill="#527e95" d="M-70 -323L-65 -385L-92 -564L-32 -578H32L92 -564L65 -385L70 -323Z"/>
    <path fill="#28516c" d="M-81 -501L-55 -386L-61 -342L22 -323H-70L-65 -385Z"/>
    <path fill={skin} d="M-26 -627H26L34 -576Q0 -549 -34 -576Z"/><path fill={ink} d="M-27 -623H27L29 -602L-5 -580L-30 -597Z"/>
    <path d="M-36 -576Q0 -543 36 -576" fill="none" stroke="#28516c" strokeWidth="8"/>
    {!jacket&&<text x="21" y="-505" fontSize="22" fontWeight="bold" fill="#363951">V-1</text>}
    {jacket&&<g transform="translate(0 -8) scale(.732 .815)"><VictorBlazerTorso nacht/></g>}
   </>}
   {!hideLeft&&<ArmC s={-1} target={l} jacket={jacket} handsOnly={handsOnly}/>}
   {!hideRight&&<ArmC s={1} target={r} jacket={jacket} handsOnly={handsOnly}/>}
   {!onlyArms&&<g transform={`translate(0 -676) rotate(${p.kopfNeigung} 0 90) scale(.74)`}>
     <ErijonKopf nacht pose={p} locke={locke}/>
     {lamp>0&&<path opacity={Math.min(.37,lamp*.33)} fill="#9dffe1" d="M-49 73L-20 96Q2 106 21 96L48 69L22 101Q16 106 0 106Q-16 106 -22 101Z"/>}
   </g>}
  </g>
 </g>;
}
export function LaptopProp({x,y,display="NEXUS / LIVE",scale=1,turn=0}:{x:number;y:number;display?:React.ReactNode;scale?:number;turn?:number}){
 const w=.13+.87*Math.abs(Math.cos(Math.PI*turn)),edge=Math.sin(Math.PI*turn);
 return <g transform={`translate(${x} ${y}) scale(${scale})`}>
  {edge>.015&&<g opacity={Math.min(1,edge*2)}>
    <path d={`M109 138L${106-84*edge} 123L${106-86*edge} 129L101 156L114 156Z`} fill="#24394d"/>
    <path d={`M109 139L${106-84*edge} 123L${107-83*edge} 119L115 136Z`} fill="#607b8b"/>
  </g>}
  <g transform={`translate(107 0) scale(${w} 1) translate(-107 0)`}>
   {turn<.5?<g transform="translate(-1435 -491)"><Laptop display={display}/></g>:<>
    <path d="M-9 145L7 132L199 132L224 146L221 154Q217 157 207 157H.5Q-11 156 -9 145Z" fill="#152638"/>
    <path d="M-8 145L11 134H194L222 146Q218 149 208 149H4Q-4 148 -8 145Z" fill="#566d7a"/>
    <path d="M8 3Q9 -1 15 -1L198 2Q203 2 203 8L193 145L1 143Z" fill="#6b8494"/>
    <path d="M9 5Q10 1 16 1L196 4Q201 4 200 11L191 142L4 140Z" fill="#26394a"/>
    <path d="M10 6L20 4L15 135L5 140Z" fill="#354b5b"/>
    <path d="M20 2L184 4" stroke="#88bab2" strokeWidth="1.7" fill="none"/>
    <path d="M62 145L138 146" stroke="#1b2c3b" strokeWidth="2" fill="none"/>
   </>}
  </g>
 </g>;
}
