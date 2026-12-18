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
import {
  LateV1, LateVanceExit, lateVanceWatch, lateWorldParts,
  type LateFloor, type LateP,
} from "./RevisionLateActing";
import { ComputerInsertS1, LabDisplayS1 } from "./sets/labor/ComputerDisplayS1";

import { VictorEarly, VanceEarly, lewisTasten, victorPraesentation } from "./RevisionEarlyActing";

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
function tippen(f: number, release = 0): Partial<Pose> {
  const lift = akzent(f, 27, 71, 106);
  const atem = 0.43 + 0.12 * Math.sin(f / 19);
  const kip = -2.7 + 0.70 * release;
  return {
    ...lewisTasten(f, {tilt: kip, breath: atem, release}),
    kopfNeigung: -5.6 - 1.3 * lift + 4.1 * release,
    blickX: -0.58 - 0.37 * release,
    blickY: 0.95 - 0.35 * release,
    augenOffen: blink(f, 42, 103) * (0.84 + 0.1 * lift),
    koerperNeigung: kip,
    atem,
  };
}
const ruhe = {
  spreizung: .03,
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
    // Zwei kurze Reversstriche wie 4.34. Zweite Hand zwei Bilder später.
    const l = akzent(f, 32, 54), r = akzent(f, 34, 56);
    const los = uebergang(f, 62, 81), blick = uebergang(f, 37, 55);
    const check = k([0, .28], [20, .19], [32, .54], [43, 1], [81, .94], [99, .68], [119, .54]);
    const victor: BenPose = {
      atem: .34 + .11 * Math.sin(f / 19),
      koerperNeigung: .45 - .74 * l + .27 * r,
      kopfNeigung: k([0, -3], [24, -1], [49, 1.5], [66, -4], [84, -4.8], [119,-3]),
      kopfDrehung: -.15 - .39 * uebergang(f, 70, 96),
      augenOffen: blink(f, 22, 82) * .90,
      blickX: -.15 - .61 * uebergang(f, 66, 73),
      blickY: .45 - .44 * uebergang(f, 66, 73),
      mundKurve: .15 + .05 * blick,
      armLinksSchulter: 26 + 8 * l - 16 * los,
      armRechtsSchulter: 27 + 7 * r - 15 * los,
      armLinksEllbogen: -133 - 16 * l + 97 * los,
      armRechtsEllbogen: -136 - 13 * r + 98 * los,
    };
    const vance: Partial<Pose> = {
      kopfNeigung: 1 + 8 * check, kopfDrehung: .31 - .22 * check,
      blickY: .19 + .77 * check, blickX: .64 - .57 * check,
      augenOffen: blink(f, 37, 96) * (.83 - .08 * check),
      koerperNeigung: .7 + 1.2 * check, atem: .25+.13*Math.sin(f/16),
      armLinksSchulter: 15 + 7 * check, armLinksEllbogen: -86 - 53 * check,
      armRechtsSchulter: 5 + 8 * check, armRechtsEllbogen: -58 - 30 * check,
    };
    const peek = uebergang(f, 5, 117);
    return labor(cam(960 - 11 * peek, 540 - 6 * peek, 1 + .035 * peek), {
      v1: {...ruhe, pose: {...ruhe.pose, atem: .14 + .06 * Math.sin(f / 22)}},
      assistant: { pose: tippen(f) },
    }, {
      display: <LabDisplayS1 mode="standby" frame={f}/>,
      vorne: <>
        <VanceEarly pose={vance} links="support" rechts="release"/>
        <VictorEarly pose={victor} links={los < .63 ? "pinch" : "release"} rechts={los < .72 ? "pinch" : "release"}/>
      </>,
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
    const blick = k([0,.67],[11,.96],[46,.92],[77,.63],[131,.87],[178,.73],[219,.93]);
    const breite = k([0,.23],[18,.46],[63,.24],[105,.58],[164,.16],[198,.72],[220,.37]);
    const initial = uebergang(f, 2, 16);
    const victor:BenPose = {
      ...p,
      atem: .34 + .21 * (p.atem ?? .42),
      koerperNeigung: -1.2 - .82 * breite + .75 * stop,
      kopfNeigung: (p.kopfNeigung ?? 0) * .53 - 4.5 + 3.2 * stop,
      kopfDrehung: -.61 - .13 * blick,
      braueLinksHoehe: .23 + ak(53, 136) * .39,
      blickX: -.55 - .40 * blick, blickY: .62 * ak(50, 59),
      mundKurve: k([0,.26],[24,-.11],[58,.04],[99,.37],[134,.09],[172,.17],[201,.53]),
      armLinksSchulter: 10 + initial * (3 + 53 * stop),
      armLinksEllbogen: -36 + initial * (-96 + 95 * stop),
      armRechtsSchulter: 12 + initial * (5 - 6 * d + 19 * breite),
      armRechtsEllbogen: -38 + initial * (-75 + 62 * d + 13 * breite),
    };
    const vance:Partial<Pose> = {
      blickX: .14 + .76 * d, blickY: .94 - .94*d - .57*rollt,
      kopfDrehung: .18 + .41 * d, kopfNeigung: 8.5 - 11 * d - 1.4 * rollt,
      augenOffen: lid(42,137,209) * (.76 - .1 * rollt), brauenHoehe: .16 * ak(69,149) + .42 * rollt,
      mundKurve: -.14 - .11 * rollt, atem: .35 + .12 * Math.sin(f/22), koerperNeigung: .7 + 1.3 * d,
      armLinksSchulter: 17-3*d, armLinksEllbogen: -132+44*d, armRechtsSchulter:8, armRechtsEllbogen: -91+12*d,
    };
    const shift = uebergang(g, 26, 92);
    return labor(cam(587+9*shift, 375-7*shift, 2.1+.04*shift), {}, {
      stuhl: false,
      vorne: <>
        <VanceEarly x={380} pose={vance} links="support"/>
        <VictorEarly x={792} pose={victor} links={stop>.22 ? "open" : "release"} rechts={initial>.66 && d<.42 ? "pinch" : "release"}/>
      </>,
    });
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
    // Erst Richtung Stuhl schauen, dann mit der Hand den Raum zeigen;
    // der Daumen kehrt vor der Frage wieder zum Ärmel zurück.
    const stuhlblick = k([111,0],[123,.85],[163,1],[189,0]);
    const frei = k([123,0],[139,1],[159,.83],[184,.08],[209,0]);
    const geldzeichen = k([62,0],[76,.74],[92,.56],[119,0]);
    const skeptisch = k([205,0],[231,.12],[270,.9],[295,.44]);
    const v:Partial<Pose> = {
      ...p, atem:.36 + .15 * (p.atem ?? .42), koerperNeigung:1.35*frei-1.25*skeptisch,
      augenOffen: p.augenOffen! * (.79+.13*geld+.1*skeptisch),
      brauenWinkel: -.16 + .36*dreht + .27*skeptisch,
      mundKurve: -.15 + .27*dreht-.15*skeptisch,
      kopfNeigung: p.kopfNeigung!*.55 - 1.4 + 5.0*dreht,
      kopfDrehung: .30+.37*stuhlblick,
      blickX: .78+.2*stuhlblick, blickY: .12+.71*stuhlblick,
      armLinksSchulter: 13 + 7*frei + 7*geldzeichen,
      armLinksEllbogen: -98 + 181*frei - 18*geldzeichen,
      armRechtsSchulter: 9 + 6*skeptisch,
      armRechtsEllbogen: -75 + 19*frei - 18*skeptisch,
    };
    return labor(cam(329+19*frei, 381-9*skeptisch, 2.43+.12*skeptisch), {}, {
      vorne: <VanceEarly pose={v} schief={.22+.41*dreht} links={frei>.16 ? "open" : geldzeichen>.1 ? "pinch" : "support"}/>,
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
    const zweifel = k([180,0],[193,.64],[209,1],[225,.89],[246,.26],[264,0]);
    const kopf = zeit(g-4)([0,0],[16,1],[51,1],[75,.06],[144,.03],[168,.95],[184,1],[202,.15],[221,.05],[238,.86],[262,.46]);
    const ki = -3.3 + 3.1 * kopf;
    const atem = .41 + .13 * (p.atem ?? .37) + .18 * zweifel;
    return labor(
      cam(1586 + 8 * zweifel, 409 - 9 * kopf, 2.72 + .12 * zweifel),
      {
        assistant: {
          pose: {
            ...p,
            ...lewisTasten(f % 118, {tilt:ki, breath:atem, release:.76*zweifel}),
            koerperNeigung: ki, atem,
            kopfDrehung: -.17 - .58 * kopf,
            kopfNeigung: p.kopfNeigung!*.56 - 6.8 + 7.8 * kopf + 3.1 * zweifel,
            blickX: -.48 - .49 * sehen, blickY: .96 - 1.08 * sehen,
            augenOffen: (p.augenOffen ?? 1) * (1 - .14 * zweifel),
            brauenWinkel: .53 * zweifel,
            brauenHoehe: p.brauenHoehe!*.55 + .39 * zweifel,
            mundKurve: k([0,.05],[19,.47],[52,.31],[76,.02],[167,.06],[180,.30],[201,-.23],[224,-.09],[247,.14],[262,-.04]),
          },
        },
      },
      { display: <LabDisplayS1 mode="ready" frame={f}/> },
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
    koerperNeigung: -.9 + 1.9 * rechts - 2.5 * zeigen,
    atem: .36 + .26 * (p.atem ?? .43),
    kopfNeigung: p.kopfNeigung! * .56 - 4.4 + 6.2 * rechts,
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
    armLinksSchulter: 17 + 22 * zeigen,
    armLinksEllbogen: -116 + 36 * zeigen,
    armRechtsSchulter: 15 + 13 * a + 16 * zeigen,
    armRechtsEllbogen: -109 + 38 * zeigen + 35 * a,
  };
  if (f >= cuts5.vance[0] && f < cuts5.vance[1]) {
    const t = uebergang(g, 275, 287);
    const stare:Partial<Pose> = {
      blickX: .98, blickY: -.11+.18*t, kopfDrehung:.58,
      augenOffen: .86 - .18*t, kopfNeigung: 2.5 - 7*t,
      brauenHoehe: -.04+.61*t, brauenWinkel:.50*t,
      atem:.24+.06*Math.sin(f/9), mundKurve: -.26-.09*t,
      armLinksSchulter:14,armLinksEllbogen:-97,armRechtsSchulter:7,armRechtsEllbogen:-66,
    };
    return labor(cam(293+6*t, 322-4*t, 3.72+.11*t), {}, {
      vorne:<VanceEarly pose={stare} schief={.96*t} links="support"/>,
    });
  }
  if (f >= cuts5.schalter[0] && f < cuts5.schalter[1])
    return <Schalter f={f - cuts5.schalter[0]} />;
  if (f >= cuts5.taste) return <Tastendruck f={f - cuts5.taste} />;
  const weit = f < cuts5.schalter[0] || g >= 318;
  const zweifelt = k([386, 0], [396, 1], [424, 0.8], [434, 0]);
  const reveal = uebergang(g,316,338);
  return labor(weit ? cam(1254-43*reveal, 452-13*reveal, 1.53-.045*reveal) : cam(1296, 358, 3.04), {
    v1: weit ? ruhe : aus,
    assistant: {
      aus: !weit,
      pose: {
        ...tippen(f % 108, .86 * zweifelt),
        blickX: -.63 - .34 * zweifelt,
        blickY: .78 - .65 * zweifelt + .23 * uebergang(g, 428, 438),
        ...(zweifelt > 0 && {
          kopfNeigung: -4 + 6 * zweifelt,
          brauenHoehe: .56 * zweifelt,
          brauenWinkel: .47 * zweifelt,
          mundKurve: -.26 * zweifelt,
        }),
      },
    },
  }, {
    display: <LabDisplayS1 mode="standby" frame={f}/>,
    vorne: <VictorEarly x={1325}
      pose={victorPraesentation([1181-25*reveal,478-21*zeigen],[1423+30*rechts,510-18*zeigen],
        victor, uebergang(zeigen,.12,.66))}
      links={zeigen > .35 ? "open" : "pinch"} rechts={zeigen > .48 ? "open" : "release"}/>,
  });
}
function Schalter({ f }: { f: number }) {
  const y=kurve(f,[0,-125],[8,-58],[12,-26],[15,0],[17,0],[21,-48],[29,-116],[32,-145]);
  const x=kurve(f,[0,-46],[10,-12],[15,0],[17,1],[24,-23],[32,-48]);
  const roll=kurve(f,[0,-9],[11,-2.8],[15,0],[17,1.6],[26,-9]);
  const contact = kurve(f,[11,0],[14,.12],[15,.61],[17,.68],[20,.02],[22,0]);
  return labor(cam(1743, 546, 5.6), {}, {
      display:<LabDisplayS1 mode="standby" frame={f}/>,
      led: f < 15 ? "aus" : "an",
      vorne: <>
        <ellipse cx="1731" cy="575" rx="13" ry="2.8" fill="#0d1726" opacity={contact}/>
        <g transform={`translate(${1732 + x} ${573 + y}) rotate(${roll})`}>
          <path fill="#163144" d="M-240-166L-131-120L-99-95L-118-53L-240-92Z"/>
          <path fill="#f5f2e6" d="M-132-115L-100-97L-119-53L-144-60Z"/>
          <path fill="#efb996" d="M-115-55L-97-96L-66-92Q-54-91-43-83L-25-67Q-14-62-8-48L6-15Q10-4 4-1Q-3 3-8-4L-26-34L-36-31Q-38-24-46-26Q-50-22-56-27L-68-33L-81-33Z"/>
          <path fill="#c38567" d="M-110-58L-82-46L-67-46L-50-39L-37-43L-28-40L-8-8L-8-4L-26-34L-37-31Q-41-23-46-27Q-51-22-56-27L-68-33L-81-33Z"/>
          <path d="M-66-45L-51-41M-62-38L-48-32M-16-24Q-10-28-5-25" fill="none" stroke="#c38567" strokeWidth="2.25" opacity=".64" strokeLinecap="round"/>
        </g>
      </>,
  });
}
function Tastendruck({ f }: { f: number }) {
  const down = kurve(f,[0,0],[7,0],[9,1],[11,1],[13,.12],[15,0]);
  const pad = kurve(f,[0,-259],[4,-144],[7,-44],[9,7],[11,7],[13,-15],[17,-131],[22,-261]);
  const xmic = kurve(f,[0,31],[6,8],[9,0],[11,0],[16,14],[22,27]);
  const rows = [
    ["6","7","8","9","0","-","=","BACKSPACE"],
    ["Y","U","I","O","P","[","]","|"],
    ["H","J","K","L",";","’","ENTER"],
    ["B","N","M",",",".","/","SHIFT"],
  ];
  return <svg width="1920" height="1080" viewBox="0 0 960 540">
    <path d="M0 0H960V540H0Z" fill="#263f4a"/>
    <path d="M-48 23L861 8L966 402L-9 441Z" fill="#466677"/>
    <path d="M-37 422L959 393L961 448L-26 465Z" fill="#182f3c"/>
    <g transform="translate(-86 27) skewX(11)">
      {rows.map((row,i)=>row.map((key,j)=>{
        const enter=key==="ENTER", w=key==="BACKSPACE"?140:key==="SHIFT"?153:enter?152:83;
        const x=j*99+14*i, y=i*93+(enter?down*7:0);
        return <g key={i+"-"+j} transform={`translate(${x} ${y})`}>
          <rect width={w} height="82" rx="7" fill="#0c1925"/>
          <rect x="1" width={w-2} height="72" rx="7" fill={enter?"#43aaa8":"#1a384a"}/>
          <path d={`M6 66H${w-6}`} stroke={enter?"#2c797d":"#244859"} strokeWidth="3"/>
          <text x="12" y="45" fill={enter?"#0d3036":"#b8ced2"} fontFamily="Consolas,monospace"
            fontWeight="bold" fontSize={key.length>1?16:22}>{key}</text>
        </g>;
      }))}
    </g>
    <ellipse cx="637" cy="257" rx="25" ry="5" fill="#0b2028" opacity={.65*down}/>
    <g transform={`translate(${637+xmic} ${255+pad}) rotate(${4*(1-down)})`}>
      <path d="M-10 2Q-19-4-18-21L-15-125L-31-149L-73-166L-99-249L-54-330H157L151-217L130-174Q116-160 99-174Q85-160 70-173Q55-165 38-177L28-121L19-16Q16 6-1 6Z" fill="#f0bb99"/>
      <path d="M-14-105L-12-22Q-12-4 3-1Q12-1 17-8Q14 6-1 6Q-18 3-18-21ZM-76-170L-32-158L-13-142L-15-125L-31-149L-73-166Z" fill="#bd8269"/>
      <path d="M-11-33Q1-29 15-34M-10-40Q1-37 14-41" fill="none" stroke="#c48b71" strokeWidth="2.2" strokeLinecap="round"/>
      <path d="M-8-12Q2-15 10-12L8-4Q1 0-7-3Z" fill="#f8d0af"/>
    </g>
  </svg>;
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
function lateFloor(x: number, y: number, lx = x - 49, rx = x + 49, lY = y + 5, rY = y - 3): LateFloor {
  return { x, y, left: { x: lx, y: lY, direction: -1 }, right: { x: rx, y: rY, direction: 1 } };
}

function Glanz({ x, y, t }: { x: number; y: number; t: number }) {
  const active = akzent(t,0);
  if (active <= 0) return null;
  return (
    <g
      transform={`translate(${x} ${y}) rotate(${t * 7}) scale(${active})`}
    >
      <circle r="34" fill="#ffdd86" opacity=".27" />
      <path d="M0 -63L6 -6L49 0L6 6L0 63L-6 6L-49 0L-6 -6Z" fill="#fffcce" />
      <circle r="10" fill="white" />
    </g>
  );
}
function Aufstehen({ f }: { f: number }) {
  const k = zeit(f);
  // The hand drives the rise. The pelvis rocks later; the soles remain anchored between steps.
  const x = k([0, 684], [14, 681], [27, 703], [40, 694], [57, 657], [72, 702], [83, 692], [94, 678], [105, 638], [119, 585]);
  const y = 951;
  const body = k([0, 238], [7, 225], [16, 160], [25, 69], [33, 10], [40, 29], [53, 47], [65, 17], [75, 26], [91, 8], [103, 36], [113, 17], [119, 32]);
  const lean = k([0, -38], [15, -30], [30, 7], [42, 13], [55, -15], [69, 12], [81, -7], [93, -14], [110, -21], [119, -17]);
  const floor = lateWorldParts({f, bodyX:x, bodyY:y, leftStart:632, rightStart:742, groundL:957, groundR:947,
    leftPlan:[[35,49,598,30],[54,70,645,19],[83,91,563,36]],
    rightPlan:[[20,32,760,15],[51,63,704,27],[69,79,733,17],[92,104,630,43]],
  });
  const pull = uebergang(f, 92, 116);
  const seen = uebergang(f, 74, 83);
  const balance = (1 - uebergang(f, 66, 80)) * uebergang(f, 23, 34);
  const actor: Partial<Pose> = {
    atem: .54 + .19 * Math.sin(f / 9), koerperNeigung:lean,
    kopfNeigung:k([0,18],[16,12],[27,-6],[42,-8],[54,10],[66,-9],[78,4],[88,0],[111,2],[119,7]),
    kopfDrehung:.59 - 1.41 * seen, augenOffen:blink(f,15,45,67,101) * (.76 + .36*seen + .22*akzent(f,34,54)),
    brauenHoehe:.31 + .53*seen, brauenWinkel:.55-.29*seen, mundOffen:.08 + .2*akzent(f,14,39,53) + .11*pull,
    mundBreite:.79, mundKurve:-.27 + .42*seen, blickX:k([0,.83],[16,.69],[32,.5],[46,-.7],[67,.55],[74,.27],[79,-.97]),
    blickY:k([0,-.38],[19,.69],[37,.5],[64,.04],[72,.59],[84,.27],[111,.21],[119,.78]),
    armLinksSchulter:k([0,52],[30,55],[44,108],[55,48],[70,85],[81,36],[98,38],[119,43]),
    armLinksEllbogen:k([0,-61],[37,-28],[46,8],[59,-25],[72,22],[86,-47],[117,-27]),
    armRechtsSchulter:k([0,17],[26,30],[42,53],[53,108],[66,38],[76,57],[93,41],[119,48]),
    armRechtsEllbogen:k([0,-25],[24,-20],[44,-17],[53,23],[64,-30],[76,-44],[89,-21],[119,18]),
  };
  const watch: Partial<Pose> = {
    armLinksSchulter:17 + 11*pull, armLinksEllbogen:-134 + 17*pull,
    armRechtsSchulter:7 + 13*pull, armRechtsEllbogen:-94 + 26*pull, kopfNeigung:6 - 12*pull,
    augenOffen:blink(f,32,89)*(.8+.34*pull), brauenHoehe:.62*pull, brauenWinkel:.45*pull,
    blickY:.79-.72*pull, blickX:.31+.64*pull, mundOffen:.13*pull,
  };
  const [wx,wy] = lateVanceWatch(265,895,watch);
  const fixture = k([0,563],[23,563],[29,561],[36,505],[43,435],[57,603],[68,470],[80,646],[101,671],[119,637]);
  const reach: LateP = [k([0,608],[20,598],[38,553],[54,481],[66,531],[77,548],[88,591],[97,517],[105,440],[113,wx+33],[119,wx+12]),k([0,946],[20,855],[37,703],[53,538],[63,501],[76,610],[88,652],[96,620],[105,wy+32],[119,wy+5])];
  return labor(cam(705,552,1.23), {
    v1:{x,y,einlage:<LateV1 floor={floor} body={body} pose={actor} locke={-.44*lean} hands={{
      right:{target:[k([0,817],[28,817],[38,837],[54,836],[69,897],[84,831],[102,808],[119,774]),fixture], angle:k([0,-78],[29,-78],[43,-146],[57,-29],[70,-117],[90,-22],[119,-49]),spread:.4 + .23*balance,curl:.57 - .35*balance,elbow:1},
      left:{target:reach,angle:k([0,20],[39,62],[56,99],[74,137],[102,132],[119,112]),spread:.29+.2*balance,curl:.26+.16*pull,elbow:k([0,.92],[44,.54],[70,-.65],[109,-.95])},
    }}/ >},
    vance:{x:265,pose:watch},
    victor:{pose:{kopfDrehung:-.59,blickX:-.96,blickY:1-.61*seen, kopfNeigung:-3+5*seen,
      augenOffen:blink(f,12,71), mundKurve:.3-.57*pull,braueLinksHoehe:.6*pull,
      armLinksSchulter:13+7*pull,armLinksEllbogen:-33-71*pull,
      armRechtsSchulter:13+10*akzent(f,13,45),armRechtsEllbogen:-43-30*pull,
    }},
  },{vorne:<Glanz x={wx-1} y={wy-2} t={f-74} />,display:<LabDisplayS1 mode="sync" frame={f}/>});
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

function AmHandgelenk({f}: {f:number}) {
  const {ak, lid} = takt(8,f);
  const p = sprechen(8,f,[11,21,27,34],[40],true);
  const shove = ak(14,30), k=zeit(f);
  const vance: Partial<Pose> = {
    ...p, koerperNeigung:-8-4*shove, augenOffen:p.augenOffen!*(1.04+.19*shove),
    kopfNeigung:-11-6*shove, brauenHoehe:.69+.21*shove, brauenWinkel:.78,
    blickX:.86,blickY:.46+.23*ak(16),mundKurve:-.51,mundOffen:Math.min(.7,p.mundOffen!*1.8),
    armLinksSchulter:68-4*shove,armLinksEllbogen:62+8*shove,
    armRechtsSchulter:26+13*shove,armRechtsEllbogen:-51+21*shove,
  };
  const [wx,wy] = lateVanceWatch(368,895,vance);
  const x = k([0,748],[14,731],[28,730],[36,738],[47,740]);
  const y=975;
  const pose: Partial<Pose> = {
    koerperNeigung:-17-k([0,1],[12,4],[33,3],[47,2]), kopfNeigung:k([0,8],[12,6],[18,3],[30,7],[47,5]),
    kopfDrehung:-.79, augenOffen:lid(26,41) * (1.12+.12*shove),
    atem:.36+.11*Math.sin(f/9), blickX:-.99,blickY:k([0,.5],[20,.73],[32,.63],[39,.92]), 
    mundOffen:.14+.12*ak(30),mundKurve:.06,mundBreite:.74,brauenHoehe:.68+.21*shove, brauenWinkel:.29,
    armLinksSchulter:17,armLinksEllbogen:-45,
  };
  return labor(cam(519,423,2.51),{
    vance:{x:368,pose:vance},
    v1:{x,y,einlage:<LateV1 floor={lateFloor(x,y)} pose={pose} hands={{
      left:{target:[wx+18,wy+7],angle:178 + 8*shove,curl:.84,spread:.06,elbow:-1},
      right:{spread:.09,curl:.51},
    }}/ >},
  },{stuhl:false,display:<LabDisplayS1 mode="sync" frame={f}/>});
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
          blickY: 0.28 - 0.16 * ak(19, 43),
          kopfDrehung: -0.63,
          augenOffen: p.augenOffen! * 1.09,
          brauenHoehe: 0.36 + 0.58 * e,
          brauenWinkel: 0.35,
          mundKurve: 0.42 + 0.27 * ak(44, 112),
          mundBreite: p.mundBreite! * 1.14,
          gruebchen: e > .78,
          armLinksSchulter: 25 + 41 * e,
          armLinksEllbogen: -130 + 138 * e,
          armRechtsSchulter: 28 + 14 * e,
          armRechtsEllbogen: -132 - 17 * e,
        },
      },
    },
    { display:<LabDisplayS1 mode="sync" frame={f}/> },
  );
}
function Kopieren({ f }: { f: number }) {
  const k = zeit(f);
  const copie = k([0,0],[21,0],[45,1],[66,1],[78,.33],[89,0]);
  const brace = k([0,0],[75,0],[82,.32],[92,1],[98,.69],[111,.28],[119,.76],[131,.16]);
  const hug = uebergang(f,106,121);
  const x = k([0,740],[12,746],[31,701],[56,702],[67,703],[78,757],[89,850],[94,866],[99,802],[109,628],[118,524],[123,526],[131,535]);
  const y = 955;
  const body = k([0,16],[15,24],[35,11],[53,2],[70,6],[85,31],[92,38],[100,35],[108,23],[118,27],[128,17],[131,16]);
  const tilt = k([0,-19],[11,-13],[23,-6],[42,1],[64,1],[81,13],[92,24],[98,17],[108,-26],[119,-12],[127,-7],[131,-5]);
  const floor = lateWorldParts({f,bodyX:x,bodyY:y,leftStart:680,rightStart:786,groundL:961,groundR:948,
    leftPlan:[[25,39,657,21],[72,84,788,32],[93,106,583,46],[107,118,488,25]],
    rightPlan:[[38,49,747,21],[78,91,920,54],[94,111,671,58],[113,125,579,29]],
  });
  const vance:Partial<Pose> = {
    koerperNeigung:k([0,-9],[15,-5],[30,-2],[70,-2],[102,-3],[113,-7],[124,-5]),
    kopfNeigung:-9+6*copie-6*hug, augenOffen:blink(f,12,61,115)*(.99-.23*copie+.21*hug),
    blickX:k([0,.93],[23,.94],[37,.42],[55,.51],[70,.73],[93,.86],[127,.9]),
    blickY:.59-.7*copie+.22*hug, brauenHoehe:.44-.59*copie+.51*hug, brauenWinkel:.35-.48*copie+.62*hug,
    mundOffen:.11*(1-copie)+.1*hug,mundBreite:.8,mundKurve:-.29+.26*copie-.19*hug,
    armRechtsSchulter:36+7*copie+22*hug,armRechtsEllbogen:-87-8*copie+30*hug,
    armLinksSchulter:k([0,68],[22,41],[44,8],[66,8],[91,53],[98,41],[114,22],[131,16]),
    armLinksEllbogen:k([0,62],[13,38],[38,-14],[63,-15],[91,28],[98,-8],[122,-64],[131,-63]),
  };
  const watch = lateVanceWatch(368,895,vance);
  const thumb=k([0,.78],[17,.16],[45,.75],[70,.68],[85,.14],[118,.68]);
  const pose: Partial<Pose> = {
    atem:.40+.21*brace, koerperNeigung:tilt,
    kopfNeigung:k([0,5],[19,1],[43,-5],[67,-4],[80,6],[91,13],[108,7],[124,1],[131,2]),
    kopfDrehung:k([0,-.79],[17,-.58],[36,-.27],[65,-.24],[78,.21],[92,.54],[100,-.38],[116,-.52],[131,-.35]),
    augenOffen:blink(f,17,40,94,121)*(.95-.16*copie+.24*brace), blickX:k([0,-.97],[20,-.85],[39,-.6],[65,-.63],[76,-.23],[86,.93],[93,.56],[102,-.8],[131,-.54]),
    blickY:k([0,.83],[22,.38],[45,-.22],[68,-.23],[82,.05],[93,.34],[110,.57],[131,.23]),
    brauenHoehe:.45-.56*copie+.54*brace,brauenWinkel:.26-.37*copie+.52*brace,
    mundKurve:.09+.37*copie-.64*brace-.1*hug,mundOffen:.09+.31*brace,
  };
  const palmL:LateP = [k([0,watch[0]+18],[4,watch[0]+13],[14,560],[26,609],[46,653],[66,656],[81,615],[91,622],[99,584],[111,376],[120,328],[131,328]),
    k([0,watch[1]+7],[4,watch[1]+11],[14,522],[27,610],[44,641],[65,640],[81,505],[91,447],[99,470],[111,470],[120,537],[131,551])];
  const palmR:LateP = [k([0,908],[17,850],[47,837],[66,824],[82,971],[92,1103],[100,1020],[110,929],[119,415],[131,405]),
    k([0,621],[25,649],[46,648],[65,651],[81,613],[91,544],[99,600],[110,626],[119,579],[131,601])];
  const shake=([4,-4,2,-1][f-92]??0);
  return labor(cam(721+shake,552+([6,-4,2,-1][f-118]??0),1.19),{
    vance:{x:368,y:895,pose:vance},
    assistant:{x:1085+27*brace,pose:{blickX:-.93,blickY:.26,augenOffen:blink(f,38,94)*(.91+.28*brace),
      kopfDrehung:-.49-.26*brace,kopfNeigung:-2+14*brace,koerperNeigung:8*brace,
      mundOffen:.14+.48*akzent(f,94),mundBreite:.74,brauenHoehe:.7*brace,brauenWinkel:.32*brace,
      armLinksSchulter:8+17*brace,armRechtsSchulter:8+44*brace,
      armLinksEllbogen:-20-32*brace,armRechtsEllbogen:-12-46*brace}},
    v1:{x,y,einlage:<LateV1 floor={floor} body={body} pose={pose} locke={-tilt*.48} hands={{
      left:{target:palmL,angle:k([0,178],[12,138],[28,-10],[46,-75],[66,-74],[87,115],[106,112],[117,91],[131,81]),curl:thumb,spread:.12+.32*brace,elbow:k([0,-1],[20,-.24],[42,1],[66,1],[90,-.6],[109,-1],[131,-1])},
      right:{target:palmR,angle:k([0,-18],[46,6],[72,14],[91,-65],[99,-39],[111,6],[121,104],[131,101]),curl:.22+.29*hug,spread:.16+.31*brace,elbow:k([0,1],[21,-1],[62,-1],[83,.6],[100,-.48],[111,-1],[131,-1])},
    }}/ >},
  },{stuhl:false,tisch:false});
}

function Wegstossen({ f }: { f: number }) {
  const {g, ak}=takt(10,f), k = zeit(f);
  const p = sprechen(10,f,[12,21,30,54,60,85,105,110,130,148,154],[38,77,124],true);
  const shove=uebergang(f,8,16), release=uebergang(f,7,13);
  const x=k([0,535],[7,532],[11,535],[14,559],[17,631],[20,714],[25,835],[33,1001]);
  const y=955;
  const tilt=k([0,-5],[8,-7],[12,3],[16,18],[21,27],[25,16],[32,8]);
  const payload=lateWorldParts({f,bodyX:x,bodyY:y,leftStart:488,rightStart:579,groundL:961,groundR:948,
    leftPlan:[[16,25,760,53],[26,32,930,38]],rightPlan:[[10,19,708,38],[20,29,885,54]]});
  const wut=ak(26,56,86,109,132,152), lean=-5+11*shove+2*wut-6*uebergang(f,17,31);
  const touch = uebergang(f,6,10)*(1-uebergang(f,16,23));
  const near = k([0,423],[6,431],[10,449],[12,465],[15,528],[18,572],[23,488],[29,414]);
  const push = {target:[near,k([0,612],[5,601],[9,550],[12,505],[15,500],[17,505],[23,546],[29,609])] as LateP, angle:k([0,29],[6,-6],[10,-75],[14,-106],[17,-91],[23,-35],[29,16]),curl:.61-.52*touch,spread:.08+.18*touch,blend:1-uebergang(f,22,32),elbow:k([0,-.68],[6,-.17],[10,1],[20,1],[29,.1])};
  const vanceFeet={...lateFloor(368,895,325,416,900,893),scale:.86};
  const scold=zeit(g)([0,0],[36,0],[60,.65],[87,.48],[105,.07],[135,.67],[160,.52],[171,.13]) * (1-uebergang(f,30,35));
  const vance: Partial<Pose> = {
    ...p, koerperNeigung:lean,kopfNeigung:-8+9*shove+p.kopfNeigung!,
    augenOffen:p.augenOffen!*(.74+.32*wut),brauenWinkel:-.91,brauenHoehe:-.59+.29*wut,
    blickX:k([0,.74],[13,.95],[62,.88],[130,.71]),blickY:.20+.24*touch,
    mundKurve:-.53,mundOffen:Math.min(.72,p.mundOffen!*1.51),
    armLinksSchulter:16+56*scold,
    armLinksEllbogen:-65+61*scold,
    armRechtsSchulter:29+18*wut,armRechtsEllbogen:-76+38*wut,
  };
  const pose:Partial<Pose> = {
    atem:.34,koerperNeigung:tilt,kopfNeigung:k([0,2],[10,7],[16,11],[24,15],[31,1]),
    kopfDrehung:-.35-.42*shove,blickX:-.72,blickY:.23-.35*shove,
    augenOffen:blink(f,15)*(.83+.35*shove),brauenWinkel:.74,brauenHoehe:.31+.49*shove,
    mundOffen:.11+.34*shove,mundBreite:.77,mundKurve:-.36,
  };
  return labor(f<18?cam(537,451,2.11):cam(449,375,2.55), {
    vance:{x:368,einlage:<LateVanceExit pose={vance} floor={vanceFeet} side={0} hand={push}/>},
    v1:{x,y,aus:f>33,einlage:<LateV1 floor={payload} body={k([0,16],[8,29],[16,21],[23,40],[31,24])} pose={pose} locke={-8*shove} hands={{
      left:{target:[k([0,328],[7,343],[13,469],[18,493],[25,655],[33,816]),k([0,551],[7,553],[13,606],[20,493],[25,578],[33,646])],angle:k([0,81],[7,68],[13,15],[21,91],[29,52]),spread:.13+.40*release,curl:.61-.41*release,elbow:-1},
      right:{target:[k([0,405],[7,418],[13,604],[18,837],[25,997],[33,1098]),k([0,601],[8,600],[13,629],[18,548],[25,500],[33,639])],angle:k([0,101],[10,88],[18,-97],[25,-55],[33,-12]),spread:.19+.42*release,curl:.52-.37*release,elbow:k([0,-1],[18,-1],[33,-.54])},
    }}/ >},
  }, {stuhl:false,tisch:false,vorne:f>=10 && f<=16 ? <g transform="translate(368 895) scale(.86)"><LateVanceExit pose={vance} floor={vanceFeet} side={0} hand={push} onlyPalm/></g> : undefined});
}

function Fehler({f}: {f:number}) {
  return <ComputerInsertS1 mode="error" frame={f} frames={start[19] - start[18]} />;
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
  const drang = k([0,0],[12,.29],[29,.88],[53,.77],[69,.42],[85,.11],[150,.17],[171,1],[187,.19],[194,0]);
  return labor(
    cam(1046, 380, 2.22),
    {
      victor: {
        x: 1203 - 91 * drang + 88 * uebergang(g, 179, 194),
        pose: {
          ...p,
          koerperNeigung: -3 - 8 * drang - 3 * druck + 5 * vorbild,
          kopfNeigung: 4 - 7 * vorbild - 3 * druck + 3 * drang,
          kopfDrehung: -0.88 + 0.26 * vorbild,
          blickX: -0.94,
          blickY: 0.33 - 0.38 * vorbild + 0.14 * drang,
          augenOffen: p.augenOffen! * (0.76 + 0.32 * vorbild + 0.24 * druck),
          brauenHoehe: -0.49 + 0.94 * vorbild,
          brauenWinkel: -0.82 + 0.95 * vorbild,
          mundKurve: -0.59 + 0.99 * vorbild,
          gruebchen: false,
          mundAsymmetrie: -0.23,
          zaehne: druck > .58 || vorbild > .85,
          braueLinksHoehe: -.42 + .46 * vorbild,
          braueRechtsHoehe: -.25 + .57 * vorbild,
          armLinksSchulter: 16 + 11 * vorbild + 8 * druck,
          armLinksEllbogen: -44 - 91 * vorbild,
          armRechtsSchulter: 16 + 10 * vorbild,
          armRechtsEllbogen: -21 - 112 * vorbild,
        },
      },
      v1: {
        x: 850 - 16 * drang,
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
          kopfDrehung: 0.57 + .27 * drang,
          brauenHoehe: 0.36 + 0.43 * angst + .16 * drang,
          brauenWinkel: 0.59 + 0.3 * angst,
          mundKurve: -0.24 + 0.37 * vorbild,
          mundOffen: 0.07 + 0.13 * angst + 0.15 * uebergang(g, 181, 188),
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
  const k = zeit(f), v = zeit(senken);
  const glance = v([-1,0],[4,0],[9,.3],[19,.43],[28,.91],[57,1],[101,.80]);
  const hurt = v([-1,0],[7,0],[15,.38],[35,.89],[70,1],[120,.93]);
  const letGo = v([-1,0],[24,0],[39,.16],[60,.59],[84,.94],[102,1]);
  const held = k([0,0],[58,0],[76,.25],[96,.85],[115,1]);
  const small = held*(1-letGo) * (.42 * Math.sin(f*.91) + .29 * Math.sin(f*.57));
  const breath = k([0,.24],[8,.35],[17,.62],[25,.91],[43,.32],[53,.56],[66,.1],[77,.38],[119,.48]);
  const x=850 - 10 * hurt, y=976;
  const pose:Partial<Pose> = {
    atem: f<120 ? breath : .37+.17*Math.sin((f-120)*.113),
    koerperNeigung:1 + 3*held - 6*hurt,
    kopfDrehung:k([0,.69],[22,.77],[46,.55],[68,.43],[83,.74],[118,.85]) - .57*glance,
    kopfNeigung:k([0,3],[18,5],[40,1],[63,3],[83,6],[118,4]) - 9*hurt - 2*zucken,
    augenOffen:blink(f,15,55,154,250,330) * (.92+.14*held-.39*hurt+.21*akzent(senken,11)),
    blickX:k([0,.83],[19,.91],[34,.89],[51,.57],[63,.30],[75,.45],[86,.97])-.52*glance,
    blickY:k([0,-.31],[19,-.51],[38,-.21],[52,.32],[66,.78],[84,-.17]) + 1.78*glance,
    brauenHoehe:k([0,.59],[24,.71],[46,.41],[61,.36],[91,.64],[118,.55])-.39*hurt+.12*akzent(senken,12),
    brauenWinkel:.48+.36*hurt,
    mundOffen:k([0,.08],[5,.19],[15,.07],[22,.07],[28,.43],[38,.31],[48,.24],[57,.18],[69,.02],[100,.018])+.052*akzent(senken,16),
    mundBreite:k([0,.76],[32,.72],[58,.69],[88,.84])-.15*hurt,
    mundKurve:k([0,-.18],[37,-.19],[55,-.31],[86,.19],[118,.20])-.61*hurt,
    armRechtsSchulter:5+2*breath+3*hurt,
    armRechtsEllbogen:-8-15*hurt,
  };
  const handX=k([0,970],[52,970],[66,997],[81,1043],[96,1111],[115,1138],[132,1138]);
  const handY=k([0,707],[48,701],[59,675],[70,629],[90,558],[110,508],[132,508]);
  const tilt=k([0,-2],[64,-11],[77,-40],[101,-109],[120,-116]);
  return {
    x,y,einlage:<LateV1 floor={lateFloor(x,y)} pose={pose} body={13*hurt} locke={-2*glance+2*akzent(f,22,54)} hands={{
      right:{target:[handX - 211*letGo + small*2, handY + 178*letGo + small*3.3 + 14*zucken],angle:tilt + 59*letGo + 2*small,spread:.19+.17*held-.17*letGo,curl:.49-.17*held+.35*letGo,elbow:k([0,-1],[48,-1],[65,-.33],[101,1],[132,1])-.28*letGo,shorten:.05},
      left:{curl:.47+.29*hurt,spread:.07},
    }}/>
  };
}

function Abgang({ f }: { f:number }) {
  const {g,ak}=takt(12,f);
  const p=sprechen(12,f,[13,23,45,65,76,104,116,139,157,190,205,222],[30,85,131,171,233],true);
  const k=zeit(g), d=f-abgang, m=zeit(d);
  const fastW=uebergang(d,-4,4);
  const leave=uebergang(d,20,39);
  const button=k([0,0],[8,.13],[16,.77],[22,.85],[27,1],[36,.75],[47,.31],[62,0]);
  const wut=ak(21,65,113,139,155,193,219);
  const point=k([0,0],[53,0],[70,.51],[81,.14],[106,.28],[125,0],[142,.72],[154,.74],[176,.24],[192,.19],[219,.88],[231,0]);
  const stride = k([0,0],[225,0],[232,1]);
  const move = m([-6,0],[0,2],[6,32],[15,81],[23,131],[31,183],[39,227],[42,248]);
  const x=429-move, y=m([-5,895],[2,894],[12,878],[21,833],[29,792],[41,738]), scale=.86-.23*leave;
  const turn = m([-12,0],[-3,.12],[5,.48],[17,.79],[28,.96],[39,1]);
  const step = Math.sin(Math.PI*d/7.85+1.2)*fastW;
  const feet=lateWorldParts({f:d, bodyX:x,bodyY:y,bodyScale:scale,
    leftStart:373, rightStart:475,groundL:899,groundR:895,
    leftPlan:[[-4,2,391,17,-1,898],[6,17,315,42,-1,843],[20,32,212,34,-1,788]],
    rightPlan:[[-1,9,361,39,-1,875],[11,24,254,40,-1,811],[25,39,181,30,-1,755]],
  });
  const pose: Partial<Pose> = {
    ...p, koerperNeigung:1.9*wut-6*fastW,
    kopfNeigung:k([0,8],[21,11],[38,-3],[85,3],[123,-2],[156,4],[193,1],[221,2])+p.kopfNeigung!-5*turn,
    augenOffen:p.augenOffen!*(.81+.19*wut), brauenWinkel:-.69,brauenHoehe:-.42+.31*wut,
    blickX:k([0,.2],[29,.21],[41,.87],[216,.86])-1.73*turn,
    blickY:k([0,.94],[27,.98],[34,.27],[53,.03],[182,.05],[228,.07])-.13*turn,
    mundKurve:-.29-.12*wut,mundOffen:p.mundOffen!*1.11,mundBreite:.9+p.mundBreite!*.1,
    armLinksSchulter:18+4*button+57*point*(1-fastW)-19*step,
    armLinksEllbogen:-64-66*button+28*point+48*fastW+16*step,
    armRechtsSchulter:14+9*button+28*wut*(1-fastW)+21*step,
    armRechtsEllbogen:-19-115*button-24*ak(52,59)+step*19,
  };
  const door=m([-4,0],[2,.06],[10,.83],[18,1],[34,1],[40,.48],[42,0]);
  const through = d >= 35;
  const edge = 402 - 310 * door;
  // The door slab and the opposite wall share the same paint. A short cast
  // shadow and two facets make the closing leaf legible in front of the hand.
  // Fade them into the jamb at either end; never leave an outline on the wall.
  const reveal = Math.min(1, door * 14, (1 - door) * 13);
  const bevel = reveal > 0 && door > .002 ? (
    <g opacity={reveal}>
      <defs><linearGradient id="s1-exit-door-penumbra" x1="0%" x2="100%" y1="0%" y2="0%">
        <stop offset="0" stopColor="#203745" stopOpacity=".41"/><stop offset=".33" stopColor="#243d48" stopOpacity=".24"/>
        <stop offset="1" stopColor="#314b55" stopOpacity="0"/>
      </linearGradient></defs>
      <rect x={edge} y="172" width={Math.min(11, 402-edge)} height="570" fill="url(#s1-exit-door-penumbra)"/>
      <rect x={edge-3.1} y="172" width="1.25" height="570" fill="#d2e2df"/>
      <rect x={edge-1.85} y="172" width="1.85" height="570" fill="#4a6975"/>
    </g>
  ) : null;
  const actor = <LateVanceExit pose={pose} floor={feet} body={2.8*step+3*stride} side={turn}/>;
  return labor(cam(429,452,1.96),{
    vance:{x,y,k:scale,aus:through,einlage:actor},
  },{stuhl:false,tisch:false,offen:door,hinterFiguren:!through ? bevel : null,vorne:through && door>.002 ? (
    <g>
      <defs><clipPath id="s1-vance-door-slice"><rect x={edge} y="172" width={310*door} height="570"/></clipPath></defs>
      <g clipPath="url(#s1-vance-door-slice)"><g transform={`translate(${x} ${y}) scale(${scale})`}>{actor}</g></g>
      {bevel}
    </g>
  ) : undefined});
}
function Absage({ nr, f }: { nr: number; f: number }) {
  const r = nr === 22 ? f - 72 : f;
  const { g: t, ak } = takt(13, r);
  const p = sprechen(13, r, [11, 20, 39, 62, 81, 104, 120, 143], [29, 93, 131]);
  const k = zeit(t);
  // „Hideous“ und „this is what I get“ treffen V-1 mit kurzer Verzögerung.
  const zucken = ak(44) + 0.7 * ak(124);
  const ab = jetzt(13, 120) + 11;
  const weg = uebergang(r, ab+3, ab + 32);
  const abwend = uebergang(r, ab - 4, ab + 6);
  const refuses = kurve(r, [-72,0],[-63,.02],[-47,.53],[-28,.9],[-17,1],[-2,.46],[5,.09]);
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
    cam(1280, 369, 3.08),
    {
      v1: angebot(120 + r + 72, -1, zucken),
      victor: {
        x: 1380,
        pose: {
          ...p,
          gruebchen: false,
          mundAsymmetrie: -0.22,
          zaehne:false,
          braueLinksHoehe: .14 - .48*kalt - .12*refuses,
          braueRechtsHoehe: .09 - .29*kalt + .19*refuses,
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
          kopfDrehung: -0.79 + 1.63 * weg,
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
            1.81 * abwend,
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
          armLinksSchulter: 7 + 12 * wut + 14 * refuses,
          armLinksEllbogen: -15 - 16 * wut - 30 * refuses,
          armRechtsSchulter: 9 + 7 * weg,
          armRechtsEllbogen: -12 - 38 * weg,
        },
      },
    },
    { stuhl: false, tisch: false },
  );
}
