# Roan: Bewegungen

Stand: Gruppe 1 (Muster). **Noch nichts davon lief in Roblox.** Die Videos sind eine Näherung mit three.js, Licht und Kamerazoom sind dort frei gewählt.

## Was fertig ist

- **Streife / Wandstrich:** Gang mit gestrecktem Standbein, vor jedem Schritt ein völliger Stillstand. An einer Wand (höchstens 3,8 Studs entfernt) zieht er einen Kreidestrich.
- **Fehler:** Arm schießt hoch, Kopf folgt in drei Sprüngen, Strich in der Luft, runde Augen.
- **Wende → Jagd:** Platte dreht sich im Rahmen, 0,3 s Stille, dann Rennen mit starrem Oberkörper.
- **Gesichter:** Lächeln, Strich, runde Augen, verwischt, Jagdgrinsen. Zwei Bilder wischen, vier Bilder malen.

## Modell

`Roan_Bewegt.glb` ist eine angepasste Kopie. Das Original in `projekte/Spiel/2027-01-01_roan-3d-modell` bleibt unverändert. Neu sind:

- Gelenk **Platte** (Schiefer dreht sich im Rahmen) und Gelenk **Klappe** (Rückbretter gehen auf)
- Gesicht in Feldern (Augen, Brauen, Nase, vier Mundteile), dazu das verwischte Gesicht
- Jagdgesicht auf der Rückseite der Platte

Neu bauen: `modell/gesicht_teile.py`, dann `modell/anpassen.py` (braucht Python mit `bpy`).

## Dateien

- `src/shared/RoanPosen.luau`: alle Haltungen, reine Mathematik
- `src/shared/Level/RoanBewegung.luau`: Zahlen (Schritt, Zeiten, Wand)
- `src/client/Monster/Roan.luau`: überträgt die Haltung auf das Modell, Gesicht, Kreide, Staub
- `tests/roanposen.luau`, `tests/roan/skelett.luau`: Prüfungen
- `bewegung/`: Vorschau. `lune run figuren/roan/bewegung/ausgeben <Ordner>`, dann `node figuren/roan/bewegung/film.mjs` (Aufruf steht oben in der Datei)

## Noch einzubauen (Hauptsitzung)

- Modell hochladen und `Roan.neu(modell)` aufrufen, jedes Bild `figur:schritt(dt)`
- Server setzt `Zustand`, `ZustandSeit`, bei Fehler `Schuldiger`; Attribut `Bodenabstand` am Modell
- `tests/roanposen` und `tests/roan/skelett` in `pruefen.sh` aufnehmen
- Tempo: Streife 6, Jagd 14 Studs pro Sekunde; an Wänden höchstens 3,8 Studs Abstand
