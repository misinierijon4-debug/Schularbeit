# 3D-Teile für die Fabrik

`Fabrikteile.glb` enthält zehn Teile, die in der Karte mehrfach vorkommen: Bodenplatte, Kesselplatte,
Kesselguss, Guss, Pfuetze, Ventilrad, Flansch, Kette, Fass und Schutt. Kein Teil hat mehr als 9.000 Dreiecke.

`Museumsteile.glb` enthält sieben Teile für den Anbau: Riesenei, Eischale, Schokohase, Schulkind, Riesenspur,
Kordelpfosten und Kordel. Das größte Teil hat 18.500 Dreiecke. **Diese Datei ist noch nicht hochgeladen.**

`Raumteile.glb` enthält siebzehn Teile für die anderen Räume: Statuenkopf, Statueangst, Statuegreift, Gesicht,
Tafel, Haende, Sack, Haengesack, Kiste, Stuhl, Spindblatt, Generator, Greifer, Kinderform, Formblech,
Fliesenwand und Eiszapfen. Kein Teil hat mehr als 18.300 Dreiecke, die meisten unter 10.000.

**Ohne Import läuft das Spiel genauso**, dann stehen an diesen Stellen einfachere Teile aus Roblox-Bausteinen.

## Im Spiel

`Fabrikteile.glb` liegt als Modell 92884062319673 im Roblox-Konto. `Raumteile.glb` als 72393836301042.
`src/server/Ausstattung.luau` holt die Modelle aus der Liste `MODELLE` beim Start und tauscht die Teile aus.
Größe und Lage kommen aus der Karte. Ob Vorder- und Rückseite stimmen, sieht man erst im Spiel.

Neue Fassung: Datei hochladen, die neue Nummer in ihre Zeile bei `MODELLE` eintragen, `./pruefen.sh` ausführen.
Eine weitere GLB-Datei bekommt eine eigene Zeile. Die Namen der Teile müssen in allen Dateien verschieden sein.
Eine Zeile mit 0 heißt: noch nicht hochgeladen (zurzeit `Museumsteile.glb`).

## Technik

Das Attribut `Bauteil` nennt das 3D-Teil. Es gibt zwei Arten:

- **Gruppe:** einfache Ersatzteile und ein unsichtbarer `Platz`, der Größe und Lage vorgibt.
- **Einzelteil:** Das 3D-Teil hat genau Größe und Lage dieses Teils. Hindernisse und Teile mit Spielpunkten
  bleiben unsichtbar stehen, zum Beispiel die Köpfe, die sich drehen, und die Tafeln auf dem Band.

Neu erzeugen (Python mit `bpy`): `python fabrikteile.py <Texturordner> Fabrikteile.glb`, ebenso `raumteile.py`.
Gemeinsames steht in `werkstatt.py`. Mit `TEILE=<Ordner>` bleiben schon gebackene Teile erhalten.
`python museumsteile.py - Museumsteile.glb` braucht keinen Texturordner. Ändern sich dabei die Maße, müssen sie in
`karte/museum.luau` bei `MASSE` nachgetragen werden.

## Quellen der Texturen

Alle von ambientCG.com, Lizenz CC0 1.0, abgerufen am 31.12.2026, in den Farben verändert und neu gebacken:

- Rust 009: <https://ambientcg.com/a/Rust009>
- Rust 004: <https://ambientcg.com/a/Rust004>
- Wood 035: <https://ambientcg.com/a/Wood035>
- Concrete 044 D: <https://ambientcg.com/a/Concrete044D>

Formen, Schokolade, Stoff, Kacheln, Eis, Risse und Lackreste sind selbst berechnet (`werkstatt.py`).
Alle Formen und Texturen in `Museumsteile.glb` sind vollständig selbst berechnet, ohne fremde Vorlagen und ohne Fotos.
