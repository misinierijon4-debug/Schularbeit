import React from "react";
import {Ben,BenKopf,type BenPose} from "./figuren/Ben";
import {Lewis} from "./figuren/Lewis";
import {ErijonFigur,ErijonKopf} from "./figuren/stilB/erijon";
import {DucFigur} from "./figuren/stilB/duc";
import {Arm} from "./figuren/stilB/teile";
import {ErijonD,BenD} from "./PartDTurn";
import {PartAYaw} from "./PartAPlayers";

export type P={x:number;y:number};
export const pt=(x:number,y:number):P=>({x,y});
export const cap=(u:number)=>Math.max(0,Math.min(1,u));
export const ease=(u:number)=>{const a=cap(u);return a*a*(3-2*a)};
export const beat=(p:number,a:number,b:number)=>ease((p-a)/(b-a));
export const mix=(a:number,b:number,k:number)=>a+(b-a)*k;
export const between=(a:P,b:P,k:number):P=>pt(mix(a.x,b.x,k),mix(a.y,b.y,k));
export const plus=(a:P,x:number,y:number):P=>pt(a.x+x,a.y+y);
export function keys(t:number, map:ReadonlyArray<readonly[number,number]>):number {
  if(t<=map[0][0])return map[0][1];
  for(let i=1;i<map.length;i++) if(t<map[i][0])
    return mix(map[i-1][1],map[i][1],beat(t,map[i-1][0],map[i][0]));
  return map[map.length-1][1];
}
export const breath=(frame:number,phase=0)=>(1+Math.sin(frame*.061+phase))*.44;
export const blink=(f:number,seed=0)=>{
  const t=(f+seed)%257;
  for(const a of [46,151,237]) {const k=t-a;if(k>=0&&k<=7)return 1-(k<=3?ease(k/3):ease((7-k)/4));}return 1;
};
export function pulse(f:number) {
  const x=((f%32)+32)%32;return .25+.70*Math.exp(-Math.pow((x-5)/2.55,2))+.4*Math.exp(-Math.pow((x-12)/3.2,2));
}
type Actor="v1"|"vance"|"victor"|"assistant";
type InnerEl=React.ReactElement<Record<string,any>>;
function wash(node:React.ReactNode,change:(element:InnerEl)=>React.ReactNode|undefined):React.ReactNode{
  if(!React.isValidElement(node))return node;
  const e=node as InnerEl;const replacement=change(e);
  if(replacement!==undefined)return replacement;
  if(e.props.children===undefined)return e;
  // Keep the hierarchy (and all model-space rotations); replace the one working arm only.
  return React.cloneElement(e,{},React.Children.map(e.props.children,c=>wash(c,change)));
}
export function ActorB({who,x,y,k,pose={},workingArm=false,rim=0,halfLight=0,curl=0,yaw=0,turned=false}:{
  who:Actor;x:number;y:number;k:number;pose?:BenPose;workingArm?:boolean;rim?:number;halfLight?:number;curl?:number;yaw?:number;turned?:boolean;
}){
  let element:React.ReactNode;
  if(who==="v1")element=ErijonFigur({pose,nacht:true,licht:true,locke:curl});
  else if(who==="vance")element=DucFigur({pose,outfit:"vance",nacht:true,schief:.12});
  else {
    // Ben/Lewis export a viewport. Re-use the original rig's elements, 1:1 in world coordinates.
    const wrap=(who==="victor"?Ben({pose,nacht:true,outfit:"blazer"}):Lewis({pose,nacht:true,rolle:"assistant"})) as InnerEl;
    element=<>{wrap.props.children}</>;
  }
  const content=wash(element,e=>{
    if(workingArm&&((who==="v1"&&e.type===Arm&&e.props.seite===-1)||(who==="vance"&&e.type===Arm&&e.props.seite===1)||
      (who==="assistant"&&e.type==="g"&&e.props.transform==="translate(108 -656)")))return null;
    if(who==="victor"&&e.type===BenKopf){
      const head=turned?<BenD pose={pose}/>:e;
      if(halfLight>0){
        const kShift=turned?(pose.kopfDrehung??0)*18:0;
        const tAmt=turned?Math.min(1,Math.abs((pose.kopfDrehung??0)*1.36)):0;
        return <>{head}
        <g opacity={Math.min(1,halfLight)} transform={turned?`translate(${kShift} 0) scale(${1-.10*tAmt} 1)`:undefined}>
          <path d="M-72 -63Q-37 -85 16 -62L5 -32L3 -8L-5 15L-7 31L-13 38L-2 42L-5 57L-1 67L-12 77L-16 106Q-39 101 -57 82Q-70 66 -75 27Z" fill="#060c21" opacity=".32"/>
          {(!turned||tAmt<.35)&&<path d="M69 68Q60 88 41 99L27 105L36 97Q60 85 69 68ZM78 -2Q85 0 82 12L78 21L80 8Z" fill="#d2a16b" opacity={.55*(1-tAmt)}/>}
        </g></>;
      }
      return turned?head:undefined;
    }
    if(who==="v1"&&e.type===ErijonKopf){
      const head=turned?<ErijonD pose={pose} expressive/>:e;
      if(rim>0)return <>{head}
        <g fill="#c6ffeb" opacity={rim*.62}>
          <path d="M-46 60Q-35 77 -20 88L-7 94L-13 94L-28 86Z"/>
          <path d="M31 25L49 17L45 22Z"/>
          <path d="M-53 -48Q-47 -48 -42 -55L-46 -47Z"/>
        </g></>;
      return turned?head:undefined;
    }
    return undefined;
  });
  return <g transform={`translate(${x} ${y}) scale(${k})`}>
    {Math.abs(yaw)>=.12?<PartAYaw yaw={yaw}>{content}</PartAYaw>:content}
  </g>;
}

