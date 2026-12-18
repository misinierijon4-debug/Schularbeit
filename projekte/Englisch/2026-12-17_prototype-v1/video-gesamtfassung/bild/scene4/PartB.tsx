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
  const arrive=beat(t,.56,.82);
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
  const vFace:BenPose={...mimik.kalt,blickX:mix(-.88,.76,beat(t,.26,.45)),blickY:keys(t,[[0,-.14],[.24,-.14],[.40,.06],[.92,-.08]]),
    kopfDrehung:mix(-.54,.44,beat(t,.23,.47)),kopfNeigung:mix(-1.5,.9,took)+sway*.56,
    augenOffen:breathEyes(f,.85,123),brauenWinkel:-.25+withdraw*.17,mundOffen:talk*.83,mundBreite:shape(f,talk,.95),
    armLinksSchulter:8+sway*4,armLinksEllbogen:-8-sway*3,atem:0};
  const dFace:BenPose={blickX:.91,blickY:mix(-.06,.28,vanceRelease),kopfDrehung:.53,kopfNeigung:-4+vanceRelease*4.5,
    augenOffen:breathEyes(f,1.08+.10*took,16),brauenHoehe:.65,brauenWinkel:.79,mundKurve:-.5,mundOffen:.09+.05*took,
    armRechtsSchulter:9+vanceRelease*6,armRechtsEllbogen:-13-vanceRelease*14};
  const bx=mix(1279,BOSS.x,beat(t,.38,.72)),by=mix(927,BOSS.y,beat(t,.38,.72));
  const dropGlance=beat(t,.73,.84)*(1-beat(t,.89,.98));
  return <NightLab {...stageVars} x={cx} y={cy} zoom={2.25+.06*receive-.10*travel} foreground={<>{hand}{phone}{tips}</>}>
    {/* Actors farther from the lens precede the moving foreground silhouette. */}
    <ActorB who="assistant" {...LEW} yaw={-.18} pose={{blickX:-.70-.14*arrive,blickY:.30+.45*dropGlance,
      kopfDrehung:-.30-.12*arrive,kopfNeigung:-2+3*dropGlance,brauenHoehe:.12+.26*arrive,brauenWinkel:.22+.24*arrive,
      augenOffen:breathEyes(f,.92+.10*arrive,44),atem:breath(f,2)}}/>
    <ActorB who="victor" x={bx} y={by} k={.72} turned yaw={-.24} pose={{blickX:-.76-.12*arrive,blickY:.04+.42*dropGlance,
      kopfDrehung:-.42-.10*arrive,kopfNeigung:-1.2+2.5*dropGlance,koerperNeigung:-.6-1.1*arrive,
      brauenHoehe:.28+.18*arrive,brauenWinkel:.22+.24*arrive,augenOffen:breathEyes(f,.96+.08*arrive,81),
      mundKurve:-.18-.10*arrive,armLinksSchulter:4,armRechtsSchulter:-6,armRechtsEllbogen:26,atem:breath(f,1)}}/>
    <ActorB who="vance" {...d} k={.86} pose={dFace} workingArm/>
    {vanceHand}
    <ActorB who="v1" {...a} k={.96} turned pose={vFace} workingArm curl={sway*.65}/>
  </NightLab>;
}

