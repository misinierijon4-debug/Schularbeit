import {Children,cloneElement,isValidElement,type ComponentProps} from "react";
import {Arm} from "./figuren/stilB/teile";
import {useCurrentFrame} from 'remotion';
import {Alley, Door} from './Root';
import {ErijonKopf,haut} from './figuren/stilB/erijon';
import {DucFigur} from './figuren/stilB/duc';
import {DanielFigur} from './figuren/stilB/daniel';
import type {Pose} from './figuren/typen';

export const NEXT_SHOT_FRAMES=144;
type Props={durations?:readonly number[];mouthOpen?:(id:string,shotLocalFrame:number)=>number;frameOverride?:number};
type Pt={x:number;y:number};
const pt=(x:number,y:number):Pt=>({x,y});
const sat=(n:number,a=0,b=1)=>Math.max(a,Math.min(b,n));
const ease=(t:number)=>t*t*(3-2*t);
const smooth=(f:number,a:number,b:number)=>ease(sat((f-a)/(b-a)));
const mix=(a:number,b:number,t:number)=>a+(b-a)*t;
const blend=(a:Pt,b:Pt,t:number)=>pt(mix(a.x,b.x,t),mix(a.y,b.y,t));
const D=Math.PI/180;
function rotate(p:Pt,angle:number,cy=0){const c=Math.cos(angle*D),s=Math.sin(angle*D);return pt(p.x*c-(p.y-cy)*s,cy+p.x*s+(p.y-cy)*c);}
function hinge(a:Pt,b:Pt,l:number,m:number,side:number){
 const dx=b.x-a.x,dy=b.y-a.y,d=Math.max(.001,Math.hypot(dx,dy));
 const e=sat(d,Math.abs(l-m)+.01,l+m-.01),along=(e*e+l*l-m*m)/(2*e),h=Math.sqrt(Math.max(0,l*l-along*along));
 return pt(a.x+(dx*along-dy*side*h)/d,a.y+(dy*along+dx*side*h)/d);
}
const xy=(p:Pt)=>p.x.toFixed(2)+' '+p.y.toFixed(2);
type Step=readonly [number,number,number];
/** Step positions in the SET, not on the character. Between heel-strikes a shoe has
 * exactly zero world-space motion. Entry and exit are composed on a lane below the
 * nearest wheel (935); every planted heel is at least 73 px downstage of that wheel. */
