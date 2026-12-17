import { ErijonKopf, ErijonFigur, haut } from "../figuren/stilB/erijon";
import { mimik, type Pose } from "../figuren/typen";
import { B } from "../stile/B";
const kalt = { ...mimik.kalt, brauenWinkel: -0.46, augenOffen: 0.7 };
const hoffnung = {
  ...mimik.staunen,
  brauenWinkel: 0.76,
  blickY: 0.55,
  blickX: 0.42,
  mundOffen: 0.23,
};
const posen: [string, Partial<Pose>][] = [
  ["Neutral", {}],
  ["Staunen", mimik.staunen],
  ["Lächeln", { ...mimik.laecheln, mundOffen: 0.4 }],
  ["Blinzeln", { augenOffen: 0 }],
  ["Scham", { ...mimik.traurig, blickY: 1 }],
  ["Wut", mimik.wut],
  ["Kälte", kalt],
  ["Hoffnung", hoffnung],
];
export function ErijonPortrait({ vorher = false }: { vorher?: boolean }) {
  return (
    <svg width="1920" height="1080" fontFamily="Arial">
      <rect width="1920" height="1080" fill="#54d4d1" />
      {[false, true].map((rechts, i) => {
        const alt = vorher && !rechts;
        return (
          <g key={i}>
            <g transform={`translate(${485 + i * 950} 520) scale(3)`}>
              <path
                fill="#20202f"
                d="M-160 200Q-154 150 -123 140L-39 122H39L123 140Q154 150 160 200Z"
              />
              <path
                fill={alt ? "#ef9b67" : haut}
                d="M-34 60H34L40 123Q0 153 -40 123Z"
              />
              <path
                fill={alt ? "#ce5b43" : "#c87c60"}
                d="M-36 71H36L38 89L-4 122L-38 94Z"
              />
              {alt ? (
                <B pose={{}} />
              ) : (
                <ErijonKopf pose={vorher || !rechts ? {} : kalt} />
              )}
            </g>
            <text
              fill="#fffbe1"
              fontSize="36"
              fontWeight="bold"
              x={485 + i * 950}
              y="1040"
              textAnchor="middle"
            >
              {vorher ? (alt ? "Vorher" : "Neu") : rechts ? "Kalt" : "Neutral"}
            </text>
          </g>
        );
      })}
    </svg>
  );
}
export const ErijonVergleich = () => <ErijonPortrait vorher />;
export function ErijonBlatt() {
  return (
    <svg
      width="1920"
      height="1080"
      fontFamily="Arial"
      fontWeight="bold"
      fill="#191f31"
    >
      <rect width="1920" height="1080" fill="#e1efef" />
      <text x="52" y="77" fontSize="48">
        Erijon / V-1
      </text>
      <text x="1870" y="71" fontSize="25" letterSpacing="4" textAnchor="end">
        PROTOTYPE V-1 • STIL B
      </text>
      {[false, true].map((polo, i) => (
        <g key={i} transform={`translate(${204 + i * 330} 977)`}>
          <g transform="scale(1.05)">
            <ErijonFigur
              polo={polo}
              pose={polo ? { ...mimik.laecheln, kopfNeigung: 4 } : {}}
            />
          </g>
          <text textAnchor="middle" y="53" fontSize="26">
            {polo ? "Polo · Referenz" : "V-1 · Labor"}
          </text>
        </g>
      ))}
      {posen.map(([titel, pose], i) => (
        <g
          key={titel}
          transform={`translate(${864 + (i % 4) * 289} ${310 + Math.floor(i / 4) * 340})`}
        >
          <rect
            x="-136"
            y="-190"
            width="272"
            height="320"
            rx="20"
            fill={i === 7 ? "#101b38" : "#fff"}
          />
          <g transform="translate(0 -26) scale(1.00)">
            <ErijonKopf pose={pose} nacht={i === 7} />
          </g>
          <text
            textAnchor="middle"
            y="115"
            fontSize="22"
            fill={i === 7 ? "#60efd9" : "#191f31"}
          >
            {titel}
          </text>
        </g>
      ))}
      {["M / B / P", "A", "E / I", "O", "U / W"].map((l, i) => (
        <g key={l} transform={`translate(${838 + i * 230} 924)`}>
          <g transform="scale(.72)">
            <ErijonKopf
              pose={{
                mundOffen: [0, 0.72, 0.28, 0.52, 0.24][i],
                mundBreite: [1, 1, 1.16, 0.63, 0.45][i],
              }}
            />
          </g>
          <text textAnchor="middle" y="115" fontSize="22">
            {l}
          </text>
        </g>
      ))}
    </svg>
  );
}