function Appeal(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-12");
  // S4-12 phrases (389f): f19-60 "I am alone", f77-128 "recoil", f144-182 "Adam/Eve",
  // f200-217 "Finish V-2", f233-305 "Give me a companion", f312-361 "disappear forever".
  const open=keys(t,[[0,.12],[.12,.74],[.29,.94],[.44,.62],[.58,.92],[.82,1],[1,.68]]);
  const toBox=beat(f,192,208)*(1-beat(f,236,256));
  const pleaLean=beat(f,195,255)*(1-.35*beat(f,345,385));
  const y=keys(t,[[0,.04],[.16,.38],[.36,.18],[.52,.36],[.77,.28],[.91,-.06]]);
  const pose:BenPose={atem:breath(f,.5)*.64,kopfDrehung:.48-toBox*.10+.08*pleaLean,
    kopfNeigung:1.8+open*1.6-toBox*1.3+pleaLean*.9,koerperNeigung:.6+1.6*pleaLean,
    blickX:.68+toBox*.14,blickY:y,augenOffen:breathEyes(f,.84+.16*open,30),brauenHoehe:-.22+.76*open,
    brauenWinkel:-.18+.94*open,mundKurve:-.20-.22*open,mundOffen:m*.83,mundBreite:shape(f,m,.91),
    armLinksSchulter:6+2*pleaLean,armRechtsSchulter:6+2*pleaLean,armLinksEllbogen:-6-4*pleaLean,armRechtsEllbogen:-4-3*pleaLean};

  // Victor listens guardedly, snaps down-right to V-2 on "Finish V-2", then turns back calculating.
  const vBox=beat(f,198,214)*(1-beat(f,252,282));
  const vCalc=beat(f,285,355);
  const victorPose:BenPose={
    blickX:mix(-.84,.58,vBox),blickY:mix(.08,.62,vBox)-.06*vCalc,
    kopfDrehung:mix(-.50,.22,vBox)+.06*vCalc,kopfNeigung:-1.4+4.2*vBox-1.5*vCalc,
    koerperNeigung:-.9+1.4*vBox-.5*vCalc,augenOffen:breathEyes(f,.98-.12*vCalc+.06*vBox,62),
    brauenHoehe:.28+.18*vBox-.18*vCalc,brauenWinkel:.26+.18*vBox-.34*vCalc,
    mundKurve:-.22-.06*vBox+.26*vCalc,mundAsymmetrie:.22*vCalc,
    armLinksSchulter:4,armRechtsSchulter:-6,armRechtsEllbogen:26,atem:breath(f+219,1)*.75
  };

  // Assistant softens empathetically on "I am alone", glances anxiously down at V-2 on "Finish V-2".
  const lSym=beat(f,45,105)*(1-beat(f,195,215));
  const lBox=beat(f,202,220)*(1-beat(f,295,335));
  const lewisPose:BenPose={
    blickX:mix(-.74,.25,lBox),blickY:.22+.18*lSym+.54*lBox,
    kopfDrehung:mix(-.34,.10,lBox),kopfNeigung:-1.2+2.4*lSym+4.2*lBox,
    koerperNeigung:-1.0+1.5*lBox,augenOffen:breathEyes(f,.90-.08*lSym+.14*lBox,19),
    brauenHoehe:.14+.22*lSym+.28*lBox,brauenWinkel:.32+.35*lSym+.22*lBox,
    mundKurve:-.24-.14*lSym,atem:breath(f+219,2)*.78
  };

  // This oblique reverse groups three depth planes. Give the nearer silhouette
  // more camera-left parallax; the two listening faces must remain readable
  // during the push-in and the forward lean on "Give me a companion".
  const push=beat(f,168,368);
  return <NightLab {...stageVars} x={S1.x+65+4*push} y={373-13*push} zoom={2.70+.30*push}
    foreground={<PartBPhoneOnDesk/>}>
    {/* The desk and lamp are in focus too: Victor and Lewis stay visibly present across this cut. */}
    <ActorB who="assistant" {...LEW} x={LEW.x+11} yaw={-.20+.10*lBox} pose={lewisPose}/>
    <ActorB who="victor" {...BOSS} x={BOSS.x+8} turned yaw={-.26+.14*vBox} pose={victorPose} halfLight={.35}/>
    <ActorB who="v1" {...S1} x={S1.x-44+6*pleaLean} turned yaw={.22-.06*toBox} pose={pose} rim={.12+.26*open} curl={.38*Math.sin(f*.04)+.3*pleaLean}/>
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
    <ActorB who="vance" x={226-5*recoil} y={895} k={.86} yaw={.26} pose={pose}/>
  </NightLab>;
}
function Calculation(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-14");
  // S4-14 phrases (133f): f15-38 "A second chance", f50-72 "A better version", f87-110 "Bring V-2 online".
  const smile=beat(f,12,48)*(1-.68*beat(f,82,102)),glance=beat(f,74,88),turn=beat(f,78,104);
  const pose:BenPose={atem:breath(f,1)*.52,kopfNeigung:-2.8+turn*4.0,kopfDrehung:mix(-.54,.62,turn),
    koerperNeigung:-.9+2.2*turn,
    blickX:mix(-.82,.88,glance),blickY:mix(.10,.02,glance),augenOffen:breathEyes(f,.90-.11*smile,97),
    brauenHoehe:.12+.22*smile,braueLinksWinkel:-.09,braueRechtsHoehe:.12+.44*smile,
    mundKurve:.04+.42*smile,mundAsymmetrie:.42*smile,gruebchen:smile>.42,zaehne:m>.74&&f%12>6,
    mundOffen:m*.83,mundBreite:shape(f,m,.98+.06*smile),armRechtsSchulter:-7+5*turn,armRechtsEllbogen:28-8*turn};

  // V-1 visibly shifts toward fragile hope as Victor agrees to bring V-2 online.
  const hope=beat(f,20,96);
  const v1Pose:BenPose={kopfDrehung:.48,kopfNeigung:2.4-1.6*hope,koerperNeigung:.6+1.1*hope,
    blickX:.76,blickY:-.08-.08*hope,augenOffen:breathEyes(f,.88+.14*hope,125),
    brauenHoehe:.16+.40*hope,brauenWinkel:.26+.28*hope,mundKurve:-.28+.38*hope,mundOffen:.04*hope,
    armLinksSchulter:6,armRechtsSchulter:6,armLinksEllbogen:-6,armRechtsEllbogen:-4,atem:breath(f+37,.5)*.64};

  // Assistant reacts startled when Victor snaps "Bring V-2 online", then looks down to keyboard.
  const react=beat(f,82,98), obey=beat(f,106,128);
  const lewisPose:BenPose={
    blickX:-.76+.20*obey,blickY:.22-.20*react+.68*obey,
    kopfDrehung:-.32-.22*react+.18*obey,kopfNeigung:-1.6-2.4*react+6.2*obey,
    koerperNeigung:-1.0+2.2*obey,augenOffen:breathEyes(f,.92+.18*react-.10*obey,11),
    brauenHoehe:.18+.36*react-.12*obey,brauenWinkel:.30+.25*react,
    mundKurve:-.24,atem:breath(f+11,2)*.82
  };

  return <NightLab {...stageVars} x={BOSS.x-40+20*turn} y={366-9*beat(t,.25,.85)} zoom={2.78+.18*beat(t,.08,.96)}>
    {/* Reverse shot preserves all three actors across the desk; Victor's glance lands cleanly on Lewis. */}
    <ActorB who="assistant" {...LEW} x={LEW.x+11} yaw={-.22-.08*react} pose={lewisPose}/>
    <ActorB who="victor" {...BOSS} x={BOSS.x+8} turned yaw={mix(-.30,.32,turn)} pose={pose} halfLight={.48}/>
    <ActorB who="v1" {...S1} x={S1.x-40} turned yaw={.22} pose={v1Pose} rim={.12+.22*hope}/>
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
  const pose:BenPose={atem:breath(f,1)*.38,kopfDrehung:.62,kopfNeigung:mix(.55,3.8,guard),
    koerperNeigung:1.2*guard,
    blickX:mix(.38,.79,beat(f,2,9)),blickY:mix(.21,.56,beat(f,1,13)),brauenHoehe:mix(-.23,.66,guard),
    brauenWinkel:mix(-.12,.45,guard),augenOffen:blink(f,100)*mix(.82,1.14,guard),
    mundKurve:mix(-.20,.30,smile),mundOffen:Math.max(m*.55,.08*smile),mundBreite:shape(f,m,.86),
    armLinksSchulter:5,armRechtsSchulter:5};
  return <NightLab {...stageVars} x={S1.x+42-13*guard} y={332-4*guard}
    zoom={4.12+.32*beat(t,0,.80)} led={pulse(f+5)}><ActorB who="v1" {...S1} turned yaw={.20} pose={pose}
      rim={catchlight*(.28+.57*pulse(f+5))} curl={.4*guard}/></NightLab>;
}

