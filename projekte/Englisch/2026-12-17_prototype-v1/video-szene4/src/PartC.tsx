import {useId} from "react";
import type {ShotProps} from "./ShotProps";
import {NightLab} from "./NightLab";
import {BlazerV1, LaptopProp, type CArmTarget, type CPoint} from "./PartCActor";
import {PartBMonitor} from "./PartBMonitor";
import {PartBPhoneOnDesk as CPhone} from "./PartBRig";
import {Ben, benMimik, type BenPose} from "./figuren/Ben";
import {VictorBlazerTorso, blazerFarbenNacht as jacketInk} from "./figuren/Blazer";
import type {Pose} from "./figuren/typen";
import {V1A,DucA,LewisA,BenA} from "./PartAPlayers";

const limit=(v:number)=>Math.max(0,Math.min(1,v));
const between=(a:number,b:number,q:number)=>a+(b-a)*q;
const ramp=(t:number,a:number,b:number)=>{const u=limit((t-a)/(b-a));return u*u*(3-2*u);};
const keys=(t:number,...k:[number,number][])=>{if(t<=k[0][0])return k[0][1];for(let i=1;i<k.length;i++)if(t<=k[i][0])return between(k[i-1][1],k[i][1],ramp(t,k[i-1][0],k[i][0]));return k[k.length-1][1];};
const accent=(f:number,...s:number[])=>Math.max(0,...s.map(v=>keys(f,[v-5,0],[v,1],[v+8,0])));
const blink=(f:number,...s:number[])=>1-Math.max(0,...s.map(v=>keys(f,[v-3,0],[v-.6,.96],[v+.7,1],[v+4,0])));
const breathe=(f:number,offset=0)=>.32+.24*Math.sin((f+offset)/18);
const vpos=(x:number,y:number,k:number)=>`translate(${x} ${y}) scale(${k})`;
const lerpt=(a:CPoint,b:CPoint,t:number):CPoint=>[between(a[0],b[0],t),between(a[1],b[1],t)];
const towards=(x:number,y:number,bx:number,by:number,k:number):CPoint=>[(x-bx)/k,(y-by)/k];
const CMonitor=({frame=0}:{frame?:number})=><PartBMonitor state="dead" progress={1} frame={frame}/>;
const dead={book:true,kabel:false,led:0,display:<CMonitor/>};


