import {NightBook,NightLab} from "./NightLab";
import {benMimik, type BenPose} from "./figuren/Ben";
import {lewisMimik, type LewisPose} from "./figuren/Lewis";
import type {Pose} from "./figuren/typen";
import type {ShotProps} from "./ShotProps";
import {BenA,LewisA,DucA,V1A,bound,cue,ease,lerp,puff,ramp,wink,type Vec,type Held} from "./PartAPlayers";

const TIME=(f:number,d:number)=>bound(f/Math.max(1,d-1));
const beats=(f:number,n:number,p:number[],offset=0)=>wink(f,...p.map(x=>Math.round(x*(n-1))+offset));
const bw=(t:number,a:number,b:number,c:number,d:number)=>ramp(t,a,b)-ramp(t,c,d);
function lips(props:ShotProps,id:string,amplitude:number,w:number):Partial<Pose>{
 const env=(f:number)=>bound(props.mouthOpen(id,f)||0);
 const amp=env(props.frame),previous=env(props.frame-1),next=env(props.frame+1);
 // The recording, never an idle sine wave, opens the jaw. Changing openness
 // and the neighbouring envelope narrow some stressed/round vowels.
 return {mundOffen:amp*amplitude,mundBreite:bound(w-.12*(1-amp)*Math.max(previous,next)+.06*(next-previous),.66,1.12)};
}
const cold=(f:number,n:number):Partial<Pose>=>({
 blickX:.86,blickY:.02,augenOffen:.84*beats(f,n,[.28,.79]),brauenHoehe:-.21,brauenWinkel:-.25,
 mundKurve:-.20,mundBreite:.90,kopfDrehung:.53,kopfNeigung:.6,koerperNeigung:.18,
 atem:.22+.065*Math.sin((f+33)/28),armLinksSchulter:3.4,armLinksEllbogen:-8.5,armRechtsSchulter:7.5,armRechtsEllbogen:-17
});
const alarmVictor=(f:number):BenPose=>({...benMimik.erschrocken,
   kopfNeigung:-4,kopfDrehung:-.84,blickX:-.97,blickY:.06,augenOffen:1.04,
   brauenWinkel:.55,braueLinksHoehe:.72,braueRechtsHoehe:.42,irisSkala:.94,
   mundKurve:-.27,mundOffen:.06,atem:puff(f,16,19),
   koerperNeigung:1.5,armLinksSchulter:12,armLinksEllbogen:-52,armRechtsSchulter:8,armRechtsEllbogen:-21});
const alarmLewis=(f:number):LewisPose=>({...lewisMimik.angst,
   blickX:-.93,blickY:.04,kopfDrehung:-.68,kopfNeigung:-5,koerperNeigung:-2.7,
   augenOffen:1.05,brauenHoehe:.53,brauenWinkel:.41,mundOffen:.05,mundBreite:.83,
   atem:puff(f,8,21),armRechtsSchulter:3,armRechtsEllbogen:-64,armLinksSchulter:9,armLinksEllbogen:-84});
const alarmDuc=(f:number):Partial<Pose>=>({
  blickX:.95,blickY:-.04,augenOffen:1.13,brauenHoehe:.56,brauenWinkel:.25,mundKurve:-.24,mundOffen:.07,
  atem:puff(f,22,17),kopfNeigung:-3.5,koerperNeigung:-1.6,armRechtsSchulter:13,armRechtsEllbogen:-28,armLinksSchulter:9,armLinksEllbogen:-17});
