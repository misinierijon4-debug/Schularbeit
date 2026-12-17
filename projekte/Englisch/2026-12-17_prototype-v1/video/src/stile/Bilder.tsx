import { Ben, blazerReversGesteArme } from "../figuren/Ben";
import { Lewis } from "../figuren/Lewis";
import { DucFigur } from "../figuren/stilB/duc";
import { interpolate, useCurrentFrame } from "remotion";
import { mimik } from "../figuren/typen";
import { A } from "./A";
import { ErijonKopf as B, haut } from "../figuren/stilB/erijon";
import { C } from "./C";

const heads = { A, B, C };
type Stil = keyof typeof heads;
const ink = "#0b1020",
  cyan = "#00dfed";
const sides = [-1, 1];
function Farben() {
  return (
    <defs>
      <pattern
        id="dots"
        width="5"
        height="5"
        patternUnits="userSpaceOnUse"
        patternTransform="rotate(32)"
      >
        <circle cx="2" cy="2" r="1.2" fill="#100b20" opacity=".58" />
      </pattern>
      <linearGradient id="wand" x2="0" y2="1">
        <stop stopColor="#bfced8" />
        <stop offset=".54" stopColor="#fff" />
        <stop offset="1" stopColor="#d2e0e9" />
      </linearGradient>
      <linearGradient id="stoff">
        <stop stopColor="#879eb4" />
        <stop offset=".47" stopColor="#f4f8fc" />
        <stop offset="1" stopColor="#9bafbf" />
      </linearGradient>
      <linearGradient id="anzug">
        <stop stopColor="#142135" />
        <stop offset=".55" stopColor="#40536a" />
        <stop offset="1" stopColor="#172232" />
      </linearGradient>
      {["#62fff3", "#ffa84e"].map((c, i) => (
        <radialGradient id={i ? "warm" : "led"} key={c}>
          <stop stopColor={c} />
          <stop offset="1" stopColor={c} stopOpacity="0" />
        </radialGradient>
      ))}
    </defs>
  );
}
function Hals({ s, n = false }: { s: Stil; n?: boolean }) {
  return (
    <g stroke={s === "C" ? ink : "none"} strokeWidth="5">
      <path
        fill={
          n
            ? "#11213a"
            : s === "A"
              ? "url(#stoff)"
              : s === "B"
                ? "#fffcdf"
                : "#ffefd2"
        }
        d="M-167 214L-144 151Q-140 139 -114 133L-38 114H38L114 133Q140 139 144 151L167 214Z"
      />
      <path
        fill={
          n
            ? "#19374c"
            : s === "A"
              ? "#cc9074"
              : s === "B"
                ? haut
                : "#b04941"
        }
        d="M-33 47L-43 117Q0 148 43 117L33 47Z"
      />
      <path
        fill={n ? "#08122a" : s === "C" ? ink : "#38163155"}
        stroke="none"
        d="M-34 61L35 53L38 85L-14 119L-38 94Z"
      />
      <path
        fill="none"
        stroke={n ? "#31546e" : s === "C" ? ink : "#849dac"}
        strokeWidth="4"
        d="M-47 117Q0 155 47 117"
      />
    </g>
  );
}
function Blatt({ s }: { s: Stil }) {
  const Kopf = heads[s];
  return (
    <g>
      <rect
        width="1920"
        height="1080"
        fill={s === "A" ? "#dce7ec" : s === "B" ? "#54d4d1" : "#ffbd50"}
      />
      {sides.map((i) => (
        <g
          key={i}
          transform={"translate(" + (960 + 470 * i) + " 515) scale(2.94)"}
        >
          <Hals s={s} />
          <Kopf
            pose={
              i < 0
                ? {}
                : { ...mimik.kalt, brauenWinkel: -0.51, augenOffen: 0.68 }
            }
          />
        </g>
      ))}
    </g>
  );
}
function Nacht({ s }: { s: Stil }) {
  const Kopf = heads[s],
    b = s === "B",
    c = s === "C";
  return (
    <g>
      <rect width="1920" height="1080" fill={b ? "#101b38" : "#060914"} />
      {!b && (
        <ellipse
          cx="1530"
          cy="340"
          rx="652"
          ry="650"
          fill="url(#warm)"
          opacity=".37"
        />
      )}
      <path
        d="M1840 970L1870 456L1570 118L1484 191"
        fill="none"
        stroke="#344153"
        strokeWidth="35"
      />
      <path
        fill={b ? "#5c3940" : "#ff963326"}
        d="M1317 242L815 988H1750L1565 326Z"
      />
      <g transform="translate(1440 280) rotate(19)">
        <path fill="#19243a" d="M-139 0L-76 -117H76L139 0Z" />
        <ellipse rx="139" ry="19" fill="#ffda88" />
      </g>
      <g transform="translate(755 559) rotate(7) scale(3.43)">
        <Hals s={s} n />
        <Kopf
          nacht
          pose={{
            ...mimik.staunen,
            brauenWinkel: 0.78,
            brauenHoehe: 0.7,
            blickX: 0.58,
            blickY: 0.65,
            mundOffen: 0.23,
          }}
        />
        {!b && (
          <ellipse
            cx="38"
            cy="80"
            rx="85"
            ry="87"
            fill="url(#led)"
            opacity={c ? 0.28 : 0.65}
          />
        )}
        <path
          fill={b ? "#ffac51" : "#ffbf6a"}
          opacity={b ? 0 : 1} d="M76 28L74 7L81 -4L80 12ZM81 -59Q86 -103 48 -128Q96 -108 81 -59Z"
        />
      </g>
      <path
        fill="#0c1b2d"
        stroke="#387181"
        strokeWidth="6"
        d="M-10 812L390 890L480 1090H-10Z"
      />
      <path
        d="M-10 812L390 890L480 1090"
        stroke="#59ffec"
        strokeWidth="9"
        fill="none"
      />
      <path fill="#112639" d="M1120 909L1345 838H1800L1920 930V1080H1120Z" />
      <path fill="#080e1e" d="M1120 909L1920 930V1080H1120Z" />
      <text x="1460" y="1050" fill="#96b9c9" fontSize="86">
        V-2
      </text>
      {!b && (
        <circle cx="1240" cy="974" r="245" fill="url(#led)" opacity=".55" />
      )}
      <circle cx="1240" cy="974" r="29" fill="#33fbea" />
      <circle cx="1240" cy="974" r="15" fill="#edfff8" />
    </g>
  );
}
function Labor({ s, f = 0, vance }: { s: Stil; f?: number; vance?: React.ReactNode }) {
  const Kopf = heads[s],
    b = s === "B",
    c = s === "C",
    w = c ? 7 : b ? 0 : 2,
    steel = b ? "#176580" : "#506882",
    pale = b ? "#aeebea" : "#d7e5ed",
    skin = b ? haut : c ? "#ffce98" : "#e0b093",
    shirt = b ? "#fffbdc" : c ? "#fff1d2" : "url(#stoff)";
  const tween = (t: number[], v: number[]) =>
    interpolate(f, t, v, {
      extrapolateLeft: "clamp",
      extrapolateRight: "clamp",
    });
  const up = tween([12, 16, 20, 25], [0, 1.15, 0.91, 1]),
    fall = tween([31, 43, 51, 58], [0, 0.09, 0.38, 1]),
    arm = tween([13, 19, 29, 47, 59, 68], [0, 62, 33, 125, 179, 164]);
  return (
    <g>
      <rect
        width="1920"
        height="1080"
        fill={b ? "#f7f6df" : c ? "#fff4d9" : "url(#wand)"}
      />
      <path
        d="M0 0L393 111H1527L1920 0M0 760H1920M665 111V760M1255 193V760M0 709H1920"
        stroke={c ? ink : pale}
        strokeWidth={c ? 5 : 7}
        fill="none"
      />
      <path
        d="M500 0H1420L1290 64H630Z"
        fill="white"
        stroke={pale}
        strokeWidth="9"
      />
      <rect y="743" width="1920" height="337" fill={pale} />
      {[-2, -1, 0, 1, 2].map((i) => (
        <path
          key={i}
          d={`M${960 + i * 307} 744l${i * 211} 336`}
          stroke={c ? ink : "#fff"}
          strokeWidth="3"
        />
      ))}
      <path
        d="M0 868H1920M0 1030H1920"
        stroke={c ? ink : "#fff"}
        strokeWidth="3"
      />
      <g stroke={c ? ink : steel} strokeWidth={w}>
        <rect x="54" y="115" width="291" height="629" fill={steel} />
        <rect x="71" y="135" width="257" height="608" fill={pale} />
        <rect
          x="101"
          y="175"
          width="197"
          height="187"
          fill={b ? "#32b6c8" : "#87b6c6"}
        />
        <path
          d="M110 336L205 183H253L156 336Z"
          fill="#ffffff64"
          stroke="none"
        />
        <rect x="257" y="469" width="55" height="17" fill={steel} />
        <rect x="358" y="415" width="39" height="72" fill={ink} />
        <path d="M366 434h23" stroke={cyan} strokeWidth="8" />
        <path d="M695 180H1225" stroke={cyan} strokeWidth="9" />
        {[480, 960, 1270, 1640].map((x) => (
          <ellipse
            key={x}
            cx={x}
            cy={x === 960 ? 965 : 937}
            rx={x === 960 ? 226 : 152}
            ry="30"
            fill={c ? ink : "#57759448"}
            stroke="none"
          />
        ))}
        {c && (
          <path
            d="M0 743H1920V802H0ZM71 135H328L71 650Z"
            fill="url(#dots)"
            stroke="none"
          />
        )}
      </g>
      {vance ?? <g transform="translate(477 932) scale(.92)">
        <DucFigur outfit="vance" pose={{armLinksSchulter: 12, armLinksEllbogen: -118}} />
      </g>}
      <g transform="translate(1286 932) scale(.71)">
        <svg x="-255" y="-1055" width="510" height="1080">
          <Ben pose={blazerReversGesteArme} />
        </svg>
      </g>
      <g transform="translate(1600 944) scale(.68)">
        <svg x="-245" y="-1050" width="490" height="1075">
          <Lewis rolle="assistant" />
        </svg>
      </g>
      <g stroke={ink} strokeWidth={w}>
        <path d="M1420 945V620H1875V945H1846V674H1450V945Z" fill={steel} />
        <rect
          x="1396"
          y="613"
          width="513"
          height="41"
          fill={b ? "#1296a6" : "#91aaba"}
        />
        <path
          d="M1794 604H1890M1850 601L1882 407L1807 349"
          fill="none"
          stroke={ink}
          strokeWidth="16"
        />
        <path d="M1722 414L1776 337L1826 350L1830 414Z" fill={steel} />
        <rect x="1730" y="411" width="93" height="9" fill="#fff3ac" />
        <path d="M1433 505H1621L1643 601H1667V613H1454Z" fill={ink} />
        <path d="M1517 553h36" stroke={cyan} strokeWidth="8" />
        <rect x="1688" y="547" width="126" height="65" rx="7" fill={ink} />
        <circle cx="1788" cy="577" r="9" fill={cyan} stroke="none" />
        <text x="1700" y="590" fontSize="33" fill="white" stroke="none">
          V-2
        </text>
        <g transform="translate(960 0)">
          <rect
            x="-134"
            y="316"
            width="268"
            height="421"
            rx="54"
            fill={steel}
          />
          <rect x="-111" y="337" width="222" height="325" rx="34" fill={ink} />
          <path
            d="M-25 712H25V903L146 928V946H-146V928L-25 903Z"
            fill={steel}
          />
          <rect x="-150" y="683" width="300" height="57" rx="18" fill={ink} />
          <g
            transform={`translate(${-121 * fall} ${409 - 49 * up + 621 * fall}) rotate(${-6 + 6 * up - 19 * fall})`}
          >
            {sides.map((i) => (
              <g key={i} transform={"scale(" + i + " 1)"}>
                <path
                  d="M0 234L79 241Q142 257 118 352L101 532H38L34 339L0 315Z"
                  fill="#343f54"
                />
                <path
                  d="M36 512H104L138 550Q144 571 121 571H32Z"
                  fill="#fff7df"
                />
              </g>
            ))}
            <path
              d="M-100 285L-106 108L-40 83H40L106 108L100 285Z"
              fill={shirt}
            />
            <path d="M-35 20H35V91Q0 119 -35 91Z" fill={skin} />
            <text x="2" y="177" fill={ink} stroke="none" fontSize="32">
              V-1
            </text>
            {sides.map((i) => (
              <g
                key={i}
                transform={`translate(${i * 95} 139) rotate(${i === 1 ? -arm : arm * 0.34})`}
              >
                <rect
                  x="-21"
                  y="10"
                  width="42"
                  height="206"
                  rx="21"
                  fill={skin}
                />
                <ellipse cy="220" rx="23" ry="33" fill={skin} />
                <path
                  d="M-31 45V-10Q-30 -48 0 -43Q32 -42 32 -9V45Z"
                  fill={shirt}
                />
              </g>
            ))}
            <g
              stroke="none"
              transform={`translate(0 ${37 - 58 * up}) rotate(${-16 + 17 * up + 12 * fall}) scale(.83 ${0.68 + 0.15 * up})`}
            >
              <Kopf
                pose={{
                  ...mimik.staunen,
                  augenOffen: up * 1.1,
                  mundOffen: up * 0.63,
                  brauenHoehe: up,
                }}
              />
            </g>
          </g>
        </g>
      </g>
    </g>
  );
}
export function Bild({ s, motiv }: { s: Stil; motiv: string }) {
  const f = useCurrentFrame();
  return (
    <svg width="1920" height="1080" fontFamily="Arial" fontWeight="bold">
      <Farben />
      {motiv === "Kopf" ? (
        <Blatt s={s} />
      ) : motiv === "Nacht" ? (
        <Nacht s={s} />
      ) : (
        <Labor s={s} f={f} />
      )}
    </svg>
  );
}
export function Vergleich() {
  return (
    <svg width="1920" height="1080" fontFamily="Arial" fontWeight="bold">
      <Farben />
      <rect width="1920" height="1080" fill="#101625" />
      <text x="40" y="65" fill="#adbed0" fontSize="27" letterSpacing="5">
        PROTOTYPE V-1 / STILVERGLEICH
      </text>
      {(["A", "B", "C"] as const).map((s, i) => (
        <g key={s} transform={"translate(" + (32 + i * 624) + " 0)"}>
          <text
            y="161"
            fill={["#dce7ec", "#54d4d1", "#ffbd50"][i]}
            fontSize="78"
          >
            {s}
          </text>
          <text x="84" y="154" fill="#fff" fontSize="43">
            {["Weiche Konturen", "Flächengrafik", "Tusche & Raster"][i]}
          </text>
          <svg y="198" width="608" height="342" viewBox="0 0 1920 1080">
            <Labor s={s} />
          </svg>
          <svg y="553" width="608" height="342" viewBox="0 0 1920 1080">
            <Blatt s={s} />
          </svg>
          <svg y="908" width="608" height="144" viewBox="0 348 1920 455">
            <Nacht s={s} />
          </svg>
        </g>
      ))}
    </svg>
  );
}

/** Laborbild mit einer fertigen Figur anstelle des Vance-Platzhalters (Figurenprüfung) */
export function LaborMitVance({ s, vance }: { s: Stil; vance: React.ReactNode }) {
  return (
    <svg width="1920" height="1080" fontFamily="Arial" fontWeight="bold">
      <Farben />
      <Labor s={s} vance={vance} />
    </svg>
  );
}
