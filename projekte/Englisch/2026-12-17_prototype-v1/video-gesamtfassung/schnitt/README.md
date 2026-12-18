# Prototype V‑1 · Schnitt und Export

Eine durchgehende Full-HD-Fassung aus vier Szenen und dem stummen Abspann. Das Bild schneidet vom Labor hart in die Gasse. Nach V‑1s „Why?“ bleibt die bereits animierte Schwarzblende erhalten. Der Park kündigt sich zunächst nur im Ton an: ein fernes kurzes Zwitschern und leichtes Blattrauschen, 0,72 Sekunden vor dem ersten Parkbild. Über drei Sekunden Abstand zur letzten Replik der Gasse; die Bewegung ist 0,26 Sekunden vor De Laceys erstem Wort ausgeklungen. Der nächste Zeitsprung bleibt ein harter Schnitt auf die Titelkarte. Der Schluss des Labors und der Abspann erhalten keinen musikalischen Nachsatz.

## Nachbauen

Benötigt Python 3, NumPy, SciPy, FFmpeg und FFprobe. Die vier Quellen sind vollständige Full-HD-Szenen mit Bild und Ton, keine Rohschnitt-Proxys.

```sh
python3 assemble_film.py --scenes Szene1.mp4 Szene2.mp4 Szene3.mp4 Szene4.mp4 \
  --credits Abspann.mp4 --score-dir originalmusik \
  --audio-override 4=Szene4-mit-Atem.wav \
  --mode 30 --cache bildcache --output Prototype-V1-FullHD.mp4
```

- `--mode native`: erhält die originalen 24/30-Bildraten in einer Datei. Alle kodierten H.264-Bildinhalte werden unverändert übernommen und überprüft. Gut als Archiv und als Qualitätsreferenz.
- `--mode 30`: einheitliche 30 fps für die Vorführung. Die 30 ursprünglichen Parkbilder je Sekunde bleiben erhalten; bei 24-fps-Szenen werden nur Bilder gehalten. Keine künstlich erzeugten Zwischenbilder. Jeder Szenenanfang wird auf die nächste 30-fps-Grenze gerundet (höchstens 1/60 s Abweichung).
- Die Sprache folgt durchgehend dem exakten 48-kHz-Originaltakt. Szene 3 erhält zur Angleichung standardmäßig +1,8 dB auf den Originalton. Die optionalen Musikstems sind szenengenau, `--score-gain-s3` und `--score-gain-s4` setzen ihren linearen Pegel.
- `--stem 3:0:1:Parkgeraeusche.flac` ergänzt z. B. einen synchronisierten Stereo-Foley-Bus ab Sample null der dritten Szene. Vorhandene Stems nur einmal anwenden. Ausgabe überschreibt keine vorhandene MP4.
- `park_pre_lap.py Park.wav` rendert die originale Parkbrücke unabhängig. Keine Samples, Sprachmodelle oder kostenpflichtigen Dienste.
- Der Prüfbericht neben dem Export enthält Quellen-/Ausgabe-Hashes, alle vier Szenenanschlüsse, Bildanzahl, Prüfung des gesamten Zeitrasters, Vergleich sämtlicher H.264-Bild-Slices vor/nach der Montage, AAC-Wellenformstichproben an drei Stellen je Szene, Encoderpegel und Schlussstille. Bei Lautheit-, Bild- oder Synchronfehlern wird keine Zieldatei freigegeben.