function Victor({x=960,y=995,k=.705,p={},shirt=false,seated=true}:{x?:number;y?:number;k?:number;p?:BenPose;shirt?:boolean;seated?:boolean}){
 return <g transform={vpos(x,y,k)}><svg x="-255" y="-1055" width="510" height="1080" overflow="visible"><Ben nacht sitzend={seated} outfit={shirt?"hemd":"blazer"} pose={p} style={{width:510,height:1080}}/></svg></g>;
}
function FrozenLewis({f,overrides={},shift=0}:{f:number;overrides?:Partial<Pose>;shift?:number}){
 return <LewisA x={1655+shift} pose={{augenOffen:blink(f,128,255)*1.12,brauenHoehe:.58,brauenWinkel:.59,blickX:-.85,blickY:.36,mundKurve:-.47,mundOffen:.045,kopfNeigung:-4,atem:breathe(f,17),armLinksSchulter:8,armLinksEllbogen:-79,armRechtsSchulter:9,armRechtsEllbogen:-46,...overrides}}/>;
}
function FrozenVance({f,look=.93,rest=0}:{f:number;look?:number;rest?:number}){
 return <DucA x={230} y={895} schief={.1} pose={{augenOffen:blink(f,75,191)*(1.08+rest*.07),blickX:look,blickY:-.1+rest*.12,brauenHoehe:.44+.28*rest,brauenWinkel:.25+.28*rest,mundKurve:-.39,mundBreite:.86,mundOffen:.045+.09*rest,kopfNeigung:5-2*rest,koerperNeigung:-1.6,atem:breathe(f,2),armLinksSchulter:10,armLinksEllbogen:-49,armRechtsSchulter:13,armRechtsEllbogen:-25}}/>;
}
function SocketBeat({f,n}:{f:number;n:number}){
 const rel=f/(n-1),pull=ramp(f,5.5,12),after=ramp(f,11,n-1),recoil=ramp(f,7.5,11)*(1-ramp(f,11,n));
 const x=1685-38*pull-9*after,y=615-17*pull-10*after,roll=-3-12*pull+2*after;
 const burst=accent(f,8.15)*(.53+.45*(f===8?1:0));
 const hand=<g>
   <path d={`M1642 616C1657 ${610-4*pull} ${x-29} ${634-20*pull} ${x-4} ${y+1}`} stroke="#101c2a" strokeWidth="5.6" strokeLinecap="round" fill="none"/>
   <path d={`M1642 614C1657 ${609-4*pull} ${x-28} ${631-20*pull} ${x-3} ${y-.5}`} stroke="#485a68" strokeWidth=".95" fill="none"/>
   <g transform={`translate(${x} ${y}) rotate(${roll})`}>
     <path d="M-7 -6L5 -6Q9 -5 9 -3V3Q8 6 4 6H-8Z" fill="#22364a"/>
     <path d="M4 -4H12V3H4Z" fill="#7595a2"/><path d="M-5 -3H3" stroke="#516774" strokeWidth="1.25"/>
     <path d="M-55 -95L-30 -98Q-25 -60 -14 -35L-5 -16L-12 -6L-27 -12L-34 -32Z" fill="#356c86"/>
     <path d="M-55 -98L-28 -102L-16 -57Q-27 -50 -38 -48Z" fill="#24536a"/><path d="M-41 -60L-18 -66L-15 -57L-38 -50Z" fill="#4c8294"/>
     <path d="M-27 -29Q-19 -33 -14 -28L-4 -21Q2 -17 6 -9L10 -5Q10 -2 6 -2L0 -5L-9 -12L-8 -7L2 -4Q7 -2 7 1Q7 3 2 3L-9 0L-1 3Q3 4 0 7Q-2 8 -7 6L-17 3Q-22 1 -26 -4L-32 -17Z" fill="#356c86"/>
     <path d="M-6 -20Q2 -16 6 -9L10 -5Q10 -3 8 -3L0 -10Z" fill="#628b9f"/>
     <path d="M-23 -4Q-14 3 -2 6L-4 7Q-15 5 -20 2Z" fill="#213e57"/>
   </g>
   {f>=7&&f<=10&&<g opacity={burst} transform="translate(1697 614)" fill="#f3c477">
    <circle r="13" fill="#7cf7e4" fillOpacity={burst*.28}/>
    <path d="M-1 -2L-6 -16L2 -6Z M3 -2L17 -11L8 -2Z M3 3L15 9L5 6Z M-4 2L-12 7L-4 5Z"/>
    <circle r="3.4" fill="#fff9d6"/>
   </g>}
 </g>;
 return <NightLab {...dead} x={1680-4.2*recoil} y={607+2.2*recoil} zoom={6.6+.09*rel+.06*recoil} led={f>=8?.25:.86} display={<PartBMonitor state="sync" progress={1} frame={f}/>} foreground={<><CPhone/>{hand}</>}/>;
}
function LedBeat({f,n}:{f:number;n:number}){
 const t=f/(n-1),a=keys(t,[0,.86],[.17,1],[.28,.66],[.395,.2],[.44,.32],[.55,.032],[.76,0],[1,0]);
 return <NightLab {...dead} x={1768} y={610} zoom={9.1+.09*ramp(t,0,.7)} led={a} foreground={<CPhone/>}/>;
}
function Mercy({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),cold=ramp(f,48,92),resolve=ramp(t,.66,.97);
 // Eye close, 3-frame hold, slower opening. During that occlusion the lower lid and brows settle.
 const lids=1-keys(f,[0,0],[37,0],[49,1],[53,1],[64,0],[n,0]);
 const p:Partial<Pose>={augenOffen:(.99-.2*cold)*lids*blink(f,160),brauenHoehe:between(.3,-.24,cold),brauenWinkel:between(.77,-.32,cold),mundKurve:between(-.34,-.13,cold),mundOffen:Math.max(.038*(1-cold),mouth*.72),mundBreite:.88+.08*mouth,blickX:.67-.12*ramp(f,16,30)-1.12*resolve,blickY:.77-.69*cold-.12*resolve,kopfNeigung:4.7-5.3*cold-1.6*resolve,kopfDrehung:.22-.58*resolve,atem:breathe(f)*(.84-.48*cold)};
 return <NightLab {...dead} x={1378-12*resolve} y={335-3.5*cold} zoom={3.23+.72*ramp(t,.12,.95)} foreground={<CPhone/>}>
  <V1A x={1355} y={971} s={.96} pose={p}/>
 </NightLab>;
}
function ReactionWide({f,n}:{f:number;n:number}){
 const t=f/(n-1),travel=ramp(t,0,1),fx=1245-483*travel,fy=954+2*Math.sin(travel*Math.PI);
 const bx=1490-446*travel;
 const foot=(side:number,start:number,dist:number,cx:number,k:number)=>{
  const progress=side<0?keys(t,[0,0],[.03,0],[.30,.42],[.53,.42],[.86,1],[1,1]):keys(t,[0,0],[.17,0],[.53,.60],[.72,.60],[1,1]);
  const c=side<0?[[.03,.30],[.53,.86]]:[[.17,.53],[.72,1]];
  const lift=Math.max(...c.map(([a,b])=>Math.sin(Math.PI*ramp(t,a,b))))*14;
  return {x:(start+side*35-dist*progress-cx)/k,y:-lift/k};
 };
 const vf={left:foot(-1,1245,483,fx,.96),right:foot(1,1245,483,fx,.96),lead:-1};
 const bf={left:foot(-1,1490,446,bx,.72),right:foot(1,1490,446,bx,.72),lead:-1};
 return <NightLab {...dead} x={960} y={500} zoom={1.08} foreground={<CPhone/>}>
  <FrozenLewis f={f+13}/><FrozenVance f={f+17}/>
  <BenA x={bx} y={929} feet={bf} pose={{...benMimik.erschrocken,blickX:-.84,kopfNeigung:-3-3*travel,mundOffen:.16,armLinksSchulter:13,armRechtsSchulter:8,armLinksEllbogen:-24,armRechtsEllbogen:-15}}/>
  <V1A x={fx} y={fy} feet={vf} pose={{blickX:.91,blickY:-.02,augenOffen:.8,kopfNeigung:1.9,mundKurve:-.16,armLinksSchulter:7,armRechtsSchulter:4,armLinksEllbogen:-8,armRechtsEllbogen:-17}}/>
 </NightLab>;
}
/** A moving hip is not a moving shoe. Each ankle plants independently before the drop;
 * the torso above the belt remains the original Ben drawing; the near knee folds toward camera. */
