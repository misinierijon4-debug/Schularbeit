// Duc (VANCE / BYSTANDER 1) in Stil B – Flächengrafik.
// Regeln: entwuerfe/stile/stil.md (keine Konturen, keine Verläufe, eine Zusatzform für
// Schatten/Licht). Merkmale: figuren_merkmale.md.
//
// Kopf-Koordinaten wie beim V-1-Kopf in stile/B.tsx: Augenlinie y = 0, Gesicht oben
// bei y = -70 (unter den Haaren), Kinn bei y ≈ 115. Maße aus dem Porträtfoto abgeleitet
// (Gesicht schmaler und länger als bei Erijon, Brille mit Augen im oberen Drittel).
import { useId } from "react";
import { grundPose, type Pose } from "../typen";

export type DucFarben = {
  haut: string;
  schatten: string;
  haare: string;
  haareLicht: string;
  augenweiss: string;
  tinte: string;
  lippe: string;
  zaehne: string;
  brille: string;
  glanz: string;
};

export const ducTag: DucFarben = {
  haut: "#e59c66",
  schatten: "#bf6443",
  haare: "#17181f",
  haareLicht: "#3a3f52",
  augenweiss: "#fff4d8",
  tinte: "#17181f",
  lippe: "#c47250",
  zaehne: "#fff6e6",
  brille: "#6e7686",
  glanz: "#ffffff",
};

// Nachtschema wie in stil.md (Labor bei Nacht)
export const ducNacht: DucFarben = {
  haut: "#28607a",
  schatten: "#162845",
  haare: "#070f22",
  haareLicht: "#1e3352",
  augenweiss: "#abfff1",
  tinte: "#070f22",
  lippe: "#1f4a63",
  zaehne: "#abfff1",
  brille: "#4d7a93",
  glanz: "#60efd9",
};

export type KopfProps = {
  pose?: Partial<Pose>;
  nacht?: boolean;
  /** 0 … 1: Lachaugen (Halbmonde) und sichtbare Zähne – Ducs typisches Grinsen */
  lachen?: number;
  /** -1 … 1: einseitig hochgezogene Braue und Mundwinkel (überheblich, spöttisch) */
  schief?: number;
};

const AUGE_X = 32.5;
const seiten = [-1, 1] as const;

// Haare als eine Fläche: zerzauster, welliger Mopp wie ein Pilz – oben eine flache Kuppel,
// am breitesten auf Brillenhöhe, seitlich über den Schläfen bis auf Brillenhöhe hängend und
// in Spitzen nach außen auslaufend. Vorne ein dichter Pony mit leichtem Mittelscheitel, der
// bis knapp über die Brauen fällt (wie auf den Fotos).
// Die Umrisspunkte wechseln zwischen Spitze und Kerbe; jede Kante wird leicht gebogen, damit
// zottelige, geschwungene Strähnen entstehen statt runder Locken.
type P = [number, number];
function zotteln(punkte: P[], schwung = 0.22): string {
  let d = `M${punkte[0][0]} ${punkte[0][1]}`;
  for (let i = 0; i < punkte.length; i++) {
    const [ax, ay] = punkte[i];
    const [bx, by] = punkte[(i + 1) % punkte.length];
    const dx = bx - ax;
    const dy = by - ay;
    const n = Math.hypot(dx, dy) || 1;
    // Normale zeigt bei Umlauf im Uhrzeigersinn ins Haar hinein; negativ = nach außen gewölbt
    const k = (i % 2 === 0 ? -schwung : schwung * 0.5) * n;
    const cx = (ax + bx) / 2 + (-dy / n) * k;
    const cy = (ay + by) / 2 + (dx / n) * k;
    d += `Q${cx.toFixed(1)} ${cy.toFixed(1)} ${bx} ${by}`;
  }
  return d + "Z";
}

