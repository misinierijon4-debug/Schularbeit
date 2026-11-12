# Schularbeit

Mein Arbeitsplatz für Schulaufgaben – vor allem **PowerPoint-Präsentationen**, aber auch
Handouts, Plakate und Ausarbeitungen. Die Arbeit entsteht zusammen mit Claude Code;
die Regeln dafür stehen in [`CLAUDE.md`](CLAUDE.md).

## So starte ich eine neue Arbeit

1. Claude Code in diesem Repo öffnen.
2. Den Auftrag beschreiben, z. B.:
   > Neues Referat in Geschichte, Klasse 9: „Der Fall der Berliner Mauer“, 10 Minuten,
   > Abgabe als PowerPoint am 12.11.
3. Claude legt `projekte/<Fach>/<Datum>_<Thema>/` an, füllt `auftrag.md` aus,
   recherchiert mit Quellen und zeigt mir zuerst die **Gliederung**.
4. Nach meinem OK entstehen Folien, Sprechernotizen, Quellenfolie und optional ein Handout.
5. Zum Schluss läuft der **Qualitäts-Check**, erst dann ist die Arbeit fertig.

Tipp: Die Aufgabenstellung der Lehrkraft und die Bewertungskriterien möglichst wörtlich
mitgeben, dann passt das Ergebnis am besten.

## Aufbau

```
.
├── CLAUDE.md              # Regeln & Qualitätsstandards für Claude
├── README.md
├── vorlagen/
│   ├── auftrag.md         # Steckbrief für jede neue Arbeit
│   └── gliederung.md      # Vorlage für den Folienplan
├── projekte/              # eine Unterordner-Ebene pro Fach, dann pro Arbeit
└── .claude/skills/        # Skills, die Claude automatisch nutzt
```

## Skills

| Skill | Wofür | Herkunft |
|---|---|---|
| `schul-praesentation` | Kompletter Ablauf für Referate/Präsentationen (.pptx) | eigener Skill |
| `recherche-quellen` | Seriöse Quellen finden, Fakten prüfen, richtig zitieren, Bildrechte | eigener Skill |
| `handout-und-sprechtext` | Sprechernotizen, Karteikarten, Handout, mögliche Rückfragen | eigener Skill |
| `qualitaets-check` | Abschluss-Checkliste vor jeder Abgabe | eigener Skill |
| `theme-factory` | 10 fertige Farb- und Schrift-Themes für Folien & Dokumente | Anthropic (Apache 2.0) |
| `canvas-design` | Plakate und Grafiken als PNG/PDF | Anthropic (Apache 2.0) |
| `learn` | Themen wirklich verstehen (Erklärmodus) | Anthropic (Apache 2.0) |
| `humanizer` | Texte von typischen KI-Mustern befreien, damit sie natürlich klingen | [blader/humanizer](https://github.com/blader/humanizer) v4.0.0 (MIT) |

Zusätzlich nutzt Claude die eingebauten Office-Skills **`pptx`**, **`docx`**, **`pdf`**
und **`xlsx`**. Diese sind Teil von Claude selbst (nicht frei weiterverteilbar) und
liegen daher nicht im Repo.

## Qualitätsversprechen

- Keine erfundenen Fakten oder Quellen – alles ist belegt.
- Klare, ansprechende Folien mit wenig Text und großer Schrift.
- Sprechernotizen, damit ich frei vortragen kann.
- Quellenverzeichnis inkl. Bildquellen.
- Rechtschreibung geprüft, jede Folie visuell kontrolliert.
