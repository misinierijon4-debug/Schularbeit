import type React from "react";
import { Folder, Still } from "remotion";
import { Handyrahmen } from "../../grafiken/Handyrahmen";
import { AsphaltPOV, V1HaendeHandy, V1HaendePOV } from "./Haende";
import { Hinterhof } from "./Hinterhof";

/** Shot 2.05: Blick durch das Handy von Bystander 1, schief, LIVE */
export const Hinterhof205: React.FC = () => (
  <Handyrahmen
    live
    startSekunden={14}
    zuschauerStart={148}
    inhaltNeigung={-4.5}
    wackeln={0.4}
    hintergrund={<Hinterhof szene="2.04" wackeln={0} />}
  >
    <Hinterhof
      szene="2.04"
      kamera={{ x: 618, y: 462, k: 1.24 }}
      wackeln={0}
      handylicht={false}
      figuren={{
        bystander1: { aus: true },
        bystander2: { aus: true },
        v1: {
          pose: {
            augenOffen: 1.22,
            brauenHoehe: 0.88,
            brauenWinkel: 0.9,
            blickX: 0.1,
            blickY: -0.05,
            mundOffen: 0.14,
            mundKurve: -0.52,
            mundBreite: 0.84,
            kopfNeigung: -4,
            koerperNeigung: -2,
            armLinksSchulter: 10,
            armLinksEllbogen: -18,
            armRechtsSchulter: 12,
            armRechtsEllbogen: -22,
          },
        },
      }}
    />
  </Handyrahmen>
);

/** Shot 2.09: V-1s Hände halten das Handy vorsichtig hin wie ein Geschenk */
export const Hinterhof209: React.FC = () => (
  <V1HaendeHandy schmutzig zittern={0.25} />
);

/** Shot 2.13: V-1s Blick auf seine schmutzigen Hände vor nassem Asphalt (POV) */
export const Hinterhof213: React.FC = () => (
  <V1HaendePOV schmutzig zittern={0.35} hintergrund={<AsphaltPOV />} />
);

export const HinterhofOrdner: React.FC = () => (
  <Folder name="Hinterhof">
    <Still
      id="Hinterhof-Leer"
      component={() => <Hinterhof szene="leer" />}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-01"
      component={() => <Hinterhof szene="2.01" />}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-02"
      component={() => <Hinterhof szene="2.02" />}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-04"
      component={() => <Hinterhof szene="2.04" />}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-05"
      component={Hinterhof205}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-06"
      component={() => <Hinterhof szene="2.06" />}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-09"
      component={Hinterhof209}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-13"
      component={Hinterhof213}
      width={1920}
      height={1080}
    />
    <Still
      id="Hinterhof-2-14"
      component={() => <Hinterhof szene="2.14" />}
      width={1920}
      height={1080}
    />
  </Folder>
);
