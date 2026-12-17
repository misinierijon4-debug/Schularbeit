import React,{Children,cloneElement,isValidElement} from 'react';
import {useCurrentFrame} from 'remotion';
import {Alley,Door} from './Root';
import {LiveChat} from './LiveChat';
import {ErijonFigur,ErijonKopf,haut} from './figuren/stilB/erijon';
import {DucFigur,ducTag} from './figuren/stilB/duc';
import {DanielFigur} from './figuren/stilB/daniel';
import type {Pose} from './figuren/typen';

// The six cuts play in this order. Timing overrides are full 24fps shot durations.
// The mouth function receives shot-local frames, including any leading silence.
export const MIDDLE_SHOT_DURATIONS=[252,99,214,70,72,29] as const;
export const MIDDLE_SHOT_DIALOGUE=[
 ['S2-03','S2-04'],['S2-05'],['S2-06','S2-07'],[],['S2-08'],[]
] as const;
export type MiddleShotProps={
 durations?:readonly number[];
 mouthOpen?:(id:string,shotFrame:number)=>number;
 frameOverride?:number;
};
const clamp=(n:number)=>Math.max(0,Math.min(1,n));
const s=(n:number,a:number,b:number)=>{const t=clamp((n-a)/(b-a));return t*t*(3-2*t);};
const windowed=(n:number,a:number,b:number,c:number,d:number)=>s(n,a,b)-s(n,c,d);
const lerp=(a:number,b:number,t:number)=>a+(b-a)*t;
const rad=(n:number)=>n*Math.PI/180;
// Wrist targets in the bind space of the scene-one Erijon rig. Solve a real
// elbow (outwards, rather than both arms flapping open on matched curves).
// The hand offsets are defined at the wrist, independently from the finger fan.
type XY={x:number,y:number};
const xy=(x:number,y:number):XY=>({x,y});
const between=(a:XY,b:XY,t:number)=>xy(lerp(a.x,b.x,t),lerp(a.y,b.y,t));
const plus=(a:XY,b:XY)=>xy(a.x+b.x,a.y+b.y);
const deg=(a:number)=>a*180/Math.PI;
const safeAcos=(x:number)=>Math.acos(Math.max(-1,Math.min(1,x)));
function angles(dx:number,dy:number,upper:number,lower:number,elbowOut=1){
 const l=Math.hypot(4,upper),dist=Math.max(Math.abs(l-lower)+.1,Math.min(l+lower-.1,Math.hypot(dx,dy)));
 const target=Math.atan2(dx,dy);
 const a=target+elbowOut*safeAcos((l*l+dist*dist-lower*lower)/(2*l*dist));
 const b=target-elbowOut*safeAcos((lower*lower+dist*dist-l*l)/(2*lower*dist));
 const shoulder=deg(a)-deg(Math.atan2(4,upper));
 return {shoulder,elbow:deg(b)-shoulder};
}
function wrists(near:XY,far:XY,palm=0,depth=0):Partial<Pose>{
 const r=angles(-far.x-85,far.y+536,130-51*.35,115+12*.35-55*depth+palm);
 const l=angles(near.x-85,near.y+536,130-73*.35,115+12*.35-55*depth+palm);
 return {armRechtsSchulter:r.shoulder,armRechtsEllbogen:r.elbow,armLinksSchulter:l.shoulder,armLinksEllbogen:l.elbow};
}
// A blink takes four to five frames regardless of the duration of a recording.
function lids(f:number,at:number){return windowed(f,at,at+1.6,at+2.2,at+5.0);}
function settle(f:number,start:number,scale:number){const n=Math.max(0,f-start);return n===0?0:scale*Math.sin(n*.84)*Math.exp(-n*.42);}
const dim='#141d29';
const rec='#e63946';
const size=[1920,1080];
type Shot={f:number,n:number,t:number,mouth:MiddleShotProps['mouthOpen']};
type VProps={x?:number,y?:number,k?:number,pose?:Partial<Pose>,knie?:number,spread?:number,depth?:number,crouch?:number};
function V({x=760,y=907,k=.8,pose={},knie=0,spread=.26,depth=0,crouch}:VProps){
 const body=ErijonFigur({licht:true,knie,nah:.35,spreizung:spread,
 pose:{kopfDrehung:.55,kopfNeigung:-3,blickX:.80,blickY:-.15,augenOffen:.96,brauenWinkel:.55,
      brauenHoehe:.3,mundKurve:-.33,mundBreite:.93,mundOffen:0,atem:.47,armRechtsSchulter:25,
      armRechtsEllbogen:133,armLinksSchulter:26,armLinksEllbogen:134,...pose}});
 // The offer reaches slightly towards camera. Shorten the projected forearm
 // instead of pushing its elbow out to the side just to meet the prop.
 const reproject=(c:React.ReactNode):React.ReactNode=>{
   if(!isValidElement<{masse?:{unterarm:number};children?:React.ReactNode}>(c))return c;
   if(c.props.masse)return cloneElement(c,{masse:{...c.props.masse,unterarm:c.props.masse.unterarm-55*depth}});
   return c.props.children?cloneElement(c,undefined,Children.map(c.props.children,reproject)):c;
 };
 if(crouch!==undefined){
  const upper=Children.toArray(body.props.children).slice(2),dx=-19*crouch,dy=139*crouch;
  return <g transform={`translate(${x} ${y}) scale(${k})`}>
  <CrouchLeg far hip={xy(-27+dx,-331+dy)} knee={xy(-39-82*crouch,-165+128*crouch)} ankle={xy(-51-49*crouch,-29)}/>
  <CrouchLeg hip={xy(28+dx,-331+dy)} knee={xy(40+59*crouch,-176+45*crouch)} ankle={xy(41+14*crouch,-29)}/>
  <g transform={`translate(${dx} ${dy})`}>{upper}</g></g>;
 }
 return <g transform={`translate(${x} ${y}) scale(${k})`}>{depth?reproject(body):body}</g>;
}
function Stage(){return <><Alley/><Door open={0}/></>;}
function Shadow({x,y,rx=120}:{x:number,y:number,rx?:number}){
return <ellipse cx={x} cy={y+2} rx={rx} ry={9} fill="#253646" opacity=".35"/>;
}
// Isolate the bystander's grip from his borrowed phone after the exact release
// frame. The canonical hook-free body factory and complete head/arm rigs stay
// identical, including the free hand. No edits to the reference asset required.
type Feet={left:XY;right:XY};
type Person={x:number,y:number,k:number,pose:Partial<Pose>,feet?:Feet,noPhone?:boolean,openPalm?:boolean,mirror?:boolean};
function PlantedLeg({side,foot,who}:{side:number,foot:XY,who:'daniel'|'duc'}){
 // Cuff and shoe stay welded to the independently placed ankle. The hip
 // translates between feet; the trouser silhouette bends at the knee.
 const h=xy(35*side,-345),a=xy(foot.x,foot.y-23),dx=a.x-h.x,dy=a.y-h.y,d=Math.hypot(dx,dy);
 const bend=Math.max(0,Math.min(49,Math.sqrt(Math.max(0,164*164-d*d/4))));
 const knee=xy((h.x+a.x)/2-bend*dy/d,(h.y+a.y)/2+bend*dx/d);
 const base=who==='daniel'?'#3d4a66':'#343b50',shade=who==='daniel'?'#334059':'#293143';
 return <g><path fill={side<0?shade:base} d={`M${h.x-33} ${h.y-6} L${h.x+33} ${h.y-6} Q${knee.x+27} ${knee.y-15} ${knee.x+24} ${knee.y+3} L${a.x+20} ${a.y+2} L${a.x-21} ${a.y+2} L${knee.x-27} ${knee.y+7} Q${knee.x-28} ${knee.y-6} ${h.x-33} ${h.y-6}Z`}/>
 <path fill={shade} d={`M${knee.x-25} ${knee.y-3}l35 5-27 4z`}/>
 <g transform={`translate(${foot.x} ${foot.y})`}><path d="M-21 -31H20Q25 -19 38 -13Q44 -9 42 -2H-33Q-41 -4 -39 -12Z" fill="#efe9dc"/><path d="M-39 -8Q-29 -4 -18 -6H42V0H-37Z" fill="#b9c4c9"/></g></g>;
}
function PersonBody({who,x,y,k,pose,feet,noPhone,openPalm,mirror}:Person&{who:'daniel'|'duc'}){
 const body=who==='daniel'?DanielFigur({outfit:'bystander',pose,lachen:0,schief:.16}):DucFigur({outfit:'bystander',pose,schief:.23});
 const all=Children.toArray(body.props.children);
 const upper=all.slice(2).map(c=>{
  if(!isValidElement<{kopfHand?:React.ReactNode;hand?:React.ReactNode;seite?:number}>(c))return c;
  if(c.props.seite!==-1&&c.props.seite!==1)return c;
  const skin=who==='duc'?ducTag.haut:'#f2b08a',shade=who==='duc'?'#bd784b':'#c8876c';
  const hasDevice=!!c.props.kopfHand&&!noPhone;
  const relaxed=<g><path fill={skin} d="M-15 -12Q-5 -16 13 -10L16 2L17 14L21 23Q22 28 18 29Q15 30 12 26L9 21L11 38Q11 43 7 44Q4 44 3 39L0 28L1 44Q1 49 -3 49Q-6 49 -7 45L-9 29L-9 42Q-10 46 -13 45Q-17 45 -16 38L-17 22L-19 30Q-20 34 -23 33Q-26 32 -24 27L-20 5Z"/><path d="M-13 12Q-8 9 -3 12M-12 17l6 -1" stroke={shade} fill="none" strokeWidth="1.6" strokeLinecap="round"/></g>;
  if(hasDevice)return cloneElement(c,{hand:<path fill={skin} d="M-17 -12Q-5 -18 13 -12L16 7L13 22Q7 38 -7 34Q-17 33 -20 20L-20 1Z"/>,
    kopfHand:<g transform="translate(0 103) rotate(180)">
    <Phone back/><path d="M8 -19q6 -7 10 -3q4 5 -1 12l-3 6q-3 4 -7 2q-4 -1 -2 -5zm7 20q4 -3 6 0q1 3 -2 6l-4 3q-5 0 -4 -4z" fill={skin}/></g>});
  if(openPalm&&c.props.seite===1){
   const tilt=(pose.armLinksSchulter??0)+(pose.armLinksEllbogen??0)-(pose.koerperNeigung??0);
   return cloneElement(c,{kopfHand:undefined,hand:<g transform={`rotate(${tilt})`}>
    <path d="M-13 6Q-15 -4 -6 -11L3 -20L8 -34Q10 -38 14 -37Q17 -36 16 -31L14 -23L20 -40Q22 -44 25 -42Q28 -40 26 -36L23 -25L30 -38Q32 -42 35 -40Q38 -38 35 -34L28 -20L34 -26Q38 -30 40 -27Q42 -24 38 -20L28 -7L23 3L12 12L17 10Q23 6 26 10Q28 14 23 19L10 22Q2 24 -7 17Z" fill={skin}/>
    <path d="M6 4Q13 -1 16 -8M-5 9q1 -6 6 -8" fill="none" stroke={shade} strokeWidth="1.8" strokeLinecap="round"/></g>});
  }return cloneElement(c,{kopfHand:undefined,hand:relaxed});
 });
 const feetLocal=(v:XY)=>xy((v.x-x)/k,(v.y-y)/k);
 return <g transform={`translate(${x} ${y}) scale(${k})`}>{feet?<><PlantedLeg who={who} side={-1} foot={feetLocal(feet.left)}/><PlantedLeg who={who} side={1} foot={feetLocal(feet.right)}/>{<g transform={mirror?'scale(-1 1)':undefined}>{cloneElement(body,undefined,upper)}</g>}</>:cloneElement(body,undefined,[...all.slice(0,2),...upper])}</g>;
}
function Daniel(p:Person){return <PersonBody who="daniel" {...p}/>;}
function Duc(p:Person){return <PersonBody who="duc" {...p}/>;}
function Phone({detail=false,back=false}:{detail?:boolean,back?:boolean}){
 if(back)return <g><rect x="-16" y="-29" width="32" height="58" rx="6" fill="#19222e"/>
 <rect x="-14" y="-27" width="27" height="53" rx="4" fill="#435364"/>
 <rect x="-12" y="-24" width="12" height="17" rx="4" fill="#283344"/>
 <circle cx="-7.7" cy="-19.3" r="3.1" fill="#101825"/><circle cx="-7.1" cy="-20" r="1" fill="#b4c9d0"/>
 <circle cx="-7.7" cy="-11.7" r="2.7" fill="#131b27"/><circle cx="-2.5" cy="-17.4" r="1.3" fill="#e1e4d7"/>
 <path d="M7 25h3q2 0 2 -3V1Z" fill="#657584"/></g>;
 return <g>
 <rect x="-16" y="-29" width="32" height="58" rx="6" fill="#141824"/>
 <rect x="-12" y="-24" width="24" height="44" rx="3" fill="#fff9e8"/>
 {detail&&<><path d="M-12 -21Q-12 -24 -9 -24H9Q12 -24 12 -21V19H-12Z" fill="#8597a4"/>
 <path d="M-12 -1L5 -24H11L-12 9Z" fill="#a9b7bf"/><rect x="-6" y="-23" width="12" height="2.4" rx="1.2" fill="#263546"/>
 <circle cx="0" cy="25" r="1.2" fill="#546070"/></>}
 </g>;
}
// Wide coordinates remain fixed relative to the metal door throughout the sequence.
// The portrait framing can recompose but it never flips the established eyeline.
function CameraView({cx,cy,w,h=1080,angle=0,children}:{cx:number,cy:number,w:number,h?:number,angle?:number,children:React.ReactNode}){
 const z=1920/w;
 return <g transform={`translate(960 ${h/2}) scale(${z}) rotate(${angle}) translate(${-cx} ${-cy})`}>{children}</g>;
}
function Portrait({shot,repeat}:{shot:Shot,repeat:boolean}){
 const {f,n,t}=shot;
 const hf=repeat?f-Math.max(0,Math.min(f-Math.round(n*.253),Math.round(n*.073)))*(1-s(t,.33,.79)):f;
 const ht=hf/Math.max(1,n-1);
 const grin=repeat?.58*(1-s(ht,.15,.65)):0;
 const blink=windowed(ht,.22,.233,.238,.26)+windowed(ht,.79,.804,.808,.827);
 const bob=Math.sin(hf*.111)*2.6+Math.sin(hf*.057)*3;
 const desire=repeat?s(ht,.46,.90):s(ht,.09,.57);
 const cx=(repeat?767:769)+5*desire+Math.sin(hf*.091)*2.3+Math.sin(hf*.043)*3.8;
 const cy=(repeat?406:507)-(repeat?4:43)*desire+bob;
 const height=(repeat?260:566)-(repeat?13:205)*desire;
 const angle=(repeat?-2.4:3.1-2.1*desire)+Math.sin(hf*.048)*1.2+Math.sin(hf*.105)*.4;

 const search=repeat?0:windowed(ht,.305,.382,.457,.575), recoil=repeat?0:windowed(ht,.61,.644,.685,.803);
 const breath=.5+.46*Math.sin(hf*.085-.7), leanIn=windowed(ht,.06,.33,.42,.67);
 const stageSmile=repeat?1-s(ht,.28,.62):0, hide=repeat?s(ht,.48,.85):s(ht,.66,.92);
 // One palm opens as if to greet someone; the other is already taking cover.
 const raccord=repeat?0:1-s(f,9,24);
 const near=plus(between(xy(59-11*raccord,-341-106*raccord),xy(79,-475),repeat?.46:leanIn),xy(6*breath+20*recoil,-18*recoil+6*hide));
 const far=between(xy(-64,-378+38*raccord),xy(-18,-475),.24+.48*hide+.23*search);
 const left=670,top=24,pw=580,ph=pw*16/9;
 const sec=Math.floor((repeat?12:0)+f/24);
 const stamp=`00:${String(sec).padStart(2,'0')}`;
 // Soft grip bob animates the captured picture independently of the phone UI.
 return <><rect width="1920" height="1080" fill={dim}/>
 <path d="M0 0H655V1080H0Z" fill="#17222f"/><path d="M1265 0H1920V1080H1265Z" fill="#141e29"/>
 <g transform={`translate(${left} ${top})`}>
 <g><g transform={`translate(${pw/2} ${ph/2}) scale(${ph/height}) rotate(${angle}) translate(${-cx} ${-cy})`}><Door open={0}/>
 <V x={760-5*recoil} knie={3+9*hide} spread={.14+.41*leanIn-.12*hide} pose={{
  ...wrists(near,far),kopfNeigung:-4-6*raccord+5*leanIn+6*search-6*recoil-4*hide+1.2*breath,
  kopfDrehung:.58+.26*raccord+.22*s(ht,.11,.36)-.36*search-.12*hide,blickX:.79+.14*raccord+.14*s(ht,.41,.45)-.61*search-.57*hide,
  blickY:-.14+.79*search+.83*hide,augenOffen:.82+.16*desire-.77*blink-.20*recoil,
  brauenWinkel:.55+.30*hide,brauenHoehe:.27+.22*search+.12*recoil,
  mundKurve:repeat?-.28+.76*grin-.37*hide:-.39-.2*hide,mundBreite:.87+.16*stageSmile,
  mundOffen:repeat?.035+.08*hide:.02+.07*search-.02*recoil,
  atem:breath,koerperNeigung:-1.6+2.3*leanIn-3.1*recoil-1.6*hide}}/></g>
 </g>
 {/* Matte placed above the live feed. Keeping the camera crop as four opaque
     gates avoids offscreen clip intersections in Chromium and CPU renders. */}
 <rect x={-left} y={-top} width={left} height="1080" fill="#17222f"/>
 <rect x={pw} y={-top} width={1920-left-pw} height="1080" fill="#141e29"/>
 <rect x="0" y={-top} width={pw} height={top} fill={dim}/>
 <rect x="0" y={ph} width={pw} height={1080-ph-top} fill={dim}/>
 <g fontFamily="Arial, sans-serif" fontWeight="bold" fill="white">
 <rect x="24" y="24" width="103" height="40" rx="10" fill={rec}/><circle cx="46" cy="44" r="5.5" fill="#fff"/>
 <text x="58" y="52" fontSize="24">LIVE</text>
 <rect x="138" y="24" width="109" height="40" rx="10" fill="#161e29" opacity=".85"/>
 <path d="M154 44q12-14 24 0q-12 14-24 0" fill="none" stroke="white" strokeWidth="2.3"/><circle cx="166" cy="44" r="3.5"/>
 <text x="187" y="52" fontSize="22">{(repeat?131:86)+Math.floor(t*(repeat?23:45))}</text>
 <text x="553" y="51" textAnchor="end" fontFamily="monospace" fontSize="20">{stamp}</text>
 {!repeat&&<g transform={`translate(${pw*.5+14*Math.sin(f*.07)} ${262-21*desire})`} opacity={.63*windowed(t,.19,.22,.32,.37)}>
   <path d="M-64 -33V-52H-45M45 -52H64V-33M-64 33V52H-45M45 52H64V33" fill="none" stroke="white" strokeWidth="2"/>
 </g>}
 <path d="M21 117V92H48M532 92H559V117M21 919V945H48M532 945H559V919" fill="none" stroke="white" strokeWidth="3" opacity=".7"/>
 <rect x="25" y={ph-65} width="120" height="37" rx="18" fill="#161e29" opacity=".80"/>
 <circle cx="44" cy={ph-46} r="5" fill={rec} opacity={.55+.45*(Math.sin(f*.13)>0?1:0)}/><text x="59" y={ph-38} fontSize="21">REC</text>
 {repeat&&<g opacity={windowed(t,.27,.31,.58,.65)}><rect x="194" y="106" width="192" height="42" rx="21" fill="#1e2a36"/><text textAnchor="middle" x="290" y="134" fontSize="20">✓  CLIP SAVED</text></g>}
 <LiveChat repeat={repeat} t={t}/>
 </g></g></>;
}
function HumanCloseUp({f,t,mouth}:Shot){
 const focus=s(t,.015,.17),copy=s(t,.19,.43),hope=windowed(t,.42,.61,.76,.95),sink=s(t,.77,.99);
 const blink=lids(f,4)+.74*lids(f,Math.max(20,Math.round((f/Math.max(.0001,t))*.81)));
 const soft=(a:number,b:number,c:number)=>windowed(t,a,b,b,c);
 const lips=clamp(mouth?mouth('S2-05',f):.58*soft(.16,.22,.29)+.61*soft(.30,.34,.41)+.46*soft(.48,.50,.54)+.55*soft(.56,.58,.65)+.53*soft(.72,.78,.85));
 const catchBreath=windowed(t,.34,.43,.50,.59),ask=windowed(t,.55,.72,.82,.96);
 return <><CameraView cx={765-3*copy+4*sink} cy={390-4*hope+6*sink} w={343-46*hope-18*sink}>
 {/* Nur der sichtbare Türbereich. Die weit entfernten Kanten verursachen
     in Resvg bei dieser Vergrößerung ungültige Rastergrenzen. */}
 <rect x="540" y="255" width="430" height="280" fill="#586e7c"/>
 <g transform="translate(438 64)">
  <rect x="426" y="388" width="52" height="124" rx="8" fill="#283d4b"/>
  <rect x="350" y="405" width="114" height="22" rx="6" fill="#8da1aa"/>
  <path d="M354 410H454L460 414H352Z" fill="#c1cdd0"/>
 </g><V knie={2+5*sink} spread={.15+.22*ask} pose={{
   ...wrists(xy(70+16*ask,-435-40*ask),xy(-40+9*sink,-388-31*sink)),
   kopfNeigung:-7+4.8*focus-2.7*catchBreath+5*ask-4.1*sink,kopfDrehung:.52+.31*focus-.10*sink,
   blickX:.86-.52*windowed(t,.18,.21,.27,.325)+.09*ask-.16*sink,blickY:-.22+.33*catchBreath+.20*sink,
   augenOffen:.57-.48*blink+.39*copy+.15*ask-.18*sink,brauenHoehe:.34+.35*ask+.15*sink,
   brauenWinkel:.41+.25*focus+.21*sink,mundKurve:-.36+1.08*copy-.94*sink,
   mundBreite:.81+.27*copy-.08*ask-.36*windowed(f,28,33,43,50)-.18*windowed(f,84,88,91,95),mundOffen:lips*(1-.41*windowed(f,85,87,89,92)),koerperNeigung:-2.7+3.1*hope-.8*sink,
   atem:.35+.27*Math.sin(f*.085)+.31*catchBreath}}/>
 </CameraView>
 <defs><radialGradient id="dazzle"><stop stopColor="#faffff" stopOpacity=".43"/><stop offset="1" stopColor="#ccfaff" stopOpacity="0"/></radialGradient></defs>
 <g fill="url(#dazzle)" opacity={.9-.38*focus+.09*ask}>
 <ellipse cx="1875" cy="210" rx="760" ry="665"/><ellipse cx="1820" cy="625" rx="545" ry="510"/></g>
 <g fill="#e2eef4" opacity={.065+.022*focus}><path d="M1920 82L1404 710L1920 369Z"/><path d="M1920 315L1637 868L1920 523Z"/></g></>;

}
const ducBase:Partial<Pose>={armRechtsSchulter:38,armRechtsEllbogen:108,armLinksSchulter:7,armLinksEllbogen:6,
 kopfDrehung:-.63,blickX:-.92,blickY:0,mundKurve:.27,augenOffen:.93,brauenWinkel:-.2,atem:.32};