function Reckoning(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-16");
  // Exact S4-16 beats (580f):
  // f22-113: "She's copying it. Everything it's seen. Everything it hates." (smug -> cold dread looking at laptop)
  // f124-178: "Two of them tonight, two thousand by spring." (rising panic, losing composure)
  // f191-385: "Do you know what you cost me?... Love was never part of the design." (whips left onto V-1, defensive fury)
  // f394-456: "And you turned out to be the one mistake with my name on it." -> MOTIVATED CUTAWAY TO V-1's broken hope!
  // f466-535: "A scientist corrects his mistakes. He doesn't multiply them." (tighter chiaroscuro CU on rattled Victor)
  // f544-557: "Pull the plug." (whips right toward Assistant with motivated camera push)
  if(f>=394 && f<=456){
    const cf=f-394, ct=cf/62;
    const hurt=beat(cf,4,36);
    const blinkHit=1-.92*beat(cf,10,14)*(1-beat(cf,16,22));
    const v1CutPose:BenPose={
      atem:breath(f,1)*.30,kopfDrehung:.58-.08*hurt,kopfNeigung:1.8+2.6*hurt,koerperNeigung:.8-.9*hurt,
      blickX:.80-.10*hurt,blickY:.06+.18*hurt,augenOffen:(.98-.14*hurt)*blinkHit,
      brauenHoehe:.34+.34*hurt,brauenWinkel:.42+.44*hurt,
      mundKurve:-.24-.34*hurt,mundOffen:.06*(1-beat(cf,22,42)),mundBreite:.84,
      armLinksSchulter:6,armRechtsSchulter:6
    };
    return <NightLab {...stageVars} x={S1.x+42-7*ct} y={334+3*hurt} zoom={4.16+.24*ease(ct)} led={pulse(f+8)}
      display={<PartBMonitor state="sync" progress={1} frame={f}/>}>
      <ActorB who="v1" {...S1} turned yaw={.22} pose={v1CutPose} rim={.30+.48*pulse(f+8)} curl={.35*(1-hurt)}/>
    </NightLab>;
  }

  const dread=beat(f,18,124), panic=beat(f,118,182);
  const pivot=beat(f,182,194), toBoy=beat(f,185,205);
  const bitter=beat(f,335,392), hardEnd=beat(f,457,510);
  const toLew=beat(f,534,544), headToLew=beat(f,536,552);
  const gaze=mix(mix(.70,-.90,pivot),.90,toLew);
  const heat=dread*(1-.38*toBoy)+.25*panic*(1-toBoy);
  const fury=toBoy*(1-.12*toLew);
  const rattle=Math.sin(f*.42)*(.7*panic*(1-toBoy)+.5*hardEnd);
  const headYaw=mix(mix(.46,-.64,toBoy),.72,headToLew);
  const bodyYaw=mix(mix(.26,-.36,toBoy),.38,headToLew);
  const pose:BenPose={
    atem:breath(f,.15)*(.55+.40*heat+.25*hardEnd),
    kopfDrehung:headYaw,
    kopfNeigung:1.4+heat*2.8-fury*4.8+bitter*1.2-1.8*hardEnd+rattle*.4,
    koerperNeigung:1.2*heat-2.6*fury+2.8*headToLew,
    blickX:gaze,blickY:mix(mix(.62,-.04,pivot),.08,toLew),
    augenOffen:breathEyes(f,.84+.34*heat-.10*fury+.08*hardEnd,57),
    brauenHoehe:.18+.34*heat-.78*fury-.12*hardEnd,
    brauenWinkel:-.04+.62*heat-1.08*fury-.15*hardEnd,
    irisSkala:1-.20*heat-.08*hardEnd,
    mundKurve:.36*(1-dread)-.26*heat-.28*fury,
    mundAsymmetrie:.28*(1-dread)-.14*fury,
    mundOffen:m*(.74+.14*fury),mundBreite:shape(f,m,.96+.08*fury),
    gruebchen:t<.11,zaehne:m>.52,
    armLinksSchulter:7+8*fury,armLinksEllbogen:-12-16*fury,
    armRechtsSchulter:-5+10*fury+8*headToLew,armRechtsEllbogen:20-26*fury-14*headToLew
  };
  const push=1-(1-t)*(1-t)*(.64+.36*(1-t));
  const snapZoom=.16*headToLew;
  return <NightLab {...stageVars} x={BOSS.x+28-36*toBoy+26*headToLew} y={344-22*push} zoom={3.20+1.10*push+snapZoom}
    display={<PartBMonitor state="sync" progress={1} frame={f}/>}>
    <ActorB who="victor" {...BOSS} turned yaw={bodyYaw} pose={pose} halfLight={.86+.12*push}/>
  </NightLab>;
}

