// Rendert die Szenen aus ausgeben.luau: node film.js <Datenordner> <video|bogen> <Szene> [Schrittweite] [Winkel]
// video = MP4 mit 30 Bildern je Sekunde, bogen = Einzelbilder zum Prüfen. Braucht three, playwright und ffmpeg.
const http = require('http'), fs = require('fs'), path = require('path'), { spawn } = require('child_process');
const { chromium } = require('playwright');
const [daten, art, szene, weite = '3', winkel] = process.argv.slice(2);
const orte = { '/three/': path.dirname(path.dirname(require.resolve('three', { paths: [daten, __dirname] }))), '/studio/': path.join(__dirname, '../Studio'), '/daten/': daten, '/': __dirname };
const typ = { '.js': 'text/javascript', '.html': 'text/html', '.jpg': 'image/jpeg', '.png': 'image/png', '.json': 'application/json' };
const server = http.createServer((q, a) => {
  const u = decodeURIComponent(q.url), k = Object.keys(orte).find((k) => u.startsWith(k)), f = path.join(orte[k], u.slice(k.length));
  if (!fs.existsSync(f)) { a.statusCode = 404; return a.end(); }
  a.setHeader('content-type', typ[path.extname(f)] || 'application/octet-stream'); fs.createReadStream(f).pipe(a);
});
(async () => {
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const video = art === 'video', [B, H] = video ? [1280, 720] : [480, 360];
  const p = await b.newPage({ viewport: { width: B, height: H } });
  p.on('pageerror', (e) => { console.error(e); process.exit(1); });
  await p.goto(`http://127.0.0.1:${server.address().port}/film.html`); await p.waitForFunction('window.fertig', null, { timeout: 60000 });
  const n = await p.evaluate(([s, b, h]) => lade(s, b, h), [szene, B, H]);
  const ziel = path.join(daten, szene + (video ? '.mp4' : `_bogen${winkel || ''}.jpg`)), schritt = video ? 1 : +weite;
  const spalten = 8, bilder = Math.ceil(n / schritt);
  const aus = video ? ['-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '20', '-movflags', '+faststart']
    : ['-vf', `tile=${spalten}x${Math.ceil(bilder / spalten)}`, '-frames:v', '1', '-q:v', '3'];
  const ff = spawn('ffmpeg', ['-loglevel', 'error', '-y', '-f', 'image2pipe', '-framerate', '30', '-c:v', 'mjpeg', '-i', '-', ...aus, ziel], { stdio: ['pipe', 'inherit', 'inherit'] });
  for (let i = 0; i < n; i += schritt) {
    const s = await p.evaluate(([i, w]) => { zeichne(i, w ? { winkel: +w } : null); return document.querySelector('canvas').toDataURL('image/jpeg', 0.95); }, [i, winkel]);
    if (!ff.stdin.write(Buffer.from(s.split(',')[1], 'base64'))) await new Promise((ok) => ff.stdin.once('drain', ok));
  }
  ff.stdin.end(); await new Promise((ok) => ff.on('close', ok)); await b.close(); server.close(); console.log(ziel, bilder, 'Bilder');
})();
