import { interpolate, useCurrentFrame } from "remotion";
import type { Farben } from "./Raum";
export type Technik = {
  lampe: boolean;
  winkel: number;
  kabel: boolean;
  led: "aus" | "puls" | "an" | "blinken";
  display: React.ReactNode;
  buch: boolean;
};

export function Laptop({
  display,
  tageslicht = false,
}: Pick<Technik, "display"> & { tageslicht?: boolean }) {
  return (
    <g transform="translate(1435 491)">
      <g transform="skewX(6)">
        <rect width="189" height="119" rx="8" fill="#435972" />
        <rect x="3" y="3" width="184" height="116" rx="6" fill="#070e1e" />
        {tageslicht && (
          <path
            d="M8 2H177Q186 2 187 8V16H185V9Q184 5 177 5H8Z"
            fill="#55768c"
          />
        )}
        <circle cx="94" cy="7" r="1.7" fill="#657f97" />
        <svg x="10" y="12" width="170" height="99" viewBox="0 0 170 99">
          {display && (
            <>
              <rect width="170" height="99" fill="#053e43" />
              <path d="M0 0H170V11H0Z" fill="#115359" />
              {[6, 12, 18].map((x) => (
                <circle key={x} cx={x} cy="5" r="1.6" fill="#66d4bc" />
              ))}
              {typeof display === "string" ? (
                <text
                  x="7"
                  y="41"
                  fill="#76ffcf"
                  fontFamily="Consolas,monospace"
                  fontSize="9"
                  fontWeight="bold"
                >
                  {display}
                </text>
              ) : (
                display
              )}
              {typeof display === "string" && display.includes("64%") && (
                <>
                  <rect x="7" y="60" width="155" height="6" fill="#195c60" />
                  <rect x="7" y="60" width="99" height="6" fill="#65edcf" />
                  {Array.from({ length: 34 }, (_, i) => (
                    <rect
                      key={i}
                      x={7 + i * 4.6}
                      y={87 - ((i * i) % 13)}
                      width="2.8"
                      height={3 + ((i * i) % 13)}
                      fill="#359997"
                    />
                  ))}
                </>
              )}
              {typeof display === "string" && (
                <path d="M7 52H12" stroke="#76ffcf" strokeWidth="2" />
              )}
            </>
          )}
        </svg>
      </g>
      <path
        d="M12 119H201L224 148H-10Z"
        fill={tageslicht ? "#7897a4" : "#608398"}
      />
      {tageslicht && <path d="M-8 146H222L224 148H-10Z" fill="#adc7ca" />}
      {[0, 1, 2].map((i) => (
        <path
          key={i}
          d={`M${18 - i * 3} ${124 + i * 5}h${171 + i * 6}`}
          stroke="#142739"
          strokeDasharray="9 2"
          strokeWidth="3.5"
        />
      ))}
      <path d="M84 139H131L135 146H80Z" fill="#344c62" />
      <path
        d="M-10 148H224Q224 156 217 156H-3Q-10 156 -10 148"
        fill="#111b31"
      />
    </g>
  );
}

export function Box({ led, kabel }: Pick<Technik, "led" | "kabel">) {
  const f = useCurrentFrame();
  const a =
    led === "aus"
      ? 0
      : led === "an"
        ? 1
        : led === "puls"
          ? interpolate(
              f % 36,
              [0, 4, 8, 12, 25, 36],
              [0.2, 1, 0.4, 0.85, 0.2, 0.2],
            )
          : interpolate(f % 48, [0, 20, 23, 44, 47], [1, 1, 0, 0, 1]);
  return (
    <g transform="translate(1696 573)">
      <path d="M-19 62H131L159 76H-44Z" fill="#071328" opacity=".42" />
      <ellipse
        cx="92"
        cy="68"
        rx="55"
        ry="9"
        fill="#60efd9"
        opacity={a * 0.55}
      />
      <path d="M0 14L18 0H136L119 14Z" fill="#2b3849" />
      <path d="M119 14L136 0V52L119 66Z" fill="#121727" />
      <rect y="13" width="120" height="53" rx="5" fill="#050914" />
      <text
        x="13"
        y="49"
        fontSize="26"
        fontFamily="Arial"
        fontWeight="bold"
        fill="#e2eced"
      >
        V-2
      </text>
      {[0, 1, 2, 3].map((i) => (
        <path
          key={i}
          d={`M${123 + i * 3} ${25 - i * 2}v22`}
          stroke="#050914"
          strokeWidth="1.6"
        />
      ))}
      <circle cx="93" cy="39" r="11" fill="#294052" />
      <g opacity={a}>
        <circle cx="93" cy="39" r="27" fill="#60efd9" opacity=".15" />
        <circle cx="93" cy="39" r="16" fill="#60efd9" opacity=".25" />
        <circle cx="93" cy="39" r="9" fill="#00ffeb" />
        <circle cx="91" cy="37" r="4" fill="#ddfffb" />
      </g>
      {kabel && (
        <>
          <path
            d="M-54 44C-16 32 -39 78 -9 45"
            stroke="#080f21"
            fill="none"
            strokeWidth="6"
          />
          <rect x="-12" y="36" width="14" height="14" rx="2" fill="#182639" />
        </>
      )}
    </g>
  );
}

