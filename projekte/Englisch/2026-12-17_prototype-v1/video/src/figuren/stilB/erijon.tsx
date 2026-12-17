import { useId } from "react";
import { grundPose, type Pose } from "../typen";
import { Arm } from "./teile";

export const haut = "#e9ac86";
type Props = {
  licht?: boolean;
  locke?: number;
  pose?: Partial<Pose>;
  nacht?: boolean;
  aufgerissen?: boolean;
};
const seiten = [-1, 1] as const;
// Mittelpunkt zwischen den Augen. Die seitlichen Wellen folgen der Stirn,
// die lange Locke fällt frei über den inneren Ansatz der Braue.
export function ErijonKopf({ pose, nacht: n, licht, locke = 0, aufgerissen = false }: Props) {
  const p = { ...grundPose, ...pose },
    id = useId();
  const skin = n ? "#28607a" : haut,
    shade = n ? "#18324e" : "#c87c60",
    dark = n ? "#102139" : "#8c493e",
    ink = n ? "#070f22" : "#211c26",
    hair = n ? "#16253c" : "#382932",
    glanz = n ? "#f89953" : "#564046",
    led = "#60efd9";
  const offen = p.mundOffen * 27,
    kurve = p.mundKurve * 9;
  // blickY über 1: Das Oberlid senkt sich mit dem Blick, das Unterlid bleibt stehen.
  const lid = 10 * Math.min(1, Math.max(0, p.blickY - 1));
  return (
    <g fill={ink}>
      <path d="M-65 25Q-87 21 -83 1Q-103 -10 -93 -31Q-109 -44 -96 -65L92 -63Q106 -43 95 -24Q103 -10 84 -3Q86 18 65 21Z" />
      {seiten.map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          <path fill={skin} d="M62 -2C87 -23 87 14 77 30Q72 39 61 33Z" />
          <path fill={shade} d="M68 8Q82 -5 76 15Q70 15 71 26L66 25Z" />
        </g>
      ))}
      <path
        fill={skin}
        d="M-70 -76Q0 -111 70 -76L68 16L56 66L22 101Q16 106 0 106Q-16 106 -22 101L-56 66L-68 16Z"
      />
      <path
        fill={shade}
        d="M68 -45L68 16L56 66L22 101Q16 106 0 106Q-8 106 -14 105L15 100L46 62L51 39L63 26Z"
      />
      {licht && (
        <path
          fill={shade}
          opacity=".53"
          d="M-69 -52L-68 3Q-59 -24 -48 -28Q-43 -38 -39 -43Q-20 -39 -12 -59Q-4 -64 9 -67L22 -51Q37 -31 49 -32Q64 -22 67 -7L69 -52L39 -92H-55Z"
        />
      )}
      {n && (
        <path
          fill={led}
          d="M-55 65L-22 91Q0 101 18 90L47 63L64 25L56 66L22 101Q16 106 0 106Q-16 106 -22 101ZM20 16L57 10L45 22Z"
        />
      )}
      <g transform={`translate(${p.kopfDrehung * 9} 0)`}>
        {seiten.map((s) => (
          <g key={s} transform={`scale(${s} 1)`}>
            <path
              transform={`translate(32 ${-15 - p.brauenHoehe * 10}) rotate(${p.brauenWinkel * 22 - 2})`}
              d="M-22 -4L10 -6Q20 -6 27 1L12 -1L-19 5Q-23 4 -22 -4"
            />
            {aufgerissen ? (
              <g transform="translate(32 0)">
                <path fill={shade} d="M-19 -6Q-5 -21 21 -9Q0 -14 -19 -6" />
                <clipPath id={id + s}>
                  <path d="M-19 4Q-5 -16 20 -5Q11 14 -19 4" />
                </clipPath>
                <g clipPath={`url(#${id + s})`}>
                  <rect
                    x="-22"
                    y="-17"
                    width="44"
                    height="34"
                    fill={n ? "#bcfff5" : "#fff4dd"}
                  />
                  <g
                    transform={`translate(${s * p.blickX * 6} ${p.blickY * 2.5 + 0.5})`}
                  >
                    <circle r="5.4" fill={n ? ink : "#492c28"} />
                    <circle r="3" />
                    <circle
                      cx={-s * 1.8}
                      cy="-1.2"
                      r="1.3"
                      fill={n ? led : "#fff"}
                    />
                  </g>
                </g>
                <path fill={shade} d="M-18 5Q9 15 19 -3Q9 12 -18 5" />
                <path d="M-20 5Q-9 -18 22 -6L18 -3Q-6 -14 -20 5" />
              </g>
            ) : (
              <g transform={`translate(32 0) scale(1 ${licht && p.augenOffen < 0.22 ? 0 : p.augenOffen})`}>
                <path fill={shade} d="M-19 -3Q-6 -15 21 -6Q0 -9 -19 -3" />
                <clipPath id={id + s}>
                  <path d={`M-19 4Q-7 ${-9 + lid} 19 -3Q11 9 -19 4`} />
                </clipPath>
                <g clipPath={`url(#${id + s})`}>
                  <rect
                    x="-20"
                    y="-10"
                    width="40"
                    height="22"
                    fill={n ? "#bcfff5" : "#fff4dd"}
                  />
                  <g
                    transform={`translate(${s * p.blickX * 9} ${p.blickY * 3 - 1}) scale(1 ${licht ? 1 / Math.max(0.15, p.augenOffen) : 1})`}
                  >
                    <circle r="8" fill={n ? ink : "#492c28"} />
                    {licht && (
                      <path d="M-7 1Q0 5 7 1Q6 7 0 7Q-6 7 -7 1" fill="#995d39" />
                    )}
                    <circle r="5" />
                    {licht && (
                      <g transform={`scale(${s} 1)`}>
                        <path
                          fill="#d2fff9"
                          opacity=".77"
                          d="M-6 -2.6H4L5 -1.6H-5Z"
                        />
                        <circle cx="3.8" cy="2.9" r=".74" fill="#ffdb9e" />
                      </g>
                    )}
                    <circle
                      cx={-s * 2.7}
                      cy="-1.7"
                      r="1.8"
                      fill={n ? led : "#fff"}
                    />
                  </g>
                </g>
                <path d={`M-20 5Q-11 ${-11 + lid} 22 -4L17 -1Q-7 ${-7 + lid} -20 5`} />
              </g>
            )}
            {p.augenOffen < 0.22 && (
              <path
                d="M13 1Q32 9 52 -2"
                stroke={ink}
                strokeWidth="3.6"
                strokeLinecap="round"
                fill="none"
              />
            )}
          </g>
        ))}
        <path
          fill={shade}
          d="M2 5Q4 19 13 32Q16 38 7 39Q0 44 -8 39Q-16 39 -13 33L-7 29L-9 35L1 34Z"
        />
        <path fill={n ? led : dark} d="M-11 38Q-9 34 -4 39ZM5 39Q9 34 12 38Z" />
        <g transform={`translate(0 63) scale(${p.mundBreite} 1)`}>
          <path
            fill={n ? "#36748b" : "#d48272"}
            d={`M-25 ${-kurve}Q0 ${22 + offen} 25 ${-kurve}Q0 ${offen} -25 ${-kurve}`}
          />
          <path
            fill={n ? shade : "#ae5c50"}
            d={`M-25 ${-kurve} Q-8 -9 0 -5 Q8 -9 25 ${-kurve} Q0 5 -25 ${-kurve}`}
          />
          <path
            d={`M-25 ${-kurve}Q-8 -2 0 0Q8 -2 25 ${-kurve}Q0 ${3 + offen * 1.65} -25 ${-kurve}`}
          />
          {offen > 8 && (
            <path
              fill="#fff5df"
              d={`M-19 ${-kurve * 0.66}Q0 1 19 ${-kurve * 0.66}Q0 7 -19 ${-kurve * 0.66}`}
            />
          )}
        </g>
      </g>
      <path d="M-68 12Q-77 -4 -77 -19Q-92 -23 -94 -39L-101 -35Q-93 -44 -102 -62Q-110 -81 -93 -93Q-94 -111 -69 -115Q-56 -132 -34 -129Q-12 -144 11 -133Q40 -138 55 -124Q81 -123 85 -107Q103 -102 99 -81Q112 -64 99 -48Q104 -34 90 -25L94 -19Q83 -22 78 -9L68 9Q67 -21 54 -32Q40 -41 41 -58Q25 -53 14 -75Q5 -83 -10 -69Q-23 -50 -42 -55Q-46 -38 -57 -36Q-66 -30 -68 12Z" />
      <path
        fill={hair}
        d="M-93 -58Q-96 -106 -52 -103Q-35 -124 -3 -117Q-25 -114 -29 -94Q-32 -73 -63 -76Q-89 -82 -93 -58ZM9 -98Q34 -128 64 -103Q91 -105 93 -76Q80 -95 67 -87Q45 -77 33 -94Q26 -103 9 -98ZM47 -68Q93 -82 85 -43Q78 -60 65 -52Q53 -48 47 -68Z"
      />
      <path
        fill={glanz}
        d="M-91 -78Q-86 -106 -56 -103Q-78 -98 -91 -78ZM-54 -111Q-31 -133 -5 -119Q-33 -121 -54 -111ZM16 -107Q44 -128 63 -102Q43 -115 16 -107ZM69 -98Q93 -98 93 -76Q86 -91 69 -98Z"
      />
      <path d="M-45 -78C-59 -56 -30 -51 -39 -33C-17 -41 -35 -66 -17 -72C-25 -50 -10 -42 -2 -47C-15 -51 -5 -73 8 -78ZM31 -80Q26 -57 56 -48Q45 -58 52 -78Z" />
      <path
        transform={`rotate(${locke} 0 -81)`}
        d="M-9 -87C23 -87 43 -54 19 -34C9 -25 -3 -23 2 -9C-12 -24 7 -32 14 -40C29 -56 10 -77 -9 -73Z"
      />
      <path d="M11 -75C-4 -64 -3 -39 18 -39C-8 -32 -12 -68 11 -75ZM-93 -86Q-109 -105 -79 -111Q-102 -103 -93 -86ZM75 -109Q98 -119 104 -91Q96 -112 75 -109Z" />
    </g>
  );
}

