import type { LaborProps } from "./sets/labor/Labor";
import { anker, sprechdaten, worte } from "./Schnitt";

type Regie = NonNullable<LaborProps["figuren"]>;
type Key = [number, number];

// Kubische Interpolation mit gemeinsamer Geschwindigkeit am Stützpunkt.
// An Richtungswechseln abbremsen, bei gleichgerichteter Bewegung durchlaufen.
export function kurve(f: number, ...punkte: Key[]) {
  const i = punkte.findIndex(([zeit]) => zeit > f);
  if (i < 0) return punkte[punkte.length - 1][1];
  if (i === 0) return punkte[0][1];
  const steigung = (j: number) =>
    (punkte[j][1] - punkte[j - 1][1]) / (punkte[j][0] - punkte[j - 1][0]);
  const tempo = (j: number) => {
    if (j === 0 || j === punkte.length - 1) return 0;
    const a = steigung(j),
      b = steigung(j + 1);
    return a * b > 0 ? (2 * a * b) / (a + b) : 0;
  };
  const [start, a] = punkte[i - 1],
    [ende, b] = punkte[i];
  const d = ende - start,
    t = (f - start) / d;
  return (
    a +
    (b - a) * t * t * (3 - 2 * t) +
    d * t * (1 - t) * ((1 - t) * tempo(i - 1) - t * tempo(i))
  );
}

export const blink = (f: number, ...zeiten: number[]) =>
  Math.min(
    ...zeiten.map((z) => kurve(f, [z - 2, 1], [z, 0], [z + 1, 0], [z + 4, 1])),
  );

// Die Gesten sind auf die Wörter der früheren Fassung gesetzt. frueher() rechnet
// das laufende Bild weich in diesen Takt um, jetzt() einzelne Wörter exakt zurück.
export function frueher(id: number, f: number) {
  const p = anker[id],
    [x, y] = p[p.length - 1];
  return kurve(f, [-100, -100], ...p, [x + 100, y + 100]);
}
export function jetzt(id: number, g: number) {
  const p = worte[id];
  const i = p.findIndex(([alt]) => alt > g);
  if (i === 0) return g;
  const [a, b] = p[(i < 0 ? p.length : i) - 1];
  if (i < 0) return b + g - a;
  return b + ((g - a) * (p[i][1] - b)) / (p[i][0] - a);
}

