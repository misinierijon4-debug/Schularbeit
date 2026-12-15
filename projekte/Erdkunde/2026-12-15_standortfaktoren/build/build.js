// Baut „Erdkunde_Standortfaktoren_Abid_Yehor.pptx“ (Erdkunde, Abid & Yehor) mit pptxgenjs.
//
//   cd projekte/Erdkunde/2026-12-15_standortfaktoren/build
//   npm install                       # pptxgenjs, react-icons, react, react-dom, sharp
//   python3 karten.py <naturalearth>  # Karten + orte.json (nur nötig, wenn sie fehlen)
//   node build.js                     # schreibt ../Erdkunde_Standortfaktoren_Abid_Yehor.pptx und setzt Morph
//
// Aufbau nach gliederung.md (14 Folien, Morph-Drehbuch). Objekte, die über mehrere Folien
// leben, heißen „!!name“ – PowerPoint verbindet sie beim Übergang „Morphen“.

const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");
const pptxgen = require("pptxgenjs");
const React = require("react");
const ReactDOMServer = require("react-dom/server");
const sharp = require("sharp");
const md = require("react-icons/md");

const HIER = __dirname;
const PROJEKT = path.resolve(HIER, "..");
const REPO = path.resolve(PROJEKT, "../../..");
const ZIEL = path.join(PROJEKT, "Erdkunde_Standortfaktoren_Abid_Yehor.pptx");
const ORTE = JSON.parse(fs.readFileSync(path.join(HIER, "orte.json"), "utf8"));
const bild = (name) => path.join(HIER, name);

// ---------------------------------------------------------------- Theme & Farben
const THEME = {
  name: "Standortfaktoren",
  headFontFace: "Calibri",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1B2733", lt1: "FFFFFF", dk2: "0E2A3B", lt2: "EEF2F5",
    accent1: "1F5F99", // harte Faktoren (blau)
    accent2: "F2A93B", // weiche Faktoren (gelb-orange)
    accent3: "E4572E", // Markierungen
    accent4: "2A7F73", // Abid
    accent5: "7B5EA7", // Yehor
    accent6: "2C5A78", // Land auf der Karte
    hlink: "1F5F99", folHlink: "7B5EA7",
  },
};
const T = THEME.colors;
// Aufhellungen, die das Theme nicht hat
const HELL = {
  hart: "DCE9F5", weich: "FDF0DA", weichText: "8F5400", grau: "5B6B7A",
  grauHell: "A9C1D3", linie: "8796A5", balken: "8AA2B8", rohstoff: "557A2E",
};

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
pres.title = "Standortfaktoren – Warum steht ein Betrieb genau hier?";
pres.subject = "Erdkunde-Referat";
pres.author = "Abid und Yehor";
const C = pres.SchemeColor;
const W = 13.333, H = 7.5;

// ---------------------------------------------------------------- Layouts
const TITEL = { x: 0.6, y: 0.62, w: 12.13, h: 1.1 };
pres.defineSlideMaster({
  title: "Titel dunkel",
  background: { color: T.dk2 },
  objects: [
    // Breite so gewählt, dass Titel und Untertitel links neben Deutschland bleiben (Karte bleibt, wo sie ist)
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 1.5, w: 6.1, h: 2.25, fontSize: 40, bold: true, color: C.background1, valign: "bottom", align: "left", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.6, y: 3.9, w: 6.1, h: 0.85, fontSize: 24, color: HELL.grauHell, valign: "top", align: "left", margin: 0 }, text: "" } },
  ],
});
// Seitenzahl: gleiche Mitte (y = 7,08) wie Namensschild und Quellenzeile, rechts bündig mit dem Titel
const nummer = (farbe) => ({ x: 12.23, y: 6.93, w: 0.5, h: 0.3, fontSize: 12, color: farbe, align: "right", valign: "middle", margin: 0 });
pres.defineSlideMaster({
  title: "Inhalt hell",
  background: { color: T.lt1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", ...TITEL, fontSize: 28, bold: true, color: C.text2, valign: "top", align: "left", margin: 0 }, text: "" } },
  ],
  slideNumber: nummer(HELL.grau),
});
pres.defineSlideMaster({
  title: "Karte dunkel",
  background: { color: T.dk2 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", ...TITEL, fontSize: 28, bold: true, color: C.background1, valign: "top", align: "left", margin: 0 }, text: "" } },
  ],
  slideNumber: nummer(HELL.grauHell),
});

// ---------------------------------------------------------------- Hilfen
const breite = (text, pt) => (text.length * pt * 0.49) / 72; // Calibri fett, grob
// Genauere Textbreite: Zeichenbreiten von Calibri (gemessen an Carlito, metrisch gleich) in 1/1000 Geviert
const ZEICHEN = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~äöüÄÖÜß–·„“…€→";
const BREITE_NORMAL = [226,326,401,498,507,715,682,221,303,303,498,498,250,306,252,386,507,507,507,507,507,507,507,507,507,507,268,268,498,498,498,463,894,579,544,533,615,488,459,631,623,252,319,520,420,855,646,662,517,673,543,459,487,642,567,890,519,487,468,307,386,307,498,498,291,479,525,423,525,498,305,471,525,230,239,455,230,799,525,527,525,525,349,391,335,525,452,715,433,453,395,314,460,314,498,479,527,525,579,662,642,527,498,252,418,418,690,507,905];
const BREITE_FETT = [226,326,438,498,507,729,705,233,312,312,498,498,258,306,267,430,507,507,507,507,507,507,507,507,507,507,276,276,498,498,498,463,898,606,561,529,630,488,459,637,631,267,331,547,423,874,659,676,532,686,563,473,495,653,591,906,551,520,478,325,430,325,498,498,300,494,537,418,537,503,316,474,537,246,255,480,246,813,537,538,537,537,355,399,347,537,473,745,459,474,397,344,475,344,498,494,538,537,606,676,653,555,498,268,435,435,711,507,905];
function textBreite(text, pt, fett = false) {
  const tab = fett ? BREITE_FETT : BREITE_NORMAL;
  let summe = 0;
  for (const z of text) { const i = ZEICHEN.indexOf(z); summe += i >= 0 ? tab[i] : 520; }
  return (summe / 1000) * pt / 72;
}
const schatten = () => ({ type: "outer", color: "000000", blur: 6, offset: 2, angle: 90, opacity: 0.3 });

async function icon(Komponente, farbe = "#FFFFFF") {
  const svg = ReactDOMServer.renderToStaticMarkup(React.createElement(Komponente, { color: farbe, size: 256 }));
  const png = await sharp(Buffer.from(svg)).png().toBuffer();
  return "image/png;base64," + png.toString("base64");
}

function eyebrow(s, text, dunkel = false) {
  s.addText(text, {
    x: 0.6, y: 0.28, w: 7, h: 0.34, fontSize: 14, bold: true, charSpacing: 1,
    color: dunkel ? HELL.grauHell : C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: "!!kapitel",
  });
}

function sprecher(s, name) {
  s.addText(name, {
    shape: pres.shapes.ROUNDED_RECTANGLE, x: 0.6, y: 6.9, w: 1.2, h: 0.36, rectRadius: 0.18,
    fill: { color: name === "Abid" ? C.accent4 : C.accent5 }, color: C.background1,
    fontSize: 14, bold: true, align: "center", valign: "middle", margin: 0, objectName: "!!sprecher",
  });
}

// Quellenzeile unten rechts (Text endet bei x = 12,1). Auf dunklen Kartenfolien liegt sie auf
// einem dunklen Schild, damit sie nicht in den Kartenlinien untergeht; das Schild reicht auch
// unter die Seitenzahl (die das Layout darüber setzt).
function quelle(s, text, dunkel = false, mitNummer = true) {
  const pt = 12;
  if (dunkel) {
    const links = 12.1 - textBreite(text, pt) - 0.15, rechts = mitNummer ? 12.88 : 12.25;
    s.addText(text, {
      shape: pres.shapes.ROUNDED_RECTANGLE, x: links, y: 6.92, w: rechts - links, h: 0.32, rectRadius: 0.08,
      fill: { color: T.dk2, transparency: 10 }, fontSize: pt, color: HELL.grauHell,
      align: "right", valign: "middle", margin: [0, (rechts - 12.1) * 72, 0, 0], objectName: "quelle",
    });
  } else {
    s.addText(text, {
      x: 2.1, y: 6.92, w: 10.0, h: 0.32, fontSize: pt, color: HELL.grau,
      align: "right", valign: "middle", margin: 0, isTextBox: true, objectName: "quelle",
    });
  }
}

