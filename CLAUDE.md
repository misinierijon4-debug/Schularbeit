# CLAUDE.md – Arbeitsregeln für dieses Repo

In diesem Repo entstehen **Schularbeiten**: vor allem PowerPoint-Präsentationen (Referate),
dazu Handouts, Plakate, Ausarbeitungen und Lernmaterial. Ziel ist **immer hohe Qualität**:
inhaltlich korrekt, sauber belegt, gut gestaltet und vom Schüler selbst vortragbar.

## Sprache

- Antworte und schreibe Inhalte auf **Deutsch**, außer der Auftrag verlangt eine andere Sprache
  (z. B. Englisch- oder Französischunterricht).
- Fehlerfreie Rechtschreibung, Grammatik und Zeichensetzung (neue deutsche Rechtschreibung).
- Sprachniveau an die **Klassenstufe** anpassen: verständlich, aber fachlich korrekt.
  Fachbegriffe beim ersten Auftreten kurz erklären.

## Bevor du anfängst: Auftrag klären

Kläre (oder lies aus `auftrag.md`) diese Punkte, bevor du Inhalte produzierst.
Frag nur nach, was wirklich fehlt – sinnvolle Annahmen nennen statt endlos fragen.

1. **Fach & Thema** (genaue Aufgabenstellung der Lehrkraft, wenn vorhanden wörtlich)
2. **Klassenstufe / Schulform**
3. **Vortragsdauer** bzw. Umfang (→ Faustregel: 1–2 Minuten pro Folie)
4. **Format** (.pptx, Handout als .docx/.pdf, Plakat, …) und Abgabetermin
5. **Bewertungskriterien**, falls bekannt (Inhalt, Vortrag, Gestaltung, Quellen …)
6. Besondere Vorgaben (Pflichtfolien, Vorlage der Schule, Zitierweise, Gruppenarbeit)

## Projektstruktur

Jede Arbeit bekommt einen eigenen Ordner:

```
projekte/<Fach>/<JJJJ-MM-TT>_<thema-kurz>/
├── auftrag.md        # Aufgabenstellung & Rahmen (Vorlage: vorlagen/auftrag.md)
├── recherche.md      # Notizen, Fakten, jeweils mit Quellenangabe
├── quellen.md        # vollständiges Quellenverzeichnis inkl. Bildquellen
├── gliederung.md     # Aufbau / Folienplan (vor dem Bauen abstimmen!)
├── build/            # Erzeugungsskripte (z. B. pptxgenjs), Bilder, Assets
├── vorschau/         # gerenderte Folienbilder für die Kontrolle (nicht committen)
└── <Thema>.pptx      # Endergebnis (ggf. zusätzlich Handout, PDF)
```

Ordner- und Dateinamen: ohne Leerzeichen und Umlaute (`ae`, `oe`, `ue`, `ss`), z. B.
`projekte/Biologie/2026-11-03_photosynthese/`.

## Arbeitsablauf (immer in dieser Reihenfolge)

1. **Auftrag** → `auftrag.md` anlegen/ergänzen.
2. **Recherche** → Skill `recherche-quellen`. Nur belastbare Quellen, jede Aussage belegbar.
3. **Gliederung** → `gliederung.md` mit Kernaussage pro Folie; **dem Nutzer kurz zeigen**,
   bevor Folien gebaut werden.
4. **Erstellen** → Präsentationen mit Skill `schul-praesentation` (nutzt den `pptx`-Skill);
   Farben/Schriften ggf. mit `theme-factory`; Plakate mit `canvas-design`;
   Word/PDF-Handouts mit den `docx`- bzw. `pdf`-Skills.
5. **Sprechtext & Handout** → Skill `handout-und-sprechtext`.
6. **Stil glätten** → Skill `humanizer` auf alle Fließtexte (Ausarbeitung, Handout,
   Sprechernotizen): typische KI-Muster entfernen, ohne Fakten, Zahlen oder Quellen zu ändern.
   Gibt der Nutzer eine eigene Schreibprobe, deren Ton treffen. Deutsche Regeln gehen vor:
   Anführungszeichen „…“ bleiben, Gedankenstriche nur sparsam.
7. **Qualitätskontrolle** → Skill `qualitaets-check`. Nichts gilt als fertig, bevor dieser
   Check komplett durchlaufen ist (inkl. visueller Kontrolle der gerenderten Folien).

## Qualitätsstandards (nicht verhandelbar)

- **Keine erfundenen Fakten, Zahlen, Zitate oder Quellen.** Wenn etwas nicht sicher belegt
  ist: weglassen oder klar als unsicher markieren und dem Nutzer sagen.
- **Jede Präsentation hat eine Quellenfolie**; Bilder haben Quelle + Lizenz.
- **Eine Kernaussage pro Folie**, wenig Text (Stichpunkte, max. ~6 Zeilen), große Schrift
  (Fließtext ≥ 18 pt, Titel ≥ 28 pt), hoher Kontrast, einheitliches Design.
- **Sprechernotizen** auf jeder Inhaltsfolie, damit der Vortrag frei gehalten werden kann.
- Aufbau: Titelfolie → Gliederung/Einstieg → Hauptteil → Fazit → Quellen (→ ggf. Fragen).
- Zahlen mit Jahr und Quelle; Diagramme beschriftet (Titel, Achsen, Einheiten).
- Datei vor Abgabe validieren und rendern (siehe `pptx`-Skill: `validate.py`, Umwandlung
  in PDF/Bilder) und **jede Folie ansehen**: nichts abgeschnitten, nichts überlappt.

## Eigenständigkeit & Lernen

Der Schüler muss die Arbeit verstehen und selbst präsentieren können.
- Erkläre schwierige Inhalte bei Bedarf (Skill `learn`).
- Lege zu jeder Präsentation 3–5 **mögliche Rückfragen der Lehrkraft** mit kurzen Antworten an.
- Halte dich an Schulvorgaben zur KI-Nutzung, wenn der Nutzer sie nennt
  (z. B. Kennzeichnungspflicht).

## Technik-Hinweise

- `pptxgenjs`, `python-pptx`, LibreOffice (`soffice`) und `markitdown` sind in der
  Cloud-Umgebung vorinstalliert. Für LibreOffice den Wrapper aus dem `pptx`-Skill nutzen.
- Die Office-Skills `pptx`, `docx`, `pdf`, `xlsx` sind in Claude eingebaut und liegen
  deshalb nicht im Repo; die Skills in `.claude/skills/` ergänzen sie.
- Vorschau-Bilder, entpackte Office-Ordner und temporäre Dateien nicht committen
  (siehe `.gitignore`). Endergebnisse (.pptx, .pdf, .docx) **werden** committet.
- Commit-Nachrichten auf Deutsch, kurz und konkret (z. B. `Biologie: Folien 4–7 überarbeitet`).
