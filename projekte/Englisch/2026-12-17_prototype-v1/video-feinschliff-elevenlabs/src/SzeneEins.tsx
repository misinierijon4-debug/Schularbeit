import {
  AbsoluteFill,
  Audio,
  Sequence,
  staticFile,
  useCurrentFrame,
} from "remotion";
import { Labor, type LaborProps } from "./sets/labor/Labor";
import { Probe } from "./Testlabor";
import { abgang, cuts5, start, sprechdaten } from "./Schnitt";
import { kurve, blink, einatmen, frueher, jetzt, mundform } from "./Regie";
import type { Pose } from "./figuren/typen";
import type { BenPose } from "./figuren/Ben";

type Besetzung = NonNullable<LaborProps["figuren"]>;
const aus = { aus: true };
const leer = { vance: aus, victor: aus, assistant: aus, v1: aus };
const cam = (x: number, y: number, k: number) => ({ x, y, k });
const zeit =
  (f: number) =>
  (...punkte: [number, number][]) =>
    kurve(f, ...punkte);
function uebergang(f: number, a: number, b: number) {
  return kurve(f, [a, 0], [b, 1]);
}
function akzent(f: number, ...stellen: number[]) {
  return Math.max(
    0,
    ...stellen.map((t) => kurve(f, [t - 5, 0], [t, 1], [t + 8, 0])),
  );
}
// g: Bild im Takt der Gesten, ak/lid: Betonung und Lidschlag genau auf dem Wort.
function takt(id: number, f: number) {
  return {
    g: frueher(id, f),
    ak: (...stellen: number[]) =>
      akzent(f, ...stellen.map((z) => jetzt(id, z))),
    lid: (...stellen: number[]) =>
      blink(f, ...stellen.map((z) => jetzt(id, z))),
  };
}
function sprechen(
  id: number,
  f: number,
  worte: number[],
  lider: number[],
  vance = false,
): Partial<Pose> {
  const betont = worte.map((z) => jetzt(id, z)),
    blinzeln = lider.map((z) => jetzt(id, z));
  const daten = sprechdaten[id];
  const { auf, breite } = mundform(daten, f - 8);
  const luft = einatmen(daten, f - 8);
  const druck = akzent(f, ...betont);
  const pause = (daten[f - 8]?.[1] ?? 0) === 0;
  return {
    mundOffen: Math.max(
      auf * (vance ? 0.37 : 0.69) * (1 + 0.15 * druck),
      (vance ? 0.1 : 0.15) * luft,
    ),
    mundBreite: breite * (0.97 + 0.1 * druck),
    augenOffen: blink(f, ...blinzeln) * (0.94 + 0.14 * druck),
    brauenHoehe: 0.02 + 0.46 * akzent(f + 3, ...betont),
    atem:
      0.43 +
      0.31 * Math.sin((f + id * 8) / 13) +
      0.18 * akzent(f + 6, ...betont) +
      0.26 * luft,
    kopfNeigung:
      1.9 * druck -
      0.9 * akzent(f + 6, ...betont) +
      0.74 * Math.sin(f / 21) -
      1.1 * luft,
    koerperNeigung: 1.55 * Math.sin(f / 32) - 0.9 * akzent(f - 2, ...betont),
    mundKurve: pause ? 0 : 0.04,
  };
}
function tippen(f: number): Partial<Pose> {
  const t = akzent(f, 4, 10, 15, 28, 33, 45, 57, 63, 69, 87, 92, 97, 111);
  const r = akzent(f, 7, 20, 24, 36, 49, 54, 64, 76, 80, 89, 101, 108, 116);
  return {
    armLinksSchulter: 8 + 4 * t,
    armLinksEllbogen: -47 - 13 * t,
    armRechtsSchulter: 4 + 5 * r,
    armRechtsEllbogen: -61 - 13 * r,
    kopfNeigung: -4 - 3 * akzent(f, 32, 70),
    blickX: -0.68,
    blickY: 0.94,
    augenOffen: blink(f, 42, 103),
    koerperNeigung: -3 + 0.6 * Math.sin(f / 16),
    atem: 0.45 + 0.35 * Math.sin(f / 12),
  };
}
const ruhe = {
  pose: {
    kopfNeigung: -14,
    augenOffen: 0,
    koerperNeigung: -5,
    armLinksSchulter: 3,
    armRechtsSchulter: 5,
  },
};
function labor(
  kamera: LaborProps["kamera"],
  figuren: Besetzung,
  extra: LaborProps = {},
) {
  return (
    <Labor
      tageslicht
      kamera={kamera}
      figuren={{ ...leer, ...figuren }}
      display="NEXUS / READY"
      {...extra}
    />
  );
}

