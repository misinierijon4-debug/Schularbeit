import {NightLab} from "./NightLab";
import {mimik} from "./figuren/typen";
import type {BenPose} from "./figuren/Ben";
import type {ShotProps} from "./ShotProps";
import {PartBMonitor} from "./PartBMonitor";
import {ActorB,BPhone,HandB,ReachB,PartBPhoneOnDesk,beat,between,blink,breath,cap,ease,keys,mix,plus,pt,pulse} from "./PartBRig";

export {PartBPhoneOnDesk} from "./PartBRig";
export {PartBMonitor} from "./PartBMonitor";

/** 24 fps. Individual drawing times follow the actual, locally measured voice files.
 * Positions are the camera's optical centre in the *same* 1920×1080 world as the first scene. */
const LAPTOP={x:1537,y:555};
const S1={x:1355,y:971,k:.96}, BOSS={x:1507,y:915,k:.72}, LEW={x:1655,y:893,k:.66};
const norm=(f:number,n:number)=>cap(f/Math.max(1,n-1));
const breathEyes=(f:number,n:number,seed=0)=>n*blink(f,seed);
const lip=(s:ShotProps,id:string)=>cap(s.mouthOpen(id,s.frame));
const shape=(f:number,open:number,base=1)=>base+(open>0?Math.sin(f*.71+.55)*.09*open:0);
const stageVars={book:true,light:.99,lamp:1,kabel:true};

function DeskTake(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames), talk=lip(s,"S4-11");
  const receive=beat(t,.012,.142), took=beat(t,.154,.286), travel=beat(t,.274,.669);
  const contact=beat(t,.629,.794), withdraw=beat(t,.809,.927);
  const stride=travel*5.45, rolling=Math.sin(Math.PI*beat(t,.274,.67));
  const sway=rolling*Math.sin(stride*Math.PI*2);
  const a=pt(mix(605,S1.x,travel),mix(955,S1.y,travel)-Math.abs(sway)*5);
  const d=pt(232-6*took,895);
  const src=pt(289,327), carry=pt(a.x-122,a.y-483+3*sway), table=pt(1414,645);
  let ph=between(src,carry,took);
  ph=between(ph,table,contact);
  ph.y-=13*Math.sin(Math.PI*took)*(1-took)+9*Math.sin(Math.PI*contact);
  const tilt=mix(mix(-8,-11,took),-8,contact), flat=beat(t,.68,.79);
  const ar=tilt*Math.PI/180;
  const held=plus(ph,(23*Math.cos(ar)-4*Math.sin(ar))*(1-.32*flat),(23*Math.sin(ar)+4*Math.cos(ar))*(1-.85*flat)-16*flat);
  let w=between(pt(a.x-95,a.y-316),held,receive);
  w=between(w,pt(a.x-61,a.y-355),withdraw);w.y-=10*Math.sin(withdraw*Math.PI);
  const sV=pt(a.x-85*.96,a.y-536*.96);
  const vanceRelease=beat(t,.158,.395), vd=between(pt(310,353),pt(295,602),vanceRelease);
  const sD=pt(d.x+73,d.y-538*.86);
  const armAngle=mix(mix(-83,tilt,receive),-75,withdraw);
  const ve=plus(sV,keys(t,[[0,-36],[.14,-119],[.235,-85],[.34,-41],[.62,-41],[.795,47],[.94,-27]]),
    keys(t,[[0,111],[.14,-11],[.235,53],[.34,106],[.62,106],[.795,98],[.94,107]]));
  const de=plus(sD,mix(99,58,vanceRelease),mix(-15,94,vanceRelease));
  const dAngle=mix(42,-76,vanceRelease);
  const heldAngle=armAngle-mix(0,43,flat)*(1-withdraw);
  const hand=<><ReachB who="v1" s={sV} w={w} bend={-1} k={.96} guide={ve}/>
    <HandB w={w} angle={heldAngle} open={Math.max(1-receive,withdraw*.48)} /></>;
  const vanceHand=<><ReachB who="vance" s={sD} w={vd} bend={1} k={.86} guide={de}/>
    <HandB w={vd} k={.83} angle={dAngle} open={vanceRelease*.84} who="vance"/></>;
  const phone=contact>=.995?<PartBPhoneOnDesk/>:<BPhone pos={ph} angle={tilt} flat={flat}/>;
  const tips=<><HandB w={w} angle={heldAngle} part="front" open={Math.max(1-receive,withdraw*.48)}/>
    <HandB w={vd} k={.83} angle={dAngle} open={vanceRelease*.84} who="vance" part="front"/></>;
  // The tracking lens travels at shoulder height; as the hand drops it gives the desk space.
  // Both full arm silhouettes stay attached to their own shoulders at every transfer frame.
  const cx=mix(464,1383,beat(t,.282,.711)), cy=mix(426,451,contact)+8*Math.sin(travel*Math.PI);
  const vFace:BenPose={...mimik.kalt,blickX:mix(-.94,.76,beat(t,.26,.45)),blickY:keys(t,[[0,-.17],[.24,-.17],[.40,.08],[.92,-.10]]),
    kopfDrehung:mix(-.72,.54,beat(t,.23,.47)),kopfNeigung:mix(-1.7,.8,took)+sway*.56,
    augenOffen:breathEyes(f,.85,123),brauenWinkel:-.25+withdraw*.17,mundOffen:talk*.83,mundBreite:shape(f,talk,.95),
    armLinksSchulter:8+sway*4,armLinksEllbogen:-8-sway*3,atem:0};
  const dFace:BenPose={blickX:.91,blickY:mix(-.06,.28,vanceRelease),kopfDrehung:.53,kopfNeigung:-4+vanceRelease*4.5,
    augenOffen:breathEyes(f,1.08+.10*took,16),brauenHoehe:.65,brauenWinkel:.79,mundKurve:-.5,mundOffen:.09+.05*took,
    armRechtsSchulter:9+vanceRelease*6,armRechtsEllbogen:-13-vanceRelease*14};
  const bx=mix(1279,BOSS.x,beat(t,.38,.72)),by=mix(927,BOSS.y,beat(t,.38,.72));
  return <NightLab {...stageVars} x={cx} y={cy} zoom={2.25+.06*receive-.10*travel} foreground={<>{hand}{phone}{tips}</>}>
    {/* Actors farther from the lens precede the moving foreground silhouette. */}
    <ActorB who="assistant" {...LEW} pose={{blickX:-.68,blickY:.32,kopfNeigung:-2,atem:breath(f,2)}}/>
    <ActorB who="victor" x={bx} y={by} k={.72} pose={{blickX:-.75,kopfDrehung:-.4,brauenHoehe:.28,brauenWinkel:.22,
      armLinksSchulter:4,armRechtsSchulter:-6,armRechtsEllbogen:26,atem:breath(f,1)}}/>
    <ActorB who="vance" {...d} k={.86} pose={dFace} workingArm/>
    {vanceHand}
    <ActorB who="v1" {...a} k={.96} pose={vFace} workingArm curl={sway*.65}/>
  </NightLab>;
}

