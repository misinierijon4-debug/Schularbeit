import {Audio, Composition, Sequence, staticFile, useCurrentFrame, interpolate, Easing} from 'remotion';
import {getLewisViseme} from './LewisVisemes';
import {openingMotion} from './OpeningMotion';
import {openingCamera} from './OpeningCamera';
import {ErijonKopf} from './figuren/stilB/erijon';
import type {OpeningPoint} from './OpeningMotion';
import {Lewis} from './figuren/Lewis';
import {Ben} from './figuren/Ben';
import {NextShots,NEXT_SHOT_FRAMES} from './NextShots';
import takeTiming from './s2-01-timing.json';

// Service courtyard. One hard source from the high left, skylight in the
// unlit masonry, and a narrow second colour only where lab light escapes.
// Keep anchors shared by blocking, door-contact, stream and final close-up.
const tones=['#778697','#768493','#71808f','#758392','#6e7d8c'];
const masonry=(()=>{let joints='',beds='';const blocks=['','','','',''];for(let i=0;i<16;i++){const y=-177+i*63;beds+=`M-340 ${y}H2250`;for(let j=0;j<16;j++){const x=-395+184*j+(i%2)*92;joints+=`M${x} ${y+2}v57`;if((i*11+j*5)%9<2)blocks[(i*3+j)%5]+=`M${x+4} ${y+3}h176l-3 50-8 7H${x+4}Z`;}}return{joints,beds,blocks};})();
function Brickwork(){return <g><path d={masonry.beds} stroke="#586b7a" fill="none" strokeOpacity=".24" strokeWidth="2.7"/><path d={masonry.joints} fill="none" stroke="#566978" strokeOpacity=".23" strokeWidth="2.4"/>{masonry.blocks.map((d,i)=><path key={i} d={d} fill={tones[i]} opacity=".4"/>)}</g>;}
function Bin({x,y,k}:{x:number,y:number,k:number}){
 return <g transform={`translate(${x} ${y}) scale(${k})`}>
  <path d="M-83 2Q16 -18 98 -24L351 -17 430 -3 156 14 9 12Z" fill="#283a47" opacity=".57"/>
  <path fill="#21353d" d="M4 -323L318 -319 295 -37Q292 -24 279 -23H35Q24 -22 22 -40Z"/>
  <path fill="#445c62" d="M4 -318H246L221 -41Q220 -34 212 -34H44Q33 -34 31 -48Z"/>
  <path fill="#3b525a" d="M22 -287Q22 -291 31 -291H214Q222 -291 220 -282L203 -61H47Z"/>
  <path fill="#607479" d="M25 -301H230L227 -296H26Z M29 -289H32L48 -66Z"/>
  <path fill="#30484e" d="M48 -76Q131 -68 200 -78L202 -66Q146 -57 47 -64Z"/>
  <path fill="#2c424a" d="M253 -296L304 -300 285 -61 240 -45Z"/>
  <path fill="#1c2e36" d="M-14 -304V-334Q-13 -343 0 -350L26 -371Q34 -379 47 -379H263Q271 -379 278 -373L323 -345Q331 -340 330 -329V-310L247 -300Z"/>
  <path fill="#62777a" d="M-6 -346L31 -370Q37 -374 48 -374H207L246 -345Z"/>
  <path fill="#476068" d="M44 -367H197L220 -351H18Z"/>
  <path fill="#789095" d="M-10 -344H244L243 -339H-11Z M44 -368H190L194 -365H39Z"/>
  <path fill="#344b52" d="M246 -345L209 -374H261L314 -345Z"/>
  <path d="M76 -338v-5q0 -4 5 -4h47q5 0 5 4v5" fill="none" stroke="#283e46" strokeWidth="5"/>
  <path fill="#9aa7a5" d="M61 -234l78 -1 -2 41 -17 1 -3 -4 -6 4 -51 -1Z"/>
  <path stroke="#63737a" strokeWidth="3.8" d="M68 -225l62 -1m-62 8h45m-45 8h19"/>
  {[42,207,274].map(n=><g key={n}><path d={`M${n-12} -45h20l-5 27h-12Z`} fill="#22333d"/><ellipse cx={n} cy="-17" rx="15" ry="17" fill="#1c2e37"/><ellipse cx={n-2} cy="-17" rx="6" ry="7" fill="#4a6066"/></g>)}
 </g>;
}
export function Alley(){
 return <>
 <rect x="-500" y="-650" width="3000" height="2350" fill="#4c5f6b"/>
 <rect x="-450" y="-610" width="2920" height="1470" fill="#768494"/>
 <Brickwork/>
 {/* Upper shade follows the ledge opposite; steps and two railing slits
     explain the direction. Lower masonry remains quiet behind the faces. */}
 <path d="M-450 -610H2480V-103L1393 258 1156 253 1138 262 1006 262 954 284 699 280 670 293 363 286 333 302 -450 289Z" fill="#3c5265" opacity=".48"/>
 <path d="M-450 -610H2480V-208L1469 122 1319 119 1287 131 1030 125 1000 140 665 137 618 151 343 146 287 168 -450 156Z" fill="#34495a" opacity=".22"/>
 <path d="M35 810V654L197 594 197 629 292 594 292 627 386 594 386 824Z" fill="#546a79" opacity=".36"/>
 <path d="M-450 793C-194 796 -34 792 188 796S514 789 668 792L1074 796 1228 792 1551 799 1777 793 2400 793V865H-450Z" fill="#5f7381"/>
 <path d="M-450 846H2380V877H-450Z" fill="#425868"/><path d="M-450 871H2410V886H-450Z" fill="#304554"/>
 {/* Floor reflections are broken, flat value-shapes perpendicular to their
     source. Nothing like a painted stripe runs through the actors' feet. */}
 <path d="M-400 922L192 903 465 909 515 903 761 905 654 912 481 915 540 921 458 927 62 925 -133 937 -400 935Z M714 948L942 937 1084 939 1119 935 1307 939 1248 945 1043 951 858 951Z M-242 1134L453 1038 718 1030 645 1040 786 1043 721 1052 535 1052 -114 1163Z M1414 1009L1618 987 1743 979 2105 970 2335 964 2350 977 2061 989 2102 995 1865 1008 1630 1006 1510 1013Z" fill="#647b88"/>
 <path d="M-100 919L221 908 364 910 249 914 105 915ZM778 948L948 940H1014L956 943ZM1594 1003L1765 985 1838 984 1742 994Z" fill="#94a7ab" opacity=".7"/>
 <path d="M235 1085L344 1048 357 1034 408 1015 360 1037 351 1051ZM915 1114L1030 1060 1082 1055 1116 1035 1086 1058 1035 1066Z" fill="#354a58"/>
 <path d="M277 995l34 -2 -12 4h-29Z M393 980l17 -2 -4 3Z M1358 1008l49 -3 -13 4Z M108 958l26 -1 -7 2Z" fill="#8a999b" opacity=".64"/>
 <path d="M-170 161Q442 282 1157 84Q1572 242 2156 -18" fill="none" stroke="#334858" strokeWidth="11"/>
 <path d="M1157 82Q1486 289 2125 35" fill="none" stroke="#364b5b" strokeWidth="5"/>
 <path d="M-170 166Q442 291 1157 91" fill="none" stroke="#526778" strokeWidth="2"/>
 <path d="M1145 -340H1214L1239 -318V856H1151Z" fill="#364b5f" opacity=".42"/>
 <path d="M1120 -340H1182V840Q1180 854 1173 860H1124Z" fill="#354f5d"/>
 <path d="M1123 -340H1162V856H1127Z" fill="#536b79"/><path d="M1128 -340H1135V852H1129Z" fill="#8196a1"/>
 {[97,438,763].map(y=><g key={y}><path d={`M1115 ${y+4}l4 -6h63l6 5v13l-6 7h-64l-4 -4Z`} fill="#334a59"/><path d={`M1120 ${y-1}h56l-4 3h-54Z`} fill="#7b909a"/></g>)}
 <path d="M1380 214H1728L1744 228V410H1380Z" fill="#4c6271"/>
 <path d="M1380 214H1726V395H1380Z" fill="#253b4c"/><path d="M1381 213H1726V217H1381Z" fill="#91a2a9"/>
 {[0,1,2,3,4,5].map(i=><g key={i} transform={`translate(1391 ${226+i*27})`}><path fill="#586e7b" d="M0 0H323L313 13H-7Z"/><path fill="#81939a" d="M0 0H323L320 3H-2Z"/></g>)}
 <Bin x={1740} y={904} k={.9}/><Bin x={1415} y={935} k={1.12}/>
 {/* Recessed jamb, lintel and threshold, not a cut-out door in a flat wall. */}
 <path fill="#263e4d" opacity=".45" d="M413 42H986L1035 87V857L1013 881H975L965 864H431Z"/>
 <path d="M415 40H985V867H415Z" fill="#304453"/><path d="M415 40H985L978 49H422V852L415 861Z" fill="#9ca9af"/>
 <path d="M426 52H974V858H426Z" fill="#283e4c"/>
 <rect x="438" y="64" width="524" height="795" fill="#334b59"/>
 <path d="M438 64H962L867 176H438Z" fill="#213746"/>
 <path d="M438 178H863V706H438Z" fill="#455b69"/>
 <path d="M438 685L859 679V713L961 854H438Z" fill="#3b505e"/>
 <path d="M865 177L962 66V852L860 704Z" fill="#2a404e"/>
 <path d="M448 239H550V674H448Z" fill="#3b5261"/>
 <path d="M444 681H856V687H444Z" fill="#829296" opacity=".42"/>
 <path d="M518 106H762L745 119H501Z" fill="#7fa7b3"/><path d="M524 106H756L742 115H511Z" fill="#cae6e9"/>
 <path d="M415 857H985L1016 882H385Z" fill="#8a9da7"/><path d="M411 861H983L990 867H405Z" fill="#a3afb4"/>
 <path d="M389 880H1011L1016 883H386Z" fill="#526975"/>
 </>
}
export function Door({open}:{open:number}){
 const swing=Math.cos(open*2.85);
 return <g transform={`translate(438 64) scale(${swing} 1) skewY(${Math.sin(open*2.85)*5})`}>
 {swing<0?<><rect width="524" height="793" fill="#354c5a"/><path d="M5 6H497V15H5Z M20 706H496V720H20Z" fill="#516772"/><rect x="504" width="16" height="793" fill="#80939c"/></>:<>
 <rect width="524" height="793" fill="#324955"/><rect x="4" y="3" width="501" height="777" fill="#586e7c"/>
 <path d="M5 4H505L505 88 0 247Z" fill="#526778"/>
 <path d="M5 228L505 65V79L5 244Z" fill="#4a6070" opacity=".62"/>
 <path fill="#3f5664" d="M6 665H501V777H6Z"/><path fill="#778c97" d="M6 664H501V669H6Z"/>
 <path d="M35 732l29 -8 -21 9Zm379 -29 18 -5 -11 6ZM47 690l12 -1 -5 2Z" fill="#86979a" opacity=".49"/>
 <path fill="#95a7ae" d="M4 3H505V8H9V780H4Z"/>
 <path d="M432 388h39q7 0 7 8v108q0 8 -7 8h-39q-6 0 -6 -8V396q0 -8 6 -8Z" fill="#283d4b"/>
 <path d="M433 389h37" stroke="#7e9199" strokeWidth="3"/><circle cx="451" cy="480" r="7" fill="#617783"/><path d="M451 478v5" stroke="#283e4b" strokeWidth="2"/>
 <path d="M350 413q0 -5 6 -5h98q9 0 9 8v8q0 7 -8 7h-99q-6 0 -6 -6Z" fill="#8da1aa"/><path d="M354 410h100q5 0 5 4v2H352v-3q0 -2 2 -3Z" fill="#c1cdd0"/>
 <path d="M187 160h143v87H187Z" fill="#405866"/><path d="M188 160h141v4H188Z" fill="#83969e"/><path d="M193 168h129v70H193Z" fill="#364e5e"/>
 <text x="258" y="220" textAnchor="middle" fontFamily="Arial" fontWeight="bold" fontSize="57" fill="#c3d0d2">04</text>
 </>}
 </g>
}
type OpeningV1=ReturnType<typeof openingMotion>['v1'];
type ArmData=OpeningV1['limbs']['right'];
type LegData=OpeningV1['limbs']['nearLeg'];
// Custom jointed contact silhouette for the fall; head, colours and the shirt
// pattern are from Scene One's approved Erijon rig. The hand can rotate at the
// wrist without forcing the entire forearm (the old straight dangling hand).
function limb(a:OpeningPoint,b:OpeningPoint,w0:number,w1:number,fill:string){
 const dx=b.x-a.x,dy=b.y-a.y,n=Math.max(1,Math.hypot(dx,dy)),u=-dy/n,v=dx/n;
 return <path fill={fill} d={`M${a.x+u*w0} ${a.y+v*w0}Q${a.x+dx*.53+u*w0} ${a.y+dy*.53+v*w0} ${b.x+u*w1} ${b.y+v*w1}L${b.x-u*w1} ${b.y-v*w1}Q${a.x+dx*.65-u*w0} ${a.y+dy*.65-v*w0} ${a.x-u*w0} ${a.y-v*w0}Z`}/>;
}
const pt=(a:OpeningPoint,b:OpeningPoint,t:number)=>({x:a.x+(b.x-a.x)*t,y:a.y+(b.y-a.y)*t});
const normal=(a:OpeningPoint,b:OpeningPoint)=>{const d=Math.hypot(b.x-a.x,b.y-a.y)||1;return {x:-(b.y-a.y)/d,y:(b.x-a.x)/d};};
const edge=(p:OpeningPoint,n:OpeningPoint,w:number)=>`${(p.x+n.x*w).toFixed(2)} ${(p.y+n.y*w).toFixed(2)}`;
function ArmSkin({a,far=false}:{a:ArmData,far?:boolean}){
 const {shoulder:p,elbow:e,wrist:h,angle,spread}=a;
 const u=normal(p,e),v=normal(e,h),w=normal(p,h),k=pt(p,e,.40),kb=pt(p,e,.48),pre=pt(p,e,.83),post=pt(e,h,.19),mid=pt(e,h,.42),th=pt(e,h,.79);
 const skin=far?'#dc9f7d':'#e9ac86',shade=far?'#ba7c65':'#c4866b',cotton=far?'#e7e2ca':'#fffbe1';
 // A single continuous outline from the deltoid around the olecranon to the
 // carpus. Neither skeleton segment contributes a round visible elbow cap.
 const outline=`M${edge(p,u,14)}Q${edge(k,u,18)} ${edge(pre,u,14.4)} Q${edge(e,w,16.9)} ${edge(post,v,14.5)} Q${edge(mid,v,13.2)} ${edge(th,v,8.0)} L${edge(h,v,7.1)} Q${h.x+4} ${h.y+1} ${edge(h,v,-6.8)} Q${edge(th,v,-7.2)} ${edge(mid,v,-11.6)} Q${edge(post,v,-14.5)} ${edge(e,w,-13.6)} Q${edge(pre,u,-13.2)} ${edge(k,u,-16.2)} Q${edge(p,u,-17.5)} ${edge(p,u,14)}Z`;
 const cap=pt(p,e,.12);
 const foreAngle=Math.atan2(h.y-e.y,h.x-e.x)*180/Math.PI;
 const wrap=(t:number)=>((t+540)%360)-180;
 const bendCap=46+57*a.grounded;
 const actual=foreAngle+Math.max(-bendCap,Math.min(bendCap,wrap(angle-foreAngle)));
 // In open contact, index and middle fingers carry weight, ring/little are
 // foreshortened under them. When recoiling the fingers curl into the palm.
 const s=spread;
 return <g>
  <path d={outline} fill={skin}/>
  <path d={`M${edge(post,v,-13.2)}Q${edge(mid,v,-11.5)} ${edge(th,v,-7.1)}L${edge(h,v,-6.7)}Q${edge(th,v,-5)} ${edge(mid,v,-7.5)}Z`} fill={shade}/>
  <path d={`M${edge(cap,u,20)}Q${edge(p,u,23)} ${p.x-(k.x-p.x)*.42} ${p.y-(k.y-p.y)*.42}Q${edge(p,u,-23)} ${edge(cap,u,-21)}L${edge(kb,u,-20.4)}Q${edge(kb,u,1)} ${edge(k,u,21.3)}Z`} fill={cotton}/>
  <path d={`M${edge(kb,u,-20)}Q${edge(kb,u,-4)} ${edge(k,u,20)}L${edge(pt(p,e,.35),u,20.5)}Q${edge(k,u,-1)} ${edge(pt(p,e,.44),u,-20.6)}Z`} fill={far?'#ccc9b8':'#e4e0cc'}/>
  <g transform={`translate(${h.x} ${h.y}) rotate(${actual}) scale(1 ${a.side===1?1:-1})`}>
  <path d={`M-8 -4.5Q-4 -7.5 2 -7L9 -6Q14 -9 19 -8L${23+s*7} ${-7-s*2}Q${27+s*7} ${-7-s*2} ${26+s*7} ${-4.9-s*2}L${18+s*6} -2.6L${26+s*7} ${-2-s}Q${30+s*7} ${-1-s} ${28+s*7} ${1-s}L${18+s*6} 2.4L${24+s*6} ${2.5+s*.5}Q${27+s*6} ${3.5+s*.5} ${24+s*6} ${5.5+s*.5}L${16+s*4} 6.2L${20+s*3} ${7+s}Q${22+s*3} ${8.7+s} ${19+s*3} ${9.3+s}L10 8.6Q5 9 2 7.4Q-4 5.3 -8 5Z`} fill={skin}/>
   <path d={`M2 -5Q7 ${-10-3*s} ${12+4*s} ${-12-4*s}Q${17+5*s} ${-14-4*s} ${17+5*s} ${-11-4*s}Q${15+5*s} ${-8-3*s} ${12+s} -5L9 -2Z`} fill={skin}/>
   <path d="M1 4.5Q6 6.8 12 4.8Q10 7.9 6 8.1L2 7.3Z" fill={shade}/>
  </g>
 </g>;
}
function BentLeg({l,far=false}:{l:LegData,far?:boolean}){
 const {hip,knee,foot}=l, ankle={x:foot.x,y:foot.y-12};
 const pant=far?'#2d3349':'#394055',crease=far?'#23283b':'#252b40';
 return <g>{limb(hip,knee,26,18,pant)}<circle cx={knee.x} cy={knee.y} r="18" fill={pant}/>
 {limb(knee,ankle,18,12.4,pant)}
 <path fill={crease} d={`M${knee.x+5} ${knee.y+5}q-7 -4 -16 -3q5 7 11 10L${ankle.x} ${ankle.y+7}l5 -7Z`}/>
 <g transform={`translate(${foot.x} ${foot.y}) rotate(${l.angle}) scale(${l.side===-1?-.82:1} 1)`}>
 <path fill={far?'#e2dfd2':'#fffbed'} d="M-16 -23Q-4 -28 9 -20L14 -13L31 -9Q35 -6 33 -1H-19Q-20 -9 -16 -23Z"/>
 <path fill="#94a7b0" d="M-19 -5Q-4 -2 33 -5V0H-19Z"/><path fill="#c6cbbb" d="M6 -18L14 -14L10 -12L2 -15Z"/>
 </g></g>;
}
function StuntV1({v}:{v:OpeningV1}){
 const {x,y,k,pose:p,rig,limbs:l}=v;
 const body=`translate(${x} ${y}) scale(${k}) translate(0 ${-4*(p.atem??0)}) rotate(${p.koerperNeigung} 0 -330)`;
 return <g>
 <BentLeg l={l.farLeg} far/><BentLeg l={l.nearLeg}/>
 <ArmSkin a={l.right} far/>
 <g transform={body}><g transform={`scale(${v.yaw} 1)`}>
 <path fill="#343a50" d="M-61 -352H61L73 -306Q34 -281 -28 -291L-68 -315Z"/>
 <path fill="#fffbe1" d="M-69 -325Q-70 -343 -66 -381L-86 -516Q-96 -552 -85 -563Q-66 -573 -34 -579Q0 -566 33 -579Q73 -575 88 -557Q94 -543 85 -515L65 -389Q64 -363 70 -329Q41 -316 2 -318Q-35 -317 -69 -325Z"/>
 <path fill="#dedcca" d="M-80 -497Q-74 -448 -55 -387L-59 -350Q-24 -332 26 -323Q-23 -317 -69 -326L-64 -385Z"/>
 <path fill="#e9ac86" d="M-26 -627H26L34 -576Q0 -549 -34 -576Z"/>
 <path fill="#c87c60" d="M-27 -623H27L29 -602L-5 -580L-30 -597Z"/>
 <path d="M-36 -576Q0 -543 36 -576" fill="none" stroke="#dedcca" strokeWidth="8"/>
 <text x="21" y="-505" fontSize="22" fontWeight="bold" fill="#363951">V-1</text>
 <path d="M-52 -361L-22 -355L-46 -355ZM62 -381L44 -369L61 -374Z" fill="#e6e2ce"/>
 </g></g>
 <ArmSkin a={l.left}/>
 <g transform={body}><g transform={`translate(0 -636) rotate(${p.kopfNeigung} 0 90) scale(.74)`}>
 <ErijonKopf pose={p} licht locke={rig.locke}/></g></g>
 </g>;
}
function GroundContact({v,f}:{v:OpeningV1,f:number}){
 const sat=(n:number)=>Math.max(0,Math.min(1,n)), dust=(n:number)=>n<0||n>11?0:Math.sin(Math.PI*n/11);
 const planted=sat((f-39)/7),l=v.limbs;
 return <g>
 <ellipse cx={(l.farLeg.foot.x+l.nearLeg.foot.x)*.5} cy={Math.max(l.farLeg.foot.y,l.nearLeg.foot.y)+1} rx={56+54*planted} ry={5+2*planted} fill="#253a47" opacity=".27"/>
 {[[l.right,42,76],[l.left,48,67]].map(([a,start,end],i)=>{
  const hand=a as ArmData, n=Number(start),z=Number(end),o=sat((f-n+3)/4)*sat((z-f+4)/4);
  return <g key={i}><ellipse cx={hand.wrist.x+9} cy="936" rx="31" ry="3.3" opacity={.35*o} fill="#2a3e4c"/>
  {[-1,1].map((sg,j)=><path key={j} d={`M${hand.wrist.x+sg*(24+2*(f-n))} ${935-4*dust(f-n)}l${7*sg} -2l${3*sg} 3Z`} opacity={.6*dust(f-n)} fill="#9baeb7"/>)}
  </g>;
 })}
 </g>;
}
// A heel remains on the same spot in set space during stance. During swing it
// passes the other shoe on a curved path; this replaces sliding the stationary
// Scene-1 trousers across the opening when the performers trade places.
function ThresholdSteps({distance,scaleX,phase=0,ben=false,weight}:{distance:number,scaleX:number,phase?:number,ben?:boolean,weight:number}){
 return <g>{[-1,1].map(s=>{
 const stride=174,t=(distance/stride+(s===1?.5:0)+phase)%1;
 const u=Math.max(0,Math.min(1,(t-.5)*2)),swing=u*u*(3-2*u);
 const excursion=((.25-t)+swing)*stride/scaleX*weight;
 const lift=Math.sin(u*Math.PI)*42*weight;
 const ankle={x:s*43+excursion,y:-19-lift},hip={x:s*42,y:-343};
 const knee={x:(hip.x+ankle.x)*.5+17*weight+lift*.64,y:-167-lift*.64};
 const tint=ben?'#263042':'#2e3444',shade=ben?'#1a2230':'#232b3b';
 return <g key={s}>{limb(hip,knee,32,28,tint)}<circle cx={knee.x} cy={knee.y} r="28" fill={tint}/>
 {limb(knee,ankle,27,22,tint)}{limb({x:knee.x+13,y:knee.y},{x:ankle.x+11,y:ankle.y},7.4,6,shade)}
 <g transform={`translate(${ankle.x} ${ankle.y+19}) rotate(${weight*Math.sin(2*Math.PI*u)*12})`}>
 <path fill={ben?'#121824':'#151c2b'} d="M-23 -35H17L24 -20L49 -13Q55 -10 53 -2H-25Z"/>
 <path fill="#252e3e" d="M-25 -7H54V0H-25Z"/></g></g>;
 })}</g>;
}
const dialogueIn=3;
export function Opening({withAudio=true,accent=false}:{withAudio?:boolean;accent?:boolean}={}){
 const f=useCurrentFrame();
 const move=(a:number,b:number)=>interpolate(f,[a,b],[0,1],{extrapolateLeft:'clamp',extrapolateRight:'clamp',easing:Easing.inOut(Easing.cubic)});
 const open=move(3,13)-.045*(move(14,18)-move(18,26))-move(146,156);
 const {v1,lewis,contactPoint}=openingMotion(f);
 const spoken=getLewisViseme(f-dialogueIn,accent);
 // Keep v2's actual consonant closures; a dry dismissal has narrower corners
 // and does not expose a continuous white smile on every open vowel.
 const quietMouth={...spoken,mundKurve:spoken.mundKurve*.50-.12,mundBreite:.92+(spoken.mundBreite-1)*.86,zaehne:spoken.zaehne&&spoken.mundOffen<.19};
 const {viewBox,shot}=openingCamera(f,{v1FaceX:v1.eye.x,v1FaceY:v1.eye.y});
 const lewisDist=Math.max(0,lewis.x+126*move(107,117)-660),lewisScaleX=lewis.k*(1-.36*move(96,111));
 const benDist=354*move(118,133),benWalk=1-move(128,134);
 const subject=<><GroundContact v={v1} f={f}/><StuntV1 v={v1}/></>;
 return <>{withAudio&&<Sequence from={dialogueIn} durationInFrames={takeTiming.durationInFrames} layout="none"><Audio src={staticFile("audio/S2-01-Lewis.mp3")}/></Sequence>}<svg width="1920" height="1080" viewBox={viewBox}>
 <Alley/>
 <clipPath id="walking-hips"><rect x="-600" y="-1200" width="1200" height="875"/></clipPath>
 <clipPath id="inside"><rect x="438" y="64" width="540" height="810"/></clipPath>
 {f<118?<g clipPath={f>=94?'url(#inside)':undefined}>
 <g transform={`translate(${lewis.x+126*move(107,117)} ${lewis.y}) scale(${lewisScaleX} ${lewis.k})`}>
 {f>=95&&<ThresholdSteps distance={lewisDist} scaleX={lewisScaleX} weight={move(95,102)}/>}
 <g clipPath={f>=95?'url(#walking-hips)':undefined}>
 <svg x="-245" y="-1050" width="490" height="1075" overflow="visible"><Lewis style={{width:490,height:1075}} pose={{
 ...lewis.pose,...quietMouth
 }}/></svg></g></g></g>:
 <g clipPath="url(#inside)">
 <g transform={`translate(${330+benDist} ${853-5*benWalk*Math.sin(benDist*Math.PI/80)**2}) scale(.71)`}>
 <ThresholdSteps distance={benDist} scaleX={.71} phase={.11} ben weight={benWalk}/><g clipPath="url(#walking-hips)">
 <svg x="-255" y="-1055" width="510" height="1080" overflow="visible"><Ben style={{width:510,height:1080}} pose={{
 blickX:.92-1.42*move(143,149),blickY:.86-.45*move(144,151),brauenHoehe:-.55,brauenWinkel:-.32,mundKurve:-.22,kopfNeigung:3+4*move(135,145),
 augenOffen:1-.8*(move(135,137)-move(137,140)),armLinksSchulter:12+48*move(138,149)}}/></svg>
 </g></g></g>}
 {f<17&&<g clipPath="url(#inside)">{subject}</g>}
 <Door open={open}/>
 {f>=17&&shot!=='dismissal'&&shot!=='threshold'&&subject}
 {f>=18&&f<27&&<g>
 <clipPath id="shove-hand-over-shirt"><ellipse cx={contactPoint.x-3} cy={contactPoint.y} rx="22" ry="17"/></clipPath>
 <g clipPath="url(#shove-hand-over-shirt)"><g transform={`translate(${lewis.x} ${lewis.y}) scale(${lewis.k})`}>
 <svg x="-245" y="-1050" width="490" height="1075" overflow="visible"><Lewis style={{width:490,height:1075}} pose={{...lewis.pose,...quietMouth}}/></svg></g></g>
 </g>}
 </svg></>
}
export const RemotionRoot=()=> <>
 <Composition id="TheRejection" component={Opening} width={1920} height={1080} fps={24} durationInFrames={192}/>
 <Composition id="TheRejection-Blocking" component={NextShots} width={1920} height={1080} fps={24} durationInFrames={NEXT_SHOT_FRAMES}/>
</>;
