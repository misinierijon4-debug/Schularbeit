---
name: schul-praesentation
description: Kompletter Ablauf für Schul-Präsentationen und Referate als PowerPoint (.pptx) – vom Auftrag über Recherche und Gliederung bis zu fertigen, gestalteten Folien mit Sprechernotizen und Quellenfolie. Nutzen, wenn der Nutzer ein Referat, eine Präsentation, Folien, einen Vortrag oder eine PowerPoint für die Schule erstellen oder überarbeiten will.
---

# Schul-Präsentation erstellen

Ziel: eine Präsentation, die eine **sehr gute Note** verdient – fachlich korrekt, klar
aufgebaut, ansprechend gestaltet und vom Schüler frei vortragbar.

Für die technische Umsetzung (pptxgenjs, Validierung, Rendering) **immer zusätzlich den
eingebauten `pptx`-Skill laden** und dessen Regeln befolgen. Dieser Skill legt fest, *was*
auf die Folien kommt und *wie* sie für die Schule aussehen sollen.

## 1. Auftrag festhalten

Projektordner `projekte/<Fach>/<JJJJ-MM-TT>_<thema>/` anlegen und `auftrag.md` aus
`vorlagen/auftrag.md` befüllen. Fehlen Dauer, Klassenstufe oder Format: kurz nachfragen
oder eine plausible Annahme treffen und sie nennen.

Folienanzahl aus der Dauer ableiten: etwa **1 Inhaltsfolie pro 1–2 Minuten**
(10 Minuten ≈ 6–9 Inhaltsfolien, dazu Titel, Gliederung, Fazit, Quellen).

## 2. Recherche

Skill `recherche-quellen` verwenden. Ergebnis: `recherche.md` (Fakten mit Quellenkürzel)
und `quellen.md` (vollständige Angaben). Ohne belastbare Quellen keine Folien bauen.

## 3. Gliederung abstimmen

`gliederung.md` nach `vorlagen/gliederung.md` schreiben:
- Eine **Kernbotschaft** für den ganzen Vortrag in einem Satz.
- Pro Folie ein **Aussage-Titel** (z. B. „Die Mauer fiel durch einen Kommunikationsfehler“
  statt „Mauerfall“) und genau **eine Kernaussage**.
- Roter Faden: Einstieg (Frage, Bild, überraschende Zahl) → Hauptteil (logisch:
  chronologisch, Ursache→Wirkung, Problem→Lösung oder Pro/Contra) → Fazit → Quellen.

Die Gliederung dem Nutzer **kurz zeigen und bestätigen lassen**, bevor Folien gebaut werden.

## 4. Design festlegen

- Ein Theme wählen, das zum Thema passt (Skill `theme-factory` oder eigene Palette nach
  den Design Ideas im `pptx`-Skill). Eine dominante Farbe, 1–2 Nebenfarben, ein Akzent.
- Gibt die Schule eine Vorlage vor: **diese verwenden** (Template-Workflow im `pptx`-Skill).
- Lesbarkeit im Klassenraum (Beamer!): Fließtext **≥ 18 pt**, Titel **≥ 28 pt**,
  starker Kontrast, keine hellgrauen Texte auf Weiß, keine verspielten Schriften.
- Ein wiederkehrendes visuelles Motiv, aber keine Effekt-Spielereien
  (keine Animationen oder Übergänge, außer der Nutzer will sie ausdrücklich – Morph-Übergänge
  dann mit dem Skill `morph-uebergaenge` planen und einbauen).

## 5. Folien bauen

Als **strukturiertes Deck** nach dem `pptx`-Skill (Theme, Layouts, Platzhalter, Abschnitte).
Skript nach `build/` legen, damit Änderungen reproduzierbar bleiben.

Pflichtfolien:
1. **Titelfolie**: Thema, Untertitel, Name(n), Fach, Klasse, Datum.
2. **Einstieg/Gliederung**: worum es geht und in welcher Reihenfolge.
3. **Inhaltsfolien**: je eine Kernaussage, max. ~6 kurze Stichpunkte *oder* ein starkes
   Visual mit wenig Text. Wechselnde Layouts (Bild+Text, Zahl im Fokus, Vergleich,
   Zeitstrahl, Diagramm, Zitat) statt immer gleicher Aufzählungen.
4. **Fazit**: 2–3 wichtigste Erkenntnisse, ggf. eigene Bewertung/Ausblick.
5. **Quellenfolie**: alle Text- und Bildquellen (bei vielen Quellen auf mehrere Folien
   verteilen, Schrift darf hier kleiner sein, min. 12 pt).
6. Optional: „Vielen Dank – Fragen?“-Folie.

Inhaltliche Regeln:
- Stichpunkte statt ganzer Sätze; ganze Sätze gehören in die Sprechernotizen.
- Zahlen immer mit Einheit, Jahr und Quellenkürzel (klein unten auf der Folie).
- Diagramme nativ (`addChart`) mit Titel, Achsenbeschriftung und Datenlabels.
- Bilder nur mit geklärter Lizenz (siehe `recherche-quellen`); Bildnachweis auf der
  Folie (klein) **und** im Quellenverzeichnis.
- Fachbegriffe, die erklärt werden müssen, beim ersten Auftreten kurz definieren.

## 6. Sprechernotizen

Zu jeder Inhaltsfolie mit `slide.addNotes()` – Details im Skill `handout-und-sprechtext`.

## 7. Prüfen

1. `validate.py` aus dem `pptx`-Skill ausführen, Fehler im Generator beheben.
2. In PDF umwandeln und in Bilder rendern (nach `vorschau/`), **jede Folie ansehen**.
3. Skill `qualitaets-check` komplett durchgehen.
4. Erst dann dem Nutzer die fertige Datei mit kurzer Zusammenfassung übergeben
   (Folienanzahl, geschätzte Vortragszeit, offene Punkte).

## Überarbeiten bestehender Präsentationen

Erst mit `markitdown` und Thumbnails lesen, dann gezielt verbessern: Textmenge reduzieren,
Aussage-Titel, Quellen ergänzen, Design vereinheitlichen. Die Arbeit des Schülers
respektieren – keine Inhalte entfernen, ohne es zu sagen.