function Appeal(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-12");
  // Almost immobile. The pitch changes with his gaze: Victor, the light, then Victor again.
  const open=keys(t,[[0,.10],[.12,.72],[.29,.94],[.43,.57],[.60,.91],[.82,1],[1,.64]]);
  const toBox=beat(t,.40,.48)*(1-beat(t,.77,.85));
  const y=keys(t,[[0,.05],[.16,.41],[.36,.18],[.52,.40],[.77,.35],[.91,-.08]]);
  const pose:BenPose={atem:breath(f,.5)*.64,kopfDrehung:.43-toBox*.12,kopfNeigung:1.9+open*1.5-toBox*1.1,
    blickX:.65+toBox*.14,blickY:y,augenOffen:breathEyes(f,.83+.17*open,30),brauenHoehe:-.23+.72*open,
    brauenWinkel:-.2+.92*open,mundKurve:-.23-.26*open,mundOffen:m*.83,mundBreite:shape(f,m,.91),
    armLinksSchulter:6,armRechtsSchulter:6,armLinksEllbogen:-6,armRechtsEllbogen:-4};
  return <NightLab {...stageVars} x={S1.x+54-27*beat(t,.02,.94)} y={374-15*beat(t,.05,.91)} zoom={2.76+.41*beat(t,.02,.96)}
    foreground={<PartBPhoneOnDesk/>}>
    {/* The desk and lamp are in focus too: Victor and Lewis cannot disappear across this cut. */}
    <ActorB who="assistant" {...LEW} pose={{blickX:-.68,blickY:.32,kopfNeigung:-2,atem:breath(f+219,2)}}/>
    <ActorB who="victor" {...BOSS} pose={{blickX:-.75,kopfDrehung:-.4,brauenHoehe:.28,brauenWinkel:.22,
      armLinksSchulter:4,armRechtsSchulter:-6,armRechtsEllbogen:26,atem:breath(f+219,1)}}/>
    <ActorB who="v1" {...S1} pose={pose} rim={.1+.25*open} curl={.35*Math.sin(f*.04)}/>
  </NightLab>;
}
function Panic(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-13");
  const recoil=keys(t,[[0,0],[.17,1],[.33,.75],[.56,.81],[.83,.56],[1,.62]]);
  const pose:BenPose={atem:breath(f,1.2),kopfDrehung:.60,kopfNeigung:-4+3.1*recoil,
    blickX:.86,blickY:-.14+.15*Math.sin(t*5.2),augenOffen:breathEyes(f,1.12-.13*recoil,79),
    brauenHoehe:.72,brauenWinkel:.62,mundKurve:-.57,mundBreite:shape(f,m,1.01),mundOffen:m*.9,
    armLinksSchulter:12+8*recoil,armLinksEllbogen:-17-23*recoil,armRechtsSchulter:10+2*recoil,armRechtsEllbogen:-15};
  return <NightLab {...stageVars} x={367-11*recoil} y={412} zoom={2.57+.14*recoil}>
    <ActorB who="vance" x={226-5*recoil} y={895} k={.86} pose={pose}/>
  </NightLab>;
}
function Calculation(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-14");
  const smile=beat(t,.13,.33)*(1-.70*beat(t,.68,.79)),glance=beat(t,.58,.67),turn=beat(t,.63,.79);
  const pose:BenPose={atem:breath(f,1)*.52,kopfNeigung:-3.2+turn*4.6,kopfDrehung:mix(-.60,.68,turn),
    blickX:mix(-.81,.9,glance),blickY:mix(.14,.02,glance),augenOffen:breathEyes(f,.91-.12*smile,97),
    brauenHoehe:.12+.21*smile,braueLinksWinkel:-.09,braueRechtsHoehe:.12+.45*smile,
    mundKurve:.02+.42*smile,mundAsymmetrie:.42*smile,gruebchen:smile>.45,zaehne:m>.74&&f%12>6,
    mundOffen:m*.83,mundBreite:shape(f,m,.98+.06*smile),armRechtsSchulter:-7,armRechtsEllbogen:28};
  return <NightLab {...stageVars} x={BOSS.x-40+30*turn} y={366-9*beat(t,.25,.85)} zoom={2.89+.14*beat(t,.02,.98)}>
    {/* This reverse still includes the whole width of the desk. His glance has a real destination. */}
    <ActorB who="assistant" {...LEW} pose={{blickX:-.72,blickY:.22,kopfNeigung:-1.6,atem:breath(f+11,2)}}/>
    <ActorB who="victor" {...BOSS} pose={pose} halfLight={.48}/>
    <ActorB who="v1" {...S1} pose={{kopfDrehung:.43,kopfNeigung:2.5,blickX:.73,blickY:-.10,augenOffen:breathEyes(f,.91,125),
      brauenHoehe:.24,brauenWinkel:.38,mundKurve:-.28,armLinksSchulter:6,armRechtsSchulter:6,
      armLinksEllbogen:-6,armRechtsEllbogen:-4,atem:breath(f+37,.5)*.64}}/>
  </NightLab>;
}

