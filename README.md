# Schularbeit

## Referat „Der Jom-Kippur-Krieg 1973“

Präsentation für den Geschichtsunterricht (Oberstufe) von Erijon und Koray:
**[jom-kippur-krieg-1973.pptx](jom-kippur-krieg-1973.pptx)** – 12 Folien, 16:9, mit Sprechernotizen
(Sprecher je Folie vermerkt) und Übergang „Verblassen“, zwischen Folie 5 und 6 „Morphen“.

### Neu erzeugen

```bash
python3 werkzeuge/bilder_laden.py suchen   # Kandidaten von Wikimedia Commons suchen
python3 werkzeuge/bilder_laden.py laden    # Bilder + Bildnachweise nach bilder/ laden
python3 werkzeuge/praesentation_bauen.py   # jom-kippur-krieg-1973.pptx bauen
```

- Optional `bilder/auswahl.json` anlegen, um je Motiv eine bestimmte Commons-Datei festzulegen,
  z. B. `{"camp_david": "File:Camp David, Menachem Begin, Anwar Sadat, 1978.jpg"}`.
- Fehlt ein Foto, setzt das Bauskript an seiner Stelle einen gekennzeichneten Platzhalter.
- Karten, Diagramm und Zeitstrahl werden vom Skript selbst gezeichnet (`werkzeuge/kartendaten.py`).

Benötigt: `python-pptx`, `Pillow`, `lxml`.
