import { useId } from "react";

export const tag = {
  wand: "#edf6f2",
  hell: "#fcfff8",
  feld: "#cee7e7",
  kante: "#91bdc7",
  tief: "#568b9e",
  metall: "#176580",
  boden: "#b4dfe2",
  fuge: "#e1fbfa",
  glas: "#79bdc9",
  licht: "#00dfed",
  schatten: "#53929f",
};
export const nacht = {
  wand: "#101b38",
  hell: "#29415f",
  feld: "#0a1229",
  kante: "#172944",
  tief: "#0c1932",
  metall: "#060e21",
  boden: "#1e3453",
  fuge: "#28415f",
  glas: "#132744",
  licht: "#60efd9",
  schatten: "#030917",
};
export type Farben = typeof tag;

export function Tuer({ p, offen }: { p: Farben; offen: number }) {
  const id = useId();
  return (
    <g>
      <rect x="76" y="156" width="342" height="586" rx="14" fill={p.metall} />
      <path fill={p.tief} d="M92 742V172H402V742Z" />
      <path fill={p.feld} d="M120 210H368V705H120Z" />
      <clipPath id={id}>
        <rect x="92" y="172" width="310" height="570" />
      </clipPath>
      <g clipPath={`url(#${id})`}>
        <g transform={`translate(${-310 * offen})`}>
          <rect x="92" y="172" width="310" height="570" fill={p.feld} />
          <path
            fill={p.kante}
            d="M92 172H402V187H106V742H92ZM92 709H402V742H92Z"
          />
          <rect
            x="126"
            y="217"
            width="242"
            height="184"
            rx="14"
            fill={p.tief}
          />
          <rect x="135" y="226" width="224" height="166" rx="8" fill={p.glas} />
          <path
            d="M148 392L252 226H305L201 392ZM214 392L318 226H334L230 392Z"
            fill={p.hell}
            opacity=".42"
          />
          <path d="M303 494H381V511H303Z" fill={p.metall} />
          <path d="M314 494H381V501H314Z" fill={p.tief} />
        </g>
      </g>
      <rect x="194" y="160" width="106" height="6" fill={p.licht} />
      <rect x="432" y="453" width="46" height="77" rx="7" fill={p.metall} />
      <path d="M440 463H470" stroke={p.licht} strokeWidth="4" />
      {Array.from({ length: 9 }, (_, i) => (
        <circle
          key={i}
          cx={445 + (i % 3) * 10}
          cy={482 + Math.floor(i / 3) * 11}
          r="2.6"
          fill="#85c3d0"
        />
      ))}
    </g>
  );
}