function WakeMonitor(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames);
  const state=s.shot===18?"init":s.shot===20?"hello":"sync";
  return <NightLab {...stageVars} x={LAPTOP.x+(state==="init"?3*(1-t):0)} y={LAPTOP.y}
    zoom={state==="init"?7.98+.24*ease(t):8.16} display={<PartBMonitor state={state} progress={t} frame={f}/>}
    led={state==="init"?.48+.32*t:pulse(f)} foreground={<PartBPhoneOnDesk/>}/>;
}

function LedInsert(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames);
  return <NightLab {...stageVars} x={1758+6*t} y={608.5+1.5*t} zoom={7.72+t*.29} led={pulse(f)}
    display={<PartBMonitor state="init" progress={1} frame={f}/>} foreground={<PartBPhoneOnDesk/>}/>;
}

function FirstHello(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-15");
  // The two seconds BEFORE the whisper matter: the machine looks toward the box, breath held.
  const catchlight=beat(f,4,22),guard=beat(f,3,33),smile=beat(f,22,55)*(1-.29*beat(t,.83,1));
  const pose:BenPose={atem:breath(f,1)*.38,kopfDrehung:.72,kopfNeigung:mix(.55,3.8,guard),
    blickX:mix(.38,.79,beat(f,2,9)),blickY:mix(.21,.60,beat(f,1,13)),brauenHoehe:mix(-.23,.69,guard),
    brauenWinkel:mix(-.12,.47,guard),augenOffen:blink(f,100)*mix(.82,1.16,guard),
    mundKurve:mix(-.22,.25,smile),mundOffen:Math.max(m*.55,.08*smile),mundBreite:shape(f,m,.86),
    armLinksSchulter:5,armRechtsSchulter:5};
  return <NightLab {...stageVars} x={S1.x+42-13*guard} y={332-4*guard}
    zoom={4.12+.32*beat(t,0,.80)} led={pulse(f+5)}><ActorB who="v1" {...S1} pose={pose}
      rim={catchlight*(.28+.57*pulse(f+5))} curl={.4*guard}/></NightLab>;
}
function cueNear(s:ShotProps,id:string,p:number,window:number){
  const centre=Math.round(s.frames*p),wid=Math.max(2,Math.round(s.frames*window));
  let best=centre,score=10;
  for(let f=centre-wid;f<=centre+wid;f++){
    const m=s.mouthOpen(id,f)*.42+s.mouthOpen(id,f-1)*.32+s.mouthOpen(id,f+1)*.26+
        Math.abs(f-centre)/wid*.13;
    if(m<score){score=m;best=f;}
  }
  return best;
}
function Reckoning(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-16");
  const darkTurns=cueNear(s,"S4-16",.28,.032),name=cueNear(s,"S4-16",.70,.037),order=cueNear(s,"S4-16",.93,.017);
  const dread=beat(f,9,darkTurns-8),pivot=beat(f,darkTurns,darkTurns+11),toBoy=beat(f,darkTurns+3,darkTurns+19);
  const bitter=beat(f,name,name+28),toLew=beat(f,order,order+8),headToLew=beat(f,order+3,order+15);
  const gaze=mix(mix(.71,-.92,pivot),.89,toLew);
  const heat=dread*(1-.44*toBoy),fury=toBoy*(1-.15*toLew);
  const pose:BenPose={atem:breath(f,.15)*(.53+.33*heat),kopfDrehung:mix(mix(.46,-.70,toBoy),.78,headToLew),
    kopfNeigung:1.6+heat*2.6-fury*5.4+bitter*.95,blickX:gaze,blickY:mix(mix(.67,-.03,pivot),.08,toLew),
    augenOffen:breathEyes(f,.82+.35*heat-.11*fury,57),brauenHoehe:.20+.29*heat-.81*fury,
    brauenWinkel:-.04+.56*heat-1.10*fury,irisSkala:1-.19*heat,
    mundKurve:.39*(1-dread)-.27*heat-.28*fury,mundAsymmetrie:.3*(1-dread)-.12*fury,
    mundOffen:m*(.74+.13*fury),mundBreite:shape(f,m,.96+.07*fury),gruebchen:t<.13,
    zaehne:m>.55,armLinksSchulter:7,armRechtsSchulter:-5,armRechtsEllbogen:20};
  const push=1-(1-t)*(1-t)*(.66+.34*(1-t)); // continuous without spring or repeated zoom resets
  return <NightLab {...stageVars} x={BOSS.x+31-39*toBoy+7*headToLew} y={344-21*push} zoom={3.23+1.16*push}
    display={<PartBMonitor state="sync" progress={1} frame={f}/>}>
    <ActorB who="victor" {...BOSS} pose={pose} halfLight={.86+.12*push}/>
  </NightLab>;
}

