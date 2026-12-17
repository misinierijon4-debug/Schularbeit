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

export function Tuer({
  p,
  offen,
  tageslicht = false,
}: {
  p: Farben;
  offen: number;
  tageslicht?: boolean;
}) {
  const id = useId();
  return (
    <g>
      <rect x="76" y="156" width="342" height="586" rx="14" fill={p.metall} />
      <path fill={p.tief} d="M92 742V172H402V742Z" />
      <path fill={p.feld} d="M120 210H368V705H120Z" />
      {tageslicht && (
        <>
          {/* Massive Türzarge: Tageslicht links, dunkle innere Laibung. */}
          <path
            d="M89 156H405Q418 156 418 168V742H409V171H89Z"
            fill="#204357"
          />
          <path
            d="M87 176Q87 165 101 165H393V171H101Q95 171 95 179V738H87Z"
            fill="#799fa8"
          />
          <path d="M405 173H410V741H405Z" fill="#0f2d43" />
        </>
      )}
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
          {tageslicht && (
            <>
              <path
                d="M136 228H358V236H144V391H136Z"
                fill={p.metall}
                fillOpacity=".42"
              />
              <path d="M137 392H359V385H145Z" fill={p.hell} fillOpacity=".49" />
              <path
                d="M107 406H398V410H107Z"
                fill={p.kante}
                fillOpacity=".43"
              />
              <path d="M112 709H399V715H112Z" fill={p.hell} fillOpacity=".52" />
            </>
          )}
          <path d="M303 494H381V511H303Z" fill={p.metall} />
          <path d="M314 494H381V501H314Z" fill={p.tief} />
        </g>
      </g>
      <rect x="194" y="160" width="106" height="6" fill={p.licht} />
      {tageslicht && (
        <path
          d="M194 162H298"
          stroke="#ddfff2"
          strokeWidth="1.5"
          strokeOpacity=".67"
        />
      )}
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
  tageslicht = false,
}: {
  p: Farben;
  decke: boolean;
  offen: number;
  tageslicht?: boolean;
}) {
  return (
    <>
      {/* 2D Overscan: dynamische Kameras sehen neben der Lizenz-Totale noch dieselbe Wand. */}
      {tageslicht && (
        <>
          <rect x="-640" y="-512" width="3200" height="2120" fill={p.wand} />
          <path d="M-640 -512H2560V0H-640Z" fill={p.feld} />
          <path
            d="M-640 0H0V742H-640ZM1920 0H2560V742H1920Z"
            fill={p.feld}
            fillOpacity=".4"
          />
          <path
            d="M-640 430H0V447H-640ZM1920 430H2560V447H1920Z"
            fill={p.feld}
          />
          <path
            d="M-640 691H0V742H-640ZM1920 691H2560V742H1920Z"
            fill={p.kante}
          />
          <path
            d="M-640 726H0V742H-640ZM1920 726H2560V742H1920Z"
            fill={p.tief}
          />
          <rect x="-640" y="742" width="3200" height="866" fill={p.boden} />
          <path
            d="M-640 743H0V749H-640ZM1920 743H2560V749H1920Z"
            fill="#688f9c"
          />
        </>
      )}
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
          {tageslicht && decke && (
            <path
              d="M372 12H379L313 85H512L601 12H612L515 92H300Z"
              fill="#526f82"
            />
          )}
          <path d="M750 115L960 0V742H750Z" fill={p.feld} opacity=".4" />
        </g>
      ))}
      <path
        d="M-20 0H20L215 106H1705L1900 0H1940L1712 123H208Z"
        fill={p.kante}
      />
      <path d="M678 0H1242L1198 73H722Z" fill={p.kante} />
      <path d="M690 0H1230L1192 65H728Z" fill={decke ? "#fff" : p.feld} />
      {tageslicht && (
        <>
          {decke && (
            <>
              <path d="M722 65H1198L1203 56H729Z" fill="#b9d5d9" />
              <path
                d="M722 69H1198"
                stroke="#e5fff6"
                strokeWidth="2"
                opacity=".8"
              />
            </>
          )}
          <path
            d="M207 116H1713L1693 135H230Z"
            fill="#476e80"
            fillOpacity=".25"
          />
          <path
            d="M209 114H1711"
            stroke="#e4f2e9"
            strokeWidth="2"
            strokeOpacity=".58"
          />
        </>
      )}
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
      {tageslicht && (
        <>
          <path
            d="M0 447H744V454H0ZM1175 447H1920V454H1175Z"
            fill="#e1efe6"
            fillOpacity=".48"
          />
          <path
            d="M498 125H503V689H498ZM1419 125H1424V688H1419Z"
            fill="#6a919e"
            fillOpacity=".28"
          />
        </>
      )}
      <Tuer p={p} offen={offen} tageslicht={tageslicht} />
      {/* Diagnosebucht mit eingelassenen Lichtleisten */}
      <path fill={p.feld} d="M746 124H1174V724H746Z" />
      <path fill={p.hell} d="M770 722V219L802 184H1118L1150 219V722Z" />
      <path fill={p.wand} d="M786 722V228L812 201H1108L1134 228V722Z" />
      {tageslicht && (
        <>
          {/* Ruhige, ebene Bucht hinter der Stuhlsilhouette. */}
          <path d="M786 722V228L812 201H1108L1134 228V722Z" fill="#a5bec7" />
          <path
            d="M786 229L812 201H1108L1134 228V722H1119V236L1102 217H816L800 234V722H786Z"
            fill="#7fa3af"
          />
          <path d="M803 242L825 223H1097L1113 241V713H803Z" fill="#adc8ca" />
          <path
            d="M769 221L802 184H1118L1150 219L1137 221L1113 195H807Z"
            fill="#ecf7ef"
          />
          <path d="M749 716H1172V724H749Z" fill="#456c80" />
        </>
      )}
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
        opacity={tageslicht ? ".18" : ".32"}
        d="M1465 450L1635 170H1708L1538 450ZM1560 450L1730 170H1752L1582 450Z"
      />
      <path d="M1645 170V450" stroke={p.kante} strokeWidth="10" />
      {tageslicht && (
        <>
          <path d="M1456 170H1835V180H1465V445H1456Z" fill="#2f546a" />
          <path d="M1457 448H1833V454H1457Z" fill="#d2e7e5" fillOpacity=".53" />
          <path
            d="M1460 162H1829"
            stroke="#e6f4eb"
            strokeWidth="3"
            strokeOpacity=".75"
          />
          <path d="M1641 181V449" stroke="#92b8c2" strokeWidth="2" />
        </>
      )}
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
          {tageslicht && (
            <>
              <path d="M-6 -9H191V-5H-6Z" fill="#e6f0e2" />
              <path d="M0 6H185V12H0Z" fill="#527e8e" fillOpacity=".48" />
              <path
                d="M0 7H3V214H0ZM174 12H179V214H174Z"
                fill="#5c8596"
                fillOpacity=".62"
              />
              <path
                d="M3 73H179V75H3ZM3 143H178V145H3Z"
                fill="#dcedea"
                fillOpacity=".48"
              />
            </>
          )}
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
      {tageslicht && (
        <>
          <path d="M0 742H1920V749H0Z" fill="#688f9c" />
          <path d="M89 742H410L424 752H74Z" fill="#5b8491" />
          <path
            d="M89 744H410"
            stroke="#d3e2d9"
            strokeWidth="2"
            strokeOpacity=".7"
          />
        </>
      )}
      <g
        stroke={p.fuge}
        strokeWidth={tageslicht ? "2" : "3"}
        strokeOpacity={tageslicht ? ".68" : "1"}
      >
        {[-3, -2, -1, 1, 2, 3].map((i) => (
          <path key={i} d={`M${960 + 242 * i} 742L${960 + 480 * i} 1080`} />
        ))}
        {[785, 858, 982].map((y) => (
          <path
            key={y}
            d={`M${tageslicht ? -640 : 0} ${y}H${tageslicht ? 2560 : 1920}`}
          />
        ))}
      </g>
      {!decke && (
        <path d="M0 0H851L770 744L490 1080H0Z" fill="#020716" opacity=".53" />
      )}
    </>
  );
}

