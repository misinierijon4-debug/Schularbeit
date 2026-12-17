// Scene 2.01 / 24 fps. Screen coordinates, SVG positive Y down.
// Audio is an editorial reference only. The renderer still plays the one existing take.
import type {Pose} from './figuren/typen';
export const OPENING_BEATS = {dialogueIn:3, dialogueFrames:91, touch:19, release:26, heel:38, impact:43, settle:59} as const;
export type OpeningPoint = {x:number;y:number};
type P=OpeningPoint;
const D=Math.PI/180;
const clamp=(x:number,a=0,b=1)=>Math.max(a,Math.min(b,x));
const smooth=(x:number)=>x*x*(3-2*x);
const mix=(a:number,b:number,t:number)=>a+(b-a)*t;
const win=(f:number,a:number,b:number)=>smooth(clamp((f-a)/(b-a)));
type K = readonly [number,number][];
/** Monotone cubic Hermite: through passing poses with continuous velocity. At a reversal
 * the tangent vanishes; a contact can be held across successive equal-valued keys. */
function curve(f:number,k:K):number {
 if(f<=k[0][0])return k[0][1];
 const last=k.length-1; if(f>=k[last][0])return k[last][1];
 const slope=(i:number)=> (k[i+1][1]-k[i][1])/(k[i+1][0]-k[i][0]);
 const tangent=(i:number)=>{if(i<=0||i>=last)return 0; const a=slope(i-1),b=slope(i);return a*b<=0?0:2*a*b/(a+b);};
 const i=k.findIndex(([t])=>t>f)-1,dt=k[i+1][0]-k[i][0],t=(f-k[i][0])/dt;
 return mix(k[i][1],k[i+1][1],smooth(t))+dt*t*(1-t)*((1-t)*tangent(i)-t*tangent(i+1));
}
const rot=({x,y}:P,a:number,cy=0):P=>({x:x*Math.cos(a*D)-(y-cy)*Math.sin(a*D),y:cy+x*Math.sin(a*D)+(y-cy)*Math.cos(a*D)});
const world=(p:P,x:number,y:number,k:number):P=>({x:x+p.x*k,y:y+p.y*k});

/** Screen-right arm in Lewis.tsx is scale(-1,1) before rotate. Solve the elbow
 * backwards from the desired palm rather than guessing matching shoulder angles. */
function solveRight(p:P,branch:1|-1=1){const a=136,b=151,r=clamp(Math.hypot(p.x,p.y),Math.abs(a-b)+.01,a+b-.01);
 const elbow=branch*Math.acos(clamp((r*r-a*a-b*b)/(2*a*b),-1,1));
 return {shoulder:(Math.atan2(p.x,p.y)-Math.atan2(b*Math.sin(elbow),a+b*Math.cos(elbow)))/D,elbow:elbow/D};}

