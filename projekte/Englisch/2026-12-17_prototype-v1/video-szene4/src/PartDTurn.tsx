import React,{Children,isValidElement,useId} from 'react';
import {ErijonKopf} from './figuren/stilB/erijon';
import {BenKopf,type BenPose} from './figuren/Ben';
import {BlazerV1} from './PartCActor';

type El=React.ReactElement<{children?:React.ReactNode;d?:string;fill?:string;transform?:string;[k:string]:unknown}>;
const els=(n:React.ReactNode)=>Children.toArray(n).filter(e=>isValidElement(e)) as El[];
const clamp=(v:number,lo:number,hi:number)=>Math.max(lo,Math.min(hi,v));
const between=(a:number,b:number,t:number)=>a+(b-a)*t;

/** Real colour reduction: keep the actor opaque so wall detail never shows through the face or laptop. */
export function GradeD({factor=1,children}:{factor?:number,children:React.ReactNode}){
 const id='gradeD'+useId().replace(/\W/g,'');
 if(factor>=.997)return <>{children}</>;
 const n=clamp(factor,.002,1);
 return <><defs><filter id={id} x="-3%" y="-3%" width="106%" height="106%" colorInterpolationFilters="sRGB">
 <feColorMatrix type="matrix" values={`${n} 0 0 0 0 0 ${n} 0 0 0 0 0 ${n} 0 0 0 0 0 1 0`}/>
 </filter></defs><g filter={`url(#${id})`}>{children}</g></>;
}
/** Neutral articulation: the outer corners do not rise on a stressed vowel. */
function V1Speech({pose}:{pose:BenPose}){
 const m=clamp(pose.mundOffen??0,0,1),w=(19.8+2.6*m)*(pose.mundBreite??1),gap=.5+25*m,near=1.1;
 return <g transform="translate(0 63)">
  <path d={`M${-w} ${near}Q${-w*.47} -5.2 -1.7 -3.1Q1.5 -4.1 ${w*.17} -3.1Q${w*.62} -2.4 ${w} 1.8Q${w*.38} 1.2 0 1.1Q${-w*.49} .5 ${-w} ${near}Z`} fill="#24465a"/>
  {m>.045?<><path d={`M${-w} ${near}C${-w*.65} -1.7 ${w*.60} -1.5 ${w} 1.8Q${w*.74} ${3+gap*.71} ${w*.26} ${gap}Q${-w*.35} ${gap+2} ${-w*.66} ${gap*.75}Q${-w*.85} ${gap*.51+1} ${-w} ${near}Z`} fill="#101d2e"/>
   {m>.27&&<path d={`M${-w*.66} .55Q-1 -.9 ${w*.63} 1.0Q${w*.29} 2.85 ${-w*.44} 2.3Z`} fill="#b3c9c4"/>}</>:<path d={`M${-w} 1.1Q-1 -.8 ${w} 1.8Q${w*.33} 3.2 -1 2.7Q${-w*.53} 2.55 ${-w} 1.1Z`} fill="#152437"/>}
  <path d={`M${-w*.64} ${2+gap*.73}Q-.5 ${5+gap} ${w*.61} ${2.4+gap*.83}Q3.1 ${9.2+gap} ${-w*.64} ${2+gap*.73}Z`} fill="#47758a"/>
 </g>;
}
const hairRefl='M-91 -78Q-86 -106 -56 -103Q-78 -98 -91 -78ZM-54 -111Q-31 -133 -5 -119Q-33 -121 -54 -111ZM16 -107Q44 -128 63 -102Q43 -115 16 -107ZM69 -98Q93 -98 93 -76Q86 -91 69 -98Z';
function Turned({src,who,pose,dark,expressive=false}:{src:El,who:'v1'|'ben',pose:BenPose,dark:boolean,expressive?:boolean}){
 const V=who==='v1',native=els(src.props.children);
 const findMouth=(g:El)=>els(g.props.children).find(e=>String(e.props.transform??'').startsWith('translate(0 6'));
 const fi=native.findIndex(z=>z.type==='g'&&findMouth(z));
 if(fi<0)return src;
 const face=els(native[fi].props.children),mo=findMouth(native[fi]);
 const yaw=clamp((pose.kopfDrehung??0)*1.36,-1,1),t=Math.abs(yaw),s=yaw<0?-1:1;
 const w=V?70:76,near=-w-3*t,far=w-7*t,chin=28*t,rad=between(V?22:17,14,t),h=V?105:108;
 // Slightly richer laptop cyan under-light in dark shots so faces and eyes stay readable on phone screens.
 const skin=V?(dark?'#3a7085':'#356980'):(dark?'#3e728b':'#3b6d84'),sh=V?'#20475d':'#23465d',under=dark?'#78bcc2':'#5c8e91',ink='#101e30';
 const outline=`M${near+1} -71Q0 -102 ${far-5} -67Q${far+3} -46 ${far} -15L${far-1} 11Q${far+2*t} 20 ${far+3*t} 25Q${far+6*t} 32 ${far-1} 38L${far-3-t} 52Q${far-3-3*t} 67 ${far-13} 78Q${chin+rad+6} ${h-2} ${chin+rad} ${h}Q${chin+1} ${h+3} ${chin-rad} ${h-1}Q${-35+10*t} ${h-8} ${near+12} 64Q${near+1} 40 ${near} 13Z`;
 const ear=(i:number)=>{
  const sign=i===0?-1:1,farEar=sign===s,old=sign*(V?72:76),dest=old*(1-.12*t)-s*10*t;
  if(farEar&&t>.68)return null;
  return <g key={'ear'+i} transform={`translate(${dest} 0) scale(${farEar?1-.90*t:1-.06*t} 1) translate(${-old} 0)`}>{native[1+i]}</g>;
 };
 const turnShape=(children:React.ReactNode)=><g transform={`scale(${s} 1)`}>{children}</g>;
 const featureX=V?32:34, nose=26*t;
 const eyes=([0,1] as const).map(i=>{
  const sign=i===0?-1:1,farEye=sign===s,old=sign*featureX;
  const target=between(old,farEye?s*(V?53:55):-s*(V?7:8),t);
  const sx=farEye?1-.46*t:1-.09*t;
  return <g key={i} transform={`translate(${target} ${farEye?1.8*t:0}) scale(${sx} 1) translate(${-old} 0)`}>{face[i]}</g>;
 });
 const hairTrans=`translate(${yaw*3} ${.7*t}) scale(${1-.095*t} 1)`;
 return <g fill="#070f22">
   <g transform={`translate(${-yaw*5} 0) scale(${1-.04*t} 1)`}>{native[0]}</g>
   {ear(0)}{ear(1)}
   {turnShape(<>
    <path d={outline} fill={skin}/>
    {/* Thicker near cheek, slimmer receding jaw. Light follows the lower plane rather than tracing a fluorescent beard. */}
    <path d={`M${near} -47Q${near+6} -34 ${near+17} -26L${near+18} 17Q${near+13} 40 ${near+25} 59Q${near+33} 75 ${chin-rad-3} ${h-4}Q${near+23} 87 ${near+12} 64Q${near+1} 40 ${near} 13Z`} fill={sh}/>
    <path d={`M${far-2} 42Q${far-3} 65 ${far-14} 78Q${chin+rad+5} ${h-1} ${chin+rad} ${h}Q${chin+2} ${h+3} ${chin-rad} ${h-1}L${chin-rad-5} ${h-4}Q${chin-1} ${h} ${chin+rad-1} ${h-4}Q${far-11} 76 ${far-2} 42Z`} fill={under}/>
    {dark&&<path d={`M${far-3} 14Q${far+1} 26 ${far-2} 42L${far-14} 78Q${chin+rad} ${h-3} ${chin-rad+8} ${h-5}Q${far-18} 60 ${far-10} 26Z`} fill="#63aab3" fillOpacity=".24"/>}
    {t>.15&&<path d={`M${-8+t*4} 27Q${6+t*3} 24 ${14+t*7} 19Q${6+t*6} 29 ${-6+t*3} 31Z`} fill={dark?'#568fa0':'#4d7b87'}/>}
   </>)}
   {eyes}
   {turnShape(<g transform={`translate(${nose} 0)`}>
    <path d={`M${1+4*t} 5Q${3+8*t} 17 ${11+12*t} 29Q${17+13*t} 35 ${9+12*t} 39Q${1+9*t} 42 ${-8+9*t} 39L${-13+11*t} 34L${-8+9*t} 29L${-9+10*t} 35L${1+8*t} 33Z`} fill={sh}/>
    <path d={`M${1+7*t} 37Q${4+9*t} 34 ${8+10*t} 38L${4+9*t} 40Z`} fill={ink}/>
    <path d={`M${10+12*t} 33L${15+12*t} 32Q${17+12*t} 35 ${10+12*t} 37Z`} fill={under}/>
   </g>)}
   <g transform={`translate(${yaw*29} 0) scale(${1-.19*t} 1)`}>{V&&!expressive?<V1Speech pose={pose}/>:mo}</g>
   <g transform={hairTrans}>{V?<>
      {native.slice(fi+1).map((el,i)=><g key={i} transform={i>=3?`translate(${yaw*10} 0)`:undefined}>{i===2?<path fill={dark?'#4b7785':'#a97b58'} d={hairRefl}/>:el}</g>)}
    </>:native.slice(fi+1)}</g>
 </g>
}
export function ErijonD({pose,dark=false,expressive=false}:{pose:BenPose,dark?:boolean,expressive?:boolean}){
 const src=ErijonKopf({nacht:true,licht:(pose.augenOffen??1)>.215,pose:{...pose,blickX:(pose.blickX??0)*.83},locke:(pose.kopfNeigung??0)*.2}) as El;
 return <Turned who="v1" src={src} pose={pose} dark={dark} expressive={expressive}/>;
}
export function BenD({pose,dark=false}:{pose:BenPose,dark?:boolean}){
 const src=BenKopf({nacht:true,pose:{...pose,blickX:(pose.blickX??0)*.81}}) as El;
 return <Turned who="ben" src={src} pose={pose} dark={dark}/>;
}
function change(node:React.ReactNode,dark:boolean):React.ReactNode{
 if(!isValidElement(node))return node;
 const el=node as El;
 if(el.type===ErijonKopf)return <ErijonD pose={el.props.pose as BenPose} dark={dark}/>;
 if(el.props.children===undefined)return el;
 return React.cloneElement(el,{},Children.map(el.props.children,n=>change(n,dark)));
}
export function WideV1D({pose,dark}:{pose:BenPose,dark:boolean}){
 return change(BlazerV1({hold:1,lamp:0,pose}),dark);
}
