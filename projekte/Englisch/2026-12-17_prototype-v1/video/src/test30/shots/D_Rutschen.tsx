// 1.08 · TOTALE (enger, Bildunterkante auf Sitzhöhe) · V-1 schreckt hoch, staunt, kippt und
// rutscht halb vom Stuhl, bis nur noch Kopf und ein erhobener Arm über die Bildkante ragen.
// Victor erstarrt mitten in der Geste. Ton: Ruck, dumpfer Aufprall, dann totale Stille.
import { Audio } from "@remotion/media";
import { Easing, Sequence, interpolate, staticFile, useCurrentFrame } from "remotion";
import { benMimik } from "../../figuren/Ben";
import { mimik } from "../../figuren/typen";
import { Labor } from "../../sets/labor/Labor";
import { FALL, VICTOR_X, beholdArme } from "../anschluss";
import { blinzeln, fest, wackeln, weich } from "../hilfen";
import { D } from "../takte";

export const kameraD = { x: 1060, y: 455, k: 1.45 };

export const ShotD = () => {
  const f = useCurrentFrame();
  const { ruck, kippen, aufprall } = D;

  // Aufwachen: Kopf schnellt hoch (mit Überschwingen), Augen weit, Arme zucken
  const wach = interpolate(f, [ruck, ruck + 3, ruck + 6, ruck + 9], [0, 1.15, 0.95, 1], fest);
  const schauen = Math.sin((f - ruck) * 0.22) * (f > ruck + 10 && f < kippen ? 1 : 0);
  const wackel = Math.sin((f - ruck) * 0.5) * (f > ruck && f < kippen + 6 ? 1 : 0);

  // Kippen und Rutschen: erst langsam, dann mit der Schwerkraft schneller
  const fall = interpolate(f, [kippen, aufprall], [0, 1], { ...fest, easing: Easing.in(Easing.quad) });
  const armHoch = weich(f, [kippen + 4, aufprall - 4], [0, 1], Easing.out(Easing.back(1.6)));
  const nachher = f > aufprall ? Math.sin((f - aufprall) * 0.16) : 0;

  const v1 = {
    ...mimik.staunen,
    augenOffen: wach * 1.18 * blinzeln(f, [aufprall + 30]),
    blickX: schauen * 0.9 + fall * 0.3,
    blickY: -0.2 - fall * 0.5,
    kopfNeigung: -14 + wach * 16 + wackel * 4 - fall * 10 + nachher * 3,
    koerperNeigung: -3 + wackel * 3,
    // Arm links im Bild reißt nach oben (weg von Victor), der andere rudert
    armRechtsSchulter: 9 + wach * 34 + armHoch * 100 + nachher * 4,
    armRechtsEllbogen: -3 - wach * 40 + armHoch * 50,
    armLinksSchulter: 3 + wach * 30 + Math.sin(f * 0.6) * 14 * fall,
    armLinksEllbogen: -9 - wach * 30 - fall * 50,
  };

  // Victor erstarrt mitten in der Präsentiergeste; nur die Augen reagieren verspätet
  const schreck = weich(f, [aufprall + 4, aufprall + 9], [0, 1]);
  const victor = {
    ...benMimik.selbstbewusst,
    augenOffen: (0.9 + schreck * 0.32) * blinzeln(f, [aufprall + 40]),
    irisSkala: 1 - schreck * 0.14,
    blickX: -0.9,
    blickY: 0.15 + schreck * 0.5,
    kopfNeigung: -4,
    koerperNeigung: -3,
    ...beholdArme,
  };

  const shake = wackeln(f, aufprall, 10);
  return (
    <>
      <Labor
        display="> V-1 ONLINE"
        kamera={{ x: kameraD.x + shake.x, y: kameraD.y + shake.y, k: kameraD.k }}
        figuren={{
          v1: { pose: v1, y: 995 + fall * FALL.y, x: 960 + fall * FALL.x, r: fall * FALL.r },
          victor: { x: VICTOR_X, pose: victor },
          assistant: { pose: { blickY: 0.2, blickX: -0.95, augenOffen: 1.1 } },
        }}
      />
      <Sequence from={ruck} layout="none" name="Ruck">
        <Audio src={staticFile("sfx/servo.wav")} volume={0.7} />
      </Sequence>
      <Sequence from={aufprall} layout="none" name="Aufprall">
        <Audio src={staticFile("sfx/bump.wav")} volume={0.9} />
      </Sequence>
    </>
  );
};
