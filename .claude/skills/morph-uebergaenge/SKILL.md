---
name: morph-uebergaenge
description: PowerPoint-Präsentationen mit Morph-Übergängen („Morphen“) planen, bauen und prüfen – Objekte gleiten, zoomen und verwandeln sich flüssig von Folie zu Folie. Nutzen, wenn der Nutzer Morph, Morphen, flüssige Übergänge, „schöne Animationen zwischen den Folien“, Zoom auf Karten oder Keynote-artige Effekte (Zauberei/Magic Move) in einer .pptx möchte. Ergänzt `schul-praesentation` und den `pptx`-Skill.
---

# Morph-Übergänge für Schul-Präsentationen

Morph verbindet zwei aufeinanderfolgende Folien: Objekte, die auf beiden Folien vorkommen,
werden von ihrem alten in den neuen Zustand animiert (Position, Größe, Drehung, Farbe,
Form). Man baut also keine Animationen, sondern **Zustände**, und PowerPoint rechnet die
Bewegung dazwischen aus.

Dieser Skill ergänzt `schul-praesentation` (Inhalt, Ablauf) und den `pptx`-Skill (Technik).
Alle Regeln aus `CLAUDE.md` gelten weiter: Morph ist Gestaltung und ersetzt keinen Inhalt.

## Fakten, die man kennen muss

Quelle: Microsoft Support, „Verwenden des Übergangs ‚Morphen‘ in PowerPoint“ und
„Übergang ‚Morphen‘: Tipps und Tricks“ (abgerufen 15.12.2026).

| Programm | Morph |
|---|---|
| PowerPoint für Microsoft 365 (Windows/Mac), 2019, 2021, 2024 | ✅ abspielen und bearbeiten |
| PowerPoint im Web (Datei in OneDrive für Arbeit/Schule bzw. SharePoint) | ✅ |
| PowerPoint für iPad, iPhone, Android | ✅ abspielen |
| PowerPoint 2016 | nur mit bestimmten Updates, sonst Überblenden |
| LibreOffice, Google Präsentationen, PDF-Export | ❌ nur Endzustände bzw. Überblenden |

- Der Übergang gehört auf die **Zielfolie** (Folie 3 trägt den Morph von 2 → 3).
- **`!!Name`-Regel:** Zwei Objekte mit demselben Namen, der mit `!!` beginnt, werden
  erzwungen verbunden, auch Kreis → Rechteck. Bedingungen: gleicher Objekttyp
  (Form/Textfeld ↔ Form/Textfeld, Bild ↔ Bild, Tabelle ↔ Tabelle), Name pro Folie
  **eindeutig**, ein `!!`-Objekt wird nie mit einem Objekt ohne `!!` verbunden.
- **Diagramme morphen nicht**, sie werden nur überblendet.
- Effektoptionen: **Objekte** (Standard), **Wörter** (gleiche Wörter wandern an ihre neue
  Stelle), **Zeichen** (Anagramm-Effekt).
- Objekt nur auf Folie A → blendet aus. Nur auf Folie B → blendet ein.
  Objekt außerhalb der Folie geparkt → **fliegt herein/hinaus**.

## Ablauf

### 1. Morph-Drehbuch in `gliederung.md`

Unter den normalen Folienplan eine zweite Tabelle. Jede Bewegung braucht einen Grund
(Zoom auf den Raum, Vergleich, nächster Schritt eines Prozesses). Bewegung ohne Grund lenkt ab.

```markdown
## Morph-Drehbuch

**Wiederkehrendes Motiv:** z. B. die Karte, die von Folie zu Folie näher heranzoomt

| Übergang | Was bewegt sich (`!!Name`) | Bedeutung | Art | Dauer |
|---|---|---|---|---|
| 1 → 2 | `!!karte` zoomt Welt → Region, `!!titel` wandert nach oben | Wir reisen in den Raum | objekte | 1,5 s |
| 2 → 3 | `!!marker` springt zur Stadt, `!!info` fliegt von rechts herein | Fallbeispiel | objekte | 1,25 s |
```

Dem Nutzer zusammen mit der Gliederung zeigen.

### 2. Bauen mit pptxgenjs: „Bühne“ + Zustände

Objekte, die über mehrere Folien leben, bekommen einen festen `!!Namen` über
`objectName` und werden über **Fabrik-Funktionen** erzeugt. pptxgenjs verändert
Options-Objekte beim Benutzen, deshalb jedes Mal ein frisches Objekt bauen.

