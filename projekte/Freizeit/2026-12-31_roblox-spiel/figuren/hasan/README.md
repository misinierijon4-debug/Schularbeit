# Hasan, der Kirmesdirektor

Eine überlange Holzmarionette im zerrissenen Zirkusfrack, die ihre Fäden gekappt hat. Die Holzmaske ist Hasans Gesicht. Haaransatz, Brauen, Nase, schiefes Grinsen, rote Dreiecke, geklammerter Riss und das eine leuchtende Auge stammen direkt aus `werkstatt/Gesicht.png` und müssen erkennbar bleiben.

Was an ihm nicht stimmt:

- Der Kiefer klappt an Schlitzen neben dem Mund auf. Dahinter stehen Splitterzähne.
- Der linke Arm hat zwei Ellbogen, der zweite knickt verkehrt herum. Das rechte Knie klappt nach hinten weg.
- Der Handschuh rechts hat einen Finger zu viel, Holzspitzen bohren sich durch die Kuppen.
- Der Brustkorb ist offen. Hinter den Rippen steckt eine Maske, und von innen umklammern Holzfinger die Frackkante.
- Am Hinterkopf ist ein zweites Gesicht festgeschnallt, das nach hinten schaut. Wirbeldornen haben die Rückennaht gesprengt.
- Fünf gestohlene Masken hängen am Gürtel.

Blut gibt es nur als eingetrocknete Spuren an Krallen und Handschuh.

## Technik

| | |
| --- | --- |
| Höhe | 8,6 Studs (Choco-Alan: 8,5), Türen haben 9 |
| Meshes | 17, höchstens 15.106 Dreiecke je Mesh, zusammen 50.226 |
| Materialien | 2 Atlanten mit je Farbe, Relief und Oberfläche (Rauheit/Metall) in 2048 × 2048, dazu das leuchtende Auge |
| Gelenke | 15 Motor6D |

Die sechs Hauptgelenke heißen und liegen wie bei Choco-Alan. Schrittlänge und Kamera des Jumpscares passen deshalb ohne Anpassung, und `src/shared/MonsterPosen.luau` bleibt unverändert. Kiefer, Ellbogen, Knie, Füße und Frackschöße bewegt `src/shared/HasanPosen.luau`. `src/client/Monster/Figur.luau` schaltet das Modul ein, sobald ein Modell das Attribut `Bewegung = "Hasan"` trägt. Die Montage setzt es. Ohne das Modul bleiben die Zusatzgelenke in Ruhelage.

Für Handys: Die Figur hat etwa ein Fünftel der Dreiecke von Choco-Alan (248.046). Feine Details stecken im Relief statt im Mesh, Transparenz kommt nicht vor, entfernte Meshes vereinfacht Roblox selbst (`RenderFidelity = Automatic`). Kleinteile werfen keinen eigenen Schatten. Sind die Texturen zu schwer, `python bauen.py 1024` ausführen.

## In Roblox Studio

1. In einer leeren Testwelt im Bearbeitungsmodus `Studio/Hasan.gltf` über den 3D-Import öffnen. `Hasan.bin` und die sechs Texturen müssen im selben Ordner liegen. Alle Meshes getrennt, mit ihren Namen und Achsen importieren.
2. Das importierte Model im Workspace auswählen und den ganzen Inhalt von `Studio/Montage.luau` einmal in der Befehlszeile ausführen. Das fertige Modell steht neben dem unveränderten Import und ist ausgewählt.
3. Das neue Model als lokale Modelldatei speichern. Es ist für `ServerStorage.Monster.Hasan` vorgesehen. Das Spiel nutzt weiterhin Choco-Alan. Das Verkleiden und der Wechsel zwischen Monstern sind Spielmechaniken, die der Modellimport allein nicht aktiviert.

**Noch nicht in Studio getestet:** der 3D-Import selbst, das Licht in Roblox und die Bildrate auf einem echten Handy. Geprüft sind die Montage mit echten Roblox-Datentypen (Lune), das erneute Einlesen der glTF-Datei und alle zehn Spielposen auf Bodenkontakt und Türhöhe.

## Modell ändern und prüfen

Braucht Python 3.13 mit `bpy`, `numpy`, `scipy`, `scikit-image` und `pillow` sowie `lune`. Alles im Ordner `werkstatt` ausführen:

```sh
python bauen.py                 # Skulptur, Texturen, glTF und Montage.luau, etwa 4 Minuten
python bauen.py 512             # schneller Entwurf, 1 Minute
lune run montagetest            # setzt das Modell probeweise zusammen
lune run posen posen.json       # Haltungen aus dem Spielcode
python pruefung.py posen.json   # Dreiecke, UV, Boden und Türhöhe in jeder Pose
python licht.py posen.json . ruhe_v jagd fang gang   # Bilder, weitere Ansichten stehen in licht.py
```

Jedes Stück entsteht doppelt: als Skulptur mit zusammen rund 1,4 Millionen Dreiecken und als sparsames Spiel-Mesh. `backen.py` überträgt Farbe, Relief, Rauheit und Verdeckung auf die Texturen.

| Datei | Inhalt |
| --- | --- |
| `kopf.py` | Maske, Kiefer, Zähne, Haare, Hut, Gesicht am Hinterkopf |
| `rumpf.py` | Frack, Brustkorb, Korsett, Kragen, Schöße, Gürtelmasken |
| `glieder.py` | Arme, Hände, Beine, Schuhe und die Gelenkpunkte |
| `gelenke.py` | Gelenke und welches Mesh woran hängt |
| `stoffe.py` | Stoff, Holz, Metall, Leder |
| `netz.py`, `backen.py` | Geometrie-Werkzeug, Texturen und Export |
| `Montage.template` | Vorlage für das Studio-Skript |