function karte(s, rahmen, extra = {}) {
  s.addImage({ path: bild("karte_de.png"), ...rahmen, objectName: "!!karte_de", altText: "Karte von Deutschland und Nachbarländern (Natural Earth, eigene Darstellung)", ...extra });
}
function detailkarte(s, rahmen, extra = {}) {
  s.addImage({ path: bild("karte_detail.png"), ...rahmen, objectName: "!!karte_detail", altText: "Detailkarte Mitte und Westen Deutschlands mit Autobahnen, Flüssen und Städten (Natural Earth, eigene Darstellung)", ...extra });
}
function weltkarte(s, rahmen) {
  s.addImage({ path: bild("karte_welt.png"), ...rahmen, objectName: "!!karte_welt", altText: "Weltkarte; hervorgehoben: Deutschland, Ungarn, Türkei, China, Bangladesch, Äthiopien (Natural Earth, eigene Darstellung)" });
}
function verlauf(s) {
  s.addImage({ path: bild("verlauf_oben.png"), x: 0, y: 0, w: W, h: 2.5, objectName: "!!verlauf", altText: "" });
}

// Zoom: Bildpunkt (fx, fy) des 16:9-Bildes an die Bildschirmstelle (zx, zy), Faktor k.
function zoom(fx, fy, k, zx = W / 2, zy = H / 2) {
  const w = W * k, h = H * k;
  const x = Math.min(0, Math.max(W - w, zx - fx * w));
  const y = Math.min(0, Math.max(H - h, zy - fy * h));
  return { x, y, w, h };
}
const punkt = (rahmen, ort) => ({ x: rahmen.x + ort.fx * rahmen.w, y: rahmen.y + ort.fy * rahmen.h });

// Markierungen auf der Karte (liegen auch außerhalb der Folie, damit sie mit der Karte wandern).
// Jede gibt ihren äußeren Radius (inkl. halber Randlinie) zurück – für den Abstand des Etiketts.
function pin(s, id, p, d = 0.32, farbe = C.accent3) {
  s.addShape(pres.shapes.OVAL, { x: p.x - d / 2, y: p.y - d / 2, w: d, h: d, fill: { color: farbe }, line: { color: "FFFFFF", width: 2.25 }, shadow: schatten(), objectName: "!!" + id });
  return d / 2 + 2.25 / 144;
}
function stadt(s, id, p, d = 0.18) {
  s.addShape(pres.shapes.OVAL, { x: p.x - d / 2, y: p.y - d / 2, w: d, h: d, fill: { color: "FFFFFF" }, line: { color: T.dk2, width: 2 }, objectName: "!!" + id });
  return d / 2 + 2 / 144;
}
function flughafen(s, id, p, flugzeug, d = 0.4) {
  s.addShape(pres.shapes.OVAL, { x: p.x - d / 2, y: p.y - d / 2, w: d, h: d, fill: { color: T.dk2 }, line: { color: "FFFFFF", width: 1.5 }, objectName: "!!" + id });
  s.addImage({ data: flugzeug, x: p.x - d * 0.32, y: p.y - d * 0.32, w: d * 0.64, h: d * 0.64, objectName: "!!" + id + "_icon", altText: "Flughafen" });
  return d / 2 + 1.5 / 144;
}
// Etikett: Lage relativ zum Punkt p ("links", "rechts", "oben", "unten"); r = Radius der Markierung.
// Sichtbarer Abstand zwischen Markierung und Etikett: 0,12" seitlich, 0,10" oben/unten.
function etikett(s, id, text, p, lage, r, pt = 14) {
  const w = breite(text, pt) + 0.3, h = 0.34, seite = r + 0.12, hoehe = r + 0.1;
  let x = p.x + seite, y = p.y - h / 2;
  if (lage === "links") x = p.x - seite - w;
  if (lage === "oben") { x = p.x - w / 2; y = p.y - hoehe - h; }
  if (lage === "unten") { x = p.x - w / 2; y = p.y + hoehe; }
  s.addText(text, {
    shape: pres.shapes.ROUNDED_RECTANGLE, x, y, w, h, rectRadius: 0.08,
    fill: { color: T.dk2, transparency: 10 }, color: C.background1, fontSize: pt, bold: true,
    align: "center", valign: "middle", margin: 0, objectName: "!!" + id,
  });
}
function a14(s, p) {
  s.addText("A14", {
    shape: pres.shapes.ROUNDED_RECTANGLE, x: p.x - 0.32, y: p.y - 0.17, w: 0.64, h: 0.34, rectRadius: 0.06,
    fill: { color: "1F4E9C" }, line: { color: "FFFFFF", width: 1.5 }, color: "FFFFFF", fontSize: 14, bold: true,
    align: "center", valign: "middle", margin: 0, objectName: "!!a14",
  });
}

// Faktor-Kärtchen
function chip(s, id, text, art, x, y, w, h, pt) {
  const hart = art === "hart";
  s.addText(text, {
    shape: pres.shapes.ROUNDED_RECTANGLE, x, y, w, h, rectRadius: h / 2,
    fill: { color: hart ? C.accent1 : C.accent2 }, color: hart ? C.background1 : C.text1,
    fontSize: pt, bold: true, align: "center", valign: "middle", margin: 0, objectName: "!!" + id,
  });
}
// Feld „Harte/Weiche Faktoren“ (wird auf Folie 6 zur Beschriftung im Diagramm)
function feld(s, art, x, y, w, h, pt, solide = false, rand = null) {
  const hart = art === "hart";
  s.addText(hart ? "Harte Faktoren" : "Weiche Faktoren", {
    shape: pres.shapes.ROUNDED_RECTANGLE, x, y, w, h, rectRadius: solide ? 0.1 : 0.2,
    fill: { color: solide ? (hart ? T.dk2 : HELL.weichText) : (hart ? HELL.hart : HELL.weich) },
    color: solide ? C.background1 : (hart ? C.accent1 : HELL.weichText),
    fontSize: pt, bold: true, align: solide ? "center" : "left", valign: solide ? "middle" : "top",
    margin: rand ?? (solide ? 0 : 14), objectName: hart ? "!!feld_hart" : "!!feld_weich",
  });
}

// Kurzbeschreibung der Felder (Folien 3–5, gleicher Text für Morph). Geschützte Leerzeichen ( )
// halten „Kosten und Gewinn“ bzw. „Menschen und Image“ beim Umbruch zusammen.
const INFO_HART = "messbar · wirken direkt auf Kosten und Gewinn";
const INFO_WEICH = "schwer messbar · wirken indirekt über Menschen und Image";

// m4 = Lage im Diagramm auf Folie 6 (Bedeutung nach rechts, Messbarkeit nach oben), so gewählt,
// dass jedes Kärtchen mind. 0,3" Abstand zur Trennlinie und 0,2" zu den Nachbarn hat
const HART = [
  { id: "h_verkehr", t: "Verkehrsanbindung", m4: [0.89, 0.595] },
  { id: "h_flaechen", t: "Verfügbare Flächen", m4: [0.89, 0.75] },
  { id: "h_arbeit", t: "Arbeitskräfte", m4: [0.62, 0.718] },
  { id: "h_steuern", t: "Steuern und Abgaben", m4: [0.89, 0.905] },
  { id: "h_energie", t: "Energiekosten", m4: null },
  { id: "h_rohstoffe", t: "Nähe zu Rohstoffen", m4: null },
  { id: "h_markt", t: "Absatzmarkt", m4: [0.835, 0.43] },
  { id: "h_forschung", t: "Nähe zur Forschung", m4: [0.33, 0.905] },
];
const WEICH = [
  { id: "w_wohnen", t: "Wohnqualität", g: "p", m4: [0.12, 0.47] },
  { id: "w_freizeit", t: "Freizeitwert", g: "p", m4: [0.09, 0.29] },
  { id: "w_kultur", t: "Kulturangebot", g: "p", m4: [0.29, 0.55] },
  { id: "w_schulen", t: "Schulen", g: "p", m4: [0.11, 0.63] },
  { id: "w_mentalitaet", t: "Mentalität", g: "p", m4: [0.48, 0.15] },
  { id: "w_image", t: "Image des Standorts", g: "u", m4: [0.68, 0.13] },
  { id: "w_freundlich", t: "Unternehmensfreundlichkeit", g: "u", m4: [0.51, 0.34] },
];

