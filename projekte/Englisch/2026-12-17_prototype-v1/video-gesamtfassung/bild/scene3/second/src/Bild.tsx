import { AbschiedBuch } from "./AbschiedBuch";
import { Telefon, halte, Rahmen } from "./Telefon";
import { V1VonUnten, InsertHandgelenk } from "./sets/parkbank/Inserts";
import type { ReactNode } from "react";
import {
  ParkHintergrund,
  Bank,
  VorderBaum,
  Buch,
  Einkaufstasche,
} from "./sets/parkbank/Kulisse";
import { InsertBuch, InsertHandBank } from "./sets/parkbank/Inserts";
import { parkPalette } from "./sets/parkbank/Farben";
import {
  Finger,
  Person,
  body,
  move,
  walk,
  mix,
  ease,
  pulse,
  type Body,
} from "./Spiel";
import shots from "./cues.json";
type Cam = [number, number, number];
const lerp = (a: Cam, b: Cam, t: number): Cam => [
  mix(a[0], b[0], t),
  mix(a[1], b[1], t),
  mix(a[2], b[2], t),
];
// Zeitangaben in lokalen Bildern, jeweils ab dem ersten Bild der Einstellung.
export function regie(s: number, f: number) {
  const { len, start, cues } = shots[s - 1],
    g = start + f,
    t = f / len,
    sin = Math.sin;
  const e = (a: number, b: number) => ease(f, a, b),
    beat = (a: number, b: number, c: number, d: number) => pulse(f, a, b, c, d);
  const cold = s >= 26 ? 1 : s === 25 ? e(12, 101) : 0,
    p = parkPalette(cold),
    sun = s < 5 ? 0.14 : s <= 8 ? 0.2 + 0.13 * (s - 5 + t) : 0.73;
  const props = { p, sonnenstand: sun };
  let cam: Cam = [960, 514, 1.15],
    front: ReactNode = null,
    back: ReactNode = null,
    insert: ReactNode = null;
  const v = body("V", 817, 1),
    d = body("D", 1110, 1),
    l = body("F", 1560);
  let actors: Body[] = [d, v],
    behind = false;
  const near = s >= 13 ? 1 : 0;
  const smile = s < 15 ? 1 : s === 15 ? 1 - e(2, 34) : 0;
  v.lean = 3 - 9 * (1 - smile);
  v.tilt = 3 * smile;
  v.pose = {
    blickX: 0.85,
    blickY: 0,
    kopfDrehung: 0.64,
    mundKurve: smile * 0.76 - 0.29 * (1 - smile),
    brauenWinkel: 0.13 + 0.72 * (1 - smile),
    brauenHoehe: 0.25 + 0.2 * (1 - smile),
  };
  v.left = [755, 662, 32, 0.48];
  v.right = move([890, 664, 143, 0.41], [904, 690, 2, 0.07], near);
  d.lean = -3;
  d.tilt = -4;
  d.pose = { mundKurve: 0.44, brauenHoehe: 0.12 };
  d.left = [1023, 690, 178, 0.07];
  d.right = [1177, 663, 140, 0.43];
  back = (
    <Buch x={702} y={699} k={1.04} winkel={-5} schattenFarbe={p.schatten} />
  );
  // 3.01–04 · Die Einladung
  if (s <= 4) {
    const come = s === 1 ? beat(0, 39, 48, 62) + e(69, 113) : 1,
      go = s === 4 ? e(0, 68) : 0;
    const sit = s === 4 ? e(65, 97) : 0;
    const tap = s === 3 ? beat(72, 107, 125, 165) : 0;
    d.lean = s === 3 ? -1.5 : 0;
    d.tilt = s === 3 ? -3 + 5 * beat(198, 224, 251, 318) : 0;
    d.pose.mundKurve = 0.24 + 0.39 * tap;
    d.left = move([1044, 661, 14, 0.62], [1044, 386, -46, -0.95], tap);
    d.left[0] -= 49 * Math.sin(tap * Math.PI);
    d.left[1] += 5 * beat(110, 115, 117, 122);
    d.right = [1177, 662, 164, 0.57];
    if (s === 1)
      d.left = move(d.left, [934, 637, 190, 0.05], beat(248, 270, 300, 324));
    const approach = s === 4 ? Math.min(1, f / 68) : 0;
    Object.assign(v, body("V", 308, sit));
    walk(v, 308, 745, approach, 5);
    v.lean =
      mix(2 + 10 * come, 0, go) -
      9 * (s === 4 ? beat(55, 73, 81, 98) : 0) -
      5 * sit;
    v.tilt = mix(8 * come, 0, go) - 4 * (s === 2 ? beat(45, 64, 78, 101) : 0);
    v.pose = {
      blickX: 0.91,
      blickY: 0.43,
      kopfDrehung: 0.58,
      brauenWinkel: 0.78,
      brauenHoehe: 0.25,
      mundKurve: -0.46,
    };
    if (s === 1) {
      v.pose.blickY = 0.43 - 1.4 * beat(39, 44, 74, 96);
      v.pose.blickX = 0.91 - 1.5 * beat(38, 42, 60, 74);
    }
    v.left = [v.x - 62, v.y - 54, 9, 0.68];
    v.right = [v.x + 92, v.y - 92, 222, 0.67];
    v.right = move(v.right, [v.x + 88, v.y - 18, 132, 0.35], go);
    v.left = move(v.left, [v.x - 73, v.y - 20, 44, 0.53], go);
    behind = true;
    actors = [v, d];
    back = null;
    front = (
      <>
        <Buch x={1110} y={668} k={1.31} winkel={-4} />
        <Finger h={d.right} side={1} r="D" />
        {tap < 0.7 && <Finger h={d.left} side={-1} r="D" />}
      </>
    );
    if (s === 1) {
      cam = [775 + 35 * t, 530, 1.21 + 0.18 * t];
      const flight = ease(f, 36, 102),
        wing = sin(f * 0.79) * 19;
      front = (
        <>
          {front}
          <g
            transform={`translate(${546 + 554 * flight} ${410 - 470 * flight}) rotate(-28)`}
            fill="#542e23"
          >
            <path
              d={`M-28 3L-9 -4L-24 ${wing - 6}Q-6 ${wing - 4} 3 -5Q11 -14 15 -7L23 -4L15 -2Q10 10 -8 3L-26 10Z`}
            />
          </g>
          {[0, 1, 2, 3].map((i) => (
            <path
              key={i}
              d="M-9 0Q-2 -9 11 1Q0 8 -9 0"
              fill="#c56b2f"
              opacity={beat(40 + i * 5, 50 + i * 5, 140, 159)}
              transform={`translate(${474 + i * 36 + sin(f * 0.1 + i) * 24} ${262 + 4 * (f - i * 6)}) rotate(${f * 5 + i * 64})`}
            />
          ))}
        </>
      );
    } else if (s === 2) {
      cam = [443, 328, 2.73 + 0.32 * t];
      v.pose.blickY = 0.52 - 0.59 * beat(55, 74, 83, 104);
    } else if (s === 3) cam = [1070, 398, 2.92 + 0.52 * t];
    else cam = [818 + 79 * t, 536, 1.14];
  }
  // 3.05–08 · Die Nachmittage im Park
  if (s === 5 || s === 6) {
    const pass = e(17, 89),
      release = e(84, 107),
      receive = e(18, 65),
      settle = e(89, 138);
    Object.assign(v, body("V", 760, 1));
    v.lean = -5 + 14 * receive - 8 * settle;
    d.lean = -3 - 6 * beat(12, 61, 83, 124);
    v.pose = {
      blickX: 0.69 - 0.66 * settle,
      blickY: 1.32,
      kopfDrehung: 0.34,
      brauenWinkel: 0.34,
    };
    v.tilt = 3;
    const bx = 1110 - 185 * pass - 154 * settle,
      by = 668 - 104 * pass + 32 * settle;
    d.left = move([bx - 62, by + 9, 13, 0.64], [1023, 682, 166, 0.26], release);
    d.right = move(
      [bx + 62, by - 1, 165, 0.68],
      [1177, 669, 143, 0.41],
      release,
    );
    v.right = move(
      [842, 670, 136, 0.44],
      [bx + 43, by + 25, 243, 0.55],
      receive,
    );
    v.right[0] = Math.min(957, v.right[0]);
    v.left = move(
      [691, 671, 28, 0.53],
      [bx - 61, by + 16, -13, 0.52],
      e(75, 121),
    );
    back = null;
    front = (
      <>
        <Buch x={bx} y={by} k={1.3} winkel={-4 + 7 * pass} />
        <Finger h={d.right} r="D" />
        <Finger h={v.right} r="V" />
        <Finger h={v.left} r="V" side={-1} />
      </>
    );
    cam = [947 - 55 * t, 486, 1.76 + 0.15 * t];
    if (s === 6) {
      insert = <InsertBuch />;
      cam = [952, 536, 1.01 + 0.095 * t];
    }
  }
  if (s === 7 || s === 8) {
    const read = s === 7,
      look = read ? 0 : e(36, 87),
      turn = read ? 0 : e(63, 132);
    const pos = (f + 12) % 53,
      row = Math.floor((f + 12) / 53) % 4;
    v.lean = read ? 3 : 3 - 3 * look;
    v.tilt = read ? 4 : 4 - 6 * turn;
    v.pose = {
      blickX: read ? (pos / 53 - 0.5) * 0.8 : turn * 0.9,
      blickY: 1.69 * (1 - look),
      kopfDrehung: 0.62 * turn,
      brauenHoehe: 0.16,
      mundKurve: 0.83 * turn,
      augenOffen: 1 - 0.09 * turn,
    };
    d.tilt = -4 + 6 * (beat(30, 46, 49, 66) + beat(103, 120, 125, 149));
    d.pose.mundKurve = 0.55;
    v.left = [738, 662, 0, 0.51];
    v.right = [899, 660, 180, 0.32];
    const px = 782 + 80 * beat(0, 43, 43, 53),
      py = 624 + row * 8 - 7 * beat(42, 47, 49, 53);
    if (read) v.right = [px + 48, py + 15, 189, -0.96];
    back = null;
    front = (
      <>
        <g transform="translate(818 641)">
          <path d="M-78 -29L0 -16L78 -29V30L0 41L-78 30Z" fill="#783631" />
          {[-1, 1].map((q) => (
            <g key={q} transform={`scale(${q} 1)`}>
              <path
                d="M0 -19Q26 -36 73 -33V22Q27 21 0 34Z"
                fill={q > 0 ? "#fff5cd" : "#eddaae"}
              />
              {[0, 1, 2, 3, 4].map((i) => (
                <path
                  key={i}
                  transform={`translate(0 ${i * 8})`}
                  d="M9 -14Q32 -22 62 -22"
                  stroke="#ae9062"
                  strokeWidth="2"
                  fill="none"
                />
              ))}
            </g>
          ))}
        </g>
        <Finger h={v.left} r="V" side={-1} />
        <Finger h={v.right} r="V" />
      </>
    );
    cam = read
      ? [955 - 31 * t, 473, 1.83 + 0.18 * t]
      : [859, 470 - 54 * t, 2.09 + 0.59 * t];
  }
  // 3.09–16 · Die Lektion und der erste Zweifel
  if (s >= 9 && s <= 12) {
    const ask = s === 9 ? e(419, 479) : 1;
    v.pose.mundKurve = 0.17 - 0.43 * ask;
    v.pose.brauenWinkel = 0.17 + 0.38 * ask;
    v.pose.blickX = 0.78;
    v.lean = 2;
    if (s === 9) {
      cam = [957 - 34 * t, 466 - 41 * t, 1.77 + 0.53 * t];
      const offer = beat(173, 219, 264, 298),
        question = e(436, 512);
      v.pose.blickY =
        1.26 * beat(183, 216, 274, 309) - 0.3 * beat(348, 387, 418, 454);
      v.pose.blickX -= 0.65 * beat(194, 209, 272, 316);
      v.right = move(v.right, [965, 559, -32, 0.04], offer);
      v.left = move(v.left, [769, 552, -41, 0.25], beat(32, 75, 139, 184));
      v.tilt = 3 + 3 * beat(295, 343, 419, 459) - 9 * question;
      v.lean += 4 * question;
      d.tilt -= 4 * beat(119, 158, 168, 216) + 3 * beat(354, 389, 402, 436);
    } else if (s === 10) {
      cam = [1084, 396, 3.54 + 0.34 * t];
      d.tilt = -4 + 5 * beat(19, 81, 95, 134) - 3 * e(190, 275);
      d.pose.mundKurve = 0.17 - 0.32 * e(90, 141);
      d.left = move(d.left, [993, 509, 210, 0.17], beat(108, 158, 190, 258));
    } else if (s === 11) {
      cam = [834, 359, 3.94 + 0.26 * t];
      v.tilt = -6 + 9 * e(33, 79);
      v.pose.brauenWinkel = 0.78;
      v.pose.brauenHoehe = 0.42;
    } else {
      cam = [966, 461, 2.07 - 0.29 * t];
      d.tilt = -4 + 6 * beat(4, 23, 29, 60);
      d.right = move(d.right, [1148, 518, 227, 0.22], beat(141, 179, 220, 286));
      v.right = move(v.right, [883, 689, 4, 0.09], e(244, 318));
      v.pose.blickY = 1.44 * e(248, 303);
      v.pose.mundKurve += 0.83 * e(229, 316);
    }
  }
  if (s === 13) {
    if (f < 56) {
      insert = <InsertHandBank abstand={117 * (1 - e(0, 39))} />;
      cam = [963, 588, 1.11 + 0.002 * f];
    } else {
      cam = [963, 437, 1.78 + 0.12 * t];
      v.tilt += 4 * beat(68, 95, 115, 148);
      v.pose.blickY = 1 - e(56, 78);
      d.tilt -= 4 * beat(150, 166, 171, 193);
    }
  }
  if (s === 14) {
    cam = [994, 439, 1.89 + 0.08 * t];
    const proud = beat(5, 32, 89, 127);
    d.tilt += 8 * proud;
    d.lean += 4 * proud;
    d.right = move(d.right, [1170, 533, 217, 0.16], proud);
    v.pose.brauenHoehe = 0.2 + 0.33 * e(66, 90);
  }
  if (s === 15) {
    cam = [817 - 40 * t, 356, 3.94 + 0.23 * t];
    v.tilt -= 6 * beat(26, 41, 48, 68);
    v.pose.blickX = 0.79 - 1.42 * beat(68, 76, 138, 144);
    v.pose.blickY = 0.98 * beat(49, 72, 140, 164);
    v.right = move(v.right, [865, 650, 151, 0.76], e(87, 152));
  }
  if (s === 16 || s === 17 || s === 18) {
    cam = [940, 442, 1.84];
    d.tilt = -4 + 8 * beat(4, 17, 32, 59);
    v.right = [865, 650, 151, 0.76];
    v.pose.blickY = -0.24;
    v.pose.blickX = 0.87;
    v.tilt = -2;
    // 3.17 · Der Weg von rechts
    if (s === 17) {
      const pan = e(0, 14),
        stop = e(39, 53),
        anger = e(89, 109);
      cam = lerp([940, 442, 1.84], [1571, 517, 1.28], pan);
      cam = lerp(cam, [1538, 327, 2.36], e(47, 103));
      actors.push(l);
      walk(l, 1920, 1560, f / 47, 4);
      l.lean = -5 + 10 * beat(38, 49, 53, 70) - 3 * anger;
      l.tilt = -4 + 6 * stop - 6 * anger;
      const swing = sin((f * Math.PI * 4) / 47) * (1 - stop);
      l.left = move(
        [l.x - 112 + swing * 24, 616, 99, 0.58],
        [1350, 463, 184, -0.93],
        anger,
      );
      l.right = [l.x + 121, 611 + 6 * swing, 85, 0.97];
      l.pose = {
        blickX: -0.95,
        kopfDrehung: -0.78,
        blickY: 0.4,
        brauenHoehe: 0.72 - 1.35 * anger,
        brauenWinkel: 0.66 - 1.5 * anger,
        mundKurve: -0.25,
        augenOffen: 1.13 - 0.21 * anger,
      };
      back = (
        <>
          {back}
          <g
            transform={`translate(${l.right[0]} ${l.right[1] + 18}) rotate(${-6 * swing + 15 * beat(39, 50, 53, 72)})`}
          >
            <Einkaufstasche x={0} y={153} k={1.1} schattenFarbe="transparent" />
          </g>
        </>
      );
    }
    if (s === 18) {
      const up = e(6, 43),
        reach = e(9, 39);
      d.y -= 91 * up;
      d.sit = 1 - up;
      d.lean = -3 + 13 * beat(0, 17, 22, 47) + 6 * up;
      d.tilt = -4 + 10 * e(0, 24);
      d.left = move(d.left, [1017, 604, 125, 0.3], up);
      d.right = move(d.right, [1343, 420, -17, 0.03], reach);
      d.right[0] += 92 * beat(8, 21, 24, 39);
      d.right[2] = mix(140, -17, e(7, 25));
      d.pose = { mundKurve: -0.38, brauenWinkel: 0.63 };
      cam = [1145 + 61 * up, 466 - 100 * up, 2.02 + 0.18 * t];
    }
  }
  // 3.19–24 · Angriff und Suche
  if (s >= 19) {
    Object.assign(d, body("D", 1110));
    d.lean = 3;
    d.tilt = 6;
    d.pose = { mundKurve: -0.37, brauenWinkel: 0.58 };
    d.left = [1017, 604, 125, 0.3];
    d.right = [1343, 420, -17, 0.03];
    v.right = [865, 650, 151, 0.76];
    v.tilt = -2;
    v.pose.blickY = -0.29;
    l.left = [1350, 463, 184, -0.93];
    l.right = [1681, 611, 85, 0.97];
    l.lean = -8;
    l.tilt = -4;
    l.pose = {
      blickX: -0.95,
      kopfDrehung: -0.78,
      blickY: 0.4,
      brauenHoehe: -0.63,
      brauenWinkel: -0.84,
      mundKurve: -0.25,
      augenOffen: 0.92,
    };
    actors = [d, v, l];
    const sack = (x: number, y: number, a: number) => (
      <g transform={`translate(${x} ${y}) rotate(${a})`}>
        <Einkaufstasche
          x={0}
          y={153}
          k={1.1}
          schattenFarbe="transparent"
          kuehlAnteil={cold}
        />
      </g>
    );
    const bag = sack(1660, 781, -13);
    if (s === 19) {
      const dad = beat(86, 104, 121, 147),
        anger = e(135, 172);
      cam = [1515 - 47 * t, 323, 2.38 + 0.45 * t];
      l.tilt = -4 + 9 * dad - 5 * anger;
      l.lean = -8 + 7 * dad - 3 * anger;
      l.pose.blickY = 0.4 - 0.62 * dad;
      l.pose.brauenWinkel = -0.84 + 1.26 * dad;
      l.left = move(l.left, [1432, 544, 216, 0.23], beat(25, 63, 125, 155));
      l.left = move(l.left, [1324, 430, 185, -0.98], anger);
      back = (
        <>
          {back}
          {sack(1681, 629, 0)}
        </>
      );
    }
    if (s === 20) {
      const rush = Math.min(1, Math.max(0, (f - 8) / 51)),
        snap = e(49, 62),
        impact = e(62, 68),
        drop = e(4, 17);
      walk(l, 1560, 1174, rush, 4);
      l.lean = -11 - 5 * snap;
      l.tilt = -9 + 10 * rush;
      l.left = move(
        [l.x - 236, 430, 185, -0.98],
        [l.x - 159, 443, 200, 0.64],
        e(0, 20),
      );
      l.left = move(
        l.left,
        [898 - impact * 66, 466 + impact * 15, 176, 0.04],
        snap,
      );
      l.right = [
        l.x + 121 + 45 * Math.sin(rush * Math.PI),
        611 - 51 * rush,
        85 + 42 * rush,
        1 - e(0, 7),
      ];
      const aside = e(14, 52);
      walk(d, 1110, 1390, aside, 3);
      d.left[0] += 280 * aside;
      // De Lacey gathers his coat as he steps back. Keep his hand inside his
      // silhouette, above Felix's swinging wrist, so the two gestures read separately.
      const gather = e(23, 48);
      d.left = move(d.left, [d.x - 42, 500 - 8 * Math.sin(gather * Math.PI), -45, .55], gather);
      d.right = move(d.right, [1514, 486, -31, 0.12], aside);
      d.tilt -= 14 * e(26, 59);
      v.lean = -6 - 22 * impact;
      v.tilt = -2 - 10 * impact;
      v.pose.brauenHoehe = 0.77;
      v.left = move(v.left, [658, 544, 212, 0.08], e(47, 69));
      v.right = move(v.right, [872, 520, 260, 0.07], e(25, 66));
      const shock = beat(60, 63, 64, 76);
      cam = lerp([1195, 522, 1.18], [995, 432, 1.67], e(8, 63));
      cam[1] += shock * 11 * sin(f * 2);
      back = (
        <>
          {back}
          {sack(1681 - 21 * drop, 629 + 152 * drop, drop * -13)}
        </>
      );
      if (f >= 68) {
        const land = e(68, 78),
          recover = e(79, 106);
        Object.assign(v, body("V", 635 - 65 * land));
        v.y = 919 + 92 * land - 39 * recover;
        v.lean = -24 + 19 * recover;
        v.tilt = -12 + 5 * recover;
        v.pose = {
          brauenWinkel: 0.92,
          mundKurve: -0.69,
          blickX: 0.81,
          blickY: -0.55,
          augenOffen: e(80, 94),
        };
        v.left = [v.x - 154, 891, 119, 0.03];
        v.right = [v.x + 140, 897, 45, 0.03];
        front = (
          <path
            fill={p.rasenVorn}
            d="M-25 828L206 791L316 804L294 768L343 795L339 777L390 815L742 796L766 769L762 791L800 758L785 790L1001 761V1040H-25Z"
          />
        );
        actors = [v];
        cam = [
          522,
          558 +
            112 * land -
            21 * recover +
            9 * sin(f * 2) * beat(75, 77, 78, 87),
          2.59,
        ];
      }
    }
    if (s >= 21) {
      back = (
        <>
          {back}
          {bag}
        </>
      );
      Object.assign(l, body("F", 1174));
      l.lean = -11;
      l.tilt = 1;
      l.pose = {
        blickX: -0.9,
        blickY: 0.78,
        kopfDrehung: -0.57,
        mundKurve: -0.35,
        brauenHoehe: -0.45,
        brauenWinkel: -0.72,
      };
      l.left = [968, 493, 167, 0.31];
      l.right = [1291, 565, 127, 0.38];
      const step = s === 21 ? e(0, 43) : 1;
      walk(d, 1390, 1192, step, 2);
      d.lean = -5 * step;
      d.tilt = -8 + 12 * step;
      d.left = move([1297, 604, 125, 0.3], [953, 452, 191, 0.06], step);
      d.right = move([1514, 486, -31, 0.12], [1323, 509, -59, 0.12], step);
      actors = [d, l];
      if (s === 21) {
        cam = [1370 - 185 * step, 416 - 51 * step, 1.73 + 0.54 * t];
        actors = [d];
        d.tilt -= 9 * beat(3, 28, 37, 66);
        d.left[1] += 69 * beat(32, 64, 82, 121);
        d.right[0] += 69 * beat(28, 66, 79, 123);
      }
      if (s >= 22) {
        const guard = s === 22 ? e(0, 33) : 1,
          pull = s === 22 ? e(18, 51) : 1;
        walk(l, 1174, 900, guard, 3);
        l.lean = -11 + 9 * guard;
        l.left = move(
          [968, 493, 167, 0.31],
          [831, 559, 83, 0.92],
          s === 22 ? e(0, 18) : 1,
        );
        l.left = move(l.left, [747, 370, 254, 0.88], pull);
        l.right = move(l.right, [1105, 443, 4, 0.34], guard);
        d.left = move(d.left, [1089, 534, 141, 0.13], guard);
        d.tilt = 4 + 3 * sin(g * 0.05);
        if (s === 22) {
          cam = [1164 - 234 * guard, 344, 1.88 + 0.34 * t];
          l.pose.brauenWinkel = -0.71 + 1.28 * e(94, 147);
          l.tilt -= 6 * beat(30, 52, 62, 88);
          if (f > 17) front = halte(l.left, "F", 10 - pull * 21);
        }
        if (s === 23) {
          Object.assign(v, body("V", 560));
          actors = [v];
          v.y = 864 - 56 * e(0, 28);
          v.lean = -6 + 6 * e(0, 36);
          v.tilt = -7 + 12 * e(39, 59);
          v.left = [398, 830, 125, 0.1];
          v.right = [669, 802, 34, 0.43];
          v.pose = {
            brauenWinkel: 0.93,
            brauenHoehe: 0.34,
            mundKurve: -0.59,
            blickX: 0.97 - 1.91 * e(40, 47),
            blickY: -0.77,
            kopfDrehung: 0.53 - 1.09 * e(44, 59),
          };
          cam = [560, 533 - 42 * t, 3.54 + 0.34 * t];
        }
        if (s === 24) {
          const arc = beat(0, 38, 53, 112);
          d.lean = -5 - 4 * arc;
          d.tilt = 5 + 12 * arc;
          d.left = [
            1089 - 179 * arc,
            534 - 136 * arc + 52 * sin(t * 6.28),
            141 + 52 * arc,
            0.05,
          ];
          d.right = [
            1323 + 40 * sin(t * 5),
            509 - 77 * arc,
            -59 + 22 * arc,
            0.05,
          ];
          cam = [1122 - 54 * arc, 355, 2.21];
          actors = [d];
        }
        // 3.25–29 · Die Umkehr
        if (s === 25) {
          const up = e(16, 108),
            breaks = e(10, 21);
          cam = [960, 694 - 154 * up, 1.28 - 0.28 * up];
          insert = (
            <V1VonUnten
              hub={up}
              licht={cold}
              pose={{
                blickX: -0.86 + 1.31 * e(4, 16),
                blickY: -0.63 + 1.34 * up,
                brauenWinkel: 0.88 - 1.31 * breaks,
                brauenHoehe: 0.24 - 0.62 * breaks,
                kopfNeigung: 5 * (1 - up),
                mundKurve: -0.45 + 0.32 * breaks,
                augenOffen: 0.97 - 0.24 * breaks,
              }}
            />
          );
        }
        if (s === 26) {
          const grab = e(1, 14),
            fall = e(22, 51);
          cam = [
            1020 + 21 * grab,
            461 + 144 * fall,
            1.29 + 0.17 * e(14, 24) - 0.37 * fall,
          ];
          insert = <InsertHandgelenk griff={grab} fall={fall} licht={1} />;
        }
        if (s >= 27) {
          Object.assign(v, body("V", 560));
          v.pose = {
            blickX: 0.91,
            blickY: -0.16,
            kopfDrehung: 0.57,
            brauenWinkel: -0.39,
            brauenHoehe: -0.41,
            mundKurve: -0.14,
            augenOffen: 0.77,
          };
          l.lean = 5;
          l.tilt = -6;
          l.pose = {
            blickX: -0.93,
            blickY: 0.1,
            kopfDrehung: -0.57,
            brauenWinkel: 0.89,
            brauenHoehe: 0.66,
            mundKurve: -0.64,
            augenOffen: 1.13,
          };
          l.left = [827, 506, 307, 0.81];
          l.right = [954, 462, 208, 0.72];
          d.left = [1044, 458, 192, 0.04];
          d.lean = -4;
          actors = [v, d, l];
          v.right = [742, 315, -65, 0.84];
          if (s === 27) {
            const rise = e(23, 67),
              reach = e(0, 21),
              turn = e(51, 83);
            v.y = 747 + 70 * reach - 215 * rise;
            v.sit = (v.y - 602) / 215;
            v.lean = 14 * (1 - rise);
            v.tilt = 7 * (1 - rise);
            v.pose.blickY = 1.54 - 1.7 * rise;
            v.left = [443, 618 + 135 * (1 - rise), 120, 0.14];
            v.right = move(
              [713, 713 + 150 * reach, 93, 0.19 + 0.67 * reach],
              [742, 315, -65, 0.84],
              rise,
            );
            front =
              f < 20 ? (
                <Telefon x={711} y={896} a={82} display />
              ) : (
                <Telefon
                  x={mix(711, 752, rise)}
                  y={mix(896, 283, rise)}
                  a={82 - 87 * turn}
                  grip="V"
                  display
                />
              );
            l.left = move([769, 566, 103, 0.13], l.left, e(0, 39));
            cam = lerp([695, 778, 2.67], [722, 316, 2.35], e(18, 72));
          }
          if (s === 28) {
            actors = [l];
            cam = [919 + sin(g * 1.41) * 1.6, 295 + sin(g * 0.9) * 1.5, 3.48];
            l.tilt = -6 + sin(g * 0.63) * 0.58 + 6 * beat(114, 140, 159, 223);
            l.pose.blickX = -0.32 + 0.81 * beat(65, 78, 102, 125);
            l.pose.kopfDrehung = -0.18;
            l.pose.brauenHoehe = 0.68 - 0.28 * e(89, 152);
          }
          if (s === 29) {
            const wind = beat(0, 9, 10, 16),
              toss = e(13, 25),
              hit = beat(22, 29, 39, 62),
              release = e(17, 54),
              turn = e(148, 185);
            v.right = move(
              [742 - 47 * wind, 315 + 37 * wind, -65, 0.84],
              [768, 376, 9, 0.03],
              e(9, 17),
            );
            v.right = move(v.right, [666, 622, 83, 0.45], release);
            l.lean = 5 + 9 * hit;
            l.tilt = -6 + 14 * hit;
            l.pose.augenOffen = 1.12 * (1 - beat(22, 25, 30, 35));
            l.left = move(l.left, [904, 424, -30, 0.94], e(13, 29));
            l.right = move(l.right, [990, 424, 191, 0.72], e(19, 31));
            l.left[0] += 39 * hit;
            l.right[0] += 39 * hit;
            if (f < 14) front = halte(v.right, "V", -5);
            else
              front = (
                <Telefon
                  x={mix(769, 928, toss) + 39 * hit}
                  y={mix(328, 406, toss) - 64 * Math.sin(toss * Math.PI)}
                  a={mix(-6, 356, toss)}
                  grip={f > 24 ? "F" : undefined}
                  display
                />
              );
            v.pose.kopfDrehung = 0.57 + 0.39 * turn;
            v.pose.blickX = 0.78 + 0.21 * turn;
            v.pose.blickY = 0.12 - 0.85 * turn;
            v.tilt = -2 - 7 * turn;
            d.left[1] += 32 * sin(f * 0.046);
            d.tilt = 5 + 5 * sin(f * 0.047);
            cam = lerp([781, 352, 2.02], [891, 351, 1.84], e(97, 183));
            if (f > 215) cam = lerp(cam, [590, 282, 3.57], e(215, 317));
          }
          // 3.30–31 · Der Abschied
          if (s >= 30) {
            l.left = [904, 424, -30, 0.94];
            l.right = [990, 424, 191, 0.72];
            const progress =
              s === 30 ? Math.max(0, Math.min(1, (f - 37) / 108)) : 1;
            const join = s === 30 ? e(73, 134) : 1;
            walk(l, 900, 972, join, 2);
            l.lean = 5 - 3 * join;
            l.left = move(l.left, [931, 578, 103, 0.95], join);
            l.right = move(l.right, [1205, 420, 21, 0.24], join);
            d.tilt = 6 - 12 * join;
            d.left = move(
              [960, 448 + 35 * sin(f * 0.066), 190, 0.01],
              [1097, 508, 217, 0.23],
              join,
            );
            d.right = move(d.right, [1271, 604, 113, 0.42], join);
            front = (
              <Telefon
                x={mix(928, 925, join)}
                y={mix(406, 598, join)}
                a={-4 + 15 * join}
                grip="F"
                display
              />
            );
            if (s === 30) {
              const bend = beat(0, 19, 23, 42),
                grip = e(14, 23),
                lift = e(21, 46);
              walk(v, 560, -175, progress, 9, true);
              v.lean = 13 * bend;
              v.y += 47 * bend;
              // First find the cover with the eyes; the chin follows the eyes,
              // then attention leaves Felix and leads the exit by half a step.
              const away = e(29, 47), glance = beat(0, 9, 24, 39);
              v.tilt += 6 * glance - 3.5 * away;
              v.pose.brauenWinkel = -.39 + .25 * glance - .05 * away;
              v.pose.blickX = 0.95 - 1.86 * e(26, 34);
              v.pose.blickY = 1.58 * beat(0, 12, 24, 35) - .07 * away;
              v.pose.kopfDrehung = 0.55 - 1.38 * e(31, 51);
              v.right = move(
                [666, 622, 83, 0.44],
                [695, 673, 65, 0.89],
                e(0, 21),
              );
              v.right = move(v.right, [v.x + 107, 624, 87, 0.88], lift);
              // Small lift toward the thigh followed by a damped settling arc.
              // Finger pressure closes before the prop moves; wrist stays aligned.
              const settle = beat(28, 48, 48, 69);
              const pend = Math.sin(progress * 9 * Math.PI) * e(44, 58);
              v.right[0] += 9 * settle - 3.3 * pend;
              v.right[1] -= 18 * settle + 2.8 * pend;
              v.right[2] += 13 * settle + 2.7 * pend;
              v.right[3] = .44 + .50 * e(10, 22) - .08 * e(56, 76);
              v.left = [
                v.x - 106 + 25 * sin(progress * 9 * Math.PI),
                620,
                93,
                0.51,
              ];
              back = bag;
              front = (
                <>
                  {front}
                  <g
                    transform={`translate(${mix(702, v.right[0] + 14 * e(23, 54), grip)} ${mix(699, v.right[1] + 36 + 18 * e(23, 54), grip)}) rotate(${-5 + 12 * lift + 6 * settle - 4.5 * pend})`}
                  >
                    <AbschiedBuch turn={e(23, 54)} />
                  </g>
                  {/* An opaque revolving cover occludes the fingers progressively.
                      Keep the thumbnail opaque through the crossover. */}
                  <g transform={`translate(${v.right[0]} ${v.right[1]}) rotate(${v.right[2]})`}>
                    <defs>
                      <clipPath id="abschied-finger"><rect x="-52" y="-52" width={104 - 76 * e(26, 42)} height="104" /></clipPath>
                      <clipPath id="abschied-griff"><rect x={52 - 76 * e(26, 42)} y="-52" width="104" height="104" /></clipPath>
                    </defs>
                    <g clipPath="url(#abschied-finger)"><Finger h={[0,0,0,v.right[3]]} r="V" /></g>
                    <g clipPath="url(#abschied-griff)">
                    <path fill="#c87c60" d="M-7 12Q-5 19 5 20L13 19Q20 18 19 13Q18 10 12 11L4 13Q-1 13 -4 9Z"/>
                    <path fill="#e9ac86" d="M-7 11Q-5 18 4 18L13 18Q18 17 18 14Q18 11 12 12L4 13Q-1 13 -4 9Z"/>
                    <path fill="#c87c60" d="M-10 -7Q-8 -15 0 -18Q8 -20 17 -13L32 -2Q37 4 32 9Q27 13 20 7L11 1Q7 -2 2 3L-6 10Z"/>
                    <path fill="#e9ac86" d="M-10 -8Q-8 -16 0 -18Q8 -20 17 -14L31 -4Q36 1 32 6Q29 9 23 4L13 -4Q8 -7 4 -2L-5 7Z"/>
                    </g>
                  </g>
                </>
              );
              cam = [881 - 64 * t, 525, 1.13];
            } else {
              actors = [d, l];
              back = bag;
              l.tilt = -6 + 12 * e(4, 64) - 6 * e(94, 145);
              l.pose.blickX = -0.94 + 1.65 * e(48, 67);
              l.pose.blickY = 0.9 * e(88, 125);
              d.tilt = -6 - 6 * e(110, 213);
              d.pose.mundKurve = -0.38 - 0.12 * e(111, 160);
              cam = lerp([1080, 330, 2.29], [1123, 281, 3.23], e(87, 224));
            }
          }
        }
      }
    }
  }

  for (const a of actors) {
    const k = g + { V: 0, D: 39, F: 67 }[a.r],
      blink = Math.min(...[137, 249, 427].map((n) => Math.abs((k % 461) - n)));
    const cue = cues.find(
      (c) =>
        c.voice === { V: "Erijon2", D: "Daniel", F: "Lewis" }[a.r] &&
        f >= c.at &&
        f < c.at + c.mouth.length,
    );
    const [open, width] = cue?.mouth[f - cue.at] ?? [0, 1];
    a.pose.augenOffen = (a.pose.augenOffen ?? 1) * ease(blink, 0, 2.8);
    a.pose.mundOffen =
      s === 7 && a === v
        ? 0.18 * (1 + sin(f * 0.59)) * beat(13, 23, 158, 177)
        : open * (a === d ? 0.48 : a === l ? 1 : 0.91);
    a.pose.mundBreite = width;
    a.breath =
      (1.4 * sin(k * 0.069) + 0.45 * sin(k * 0.19)) * (cold && a === v ? 0 : 1);
    a.tilt += (cold && a === v ? 0 : 1) * (0.78 * sin(k * 0.083) + open * 1.65);
  }
  return { g, actors, insert, cam, props, p, behind, back, front, cold };
}
export function Bild({ s, f }: { s: number; f: number }) {
  const { g, actors, insert, cam, props, p, behind, back, front, cold } = regie(
    s,
    f,
  );
  const sin = Math.sin;
  const shake = s >= 17 && s < 30 ? 1 : 0;
  const [cx, cy, z] = cam;
  const blur = s === 17 ? pulse(f, 0, 5, 9, 15) * 24 : 0;
  const scene = insert ?? (
    <>
      <ParkHintergrund {...props} />
      {actors.map((a) => (
        <path
          key={a.r}
          transform={`translate(${a.x} 931)`}
          d="M-83 -7L43 -15L475 37L505 64L405 75Z"
          fill={p.schatten}
          opacity=".26"
        />
      ))}
      <Bank {...props} />
      {back}
      {!behind && <VorderBaum {...props} />}
      {actors.map((a) => (
        <Person key={a.r} b={a} />
      ))}
      {behind && <VorderBaum {...props} />}
      {front}
      <rect
        x="-410"
        y="-110"
        width="2700"
        height="1300"
        fill={cold ? "#365785" : "#ffb350"}
        opacity={0.037 + cold * 0.124}
      />
    </>
  );
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      width="1920"
      height="1080"
      fontFamily="Arial"
    >
      <defs>
        <filter id="whip">
          <feGaussianBlur stdDeviation={blur + " 0"} />
        </filter>
      </defs>
      <g
        id="aufstieg"
        filter={blur ? "url(#whip)" : undefined}
        transform={`translate(960 540) rotate(${shake * 0.23 * sin(g * 0.137)}) scale(${z}) translate(${-cx + shake * (2 * sin(g * 0.32) + 1.4 * sin(g * 0.71))} ${-cy + shake * 2 * sin(g * 0.46)})`}
      >
        {scene}
      </g>
      {s === 28 && <Rahmen f={f} />}
      {s === 25 && [12, 13, 15, 16].includes(f) && (
        <g>
          {[0, 1, 2].map((i) => (
            <svg
              key={i}
              x="696"
              y={524 + i * 49}
              width="528"
              height={14 + 12 * i}
              viewBox={`${696 + (i % 2 ? -1 : 1) * 27} ${524 + i * 49} 528 ${14 + 12 * i}`}
            >
              <use href="#aufstieg" />
              <rect
                x="420"
                width="1080"
                height="1080"
                fill={i === 1 ? "#c25749" : "#00dfed"}
                opacity=".5"
              />
            </svg>
          ))}
        </g>
      )}
    </svg>
  );
}