function CableDoubt(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-17");
  const touch=beat(t,.01,.33),look=beat(t,.31,.51),stall=beat(t,.72,.91);
  const x=LEW.x-3*touch,breathing=breath(f,2)*.5;
  const shoulder=pt(x+108*LEW.k,LEW.y+(-656-breathing*4)*LEW.k);
  const wrist=between(pt(1717,584),pt(1706.5,597),touch);
  wrist.x+=Math.sin(f*.20)*.50*touch;wrist.y-=.7*stall;
  const angle=-44+touch*7;
  const pose:BenPose={atem:breathing,kopfDrehung:mix(.32,-.65,look),kopfNeigung:mix(4,-3.3,look),
    blickX:mix(.44,-.89,look),blickY:mix(.95,.12,look),augenOffen:breathEyes(f,.87+.10*look,17),
    brauenHoehe:.35+.22*look,brauenWinkel:.7,mundKurve:-.58,mundOffen:m*.8,mundBreite:shape(f,m,.90),
    armLinksSchulter:8,armLinksEllbogen:-12};
  return <NightLab {...stageVars} x={1517+7*touch} y={426+3*touch} zoom={2.48+.03*touch} led={pulse(f)}
    display={<PartBMonitor state="sync" progress={1} frame={f}/>} foreground={<>
      <PartBPhoneOnDesk/><ReachB who="assistant" s={shoulder} w={wrist} k={.66} bend={-1}/>
      <HandB who="assistant" w={wrist} angle={angle} open={.54-.37*touch} k={.9}/>
      <path d="M1673.5 629.3Q1678.0 629.6 1687.5 617.8" fill="none" stroke="#101827" strokeWidth="5.7" strokeLinecap="round"/>
      <path d="M1685.4 610.8H1695.7V615.5H1686Z" fill="#324759"/><path d="M1688.3 611.3v3.9m3-3.9v3.9" stroke="#192637" strokeWidth=".9"/>
      <HandB who="assistant" w={wrist} angle={angle} open={.54-.37*touch} k={.9} part="front"/>
    </>}>
    <ActorB who="assistant" x={x} y={LEW.y} k={LEW.k} pose={pose} workingArm/>
  </NightLab>;
}
function Ultimatum(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-18");
  const attack=beat(t,.02,.24),cut=beat(t,.43,.70);
  const pose:BenPose={atem:.12,kopfDrehung:.72,kopfNeigung:-2.2-1.8*attack+1.35*cut,blickX:.91,blickY:.03,
    augenOffen:.86-.09*attack,brauenHoehe:-.56-.15*attack,brauenWinkel:-.83,
    mundKurve:-.53,mundBreite:shape(f,m,1.08),mundOffen:m*.94,zaehne:m>.37,
    irisSkala:.93,armRechtsEllbogen:14};
  return <NightLab {...stageVars} x={BOSS.x+25} y={319} zoom={4.23+.13*attack} >
    <ActorB who="victor" {...BOSS} pose={pose} halfLight={1}/>
  </NightLab>;
}
function Plea(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-19");
  const instant=beat(t,0,.17),plead=beat(t,.32,.61);
  const pose:BenPose={atem:breath(f,1.3)*.35,kopfDrehung:.6,kopfNeigung:3-3.6*instant+1.32*plead,
    blickX:.84,blickY:mix(.52,-.23,beat(t,.02,.13)),augenOffen:breathEyes(f,1.04+.48*instant-.11*plead,95),
    brauenHoehe:.36+.65*instant,brauenWinkel:.47+.75*plead,mundOffen:Math.max(m*.64,.045*plead),mundKurve:-.55-.39*plead,
    mundBreite:shape(f,m,.81),armLinksSchulter:8,armRechtsSchulter:7};
  return <NightLab {...stageVars} x={S1.x+54-13*instant} y={329+4*plead} zoom={4.08+.21*instant}
    led={pulse(f+10)}><ActorB who="v1" {...S1} pose={pose} rim={.35+.30*pulse(f+10)} /></NightLab>;
}

export function PartB(s:ShotProps){
  switch(s.shot){
    case 14:return <DeskTake {...s}/>;
    case 15:return <Appeal {...s}/>;
    case 16:return <Panic {...s}/>;
    case 17:return <Calculation {...s}/>;
    case 18:case 20:case 22:return <WakeMonitor {...s}/>;
    case 19:return <LedInsert {...s}/>;
    case 21:return <FirstHello {...s}/>;
    case 23:return <Reckoning {...s}/>;
    case 24:return <CableDoubt {...s}/>;
    case 25:return <Ultimatum {...s}/>;
    case 26:return <Plea {...s}/>;
    default:throw new Error("PartB: unknown shot "+s.shot);
  }
}
