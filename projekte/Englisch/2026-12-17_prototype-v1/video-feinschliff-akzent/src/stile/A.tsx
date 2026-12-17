import { useId } from "react";
import { Figur } from "../figuren/Figur";
import {
  erijon,
  ErijonHaareHinten,
  ErijonHaareVorne,
  outfitV1,
} from "../figuren/erijon";
import type { Pose } from "../figuren/typen";
export type Gesicht = { pose: Partial<Pose>; nacht?: boolean };
export function A({ pose, nacht }: Gesicht) {
  const id = useId();
  const farben = nacht
    ? {
        ...erijon,
        haut: "#396579",
        hautLicht: "#96fff4",
        hautSchatten: "#23324e",
        hautTief: "#12182f",
        wangen: "#3b90a0",
        lippen: "#437384",
        lippenOben: "#21374c",
        lippenLinie: "#071525",
        haare: "#101524",
        haareLicht: "#48526a",
        haareMitte: "#1a2237",
        haareSchatten: "#060c19",
        kontur: "#0b1425",
      }
    : {
        ...erijon,
        haare: "#211b1b",
        haareMitte: "#362927",
        haareLicht: "#674e42",
        hautLicht: "#ffdbc0",
      };
  return (
    <svg x="-128" y="-163" width="256" height="312" overflow="visible">
      <defs>
        <clipPath id={id}>
          <path d="M0 -20H256V219L167 264L147 279H109L89 264L0 219Z" />
        </clipPath>
      </defs>
      <g clipPath={"url(#" + id + ")"}>
        <Figur
          aussehen={farben}
          HaareHinten={ErijonHaareHinten}
          HaareVorne={ErijonHaareVorne}
          outfit={outfitV1}
          pose={pose}
          ausschnitt="kopf"
          style={{ width: 256, height: 312 }}
        />
      </g>
    </svg>
  );
}