function seg(a:P,b:P,r0:number,r1:number,fill:string){
  const dx=b.x-a.x,dy=b.y-a.y,len=Math.hypot(dx,dy)||1;const nx=-dy/len,ny=dx/len;
  return <path fill={fill} d={`M${a.x+nx*r0} ${a.y+ny*r0}L${b.x+nx*r1} ${b.y+ny*r1}L${b.x-nx*r1} ${b.y-ny*r1}L${a.x-nx*r0} ${a.y-ny*r0}Z`}/>;
}
export function ReachB({who,s,w,bend=1,k=1,guide}:{who:"v1"|"vance"|"assistant";s:P;w:P;bend?:number;k?:number;guide?:P}){
  const len=Math.max(.01,Math.hypot(w.x-s.x,w.y-s.y));
  const up=(who==="assistant"?162:who==="vance"?128:130)*k,fore=(who==="assistant"?155:116)*k;
  const d=Math.min(up+fore-.01,Math.max(Math.abs(up-fore)+.01,len));
  const along=(up*up-fore*fore+d*d)/(2*d),h=Math.sqrt(Math.max(0,up*up-along*along));
  const ux=(w.x-s.x)/len,uy=(w.y-s.y)/len;
  let e=pt(s.x+ux*along-uy*h*bend,s.y+uy*along+ux*h*bend);
  if(guide){
    // Project the animator's elbow pole onto the intersection of 2 limb-length discs.
    // Foreshortening is continuous in the view plane; the elbow cannot flip over the ear.
    const ds=(a:P,b:P)=>Math.hypot(a.x-b.x,a.y-b.y);
    const bound=(c:P,r:number,q:P)=>{const a=ds(c,q);return a>r?between(c,q,r/a):q;};
    const options=[guide,bound(s,up,guide),bound(w,fore,guide),
      pt(s.x+ux*along-uy*h,s.y+uy*along+ux*h),pt(s.x+ux*along+uy*h,s.y+uy*along-ux*h)]
      .filter(q=>ds(q,s)<=up+.1&&ds(q,w)<=fore+.1);
    if(options.length)e=options.reduce((a,b)=>ds(a,guide)<ds(b,guide)?a:b);
  }
  const a=who==="assistant",du=who==="vance";
  const shirt=a?"#42626a":du?"#252545":"#527e95", edge=a?"#738b8c":du?"#181934":"#38677e";
  const skin=a?"#52808b":"#28607a", shade=a?"#3e677a":"#28516a";
  const ru=(a?26:du?23:27)*k,re=(a?18:du?19:22)*k,rw=(a?13:du?16:14)*k;
  const cuff=between(s,e,du?.92:a?.60:.44);
  return <g>
    {seg(s,e,ru,re,du?shirt:skin)}<circle cx={e.x} cy={e.y} r={re} fill={du?shirt:skin}/>
    {seg(e,w,re,rw,du?shirt:skin)}
    {!du&&<>{seg(s,cuff,ru+1,ru,shirt)}<circle cx={s.x} cy={s.y} r={ru} fill={shirt}/>{seg(between(s,cuff,.91),cuff,ru,ru,edge)}
      {a&&seg(between(s,e,.49),cuff,ru+1,ru+1,"#5e93a4")}</>}
    {du&&<><circle cx={s.x} cy={s.y} r={ru} fill={shirt}/>{seg(between(e,w,.87),between(e,w,.97),rw+1,rw+1,"#a88a58")}{seg(between(e,w,.97),w,rw,rw,"#7da1ab")}</>}
    {!du&&(()=>{const vx=w.x-e.x,vy=w.y-e.y,n=Math.hypot(vx,vy)||1,ox=-vy/n*bend,oy=vx/n*bend;
      const r=between(e,w,.12),q=between(e,w,.90);
      return <path fill={shade} d={`M${r.x+ox*re*.84} ${r.y+oy*re*.84}Q${q.x+ox*rw*.83} ${q.y+oy*rw*.83} ${w.x+ox*rw*.78} ${w.y+oy*rw*.78}L${q.x+ox*rw*.59} ${q.y+oy*rw*.59}L${r.x+ox*re*.58} ${r.y+oy*re*.58}Z`}/>;})()}
  </g>;
}
/** Right hand as seen from its thumb side. Origin at wrist crease; mirror only for the opposing hand.
 * The prop is composited between the palm and the pads, keeping every fingertip on its edge. */
