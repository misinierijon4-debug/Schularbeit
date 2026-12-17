import {AbsoluteFill, Audio, Sequence, staticFile, useCurrentFrame} from "remotion";
import {Labor} from "./sets/labor/Labor";
import {ComputerInsertS1, LabDisplayS1} from "./sets/labor/ComputerDisplayS1";
import {blink, dialog, frueher, jetzt, kurve, sturz} from "./Regie";
import {start} from "./Schnitt";
import {ein, mix, lewisTasten, VanceEarly, VictorEarly, v1Arm} from "./RevisionEarlyActing";
type Key = [number, number];
const sprung = (f:number,...p:Key[]) => kurve(f,...p);
type Glied = ReturnType<typeof v1Arm>;

function Boot() {
  const f=useCurrentFrame();
  return <ComputerInsertS1 mode="boot" frame={f} frames={start[7] - start[6]}/>;
}
function Erwachen({f}:{f:number}) {
  const lid = sprung(f,[0,.01],[5,.02],[8,.46],[11,1.11],[13,1.02],[17,.09],[19,.25],[22,.91],[26,1.09]);
  const look = sprung(f,[5,-.13],[9,-.25],[12,-.61],[17,-.55],[19,.14],[23,.54],[26,.24]);
  return <svg width="1920" height="1080" viewBox="0 0 1920 1080">
    <rect width="1920" height="1080" fill="#060e14"/>
    <g opacity={ein(f,0,5)}>
      <Labor tageslicht kamera={{x:940+3*look,y:400+3*(1-lid),k:16.4+.18*lid}} figuren={{
        vance:{aus:true},assistant:{aus:true},victor:{aus:true},
        v1:{locke:1.6*lid,pose:{
          augenOffen:lid, kopfNeigung:-4.2+3.3*ein(f,8,23), koerperNeigung:-3,
          blickX:look, blickY:.42-.71*ein(f,7,12),
          brauenHoehe:.12+.63*lid,brauenWinkel:.30-.43*lid,
          mundOffen:.15*ein(f,10,18), mundBreite:.76,
        }},
      }}/>
    </g>
  </svg>;
}

