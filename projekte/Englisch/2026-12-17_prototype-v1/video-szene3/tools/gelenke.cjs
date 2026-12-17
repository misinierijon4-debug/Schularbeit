// Prüfung der Animationskurven je Frame, ohne Rasterung
const fs = require("node:fs");
const { buildSync } = require("esbuild");
const result = buildSync({
  stdin: {
    resolveDir: process.cwd() + "/src",
    loader: "tsx",
    contents: fs.readFileSync("src/Bild.tsx", "utf8"),
  },
  jsx: "automatic",
  platform: "node",
  bundle: true,
  write: false,
  format: "cjs",
});
const mod = { exports: {} };
new Function("module", "exports", "require", result.outputFiles[0].text)(
  mod,
  mod.exports,
  require,
);
let stats = {},
  prev = {};
for (const { s, len } of require("../src/cues.json")) {
  prev = {};
  for (let f = 0; f < len; f++) {
    const { actors, insert } = mod.exports.regie(s, f);
    if (insert) continue;
    for (const a of actors) {
      const rad = (a.lean * Math.PI) / 180;
      for (const sign of [-1, 1]) {
        const key = s + a.r + (sign === 1 ? "R" : "L");
        const [x, y] = sign === 1 ? a.right : a.left;
        const sx = a.x + sign * 83 * Math.cos(rad) + 207 * Math.sin(rad),
          sy = a.y + sign * 83 * Math.sin(rad) - 207 * Math.cos(rad) - a.breath;
        const span = Math.round(Math.hypot(x - sx, y - sy)),
          speed = prev[key]
            ? Math.round(Math.hypot(x - prev[key][0], y - prev[key][1]))
            : 0;
        const row = (stats[key] ??= { span: 0, speed: 0 });
        if (row.span < span) Object.assign(row, { span, frame: f });
        if (row.speed < speed) Object.assign(row, { speed, at: f });
        prev[key] = [x, y];
      }
    }
  }
}
console.table(
  Object.fromEntries(
    Object.entries(stats).filter(([k, e]) => e.span > 253 || e.speed > 26),
  ),
);
