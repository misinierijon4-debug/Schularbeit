# Szene 2 V7 · Die Türnummer sitzt auf dem Schild

V7 setzt auf der verifizierten V6 auf. In **Einstellung 2.03** (8,000 bis 12,667 s; Globalframes 192–303 bei 24 fps) schwebte „04“ neben und unter dem Schild. Die Schrift ist jetzt horizontal zentriert, sitzt auf der schrägen Fläche und zieht beim Kameraschwenk mit dem Schild aus dem Bild. Vorher/Nachher in `label-detail.jpg`. POV-Hände und Spiegelung aus V6 sind unverändert enthalten. Kein neuer Ton, keine Credits.

## Exakter Direktaufbau

Mit Python 3.11+ sowie lokalem `ffmpeg` und `ffprobe`, im Paketordner:

```sh
python3 splice_door.py /pfad/zu/Prototype-V1-Szene-2-V6.mp4 door-final.mp4 Prototype-V1-Szene-2-V7.mp4 --report splice-qc.json
```

Falls nur die Ausgangsfassung V5 vorliegt: erst mit dem V6-Paket (`splice_pov.py`, `pov-final.mp4`, Original-V5) V6 aufbauen, danach diesen Befehl ausführen. Die Skripte prüfen vor dem Start den SHA-256 der exakten Eingabedatei. Erwarteter V6-SHA-256: `a8b30186edd7de8a1548ca3c595a2a789bc22b03c02e419148589db7be0ccf38`.

`door-final.mp4` ist der **stumme**, native 112-Frame-Ersatz, SHA‑256 `3c421074823755c4e2a8f239b8fcfffaf8f1c18e8037092e91d009d4602fe336`. Das zusammengesetzte Gesamtvideo dieser Szene ist **mit Ton**; SHA‑256 des getesteten MP4: `e365bf10e38806aeadc937d3bd9b86f0ee10e3fcefd9565c89dc123873728051`. Andere ffmpeg-Builds können identisches Bild/Ton-Material mit geringfügig anderen Container-Metadaten schreiben; das Skript verifiziert in jedem Fall sämtliche A/V-Pakete und dekodierten Frames gegen die Eingänge.

## Änderung auf Projektebene nachvollziehen

Im Ordner `video-szene2` des V6-Quellstands (Datei `src/NextShots.tsx`, Git-Blob `d2a9d2d1de17b29bfff9bd69f3b88bd8f3b8d02a`): `git apply --check /pfad/zu/scene2-203.patch` und dann `git apply /pfad/zu/scene2-203.patch`. Im bereitgestellten V7-Quellstand ist sie bereits enthalten (Blob `fd4b2026c07bebd4537218ca07b4d8d3aba4dd09`). Der Patch ändert nur den Textanker und die Koordinaten der Nummer und fügt einen Kommentar hinzu. Die Figurenanimation wird nicht editiert.

Offizieller Renderweg, wie getestet: `node_modules/.bin/tsc --noEmit`, dann `node tools/render_full.cjs --silent --backend librsvg --frames 192:304 --jobs 2 --width 1920 --output door-final.mp4`. Das komplette Bildmaterial dieser Einstellung wird hierfür neu in H.264 geschrieben. Bei Zeichensatz, librsvg oder Encoder-Abweichungen kann der neue Clip eine andere Dateiprüfsumme haben. Für die exakt geprüfte Bildfassung den beigefügten stummen Clip verwenden.

## Prüfung und Grenzen

- V5 → V6: 79 neue POV-Frames. V6 → V7: ausschließlich 2.03, 112 neue Vollbildframes; übrige 1.744 Frames der Szene sind **dekodiert pixelidentisch** zu V6. Alle 3.626 AAC-Pakete einschließlich Payload, Dauer und PTS/DTS sind identisch. 1.856 Bilder, 1920×1080, 24 fps, Szenendauer 77⅓ Sekunden.
- Label im fahrenden Bild direkt mit V6 verglichen. Alle 112 Bilder zusätzlich bei 480×270 auf RGB-Abweichungen geprüft (`label-qc.json`), darunter sechs volle Bildschirmvergleiche und sechs Detailausschnitte. Neu komprimierte Pixel innerhalb von 2.03 sind **nicht** als außerhalb des Schildes bitidentisch ausgewiesen. `splice-qc.json` belegt die exakten Paket-/Bildvergleiche.
