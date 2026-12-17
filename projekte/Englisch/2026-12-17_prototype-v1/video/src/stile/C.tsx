import type { Gesicht } from "./A";
import { grundPose } from "../figuren/typen";
export function C({ pose, nacht: n }: Gesicht) {
  const p = { ...grundPose, ...pose },
    k = "#090913",
    base = n ? "#347b90" : "#ffce98",
    shadow = n ? "#21203c" : "#b04941",
    lit = n ? "#82fff3" : "#fff0c4";
  return (
    <g fill={k} strokeLinejoin="round">
      <path
        stroke={k}
        strokeWidth="6"
        fill={base}
        d="M-73 -94L73 -94L69 1Q99 -23 81 27L66 34L56 72L18 105H-18L-56 72L-66 34L-81 27Q-99 -23 -69 1Z"
      />
      <path
        fill={shadow}
        d="M-70 -67H66L69 2L58 21L63 15L54 69L18 102H-17L-51 72L-16 90L19 87L39 66L32 51L54 24L21 22L37 15L14 0L6 9L17 37L1 46L-16 38L-3 36L-1 -5L-28 -29L-65 -12Z"
      />
      <path
        fill="url(#dots)"
        d="M-69 -52L59 -68L62 -20L-13 -21L-66 5ZM-64 27L-30 41L-18 83L-53 68ZM22 27L60 21L38 53Z"
      />
      <path
        fill={lit}
        d="M-59 13L-23 16L-48 21L-33 32ZM-8 9L-6 34L-14 35ZM-19 76L14 76L-5 82Z"
      />
      {n && (
        <path
          fill={lit}
          d="M-58 58L-21 91L14 90L52 64L17 102H-16ZM22 25L60 14L34 36L43 25ZM-4 30L15 37L-11 38Z"
        />
      )}
      {[-1, 1].map((s) => (
        <g key={s} transform={"scale(" + s + " 1)"}>
          <path
            opacity={Math.min(1, p.augenOffen * 2)}
            d="M9 2L18 -13L53 -16L63 -8L51 7L33 13L53 5L12 7Z"
          />
          <g transform={"translate(32 0) scale(1 " + p.augenOffen + ")"}>
            <path
              d="M-20 4Q-4 -14 21 -5L13 5L-4 8Z"
              fill={n ? "#acfff7" : "#fff9e6"}
            />
            <g
              transform={
                "translate(" + s * p.blickX * 9 + " " + p.blickY * 2 + ")"
              }
            >
              <circle r="8.5" />
              <circle cx="-3" cy="-2" r="2.4" fill="white" />
            </g>
            <path d="M-22 4Q-5 -18 25 -6L15 -4Q-5 -10 -22 4" />
          </g>
          {p.augenOffen < 0.3 && (
            <path d="M8 1Q30 8 58 -3Q35 13 8 1Z" fill={k} />
          )}
          <path
            transform={
              "translate(31 " +
              (-17 - p.brauenHoehe * 13) +
              ") rotate(" +
              p.brauenWinkel * 31 +
              ")"
            }
            d="M-24 -5L11 -8L30 1L12 -1L-19 7L-26 -1L-18 1Z"
          />
          <path d="M16 12L38 15L27 16ZM45 10L63 2L54 9ZM71 7L82 1L73 21Z" />
        </g>
      ))}
      <path d="M-2 9L4 29L15 37L6 35ZM-15 38L-7 38L0 43L12 39L1 46ZM-60 39L-46 60L-51 58Z" />
      <g transform={"translate(0 61) scale(" + p.mundBreite + " 1)"}>
        <path fill={shadow} d="M-24 0L-6 -5L0 -3L7 -5L23 0L8 9H-10Z" />
        <path
          d={`M-26 1L-8 -2L0 0L9 -2L26 1Q0 ${5 + 52 * p.mundOffen} -26 1`}
        />
        <path d="M-13 10L12 10L4 13Z" />
      </g>
      <path d="M-70 5L-91 -41L-87 -32Q-112 -53 -89 -89L-103 -76Q-101 -110 -66 -117Q-68 -147 -22 -140L-35 -150Q-9 -157 6 -139Q37 -166 64 -132L48 -139Q97 -127 91 -93L103 -100Q107 -83 94 -65Q107 -41 81 -18L88 -40L69 4L58 -52Q41 -34 55 -23Q29 -29 39 -62L12 -77C12 -57 45 -44 11 -22C29 -48 -11 -51 -4 -78Q-44 -56 -26 -30Q-49 -36 -43 -65L-61 -40L-59 -51Z" />
      <path
        fill={n ? "#ff9b50" : "#65404b"}
        d="M-89 -64Q-88 -115 -47 -107L-57 -101L-36 -103Q-64 -95 -74 -69L-70 -88ZM-51 -117Q-21 -146 -3 -119L-20 -125L-15 -119Q-29 -128 -51 -117ZM2 -103Q40 -134 61 -88L46 -100L51 -91Q28 -113 2 -103ZM46 -126Q94 -112 76 -71L76 -92L71 -83Q76 -104 46 -126Z"
      />
      <path
        d="M-92 -75Q-118 -99 -72 -123M-53 -130Q-36 -166 -1 -141M55 -128Q94 -149 97 -92M-5 -89Q-13 -58 -45 -51"
        stroke={k}
        strokeWidth="2.5"
        fill="none"
      />
    </g>
  );
}
