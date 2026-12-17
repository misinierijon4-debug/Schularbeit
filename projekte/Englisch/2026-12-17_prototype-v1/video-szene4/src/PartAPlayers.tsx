import {Children,cloneElement,isValidElement,useId,type ReactNode,type ReactElement} from "react";
import {Ben,BenKopf, type BenPose} from "./figuren/Ben";
import {Lewis, type LewisPose} from "./figuren/Lewis";
import {Arm,armStandard} from "./figuren/stilB/teile";
import {VictorBlazerAermelOben,VictorBlazerAermelUnten} from "./figuren/Blazer";
import {DucFigur} from "./figuren/stilB/duc";
import {ErijonFigur} from "./figuren/stilB/erijon";
import type {Pose} from "./figuren/typen";

export type Vec = {x:number;y:number};
export const bound=(v:number,lo=0,hi=1)=>Math.max(lo,Math.min(hi,v));
export const ease=(v:number)=>{const a=bound(v);return a*a*(3-2*a)};
export const ramp=(v:number,a:number,b:number)=>ease((v-a)/Math.max(b-a,.000001));
export const lerp=(a:number,b:number,p:number)=>a+(b-a)*p;
export const cue=(v:number,...knots:[number,number][])=>{
  if(v<=knots[0][0])return knots[0][1];
  for(let i=1;i<knots.length;i++){
    const [frame,value]=knots[i];
    if(v<=frame)return lerp(knots[i-1][1],value,ramp(v,knots[i-1][0],frame));
  }
  return knots[knots.length-1][1];
};
export const wink=(frame:number,...moments:number[])=>moments.reduce((b,c)=>{
  // Three frames down, a one-frame hold, five frames up. Never an instant cut.
  const d=frame-c;
  const open=d<0?1-ramp(d,-3,0):ramp(d,1,6);
  return Math.min(b,open);
},1);
export const puff=(f:number,offset:number,period:number)=>
  .43+.27*Math.sin((f+offset)/period)+.035*Math.sin((f+offset)*.14);
