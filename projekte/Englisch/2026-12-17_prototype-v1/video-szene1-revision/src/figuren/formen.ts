// Hilfsfunktionen für gezeichnete Formen (Haarsträhnen, Brauen).

type P = [number, number];

const catmullRom = (p0: P, p1: P, p2: P, p3: P, t: number): P => {
  const t2 = t * t;
  const t3 = t2 * t;
  const f = (a: number, b: number, c: number, d: number) =>
    0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
  return [f(p0[0], p1[0], p2[0], p3[0]), f(p0[1], p1[1], p2[1], p3[1])];
};

/** Glatte Kurve durch alle Punkte, als Liste vieler Punkte. */
export const glaetten = (punkte: P[], schritte = 10): P[] => {
  const out: P[] = [];
  for (let i = 0; i < punkte.length - 1; i++) {
    const p0 = punkte[Math.max(0, i - 1)];
    const p1 = punkte[i];
    const p2 = punkte[i + 1];
    const p3 = punkte[Math.min(punkte.length - 1, i + 2)];
    for (let s = 0; s < schritte; s++) {
      out.push(catmullRom(p0, p1, p2, p3, s / schritte));
    }
  }
  out.push(punkte[punkte.length - 1]);
  return out;
};

/**
 * Eine Strähne als gefüllte Fläche: dick am Anfang (breiteAnfang),
 * dünn am Ende (breiteEnde). Gibt einen SVG-Pfad zurück.
 */
export const straehne = (punkte: P[], breiteAnfang: number, breiteEnde: number): string => {
  const pts = glaetten(punkte, 12);
  const n = pts.length;
  const links: P[] = [];
  const rechts: P[] = [];
  for (let i = 0; i < n; i++) {
    const a = pts[Math.max(0, i - 1)];
    const b = pts[Math.min(n - 1, i + 1)];
    const dx = b[0] - a[0];
    const dy = b[1] - a[1];
    const len = Math.hypot(dx, dy) || 1;
    const nx = -dy / len;
    const ny = dx / len;
    const t = i / (n - 1);
    // Breite: am Anfang voll, zum Ende hin spitz zulaufend
    const w = (breiteAnfang + (breiteEnde - breiteAnfang) * Math.pow(t, 0.8)) / 2;
    links.push([pts[i][0] + nx * w, pts[i][1] + ny * w]);
    rechts.push([pts[i][0] - nx * w, pts[i][1] - ny * w]);
  }
  const fmt = (p: P) => `${p[0].toFixed(1)},${p[1].toFixed(1)}`;
  return (
    `M${fmt(links[0])} ` +
    links.slice(1).map((p) => `L${fmt(p)}`).join(' ') +
    ' ' +
    rechts.reverse().map((p) => `L${fmt(p)}`).join(' ') +
    ' Z'
  );
};

/** Punkte auf einem Ellipsenbogen (Winkel in Grad, 90 = oben). */
export const bogen = (
  cx: number,
  cy: number,
  rx: number,
  ry: number,
  vonGrad: number,
  bisGrad: number,
  anzahl: number,
): P[] => {
  const out: P[] = [];
  for (let i = 0; i < anzahl; i++) {
    const g = ((vonGrad + ((bisGrad - vonGrad) * i) / (anzahl - 1)) * Math.PI) / 180;
    out.push([cx + rx * Math.cos(g), cy - ry * Math.sin(g)]);
  }
  return out;
};

/** Glatte Linie durch die Punkte (für Haarsträhnen-Konturen). */
export const linie = (punkte: P[]): string => {
  const pts = glaetten(punkte, 10);
  return 'M' + pts.map((p) => `${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' L');
};