```js
const W = 13.333, H = 7.5;            // pres.layout = "LAYOUT_WIDE"
const AUSSEN_RECHTS = W + 0.5;        // Parkplatz für „fliegt herein“

const buehne = {
  karte:  (s, lage) => s.addImage({ path: "build/karte.png", ...lage, objectName: "!!karte", altText: "Karte …" }),
  marker: (s, lage) => s.addShape(pres.shapes.OVAL, { ...lage, fill: { color: C.accent2 }, line: { color: C.background1, width: 2 }, objectName: "!!marker" }),
  info:   (s, lage) => s.addShape(pres.shapes.ROUNDED_RECTANGLE, { ...lage, rectRadius: 0.15, fill: { color: C.background1 }, objectName: "!!info" }),
};

// Zoom auf einen Punkt eines Bildes im Folienformat 16:9.
// fx, fy = Fokuspunkt im Bild (0–1), k = Zoomfaktor (1 = ganze Folie)
function zoom(fx, fy, k) {
  const w = W * k, h = H * k;
  const x = Math.min(0, Math.max(W - w, W / 2 - fx * w));   // keine leeren Ränder
  const y = Math.min(0, Math.max(H - h, H / 2 - fy * h));
  return { x, y, w, h };
}

buehne.karte(folie1, zoom(0.5, 0.5, 1));        // Welt
buehne.karte(folie2, zoom(0.53, 0.42, 3.5));    // Region
buehne.info(folie2, { x: AUSSEN_RECHTS, y: 1.6, w: 4.6, h: 4.8 });  // wartet draußen
buehne.info(folie3, { x: 8.2, y: 1.6, w: 4.6, h: 4.8 });            // fliegt herein
```

Bauregeln:
- **Titel** über den Titel-Platzhalter des Layouts: `add_morph.py` benennt ihn auf jeder
  Folie in `!!titel` um (pptxgenjs ignoriert `objectName` bei Platzhaltern).
- Pro Übergang **höchstens 2–3 Dinge**, die sich deutlich bewegen. Der Rest steht still
  oder blendet ruhig ein.
- Ein Text, der sich bewegen *und* ändern soll: gleiches Textfeld, gleicher `!!Name`.
  Bleiben dabei Wörter gleich, Art `woerter` wählen.
- Echte Daten bleiben **native Diagramme** (`addChart`), auch wenn sie nicht morphen:
  Morph bewegt dann nur die Dinge um das Diagramm herum.
- Keine Gruppen für Morph-Objekte. Jedes bewegte Teil ist ein eigenes Objekt.
- **Jede Folie muss auch ohne Bewegung vollständig und lesbar sein.** PDF, Ausdruck,
  LibreOffice und ältere PowerPoints zeigen nur die Endzustände.
- Sprechernotizen bekommen einen Hinweis wie `[Klick → Karte zoomt nach Kenia, kurz warten]`,
  damit der Vortragende nicht in die Bewegung hineinredet.

### 3. Morph einsetzen

Nach `pres.writeFile()` (und ggf. `applyTheme`) im Build-Skript:

```bash
python .claude/skills/morph-uebergaenge/scripts/add_morph.py Vortrag.pptx --plan build/morph-plan.json
```

`morph-plan.json` folgt dem Drehbuch:

```json
{
  "standard": {"art": "objekte", "dauer": 1.25},
  "2":  {"dauer": 1.6},
  "5":  {"art": "woerter"},
  "12": {"art": "ueberblenden", "dauer": 0.8}
}
```

Ohne Plan: alle Folien ab 2 mit Morph (Objekte, 1,25 s). Das Skript ersetzt vorhandene
Übergänge (mehrfach ausführbar), benennt Titel-Platzhalter in `!!titel` um, entfernt
Ordner-Einträge aus dem ZIP (stören in OneDrive/PowerPoint im Web), fasst gleiche Bilder
zu einer Datei zusammen (pptxgenjs bettet ein Bild sonst auf jeder Folie neu ein) und setzt
`autoCompressPictures="0"`, damit PowerPoint große Kartenbilder beim Speichern nicht
herunterrechnet und die Zooms scharf bleiben (abschaltbar mit `--komprimieren-erlauben`).

Richtwerte für die Dauer: normal **1,0–1,5 s**, großer Karten-Zoom bis **2,0 s**,
Quellen-/Schlussfolie schlicht `ueberblenden`.

### 4. Prüfen

1. `validate.py` aus dem `pptx`-Skill (muss bestehen).
2. Rendern wie im `pptx`-Skill (PDF → `pdftoppm` nach `vorschau/`), **jede Folie ansehen**:
   Jeder Endzustand muss für sich gut aussehen.
3. Bewegungen prüfen:
   ```bash
   python .claude/skills/morph-uebergaenge/scripts/morph_check.py Vortrag.pptx --bilder vorschau --ausgabe vorschau/morph
   ```
   Liefert pro Übergang, was sich verbindet, verschiebt, skaliert, ein-/ausblendet oder
   hereinfliegt, und meldet Fehler (doppelte `!!Namen`, Typwechsel Bild ↔ Form,
   Morph ohne gemeinsames Objekt). Die Bilder in `vorschau/morph/` zeigen die Wege
   (orange = vorher, grün = nachher). Kreuzen sich viele Wege oder fliegt Text quer
   über Inhalte, Zustände ändern.