const HAARE = zotteln(
  [
    // linke Seite: von der Schläfe nach außen, große Büschel fallen nach unten
    [-72, 2], [-80, 12], [-90, 2], [-108, 22], [-110, 4], [-128, 0], [-118, -22], [-130, -36],
    [-118, -56], [-126, -86], [-106, -96], [-104, -118], [-84, -116],
    // Kuppel: flach, nur leicht zerzaust
    [-64, -130], [-44, -124], [-22, -136], [-4, -127], [16, -136], [36, -125], [60, -130],
    [80, -114],
    // rechte Seite nach unten
    [102, -118], [106, -96], [126, -86], [118, -56], [130, -36], [118, -22], [128, 0],
    [110, 4], [108, 22], [90, 2], [80, 12], [72, 2],
    // Schläfe hoch, dann dichter Pony von rechts nach links, Strähnen fallen vom Scheitel nach außen
    [70, -18], [60, -28], [55, -18], [42, -29], [37, -19], [24, -30], [19, -20], [8, -31],
    [4, -23], [-3, -40], [-12, -23], [-17, -31], [-30, -20], [-35, -30], [-48, -19],
    [-55, -29], [-66, -18], [-70, -24], [-71, -12],
  ],
  0.32,
);

// Hellere Strähnen (eine Zusatzform für Licht, laut stil.md), vom Scheitel nach außen
const HAARE_LICHT = [
  "M-14 -112Q-34 -110 -46 -96Q-32 -103 -14 -105Z",
  "M-62 -104Q-80 -96 -86 -80Q-74 -92 -60 -98Z",
  "M10 -114Q30 -113 44 -100Q30 -106 12 -107Z",
  "M62 -100Q82 -92 88 -74Q76 -88 60 -94Z",
  "M-98 -62Q-108 -46 -104 -28Q-100 -46 -92 -58Z",
  "M98 -58Q108 -42 104 -24Q100 -42 92 -54Z",
  "M-28 -74Q-40 -62 -42 -48Q-34 -60 -24 -68Z",
  "M26 -76Q38 -64 40 -50Q32 -62 22 -70Z",
];

const GESICHT =
  "M-71 -70H71V22L68 60L32 105Q26 112 15 113H-15Q-26 112 -32 105L-68 60L-71 22Z";