function Eroeffnung({ nr, f }: { nr: number; f: number }) {
  if (nr === 1) {
    const k = zeit(f);
    const zupf = akzent(f, 32, 54);
    const blick = k([0, 0], [25, 0.14], [52, 1], [105, 1], [119, 0.74]);
    return labor(cam(960, 540, 1), {
      victor: {
        pose: {
          atem: 0.5 + 0.37 * Math.sin(f / 13),
          kopfNeigung: k([0, -3], [25, 2], [60, 4], [84, -6]),
          augenOffen: blink(f, 22, 82),
          blickY: 0.83 - 0.77 * uebergang(f, 65, 69),
          armLinksSchulter: 26 + 8 * zupf,
          armRechtsSchulter: 27 + 7 * akzent(f, 34, 56),
          armLinksEllbogen: -133 - 16 * zupf,
          armRechtsEllbogen: -136 - 13 * akzent(f, 34, 56),
        },
      },
      vance: {
        pose: {
          kopfNeigung: 3 + 10 * blick,
          blickY: blick,
          blickX: 0.83 - 0.43 * blick,
          augenOffen: blink(f, 38, 99) * 0.8,
          armLinksSchulter: 13 + 5 * blick,
          armLinksEllbogen: -97 - 40 * blick,
          armRechtsSchulter: 6,
          armRechtsEllbogen: -66 - 28 * blick,
        },
      },
      v1: ruhe,
      assistant: { pose: tippen(f) },
    });
  }
  const { g, ak, lid } = takt(nr - 1, f);
  const k = zeit(g);
  if (nr === 2) {
    const p = sprechen(
      1,
      f,
      [12, 29, 53, 82, 121, 138, 155, 167, 196, 204],
      [23, 68, 146, 180],
    );
    const stop = k(
      [18, 0],
      [34, 1],
      [55, 0.88],
      [71, 0],
      [136, 0.18],
      [172, 0],
      [195, 0.64],
      [220, 0.44],
    );
    const d = k([0, 0], [36, 0], [52, 1], [150, 0.9], [204, 0.71]);
    // Vance hört „die“ und verdreht in der Pause die Augen.
    const rollt = ak(146, 206);
    return labor(
      cam(587, 375, 2.1),
      {
        victor: {
          x: 792,
          pose: {
            ...p,
            kopfNeigung: p.kopfNeigung! - 5 + 4 * stop,
            kopfDrehung: -0.63,
            braueLinksHoehe: 0.4 + ak(53, 136) * 0.43,
            blickX: -0.9,
            blickY: 0.65 * ak(50, 59),
            mundKurve: k(
              [0, 0.45],
              [24, -0.17],
              [58, 0.04],
              [100, 0.46],
              [134, 0.02],
              [183, 0.27],
              [205, 0.76],
            ),
            armLinksSchulter: 29 + 52 * stop,
            armLinksEllbogen: -136 + 106 * stop,
            armRechtsSchulter: 27 - 17 * d,
            armRechtsEllbogen: -135 + 108 * d,
          },
        },
        vance: {
          x: 380,
          pose: {
            blickX: 0.36 + 0.51 * d,
            blickY: 1 - d - 1.05 * rollt,
            kopfNeigung: 12 - 16 * d - 3 * rollt,
            augenOffen: lid(42, 137, 209) * 0.79,
            brauenHoehe: 0.35 * ak(69, 149) + 0.3 * rollt,
            mundKurve: -0.17 - 0.2 * rollt,
            atem: 0.4 + 0.35 * Math.sin(f / 16),
            armLinksSchulter: 17,
            armLinksEllbogen: -134 + 39 * d,
            armRechtsEllbogen: -94 + 7 * d,
          },
        },
      },
      { stuhl: false },
    );
  }
  if (nr === 3) {
    const p = sprechen(
      2,
      f,
      [11, 26, 48, 72, 88, 111, 133, 156, 171, 192, 202, 229, 257, 275],
      [37, 101, 181, 214, 287],
      true,
    );
    const geld = k(
      [0, 0.1],
      [36, 0.2],
      [61, 0.15],
      [75, 0.85],
      [92, 0.92],
      [106, 0.2],
      [126, 1],
      [164, 0.72],
      [185, 0.36],
      [207, 0.18],
      [245, 0.06],
      [274, 0.7],
      [299, 0.48],
    );
    const dreht = k(
      [0, 0.18],
      [48, 0.06],
      [100, 0.23],
      [135, 0.89],
      [167, 0.81],
      [193, 0.09],
      [245, 0.44],
      [278, 0.01],
    );
    return labor(cam(369, 377, 2.65), {
      vance: {
        schief: 0.58 * dreht,
        pose: {
          ...p,
          augenOffen: p.augenOffen! * (0.76 + 0.24 * geld),
          brauenWinkel: -0.29 + 0.51 * dreht,
          mundKurve: -0.2 + 0.22 * dreht,
          kopfNeigung: p.kopfNeigung! - 3 + 10 * dreht,
          blickX: 0.77,
          blickY: dreht * 0.77,
          armLinksSchulter: 14 + 48 * geld,
          armLinksEllbogen: -98 + 129 * geld,
          armRechtsSchulter: 10 + 9 * dreht,
          armRechtsEllbogen: -86 + 59 * dreht,
        },
      },
    });
  }
  if (nr === 4) {
    const p = sprechen(
      3,
      f,
      [10, 26, 52, 79, 105, 129, 152, 170, 207, 229, 241],
      [31, 65, 122, 191, 219],
    );
    const sehen = k(
      [0, 0],
      [16, 1],
      [51, 1],
      [75, 0.06],
      [144, 0.03],
      [168, 0.95],
      [184, 1],
      [202, 0.15],
      [221, 0.05],
      [238, 0.86],
      [262, 0.46],
    );
    const zweifel = uebergang(g, 184, 199);
    return labor(
      cam(1588, 399, 2.92),
      {
        assistant: {
          pose: {
            ...p,
            koerperNeigung: -3.3 + 4 * sehen,
            kopfDrehung: -0.2 - 0.65 * sehen,
            kopfNeigung: p.kopfNeigung! - 6 + 8 * sehen + 4 * zweifel,
            blickX: -0.61 - 0.36 * sehen,
            blickY: 1 - 1.11 * sehen,
            brauenWinkel: 0.59 * zweifel,
            brauenHoehe: p.brauenHoehe! + 0.28 * zweifel,
            mundKurve: k(
              [0, 0.02],
              [19, 0.64],
              [52, 0.39],
              [76, 0.02],
              [166, 0.14],
              [180, 0.53],
              [201, -0.19],
              [225, -0.12],
              [245, 0.27],
              [262, 0.03],
            ),
            armRechtsSchulter: 6 + 11 * sehen,
            armRechtsEllbogen: -55 - 51 * sehen,
            armLinksSchulter: 8 + 4 * ak(98, 118, 135, 152),
            armLinksEllbogen: -54 - 8 * ak(102, 116, 132, 147),
          },
        },
      },
      { display: "MOTOR CORTEX / READY" },
    );
  }
  const p = sprechen(
    4,
    f,
    [
      12, 21, 39, 65, 74, 96, 123, 139, 155, 177, 202, 220, 241, 274, 279, 302,
      324, 351, 370, 392, 409, 438, 445,
    ],
    [50, 104, 181, 258, 293, 336, 382, 421],
  );
  const stolz = k(
    [0, 0.4],
    [28, 0.78],
    [95, 0.34],
    [175, 0.59],
    [243, 0.54],
    [277, 1],
    [299, 0.1],
    [313, 0.22],
    [341, 0.86],
    [410, 0.9],
    [443, 0.23],
  );
  const zeigen = k(
    [0, 0],
    [36, 0.42],
    [61, 0.11],
    [108, 0.22],
    [168, 0.78],
    [181, 0.65],
    [262, 0.13],
    [298, 0.04],
    [326, 1],
    [376, 0.92],
    [406, 0.66],
    [437, 0.21],
  );
  const a = ak(202, 221, 242);
  const rechts = k(
    [0, 0.4],
    [52, 1],
    [98, 0.45],
    [111, 0],
    [270, 0],
    [287, 0.13],
    [297, 0],
    [418, 0],
    [436, 1],
  );
  const victor: BenPose = {
    ...p,
    kopfNeigung: p.kopfNeigung! - 5 + 8 * rechts,
    blickX: -0.95 + 1.9 * rechts,
    kopfDrehung: -0.58 + 1.21 * rechts,
    mundKurve: stolz * 0.85,
    gruebchen: stolz > 0.64,
    blickY: k(
      [0, 0.2],
      [59, 0.82],
      [100, 0.21],
      [124, -0.18],
      [275, -0.35],
      [294, 0],
      [351, 0.53],
      [432, 0.1],
    ),
    braueLinksHoehe: 0.24 + 0.46 * stolz,
    armLinksSchulter: 19 + 47 * zeigen,
    armLinksEllbogen: -123 + 95 * zeigen,
    armRechtsSchulter: 19 + 24 * a + 36 * zeigen,
    armRechtsEllbogen: -134 + 98 * zeigen + 55 * a,
  };
  if (f >= cuts5.vance[0] && f < cuts5.vance[1]) {
    const t = uebergang(g, 275, 287);
    return labor(cam(300, 326, 4), {
      vance: {
        schief: 0.96 * t,
        pose: {
          blickX: 0.9,
          blickY: -0.04,
          augenOffen: 0.82 - 0.16 * t,
          kopfNeigung: 5 - 8 * t,
          mundKurve: -0.33,
        },
      },
    });
  }
  if (f >= cuts5.schalter[0] && f < cuts5.schalter[1])
    return <Schalter f={f - cuts5.schalter[0]} />;
  if (f >= cuts5.taste) return <Tastendruck f={f - cuts5.taste} />;
  const weit = f < cuts5.schalter[0] || g >= 318;
  const zweifelt = k([386, 0], [396, 1], [424, 0.8], [434, 0]);
  return labor(weit ? cam(1254, 452, 1.53) : cam(1296, 358, 3.04), {
    v1: weit ? ruhe : aus,
    victor: { x: 1325, pose: victor },
    assistant: {
      aus: !weit,
      pose: {
        ...tippen(f % 108),
        blickX: -1,
        blickY: 0.19 + 0.76 * uebergang(g, 428, 438),
        // Bei „Frictionless perfection“ hört er auf zu tippen und zweifelt.
        ...(zweifelt > 0 && {
          kopfNeigung: -4 + 8 * zweifelt,
          brauenHoehe: 0.7 * zweifelt,
          brauenWinkel: 0.5 * zweifelt,
          mundKurve: -0.35 * zweifelt,
        }),
      },
    },
  });
}
function Schalter({ f }: { f: number }) {
  const y = kurve(
    f,
    [0, -130],
    [10, -28],
    [15, 0],
    [18, 0],
    [26, -87],
    [32, -148],
  );
  return labor(
    cam(1741, 545, 5.6),
    {},
    {
      led: f < 15 ? "aus" : "an",
      vorne: (
        <g transform={`translate(1720 ${572 + y})`}>
          <path fill="#162d42" d="M-225 -168L-93 -90L-121 -33L-225 -70Z" />
          <path fill="#f3f0e2" d="M-102 -94L-80 -83L-108 -31L-127 -39Z" />
          <path
            fill="#efb996"
            d="M-103 -40L-83 -80L-45 -77Q-17 -78 1 -52L21 -16Q28 -1 12 0Q5 0 1 -7L-22 -35L-45 -21Q-51 -12 -60 -19L-74 -23Z"
          />
          <path
            fill="#c38567"
            d="M-91 -49L-53 -32L-27 -45L-2 -10L-22 -33L-47 -19L-73 -24Z"
          />
        </g>
      ),
    },
  );
}
function Tastendruck({ f }: { f: number }) {
  const y = kurve(f, [0, -310], [7, -30], [9, 0], [12, 0], [18, -215]);
  return (
    <svg width="1920" height="1080" viewBox="0 0 960 540">
      <rect width="960" height="540" fill="#284856" />
      <g transform="translate(-80 32) skewX(12)">
        {Array.from({ length: 5 }, (_, i) =>
          Array.from({ length: 10 }, (_, j) => {
            if (i === 3 && j === 5) return null;
            const enter = i === 3 && j === 4,
              w = enter ? 196 : 94;
            return (
              <g
                key={j}
                transform={`translate(${j * 102} ${i * 99 + (enter && f >= 9 && f < 13 ? 8 : 0)})`}
              >
                <rect width={w} height="89" rx="8" fill="#091525" />
                <rect
                  width={w}
                  height="78"
                  rx="8"
                  fill={enter ? "#46c7c7" : "#132a3c"}
                />
                <text
                  x="16"
                  y="46"
                  fill={enter ? "#082735" : "#98bcc9"}
                  fontSize="23"
                  fontFamily="Consolas"
                  fontWeight="bold"
                >
                  {enter
                    ? "ENTER"
                    : [
                        "1234567890",
                        "QWERTYUIOP",
                        "ASDFGHJKL;",
                        "ZXCV  BNM,",
                        "          ",
                      ][i][j]}
                </text>
              </g>
            );
          }),
        )}
      </g>
      <g transform={`translate(560 ${343 + y})`}>
        <path
          d="M4 20Q-21 17 -18 -14L-5 -155L-79 -234L-46 -370H224L192 -193Q177 -157 151 -159Q128 -142 106 -164Q80 -150 58 -172L34 -10Q30 20 4 20"
          fill="#f3c7a6"
        />
        <path
          d="M-16 -16Q-8 9 10 5Q24 3 35 -14Q32 17 10 21Q-15 24 -16 -16M58 -172L69 -261L74 -170Q86 -159 106 -164Q78 -144 58 -172"
          fill="#cf937b"
        />
      </g>
    </svg>
  );
}