function ChairMove({x,y,seat,t,p}:{x:number;y:number;seat:number;t:number;p:BenPose}){
 const id=useId().replace(/:/g,"")+"chairMove",k=.705;
 return <>
  {([-1,1] as const).map(s=>{
    const foot:CPoint=s<0?[between(997,916,ramp(t,.27,.54)),between(931,989,ramp(t,.27,.54))-9*Math.sin(Math.PI*ramp(t,.27,.54))]:[between(1090,1007,ramp(t,.42,.71)),between(930,991,ramp(t,.42,.71))-13*Math.sin(Math.PI*ramp(t,.42,.71))];
    const hip:CPoint=[x+s*29,y-312],ankle:CPoint=[foot[0],foot[1]-14],knee:CPoint=[between((hip[0]+ankle[0])/2,hip[0]+s*31,seat),between((hip[1]+ankle[1])/2,hip[1]+44,seat)];
    const [hx,hy]=hip,[kx,ky]=knee,[ax,ay]=ankle;
    return <g key={s}>
     <ellipse cx={foot[0]+s*2} cy={foot[1]+2} rx="36" ry="5.3" fill="#091326" opacity=".69"/>
     <path fill={s<0?"#151f32":"#1c2941"} d={`M${hx-31} ${hy-3}H${hx+31}Q${kx+23} ${ky-16} ${kx+23} ${ky+2}L${ax+17} ${ay+2}H${ax-16}L${kx-22} ${ky+7}Q${kx-23} ${ky-3} ${hx-31} ${hy-3}Z`}/>
     <path fill="#0c1628" d={`M${kx-21} ${ky+4}L${kx+8} ${ky+3}L${kx-10} ${ky+14}L${ax-14} ${ay+3}H${ax-18}Z`}/>
     <path fill="#293951" opacity={.55*seat} d={`M${kx-21} ${ky-2}Q${kx-4} ${ky-8} ${kx+18} ${ky-3}L${kx+10} ${ky+2}Z`}/>
     <g transform={`translate(${foot[0]} ${foot[1]}) scale(${s} 1)`}><path fill="#080f1c" d="M-18 -25L12 -25Q15 -15 26 -13Q38 -10 40 -4L38 0H-20Z"/><path fill="#25364b" d="M-20 -5Q14 -4 39 -6V-1Q33 1 11 1H-20Z"/></g>
    </g>;
  })}
  <defs><clipPath id={id}><rect x="0" y="0" width="1920" height={y-306}/></clipPath></defs>
  <g clipPath={`url(#${id})`}><Victor x={x} y={y} k={k} p={p} seated={seat>.5}/></g>
 </>;
}
function ChairInversion({f,n}:{f:number;n:number}){
 const t=f/(n-1),near=ramp(t,.08,.33),settle=ramp(f,46,57),give=ramp(t,.76,.98),drag=ramp(f,24,46);
 const bx=1044-84*ramp(f,21,48),by=927+keys(f,[0,0],[22,0],[36,9],[42,25],[47,73],[51,64],[59,68],[n,68]);
 const vx=762,vy=956,k=.96,lean=keys(f,[0,-1],[17,2],[28,4.4],[37,1],[46,-8.4],[51,-5.7],[64,-2.8],[n,-2.3]),ang=lean*Math.PI/180;
 const vPushLean=3.4*drag*(1-.78*give);
 const ux=-135,uy=-565+6*drag+445,px=bx+.705*(ux*Math.cos(ang)-uy*Math.sin(ang)),py=by+.705*(-445+ux*Math.sin(ang)+uy*Math.cos(ang)),goal=towards(px-15,py+3,vx,vy,k);
 const right:CArmTarget={at:lerpt(lerpt([106,-320],goal,near),[113,-323],give),hand:near>.54&&give<.67?"sleeve":"rest",turn:near>.54&&give<.67?165:undefined,bend:-1,depth:.91};
 const p:BenPose={...benMimik.erschrocken,blickX:-.99,blickY:-.22+.33*drag,augenOffen:1.18*blink(f,46),kopfNeigung:-4-7*drag+4*settle,koerperNeigung:lean,mundKurve:-.31,mundOffen:keys(f,[0,.07],[17,.06],[29,.18],[46,.34],[58,.17],[n,.1]),armLinksSchulter:5+3*drag,armLinksEllbogen:-13-13*drag,armRechtsSchulter:13+14*drag-13*settle,armRechtsEllbogen:-26-26*drag+12*settle};
 const rig={jacket:false,pose:{augenOffen:blink(f,62)*.81,blickX:.98,blickY:.28+.46*settle,kopfNeigung:1.15+2.1*drag,kopfDrehung:.36+.08*drag,koerperNeigung:vPushLean,brauenHoehe:-.27,brauenWinkel:-.25,mundKurve:-.17,atem:0},right};
 return <NightLab {...dead} x={960} y={540} zoom={1} foreground={<CPhone/>}>
  <FrozenLewis f={f+8}/><FrozenVance f={f+41}/>
  <g transform={vpos(vx,vy,k)}><ellipse cy="2" rx="108" ry="12" fill="#0c1628" opacity=".68"/><BlazerV1 {...rig}/></g>
  <ChairMove x={bx} y={by} seat={ramp(f,27,51)} t={t} p={p}/>
  <g transform={vpos(vx,vy,k)}><BlazerV1 {...rig} onlyArms hideLeft handsOnly/></g>
 </NightLab>;
}
/** The coat is the identical two-notch blazer, with the original pocket square. Each
 * sleeve withdraws separately, then falls toward the weight of the gathered cloth. */