export function sturz(f: number): LaborProps {
  const k = (...werte: Key[]) => kurve(f, ...werte);
  // Erst der Blick, dann kippt der Oberkörper über die Sitzkante.
  // Der Aufprall bei Bild 44 liegt auf dem dumpfen Schlag der Tonspur.
  const unten = f >= 44;
  const rutsch = k(
    [18, 0],
    [26, 12],
    [32, 47],
    [38, 115],
    [44, 192],
    [50, 201],
  );
  const sinken = 1.53 * Math.max(0, f - 33) ** 2;
  const x = 960 - rutsch;
  const y = unten
    ? k([44, 1508], [46, 1530], [50, 1498], [55, 1511], [60, 1507], [71, 1493])
    : 995 + sinken;
  const kipp = k(
    [0, -6],
    [6, 3],
    [11, 0],
    [18, -3],
    [26, -12],
    [31, -9],
    [38, -27],
    [45, -46],
    [50, -36],
    [56, -39],
    [71, -31],
  );
  const zu =
    blink(f, 19) *
    k([39, 1], [43, 0], [49, 0], [55, 0.61], [58, 0.28], [62, 1]);
  const reaktion = k([28, 0], [38, 1], [45, 1], [57, 0.68]);
  const erschrocken = k([31, 0], [40, 1], [47, 0.95], [61, 0.42]);
  const zupfen = k([0, 0], [9, 1], [18, 0.7]);
  const rueck = k([34, 0], [41, 1], [49, 0.72], [67, 0.52]);
  const pruefen = k([35, 0], [47, 1], [58, 0.9], [70, 0.1]);
  const schlag = f - 44;
  return {
    kamera: unten
      ? {
          k: 2.38,
          x: 731 + ([5, -4, 2, -1][schlag] ?? 0),
          y: 848 + ([0, -12, 6, -3][schlag] ?? 0),
        }
      : undefined,
    figuren: {
      v1: {
        x,
        y,
        nah: k([0, 0.62], [9, 0.57], [15, 0.43], [22, 0.14], [26, 0]),
        locke: k(
          [0, 0],
          [6, -8],
          [11, 4],
          [17, 0],
          [33, 0],
          [43, 9],
          [47, -13],
          [52, 6],
          [59, -3],
          [68, 0],
        ),
        spreizung: k(
          [0, 0.66],
          [18, 0.41],
          [25, 0.1],
          [35, 0.93],
          [44, 1],
          [52, 0.39],
          [63, 0.58],
          [71, 0.24],
        ),
        bodenY: unten ? 0 : -sinken / 0.93,
        beine: unten
          ? undefined
          : {
              links: {
                knieX: k([19, 0], [29, -32], [37, -47], [44, -11]),
                knieY: k([28, 0], [38, -23], [44, -28]),
                fussX:
                  rutsch / 0.93 - k([23, 0], [32, 74], [38, 155], [44, 291]),
                fussY:
                  -sinken / 0.93 -
                  k([23, 0], [29, 14], [33, 0], [39, 0], [44, -33]),
                winkel: k([22, 0], [30, -12], [34, 0], [44, 18]),
              },
              rechts: {
                knieX: k([22, 0], [34, 46], [44, 121]),
                knieY: k([28, 0], [38, -38], [44, -45]),
                fussX: rutsch / 0.93 + k([31, 0], [38, 54], [44, 137]),
                fussY: -sinken / 0.93 - k([31, 0], [38, 12], [44, 35]),
                winkel: k([31, 0], [39, -27], [44, -54]),
              },
            },
        pose: {
          koerperNeigung: kipp,
          atem: k([0, 0.1], [8, 1], [20, 0.1], [32, 0.8], [50, 0], [70, 0.75]),
          kopfNeigung: k(
            [0, -5],
            [6, 7],
            [11, 1],
            [18, 6],
            [27, 10],
            [34, 3],
            [41, 14],
            [46, -6],
            [51, 9],
            [56, 5],
            [68, 17],
          ),
          kopfDrehung: k(
            [0, -0.2],
            [11, 0.45],
            [18, -0.46],
            [32, -0.7],
            [44, -0.15],
            [61, 0.15],
            [67, 0.92],
          ),
          augenOffen:
            zu *
            k(
              [0, 0.83],
              [4, 1.42],
              [13, 1.12],
              [24, 0.8],
              [31, 1.45],
              [42, 0.7],
              [58, 0.85],
              [65, 1.24],
            ),
          blickX: k(
            [0, -0.4],
            [5, 0.6],
            [12, 0.6],
            [15, -0.74],
            [31, -0.85],
            [37, 0.55],
            [55, 0.1],
            [60, 0.95],
          ),
          blickY: k(
            [0, 1],
            [6, 0.4],
            [14, 0.78],
            [23, 1],
            [38, 0.68],
            [52, 0.3],
            [61, -0.95],
          ),
          brauenHoehe: k(
            [0, 0.1],
            [5, 1],
            [16, 0.6],
            [23, -0.2],
            [31, 1],
            [41, 0.5],
            [44, -0.8],
            [54, -0.26],
            [65, 0.9],
          ),
          brauenWinkel: k(
            [0, 0.12],
            [17, 0.18],
            [32, 0.78],
            [44, -0.68],
            [56, 0.41],
            [67, 0.73],
          ),
          mundOffen: k(
            [1, 0],
            [7, 0.35],
            [18, 0.09],
            [24, 0],
            [32, 0.54],
            [40, 0.8],
            [44, 0],
            [55, 0.03],
            [65, 0.24],
          ),
          mundKurve: k(
            [0, 0],
            [12, 0.065],
            [25, -0.28],
            [41, -0.5],
            [46, -0.85],
            [63, -0.3],
          ),
          mundBreite: k(
            [0, 0.85],
            [7, 0.68],
            [18, 0.91],
            [34, 0.72],
            [43, 1.15],
            [63, 0.8],
          ),
          // Die Hände aus der Ich-Perspektive sind noch angehoben.
          armLinksSchulter: k(
            [0, 22],
            [7, 32],
            [17, 20],
            [25, 8],
            [32, 44],
            [38, 85],
            [45, 98],
            [50, 77],
            [58, 94],
            [71, 75],
          ),
          armLinksEllbogen: k(
            [0, -198],
            [8, -202],
            [16, -191],
            [25, -43],
            [34, -16],
            [42, 46],
            [47, 64],
            [54, 40],
            [62, 55],
            [71, 28],
          ),
          armRechtsSchulter: k(
            [0, 30],
            [10, 23],
            [16, 34],
            [26, 19],
            [32, 42],
            [40, 74],
            [46, 69],
            [62, 32],
          ),
          armRechtsEllbogen: k(
            [0, -196],
            [12, -195],
            [21, -151],
            [30, -12],
            [34, 6],
            [43, -13],
            [49, -32],
          ),
        },
      },
      victor: {
        pose: {
          atem: zupfen,
          koerperNeigung: 4 * rueck,
          kopfNeigung: -4 + 8 * rueck - 7 * reaktion,
          blickX: -0.9,
          blickY: k([2, 0.4], [8, 0.1], [23, 0.2], [36, 0.82], [44, 1]),
          mundKurve: 0.54 - 0.81 * reaktion,
          mundOffen: 0.45 * erschrocken,
          mundBreite: 1.07 - 0.37 * erschrocken,
          brauenHoehe: 0.16 + 0.83 * reaktion,
          brauenWinkel: 0.55 * reaktion,
          gruebchen: f < 31,
          augenOffen: (0.9 + 0.38 * reaktion) * blink(f, 16, 46),
          irisSkala: 1 - 0.23 * reaktion,
          armLinksSchulter: 24 + 6 * zupfen + 8 * rueck,
          armLinksEllbogen: -129 - 10 * zupfen + 27 * rueck,
          armRechtsSchulter: 26 + 5 * zupfen + 5 * rueck,
          armRechtsEllbogen: -131 - 9 * zupfen + 18 * rueck,
        },
      },
      assistant: {
        pose: {
          kopfNeigung: -6 + 10 * pruefen,
          koerperNeigung: -2 * pruefen,
          augenOffen: blink(f, 10, 39) * (1 + 0.17 * pruefen),
          brauenHoehe: pruefen * 0.72,
          blickY: 0.94 - 0.4 * pruefen,
          atem: k([0, 0.2], [28, 0.92], [48, 0.1]),
          armRechtsSchulter: 8 + 4 * pruefen,
          armRechtsEllbogen: -56 - 18 * pruefen,
        },
      },
      vance: {
        aus: unten,
        pose: {
          kopfNeigung: 7 + 4 * reaktion,
          augenOffen: 0.78 * blink(f, 25),
          blickX: 0.82,
          blickY: 0.3 + 0.68 * reaktion,
          atem: k([0, 0.8], [34, 0.1], [71, 0.7]),
        },
      },
    },
  };
}