function foot(f:number,start:number,keys:Step[],z:number){
 let x=start;
 for(const [a,b,target] of keys){
  if(f<a)break;
  if(f<=b){
   const t=sat((f-a)/(b-a)),arc=Math.pow(Math.sin(Math.PI*t),1.25);
   return {x:mix(x,target,ease(t)),y:z-arc*(Math.abs(target-x)>100?42:19),z,arc,
    rock:20*Math.sin(Math.PI*t*2)*arc};
  }x=target;
 }
 return {x,y:z,z,arc:0,rock:0};
}
function observer(f:number,second:boolean){
 const z=second?1054:1016,k=second?.88:.835;
 const feet=second?[
  foot(f,2052,[[17,30,1810],[43,55,1560]],z-6),
  foot(f,2170,[[4,17,1930],[30,43,1675],[55,65,1618]],z+2)]:
 [foot(f,1852,[[6,18,1576],[30,42,1312],[53,60,1252]],z-6),
  foot(f,1993,[[-7,6,1715],[18,30,1444],[42,53,1192]],z+2)];
 const mid=(t:number)=>{
  // Estimate progress without transferring planted-foot eased easing to the thorax.
  // Midpoints at heel strike: cubic Hermite keeps forward velocity continuous.
  const key=second?[[4,2111],[17,1991],[30,1870],[43,1742.5],[55,1617.5],[65,1589]]:
   [[-7,1922.5],[6,1783.5],[18,1645.5],[30,1510],[42,1378],[53,1252],[60,1222]];
  if(t<=key[0][0])return key[0][1];if(t>=key[key.length-1][0])return key[key.length-1][1];
  const i=key.findIndex(v=>v[0]>=t)-1;
  const [a,v]=key[i],[b,w]=key[i+1],q=(t-a)/(b-a);
  const deriv=(j:number)=>j===0||j===key.length-1?0:(key[j+1][1]-key[j-1][1])/(key[j+1][0]-key[j-1][0]);
  return mix(v,w,ease(q))+(b-a)*q*(1-q)*((1-q)*deriv(i)-q*deriv(i+1));
 };
 const x=mid(f),active=sat((mid(f-1)-mid(f+1))/18),move=feet[0].arc+feet[1].arc;
 const settle=second?smooth(f,60,70):smooth(f,54,64);
 const lift=smooth(f,second?23:9,second?62:42);
 const lean=-3.8*active+1.5*settle, y=z+2-9*move+1.6*settle;
 const width=.72+.13*settle, swing=(feet[1].x-feet[0].x)/(k*1.58);
 const a=mix(sat(-swing*.27+3,-22,27),(second?18:43)+1.6*move,lift),e=mix(13+3*move,(second?143:108)-2*move,lift);
 const pose={armRechtsSchulter:a,armRechtsEllbogen:e,armLinksSchulter:sat(-swing*.30,-27,28)-4*settle,
  armLinksEllbogen:-12-7*move,kopfDrehung:-.63-.15*lift,kopfNeigung:-4+1.7*move+2.6*lift,blickX:-.96,blickY:.10+.14*lift,
  koerperNeigung:lean,augenOffen:.92,atem:.35,mundOffen:0,mundKurve:second?.03:.16};
 const gripAngle=mix(6,a+e-168,lift);
 const distal=rotate(pt(5,52),gripAngle),lens=rotate(pt(-(second?86:78)-4*Math.cos(a*D)-128*Math.sin(a*D)-(116+distal.y)*Math.sin((a+e)*D)-distal.x*Math.cos((a+e)*D),
  -538-4*Math.sin(a*D)+128*Math.cos(a*D)+(116+distal.y)*Math.cos((a+e)*D)-distal.x*Math.sin((a+e)*D)),lean,-340);
 return {x,y,k,width,feet,pose,move,lift,gripAngle,lx:x+lens.x*k*width,ly:y+lens.y*k,
   flash:smooth(f,second?58:40,second?62:44)};

}
type Obs=ReturnType<typeof observer>;
function Leg({hip,knee,ankle,near,second,footAngle=0,v1=false}:{hip:Pt;knee:Pt;ankle:Pt;near:boolean;second?:boolean;footAngle?:number;v1?:boolean}){
 const col=v1?(near?'#33374b':'#262b3c'):second?(near?'#3d4a66':'#303e55'):(near?'#4a5570':'#3b465b');
 const across=(a:Pt,b:Pt,w:number)=>{const d=Math.hypot(b.x-a.x,b.y-a.y)||1;return pt((b.y-a.y)*w/d,(a.x-b.x)*w/d);};
 const h=across(hip,knee,31),k1=across(hip,ankle,26),a=across(knee,ankle,21);
 const add=(p:Pt,q:Pt,s:number)=>xy(pt(p.x+s*q.x,p.y+s*q.y));
 return <g><path fill={col} d={'M'+add(hip,h,-1)+' L'+add(hip,h,1)+' Q'+add(knee,k1,1.08)+' '+add(knee,k1,1)+' L'+add(ankle,a,1)+' L'+add(ankle,a,-1)+' L'+add(knee,k1,-1)+'Z'}/>
 <path fill={v1?'#222637':'#23334a'} opacity=".34" d={'M'+add(knee,k1,-1)+'L'+add(knee,k1,.65)+'L'+add(pt(knee.x,knee.y+7),k1,-.60)+'Z'}/>
 <g transform={`translate(${ankle.x} ${ankle.y+20}) rotate(${footAngle} 0 -7)`}>
 <path fill={near?'#f2efe4':'#d6dbd6'} d="M-19 -34Q-28 -26 -44 -22L-51 -19Q-56 -17 -55 -8L-49 -1H26Q31 -2 31 -9L27 -27L17 -34Z"/>
 <path fill={near?'#b9c9cc':'#a8b7bd'} d="M-55 -10Q-28 -4 5 -7L31 -9L30 -2Q29 1 22 1H-43Q-53 1 -55 -4Z"/>
 </g></g>;
}
function WalkerShadow({o}:{o:Obs}){
 return <g fill="#283c4a">
 <ellipse cx={o.x+10} cy={o.feet[1].z+2} rx={93*o.k} ry={8*o.k} opacity=".23"/>
 {o.feet.map((p,i)=><ellipse key={i} cx={p.x-8} cy={p.z+1} rx={o.k*(39-15*p.arc)} ry={o.k*(4.7+1.5*p.arc)} opacity={.55-.42*p.arc}/>)}</g>;
}
/** Substitute the walk cycle only for the two original LEGS. A rectangular
 * "upper body" mask used to cut off hands as they crossed the jeans. */