// Weber-Dreieck: Mittelpunkte
const WEBER = {
  A: { x: 1.9, y: 2.55 }, B: { x: 2.3, y: 6.0 }, M: { x: 6.4, y: 2.65 },
  regulaer: { x: 3.95, y: 3.95 }, roh: { x: 2.75, y: 4.25 }, markt: { x: 5.1, y: 3.4 },
};
function weber(s, f, fabrikIcon, dx = 0) {
  const A = { x: WEBER.A.x + dx, y: WEBER.A.y }, B = { x: WEBER.B.x + dx, y: WEBER.B.y }, M = { x: WEBER.M.x + dx, y: WEBER.M.y };
  const F = { x: f.x + dx, y: f.y };
  const linie = { color: HELL.linie, width: 3 };
  // gleiche Richtung auf allen Folien: A oben links → F, B unten links → F, F → Markt oben rechts
  s.addShape(pres.shapes.LINE, { x: A.x, y: A.y, w: F.x - A.x, h: F.y - A.y, line: { ...linie }, objectName: "!!linie_a" });
  s.addShape(pres.shapes.LINE, { x: B.x, y: F.y, w: F.x - B.x, h: B.y - F.y, flipV: true, line: { ...linie }, objectName: "!!linie_b" });
  s.addShape(pres.shapes.LINE, { x: F.x, y: M.y, w: M.x - F.x, h: F.y - M.y, flipV: true, line: { ...linie }, objectName: "!!linie_m" });
  const roh = (id, text, p) => s.addText(text, {
    shape: pres.shapes.ROUNDED_RECTANGLE, x: p.x - 1.05, y: p.y - 0.35, w: 2.1, h: 0.7, rectRadius: 0.12,
    fill: { color: HELL.rohstoff }, color: "FFFFFF", fontSize: 20, bold: true, align: "center", valign: "middle", margin: 0, objectName: id,
  });
  roh("!!roh_a", "Rohstoff A", A);
  roh("!!roh_b", "Rohstoff B", B);
  s.addText("Absatz-\nmarkt", {
    shape: pres.shapes.OVAL, x: M.x - 0.78, y: M.y - 0.78, w: 1.56, h: 1.56,
    fill: { color: C.accent3 }, color: "FFFFFF", fontSize: 17, bold: true, align: "center", valign: "middle", margin: 0, objectName: "!!markt",
  });
  s.addShape(pres.shapes.OVAL, { x: F.x - 0.5, y: F.y - 0.5, w: 1.0, h: 1.0, fill: { color: T.dk2 }, line: { color: "FFFFFF", width: 2 }, shadow: schatten(), objectName: "!!fabrik" });
  s.addImage({ data: fabrikIcon, x: F.x - 0.3, y: F.y - 0.3, w: 0.6, h: 0.6, objectName: "!!fabrik_icon", altText: "Fabrik" });
}

function notiz(s, wer, zeit, text, klick) {
  s.addNotes(`${wer.toUpperCase()} – ca. ${zeit} min\n\n${text}${klick ? "\n\n" + klick : ""}`);
}

