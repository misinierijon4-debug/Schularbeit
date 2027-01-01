# 3D-Teile für Hasans Kirmes

Geschnitzte Teile mit Farb-, Normal- und Rauheitstextur. Gebaut mit Blender über Python (`bpy`), wie in `modelle_fabrik`.
**Alle Formen und Texturen sind selbst berechnet.** Es stecken keine fremden Modelle, Fotos oder Texturen darin,
deshalb gibt es auch keine Lizenzen zu beachten.

| Datei | Inhalt |
|---|---|
| `Pferde.glb` | PferdA, PferdB, PferdC: drei Karussellpferde im Galopp, Hals und Kopf zur Schauseite gedreht |
| `Masken.glb` | acht Holzmasken: Lacht, Weint, Schreit, Nase, Puppe, Teufel, Greis, Halb (abgebrochen) |
| `Karussellbau.glb` | Dielen, Stufe, Pferdestange |
| `Karussellmitte.glb` | Mittelsäule mit Spiegeln und Orgel, Schwanengondel |
| `Karusselldach.glb` | Dachfelder mit Sparren und Kurbelwelle, Krone, Giebelschilder, Lampenketten, Schriftzüge |
| `Platzboden.glb` | Kopfsteinpflaster, Matsch mit Reifenspuren, Kies mit Pfützen |
| `Platzsachen.glb` | Laub, Kabelbrücke, Fahrscheine, Luftballon, Lichtmast, drei Aufsteller |
| `Bausatz.glb` | Wandfelder in Rot, Blau und Schwarz, Zierfries, Torbogen, Dachbinder, zwei Verstecke, Garderobe, Bauzaun |
| `Puppen.glb` | stehende und sitzende Puppe, sparsame Masken („Fern“) und Pappgäste für die Ränge |
| `Tafeln.glb` | elf Schilder, jedes auf Deutsch und Französisch |
| `Haupttor.glb` | lachendes Maul als Torbogen, Torflügel |
| `Kasse.glb` | Kassenhäuschen, Taschenlampe |
| `Riesenrad.glb` | ein Zwölftel des Rades, Nabe, Stützbock, Gondel, Schaltpult |
| `Geisterbahn.glb` | Schlund, Wagen, Gleis, Weichenhebel |
| `Spiegelkabinett.glb` | Sonnengesicht, zwei Spiegel |
| `Autoscooter.glb` | Wagen in Rot und Blau, Stromnetz |
| `Budengasse.glb` | Bude, Zielreihe, Zuckerwattemaschine, Glücksrad, Stofftiere |
| `Zirkuszelt.glb` | Dach, Zeltbahn, Manegenring, Rang, Scheinwerfer |
| `Wagenburg.glb` | Hasans Wohnwagen, Packwagen, Feuerstelle, Kistenstapel, Gras, Maskenleine |

Dreiecke und Maße jedes Teils stehen in `karte/kirmes/masse.luau`. Kein Teil hat mehr als 20.000 Dreiecke.

## Im Spiel

Noch nichts ist bei Roblox hochgeladen. In der Karte nennt das Attribut `Bauteil` an einer Gruppe das 3D-Teil, der
unsichtbare `Platz` gibt Größe und Lage vor. Bis zum Hochladen stehen dort einfache Ersatzteile. Feste Ersatzteile
bleiben danach als unsichtbares Hindernis stehen, die Wege ändern sich also nicht.
Den Tausch macht `src/server/Ausstattung.luau`. Nach dem Hochladen braucht jede Datei dort eine Zeile bei `MODELLE`.

## Neu bauen

```
pip install bpy scipy scikit-image pillow
python bauen.py <Zwischenordner>            # baut alles, was im Zwischenordner fehlt (etwa 75 Minuten)
python bauen.py <Zwischenordner> PferdA     # baut nur dieses Teil neu
python bauen.py <Zwischenordner> packen     # schreibt die GLB-Dateien und karte/kirmes/masse.luau
```

- `formwerk.py`: Schnitzen mit Abstandsfeldern (anleimen, abtragen, belegen)
- `lack.py`: Lack, Grundierung, Holz, Rost, Staub und Wasserspuren; backt alles auf ein leichtes Teil
- `pferde.py`, `masken.py`, `karussellteile.py`, `platzteile.py`, `bauten.py`, `hallen.py`: die Formen
- `teile.py`: Liste mit Farben, Dreiecken und Texturgröße

Vorne ist in Blender -Y, das ist in Roblox +Z.

## Vorbilder

Die Pferde folgen in Haltung und Zaumzeug den Karussellpferden von Friedrich Heyn (Neustadt an der Orla, um 1900).
Fotos aus Auktionen dienten nur zum Vergleichen und liegen nicht im Repo.
