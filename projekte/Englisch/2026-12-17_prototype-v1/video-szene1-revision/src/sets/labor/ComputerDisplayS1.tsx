/**
 * The Creation / fictional diegetic computer art.
 * All cues are in shot-local frames. The title, alert and desk miniature share a single
 * visual language. No change to dialogue, scene boundaries, fictional text, or sound files.
 */
type InsertMode = "boot" | "error";
export type LabDisplayModeS1 = "standby" | "ready" | "boot" | "sync" | "error";

type InsertProps = { mode: InsertMode; frame: number; frames: number };
type LabProps = {
  mode: LabDisplayModeS1;
  frame: number;
  frames?: number;
};

const monospace = "'DejaVu Sans Mono', Consolas, monospace";
const green = {
  ink: "#b9f5d9",
  edge: "#57bfaa",
  subdued: "#6eb6a5",
  rail: "#214c47",
  field: "#07171a",
  shell: "#040c10",
  band: "#0d2428",
};
const red = {
  ink: "#ffc4af",
  edge: "#ff886e",
  subdued: "#ce998c",
  rail: "#563331",
  field: "#1d171a",
  shell: "#0f1015",
  band: "#302124",
};
type Palette = typeof green;

const unit = (f: number, from: number, to: number) =>
  Math.max(0, Math.min(1, (f - from) / Math.max(1, to - from)));
const ellipsis = (f: number, from: number, by: number) =>
  ".".repeat(Math.min(3, Math.max(0, Math.floor((f - from) / by))));

const bootSteps = [
  [0, 0],
  [5, 6],
  [10, 11],
  [17, 26],
  [25, 28],
  [31, 43],
  [39, 67],
  [44, 71],
  [53, 89],
  [56, 95],
  [59, 100],
] as const;

export function computerBootStateS1(frame: number, frames = 72) {
  // 72 frames in the approved cut: type legibly, break rhythm once, then let the title hold.
  const f = unit(frame, 0, frames - 1) * 71;
  let amount = 0;
  for (let i = 1; i < bootSteps.length; i++) {
    const [a, u] = bootSteps[i - 1];
    const [b, v] = bootSteps[i];
    amount = Math.floor(u + (v - u) * unit(f, a, b));
    if (f < b) break;
  }
  return {
    f,
    amount,
    status: "INITIALIZING".slice(0, Math.min(12, 1 + Math.floor(f / 1.05))),
    title: "PROTOTYPE V-1".slice(0, Math.min(13, Math.max(0, 1 + Math.floor((f - 15) / 1.82)))) +
      ellipsis(f, 37, 5),
  };
}

function InsertChrome({
  palette: col,
  category,
}: {
  palette: Palette;
  category: "STARTUP" | "DIAGNOSTICS";
}) {
  return (
    <>
      <rect width="1600" height="900" fill={col.shell} />
      <path d="M75 66H1525V834H75Z" fill={col.field} />
      <path d="M75 66H1525V159H75Z" fill={col.band} />
      <path d="M75 66H1525V834H75ZM75 159H1525" fill="none" stroke={col.rail} strokeWidth="2" />
      {[125, 145, 165].map((x, i) => (
        <circle key={x} cx={x} cy="115" r="4.3" fill={i === 0 ? col.edge : col.subdued} opacity={i === 0 ? 1 : .65} />
      ))}
      <text x="202" y="126" fontSize="28" fill={col.ink} letterSpacing="3">V / 01</text>
      <text x="1471" y="125" textAnchor="end" fontSize="23" fill={col.subdued} letterSpacing="2.7">
        {category}
      </text>
      <path d="M123 738H1478" stroke={col.rail} strokeWidth="2" />
      <text x="125" y="796" fontSize="23" fill={col.subdued} letterSpacing="2.8">LOCAL STATION 04</text>
    </>
  );
}

function TitleGraphic({ frame, frames }: Omit<InsertProps, "mode">) {
  const { f, amount, status, title } = computerBootStateS1(frame, frames);
  const c = green;
  const intro = amount < 20 ? .64 + unit(f, 1, 13) * .36 : 1;
  const cursorX = title ? 139 + title.length * 69.45 : 137;
  const cursor = !title || f < 52 || f % 22 < 14;
  return (
    <>
      <InsertChrome palette={c} category="STARTUP" />
      <text x="136" y="322" fontSize="42" fontWeight="500" fill={c.subdued} letterSpacing="6" opacity={intro}>
        {status}
      </text>
      <text x="133" y="487" fontSize="115" fontWeight="700" fill={c.ink}>
        {title}
      </text>
      <rect x={cursorX} y="518" width="49" height="7" fill={c.edge} opacity={cursor ? 1 : .22} />
      <rect x="134" y="648" width="1350" height="6" fill={c.rail} />
      <rect x="134" y="648" width={13.5 * amount} height="6" fill={c.edge} />
      <rect x={131 + 13.5 * amount} y="640" width="6" height="22" fill={c.ink} />
      <text x="135" y="699" fontSize="23" letterSpacing="3.1" fill={c.subdued}>BOOT SEQUENCE</text>
      <text x="1483" y="699" textAnchor="end" fontSize="34" fill={c.ink}>{amount}%</text>
      <text x="1476" y="796" textAnchor="end" fontSize="23" letterSpacing="2.6" fill={c.subdued}>
        {amount === 100 ? "BOOT COMPLETE" : "STARTUP IN PROGRESS"}
      </text>
    </>
  );
}

