import type {ReactNode} from 'react';
import {ParkHintergrund,Bank,VorderBaum,Buch,Einkaufstasche} from './sets/parkbank/Kulisse';
import {InsertHandBank} from './sets/parkbank/Inserts';
import {parkPalette} from './sets/parkbank/Farben';
import {Person,body,move,walk,mix,ease,pulse,type Body} from './Spiel';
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
back=<Buch x={1240} y={699} k={1.04} winkel={-5} schattenFarbe={p.schatten}/>;
if(s===13){
 if(f<56){insert=<InsertHandBank abstand={117*(1-e(0,39))}/>;cam=[963,588,1.11+.002*f]}
 else {cam=[963,437,1.78+.12*t];v.tilt+=4*beat(68,95,115,148);v.pose.blickY=1-e(56,78);d.tilt-=4*beat(150,166,171,193)}
}
if(s===14){
 cam=[994,439,1.89+.08*t];const proud=beat(5,32,89,127);d.tilt+=8*proud;d.lean+=4*proud;
 d.right=move(d.right,[1170,533,217,.16],proud);v.pose.brauenHoehe=.2+.33*e(66,90)
}
if(s===15){
 cam=[846-51*t,370,4.01+.31*t];v.tilt-=6*beat(26,41,48,68);v.pose.blickX=.79-1.42*beat(68,76,138,144);v.pose.blickY=.98*beat(49,72,140,164);v.right=move(v.right,[865,650,151,.76],e(87,152))
}
if(s===16||s===17||s===18){
 cam=[940,442,1.84];d.tilt=-4+8*beat(4,17,32,59);v.right=[865,650,151,.76];
 v.pose.blickY=-.24;v.pose.blickX=.87;v.tilt=-2;
 if(s===17){
 const pan=e(0,14),stop=e(39,53),anger=e(89,109);
 cam=lerp([940,442,1.84],[1571,528,1.28],pan);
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
 a.pose.mundOffen=open*(a===d?.48:a===l?1:.91);a.pose.mundBreite=width;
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
