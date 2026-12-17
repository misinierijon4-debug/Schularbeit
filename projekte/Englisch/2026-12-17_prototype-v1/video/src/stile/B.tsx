import { grundPose } from "../figuren/typen";
import type { Gesicht } from "./A";
export function B({ pose, nacht: n }: Gesicht) {
  const p = { ...grundPose, ...pose },
    ink = n ? "#070f22" : "#211d33",
    skin = n ? "#28607a" : "#ef9b67",
    shade = n ? "#162845" : "#ce5b43",
    light = n ? "#60efd9" : "#fff4d8";
  return (
    <g fill={ink}>
      <path
        fill={skin}
        d="M-78 -68H78V26Q78 69 26 96Q0 108 -26 96Q-78 69 -78 26Z"
      />
      {n && (
        <path
          fill={light}
          d="M-76 41Q0 85 77 19Q76 73 21 98Q0 107 -26 96Q-67 72 -76 41"
        />
      )}
      {[-1, 1].map((s) => (
        <g key={s} transform={"scale(" + s + " 1)"}>
          <circle cx="76" cy="12" r="15" fill={skin} />
          <g transform={"translate(34 0) scale(1 " + p.augenOffen + ")"}>
            <path
              fill={n ? "#abfff1" : "#fff5dc"}
              d="M-21 4Q-4 -21 20 -4Q14 12 -21 4"
            />
            <circle cx={s * p.blickX * 9} cy={p.blickY * 2 - 1} r="6.8" />
            <circle
              cx={s * p.blickX * 9 + 2}
              cy={p.blickY * 2 - 3}
              r="2"
              fill={light}
            />
          </g>
          {p.augenOffen < 0.2 && (
            <path
              d="M14 0Q35 8 54 0"
              fill="none"
              stroke={ink}
              strokeWidth="4"
            />
          )}
          <path
            transform={
              "translate(34 " +
              (-19 - p.brauenHoehe * 10) +
              ") rotate(" +
              p.brauenWinkel * 28 +
              ")"
            }
            d="M-23 -3L13 -6L25 1L-21 6Z"
          />
        </g>
      ))}
      <path fill={shade} d="M3 9L-12 38L9 38Z" />
      <g transform={"translate(0 60) scale(" + p.mundBreite + " 1)"}>
        <path fill={shade} d="M-15 3H15Q0 17 -15 3" />
        <path
          d={`M-23 0Q0 ${-4 - p.mundKurve * 12} 23 0Q0 ${4 + p.mundOffen * 55} -23 0`}
        />
      </g>
      <path d="M-76 5Q-87 -9 -86 -32C-114 -40 -109 -77 -91 -82C-102 -114 -72 -132 -54 -125C-44 -153 -6 -152 6 -139C24 -159 64 -146 64 -128C91 -131 106 -108 94 -89C118 -71 101 -42 89 -40L76 4L62 -51Q32 -42 47 -78Q14 -82 27 -57Q44 -33 17 -23C30 -51 5 -45 2 -73Q-41 -63 -24 -37Q-54 -37 -50 -65L-65 -43Z" />
      <path
        fill={n ? "#f89953" : "#553248"}
        d="M-84 -85Q-81 -124 -42 -111Q-51 -133 -18 -132Q-37 -122 -29 -98Q-68 -111 -84 -85"
      />
    </g>
  );
}
