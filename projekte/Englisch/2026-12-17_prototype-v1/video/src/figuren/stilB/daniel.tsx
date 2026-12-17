// Daniel (BYSTANDER 2 / DE LACEY) in Stil B – Flächengrafik.
// Regeln: entwuerfe/stile/stil.md. Merkmale: figuren_merkmale.md.
//
// Kopf-Koordinaten wie bei Duc und beim V-1-Kopf: Augenlinie y = 0, Kinn bei y ≈ 117.
// Erkennungsmerkmale: braune, wellige Haare mit freier Stirn und Locken, die links ins
// Gesicht fallen; tief liegende Augen mit schweren Lidern; lange, gerade Nase; kantiger
// Kiefer; abstehende Ohren; helle, rosige Haut; sportliche, breite Schultern.
import { useId } from "react";
import { grundPose, type Pose } from "../typen";
import { Arm, locken, type ArmMasse } from "./teile";

export type DanielFarben = {
  haut: string;
  schatten: string;
  haare: string;
  haareLicht: string;
  brauen: string;
  augenweiss: string;
  iris: string;
  pupille: string;
  tinte: string;
  lippe: string;
  oberlippe: string;
  zaehne: string;
};

export const danielTag: DanielFarben = {
  haut: "#f2b08a",
  schatten: "#d27b5c",
  haare: "#5b3a25",
  haareLicht: "#8c5f3d",
  brauen: "#4a2e1e",
  augenweiss: "#fff4e4",
  iris: "#7a5236",
  pupille: "#2a1a12",
  tinte: "#2a1a12",
  lippe: "#de8577",
  oberlippe: "#c9665a",
  zaehne: "#fff6e6",
};

// Nachtschema nach stil.md, Haare etwas heller als bei den Schwarzhaarigen
export const danielNacht: DanielFarben = {
  haut: "#28607a",
  schatten: "#162845",
  haare: "#1b2440",
  haareLicht: "#2f4166",
  brauen: "#0d1630",
  augenweiss: "#abfff1",
  iris: "#1f4a63",
  pupille: "#070f22",
  tinte: "#070f22",
  lippe: "#2b5873",
  oberlippe: "#1f4a63",
  zaehne: "#abfff1",
};

export type DanielKopfProps = {
  pose?: Partial<Pose>;
  nacht?: boolean;
  /** 0 … 1: lautes Lachen mit offenem Mund */
  lachen?: number;
  /** -1 … 1: schiefes, spöttisches Grinsen (ein Mundwinkel und eine Braue höher) */
  schief?: number;
  /** De Lacey: dunkle, runde Brille, die Augen sind nicht zu sehen */
  dunkleBrille?: boolean;
  /** Bystander 2: Cap mit Schirm nach vorne */
  kappe?: boolean;
};

const AUGE_X = 34;
const seiten = [-1, 1] as const;

const GESICHT =
  "M-70 -78H70V20L62 64L27 108Q20 116 0 117Q-20 116 -27 108L-62 64L-70 20Z";

// Wellig-lockige Haare: Volumen oben, Seiten kurz (Ohren frei), hinter den Ohren kringeln
// sich die Spitzen. Stirn frei, nur links im Bild fallen ein paar Locken hinein.
const HAARE = locken([
  // linke Seite: an der Schläfe bis zum Ohr, hinter dem Ohr kringelt sich eine Spitze
  [-71, 0, 0.1],
  [-80, 20, 0.4],
  [-94, 14, 0.35],
  [-104, -6, 0.3],
  [-108, -32, 0.28],
  [-104, -58, 0.26],
  [-92, -82, 0.24],
  [-72, -100, 0.22],
  [-46, -110, 0.2],
  [-16, -114, 0.18],
  [14, -113, 0.2],
  [42, -108, 0.22],
  [68, -96, 0.24],
  [88, -78, 0.26],
  [100, -54, 0.28],
  [104, -28, 0.3],
  [100, -2, 0.35],
  [90, 16, 0.4],
  [78, 16, 0.3],
  [71, -4, 0.05],
  // Haaransatz von rechts nach links: Locken über der Stirn, links im Bild tiefer
  [70, -30, 0.3],
  [60, -44, 0.35],
  [48, -52, 0.3],
  [34, -50, 0.35],
  [22, -56, 0.35],
  [8, -52, 0.4],
  [-4, -46, 0.45],
  [-14, -32, 0.45],
  [-26, -40, 0.45],
  [-34, -26, 0.45],
  [-46, -34, 0.45],
  [-54, -22, 0.4],
  [-64, -30, 0.3],
  [-70, -16, 0.15],
]);