export function openingMotion(frame:number){
 const f=clamp(frame,0,191), c=(keys:K)=>curve(f,keys),w=(a:number,b:number)=>win(f,a,b);
 const blink=(a:number,b:number,d:number)=>w(a,b)-w(b,d);
 // Feet are staged independently of the pelvis. The initial left shoe stays planted;
 // the leading shoe skids then grips; the pelvis continues rotating above both shoes.
 const x=c([[0,823],[16,823],[20,826],[25,863],[30,930],[38,1027],[43,1075],[49,1096],[59,1098],[82,1096],[115,1090],[191,1090]]);
 const y=c([[0,856],[18,856],[24,859],[29,876],[35,930],[39,1021],[43,1100],[47,1118],[54,1099],[71,1101],[95,1119],[126,1112],[154,1110],[161,1124],[181,1124],[191,1121]]);
 const k=.72+.04*w(23,43);
 const lx=c([[0,782],[23,782],[29,808],[35,895],[43,1005],[51,1012],[191,1012]]);
 const ly=c([[0,855],[23,855],[29,842],[32,844],[42,927],[47,941],[191,941]]);
 const rx=c([[0,866],[19,866],[24,881],[34,1069],[38,1139],[42,1157],[191,1157]]);
 const ry=c([[0,855],[19,855],[26,835],[30,828],[38,940],[191,940]]);
 const knees=w(29,45), shrink=w(42,60), lift=w(77,105);
 const body=c([[0,-4],[16,-8],[20,-2],[25,18],[31,30],[37,41],[42,49],[47,57],[56,41],[75,39],[99,28],[119,25],[150,24],[160,31],[178,29],[191,23]]);
 const head=c([[0,-6],[18,-8],[23,-17],[29,-13],[38,-9],[43,-16],[47,-6],[54,-21],[73,-22],[82,-27],[104,-32],[144,-29],[158,-13],[168,-9],[191,-23]]);
 const breath=(.5+.5*Math.sin(f*.115))*(1-.9*(w(16,24)-w(57,73)));
 const sy=-4*breath;
 // The chest turns through the fall: foreshorten its cross-section instead of
 // rotating the entire front elevation like a cardboard sign.
 const yaw=c([[0,.90],[21,.91],[34,.84],[43,.70],[49,.68],[65,.75],[113,.85],[191,.81]]);
 const upper=(p:P)=>{const t=rot({x:p.x*yaw,y:p.y},body,-330);return world({x:t.x,y:t.y+sy},x,y,k);};
 const h=rot({x:0,y:0},head,90);
 const eye=upper({x:h.x,y:-636+h.y});
 const target=upper({x:-73,y:-510});
 const leg=(s:1|-1,fx:number,fy:number)=>({
   fussX:(fx-x)/k-s*52,fussY:(fy-y)/k,
   knieX:s*(4+21*knees)+(s===1?7:-8)*shrink,
   knieY:119-110*knees-17*shrink,
   winkel:s*(s===1?c([[0,0],[22,0],[30,-17],[38,7],[42,0]]):c([[0,0],[24,0],[32,22],[42,5],[48,0]]))
 });
 const vpose:Partial<Pose>={koerperNeigung:body,kopfNeigung:head,atem:breath,kopfDrehung:
 c([[0,-.6],[21,-.5],[32,.45],[43,.62],[66,.39],[82,-.67],[109,-.87],[184,-.5]]),
 blickX:c([[0,-.92],[23,-.84],[28,.75],[37,.94],[60,.48],[72,.45],[76,-.94],[153,-.91],[178,-.5]]),
 blickY:c([[0,-.44],[22,-.5],[30,.55],[37,.89],[72,.65],[78,-.79],[103,-.92],[154,-.85],[181,.61]]),
 augenOffen:1+.13*(w(20,24)-w(35,40))-.95*blink(40,43,51)-.17*shrink+.12*lift-.8*blink(157,159,165),
 brauenHoehe:.09+.59*(w(19,25)-w(39,48))+.18*lift,
 brauenWinkel:.12+.61*w(34,59),mundBreite:.92-.17*shrink,mundKurve:-.09-.52*w(38,65),
 mundOffen:.07+.21*(w(22,29)-w(45,63))+.035*(w(77,89)-w(100,116)),
 armLinksSchulter:c([[0,7],[21,7],[28,39],[35,75],[42,26],[46,17],[58,20],[107,11]]),
 armLinksEllbogen:c([[0,-12],[24,-14],[34,-2],[42,-12],[46,-38],[59,-24],[111,-32]]),
 armRechtsSchulter:c([[0,6],[22,9],[30,51],[36,76],[43,32],[50,21],[65,9],[101,3]]),
 armRechtsEllbogen:c([[0,-18],[20,-21],[27,-63],[34,-20],[42,-14],[57,-51],[103,-61]])};
 // Posed endpoints are relative to the moving ribcage until an actual ground
 // contact. Then the point lives on the set, NOT a rotating parent: the elbow
 // folds under load and straightens as the ribs push up.
 const tweenP=(a:P,b:P,t:number):P=>({x:mix(a.x,b.x,t),y:mix(a.y,b.y,t)});
 const point=(a:K,b:K):P=>({x:c(a),y:c(b)});
 function arm(side:-1|1,rel:P,pin:P,pinW:number,bend:number,handAngle:K,open:K){
  const shoulder=upper({x:side*80,y:-536}), free=upper(rel);
  const desired=tweenP(free,pin,pinW), a=side===1?98:94, b=side===1?88:86;
  const dx=desired.x-shoulder.x,dy=desired.y-shoulder.y,dist=Math.max(.001,Math.hypot(dx,dy));
  const l=clamp(dist,Math.abs(a-b)+1,a+b-.3),nx=dx/dist,ny=dy/dist;
  const wrist={x:shoulder.x+nx*l,y:shoulder.y+ny*l};
  const u=(a*a-b*b+l*l)/(2*l),v=Math.sqrt(Math.max(0,a*a-u*u))*bend;
  const elbow={x:shoulder.x+nx*u-ny*v,y:shoulder.y+ny*u+nx*v};
  return {shoulder,elbow,wrist,angle:c(handAngle),spread:c(open),side,grounded:pinW};
 }
 // Screen-right hand: tries to bat away the arm, flies out, then takes
 // weight. Fingers touch before the palm folds flat. Holds until eye contact.
 const right=arm(1,point([[0,-3],[15,-7],[21,24],[25,5],[29,89],[34,209],[39,217],[79,198],[99,115],[154,125],[164,103],[191,116]],
 [[0,-341],[15,-349],[23,-422],[27,-460],[31,-450],[36,-404],[42,-321],[85,-309],[105,-314],[157,-322],[169,-372],[191,-344]]),
 {x:1342,y:927},w(34,42)-w(76,99),-1,
 [[0,180],[18,199],[24,244],[27,265],[32,110],[36,77],[41,47],[44,10],[51,3],[75,4],[91,82],[109,115],[158,127],[190,133]],
 [[0,.22],[19,.33],[25,.9],[37,1],[44,.86],[54,.77],[88,.33],[99,.14],[161,.66],[184,.27]]);
 // Near hand: shields the throat, checks the floor a few frames later, and
 // finally reaches back to the man in the door. No symmetrical windmill.
 const left=arm(-1,point([[0,-106],[15,-105],[21,-67],[26,-18],[31,-38],[35,-86],[40,-93],[54,-104],[64,-65],[77,-86],[90,-125],[109,-175],[126,-183],[150,-192],[162,-160],[174,-98],[191,-63]],
 [[0,-296],[15,-303],[20,-427],[25,-514],[31,-540],[35,-448],[45,-326],[54,-365],[62,-430],[72,-426],[87,-400],[105,-449],[125,-493],[147,-500],[157,-483],[173,-412],[191,-398]]),
 {x:1187,y:928},w(38,48)-w(53,68),1,
 [[0,95],[16,109],[23,239],[28,264],[32,251],[37,109],[44,75],[50,21],[54,14],[61,-31],[74,-133],[91,-163],[108,-167],[135,-173],[153,-166],[167,-210],[190,-238]],
 [[0,.08],[20,.32],[24,.75],[31,.42],[41,.77],[48,.96],[58,.77],[83,.33],[106,.62],[145,.79],[158,.5],[181,.06]]);
 const legArt=(s:-1|1)=>{
  const hip={x:x+s*k*29,y:y-k*328}, id=s===-1;
  const knee=id?point([[0,788],[22,788],[29,826],[34,907],[39,984],[44,1053],[53,1060],[191,1060]],
   [[0,731],[22,731],[29,736],[36,800],[44,919],[53,916],[191,916]]):
  point([[0,864],[18,864],[25,944],[30,1001],[36,1072],[40,1116],[45,1153],[53,1160],[191,1160]],
   [[0,731],[18,731],[26,701],[32,730],[37,797],[43,897],[48,930],[54,925],[191,925]]);
  const foot=id?point([[0,782],[23,782],[30,789],[37,868],[42,915],[50,941],[61,948],[191,948]],
   [[0,855],[23,855],[30,832],[34,826],[42,899],[49,925],[191,925]]):
  point([[0,866],[19,866],[25,896],[31,1027],[37,1112],[40,1127],[47,1129],[57,1038],[66,1020],[191,1020]],
   [[0,855],[18,855],[25,814],[30,814],[37,924],[40,939],[49,939],[58,945],[191,945]]);
  const angle=id?c([[0,0],[23,0],[32,27],[41,-20],[50,-11],[59,-4]]):
  c([[0,0],[19,0],[29,-25],[37,-11],[40,0],[49,0],[57,-13],[68,-7]]);
  return {hip,knee,foot,angle,side:s};
 };
 const limbs={right,left,nearLeg:legArt(1),farLeg:legArt(-1)};
 const back=w(95,118);
 const ax=c([[0,645],[15,645],[19,651],[25,680],[30,682],[42,664],[93,660],[118,974]]);
 const ay=857-57*back,ak=.69-.08*back;
 const ab=c([[0,-3],[12,-9],[16,-11],[19,1],[25,12],[29,15],[38,1],[47,-5],[65,-4],[92,-2],[118,-5]]);
 const abreathe=(.5+.5*Math.sin(f*.09))*(1-(w(14,19)-w(32,44)));
 // Invert the real rig's torso transform before solving in shoulder space.
 const tl=rot({x:(target.x-ax)/ak,y:(target.y-ay)/ak+abreathe*4},-ab,-445);
 const ik=solveRight({x:tl.x-108,y:tl.y+656});
 const follow=w(11,19)-w(26,34);
 // One deliberate rub across the palm, hesitating before a shorter second stroke.
 const wiping=w(41,55)-w(81,94),stroke=blink(55,61,67)+.68*blink(69,75,80);
 // Both palms share a single reference around belt height. The resting palm tips
 // slightly under the rubbing one. Negative elbow branch keeps both elbows out.
 const wipeRight=solveRight({x:-30+32*stroke,y:240+38*stroke},-1);
 const wipeLeft=solveRight({x:-18+22*stroke,y:246+20*stroke},-1);
 const abase=c([[0,7],[16,18],[26,65],[32,72],[43,12],[92,8]]);
 const lpose:Partial<Pose>={koerperNeigung:ab,atem:abreathe,
 kopfNeigung:c([[0,-3],[19,-5],[28,2],[46,6],[59,8],[81,6],[93,2],[114,-6]]),
 kopfDrehung:.48-.33*wiping,blickX:.63-.71*wiping-.24*back,blickY:.10+.38*w(27,42)+.10*wiping,
 augenOffen:.99-.075*w(16,26)-.88*blink(45,47,51)-.89*blink(84,86,89)+.04*w(88,97),brauenWinkel:-.23-.13*(w(12,21)-w(34,52)),brauenHoehe:-.11-.13*(w(15,22)-w(34,53)),mundKurve:-.14,
 armRechtsSchulter:mix(mix(abase,ik.shoulder,follow),wipeRight.shoulder,wiping),
 armRechtsEllbogen:mix(mix(-8,ik.elbow,follow),wipeRight.elbow,wiping),
 armLinksSchulter:mix(8,wipeLeft.shoulder,wiping),armLinksEllbogen:mix(-12,wipeLeft.elbow,wiping)};
 const lr=rot({x:0,y:-844},lpose.kopfNeigung!,-692),le=rot(lr,ab,-445);
 const groundY=Math.max(ly,ry);
 return {v1:{x,y,k,yaw,eye,groundY,limbs,pose:vpose,rig:{sitzend:true,beine:{links:leg(-1,lx,ly),rechts:leg(1,rx,ry)},
   spreizung:.13+.65*(w(21,32)-w(48,63)),locke:c([[0,0],[23,-4],[32,-15],[41,8],[45,19],[50,-6],[56,5],[63,0]]),falte:.45*shrink}},
 lewis:{x:ax,y:ay,k:ak,eye:world({x:le.x,y:le.y-4*abreathe},ax,ay,ak),pose:lpose},
 contact:f>=19&&f<26,contactPoint:target};
}