function UnwornBlazer({x,y,t}:{x:number;y:number;t:number}){
 const fold=ramp(t,.19,.82),free=ramp(t,.52,.87),s=.705;
 const angle=-19*free,xx=s*(1-.41*free), yy=s*(1-.14*free);
 return <g transform={`translate(${x} ${y}) rotate(${angle}) scale(${xx} ${yy}) translate(0 694)`}>
  {([-1,1] as const).map(side=>{
   const armFold=side===-1?fold:ramp(t,.08,.52),should=(side===-1?7:10)+armFold*(side===-1?-18:18),ell=(side===-1?-17:-21)-18*armFold;
   return <g key={side} transform={`translate(${side*114} -656) scale(${-side} 1) rotate(${should})`}>
     <path fill={jacketInk.stoff} d="M-29 3Q-29 -24 0 -25Q27 -25 29 1L25 139H-25Z"/>
     <path fill={jacketInk.stoffSchatten} d="M14 -15Q27 -12 29 1L25 139H12Z"/>
     <g transform={`translate(0 138) rotate(${ell}) scale(1 ${1-.29*armFold})`}>
       <path fill={jacketInk.stoff} d="M-25 0Q-25 -22 0 -24Q24 -22 24 1L19 121L-19 122Z"/>
       <path fill={jacketInk.stoffSchatten} d="M10 -6L24 0L19 121L8 121Z"/>
       <path fill={jacketInk.stoffTief} d="M-19 116Q3 122 19 115V122Q0 128 -19 122Z"/>
       <circle cx="-11" cy="99" r="2.3" fill={jacketInk.knopf}/><circle cx="-11" cy="108" r="2.4" fill={jacketInk.knopf}/>
     </g>
   </g>;
  })}
  <VictorBlazerTorso nacht/>
  <path opacity={.55*fold} fill={jacketInk.revers} d="M-106 -643Q-76 -612 -72 -542L-91 -583Z M64 -587L81 -627L72 -551Z"/>
 </g>;
}
function Robe({f,n}:{f:number;n:number}){
 const seamID=useId().replace(/:/g,"")+"coat";
 const t=f/(n-1),withdraw=ramp(t,.49,.95),settle=ramp(t,.16,.52),grab=ramp(t,0,.24);
 const vx=760-18*withdraw,vy=956,k=.96;
 const coatX=960-175*withdraw,coatY=506+keys(t,[0,0],[.24,2],[.52,32],[.69,48],[.84,88],[1,168]);
 const fold=ramp(t,.52,.87),a=-19*fold*Math.PI/180;
 const collar=(s:number):CPoint=>{
  const dx=s*(69-16*fold),dy=5+3*settle;
  return [coatX+dx*Math.cos(a)-dy*Math.sin(a),coatY+dx*Math.sin(a)+dy*Math.cos(a)];
 };
 const near=collar(-1),far=collar(1);
 // The far wrist really passes behind the seated man. During approach only the
 // silhouette outside the seam can be in front of his jacket. As the coat leaves
 // bottom-left, both hands follow the gathered cloth down-left instead of lingering on his chest.
 const nearEdge=near[0]-27+66*ramp(t,.12,.29)+350*ramp(t,.32,.49);
 const farEdge=far[0]+35-70*ramp(t,.17,.34)-350*ramp(t,.35,.53);
 const exitPull=ramp(t,.64,.98);
 const arm=(s:-1|1,mark:CPoint,delay:number):CArmTarget=>{
  const locked=ramp(t,delay,.22+delay),rest:CPoint=s<0?[25,-376]:[159,-410];
  const grabTarget=towards(mark[0]+(s===1?10:-14),mark[1]+(s===1?-8:4),vx,vy,k);
  const carryOff:CPoint=s<0?[-68,-265]:[12,-285];
  const dest=lerpt(lerpt(rest,grabTarget,locked),carryOff,exitPull);
  return {at:dest,hand:locked>.55?"grip":"touch",turn:s<0?2-14*exitPull:-32+22*exitPull,bend:s===1?-1:1,depth:.93};
 };
 const rig={jacket:false,pose:{augenOffen:.82,blickX:.85-.22*exitPull,blickY:.7+.18*exitPull,kopfNeigung:4-1.5*withdraw,koerperNeigung:2.2*grab-3.4*withdraw,brauenHoehe:-.23,brauenWinkel:-.25},left:arm(-1,near,0),right:arm(1,far,.047)};
 return <NightLab {...dead} x={906+14*withdraw} y={421+14*settle} zoom={2.25+.24*grab}>
  <g transform={vpos(vx,vy,k)}><BlazerV1 {...rig}/></g>
  <Victor shirt p={{...benMimik.erschrocken,blickX:between(-.76,-.34,settle)-.38*withdraw,blickY:-.14+.46*settle+.28*withdraw,augenOffen:blink(f,18)*1.14,brauenWinkel:.75,brauenHoehe:.72,irisSkala:.83,kopfNeigung:-8+3*settle+2.5*withdraw,koerperNeigung:-2.8*settle+1.2*withdraw,mundOffen:.095+.05*settle,armLinksSchulter:7+5*settle,armLinksEllbogen:-17-12*settle,armRechtsSchulter:10+5*settle,armRechtsEllbogen:-21-10*settle,atem:0}}/>
  <UnwornBlazer x={coatX} y={coatY} t={t}/>
  <defs>
   <clipPath id={seamID+"near"}><rect x="0" y="0" width={nearEdge} height="1080"/></clipPath>
   <clipPath id={seamID+"far"}><rect x={farEdge} y="0" width={1920-farEdge} height="1080"/></clipPath>
  </defs>
  {t>.105&&<g clipPath={`url(#${seamID}near)`}><g transform={vpos(vx,vy,k)}><BlazerV1 {...rig} onlyArms handsOnly hideRight/></g></g>}
  {t>.15&&<g clipPath={`url(#${seamID}far)`}><g transform={vpos(vx,vy,k)}><BlazerV1 {...rig} onlyArms handsOnly hideLeft/></g></g>}
 </NightLab>;
}
// 1.01's exact two shoulder / elbow accents (32/54 and 34/56 at 24 fps).
// Convert those angles into this body's articulated wrist targets, rather than
// scaling Ben's skull or letting the coat float over the original bare arms.
function lapelTarget(side:-1|1,f:number,release:number):CArmTarget{
 const a=side<0?accent(f,32,54):accent(f,34,56),d=Math.PI/180;
 const sh=(side<0?26+8*a:27+7*a)*d,el=(side<0?-133-16*a:-136-13*a)*d;
 const wrist:CPoint=[side*(85+124*Math.sin(sh)+112*Math.sin(sh+el)),-537+124*Math.cos(sh)+112*Math.cos(sh+el)];
 return {at:lerpt(wrist,[side*110,-312],release),hand:release<.55?"lapel":"rest",turn:release<.7?side*(3+11*a):undefined};
}
function InheritedGesture({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),release=ramp(t,.72,.95),turn=ramp(f,47,70),k=.96;
 return <NightLab {...dead} x={524} y={388} zoom={2.92+.10*ramp(t,0,1)}>
   <Victor shirt p={{...benMimik.erschrocken,augenOffen:blink(f,86)*.97,blickX:-.95,kopfNeigung:-6,mundOffen:0}}/>
   <g transform={vpos(552,955,k)}><BlazerV1 left={lapelTarget(-1,f,release)} right={lapelTarget(1,f,release)}
    pose={{augenOffen:blink(f,23,87)*(.83+.03*turn),blickX:.08+.86*turn,blickY:.65-.32*turn,kopfNeigung:2.5-3.4*turn,kopfDrehung:.1+.26*turn,koerperNeigung:.6*turn,brauenHoehe:-.16-.06*turn,brauenWinkel:-.12-.10*turn,mundKurve:-.04+.12*turn,mundOffen:mouth*.69,mundBreite:.94+.11*mouth,atem:breathe(f)*.38}}/></g>
 </NightLab>;
}
/** A single shape identifies the back of Victor's shoulder, as he sees V-1 above him.
 * It remains an edge of frame, never a second face or a detached head. */
