// Testszene „Prototype V-1“, ca. 30 Sekunden: Ende von 1.05 und Shots 1.06–1.11 aus drehbuch.md.
// Jeder Shot ist eine eigene <Series.Sequence>; die Längen der Dialog-Shots folgen den Aufnahmen.
// Die Stimmen sind PLATZHALTER (Piper). Neue Aufnahmen: build/platzhalter_stimmen.py bzw.
// später die echten/ElevenLabs-Dateien unter denselben IDs eintragen.
import { Audio } from "@remotion/media";
import { AbsoluteFill, Series, interpolate, staticFile } from "remotion";
import { ShotA } from "./shots/A_Behold";
import { ShotB } from "./shots/B_Bildschirm";
import { ShotC } from "./shots/C_POV";
import { ShotD } from "./shots/D_Rutschen";
import { ShotE } from "./shots/E_Vance";
import { ShotF } from "./shots/F_Assistant";
import { ShotG } from "./shots/G_Victor";
import { ShotH } from "./shots/H_Abspann";
import { A, B, C, D, E, F, G, H, anfang } from "./takte";

// Raumbrummen über die ganze Szene. Drehbuch: nach dem Startklang Stille (1.06), im POV nur
// V-1s eigenes Summen (1.07), nach dem Aufprall totale Stille (1.08), danach leise zurück.
const brummen = (bild: number) => {
  const b = anfang(1) + B.chime + 8;
  const d = anfang(3);
  const aufprall = d + D.aufprall;
  const e = anfang(4);
  const ende = anfang(7);
  if (bild < b) return 0.45;
  if (bild < d) return 0;
  if (bild < aufprall) return 0.45;
  if (bild < e + 10) return 0;
  return interpolate(bild, [e + 10, e + 40, ende - 10, ende], [0, 0.22, 0.22, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
};

export const Testszene = () => (
  <AbsoluteFill style={{ backgroundColor: "#000" }}>
    <Series>
      <Series.Sequence name="1.05 Ende · Behold" durationInFrames={A.dauer}>
        <ShotA />
      </Series.Sequence>
      <Series.Sequence name="1.06 Insert Bildschirm" durationInFrames={B.dauer}>
        <ShotB />
      </Series.Sequence>
      <Series.Sequence name="1.07 POV V-1" durationInFrames={C.dauer}>
        <ShotC />
      </Series.Sequence>
      <Series.Sequence name="1.08 V-1 rutscht" durationInFrames={D.dauer}>
        <ShotD />
      </Series.Sequence>
      <Series.Sequence name="1.09 Vance" durationInFrames={E.dauer}>
        <ShotE />
      </Series.Sequence>
      <Series.Sequence name="1.10 Assistant" durationInFrames={F.dauer}>
        <ShotF />
      </Series.Sequence>
      <Series.Sequence name="1.11 Victor" durationInFrames={G.dauer}>
        <ShotG />
      </Series.Sequence>
      <Series.Sequence name="Abspann Test" durationInFrames={H.dauer}>
        <ShotH />
      </Series.Sequence>
    </Series>
    <Audio name="Raumbrummen" src={staticFile("sfx/raum_brummen.wav")} volume={brummen} />
  </AbsoluteFill>
);