const PALM = "#e9ac86";
const SKIN_SHADOW = "#c87c60";
function Finger({x,y,len,w,angle,bend}:{x:number,y:number,len:number,w:number,angle:number,bend:number}){
 const straight=1-.46*bend,r=w*.43,L=len*straight,tip=12*bend;
 return <g transform={`translate(${x} ${y}) rotate(${angle})`}>
   <path fill={PALM} d={`M${-w*.53} 17L${-w*.5} ${-L*.42}Q${-w*.49} ${-L*.63} ${tip*.52-r} ${-L+r}Q${tip-r} ${-L} ${tip} ${-L}Q${tip+r} ${-L} ${tip+r} ${-L+r}L${tip*.36+w*.47} ${-L*.41}L${w*.53} 15Z`}/>
   <path d={`M${-r*.70} ${-L*.43}Q0 ${-L*.40+3} ${r*.68} ${-L*.43-1}M${tip*.62-r*.52} ${-L*.70}Q${tip*.66} ${-L*.68+2} ${tip*.65+r*.58} ${-L*.70+1}`}
       stroke={SKIN_SHADOW} strokeWidth="2.6" strokeOpacity={.49 + .27*bend} fill="none" strokeLinecap="round"/>
 </g>;
}
function BlickHand({seite,f}:{seite:1|-1,f:number}){
 const t=f-(seite===1?10:0);
 const auf=sprung(t,[43,0],[56,.17],[69,.67],[81,1],[95,.94],[113,.85]);
 const roll=sprung(t,[48,-13],[69,-19],[84,2],[98,7],[112,-2]);
 const settle=ein(t,87,115), soft=ein(t,70,95);
 const x=960+seite*mix(514,330,auf)+(seite===1?21*settle:-19*settle);
 const y=1453-735*auf+(seite===1?39:0)+7*Math.sin(t/9)*soft;
 const k = (seite === 1 ? .94 : 1)*(1+.07*auf);
 const finger=[
  {x:-76,y:-65,len:112,w:41,angle:-22,delay:10},
  {x:-37,y:-86,len:147,w:44,angle:-9,delay:1},
  {x:7,y:-96,len:159,w:46,angle:2,delay:0},
  {x:53,y:-83,len:140,w:44,angle:13,delay:3},
 ];
 return <g transform={`translate(${x} ${y}) rotate(${seite*roll}) scale(${-seite*k} ${k})`}>
   <path fill={PALM} d="M-64 79Q-66 158-86 254L-110 455L114 479Q107 303 89 230L64 80Z"/>
   <path fill={SKIN_SHADOW} d="M-64 82Q-66 158-86 254L-110 455L-89 458L-60 258Q-47 155-49 88Z"/>
   <path fill={PALM} d="M-66 105Q-82 70-90 29L-96-66Q-91-97-56-100Q-9-110 48-101Q82-90 86-67L83-7Q96 51 73 79L64 109Z"/>
   <path fill={SKIN_SHADOW} opacity=".81" d="M-92-68Q-87 37-67 60Q-47 92-48 108L-66 105Q-87 63-92 19L-96-66Z"/>
   {finger.map(d=>{
     const s=ein(t,61+d.delay,82+d.delay);
     const curl=(.53-.54*s)+.29*(ein(t,89+d.delay,97+d.delay)-ein(t,102+d.delay,114+d.delay));
     return <Finger key={d.x} x={d.x} y={d.y} len={d.len} w={d.w}
        angle={d.angle*(.43+.66*s)-4*curl} bend={Math.max(0,curl)}/>;
   })}
   <g transform={`rotate(${-21+29*ein(t,64,91)-10*settle} 51 59)`}>
     <path fill={PALM} d="M38 92Q44 42 74 8L116-35Q139-64 153-58Q166-51 163-36Q161-24 148-8L121 36Q98 76 74 86Z"/>
     <path fill={SKIN_SHADOW} opacity=".71" d="M83 69Q91 47 115 21M117-17Q128-15 139-8Q130-14 117-17Z"/>
   </g>
   <path fill={SKIN_SHADOW} d="M70 9Q26 27 14 79Q19 35 70 9M-74-28Q-36-1 22-14Q-34 9-74-28M-38 86Q-12 94 8 83Q-1 96-38 86"/>
 </g>;
}
function Blick() {
 const f=useCurrentFrame();
 if(f<27)return <Erwachen f={f}/>;
 const open=ein(f,29,57), clear=ein(f,36,83), move=ein(f,62,106);
 const glitch=[27,28,34,35].includes(f);
 return <svg width="1920" height="1080" viewBox="0 0 1920 1080">
   <defs>
     <filter id="s1-pov-focus" x="-4%" y="-7%" width="108%" height="114%">
       <feGaussianBlur stdDeviation={18-14*clear}/>
     </filter>
     <linearGradient id="s1-pov-val" x1="0" y1="0" x2="0" y2="1">
       <stop stopColor="#0d1e24" stopOpacity=".66"/>
       <stop offset=".34" stopColor="#203d42" stopOpacity="0"/>
       <stop offset=".74" stopColor="#203d42" stopOpacity="0"/>
       <stop offset="1" stopColor="#0e171f" stopOpacity=".38"/>
     </linearGradient>
   </defs>
   <rect width="1920" height="1080" fill="#050b0f"/>
   <g opacity={open} filter="url(#s1-pov-focus)">
     <Labor tageslicht szene="leer" stuhl={false} kamera={{x:949+22*move,y:323+15*move,k:1.67+.04*move}}/>
     <rect width="1920" height="1080" fill="#f7fcf0" opacity={(.54-.46*clear)*open}/>
   </g>
   {glitch && <g>
     {[96,214,347,510,714,906].map((y,i)=><rect key={y} x={i%3===0?0:125+(i%2)*413} y={y+(f%2)*19}
       width={i%3===0?1920:892} height={i===2?17:5} fill={i%2===0?"#659d9a":"#8e6267"} opacity={.27+i*.055}/>)}
   </g>}
   <rect width="1920" height="1080" fill="url(#s1-pov-val)"/>
   <BlickHand f={f} seite={-1}/>
   <BlickHand f={f} seite={1}/>
 </svg>;
}

const arm = (side:1|-1, a:Glied, old:Partial<Record<"armLinksSchulter"|"armLinksEllbogen"|"armRechtsSchulter"|"armRechtsEllbogen",number>>,w:number) =>
 side===1
  ? {armLinksSchulter:mix(old.armLinksSchulter??0,a[0],w),armLinksEllbogen:mix(old.armLinksEllbogen??0,a[1],w)}
  : {armRechtsSchulter:mix(old.armRechtsSchulter??0,a[0],w),armRechtsEllbogen:mix(old.armRechtsEllbogen??0,a[1],w)};

