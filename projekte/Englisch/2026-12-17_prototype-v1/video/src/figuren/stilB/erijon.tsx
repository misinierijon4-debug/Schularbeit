import { useId } from "react";
import { grundPose, type Pose } from "../typen";
import { Arm } from "./teile";

export const haut = "#e9ac86";
type Props = { pose?: Partial<Pose>; nacht?: boolean; aufgerissen?: boolean };
const seiten = [-1, 1] as const;
// Mittelpunkt zwischen den Augen. Die seitlichen Wellen folgen der Stirn,
// die lange Locke fällt frei über den inneren Ansatz der Braue.
export function ErijonKopf({ pose, nacht: n, aufgerissen = false }: Props) {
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
              <g transform={`translate(32 0) scale(1 ${p.augenOffen})`}>
                <path fill={shade} d="M-19 -3Q-6 -15 21 -6Q0 -9 -19 -3" />
                <clipPath id={id + s}>
                  <path d="M-19 4Q-7 -9 19 -3Q11 9 -19 4" />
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
                    transform={`translate(${s * p.blickX * 9} ${p.blickY * 3 - 1})`}
                  >
                    <circle r="8" fill={n ? ink : "#492c28"} />
                    <circle r="5" />
                    <circle
                      cx={-s * 2.7}
                      cy="-1.7"
                      r="1.8"
                      fill={n ? led : "#fff"}
                    />
                  </g>
                </g>
                <path d="M-20 5Q-11 -11 22 -4L17 -1Q-7 -7 -20 5" />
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
      <path d="M-9 -87C23 -87 43 -54 19 -34C9 -25 -3 -23 2 -9C-12 -24 7 -32 14 -40C29 -56 10 -77 -9 -73Z" />
      <path d="M11 -75C-4 -64 -3 -39 18 -39C-8 -32 -12 -68 11 -75ZM-93 -86Q-109 -105 -79 -111Q-102 -103 -93 -86ZM75 -109Q98 -119 104 -91Q96 -112 75 -109Z" />
    </g>
  );
}

export function ErijonFigur({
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
      {seiten.map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          {sitzend ? (
            <>
              <path
                fill="#343a50"
                d="M-3 -349H65L92 -297Q96 -291 94 -274L78 -20H25L28 -252L-3 -277Z"
              />
              <path fill="#202539" d="M28 -252L-3 -277H83L45 -251L25 -37Z" />
              <path fill="#485166" d="M5 -315L63 -331L89 -289H27Z" />
            </>
          ) : (
            <>
              <path
                fill={nacht ? "#192a42" : "#343a50"}
                d="M-1 -348H65L58 -20H13L0 -262Z"
              />
              <path fill="#202539" d="M56 -330H65L58 -20H45Z" />
            </>
          )}
          <g transform={sitzend ? "translate(12)" : undefined}>
            <path
              fill={nacht ? "#668799" : "#fffbed"}
              d="M12 -37H59L81 -20Q87 -16 85 -4H10Z"
            />
            <path fill="#93a6b0" d="M10 -9H85V0H10Z" />
          </g>
        </g>
      ))}
      <g
        transform={`translate(0 ${-p.atem * 4}) rotate(${p.koerperNeigung} 0 -330)`}
      >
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
        {seiten.map((s) => (
          <Arm
            key={s}
            seite={s}
            schulter={s === 1 ? p.armLinksSchulter : p.armRechtsSchulter}
            ellbogen={s === 1 ? p.armLinksEllbogen : p.armRechtsEllbogen}
            farbe={shirt}
            haut={skin}
            kurzarm={65}
            masse={{ x: 85, y: -536, dicke: 56, oberarm: 130, unterarm: 115 }}
          />
        ))}
        <g
          transform={`translate(0 ${sitzend && !aufrecht ? -636 : -676}) rotate(${p.kopfNeigung} 0 90) scale(.74)`}
        >
          <ErijonKopf nacht={nacht} pose={p} aufgerissen={aufgerissen} />
        </g>
      </g>
    </g>
  );
}