const HAARE_LICHT = [
  "M-62 -86Q-46 -100 -26 -94Q-44 -92 -56 -80Z",
  "M-8 -102Q12 -108 30 -96Q12 -98 -4 -94Z",
  "M46 -84Q64 -78 70 -60Q58 -72 44 -76Z",
  "M-88 -56Q-92 -36 -84 -20Q-84 -38 -82 -52Z",
  "M84 -48Q88 -30 82 -16Q80 -32 78 -44Z",
  "M-30 -70Q-18 -78 -4 -72Q-18 -70 -26 -64Z",
  "M16 -74Q28 -78 38 -70Q28 -70 18 -68Z",
];

export function DanielKopf({
  pose,
  nacht = false,
  lachen = 0,
  schief = 0,
  dunkleBrille = false,
  kappe = false,
}: DanielKopfProps) {
  const p = { ...grundPose, ...pose };
  const c = nacht ? danielNacht : danielTag;
  const id = useId().replace(/:/g, "");

  // Mund (lokal um y = 68), volle Lippen
  const k = p.mundKurve + lachen * 0.6;
  const o = p.mundOffen + lachen * 0.3;
  const w = 26 + lachen * 6;
  const eckeL = -k * 7 + schief * 1;
  const eckeR = -k * 7 - schief * 7;
  const obenMitte = -3 + k * 4;
  const untenMitte = 2 + o * 100 + Math.max(0, k) * 6;
  const oeffnung = `M${-w} ${eckeL}Q0 ${obenMitte} ${w} ${eckeR}Q0 ${untenMitte} ${-w} ${eckeL}Z`;
  const unterlippe =
    `M${w * 0.8} ${eckeR + 1}Q0 ${untenMitte + 2} ${-w * 0.8} ${eckeL + 1}` +
    `Q0 ${untenMitte + 30 - lachen * 14} ${w * 0.8} ${eckeR + 1}Z`;
  const oberlippe =
    `M${-w} ${eckeL}C${-w * 0.6} -11 ${-w * 0.22} -11 0 -7C${w * 0.22} -11 ${w * 0.6} -11 ${w} ${eckeR}` +
    `Q0 ${obenMitte} ${-w} ${eckeL}Z`;
  const zaehneSichtbar = o > 0.08;

  return (
    <g>
      {/* Ohren: abstehend und gut sichtbar */}
      {seiten.map((s) => (
        <g key={s}>
          <ellipse cx={s * 73} cy={18} rx={15} ry={23} fill={c.haut} />
          <ellipse cx={s * 76} cy={18} rx={5.5} ry={12} fill={c.schatten} />
        </g>
      ))}
      <path d={GESICHT} fill={c.haut} />
      {/* Wangenknochen und Kiefer: flache Schattenflächen */}
      <path d="M70 24L62 64L27 108Q20 116 10 116Q26 94 44 70Q52 56 56 40Q64 34 70 24Z" fill={c.schatten} />

      {/* Augen: tief liegend, schwere Lider */}
      {!dunkleBrille &&
        seiten.map((s) => {
          const offen = Math.max(0, Math.min(1.2, p.augenOffen));
          const zu = offen < 0.15;
          const lachAugen = lachen > 0.5;
          return (
            <g key={s} transform={`scale(${s} 1) translate(${AUGE_X} 0)`}>
              {/* Lidfalte: Augen liegen tief unter geraden Brauen */}
              <path d="M-15 -9Q0 -17 17 -8L16 -5.5Q0 -13.5 -14 -6.5Z" fill={c.schatten} />
              <clipPath id={`${id}-auge${s}`}>
                <path d="M-17 3Q-4 -10 17 -2Q10 8 -17 3Z" />
              </clipPath>
              {zu || lachAugen ? (
                <path
                  d={lachAugen && !zu ? "M-16 4Q0 -7 16 3" : "M-17 1Q0 6 17 0"}
                  fill="none"
                  stroke={c.tinte}
                  strokeWidth={lachAugen && !zu ? 4 : 3.2}
                  strokeLinecap="round"
                />
              ) : (
                <g transform={`translate(0 ${(1 - offen) * -2}) scale(1 ${offen})`}>
                  <path d="M-17 3Q-4 -10 17 -2Q10 8 -17 3Z" fill={c.augenweiss} />
                  <g clipPath={`url(#${id}-auge${s})`}>
                    <circle cx={s * p.blickX * 7} cy={p.blickY * 2 + 0.5} r={6.4} fill={c.iris} />
                    <circle cx={s * p.blickX * 7} cy={p.blickY * 2 + 0.5} r={3.4} fill={c.pupille} />
                    <circle cx={s * p.blickX * 7 + 2} cy={p.blickY * 2 - 1.5} r={1.7} fill={c.augenweiss} />
                  </g>
                  {/* Oberlid, etwas schwer: liegt leicht über der Iris */}
                  <path d="M-18 3Q-4 -12 18 -2.5L17.5 0.5Q-4 -7 -17.5 5Z" fill={c.tinte} />
                </g>
              )}
            </g>
          );
        })}

      {/* Nase: lang und gerade, Schatten an der rechten Seite und unter der Spitze */}
      <path
        d="M3 -6L-11 36Q-14 45 -2 46Q10 47 14 40Q15 34 10 26Z"
        fill={c.schatten}
      />

      {/* Mund mit vollen Lippen */}
      <g transform={`translate(0 68) scale(${p.mundBreite} 1)`}>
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
        <path d={oberlippe} fill={c.oberlippe} />
      </g>

      {/* Haare */}
      <path d={HAARE} fill={c.haare} />
      {HAARE_LICHT.map((d) => (
        <path key={d} d={d} fill={c.haareLicht} />
      ))}

      {/* Brauen: gerade, kräftig, tief über den Augen */}
      {seiten.map((s) => {
        const hoch =
          p.brauenHoehe * 7 +
          (s === -1 ? Math.max(0, schief) : Math.max(0, -schief)) * 7 +
          (dunkleBrille ? 5 : 0);
        return (
          <path
            key={s}
            transform={`scale(${s} 1) translate(33 ${-17 - hoch}) rotate(${p.brauenWinkel * 22})`}
            d="M-20 -3L14 -4.5L22 -1L21 2L-19 3.5Z"
            fill={c.brauen}
          />
        );
      })}

      {/* De Lacey: dunkle, runde Brille */}
      {dunkleBrille && (
        <g>
          {seiten.map((s) => (
            <g key={s}>
              <circle cx={s * 33} cy={3} r={20} fill="#1d2230" />
              <path
                transform={`translate(${s * 33} 3)`}
                d="M-12 -9Q-4 -15 6 -14Q-4 -11 -9 -5Z"
                fill="#4a5266"
              />
            </g>
          ))}
          <path d="M-14 -2Q0 -8 14 -2V2Q0 -4 -14 2Z" fill="#1d2230" />
          {seiten.map((s) => (
            <rect key={s} x={s === 1 ? 52 : -70} y={-2} width={18} height={4} fill="#1d2230" />
          ))}
        </g>
      )}

      {/* Bystander 2: Cap mit Schirm nach vorne, Locken schauen seitlich heraus */}
      {kappe && (
        <g>
          <path d="M-94 -76Q-90 -136 0 -138Q90 -136 94 -76Z" fill="#2b2f3d" />
          <path d="M-40 -132Q0 -140 40 -132L36 -122Q0 -128 -36 -122Z" fill="#3a4054" />
          <path d="M-78 -54Q0 -66 78 -54L74 -46Q0 -58 -74 -46Z" fill={c.schatten} />
          <path d="M-102 -80Q0 -96 102 -80Q108 -64 96 -54Q0 -70 -96 -54Q-108 -64 -102 -80Z" fill="#1f2230" />
          <circle cx={0} cy={-138} r={6} fill="#3a4054" />
        </g>
      )}
    </g>
  );
}

