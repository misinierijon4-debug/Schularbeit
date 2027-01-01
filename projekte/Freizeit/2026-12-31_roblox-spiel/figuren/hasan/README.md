# Hasan, der Kirmesdirektor

Die Holzmaske ist Hasans Gesicht. Die kurzen, dunklen Strähnen unter dem Zylinder, die Wangen, das schiefe Grinsen, der Riss und das einzelne leuchtende Auge machen ihn erkennbar. Fünf kleine Masken hängen an seinem Gürtel. Das Modell ist 7,69 Studs hoch und besteht aus neun Meshes mit insgesamt 19.972 Dreiecken.

## In Roblox Studio

1. In einer leeren Testwelt im Bearbeitungsmodus `Studio/Hasan.gltf` über den 3D-Import öffnen. `Hasan.bin`, `Frack.jpg` und `Holz.png` im selben Verzeichnis lassen. Alle neun Meshes unter einem Model mit ihren ursprünglichen Namen und Achsen importieren.
2. Im Explorer das importierte Model im Workspace auswählen. Den vollständigen Inhalt von `Studio/Montage.luau` einmal in der Befehlszeile ausführen. Das ausgewählte Resultat steht neben dem unveränderten Import.
3. Das neue Model als lokale Modelldatei speichern. Es ist für `ServerStorage.Monster.Hasan` vorgesehen. Das Spiel nutzt weiterhin Choco-Alan. Das Verkleiden und der Wechsel zwischen Monstern sind Spielmechaniken, die der Modellimport allein nicht aktiviert.

Die sechs Motor6D-Gelenke heißen wie in `../../src/shared/MonsterPosen.luau`. Der Montagelauf mit Testobjekten und der erneute glTF-Import in Blender wurden geprüft. Offen ist der Test in Studio, insbesondere Hände bei Jagd und Fang, der Hut an Türrahmen und die Darstellung auf dem Handy.

## Modell ändern und prüfen

Vom Verzeichnis dieser Datei aus ausführen. Der Bau braucht Python 3 mit NumPy. Der Montagetest braucht zusätzlich die Linux-Bibliothek liblua5.4. Die Vorschau wurde mit Blender 4.3.2 erzeugt.

```sh
python3 werkstatt/bauen.py
cd Studio
python3 ../werkstatt/montagetest.py
blender -b --factory-startup --python-exit-code 1 -P ../werkstatt/pruefung.py
blender -b --factory-startup --python-exit-code 1 -P ../werkstatt/licht.py -- Ganz 960 52
blender -b --factory-startup --python-exit-code 1 -P ../werkstatt/licht.py -- Angriff 880 48
```

- Form, Proportionen, Haltung und UV-Koordinaten in `werkstatt/direktor.py` bearbeiten. Den Export übernimmt `werkstatt/ausgabe.py`.
- Gelenke und Licht in `werkstatt/Montage.template` ändern. Bei verschobenen Gelenken auch die Drehpunkte anpassen. `make.py` übernimmt beim Bau die Maße und Zuordnung der Meshes.
- Der Bau überschreibt `Hasan.gltf`, `Hasan.bin` und `Montage.luau`. Diese Dateien mit den geänderten Quellen einchecken. Die Vorschau `Hasan-Nacht.glb` enthält die Texturen und wird bei jedem Bau lokal erzeugt.
- Die geschnitzte Maske verwendet `Studio/Holz.png`. Der Materialatlas `Studio/Frack.jpg` liegt fertig bei. Für einen neuen Atlas im Ordner Studio mit C++ und ImageMagick optional `g++ -O3 ../werkstatt/stoff.cpp -o /tmp/hasan-stoff && /tmp/hasan-stoff | convert ppm:- -quality 94 Frack.jpg` ausführen und danach neu bauen.
