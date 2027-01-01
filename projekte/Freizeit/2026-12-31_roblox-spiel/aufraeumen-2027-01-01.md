# Aufgeräumt am 1. Januar 2027

Zwei andere KI-Werkzeuge hatten alle Zweige zusammengeführt und als Revision 24 und 25 veröffentlicht. Geprüft wurde `4ead60c` bis `af6a76a`.

## Behalten
- **Fabrik, Reise, Speicher, Ton, Film der Fabrik:** echte Fehler behoben, mit Tests (Nachzügler, verlorene Zutat nach Ausstieg, alte Teleportfehler, Gast ohne Gastgeber).
- **Lobby** mit vier Aufzügen und Freischalten (`4b152e5`), Schwierigkeit (`9210c81`).
- **Karten** Kirmes und Schule samt restlicher Räume, **Filme** beider Nächte, **Bewegungen** von Hasan und Roan. Diese drei sind noch nicht im Spiel gesehen worden.
- **Ausstattung.luau:** Ersatzteile verschwinden erst, wenn das 3D-Teil da ist. Alle 202 hochgeladenen Teile haben Textur und passen zu den 844 Stellen (auf dem echten Server geprüft).

## Verworfen
- Beide Spielabläufe (`src/*/Kirmes`, `src/*/Nachsitzen`, `Nacht/Kirmes`, `Nacht/Nachsitzen`): Jede Fahrt war nur mehrfaches Drücken eines Knopfs. `FilmKirmes` wurde nie aufgerufen, statt der
  Filme schwenkte eine Kamera über die leere Karte. Hasan war eine Figur aus Klötzen und erst im Finale da. Dazu kam eine eigene, unpassende Oberfläche.
- Die Tests dazu. Sie prüften die Attrappe und waren deshalb grün.
- Nacht 2 und 3 sind wieder geschlossen und ihre Karten nicht im veröffentlichten Spiel.

## Eigene Fehler, die dabei aufgefallen sind
- **Alle Kirmes-Modelle waren auf links gedreht** (Flächen nach innen), auch der Schulbaum. In Blender sieht man das nicht, in Roblox war alles durchsichtig. Ursache war `formwerk.netz`. Die GLB-Dateien
  sind jetzt richtig, `werkzeug/flaechen.py` und `tests/flaechen.luau` passen auf. **Alle 19 Kirmes-Dateien und `Schulteile.glb` sind seit
  dem 1. Januar als Fassung 2 neu hochgeladen, die Nummern in `Ausstattung.luau` gelten unverändert.** Auf dem echten Server geladen: 134 Teile, alle mit Textur, alles von Roblox zugelassen. Die
  Flächenrichtung ließ sich dort nicht auslesen, ein Blick im Spiel fehlt noch.
- Die `Bodenplatte` der Fabrik und Alans rechter Schuh sind ebenfalls auf links. Beim nächsten Hochladen mit beheben.
- Lobby: Von der Bank kam man ohne Springen nicht herunter, die Dose flog nicht, verriegelte Aufzüge konnte man betreten.
