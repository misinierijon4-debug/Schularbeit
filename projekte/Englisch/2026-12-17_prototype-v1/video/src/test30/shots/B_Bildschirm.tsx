// 1.06 · INSERT · Laptopbildschirm, bildfüllend · Bildschirmgrafik 1 (zugleich Filmtitel)
// „INITIALIZING PROTOTYPE V-1...“ tippt sich selbst ein, dann der Startklang und Stille.
import { Audio } from "@remotion/media";
import { AbsoluteFill, Sequence, staticFile, useCurrentFrame } from "remotion";
import { weich } from "../hilfen";
import { B } from "../takte";

const MINT = "#76ffcf";
const MINT_DUNKEL = "#3aa58e";
const MONO = "'JetBrains Mono', Consolas, 'DejaVu Sans Mono', monospace";

// Die drei Statuszeilen greifen S1-03 auf (neural architecture locked in, motor cortex primed, zero latency)
const LOG = [
  "> neural_architecture ...... LOCKED",
  "> motor_cortex ............. PRIMED",
  "> latency .................. 0.00 ms",
];
const ZEILE1 = "INITIALIZING";
const ZEILE2 = "PROTOTYPE V-1";

// Zeitplan in Bildern (relativ zum Shot)
const LOG_START = [3, 7, 11];
const Z1_START = 15; // 1 Zeichen pro Bild
const Z2_START = Z1_START + ZEILE1.length + 2; // 1,5 Bilder pro Zeichen
const Z2_ENDE = Z2_START + Math.ceil(ZEILE2.length * 1.5);
const PUNKTE = [Z2_ENDE + 3, Z2_ENDE + 7, Z2_ENDE + 11];

export const tickBilder = [
  ...LOG_START,
  ...Array.from({ length: ZEILE1.length }, (_, i) => Z1_START + i),
  ...Array.from({ length: ZEILE2.length }, (_, i) => Z2_START + Math.floor(i * 1.5)),
  ...PUNKTE,
];

export const ShotB = () => {
  const f = useCurrentFrame();
  const z1 = ZEILE1.slice(0, Math.max(0, f - Z1_START + 1));
  const z2 = ZEILE2.slice(0, Math.max(0, Math.floor((f - Z2_START) / 1.5) + 1));
  const punkte = ".".repeat(PUNKTE.filter((p) => f >= p).length);
  const fortschritt = weich(f, [Z1_START, B.chime], [0, 1], (t) => t);
  const cursorAn = f < B.chime ? true : Math.floor((f - B.chime) / 9) % 2 === 0;
  // Beim Startklang leuchtet der Titel kurz auf
  const aufleuchten = weich(f, [B.chime, B.chime + 2], [0, 1]) - weich(f, [B.chime + 3, B.chime + 12], [0, 1]);

  return (
    <AbsoluteFill style={{ backgroundColor: "#070e1e" }}>
      {/* Bildschirmfläche im Laptoprahmen */}
      <AbsoluteFill
        style={{
          inset: 26,
          borderRadius: 18,
          backgroundColor: "#03171b",
          overflow: "hidden",
          fontFamily: MONO,
        }}
      >
        <div
          style={{
            height: 64,
            backgroundColor: "#0b2c31",
            display: "flex",
            alignItems: "center",
            gap: 14,
            paddingLeft: 30,
          }}
        >
          {[0, 1, 2].map((i) => (
            <div key={i} style={{ width: 16, height: 16, borderRadius: 8, backgroundColor: "#66d4bc" }} />
          ))}
          <div style={{ marginLeft: 24, color: MINT_DUNKEL, fontSize: 26, letterSpacing: 2 }}>
            lab-terminal — v1_boot
          </div>
        </div>

        <div style={{ position: "absolute", left: 120, top: 200, fontSize: 34, lineHeight: "54px" }}>
          {LOG.map((zeile, i) =>
            f >= LOG_START[i] ? (
              <div key={zeile} style={{ color: MINT_DUNKEL, whiteSpace: "pre" }}>
                {zeile}
              </div>
            ) : null,
          )}
        </div>

        <div style={{ position: "absolute", left: 120, top: 470, color: MINT }}>
          <div style={{ fontSize: 64, fontWeight: 700, letterSpacing: 8, height: 84 }}>
            {f >= Z1_START ? "> " + z1 : ""}
          </div>
          <div
            style={{
              fontSize: 148,
              fontWeight: 800,
              letterSpacing: 2,
              height: 200,
              whiteSpace: "pre",
              color: aufleuchten > 0 ? `color-mix(in srgb, ${MINT}, white ${aufleuchten * 80}%)` : MINT,
            }}
          >
            {z2}
            {punkte}
            <span
              style={{
                display: "inline-block",
                width: 74,
                height: 128,
                marginLeft: 10,
                verticalAlign: "-8px",
                backgroundColor: cursorAn ? MINT : "transparent",
              }}
            />
          </div>
        </div>

        {/* Ladebalken */}
        <div style={{ position: "absolute", left: 120, top: 840, width: 1300, height: 30, backgroundColor: "#0e4246" }}>
          <div style={{ width: 1300 * fortschritt, height: 30, backgroundColor: "#65edcf" }} />
        </div>
        <div style={{ position: "absolute", left: 1450, top: 828, fontSize: 44, color: MINT, fontWeight: 700 }}>
          {Math.round(fortschritt * 100)}%
        </div>
      </AbsoluteFill>
      {/* Kamerapunkt im Rahmen */}
      <div style={{ position: "absolute", left: 955, top: 9, width: 10, height: 10, borderRadius: 5, backgroundColor: "#2a3a52" }} />

      {tickBilder.map((t, i) => (
        <Sequence key={i} from={t} durationInFrames={3} layout="none" name="Zeichen-Tick">
          <Audio src={staticFile("sfx/zeichen_tick.wav")} volume={0.32} />
        </Sequence>
      ))}
      <Sequence from={B.chime} layout="none" name="Startklang">
        <Audio src={staticFile("sfx/boot_chime.wav")} volume={0.85} />
      </Sequence>
    </AbsoluteFill>
  );
};