export function Tisch({
  p,
  lampe,
  winkel,
  kabel,
  led,
  display,
  buch,
  tageslicht = false,
}: Technik & { p: Farben; tageslicht?: boolean }) {
  return (
    <>
      <path
        d="M1420 658H1453V922H1485V934H1409V922H1420ZM1860 658H1893V922H1904V934H1828V922H1860Z"
        fill={p.metall}
      />
      <path
        d="M1420 691H1430V916H1420ZM1860 691H1870V916H1860Z"
        fill={p.tief}
      />
      {kabel && (
        <path
          d="M1807 616C1827 733 1744 842 1900 804L1920 795"
          stroke="#172239"
          fill="none"
          strokeWidth="8"
        />
      )}
      <path d="M1391 651L1450 585H1857L1917 651V685H1391Z" fill={p.metall} />
      <path d="M1391 651L1450 585H1857L1917 651Z" fill={p.kante} />
      <path d="M1391 651H1917V658H1391Z" fill={p.glas} />
      {tageslicht && (
        <>
          {/* Opake Vorderkante, facettierte Platte, gleichbleibende Auflagepunkte. */}
          <path d="M1391 652H1917V656H1391Z" fill="#a9c4c3" />
          <path d="M1391 676H1917V685H1391Z" fill="#1c4056" />
          <path d="M1397 648L1453 589H1503L1441 648Z" fill="#93b3b7" />
          <path d="M1482 590H1857L1863 596H1475Z" fill="#587e90" />
          <path
            d="M1430 687H1451V919H1430ZM1870 687H1891V919H1870Z"
            fill="#30566c"
          />
          <path
            d="M1451 688H1453V927H1451ZM1891 688H1893V927H1891Z"
            fill="#799ba3"
            fillOpacity=".7"
          />
          <path
            d="M1437 641H1654L1668 647H1412Z"
            fill="#325c70"
            fillOpacity=".4"
          />
        </>
      )}
      <ellipse cx="1845" cy="612" rx="45" ry="11" fill="#0b1628" />
      {tageslicht && (
        <path
          d="M1805 610Q1841 598 1883 609Q1878 612 1873 612Q1843 605 1812 613Z"
          fill="#1d4057"
        />
      )}
      <path
        d="M1845 609L1884 373L1836 285M1856 608L1896 373L1843 278"
        fill="none"
        stroke="#14263b"
        strokeWidth="9"
        strokeLinejoin="round"
      />
      {[
        [1848, 599],
        [1890, 373],
        [1838, 282],
      ].map(([x, y]) => (
        <g key={x}>
          <circle cx={x} cy={y} r="15" fill="#091326" />
          <circle cx={x} cy={y} r="6" fill="#647b8c" />
        </g>
      ))}
      <g transform={`translate(1838 282) rotate(${winkel})`}>
        {lampe && (
          <>
            <path
              d="M-85 65L13 95L36 330Q-70 382 -348 339Z"
              fill="#ffac51"
              opacity=".34"
            />
            <ellipse
              cx="-162"
              cy="332"
              rx="181"
              ry="27"
              fill="#ffbf64"
              opacity=".53"
            />
          </>
        )}
        <path d="M-21 -10L19 4L11 32L18 99L-92 65L-32 19Z" fill="#132d43" />
        <path d="M-32 19L-5 28L-41 81L-92 65Z" fill="#23536a" />
        <path
          d="M-91 65L18 99"
          stroke={lampe ? "#ffde8d" : "#a8c9cd"}
          strokeWidth="9"
        />
      </g>
      {display && (
        <ellipse
          cx="1544"
          cy="621"
          rx="123"
          ry="21"
          fill="#4aebdc"
          opacity={tageslicht ? ".16" : ".38"}
        />
      )}
      <Laptop display={display} tageslicht={tageslicht} />
      <Box led={led} kabel={kabel} />
      {buch && (
        <g transform="translate(1657 622) skewX(-23)">
          <rect width="48" height="26" fill="#d4b389" />
          <rect y="-5" width="48" height="26" fill="#843934" />
          <path d="M7 1H41M13 5H35" stroke="#ffcd84" strokeWidth="2" />
        </g>
      )}
    </>
  );
}
