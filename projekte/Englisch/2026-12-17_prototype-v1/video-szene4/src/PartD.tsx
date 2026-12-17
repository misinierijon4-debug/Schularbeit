import {NightLab} from './NightLab';
import {WideV1D,GradeD} from './PartDTurn';
import {ReachB,PartBPhoneOnDesk} from './PartBRig';
import {LaptopProp} from './PartCActor';
import type {ShotProps} from './ShotProps';
import type {BenPose} from './figuren/Ben';
import {PortraitD,BenSeatedD,RunnerD,VanceTorsoD,AppealPalmD,plantedD,type Soles,ease,mix,sat,wave,lid} from './PartDPeople';
import {FinaleCard,FingerD,CloseLidD,ScreenD} from './PartDMacro';

const room={book:true,kabel:false,led:0,laptop:false};
const peak=(p:number,mid:number,wd:number)=>Math.exp(-Math.pow((p-mid)/wd,2));
const feeling=(f:number,lead=0)=>.42+.23*wave(f,lead);
const val=(op:(id:string,f:number)=>number,id:string,f:number)=>sat(op(id,f));
function VanceAppeal({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-27',f),back=ease(.37,.54,p),name=ease(.65,.94,p);
 const x=276,y=895,k=.86,reach=ease(.055,.28,p)*(1-.54*name),sh={x:x+k*78,y:y-k*538},w={x:390+106*reach,y:590-125*reach+6*back};
 const pose:BenPose={blickX:.91-.44*peak(p,.47,.045),blickY:-.14+.26*back,kopfDrehung:.6,kopfNeigung:-4+5.0*reach+2.6*peak(p,.48,.12),augenOffen:lid(f,49,121)*(.98+.2*peak(p,.31,.14)),atem:feeling(f),brauenWinkel:.46+.3*name,brauenHoehe:.36+.46*peak(p,.32,.14),mundKurve:-.20-.16*name,mundOffen:m*(.38+.10*peak(p,.31,.13)),mundBreite:.85+.12*m,armRechtsSchulter:7,armRechtsEllbogen:-18};
 const angle=-11-15*reach;
 return <NightLab {...room} x={386+7*name} y={439-6*reach} zoom={2.25+.085*ease(.08,.74,p)} light={.87} lamp={.92} desk={false}>
   <VanceTorsoD x={x} y={y} k={k} pose={pose}/>
   <ReachB who="vance" s={sh} w={w} k={k} bend={1}/><AppealPalmD x={w.x} y={w.y} angle={angle} open={.2+.65*reach}/>
 </NightLab>;
}
function NoName({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-28',f);
 const recall=ease(.27,.40,p)*(1-ease(.55,.75,p)),answer=ease(.65,.83,p);
 const pose:BenPose={blickX:-.88+.48*recall,blickY:.05+.84*recall,kopfDrehung:-.63,augenOffen:lid(f,71)*(.87-.15*recall+.04*answer),brauenHoehe:-.14+.21*recall,brauenWinkel:-.25+.52*recall-.12*answer,mundOffen:m*(.50+.06*answer),mundBreite:.88+.15*m,mundKurve:-.15-.13*recall,kopfNeigung:-1.8-2.0*recall+.7*answer};
 return <NightLab {...room} x={1411+11*answer} y={332+3*recall} zoom={3.86+.25*ease(.14,.86,p)} light={.78} lamp={.84} chair={false}>
   <PortraitD who="v1" x={1465} y={303+2.0*wave(f)} k={.765} lean={-1.6} pose={pose}/>
   <LaptopProp x={1357} y={424} turn={1}/>
 </NightLab>;
}
function InChair({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-29',f),offer=ease(.13,.41,p),fade=ease(.66,.93,p);
 const pose:BenPose={blickX:.38+.42*offer,blickY:.48-.86*offer+.15*fade,kopfDrehung:.42,kopfNeigung:-6+6.6*offer-1.5*fade,koerperNeigung:1.9-2.9*offer,augenOffen:lid(f,48)*(.77+.16*offer-.04*fade),atem:.42+.22*wave(f),brauenHoehe:.20+.14*offer,brauenWinkel:.79,mundKurve:-.39,mundOffen:m*.52,mundBreite:.85+.09*m,braueLinksWinkel:.70,braueRechtsWinkel:.49,armLinksSchulter:10,armLinksEllbogen:-54,armRechtsSchulter:12,armRechtsEllbogen:-21,irisSkala:.93,zaehne:false};
 return <NightLab {...room} x={1005-9*offer} y={523-10*offer} zoom={1.85+.10*offer} light={.84} lamp={.92}>
   <BenSeatedD pose={pose}/>
 </NightLab>;
}
function Facing({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-30',f),arrive=ease(0,.27,p),stay=ease(.44,.67,p),close=ease(.73,.92,p);
 const vp:BenPose={blickX:-.95+.13*peak(p,.54,.11),blickY:.52-.16*arrive-.14*stay,kopfDrehung:-.73,kopfNeigung:-2.8-1.6*arrive,augenOffen:lid(f,109)*(.87-.08*close),brauenHoehe:-.11+.18*stay,brauenWinkel:-.30+.19*peak(p,.55,.13),mundOffen:m*(.55-.05*close),mundBreite:.88+.12*m,mundKurve:-.18};
 const bp:BenPose={blickX:.81-.16*peak(p,.43,.09),blickY:-.75+.16*arrive,kopfDrehung:.58,kopfNeigung:-4.8+.7*wave(f,17),augenOffen:lid(f,55,164)*(.92+.20*arrive-.13*stay),brauenHoehe:.47,brauenWinkel:.76,braueLinksWinkel:.69,mundOffen:.08+.035*wave(f,42),mundBreite:.87,mundKurve:-.34,irisSkala:.82,zaehne:false};
 return <NightLab {...room} x={1058-7*arrive-3*close} y={378+11*arrive} zoom={3.23+.14*arrive+.13*close} light={.72} lamp={.83} desk={false}>
   <PortraitD who="ben" x={957-3.4*arrive} y={402+2.5*stay} k={.84} pose={bp} lean={-1.7*arrive}/>
   <PortraitD who="v1" x={1223-101*arrive-10*close} y={304+43*arrive+4*stay} k={.785} pose={vp} lean={-5.8-1.7*arrive}/>
 </NightLab>;
}
function PairWide({f,power,dim}:{f:number,power:number,dim:number}){
 const pose:BenPose={blickX:.86,blickY:-.55,brauenWinkel:.77,brauenHoehe:.37,augenOffen:lid(f,56)*.89,kopfDrehung:.46,kopfNeigung:-3.9,koerperNeigung:-.7,armLinksSchulter:10,armLinksEllbogen:-49,armRechtsSchulter:11,armRechtsEllbogen:-22,mundKurve:-.31,mundOffen:.07,irisSkala:.84,atem:feeling(f,9)};
 const vx=1191,vy=951,k=.96;
 return <><path d="M892 989Q960 981 1034 989L1063 997Q960 1007 857 997ZM1092 950Q1169 940 1233 948L1319 956Q1197 969 1092 957Z" fill="#060d1a" fillOpacity={.3+.23*power}/>
   <BenSeatedD pose={pose} shade={dim*.77+.23*power}/>
   <GradeD factor={Math.min(1,.80+.19*power)}><g transform={`translate(${vx} ${vy}) scale(${k})`}><WideV1D dark={power<.35} pose={{blickX:-.26,blickY:1.08,kopfDrehung:-.33,kopfNeigung:-2.2,brauenHoehe:-.18,brauenWinkel:-.24,augenOffen:.77,mundKurve:-.14,atem:.24+.06*wave(f),koerperNeigung:0}}/></g></GradeD>
   <GradeD factor={.73+.27*power}><LaptopProp x={vx-108} y={vy-526} turn={1}/></GradeD>
 </>;
}
// Occluding solids do not vanish when the practical light dies. Only the distant Assistant is behind these solids.
// World coordinates follow the exact canonical Stuhl and Tisch plates. Floor/shadow and light cones remain transparent.
function RearSetHoldoutD(){return <defs><mask id="D46rearSolids" maskUnits="userSpaceOnUse" x="0" y="0" width="1920" height="1080" style={{maskType:'luminance'}}>
 <rect width="1920" height="1080" fill="#fff"/><g fill="#000">
  <path d="M1391 651L1450 585H1857L1917 651V685H1391ZM1420 658H1453V922H1485V934H1409V922H1420ZM1860 658H1893V922H1904V934H1828V922H1860Z"/>
  <g transform="translate(960)"><rect x="-137" y="300" width="274" height="414" rx="53"/><rect x="-163" y="666" width="326" height="69" rx="22"/>
  <path d="M-124 731H124L102 755H-102ZM-151 915L-38 874H38L151 915V931H-151Z"/><rect x="-32" y="704" width="64" height="185" rx="9"/>
  {[-1,1].map(s=><g key={s} transform={`scale(${s} 1)`}><path d="M117 521H153V698H117Z"/><rect x="104" y="552" width="72" height="35" rx="11"/></g>)}</g>
 </g></mask></defs>}
function LossOfLight({frame:f}:ShotProps){
 const fail=1-ease(6,15,f),lamp=1-ease(7,11,f),ev=mix(.072,.91,fail),peer=mix(.45,1,fail);
 const run=ease(19,95,f),ax=mix(1640,521,run),axPow=ease(17,30,f)*(1-.70*ease(83,95,f));
 const vx=mix(276,299,ease(57,86,f)),vy=891-10*ease(52,88,f);
 return <NightLab {...room} x={960} y={540} zoom={1} light={ev} lamp={lamp} foreground={<g opacity={.15+.81*fail}><PartBPhoneOnDesk/></g>} behindChair={<>
   <RearSetHoldoutD/><g mask="url(#D46rearSolids)"><RunnerD who="lewis" x={ax} y={891-15*run} base={1} travel={1640-ax} power={axPow} look={.12+.78*run} mouth={0} dim={peer*.91} lean={-2} beat={wave(f,9)}/></g>
   <RunnerD who="vance" x={vx} y={vy} base={1.03} travel={276-vx} power={.16*ease(42,65,f)} look={.88} mouth={0} dim={peer*.98} beat={wave(f,1)}/>
 </>}>
   <PairWide f={f} power={fail} dim={.64+.36*fail}/>
 </NightLab>;
}
function Flight({frame:f,frames,mouthOpen}:ShotProps){
 // Behind the chair, NOT over it. They cross the threshold in perspective; the moving door then genuinely occludes them.
 const closeAt=Math.min(frames-12,Math.max(68,frames-22)),op=ease(10,31,f)*(1-ease(closeAt-8,closeAt+1,f));
 // The leader steps back first while Lewis is still reaching for Victor; their silhouettes separate.
 const ax=521-57*ease(18,53,f)-198*ease(51,85,f)-46*ease(76,92,f),ay=876-37*ease(21,51,f)-137*ease(54,88,f)-23*ease(80,92,f),ak=1-.06*ease(20,54,f)-.17*ease(54,87,f);
 const vx=299-39*ease(13,49,f)-94*ease(47,76,f)-22*ease(71,81,f),vy=881-48*ease(14,48,f)-149*ease(47,79,f)-8*ease(70,80,f),vk=1.03-.07*ease(14,48,f)-.20*ease(47,79,f);
 const release=ease(72,85,f);
 // All these marks are shoe soles in WORLD coordinates: in a stance the sole remains exactly fixed.
 const vsol:Soles=[
  plantedD(f,[322,885],[[8,19,296,869,18],[30,40,266,844,27],[49,59,222,789,35],[65,75,169,708,32],[77,86,158,681,17]]),
  plantedD(f,[277,876],[[19,30,272,852,20],[40,51,248,828,25],[57,68,185,746,35],[71,82,132,672,30]])];
 const asol:Soles=[
  plantedD(f,[540,884],[[8,19,521,877,13],[29,40,482,850,23],[50,61,435,823,28],[66,76,331,761,37],[80,91,238,689,34]]),
  plantedD(f,[501,872],[[19,30,496,860,17],[40,51,454,833,25],[58,69,362,789,33],[73,84,256,713,35],[87,95,211,676,18]])];
 // Offset each whole contact track to the correct side of the pelvis. Since the offset is constant, every planted shoe remains fixed.
 vsol[0][0]+=13;vsol[1][0]-=13;asol[0][0]+=14;asol[1][0]-=14;
 const am=val(mouthOpen,'S4-31',f),vm=val(mouthOpen,'S4-32',f),grip=ease(37,53,f)*(1-ease(70,80,f));
 const awake=ease(5,27,f)*(1-ease(78,93,f)),lc=402-310*op;
 const clip=(inside:boolean)=>inside?'url(#part-d-exit)':undefined;
 const ap=.28+.64*awake,atr=1119+(521-ax)*1.21;
 const abob=ap*(6.5-6.5*Math.cos(4*Math.PI*atr/225))+Math.max(-8,Math.min(18,(Math.max(asol[0][1],asol[1][1])-ay)/ak*.54));
 return <NightLab {...room} x={960} y={540} zoom={1} light={.072} lamp={false} offen={op} foreground={<g opacity=".11"><PartBPhoneOnDesk/></g>} behindChair={<>
  <defs><clipPath id="part-d-exit"><rect x={lc} y="160" width={Math.max(.01,402-lc)} height="596"/></clipPath></defs>
  {op>.008&&<><path d={`M${lc+1} 741H402L515 815H${Math.max(139,lc-26)}Z`} fill="#122535" fillOpacity={.52*op}/><path d={`M${lc+1} 173H402V741H${lc+1}Z`} fill="#122431" fillOpacity={.73*op}/><path d={`M400 175V736H${lc+2}`} stroke="#273e42" strokeWidth="1.1" fill="none" strokeOpacity={op*.72}/></>}
  <g clipPath={clip(ay<749)}><RunnerD who="lewis" x={ax} y={ay} base={ak} feet={asol} travel={atr} power={ap} look={.89-.34*release} mouth={am} beat={wave(f)} reach={ease(7,28,f)*(1-ease(73,85,f))} away={.30*ease(30,48,f)+.70*ease(48,68,f)} dim={.56}/></g>
  <g clipPath={clip(vy<747)}><RunnerD who="vance" x={vx} y={vy} base={vk} feet={vsol} travel={30+(299-vx)*1.34} power={.12+.86*awake} look={.84-.68*release} mouth={vm} dim={.62} beat={wave(f,22)} grip={grip} away={.82*ease(13,33,f)+.18*ease(69,78,f)} cuffX={(ax-vx-55*ak)/vk} cuffY={(ay+ak*(-335+abob)-vy)/vk}/></g>
 </>}>
  <PairWide f={f+96} power={0} dim={.64}/>
 </NightLab>;
}
function Alone({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-33',f),loss=ease(.36,.79,p);
 const bp:BenPose={blickX:-.93+.47*loss,blickY:.05+.42*loss,kopfDrehung:-.57+.20*loss,kopfNeigung:-3-.9*loss,brauenWinkel:.81,brauenHoehe:.30,augenOffen:lid(f,49)*(.86+.02*wave(f)),mundOffen:m*.41,mundBreite:.87+.11*m,mundKurve:-.42,zaehne:false,irisSkala:.83,braueRechtsWinkel:.47};
 return <NightLab {...room} x={921+3*loss} y={422+1.6*loss} zoom={3.83+.07*loss} light={.055} lamp={false} desk={false}>
 <GradeD factor={.82}><PortraitD who="ben" x={955} y={403+1.6*wave(f,1)} k={.84} dark pose={bp} lean={-1.4}/></GradeD>
 </NightLab>;
}
function EyeLevel({frame:f,frames,mouthOpen}:ShotProps){
 const p=f/Math.max(1,frames-1),m=val(mouthOpen,'S4-34',f),down=ease(0,.17,p),settle=ease(.13,.27,p),turn=ease(.08,.28,p),soft=ease(.34,.57,p),final=ease(.76,.90,p);
 const vy=mix(331,401,down)+2*Math.sin(Math.PI*settle)-1.4*final,vx=1194-54*down-3.5*settle;
 const bp:BenPose={blickX:-.55+1.38*turn,blickY:.48-.55*turn,kopfDrehung:-.4+.98*turn,kopfNeigung:-3.5+3.1*turn,augenOffen:lid(f,59,171)*(.84+.15*turn),brauenHoehe:.24+.13*final,brauenWinkel:.77,mundOffen:.042+.018*wave(f,11),mundBreite:.85,mundKurve:-.32,irisSkala:.86,zaehne:false};
 const vp:BenPose={blickX:-.93+.1*peak(p,.62,.06),blickY:.48-.51*down,kopfDrehung:-.65,kopfNeigung:-1.1-.9*down-.7*soft+.4*final,augenOffen:lid(f,86)*(.82+.07*soft),brauenHoehe:-.13+.20*soft,brauenWinkel:-.21+.38*soft-.21*final,mundOffen:m*(.51-.065*final),mundBreite:.89+.13*m,mundKurve:-.20+.13*soft-.13*final};
 return <NightLab {...room} x={1051+9*settle} y={390+31*down} zoom={3.16+.15*settle+.07*final} light={.052} lamp={false} desk={false}>
   <GradeD factor={.82}><PortraitD who="ben" x={956} y={403+.85*wave(f,36)} k={.84} pose={bp} dark lean={-1.6+.6*turn}/></GradeD>
   <GradeD factor={.91}><PortraitD who="v1" x={vx} y={vy} k={.785} pose={vp} dark lean={-5+2.2*settle}/></GradeD>
 </NightLab>;
}
export function PartD(props:ShotProps){
 const p=props.frame/Math.max(1,props.frames-1);
 switch(props.shot){
  case 40:return <VanceAppeal {...props}/>;
  case 41:return <NoName {...props}/>;
  case 42:return <InChair {...props}/>;
  case 43:return <Facing {...props}/>;
  case 44:return <ScreenD p={p}/>;
  case 45:return <FingerD p={p}/>;
  case 46:return <LossOfLight {...props}/>;
  case 47:return <Flight {...props}/>;
  case 48:return <Alone {...props}/>;
  case 49:return <EyeLevel {...props}/>;
  case 50:return <CloseLidD p={p}/>;
  case 51:return <FinaleCard/>;
  default:throw Error('Part D: unexpected shot '+props.shot);
 }
}
