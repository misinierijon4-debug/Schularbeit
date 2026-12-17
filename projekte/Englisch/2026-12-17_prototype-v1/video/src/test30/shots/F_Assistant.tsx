// 1.10 · HALBNAH · der Assistant am Laptop (cut option):
// „Motor sync at four percent. That's... technically progress.“
import { Audio } from "@remotion/media";
import { Sequence, staticFile, useCurrentFrame } from "remotion";
import { lewisMimik } from "../../figuren/Lewis";
import { Labor } from "../../sets/labor/Labor";
import { v1Unten } from "../anschluss";
import { blinzeln, sprechen, weich } from "../hilfen";
import { stimmen } from "../stimmen";
import { F } from "../takte";

// Laptopanzeige (170 × 99 Einheiten): Motorsynchronisation bei 4 %
const MotorSync = ({ blink }: { blink: boolean }) => (
  <>
    <text x="7" y="32" fill="#76ffcf" fontFamily="'JetBrains Mono',Consolas,monospace" fontSize="10" fontWeight="bold">
      MOTOR SYNC
    </text>
    <text x="7" y="64" fill={blink ? "#ffac51" : "#76ffcf"} fontFamily="'JetBrains Mono',Consolas,monospace" fontSize="26" fontWeight="bold">
      4%
    </text>
    <rect x="7" y="74" width="155" height="8" fill="#195c60" />
    <rect x="7" y="74" width="6" height="8" fill="#ffac51" />
  </>
);

export const ShotF = () => {
  const f = useCurrentFrame();
  const z = F.zeile;
  // Auf „That's…“ schaut er vom Laptop hoch zu Victor, dann ein verlegenes Lächeln
  const hoch = weich(f, [z + 52, z + 60], [0, 1]);
  const verlegen = weich(f, [z + 72, z + 84], [0, 1]);
  const assistant = {
    ...lewisMimik.neutral,
    brauenHoehe: 0.1 + hoch * 0.5,
    brauenWinkel: hoch * 0.45,
    mundKurve: 0.06 + verlegen * 0.45,
    ...sprechen("S1-06", f - z, 0.7),
    augenOffen: blinzeln(f, [z + 48, F.dauer - 8]),
    blickX: -0.95,
    blickY: 0.95 - hoch * 0.95,
    kopfNeigung: -7 + hoch * 3,
    armLinksSchulter: 12,
    armLinksEllbogen: -58 + Math.sin(f * 1.6) * 5 * (1 - hoch),
    armRechtsSchulter: 7,
    armRechtsEllbogen: -56 + Math.sin(f * 1.2 + 1) * 5 * (1 - hoch),
  };
  return (
    <>
      <Labor
        display={<MotorSync blink={Math.floor(f / 10) % 2 === 0} />}
        kamera={{ x: 1490, y: 405, k: 2.25 }}
        // Victor bleibt für diese Halbnahe außerhalb des Bildes (steht links vom Ausschnitt)
        figuren={{ assistant: { pose: assistant }, victor: { aus: true }, v1: v1Unten(f) }}
      />
      <Sequence from={z} layout="none" name="S1-06 Assistant">
        <Audio src={staticFile(stimmen["S1-06"].datei)} />
      </Sequence>
    </>
  );
};
