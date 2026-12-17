import { ErijonKopf } from "./figuren/stilB/erijon";
import { DanielKopf } from "./figuren/stilB/daniel";
import { LewisKopf } from "./figuren/Lewis";
import type { Pose } from "./figuren/typen";
export type P = [number, number];
export type Hand = [number, number, number, number?]; // Handgelenk, Winkel, Beugung der Finger
export type Rolle = "V" | "D" | "F";
export const mix = (a: number, b: number, t: number) => a + (b - a) * t;
export const clamp = (x: number) => Math.max(0, Math.min(1, x));
export function ease(x: number, a: number, b: number) {
  const t = clamp((x - a) / (b - a));
  return t * t * (3 - 2 * t);
}
export const pulse = (x: number, a: number, b: number, c: number, d: number) =>
  ease(x, a, b) - ease(x, c, d);
export const move = (a: Hand, b: Hand, t: number): Hand => [
  mix(a[0], b[0], t),
  mix(a[1], b[1], t),
  mix(a[2], b[2], t),
  mix(a[3] ?? 0, b[3] ?? 0, t),
];
const colors = {
  V: [
    "#e9ac86",
    "#c87c60",
    "#fffce4",
    "#e4dfc9",
    "#343a50",
    "#202539",
    "#fffbed",
  ],
  D: [
    "#f2b08a",
    "#d27b5c",
    "#b98a52",
    "#946a3a",
    "#464653",
    "#282939",
    "#543728",
  ],
  F: [
    "#f3bca0",
    "#d5886d",
    "#3b5249",
    "#273932",
    "#253149",
    "#192135",
    "#222433",
  ],
};
export type Body = {
  r: Rolle;
  x: number;
  y: number;
  lean: number;
  tilt: number;
  pose: Partial<Pose>;
  left: Hand;
  right: Hand;
  feet: [P, P];
  sit: number;
  breath: number;
};
export function body(r: Rolle, x: number, sit = 0): Body {
  const y = 602 + sit * 91;
  return {
    r,
    x,
    y,
    lean: 0,
    tilt: 0,
    pose: {},
    left: [x - 106, y + 20, 97, 0.44],
    right: [x + 106, y + 20, 83, 0.44],
    feet: [
      [x - 45, 932],
      [x + 45, 932],
    ],
    sit,
    breath: 0,
  };
}
// Der Standfuß ruht von der Landung bis zum nächsten Abstoß in Weltkoordinaten.
export function walk(
  b: Body,
  from: number,
  to: number,
  u: number,
  count: number,
  still = false,
) {
  const step = clamp(u) * count,
    dx = (to - from) / count;
  b.x = from + dx * step;
  b.y -= still ? 0 : 6 * Math.sin(Math.PI * step) ** 2;
  for (let i = 0; i < 2; i++) {
    const j = dx > 0 ? 1 - i : i,
      start = Math.max(
        0,
        Math.floor((Math.min(count - 0.00001, step) - j) / 2) * 2 + j,
      );
    const t = step < j ? 0 : clamp(step - start),
      a = start <= 1 ? 0 : Math.max(0, start - 0.5),
      z = start >= count - 2 ? count : Math.min(count, start + 1.5);
    b.feet[i] = [
      from + dx * mix(a, z, ease(t, 0, 1)) + (2 * i - 1) * 36,
      932 - 32 * Math.sin(Math.PI * t) ** 2,
    ];
  }
}
function Limb({
  a,
  b,
  w,
  v,
  c,
  shade,
}: {
  a: P;
  b: P;
  w: number;
  v: number;
  c: string;
  shade: string;
}) {
  const dx = b[0] - a[0],
    dy = b[1] - a[1],
    l = Math.hypot(dx, dy);
  return (
    <g
      transform={`translate(${a}) rotate(${(Math.atan2(-dx, dy) * 180) / Math.PI})`}
    >
      <path
        fill={c}
        d={`M${-w} 0 A${w} ${w} 0 0 1 ${w} 0 L${v} ${l} A${v} ${v} 0 0 1 ${-v} ${l}Z`}
      />
      <path fill={shade} d={`M${w} 0L${v} ${l}l-6 2Z`} />
    </g>
  );
}
export function Finger({
  h,
  r,
  side = 1,
}: {
  h: Hand;
  r: Rolle;
  side?: number;
}) {
  const [x, y, a, k = 0] = h,
    [skin, dark] = colors[r];
  return (
    <g
      transform={`translate(${x} ${y}) rotate(${a}) scale(1 ${side})`}
      fill={skin}
    >
      <path d="M-6 -15 Q16 -22 31 -15 L34 12 Q17 22 -6 15Z" />
      <path fill={dark} d="M-6 11Q12 17 30 9L34 14Q16 22 -6 15Z" />
      {[0, 1, 2, 3].map((i) => (
        <g
          key={i}
          transform={`translate(22 ${i * 8.5 - 13}) rotate(${(i - 1) * 4 * (1 - k)})`}
        >
          <rect
            rx="4.6"
            width={
              9 +
              [25, 29, 25, 18][i] *
                (1 - (k < 0 && i === 0 ? 0 : Math.abs(k) * 0.89))
            }
            height="9.6"
            y="-4.8"
          />
          <path
            d={`M5 4h${[24, 27, 24, 17][i] * (1 - (k < 0 && i === 0 ? 0 : Math.abs(k) * 0.89))}`}
            stroke={dark}
            strokeWidth="1.3"
            opacity=".65"
          />
        </g>
      ))}
      <g transform={`rotate(${-32 + Math.abs(k) * 64} 10 -12)`}>
        <rect x="4" y="-17" width="31" height="13" rx="6.5" fill={dark} />
        <rect x="4" y="-19" width="31" height="13" rx="6.5" />
      </g>
    </g>
  );
}
export function Arm({ b, side }: { b: Body; side: number }) {
  const [skin, dark, cloth, shadow] = colors[b.r],
    v = b.r === "V",
    h = side < 0 ? b.left : b.right;
  const rad = (b.lean * Math.PI) / 180,
    cs = Math.cos(rad),
    sn = Math.sin(rad);
  const shoulder: P = [
    b.x + side * 83 * cs + 207 * sn,
    b.y + side * 83 * sn - 207 * cs - b.breath,
  ];
  const wrist: P = [h[0], h[1]],
    dx = h[0] - shoulder[0],
    dy = h[1] - shoulder[1],
    len = Math.max(1, Math.hypot(dx, dy));
  // Verkürzung bei vor dem Oberkörper liegendem Unterarm. Ellbogen außen und unten führen.
  const bend = Math.min(
    106,
    Math.sqrt(Math.max(0, 122 ** 2 - (len * 0.5) ** 2)),
  );
  const ex =
      side *
      (0.42 +
        0.32 * clamp((155 - dy) / 110) -
        0.47 * clamp(Math.abs(dx) / 110)),
    ey = 0.3 + 0.65 * clamp((100 - dy) / 115);
  const elbow: P = [
    shoulder[0] + dx * 0.5 + ex * bend,
    shoulder[1] + dy * 0.5 + ey * bend,
  ];
  const hem: P = [
    mix(shoulder[0], elbow[0], 0.55),
    mix(shoulder[1], elbow[1], 0.55),
  ];
  return (
    <>
      <Limb
        a={shoulder}
        b={elbow}
        w={25}
        v={22}
        c={v ? skin : cloth}
        shade={v ? dark : shadow}
      />
      {v && (
        <Limb a={shoulder} b={hem} w={29} v={29} c={cloth} shade={shadow} />
      )}
      <Limb
        a={elbow}
        b={wrist}
        w={22}
        v={v ? 16 : 19}
        c={v ? skin : cloth}
        shade={v ? dark : shadow}
      />
      {!v && (
        <Limb
          a={[mix(elbow[0], h[0], 0.93), mix(elbow[1], h[1], 0.93)]}
          b={wrist}
          w={20}
          v={19}
          c={shadow}
          shade={shadow}
        />
      )}
      <Finger r={b.r} h={h} side={side} />
    </>
  );
}
export function Person({ b, skip = 0 }: { b: Body; skip?: number }) {
  const { r, x, y, lean, tilt, breath, pose, feet, sit } = b,
    [skin, dark, c, d, pants, seam, shoe] = colors[r],
    D = r === "D",
    V = r === "V";
  return (
    <g>
      {feet.map(([fx, fy], i) => {
        const s = i * 2 - 1;
        const knee: P = [
          mix(x + s * 36, fx, 0.46) +
            s * (sit * 15 + Math.max(0, 932 - fy) * 0.38),
          mix((fy + y) / 2 - 12, y + 39, sit),
        ];
        return (
          <g key={i}>
            <ellipse
              cx={fx}
              cy="933"
              rx="53"
              ry="7"
              fill="#231c25"
              opacity={0.32 * clamp((fy - 896) / 36)}
            />
            <Limb
              a={[x + s * 33, y - 3]}
              b={knee}
              w={34}
              v={28}
              c={pants}
              shade={seam}
            />
            <Limb
              a={knee}
              b={[fx, fy - 21]}
              w={28}
              v={22}
              c={pants}
              shade={seam}
            />
            <g transform={`translate(${fx} ${fy}) scale(${s} 1)`}>
              <path fill={shoe} d="M-23 -34H22L46 -18Q54 -14 54 -4H-23Z" />
              <path fill={V ? "#95a8ae" : "#231f23"} d="M-23 -7H54V0H-23Z" />
            </g>
          </g>
        );
      })}
      <g transform={`translate(${x} ${y - breath}) rotate(${lean})`}>
        <path
          d={`M-71 7L-67 -55 -94 -232 -32 -248H32L94 -232 67 -55 71 7Z`}
          fill={V || D ? c : "#3b5249"}
        />
        {V ? (
          <>
            <path fill={d} d="M-82 -176L-56 -54 -62 -15 20 7H-71L-67 -55Z" />
            <text
              x="20"
              y="-175"
              fontFamily="Arial"
              fontSize="22"
              fontWeight="bold"
              fill="#363951"
            >
              V-1
            </text>
          </>
        ) : (
          <>
            {!D && <path fill="#f4efde" d="M-21 -244H21L28 6H-28Z" />}
            <path
              fill={c}
              d={
                D
                  ? `M-84 ${132 - 95 * sit}L-96 -204Q-92 -230 -66 -235L-26 -245H26L66 -235Q92 -230 96 -204L84 ${132 - 95 * sit}Z`
                  : "M-75 9L-98 -226 -24 -248H-16L-25 9ZM75 9L98 -226 24 -248H16L25 9Z"
              }
            />
            {D && <path d="M-32 -244H32L0 -140Z" fill="#3f5a4a" />}
            {[-1, 1].map((s) => (
              <g key={s} transform={`scale(${s} 1)`} fill={d}>
                <path
                  d={
                    D
                      ? "M28 -246L56 -200 40 -192 54 -182 0 -110 24 -244Z"
                      : "M33 -248L18 -246 23 -192 54 -215ZM21 -198H25V8H21ZM42 -61L68 -72V-65L42 -54Z"
                  }
                />
              </g>
            ))}
            {D &&
              [-80, -14, 52].map((q) => (
                <circle
                  key={q}
                  cx="13"
                  cy={q}
                  r="6"
                  fill="#593721"
                  opacity={q === 52 ? 1 - sit : 1}
                />
              ))}
          </>
        )}
        <path d="M-26 -303H26L33 -246Q0 -220 -33 -246Z" fill={skin} />
        <path d="M-27 -300H27L29 -273L-4 -250L-30 -267Z" fill={dark} />
        {V && (
          <path
            d="M-36 -246Q0 -213 36 -246"
            stroke={d}
            fill="none"
            strokeWidth="8"
          />
        )}
        <g
          transform={`rotate(${tilt} 0 -267) translate(0 ${r === "F" ? -338 : -346}) scale(${r === "F" ? 0.872 : 0.74})`}
        >
          {V ? (
            <ErijonKopf pose={pose} licht />
          ) : D ? (
            <DanielKopf pose={pose} dunkleBrille />
          ) : (
            <LewisKopf pose={pose} />
          )}
        </g>
      </g>
      {skip !== -1 && <Arm b={b} side={-1} />}
      {skip !== 1 && <Arm b={b} side={1} />}
    </g>
  );
}