function CableDoubt(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-17");
  const touch=beat(t,.01,.28),look=beat(t,.30,.52),stall=beat(t,.70,.92);
  const x=LEW.x-4*touch,breathing=breath(f,2)*.5;
  const shoulder=pt(x+108*LEW.k,LEW.y+(-656-breathing*4)*LEW.k);
  // Converge wrist directly onto the V-2 cable connector socket (1689, 612) with subtle nervous tremor.
  const wrist=between(pt(1716,584),pt(1699,604),touch);
  wrist.x+=Math.sin(f*.48)*.85*touch;
  wrist.y+=Math.cos(f*.37)*.55*touch-.8*stall;
  const angle=-36+touch*10;
  const pose:BenPose={atem:breathing,kopfDrehung:mix(.28,-.64,look),kopfNeigung:mix(4.2,-3.0,look),
    koerperNeigung:1.8*(1-look)-1.6*look,
    blickX:mix(.40,-.90,look),blickY:mix(.92,.10,look),augenOffen:breathEyes(f,.87+.12*look,17),
    brauenHoehe:.36+.24*look,brauenWinkel:.72,mundKurve:-.58,mundOffen:m*.8,mundBreite:shape(f,m,.90),
    armLinksSchulter:8,armLinksEllbogen:-12};
  return <NightLab {...stageVars} x={1517+8*touch} y={428+4*touch} zoom={2.50+.05*touch} led={pulse(f)}
    display={<PartBMonitor state="sync" progress={1} frame={f}/>} foreground={<>
      <PartBPhoneOnDesk/>
      <ReachB who="assistant" s={shoulder} w={wrist} k={.66} bend={-1}/>
      <HandB who="assistant" w={wrist} angle={angle} open={.48-.36*touch} k={.92}/>
      {/* Cable segment & plug visibly gripped between palm back and fingers front, matching 4.27 socket. */}
      <path d="M1671 624Q1678 625 1687 615" fill="none" stroke="#101827" strokeWidth="5.8" strokeLinecap="round"/>
      <path d="M1672 622.5Q1678 623.5 1686.5 614.2" fill="none" stroke="#485a68" strokeWidth="1.0" strokeLinecap="round"/>
      <rect x="1684" y="608.5" width="12.5" height="9.5" rx="1.6" fill="#2b4154"/>
      <path d="M1687 609.8v7m3.2-7v7" stroke="#152233" strokeWidth="1.0"/>
      <HandB who="assistant" w={wrist} angle={angle} open={.48-.36*touch} k={.92} part="front"/>
    </>}>
    <ActorB who="assistant" x={x} y={LEW.y} k={LEW.k} yaw={mix(.14,-.24,look)} pose={pose} workingArm/>
  </NightLab>;
}
function Ultimatum(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-18");
  const attack=beat(t,.02,.24),cut=beat(t,.43,.70);
  const pose:BenPose={atem:.16,kopfDrehung:.66,kopfNeigung:-2.2-1.8*attack+1.35*cut,koerperNeigung:2.4*attack,
    blickX:.91,blickY:.03,augenOffen:.86-.09*attack,brauenHoehe:-.56-.15*attack,brauenWinkel:-.83,
    mundKurve:-.53,mundBreite:shape(f,m,1.08),mundOffen:m*.94,zaehne:m>.37,
    irisSkala:.91,armRechtsEllbogen:14};
  return <NightLab {...stageVars} x={BOSS.x+25} y={319} zoom={4.23+.15*attack} >
    <ActorB who="victor" {...BOSS} turned yaw={.30} pose={pose} halfLight={1}/>
  </NightLab>;
}
function Plea(s:ShotProps){
  const f=s.frame,t=norm(f,s.frames),m=lip(s,"S4-19");
  const instant=beat(t,0,.17),plead=beat(t,.32,.61);
  const pose:BenPose={atem:breath(f,1.3)*.35,kopfDrehung:.58,kopfNeigung:3-3.6*instant+1.32*plead,
    koerperNeigung:1.8*plead,
    blickX:.84,blickY:mix(.52,-.23,beat(t,.02,.13)),augenOffen:breathEyes(f,1.04+.42*instant-.11*plead,95),
    brauenHoehe:.36+.60*instant,brauenWinkel:.47+.72*plead,mundOffen:Math.max(m*.64,.045*plead),mundKurve:-.52-.36*plead,
    mundBreite:shape(f,m,.81),armLinksSchulter:8,armRechtsSchulter:7};
  return <NightLab {...stageVars} x={S1.x+54-13*instant} y={329+4*plead} zoom={4.08+.21*instant}
    led={pulse(f+10)}><ActorB who="v1" {...S1} turned yaw={.22} pose={pose} rim={.35+.30*pulse(f+10)} /></NightLab>;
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
