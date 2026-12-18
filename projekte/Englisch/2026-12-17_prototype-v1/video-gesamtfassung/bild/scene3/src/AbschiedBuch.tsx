/** A single rigid paperback pivots off the bench about its near edge.
 * Dimensions are in set units, matching the original Buch model at rest. */
import { Buch } from "./sets/parkbank/Kulisse";

export const AbschiedBuch = ({ turn }: { turn: number }) => {
  if (turn <= 0) return <Buch x={0} y={0} k={1.06} />;
  // Near edge P→Q; u across, v up the cover, e projects the page block's depth.
  // This swizzles a cover plus its real thickness instead of stretching the page band.
  const a = turn * 1.36, ca = Math.cos(a), sa = Math.sin(a);
  const x = -32 + 3 * turn, y = 1 + 29 * turn;
  const ux = 74 - 14 * turn, uy = -2.2 * turn;
  const vx = -8 * ca + 1.3 * sa, vy = -15 * ca - 75 * sa;
  const ex = 2 * ca + 6.3 * sa, ey = 9.5 * ca + 0.7 * sa;
  const point = (u: number, v: number, e = 0) =>
    `${x + u * ux + v * vx + e * ex},${y + u * uy + v * vy + e * ey}`;
  const poly = (...p: string[]) => "M" + p.join("L") + "Z";
  return (
    <g transform="scale(1.06)">
      <path fill="#672b27" d={poly(point(-.01,0,1.08),point(1.015,0,1.08),point(1.015,1,1.08),point(-.01,1,1.08))}/>
      <path fill="#ecdcb9" d={poly(point(.018,0),point(.982,0),point(.982,0,.84),point(.018,0,.84))}/>
      <path fill="#c6a67b" d={poly(point(.982,0),point(.982,1),point(.982,1,.84),point(.982,0,.84))}/>
      <path fill="#8e3b34" d={poly(point(0,0),point(1,0),point(1,1),point(0,1))}/>
      <path fill="#723028" d={poly(point(0,0),point(.095,0),point(.095,1),point(0,1))}/>
      <path fill="#9e5043" d={poly(point(.103,0),point(.13,0),point(.13,1),point(.103,1))}/>
      <g transform={`matrix(${ux/100} ${uy/100} ${-vx/135} ${-vy/135} ${x+vx} ${y+vy})`}>
        <rect x="17" y="12" width="72" height="111" rx="1.7" fill="none" stroke="#c59e68" strokeWidth="1.8" opacity={.8*turn}/>
        <path fill="#dfc07b" d="M22 38H77V42H22zM30 50H70V53H30z"/>
        <path fill="#c9a86a" d="M34 94h32v3H34z" opacity={turn}/>
      </g>
      <path fill="#d9c39b" d={poly(point(.89,1),point(1,1),point(1,.86),point(.95,.90))}/>
    </g>
  );
};
