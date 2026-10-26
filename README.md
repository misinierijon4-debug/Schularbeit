# Schularbeit

## Referat „Der Jom-Kippur-Krieg 1973“

Präsentation für den Geschichtsunterricht (Oberstufe) von Erijon und Koray:
**[jom-kippur-krieg-1973.pptx](jom-kippur-krieg-1973.pptx)** – 12 Folien, 16:9, mit Sprechernotizen
(Sprecher je Folie vermerkt), Fotos von Wikimedia Commons und Übergang „Morphen“ auf allen Folien
(Fallback „Verblassen“ für Programme ohne Morph, z. B. ältere PowerPoint-Versionen oder LibreOffice).

Morph-Effekte: Die Titelfläche gleitet wie ein Vorhang weg, die Gliederungskarten steigen auf, ihre
Ziffern werden zur Kapitelnavigation oben rechts, Fotos und Stichpunkte wandern zwischen den Folien,
die Frontkarten verwandeln sich von Folie 5 zu 6, und das Oktober-Band des Zeitstrahls wächst zur
Fazit-Fläche. Dazu laufen automatische Animationen (ohne Klick) für Frontpfeile, DEFCON-Stufen,
Ölpreis-Diagramm und Zeitstrahl.

### Neu erzeugen

```bash
python3 werkzeuge/bilder_laden.py suchen   # Kandidaten von Wikimedia Commons suchen
python3 werkzeuge/bilder_laden.py laden    # Bilder + Bildnachweise nach bilder/ laden
python3 werkzeuge/praesentation_bauen.py   # jom-kippur-krieg-1973.pptx bauen
python3 werkzeuge/feinschliff.py jom-kippur-krieg-1973.pptx jom-kippur-krieg-1973.pptx
                                           # Feinschliff: runde Porträts, Beschriftungen, Kanten
python3 werkzeuge/morph_einbauen.py jom-kippur-krieg-1973.pptx jom-kippur-krieg-1973.pptx
                                           # Morph-Übergänge und Animationen einbauen
python3 werkzeuge/notizen_aktualisieren.py sprechertext.md jom-kippur-krieg-1973.pptx jom-kippur-krieg-1973.pptx
                                           # Vortragstext aus sprechertext.md in die Notizen übernehmen
```

Der Vortragstext steht getrennt nach Sprechern in [sprechertext.md](sprechertext.md).

`feinschliff.py` und `morph_einbauen.py` arbeiten auf jeder fertigen Fassung des Decks (auch auf nachträglich mit Bildern
ergänzten) und erwarten die Formnamen, die `praesentation_bauen.py` vergibt. Die Objekte außerhalb
der Folienfläche (links bzw. unterhalb) sind Absicht: Von dort gleiten sie per Morph herein oder hinaus.

- Optional `bilder/auswahl.json` anlegen, um je Motiv eine bestimmte Commons-Datei festzulegen,
  z. B. `{"camp_david": "File:Camp David, Menachem Begin, Anwar Sadat, 1978.jpg"}`.
- Fehlt ein Foto, setzt das Bauskript an seiner Stelle einen gekennzeichneten Platzhalter.
- Karten, Diagramm und Zeitstrahl werden vom Skript selbst gezeichnet (`werkzeuge/kartendaten.py`).

Benötigt: `python-pptx`, `Pillow`, `lxml`.