export function HandB({w,angle=0,mirror=1,k=1,part="back",open=0,who="v1"}:{
  w:P;angle?:number;mirror?:number;k?:number;part?:"front"|"back";open?:number;who?:"v1"|"vance"|"assistant";
}){
  const base=who==="assistant"?"#52808b":"#28607a",l=who==="assistant"?"#68919a":"#397288",dark=who==="assistant"?"#355c6d":"#1c4056";
  const a=cap(open),f=a*9;
  return <g transform={`translate(${w.x} ${w.y}) rotate(${angle}) scale(${mirror*k} ${k})`}>
    {part==="back"?<>
      <path d={`M6 -10Q-4 -14 -12 -15L${-23-f} -17Q${-29-f} -16 ${-27-f} -11L-22 -8L${-32-f} -8Q${-36-f} -7 ${-32-f} -3L${-26-f} 0Q${-33-f} 1 ${-31-f} 6L-23 11Q-19 18 -11 18L4 13L9 8Z`} fill={base}/>
      <path d="M-21 12Q-15 17 -8 16L4 10L7 9L5 14L-8 20Q-19 21 -24 14Z" fill={dark}/>
    </>:<>
      <path d={`M4 -9Q-2 -12 -10 -15L${-20-f*.59} -21Q${-25-f*.61} -22 ${-24-f*.61} -17L-18 -9Q-10 -2 -1 .4L4 -1Z`} fill={l}/>
      <path d={`M0 .4Q-8 .3 -12.5 -.4L${-20-f*.73} -3Q${-25-f*.74} -4 ${-24-f*.74} .1L-20 4Q-12 8 -3 7L.5 4Z`} fill={base}/>
      <path d={`M-1 7Q-7 9 -15 7L${-19-f*.48} 5Q${-23-f*.50} 5 ${-22-f*.50} 8.5L-17 12Q-10 15 -2 12Z`} fill={l}/>
    </>}
  </g>;
}
export function BPhone({pos,angle=0,flat=0}:{pos:P;angle?:number;flat?:number}){
  return <g transform={`translate(${pos.x} ${pos.y}) scale(${1-.32*flat} ${1-.85*flat}) rotate(${angle})`}>
    <rect x="-18" y="-34" width="36" height="68" rx="5.8" fill="#77858c"/>
    <rect x="-17.4" y="-33.3" width="33.9" height="66.7" rx="5.3" fill="#10192a"/>
    <path d="M-13 -24V9" stroke="#6faca7" strokeWidth="1.4"/>
    <circle cx="7.2" cy="-24.2" r="3.1" fill="#34445a"/><circle cx="7.2" cy="-24.2" r="1.25" fill="#799298"/>
    <path d="M-11 30H11" stroke="#283342" strokeWidth=".7"/>
  </g>;
}
export function PartBPhoneOnDesk(){ return <g>
  <ellipse cx="1414.5" cy="646.5" rx="15.3" ry="4.3" fill="#070e1b" opacity=".52"/>
  <BPhone pos={pt(1414,645)} angle={-8} flat={1}/>
</g>;}
