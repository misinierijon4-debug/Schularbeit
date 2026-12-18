# Szene 4 · Die Bitte im Labor (4.15 / 4.17)

V-1, Victor und der Assistant teilen sich das Bild. In der bisherigen Fassung verdeckte V-1s dunkles Haar bei der Kamerafahrt Victors Auge; rechts schob sich das Gesicht des Assistants aus dem Bild. Die neue Aufstellung lässt V-1 seinen Blick suchen und Victor sichtbar reagieren. Nähe, Mundbewegungen, Dialogpausen und Schnitte bleiben erhalten.

**Was dazugehört:** `PartB.tsx` ersetzt `video-szene4/src/PartB.tsx` im Filmprojekt auf dem Stand von `main@6d80dde` (`prototype-v1/szene-4-v2`). Bei zwischenzeitlichen Änderungen an PartB die beiden Funktionen Appeal und Calculation zusammenführen. Die zwei stummen MP4s ersetzen ausschließlich die Bildspur dieser Einstellungen. Der bestehende Mix einschließlich 34 Dialogzeilen und der Geräusche bleibt bitidentisch.

**Sofort ansehen:** `belege/Vorher-Nachher.jpg` vergleicht dieselben Frames der tatsächlichen Full-HD-Master (links zuvor, rechts überarbeitet).

**Den neuen Szenenmaster bauen** (Python 3.11+, FFmpeg/FFprobe, aus diesem Ordner):
```sh
python3 verbinde.py /pfad/zur/original-v2.mp4 shot-4.15.mp4 shot-4.17.mp4 Szene-4-Nacht.mp4 --receipt mein-pruefbericht.json
```
Als Original benötigt das Skript die im Repository archivierte Full-HD-Fassung mit SHA-256 `ce4d40d6bdd8f14df25b5e302da816b9d42ac3bc468b74e64fc1645aa8924243`. Der Ausgangspfad muss neu sein; die alte Datei wird nicht verändert. Liegt das Original in sechs nummerierten Teilen vor, diese in der Reihenfolge part01 bis part06 ohne Trennzeichen aneinanderhängen und den SHA prüfen.

**Verifiziert:** 1920 × 1080, 24 fps, 6.399 Frames. Die neuen Aufnahmen umfassen die nullbasierten Frames 1996–2384 und 2472–2604 (beide Grenzen inklusive). Die übrigen 5.877 codierten Bilder und alle 12.500 AAC-Pakete bleiben bitgleich; Tonzeitstempel und Bildlaufzeit sind unverändert. Der vollständige Export ließ sich dekodieren. SHA und Befunde stehen in `belege/stream-qc.json`. Die Gegenprobe der Komposition erfolgte an ausgewählten Frames; dies ist keine neue künstlerische Einzelbildabnahme aller 51 Einstellungen.