// SAPI-Viseme unterscheiden runde und breite Vokale sowie Lippenverschlüsse.
// Die Lautstärke steuert die Kieferbewegung innerhalb der jeweiligen Form.
export function mundform(daten: [number, number][], f: number) {
  const form = (frame: number) => {
    const [pegelwert, v] = daten[frame] ?? [0, 0];
    const laut = pegelwert / 100;
    if (v === 21 || v === 0) return { auf: 0, breite: v === 21 ? 0.91 : 1 };
    if (v === 18) return { auf: 0.12, breite: 1.04 };
    if (v === -1) return { auf: laut, breite: 1 };
    const rund = [7, 8, 9, 10, 16].includes(v);
    const faktor = v <= 11 ? (v === 6 ? 0.51 : v === 7 ? 0.53 : 1) : 0.32;
    return {
      auf: faktor * (0.28 + 0.72 * laut),
      breite: rund ? 0.68 : v === 6 || v === 15 ? 1.15 : 0.99,
    };
  };
  const vorher = form(f - 1),
    jetzt = form(f),
    danach = form(f + 1);
  return {
    auf:
      jetzt.auf === 0
        ? 0
        : vorher.auf * 0.19 + jetzt.auf * 0.66 + danach.auf * 0.15,
    breite: vorher.breite * 0.2 + jetzt.breite * 0.6 + danach.breite * 0.2,
  };
}

// Vor jedem neuen Satz nach einer Pause kurz Luft holen: 0 = nein, 1 = Höhepunkt.
export function einatmen(daten: [number, number][], f: number) {
  const still = (j: number) => (daten[j]?.[1] ?? 0) === 0;
  for (let d = 1; d <= 6; d++) {
    if (still(f + d)) continue;
    for (let j = f + d - 8; j < f + d; j++) if (!still(j)) return 0;
    return [0, 0.25, 0.55, 0.85, 1, 0.8, 0.35][d];
  }
  return 0;
}