// Lokale Verschiebung der Gelenke in Bildrichtung, relativ zur Hüfte.
type Bein = {
  knieX: number;
  knieY: number;
  fussX: number;
  fussY: number;
  winkel: number;
};
export type Sitzbeine = { links: Bein; rechts: Bein };

export function ErijonFigur({
  knie=0,
  beine,
  spreizung,
  nah = 0,
  licht,
  locke,
  falte = 0,
  nurArm = false,
  pose,
  polo = false,
  nacht = false,
  sitzend = false,
  aufgerissen = false,
  aufrecht = false,
}: {
  pose?: Partial<Pose>;
  polo?: boolean;
  nacht?: boolean;
  sitzend?: boolean;
  knie?: number;
  beine?: Sitzbeine;
  spreizung?: number;
  nah?: number;
  licht?: boolean;
  locke?: number;
  /** Ärmelfalte am linken Arm, wenn er vor der Brust liegt (0 … 1) */
  falte?: number;
  /** Nur den rechten Arm (links im Bild) zeichnen, deckungsgleich zur ganzen Figur */
  nurArm?: boolean;
  aufgerissen?: boolean;
  /** Aufrechte Kopfhaltung beim Sitzen (Standard: false für die zusammengesunkene Laborstuhl-Pose) */
  aufrecht?: boolean;
}) {
  const p = { ...grundPose, ...pose },
    skin = nacht ? "#28607a" : haut,
    shirt = nacht ? "#527e95" : polo ? "#20202f" : "#fffbe1",
    rand = nacht ? "#28516c" : polo ? "#131423" : "#dedcca";
  return (
    <g>
      {!nurArm && seiten.map((s) => {
        const bein =
          sitzend && beine ? (s < 0 ? beine.links : beine.rechts) : undefined;
        const x = (bein?.knieX ?? 0) * s,
          y = bein?.knieY ?? 0;
        const u = (bein?.fussX ?? 0) * s,
          v = bein?.fussY ?? 0;
        return (
          <g key={s} transform={`scale(${s} 1)`}>
            {bein && <circle cx={52 + u} cy={-26 + v} r="20" fill="#343a50" />}
            {sitzend ? (
              <>
                <path
                  fill="#343a50"
                  d={`M-3 -349H65L${92 + x} ${-297 + y}Q${96 + x} ${-291 + y} ${94 + x} ${-274 + y}L${78 + u} ${-20 + v}H${25 + u}L${28 + x} ${-252 + y}L-3 -277Z`}
                />
                <path
                  fill="#202539"
                  d={`M${28 + x} ${-252 + y}L-3 -277L${83 + x} ${-277 + y}L${45 + x} ${-251 + y}L${25 + u} ${-37 + v}Z`}
                />
                <path
                  fill="#485166"
                  d={`M5 -315L63 -331L${89 + x} ${-289 + y}H${27 + x}Z`}
                />
              </>
            ) : (
              <>
                <path
                  fill={nacht ? "#192a42" : "#343a50"}
                  d={`M-1 -348H65L${62+knie} ${-186+knie*.4}L58 -20H13L${9+knie} ${-184+knie*.4}L0 -262Z`}
                />
                <path fill="#202539" d={`M56 -330H65L${62+knie} ${-186+knie*.4}L58 -20H45L${51+knie} ${-186+knie*.4}Z`} />
              </>
            )}
            <g
              transform={
                sitzend
                  ? `translate(${12 + u} ${v}) rotate(${(bein?.winkel ?? 0) * s} 40 -22)`
                  : undefined
              }
            >
              <path
                fill={nacht ? "#668799" : "#fffbed"}
                d="M12 -37H59L81 -20Q87 -16 85 -4H10Z"
              />
              <path fill="#93a6b0" d="M10 -9H85V0H10Z" />
            </g>
          </g>
        );
      })}
      <g
        transform={`translate(0 ${-p.atem * 4+knie*.74}) rotate(${p.koerperNeigung} 0 -330)`}
      >
        {!nurArm && (
        <>
        <path
          fill={shirt}
          d="M-70 -323L-65 -385L-92 -564L-32 -578H32L92 -564L65 -385L70 -323Z"
        />
        <path
          fill={rand}
          d="M-81 -501L-55 -386L-61 -342L22 -323H-70L-65 -385Z"
        />
        <path fill={skin} d="M-26 -627H26L34 -576Q0 -549 -34 -576Z" />
        <path
          fill={nacht ? "#18324e" : "#c87c60"}
          d="M-27 -623H27L29 -602L-5 -580L-30 -597Z"
        />
        {polo ? (
          <>
            <path
              fill="#f2dec0"
              d="M-33 -578L0 -562L33 -578L6 -539V-481H-6V-539Z"
            />
            <path
              fill="#313044"
              d="M-31 -589L-56 -557L-16 -542L-3 -562ZM31 -589L56 -557L16 -542L3 -562Z"
            />
            <circle cy="-511" r="3" fill="#826e67" />
          </>
        ) : (
          <>
            <path
              d="M-36 -576Q0 -543 36 -576"
              fill="none"
              stroke={rand}
              strokeWidth="8"
            />
            <text
              x="21"
              y="-505"
              fontSize="22"
              fontWeight="bold"
              fill="#363951"
            >
              V-1
            </text>
          </>
        )}
        </>
        )}
        {seiten.filter((s) => !nurArm || s === -1).map((s) => (
          <Arm
            key={s}
            falte={s === 1 ? { farbe: rand, staerke: falte } : undefined}
            seite={s}
            schulter={s === 1 ? p.armLinksSchulter : p.armRechtsSchulter}
            ellbogen={s === 1 ? p.armLinksEllbogen : p.armRechtsEllbogen}
            farbe={shirt}
            haut={skin}
            kurzarm={65 - 26 * nah}
            hand={
              spreizung !== undefined && (
                <g
                  fill={skin}
                  transform={`rotate(${nah * (s === 1 ? 16 : 27)}) scale(${1 + 0.14 * nah})`}
                >
                  <path d="M-18 -4H17Q21 8 20 25L16 34H-17Q-24 16 -18 -4Z" />
                  <path
                    fill="#bf735a"
                    opacity=".6"
                    d="M-18 2Q-22 20 -13 32L-17 34Q-24 13 -18 2"
                  />
                  <rect
                    x="-21"
                    y="6"
                    width="12"
                    height="32"
                    rx="6"
                    transform={`rotate(${19 + spreizung * 26} -15 12)`}
                  />
                  {[-15, -5, 5, 15].map((x, i) => (
                    <rect
                      key={x}
                      x={x - 5.3}
                      y="24"
                      rx="5"
                      width="10.6"
                      height={[31, 35, 32, 24][i]}
                      transform={`rotate(${-x * spreizung} ${x} 27)`}
                    />
                  ))}
                </g>
              )
            }
            masse={{
              x: 85,
              y: -536,
              dicke: 56,
              oberarm: 130 - (s === 1 ? 73 : 51) * nah,
              unterarm: 115 + 12 * nah,
            }}
          />
        ))}
        {!nurArm && (
        <g
          transform={`translate(0 ${sitzend && !aufrecht ? -636 : -676}) rotate(${p.kopfNeigung} 0 90) scale(.74)`}
        >
          <ErijonKopf nacht={nacht} pose={p} licht={licht} locke={locke} aufgerissen={aufgerissen} />
        </g>
        )}
      </g>
    </g>
  );
}
