import {
  AbsoluteFill,
  Audio,
  Sequence,
  staticFile,
  useCurrentFrame,
  interpolate,
  Easing,
} from "remotion";
import { Labor } from "./sets/labor/Labor";
import { dialog, einsatz, sturz } from "./Regie";

const move = (f: number, a: number, b: number) =>
  interpolate(f, [a, b], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
    easing: Easing.inOut(Easing.quad),
  });
function Boot() {
  const f = useCurrentFrame();
  const status = "INITIALIZING".slice(0, Math.floor(f / 1.35));
  const titel = "PROTOTYPE V-1".slice(
    0,
    Math.max(0, Math.floor((f - 17) / 1.62)),
  );
  const punkte = "...".slice(0, Math.max(0, Math.floor((f - 39) / 6)));
  const balken = Math.floor(60 * move(f, 2, 68));
  const mint = "#89ffca";
  return (
    <AbsoluteFill style={{ background: "#031417" }}>
      <svg
        width="1920"
        height="1080"
        fontFamily="Consolas,monospace"
        fill={mint}
      >
        <defs>
          <pattern
            id="zeilen"
            width="6"
            height="6"
            patternUnits="userSpaceOnUse"
          >
            <path stroke="#64ffd2" opacity=".048" d="M0 1H6" />
          </pattern>
        </defs>
        <path d="M0 0H1070L100 1080H0Z" fill="#204243" opacity=".17" />
        <path d="M1110 0H1185L215 1080H140Z" fill="#204243" opacity=".15" />
        <g transform="translate(270 392)">
          <g transform="translate(0 -14)">
            {Array.from({ length: 60 }, (_, i) => (
              <rect
                key={i}
                x={i * 23}
                width="16"
                y={i % 5 === 0 ? -14 : -7}
                height={i % 5 === 0 ? 19 : 12}
                fill={i < balken ? mint : "#20534c"}
              />
            ))}
          </g>
          <text y="69" fontSize="45" letterSpacing="9" opacity=".86">
            {status}
          </text>
          <text x="1374" textAnchor="end" y="69" fontSize="44">
            {String(Math.floor(100 * move(f, 2, 68))).padStart(2, "0")}%
          </text>
          <text
            x="-9"
            y="246"
            fontSize="151"
            fontWeight="bold"
            letterSpacing="1.5"
          >
            {titel}
            {punkte}
          </text>
          <path d="M0 316H1375" stroke="#286057" strokeWidth="2" />
          <rect
            x={Math.min(1364, 84.5 * (titel.length + punkte.length))}
            y="265"
            width="51"
            height="8"
            opacity={f % 20 < 13 ? 1 : 0}
          />
        </g>
        <rect width="1920" height="1080" fill="url(#zeilen)" />
      </svg>
    </AbsoluteFill>
  );
}
// Zwischen Boot und subjektiver Sicht: das erste Öffnen der Augen.
function Erwachen({ f }: { f: number }) {
  const offen =
    move(f, 4, 10) - 0.87 * move(f, 14, 17) + 0.76 * move(f, 18, 24);
  return (
    <AbsoluteFill style={{ opacity: move(f, 0, 4) }}>
      <Labor
        tageslicht
        kamera={{ x: 939, y: 398, k: 16.5 }}
        figuren={{
          vance: { aus: true },
          assistant: { aus: true },
          victor: { aus: true },
          v1: {
            pose: {
              augenOffen: offen * 1.26,
              kopfNeigung: -4 + move(f, 7, 23) * 3,
              koerperNeigung: -3,
              blickX: -0.31 + 0.8 * move(f, 10, 13) - 0.55 * move(f, 21, 24),
              blickY: 0.52 - 0.64 * move(f, 7, 12),
              brauenHoehe: 0.87 * move(f, 3, 11) - 0.53 * move(f, 14, 19),
              mundOffen: 0.2 * move(f, 6, 16),
              mundBreite: 0.76,
            },
          },
        }}
      />
    </AbsoluteFill>
  );
}
function Blick() {
  const f = useCurrentFrame();
  const glitch = [27, 28, 34, 35].includes(f);
  if (f < 27) return <Erwachen f={f} />;
  return (
    <AbsoluteFill style={{ background: "black" }}>
      <AbsoluteFill
        style={{
          opacity: move(f, 29, 49),
          filter: "blur(" + 4 + 19 * (1 - move(f, 42, 69)) + "px)",
        }}
      >
        <Labor
          tageslicht
          szene="leer"
          stuhl={false}
          kamera={{ x: 960, y: 320, k: 1.75 }}
        />
        <AbsoluteFill
          style={{ background: "#fff", opacity: 1 - 0.84 * move(f, 40, 72) }}
        />
      </AbsoluteFill>
      {glitch && (
        <AbsoluteFill
          style={{
            background: "repeating-linear-gradient(#20323d 0 3px,#111 3px 8px)",
          }}
        >
          {[0, 1, 2].map((i) => (
            <div
              key={i}
              style={{
                position: "absolute",
                top: (f * 111 + i * 283) % 1000,
                width: "100%",
                height: 12 + i * 9,
                background: ["cyan", "#ff5888", "white"][i],
              }}
            />
          ))}
        </AbsoluteFill>
      )}
      <svg width="1920" height="1080" style={{ position: "absolute" }}>
        <defs>
          <filter id="handlicht" colorInterpolationFilters="sRGB">
            <feOffset in="SourceAlpha" dx="6" dy="4" result="maske" />
            <feComposite
              in="SourceAlpha"
              in2="maske"
              operator="out"
              result="rand"
            />
            <feFlood floodColor="#ffe4ab" />
            <feComposite in2="rand" operator="in" result="saum" />
            <feMerge>
              <feMergeNode in="SourceGraphic" />
              <feMergeNode in="saum" />
            </feMerge>
          </filter>
        </defs>
        <Hand seite={-1} />
        <Hand seite={1} />
      </svg>
    </AbsoluteFill>
  );
}
function Sturz() {
  const f = useCurrentFrame();
  const regie = sturz(f);
  if (f < 17) {
    regie.kamera = { x: 954, y: 447, k: 3.53 };
    regie.figuren = {
      v1: regie.figuren?.v1,
      assistant: { aus: true },
      victor: { aus: true },
      vance: { aus: true },
    };
  }
  return <Labor tageslicht {...regie} />;
}
function Dialog({ i, ton }: { i: number; ton: boolean }) {
  return (
    <>
      <Labor tageslicht {...dialog(i, useCurrentFrame())} />
      {ton && (
        <Sequence from={einsatz}>
          <Audio src={staticFile("robot/S1-0" + (5 + i) + ".wav")} />
        </Sequence>
      )}
    </>
  );
}
export function Testlabor() {
  return <Probe ton />;
}
export function Probe({ ton = false }: { ton?: boolean }) {
  const cuts = [0, 72, 192, 264, 384, 528, 696];
  return (
    <AbsoluteFill style={{ background: "#10191c" }}>
      {ton && <Audio src={staticFile("robot/labor.wav")} />}
      {[
        <Boot />,
        <Blick />,
        <Sturz />,
        <Dialog ton={ton} i={0} />,
        <Dialog ton={ton} i={1} />,
        <Dialog ton={ton} i={2} />,
      ].map((shot, i) => (
        <Sequence
          key={i}
          name={"1." + String(i + 6).padStart(2, "0")}
          from={cuts[i]}
          durationInFrames={cuts[i + 1] - cuts[i]}
        >
          {shot}
        </Sequence>
      ))}
    </AbsoluteFill>
  );
}