function Einstellung({ nr }: { nr: number }) {
  const f = useCurrentFrame();
  return nr <= 5 ? <Eroeffnung nr={nr} f={f} /> : <Danach nr={nr} f={f} />;
}
export function SzeneEins() {
  return (
    <AbsoluteFill style={{ background: "#0b1626" }}>
      <Audio src={staticFile("ton/Szene1.wav")} />
      {Array.from({ length: 24 }, (_, i) => i + 1).map((nr) => {
        if (nr > 6 && nr < 12) return null;
        return (
          <Sequence
            key={nr}
            name={"1." + String(nr).padStart(2, "0")}
            from={start[nr]}
            durationInFrames={start[nr === 6 ? 12 : nr + 1] - start[nr]}
          >
            {nr === 6 ? <Probe /> : <Einstellung nr={nr} />}
          </Sequence>
        );
      })}
    </AbsoluteFill>
  );
}
// Handkontakt im selben Koordinatensystem wie Schultern und Hüfte.
// Zwei starre Glieder, die Handfläche endet 24 Einheiten hinter dem Handgelenk.
function zielarm(
  s: number,
  x: number,
  y: number,
  neigung: number,
  zx: number,
  zy: number,
  richtung = 1,
) {
  const rad = Math.PI / 180,
    c = Math.cos(neigung * rad),
    d = Math.sin(neigung * rad);
  const u = (zx - x) / 0.93,
    v = (zy - y) / 0.93 + 330;
  const dx = (c * u + d * v) * s - 85,
    dy = c * v - d * u + 206;
  const l = Math.hypot(130, 4),
    m = 139;
  const b =
    richtung *
    Math.acos(
      Math.min(
        1,
        Math.max(-1, (dx * dx + dy * dy - l * l - m * m) / (2 * l * m)),
      ),
    );
  const a =
    Math.atan2(dx, dy) - Math.atan2(m * Math.sin(b), l + m * Math.cos(b));
  return [(a - Math.atan2(4, 130)) / rad, (b + Math.atan2(4, 130)) / rad];
}
function Glanz({ x, y, t }: { x: number; y: number; t: number }) {
  return (
    <g
      transform={`translate(${x} ${y}) rotate(${t * 7}) scale(${akzent(t, 0)})`}
    >
      <circle r="34" fill="#ffdd86" opacity=".27" />
      <path d="M0 -63L6 -6L49 0L6 6L0 63L-6 6L-49 0L-6 -6Z" fill="#fffcce" />
      <circle r="10" fill="white" />
    </g>
  );
}
function Aufstehen({ f }: { f: number }) {
  const k = zeit(f);
  const x = k(
    [0, 687],
    [16, 655],
    [31, 657],
    [47, 702],
    [62, 681],
    [76, 705],
    [91, 683],
    [103, 668],
    [120, 586],
  );
  const y = k(
    [0, 1380],
    [8, 1290],
    [23, 996],
    [29, 946],
    [36, 977],
    [45, 955],
    [55, 974],
    [66, 948],
    [76, 966],
    [90, 956],
    [100, 975],
    [111, 950],
    [120, 976],
  );
  const kip = k(
    [0, -26],
    [17, -7],
    [30, 12],
    [43, -13],
    [57, 9],
    [68, -6],
    [78, 3],
    [91, -5],
    [103, -22],
    [119, -16],
  );
  // Erst an der Armlehne hochziehen, dann auf die Sitzfläche umgreifen und
  // mit fast gestrecktem Arm hochdrücken. Los lässt er erst im Stand.
  const umgreifen = uebergang(f, 15, 21);
  const halt = zielarm(
    1,
    x,
    y,
    kip,
    814 + 89 * umgreifen,
    560 + 91 * umgreifen - 17 * akzent(f, 18),
    1,
  );
  const los = uebergang(f, 16, 24);
  const frei = uebergang(f, 28, 37);
  const greifen = uebergang(f, 96, 113);
  const ziel = zielarm(-1, x, y, kip, 281, 493);
  const blick = uebergang(f, 75, 79);
  const nehm = uebergang(f, 91, 110);
  const grinsen = akzent(f, 90);
  const v1: Besetzung["v1"] = {
    x,
    y,
    sitzend: false,
    knie: k(
      [0, 20],
      [21, 47],
      [30, 4],
      [37, 32],
      [50, 14],
      [57, 34],
      [69, 4],
      [92, 6],
      [103, 31],
      [115, 9],
    ),
    spreizung: 0.32 + 0.61 * akzent(f, 36, 53, 110),
    locke: -0.5 * kip,
    pose: {
      koerperNeigung: kip,
      kopfNeigung: k(
        [0, 12],
        [19, 4],
        [30, -7],
        [47, 10],
        [66, -5],
        [76, -1],
        [85, -8],
        [102, 9],
        [119, 5],
      ),
      augenOffen: blink(f, 22, 55, 96) * (0.87 + 0.43 * blick),
      mundOffen: 0.11 + 0.17 * blick + 0.17 * akzent(f, 29, 53),
      mundKurve: -0.14 + 0.24 * grinsen,
      brauenHoehe: 0.34 + 0.61 * blick,
      brauenWinkel: 0.42,
      blickX: k(
        [0, 0.9],
        [20, 0.67],
        [35, 0.24],
        [43, -0.64],
        [60, 0.75],
        [73, 0.35],
        [78, -0.96],
      ),
      blickY: k(
        [0, -0.8],
        [18, 0.88],
        [42, 0.61],
        [60, 0.16],
        [76, 0.75],
        [82, 0.33],
      ),
      kopfDrehung: 0.56 - 1.42 * blick,
      armLinksSchulter:
        halt[0] * (1 - frei) +
        frei *
          k(
            [26, 55],
            [39, 111],
            [56, 41],
            [70, 92],
            [86, 53],
            [107, 94],
            [119, 52],
          ),
      armLinksEllbogen:
        halt[1] * (1 - frei) +
        frei *
          k([28, 12], [40, 31], [62, -25], [80, -16], [98, 23], [119, -25]),
      armRechtsSchulter:
        greifen * ziel[0] +
        (1 - greifen) *
          k(
            [0, 39],
            [25, 24],
            [41, 55],
            [55, 114],
            [67, 51],
            [81, 76],
            [94, 39],
            [110, 66],
            [119, 69],
          ),
      armRechtsEllbogen:
        greifen * ziel[1] +
        (1 - greifen) *
          k(
            [0, -27],
            [36, -11],
            [51, 30],
            [63, -26],
            [82, -45],
            [92, -21],
            [108, 27],
            [119, 49],
          ),
    },
  };
  return labor(
    cam(687, 476, 1.42),
    {
      v1,
      vance: {
        x: 265,
        pose: {
          kopfNeigung: 6 - 11 * nehm,
          augenOffen: blink(f, 32, 89) * (0.84 + 0.38 * nehm),
          brauenHoehe: nehm,
          blickY: 0.51 - 0.49 * nehm,
          blickX: 0.86,
          mundOffen: 0.25 * nehm,
          armLinksSchulter: 17,
          armLinksEllbogen: -134,
          armRechtsSchulter: 7,
          armRechtsEllbogen: -94,
        },
      },
      victor: {
        pose: {
          blickY: 0.98 - 0.76 * los,
          kopfNeigung: -4 + 5 * los,
          mundKurve: 0.48 - 0.7 * nehm,
          augenOffen: blink(f, 12, 71),
          armLinksSchulter: 25 + 10 * nehm,
          armLinksEllbogen: -136 + 39 * nehm,
        },
      },
    },
    { vorne: <Glanz x={288} y={496} t={f - 74} /> },
  );
}