function ReverseShoulder(){
 return <g>
  <path fill="#31556c" d="M1037 528Q1042 550 1016 566Q984 581 963 635L948 758H1277L1268 613Q1233 588 1182 563L1141 523Z"/>
  <path fill="#204051" d="M1023 491Q1027 526 1045 546L1073 566L1114 574L1154 543L1145 491Z"/>
  <path fill="#111c30" d="M998 465Q990 444 995 425L986 426Q986 405 1002 395L997 392Q1002 383 1013 379Q1018 369 1040 368Q1053 357 1070 365Q1080 356 1093 364Q1111 358 1124 372Q1146 370 1154 393Q1172 401 1171 423Q1183 447 1159 474L1151 502Q1139 523 1118 531L1100 544L1081 539L1066 542L1053 534L1040 532L1035 511L1024 495Z"/>
  <path fill="#223047" d="M1000 409Q1000 386 1020 382Q1036 366 1058 375Q1078 367 1099 377Q1072 372 1051 386Q1018 383 1000 409ZM1100 380Q1127 371 1145 398Q1163 402 1164 424Q1153 405 1138 404Q1126 386 1100 380Z"/>
  <path fill="#10182a" d="M1035 482Q1058 488 1074 473Q1095 478 1122 455Q1146 453 1169 428Q1175 452 1158 473L1151 502Q1137 526 1117 530L1101 541L1083 536L1068 539L1055 530L1040 528Z"/>
  <path fill="#32596e" d="M998 447Q1008 438 1019 446Q1029 454 1030 467Q1029 481 1020 491Q1013 499 1004 491L999 479L991 471Q989 464 993 458Z"/>
  <path fill="#1d374d" d="M998 461Q1004 448 1014 453Q1019 455 1019 462Q1018 466 1013 466L1009 476Q1004 473 1005 466L1010 460Q1003 457 998 461Z"/>
  <path fill="#46758b" d="M1032 524Q1060 548 1094 557L1070 571L1037 556L1008 572Z M1096 559Q1131 551 1149 525L1177 549L1144 570L1117 582Z"/>
  <path fill="#24425b" d="M1003 576Q974 594 962 629L953 688L974 650Z"/>
 </g>;
}
function GreetingOrder({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),order=ramp(t,.1,.79),final=ramp(t,.72,.92);
 return <NightLab {...dead} x={817-8*order} y={404-10*order} zoom={2.02+.26*order} foreground={<ReverseShoulder/>}>
  <g transform={vpos(749,956,1)}><BlazerV1 pose={{augenOffen:blink(f,83,159)*(.79-.08*final),blickX:.76+.12*final,blickY:.66+.13*order,kopfNeigung:1.75+1.3*final,kopfDrehung:.46,brauenHoehe:-.23-.13*final,brauenWinkel:-.21-.11*final,mundOffen:mouth*.72,mundBreite:.88+.15*mouth,mundKurve:-.1,atem:breathe(f)*.29}}/></g>
 </NightLab>;
}
function LostGreeting({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),jaw=keys(f,[0,0],[8,.025],[15,.24],[23,.195],[32,.036],[38,0],[49,.15],[56,.075],[65,.023],[n,.014]),swallow=ramp(t,.69,.97);
 // Same world framing and focal length as SceneOne:Danach(20); a ragged breath
 // never receives a talking-head loop. The seated actor fails twice to speak.
 return <NightLab {...dead} desk={false} x={950} y={382} zoom={3.36}>
  <Victor shirt p={{...benMimik.traurig,augenOffen:blink(f,30)*(.98-.11*swallow),blickX:-.73+.57*swallow,blickY:-.53+.68*swallow,brauenHoehe:.53-.12*swallow,brauenWinkel:.85,mundOffen:Math.max(jaw,mouth*.26),mundBreite:.77-.13*ramp(t,.12,.43)+.13*swallow,mundKurve:-.25-.27*swallow,kopfNeigung:-4.7+1.9*swallow,kopfDrehung:-.27+.11*swallow,atem:keys(f,[0,.12],[14,.85],[27,.21],[41,.22],[49,.74],[67,.1],[n,.1]),irisSkala:.86,zaehne:false,armLinksSchulter:9,armRechtsSchulter:10,armLinksEllbogen:-19,armRechtsEllbogen:-23}}/>
 </NightLab>;
}
function Names({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),head=ramp(t,.055,.35),listener=ramp(t,.24,.68),glance=ramp(t,.22,.46);
 return <NightLab {...dead} x={503-45*listener} y={356+4*listener} zoom={2.08+.16*listener}>
  <FrozenVance f={f+19} look={.93-.54*glance} rest={listener}/>
  <g transform={vpos(755,955,.96)}><BlazerV1 pose={{augenOffen:blink(f,65,136)*.8,blickX:.8-1.74*ramp(t,.017,.24),blickY:.38-.43*head,kopfNeigung:1.9-3*head,kopfDrehung:.36-.85*head,brauenHoehe:-.3,brauenWinkel:-.19,mundOffen:mouth*.68,mundBreite:.94+.1*mouth,mundKurve:-.14,atem:breathe(f)*.23}}/></g>
 </NightLab>;
}
function Pickup({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),lift=ramp(t,.20,.82),end=ramp(t,.73,.96);
 const vx=1503-38*lift,vy=968-18*lift,k=.96;
 const lx=1435-78*lift,ly=491-67*lift-8*Math.sin(lift*Math.PI),turn=ramp(t,.28,.84),wf=.13+.87*Math.abs(Math.cos(Math.PI*turn)),cA=ramp(t,.035,.23),cB=ramp(t,.013,.18);
 const left:CArmTarget={at:lerpt([-107,-311],towards(lx+107-107.5*wf,ly+159,vx,vy,k),cA),hand:cA>.4?"support":"rest",turn:0,bend:-1,depth:.75};
 const right:CArmTarget={at:lerpt([120,-335],towards(lx+107+116*wf,ly+158,vx,vy,k),cB),hand:cB>.4?"support":"rest",turn:0,bend:-1,depth:.75};
 const pc:Partial<Pose>={augenOffen:blink(f,79)*.81,blickX:.08+.44*end,blickY:.83-.54*end,kopfNeigung:3.1-3.1*lift,kopfDrehung:.04+.12*end,brauenHoehe:-.21,brauenWinkel:-.22,mundOffen:0,mundKurve:-.09,atem:0}, rig={jacket:true,pose:pc,left,right,lamp:lift};
 return <NightLab {...dead} x={1571-30*lift} y={449-13*lift} zoom={2.09+.13*end} laptop={false}
 foreground={<><CPhone/><g transform={vpos(vx,vy,k)}><BlazerV1 {...rig} onlyArms/></g>
 <LaptopProp x={lx} y={ly} turn={turn} display={<CMonitor frame={f}/>}/></>}>
  <FrozenLewis f={f+7} shift={43} overrides={{blickX:-.98,blickY:.51-.28*lift,augenOffen:1.12*blink(f,37),kopfNeigung:-5-2*lift,brauenHoehe:.49+.14*lift,mundOffen:mouth*.71,mundBreite:.9+.14*mouth,armRechtsSchulter:11+14*cA,armRechtsEllbogen:-53-25*cA}}/>
  <g transform={vpos(vx,vy,k)}><BlazerV1 {...rig} hideLeft hideRight/></g>
 </NightLab>;
}
function Knowing({f,n,mouth}:{f:number;n:number;mouth:number}){
 const t=f/(n-1),focus=ramp(t,0,.86),eye=ramp(t,.12,.28),last=ramp(t,.73,.95);
 return <NightLab {...dead} x={1484-9*focus} y={331-9*last} zoom={3.38+.28*focus} laptop={false} foreground={<LaptopProp x={1357} y={424} turn={1} display={<CMonitor frame={f}/>}/>}>
  <g transform={vpos(1465,950,.96)}><BlazerV1 hold={1} lamp={1} pose={{augenOffen:blink(f,83,173)*(.83-.055*last),blickX:.46-.95*eye,blickY:.3-.35*eye+.17*last,kopfDrehung:.14-.38*eye,kopfNeigung:-.1-.73*last,mundKurve:-.11,brauenHoehe:-.27,brauenWinkel:-.18-.045*last,mundOffen:mouth*.69,mundBreite:.91+.13*mouth,atem:0}}/></g>
 </NightLab>;
}
export function PartC({shot,frame:f,frames:n,mouthOpen}:ShotProps){
 const voice=(id:string)=>limit(mouthOpen(id,f)||0),t=f/Math.max(1,n-1);
 switch(shot){
  case 27:return <SocketBeat f={f} n={n}/>;
  case 28:return <LedBeat f={f} n={n}/>;
  case 29:return <NightLab {...dead} x={1537} y={555} zoom={8.15} display={<PartBMonitor state="lost" progress={t*.80} frame={f}/>} foreground={<CPhone/>}/>;
  case 30:return <Mercy f={f} n={n} mouth={voice("S4-20")}/>;
  case 31:return <ReactionWide f={f} n={n}/>;
  case 32:return <ChairInversion f={f} n={n}/>;
  case 33:return <Robe f={f} n={n}/>;
  case 34:return <InheritedGesture f={f} n={n} mouth={voice("S4-22")}/>;
  case 35:return <GreetingOrder f={f} n={n} mouth={voice("S4-23")}/>;
  case 36:return <LostGreeting f={f} n={n} mouth={voice("S4-X1")}/>;
  case 37:return <Names f={f} n={n} mouth={voice("S4-24")}/>;
  case 38:return <Pickup f={f} n={n} mouth={voice("S4-25")}/>;
  case 39:return <Knowing f={f} n={n} mouth={voice("S4-26")}/>;
  default:throw new Error("PartC called for a shot outside 4.27–4.39: "+shot);
 }
}
