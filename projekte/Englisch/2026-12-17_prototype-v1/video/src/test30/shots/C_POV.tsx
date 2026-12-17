// 1.07 · POV V-1 · Schwarz, zwei kurze Glitches, unscharfes weißes Licht blendet auf,
// V-1s eigene Hände heben sich ins Bild, die Finger bewegen sich langsam (Staunen).
import { Audio } from "@remotion/media";
import { AbsoluteFill, Easing, Sequence, staticFile, useCurrentFrame } from "remotion";
import { Hand } from "../Haende";
import { weich, zufall } from "../hilfen";
import { C } from "../takte";

// Was V-1 unscharf vor sich sieht: Labor im Gegenlicht und drei Menschen, die ihn anstarren
const Unscharf = () => (
  <svg width="1920" height="1080" viewBox="0 0 1920 1080">
    <rect width="1920" height="1080" fill="#edf6f2" />
    <path d="M0 0H1920V150H0Z" fill="#cee7e7" />
    <path d="M330 18H760L700 120H380Z M1160 18H1590L1540 120H1220Z" fill="#ffffff" />
    <path d="M0 700H1920V1080H0Z" fill="#b4dfe2" />
    <rect x="80" y="180" width="300" height="540" fill="#91bdc7" />
    <rect x="1500" y="230" width="380" height="300" fill="#79bdc9" />
    {/* Vance links, Victor nah in der Mitte, Assistant rechts hinter dem Tisch */}
    <g transform="translate(470 330)">
      <rect x="-95" y="110" width="190" height="460" rx="60" fill="#362758" />
      <circle r="78" fill="#e59c66" />
      <path d="M-92 -10Q-100 -110 0 -112Q100 -110 92 -10Q60 -60 0 -60Q-60 -60 -92 -10Z" fill="#17181f" />
    </g>
    <g transform="translate(1060 300)">
      <rect x="-170" y="160" width="340" height="700" rx="90" fill="#173a4f" />
      <path d="M-40 160H40L0 300Z" fill="#faf7ee" />
      <circle r="122" fill="#f0b48e" />
      <path d="M-120 -20Q-126 -150 0 -152Q126 -150 120 -20Q80 -90 0 -86Q-80 -90 -120 -20Z" fill="#2c211c" />
    </g>
    <g transform="translate(1610 380)">
      <rect x="-90" y="100" width="180" height="300" rx="56" fill="#9fd8e3" />
      <circle r="70" fill="#f3bca0" />
      <path d="M-74 -10Q-80 -96 0 -96Q80 -96 74 -10Q50 -50 0 -48Q-50 -50 -74 -10Z" fill="#a68f72" />
    </g>
    <rect x="1380" y="560" width="540" height="40" fill="#176580" />
  </svg>
);

// Ein Glitch: farbig versetzte Balken und Zeilenstreifen über Schwarz (flache Formen)
const Glitch = ({ n, staerke }: { n: number; staerke: number }) => (
  <AbsoluteFill>
    {staerke > 0.6 && (
      <AbsoluteFill style={{ opacity: 0.55, translate: `${(zufall(n) - 0.5) * 90}px 0px`, filter: "blur(18px)" }}>
        <Unscharf />
      </AbsoluteFill>
    )}
    <svg width="1920" height="1080">
      {Array.from({ length: 14 }, (_, i) => {
        const y = zufall(n * 31 + i) * 1080;
        const h = 4 + zufall(n * 17 + i) * 46 * staerke;
        const x = zufall(n * 7 + i) * 900 - 200;
        const w = 300 + zufall(n * 3 + i) * 1500;
        const farbe = ["#00dfed", "#ff3d6e", "#ffffff", "#76ffcf"][i % 4];
        return <rect key={i} x={x} y={y} width={w} height={h} fill={farbe} opacity={0.35 + zufall(i + n) * 0.6} />;
      })}
      {Array.from({ length: 90 }, (_, i) => (
        <rect key={`z${i}`} y={i * 12} width="1920" height="4" fill="#000" opacity="0.35" />
      ))}
    </svg>
  </AbsoluteFill>
);