// ================================================================= Folien
async function bauen() {
  const ICON = {
    fabrik: await icon(md.MdFactory),
    flug: await icon(md.MdFlight),
    schirm: await icon(md.MdUmbrella, "#" + T.dk1), // dunkel auf Gelb: besserer Kontrast als Weiß
    euro: await icon(md.MdEuro),
    menschen: await icon(md.MdGroups, "#" + T.dk1),
    lkw: await icon(md.MdLocalShipping),
    zug: await icon(md.MdTrain),
    flaeche: await icon(md.MdCropFree),
  };

  // Kartenrahmen
  const DE_GANZ = { x: 0, y: 0, w: W, h: H };
  const DE_RAUS = { x: W + 0.3, y: 0, w: W, h: H }; // rechts geparkt
  // Fallbeispiele auf der Detailkarte (Bild höchstens ca. 40 Zoll breit: große Bilder zeichnet
  // LibreOffice nicht mehr, und PowerPoint begrenzt die Objektgröße)
  const D = ORTE.detail;
  const DET_HALLE = zoom(D.halle.fx, D.halle.fy, D.sicht_k, 2.6, 3.95);
  const DET_RM = zoom(D.eschborn.fx, D.eschborn.fy, D.sicht_k, 3.55, 4.0);
  // Folie 10: Detailkarte winzig an ihrer Stelle auf der Weltkarte (wächst beim Zoom heraus)
  const dw = D.in_welt.fw * W;
  const DET_IN_WELT = { x: (D.in_welt.fx + D.in_welt.fw / 2) * W - dw / 2, y: (D.in_welt.fy + D.in_welt.fh / 2) * H - (dw * 9) / 32, w: dw, h: (dw * 9) / 16 };
  // Folie 11: Weltkarte 6-fach auf Halle (liegt unter der Detailkarte, sorgt für den Zoom-Eindruck)
  const WELT_ZOOM = { x: 2.6 - D.halle_in_welt.fx * W * 6, y: 3.95 - D.halle_in_welt.fy * H * 6, w: W * 6, h: H * 6 };
  // Folie 13: Detailkarte an ihrer Stelle in der Deutschlandkarte, unsichtbar (blendet beim Rück-Zoom aus)
  const DET_IN_DE = { x: D.in_de.fx * W, y: D.in_de.fy * H, w: D.in_de.fw * W, h: D.in_de.fh * H };

  // Alle Kartenmarkierungen für einen Kartenrahmen setzen
  function markierungen(s, rahmen, art) {
    const daten = art === "uebersicht" ? ORTE.de : ORTE.detail;
    const p = (ort) => punkt(rahmen, daten[ort]);
    if (art === "uebersicht") {
      const r1 = pin(s, "pin_starpark", p("starpark"));
      const r2 = pin(s, "pin_eschborn", p("eschborn"));
      etikett(s, "lbl_starpark", "Star Park Halle", p("starpark"), "rechts", r1);
      etikett(s, "lbl_eschborn", "Eschborn", p("eschborn"), "rechts", r2);
      return;
    }
    let r = stadt(s, "stadt_halle", p("halle"));
    etikett(s, "lbl_halle", "Halle (Saale)", p("halle"), "links", r);
    r = stadt(s, "stadt_leipzig", p("leipzig"));
    etikett(s, "lbl_leipzig", "Leipzig", p("leipzig"), "rechts", r);
    r = flughafen(s, "flug_lej", p("flughafen_lej"), ICON.flug);
    etikett(s, "lbl_lej", "Flughafen Leipzig/Halle", p("flughafen_lej"), "rechts", r);
    const sp = p("starpark");
    a14(s, { x: sp.x + 0.05, y: sp.y + 0.55 });
    r = pin(s, "pin_starpark", sp, 0.36);
    etikett(s, "lbl_starpark", "Star Park", sp, "oben", r);
    r = stadt(s, "stadt_frankfurt", p("frankfurt"));
    etikett(s, "lbl_frankfurt", "Frankfurt · 460 %", p("frankfurt"), "rechts", r);
    r = flughafen(s, "flug_fra", p("flughafen_fra"), ICON.flug);
    etikett(s, "lbl_fra", "Flughafen Frankfurt", p("flughafen_fra"), "rechts", r);
    r = pin(s, "pin_eschborn", p("eschborn"), 0.36);
    etikett(s, "lbl_eschborn", "Eschborn · 330 %", p("eschborn"), "links", r);
  }

  // ------------------------------------------------------------ 1 Titel
  pres.addSection({ title: "Einstieg" });
  let s = pres.addSlide({ masterName: "Titel dunkel", sectionTitle: "Einstieg" });
  karte(s, DE_GANZ);
  s.addText("Warum steht ein Betrieb genau hier?", { placeholder: "title" });
  s.addText("Standortfaktoren und\nStandortentscheidungen", { placeholder: "body" });
  s.addText("Abid & Yehor · Erdkunde", { x: 0.6, y: 4.95, w: 6.1, h: 0.5, fontSize: 20, bold: true, color: C.background1, margin: 0, isTextBox: true, objectName: "namen" });
  markierungen(s, DE_GANZ, "uebersicht");
  sprecher(s, "Abid");
  quelle(s, "Karte: eigene Darstellung, Daten: Natural Earth", true, false);
  notiz(s, "Abid", "0:15",
    "Hallo zusammen! Wir sind Abid und Yehor und sprechen heute über Standortfaktoren. " +
    "Auf der Karte seht ihr zwei Orte: den Star Park in Halle an der Saale und Eschborn bei Frankfurt. " +
    "Warum sich Firmen genau dort ansiedeln, zeigen wir euch im letzten Teil.",
    "[Klick → die Karte gleitet nach rechts weg]");

  // ------------------------------------------------------------ 2 Einstieg
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Einstieg" });
  karte(s, DE_RAUS);
  markierungen(s, DE_RAUS, "uebersicht");
  s.addText("Der Standort entscheidet über den Erfolg", { placeholder: "title" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 1.95, w: 6.6, h: 2.2, rectRadius: 0.2, fill: { color: HELL.weich }, objectName: "zitatkarte" });
  s.addShape(pres.shapes.OVAL, { x: 0.9, y: 2.25, w: 0.95, h: 0.95, fill: { color: C.accent2 }, objectName: "schirm_kreis" });
  s.addImage({ data: ICON.schirm, x: 1.07, y: 2.42, w: 0.61, h: 0.61, objectName: "schirm", altText: "Regenschirm" });
  s.addText([
    { text: "„Würden Sie ein Geschäft mit Regenmänteln in der Sahara eröffnen?“", options: { fontSize: 26, bold: true, italic: true, color: C.text2, breakLine: true } },
    { text: "Diercke Praxis SII, S. 62", options: { fontSize: 14, color: HELL.grau } },
  ], { x: 2.1, y: 2.15, w: 4.9, h: 1.85, valign: "top", margin: 0, paraSpaceAfter: 8, isTextBox: true, objectName: "zitat" });
  s.addText("Ein Betrieb entsteht nur dort, wo er wirtschaftlich vorteilhaft produzieren kann.", {
    x: 0.6, y: 4.55, w: 6.6, h: 1.4, fontSize: 24, bold: true, color: C.accent1, valign: "top", margin: 0, isTextBox: true, objectName: "kernsatz",
  });
  s.addText("Unser Weg", { x: 7.75, y: 1.95, w: 4.9, h: 0.4, fontSize: 16, bold: true, color: HELL.grau, margin: 0, isTextBox: true, objectName: "weg" });
  const AGENDA = [
    ["1", "Grundlagen", "harte und weiche Faktoren", C.accent1],
    ["2", "Theorie und Wandel", "Weber und Globalisierung", T.dk2],
    ["3", "Beispiele", "Star Park Halle und Eschborn", C.accent3],
  ];
  AGENDA.forEach(([nr, kopf, zeile, farbe], i) => {
    const y = 2.55 + i * 1.3;
    s.addText(nr, { shape: pres.shapes.OVAL, x: 7.75, y, w: 0.8, h: 0.8, fill: { color: farbe }, color: "FFFFFF", fontSize: 24, bold: true, align: "center", valign: "middle", margin: 0, objectName: "agenda_nr" + nr });
    s.addText(kopf, { x: 8.8, y: y - 0.05, w: 3.9, h: 0.48, fontSize: 22, bold: true, color: C.text2, valign: "middle", margin: 0, isTextBox: true, objectName: i === 0 ? "!!kapitel" : "agenda_kopf" + nr });
    s.addText(zeile, { x: 8.8, y: y + 0.43, w: 3.9, h: 0.4, fontSize: 18, color: HELL.grau, valign: "middle", margin: 0, isTextBox: true, objectName: "agenda_zeile" + nr });
  });
  sprecher(s, "Abid");
  quelle(s, "Quelle: Diercke Praxis SII, S. 62");
  notiz(s, "Abid", "0:45",
    "Stellt euch vor, ihr wollt ein Geschäft eröffnen. Würdet ihr Regenmäntel in der Sahara verkaufen? " +
    "Natürlich nicht – dort regnet es kaum, also gibt es keine Kunden. Genau darum geht es heute: " +
    "Ein Unternehmen baut seinen Betrieb nur dort, wo es wirtschaftlich vorteilhaft produzieren kann.\n\n" +
    "Unser Vortrag hat drei Teile: Zuerst die Grundlagen, also harte und weiche Standortfaktoren. " +
    "Dann Theorie und Wandel – von Alfred Weber bis zur Globalisierung. " +
    "Und zum Schluss zwei Beispiele: den Star Park in Halle und Eschborn bei Frankfurt.",
    "[Klick → „Grundlagen“ wandert nach oben links]");

  // ------------------------------------------------------------ 3 Begriff
  pres.addSection({ title: "Grundlagen" });
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Grundlagen" });
  eyebrow(s, "Grundlagen");
  s.addText("Standortfaktoren sind die Gründe für die Wahl eines Standorts", { placeholder: "title" });
  s.addText("Ein Standortfaktor muss zwei Bedingungen erfüllen:", { x: 0.6, y: 1.95, w: 12.13, h: 0.42, fontSize: 20, color: C.text1, margin: 0, isTextBox: true, objectName: "bedingungen" });
  [
    ["1", "Er beeinflusst die Kosten.", "Der Betrieb kann dort billiger oder schneller produzieren."],
    ["2", "Er ist an jedem Ort anders.", "Größe, Preis und Qualität unterscheiden sich von Ort zu Ort."],
  ].forEach(([nr, kopf, text], i) => {
    const x = 0.6 + i * 6.18;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 2.55, w: 5.95, h: 1.75, rectRadius: 0.15, fill: { color: C.background2 }, objectName: "bedingung" + nr });
    s.addText(nr, { shape: pres.shapes.OVAL, x: x + 0.25, y: 2.55 + 0.525, w: 0.7, h: 0.7, fill: { color: T.dk2 }, color: "FFFFFF", fontSize: 24, bold: true, align: "center", valign: "middle", margin: 0, objectName: "bed_nr" + nr });
    s.addText([
      { text: kopf, options: { fontSize: 22, bold: true, color: C.text2, breakLine: true } },
      { text, options: { fontSize: 18, color: C.text1 } },
    ], { x: x + 1.2, y: 2.55, w: 4.55, h: 1.75, valign: "middle", margin: 0, paraSpaceAfter: 4, isTextBox: true, objectName: "bed_text" + nr });
  });
  // Felder im selben Aufbau wie die Karten darüber: Symbol im Kreis links, Text rechts daneben,
  // beides senkrecht mittig. Die abgerundete Form rückt ihren Text um 0,29 × Eckradius ein – abziehen,
  // damit „Harte Faktoren“ genau über der Zeile darunter beginnt (x + 1,2).
  const einzug = 0.29289 * 0.2;
  const rand3 = [(1.2 - einzug) * 72, 14, 14, (0.325 - einzug) * 72]; // links, rechts, unten, oben (pt)
  feld(s, "hart", 0.6, 4.6, 5.95, 1.75, 26, false, rand3);
  feld(s, "weich", 6.78, 4.6, 5.95, 1.75, 26, false, rand3);
  [[0.6, C.accent1, ICON.euro, "Euro-Zeichen", "hart"], [6.78, C.accent2, ICON.menschen, "Menschengruppe", "weich"]].forEach(([x, farbe, bildDaten, alt, art]) => {
    s.addShape(pres.shapes.OVAL, { x: x + 0.25, y: 4.6 + 0.525, w: 0.7, h: 0.7, fill: { color: farbe }, objectName: art + "_symbol_kreis" });
    s.addImage({ data: bildDaten, x: x + 0.39, y: 4.6 + 0.665, w: 0.42, h: 0.42, objectName: art + "_symbol", altText: alt });
  });
  s.addText(INFO_HART, { x: 1.8, y: 5.42, w: 4.5, h: 0.65, fontSize: 18, color: C.text1, valign: "top", margin: 0, isTextBox: true, objectName: "!!hart_info" });
  s.addText(INFO_WEICH, { x: 7.98, y: 5.42, w: 4.5, h: 0.65, fontSize: 18, color: C.text1, valign: "top", margin: 0, isTextBox: true, objectName: "!!weich_info" });
  sprecher(s, "Abid");
  quelle(s, "Quelle: Diercke Praxis SII, S. 62 (M3, nach Schöpke 2008)");
  notiz(s, "Abid", "0:45",
    "Was ist eigentlich ein Standortfaktor? Ganz einfach: ein Grund, warum sich ein Betrieb für einen bestimmten Ort entscheidet. " +
    "Laut unserem Buch muss ein Standortfaktor zwei Bedingungen erfüllen. Erstens: Er beeinflusst die Kosten – " +
    "der Betrieb kann dort billiger oder schneller produzieren. Zweitens: Der Ort unterscheidet sich von anderen Orten, " +
    "zum Beispiel bei Größe, Preis oder Qualität.\n\n" +
    "Man unterscheidet zwei Arten: harte und weiche Standortfaktoren. Die harten erklärt euch jetzt Yehor.",
    "[Klick → Übergabe an Yehor; das blaue Feld wird groß]");

  // ------------------------------------------------------------ 4 Harte Faktoren
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Grundlagen" });
  eyebrow(s, "Grundlagen");
  s.addText("Harte Faktoren lassen sich in Euro ausrechnen", { placeholder: "title" });
  feld(s, "hart", 0.6, 1.95, 7.95, 4.7, 26);
  s.addText(INFO_HART, { x: 0.85, y: 2.58, w: 7.45, h: 0.45, fontSize: 18, color: C.text1, valign: "top", margin: 0, isTextBox: true, objectName: "!!hart_info" });
  HART.forEach((c, i) => chip(s, c.id, c.t, "hart", 0.95 + (i % 2) * 3.75, 3.3 + Math.floor(i / 2) * 0.78, 3.5, 0.6, 20));
  feld(s, "weich", 8.85, 1.95, 3.88, 4.7, 20);
  WEICH.forEach((c, i) => chip(s, c.id, c.t, "weich", 9.1, 2.65 + i * 0.52, 3.38, 0.42, 16));
  sprecher(s, "Yehor");
  quelle(s, "Quelle: Diercke Praxis SII, S. 62 (M3) und S. 63 (M5)");
  notiz(s, "Yehor", "1:00",
    "Danke, Abid. Harte Standortfaktoren kann man messen und in Euro ausrechnen. Sie wirken direkt auf die Kosten " +
    "und tauchen in der Bilanz auf – also in der Rechnung über Einnahmen und Ausgaben eines Unternehmens.\n\n" +
    "Beispiele seht ihr hier: Wie gut ist die Verkehrsanbindung, also Autobahn, Bahn oder Flughafen? " +
    "Gibt es genug Flächen, und wie teuer ist der Boden? Gibt es passende Arbeitskräfte? Wie hoch sind Steuern und Abgaben? " +
    "Dazu kommen die Energiekosten und die Nähe zu Rohstoffen, zum Absatzmarkt – also zu den Kunden – und zur Forschung. " +
    "Das alles kann ein Unternehmen vorher durchrechnen.",
    "[Klick → jetzt werden die gelben Kärtchen groß]");

  // ------------------------------------------------------------ 5 Weiche Faktoren
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Grundlagen" });
  eyebrow(s, "Grundlagen");
  s.addText("Weiche Faktoren wirken indirekt – über Menschen und Image", { placeholder: "title" });
  feld(s, "hart", 0.6, 1.95, 3.88, 4.7, 20);
  HART.forEach((c, i) => chip(s, c.id, c.t, "hart", 0.85, 2.6 + i * 0.5, 3.38, 0.42, 16));
  feld(s, "weich", 4.78, 1.95, 7.95, 4.7, 26);
  s.addText(INFO_WEICH, { x: 5.03, y: 2.58, w: 7.45, h: 0.45, fontSize: 18, color: C.text1, valign: "top", margin: 0, isTextBox: true, objectName: "!!weich_info" });
  s.addText("für die Menschen", { x: 5.08, y: 3.08, w: 3.3, h: 0.34, fontSize: 16, italic: true, color: HELL.weichText, margin: 0, isTextBox: true, objectName: "gruppe_p" });
  s.addText("für das Unternehmen", { x: 8.6, y: 3.08, w: 3.88, h: 0.34, fontSize: 16, italic: true, color: HELL.weichText, margin: 0, isTextBox: true, objectName: "gruppe_u" });
  let ip = 0, iu = 0;
  WEICH.forEach((c) => {
    if (c.g === "p") chip(s, c.id, c.t, "weich", 5.08, 3.5 + ip++ * 0.62, 3.3, 0.52, 20);
    else chip(s, c.id, c.t, "weich", 8.6, 3.5 + iu++ * 0.62, 3.88, 0.52, 20);
  });
  s.addText("Sie hängen von persönlichen Vorlieben ab – eine direkte Kosten-Nutzen-Rechnung ist nicht möglich.", {
    x: 8.6, y: 4.85, w: 3.88, h: 1.6, fontSize: 18, italic: true, color: C.text1, valign: "top", margin: 0, isTextBox: true, objectName: "weich_hinweis",
  });
  sprecher(s, "Yehor");
  quelle(s, "Quelle: Diercke Praxis SII, S. 62 (M3) und S. 63 (M5)");
  notiz(s, "Yehor", "1:00",
    "Weiche Standortfaktoren sind schwerer zu messen. Sie wirken nur indirekt und hängen oft vom persönlichen Eindruck ab. " +
    "Das Buch unterscheidet zwei Gruppen.\n\n" +
    "Personenbezogene Faktoren betreffen die Menschen, die dort arbeiten: Wie gut kann man dort wohnen? " +
    "Was kann man in der Freizeit machen? Gibt es gute Schulen und Kultur? Wie ist die Mentalität der Menschen?\n\n" +
    "Unternehmensbezogene Faktoren betreffen die Firma selbst: Welches Image hat der Standort, " +
    "und wie unternehmensfreundlich ist die Stadt?\n\n" +
    "Weil diese Faktoren von persönlichen Vorlieben abhängen, kann man sie nicht einfach in Euro ausrechnen. " +
    "Wie wichtig welche Faktoren wirklich sind, zeigt euch jetzt Abid.",
    "[Klick → Übergabe an Abid; die Kärtchen fliegen ins Diagramm, kurz warten]");

  // ------------------------------------------------------------ 6 Diagramm (M4)
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Grundlagen" });
  eyebrow(s, "Grundlagen");
  s.addText("Für Hightech-Firmen zählen vor allem harte Faktoren – aber auch Image und schnelle Verwaltung", { placeholder: "title" });
  const P = { x: 1.05, y: 1.95, w: 11.68, h: 4.15 };
  s.addImage({ path: bild("diagramm_m4.png"), ...P, objectName: "diagramm_m4", altText: "Diagramm: Bedeutung (nach rechts) und Messbarkeit (nach oben) von Standortfaktoren für die Hightech-Industrie, mit Trennlinie" });
  s.addText("Messbarkeit", { x: 0.55 - 1.1, y: 4.0 - 0.2, w: 2.2, h: 0.4, rotate: 270, fontSize: 16, bold: true, color: C.text1, align: "center", valign: "middle", margin: 0, isTextBox: true, objectName: "achse_y" });
  s.addText("hoch", { x: 0.3, y: 1.98, w: 0.7, h: 0.3, fontSize: 14, color: HELL.grau, align: "center", margin: 0, isTextBox: true, objectName: "y_hoch" });
  s.addText("gering", { x: 0.3, y: 5.75, w: 0.7, h: 0.3, fontSize: 14, color: HELL.grau, align: "center", margin: 0, isTextBox: true, objectName: "y_gering" });
  s.addText("gering", { x: 1.05, y: 6.16, w: 1.2, h: 0.36, fontSize: 14, color: HELL.grau, margin: 0, isTextBox: true, objectName: "x_gering" });
  s.addText("Bedeutung für die Standortentscheidung", { x: 3.9, y: 6.16, w: 6.0, h: 0.36, fontSize: 16, bold: true, color: C.text1, align: "center", margin: 0, isTextBox: true, objectName: "achse_x" });
  s.addText("hoch", { x: 11.53, y: 6.16, w: 1.2, h: 0.36, fontSize: 14, color: HELL.grau, align: "right", margin: 0, isTextBox: true, objectName: "x_hoch" });
  const imDiagramm = (fx, fy, w, h) => {
    let x = P.x + fx * P.w - w / 2;
    x = Math.min(P.x + P.w - w - 0.05, Math.max(P.x + 0.05, x));
    return { x, y: P.y + (1 - fy) * P.h - h / 2 };
  };
  feld(s, "hart", 7.29, 2.02, 2.0, 0.62, 18, true);
  feld(s, "weich", 3.1, 5.29, 2.2, 0.62, 18, true);
  for (const c of HART.filter((c) => c.m4)) {
    const w = breite(c.t, 16) + 0.4, lage = imDiagramm(c.m4[0], c.m4[1], w, 0.44);
    chip(s, c.id, c.t, "hart", lage.x, lage.y, w, 0.44, 16);
  }
  for (const c of WEICH) {
    const w = breite(c.t, 16) + 0.4, lage = imDiagramm(c.m4[0], c.m4[1], w, 0.44);
    chip(s, c.id, c.t, "weich", lage.x, lage.y, w, 0.44, 16);
  }
  // neu im Diagramm (Buch: „Verwaltungsflexibilität und -schnelligkeit“), rechts vom Ende der Linie
  const verw = imDiagramm(0.935, 0.22, 1.45, 0.7);
  chip(s, "w_verwaltung", "Schnelle\nVerwaltung", "weich", verw.x, verw.y, 1.45, 0.7, 16);
  sprecher(s, "Abid");
  quelle(s, "Quelle: Diercke Praxis SII, S. 63 (M4, nach Grabow u. a. 1995), verändert");
  notiz(s, "Abid", "1:00",
    "Welche Faktoren wichtig sind, hängt von der Branche ab. Das Diagramm zeigt das Beispiel Hightech-Industrie, " +
    "nach einer Studie von Grabow und anderen aus dem Jahr 1995. Nach rechts steigt die Bedeutung für die Standortentscheidung, " +
    "nach oben die Messbarkeit. Oberhalb der Linie liegen eher die harten, gut messbaren Faktoren, darunter die weichen.\n\n" +
    "Ganz rechts stehen harte Faktoren wie Steuern und Abgaben, verfügbare Flächen und die Verkehrsanbindung – die sind am wichtigsten. " +
    "Spannend ist aber: Auch weiche Faktoren wie das Image des Standorts und eine schnelle, flexible Verwaltung sind sehr wichtig. " +
    "Wohnqualität oder Freizeitwert spielen für Hightech-Firmen dagegen eine kleinere Rolle.",
    "[Klick → Teil 2: Theorie]");

  // ------------------------------------------------------------ 7–9 Weber
  pres.addSection({ title: "Theorie und Wandel" });
  const WEBER_FOLIEN = [
    {
      titel: "Weber 1909: Am besten ist der Ort mit den geringsten Transportkosten", f: WEBER.regulaer,
      etikett: ["Transportkostenminimalpunkt", 4.5, 3.95, 3.1],
      kopf: "Transportkostenminimalpunkt",
      punkte: ["Rohstoffe müssen zur Fabrik, die Waren zum Markt.", "Jeder Transport kostet Geld.", "→ Der beste Standort hat die geringsten Transportkosten."],
      zeit: "0:25",
      text: "Jetzt ein Blick in die Theorie. Schon 1909 hat Alfred Weber überlegt, wo eine Fabrik am besten steht. " +
        "Seine Antwort: dort, wo die Transportkosten am geringsten sind. Die Fabrik braucht Rohstoffe von zwei Orten, A und B, " +
        "und muss ihre Waren zum Absatzmarkt bringen. Der günstigste Punkt dazwischen heißt Transportkostenminimalpunkt.",
      klick: "[Klick → die Fabrik wandert zu den Rohstoffen]",
    },
    {
      titel: "Verliert der Rohstoff viel Gewicht, rückt die Fabrik zum Rohstoff", f: WEBER.roh,
      etikett: ["rohstofforientiert", 3.1, 4.5, 2.4],
      kopf: "Rohstofforientierter Standort",
      punkte: ["Der Rohstoff verliert bei der Verarbeitung viel Menge, Gewicht und Wert.", "Ihn weit zu transportieren, wäre teuer.", "→ Die Fabrik rückt nah an die Rohstoffe."],
      zeit: "0:20",
      text: "Verliert ein Rohstoff bei der Verarbeitung viel Menge und Gewicht, wäre es teuer, ihn weit zu transportieren. " +
        "Dann rückt die Fabrik nah an die Rohstoffe. Das nennt man einen rohstofforientierten Standort.",
      klick: "[Klick → die Fabrik wandert zum Markt]",
    },
    {
      titel: "Ist der Transport billig, rückt die Fabrik zum Markt", f: WEBER.markt,
      etikett: ["marktorientiert", 5.6, 3.7, 1.9],
      kopf: "Marktorientierter Standort",
      punkte: ["Der Transport ist billig.", "→ Der Absatzmarkt bestimmt: Die Fabrik rückt zu den Kunden.", "Heute gilt das Modell nur eingeschränkt: „So einfach mag das in der Zeit der frühen Industrialisierung gewesen sein.“"],
      zeit: "0:20",
      text: "Sind die Transportkosten dagegen gering, entscheidet der Absatzmarkt: Die Fabrik rückt zu den Kunden – " +
        "ein marktorientierter Standort.\n\nUnser Buch sagt aber auch: So einfach war das vielleicht zur Zeit der frühen Industrialisierung. " +
        "Heute spielen viel mehr Faktoren eine Rolle – und das zeigt euch Yehor am Beispiel der Globalisierung.",
      klick: "[Klick → Übergabe an Yehor; das Dreieck fliegt hinaus, die Weltkarte erscheint]",
    },
  ];
  for (const wf of WEBER_FOLIEN) {
    s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Theorie und Wandel" });
    eyebrow(s, "Theorie und Wandel");
    s.addText(wf.titel, { placeholder: "title" });
    weber(s, wf.f, ICON.fabrik);
    const [et, ex, ey, ew] = wf.etikett;
    s.addText(et, { x: ex, y: ey, w: ew, h: 0.42, fontSize: 16, bold: true, color: C.text2, margin: 0, isTextBox: true, objectName: "!!fabrik_txt" });
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 7.9, y: 1.95, w: 4.83, h: 3.9, rectRadius: 0.2, fill: { color: C.background2 }, objectName: "!!weber_karte" });
    s.addText([
      { text: wf.kopf, options: { fontSize: 22, bold: true, color: C.accent1, breakLine: true } },
      // „→ …“ = Schlussfolgerung: Pfeil als Aufzählungszeichen (statt „• →“), fett
      ...wf.punkte.map((t, i) => {
        const folgerung = t.startsWith("→ ");
        return { text: folgerung ? t.slice(2) : t, options: { fontSize: 18, color: C.text1, bold: folgerung, bullet: folgerung ? { characterCode: "2192", indent: 18 } : { indent: 18 }, breakLine: i < wf.punkte.length - 1 } };
      }),
    ], { x: 8.15, y: 2.15, w: 4.35, h: 3.55, valign: "top", margin: 0, paraSpaceAfter: 10, isTextBox: true, objectName: "!!weber_text" });
    sprecher(s, "Abid");
    quelle(s, "Quelle: Diercke Praxis SII, S. 63 (M7, M8); Weber 1909");
    notiz(s, "Abid", wf.zeit, wf.text, wf.klick);
  }

  // ------------------------------------------------------------ 10 Globalisierung
  s = pres.addSlide({ masterName: "Karte dunkel", sectionTitle: "Theorie und Wandel" });
  weltkarte(s, { x: 0, y: 0, w: W, h: H });
  detailkarte(s, DET_IN_WELT);
  verlauf(s);
  weber(s, WEBER.markt, ICON.fabrik, -8.5); // fliegt links hinaus
  eyebrow(s, "Theorie und Wandel", true);
  s.addText("Globalisierung: Standorte konkurrieren weltweit", { placeholder: "title" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: 1.95, w: 5.2, h: 4.75, rectRadius: 0.15, fill: { color: "FFFFFF" }, shadow: schatten(), objectName: "diagrammkarte" });
  s.addText([
    { text: "Arbeitskosten in der Textilindustrie 2018", options: { fontSize: 18, bold: true, color: C.text2, breakLine: true } },
    { text: "in Euro pro Stunde (Auswahl, * = Schätzung)", options: { fontSize: 16, color: HELL.grau } },
  ], { x: 0.85, y: 2.1, w: 4.75, h: 0.75, valign: "top", margin: 0, isTextBox: true, objectName: "diagramm_titel" });
  const LAENDER = ["Deutschland", "USA", "Ungarn", "China", "Türkei", "Bangladesch*", "Äthiopien*"];
  const WERTE = [30.48, 26.83, 5.27, 4.67, 3.96, 0.32, 0.11];
  s.addChart(pres.charts.BAR, [{ name: "Arbeitskosten 2018 (€/h)", labels: LAENDER, values: WERTE }], {
    x: 0.75, y: 2.85, w: 4.95, h: 3.3, barDir: "bar", barGapWidthPct: 45,
    chartColors: [T.accent1, HELL.balken, HELL.balken, HELL.balken, HELL.balken, HELL.balken, HELL.balken],
    catAxisOrientation: "maxMin", catAxisLabelFontSize: 16, catAxisLabelColor: T.dk1, catAxisLabelFontFace: "+mn-lt",
    catAxisLineShow: false, catGridLine: { style: "none" },
    valAxisHidden: true, valAxisMinVal: 0, valAxisMaxVal: 38, valGridLine: { style: "none" },
    showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 16, dataLabelColor: T.dk1, dataLabelFontFace: "+mn-lt",
    dataLabelFormatCode: "0.00", showLegend: false, showTitle: false, objectName: "diagramm_arbeitskosten",
  });
  s.addText("Quelle: Diercke Praxis SII, S. 64 (M3, nach Eurostat u. a.)", { x: 0.85, y: 6.12, w: 4.75, h: 0.46, fontSize: 12, color: HELL.grau, margin: 0, valign: "bottom", isTextBox: true, objectName: "diagramm_quelle" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 7.2, y: 4.45, w: 5.53, h: 2.25, rectRadius: 0.15, fill: { color: "FFFFFF" }, shadow: schatten(), objectName: "!!infokarte" });
  s.addText([
    { text: "Internet und billiger Transport: Firmen vergleichen Standorte weltweit.", options: { bullet: { indent: 18 }, breakLine: true } },
    { text: "Produktion wird ins Ausland verlagert oder auf mehrere Standorte verteilt.", options: { bullet: { indent: 18 }, breakLine: true } },
    { text: "Lange Lieferketten sind anfällig, z. B. in der Corona-Pandemie.", options: { bullet: { indent: 18 } } },
  ], { x: 7.45, y: 4.6, w: 5.1, h: 2.0, fontSize: 18, color: C.text1, valign: "top", margin: 0, paraSpaceAfter: 6, isTextBox: true, objectName: "info_text" });
  sprecher(s, "Yehor");
  quelle(s, "Quelle: Diercke Praxis SII, S. 63 (M6) · Karte: eigene Darstellung, Daten: Natural Earth", true);
  notiz(s, "Yehor", "1:00",
    "Durch Internet, Welthandel und billigen Transport können Unternehmen heute Standorte auf der ganzen Welt vergleichen. " +
    "Das Buch spricht von einer Neubewertung der Standorte. Viele Firmen verlagern ihre Produktion ins Ausland " +
    "oder produzieren an mehreren Standorten gleichzeitig.\n\n" +
    "Ein Beispiel ist die Textilindustrie: 2018 kostete eine Arbeitsstunde in Deutschland rund 30 Euro, in China knapp 5 Euro " +
    "und in Bangladesch nur etwa 32 Cent – ungefähr ein Hundertstel. Die Werte für Bangladesch und Äthiopien sind Schätzungen.\n\n" +
    "Aber: Solche langen Lieferketten sind anfällig – das hat man in der Corona-Pandemie gesehen. Jetzt schauen wir nach Deutschland.",
    "[Klick → Zoom nach Halle, ca. 2 Sekunden warten]");

  // ------------------------------------------------------------ 11 Star Park Halle
  pres.addSection({ title: "Beispiele" });
  s = pres.addSlide({ masterName: "Karte dunkel", sectionTitle: "Beispiele" });
  weltkarte(s, WELT_ZOOM);
  detailkarte(s, DET_HALLE);
  markierungen(s, DET_HALLE, "detail");
  verlauf(s);
  eyebrow(s, "Beispiele", true);
  s.addText("Star Park Halle: Harte Faktoren haben 230 Hektar gefüllt", { placeholder: "title" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 8.1, y: 1.95, w: 4.63, h: 4.75, rectRadius: 0.15, fill: { color: "FFFFFF" }, shadow: schatten(), objectName: "!!infokarte" });
  s.addText("Harte Faktoren vor Ort", { x: 8.35, y: 2.1, w: 4.2, h: 0.45, fontSize: 20, bold: true, color: C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: "info_kopf" });
  [[ICON.lkw, "A14 direkt am Gelände"], [ICON.zug, "Eigener Gleisanschluss"], [ICON.flug, "Flughafen: nur 12 km"], [ICON.flaeche, "230 ha, eben, erschlossen"]]
    .forEach(([ic, text], i) => {
      const y = 2.68 + i * 0.53;
      s.addShape(pres.shapes.OVAL, { x: 8.35, y, w: 0.44, h: 0.44, fill: { color: C.accent1 }, objectName: "info_kreis" + i });
      s.addImage({ data: ic, x: 8.43, y: y + 0.08, w: 0.28, h: 0.28, objectName: "info_icon" + i, altText: "" });
      s.addText(text, { x: 8.95, y: y - 0.03, w: 3.65, h: 0.5, fontSize: 18, color: C.text1, valign: "middle", margin: 0, isTextBox: true, objectName: "info_zeile" + i });
    });
  [["rund 3.500", "Beschäftigte (2026)", 8.35], ["über 700", "Mio. € investiert", 10.55]].forEach(([zahl, text, x], i) => {
    s.addText([
      { text: zahl, options: { fontSize: 28, bold: true, color: C.text2, breakLine: true } },
      { text, options: { fontSize: 14, color: HELL.grau } },
    ], { x, y: 4.85, w: 2.1, h: 0.8, valign: "top", margin: 0, isTextBox: true, objectName: "info_zahl" + i });
  });
  s.addText("Heute ist keine Fläche mehr frei.", { x: 8.35, y: 5.66, w: 4.2, h: 0.36, fontSize: 18, bold: true, color: C.accent3, margin: 0, valign: "middle", isTextBox: true, objectName: "info_frei" });
  // Quellen in der Karte: 12 pt wie die Fußzeile, unten bündig (gleiche Unterkante auf Folie 10–12)
  s.addText("Quellen: Diercke Praxis SII, S. 62 (M2);\nStadt Halle; WELT, 07.08.2026", { x: 8.35, y: 6.12, w: 4.2, h: 0.46, fontSize: 12, color: HELL.grau, margin: 0, valign: "bottom", isTextBox: true, objectName: "info_quelle" });
  sprecher(s, "Yehor");
  quelle(s, "Karte: eigene Darstellung, Daten: Natural Earth", true);
  notiz(s, "Yehor", "1:10",
    "Unser erstes Beispiel ist der Star Park am östlichen Stadtrand von Halle. Das ist ein Industriegebiet mit 230 Hektar – " +
    "das sind ungefähr 320 Fußballfelder.\n\n" +
    "Warum ist es so erfolgreich? Wegen harter Faktoren: Die Autobahn A14 liegt direkt am Gelände, es gibt einen eigenen Gleisanschluss, " +
    "und der Flughafen Leipzig/Halle – ein Drehkreuz für Luftfracht von DHL und Lufthansa Cargo – ist nur 12 Kilometer entfernt. " +
    "Außerdem war die Fläche eben und schon voll erschlossen, also mit Straßen, Strom und Wasser versorgt.\n\n" +
    "Heute arbeiten dort rund 3.500 Menschen, zum Beispiel bei DHL, Fiege oder im Presswerk Smart Press Shop. " +
    "Die Firmen haben über 700 Millionen Euro investiert, und es ist keine Fläche mehr frei.",
    "[Klick → Übergabe an Abid; die Karte schwenkt nach Westen ins Rhein-Main-Gebiet]");

  // ------------------------------------------------------------ 12 Eschborn
  s = pres.addSlide({ masterName: "Karte dunkel", sectionTitle: "Beispiele" });
  detailkarte(s, DET_RM);
  markierungen(s, DET_RM, "detail");
  verlauf(s);
  eyebrow(s, "Beispiele", true);
  s.addText("Eschborn: Niedrige Steuern allein reichen nicht", { placeholder: "title" });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 8.1, y: 1.95, w: 4.63, h: 4.75, rectRadius: 0.15, fill: { color: "FFFFFF" }, shadow: schatten(), objectName: "!!infokarte" });
  s.addText("Gewerbesteuer-Hebesatz 2026", { x: 8.35, y: 2.1, w: 4.2, h: 0.45, fontSize: 20, bold: true, color: C.text2, margin: 0, valign: "middle", isTextBox: true, objectName: "info_kopf" });
  const MAXB = 1.9;
  [["Eschborn", 330, C.accent1], ["Frankfurt", 460, HELL.balken]].forEach(([ort, wert, farbe], i) => {
    const y = 2.72 + i * 0.6;
    s.addText(ort, { x: 8.35, y, w: 1.3, h: 0.44, fontSize: 18, bold: true, color: C.text1, valign: "middle", margin: 0, isTextBox: true, objectName: "hebesatz_ort" + i });
    s.addShape(pres.shapes.RECTANGLE, { x: 9.7, y: y + 0.04, w: (MAXB * wert) / 460, h: 0.36, fill: { color: farbe }, objectName: "hebesatz_balken" + i });
    s.addText(`${wert} %`, { x: 9.7 + (MAXB * wert) / 460 + 0.1, y, w: 0.95, h: 0.44, fontSize: 18, bold: true, color: C.text1, valign: "middle", margin: 0, isTextBox: true, objectName: "hebesatz_wert" + i });
  });
  s.addText([
    { text: "Trotzdem ziehen manche Firmen aus dem Umland nach Frankfurt – wegen Flughafen, Nahverkehr, internationaler Bekanntheit und Fachkräften.", options: { breakLine: true } },
    { text: "Eschborn: kaum freie Flächen, volle Straßen.", options: { bold: true } },
  ], { x: 8.35, y: 4.0, w: 4.2, h: 2.1, fontSize: 18, color: C.text1, valign: "top", margin: 0, paraSpaceAfter: 10, isTextBox: true, objectName: "info_text" });
  s.addText("Quellen: DIHK 2026; hessenschau.de, 05.03.2026", { x: 8.35, y: 6.12, w: 4.2, h: 0.46, fontSize: 12, color: HELL.grau, margin: 0, valign: "bottom", isTextBox: true, objectName: "info_quelle" });
  sprecher(s, "Abid");
  quelle(s, "Karte: eigene Darstellung, Daten: Natural Earth", true);
  notiz(s, "Abid", "1:05",
    "Unser zweites Beispiel liegt im Rhein-Main-Gebiet: Eschborn, direkt neben Frankfurt. Eschborn lockt Firmen vor allem mit niedrigen Steuern. " +
    "Der Gewerbesteuer-Hebesatz – also der Faktor, mit dem die Stadt die Gewerbesteuer berechnet – liegt in Eschborn bei 330 Prozent, " +
    "in Frankfurt bei 460 Prozent. Eine Firma zahlt in Eschborn also knapp 30 Prozent weniger Gewerbesteuer.\n\n" +
    "Trotzdem sind einige Firmen aus dem Umland nach Frankfurt gezogen. Die Gründe: der Flughafen, der Nahverkehr, " +
    "die internationale Bekanntheit und gut ausgebildete Fachkräfte. Und Eschborn selbst hat kaum noch freie Flächen, die Straßen sind voll. " +
    "Der Eschborner Magistrat, also die Stadtregierung, sagt selbst: „Unternehmen entscheiden sich trotz des attraktiven Hebesatzes " +
    "auch für andere Standorte, die ihre Anforderungen besser erfüllen.“\n\n" +
    "Niedrige Steuern allein reichen also nicht. Das Fazit macht Yehor.",
    "[Klick → Übergabe an Yehor; die Karte zoomt zurück auf ganz Deutschland]");

  // ------------------------------------------------------------ 13 Fazit
  pres.addSection({ title: "Schluss" });
  s = pres.addSlide({ masterName: "Karte dunkel", sectionTitle: "Schluss" });
  karte(s, DE_GANZ);
  detailkarte(s, DET_IN_DE, { transparency: 100 });
  markierungen(s, DE_GANZ, "uebersicht");
  verlauf(s);
  eyebrow(s, "Fazit", true);
  // zweizeilig, damit der Titel links neben Deutschland bleibt
  s.addText("Der beste Standort ist eine Mischung –\nund sie ändert sich", { placeholder: "title" });
  [
    ["1", "Harte Faktoren sind messbar, weiche wirken über Menschen und Image.", C.accent1],
    ["2", "Wie wichtig ein Faktor ist, hängt von Branche und Zeit ab.", C.accent2],
    ["3", "Halle und Eschborn zeigen:\nEs entscheidet die Mischung.", C.accent3],
  ].forEach(([nr, text, farbe], i) => {
    const y = 2.15 + i * 1.12;
    s.addText(nr, { shape: pres.shapes.OVAL, x: 0.6, y, w: 0.62, h: 0.62, fill: { color: farbe }, color: nr === "2" ? C.text1 : "FFFFFF", fontSize: 22, bold: true, align: "center", valign: "middle", margin: 0, objectName: "fazit_nr" + nr });
    s.addText(text, { x: 1.45, y: y - 0.12, w: 5.2, h: 0.86, fontSize: 20, bold: true, color: C.background1, valign: "middle", margin: 0, isTextBox: true, objectName: "fazit_text" + nr });
  });
  // Rückgriff auf den Einstieg (Folie 2): Schirm im gelben Kreis, Text weiß statt grau (Kontrast)
  const ySahara = 2.15 + 3 * 1.12;
  s.addShape(pres.shapes.OVAL, { x: 0.6, y: ySahara, w: 0.62, h: 0.62, fill: { color: C.accent2 }, objectName: "fazit_schirm_kreis" });
  s.addImage({ data: ICON.schirm, x: 0.71, y: ySahara + 0.11, w: 0.4, h: 0.4, objectName: "fazit_schirm", altText: "Regenschirm" });
  s.addText("Und die Regenmäntel in der Sahara?\nDa fehlen schlicht die Kunden.", { x: 1.45, y: ySahara - 0.12, w: 5.2, h: 0.86, fontSize: 20, italic: true, color: C.background1, valign: "middle", margin: 0, isTextBox: true, objectName: "fazit_sahara" });
  sprecher(s, "Yehor");
  quelle(s, "Karte: eigene Darstellung, Daten: Natural Earth", true);
  notiz(s, "Yehor", "0:40",
    "Fassen wir zusammen. Erstens: Harte Standortfaktoren kann man messen und in Euro ausrechnen, weiche wirken indirekt über Menschen und Image. " +
    "Zweitens: Wie wichtig ein Faktor ist, hängt von der Branche und von der Zeit ab – zu Webers Zeiten waren es vor allem die Transportkosten, " +
    "heute konkurrieren Standorte weltweit. Drittens: Unsere Beispiele zeigen, dass es auf die Mischung ankommt. " +
    "Halle hat mit Verkehr und Flächen gepunktet, Eschborn zeigt, dass niedrige Steuern allein nicht reichen.\n\n" +
    "Und die Regenmäntel in der Sahara? Da fehlt der wichtigste Faktor: die Kunden.\n\n" +
    "Vielen Dank fürs Zuhören! Habt ihr Fragen?",
    "[Klick → Quellenfolie – nur zeigen, wenn die Lehrkraft danach fragt]");

  // ------------------------------------------------------------ 14 Quellen
  s = pres.addSlide({ masterName: "Inhalt hell", sectionTitle: "Schluss" });
  s.addText("Quellen", { placeholder: "title" });
  // Wortlaut und Reihenfolge wie in quellen.md [Q1]–[Q8] und [B1]–[B3] (dort zusätzlich die vollständigen
  // URLs). Schema aus dem Skill recherche-quellen; kursiv = Titel bzw. Name der Zeitung.
  const QUELLEN = [
    ["Westermann (Hrsg., 2021): ", "Diercke Praxis SII – Arbeits- und Lernbuch, Ausgabe 2020, Qualifikationsphase", ". Braunschweig: Westermann, S. 62–64, 77."],
    ["Grabow, Busso / Henckel, Dietrich / Hollbach-Grömig, Beate (1995): ", "Weiche Standortfaktoren", ". Stuttgart: Kohlhammer (Schriften des Deutschen Instituts für Urbanistik, Bd. 89)."],
    ["Weber, Alfred (1909): ", "Über den Standort der Industrien. Erster Teil: Reine Theorie des Standorts", ". Tübingen: Mohr."],
    ["Stadt Halle (o. J.): ", "Industriegebiet Star Park Halle A 14", ". halle.de (abgerufen am 15.12.2026)."],
    ["WELT (07.08.2026): Star Park Halle: Drei Kommunen bündeln Kräfte für das nächste Wachstum. In: ", "welt.de", " (abgerufen am 15.12.2026)."],
    ["DIHK (2026): ", "Gewerbesteuer-Hebesätze – Realsteuer-Hebesätze 2026 nach Bundesländern", ". dihk.de (abgerufen am 15.12.2026)."],
    ["Atif, Emal (05.03.2026): Frankfurt, Eschborn, Offenbach: Standortwettbewerb soll Region leuchten lassen. In: ", "hessenschau.de", " (abgerufen am 15.12.2026)."],
    ["Wikipedia (o. J.): ", "Star Park", ". de.wikipedia.org (abgerufen am 15.12.2026). Nur für die Lage auf der Karte genutzt."],
  ];
  const quellenRuns = [];
  QUELLEN.forEach(([vorn, titel, hinten], i) => {
    quellenRuns.push({ text: vorn, options: { bullet: { indent: 16 } } });
    quellenRuns.push({ text: titel, options: { italic: true } });
    // „abgerufen am …“ mit geschützten Leerzeichen, damit das Datum nicht allein in die nächste Zeile rutscht
    quellenRuns.push({ text: hinten.replace(/abgerufen am /g, "abgerufen am "), options: { breakLine: i < QUELLEN.length - 1 } });
  });
  s.addText(quellenRuns, {
    x: 0.6, y: 1.5, w: 12.13, h: 3.85, fontSize: 16, color: C.text1, valign: "top", margin: 0, paraSpaceAfter: 5, isTextBox: true, objectName: "quellen_text",
  });
  const ABBILDUNGEN = [
    "Karten: eigene Darstellung, Daten: Natural Earth (gemeinfrei), naturalearthdata.com",
    "Diagramme und Weber-Modell: eigene Darstellung nach Diercke Praxis SII, S. 63–64",
    "Symbole: Material Design Icons (Google), Apache-Lizenz 2.0",
  ];
  s.addText([
    { text: "Abbildungen", options: { bold: true, color: C.text2, breakLine: true } },
    ...ABBILDUNGEN.map((t, i) => ({ text: t, options: { bullet: { indent: 16 }, breakLine: i < ABBILDUNGEN.length - 1 } })),
  ], { x: 0.6, y: 5.45, w: 12.13, h: 1.3, fontSize: 16, color: C.text1, valign: "top", margin: 0, paraSpaceAfter: 5, isTextBox: true, objectName: "bildquellen" });
  s.addNotes("Quellenfolie – nur zeigen, wenn die Lehrkraft danach fragt.");

  // ------------------------------------------------------------ schreiben
  await pres.writeFile({ fileName: ZIEL });
  await nachbearbeiten(ZIEL);
  const theme = sucheApplyTheme();
  if (theme) await theme(ZIEL, THEME);
  else console.warn("Hinweis: apply_theme.js aus dem pptx-Skill nicht gefunden – Theme-Farben bleiben Office-Standard.");
  const morph = path.join(REPO, ".claude/skills/morph-uebergaenge/scripts/add_morph.py");
  console.log(execFileSync("python3", [morph, ZIEL, "--plan", path.join(HIER, "morph-plan.json")], { encoding: "utf8" }));
}