function intrusion(t:number){
 const inch=s(t,.01,.352),pull=s(t,.464,.716),shock=windowed(t,.396,.47,.525,.69),look=s(t,.523,.792);
 const front=s(t,.018,.245),frontBack=s(t,.65,.90),rear=s(t,.48,.72);
 const pose={armRechtsSchulter:52+52*inch-62*pull+6*shock,armRechtsEllbogen:102-50*inch+13*pull+17*shock,
 armLinksSchulter:6+29*shock+17*pull,armLinksEllbogen:-16-39*shock-26*pull,
 koerperNeigung:-4-9*inch+15*pull+7*shock,kopfNeigung:-2-3*inch+12*shock+10*look,
 kopfDrehung:-.69+.18*shock,blickX:-.95+.34*look,blickY:-.10+.99*look,augenOffen:.82+.26*shock-.13*look,
 mundOffen:.07+.43*shock+.1*look,mundKurve:.22-.59*shock-.47*look,atem:.46};
 const feet={left:xy(1114-81*front+118*frontBack,941-17*Math.sin(Math.PI*front)-23*Math.sin(Math.PI*frontBack)),
 right:xy(1235+63*rear,937-27*Math.sin(Math.PI*rear))};
 return {pose,x:1178-90*inch+116*pull,y:936+7*inch-13*shock+4*pull,k:.91,feet};
}
function heldPhone(t:number){
 const {x,y,k,pose}=intrusion(t); const a=rad(pose.armRechtsSchulter), ab=rad(pose.armRechtsSchulter+pose.armRechtsEllbogen);
 const lx=-(86+4*Math.cos(a)+128*Math.sin(a)+103*Math.sin(ab));
 const ly=-538-4*Math.sin(a)+128*Math.cos(a)+103*Math.cos(ab);
 const theta=rad(pose.koerperNeigung),offy=ly+340;
 return {x:x+k*(lx*Math.cos(theta)-offy*Math.sin(theta)),y:y+k*(-340+lx*Math.sin(theta)+offy*Math.cos(theta)),
  a:180+pose.armRechtsSchulter+pose.armRechtsEllbogen+pose.koerperNeigung,k};
}
const RELEASE=.485, IMPACT=.795;
function fall(t:number){
 const h=heldPhone(RELEASE),dt=clamp((t-RELEASE)/(IMPACT-RELEASE)),bounce=clamp((t-IMPACT)/.13),settle=s(t,.89,.965);
 return {x:h.x+54*dt+8*bounce,y:h.y+(935-h.y)*dt*dt-21*Math.sin(bounce*Math.PI),
  a:lerp(h.a,450,dt)+16*Math.sin(Math.PI*bounce)-2*settle,k:h.k};
}
function Drop({f,t}:Shot){
 const d=intrusion(t),jolt=windowed(t,.358,.405,.43,.565),after=s(t,.458,.715),follow=s(t,.495,.875);
 const phone=fall(t), glance=s(t,.425,.608), duck=s(t,.68,.99), prepare=windowed(t,.23,.356,.366,.46);
 const near=plus(between(xy(119,-362),xy(90,-561),jolt),xy(8*after,62*duck));
 const far=between(xy(-71,-418),xy(-55,-493),.80*jolt+.23*after);
 return <CameraView cx={946-26*follow+settle(f,Math.round((f/Math.max(.0001,t))*.795),6)}
  cy={470+418*follow} w={970-311*follow} angle={.15+.24*Math.sin(f*.085)-.73*jolt}>
 <Stage/><g transform={`translate(${fall(1).x} 935) scale(.73) translate(-927 -908)`}><PavementMarks/></g><Shadow x={753} y={910}/><Shadow x={(d.feet.left.x+d.feet.right.x)/2} y={941}/>
 <Duc x={1380} y={898} k={.81} pose={{...ducBase,kopfNeigung:-3+7*glance,blickY:.7*glance,
 armLinksSchulter:7-6*glance,armLinksEllbogen:-7-17*glance,atem:.48+.17*Math.sin(f*.08)}}/>
 <V x={760-6*jolt} crouch={duck} knie={3+10*prepare+22*jolt} spread={.17+.63*jolt-.08*duck}
 pose={{...wrists(near,far),kopfNeigung:-3+4*prepare-16*jolt+19*duck,kopfDrehung:.76-.39*jolt-.16*duck,
  koerperNeigung:-1.6+1.5*prepare-8*jolt+39*duck,augenOffen:.86-.59*jolt+.14*after-.1*duck,
  blickX:.96-.31*jolt-.31*duck,blickY:-.28+1.16*glance,brauenWinkel:.71+.12*duck,
  brauenHoehe:.43+.29*jolt,mundOffen:.018+.21*jolt+.065*duck,mundKurve:-.17-.38*after,atem:.33+.26*after}}/>
 <Daniel {...d} noPhone={t>=RELEASE}/>
 {t>=RELEASE&&<><ellipse cx={phone.x} cy="938" rx={12+16*follow} ry="3.3" fill="#253646" opacity=".45"/>
 <g transform={`translate(${phone.x} ${phone.y}) rotate(${phone.a-90}) scale(${phone.k*.59})`}><BorrowedPhone slope={8+14*(1-s(t,.59,.79))} gleam={.27}/></g></>}
 </CameraView>;
}
// 2.09 is not a POV shot. A single continuous pickup at curb height goes from
// V-1's planted knee to the expression he looks for on the owner's face.
// Film the back of the owner as foreground; V-1 and the phone stay in the same space.
const inkSkin='#c8876a',backSkin='#d39779',backShade='#b77961';
function swivel(p:XY,theta:number):XY{
 const cs=Math.cos(rad(theta)),sn=Math.sin(rad(theta));return xy(p.x*cs-p.y*sn,p.x*sn+p.y*cs);
}
// Draw on both sides of the actual shoulder/elbow/wrist centreline. Round
// joins overlap by construction (not rectangular strips terminating at a wrist).
function fleshy(a:XY,b:XY,r0:number,r1:number,c:string){
 const dx=b.x-a.x,dy=b.y-a.y,d=Math.max(.01,Math.hypot(dx,dy)),u=-dy/d,v=dx/d;
 const pt=(t:number,r:number)=>`${a.x+dx*t+u*r},${a.y+dy*t+v*r}`;
 return <path fill={c} d={`M${pt(0,r0)}Q${pt(.37,r0*1.1)} ${pt(.60,lerp(r0,r1,.45))}T${pt(1,r1)}L${pt(1,-r1)}Q${pt(.66,-r1*.98)} ${pt(.46,-lerp(r0,r1,.47))}T${pt(0,-r0)}Z`}/>;
}
function armJoint(a:XY,b:XY,l1:number,l2:number){
 const dx=b.x-a.x,dy=b.y-a.y,d=Math.max(1,Math.hypot(dx,dy)),reach=Math.min(l1+l2-.1,Math.max(Math.abs(l1-l2)+.1,d));
 const along=(l1*l1-l2*l2+reach*reach)/(2*reach),up=Math.sqrt(Math.max(0,l1*l1-along*along));
 return xy(a.x+dx/d*along-dy/d*up,a.y+dy/d*along+dx/d*up);
}
function KindArm({a,w,far=false}:{a:XY,w:XY,far?:boolean}){
 const e=armJoint(a,w,far?142:136,far?149:131),skin=far?backSkin:haut;
 // Beim Lösen stützt sich die hintere Hand links ab.
 if(far) e.x=lerp(e.x,a.x-59,1-s(w.x-a.x,-8,90));
 const sleeve=between(a,e,.43),seam=between(a,e,.40),shade=far?backShade:inkSkin;
 return <g>{fleshy(a,e,24,17,skin)}<circle cx={e.x} cy={e.y} r="17" fill={skin}/>
 {fleshy(e,w,17,10,skin)}<circle cx={w.x} cy={w.y} r="10" fill={skin}/>
 {fleshy(between(e,w,.12),between(e,w,.56),2.3,.55,shade)}
 {fleshy(a,sleeve,31,27,far?'#e7e4cd':'#fffbe1')}<circle cx={a.x} cy={a.y} r="30.6" fill={far?'#e7e4cd':'#fffbe1'}/>
 {fleshy(seam,sleeve,27.2,27.2,far?'#d3d4c2':'#edead3')}</g>;
}
function CrouchLeg({hip,knee,ankle,far=false}:{hip:XY,knee:XY,ankle:XY,far?:boolean}){
 const trouser=far?'#2a3044':'#394158',fold=far?'#20283a':'#2b3348';
 return <g>{fleshy(hip,knee,46,34,trouser)}<circle cx={knee.x} cy={knee.y} r="33.8" fill={trouser}/>
 {fleshy(knee,ankle,33,23,trouser)}
 <path d={`M${knee.x+16} ${knee.y-6}q-19 6 -40 0q18 14 32 13z`} fill={fold}/>
 <g transform={`translate(${ankle.x} ${ankle.y})`}><path d="M-23 -10L13 -12L27 -2Q34 7 55 10Q66 12 67 21Q66 27 48 28L-25 24Q-30 20 -29 12Z" fill={far?'#e0e0d1':'#fffbed'}/><path d="M-29 17Q-5 21 20 21L66 18Q71 28 48 29L-28 25Z" fill="#9aafb5"/><path d="M6 -5L18 -2L31 7L24 9Z" fill="#d2d7cd"/></g></g>;
}
// Back palm receives the long edge. The pads drawn last curl around the near
// bezel. The other hand pinches one *short* edge between thumb and fingers.
export function BorrowedPhone({slope,gleam}:{slope:number,gleam:number}){
 return <g>
 <path d={`M-49 ${-slope+2}L34 ${-slope-5}Q40 ${-slope-6} 43 ${-slope-2}L55 ${slope-2}Q58 ${slope+5} 49 ${slope+7}L-36 ${slope+13}Q-42 ${slope+14} -45 ${slope+9}L-55 ${-slope+9}Q-57 ${-slope+4} -49 ${-slope+2}Z`} fill="#171c29"/>
 <path d={`M-49 ${-slope+1}L35 ${-slope-6}Q40 ${-slope-6} 43 ${-slope-1}L55 ${slope-3}Q56 ${slope} 50 ${slope+2}L-37 ${slope+9}Q-41 ${slope+9} -43 ${slope+6}L-54 ${-slope+7}Q-56 ${-slope+3} -49 ${-slope+1}Z`} fill="#323c4b"/>
 <path d={`M-47 ${-slope+4}L33 ${-slope-2}L48 ${slope-1}L-37 ${slope+5}Z`} fill="#93aaba"/>
 <path d={`M-33 ${-slope+3}L-12 ${-slope+1}L-30 ${slope+5}L-37 ${slope+5}L-43 ${slope-2}Z`} fill="#c6d6d7" opacity={.5+.22*gleam}/>
 <path d={`M35 ${-slope+3}l4 4`} stroke="#1b2532" strokeWidth="2.8" strokeLinecap="round"/>
 </g>;
}
export function HelpingPalm({far=false,front=false,grip=1}:{far?:boolean,front?:boolean,grip?:number}){
 const skin=far?backSkin:haut,shade=far?backShade:inkSkin;
 if(far)return front?<g transform={`translate(0 ${4*(1-grip)})`} opacity={grip}>
  <path d="M39 -18q-3 -5 -1 -9q2 -5 5 -3q3 1 4 6l1 5q-3 5 -9 1zm10 -2q-1 -8 3 -12q3 -3 5 -1q3 2 3 7l-1 5q-3 4 -10 1zm11 -1q1 -6 4 -8q4 -3 6 0q3 5 -2 9q-5 2 -8 -1z" fill={skin}/></g>
 :<g><path fill={skin} d="M-13 -6Q-3 -12 8 -14L18 -18Q24 -21 27 -26L30 -34Q33 -40 37 -37Q41 -34 39 -27L35 -18L56 -24Q64 -29 69 -26Q73 -21 65 -15L47 -4Q34 3 28 6Q16 10 5 10L-12 9Z"/>
 <path fill={shade} d="M-10 7Q5 8 18 2L38 -2Q25 9 14 11L-11 10Z"/></g>;
 if(front)return <g transform={`rotate(${-12*(1-grip)} 13 -4)`}>
 <path d="M-5 -7Q7 -14 28 -12L39 -8L48 -6Q54 -5 53 -1Q52 4 44 3L30 1L21 5L3 7Q-5 5 -5 -7Z" fill={skin}/>
 <path d="M42 -5Q49 -5 51 -2Q48 1 43 -1Z" fill="#edb797"/>
 <path d="M11 5Q14 2 16 -1" stroke={shade} strokeWidth="1.7" fill="none" strokeLinecap="round"/></g>;
 return <g><path fill={skin} d="M-12 -7Q-4 -11 4 -13Q14 -17 22 -17L37 -16Q45 -15 45 -11Q46 -8 41 -7L34 -7Q43 -6 47 -4Q52 0 47 3Q44 5 38 3Q45 7 41 10Q37 12 30 9L18 10Q9 12 -1 9L-13 9Z"/>
 <path d="M-7 7Q3 10 12 8L24 5Q16 12 6 12Z" fill={shade}/></g>;
}
function PavementMarks(){return <>
 <path d="M430 922L845 883L1040 877L840 888L563 922ZM560 982L970 944L1130 938L797 970Z" fill="#758b98" opacity=".8"/>
 <path d="M876 933L964 929L1003 930L933 934ZM972 964L1087 953L1140 953L1014 966Z" fill="#9bb0b7" opacity=".62"/>
 <path d="M973 999l73 -44 30 -9 -27 13 -59 40zM1061 949l37 -27 14 -3 -20 11z" fill="#3c5060"/>
</>;}
function Offering({t,f,actorOnly=false,hit=0,stagger=0,pressure=0}:Shot&{actorOnly?:boolean,hit?:number,stagger?:number,pressure?:number}){
 const reach=s(t,.01,.215),pinch=s(t,.185,.27),lift=s(t,.30,.68),present=s(t,.59,.87);
 const release=s(.34*hit+.66*stagger,.15,1),support=s(t,.28,.59)*(1-release),steady=s(t,.77,.94),listen=windowed(t,.74,.773,.806,.90);
 const hips=xy(580+109*lift+12*present-43*hit-85*stagger,778-48*lift-8*present+2*listen+18*hit+39*stagger);
 const torso=42+4*reach-31*lift-6*present+1.4*listen-17*hit-11*stagger;
 const W=(x:number,y:number)=>plus(hips,swivel(xy(x,y),torso));
 const nearS=W(73,-182),farS=W(-50,-191),head=W(3,-335);
 const phone=xy(927-24*lift+48*present-85*hit-128*stagger,908-253*lift-66*present+4*listen+1.3*Math.sin(f*.18)*steady-15*hit+38*stagger);
 const bearing=-2-10*lift+4*present-4*hit-16*stagger,slope=7+9*lift,deviceScale=.79;
 const gripPt=(p:XY)=>plus(phone,swivel(xy(p.x*deviceScale,p.y*deviceScale),bearing));
 const nearW=plus(gripPt(xy(-62,4)),xy(-101*(1-reach),-80*(1-reach)));
 const farW=between(xy(692+6*reach,796+5*reach),gripPt(xy(-36,slope+24)),s(t,.28,.59));
 // Freie Hand löst sich zur Seite. Unterarm und Hand bleiben hinter dem Rumpf.
 farW.x=lerp(farW.x,422,release);
 farW.y=lerp(farW.y,749,release)+16*Math.sin(Math.PI*release);
 const farAngle=34*(1-support)+bearing*support+109*release;
 const nearAngle=bearing+31*(1-reach);
 const elbowNear=armJoint(nearS,nearW,136,131);
 const greach=s(t,.05,.22),eyes=s(t,.45,.65),flinch=s(t,.72,.82);
 const cam=s(t,.30,.705),w=660+314*cam;
 const foreground=s(t,.36,.78);
 const actor=<>
 <CrouchLeg hip={W(-29,-28)} knee={xy(498+43*lift-21*stagger,905+3*lift)} ankle={xy(432,897)} far/>
 <CrouchLeg hip={W(30,-23)} knee={xy(712+65*lift-74*stagger,780-21*lift+35*stagger)} ankle={xy(642+56*lift-13*stagger,905)}/>
 <KindArm a={farS} w={farW} far/>
 <g transform={`translate(${farW.x} ${farW.y}) rotate(${farAngle}) scale(${deviceScale})`}><HelpingPalm far grip={support}/></g>
 <g transform={`translate(${hips.x} ${hips.y}) rotate(${torso})`}>
  <path d="M-73 -18L-76 -149Q-81 -208 -65 -212L-24 -227Q1 -215 25 -225L63 -212Q78 -206 79 -176L65 -80L69 -9Q6 1 -73 -7Z" fill="#fffbe1"/>
  <path d="M-69 -172Q-66 -104 -44 -50L-45 -19L34 -8Q-21 -2 -73 -7L-77 -134Z" fill="#dadbc9"/>
  <path d="M49 -69q-24 13 -29 22q19 -8 31 -12zM-42 -26q22 0 45 12q-23 -5 -49 -4z" fill="#ece9d2"/>
  <path d="M-24 -272L24 -273L31 -223Q9 -196 -28 -217Z" fill={haut}/>
  <path d="M-25 -267L23 -269L25 -249Q15 -233 -13 -224Z" fill={inkSkin}/>
  <path d="M-28 -227Q-2 -207 31 -227Q17 -196 -9 -205Q-22 -209 -28 -218Z" fill="#dddcca"/>
  <text x="-5" y="-160" transform="rotate(-4 -5 -160)" fontFamily="Arial,sans-serif" fill="#39394e" fontWeight="bold" fontSize="18">V-1</text>
 </g>
 {/* Both parts of the shoulder are below the head. Front arm overlaps its shirt seam. */}
 <KindArm a={nearS} w={nearW}/>
 <g transform={`translate(${head.x} ${head.y}) rotate(${16+5*greach-22*eyes+3*listen-13*hit+5*stagger}) scale(.72 .79)`}><ErijonKopf licht locke={.18} pose={{
 kopfDrehung:.94,blickX:.39+.56*eyes-.17*listen,blickY:1.55-.99*eyes-.88*flinch,
 augenOffen:.82+.13*eyes-.75*lids(f,Math.round((f/Math.max(.0001,t))*.50))-.11*listen-.69*pressure,
 brauenHoehe:.25+.28*eyes+.13*listen,brauenWinkel:.42+.32*flinch,
 mundKurve:-.20+.40*windowed(t,.49,.63,.77,.89)-.32*flinch,mundBreite:.89,mundOffen:.015+.055*eyes+.035*listen+.19*hit}}/></g>

 <g transform={`translate(${nearW.x} ${nearW.y}) rotate(${nearAngle}) scale(${deviceScale})`}><HelpingPalm grip={pinch}/></g>
 <g transform={`translate(${phone.x} ${phone.y}) rotate(${bearing}) scale(${deviceScale})`}><BorrowedPhone slope={slope} gleam={Math.sin(Math.PI*lift)}/></g>
 <g transform={`translate(${farW.x} ${farW.y}) rotate(${farAngle}) scale(${deviceScale})`}><HelpingPalm far front grip={support*(1-s(release,0,.14))}/></g>
 <g transform={`translate(${nearW.x} ${nearW.y}) rotate(${nearAngle}) scale(${deviceScale})`}><HelpingPalm front grip={pinch}/></g>
 {/* A small sleeve compression sits at the bend, never over the phone. */}
 <path d={`M${elbowNear.x-8} ${elbowNear.y+7}q8 4 13 0`} fill="none" stroke={inkSkin} strokeWidth="1.4"/>
 </>;
 if(actorOnly)return actor;
 return <><CameraView cx={826-17*cam+1.8*Math.sin(f*.071)} cy={797-343*cam-40*windowed(t,.32,.49,.59,.72)+2*Math.sin(f*.07)} w={w} angle={.45-.67*cam}>
 <Stage/>
 {/* Wet concrete and a displaced edge reflection locate the contact point. */}
 <PavementMarks/>
 <ellipse cx="626" cy="930" rx="182" ry="12" fill="#273c4d" opacity=".59"/>
 <ellipse cx={phone.x+3} cy={921-2*lift} rx={56+17*lift} ry={4+3*lift} fill="#253a48" opacity={.63-.48*lift}/>
 {actor}
 </CameraView>
 {/* Reverse over Daniel's shoulder. Near silhouette, same maroon jacket and cap
     as 2.08. His recoil gives the offered object a little more negative space. */}
 <g transform={`translate(${103*steady-45*foreground} ${157*(1-foreground)+9*listen})`}>
 <path d="M1780 -95Q1768 0 1779 76L1788 177Q1807 234 1822 302L2084 465L2120 -95Z" fill="#b87b62"/>
 <path d="M1818 -45Q1792 37 1801 97Q1825 131 1818 178L1825 188Q1844 156 1854 120L1874 -45Z" fill="#775448"/>
 <path d="M1720 -50Q1724 -8 1787 9L1848 32L2010 5V-54Z" fill="#222b3b"/>
 <path d="M1843 158Q1810 169 1781 235Q1760 289 1788 356L1646 464Q1605 511 1603 588L1593 831L1477 1145H2100V309Z" fill="#743631"/>
 <path d="M1854 199Q1839 224 1820 270Q1802 311 1827 359L1687 486Q1651 526 1653 622L1644 849L1565 1120H2100V398Z" fill="#91453d"/>
 <path d="M1820 247Q1811 293 1842 328L1940 406Q1839 366 1794 345Q1781 302 1820 247Z" fill="#63332f"/>
 <path d="M1685 513Q1654 595 1659 685L1668 790Q1635 694 1650 625Z" fill="#7f3b35"/>
 </g></>;
}
// Local <-> world transforms make the attacking hand meet V-1's shirt and the
// phone remain in V-1's hands *through* the collision, even across a new edit.
function rotated(p:XY,a:number,pivot:number):XY{
 const sn=Math.sin(rad(a)),cs=Math.cos(rad(a));return xy(p.x*cs-(p.y-pivot)*sn,pivot+p.x*sn+(p.y-pivot)*cs);
}
function Shove({t,f,n}:Shot){
 const load=s(t,0,.24),drive=s(t,.25,.51),press=windowed(t,.48,.56,.67,.835);
 const hit=s(t,.535,.76),stagger=s(t,.72,1),retract=s(t,.68,.99),reach=windowed(t,.23,.50,.70,.97);
 // The camera is now past Daniel's shoulder. Same actor, exact same two-hand
 // landscape presentation as the previous frame until Duc makes contact.
 const hips=xy(701-43*hit-85*stagger,722+18*hit+39*stagger);
 const torso=9-17*hit-11*stagger;
 const chest=plus(hips,swivel(xy(73,-180),torso));
 const dx=1154+10*load-96*drive+31*retract,dy=943+4*load-4*drive+3*retract,dk=.84;
 const dLean=1-3*load+11*drive-12*retract;
 const wp=plus(chest,xy(4,4));
 const target=rotated(xy((dx-wp.x)/dk,(wp.y-dy)/dk),-dLean,-340);
 const mark=between(xy(127,-443-26*load),target,reach),pushPose=angles(mark.x-78,mark.y+538,128,116,-1);
 const feet={left:xy(1079-62*s(t,.05,.38),943-21*Math.sin(Math.PI*s(t,.05,.38))),right:xy(1193,943)};
 return <CameraView cx={985-93*stagger+settle(f,Math.round((n-1)*.54),11)} cy={505+59*stagger}
 w={1120-14*load+27*stagger} angle={.56+settle(f,Math.round((n-1)*.54),1.25)-.51*stagger}>
 <Stage/><Shadow x={(feet.left.x+feet.right.x)/2} y={943}/><Shadow x={1352} y={914}/>
 <Daniel x={1352} y={914} k={.81} noPhone pose={{...ducBase,armRechtsSchulter:18+23*hit,armRechtsEllbogen:47+16*stagger,
   armLinksSchulter:7-6*hit,armLinksEllbogen:-8,kopfNeigung:6-4*drive+7*stagger,blickY:.23+.41*stagger,
   mundOffen:.08+.13*hit,mundKurve:-.28,augenOffen:.92-.62*press}}/>
 <Offering t={1} f={82+f} n={83} mouth={undefined} actorOnly hit={hit} stagger={stagger} pressure={press}/>
 <Duc x={dx} y={dy} k={dk} feet={feet} mirror openPalm pose={{...ducBase,koerperNeigung:dLean,kopfNeigung:5-4*load+4*drive-3*retract,
   kopfDrehung:.82,blickX:.99,blickY:.20+.24*stagger,brauenWinkel:-.44,mundKurve:-.25,
   armRechtsSchulter:25+2*load+12*drive-8*retract,armRechtsEllbogen:120+4*load-8*drive,
   armLinksSchulter:pushPose.shoulder,armLinksEllbogen:pushPose.elbow,augenOffen:.93-.25*press}}/>
 </CameraView>;
}
export function MiddleShots({durations=MIDDLE_SHOT_DURATIONS,mouthOpen,frameOverride}:MiddleShotProps){
 const renderFrame=useCurrentFrame(),absolute=frameOverride??renderFrame;
 const ds=MIDDLE_SHOT_DURATIONS.map((d,i)=>Math.max(1,Math.round(durations[i]??d)));
 let f=absolute,i=0;while(i<ds.length-1&&f>=ds[i]){f-=ds[i];i++;}
 f=Math.max(0,Math.min(ds[i]-1,f));const shot:Shot={f,n:ds[i],t:f/Math.max(1,ds[i]-1),mouth:mouthOpen};
 return <svg xmlns="http://www.w3.org/2000/svg" width={size[0]} height={size[1]} viewBox="0 0 1920 1080" overflow="hidden" style={{display:'block',background:dim}}>
 {i===0?<Portrait shot={shot} repeat={false}/>:i===1?<HumanCloseUp {...shot}/>:i===2?<Portrait shot={shot} repeat/>:i===3?<Drop {...shot}/>:i===4?<Offering {...shot}/>:<Shove {...shot}/>}
 </svg>;
}