export const ShotC = () => {
  const f = useCurrentFrame();

  // Unscharfes Licht: erst überstrahlt weiß, dann tauchen Formen auf, am Ende etwas schärfer
  const licht = weich(f, [C.licht, C.licht + 12], [0, 1]);
  const ueberstrahlt = weich(f, [C.licht + 8, C.licht + 50], [1, 0.25]);
  const unschaerfe = weich(f, [C.licht, C.dauer], [48, 20]);

  // Hände heben sich ins Bild, Finger bewegen sich langsam und staunend
  const heben = weich(f, [C.haende, C.haende + 34], [1, 0], Easing.out(Easing.cubic));
  const t = f - C.haende;
  const finger = (seite: number) =>
    [0, 1, 2, 3].map((i) => ({
      spreiz: Math.sin(t * 0.07 + i * 0.9 + seite) * 6 * Math.min(1, Math.max(0, t / 20)),
      kruemmung: Math.max(0, Math.sin(t * 0.055 + i * 0.75 + seite * 1.7)) * 0.75 * Math.min(1, Math.max(0, t / 25)),
    }));
  const drehen = Math.sin(t * 0.035) * 4;

  // Lidschlag aus V-1s Sicht
  const lid = weich(f, [126, 129], [0, 1]) - weich(f, [130, 134], [0, 1]);

  return (
    <AbsoluteFill style={{ backgroundColor: "#000" }}>
      <AbsoluteFill style={{ opacity: licht }}>
        <AbsoluteFill style={{ filter: `blur(${unschaerfe}px)`, scale: "1.08" }}>
          <Unscharf />
        </AbsoluteFill>
        <AbsoluteFill style={{ backgroundColor: "#ffffff", opacity: ueberstrahlt }} />
      </AbsoluteFill>

      {f >= C.glitch1 && f < C.glitch1 + 6 && <Glitch n={f} staerke={0.5} />}
      {f >= C.glitch2 && f < C.glitch2 + 5 && <Glitch n={f + 50} staerke={1} />}

      {f >= C.haende && (
        <svg width="1920" height="1080" style={{ position: "absolute" }}>
          <g transform={`translate(0 ${heben * 760})`}>
            <g transform={`translate(1290 560) rotate(${14 + drehen}) scale(1.25)`}>
              <Hand bewegung={finger(0)} daumen={Math.sin(t * 0.05) * 5} />
            </g>
            <g transform={`translate(630 590) scale(-1 1) rotate(${12 - drehen * 0.8}) scale(1.22)`}>
              <Hand bewegung={finger(2.1)} daumen={Math.sin(t * 0.05 + 1) * 5} />
            </g>
          </g>
        </svg>
      )}

      {/* Augenlider beim Blinzeln */}
      {lid > 0 && (
        <svg width="1920" height="1080" style={{ position: "absolute" }}>
          <path d={`M0 0H1920V${lid * 600}Q960 ${lid * 640} 0 ${lid * 600}Z`} fill="#000" />
          <path d={`M0 1080H1920V${1080 - lid * 600}Q960 ${1080 - lid * 640} 0 ${1080 - lid * 600}Z`} fill="#000" />
        </svg>
      )}

      <Sequence from={C.glitch1} layout="none" name="Glitch 1">
        <Audio src={staticFile("sfx/glitch.wav")} volume={0.55} />
      </Sequence>
      <Sequence from={C.glitch2} layout="none" name="Glitch 2">
        <Audio src={staticFile("sfx/glitch.wav")} volume={0.8} />
      </Sequence>
      <Sequence from={C.licht} layout="none" name="Summen">
        <Audio src={staticFile("sfx/summen.wav")} volume={0.7} />
      </Sequence>
    </AbsoluteFill>
  );
};
