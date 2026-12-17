// Kurzer Abspann der Testszene: Hinweis auf Platzhalter-Stimmen (KI) und Tonquellen.
import { AbsoluteFill, useCurrentFrame } from "remotion";
import { weich } from "../hilfen";
import { H } from "../takte";

const ZEILEN = [
  "Placeholder voices: Piper text-to-speech (AI), not the final cast",
  "Sound effects: self-made · Animation: Remotion",
  "Based on the script by Ben, Erijon, Duc, Lewis and Daniel",
];

// Nachweis der Piper-Stimmmodelle (Datensatz und Lizenz laut MODEL_CARD).
const STIMMEN =
  "Voice models: ryan (RyanSpeech, CC BY-NC-SA 4.0) · northern_english_male (OpenSLR 83, CC BY-SA 4.0) · joe (CC0)";

export const ShotH = () => {
  const f = useCurrentFrame();
  const sicht = weich(f, [6, 18], [0, 1]) - weich(f, [H.dauer - 12, H.dauer], [0, 1]);
  return (
    <AbsoluteFill
      style={{
        backgroundColor: "#000",
        color: "#fff",
        fontFamily: "Inter, Arial, sans-serif",
        alignItems: "center",
        justifyContent: "center",
        opacity: sicht,
      }}
    >
      <div style={{ fontSize: 84, fontWeight: 800, letterSpacing: 12 }}>PROTOTYPE V-1</div>
      <div style={{ fontSize: 36, letterSpacing: 5, marginTop: 14, color: "#76ffcf" }}>
        TEST SCENE · SHOTS 1.05–1.11
      </div>
      <div style={{ marginTop: 64, fontSize: 32, lineHeight: "54px", textAlign: "center", color: "#c9d6d8" }}>
        {ZEILEN.map((z) => (
          <div key={z}>{z}</div>
        ))}
      </div>
      <div style={{ marginTop: 28, fontSize: 24, color: "#8fa3a6" }}>{STIMMEN}</div>
    </AbsoluteFill>
  );
};
