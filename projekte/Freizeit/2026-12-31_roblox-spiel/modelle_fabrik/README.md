# 3D-Teile für die Fabrik

`Fabrikteile.glb` enthält zehn Teile, die in der Karte mehrfach vorkommen: Bodenplatte, Kesselplatte,
Kesselguss, Guss, Pfuetze, Ventilrad, Flansch, Kette, Fass und Schutt. Kein Teil hat mehr als 9.000 Dreiecke.

`Museumsteile.glb` enthält sieben Teile für den Anbau: Riesenei, Eischale, Schokohase, Schulkind, Riesenspur,
Kordelpfosten und Kordel. Das größte Teil hat 18.500 Dreiecke. **Diese Datei ist noch nicht hochgeladen.**

**Ohne Import läuft das Spiel genauso**, dann stehen an diesen Stellen einfachere Teile aus Roblox-Bausteinen.

## Im Spiel

Die Teile liegen als Modell 92884062319673 im Roblox-Konto. `src/server/Ausstattung.luau` holt sie beim Start
und tauscht sie aus. Größe und Lage kommen aus der Karte. Ob Vorder- und Rückseite stimmen, sieht man erst im Spiel.

Neue Fassung: Datei hochladen, die neue Nummer in der Liste `MODELLE` eintragen (0 = noch nicht hochgeladen),
`./pruefen.sh` ausführen. Für `Museumsteile.glb` ist der zweite Platz der Liste vorgesehen.

## Technik

Gruppen mit dem Attribut `Bauteil` enthalten die Ersatzteile und den unsichtbaren `Platz`, der Größe und Lage
vorgibt. `src/server/Ausstattung.luau` tauscht sie aus. Feste Hindernisse bleiben dabei unsichtbar stehen.

Neu erzeugen (Python mit `bpy`): `python fabrikteile.py <Texturordner> Fabrikteile.glb` und
`python museumsteile.py - Museumsteile.glb` (braucht keinen Texturordner). Ändern sich dabei die Maße, müssen sie in
`karte/museum.luau` bei `MASSE` nachgetragen werden.

## Quellen der Texturen

Alle von ambientCG.com, Lizenz CC0 1.0, abgerufen am 31.12.2026, in den Farben verändert und neu gebacken:

- Rust 009: <https://ambientcg.com/a/Rust009>
- Rust 004: <https://ambientcg.com/a/Rust004>
- Concrete 044 D: <https://ambientcg.com/a/Concrete044D>

Formen, Schokolade, Risse und Lackreste sind selbst berechnet (`fabrikteile.py`). Alle Formen und Texturen in
`Museumsteile.glb` sind vollständig selbst berechnet, ohne fremde Vorlagen und ohne Fotos (`museumsteile.py`).
