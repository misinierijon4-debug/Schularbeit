const { chromium } = require('playwright');
(async () => { const b = await chromium.launch(); const p = await b.newPage();
  for (const [src, out] of process.argv.slice(2).reduce((a, x, i, arr) => i % 2 ? a : [...a, [arr[i], arr[i + 1]]], [])) {
    await p.goto('file://' + src); await p.pdf({ path: out, preferCSSPageSize: true, printBackground: true }); }
  await b.close(); })();