type Pass=[number,number,number,number];
function plant(p:number,start:number,passes:Pass[]):Vec{
 let x=start,h=0;
 for(const [a,b,target,lift] of passes){
  if(p<a)break;
  if(p>=b){x=target;h=0;continue;}
  const phase=ease((p-a)/(b-a));
  h=-lift*Math.sin(Math.PI*phase);
  x=lerp(x,target,phase);break;
 }
 return {x,y:h};
}
function pair(left:Vec,right:Vec,baseline:number,s:number,lead=1){
 const x=(left.x+right.x)/2;
 const rise=.10*Math.max(-left.y,-right.y);
 return {x,y:baseline-rise,feet:{left:{x:(left.x-x)/s,y:(left.y+rise)/s},right:{x:(right.x-x)/s,y:(right.y+rise)/s},lead}};
}
// The edge-of-light over-shoulders below are deliberately silhouettes; they
// never cover the speaking face or introduce a second copy of either actor.
function NearShoulder({who}:{who:"v1"|"victor"}){
 if(who==="victor")return <g>
  <path d="M1920 190Q1897 211 1891 260Q1870 332 1901 385L1872 420L1851 467Q1838 500 1813 526Q1766 544 1689 572Q1645 592 1626 638L1564 1080H1920Z" fill="#060d1b"/>
  <path d="M1869 451Q1849 495 1815 524L1774 545L1819 539L1782 586Q1817 559 1842 546L1866 489Z" fill="#142235"/>
  <path d="M1687 575Q1651 598 1635 644" fill="none" stroke="#1b3043" strokeWidth="3" opacity=".8"/>
 </g>;
 return <g>
  <path d="M0 246Q27 261 39 294Q65 310 61 345Q75 367 65 382Q73 393 57 410Q59 425 45 434L41 460Q49 478 76 493L110 512Q152 529 170 575L230 1080H0Z" fill="#060c19"/>
  <path d="M44 459Q52 475 77 487L112 504Q147 521 161 548L173 592Q149 547 111 525L71 508L40 485Z" fill="#263949"/>
  <path d="M9 323Q38 307 57 329Q54 314 40 310Q22 303 9 311Z" fill="#172539"/>
 </g>;
}
function ProofTitle({frame,frames}:ShotProps){
 const text="FOUR WEEKS LATER",f=frame*72/frames;
 const keys=[5,7,9,13,16,19,21,24,27,29,32,35,38,42,45,48];
 const n=keys.filter(k=>f>=k).length,unit=34.94;
 const x=960-(text.length*unit)/2;
 return <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
  <path fill="#030507" d="M0 0H1920V1080H0Z"/>
  <text x={x} y="553" fill="#f3f5ef" fontFamily="DejaVu Sans Mono,monospace" fontSize="58" fontWeight="400" style={{whiteSpace:"pre"}}>{text.slice(0,n)}</text>
  {(f<49||Math.floor((f-49)/10)%2===0)&&<path d={`M${x+n*unit+4} 563h25v4h-25Z`} fill="#dce8df"/>}
 </svg>;
}
function OpeningRoom(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n);
 const left=plant(t,1219,[[.045,.14,1271,16],[.28,.363,1304,14],[.57,.64,1254,14],[.824,.914,1247,3]]);
 const right=plant(t,1293,[[.154,.26,1350,17],[.389,.466,1376,11],[.481,.554,1330,14],[.695,.81,1311,8]]);
 const dir=t<.473?1:-1;
 const gait=pair(left,right,927+27*(1-ramp(t,.55,.92)),.72,dir);
 const read=cue(t,[0,1],[.14,1],[.20,.69],[.30,.10],[.57,.06],[.63,.88],[.73,1],[.82,.7],[.87,.55],[1,.55]);
 const doc:Held={kind:"contract",x:-7+9*read,y:-412-31*read,angle:-9+5*read};
 const asstLook=ramp(t,.72,.765)-.27*ramp(t,.88,.92);
 const typing=.5+.5*Math.sin(.53*f)*Math.cos(.16*f);
 const ans=props.activeLine==="S4-02";
 const walkSwing=(right.y-left.y)*.65;
 const people=<>
  <LewisA yaw={-.20-.14*asstLook} pose={{...lewisMimik.neutral,...lips(props,"S4-02",.62,.92),
    koerperNeigung:-4+1.6*asstLook,atem:puff(f,9,18),augenOffen:(.82+.15*asstLook)*beats(f,n,[.12,.46,.74,.92]),
    kopfNeigung:-5.5+5*asstLook,kopfDrehung:-.45-.20*asstLook,blickX:-.55-.33*asstLook,blickY:.93-.77*asstLook,
    brauenHoehe:-.14+.27*asstLook,brauenWinkel:.04,mundKurve:ans?.06:-.04,
    armLinksSchulter:13.9+2.3*typing,armLinksEllbogen:-52-7.5*typing,
    armRechtsSchulter:7+1.4*typing,armRechtsEllbogen:-68+(ans?2:6)*Math.sin(f*.36)}}/>
  <DucA yaw={.23-.13*read} held={doc} schief={.21*(1-read)} pose={{
    ...lips(props,"S4-01",.57,1.02),blickX:.2+.76*(1-read),blickY:.92*read+.03,atem:puff(f,20,20),
    kopfNeigung:7*read-2,koerperNeigung:1.2+.65*(1-read),
    brauenHoehe:-.13+.48*bw(t,.10,.15,.22,.29),brauenWinkel:-.18,augenOffen:(.74+.22*(1-read))*beats(f,n,[.085,.30,.68,.91]),
    mundKurve:.12-.28*bw(t,.47,.54,.69,.74)}}/>
  <BenA {...gait} yaw={.50-.91*ramp(t,.425,.508)} pose={{...benMimik.selbstbewusst,
    augenOffen:.82*beats(f,n,[.11,.45,.60,.84]),blickX:cue(t,[0,-.8],[.44,-.8],[.451,.7],[.70,.7],[.724,.91],[.92,.91],[.94,.1]),
    blickY:.12+.40*bw(t,.29,.34,.45,.49),kopfDrehung:cue(t,[0,-.58],[.42,-.58],[.51,.47],[.70,.55],[1,.16]),
    kopfNeigung:1.4-3*bw(t,.23,.33,.41,.47),koerperNeigung:1.5*dir+.15*walkSwing,
    atem:puff(f,2,18),armLinksSchulter:8+.53*walkSwing,armLinksEllbogen:-19-.31*walkSwing,
    armRechtsSchulter:10-.62*walkSwing,armRechtsEllbogen:-27+.35*walkSwing,
    mundKurve:.30,gruebchen:true}}/>
 </>;
 const move=ramp(t,.12,.91);
 return <NightLab x={960+9*move} y={540-11*move} zoom={1+.027*move} display="ALL SECTORS STABLE">{people}</NightLab>;
}
function Smug(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n);
 // Mirror the paired lapel tugs in 1.01, with the right hand three frames late.
 const z=(v:number)=>bw(v,.04,.17,.22,.34)+.70*bw(v,.36,.45,.52,.67);
 const left=z(t),right=z(TIME(f-3,n));
 const chin=ramp(t,.42,.70);
 return <NightLab x={1234} y={392-3*chin} zoom={2.55+.035*chin} display="ALL SECTORS STABLE">
  <BenA yaw={-.10} grip={.8+.2*left} pose={{...benMimik.arrogant,...lips(props,"S4-03",.60,.96),
    atem:puff(f,9,22),kopfDrehung:-.28+.18*chin,kopfNeigung:3.6-5.0*chin,
    blickX:-.29-.38*ramp(t,.20,.236),blickY:.69-.72*ramp(t,.28,.333),augenOffen:(.77+.11*chin)*beats(f,n,[.36]),
    mundKurve:.51-.23*bw(t,.18,.27,.54,.68),mundAsymmetrie:.22,gruebchen:true,
    armLinksSchulter:26+8*left,armRechtsSchulter:27+7*right,
    armLinksEllbogen:-133-16*left,armRechtsEllbogen:-136-13*right,koerperNeigung:-.7+.51*chin}}/>
 </NightLab>;
}
function Slam({frame:f,frames:n}:ShotProps){
 const t=TIME(f,n),impact=Math.round(.45*(n-1)),since=f-impact;
 const flight=bound(f/Math.max(1,impact-1)),fall=flight*flight;
 const bounce=since>=0?Math.exp(-since*.18)*Math.sin(since*.78):0;
 const flash=since>=0?Math.exp(-since*.49):0;
 const x=1657-193*(1-flight)-Math.max(0,bounce)*3.1,y=622-429*(1-fall)-Math.max(0,bounce)*11;
 const tilt=(1-flight)*-29+bounce*2.7;
 const lid=1+1.32*Math.pow(1-flight,.58);
 const push=ramp(t,.03,.43),restore=ramp(t,.60,1);
 const camera={x:1569+37*push-13*restore+1.8*flash*Math.sin(since*1.35),y:482+23*push-6*restore+3*flash*Math.cos(since*1.21),zoom:2.78+.30*push-.13*restore};
 return <NightLab {...camera} display="ALL SECTORS STABLE" wobble={since>0?Math.exp(-since*.10)*Math.sin(since*.74)*5.0:0}
  foreground={<>
   <path d={`M${1650-10*(1-flight)} 644Q1668 639 1703 639L1710 643L1694 650H1644Z`} fill="#132336" opacity={.11+.62*fall}/>
   <g transform={`translate(${x} ${y}) rotate(${tilt}) scale(1 ${lid})`}><NightBook x={0} y={0}/></g>
  </>}/>;
}
function Turn({frame:f,frames:n}:ShotProps){
 const t=TIME(f,n),v=ramp(t,.02,.46),l=ramp(t,.13,.61),d=ramp(t,.23,.74);
 const reco=(c:number)=>Math.sin(Math.PI*bound(c));
 const front=pair(plant(t,1247,[[.09,.56,1194,16]]),plant(t,1311,[[.63,.93,1305,3]]),927,.72,-1);
 // Sound first; different reflex latencies, eyes precede shoulders.
 return <NightLab book x={960} y={540} zoom={1.0}>
  <LewisA yaw={-.18-.62*l} pose={{...alarmLewis(f),kopfDrehung:-.21-.76*l,kopfNeigung:-1-6*l,
    blickX:-.55-.42*ramp(t,.04,.14),blickY:.88-.84*ramp(t,.07,.17),augenOffen:.82+.30*ramp(t,.06,.22),
    koerperNeigung:-2.5-2*reco(l),armLinksSchulter:12+15*reco(l),armLinksEllbogen:-55-31*l,
    armRechtsSchulter:7+6*reco(l),armRechtsEllbogen:-65+9*l}}/>
  <DucA yaw={.17-.70*d} held={{kind:"contract",x:-5,y:-430+25*d,angle:-8-12*d}} pose={{
    ...alarmDuc(f),blickX:.67-1.6*ramp(t,.13,.25),blickY:.64-.52*ramp(t,.08,.28),
    kopfNeigung:2-7*d,augenOffen:.83+.30*d,mundOffen:.07+.10*reco(d),koerperNeigung:1.4-5*reco(d)-2*d}}/>
  <BenA {...front} grip={1-v} yaw={-.10-.74*v} pose={{...alarmVictor(f),kopfDrehung:.06-1.0*v,kopfNeigung:1.5-6.2*v,
    blickX:-.38-.6*ramp(t,0,.12),koerperNeigung:-.9-4.9*reco(v)+1.4*v,
    armLinksSchulter:27-15*v,armLinksEllbogen:-133+81*v,
    armRechtsSchulter:26-18*v,armRechtsEllbogen:-135+108*v,
    augenOffen:.78+.35*ramp(t,.07,.35),mundOffen:.02+.07*v,gruebchen:t<.16}}/>
 </NightLab>;
}
function Emergence(props:ShotProps){
 const {frame:f,frames:n}=props;
 // One step only. After frame 32 he is motionless apart from eyes, breath and voice.
 const L=plant(f,450,[[2,15,526,16],[22,32,557,8]]),
       R=plant(f,528,[[12,26,653,17]]),
       stage=pair(L,R,955,.96);
 const reveal=ramp(f,3,33),t=TIME(f,n);
 const head=cue(t,[0,-1.2],[.12,.1],[.29,.3],[.42,1.5],[.55,.65],[.80,.65],[.97,.2]);
 const pose:Partial<Pose>={...cold(f,n),...lips(props,"S4-04",.65,.91),
   blickX:cue(t,[0,.82],[.263,.84],[.284,.51],[.48,.53],[.509,.94],[1,.94]),
   blickY:cue(t,[0,-.06],[.295,-.06],[.31,.19],[.48,.19],[.499,-.02],[1,-.02]),
   augenOffen:(.94-.12*reveal)*beats(f,n,[.37,.72]),kopfNeigung:head,
   koerperNeigung:(1-reveal)*1.5+.18,mundKurve:-.21+.08*bw(t,.27,.31,.52,.59),
   armLinksSchulter:3+3*(1-reveal),armRechtsSchulter:7+4*(1-reveal)};
 const z=ramp(t,.048,.87);
 return <NightLab x={709-17*z} y={388-3*z} zoom={2.61+.17*z} book>
  <DucA yaw={-.52+.80*ramp(f,17,29)} held={{kind:"contract",x:-5,y:-405,angle:-19}} pose={{...alarmDuc(f),blickX:-.93+1.88*ramp(f,17,21),kopfNeigung:-4+1*ramp(f,20,30)}}/>
  <V1A {...stage} pose={pose} light={reveal}/>
 </NightLab>;
}
function Freeze({frame:f,frames:n}:ShotProps){
 const t=TIME(f,n);
 return <NightLab x={960} y={540} zoom={1} book>
  <LewisA yaw={-.77} pose={{...alarmLewis(f),augenOffen:1.03,blickX:-.95,armRechtsEllbogen:-64-2*ramp(t,.35,.85)}}/>
  <DucA yaw={.26} held={{kind:"contract",x:-5,y:-405,angle:-19}} pose={{...alarmDuc(f),atem:.42+.07*t,blickX:.99}}/>
  <BenA {...pair({x:1194,y:0},{x:1305,y:0},927,.72,-1)} yaw={-.82} pose={{...alarmVictor(f),augenOffen:1.04,mundOffen:.035+.072*ramp(t,.34,.61),kopfNeigung:-3-.8*t}}/>
  <V1A pose={{...cold(f,n),atem:.22,augenOffen:.85,blickX:.94}}/>
 </NightLab>;
}
function Fright(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n);
 const check=bw(t,.18,.30,.52,.62);
 const c={x:1176,y:385,zoom:2.67};
 return <NightLab {...c} book foreground={<g transform={`translate(${c.x-960/c.zoom} ${c.y-540/c.zoom}) scale(${1/c.zoom})`}><NearShoulder who="v1"/></g>}>
  <BenA x={1250} yaw={-.48-.10*check} pose={{...alarmVictor(f),...lips(props,"S4-05",.79,.93),zaehne:true,
    augenOffen:(1.07+.10*check)*beats(f,n,[.34,.77]),braueLinksHoehe:.47+.43*check,
    braueRechtsHoehe:.56+.22*ramp(t,.61,.75),braueLinksWinkel:.40,braueRechtsWinkel:.21,
    mundKurve:-.38,mundAsymmetrie:-.10,irisSkala:.86,blickX:-.97+.39*bw(t,.43,.45,.51,.525),
    kopfNeigung:-4.8+3.1*check+.8*ramp(t,.72,.90),koerperNeigung:2.6-1.6*check,
    armLinksSchulter:12+19*check,armLinksEllbogen:-52-37*check,armRechtsSchulter:8+4*check,armRechtsEllbogen:-22-9*check}}/>
 </NightLab>;
}
function Logs(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n),held=ramp(t,.64,.85);
 const c={x:682-.9*held,y:369-1.1*held,zoom:3.45+.03*held};
 return <NightLab {...c} book foreground={<g transform={`translate(${c.x-960/c.zoom} ${c.y-540/c.zoom}) scale(${1/c.zoom})`}><NearShoulder who="victor"/></g>}>
  <V1A pose={{...cold(f,n),...lips(props,"S4-06",.63,.95),
    blickX:cue(t,[0,.91],[.21,.91],[.224,.38],[.38,.38],[.397,.88],[.68,.88],[.698,.96],[1,.96]),
    blickY:.03+.19*bw(t,.212,.227,.385,.40),kopfDrehung:.49+.12*held,kopfNeigung:.7-1.08*held,brauenHoehe:-.19-.11*held,
    augenOffen:(.88-.10*held)*beats(f,n,[.30,.57]),mundKurve:-.14-.13*held}}/>
 </NightLab>;
}
function OneJob(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n),turn=ramp(t,.05,.29),jab=bw(t,.18,.34,.49,.79);
 const c={x:1462,y:420,zoom:2.15};
 return <NightLab {...c} book>
  <LewisA yaw={-.58+.17*turn} pose={{...alarmLewis(f),...lewisMimik.angst,atem:puff(f,8,20),blickX:-.95,blickY:.1+.82*ramp(t,.30,.49),
    augenOffen:(.99-.14*ramp(t,.25,.48))*beats(f,n,[.37]),kopfNeigung:-4+10*ramp(t,.33,.65),
    brauenWinkel:.55+.21*turn,brauenHoehe:.47,mundOffen:.04,koerperNeigung:-2.4+5.4*ramp(t,.20,.48),
    armLinksSchulter:12,armLinksEllbogen:-88,armRechtsSchulter:3,armRechtsEllbogen:-62}}/>
  <BenA x={1252+31*turn} yaw={-.54+1.23*turn} pose={{...alarmVictor(f),...lips(props,"S4-07",.79,1.04),zaehne:true,
    blickX:-.94+1.89*ramp(t,0,.085),blickY:.04,kopfDrehung:-.76+1.62*turn,
    koerperNeigung:2.2+5.5*turn-2.2*ramp(t,.49,.78),kopfNeigung:-3.4+7.7*turn-1.8*ramp(t,.46,.67),
    braueLinksHoehe:.40-.97*turn,braueRechtsHoehe:.50-.89*turn,brauenWinkel:.45-1.28*turn,
    augenOffen:1.04-.18*turn,irisSkala:.92,mundKurve:-.41,mundAsymmetrie:-.14,
    armRechtsSchulter:8+33*jab,armRechtsEllbogen:-20-67*jab,
    armLinksSchulter:13-6*turn,armLinksEllbogen:-49+20*turn}}/>
 </NightLab>;
}
function Confession(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n),up=bw(t,.37,.45,.54,.63);
 // His hands stay close to the desk; he raises his eyes once, cannot keep them there.
 return <NightLab x={1590} y={389-2*up} zoom={3.1} book>
  <LewisA yaw={-.38-.11*up} pose={{...lewisMimik.traurig,...lips(props,"S4-08",.62,.86),
    blickX:-.56-.39*up,blickY:.94-.75*up+.15*ramp(t,.78,.85),
    kopfNeigung:5.7-6.9*up+1.8*ramp(t,.70,.85),kopfDrehung:-.34-.18*up,
    augenOffen:(.72+.12*up)*beats(f,n,[.17,.60,.83]),brauenWinkel:.76+.12*ramp(t,.56,.67),brauenHoehe:.35,
    mundKurve:-.36,atem:puff(f,23,19),koerperNeigung:2.8-1.4*up,
    armLinksSchulter:11-3*bw(t,.23,.34,.58,.77),armLinksEllbogen:-80-13*bw(t,.23,.34,.58,.77),
    armRechtsSchulter:7,armRechtsEllbogen:-65-.7*Math.sin(f/21)}}/>
 </NightLab>;
}
function Gutter(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n),z=ramp(t,.03,.987);
 return <NightLab x={667-15*z} y={421-43*z} zoom={2.27+.83*z} book>
  <V1A pose={{...cold(f,n),...lips(props,"S4-09",.66,.94),augenOffen:(.91-.12*z)*beats(f,n,[.22,.55]),
    brauenWinkel:-.17-.15*z,brauenHoehe:-.23-.13*z,blickX:.89-.18*bw(t,.35,.365,.50,.52),
    blickY:.06+.21*bw(t,.18,.21,.34,.36),kopfDrehung:.48+.06*z,kopfNeigung:.51-.62*z,
    mundKurve:-.23-.13*z,atem:.26+.05*Math.sin((f+16)/24)}}/>
 </NightLab>;
}
function Call(props:ShotProps){
 const {frame:f,frames:n}=props,t=TIME(f,n);
 const L=plant(t,222,[[.15,.42,197,11]]),R=plant(t,292,[[.43,.68,267,7]]);
 const stage=pair(L,R,895,.86,-1);
 const raise=ramp(t,.035,.28),settle=Math.sin(Math.PI*ramp(t,.22,.35));
 // Phone lies against his near ear; solve from its moving heel straight
 // through palm, cuff, elbow and shoulder. The fingers are in front of the case.
 const phone:Held={kind:"phone",x:lerp(119,88,raise)+16*Math.sin(Math.PI*raise),
   y:lerp(-333,-642,raise)-1.9*settle,angle:lerp(6,-6.5,raise)};
 return <NightLab x={252} y={350} zoom={3.86} book>
  <DucA {...stage} held={phone} schief={.24*raise} pose={{
    ...alarmDuc(f),...lips(props,"S4-10",.77,.91),
    blickX:.94-.33*bw(t,.35,.387,.52,.544),blickY:-.02+.14*bw(t,.35,.38,.52,.55),
    kopfNeigung:-1.7+4.0*raise,koerperNeigung:-1.6-2.4*ramp(t,.09,.43),
    brauenHoehe:.56+.28*bw(t,.02,.18,.43,.67),brauenWinkel:.55,
    augenOffen:1.1*beats(f,n,[.37,.76]),mundKurve:-.34,atem:puff(f,4,14),
    armRechtsSchulter:14+5*settle,armRechtsEllbogen:-28-15*ramp(t,.30,.46)}}/>
 </NightLab>;
}
export function PartA(props:ShotProps){
 switch(props.shot){
  case 1:return <ProofTitle {...props}/>;
  case 2:return <OpeningRoom {...props}/>;
  case 3:return <Smug {...props}/>;
  case 4:return <Slam {...props}/>;
  case 5:return <Turn {...props}/>;
  case 6:return <Emergence {...props}/>;
  case 7:return <Freeze {...props}/>;
  case 8:return <Fright {...props}/>;
  case 9:return <Logs {...props}/>;
  case 10:return <OneJob {...props}/>;
  case 11:return <Confession {...props}/>;
  case 12:return <Gutter {...props}/>;
  case 13:return <Call {...props}/>;
  default:throw new Error("PartA only owns shots 4.01 through 4.13");
 }
}
