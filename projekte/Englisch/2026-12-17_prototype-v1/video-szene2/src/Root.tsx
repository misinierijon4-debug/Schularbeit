import {Composition, useCurrentFrame, interpolate, Easing} from 'remotion';
import {ErijonFigur} from './figuren/stilB/erijon';
import {Lewis} from './figuren/Lewis';
import {Ben} from './figuren/Ben';

const wall = Array.from({length:24},(_,j)=>Array.from({length:17},(_,i)=>
<rect key={i} x={i*154-300+(j%2)*77} y={j*57-410} width={151} height={54} rx={2} fill={['#8796a1','#82929f','#8999a5','#81919d','#8495a2'][(i*17+j*j+i*j)%5]}/>));
function Bin({x,y,k}:{x:number,y:number,k:number}){
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
 <ellipse cx="145" cy="0" rx="221" ry="15" fill="#334453"/>
 <path fill="#283b46" d="M0 -320H318L295 -26H22Z"/>
 <path fill="#405861" d="M0 -320H239L222 -26H22Z"/>
 <path fill="#344b55" d="M23 -275H215L202 -61H39Z"/>
 <path fill="#1e303c" d="M-14 -304V-345L30 -375H268L330 -340V-304Z"/>
 <path fill="#506771" d="M-14 -345L30 -375H206L250 -345Z"/>
 <path fill="#71858b" d="M-14 -345H250V-338H-14Z"/>
 <path fill="#a5b1b2" d="M62 -242H159V-188H137L131 -194L125 -188H62Z"/>
 <path stroke="#60717a" strokeWidth="6" d="M75 -228h68m-68 12h51"/>
 {[42,207,274].map(n=><circle key={n} cx={n} cy="-23" r="23" fill="#162733"/>)}</g>
}
function Alley(){
 return <>
 <rect x="-400" y="-400" width="2800" height="2000" fill="#506170"/>
 <rect x="-400" y="-410" width="2800" height="1280" fill="#6e808e"/>{wall}
 <path fill="#25394e" opacity=".27" d="M-300 -310H2210V55L1670 222H1390L810 413H-300ZM-300 860V555L224 479V860M1540 860V570L2200 341V860"/>
 <path fill="#485d6c" d="M-300 802H2240V872H-300Z"/>
 <path fill="#344757" d="M-300 856H2240V887H-300Z"/>
 <path fill="#677c8c" d="M-250 938L330 923L237 915L864 928L758 938L1098 956L534 951L376 978H-300ZM975 1016L1442 981L1358 969L2260 945V1160L1678 1118L1788 1090L756 1054L1283 1042Z"/>
 <path fill="#90a3af" d="M-50 952L407 936L265 950ZM1094 1030L1730 1000L1452 1023ZM740 966L1070 971L795 975Z"/>
 <path fill="#354a5b" d="M1092 1095L1237 980L1390 955L1248 986L1120 1095M110 1080L342 997L285 1030Z"/>
 <path stroke="#394e60" strokeWidth="17" fill="none" d="M-200 181Q430 316 1157 84Q1610 260 2190 -32"/>
 <path stroke="#394e60" strokeWidth="7" fill="none" d="M1157 84Q1430 342 2130 52"/>
 <rect x="1140" y="-340" width="86" height="1196" fill="#354859" opacity=".45"/>
 <rect x="1120" y="-340" width="62" height="1196" fill="#435969"/>
 <rect x="1126" y="-340" width="13" height="1196" fill="#718694"/>
 {[97,438,763].map(y=><rect key={y} x="1111" y={y} width="80" height="24" fill="#304657"/>)}
 <rect x="1380" y="214" width="360" height="201" fill="#627481"/>
 <rect x="1380" y="214" width="346" height="181" fill="#293d4d"/>
 {[0,1,2,3,4,5].map(i=><path key={i} transform={`translate(1391 ${226+i*27})`} fill="#526777" d="M0 0H323L314 15H-8Z"/>)}
 <Bin x={1740} y={904} k={.9}/><Bin x={1415} y={935} k={1.12}/>
 <path fill="#293c4b" opacity=".46" d="M439 58H990L1057 108V860H439Z"/>
 <rect x="415" y="40" width="570" height="827" fill="#344654"/>
 <rect x="438" y="64" width="524" height="795" fill="#152233"/>
 <path fill="#2c4154" d="M438 64H962L867 180H438Z M438 859L645 709H962V859Z"/>
 <path fill="#b7e9ef" d="M525 110H760L743 122H506Z"/>
 <path fill="#8ea3ad" d="M415 857H985L1016 882H385Z"/>
 </>
}
function Door({open}:{open:number}){
 return <g transform={`translate(438 64) scale(${Math.cos(open*2.85)} 1) skewY(${Math.sin(open*2.85)*5})`}>
 <rect width="524" height="793" fill="#364b5b"/>
 <rect width="505" height="780" fill="#556a79"/>
 <path fill="#637b89" d="M0 0H505L0 327Z"/>
 <path fill="#415563" d="M0 669H505V780H0Z"/>
 <path fill="#8ba0ac" d="M0 0H505V7H0ZM0 669H505V674H0Z"/>
 <rect x="430" y="389" width="45" height="121" rx="6" fill="#233544"/>
 <rect x="347" y="410" width="115" height="19" rx="7" fill="#b5c5cc"/>
 <rect x="189" y="161" width="137" height="83" fill="#324959"/>
 <text x="258" y="221" textAnchor="middle" fontFamily="Arial" fontWeight="bold" fontSize="57" fill="#b9c9cf">04</text>
 </g>
}
function Opening(){
 const f=useCurrentFrame();
 const move=(a:number,b:number)=>interpolate(f,[a,b],[0,1],{extrapolateLeft:'clamp',extrapolateRight:'clamp',easing:Easing.inOut(Easing.cubic)});
 const open=move(3,14)-.045*(move(14,18)-move(18,26))-move(146,158);
 const push=move(17,29), fall=move(27,43), hit=move(43,49)-move(49,60), look=move(72,113);
 const wipe=move(53,61)-move(61,68)+move(68,76)-move(76,84);
 const back=move(93,118);
 const bump=[14,43,158].reduce((v,t)=>v+([7,-6,3,-1][f-t]??0),0);
 const wide=f>=96, low=f>=30&&!wide;
 const k=wide?1:low?2.05:1.88;
 const x=(wide?960:low?922+36*fall:700+71*push)+Math.sin(f*.18)*3+bump*.45;
 const y=(wide?540:low?441+220*fall:318)+Math.cos(f*.135)*4+bump;
 const vx=615+230*push+232*fall;
 const vy=870+78*push+483*fall-19*hit-24*look;
 return <svg width="1920" height="1080" viewBox={`${x-960/k} ${y-540/k} ${1920/k} ${1080/k}`}>
 <Alley/>
 <clipPath id="inside"><rect x="438" y="64" width="524" height="795"/></clipPath>
 <g clipPath="url(#inside)">
 {f<118?<g transform={`translate(${779+36*push+260*back} ${859-73*back}) scale(${.69-.09*back})`}>
 <svg x="-245" y="-1050" width="490" height="1075" overflow="visible"><Lewis style={{width:490,height:1075}} pose={{
 blickX:-.95+1.9*move(23,39),blickY:.2+.76*fall,kopfNeigung:-6+13*fall,koerperNeigung:-6+12*push-6*fall,
 armLinksSchulter:12+62*(push-move(30,46))-15*wipe,armLinksEllbogen:-18+14*push-9*wipe,armRechtsSchulter:9-10*wipe,
 mundKurve:.35,brauenWinkel:-.45,augenOffen:1-move(46,48)+move(48,51),atem:Math.sin(f*.14)
 }}/></svg></g>:
 <g transform={`translate(${525+168*move(118,129)} 853) scale(.71)`}>
 <svg x="-255" y="-1055" width="510" height="1080" overflow="visible"><Ben style={{width:510,height:1080}} pose={{blickX:.9,blickY:1,brauenHoehe:-.55,brauenWinkel:-.32,mundKurve:-.2,kopfNeigung:4,armLinksSchulter:12+46*move(138,149)}}/></svg></g>}
 </g>
 {f>=10&&<g transform={`translate(${vx} ${vy}) scale(${.71+.09*push})`}>
 <ErijonFigur licht pose={{koerperNeigung:3+17*push-9*fall-7*look,kopfNeigung:3+9*push+8*fall-27*look,
 blickX:.86-1.86*move(64,78),blickY:.86-1.68*move(70,98)+.65*move(162,186),
 augenOffen:1-move(38,42)+.82*move(47,56)-.82*move(157,159)+.65*move(161,170),
 brauenWinkel:.2+.68*fall,brauenHoehe:.7*push-.4*fall,mundOffen:.27*(push-move(51,72)),mundKurve:-.62*fall,
 armLinksSchulter:7+52*(push-fall),armRechtsSchulter:7+68*(push-fall),atem:Math.sin(f*.18)}}/>
 </g>}
 <Door open={open}/>
 </svg>
}
export const RemotionRoot=()=> <Composition id="TheRejection" component={Opening} width={1920} height={1080} fps={24} durationInFrames={192}/>;
