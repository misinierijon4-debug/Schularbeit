// 1.11 · NAH · Victor schwitzt und grinst viel zu breit:
// „Calibration! Classic newborn motor sync. Give him a second.“
import { Audio } from "@remotion/media";
import { Easing, Sequence, staticFile, useCurrentFrame } from "remotion";
import { benMimik } from "../../figuren/Ben";
import { Labor } from "../../sets/labor/Labor";
import { VICTOR_X, v1Unten } from "../anschluss";
import { blinzeln, sprechen, weich } from "../hilfen";
import { stimmen } from "../stimmen";
import { G } from "../takte";

export const ShotG = () => {
  const f = useCurrentFrame();
  const z = G.zeile;
  // Der Schweißtropfen läuft stockend die Schläfe hinunter
  const tropfen = weich(f, [0, 40], [0, 14], Easing.out(Easing.quad)) + weich(f, [70, 120], [0, 34], Easing.in(Easing.quad));
  // „Give him a second“: beide Hände mit offenen Handflächen hoch („Moment!“)
  const haende = weich(f, [z + 70, z + 80], [0, 1], Easing.out(Easing.back(1.4)));
  const sprech = sprechen("S1-07", f - z, 0.55);
  const victor = {
    ...benMimik.laecheln,
    // Das Grinsen bleibt stehen; der Mund öffnet sich nur zusätzlich beim Sprechen
    mundOffen: 0.2 + sprech.mundOffen,
    mundBreite: 1.24 + (sprech.mundBreite - 1) * 0.5,
    mundKurve: 1,
    augenOffen: 1.05 * blinzeln(f, [z + 30, z + 96]),
    irisSkala: 0.88,
    brauenHoehe: 0.55,
    brauenWinkel: 0.3,
    // Blick zuckt kurz zu V-1 (links unten) und zurück zu Vance
    blickX: -1,
    blickY: weich(f, [z + 36, z + 40], [0, 0.9]) - weich(f, [z + 52, z + 56], [0, 0.9]),
    kopfNeigung: -3 + Math.sin(f * 0.9) * 0.6,
    schweissY: tropfen,
    armLinksSchulter: 10 + haende * 28,
    armLinksEllbogen: -8 + haende * 126,
    armRechtsSchulter: 10 + haende * 28,
    armRechtsEllbogen: -8 + haende * 126,
  };
  return (
    <>
      <Labor
        display="> V-1 ONLINE"
        kamera={{ x: VICTOR_X, y: 368, k: 2.55 }}
        figuren={{ victor: { x: VICTOR_X, pose: victor }, v1: v1Unten(f) }}
      />
      <Sequence from={z} layout="none" name="S1-07 Victor">
        <Audio src={staticFile(stimmen["S1-07"].datei)} />
      </Sequence>
    </>
  );
};