type Feet={left:Vec;right:Vec;lead?:number};
// A single projection keeps flat-painted faces seam-free at any render scale.
// The near/far shoulder positions and angle-dependent facial drawing are
// handled anatomically below rather than squeezing the head between clip strips.
export function PartAYaw({yaw=0,children}:{yaw?:number;children:ReactNode}){
 const y=bound(yaw,-1,1);
 return Math.abs(y)<.12?<>{children}</>:
  <g transform={`matrix(${1-.19*Math.abs(y)} 0 ${-.061*y} 1 ${-.061*y*145} 0)`}>{children}</g>;
}
type Player={yaw?:number;x?:number;y?:number;s?:number;feet?:Feet;pose?:Partial<Pose>};
const RAD=Math.PI/180;
function FootShadow({x,y,rx,side}:{x:number;y:number;rx:number;side:number}){
 return <g transform={`translate(${x} ${y})`}>
  <path d={`M${-rx} -2Q${-rx*.9} -9 0 -8Q${rx} -7 ${rx+12*side} 1Q${rx*.8} 8 -6 8Q${-rx} 6 ${-rx} -2Z`} fill="#060c1b" opacity=".65"/>
 </g>;
}
function Stage({x,y,s,children,feet}:{x:number;y:number;s:number;children:ReactNode;feet?:Feet}){
 const left=feet?.left??{x:-42,y:0},right=feet?.right??{x:42,y:0};
 return <g transform={`translate(${x} ${y}) scale(${s})`}>
  <path d="M-148 6Q-133 -5 -60 -10Q-12 -18 56 -11L102 -8Q129 -3 139 4Q76 17 -16 17Q-105 19 -148 6Z" fill="#060d1d" opacity=".40"/>
  <FootShadow x={left.x} y={3} rx={42+Math.max(0,-left.y)*.14} side={-1}/>
  <FootShadow x={right.x} y={3} rx={42+Math.max(0,-right.y)*.14} side={1}/>
  {children}
 </g>;
}
// Feet are expressed relative to the moving hip root. One ankle stays pinned in
// world space while the other clears the floor. Never translate standing feet.
function Legs({feet,kind}:{feet:Feet;kind:"ben"|"v1"|"vance"}) {
 const ben=kind==="ben",vance=kind==="vance";
 const hh=ben?445:345,shoe=ben?40:32;
 const cloth=vance?"#1d1d39":ben?"#121c2e":"#192a42", shade=vance?"#12172b":ben?"#0c1424":"#142237",sole=ben?"#152033":vance?"#10192b":"#8298a7",leather=ben?"#080f1c":vance?"#0a1020":"#648497";
 const layers=feet.lead===-1?([1,-1] as const):([-1,1] as const);
 return <g>{layers.map(side=>{
   const f=side===-1?feet.left:feet.right;
   const hip:Vec={x:side*(ben?42:31),y:-hh};
   const ankle:Vec={x:f.x,y:f.y-shoe*.48};
   const lift=Math.max(0,-f.y),way=feet.lead??1;
   const knee={x:(hip.x+ankle.x)*.5+way*(2+lift*.64),y:(hip.y+ankle.y)*.5};
   const hw=ben?40:34,kw=ben?32:27,aw=ben?25:21;
   return <g key={side}>
    <path d={`M${hip.x-hw} ${hip.y}L${hip.x+hw} ${hip.y} Q${knee.x+kw+4} ${knee.y-32} ${knee.x+kw} ${knee.y+4}L${ankle.x+aw} ${ankle.y}L${ankle.x-aw} ${ankle.y}L${knee.x-kw} ${knee.y+1}Q${knee.x-kw-1} ${knee.y-36} ${hip.x-hw} ${hip.y}Z`} fill={cloth}/>
    <path d={`M${hip.x+hw-11} ${hip.y}H${hip.x+hw}L${knee.x+kw} ${knee.y}L${ankle.x+aw} ${ankle.y}H${ankle.x+aw-9}L${knee.x+kw-9} ${knee.y+4}Z`} fill={shade}/>
    <path d={`M${knee.x-kw+6} ${knee.y-3}l${kw-1} 4l${-kw+7} 5Z`} fill={shade}/>
    <g transform={`translate(${f.x} ${f.y}) scale(${(kind==="ben"&&side===1&&way<0)?-1:side} 1) rotate(${Math.min(10,lift*.20)*side*way})`}>
     <path d={`M${-aw-2} ${-shoe}Q-5 ${-shoe-2} ${aw*.9} ${-shoe+2}L${aw+5} ${-shoe*.61}Q${aw+18} ${-shoe*.30} ${aw+28} -12Q${aw+31} -7 ${aw+28} -2H${-aw-3}Q${-aw-6} -9 ${-aw-2} ${-shoe}Z`} fill={leather}/>
     <path d={`M${-aw-5} -6Q0 -4 ${aw+29} -8L${aw+29} -2Q${aw+22} 1 ${aw-2} 1H${-aw-4}Z`} fill={sole}/>
    </g>
   </g>;
 })}</g>;
}
function UpperIfWalking({cut,feet,person,children}:{cut:number;feet?:Feet;person:"ben"|"v1"|"vance";children:ReactNode}){
 const id=useId().replace(/:/g,"");
 if(!feet)return <>{children}</>;
 return <>
  <defs><clipPath id={id+"crop"}><path d={`M-480 -1300H480V${cut}H-480Z`}/></clipPath></defs>
  <Legs feet={feet} kind={person}/><g clipPath={`url(#${id}crop)`}>{children}</g>
 </>;
}
type ArmSlot={transform?:string;outfit?:string;seite?:string|number;schulter?:number;ellbogen?:number;children?:ReactNode;masse?:typeof armStandard};
// Only the native arm endpoint is replaced in the lapel close-up. The same
// project sleeve and cuff still articulate at their real shoulder/elbow.
export function PartALapelArm({side,a,b,grip=1}:{side:1|-1;a:number;b:number;grip?:number}){
 const curl=bound(grip);
 return <g transform={`scale(${side} 1) rotate(${a})`}>
  <VictorBlazerAermelOben oberarmLaenge={138} nacht/>
  <g transform={`translate(0 138) rotate(${b})`}>
   <VictorBlazerAermelUnten unterarmLaenge={130} nacht mitManschette/>
   <g transform={`translate(0 128) rotate(${-6+3*curl})`}>
    <path d="M-14 -2L13 -2L16 8Q18 14 17 20L13 28Q10 30 7 28Q5 34 1 32Q-1 35 -5 33Q-9 31 -11 27L-16 17Q-18 9 -14 -2Z" fill="#336a84"/>
    <path d="M10 1L14 0L17 10Q18 17 16 21L11 29Q9 30 7 28Q13 19 13 14Z" fill="#23495f"/>
    <path d="M-13 13Q-12 21 -9 25Q-5 29 -1 30M-9 8Q-9 17 -4 23Q0 26 3 26M-2 7Q0 13 4 17L9 19" fill="none" stroke="#23495f" strokeWidth="1.5" strokeLinecap="round"/>
    <path d="M6 4Q13 1 19 7L22 11Q23 14 20 15L15 13L12 12L9 16Q6 16 5 13Z" fill="#3d748b"/>
    <path d="M16 8Q20 9 21 12L18 12L15 10Z" fill="#7595a2" opacity=".66"/>
    {curl>.2&&<path d="M7 17L14 13L17 14L11 18L6 22Z" fill="#172f44"/>}
   </g>
  </g>
 </g>;
}
// Retain Ben's actual eyes, hair, lip shapes, ear/jaw outline and brow drawing.
// The far eye foreshortens independently, while the near cheek stays readable
// and the nose points toward the person he has REALLY turned to.
function AngleBenHead({pose,yaw}:{pose:BenPose;yaw:number}){
 const a=bound(Math.abs(yaw)),s=yaw<0?-1:1,dx=(pose.kopfDrehung??0)*10;
 const native=BenKopf({pose,nacht:true}) as ReactElement<{children:ReactNode}>;
 type Shape={children?:ReactNode;transform?:string;d?:string};
 const featureChildren=(c:ReactNode):ReactNode=>{
  if(!isValidElement<Shape>(c))return c;
  const tr=c.props.transform??"";
  if(tr==="scale(-1 1)"||tr==="scale(1 1)"){
   const which=tr.includes("-1")?-1:1;
   const near=which!==s;
   const scale=near?1-.035*a:1-.49*a;
   return cloneElement(c,{transform:`scale(${which} 1) translate(${near?2*a:7*a} ${near?0:-1.3*a}) scale(${scale} 1)`});
  }
  if(tr==="translate(0 62)")return cloneElement(c,{transform:`translate(${s*2.7*a} 62) scale(${1-.19*a} 1) rotate(${-s*1.7*a})`});
  if(c.type==="path"&&!tr)return cloneElement(c,{transform:`matrix(1 0 ${s*.42*a} 1 ${-s*3*a} 0)`});
  return c;
 };
 const layer=(c:ReactNode):ReactNode=>{
  if(!isValidElement<Shape>(c))return c;
  if(c.type==="g"&&c.props.transform===`translate(${dx*.55} 0)`&&Children.toArray(c.props.children).some(k=>isValidElement<Shape>(k)&&k.props.transform==="translate(0 62)")){
   return cloneElement(c,{transform:`translate(${dx*.55+s*20*a} 0)`},Children.map(c.props.children,featureChildren));
  }
  return c;
 };
 return <g transform={`scale(${1+.10*a} 1)`}>{Children.map(native.props.children,layer)}</g>;
}
function benWithGrip(p:BenPose,grip:number|undefined,yaw:number){
 const original=Ben({nacht:true,pose:p,style:{width:510,height:1080}}) as ReactElement;
 function replace(c:ReactNode):ReactNode{
  if(!isValidElement<ArmSlot>(c))return c;
  const q=c.props;
  if(c.type==="g"&&(q.transform==="translate(-114 -656)"||q.transform==="translate(114 -656)")&&Math.abs(yaw)>.12){
    const side=q.transform.includes("(-")?-1:1,far=side===(yaw<0?-1:1),a=Math.abs(yaw);
    const x=side*114*(far?1-.27*a:1+.065*a),yy=-656+(far?-7:4)*a;
    return cloneElement(c,{transform:`translate(${x} ${yy}) scale(${far?1-.22*a:1+.025*a} 1)`},Children.map(q.children,replace));
  }
  if(c.type===BenKopf&&Math.abs(yaw)>.12)return <AngleBenHead pose={p} yaw={yaw}/>;
  if(grip!==undefined&&q.outfit==="blazer"&&typeof q.schulter==="number"&&typeof q.ellbogen==="number"&&(q.seite==="links"||q.seite==="rechts"))
   return <PartALapelArm side={q.seite==="links"?1:-1} a={q.schulter} b={q.ellbogen} grip={grip}/>;
  return q.children?cloneElement(c,undefined,Children.map(q.children,replace)):c;
 }
 return replace(original);
}
export function BenA({x=1279,y=927,s=.72,pose={},feet,yaw=0,grip}:Omit<Player,"pose">&{pose?:BenPose;grip?:number}){
 return <Stage x={x} y={y} s={s} feet={feet}>
  <UpperIfWalking cut={-327} feet={feet} person="ben"><PartAYaw yaw={yaw}>
   <svg x="-255" y="-1055" width="510" height="1080" overflow="visible">{grip!==undefined||Math.abs(yaw)>.12?benWithGrip(pose,grip,yaw):<Ben nacht pose={pose} style={{width:510,height:1080}}/>}</svg>
  </PartAYaw></UpperIfWalking>
 </Stage>;
}
export function LewisA({x=1655,y=893,s=.66,pose={},yaw=0}:Omit<Player,"feet"|"pose">&{pose?:LewisPose}){
 return <Stage x={x} y={y} s={s}><PartAYaw yaw={yaw}>
  <svg x="-245" y="-1050" width="490" height="1075" overflow="visible"><Lewis rolle="assistant" nacht pose={pose} style={{width:490,height:1075}}/></svg>
 </PartAYaw></Stage>;
}
export function V1A({x=605,y=955,s=.96,pose={},feet,light=1}:Player&{light?:number}){
 const id=useId().replace(/:/g,"")+"entr";
 const real={koerperNeigung:0,kopfNeigung:0,atem:.24,...pose};
 const l=bound(light);
 // Preserve opaque silhouette in the doorway: a transparent whole figure would
 // show the wall seams through his face. Only the original eye glints emerge first.
 return <Stage x={x} y={y} s={s} feet={feet}>
  {l<.997&&<defs><filter id={id} x="-.16" y="-.09" width="1.32" height="1.18" colorInterpolationFilters="sRGB">
   <feColorMatrix type="matrix" values={`${.10+.9*l} 0 0 0 ${.009*(1-l)} 0 ${.11+.89*l} 0 0 ${.014*(1-l)} 0 0 ${.16+.84*l} 0 ${.031*(1-l)} 0 0 0 1 0`}/>
  </filter></defs>}
  <g filter={l<.997?`url(#${id})`:undefined}>
   <UpperIfWalking cut={-250} feet={feet} person="v1"><ErijonFigur pose={real} nacht licht spreizung={.08} locke={-.43*(real.kopfNeigung??0)}/></UpperIfWalking>
   <g transform={`translate(0 ${-real.atem*4}) rotate(${real.koerperNeigung} 0 -330)`}>
    <path d="M-57 -350L-42 -345L-25 -346L-34 -341L-47 -340Z M54 -350L62 -354L62 -343L59 -341Z" fill="#2c536a" opacity=".71"/>
    <path d="M45 -511l5 4l-4 1Z" fill="#7893a1" opacity=".60"/>
   </g>
  </g>
  {l<.98&&<g opacity={Math.min(1,1-l)*bound((real.augenOffen??1)*1.12)}
   transform={`translate(0 ${-real.atem*4}) rotate(${real.koerperNeigung} 0 -330) translate(0 -676) rotate(${real.kopfNeigung} 0 90) scale(.74) translate(${(pose.kopfDrehung??0)*9} 0)`}>
   {[-1,1].map(side=><g key={side} transform={`translate(${side*32+(pose.blickX??0)*9} ${(pose.blickY??0)*3-2})`}>
     <path d="M-3.4 -1.6L2.1 -1.8L1.1 .1L-3.8 .2Z" fill="#abd6cf"/>
   </g>)}
  </g>}
 </Stage>;
}
// Exact two-link IK for Duc's original arm. The 4-unit x shift at the elbow,
// the cuff, and all 24 units up to the palm centre are part of the solution.
function reach(side:number,t:Vec,bend:number,upper=128,lower=116):[number,number] {
 const dx=t.x*side-78,dy=t.y+538,l1=Math.hypot(4,upper),l2=lower+24;
 const b=bend*Math.acos(bound((dx*dx+dy*dy-l1*l1-l2*l2)/(2*l1*l2),-1,1));
 const off=Math.atan2(4,upper);
 const a=Math.atan2(dx,dy)-Math.atan2(l2*Math.sin(b),l1+l2*Math.cos(b));
 return [(a-off)/RAD,(b+off)/RAD];
}
const turn=(x:number,y:number,deg:number):Vec=>({x:x*Math.cos(deg*RAD)-y*Math.sin(deg*RAD),y:y*Math.cos(deg*RAD)+x*Math.sin(deg*RAD)});
export type Held = {kind:"contract";x:number;y:number;angle:number}|{kind:"phone";x:number;y:number;angle:number};
function Paper({x,y,angle}:Vec&{angle:number}){
 return <g transform={`translate(${x} ${y}) rotate(${angle})`}>
  <path d="M-51 -53L42 -59L50 44Q14 52 -43 56Z" fill="#24374a"/>
  <path d="M-48 -57L42 -62L48 39Q10 49 -46 51Z" fill="#77929b"/>
  <path d="M-46 -54L41 -58L45 37Q8 47 -44 48Z" fill="#a5b1aa"/>
  <path d="M-39 -45L29 -49L32 -44L-37 -40Z" fill="#475e64"/>
  <text x="-36" y="-27" fontSize="7.5" letterSpacing=".36" fontFamily="Arial,sans-serif" fontWeight="bold" fill="#30474f" transform="rotate(-3)">NEXUS / AGREEMENT</text>
  <path d="M-34 -19l63 -3m-62 9l53 -3m-52 10l60 -3m-60 10l34 -2m-33 10l56 -3" stroke="#667b7c" strokeWidth="1.7" fill="none"/>
  <path d="M6 22q3 -7 5 -4q-5 10 5 1q-2 6 6 2l9 -2M-34 34l63 -4" stroke="#5b7170" strokeWidth="1.5" fill="none"/>
  <path d="M-51 26Q-49 19 -46 19Q-43 20 -43 23L-41 32Q-42 38 -46 39L-50 37Z M50 -13Q45 -17 42 -13Q39 -10 42 -7L43 1Q47 5 51 3Z" fill="#2e667e"/>
  <path d="M-47 21q2 -2 4 .3l.4 3.2l-3.8 -.1Z M44 -12q3 -1.6 4 2l-3 1Z" fill="#5a8392"/>
 </g>;
}
function Receiver({x,y,angle}:Vec&{angle:number}){
 return <g transform={`translate(${x} ${y}) rotate(${angle})`}>
  <path d="M-18 -47Q-18 -52 -13 -53L11 -54Q16 -54 17 -48L19 13Q19 18 14 19L-12 21Q-17 21 -18 16Z" fill="#77858c"/>
  <path d="M-16 -47Q-16 -50 -12 -51L11 -51Q14 -51 14 -47L16 12Q16 16 13 16L-12 18Q-15 18 -15 14Z" fill="#10192a"/>
  <path d="M-13 -44l.8 33" fill="none" stroke="#6faca7" strokeWidth="1.4"/>
  <circle cx="7" cy="-44" r="3.3" fill="#34445a"/><circle cx="7" cy="-44" r="1.3" fill="#799298"/>
  <path d="M12 -18Q16 -22 20 -18Q22 -16 21 -12L18 -8Q22 -8 22 -5Q22 -3 19 -.5Q22 1 20 4Q18 7 15 9L10 12Q8 10 11 7L15 3L11 5Q8 6 8 3Q8 1 12 -2L15 -4L10 -.8Q8 -.2 7 -2Q6 -4 9 -7L15 -12L11 -9Q8 -8 7 -11Q7 -14 12 -18Z" fill="#2c6178"/>
  <path d="M19 -12l-5 5m5 3l-5 4m4 3l-3 3" fill="none" stroke="#17394f" strokeWidth=".9" strokeLinecap="round"/>
 </g>;
}
export function DucA({x=257,y=895,s=.86,pose={},feet,held,schief=0,yaw=0}:Player&{held?:Held;schief?:number}){
 const p={...pose},targets:Vec[]=[];
 if(held?.kind==="contract"){
  const l=turn(48,-6,held.angle),r=turn(-47,30,held.angle);
  targets.push({x:held.x+l.x,y:held.y+l.y},{x:held.x+r.x,y:held.y+r.y});
  [p.armLinksSchulter,p.armLinksEllbogen]=reach(1,targets[0],-1,102,83);
  [p.armRechtsSchulter,p.armRechtsEllbogen]=reach(-1,targets[1],-1,107,81);
 }else if(held){
  [p.armLinksSchulter,p.armLinksEllbogen]=reach(1,{x:held.x,y:held.y},1);
 }
 let body:ReactNode=<DucFigur outfit="vance" nacht pose={p} schief={schief}/>;
 if(held?.kind==="contract"){
  const native=DucFigur({outfit:"vance",nacht:true,pose:p,schief});
  const project=(c:ReactNode):ReactNode=>{
   if(!isValidElement<ArmSlot>(c))return c;
   if(c.type===Arm){const left=c.props.seite===1;
    return cloneElement(c,{masse:{...armStandard,oberarm:left?102:107,unterarm:left?83:81}});
   }
   return c.props.children?cloneElement(c,undefined,Children.map(c.props.children,project)):c;
  };body=project(native);
 }
 return <Stage x={x} y={y} s={s} feet={feet}>
  <UpperIfWalking cut={-240} feet={feet} person="vance"><PartAYaw yaw={yaw}>
   {body}
   {held&&<g transform={`rotate(${p.koerperNeigung??0} 0 -340)`}>{held.kind==="phone"?<Receiver {...held}/>:<Paper {...held}/>}</g>}
  </PartAYaw></UpperIfWalking>
 </Stage>;
}