export function Stuhl({
  p,
  tageslicht = false,
}: {
  p: Farben;
  tageslicht?: boolean;
}) {
  return (
    <g transform="translate(960)">
      {tageslicht ? (
        <ellipse
          cx="22"
          cy="920"
          rx="290"
          ry="70"
          fill={p.schatten}
          fillOpacity=".24"
        />
      ) : (
        <ellipse cy="910" rx="282" ry="76" fill={p.schatten} opacity=".45" />
      )}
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
      {tageslicht && (
        <>
          {/* Nur Facetten innerhalb der alten Stuhlform: Kante, Polsternähte und Sitzprofil. */}
          <path
            d="M-126 352Q-126 307 -79 307H79Q111 307 122 329Q107 312 77 312H-78Q-113 312 -126 352Z"
            fill="#b1d1cf"
          />
          <path
            d="M-103 359Q-103 335 -81 335H83Q99 335 101 350Q93 341 82 341H-79Q-95 341 -103 359Z"
            fill="#314e66"
          />
          <path d="M-81 465H81L74 471H-74Z" fill="#0a182f" />
          <path
            d="M-83 489H84Q96 489 97 502L87 614L83 611L92 506Q92 496 83 495H-83Z"
            fill="#233e58"
          />
          <path
            d="M-158 686Q-156 673 -143 671H146Q155 672 157 681Q146 677 139 677H-145Z"
            fill="#46647b"
          />
          <path d="M-110 734H109L103 740H-105Z" fill="#487485" />
          <path
            d="M-115 368H-110V474H-115ZM110 368H115V474H110Z"
            fill="#62f5e1"
          />
          <path d="M-151 925H151V931H-151Z" fill="#19384e" />
        </>
      )}
    </g>
  );
}
