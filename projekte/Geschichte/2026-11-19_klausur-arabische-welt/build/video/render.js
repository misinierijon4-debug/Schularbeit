// node render.js data.json outdir  -> PNG-Frames + frames.json (Liste: datei, schritt, art)
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => {
  const scenes = JSON.parse(fs.readFileSync(process.argv[2])); const out = process.argv[3]; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1920, height: 1080 } });
  await p.goto('file://' + path.resolve(__dirname, 'render.html')); await p.evaluate(() => document.fonts.ready);
  const frames = []; let year = null; const PS = [0.15, 0.35, 0.55, 0.75, 0.9, 1];
  const total = scenes.reduce((a, s) => a + s.steps.length, 0); let k = 0;
  for (let i = 0; i < scenes.length; i++) for (let j = 0; j < scenes[i].steps.length; j++) {
    const st = scenes[i].steps[j]; if (st.year) year = st.year; k++;
    const sceneNew = j === 0; const page = `${k}/${total}`;
    const animate = sceneNew || !!st.add;
    for (const [n, pr] of (animate ? PS : [1]).entries()) {
      await p.evaluate(([sc, j, pr, y, sn, pg]) => window.show(sc, j, pr, y, sn, pg), [scenes[i], j, pr, year, sceneNew, page]);
      const f = `${out}/f${i.toString().padStart(2, '0')}_${j.toString().padStart(2, '0')}_${n}.png`;
      await p.screenshot({ path: f }); frames.push({ f, i, j, hold: pr === 1 });
    }
  }
  fs.writeFileSync(`${out}/frames.json`, JSON.stringify(frames)); await b.close();
})();