function ErrorGraphic({ frame, frames }: Omit<InsertProps, "mode">) {
  const f = unit(frame, 0, frames - 1) * 47;
  const c = red;
  // The existing electronic note at f1 announces the fault; the lower note at f7
  // completes the word on the next line. Forty frames keep the full alert readable.
  const fault = "SPEECH MODULE".slice(0, Math.min(13, 3 + Math.floor(f * 3)));
  const state = "UNRESPONSIVE".slice(0, Math.min(12, Math.max(0, Math.floor((f - 3) * 3))));
  const locked = f >= 7;
  const cursorX = 134 + (state.length || fault.length) * 63.2;
  const cursorY = state ? 607 : 435;
  return (
    <>
      <InsertChrome palette={c} category="DIAGNOSTICS" />
      <rect x="135" y="246" width="179" height="47" fill={c.band} />
      <rect x="135" y="246" width="4" height="47" fill={c.edge} />
      <text x="152" y="279" fontSize="34" fontWeight="700" fill={c.edge} letterSpacing="2">ERROR:</text>
      <text x="132" y="412" fontSize="105" fontWeight="700" fill={c.ink}>{fault}</text>
      <text x="132" y="558" fontSize="105" fontWeight="700" fill={c.edge}>{state}</text>
      <rect x={cursorX} y={cursorY} width="45" height="6" fill={c.edge} opacity={f % 23 < 14 ? .9 : .2} />
      <path d="M134 659H1479" stroke={c.rail} strokeWidth="2" />
      <path
        d={locked ? "M134 659H288L308 641L327 674L347 659H1479" : "M134 659H288L303 651L318 666L331 659H1479"}
        stroke={c.edge}
        opacity={locked ? .83 : .58}
        fill="none"
        strokeWidth="2.6"
      />
      <text x="1476" y="796" textAnchor="end" fontSize="23" fill={c.subdued} letterSpacing="2.6">
        {locked ? "NO RESPONSE" : "READING MODULE"}
      </text>
    </>
  );
}

export function ComputerInsertS1(props: InsertProps) {
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      width="1920"
      height="1080"
      viewBox="0 0 1600 900"
      fontFamily={monospace}
      role="img"
      aria-label={props.mode === "boot"
        ? "INITIALIZING PROTOTYPE V-1..."
        : "ERROR: SPEECH MODULE UNRESPONSIVE"}
    >
      {props.mode === "boot" ? <TitleGraphic {...props} /> : <ErrorGraphic {...props} />}
    </svg>
  );
}

/**
 * A compact recomposition of the cards for Tisch.Laptop's existing 170×99 panel.
 * Keep the baseline readable in a room-size shot: mode/number before cosmetic detail.
 */
export function LabDisplayS1({ mode, frame, frames = 72 }: LabProps) {
  const c = mode === "error" ? red : green;
  const boot = computerBootStateS1(frame, frames);
  const isSync = mode === "sync";
  const isBoot = mode === "boot";
  const isError = mode === "error";
  const data = isSync ? 4 : isBoot ? boot.amount : mode === "ready" ? 100 : 0;
  const heading = isSync ? "MOTOR SYNC" : mode === "ready" ? "MOTOR CORTEX" : isError ? "ERROR:" : "NEXUS / 01";
  const readout = isSync ? "4%" : isBoot ? "PROTOTYPE V-1" : isError ? "SPEECH MODULE" : mode === "ready" ? "READY" : "STANDBY";
  const heldPulse = frame % 28 < 16 ? 1 : .48;
  return (
    <svg viewBox="0 0 170 99" width="170" height="99" fontFamily={monospace}>
      <rect width="170" height="99" fill={c.field} />
      <rect width="170" height="17" fill={c.band} />
      <path d="M0 17H170M11 79H159" fill="none" stroke={c.rail} strokeWidth=".8" />
      {[8, 14, 20].map((x, i) => (
        <circle key={x} cx={x} cy="8" r="1.14" fill={i === 0 ? c.edge : c.subdued} opacity={i === 0 ? heldPulse : .65} />
      ))}
      <text x="30" y="11.5" fontSize="6.9" fill={c.ink} letterSpacing=".35">V / 01</text>
      <text x="159" y="11.5" fontSize="5.6" fill={c.subdued} textAnchor="end">STATION 04</text>
      <text x="11" y="32" fill={c.subdued} fontSize={isError ? 10 : 8.5} fontWeight={isError ? 700 : 400} letterSpacing=".85">{heading}</text>
      <text
        x="11"
        y={isError ? 47 : 57}
        fill={c.ink}
        fontSize={isSync ? 25 : isBoot ? 15.1 : isError ? 12.5 : 17}
        fontWeight={700}
      >{readout}</text>
      {isError ? (
        <text x="11" y="65" fill={c.edge} fontSize="12.5" fontWeight={700}>UNRESPONSIVE</text>
      ) : (
        <>
          <rect x="11" y="67" width="148" height="3" rx="1" fill={c.rail} />
          <rect x="11" y="67" width={148 * data / 100} height="3" rx="1" fill={c.edge} />
          {data === 0 && <rect x="11" y="64" width="2.5" height="8" fill={c.edge} opacity={heldPulse} />}
        </>
      )}
      <text x="11" y="91" fill={c.subdued} fontSize="6.8" letterSpacing=".65">
        {isSync ? "CALIBRATION" : isError ? "NO RESPONSE" : isBoot ? `BOOT SEQUENCE / ${data}%` : mode === "ready" ? "MOTOR READY" : "AWAITING START"}
      </text>
      <path d="M151 91V89M155 91V86M159 91V83" stroke={c.edge} strokeWidth="1.35" opacity={isError ? .31 : .77} />
    </svg>
  );
}
