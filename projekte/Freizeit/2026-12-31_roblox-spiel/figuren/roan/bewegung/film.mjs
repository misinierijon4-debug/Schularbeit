// Zeichnet eine Szene aus ausgeben.luau mit three.js. Näherung, kein Bild aus Roblox.
// Start: node film.mjs <szene.json> <ziel.mp4 oder bogen.jpg> <Roan_Bewegt.glb> <Ordner von three> [schritt=1] [von=0] [bis=…] [nur=lampe|seite] [breite=720] [spalten=5]
// Ein .jpg ergibt einen Bogen mit Einzelbildern (alle `schritt` Bilder), ein .mp4 das Video.
import { createRequire } from "module";
import { spawn, execFileSync } from "child_process";
import fs from "fs";
import http from "http";
import path from "path";
const { chromium } = createRequire(import.meta.url)("playwright");

const [szene, ziel, glb, three, ...rest] = process.argv.slice(2);
const o = Object.fromEntries(rest.map((a) => a.split("=")));
const daten = JSON.parse(fs.readFileSync(szene));
const hier = path.dirname(new URL(import.meta.url).pathname);
const orte = { "/": `${hier}/buehne.html`, "/roan.glb": glb, "/szene.json": szene };
const art = { ".html": "text/html", ".js": "text/javascript", ".json": "application/json" };
const server = http
	.createServer((q, a) => {
		const u = q.url.split("?")[0];
		const datei = orte[u] || (u.startsWith("/three/") ? path.join(three, u.slice(7)) : null);
		if (!datei || !fs.existsSync(datei)) return a.writeHead(404).end();
		a.writeHead(200, { "content-type": art[path.extname(datei)] || "application/octet-stream" });
		fs.createReadStream(datei).pipe(a);
	})
	.listen(0);
const port = server.address().port;
const browser = await chromium.launch({ args: ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"] });
const breite = +(o.breite || 720);
const seite = await browser.newPage({ viewport: { width: breite, height: breite } });
seite.on("console", (m) => m.type() === "error" && console.log("Seite:", m.text()));
seite.on("pageerror", (e) => { console.log("Fehler:", e.message); process.exit(1); });
await seite.goto(`http://localhost:${port}/?breite=${breite}&nur=${o.nur || ""}`);
await seite.waitForFunction(() => window.bereit, null, { timeout: 60000 });
const schritt = +(o.schritt || 1);
const nummern = [];
for (let i = +(o.von || 0); i < Math.min(+(o.bis || 1e9), daten.bilder.length); i += schritt) nummern.push(i);
const zeit = Date.now();
if (ziel.endsWith(".mp4")) {
	const ff = spawn("ffmpeg", ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", "30", "-c:v", "mjpeg", "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", ziel], { stdio: ["pipe", "inherit", "inherit"] });
	for (const i of nummern) ff.stdin.write(Buffer.from(await seite.evaluate((n) => window.zeichne(n), i), "base64"));
	ff.stdin.end();
	await new Promise((f) => ff.on("close", f));
} else {
	const ordner = `${ziel}_einzeln`;
	fs.rmSync(ordner, { recursive: true, force: true });
	fs.mkdirSync(ordner, { recursive: true });
	let k = 0;
	for (const i of nummern) fs.writeFileSync(`${ordner}/${String(k++).padStart(4, "0")}.jpg`, Buffer.from(await seite.evaluate((n) => window.zeichne(n), i), "base64"));
	const sp = Math.min(+(o.spalten || 5), k);
	execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-framerate", "1", "-i", `${ordner}/%04d.jpg`, "-vf", `tile=${sp}x${Math.ceil(k / sp)}:padding=4`, "-frames:v", "1", "-update", "1", "-q:v", "3", ziel]);
	fs.rmSync(ordner, { recursive: true, force: true });
}
console.log(ziel, nummern.length, "Bilder", ((Date.now() - zeit) / 1000).toFixed(0), "s");
await browser.close();
server.close();
