# Szene 1.21 · Die Tür verdeckt Vance

Im vorherigen Export R2 gingen die gleichfarbigen Flächen von Tür und Gang ineinander über. Bei 2:18 war für mehrere Bilder nicht erkennbar, was Vances Ärmel verdeckt. In der neuen Fassung zeichnen eine schmale metallene Stirnkante und ihr weicher Kontaktschatten die Türbewegung nach. Beim Öffnen liegen sie hinter Vance, beim Schließen vor ihm. Sie verschwinden in der Zarge, wenn das Blatt vollständig offen oder geschlossen ist.

Die Korrektur nutzt denselben 2D-Zeichensatz und die vorhandene Türmechanik. Vances Posen und Audiotiming bleiben erhalten. Nur die Zeichnung der bewegten Kante ist neu; keine zusätzlichen Stimmen, Geräusche oder kostenpflichtigen Aufrufe.

**Quellen weiter bearbeiten:** Aus dem Ordner `video-szene1-revision` mit `patch --dry-run -p1 < /pfad/zur/tuerkante.patch` prüfen und dann mit `patch -p1 < /pfad/zur/tuerkante.patch` anwenden. Bei inzwischen anderen Quellständen nur die wenigen geänderten Zeilen zusammenführen. Der Patch betrifft `src/SzeneEins.tsx` und eine optionale Zwischenebene in `src/sets/labor/Labor.tsx`; sie ist nur in 1.21 aktiv.

**MP4 rekonstruieren:** Einmaligen, frischen Ausgabepfad setzen. Python 3.11+, FFmpeg und FFprobe werden vorausgesetzt.
```sh
python3 verbinde.py /pfad/zur/Prototype-V1-Szene-1-Ueberarbeitet-R2.mp4 tuer-idr96.mp4 Szene1-Nacht.mp4 --receipt neuer-pruefbericht.json
```
Für den Ausgangsstand gilt SHA-256 `f6fb7d1ac7e27a11bc6a412551eddf2fb07e0cdb1e63802ab8b1869e2b978a68`; andere Eingaben werden verworfen. Die native Ersatzdatei deckt zwei zusammenhängende H.264-Gruppen (Frames 3235–3330 inkl.) ab. Die übrigen 3.631 Frames und die Zeitstempel/Inhalte aller 7.281 Audiopakete sind bitgleich mit R2. Der Master umfasst 3.727 Frames in 1920 × 1080 bei 24 fps.

`belege/Tuer-A-B.jpg` zeigt vorher/nachher bei 2:18. Der Hash und das Ergebnis der vollständigen technischen Dekodierung stehen in `belege/stream-qc.json`. Es handelt sich um eine gezielte lokale Sichtprüfung der Türbewegung, keine erneute künstlerische Sichtung der gesamten Szene.
