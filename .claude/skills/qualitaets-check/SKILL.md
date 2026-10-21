---
name: qualitaets-check
description: Abschließende Qualitätskontrolle für jede Schularbeit vor der Abgabe – Inhalt, Quellen, Sprache, Design, Formalia und technische Prüfung von PowerPoint-, Word- und PDF-Dateien. Nutzen, bevor eine Präsentation, ein Handout oder eine Ausarbeitung als fertig übergeben wird, oder wenn der Nutzer eine Arbeit prüfen, korrigieren oder bewerten lassen will.
---

# Qualitäts-Check vor der Abgabe

Eine Arbeit ist erst **fertig**, wenn alle Punkte geprüft sind. Probleme selbst beheben;
was sich nicht beheben lässt, dem Nutzer klar nennen. Am Ende eine kurze Zusammenfassung
ausgeben (✅ erfüllt / ⚠️ Hinweis / ❌ offen).

## 1. Auftrag erfüllt?

- [ ] Aufgabenstellung aus `auftrag.md` vollständig beantwortet, Thema nicht verfehlt.
- [ ] Alle Pflichtvorgaben umgesetzt (Vorlage, Pflichtfolien, Umfang, Format).
- [ ] Vortragszeit passt (Summe der Zeitangaben in den Notizen ≈ Vorgabe).
- [ ] Bewertungskriterien – falls bekannt – Punkt für Punkt abgedeckt.

## 2. Inhalt

- [ ] Fachlich korrekt; jede Zahl/Aussage hat eine Quelle in `quellen.md`.
- [ ] Keine erfundenen Fakten, Zitate oder Quellen (Stichproben gegen die Quellen prüfen).
- [ ] Roter Faden: Einstieg → logischer Hauptteil → Fazit; Folientitel als Aussagen.
- [ ] Eine Kernaussage pro Folie; nichts Wichtiges fehlt, nichts Überflüssiges.
- [ ] Fachbegriffe erklärt; Niveau passt zur Klassenstufe.
- [ ] Fazit greift die Einstiegsfrage bzw. Kernbotschaft auf.

## 3. Quellen & Rechte

- [ ] Quellenfolie/-verzeichnis vorhanden, einheitlich formatiert, mit Abrufdatum.
- [ ] Jedes Bild mit Bildnachweis (Urheber, Lizenz, Quelle).
- [ ] Wörtliche Zitate gekennzeichnet und exakt.

## 4. Sprache

- [ ] Rechtschreibung, Grammatik, Zeichensetzung Folie für Folie geprüft
      (auch Notizen, Diagrammbeschriftungen, Quellen).
- [ ] Einheitliche Schreibweisen (Zahlen, Datumsformat, Namen, Anführungszeichen „…“).
- [ ] Stichpunkte parallel formuliert; keine Satzungetüme auf Folien.

## 5. Design (an gerenderten Bildern prüfen, nicht nur am Code!)

Präsentation nach PDF umwandeln und in Bilder rendern (`pptx`-Skill), jede Folie ansehen:
- [ ] Kein Text abgeschnitten, kein Überlauf, nichts überlappt, nichts ragt über den Rand.
- [ ] Schriftgrößen: Fließtext ≥ 18 pt, Titel ≥ 28 pt (Quellenfolie ≥ 12 pt).
- [ ] Ausreichender Kontrast (auch für Beamer); Farben und Schriften einheitlich.
- [ ] Ausrichtung und Abstände konsistent; Bilder scharf und nicht verzerrt.
- [ ] Abwechslungsreiche Layouts statt reiner Aufzählungsfolien.
- [ ] Diagramme mit Titel, Achsen, Einheiten, Datenquelle.
- [ ] Titelfolie mit Name(n), Fach, Klasse, Datum.

## 6. Vortrag

- [ ] Sprechernotizen auf jeder Inhaltsfolie, in gesprochener Sprache.
- [ ] `rueckfragen.md` mit 3–5 möglichen Fragen und Antworten vorhanden.
- [ ] Handout (falls verlangt) max. 1 Seite und passend zur Präsentation.

## 7. Technik

- [ ] `.pptx`: `validate.py` aus dem `pptx`-Skill ohne Fehler.
- [ ] Datei lässt sich in LibreOffice öffnen/umwandeln (Ersatz für den PowerPoint-Test).
- [ ] Nur Standardschriften oder eingebettete Schriften (Schulrechner haben oft nur
      Standard-Fonts) – im Zweifel Calibri/Arial/Segoe-kompatible Schriften wählen.
- [ ] Dateiname sinnvoll: `<Fach>_<Thema>_<Nachname>.pptx` (ohne Leerzeichen/Umlaute).
- [ ] Zusätzlich eine **PDF-Version** als Sicherheitskopie für den Vortrag erstellt.
- [ ] Ergebnisdateien im Projektordner und committet; Vorschau-Bilder nicht committet.

## Abschluss an den Nutzer

Kurze Übergabe: Dateien (Pfade), Folienanzahl, geschätzte Vortragszeit, Ergebnis des
Checks, offene Punkte und 2–3 Tipps zum Üben.