export function DucKopf({ pose, nacht = false, lachen = 0, schief = 0 }: KopfProps) {
  const p = { ...grundPose, ...pose };
  const c = nacht ? ducNacht : ducTag;
  const id = useId().replace(/:/g, "");

  // Mund (lokal um y = 74): Ecken heben sich mit mundKurve, Öffnung mit mundOffen
  const k = p.mundKurve + lachen * 0.6;
  const o = p.mundOffen + lachen * 0.22;
  const w = 27 + lachen * 6;
  const eckeL = -k * 7 + schief * 2;
  const eckeR = -k * 7 - schief * 6;
  const obenMitte = -3 + k * 4;
  const untenMitte = 2 + o * 100 + Math.max(0, k) * 6;
  const oeffnung = `M${-w} ${eckeL}Q0 ${obenMitte} ${w} ${eckeR}Q0 ${untenMitte} ${-w} ${eckeL}Z`;
  const unterlippe =
    `M${w * 0.72} ${eckeR + 1}Q0 ${untenMitte + 2} ${-w * 0.72} ${eckeL + 1}` +
    `Q0 ${untenMitte + 24 - lachen * 12} ${w * 0.72} ${eckeR + 1}Z`;
  const oberlippe =
    `M${-w} ${eckeL}C${-w * 0.6} -9 ${-w * 0.24} -8 0 -6C${w * 0.24} -8 ${w * 0.6} -9 ${w} ${eckeR}` +
    `Q0 ${obenMitte} ${-w} ${eckeL}Z`;
  const zaehneSichtbar = o > 0.08;

  return (
    <g>
      {/* Ohren hinter dem Gesicht, oben von den Haaren verdeckt */}
      {seiten.map((s) => (
        <ellipse key={s} cx={s * 72} cy={27} rx={12} ry={18} fill={c.haut} />
      ))}
      <path d={GESICHT} fill={c.haut} />
      {/* Kieferschatten: betont den kantigen Kiefer */}
      <path d="M71 30L68 60L32 105Q26 112 15 113Q30 92 50 66Q60 50 71 30Z" fill={c.schatten} />

      {/* Augen */}
      {seiten.map((s) => {
        const offen = Math.max(0, Math.min(1.2, p.augenOffen));
        const zu = offen < 0.15;
        const lachAugen = lachen > 0.5;
        return (
          <g key={s} transform={`scale(${s} 1) translate(${AUGE_X} 0)`}>
            <clipPath id={`${id}-auge${s}`}>
              <path d="M-18 3Q-4 -10 18 -2Q10 7 -18 3Z" />
            </clipPath>
            {zu || lachAugen ? (
              <path
                d={lachAugen && !zu ? "M-17 4Q0 -8 17 3" : "M-18 1Q0 6 18 0"}
                fill="none"
                stroke={c.tinte}
                strokeWidth={lachAugen && !zu ? 4.5 : 3.5}
                strokeLinecap="round"
              />
            ) : (
              <g transform={`translate(0 ${(1 - offen) * -3}) scale(1 ${offen})`}>
                <path d="M-18 3Q-4 -10 18 -2Q10 7 -18 3Z" fill={c.augenweiss} />
                <g clipPath={`url(#${id}-auge${s})`}>
                  <circle cx={s * p.blickX * 7} cy={p.blickY * 2} r={5.8} fill={c.tinte} />
                  <circle
                    cx={s * p.blickX * 7 + 1.8}
                    cy={p.blickY * 2 - 1.8}
                    r={1.8}
                    fill={c.augenweiss}
                  />
                </g>
                {/* Oberlid ohne Lidfalte: dunkle Kante oben */}
                <path d="M-18 2.5Q-4 -10 18 -2.5L17.5 0Q-4 -7.5 -17.5 4.5Z" fill={c.tinte} />
              </g>
            )}
          </g>
        );
      })}

      {/* Nase: eine Schattenfläche */}
      <path d="M1 6L-15 47Q0 51 14 47Z" fill={c.schatten} />

      {/* Mund mit vollen Lippen */}
      <g transform={`translate(0 74) scale(${p.mundBreite} 1)`}>
        <clipPath id={`${id}-mund`}>
          <path d={oeffnung} />
        </clipPath>
        <path d={unterlippe} fill={c.lippe} />
        <path d={oeffnung} fill={c.tinte} />
        {zaehneSichtbar && (
          <rect
            x={-w}
            y={-20}
            width={2 * w}
            height={20 + obenMitte / 2 + 3 + o * 10}
            fill={c.zaehne}
            clipPath={`url(#${id}-mund)`}
          />
        )}
        <path d={oberlippe} fill={c.schatten} />
      </g>

      {/* Haare */}
      <path d={HAARE} fill={c.haare} />
      {HAARE_LICHT.map((d) => (
        <path key={d} d={d} fill={c.haareLicht} />
      ))}

      {/* Brauen: gerade, kräftig, knapp unter dem Pony */}
      {seiten.map((s) => {
        const hoch = p.brauenHoehe * 7 + (s === 1 ? Math.max(0, schief) : Math.max(0, -schief)) * 8;
        return (
          <path
            key={s}
            transform={`scale(${s} 1) translate(31 ${-18 - hoch}) rotate(${p.brauenWinkel * 22})`}
            d="M-22 -4L15 -5.5L24 -1.5L23 2L-21 4Z"
            fill={c.tinte}
          />
        );
      })}

      {/* Brille: rechteckig, leicht gerundet, Augen im oberen Drittel der Gläser */}
      {seiten.map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          <path
            fillRule="evenodd"
            fill={c.brille}
            d="M10 -14H68Q74 -14 74 -8V22Q74 29 67 29H11Q5 29 5 22V-8Q5 -14 10 -14Z
               M12 -9H67Q71 -9 71 -5V21Q71 26 66 26H12Q8 26 8 21V-5Q8 -9 12 -9Z"
          />
          <path d="M54 -5L62 -5L49 15L41 15Z" fill={c.glanz} opacity={0.45} />
        </g>
      ))}
      <path d="M-5 -5Q0 -9 5 -5V-2Q0 -6 -5 -2Z" fill={c.brille} />
    </g>
  );
}