function WalkerUpper({o,second}:{o:Obs;second:boolean}){
 const props={pose:o.pose,outfit:'bystander' as const,schief:second?.19:.26};
 const model=second?DanielFigur(props):DucFigur(props);
 const upper=Children.toArray(model.props.children).filter(el=>
   !(isValidElement<{transform?:string}>(el)&&el.type==='g'&&el.props.transform?.startsWith('scale('))
 ).map(el=>{
   if(!isValidElement<ComponentProps<typeof Arm>>(el)||el.type!==Arm)return el;
   const skin=el.props.haut,shadow=second?'#d27b5c':'#bf6443';
   if(el.props.seite===1)return cloneElement(el,{hand:<g>
     <path fill={skin} d="M-13 -2Q-10 -7 -1 -4L10 0Q15 6 15 13L18 26Q19 30 16 31Q12 32 10 27L8 21Q8 31 5 38Q3 42 0 39Q-2 42 -5 39Q-8 39 -9 36Q-12 37 -13 32L-17 19Q-20 8 -13 -2Z"/>
     <path fill={shadow} d="M-14 17Q-10 34 -7 34Q-3 37 0 35L0 39Q-5 43 -9 36Q-13 37 -14 30Z"/>
   </g>});
   return cloneElement(el,{kopfHand:undefined,hand:<g transform={`rotate(${o.gripAngle})`}>
     <path fill={skin} d="M-13 -4Q-4 -9 9 -3Q15 2 15 10L18 27Q16 38 7 38L-5 34Q-17 25 -17 13Z"/>
     <g transform="translate(-2 25) rotate(180)"><rect x="-14" y="-35" width="32" height="53" rx="5.6" fill="#192337"/>
     <path fill="#8399a2" d="M-10 -29H13V15H-10Z"/><path fill="#7893a0" d="M-10 -29H11L-8 14H-10Z"/>
     <rect x="-1" y="-32" width="7" height="1.7" rx=".8" fill="#697b86"/></g>
     <path fill={skin} d="M-16 5Q-13 -4 -10 -4Q-6 -5 -7 0L-9 10Q-9 18 -13 20Q-19 18 -16 5ZM11 0Q16 -3 19 1Q21 5 17 7L13 9Q20 5 21 11Q21 15 15 17Q20 16 20 20Q19 25 11 26L7 25Q5 21 10 18Q5 17 9 12Q4 10 10 6Q6 4 11 0Z"/>
     <path fill={shadow} d="M11 7Q16 4 18 5L13 9ZM10 15L19 12Q17 15 12 17Z"/>
   </g>});
 });
 return cloneElement(model,{},upper);
}
function ObserverBody({o,second}:{o:Obs;second:boolean}){
 const {x,y,k,width}=o;
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
 {o.feet.map((p,i)=>{
  const hip=pt((i===0?19:-22)*width,-332),ankle=pt((p.x-x)/k,(p.y-y)/k-20);
  const knee=hinge(hip,ankle,162,165,1);
  return <Leg key={i} hip={hip} knee={knee} ankle={ankle} near={i===1} second={second} footAngle={p.rock}/>;
 })}
 <path fill={second?'#3d4a66':'#4a5570'} d={`M${-66*width} -349H${68*width}L${56*width} -305L-4 -308L${-57*width} -305Z`}/>
 <g transform={`scale(${width} 1)`}><WalkerUpper o={o} second={second}/></g>
 </g>;
}
/** Two independently placed hands: the far palm arrives first, the near palm bears
 * the late weight. Wrists stay fixed to the door while the shoulders breathe.
 * Index and middle fingers overlap the metal first; the thumb and pinkie settle last. */
/** Door-side camera from parallel to the wall. The brushed panel terminates at the
 * leading edge of both hands. The narrow reveal catches light and contact shadow:
 * this makes the force against solid steel legible instead of reading as waving. */