/** Hals und Schulteransatz (Kopf-Koordinaten) für Kopfbilder ohne Körper */
export function DanielHals({ nacht = false, kragen }: { nacht?: boolean; kragen: string }) {
  const c = nacht ? danielNacht : danielTag;
  return (
    <g>
      <path d="M-34 70L-36 152H36L34 70Z" fill={c.haut} />
      <path d="M-34 92Q0 128 34 92L35 116Q0 144 -35 118Z" fill={c.schatten} />
      <path d="M-150 182Q-146 152 -108 146L-38 136Q0 162 38 136L108 146Q146 152 150 182Z" fill={kragen} />
    </g>
  );
}

export type DanielOutfit = "alltag" | "bystander" | "delacey";

type Kleidung = { oben: string; obenSchatten: string; hose: string; schuh: string; sohle: string };

const KLEIDUNG: Record<DanielOutfit, Kleidung> = {
  // schwarzes T-Shirt wie auf seinen Fotos
  alltag: { oben: "#1f2230", obenSchatten: "#2e3244", hose: "#262a38", schuh: "#f2efe4", sohle: "#c9d2d6" },
  // Gaffer in der Gasse: ziegelroter Hoodie (Bystander 1 trägt Ocker), Cap nach vorne
  bystander: { oben: "#a8473d", obenSchatten: "#86352e", hose: "#3d4a66", schuh: "#f2efe4", sohle: "#c9d2d6" },
  // blinder Lehrer: langer Mantel in Kamel, dunkelgrüner Pullover, braune Schuhe
  delacey: { oben: "#b98a52", obenSchatten: "#946a3a", hose: "#3a3f4f", schuh: "#5a3b28", sohle: "#3a2518" },
};