/** Hals und Schulteransatz (Kopf-Koordinaten) für Kopfbilder ohne Körper */
export function DucHals({ nacht = false, kragen }: { nacht?: boolean; kragen: string }) {
  const c = nacht ? ducNacht : ducTag;
  return (
    <g>
      <path d="M-30 74L-32 152H32L30 74Z" fill={c.haut} />
      <path d="M-30 92Q0 126 30 92L31 114Q0 142 -31 116Z" fill={c.schatten} />
      <path d="M-138 182Q-134 154 -100 148L-36 138Q0 160 36 138L100 148Q134 154 138 182Z" fill={kragen} />
    </g>
  );
}

export type DucOutfit = "alltag" | "vance" | "bystander";

type Kleidung = {
  oben: string;
  obenSchatten: string;
  hose: string;
  schuh: string;
  sohle: string;
};

const KLEIDUNG: Record<DucOutfit, Kleidung> = {
  // schwarzer Langarmpullover wie auf seinen Fotos
  alltag: { oben: "#23263a", obenSchatten: "#33374d", hose: "#3a4256", schuh: "#f2efe4", sohle: "#c9d2d6" },
  // Investor: Anzug, weißes Hemd, rote Krawatte, goldene Uhr
  vance: { oben: "#362758", obenSchatten: "#271c43", hose: "#2b2246", schuh: "#141824", sohle: "#0b0f18" },
  // Gaffer in der Gasse: ockerfarbener Hoodie, Cap nach hinten, weite Jeans
  bystander: { oben: "#d98b3a", obenSchatten: "#b86e27", hose: "#4a5570", schuh: "#f2efe4", sohle: "#c9d2d6" },
};

function Arm({
  seite,
  schulter,
  ellbogen,
  farbe,
  haut,
  manschette,
  kopfHand,
}: {
  seite: 1 | -1;
  schulter: number;
  ellbogen: number;
  farbe: string;
  haut: string;
  manschette?: string;
  kopfHand?: React.ReactNode;
}) {
  return (
    <g transform={`scale(${seite} 1) translate(78 -538) rotate(${-schulter})`}>
      <path d="M0 0L4 128" stroke={farbe} strokeWidth={46} strokeLinecap="round" />
      <g transform={`translate(4 128) rotate(${-ellbogen})`}>
        <path d="M0 0L0 116" stroke={farbe} strokeWidth={40} strokeLinecap="round" />
        {manschette && <rect x={-19} y={106} width={38} height={14} fill={manschette} />}
        <ellipse cx={0} cy={140} rx={19} ry={26} fill={haut} />
        {kopfHand}
      </g>
    </g>
  );
}

