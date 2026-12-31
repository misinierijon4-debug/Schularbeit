# 3D-Teile für die Fabrik

`Fabrikteile.glb` enthält zehn Teile, die in der Karte mehrfach vorkommen: Bodenplatte, Kesselplatte,
Kesselguss, Guss, Pfuetze, Ventilrad, Flansch, Kette, Fass und Schutt. Kein Teil hat mehr als 9.000 Dreiecke.

**Ohne Import läuft das Spiel genauso**, dann stehen an diesen Stellen einfachere Teile aus Roblox-Bausteinen.

## Ins Spiel bringen (ohne Studio)

1. `Fabrikteile.glb` als Modell zu Roblox hochladen, so wie die Monsterfigur (siehe `modelle/README.md`).
2. Die Nummer des Modells in `src/server/Ausstattung.luau` bei `MODELL` eintragen.
3. `./pruefen.sh` ausführen und das Spiel veröffentlichen.

Beim Start holt das Spiel die Teile und tauscht sie aus. Größe und Lage kommen aus der Karte.
Ob die Teile im Spiel richtig herum stehen, ist noch nicht geprüft.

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
