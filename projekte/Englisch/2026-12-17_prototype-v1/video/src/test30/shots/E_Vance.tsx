// 1.09 · HALBNAH · Vance · gelangweilt: „Magnificent. Truly the future of mankind.“
import { Audio } from "@remotion/media";
import { Sequence, staticFile, useCurrentFrame } from "remotion";
import { Labor } from "../../sets/labor/Labor";
import { v1Unten } from "../anschluss";
import { blinzeln, sprechen, weich } from "../hilfen";
import { stimmen } from "../stimmen";
import { E } from "../takte";

export const ShotE = () => {
  const f = useCurrentFrame();
  const z = E.zeile;
  // Langsamer, gelangweilter Lidschlag in der Pause zwischen den Sätzen
  const pause = z + 44;
  const lid = weich(f, [pause, pause + 4], [1, 0]) + weich(f, [pause + 10, pause + 16], [0, 1]);
  const vance = {
    // gelangweilt: schwere Lider, flache Brauen, Mund fast gerade
    brauenHoehe: -0.2,
    brauenWinkel: -0.08,
    mundKurve: -0.12,
    ...sprechen("S1-05", f - z, 0.38),
    augenOffen: 0.52 * Math.min(lid, blinzeln(f, [E.dauer - 14])),
    blickX: 1,
    blickY: 0.35,
    kopfNeigung: 6 + weich(f, [z + 50, z + 70], [0, 3]),
    // Uhrenarm sinkt, als hätte er genug gesehen
    armLinksSchulter: 17,
    armLinksEllbogen: -134 + weich(f, [z + 4, z + 22], [0, 30]),
    armRechtsSchulter: 13,
    armRechtsEllbogen: -94,
  };
  return (
    <>
      <Labor
        display="> V-1 ONLINE"
        kamera={{ x: 520, y: 395, k: 2.3 }}
        figuren={{ vance: { x: 360, pose: vance }, v1: v1Unten(f) }}
      />
      <Sequence from={z} layout="none" name="S1-05 Vance">
        <Audio src={staticFile(stimmen["S1-05"].datei)} />
      </Sequence>
    </>
  );
};