const ARM: ArmMasse = { x: 86, y: -538, oberarm: 128, unterarm: 116, dicke: 50 };

/** Ganze Figur, Füße bei (0, 0). Sportlich, breitere Schultern als Duc. */
export function DanielFigur({
  pose,
  outfit,
  nacht = false,
  lachen = 0,
  schief = 0,
  sitzend = false,
  buch = true,
}: {
  pose?: Partial<Pose>;
  outfit: DanielOutfit;
  nacht?: boolean;
  lachen?: number;
  schief?: number;
  /** Sitzpose für die Parkbank; Mantel fällt über die Oberschenkel */
  sitzend?: boolean;
  /** Buch in der Hand von De Lacey anzeigen (Standard: true) */
  buch?: boolean;
}) {
  const p = { ...grundPose, ...pose };
  const c = nacht ? danielNacht : danielTag;
  const k = KLEIDUNG[outfit];
  const bystander = outfit === "bystander";
  const delacey = outfit === "delacey";
  const atem = p.atem * 4;

  const handy = (
    <g transform="translate(0 140)">
      {/* Handy vor der Handfläche, steht deutlich über die Hand hinaus */}
      <rect x={-19} y={-14} width={38} height={74} rx={7} fill="#141824" />
      <rect x={-15} y={-6} width={30} height={56} rx={3.5} fill="#fff9e8" />
      <rect x={-7} y={53} width={14} height={3.5} rx={1.7} fill="#364154" />
      {/* Daumen und Finger greifen sichtbar um den unteren Handy-Rand */}
      <path d="M-21 4Q-23 -12 -8 -12Q-2 -12 -3 -2Q-4 8 -14 11Z" fill={c.haut} />
      <path d="M-19 2Q-12 6 -5 2L-8 8Q-15 10 -20 6Z" fill={c.schatten} />
      <rect x={11} y={-4} width={11} height={9} rx={4.5} fill={c.haut} />
      <rect x={12} y={7} width={11} height={9} rx={4.5} fill={c.haut} />
      <rect x={10} y={18} width={10} height={8} rx={4} fill={c.haut} />
    </g>
  );
  const buchGrafik = (
    <g transform="translate(-6 150) rotate(-8)">
      <rect x={-30} y={-20} width={60} height={78} rx={4} fill="#8e3b34" />
      <rect x={24} y={-16} width={8} height={70} fill="#f3ead2" />
      <rect x={-22} y={-8} width={40} height={5} fill="#c9a86a" />
    </g>
  );

  const hoseSchatten = outfit === "delacey" ? "#262a36" : "#252c3f";
  const oberkoerper = (
    <>
      {/* Oberkörper */}
      <g transform={`translate(0 ${-atem})`}>
        {bystander && (
          <path d="M-72 -556Q-82 -592 -42 -598H42Q82 -592 72 -556Z" fill={k.obenSchatten} />
        )}
        {delacey ? (
          sitzend ? (
            // Sitzender langer Mantel: fällt sauber über Oberschenkel und Knie, mit seitlichem Überhang
            <>
              <path
                d="M-104 -244L-100 -318L-96 -536Q-92 -558 -66 -564L-26 -574H26L66 -564Q92 -558 96 -536L100 -318L104 -244Q80 -226 32 -232L6 -248H-6L-32 -232Q-80 -226 -104 -244Z"
                fill={k.oben}
              />
              {/* Schattenkante wo der Mantel über die Knie nach vorn abknickt */}
              <path
                d="M-102 -268Q-66 -256 -10 -264H10Q66 -256 102 -268L104 -244Q80 -226 32 -232L6 -248H-6L-32 -232Q-80 -226 -104 -244Z"
                fill={k.obenSchatten}
              />
              {/* Mittelfalte / Schoßöffnung */}
              <path d="M0 -316V-248" stroke={k.obenSchatten} strokeWidth={5} />
            </>
          ) : (
            // langer Mantel bis zu den Knien
            <path
              d="M-84 -190L-96 -536Q-92 -558 -66 -564L-26 -574H26L66 -564Q92 -558 96 -536L84 -190Z"
              fill={k.oben}
            />
          )
        ) : (
          <path
            d="M-76 -330L-94 -536Q-90 -558 -64 -564L-26 -574H26L64 -564Q90 -558 94 -536L76 -330Z"
            fill={k.oben}
          />
        )}
        {/* Hals */}
        <path d="M-27 -612L-29 -566Q0 -552 29 -566L27 -612Z" fill={c.haut} />
        <path d="M-27 -598Q0 -578 27 -598L28 -582Q0 -564 -28 -582Z" fill={c.schatten} />

        {outfit === "alltag" && (
          <path d="M-30 -574Q0 -548 30 -574L34 -566Q0 -540 -34 -566Z" fill={k.obenSchatten} />
        )}
        {bystander && (
          <>
            <path d="M-30 -574Q0 -550 30 -574L28 -562Q0 -540 -28 -562Z" fill={k.obenSchatten} />
            <path d="M-12 -558V-502M12 -558V-508" stroke="#fff9e8" strokeWidth={5} strokeLinecap="round" />
            <path d="M-54 -404H54L62 -346H-62Z" fill={k.obenSchatten} />
          </>
        )}
        {delacey && (
          <>
            {/* Pullover im Ausschnitt, Revers, Knöpfe, Mantelschlitz */}
            <path d="M-30 -574H30L0 -470Z" fill="#3f5a4a" />
            {seiten.map((s) => (
              <path
                key={s}
                transform={`scale(${s} 1)`}
                d="M28 -576L56 -530L40 -522L54 -512L0 -440L24 -574Z"
                fill={k.obenSchatten}
              />
            ))}
            {(sitzend ? [-410, -346] : [-410, -340, -270]).map((y) => (
              <circle key={y} cx={14} cy={y} r={6} fill="#5a3b28" />
            ))}
            {!sitzend && <path d="M-2 -260V-190" stroke={k.obenSchatten} strokeWidth={5} />}
          </>
        )}
      </g>

      {/* Arme vor dem Oberkörper */}
      <Arm
        seite={-1}
        schulter={p.armRechtsSchulter}
        ellbogen={p.armRechtsEllbogen}
        farbe={outfit === "alltag" ? k.oben : k.obenSchatten}
        haut={c.haut}
        masse={ARM}
        kurzarm={outfit === "alltag" ? 52 : undefined}
        kopfHand={bystander ? handy : undefined}
      />

      {/* Kopf */}
      <g transform={`translate(0 ${-676 - atem}) rotate(${p.kopfNeigung} 0 90) scale(0.74)`}>
        <DanielKopf
          pose={p}
          nacht={nacht}
          lachen={lachen}
          schief={schief}
          dunkleBrille={delacey}
          kappe={bystander}
        />
      </g>

      <Arm
        seite={1}
        schulter={p.armLinksSchulter}
        ellbogen={p.armLinksEllbogen}
        farbe={outfit === "alltag" ? k.oben : k.obenSchatten}
        haut={c.haut}
        masse={ARM}
        kurzarm={outfit === "alltag" ? 52 : undefined}
        kopfHand={delacey && buch ? buchGrafik : undefined}
      />
    </>
  );

  if (sitzend) {
    return (
      <g>
        {/* Angewinkelte Beine und Schuhe (Füße bleiben auf y = 0) */}
        {seiten.map((s) => (
          <g key={s} transform={`scale(${s} 1)`}>
            <path
              d="M-2 -348H68L92 -294Q96 -284 93 -266L76 -30H24L28 -248L-2 -274Z"
              fill={k.hose}
            />
            <path d="M28 -248L-2 -274H82L46 -246L24 -36Z" fill={hoseSchatten} />
            <g transform="translate(14 0)">
              <path d="M8 -38H64L90 -16Q94 0 78 0H6Z" fill={k.schuh} />
              <rect x={6} y={-8} width={82} height={8} fill={k.sohle} />
            </g>
          </g>
        ))}
        <g transform={`rotate(${p.koerperNeigung} 0 -330)`}>{oberkoerper}</g>
      </g>
    );
  }

  return (
    <g transform={`rotate(${p.koerperNeigung} 0 -340)`}>
      {/* Beine und Schuhe */}
      {seiten.map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          <path d={bystander ? "M2 -352H74L66 -30H8Z" : "M4 -352H68L58 -30H14Z"} fill={k.hose} />
          <path d="M8 -38H64L90 -16Q94 0 78 0H6Z" fill={k.schuh} />
          <rect x={6} y={-8} width={82} height={8} fill={k.sohle} />
        </g>
      ))}
      {oberkoerper}
    </g>
  );
}