function Uhr({ f }: { f: number }) {
  const k = zeit(f);
  const griff = uebergang(f, 10, 19);
  const rueck = k([17, 0], [20, -18], [24, 4], [28, 0], [38, -12], [47, 0]);
  return (
    <svg width="1920" height="1080" viewBox="0 0 960 540">
      <rect width="960" height="540" fill="#427184" />
      <path
        d="M0 0H147L677 540H0ZM225 0H310L840 540H754Z"
        fill="#a2c3c4"
        opacity=".54"
      />
      <g transform={`translate(${rueck} ${rueck * 0.49}) rotate(-12 434 284)`}>
        <path d="M-50 183L323 202L323 382L-50 441Z" fill="#30254b" />
        <path d="M-50 356L314 336V382L-50 441Z" fill="#1e1939" />
        <path d="M282 204H527V375H282Z" fill="#fff5df" />
        <path
          d="M498 218L632 185Q693 163 734 222L777 281Q790 314 756 319Q764 349 726 350L622 365L498 357Z"
          fill="#bb744e"
        />
        <path
          d="M509 219L622 189Q693 167 728 222L769 276Q775 301 752 302L707 260L736 315Q729 347 671 337L538 320Z"
          fill="#d98f62"
        />
        <path d="M382 195H473V378H382Z" fill="#c08238" />
        {Array.from({ length: 11 }, (_, i) => (
          <path key={i} fill="#f3c772" d={`M383 ${195 + i * 17}h90v13h-90Z`} />
        ))}
        <circle cx="428" cy="285" r="79" fill="#9d6229" />
        <circle cx="428" cy="280" r="77" fill="#fadb8d" />
        <circle cx="428" cy="280" r="65" fill="#fff8d8" />
        {Array.from({ length: 12 }, (_, i) => (
          <path
            key={i}
            transform={`rotate(${i * 30} 428 280)`}
            fill="#2a3c48"
            d="M426 220h5v12h-5Z"
          />
        ))}
        <path
          d="M398 253L428 280L470 247"
          stroke="#1b2c37"
          fill="none"
          strokeWidth="7"
          strokeLinecap="round"
        />
        <circle cx="428" cy="280" r="6" fill="#d5913e" />
        <g
          transform={`translate(${320 * (1 - uebergang(f, 0, 17))} ${-282 * (1 - uebergang(f, 0, 17))})`}
        >
          <path
            fill="#cb8062"
            d="M1020 15L712 108L534 158Q493 188 510 309L566 372Q605 394 657 330L1020 261Z"
          />
          <path
            fill="#e9ac86"
            d="M1080 5L690 79Q626 83 531 145L549 229L683 214L769 230L1080 186Z"
          />
          {[0, 1, 2, 3].map((i) => (
            <g
              key={i}
              transform={`translate(${539 + i * 45} ${156 - i * 7}) rotate(${(1 - griff) * (24 - 5 * i) + i * 4})`}
            >
              <rect
                x="-22"
                y="-25"
                width="56"
                height={130 - i * 8 + griff * 49}
                rx="27"
                fill="#bf7359"
              />
              <rect
                x="-20"
                y="-26"
                width="54"
                height={121 - i * 8 + griff * 49}
                rx="26"
                fill="#e9ac86"
              />
              <rect
                x="-9"
                y={59 - i * 8 + griff * 49}
                width="30"
                height="26"
                rx="10"
                fill="#f3c5a5"
              />
            </g>
          ))}
        </g>
        <g transform="translate(374 229) scale(1.7)">
          <Glanz x={0} y={0} t={f - 30} />
        </g>
      </g>
    </svg>
  );
}

