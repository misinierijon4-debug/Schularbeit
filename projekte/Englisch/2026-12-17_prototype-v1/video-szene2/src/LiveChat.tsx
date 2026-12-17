// Die Handykamera und ihr Freeze bewegen sich unabhängig vom Livechat.
// Koordinaten im 580 × 1031 großen Telefon; kein Browser-State / keine Timer.
type Viewer = 'oddrelay' | 'bytebat' | 'mossloop' | 'chipcrumb';
type Comment = readonly [at: number, who: Viewer, message: string, width: number];
const palette: Record<Viewer, string> = {
  oddrelay: '#a8d7f0', bytebat: '#e9b9f4', mossloop: '#a8e1c4', chipcrumb: '#f5cb91',
};
// Eingehende Antworten folgen dem NPC-, Buffering- und Render-Satz. Zurück im
// Feed (2.07) haben die Zuschauer V-1s Frage aus der vorigen Einstellung gehört.
const discovery: readonly Comment[] = [
  [-.10, 'oddrelay', 'where are you guys?', 430],
  [.29, 'bytebat', 'is this an NPC?', 355],
  [.44, 'oddrelay', 'thought my wifi died', 430],
  [.72, 'chipcrumb', 'still rendering lol', 385],
  [.87, 'mossloop', 'ask him his name', 377],
];
const playback: readonly Comment[] = [
  [-.10, 'mossloop', 'he said friend :(', 369],
  [.36, 'chipcrumb', 'got the clip', 290],
  [.57, 'mossloop', "don't send that", 346],
  [.80, 'oddrelay', 'he looks scared', 350],
];
const ease = (v: number) => {
  const n = Math.min(1, Math.max(0, v));
  return n * n * (3 - 2 * n);
};

/** Inside Portrait's translate(left,top). t is shot-local progress [0..1]. */
export function LiveChat({repeat, t}: {repeat: boolean; t: number}) {
  const comments = repeat ? playback : discovery;
  // 6/7-frame entrances. Frame-indexed interpolation works during random-access
  // renders and while the clip marker freezes the underlying video camera.
  const span = repeat ? .031 : .024;
  const arrivals = comments.map(([at]) => ease((t - at) / span));
  return <g fontFamily="DejaVu Sans, Arial, sans-serif" textAnchor="start">
    {comments.map(([at, who, message, width], i) => {
      const entered = arrivals[i];
      if (!entered || t < at) return null;
      const pushed = arrivals.slice(i + 1).reduce((a, b) => a + b, 0);
      if (pushed >= 1.999) return null;
      const opacity = entered * (1 - .13 * Math.min(1, pushed)) * (1 - ease(pushed - 1));
      const y = 832 - 83 * pushed + 16 * (1 - entered);
      return <g key={`${who}-${at}`} opacity={opacity}
        transform={`translate(${32 - 9 * (1 - entered)} ${y})`}>
        <rect x="0" y="0" width={width} height="75" rx="13" fill="#14202b" fillOpacity=".93"/>
        <rect x="11" y="12" width="4" height="50" rx="2" fill={palette[who]}/>
        <text x="25" y="24" fontSize="20" fill={palette[who]} fontWeight="600">@{who}</text>
        <text x="24" y="61" fontSize="32" fill="#faf8f2" fontWeight="700">{message}</text>
      </g>;
    })}
  </g>;
}
