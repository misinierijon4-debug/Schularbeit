import { DucKopf } from "./figuren/stilB/duc";
import { ErijonKopf } from "./figuren/stilB/erijon";
import { grundPose, type Pose } from "./figuren/typen";

export type LateP = readonly [number, number];
type Sign = -1 | 1;
export type LateFoot = { x: number; y: number; direction: Sign; roll?: number };
export type Footfall = readonly [start: number, stop: number, x: number, lift: number, direction?: Sign, ground?: number];
export type LateFloor = { x: number; y: number; scale?: number; left: LateFoot; right: LateFoot };
export type LatePalm = {
  target?: LateP;
  angle?: number;
  curl?: number;
  spread?: number;
  elbow?: number;
  shorten?: number;
  blend?: number;
};
export type LateHands = { left?: LatePalm; right?: LatePalm };
const R = Math.PI / 180;
const clamp = (x: number, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const norm = ([x, y]: LateP): LateP => {
  const l = Math.hypot(x, y) || 1;
  return [x / l, y / l];
};
function plus(a: LateP, b: LateP): LateP { return [a[0] + b[0], a[1] + b[1]]; }
function sub(a: LateP, b: LateP): LateP { return [a[0] - b[0], a[1] - b[1]]; }
function times([x, y]: LateP, scale: number): LateP { return [x * scale, y * scale]; }
function rotate([x, y]: LateP, deg: number): LateP {
  const c = Math.cos(deg * R), s = Math.sin(deg * R);
  return [x * c - y * s, x * s + y * c];
}
const along = (a: LateP, b: LateP, t: number) => plus(a, times(sub(b, a), t));
const fmt = ([x, y]: LateP) => `${x.toFixed(2)} ${y.toFixed(2)}`;
const alongAngle = (u: LateP) => Math.atan2(-u[0], u[1]) / R;

export function lateFoot(f: number, x: number, y: number, direction: Sign, plan: readonly Footfall[]): LateFoot {
  for (const [start, stop, goal, lift, next, ground] of plan) {
    if (f < start) break;
    const to = next ?? direction;
    if (f < stop) {
      const t = clamp((f - start) / (stop - start));
      return { x: x + (goal - x) * (t * t * (3 - t * 2)), y: y + ((ground ?? y) - y) * (t * t * (3 - 2 * t)) - lift * Math.sin(Math.PI * t), direction: t < .44 ? direction : to, roll: Math.sin(2 * Math.PI * t) * 13 * to };
    }
    x = goal;
    y = ground ?? y;
    direction = to;
  }
  return { x, y, direction, roll: 0 };
}

/** Two bones, one declared planted endpoint. Body weight moves over the ankle; the sole doesn't follow the hip. */
function elbowAt(origin: LateP, target: LateP, up: number, down: number, side: number) {
  const axis = norm(sub(target, origin));
  const d = clamp(Math.hypot(...sub(target, origin)), Math.abs(up - down) + .01, up + down - .015);
  const a = (up * up - down * down + d * d) / (2 * d);
  const b = Math.sqrt(Math.max(0, up * up - a * a));
  return {
    mid: plus(plus(origin, times(axis, a)), times([-axis[1], axis[0]], b * side)),
    end: plus(origin, times(axis, d)),
  };
}
function limbRibbon(a: LateP, b: LateP, c: LateP, widths: readonly [number, number, number], skinny = 1) {
  const n1 = norm([b[1] - a[1], a[0] - b[0]]), n2 = norm([c[1] - b[1], b[0] - c[0]]);
  const n = norm(plus(n1, n2));
  const [u, v, w] = widths.map(x => x * skinny / 2);
  const [a1, b1, c1] = [plus(a, times(n1, u)), plus(b, times(n, v)), plus(c, times(n2, w))];
  const [a2, b2, c2] = [sub(a, times(n1, u)), sub(b, times(n, v)), sub(c, times(n2, w))];
  return `M${fmt(a1)}Q${fmt(b1)} ${fmt(along(b1, c1, .25))}L${fmt(c1)}L${fmt(c2)}L${fmt(along(b2, c2, .23))}Q${fmt(b2)} ${fmt(a2)}Z`;
}
const tagSkin = "#e9ac86", tagShade = "#c87c60", shirt = "#fffbe1", cuff = "#dedcca";
function HandLate({ spread, curl, mirror, skin=tagSkin, shade=tagShade }: { spread: number; curl: number; mirror: Sign; skin?:string; shade?:string }) {
  const flex = clamp(curl), fan = clamp(spread);
  return (
    <g transform={`scale(${mirror} 1)`} fill={skin}>
      <path d="M-13 -7Q-12 0 -17 7Q-19 14 -15 25Q-12 32 -7 32L14 30Q19 22 16 11L12 -4Z" />
      <path fill={shade} opacity=".49" d="M-11 -4Q-12 4 -14 11Q-16 23 -7 30Q-14 27 -16 23Q-20 13 -14 2Z" />
      <path
        d={`M-14 11Q${-26 - fan * 4} ${9 - flex * 4} ${-28 + flex * 3} ${16 + flex * 3}Q${-30 + flex * 4} ${20 + flex * 4} ${-24 + flex * 4} ${22 + flex * 4}L-11 27Z`}
      />
      {[-11, -3, 5, 13].map((n, i) => {
        const distal = [45, 50, 47, 40][i] - flex * (11 + (i === 0 ? 0 : i * 1.8));
        const tip = n + fan * (i - 1.5) * 3.6 - flex * (3.5 - i * .8);
        const a = i === 3 ? 4 : 4.7;
        return (
          <path key={n} d={`M${n - a} ${20 - i * .75}Q${n - a - 1} ${30 - i} ${tip - a} ${distal - 4}Q${tip - a * .75} ${distal + 1} ${tip} ${distal + 1}Q${tip + a} ${distal + .9} ${tip + a} ${distal - 3}L${n + a} 22Z`} />
        );
      })}
      <path fill={shade} opacity=".49" d={`M-11 25Q-4 ${18 - flex * 3} 4 20L4 22Q-5 ${19 - flex} -10 27ZM-13 10Q-10 8 -7 10L-8 12Z`} />
    </g>
  );
}

export function lateWorldParts({ f, bodyX, bodyY, bodyScale = .93, leftPlan, rightPlan, leftStart, rightStart, groundL, groundR }: {
  f: number; bodyX: number; bodyY: number; bodyScale?: number;
  leftPlan: readonly Footfall[]; rightPlan: readonly Footfall[];
  leftStart: number; rightStart: number; groundL: number; groundR: number;
}): LateFloor {
  return {
    x: bodyX, y: bodyY, scale: bodyScale,
    left: lateFoot(f, leftStart, groundL, -1, leftPlan),
    right: lateFoot(f, rightStart, groundR, 1, rightPlan),
  };
}
function LegLate({ foot, floor, shift, id, isVance = false }: { foot: LateFoot; floor: LateFloor; shift: number; id: Sign; isVance?: boolean }) {
  const s = floor.scale ?? .93;
  const x = (foot.x - floor.x) / s, y = (foot.y - floor.y) / s;
  const a: LateP = [id * 33, -333 + shift];
  const b: LateP = [x, y - 25];
  // Limit the bend direction independently for each foot in staged diagonal motion.
  const k = elbowAt(a, b, 154, 161, id === -1 ? 1 : -1).mid;
  const base = isVance ? "#2b2246" : "#343a50";
  const inside = isVance ? "#211a36" : "#252a3d";
  const light = isVance ? "#362c50" : "#454e63";
  return (
    <g>
      <path fill={id === -1 ? base : inside} d={limbRibbon(a, k, b, [67, 53, 42])} />
      <path fill={light} opacity={id === -1 ? ".68" : ".39"} d={limbRibbon(along(a, k, .22), k, along(k, b, .55), [13, 10, 1])} />
      <g transform={`translate(${x} ${y}) rotate(${foot.roll ?? 0}) scale(${foot.direction} 1)`}>
        <path fill={isVance ? "#141824" : "#fffbed"} d="M-24 -33H21Q29 -24 40 -18L60 -13Q66 -11 66 -4L-28 -4Q-32 -11 -24 -33Z" />
        <path fill={isVance ? "#0b0f18" : "#93a6b0"} d="M-27 -8H65Q67 -4 65 -1Q63 0 57 0H-28Z" />
      </g>
    </g>
  );
}

function LateArm({ side, p, shift, floor, palm, narrow, isVance=false, onlyPalm=false }: { side: Sign; p: Pose; shift: number; floor: LateFloor; palm?: LatePalm; narrow: number; isVance?: boolean; onlyPalm?: boolean }) {
  const scale = floor.scale ?? .93;
  const right = side === 1;
  const tuck = right ? Math.max(0, -p.kopfDrehung) : Math.max(0, p.kopfDrehung);
  const shoulder: LateP = [side * ((isVance ? 78 : 82) - tuck * 9), -538 + (right ? narrow : -narrow) * 1.5];
  const polyLength = palm?.shorten ?? 0;
  const upper = (isVance?128:130) - polyLength * 24, lower = 116 - polyLength * 11;
  const skin=isVance?"#e59c66":tagSkin, shade=isVance?"#bf6443":tagShade;
  const a = (right ? p.armLinksSchulter : p.armRechtsSchulter) * side;
  const b = (right ? p.armLinksEllbogen : p.armRechtsEllbogen) * side;
  const blend=clamp(palm?.blend ?? 1);
  const explicit=palm?.angle !== undefined && blend > 0;
  const freeAngle = -a-b;
  const aimedAngle = explicit ? palm!.angle! - p.koerperNeigung : freeAngle;
  const angleDelta=((aimedAngle-freeAngle+540)%360)-180;
  const palmAngle=freeAngle + angleDelta * blend;
  const freeMid=plus(shoulder, rotate([side * 3, upper], -a));
  const freeWrist=plus(freeMid, rotate([0, lower], freeAngle));
  let mid = freeMid, wrist = freeWrist;
  if (palm?.target && blend > 0) {
    const pelvis: LateP = [0, isVance ? -340 : -330];
    const w = times(sub(palm.target, [floor.x, floor.y]), 1 / scale);
    const bodyGoal = plus(rotate(sub(w, plus(pelvis, [0, shift])), -p.koerperNeigung), pelvis);
    const wristGoal = sub(bodyGoal, rotate([0, 23], palmAngle));
    const result = elbowAt(shoulder, wristGoal, upper, lower, palm.elbow ?? side);
    mid = along(freeMid,result.mid,blend);
    wrist = along(freeWrist,result.end,blend);
  }
  const upperAxis = norm(sub(mid, shoulder));
  const sleeveEnd = along(shoulder, mid, .49);
  const sleeve = limbRibbon(along(shoulder, mid, -.05), along(shoulder, mid, .16), sleeveEnd, [35, 54, 54]);
  const c = along(shoulder, mid, .42);
  const angle = !explicit
    ? clamp(palmAngle - alongAngle(sub(wrist, mid)), -25, 25) + alongAngle(sub(wrist, mid)) : palmAngle;
  const hand = <g transform={`translate(${fmt(wrist)}) rotate(${angle})`}>
    <HandLate spread={palm?.spread ?? .15} curl={palm?.curl ?? .24} mirror={right ? 1 : -1} skin={skin} shade={shade}/>
  </g>;
  if(onlyPalm) return hand;
  return (
    <g>
      {isVance ? <>
        <path fill={right?"#362758":"#271c43"} d={limbRibbon(shoulder, mid, wrist,[45,44,36])}/>
        <ellipse cx={shoulder[0]} cy={shoulder[1]+1} rx="22.5" ry="22" fill={right?"#362758":"#271c43"}/>
        <path fill="#fff9e8" d={limbRibbon(along(mid,wrist,.877),along(mid,wrist,.945),wrist,[36,35,32])}/>
        {right && <g transform={`translate(${fmt(along(mid,wrist,.9))}) rotate(${alongAngle(sub(wrist,mid))})`}>
          <rect x="-19.5" y="-4" width="39" height="8" fill="#e6b85b" rx="2"/>
          <circle r="10.8" fill="#c28d47"/><circle cy="-1" r="8.6" fill="#fff6d7"/>
          <path d="M0 -6V-1L4 1" fill="none" stroke="#51443a" strokeWidth="1.5"/>
        </g>}
      </> : <>
        <path fill={shade} d={limbRibbon(c, mid, wrist, [48, 45, 28])} />
        <path fill={skin} d={limbRibbon(plus(c, times(upperAxis, 5)), mid, wrist, [44, 39, 25])} />
        <ellipse cx={shoulder[0]} cy={shoulder[1] + 2.6} rx="27" ry="28" fill={shirt} />
        <path d={sleeve} fill={shirt} />
        <path fill={cuff} opacity=".64" d={limbRibbon(along(shoulder, mid, .36), along(shoulder, mid, .445), sleeveEnd, [54, 54, 54])} />
      </>}
      {hand}
    </g>
  );
}

export function LateV1({ pose, floor, body = 0, hands, ears = 0, locke = 0 }: {
  pose: Partial<Pose>; floor: LateFloor; body?: number; hands?: LateHands;
  ears?: number; locke?: number;
}) {
  const p = {...grundPose, ...pose}, shift = body - p.atem * 3;
  const turn = clamp(p.kopfDrehung, -.92, .92);
  const perspective = Math.abs(turn);
  const width = 1 - .115 * perspective;
  const narrow = turn * 5;
  return (
    <g>
      <LegLate foot={floor.right} floor={floor} shift={shift} id={1} />
      <LegLate foot={floor.left} floor={floor} shift={shift} id={-1} />
      <g transform={`translate(0 ${shift}) rotate(${p.koerperNeigung} 0 -330)`}>
        <path fill="#343a50" d="M-65 -365H63L69 -318Q41 -285 3 -296Q-32 -294 -70 -315Z" />
        <path fill={shirt} d="M-70 -323L-65 -385L-90 -561L-32 -578H32L91 -561L65 -385L70 -323Q9 -309 -70 -323Z" />
        <path fill={cuff} d="M-81 -501L-55 -386L-61 -342L20 -317Q-29 -314 -70 -323L-65 -385Z" />
        <path fill={tagSkin} d={`M${-25 + narrow} -626H${25 + narrow}L${30 + narrow} -578Q0 -550 -34 -576Z`} />
        <path fill={tagShade} d={`M${-25 + narrow} -625H${25 + narrow}L${25 + narrow} -603L-3 -578L-29 -594Z`} />
        <path fill="none" stroke={cuff} strokeWidth="8" d="M-35 -576Q0 -547 34 -576" />
        <text x={22 + narrow} y="-506" fontSize="22" fontWeight="700" fill="#363951">V-1</text>
        <LateArm side={-1} p={p} floor={floor} shift={shift} palm={hands?.left} narrow={narrow} />
        <LateArm side={1} p={p} floor={floor} shift={shift} palm={hands?.right} narrow={narrow} />
        <g transform={`translate(${turn * 10} -676) rotate(${p.kopfNeigung} 0 90) skewX(${-turn * 3.5}) scale(${.74 * width} .74)`}>
          <ErijonKopf licht locke={locke} pose={{ ...p, kopfDrehung: turn * (1.25 + ears * .18) }} />
        </g>
      </g>
    </g>
  );
}

export function lateVanceWatch(x: number, y: number, p: Partial<Pose>, cuffForward = 104): LateP {
  const a = p.armLinksSchulter ?? 17, b = p.armLinksEllbogen ?? -134;
  const start: LateP = [78, -538];
  const elbow = plus(start, rotate([4, 128], -a));
  const cuff = plus(elbow, rotate([0, cuffForward], -a - b));
  const rotated = plus(rotate(plus(cuff, [0, 340]), p.koerperNeigung ?? 0), [0, -340]);
  return plus([x,y], times(rotated, .86));
}

/** The original day suit and Duc's original head, with poseable sleeves and asymmetric feet. */
export function LateVanceExit({ pose, floor, side, body = 0, hand, onlyPalm = false }: {
  pose: Partial<Pose>; floor: LateFloor; side: number; body?: number; hand?: LatePalm; onlyPalm?: boolean;
}) {
  const p = {...grundPose, ...pose};
  const turn = clamp(side);
  const b = 1 - .22 * turn;
  const faceX = -27*turn;
  return (
    <g>
      {!onlyPalm&&<>
        {/* The trouser seat overlaps the moving leg tops even when the jacket counter-rotates. */}
        <path fill="#2b2246" transform={`translate(0 ${body})`}
          d="M-64 -357Q-29 -369 0 -365Q34 -365 64 -357L62 -322Q42 -309 20 -311H-25Q-46 -309 -61 -322Z"/>
        <LegLate foot={floor.right} floor={floor} shift={body} id={1} isVance />
        <LegLate foot={floor.left} floor={floor} shift={body} id={-1} isVance />
      </>}
      <g transform={`translate(0 ${body}) rotate(${p.koerperNeigung} 0 -340) scale(${1 - .24 * turn} 1)`}>
        {!onlyPalm&&<>
          <path fill="#362758" d="M-70 -330L-86 -536Q-82 -556 -60 -562L-24 -572H24L60 -562Q82 -556 86 -536L70 -330Z"/>
          <path fill="#e59c66" d="M-24 -612L-26 -566Q0 -552 26 -566L24 -612Z" />
          <path fill="#bf6443" d="M-24 -598Q0 -580 24 -598L25 -584Q0 -566 -25 -584Z" />
          <path fill="#fff9e8" d="M-30 -572H30L0 -470Z" />
          <path fill="#be5445" d="M-9 -566H9L5 -546L12 -486L0 -462L-12 -486L-5 -546Z" />
          <path fill="#271c43" d="M28 -574L52 -532L36 -524L50 -516L0 -446L24 -572ZM-28 -574L-52 -532L-36 -524L-50 -516L0 -446L-24 -572Z" />
          <rect x="-4" y="-420" width="8" height="8" rx="4" fill="#271c43" />
          <LateArm isVance side={-1} p={p} floor={floor} shift={body} narrow={turn * 4} palm={{curl:.61,spread:.065}}/>
          <g transform={`translate(${faceX} ${-676 - p.atem}) rotate(${p.kopfNeigung - 3 * turn} 0 85) skewX(${turn * 8}) scale(${.74 * b} .74)`}>
            <DucKopf pose={{ ...p, blickX: p.blickX - .3 * turn }} />
          </g>
        </>}
        <LateArm isVance side={1} p={p} floor={floor} shift={body} narrow={turn * 4} palm={hand ?? {curl:.61,spread:.065}} onlyPalm={onlyPalm}/>
      </g>
    </g>
  );
}
