# Szene 1 und 4 aus einem frischen Checkout rekonstruieren

Ausgangspunkt ist der Filmordner `projekte/Englisch/2026-12-17_prototype-v1` im privaten Repository. Die ersten beiden Korrekturpakete stehen in `video-gesamtfassung/bild/scene1` und `video-gesamtfassung/bild/scene4`. Für den dritten Befehl muss auch das Monitorpaket vorhanden sein (hier liegt es unter `video-gesamtfassung/bild/scene4/monitor`; den Pfad bei abweichender Ablage anpassen). `main@22c75eb4` enthält die ersten zwei Pakete.

Voraussetzungen: Python ≥ 3.11, FFmpeg und FFprobe mit H.264/AAC-Demuxer und H.264-Decoder. Getestet mit FFmpeg 7.1.6 und Python 3.13.5 unter Linux. Die Skripte nutzen temporäre Symlinks; bei Windows in WSL ausführen oder die Erstellung von Symlinks freigeben. Ein neuer Ausgabe-Dateiname und ein bereits vorhandener Ausgabe-Ordner sind erforderlich. Keine Arbeitskopie von Remotion, npm, Fonts, ElevenLabs oder Internetverbindung für den Bau nötig. Zur Kontrolle exakt gleicher MP4-Container möglichst die getestete FFmpeg-Version nutzen; die Skripte prüfen Bild-/Audiopakete und Zeitstempel unabhängig davon.

Vom obigen Filmordner aus, in einem POSIX-Terminal:

```sh
set -eu
mkdir -p Nachtbau
cat video-szene1-revision/Medien/Prototype-V1-Szene-1-Ueberarbeitet-R2.mp4.part?? > Nachtbau/Szene1-R2.mp4
cat video-szene4/Export/Prototype-V1-Szene-4.mp4.part?? > Nachtbau/Szene4-V2.mp4

B=video-gesamtfassung/bild
python3 "$B/scene1/verbinde.py" Nachtbau/Szene1-R2.mp4 "$B/scene1/tuer-idr96.mp4" Nachtbau/Szene1-Nacht.mp4 --receipt Nachtbau/Szene1-QC.json
python3 "$B/scene4/verbinde.py" Nachtbau/Szene4-V2.mp4 "$B/scene4/shot-4.15.mp4" "$B/scene4/shot-4.17.mp4" Nachtbau/Szene4-Nacht-Figuren.mp4 --receipt Nachtbau/Szene4-Figuren-QC.json
# Erst ausführen, wenn das zusätzliche Paket vorhanden ist.
python3 "$B/scene4/monitor/verbinde.py" Nachtbau/Szene4-Nacht-Figuren.mp4 "$B/scene4/monitor/shots" Nachtbau/Szene4-Nacht-Monitor.mp4 --receipt Nachtbau/Szene4-Monitor-QC.json
```

Die erwarteten SHA-256-Werte lauten:

| Datei | SHA-256 |
| --- | --- |
| Szene1-R2.mp4 | `f6fb7d1ac7e27a11bc6a412551eddf2fb07e0cdb1e63802ab8b1869e2b978a68` |
| Szene1-Nacht.mp4 | `e6abe503a2cc82f0c7c836f0ba104b507ab929dc9305f47010a715de7bd485b5` |
| Szene4-V2.mp4 | `ce4d40d6bdd8f14df25b5e302da816b9d42ac3bc468b74e64fc1645aa8924243` |
| Szene4-Nacht-Figuren.mp4 | `58a2d76eb0c26def8cc78d67713993519f37f730a9c85dbc878fed30a610f224` |
| Szene4-Nacht-Monitor.mp4 | `5f8a52686ddefc85c08ced574cc5a3e832ba174478138398ed00228e9b4eb527` |