// Nachbearbeitung der von pptxgenjs geschriebenen Datei:
// 1. pptxgenjs schreibt überall lang="en-US" fest ein – dann prüft PowerPoint die Rechtschreibung
//    auf Englisch und unterstreicht jedes deutsche Wort. Hier auf Deutsch umstellen.
// 2. Bei mehreren Läufen in einem Absatz (z. B. kursiver Titel in der Quellenliste) schreibt pptxgenjs
//    vor jeden Lauf ein eigenes <a:pPr>. Erlaubt ist nur eines am Absatzanfang – die übrigen entfernen.
async function nachbearbeiten(datei) {
  const JSZip = require("jszip");
  const zip = await JSZip.loadAsync(fs.readFileSync(datei));
  for (const name of Object.keys(zip.files)) {
    if (!name.startsWith("ppt/") || !name.endsWith(".xml")) continue;
    const alt = await zip.file(name).async("string");
    const neu = alt
      .replace(/lang="en-US"/g, 'lang="de-DE"')
      .replace(/(<\/a:r>)<a:pPr\b[^>]*\/>/g, "$1")
      .replace(/(<\/a:r>)<a:pPr\b[^>]*>.*?<\/a:pPr>/g, "$1");
    if (neu !== alt) zip.file(name, neu);
  }
  fs.writeFileSync(datei, await zip.generateAsync({ type: "nodebuffer", compression: "DEFLATE" }));
}

function sucheApplyTheme() {
  const basis = "/root/.claude/skills/synced";
  const kandidaten = [process.env.PPTX_SKILL && path.join(process.env.PPTX_SKILL, "scripts/apply_theme.js")];
  if (fs.existsSync(basis)) for (const d of fs.readdirSync(basis)) kandidaten.push(path.join(basis, d, "pptx/scripts/apply_theme.js"));
  const datei = kandidaten.find((k) => k && fs.existsSync(k));
  if (!datei) return null;
  // apply_theme.js sucht pptxgenjs (und dessen jszip) über NODE_PATH: auf unser node_modules zeigen
  process.env.NODE_PATH = [path.join(HIER, "node_modules"), process.env.NODE_PATH].filter(Boolean).join(path.delimiter);
  require("module").Module._initPaths();
  return require(datei).applyTheme;
}

bauen().catch((e) => { console.error(e); process.exit(1); });