function AmHandgelenk({ f }: { f: number }) {
  const { ak, lid } = takt(8, f);
  const p = sprechen(8, f, [11, 21, 27, 34], [-30], true);
  const schreck = ak(14, 30);
  const tilt = -9 - 4 * schreck;
  const x = 759,
    y = 975,
    kip = -20 - 1.2 * schreck;
  const r = (tilt * Math.PI) / 180;
  const wx = 368 + 0.86 * (250 * Math.cos(r) + 228 * Math.sin(r));
  const wy = 895 + 0.86 * (-340 + 250 * Math.sin(r) - 228 * Math.cos(r));
  const [a, b] = zielarm(-1, x, y, kip, wx, wy);
  return labor(
    cam(500, 399, 2.52),
    {
      vance: {
        x: 368,
        pose: {
          ...p,
          koerperNeigung: tilt,
          augenOffen: p.augenOffen! * 1.23,
          kopfNeigung: -8 - 4 * schreck,
          brauenHoehe: 0.98,
          brauenWinkel: 0.73,
          blickX: 1,
          blickY: 0.55,
          mundKurve: -0.56,
          mundOffen: Math.min(0.8, p.mundOffen! * 2.1),
          armLinksSchulter: 68,
          armLinksEllbogen: 62,
          armRechtsSchulter: 31 + 28 * schreck,
          armRechtsEllbogen: -47 + 31 * schreck,
        },
      },
      v1: {
        x,
        y,
        sitzend: false,
        spreizung: 0.05,
        pose: {
          koerperNeigung: kip,
          kopfNeigung: 5 + 3 * schreck,
          atem: 0.4,
          kopfDrehung: -0.95,
          augenOffen: 1.28 * lid(29),
          blickX: -0.95,
          blickY: 0.92,
          mundBreite: 0.69,
          mundOffen: 0.29 + 0.22 * ak(30),
          brauenHoehe: 0.92 + 0.2 * schreck,
          armRechtsSchulter: a,
          armRechtsEllbogen: b,
          armLinksSchulter: 22,
          armLinksEllbogen: -42,
        },
      },
    },
    { stuhl: false },
  );
}
function Neugier({ f }: { f: number }) {
  const { g, ak } = takt(9, f);
  const p = sprechen(9, f, [11, 19, 42, 76, 88, 103, 116], [31, 64, 127]);
  const e = zeit(g)(
    [0, 0.13],
    [14, 0.99],
    [28, 0.56],
    [44, 0.92],
    [65, 0.44],
    [90, 0.82],
    [123, 0.6],
    [137, 0.32],
  );
  return labor(
    cam(1240, 373, 2.77),
    {
      victor: {
        pose: {
          ...p,
          koerperNeigung: -4 * e,
          kopfNeigung: -6 + 10 * e + p.kopfNeigung!,
          blickX: -0.95 + 0.58 * ak(43, 76),
          blickY: 0.14,
          kopfDrehung: -0.63,
          augenOffen: p.augenOffen! * 1.09,
          brauenHoehe: 0.36 + 0.58 * e,
          brauenWinkel: 0.35,
          mundKurve: 0.84,
          mundBreite: p.mundBreite! * 1.14,
          gruebchen: true,
          armLinksSchulter: 25 + 41 * e,
          armLinksEllbogen: -130 + 138 * e,
          armRechtsSchulter: 28 + 14 * e,
          armRechtsEllbogen: -132 - 17 * e,
        },
      },
    },
    { display: "MOTOR SYNC: 4%" },
  );
}
function Kopieren({ f }: { f: number }) {
  const k = zeit(f);
  const stolz = k([0, 0], [12, 0.08], [28, 1], [72, 1], [99, 0.13], [115, 0]);
  const kopie = k([0, 0], [28, 0], [45, 1], [68, 1], [83, 0.29], [90, 0]);
  const aufprall = akzent(f, 92, 118);
  const umarmung = uebergang(f, 98, 118);
  const x = k(
    [0, 759],
    [25, 719],
    [65, 719],
    [79, 769],
    [92, 855],
    [98, 815],
    [117, 512],
    [121, 505],
    [131, 528],
  );
  const kip = k(
    [0, -19],
    [19, -3],
    [31, 5],
    [45, -2],
    [67, -2],
    [76, 9],
    [92, 23],
    [98, 15],
    [111, -24],
    [118, -9],
    [124, -2],
    [131, -4],
  );
  const schreck = uebergang(f, 68, 84);
  const ausweich = k([0, 0], [87, 0], [94, 1], [111, 0.37], [131, 0.16]);
  const frei = uebergang(f, 0, 15);
  const arm = zielarm(-1, x, 955, kip, 574, 387);
  const v1: Besetzung["v1"] = {
    x,
    y: 955,
    sitzend: false,
    knie: 21 * akzent(f, 23, 82, 94, 119),
    spreizung: 0.7 - 0.57 * kopie,
    locke: -kip * 0.61,
    falte: uebergang(f, 106, 112),
    pose: {
      koerperNeigung: kip,
      kopfNeigung: k(
        [0, 5],
        [20, -9],
        [46, -4],
        [69, -4],
        [93, 14],
        [110, 7],
        [120, 11],
        [131, 5],
      ),
      blickX: k(
        [0, -1],
        [51, -0.89],
        [56, 0.31],
        [70, 0.25],
        [76, 0.95],
        [97, 0.81],
        [101, -0.9],
      ),
      blickY: 0.83 - 0.95 * uebergang(f, 8, 18),
      augenOffen:
        blink(f, 22, 44, 92, 118) * (0.95 - 0.17 * kopie + 0.34 * schreck),
      brauenHoehe: 0.62 - 0.78 * kopie + 0.29 * schreck,
      brauenWinkel: 0.53 * schreck,
      mundKurve: 0.06 + 0.56 * kopie - 0.49 * schreck,
      mundOffen: 0.2 * (1 - kopie) + 0.31 * schreck,
      armRechtsSchulter:
        arm[0] * (1 - frei) +
        frei *
          k(
            [0, 71],
            [16, 5],
            [28, 6],
            [46, 39],
            [70, 39],
            [87, 91],
            [98, 65],
            [116, 99],
            [131, 98],
          ),
      armRechtsEllbogen:
        arm[1] * (1 - frei) +
        frei *
          k(
            [0, 103],
            [18, -13],
            [28, -11],
            [46, -92],
            [70, -92],
            [87, 18],
            [101, 32],
            [114, -14],
            [131, -22],
          ),
      armLinksSchulter: k(
        [0, 23],
        [25, 9],
        [45, 11],
        [69, 11],
        [87, 43],
        [99, 79],
        [112, -39],
        [121, -67],
        [131, -68],
      ),
      armLinksEllbogen: k(
        [0, -42],
        [19, -8],
        [40, -12],
        [65, -12],
        [88, 24],
        [96, 5],
        [117, -21],
      ),
    },
  };
  return labor(
    cam(
      718 + ([4, -4, 2, -1][f - 92] ?? 0),
      461 + ([6, -4, 2, -1][f - 118] ?? 0),
      1.53,
    ),
    {
      vance: {
        x: 366,
        y: 901,
        pose: {
          kopfNeigung: -9 + 5 * stolz - 8 * umarmung,
          koerperNeigung: -2 - 5 * umarmung,
          blickX: 0.86 - 0.52 * stolz + 0.53 * uebergang(f, 53, 56),
          blickY: 0.67 - 0.79 * stolz,
          augenOffen:
            blink(f, 12, 59, 115) * (0.96 - 0.18 * stolz + 0.26 * umarmung),
          mundKurve: -0.36,
          mundOffen: 0.28 * (1 - stolz) + 0.11 * aufprall,
          brauenHoehe: 0.82 - 0.97 * stolz,
          armRechtsSchulter: 39 + 34 * umarmung,
          armRechtsEllbogen: -92 + 61 * umarmung,
          armLinksSchulter: 68 - 57 * stolz - 48 * umarmung,
          armLinksEllbogen:
            62 - 74 * stolz - 126 * umarmung - 38 * akzent(f, 11),
        },
      },
      assistant: {
        x: 1085 + 30 * ausweich,
        pose: {
          blickX: -0.91,
          blickY: 0.08,
          augenOffen: blink(f, 35, 93) * (0.9 + 0.31 * ausweich),
          mundOffen: 0.58 * ausweich,
          mundBreite: 0.71,
          brauenHoehe: ausweich,
          kopfNeigung: -5 + 17 * ausweich,
          koerperNeigung: 10 * ausweich,
          armLinksSchulter: 10 + 18 * ausweich,
          armRechtsSchulter: 8 + 54 * ausweich,
          armRechtsEllbogen: -14 - 62 * ausweich,
        },
      },
      v1,
    },
    { stuhl: false, tisch: false },
  );
}
function Wegstossen({ f }: { f: number }) {
  const { g, ak } = takt(10, f);
  const p = sprechen(
    10,
    f,
    [12, 21, 30, 54, 60, 85, 105, 110, 130, 148, 154],
    [38, 77, 124],
    true,
  );
  const schub = uebergang(f, 8, 17),
    weg = uebergang(f, 10, 31),
    loslassen = uebergang(f, 6, 14);
  const arm = zeit(g)(
    [0, 0],
    [9, 0.3],
    [15, 1],
    [24, 0.94],
    [44, 0.08],
    [58, 0.7],
    [75, 0.3],
    [88, 0.59],
    [103, 0.13],
    [136, 0.84],
    [159, 0.47],
    [171, 0.12],
  );
  const wut = ak(27, 56, 86, 109, 132, 152);
  return labor(
    f < 18 ? cam(513, 387, 2.33) : cam(416, 374, 2.74),
    {
      vance: {
        x: 366,
        pose: {
          ...p,
          koerperNeigung: -6 + 10 * schub + 2 * wut,
          kopfNeigung: -9 + 12 * schub + p.kopfNeigung!,
          augenOffen: p.augenOffen! * (0.79 + 0.31 * wut),
          brauenWinkel: -0.93,
          brauenHoehe: -0.65 + 0.42 * wut,
          blickX: 0.88,
          blickY: 0.19,
          mundKurve: -0.55,
          mundOffen: Math.min(0.75, p.mundOffen! * 1.75),
          armLinksSchulter: 18 + 64 * arm,
          armLinksEllbogen: -68 + 64 * arm,
          armRechtsSchulter: 24 + 26 * wut,
          armRechtsEllbogen: -90 + 43 * wut,
        },
      },
      v1: {
        x: 528 + 530 * weg,
        y: 955,
        aus: f > 31,
        sitzend: false,
        spreizung: 0.75,
        locke: -9 * schub,
        falte: 1 - loslassen,
        pose: {
          koerperNeigung: -4 + 28 * schub,
          kopfNeigung: 5 + 9 * schub,
          augenOffen: blink(f, 16),
          brauenWinkel: 0.92,
          mundOffen: 0.36,
          // Der Griff rutscht nach unten ab, dann schleudert der Stoß den Arm hoch.
          armRechtsSchulter: zeit(f)([6, 98], [13, 12], [17, 37], [18, 56]),
          armRechtsEllbogen: zeit(f)([6, -22], [13, -8], [18, 9]),
          armLinksSchulter: -68 + 138 * loslassen + 33 * schub,
          armLinksEllbogen: -21 + 45 * schub,
        },
      },
    },
    { stuhl: false, vanceVorn: f >= 10, v1ArmVorn: f >= 10 && f < 18 },
  );
}
function Fehler({ f }: { f: number }) {
  return (
    <AbsoluteFill
      style={{
        background: "#031417",
        fontFamily: "Consolas,monospace",
        color: "#ff6259",
        paddingLeft: 268,
        justifyContent: "center",
      }}
    >
      <div
        style={{ fontSize: 47, letterSpacing: 8, opacity: f < 3 ? 0.28 : 1 }}
      >
        ERROR:
      </div>
      <div style={{ fontSize: 83, fontWeight: 700, marginTop: 23 }}>
        SPEECH MODULE UNRESPONSIVE
      </div>
      <div
        style={{
          marginTop: 53,
          width: 1380,
          height: 6,
          background: "#ff6259",
          opacity: f % 16 > 11 ? 0.23 : 0.89,
        }}
      />
    </AbsoluteFill>
  );
}
function Danach({ nr, f }: { nr: number; f: number }) {
  switch (nr) {
    case 12:
      return <Aufstehen f={f} />;
    case 13:
      return <Uhr f={f} />;
    case 14:
      return <AmHandgelenk f={f} />;
    case 15:
      return <Neugier f={f} />;
    case 16:
      return <Kopieren f={f} />;
    case 17:
      return <Wegstossen f={f} />;
    case 18:
      return <Fehler f={f} />;
    case 19:
      return <Gruss f={f} />;
    case 20:
      return labor(
        cam(950, 382, 3.36),
        { v1: angebot(f) },
        { stuhl: false, tisch: false },
      );
    case 21:
      return <Abgang f={f} />;
    case 22:
    case 23:
      return <Absage nr={nr} f={f} />;
    case 24:
      return labor(
        cam(952, 390, 3.4),
        { v1: angebot(120 + 72 + start[24] - start[23] + f, f) },
        { stuhl: false, tisch: false },
      );
    default:
      return null;
  }
}
function Gruss({ f }: { f: number }) {
  const { g, ak, lid } = takt(11, f);
  const k = zeit(g);
  const p = sprechen(
    11,
    f,
    [11, 25, 48, 61, 83, 104, 111, 135, 145, 168, 177],
    [39, 76, 126, 161],
  );
  const vorbild = k(
    [0, 0],
    [69, 0],
    [81, 1],
    [145, 0.96],
    [156, 0.78],
    [165, 0],
  );
  const druck = ak(13, 26, 52, 63, 171, 179);
  const aufrecht = uebergang(g, 23, 38);
  const angst = ak(29, 66, 176);
  return labor(
    cam(1046, 380, 2.22),
    {
      victor: {
        x: 1195 + 168 * uebergang(g, 179, 194),
        pose: {
          ...p,
          koerperNeigung: -8 - 4 * druck + 7 * vorbild,
          kopfNeigung: 5 - 8 * vorbild - 4 * druck,
          kopfDrehung: -0.94 + 0.34 * vorbild,
          blickX: -0.94,
          blickY: 0.21 - 0.36 * vorbild,
          augenOffen: p.augenOffen! * (0.76 + 0.32 * vorbild + 0.24 * druck),
          brauenHoehe: -0.49 + 0.94 * vorbild,
          brauenWinkel: -0.82 + 0.95 * vorbild,
          mundKurve: -0.59 + 0.99 * vorbild,
          gruebchen: false,
          mundAsymmetrie: -0.23,
          armLinksSchulter: 16 + 11 * vorbild + 8 * druck,
          armLinksEllbogen: -44 - 91 * vorbild,
          armRechtsSchulter: 16 + 10 * vorbild,
          armRechtsEllbogen: -21 - 112 * vorbild,
        },
      },
      v1: {
        x: 850,
        y: 976,
        sitzend: false,
        knie: 27 * (1 - aufrecht) + 13 * angst,
        spreizung: 0.15 + 0.47 * angst,
        locke: 7 * angst,
        pose: {
          atem: 0.53 + 0.4 * Math.sin(f / 12),
          koerperNeigung: -7 + 9 * aufrecht - 5 * angst,
          kopfNeigung: k(
            [0, -16],
            [18, -9],
            [29, -13],
            [45, 3],
            [56, 6],
            [72, 1],
            [103, 9],
            [135, 5],
            [153, 7],
            [176, -6],
            [193, 3],
          ),
          augenOffen: lid(23, 61, 117, 172) * (0.93 + 0.23 * angst),
          blickX: k(
            [0, -0.8],
            [5, -0.69],
            [10, 0.89],
            [86, 0.9],
            [91, 0.42],
            [100, 0.43],
            [105, 0.85],
            [171, 0.93],
            [178, 0.52],
            [190, 0.87],
          ),
          blickY: k(
            [0, 0.72],
            [12, -0.66],
            [36, -0.18],
            [77, -0.32],
            [92, 0.51],
            [103, -0.24],
            [174, 0.15],
            [189, -0.32],
          ),
          kopfDrehung: 0.79,
          brauenHoehe: 0.47 + 0.43 * angst,
          brauenWinkel: 0.59 + 0.3 * angst,
          mundKurve: -0.24 + 0.37 * vorbild,
          mundOffen: 0.14 + 0.19 * angst + 0.22 * uebergang(g, 181, 188),
          mundBreite: 0.78,
          armLinksSchulter: 15 - 11 * aufrecht + 6 * angst,
          armLinksEllbogen: -28 + 22 * aufrecht,
          armRechtsSchulter: 26 - 21 * aufrecht + 7 * angst,
          armRechtsEllbogen: -27 + 19 * aufrecht,
        },
      },
    },
    { stuhl: false, tisch: false },
  );
}

