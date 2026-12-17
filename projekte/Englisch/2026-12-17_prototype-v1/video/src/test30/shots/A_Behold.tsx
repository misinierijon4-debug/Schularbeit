// 1.05 (Ende) · TOTALE wie 1.01 · Victor präsentiert V-1 und gibt das Startsignal.
// Dialog: S1-04 (nur das Ende): „Behold. Prototype V-1. Frictionless perfection.“ – „Hit the switch.“
import { Audio } from "@remotion/media";
import { Sequence, staticFile, useCurrentFrame } from "remotion";
import { benMimik } from "../../figuren/Ben";
import { Labor } from "../../sets/labor/Labor";
import { VICTOR_X, beholdArme } from "../anschluss";
import { blinzeln, sprechen, weich } from "../hilfen";
import { stimmen } from "../stimmen";
import { A } from "../takte";

export const ShotA = () => {
  const f = useCurrentFrame();
  const z1 = A.zeile1,
    z2 = A.zeile2,
    taste = A.taste;

  // Victor: vom Revers-Glätten zur großen Geste Richtung Stuhl, dann zum Assistant
  const behold = weich(f, [z1 - 4, z1 + 9], [0, 1]);
  const zumAssistant = weich(f, [z2 - 3, z2 + 5], [0, 1]);
  const victor = {
    ...benMimik.arrogant,
    ...sprechen("S1-04a", f - z1),
    ...(f >= z2 ? sprechen("S1-04b", f - z2) : {}),
    augenOffen: 0.78 * blinzeln(f, [z1 + 40, z2 + 14]),
    blickX: -0.9 + zumAssistant * 1.85,
    blickY: 0.1,
    kopfNeigung: -4 + zumAssistant * 8,
    koerperNeigung: -3 * behold + zumAssistant * 3,
    // Revers (28/-136) → „Behold“ (Arm hoch zum Stuhl) → zeigt auf den Assistant
    armLinksSchulter: 28 + behold * (beholdArme.armLinksSchulter - 28) - zumAssistant * (beholdArme.armLinksSchulter - 12),
    armLinksEllbogen: -136 + behold * (beholdArme.armLinksEllbogen + 136) + zumAssistant * (-8 - beholdArme.armLinksEllbogen),
    armRechtsSchulter: 28 + behold * (beholdArme.armRechtsSchulter - 28) + zumAssistant * (76 - beholdArme.armRechtsSchulter),
    armRechtsEllbogen: -136 + behold * (beholdArme.armRechtsEllbogen + 136) + zumAssistant * (-10 - beholdArme.armRechtsEllbogen),
  };

  // Assistant tippt, schaut bei „Hit the switch“ hoch und drückt die Taste
  const hoch = weich(f, [z2 + 2, z2 + 8], [0, 1]);
  const ausholen = weich(f, [taste - 9, taste - 3], [0, 1]);
  const druck = weich(f, [taste - 2, taste], [0, 1], (t) => t * t);
  const tippt = f < z2 + 4 ? 1 : 0;
  const assistant = {
    blickX: -0.95,
    blickY: 0.95 - hoch * 0.9 + druck * 0.9,
    kopfNeigung: -6 + hoch * 2 - druck * 4,
    augenOffen: blinzeln(f, [30, 96]),
    armLinksSchulter: 12 + ausholen * 4,
    armLinksEllbogen:
      -58 + Math.sin(f * 1.7) * 6 * tippt - ausholen * 52 + druck * 60,
    armRechtsEllbogen: -56 + Math.sin(f * 1.3 + 1) * 6 * tippt,
  };

  // Vance: schaut auf die Uhr, verdreht bei „Frictionless perfection“ die Augen
  const augenRollen = weich(f, [z1 + 58, z1 + 70], [0, 1]) - weich(f, [z1 + 84, z1 + 96], [0, 1]);
  const vance = {
    blickX: 0.4 - augenRollen * 0.9,
    blickY: 1 - augenRollen * 2.1,
    augenOffen: 0.74 * blinzeln(f, [18, z1 + 100]),
  };

  const ticks = [45, 93, 141].filter((t) => t < A.dauer);
  return (
    <>
      <Labor
        display="> V-1 STANDBY"
        figuren={{ victor: { x: VICTOR_X, pose: victor }, assistant: { pose: assistant }, vance: { pose: vance } }}
      />
      <Audio name="Tippen" src={staticFile("sfx/tippen.wav")} volume={0.35} durationInFrames={z2 + 4} />
      {ticks.map((t) => (
        <Sequence key={t} from={t} durationInFrames={4} layout="none" name="LED-Tick">
          <Audio src={staticFile("sfx/led_tick.wav")} volume={0.5} />
        </Sequence>
      ))}
      <Sequence from={z1} layout="none" name="S1-04 (Ende 1) Victor">
        <Audio src={staticFile(stimmen["S1-04a"].datei)} />
      </Sequence>
      <Sequence from={z2} layout="none" name="S1-04 (Ende 2) Victor">
        <Audio src={staticFile(stimmen["S1-04b"].datei)} />
      </Sequence>
      <Sequence from={taste} layout="none" name="Taste">
        <Audio src={staticFile("sfx/taste.wav")} volume={0.9} />
      </Sequence>
    </>
  );
};
