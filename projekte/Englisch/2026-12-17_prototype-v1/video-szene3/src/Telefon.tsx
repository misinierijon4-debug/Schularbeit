import type { Hand, Rolle } from "./Spiel";
export function Telefon({
  x,
  y,
  a = 0,
  display = false,
  grip,
}: {
  x: number;
  y: number;
  a?: number;
  display?: boolean;
  grip?: Rolle;
}) {
  const skin = grip === "V" ? "#e9ac86" : "#f3bca0";
  return (
    <g transform={`translate(${x} ${y}) rotate(${a})`}>
      <rect x="-24" y="-44" width="48" height="89" rx="8" fill="#121925" />
      <rect
        x="-20"
        y="-40"
        width="40"
        height="81"
        rx="6"
        fill={display ? "#dce7f2" : "#303c50"}
      />
      {display ? (
        <>
          <rect x="-9" y="-33" width="18" height="4" fill="#90a5ba" />
          {[-9, 0, 9].map((i) =>
            [-10, 1, 12].map((j) => (
              <circle key={i + "," + j} cx={i} cy={j} r="3" fill="#afc5d6" />
            )),
          )}
          <circle cy="29" r="5" fill="#46a36e" />
        </>
      ) : (
        <>
          <circle cx="-11" cy="-30" r="7" fill="#101321" />
          <circle cx="-12" cy="-32" r="3" fill="#7892ab" />
        </>
      )}
      {grip && (
        <g transform={`scale(${grip === "V" ? 1 : -1} 1)`} fill={skin}>
          {[0, 1, 2, 3].map((i) => (
            <rect
              key={i}
              x="-28"
              y={i * 8 + 1}
              width={22 - 2 * i}
              height="7.5"
              rx="4"
            />
          ))}
          <path d="M25 25Q13 11 14 -1Q20 -10 26 1L31 18Z" />
        </g>
      )}
    </g>
  );
}
export function halte(h: Hand, r: Rolle, a = 0) {
  const x = h[0] + 24 * Math.cos((h[2] * Math.PI) / 180),
    y = h[1] + 24 * Math.sin((h[2] * Math.PI) / 180);
  return <Telefon x={x} y={y - 10} a={a} grip={r} display={r === "V"} />;
}
export function Rahmen({ f }: { f: number }) {
  return (
    <g fill="#141e29">
      <path d="M0 0H1920V1080H0Z M670 24V1055H1250V24Z" fillRule="evenodd" />
      <g
        transform="translate(670 24)"
        fontFamily="Arial"
        fontWeight="bold"
        fill="white"
      >
        <rect
          x="436"
          y="24"
          width="119"
          height="42"
          rx="10"
          fill="#161e29"
          opacity=".8"
        />
        <text
          x="540"
          y="54"
          textAnchor="end"
          fontFamily="monospace"
          fontSize="25"
        >
          00:0{Math.floor(f / 30)}
        </text>
        <rect
          x="25"
          y="966"
          width="120"
          height="37"
          rx="18"
          fill="#161e29"
          opacity=".8"
        />
        <circle
          cx="45"
          cy="984"
          r="7"
          fill="#ff4356"
          opacity={f % 30 < 22 ? 1 : 0.4}
        />
        <text x="62" y="993" fontSize="23">
          REC
        </text>
      </g>
    </g>
  );
}