export const einsatz = 8;
export function dialog(i: number, f: number): LaborProps {
  const id = i + 5,
    g = frueher(id, f);
  const k = (...werte: Key[]) => kurve(g, ...werte);
  const lid = (...zeiten: number[]) =>
    blink(f, ...zeiten.map((z) => jetzt(id, z)));
  const form = mundform(sprechdaten[id], f - einsatz),
    luft = einatmen(sprechdaten[id], f - einsatz);
  const auf = Math.max(form.auf, 0.2 * luft),
    breite = form.breite;
  const figuren: Regie = {
    v1: { aus: true },
    victor: { aus: true },
    assistant: { aus: true },
    vance: { aus: true },
  };
  const [x, y, zoom] = [
    [328, 352, 3.17],
    [1600, 390, 3.07],
    [1234, 346, 3.13],
  ][i];
  if (i === 0) {
    // Vance schaut erst zu V-1, dann über die Brille zu Victor.
    const skeptisch = k(
      [19, 0],
      [34, 0.92],
      [53, 0.8],
      [82, 0.26],
      [101, 0.05],
    );
    const gewicht = k([0, 0], [26, 0.2], [53, 1], [84, 0.84], [119, 0.72]);
    figuren.vance = {
      schief: skeptisch * 0.69,
      pose: {
        atem: k([0, 0.7], [27, 0.08], [48, 0.95], [89, 0.08], [118, 0.72]),
        koerperNeigung: -1.84 * gewicht,
        kopfNeigung: k(
          [0, 10],
          [14, 7],
          [24, 9],
          [48, 1],
          [64, 2],
          [77, -2],
          [90, 2],
          [114, 3],
        ),
        blickX: k([0, 0.88], [28, 0.92], [32, 0.49], [88, 0.5], [94, 0.8]),
        blickY: k([0, 0.96], [28, 1], [32, -0.13], [87, -0.08], [94, 0.94]),
        augenOffen: lid(37, 97) * (0.76 + 0.18 * skeptisch),
        brauenHoehe: k(
          [0, 0.04],
          [13, 0.32],
          [24, -0.26],
          [42, 0.04],
          [75, -0.12],
          [100, -0.22],
        ),
        brauenWinkel: -0.06,
        mundOffen: auf * 0.39,
        mundBreite: breite * 0.95,
        mundKurve: k(
          [0, -0.09],
          [21, 0.04],
          [36, -0.09],
          [80, -0.04],
          [97, -0.24],
        ),
        armLinksSchulter: 17 - 3 * gewicht,
        armLinksEllbogen: -134 + 5 * gewicht,
        armRechtsSchulter: 7 - 2 * gewicht,
        armRechtsEllbogen: -94 + 2 * gewicht,
      },
    };
  } else if (i === 1) {
    // Der Blick löst sich in der Pause nach „four percent“ vom Laptop.
    const hoch = k(
      [48, 0],
      [65, 1],
      [79, 0.96],
      [91, 0.63],
      [115, 0.95],
      [138, 0.45],
    );
    const unsicher = k([60, 0], [78, 0.87], [90, 1], [117, 0.19], [137, 0.13]);
    const hand = k(
      [0, 0.3],
      [22, 0.02],
      [34, 0.26],
      [49, 0.06],
      [74, 0.8],
      [85, 0.63],
      [106, 1],
      [130, 0.07],
    );
    figuren.assistant = {
      pose: {
        atem: k(
          [0, 0.81],
          [46, 0.05],
          [64, 0.89],
          [78, 0.46],
          [89, 0.7],
          [119, 0.05],
          [143, 0.61],
        ),
        koerperNeigung: -3.4 + 3.8 * hoch,
        kopfDrehung: -0.27 - 0.57 * hoch,
        kopfNeigung: k(
          [0, -5],
          [19, -8],
          [27, -5],
          [41, -9],
          [53, -8],
          [68, 2],
          [82, 1],
          [90, 5],
          [109, -2],
          [123, 1],
          [143, -5],
        ),
        blickY: k(
          [0, 0.95],
          [46, 1],
          [50, -0.06],
          [79, -0.08],
          [83, 0.83],
          [93, 0.82],
          [96, -0.13],
          [124, -0.06],
          [128, 0.98],
        ),
        blickX: k(
          [0, -0.59],
          [46, -0.55],
          [51, -1],
          [83, -0.69],
          [96, -1],
          [130, -0.64],
        ),
        augenOffen: lid(52, 87, 132) * (0.89 + 0.2 * hoch - 0.22 * unsicher),
        brauenHoehe: k(
          [0, 0.08],
          [21, -0.19],
          [37, 0.21],
          [50, 0.04],
          [61, 0.74],
          [80, 0.56],
          [91, 0.25],
          [112, 0.63],
          [125, 0.28],
          [141, 0.04],
        ),
        brauenWinkel: 0.6 * unsicher - 0.06,
        mundOffen: auf * 0.68,
        mundBreite: breite * (1 - 0.09 * unsicher),
        mundKurve: k(
          [0, -0.15],
          [49, -0.07],
          [71, 0.11],
          [84, -0.31],
          [95, 0.14],
          [114, 0.47],
          [124, 0.39],
          [139, -0.04],
        ),
        armLinksSchulter: 11 + 4 * hand,
        armLinksEllbogen: -58 - 16 * hand,
        armRechtsSchulter: 7 + 12 * hand,
        armRechtsEllbogen: -56 - 51 * hand,
      },
    };
  } else {
    // „Calibration!“ – der Blick springt vor dem Kopf, das Grinsen kommt zu spät.
    const grinsen = k(
      [0, 0],
      [19, 0.22],
      [30, 0.18],
      [46, 0.89],
      [70, 0.73],
      [86, 0.96],
      [103, 0.38],
      [118, 0.92],
      [135, 1],
      [148, 0.93],
      [167, 0.23],
    );
    const angst = k(
      [0, 0.65],
      [14, 0.95],
      [24, 0.61],
      [39, 0.75],
      [60, 0.39],
      [88, 0.58],
      [102, 0.98],
      [124, 0.55],
      [146, 0.47],
      [167, 0.91],
    );
    const atem = k(
      [0, 0.26],
      [7, 0.94],
      [25, 0.14],
      [44, 0.98],
      [84, 0.06],
      [104, 1],
      [135, 0.16],
      [166, 0.75],
    );
    const braue = k(
      [0, 0.43],
      [11, 0.95],
      [22, 0.54],
      [37, 0.22],
      [52, 0.92],
      [65, 0.44],
      [80, 0.73],
      [92, 0.51],
      [104, 0.94],
      [119, 0.61],
      [132, 0.93],
      [152, 0.37],
      [167, 0.63],
    );
    const abwehr = k(
      [0, 0],
      [12, 0.94],
      [22, 0.62],
      [44, 0.11],
      [59, 0.36],
      [87, 0.07],
      [106, 0.25],
      [122, 1],
      [140, 0.77],
      [167, 0.08],
    );
    figuren.victor = {
      pose: {
        atem,
        koerperNeigung: k(
          [0, 1.8],
          [13, -1.62],
          [27, -0.8],
          [43, 1.2],
          [58, -1.15],
          [85, 0.25],
          [103, 2.3],
          [119, -1.65],
          [137, -0.85],
          [166, 0.52],
        ),
        kopfNeigung: k(
          [0, -5],
          [14, 2],
          [23, -2],
          [42, 4],
          [54, 1],
          [64, 3],
          [82, -4],
          [94, -2],
          [105, -7],
          [114, -3],
          [128, 3],
          [138, -1],
          [151, 1],
          [167, -5],
        ),
        kopfDrehung: k(
          [0, -0.92],
          [14, -0.38],
          [34, -0.6],
          [52, -0.72],
          [80, 0.04],
          [101, -0.91],
          [122, -0.46],
          [144, -0.3],
          [166, -0.9],
        ),
        blickX: k(
          [0, -1],
          [4, -0.92],
          [7, -0.53],
          [25, -0.53],
          [29, -0.92],
          [67, -0.79],
          [71, 0.56],
          [88, 0.53],
          [91, -1],
          [108, -0.94],
          [111, -0.43],
          [149, -0.46],
          [153, -0.99],
        ),
        blickY: k(
          [0, 1],
          [7, -0.07],
          [26, -0.04],
          [30, 0.76],
          [43, 0.8],
          [47, -0.15],
          [87, -0.08],
          [91, 0.96],
          [108, 0.91],
          [111, 0.03],
          [149, -0.06],
          [153, 0.86],
        ),
        augenOffen:
          lid(31, 96, 103, 156) * (0.85 + 0.42 * angst - 0.11 * grinsen),
        braueLinksHoehe: braue,
        braueRechtsHoehe: 0.23 + 0.54 * angst,
        brauenWinkel: 0.63 * angst,
        irisSkala: 1 - 0.17 * angst,
        schweissTropfen: true,
        schweissWeg: k([19, 0], [44, 0.29], [63, 0.36], [79, 0.64], [110, 1]),
        mundOffen: auf * 0.82,
        mundBreite: breite * (0.89 + 0.31 * grinsen),
        mundKurve: -0.18 + 1.04 * grinsen,
        mundAsymmetrie: 0.44 * grinsen,
        gruebchen: grinsen > 0.7,
        armLinksSchulter: 27 + 13 * abwehr,
        armLinksEllbogen: -131 - 17 * abwehr,
        armRechtsSchulter: 24 + 6 * abwehr,
        armRechtsEllbogen: -132 - 6 * abwehr,
      },
    };
  }
  return { kamera: { x, y, k: zoom }, display: "MOTOR SYNC: 4%", figuren };
}
