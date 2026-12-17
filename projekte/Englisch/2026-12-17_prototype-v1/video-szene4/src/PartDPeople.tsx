import React,{Children,isValidElement} from 'react';
import {Ben, type BenPose} from './figuren/Ben';
import {LewisKopf} from './figuren/Lewis';
import {DucKopf,DucFigur} from './figuren/stilB/duc';
import {ErijonD,BenD,GradeD} from './PartDTurn';
import type {Pose} from './figuren/typen';
import {Arm} from './figuren/stilB/teile';

export const sat=(n:number)=>Math.max(0,Math.min(1,n));
export const ease=(a:number,b:number,t:number)=>{const u=sat((t-a)/(b-a));return u*u*(3-2*u)};
export const mix=(a:number,b:number,u:number)=>a+(b-a)*u;
export const wave=(f:number,lag=0)=>Math.sin((f+lag)*2*Math.PI/95);
export const lid=(f:number,...beats:number[])=>Math.min(1,...beats.map(c=>f<c?Math.max(.115,1-(1-Math.min(1,(c-f)/3))*.97):.115+.885*ease(c,c+5,f)));
type Point=[number,number];

/** Tapered, joint-to-joint cel outline. Endpoints share their actual joint, never square-ended socks. */
function link(a:Point,b:Point,ra:number,rb:number,c:string){
 const dx=b[0]-a[0],dy=b[1]-a[1],l=Math.max(1,Math.hypot(dx,dy)),nx=-dy/l,ny=dx/l;
 return <path fill={c} d={`M${a[0]+nx*ra} ${a[1]+ny*ra}L${b[0]+nx*rb} ${b[1]+ny*rb}A${rb} ${rb} 0 0 0 ${b[0]-nx*rb} ${b[1]-ny*rb}L${a[0]-nx*ra} ${a[1]-ny*ra}A${ra} ${ra} 0 0 0 ${a[0]+nx*ra} ${a[1]+ny*ra}Z`}/>;
}
function chain(a:Point,b:Point,l1:number,l2:number,side:number):Point{
 const dx=b[0]-a[0],dy=b[1]-a[1],d=Math.max(.1,Math.hypot(dx,dy)),dc=Math.min(l1+l2-.01,Math.max(Math.abs(l1-l2)+.01,d));
 const along=(l1*l1-l2*l2+dc*dc)/(2*dc),off=Math.sqrt(Math.max(0,l1*l1-along*along))*side;
 return [a[0]+(along*dx-off*dy)/d,a[1]+(along*dy+off*dx)/d];
}
/** Canonical eyes/hair/jaw. The near shoulder crosses the far collar, never the head. */
export function PortraitD({who,x,y,k=1,lean=0,pose={},dark=false,shoulder=0}:{who:'v1'|'ben',x:number,y:number,k?:number,lean?:number,pose?:BenPose,dark?:boolean,shoulder?:number}){
 const v1=who==='v1',s=v1?-1:1,body=v1?(dark?'#102135':'#152b42'):(dark?'#25445c':'#467990');
 const shadow=v1?(dark?'#09121e':'#0d1b2c'):(dark?'#172d44':'#284c64'),edge=v1?(dark?'#263f52':'#315368'):(dark?'#426376':'#71a3b7');
 const skin=v1?'#28607a':'#336a84',shade=v1?'#18324e':'#19304c';
 return <g transform={`translate(${x} ${y}) scale(${k}) rotate(${lean} 0 110)`}>
   <g transform={`scale(${s} 1) translate(${shoulder} 0)`}>
    <path d="M-19 120C-36 129 -58 133 -78 139C-106 145 -133 153 -142 171Q-152 196 -155 239L-178 413H171L153 230C149 200 141 176 129 162Q114 150 77 140L30 124Z" fill={shadow}/>
    <path d="M-20 126L24 126Q45 141 80 144C108 150 125 156 131 166Q113 206 116 242L136 421H-132L-133 229Q-139 185 -131 160Q-111 151 -76 144Z" fill={body}/>
    <path d="M-76 147Q-110 156 -129 166L-136 183Q-158 188 -154 226L-163 338L-145 335L-128 234Q-126 207 -115 182Z" fill={shadow}/>
    <path d="M-45 143L-29 111L30 112L47 142L21 182L-6 200Z" fill={v1?'#4c6877':edge}/>
    <path d="M-29 80L-31 125Q-24 146 5 148L32 130L29 78Z" fill={skin}/>
    <path d="M-29 89Q-1 116 28 91L30 110Q8 135 -26 133L-31 124Z" fill={shade}/>
    {v1?<><path d="M-27 136Q-1 156 32 136L33 156L0 225L-38 150Z" fill={dark?'#526976':'#78909a'}/><path d="M-33 132L-66 141L-77 173L-59 179L-68 193L-2 245Z" fill={edge}/><path d="M36 129L69 141L74 166L54 179L65 186L2 244Z" fill={dark?'#1e3348':'#244156'}/><path d="M-71 230L-42 224L-30 229L-25 225L-18 230L-69 237Z" fill={dark?'#557f88':'#72afb4'}/><path d="M-72 233L-15 225L-13 233L-70 240Z" fill={shadow}/></>:<><path d="M-29 129L-57 145L-41 176L-8 150Z" fill={edge}/><path d="M31 126L51 140L40 169L7 151Z" fill={edge}/><path d="M-7 151L9 150L15 264L1 265Z" fill={shadow}/><circle cx="7" cy="188" r="2.8" fill={edge}/><circle cx="9" cy="220" r="2.7" fill={edge}/><path d="M42 197L87 194L91 228L70 238L46 232Z" fill={shadow}/></>}
   </g>
   <g transform={`rotate(${pose.kopfNeigung??0} 0 85) scale(${v1?.97:1} 1)`}>
    {v1?<ErijonD pose={pose} dark={dark}/>:<BenD pose={pose} dark={dark}/>}
   </g>
 </g>;
}
export function BenSeatedD({pose,x=960,y=995,k=.705,shade=1}:{pose:BenPose,x?:number,y?:number,k?:number,shade?:number}){
 return <GradeD factor={shade}><g transform={`translate(${x} ${y}) scale(${k})`}><svg x="-255" y="-1055" width="510" height="1080" overflow="visible"><Ben nacht sitzend outfit="hemd" pose={pose}/></svg></g></GradeD>;
}
function HandD({x,y,angle=0,open=0,scale=1,skin='#28607a'}:{x:number,y:number,angle?:number,open?:number,scale?:number,skin?:string}){
 // Palm viewed three-quarters from ulna. Pips are bent fingers; one opposing thumb.
 return <g fill={skin} transform={`translate(${x} ${y}) rotate(${angle}) scale(${scale})`}>
  <path d="M-10 -8C-13 -2 -13 7 -10 15L-3 24Q4 28 11 22Q19 17 20 9L17 -5L8 -10Z"/>
  <path d={`M-8 1Q-13 -3 -17 ${-6-open*8}Q-20 ${-12-open*8} -18 ${-15-open*8}Q-15 ${-17-open*8} -13 ${-13-open*8}L-4 -5Z`}/>
  {[0,1,2,3].map((i)=><path key={i} d={`M${-9+i*6} ${12+i%2*2}q-1 6 ${-2+i*.55} ${(i===3?8:12)+open*(10-1.6*i)}q2.2 4.6 4.7 .5l2 ${-(9+open*(7-i))}Z`}/>)}
  <path d="M-9 4Q-4 9 2 9Q-3 11 -7 8Z" fill="#204b63"/>
 </g>;
}
/** Single cuff/hand connection for Vance; replace the original simplified oval. */
function vanceArms(node:React.ReactNode):React.ReactNode{
 if(!isValidElement(node))return node;
 const e=node as React.ReactElement<{children?:React.ReactNode,seite?:number,hand?:React.ReactNode}>;
 if(e.type===Arm)return e.props.seite===1?null:React.cloneElement(e,{hand:<HandD x={0} y={2} scale={.98} open={.18}/>});
 if(e.props.children===undefined)return e;
 return React.cloneElement(e,{},Children.map(e.props.children,vanceArms));
}
export function VanceTorsoD({pose,x,y,k}:{pose:BenPose,x:number,y:number,k:number}){
 return <g transform={`translate(${x} ${y}) scale(${k})`}>{vanceArms(DucFigur({pose,nacht:true,outfit:'vance',schief:.1}))}</g>;
}
export function AppealPalmD({x,y,angle,open}:{x:number,y:number,angle:number,open:number}){
 const o=4.5*open;return <g transform={`translate(${x} ${y}) rotate(${angle}) scale(.83)`}>
  <path fill="#32667e" d={`M-8 -10Q0 -10 8 -14L13 -21Q16 -28 19 -29Q24 -28 22 -21L19 -11L31 -16L${45+o} -22Q${50+o} -24 ${50+o} -20Q${50+o} -16 44 -13L35 -8L${53+o} -13Q${60+o} -15 ${59+o} -10L55 -7L39 -1L53 -3Q59 -3 56 1L51 4L36 8L43 8Q48 8 45 12L37 15L17 19Q7 19 -2 14L-9 9Z`}/>
  <path d="M3 9Q13 14 27 9L40 7L34 11Q16 18 7 15Z" fill="#204b63"/><path d="M9 -11Q14 -15 17 -20L19 -21Q18 -14 14 -9Z" fill="#608b96"/>
 </g>;
}
type Step=[number,number,number,number,number];
export type Soles=[Point,Point];
export function plantedD(f:number,start:Point,steps:Step[]):Point{
 let last=start;
 for(const [a,b,x,y,lift] of steps){if(f<a)return last;if(f<=b){const t=sat((f-a)/(b-a)),u=t*t*(3-2*t);return [mix(last[0],x,u),mix(last[1],y,u)-lift*Math.sin(t*Math.PI)];}last=[x,y];}
 return last;
}
type RunnerProps={who:'vance'|'lewis',x:number,y:number,travel:number,look:number,mouth:number,power:number,reach?:number,grip?:number,cuffX?:number,cuffY?:number,feet?:Soles,dim?:number,beat?:number,lean?:number,base?:number,away?:number};
function BackHeadD({v,away,mouth}:{v:boolean,away:number,mouth:number}){
 const back=ease(.15,1,away),s=v?'#28607a':'#32657b',h=v?'#070f22':'#263348',hs=v?'#1e3352':'#4a667d',ink='#101b2c';
 return <g>
  <path d={`M-59 -72Q-76 -49 -74 -20L-72 -2L-80 17L${-86+5*back} 26Q-88 30 -78 32L-72 34L-74 47L-72 66Q-67 88 -51 91L-28 92L-18 110Q8 111 25 94L38 71Q61 30 63 -21Q62 -68 24 -85Z`} fill={s}/>
  <path d="M22 11Q46 -9 63 2L58 43Q47 64 28 81L-15 104Q-1 75 4 46Z" fill={v?'#203b50':'#254a5a'}/>
  {back<.96&&<g transform={`translate(${-57-10*back} 0) scale(${1-.83*back} 1)`}><path d="M-11 0Q-3 -8 10 -3Q0 3 -11 0Z" fill="#8bbab8"/><ellipse cx="-5.5" cy="-1" rx="3" ry="3.3" fill={ink}/><path d="M-12 -10Q0 -17 10 -12L7 -9Q0 -10 -12 -7Z" fill={ink}/></g>}
  {back<.94&&<path d={`M-73 51Q-60 48 -46 53Q-66 ${54+15*mouth} -73 53Z`} fill={ink}/>}
  {v?<><path d="M-78 -17L-87 -4L-87 -21L-100 -12L-96 -37L-106 -43L-96 -60L-100 -80L-83 -95L-73 -113L-59 -109L-44 -129L-23 -123L-3 -137L19 -126L40 -134L56 -116L76 -119L81 -98L101 -84L96 -68L112 -50L103 -33L113 -16L96 -11L102 9L86 6L84 29L68 20L65 47L47 44L35 68L16 65L7 75L-2 53Q10 30 7 11Q-14 3 -17 -18L-29 -11L-35 -22L-43 -11L-49 -24L-62 -14L-68 -25Z" fill={h}/><path d="M-53 -101Q-75 -94 -79 -75Q-68 -90 -50 -96ZM-18 -111Q-30 -105 -38 -92Q-26 -102 -14 -105ZM20 -111Q43 -109 54 -94Q38 -105 20 -105ZM66 -90Q83 -81 88 -66Q80 -81 65 -83Z" fill={hs}/><path d={`M-76 -4L${-55-12*back} -5L-38 -2L11 -14L10 -9L-38 5L-44 20L-66 23L-71 17Z`} fill="none" stroke="#47768b" strokeWidth="3.8"/></>:<><path d="M-80 -14Q-84 -32 -73 -49Q-90 -46 -92 -29Q-96 -60 -72 -77Q-46 -116 -13 -117Q25 -139 60 -112Q91 -105 98 -73L95 -51L105 -48Q96 -35 91 -26Q94 -5 76 23L65 47L51 46L34 70L13 69L4 78L-8 56Q9 29 5 8Q0 -11 -17 -18L-31 -9L-29 -35Q-50 -18 -60 -1L-62 -25Z" fill={h}/><path d="M-63 -77Q-32 -115 12 -111Q-28 -102 -53 -73ZM16 -108Q55 -117 74 -91Q51 -105 18 -101ZM55 -86Q74 -78 84 -62Q71 -75 54 -80Z" fill={hs}/></>}
  <g transform={`translate(${2-37*back} ${13+3*back})`}><path d="M-5 2Q5 -8 11 0Q17 10 5 23Q0 29 -6 22Q-10 14 -5 2Z" fill={s}/><path d="M-1 6Q6 1 7 6L3 15L1 14L3 8Z" fill="#1e3d50"/></g>
 </g>;
}
/** Weight transfer is solved against explicit room-space shoe contacts in the escape. */
export function RunnerD({who,x,y,travel,look,mouth,power,reach=0,grip=0,cuffX,cuffY,feet,dim=1,beat=0,lean=0,base=1,away=0}:RunnerProps){
 const v=who==='vance', stride=v?234:225, swing=2*Math.PI*travel/stride, bob=power*(6.5-6.5*Math.cos(swing*2))+(feet?Math.max(-8,Math.min(18,(Math.max(feet[0][1],feet[1][1])-y)/base*.54)):0);
 const hip:Point=[-2-bob*.3,-294+bob+17.5*power], chestShift=-33*power-13*away+lean, shoulderYaw=1-.31*away;
 const body=v?'#272842':'#245267',floor=v?'#1d2136':'#162335',dark=v?'#15182b':'#173d50',rim=v?'#46475a':'#417b89',skin=v?'#28607a':'#32657b';
 const a0:Point=[chestShift-56*shoulderYaw,-415+bob+4*away],a1:Point=[chestShift+49*shoulderYaw,-408+bob-5*away], head:Point=[chestShift-6-2*away,-548+bob];
 const leg=(i:number)=>{
  const phase=((travel/stride+(i?.5:0))%1+1)%1, contact=.61, t=sat((phase-contact)/(1-contact)), rise=Math.sin(t*Math.PI);
  const local=phase<=contact?stride*(phase-contact/2):mix(stride*contact/2,-stride*contact/2,ease(0,1,t));
  const ank:Point=feet?[(feet[i][0]-x)/base,(feet[i][1]-y)/base-15]:[mix(i?-20:27,local,power),-18-power*rise*57+(i?4:-3)], shoulder:Point=[hip[0]+(i?-9:9),hip[1]];
  const knee=chain(shoulder,ank,141,137,1),c=i?floor:dark,heel=feet?0:power*(phase>=contact?-6+23*rise:6*Math.sin(Math.PI*phase/contact));
  return <g key={i}>{link(shoulder,knee,24,17,c)}{link(knee,ank,18,11,c)}<g transform={`translate(${ank[0]} ${ank[1]}) rotate(${heel})`}><path fill={v?'#0c1421':'#0c1826'} d="M-9 -5L11 -5L15 10Q13 15 8 16H-35Q-50 13 -41 8L-26 4Z"/><path fill={v?'#273044':'#294052'} d="M-45 11Q-24 14 14 10L13 14Q-7 20 -38 16Z"/></g></g>;
 };
 const n=power*Math.sin(swing),left:Point=[mix(chestShift-63-32*n,-55,reach),mix(-218+bob+13*n,-335+bob,reach)],right:Point=[chestShift+57+29*n,-227+bob-18*n];
 if(v && cuffX!==undefined){right[0]=mix(right[0],cuffX,grip);right[1]=mix(right[1],cuffY??-335+bob,grip);}
 if(!v){right[0]=mix(right[0],139,reach*.66);right[1]=mix(right[1],-397+bob,reach*.66);}
 const limb=(sh:Point,w:Point,side:number,c:string)=>{
  const proj=Math.min(1,Math.max(.75,Math.hypot(w[0]-sh[0],w[1]-sh[1])/185)),e0=chain(sh,w,104*proj,101*proj,side),e1=chain(sh,w,104*proj,101*proj,-side);const e=(e0[1]+4<e1[1])?e1:e0,dist=Math.max(1,Math.hypot(w[0]-e[0],w[1]-e[1]));
  const wrist:Point=[w[0]-(w[0]-e[0])*10/dist,w[1]-(w[1]-e[1])*10/dist];
  return <>{link(sh,e,22,17,c)}{link(e,wrist,17,13,c)}{link(wrist,w,13.3,12,v?'#6194a0':rim)}<HandD x={w[0]} y={w[1]} scale={.85} angle={Math.atan2(w[1]-e[1],w[0]-e[0])*180/Math.PI-90} open={grip>.5?0:reach*.35} skin={skin}/></>;
 };
 const headPose:Partial<Pose>={blickX:look*(1-away)-away*.84,blickY:-.04,augenOffen:1.04,brauenHoehe:.5+.1*beat,brauenWinkel:.55,mundKurve:-.20,mundOffen:Math.max(.015,mouth)*(v?.38:.47),mundBreite:.93};
 return <GradeD factor={dim}><g transform={`translate(${x} ${y}) scale(${base})`}>
   {leg(0)}{leg(1)}{limb(a1,right,-1,dark)}
   <path d={`M${a0[0]} ${a0[1]-11}Q${chestShift-21} ${-446+bob} ${chestShift+17} ${-438+bob}L${a1[0]+8} ${a1[1]-2}Q48 ${-341+bob} 46 ${-247+bob}L-49 ${-244+bob}Q-55 ${-315+bob} ${a0[0]-5} ${a0[1]+3}Z`} fill={body}/>
   <path d={`M${head[0]-17} ${head[1]+46}L${head[0]-18} ${-432+bob}Q${chestShift} ${-421+bob} ${chestShift+21} ${-431+bob}L${head[0]+20} ${head[1]+44}Z`} fill={skin}/>
   <g transform={`translate(${chestShift-27*away} 0) scale(${1-.94*away} 1) translate(${-chestShift} 0)`}><path d={`M${chestShift-21} ${-439+bob}L${chestShift+22} ${-435+bob}L${chestShift+4} ${-372+bob}Z`} fill={v?'#6191a0':'#3e7586'}/>
   {v?<><path d={`M${chestShift-5} ${-435+bob}l12 1 -3 13 6 36 -7 8 -6 -11 4 -33z`} fill="#805365"/><path d={`M${chestShift-22} ${-439+bob}l-20 13 8 19 -9 8 47 39z`} fill={rim}/></>:<path d={`M${chestShift-20} ${-437+bob}l-14 11 15 12 16 -14 11 14 18 -13 -14 -10z`} fill={rim}/>}</g>
   {away>.16&&<path d={`M${a0[0]+5} ${-414+bob}Q${chestShift-2} ${-441+bob} ${a1[0]-3} ${-417+bob}Q${chestShift-2} ${-434+bob} ${a0[0]+5} ${-411+bob}Z`} fill={rim} fillOpacity={away*.73}/>}
   {limb(a0,left,1,body)}<g transform={`translate(${head[0]} ${head[1]}) rotate(${lean*.16-3*power+.9*beat}) scale(${v?.66:.65}) scale(${1-.19*Math.sin(Math.PI*away)} 1)`}>{/* A head rotates in volume: the far eye travels toward the receding contour before the back of the hair takes over.
         The brief in-between is a traditional double-image smear on the cranial silhouette, never a flat wipe across the face. */}
     {away<.59&&<g transform={`translate(${-16*ease(.02,.58,away)} 0) scale(${1-.40*ease(.02,.58,away)} 1)`}>{v?<DucKopf nacht pose={headPose}/>:<LewisKopf nacht pose={headPose}/>}</g>}
     {away>.43&&<g opacity={ease(.43,.58,away)}><BackHeadD v={v} away={away} mouth={mouth}/></g>}
   </g>
   {v&&grip>.05&&<g opacity={grip}>{limb(a1,right,-1,dark)}</g>}
 </g></GradeD>;
}
