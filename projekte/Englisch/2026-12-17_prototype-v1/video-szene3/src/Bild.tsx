import type {ReactNode} from 'react';
import {ParkHintergrund,Bank,VorderBaum,Buch,Einkaufstasche} from './sets/parkbank/Kulisse';
import {InsertBuch,InsertHandBank} from './sets/parkbank/Inserts';
import {parkPalette} from './sets/parkbank/Farben';
import {Finger,Person,body,move,walk,mix,ease,pulse,type Body} from './Spiel';
import shots from './cues.json';
type Cam=[number,number,number];
const lerp=(a:Cam,b:Cam,t:number):Cam=>[mix(a[0],b[0],t),mix(a[1],b[1],t),mix(a[2],b[2],t)];
export function Bild({s,f}:{s:number,f:number}){
const {len,start,cues}=shots[s-1],g=start+f,t=f/len,sin=Math.sin;
const e=(a:number,b:number)=>ease(f,a,b),beat=(a:number,b:number,c:number,d:number)=>pulse(f,a,b,c,d);
const cold=s>=26?1:s===25?e(12,101):0,p=parkPalette(cold),sun=s<5?.14:s<=8?.2+.13*(s-5+t):.73;
const props={p,sonnenstand:sun};
let cam:Cam=[960,514,1.15],front:ReactNode=null,back:ReactNode=null,insert:ReactNode=null;
const v=body('V',817,1),d=body('D',1110,1),l=body('F',1560);
let actors:Body[]=[d,v],behind=false;
const near=s>=13?1:0;
const smile=s<15?1:s===15?1-e(2,34):0;
v.lean=3-9*(1-smile);v.tilt=3*smile;
v.pose={blickX:.85,blickY:0,kopfDrehung:.64,mundKurve:smile*.76-.29*(1-smile),brauenWinkel:.13+.72*(1-smile),brauenHoehe:.25+.2*(1-smile)};
v.left=[755,662,32,.48];v.right=move([890,664,143,.41],[904,690,2,.07],near);
d.lean=-3;d.tilt=-4;d.pose={mundKurve:.44,brauenHoehe:.12};
d.left=[1023,690,178,.07];d.right=[1177,663,140,.43];
back=<Buch x={702} y={699} k={1.04} winkel={-5} schattenFarbe={p.schatten}/>;
if(s<=4){
 const come=s===1?beat(0,39,48,62)+e(69,113):1,go=s===4?e(0,68):0;
 const sit=s===4?e(65,97):0;
 const tap=s===3?beat(72,107,125,165):0;
 d.lean=s===3?-1.5:0;d.tilt=s===3?-3+5*beat(198,224,251,318):0;
 d.pose.mundKurve=.24+.39*tap;
 d.left=move([1044,661,14,.62],[1044,386,-46,-.95],tap);
 d.left[0]-=49*Math.sin(tap*Math.PI);
 d.left[1]+=5*beat(110,115,117,122);
 d.right=[1177,662,164,.57];
 if(s===1)d.left=move(d.left,[934,637,190,.05],beat(248,270,300,324));
 const approach=s===4?Math.min(1,f/68):0;
 Object.assign(v,body('V',308,sit));walk(v,308,745,approach,5);
 v.lean=mix(2+10*come,0,go)-9*(s===4?beat(55,73,81,98):0)-5*sit;
 v.tilt=mix(8*come,0,go)-4*(s===2?beat(45,64,78,101):0);
 v.pose={blickX:.91,blickY:.43,kopfDrehung:.58,brauenWinkel:.78,brauenHoehe:.25,mundKurve:-.46};
 if(s===1){v.pose.blickY-=1.4*beat(39,44,74,96);v.pose.blickX-=1.5*beat(38,42,60,74)}
 v.left=[v.x-62,v.y-54,9,.68];v.right=[v.x+92,v.y-92,222,.67];
 v.right=move(v.right,[v.x+88,v.y-18,132,.35],go);
 v.left=move(v.left,[v.x-73,v.y-20,44,.53],go);
 behind=true;actors=[v,d];back=null;
 front=<><Buch x={1110} y={668} k={1.31} winkel={-4}/><Finger h={d.right} side={1} r="D"/>{tap<.7&&<Finger h={d.left} side={-1} r="D"/>}</>;
 if(s===1){
 cam=[775+35*t,530,1.21+.18*t];
 const flight=ease(f,36,102),wing=sin(f*.79)*19;
 front=<>{front}<g transform={`translate(${546+554*flight} ${410-470*flight}) rotate(-28)`} fill="#542e23"><path d={`M-28 3L-9 -4L-24 ${wing-6}Q-6 ${wing-4} 3 -5Q11 -14 15 -7L23 -4L15 -2Q10 10 -8 3L-26 10Z`}/></g>
 {[0,1,2,3].map(i=><path key={i} d="M-9 0Q-2 -9 11 1Q0 8 -9 0" fill="#c56b2f" opacity={beat(40+i*5,50+i*5,140,159)} transform={`translate(${474+i*36+sin(f*.1+i)*24} ${262+4*(f-i*6)}) rotate(${f*5+i*64})`}/>)}</>
 } else if(s===2){cam=[443,328,2.73+.32*t];v.pose.blickY=.52-.59*beat(55,74,83,104)}
 else if(s===3)cam=[1070,398,2.92+.52*t];
 else cam=[818+79*t,536,1.14];
}
if(s===5||s===6){
 const pass=e(17,89),release=e(84,107),receive=e(18,65),settle=e(89,138);
 Object.assign(v,body('V',760,1));
 v.lean=-5+14*receive-8*settle;d.lean=-3-6*beat(12,61,83,124);
 v.pose={blickX:.69-.66*settle,blickY:1.32,kopfDrehung:.34,brauenWinkel:.34};v.tilt=3;
 const bx=1110-185*pass-154*settle,by=668-104*pass+32*settle;
 d.left=move([bx-62,by+9,13,.64],[1023,682,166,.26],release);
 d.right=move([bx+62,by-1,165,.68],[1177,669,143,.41],release);
 v.right=move([842,670,136,.44],[bx+43,by+25,-117,.55],receive);
 v.right[0]=Math.min(957,v.right[0]);
 v.left=move([691,671,28,.53],[bx-61,by+16,-13,.52],e(75,121));
 back=null;front=<><Buch x={bx} y={by} k={1.3} winkel={-4+7*pass}/><Finger h={d.right} r="D"/><Finger h={v.right} r="V"/><Finger h={v.left} r="V" side={-1}/></>;
 cam=[947-55*t,486,1.76+.15*t];
 if(s===6){insert=<InsertBuch/>;cam=[952,536,1.01+.095*t]}
}
if(s===7||s===8){
 const read=s===7,look=read?0:e(36,87),turn=read?0:e(63,132);
 const pos=(f+12)%53,row=Math.floor((f+12)/53)%4;
 v.lean=read?3:3-3*look;v.tilt=read?4:4-6*turn;
 v.pose={blickX:read?(pos/53-.5)*.8:turn*.9,blickY:1.69*(1-look),kopfDrehung:.62*turn,brauenHoehe:.16,mundKurve:.83*turn,augenOffen:1-.09*turn};
 d.tilt=-4+6*(beat(30,46,49,66)+beat(103,120,125,149));d.pose.mundKurve=.55;
 v.left=[738,662,0,.51];v.right=[899,660,180,.32];
 const px=782+80*beat(0,43,43,53),py=624+row*8-7*beat(42,47,49,53);
 if(read)v.right=[px+48,py+28,193,-.96];
 back=null;
 front=<><g transform="translate(818 641)">
 <path d="M-78 -29L0 -16L78 -29V30L0 41L-78 30Z" fill="#783631"/>
 {[-1,1].map(q=><g key={q} transform={`scale(${q} 1)`}><path d="M0 -19Q26 -36 73 -33V22Q27 21 0 34Z" fill={q>0?'#fff5cd':'#eddaae'}/>
 {[0,1,2,3,4].map(i=><path key={i} transform={`translate(0 ${i*8})`} d="M9 -14Q32 -22 62 -22" stroke="#ae9062" strokeWidth="2" fill="none"/>)}</g>)}</g>
 <Finger h={v.left} r="V" side={-1}/><Finger h={v.right} r="V"/></>;
 cam=read?[955-31*t,473,1.83+.18*t]:[859,470-54*t,2.09+.59*t]
}
if(s>=9&&s<=12){
 const ask=s===9?e(419,479):1;
 v.pose.mundKurve=.17-.43*ask;v.pose.brauenWinkel=.17+.38*ask;
 v.pose.blickX=.78;v.lean=2;
 if(s===9){
 cam=[957-34*t,466-41*t,1.77+.53*t];
 const offer=beat(173,219,264,298),question=e(436,512);
 v.pose.blickY=1.26*beat(183,216,274,309)-.3*beat(348,387,418,454);
 v.pose.blickX-=.65*beat(194,209,272,316);
 v.right=move(v.right,[965,559,-32,.04],offer);v.left=move(v.left,[769,552,-41,.25],beat(32,75,139,184));
 v.tilt=3+3*beat(295,343,419,459)-9*question;
 v.lean+=4*question;d.tilt-=4*beat(119,158,168,216)+3*beat(354,389,402,436);
 } else if(s===10){
 cam=[1084,396,3.54+.34*t];d.tilt=-4+5*beat(19,81,95,134)-3*e(190,275);d.pose.mundKurve=.17-.32*e(90,141);
 d.left=move(d.left,[993,509,210,.17],beat(108,158,190,258))
 } else if(s===11){
 cam=[840,368,3.99+.26*t];v.tilt=-6+9*e(33,79);v.pose.brauenWinkel=.78;v.pose.brauenHoehe=.42;
 } else {
 cam=[966,461,2.07-.29*t];d.tilt=-4+6*beat(4,23,29,60);d.right=move(d.right,[1148,518,227,.22],beat(141,179,220,286));
 v.right=move(v.right,[883,689,4,.09],e(244,318));v.pose.blickY=1.44*e(248,303);v.pose.mundKurve+=.83*e(229,316);
 }
}
if(s===13){
 if(f<56){insert=<InsertHandBank abstand={117*(1-e(0,39))}/>;cam=[963,588,1.11+.002*f]}
 else {cam=[963,437,1.78+.12*t];v.tilt+=4*beat(68,95,115,148);v.pose.blickY=1-e(56,78);d.tilt-=4*beat(150,166,171,193)}
}
if(s===14){
 cam=[994,439,1.89+.08*t];const proud=beat(5,32,89,127);d.tilt+=8*proud;d.lean+=4*proud;
 d.right=move(d.right,[1170,533,217,.16],proud);v.pose.brauenHoehe=.2+.33*e(66,90)
}
if(s===15){
 cam=[820-40*t,365,3.98+.23*t];v.tilt-=6*beat(26,41,48,68);v.pose.blickX=.79-1.42*beat(68,76,138,144);v.pose.blickY=.98*beat(49,72,140,164);v.right=move(v.right,[865,650,151,.76],e(87,152))
}
if(s===16||s===17||s===18){
 cam=[940,442,1.84];d.tilt=-4+8*beat(4,17,32,59);v.right=[865,650,151,.76];
 v.pose.blickY=-.24;v.pose.blickX=.87;v.tilt=-2;
 if(s===17){
 const pan=e(0,14),stop=e(39,53),anger=e(89,109);
 cam=lerp([940,442,1.84],[1571,517,1.28],pan);
 cam=lerp(cam,[1538,327,2.36],e(47,103));
 actors.push(l);walk(l,1920,1560,f/47,4);
 l.lean=-5+10*beat(38,49,53,70)-3*anger;l.tilt=-4+6*stop-6*anger;
 const swing=sin(f*Math.PI*4/47)*(1-stop);
 l.left=move([l.x-112+swing*24,616,99,.58],[1350,463,184,-.93],anger);
 l.right=[l.x+121,630+6*swing,85,.97];
 l.pose={blickX:-.95,kopfDrehung:-.78,blickY:.4,brauenHoehe:.72-1.35*anger,brauenWinkel:.66-1.5*anger,mundKurve:-.25,augenOffen:1.13-.21*anger};
 back=<>{back}<g transform={`translate(${l.right[0]} ${l.right[1]+18}) rotate(${-6*swing+15*beat(39,50,53,72)})`}><Einkaufstasche x={0} y={153} k={1.1} schattenFarbe="transparent"/></g></>;
 }
 if(s===18){
 const up=e(6,43),reach=e(9,39);
 d.y-=91*up;d.sit=1-up;d.lean=-3+13*beat(0,17,22,47)+6*up;d.tilt=-4+10*e(0,24);
 d.left=move(d.left,[1017,604,125,.3],up);d.right=move(d.right,[1343,420,-17,.03],reach);d.right[0]+=92*beat(8,21,24,39);d.right[2]=mix(140,-17,e(7,25));d.pose={mundKurve:-.38,brauenWinkel:.63};
 cam=[1145+61*up,466-100*up,2.02+.18*t];
 }
}
for(const a of actors){
 const k=g+({V:0,D:39,F:67}[a.r]),blink=Math.min(...[137,249,427].map(n=>Math.abs(k%461-n)));
 const cue=cues.find(c=>c.voice===({V:"Erijon2",D:"Daniel",F:"Lewis"}[a.r])&&f>=c.at&&f<c.at+c.mouth.length);
 const [open,width]=cue?.mouth[f-cue.at]??[0,1];
 a.pose.augenOffen=(a.pose.augenOffen??1)*ease(blink,0,2.8);
 a.pose.mundOffen=s===7&&a===v?.18*(1+sin(f*.59))*beat(13,23,158,177):open*(a===d?.48:a===l?1:.91);a.pose.mundBreite=width;
 a.breath=(1.4*sin(k*.069)+.45*sin(k*.19))*(cold&&a===v?0:1);
 a.tilt+=(cold&&a===v?0:1)*(.78*sin(k*.083)+open*1.65);
}
const shake=s>=17&&s<30?1:0;
const [cx,cy,z]=cam;
const blur=s===17?beat(0,5,9,15)*24:0;
const scene=insert??<><ParkHintergrund {...props}/><Bank {...props}/>{back}
{!behind&&<VorderBaum {...props}/>}
{actors.map(a=><Person key={a.r} b={a}/>)}
{behind&&<VorderBaum {...props}/>}{front}
<rect x="-410" y="-110" width="2700" height="1300" fill={cold?'#365785':'#ffb350'} opacity={.037+cold*.124}/></>;
return <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" fontFamily="Arial">
<defs><filter id="whip"><feGaussianBlur stdDeviation={blur+" 0"}/></filter></defs><g filter={blur?"url(#whip)":undefined} transform={`translate(960 540) rotate(${shake*.23*sin(g*.137)}) scale(${z}) translate(${-cx+shake*(2*sin(g*.32)+1.4*sin(g*.71))} ${-cy+shake*2*sin(g*.46)})`}>{scene}</g></svg>
}
