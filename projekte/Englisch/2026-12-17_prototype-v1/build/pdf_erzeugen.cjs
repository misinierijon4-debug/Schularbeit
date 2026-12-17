// Macht aus drehbuch.md und aufnahmeplan.md gut lesbare PDFs (pandoc -> HTML -> Chromium).
// Aufruf aus dem Projektordner:  node build/pdf_erzeugen.cjs
// Braucht pandoc und Playwright (in der Cloud-Umgebung vorinstalliert).

const { execFileSync } = require("child_process");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { chromium } = require("playwright");

const ORDNER = path.resolve(__dirname, "..");
const AUFTRAEGE = [
  // Im Drehbuch sind alle Tabellen kürzer als eine Seite: nie zerreißen.
  { md: "drehbuch.md", pdf: "Prototype_V-1_Script_v4_Animation.pdf", titel: "Prototype V-1 – Animation Script v4", lang: "en",
    extraCss: "table { break-inside: avoid; }" },
  { md: "aufnahmeplan.md", pdf: "Prototype_V-1_Aufnahmeplan.pdf", titel: "Prototype V-1 – Aufnahmeplan", lang: "de", extraCss: "" },
];

const CSS = `
@page { size: A4; margin: 16mm 15mm 18mm 15mm; }
html { font-family: Carlito, "DejaVu Sans", sans-serif; font-size: 10.5pt; line-height: 1.45; color: #1d1d1f; }
body { margin: 0; }
h1 { font-size: 26pt; letter-spacing: 0.04em; margin: 0 0 4pt; }
h2 { font-size: 15pt; margin: 18pt 0 6pt; border-bottom: 2px solid #1d1d1f; padding-bottom: 3pt; break-after: avoid; }
h2[id^="scene-"] { break-before: page; font-size: 18pt; }
h3 { font-size: 12pt; margin: 14pt 0 4pt; break-after: avoid; }
h4 { font-size: 9.5pt; margin: 12pt 0 3pt; padding: 3pt 6pt; background: #eceef1; border-left: 4px solid #3a7bd5;
     font-family: "JetBrains Mono", "DejaVu Sans Mono", monospace; break-after: avoid; }
p { margin: 4pt 0; }
ul { margin: 3pt 0; padding-left: 16pt; }
li { margin: 1pt 0; }
blockquote { margin: 3pt 0 8pt 28pt; padding: 0; font-family: "DejaVu Sans Mono", monospace;
             font-size: 9.6pt; break-inside: avoid; }
blockquote p { margin: 0; }
h1 + p + p + blockquote, h1 + p + p + blockquote + blockquote,
blockquote:has(strong:first-child) { font-family: Carlito, sans-serif; font-size: 10.5pt; margin-left: 0;
             padding: 6pt 9pt; background: #f6f6f7; border-left: 4px solid #999; }
p:has(+ blockquote) { break-after: avoid; margin-top: 8pt; }
p > strong:first-child { letter-spacing: 0.02em; }
table { border-collapse: collapse; width: 100%; margin: 6pt 0 10pt; font-size: 8.8pt; }
th, td { border: 1px solid #c9cbd0; padding: 3pt 5pt; vertical-align: top; text-align: left; }
th { background: #eceef1; }
tr { break-inside: avoid; }
code { font-family: "JetBrains Mono", "DejaVu Sans Mono", monospace; font-size: 0.88em; background: #f1f2f4; padding: 0 2pt; }
hr { border: none; border-top: 1px solid #c9cbd0; margin: 12pt 0; }
input[type=checkbox] { margin-right: 4pt; }
td code { white-space: nowrap; }
`;

async function main() {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "pdf-"));
  const browser = await chromium.launch();
  try {
    for (const a of AUFTRAEGE) {
      const html = path.join(tmp, a.md.replace(/\.md$/, ".html"));
      const css = path.join(tmp, "stil.css");
      fs.writeFileSync(css, CSS + "\n" + a.extraCss);
      execFileSync("pandoc", [
        path.join(ORDNER, a.md), "-f", "gfm", "-t", "html5", "-s", "--embed-resources",
        "--css", css, "--metadata", `title=${a.titel}`, "--metadata", `lang=${a.lang}`,
        "--variable", "pagetitle=" + a.titel, "-o", html,
      ]);
      // pandoc setzt den Titel zusätzlich als Überschrift ein: die brauchen wir nicht
      let inhalt = fs.readFileSync(html, "utf8").replace(/<header id="title-block-header">[\s\S]*?<\/header>/, "");
      fs.writeFileSync(html, inhalt);
      const seite = await browser.newPage();
      await seite.goto("file://" + html);
      await seite.pdf({
        path: path.join(ORDNER, a.pdf),
        format: "A4",
        printBackground: true,
        displayHeaderFooter: true,
        headerTemplate: "<div></div>",
        footerTemplate: `<div style="font-family: Carlito, sans-serif; font-size: 7.5pt; color: #777; width: 100%; padding: 0 15mm; display: flex; justify-content: space-between;"><span>${a.titel}</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>`,
        margin: { top: "16mm", bottom: "18mm", left: "15mm", right: "15mm" },
      });
      await seite.close();
      console.log("geschrieben:", a.pdf);
    }
  } finally {
    await browser.close();
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

main().catch((e) => { console.error(e); process.exit(1); });