4. **Abnahme in echtem PowerPoint durch den Nutzer.** Hier lässt sich Morph nicht
   abspielen. Den Nutzer bitten, die Bildschirmpräsentation einmal komplett
   durchzuklicken, und dabei auf Folgendes zu achten: flüssig, nichts springt, nichts
   blinkt doppelt, Text lesbar, sobald die Bewegung steht. Tipp für den Vortragstag:
   vorher am Schul-PC testen. Läuft dort nur PowerPoint 2016 oder LibreOffice, sieht man
   nur Überblendungen; die Präsentation funktioniert trotzdem.

## Muster, die in Erdkunde gut funktionieren

| Muster | So geht's | Passt für |
|---|---|---|
| **Karten-Zoom** | Ein großes Kartenbild `!!karte`, mit `zoom()` immer näher heran | Lage, Raumbeispiele, Welt → Land → Stadt |
| **Wandernder Marker** | `!!marker` springt von Ort zu Ort, Karte bleibt | Routen, Fallbeispiele, Flüsse |
| **Kreis wird Karte** | Kleiner Kreis `!!info` (Icon) wird zur großen Inhaltskarte (Kreis ↔ abgerundetes Rechteck geht dank `!!`) | Begriff → Erklärung |
| **Gliederung wird Kapitel** | Punkte `!!kap1…` der Gliederung; der aktive wird zum großen Kapiteltitel, die anderen parken außerhalb | Kapitelwechsel |
| **Profil/Schichten** | Schichten `!!schicht1…` (Erdaufbau, Höhenstufen, Klimazonen) – die besprochene wird groß, die anderen schmal | Aufbau, Stufen |
| **Kreislauf** | Pfeile und Stationen bleiben, ein Hervorhebungskreis `!!fokus` wandert zur nächsten Station | Wasserkreislauf, Plattentektonik |
| **Vorher/Nachher** | Gleiche Szene, Objekte ändern Größe/Farbe (z. B. Gletscher schrumpft – nur mit belegten Daten) | Wandel, Klimafolgen |
| **Ruhiger Hintergrund** | 1–2 große, weiche Formen `!!bg1/!!bg2` verschieben sich leicht von Folie zu Folie | Motiv für das ganze Deck |

### Karten selbst zeichnen (empfohlen)

Für scharfe Zooms braucht das Kartenbild genug Pixel: Breite ≥ **1920 px × maximaler
Zoomfaktor** (Zoom 4 → ca. 7700 px). Flächige Karten als PNG halten die Datei klein.
Bewährt: **Natural Earth** (gemeinfrei, naturalearthdata.com) mit `geopandas` +
`matplotlib` rendern (`pip install geopandas matplotlib`, falls nicht vorhanden).
Seitenverhältnis 16:9, Farben aus dem Theme, Beschriftungen ≥ 18 pt *bezogen auf die
Zoomstufe, in der sie gelesen werden* (oder Beschriftung als eigenes Textfeld auf die Folie).
Auf der Quellenfolie: „Kartengrundlage: Natural Earth (gemeinfrei), eigene Darstellung“.

**Obergrenze beim Zoomen:** Ein Bild darf auf der Folie höchstens ca. **80 Zoll** breit
werden (Zoom 6 bei 13,33 Zoll Folienbreite). LibreOffice zeigt größere Bilder gar nicht mehr
an (getestet: Zoom 6 geht, Zoom 8 und 10 bleiben leer); PowerPoint selbst ist hier nicht
geprüft. Für stärkere Zooms eine zweite **Detailkarte** im selben Kartennetz rendern
(eigener Name, z. B. `!!karte_detail`). Sie wächst aus einem winzigen Rahmen an genau der
passenden Stelle der Übersichtskarte heraus und schrumpft am Ende dorthin zurück (dabei
`transparency: 100`). So wirkt es wie ein einziger durchgehender Zoom. Umgesetzt in
`projekte/Erdkunde/2026-12-15_standortfaktoren/build/` (`karten.py` + `build.js`).
Fremde Karten oder Satellitenbilder nur mit geklärter Lizenz (Skill `recherche-quellen`).

## Dosierung

Lehrkräfte bewerten Gestaltung danach, ob sie das Verstehen unterstützt. Ein durchgehendes
Motiv (z. B. die zoomende Karte) wirkt hochwertiger als zehn verschiedene Effekte.
Keine zusätzlichen Klick-Animationen, außer der Nutzer will sie. Kein Morph, das Text
quer über die Folie wirbeln lässt.