/** Ganze Figur, Füße bei (0, 0). Höhe bis zum Scheitel ca. 780 Einheiten. */
export function DucFigur({
  pose,
  outfit,
  nacht = false,
  lachen = 0,
  schief = 0,
}: {
  pose?: Partial<Pose>;
  outfit: DucOutfit;
  nacht?: boolean;
  lachen?: number;
  schief?: number;
}) {
  const p = { ...grundPose, ...pose };
  const c = nacht ? ducNacht : ducTag;
  const k = KLEIDUNG[outfit];
  const vance = outfit === "vance";
  const bystander = outfit === "bystander";
  const atem = p.atem * 4;

  const uhr = (
    <g transform="translate(0 104)">
      <rect x={-21} y={-7} width={42} height={14} fill="#e1ae55" />
      <circle r={11} fill="#fff9e8" />
      <path d="M0 -6V0L5 3" stroke="#141824" strokeWidth={2.5} fill="none" />
    </g>
  );
  const handy = (
    <g transform="translate(0 128) rotate(180)">
      <rect x={-16} y={-4} width={32} height={58} rx={6} fill="#141824" />
      <rect x={-12} y={2} width={24} height={44} rx={3} fill="#fff9e8" />
    </g>
  );

  return (
    <g transform={`rotate(${p.koerperNeigung} 0 -340)`}>
      {/* Beine und Schuhe */}
      {seiten.map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          <path d={bystander ? "M2 -352H70L64 -30H8Z" : "M4 -352H64L56 -30H14Z"} fill={k.hose} />
          <path d="M8 -38H62L86 -16Q90 0 74 0H6Z" fill={k.schuh} />
          <rect x={6} y={-8} width={78} height={8} fill={k.sohle} />
        </g>
      ))}

      {/* Oberkörper */}
      <g transform={`translate(0 ${-atem})`}>
        {bystander && (
          // Kapuze hinter dem Nacken
          <path d="M-68 -556Q-78 -592 -40 -598H40Q78 -592 68 -556Z" fill={k.obenSchatten} />
        )}
        <path
          d="M-70 -330L-86 -536Q-82 -556 -60 -562L-24 -572H24L60 -562Q82 -556 86 -536L70 -330Z"
          fill={k.oben}
        />
        {/* Hals */}
        <path d="M-24 -612L-26 -566Q0 -552 26 -566L24 -612Z" fill={c.haut} />
        <path d="M-24 -598Q0 -580 24 -598L25 -584Q0 -566 -25 -584Z" fill={c.schatten} />

        {outfit === "alltag" && (
          <path d="M-26 -572Q0 -550 26 -572L30 -566Q0 -540 -30 -566Z" fill={k.obenSchatten} />
        )}
        {vance && (
          <>
            <path d="M-30 -572H30L0 -470Z" fill="#fff9e8" />
            <path d="M-9 -566H9L5 -546L12 -486L0 -462L-12 -486L-5 -546Z" fill="#be5445" />
            {seiten.map((s) => (
              <path
                key={s}
                transform={`scale(${s} 1)`}
                d="M28 -574L52 -532L36 -524L50 -516L0 -446L24 -572Z"
                fill={k.obenSchatten}
              />
            ))}
            <rect x={-4} y={-420} width={8} height={8} rx={4} fill={k.obenSchatten} />
          </>
        )}
        {bystander && (
          <>
            <path d="M-30 -572Q0 -548 30 -572L28 -560Q0 -538 -28 -560Z" fill={k.obenSchatten} />
            <path d="M-12 -556V-500M12 -556V-506" stroke="#fff9e8" strokeWidth={5} strokeLinecap="round" />
            <path d="M-52 -404H52L60 -346H-60Z" fill={k.obenSchatten} />
          </>
        )}
      </g>

      {/* Arm links im Bild (rechte Körperseite) */}
      <Arm
        seite={-1}
        schulter={p.armRechtsSchulter}
        ellbogen={p.armRechtsEllbogen}
        farbe={k.obenSchatten}
        haut={c.haut}
        manschette={vance ? "#fff9e8" : undefined}
        kopfHand={bystander ? handy : undefined}
      />

      {/* Kopf */}
      <g transform={`translate(0 ${-676 - atem}) rotate(${p.kopfNeigung} 0 90) scale(0.74)`}>
        <DucKopf pose={p} nacht={nacht} lachen={lachen} schief={schief} />
        {bystander && (
          // Cap nach hinten gedreht: Pony und Brille bleiben sichtbar
          <g>
            <path d="M-100 -96Q-96 -168 0 -170Q96 -168 100 -96Q50 -110 0 -110Q-50 -110 -100 -96Z" fill="#20253a" />
            <path d="M-22 -104Q0 -128 22 -104Z" fill={c.haare} />
            <rect x={-30} y={-110} width={60} height={7} rx={3} fill="#3a4256" />
          </g>
        )}
      </g>

      {/* Arm vorne (rechts im Bild = linke Körperseite), bei Vance mit Uhr */}
      <Arm
        seite={1}
        schulter={p.armLinksSchulter}
        ellbogen={p.armLinksEllbogen}
        farbe={k.obenSchatten}
        haut={c.haut}
        manschette={vance ? "#fff9e8" : undefined}
        kopfHand={vance ? uhr : undefined}
      />
    </g>
  );
}