export function Raum({
  p,
  decke,
  offen,
}: {
  p: Farben;
  decke: boolean;
  offen: number;
}) {
  return (
    <>
      <rect width="1920" height="1080" fill={p.wand} />
      <path d="M0 0H1920L1710 114H210Z" fill={p.feld} />
      {[-1, 1].map((s) => (
        <g key={s} transform={`translate(960) scale(${s} 1)`}>
          <path
            d="M280 0L216 114M690 0L550 114"
            stroke={p.kante}
            strokeWidth="3"
          />
          <path d="M372 12H612L515 92H300Z" fill={p.kante} />
          <path d="M379 12H601L512 85H313Z" fill={decke ? "white" : p.feld} />
          <path d="M750 115L960 0V742H750Z" fill={p.feld} opacity=".4" />
        </g>
      ))}
      <path
        d="M-20 0H20L215 106H1705L1900 0H1940L1712 123H208Z"
        fill={p.kante}
      />
      <path d="M678 0H1242L1198 73H722Z" fill={p.kante} />
      <path d="M690 0H1230L1192 65H728Z" fill={decke ? "#fff" : p.feld} />
      <path d="M0 691H1920V750H0Z" fill={p.kante} />
      <path d="M0 726H1920V748H0Z" fill={p.tief} />
      {[45, 500, 745, 1175, 1420, 1874].map((x) => (
        <path
          key={x}
          d={`M${x} 125v566`}
          stroke={p.kante}
          opacity=".58"
          strokeWidth="3"
        />
      ))}
      <path d="M0 430H1920V447H0Z" fill={p.feld} />
      <Tuer p={p} offen={offen} />
      {/* Diagnosebucht mit eingelassenen Lichtleisten */}
      <path fill={p.feld} d="M746 124H1174V724H746Z" />
      <path fill={p.hell} d="M770 722V219L802 184H1118L1150 219V722Z" />
      <path fill={p.wand} d="M786 722V228L812 201H1108L1134 228V722Z" />
      <path
        d="M815 193H1105"
        stroke={decke ? p.licht : p.kante}
        strokeWidth="9"
      />
      {[774, 1146].map((x) => (
        <rect
          key={x}
          x={x}
          y="262"
          width="6"
          height="362"
          fill={decke ? "white" : "#385671"}
        />
      ))}
      {[539, 1233].map((x) => (
        <g key={x} transform={`translate(${x} 160)`}>
          {Array.from({ length: 6 }, (_, i) => (
            <rect
              key={i}
              width="148"
              height="4"
              y={i * 9}
              rx="2"
              fill={p.kante}
            />
          ))}
        </g>
      ))}
      {/* Glas zum Nebenraum und niedrige Geräteschränke */}
      <rect x="1445" y="159" width="401" height="302" rx="15" fill={p.kante} />
      <path fill={p.glas} d="M1456 170H1835V450H1456Z" />
      <path
        fill={p.tief}
        d="M1456 192H1835V210H1456ZM1456 356H1536V284H1664V377H1704V251H1804V377H1835V450H1456Z"
      />
      <path
        fill={p.hell}
        opacity=".32"
        d="M1465 450L1635 170H1708L1538 450ZM1560 450L1730 170H1752L1582 450Z"
      />
      <path d="M1645 170V450" stroke={p.kante} strokeWidth="10" />
      {[538, 1240, 1438, 1636].map((x) => (
        <g key={x} transform={`translate(${x} 512)`}>
          <rect width="185" height="216" rx="5" fill={p.kante} />
          {[8, 78, 148].map((y) => (
            <g key={y}>
              <rect x="3" y={y} width="179" height="65" fill={p.feld} />
              <rect
                x="61"
                y={y + 7}
                width="63"
                height="7"
                rx="3"
                fill={p.tief}
              />
            </g>
          ))}
          <path fill={p.hell} d="M-6 -9H191V6H-6Z" />
        </g>
      ))}
      <g transform="translate(572 405)">
        <rect width="119" height="98" rx="8" fill={p.kante} />
        <rect x="9" y="9" width="101" height="54" rx="4" fill={p.metall} />
        <path
          d="M16 39H39L45 31L53 50L60 17L67 39H103"
          stroke={p.licht}
          opacity=".65"
          strokeWidth="3"
          fill="none"
        />
        {[21, 43, 65].map((x) => (
          <circle key={x} cx={x} cy="80" r="6" fill={p.tief} />
        ))}
      </g>
      <rect y="742" width="1920" height="338" fill={p.boden} />
      <g stroke={p.fuge} strokeWidth="3">
        {[-3, -2, -1, 1, 2, 3].map((i) => (
          <path key={i} d={`M${960 + 242 * i} 742L${960 + 480 * i} 1080`} />
        ))}
        {[785, 858, 982].map((y) => (
          <path key={y} d={`M0 ${y}H1920`} />
        ))}
      </g>
      {!decke && (
        <path d="M0 0H851L770 744L490 1080H0Z" fill="#020716" opacity=".53" />
      )}
    </>
  );
}

export function Stuhl({ p }: { p: Farben }) {
  return (
    <g transform="translate(960)">
      <ellipse cy="910" rx="282" ry="76" fill={p.schatten} opacity=".45" />
      <ellipse
        cy="910"
        rx="259"
        ry="65"
        fill={p.boden}
        stroke={p.tief}
        strokeWidth="4"
      />
      <ellipse cy="914" rx="178" ry="35" fill={p.schatten} />
      <path d="M-151 915L-38 874H38L151 915V931H-151Z" fill={p.metall} />
      <path d="M-151 915L-38 874H38L151 915Z" fill={p.tief} />
      <rect x="-32" y="704" width="64" height="185" rx="9" fill={p.metall} />
      <rect x="-24" y="742" width="18" height="139" fill={p.kante} />
      <rect x="-137" y="300" width="274" height="414" rx="53" fill={p.tief} />
      <rect x="-132" y="306" width="264" height="408" rx="49" fill={p.metall} />
      <rect x="-111" y="325" width="222" height="357" rx="35" fill="#070e21" />
      <rect x="-100" y="337" width="200" height="138" rx="27" fill="#192940" />
      <path
        d="M-99 501Q-99 487 -84 487H84Q99 487 99 501L83 659H-83Z"
        fill="#132139"
      />
      {[-1, 1].map((s) => (
        <g key={s} transform={`scale(${s} 1)`}>
          <path d="M117 521H153V698H117Z" fill={p.tief} />
          <rect x="104" y="552" width="72" height="35" rx="11" fill="#081328" />
          <path d="M115 557H164" stroke="#30455b" strokeWidth="5" />
          <path d="M124 368V458" stroke="#69cbd6" strokeWidth="5" />
        </g>
      ))}
      <rect x="-163" y="666" width="326" height="69" rx="22" fill="#060d1d" />
      <rect x="-163" y="666" width="326" height="38" rx="18" fill="#263951" />
      <path d="M-124 731H124L102 755H-102Z" fill={p.metall} />
    </g>
  );
}