// V-1 betrachtet erst die linke Hand. Die Handgelenke drehen später als
// die Unterarme, danach strecken sich die Finger einzeln.
function Hand({ seite }: { seite: -1 | 1 }) {
  const f = useCurrentFrame() - (seite === 1 ? 8 : 0);
  const anheben = move(f, 41, 85),
    senken = move(f, 87, 111);
  const drehen = move(f, 63, 97);
  const x = 960 + seite * (519 - 184 * anheben + 39 * senken);
  const y = 1550 - 874 * anheben + 43 * senken + (seite === 1 ? 22 : 0);
  const haut = "#e9ac86",
    schatten = "#c87c60";
  const finger = [
    { x: -98, y: -88, l: 155, b: 48, grad: -19 },
    { x: -40, y: -118, l: 203, b: 54, grad: -7 },
    { x: 23, y: -125, l: 225, b: 57, grad: 5 },
    { x: 85, y: -109, l: 201, b: 56, grad: 17 },
  ];
  return (
    <g
      filter="url(#handlicht)"
      transform={`translate(${x} ${y}) scale(${-seite} 1)`}
      fill={haut}
    >
      <g transform={`rotate(${-14 + 24 * anheben} 0 124)`}>
        <path d="M-89 95Q-102 279 -156 569H147Q99 308 83 92Z" />
        <path
          fill={schatten}
          d="M-89 95Q-102 279 -156 569H-116Q-88 306 -67 120Z"
        />
      </g>
      <g transform={`rotate(${-19 + 29 * drehen - 6 * senken} 0 114)`}>
        <path d="M-89 136Q-144 36 -123 -96Q-95 -146 91 -132Q121 -130 116 -66L131 21Q129 84 80 136Z" />
        <path
          fill={schatten}
          d="M-125 -76Q-122 53 -66 122L-90 136Q-146 36 -125 -76"
        />
        {finger.map(({ x, y, l, b, grad }, i) => {
          const strecken = move(f, 60 + 4 * i, 84 + 4 * i);
          const beugen =
            (1 - strecken) * (0.52 - i * 0.08) +
            0.23 *
              (move(f, 91 + i * 3, 98 + i * 3) -
                move(f, 102 + i * 3, 114 + i * 3));
          const laenge = l * (1 - 0.67 * beugen);
          const winkel = grad * (0.25 + 0.8 * strecken) - 5 * beugen;
          return (
            <g key={i} transform={`translate(${x} ${y}) rotate(${winkel})`}>
              <path
                d={`M${-b * 0.53} 26L${-b * 0.44} ${-laenge + b * 0.44}Q${-b * 0.44} ${-laenge} 0 ${-laenge}Q${b * 0.44} ${-laenge} ${b * 0.44} ${-laenge + b * 0.44}L${b * 0.53} 26Z`}
              />
              <g
                transform={`translate(0 ${-laenge * 0.39})`}
                fill={schatten}
                opacity={0.55 + beugen * 0.55}
              >
                <path d="M-18 0Q-1 6 17 -2Q1 2 -18 0" />
                <path d="M-14 -7Q-2 -3 10 -7Q-1 -5 -14 -7" />
              </g>
              <path
                transform={`translate(0 ${-laenge * 0.69})`}
                fill={schatten}
                opacity={0.45 + beugen}
                d="M-14 0Q1 5 15 -2Q-1 1 -14 0"
              />
            </g>
          );
        })}
        <g
          transform={`rotate(${-18 + 27 * move(f, 64, 92) - 6 * senken} 76 63)`}
        >
          <path d="M50 110Q65 27 109 -6L149 -51Q159 -69 169 -90C187 -121 222 -103 217 -76Q215 -53 203 -27L160 44Q122 113 50 110" />
          <path fill={schatten} d="M146 -35Q172 -36 188 -17Q163 -32 146 -35" />
        </g>
        <path
          fill={schatten}
          opacity=".78"
          d="M114 -10Q35 8 26 98Q45 21 114 -10M-104 -57Q-36 -14 54 -38Q-20 -26 -104 -57M-59 105Q-24 110 10 101Q-16 114 -59 105"
        />
      </g>
    </g>
  );
}