// Die ausgestreckte Hand bleibt beim Gegenschnitt in derselben Position.
function angebot(f: number, senken = -1, zucken = 0): Besetzung["v1"] {
  const k = zeit(f);
  const nein = senken >= 0;
  const traurig = uebergang(senken, 6, 88);
  const sinkt = uebergang(senken, 24, 103);
  const gesenkt = uebergang(senken, 24, 40);
  const griff = uebergang(f, 46, 99);
  const atem = k(
    [0, 0.24],
    [18, 1],
    [54, 0.06],
    [81, 0.32],
    [110, 0.64],
    [120, 0.63],
  );
  const zittern =
    griff *
    (1 - sinkt) *
    (0.81 * Math.sin(f * 0.76) + 0.42 * Math.sin(f * 1.14));
  const blick = k(
    [0, 0.85],
    [13, 0.93],
    [33, 0.69],
    [55, 0.74],
    [67, 0.44],
    [80, 0.95],
  );
  return {
    x: 850,
    y: 976 + 19 * traurig,
    sitzend: false,
    spreizung: 0.13 + 0.63 * griff - 0.58 * sinkt,
    locke: nein ? 5 * akzent(senken, 27, 64) : 3 * akzent(f, 22, 56),
    pose: {
      atem: f < 120 ? atem : 0.61 + 0.18 * Math.sin((f - 120) * 0.1),
      koerperNeigung: 2 + 4 * griff - 9 * traurig,
      kopfDrehung: 0.79 - 0.54 * traurig,
      kopfNeigung:
        k([0, 3], [19, 6], [38, 1], [59, 4], [84, 9], [112, 5]) - 11 * traurig,
      augenOffen:
        blink(f, 14, 59, 157, 256, 331) *
        (1 + 0.12 * griff - 0.32 * traurig + 0.3 * gesenkt) *
        (nein ? blink(senken, 22, 71) : 1),
      blickX: blick - 0.5 * uebergang(senken, 29, 34),
      blickY:
        k([0, -0.32], [24, -0.58], [48, -0.17], [65, 0.64], [81, -0.38]) +
        1.27 * uebergang(senken, 22, 32) +
        0.8 * gesenkt,
      brauenHoehe:
        k([0, 0.56], [19, 0.89], [56, 0.31], [92, 0.78], [117, 0.61]) -
        0.57 * traurig,
      brauenWinkel: 0.48 + 0.29 * traurig,
      mundBreite: k([0, 0.8], [32, 0.68], [57, 0.79], [91, 0.92]),
      mundOffen:
        k(
          [0, 0.13],
          [15, 0.03],
          [26, 0.63],
          [44, 0.47],
          [59, 0.01],
          [85, 0.12],
          [115, 0.03],
        ) +
        0.13 * akzent(senken, 12),
      mundKurve:
        k([0, -0.21], [38, 0.02], [58, -0.26], [98, 0.26], [116, 0.22]) -
        0.72 * traurig,
      armLinksSchulter:
        k([0, 4], [47, 7], [67, 34], [90, 69], [113, 72]) +
        zittern -
        66 * sinkt -
        4 * zucken,
      armLinksEllbogen:
        k([0, -6], [41, -9], [60, 51], [76, 68], [95, 46], [118, 42]) -
        zittern * 1.5 -
        49 * sinkt -
        11 * zucken,
      armRechtsSchulter: 5 + 1.6 * atem,
      armRechtsEllbogen: -8,
    },
  };
}
function Abgang({ f }: { f: number }) {
  const { ak, ...weich } = takt(12, f);
  // Ab dem ersten Schritt echtes Tempo, damit Füße und Tür zum Ton passen.
  const g = f < abgang ? weich.g : f - abgang + 225;
  const p = sprechen(
    12,
    f,
    [13, 23, 45, 65, 76, 104, 116, 139, 157, 190, 205, 222],
    [30, 85, 131, 171, 233],
    true,
  );
  const k = zeit(g);
  const schritt = uebergang(g, 225, 264);
  const knopf = k(
    [0, 0],
    [16, 0.86],
    [22, 0.69],
    [28, 1],
    [44, 0.92],
    [58, 0.36],
    [79, 0.04],
  );
  const zeig = k(
    [0, 0],
    [52, 0],
    [68, 0.54],
    [81, 0.19],
    [102, 0.24],
    [123, 0],
    [136, 0.76],
    [148, 0.96],
    [171, 0.36],
    [195, 0.23],
    [220, 0.94],
    [236, 0.04],
  );
  const wut = ak(21, 65, 113, 139, 155, 192, 223);
  return labor(
    cam(435, 398, 2.25),
    {
      vance: {
        x: 429 - 565 * schritt,
        y:
          895 -
          12 *
            Math.abs(Math.sin(((g - 225) * Math.PI) / 8)) *
            uebergang(g, 224, 233),
        pose: {
          ...p,
          koerperNeigung: 2 * wut - 7 * uebergang(g, 226, 239),
          kopfNeigung:
            k(
              [0, 8],
              [21, 12],
              [39, -3],
              [79, 4],
              [121, -2],
              [159, 6],
              [194, 1],
              [223, 4],
              [243, -8],
            ) + p.kopfNeigung!,
          blickX: k([0, 0.21], [26, 0.21], [33, 0.89], [226, 0.89], [231, -1]),
          blickY: k([0, 1], [27, 1], [31, 0.05], [180, 0.12], [230, -0.11]),
          augenOffen: p.augenOffen! * (0.81 + 0.22 * wut),
          brauenWinkel: -0.69,
          brauenHoehe: -0.43 + 0.4 * wut,
          mundKurve: -0.41,
          mundOffen: p.mundOffen! * 1.13,
          armLinksSchulter:
            18 +
            4 * knopf +
            57 * zeig -
            uebergang(g, 226, 235) * 14 * Math.sin(g * 0.3927),
          armLinksEllbogen: -72 - 58 * knopf + 94 * zeig,
          armRechtsSchulter:
            14 +
            8 * knopf +
            uebergang(g, 226, 235) * (13 + 19 * Math.sin(g * 0.3927)),
          armRechtsEllbogen: -25 - 114 * knopf - 43 * ak(52, 59),
        },
      },
    },
    { stuhl: false, offen: k([0, 0], [225, 0], [238, 1], [262, 1], [268, 0]) },
  );
}
function Absage({ nr, f }: { nr: number; f: number }) {
  const r = nr === 22 ? f - 72 : f;
  const { g: t, ak } = takt(13, r);
  const p = sprechen(13, r, [11, 20, 39, 62, 81, 104, 120, 143], [29, 93, 131]);
  const k = zeit(t);
  // „Hideous“ und „this is what I get“ treffen V-1 mit kurzer Verzögerung.
  const zucken = ak(44) + 0.7 * ak(124);
  const ab = jetzt(13, 120) + 11;
  const weg = uebergang(r, ab, ab + 27);
  const kalt = k(
    [-72, 0.1],
    [-45, 0.19],
    [-21, 0.6],
    [0, 0.88],
    [42, 1],
    [78, 0.87],
    [103, 0.98],
  );
  const wut = ak(39, 62, 85, 118);
  return labor(
    cam(1316, 342, 3.23),
    {
      v1: angebot(120 + r + 72, -1, zucken),
      victor: {
        x: 1380,
        pose: {
          ...p,
          gruebchen: false,
          mundAsymmetrie: -0.27,
          mundKurve: -0.17 - 0.26 * kalt,
          koerperNeigung: k(
            [-72, -3],
            [-42, -2],
            [-8, 2],
            [36, -1],
            [83, -3],
            [111, -5],
            [141, 3],
          ),
          kopfDrehung: -0.76 + 1.67 * weg,
          kopfNeigung: k(
            [-72, -4],
            [-51, -8],
            [-13, -3],
            [12, -5],
            [39, 4],
            [64, -1],
            [118, -6],
            [142, 4],
          ),
          augenOffen:
            p.augenOffen! * blink(r, -38) * (0.94 - 0.22 * kalt + 0.2 * wut),
          blickX:
            k([-72, -0.95], [-64, -0.52], [-31, -0.54], [-27, -0.94]) +
            1.83 * uebergang(r, ab - 4, ab + 1),
          blickY: k(
            [-72, 0.02],
            [-63, 0.95],
            [-27, 0.9],
            [-22, 0.08],
            [49, 0.12],
            [55, 0.73],
            [73, 0.55],
            [78, 0.03],
            [122, 0.07],
            [129, -0.01],
          ),
          brauenHoehe: 0.32 - 0.59 * kalt - 0.25 * wut,
          brauenWinkel: 0.25 - 0.64 * kalt - 0.45 * wut,
          armLinksSchulter: 7 + 12 * wut,
          armLinksEllbogen: -15 - 16 * wut,
          armRechtsSchulter: 9 + 7 * weg,
          armRechtsEllbogen: -12 - 38 * weg,
        },
      },
    },
    { stuhl: false, tisch: false },
  );
}
