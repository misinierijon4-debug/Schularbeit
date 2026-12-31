# 3D-Teile für die Fabrik

`Fabrikteile.glb` enthält zehn Teile, die in der Karte mehrfach vorkommen: Bodenplatte, Kesselplatte,
Kesselguss, Guss, Pfuetze, Ventilrad, Flansch, Kette, Fass und Schutt. Kein Teil hat mehr als 9.000 Dreiecke.

**Ohne Import läuft das Spiel genauso**, dann stehen an diesen Stellen einfachere Teile aus Roblox-Bausteinen.

## In Roblox Studio holen (einmal)

1. `Fabrikteile.glb` herunterladen und `spiel.rbxlx` in Studio öffnen.
2. **Import 3D** öffnen, die Datei wählen, importieren. Die Teile einzeln lassen, nicht zusammenfassen.
3. Das neue Modell im **Explorer** in `Fabrikteile` umbenennen und auf **ServerStorage** ziehen.
4. Mit **F5** starten. Das Spiel tauscht die Teile beim Start selbst aus, Größe und Lage kommen aus der Karte.
5. Das Modell mit Rechtsklick als `.rbxm` speichern und Claude schicken, dann kommt es fest ins Projekt.

Steht ein Teil falsch herum: Bildschirmfoto an Claude schicken. Der Import wurde noch nicht in Studio getestet.

## Technik

Gruppen mit dem Attribut `Bauteil` enthalten die Ersatzteile und den unsichtbaren `Platz`, der Größe und Lage
vorgibt. `src/server/Ausstattung.luau` tauscht sie aus. Feste Hindernisse bleiben dabei unsichtbar stehen.

Neu erzeugen (Python mit `bpy`): `python fabrikteile.py <Texturordner> Fabrikteile.glb`

## Quellen der Texturen

Alle von ambientCG.com, Lizenz CC0 1.0, abgerufen am 31.12.2026, in den Farben verändert und neu gebacken:

- Rust 009: <https://ambientcg.com/a/Rust009>
- Rust 004: <https://ambientcg.com/a/Rust004>
- Concrete 044 D: <https://ambientcg.com/a/Concrete044D>

Formen, Schokolade, Risse und Lackreste sind selbst berechnet (`fabrikteile.py`).
