// V-1s Hände aus seiner eigenen Sicht (POV, Shot 1.07 und später 2.13).
// Stil B: flache Flächen ohne Konturen, eine Schattenform pro Teil, keine Verläufe.
// Gezeichnet ist die RECHTE Hand mit der Handfläche zum Betrachter (Daumen außen rechts);
// die linke Hand entsteht durch Spiegeln.

export const handFarben = {
  haut: "#e9ac86",
  schatten: "#c87c60",
  tief: "#a8634f",
  licht: "#f4c4a2",
};

type Finger = { x: number; laenge: number; breite: number; winkel: number };

// Kleiner Finger links (innen), Zeigefinger rechts – Daumen sitzt außen rechts
const FINGER: Finger[] = [
  { x: -76, laenge: 118, breite: 41, winkel: -11 },
  { x: -27, laenge: 158, breite: 46, winkel: -4 },
  { x: 23, laenge: 170, breite: 47, winkel: 2 },
  { x: 70, laenge: 148, breite: 45, winkel: 8 },
];

/**
 * @param bewegung je Finger: Spreizwinkel-Zusatz (Grad) und Krümmung 0 … 1
 * @param daumen Daumenwinkel-Zusatz (Grad)
 */
export function Hand({
  bewegung,
  daumen = 0,
  f = handFarben,
}: {
  bewegung: { spreiz: number; kruemmung: number }[];
  daumen?: number;
  f?: typeof handFarben;
}) {
  return (
    <g>
      {/* Unterarm nach unten aus dem Bild */}
      <path fill={f.haut} d="M-78 170Q-86 520 -104 900H112Q92 520 80 170Z" />
      <path fill={f.schatten} d="M-78 170Q-86 520 -104 900H-46Q-40 520 -40 190Z" />

      {/* Finger (hinter dem Handballen, damit die Übergänge sauber bleiben) */}
      {FINGER.map((finger, i) => {
        const b = bewegung[i] ?? { spreiz: 0, kruemmung: 0 };
        const unten = finger.laenge * 0.52;
        const oben = finger.laenge * 0.48;
        const w = finger.breite;
        // Krümmung von vorne gesehen: das vordere Glied verkürzt sich und wird dunkler
        const kurz = 1 - b.kruemmung * 0.42;
        return (
          <g key={i} transform={`translate(${finger.x} 0) rotate(${finger.winkel + b.spreiz})`}>
            <rect x={-w / 2} y={-unten} width={w} height={unten + 40} rx={w / 2} fill={f.haut} />
            <rect x={-w / 2} y={-unten} width={w * 0.3} height={unten + 30} rx={w * 0.15} fill={f.schatten} />
            <g transform={`translate(0 ${-unten + 6}) scale(1 ${kurz})`}>
              <rect x={-w / 2 + 1} y={-oben} width={w - 2} height={oben + 12} rx={(w - 2) / 2} fill={f.haut} />
              <rect x={-w / 2 + 1} y={-oben + 8} width={w * 0.28} height={oben} rx={w * 0.14} fill={f.schatten} />
              {/* Fingerkuppe */}
              <ellipse cx={3} cy={-oben + w * 0.48} rx={w * 0.3} ry={w * 0.36} fill={f.licht} />
            </g>
            {/* Gelenkfalte */}
            <path
              fill={b.kruemmung > 0.35 ? f.tief : f.schatten}
              d={`M${-w * 0.32} ${-unten + 4}Q0 ${-unten + 10 + b.kruemmung * 6} ${w * 0.32} ${-unten + 4}Q0 ${-unten + 7} ${-w * 0.32} ${-unten + 4}Z`}
            />
          </g>
        );
      })}

      {/* Daumen: sitzt außen am Handballen und zeigt schräg nach oben außen */}
      <g transform={`translate(86 104) rotate(${20 + daumen})`}>
        <rect x={-27} y={-128} width={54} height={150} rx={27} fill={f.haut} />
        <rect x={9} y={-120} width={18} height={136} rx={9} fill={f.schatten} />
        <ellipse cx={-2} cy={-98} rx={16} ry={20} fill={f.licht} />
        <path fill={f.schatten} d="M-20 -62Q0 -55 20 -62Q0 -58 -20 -62Z" />
      </g>

      {/* Handfläche */}
      <path
        fill={f.haut}
        d="M-104 -8Q-2 -30 98 -6Q114 60 104 120Q96 176 80 210H-78Q-104 150 -108 70Q-110 28 -104 -8Z"
      />
      {/* Schatten auf der Kleinfingerseite und Daumenballen */}
      <path fill={f.schatten} d="M-104 -8Q-72 -14 -62 -12Q-80 70 -62 210H-78Q-104 150 -108 70Q-110 28 -104 -8Z" />
      <path fill={f.licht} d="M40 96Q86 92 98 128Q92 180 70 206Q38 190 30 150Q28 112 40 96Z" />
      {/* Handlinien als schmale Flächen */}
      <path fill={f.schatten} d="M-84 40Q-10 22 70 30Q-6 32 -84 46Z" />
      <path fill={f.schatten} d="M-70 82Q-6 66 52 80Q-6 74 -70 88Z" />
      <path fill={f.schatten} d="M48 60Q14 120 26 190Q8 120 42 58Z" />
    </g>
  );
}