function DoorProfile(){
 return <g>
 <rect x="-500" y="-400" width="2900" height="2100" fill="#637482"/>
 <path fill="#546777" d="M607 48L1800 -93V167L607 225Z M607 688L1800 566V778L607 872Z"/>
 <path fill="#4a6070" d="M607 716L1800 652V674L607 759Z"/>
 <path d="M980 68V704M1004 65V705" stroke="#516675" strokeWidth="8"/>
 <path fill="#3c5262" d="M-430 -345L592 -96L612 15V952L-430 1320Z"/>
 <path fill="#718694" d="M-350 -232L592 -8V927L-350 1112Z"/>
 <path fill="#536976" d="M-350 -204L581 0V912L-350 1096Z"/>
 <path fill="#5c7481" d="M-100 -65L583 83V290L-100 434Z"/>
 <path fill="#445c6a" d="M-133 778L583 728V908L-133 1072Z"/>
 <path fill="#94a7ae" d="M581 -6L591 -6V927L581 932Z"/>
 <path fill="#334b5a" d="M591 -16L608 -6V931L591 936Z"/>
 <path fill="#a2b0b4" d="M606 -6H610V930H606Z"/>
 <path fill="#334b59" d="M375 258L483 273V329L375 326Z"/>
 <text x="469" y="327" fill="#b9c9cf" fontFamily="Arial" fontSize="39" fontWeight="bold" transform="rotate(5 400 306)">04</text>
 </g>;
}
// A single hand silhouette for each camera. Actual fingertip/palm pads (left
// edge) touch the door, then roll off the heel. The relaxed hand curls en bloc;
// it is never two stick fingers spun about a disconnected wrist.
function Palm({w,far,press,angle,profile=false,release=0}:{w:Pt;far:boolean;press:number;angle:number;profile?:boolean;release?:number}){
 const skin=far?'#da9777':haut,shade=far?'#c1866b':'#cb8e72';
 const curl=ease(sat(release));
 const hand=profile?
 'M-7 6C-11 0 -12 -3 -12 -8L-11 -24C-11 -27 -10 -32 -8 -34Q-6 -36 -5 -33L-6 -21L-4 -33Q-2 -37 0 -34L-1 -22L1 -29Q3 -32 4 -29L3 -15L4 -11L6 -16Q9 -19 10 -16Q9 -11 8 -7L9 0L7 6Z':
 'M-8 7Q-12 0 -13 -8L-16 -23Q-17 -27 -14 -28Q-12 -29 -11 -25L-8 -17L-10 -30Q-10 -34 -7 -34Q-5 -34 -5 -31L-3 -19L-3 -34Q-2 -37 0 -36Q3 -36 2 -32L3 -19L6 -30Q8 -33 10 -31Q12 -30 11 -27L9 -11L14 -15Q18 -18 20 -15Q21 -12 17 -8L10 0L8 6Z';
 return <g transform={`translate(${w.x} ${w.y}) rotate(${profile?mix(far?-34:-49,0,press)+curl*44:angle}) scale(${profile?1:.94} ${1-.20*curl})`}>
   <path d={hand} fill={skin}/><path fill={shade} d={profile?
    'M-10 -15Q-10 -5 -7 -2L-3 3L-7 6Q-12 1 -12 -6Z':'M-12 -13Q-7 -4 -6 -3L-4 3L-8 5Q-12 0 -13 -8Z'}/>
   {press>.3&&<path d={profile?'M-8 -22L-7 -28M-4 -23L-3 -29':'M-7 -21L-6 -14M1 -23L2 -17M7 -20L6 -14'} stroke={shade} fill="none" strokeLinecap="round" strokeWidth="1.15" opacity={.65*press}/>}
 </g>;
}
const delta=(a:Pt,b:Pt)=>{const d=Math.hypot(b.x-a.x,b.y-a.y)||1;return pt((b.x-a.x)/d,(b.y-a.y)/d);};
const off=(p:Pt,t:Pt,n:number,v=0)=>pt(p.x+v*t.x+n*t.y,p.y+v*t.y-n*t.x);
function ArmAtDoor({a,w,far,press,angle,profile=false,release=0}:{a:Pt;w:Pt;far:boolean;press:number;angle:number;profile?:boolean;release?:number}){
 const b=hinge(a,w,far?78:89,far?88:98,-1);
 // Verkürzung in die Bildebene, der hintere Ellenbogen bleibt vor dem Stahl.
 if(far) b.x=mix(b.x,Math.max(647,b.x),smooth(press,.4,1));
 // Bei der Rückbewegung zeigt der Ellenbogen in die Tiefe.
 const fold=smooth(release,0,.8);
 b.x=mix(b.x,a.x+(far?-32:32),fold);
 b.y=mix(b.y,a.y+78,fold);
 const shirt=far?'#e7e5d2':'#fffbe1',skin=far?'#da9777':haut;
 const u=delta(a,b),v=delta(b,w),bis=delta(pt(0,0),pt(u.x+v.x,u.y+v.y));
 const cap=blend(a,b,.36),mid=blend(b,w,.48),bw=far?10.6:12.1,aw=far?13:14,ww=far?6.6:7.6,sw=far?15.7:17;
 const q=(p:Pt,t:Pt,n:number,d=0)=>xy(off(p,t,n,d));
 // The bent outline flows around the elbow and tapers into the heel of
 // the hand. Cubics keep tangents of the upper arm and forearm continuous.
 return <g>
  <path fill={skin} d={'M'+q(cap,u,aw,-5)+' Q'+q(b,u,bw+1,-28)+' '+q(b,u,bw,-11)+' Q'+q(b,u,bw,1)+' '+q(b,bis,bw)+' Q'+q(b,v,bw,2)+' '+q(b,v,bw+1.6,14)+' Q'+q(mid,v,bw+1,0)+' '+q(w,v,ww,3)+' L'+q(w,v,-ww,3)+' Q'+q(mid,v,-bw,8)+' '+q(b,v,-bw+.8,16)+' Q'+q(b,v,-bw,1)+' '+q(b,bis,-bw)+' Q'+q(b,u,-bw,1)+' '+q(b,u,-bw,-13)+' Q'+q(b,u,-bw,-32)+' '+q(cap,u,-aw,-6)+'Z'}/>

  <path fill={shirt} d={'M'+q(a,u,-sw)+' C'+q(a,u,-sw,-11)+' '+q(a,u,sw,-12)+' '+q(a,u,sw)+' Q'+q(cap,u,sw+1,-6)+' '+q(cap,u,sw+1)+' Q'+q(cap,u,0,-3)+' '+q(cap,u,-sw+1)+'Z'}/>
  <path fill={far?'#cfcebd':'#e6e3d1'} d={'M'+q(cap,u,-sw+1,-13)+' Q'+q(cap,u,-sw+5,-4)+' '+q(cap,u,sw*.57)+' Q'+q(cap,u,0,-1)+' '+q(cap,u,-sw+1)+'Z'}/>
  <Palm w={w} far={far} press={press} angle={angle} profile={profile} release={release}/></g>;
}
function creature(cf:number,wf:number,profile:boolean){
 const rise=smooth(cf,1,39),advance=smooth(cf,1,43),settle=smooth(cf,41,59),sink=smooth(cf,69,105);
 // The first lamp catches his eye; the second draws the shoulders off the steel.
 const jolt=smooth(wf,40,44)-smooth(wf,44,52),turn=.36*smooth(wf,43,54)+.64*smooth(wf,57,79);
 const near=smooth(cf,23,48),far=smooth(cf,11,38);
 const breathe=Math.sin(cf*.107+wf*.12)*1.5;
 const x=1051-295*advance-2.7*settle+3.1*jolt+14*turn,y=1201-300*rise+3*settle+4*turn;
 const tilt=15-20*rise-3*settle+3*sink+1.6*jolt+6.6*turn;
 const at=(px:number,py:number)=>{const a=rotate(pt(px,py),tilt,-259);return pt(x+a.x,y+a.y);};
 const shoulderF=at(-54,-427+breathe),shoulderN=at(31,-423+breathe);
 // End reach is inside both link lengths. During the stumble a constrained wrist
 // progresses only as far as the shoulder permits, which prevents rubber-limb pops.
 const cap=(a:Pt,b:Pt,max:number)=>{const d=Math.hypot(b.x-a.x,b.y-a.y);return d<=max?b:blend(a,b,max/d);};
 const wf0=at(-105,-310),wn0=at(-48,-290);
 const farR=smooth(wf,12,42),nearR=smooth(cf,91,107);
 const farW=cap(shoulderF,blend(blend(wf0,pt(622,392),far),at(-53+13*turn,-321-14*turn),farR),164);
 const nearW=cap(shoulderN,blend(blend(wn0,pt(622,515),near),at(-19+12*turn,-343-18*turn),nearR),185);
 nearW.y+=6.8*Math.sin(nearR*Math.PI);farW.y+=8.5*Math.sin(farR*Math.PI);
 return {x,y,tilt,at,rise,sink,turn,jolt,breathe,far,near,farR,nearR,shoulderF,shoulderN,farW,nearW,settle};
}
function Creature({v,cf,wf,mouth,profile,sideFace,groundInFrame}:{v:ReturnType<typeof creature>;cf:number;wf:number;mouth:number;profile:boolean;sideFace:boolean;groundInFrame:boolean}){
 const {x,y,tilt,rise,sink,turn,jolt,breathe,far,near}=v;
 const blink=(smooth(cf,42,45)-smooth(cf,46,51))+(smooth(wf,41,43)-smooth(wf,43,48));
 const secondWord=smooth(cf,44,51)-smooth(cf,59,68),lastWord=smooth(cf,74,81)-smooth(cf,88,99);
 const head=pt(-20-10*rise-3*v.settle+14*turn,-523+25*(1-rise)+7*sink+breathe-2*jolt-2.1*secondWord+3.0*lastWord+2*turn);
 const pose:Partial<Pose>={kopfDrehung:-.62-.38*rise+1.86*turn,blickX:-.78+1.69*smooth(wf,37,52),blickY:-.05-.12*rise+1.10*sink-.98*smooth(wf,37,44),
  augenOffen:.91-.16*sink+.1*turn-.77*blink,brauenWinkel:.55+.36*v.settle,
  brauenHoehe:.25+.19*v.settle+.18*jolt,mundKurve:-.20-.38*sink,mundOffen:mouth*.84,mundBreite:.89-.19*lastWord-.14*(smooth(cf,22,26)-smooth(cf,31,37))};
 const legs=[foot(cf,1012,[[2,19,862],[32,46,724]],910),foot(cf+wf,1157,[[15,34,788],[164,179,804]],915)];
 const sleeveAngle=-18+9*turn,torso=`translate(${x} ${y}) rotate(${tilt} 0 -259)`;
 return <g>
 {groundInFrame&&<ellipse cx={mix(1070,758,rise)} cy={915} rx="73" ry="7" fill="#243948" opacity=".28"/>}
 {legs.map((p,i)=>{
  const ankle=pt(p.x,p.y-18+(1-rise)*(i===0?32:27)),hip=v.at(i===0?-19:19,-260);
  const k0=hinge(hip,ankle,135,141,1),k=blend(i===0?pt(956,861):pt(1090,848),k0,smooth(cf,0,37));
  k.y=Math.min(k.y,ankle.y-27);
  return <Leg key={i} hip={hip} ankle={ankle} knee={k} near={i===1} v1 footAngle={p.rock}/>;
 })}
 <ArmAtDoor a={v.shoulderF} w={v.farW} far press={far*(1-v.farR)} profile={profile} release={v.farR} angle={mix(mix(60,-11,far),133,v.farR)}/>
 <g transform={torso}>
 <g transform={`translate(0 ${breathe})`}>
 <path fill="#fffbe1" d="M-45 -449Q-30 -452 -18 -445L-1 -447Q19 -444 38 -434Q49 -429 48 -414L42 -371L37 -333L46 -266Q24 -254 -18 -256L-51 -260L-46 -322L-62 -394Q-70 -424 -62 -437Z"/>
 <path fill="#dedcca" d="M-62 -414Q-54 -383 -44 -366L-39 -324L-39 -270Q-8 -260 30 -262Q0 -252 -51 -260L-46 -322L-60 -389Z"/>
 <path fill={haut} d="M-46 -486L-14 -479Q-17 -461 -5 -447Q-25 -432 -48 -445Q-41 -457 -46 -486Z"/>
 <path fill="#c87c60" d="M-46 -481L-15 -478L-15 -469Q-27 -456 -43 -458Z"/>
 <path fill="#dedcca" d="M-50 -446Q-30 -430 -5 -446Q-16 -428 -39 -435Q-48 -437 -50 -446Z"/>
 <text x="-35" y="-394" fontSize="16" fill="#363951" fontFamily="Arial" fontWeight="bold" transform="rotate(-4 -2 -394)">V-1</text>
 </g>
 <g transform={`translate(${head.x} ${head.y}) rotate(${-2-3*rise+8*sink+4*jolt-4.8*turn}) scale(${(sideFace?.515:.54)+.025*turn} .56)`}>
 <ErijonKopf licht locke={.7-3*Math.sin(cf*.14)*(1-v.settle)} pose={{...pose,augenOffen:Math.max(.05,pose.augenOffen??1)}}/>
 </g></g>
 <ArmAtDoor a={v.shoulderN} w={v.nearW} far={false} press={near*(1-v.nearR)} profile={profile} release={v.nearR} angle={mix(mix(70,sleeveAngle,near),138,v.nearR)}/>
 </g>;
}
export function NextShots({durations,mouthOpen,frameOverride}:Props={}){
 const timeline=useCurrentFrame(),f=frameOverride??timeline;
 const dn=Math.max(1,durations?.[0]??72),wn=Math.max(1,durations?.[1]??72),wide=f>=dn,local=wide?f-dn:f;
 const cf=wide?107:107*local/Math.max(1,dn-1),wf=wide?79*local/Math.max(1,wn-1):0;
 const profile=!wide,sideFace=wide||profile;
 const v=creature(cf,wf,profile),people=wide?[observer(wf,false),observer(wf,true)]:[];
 const reveal=smooth(wf,1,48),push=smooth(cf,24,89);
 const zoom=wide?1.115-.13*reveal:2.35+1.04*push;
 const cx=wide?852+109*reveal:mix(v.x-55,713,smooth(cf,5,45));
 const cy=wide?573-8*reveal:mix(v.y-458-106*(1-v.rise),437,smooth(cf,17,45))+5*v.sink;
 const dx=wide?1.9*Math.sin(wf*.129):.66*Math.sin(cf*.094),dy=wide?1.42*Math.cos(wf*.147):.56*Math.cos(cf*.077);
 const mouth=wide?0:sat(mouthOpen?.('S2-02',local)??0);
 return <svg width="1920" height="1080" viewBox={`${cx-960/zoom+dx} ${cy-540/zoom+dy} ${1920/zoom} ${1080/zoom}`}>
 {profile?<DoorProfile/>:<><Alley/><Door open={0}/></>}
 <defs><clipPath id="s2door-metal"><rect x="438" y="64" width="505" height="782"/></clipPath>
 <g id="s2-door-actor"><Creature v={v} cf={cf} wf={wf} mouth={mouth} profile={profile} sideFace={sideFace} groundInFrame={wide||cy+540/zoom+dy>=918}/></g>
 <filter id="s2-shadow-pigment" colorInterpolationFilters="sRGB"><feColorMatrix type="matrix" values="0 0 0 0 .11 0 0 0 0 .17 0 0 0 0 .22 0 0 0 1 0"/></filter></defs>
 <g clipPath="url(#s2door-metal)" opacity={profile?0:.13+.09*v.far}><use href="#s2-door-actor" transform="translate(6 7)" filter="url(#s2-shadow-pigment)"/></g>
 {people.map((o,i)=><g key={i}><WalkerShadow o={o}/>
 <path d={`M${o.lx} ${o.ly}L610 323Q591 429 630 527Z`} fill="#eaffff" opacity={o.flash*(i===0?.054:.029)}/></g>)}
 {profile&&[v.farW,v.nearW].map((w,i)=>{
  const contact=(i===0?v.far:v.near)*(1-(i===0?v.farR:v.nearR));
  return contact>.02&&w.x<625?<g key={i} opacity={contact*.37} transform={`translate(${w.x-2.6} ${w.y+2})`}>
  <path d="M-8 7Q-16 1 -14 -12L-11 -29Q-9 -34 -6 -31L-8 -14L-4 -29Q-3 -33 0 -29L-2 -12L5 -12L5 0Z" fill="#334853"/></g>:null;
 })}

 <use href="#s2-door-actor"/>
 {wide&&<ellipse cx={v.x-17} cy="400" rx="98" ry="155" fill="url(#lampLight)" opacity={.24*smooth(wf,37,45)}/>}
 <defs><radialGradient id="lampLight"><stop stopColor="#ecffff"/><stop offset="1" stopColor="#ecffff" stopOpacity="0"/></radialGradient></defs>
 {people.map((o,i)=><g key={i}><ObserverBody o={o} second={i===1}/>
 <circle cx={o.lx} cy={o.ly} r="9" opacity={.18*o.flash} fill="#e5ffff"/><circle cx={o.lx} cy={o.ly} r="3" opacity={o.flash} fill="#fff"/></g>)}
 </svg>;
}