function Sturz() {
  const f=useCurrentFrame(), regie=sturz(f), v1=regie.figuren!.v1!;
  const k=(...p:Key[])=>sprung(f,...p);
  const x=k([0,960],[20,960],[27,925],[33,868],[38,794],[44,713],[49,691],[60,689],[71,687]);
  const y=k([0,995],[18,995],[27,1005],[34,1048],[38,1123],[43,1283],[44,1324],[47,1382],[51,1393],[57,1374],[71,1380]);
  const tilt=k([0,-4],[7,2],[17,-2],[25,-8],[31,-13],[38,-28],[44,-42],[48,-43],[54,-33],[71,-26]);
  const atem=k([0,.22],[5,.78],[12,.56],[23,.28],[34,.65],[44,.14],[52,.27],[70,.59]);
  const reach=k([26,0],[32,.74],[37,.95],[42,.5],[45,.23],[49,0],[58,.45],[71,.66]);
  const brake=k([30,0],[38,.44],[43,.8],[49,1],[60,.87],[71,.83]);
  const left=v1Arm(1,[k([30,845],[39,838],[45,792],[60,783],[71,794]),k([30,604],[40,672],[47,773],[61,748],[71,734])],[x,y],tilt,.93,atem);
  const right=v1Arm(-1,[k([33,749],[41,651],[46,581],[54,568],[71,573]),k([33,852],[41,983],[45,994],[54,992],[71,992])],[x,y],tilt,.93,atem);
  const linksX = k([0,904],[21,904],[31,803],[39,803],[44,742],[48,682],[71,681]);
  const rechtsX = k([0,1015],[32,1015],[42,960],[46,907],[59,891],[71,891]);
  const ly = k([0,995],[21,995],[26,979],[31,995],[40,995],[46,976],[51,995],[71,995]);
  const ry = k([0,995],[34,995],[40,974],[45,996],[71,996]);
  const swing = ein(f,28,48);
  const lkx = k([0,888],[25,875],[35,786],[44,740],[49,695],[71,692]);
  const rkx = k([0,1031],[33,976],[42,893],[51,859],[71,855]);
  const kneel=k([0,725],[20,725],[33,788],[39,865],[43,952],[48,977],[56,970],[71,962]);
  const low = f>=44;
  const step=ein(f,23,40), recoil=ein(f,36,44);
  const victor=regie.figuren!.victor!;
  const assistant=regie.figuren!.assistant!;
  return <Labor tageslicht {...regie}
    kamera={low ? {x:728+4*k([44,1],[45,-.53],[48,.26],[51,0]),y:704+8*k([44,1],[47,-.39],[51,0]),k:2.37+.08*ein(f,48,70)} :
      {x:956-33*step,y:533+14*step,k:1.03+.045*step}}
    display={<LabDisplayS1 mode="sync" frame={f}/>}
    figuren={{
      ...regie.figuren,
      victor: {...victor,pose:{...victor.pose,armLinksEllbogen:-129+9*recoil,armRechtsEllbogen:-133+13*recoil,
          koerperNeigung:.4+2.2*recoil,augenOffen:(victor.pose?.augenOffen??1)*(.83+.15*recoil)}},
      assistant:{...assistant,pose:{...assistant.pose,blickX:-.36-.66*ein(f,37,51),blickY:.78-.28*ein(f,37,52)}},
      v1:{...v1,x,y,bodenY:(995-y)/.93,sitzend:true,
        beine:{
          links:{knieX:(lkx-x)/.93+75,knieY:(kneel-y)/.93+283,fussX:(linksX-x)/.93+57,fussY:(ly-y)/.93,winkel:k([0,0],[22,0],[27,-16],[32,0],[44,21],[48,-8],[56,0])},
          rechts:{knieX:(rkx-x)/.93-75,knieY:(kneel-14*swing-y)/.93+283,fussX:(rechtsX-x)/.93-57,fussY:(ry-y)/.93,winkel:k([0,0],[32,0],[41,28],[46,4],[53,0])},
        },pose:{...v1.pose,koerperNeigung:tilt,atem,
          kopfDrehung:k([0,.19],[14,.56],[27,-.47],[43,-.28],[51,.41],[71,.70]),
          kopfNeigung:k([0,-7],[4,7],[10,5],[21,-1],[31,8],[42,16],[47,-3],[63,11],[71,12]),
          blickY:k([0,.81],[10,.58],[23,.88],[38,.88],[47,.50],[57,.04],[71,-.59]),
          ...arm(1,left,v1.pose??{},reach),...arm(-1,right,v1.pose??{},brake),
        }},
    }}/>;
}
function Dialog({i}: {i:number}) {
 const f=useCurrentFrame(), old=dialog(i,f),g=frueher(5+i,f);
 const k=(...p:Key[])=>sprung(g,...p);
 const fig=old.figuren!;
 if(i===0){
   const p=fig.vance!.pose!, dead=k([0,0],[15,0],[26,1],[70,.92],[109,.2]);
   const breath=.33+.10*Math.sin(f/24);
   return <Labor tageslicht {...old} kamera={{x:316+7*dead,y:353,k:3.1+.07*dead}}
    figuren={{...fig,vance:{aus:true}}} vorne={<VanceEarly schief={.26+.37*dead}
      pose={{...p,atem:breath,kopfDrehung:.28+.24*dead,kopfNeigung:7-6*dead,blickX:.91-.08*dead,blickY:.91-.95*dead,
        mundKurve:-.22+.16*dead,augenOffen:blink(f,jetzt(5,34),jetzt(5,87))*(.71+.11*dead)}} links="support"/>}/>;
 }
 if(i===1){
   const p=fig.assistant!.pose!, away=k([46,0],[53,.44],[60,1],[79,1],[91,.2],[107,.67],[130,.1]);
   const breath=.32+.18*k([0,.31],[45,0],[53,1],[76,.52],[126,.76]);
   const tilt=-3.3+3.1*k([46,0],[58,.7],[68,1],[95,.7],[129,.33]);
   const hands=lewisTasten(113,{tilt,breath,release:.71*away});
   return <Labor tageslicht {...old} kamera={{x:1600-6*away,y:400-6*away,k:2.9+.13*away}}
     display={<LabDisplayS1 mode="sync" frame={f}/>} figuren={{...fig,
       assistant:{pose:{...p,...hands,koerperNeigung:tilt,atem:breath,blickY:.93-1.04*away,
          blickX:-.54-.44*away,brauenWinkel:.11+.54*away,kopfDrehung:-.24-.48*away}},
     }}/>;
 }
 const p=fig.victor!.pose!;
 const mask=k([0,0],[23,.19],[39,.36],[61,.84],[91,.77],[105,.24],[122,.91],[150,.94],[167,.35]);
 const glance=k([0,1],[6,.48],[23,.48],[28,1],[58,.93],[69,.46],[82,.46],[92,.97],[113,.61],[142,.66],[160,1]);
 const inhale=k([0,.17],[10,.52],[24,.49],[40,.23],[80,.16],[96,.78],[107,.98],[123,.29],[149,.18],[168,.3]);
 return <Labor tageslicht {...old}
   display={<LabDisplayS1 mode="sync" frame={f}/>}
   kamera={{x:1249-15*k([0,0],[167,1]),y:336+4*glance,k:3.04+.17*k([18,0],[151,1])}}
   figuren={{...fig,victor:{aus:true}}}
   vorne={<VictorEarly pose={{...p,atem:inhale,kopfNeigung:-4+4*mask-2.8*glance,kopfDrehung:-.22-.57*glance,
      blickX:-.36-.63*glance, blickY:.77*glance-.12, mundAsymmetrie:.38*mask,mundKurve:-.23+1.05*mask,
      gruebchen:mask>.66,brauenHoehe:.21+.24*inhale,brauenWinkel:.5-.23*mask,
      schweissWeg:k([16,0],[53,.16],[74,.29],[95,.49],[112,.81],[129,1]),
      armLinksSchulter:22+6*inhale,armLinksEllbogen:-127-11*inhale,armRechtsSchulter:24+3*mask,armRechtsEllbogen:-131+12*inhale}}
      links="pinch" rechts="release"/>}/>;
}
export function Testlabor() {
  return <Probe ton />;
}
export function Probe({ ton = false }: { ton?: boolean }) {
  const cuts = [6, 7, 8, 9, 10, 11, 12].map((nr) => start[nr] - start[6]);
  return (
    <AbsoluteFill style={{ background: "#10191c" }}>
      {ton && (
        <Audio src={staticFile("ton/Szene1.wav")} trimBefore={start[6]} />
      )}
      {[
        <Boot />,
        <Blick />,
        <Sturz />,
        <Dialog i={0} />,
        <Dialog i={1} />,
        <Dialog i={2} />,
      ].map((shot, i) => (
        <Sequence
          key={i}
          name={"1." + String(i + 6).padStart(2, "0")}
          from={cuts[i]}
          durationInFrames={cuts[i + 1] - cuts[i]}
        >
          {shot}
        </Sequence>
      ))}
    </AbsoluteFill>
  );
}

