# Szene 4 · Cursor auf dem Labormonitor

Vorher erschienen im Monitorinsert zwei Cursor unter „hello?“. Beim Speichertransfer sah das erste F in „FROM V-1…“ durch einen zusätzlichen Strich falsch aus. Nach „CONNECTION LOST“ blieb ein grüner Cursor an, obwohl der Bildschirm in den Fehlerzustand gewechselt hatte.

Die Korrektur betrifft eine Quellzeile: Das Laptop zeichnet seinen einfachen Ersatzcursor nur bei einfachen Textanzeigen. Grafisch gestaltete Anzeigen steuern ihren eigenen Cursor, einschließlich des vorhandenen Blinktakts; Übertragung und Fehlersignal behalten ihre eigenen Farben. Typografie, Darsteller, Schnitt, Stimmen und Musik sind unangetastet.

**Sichtung:** `belege/Monitor-A-B.jpg` vergleicht identische Bilder vorher/nachher. Zur Abdeckung wurden alle Frames des betreffenden Filmteils gegen die tatsächliche Bildschirmposition geprüft; die einzige fragliche Linie ist in den Einstellungen 4.18, 4.20, 4.22, 4.24, 4.29, 4.31, 4.32 und 4.38 im Bild. Die überarbeiteten Vollbild-Shots liegen unter `shots/`.

**Ausgangsstand:** vollständige Szene 4 nach Korrektur von 4.15/4.17, SHA-256 `58a2d76eb0c26def8cc78d67713993519f37f730a9c85dbc878fed30a610f224`. Die frühere 4.15/4.17-Lieferung kann diesen Zwischenstand aus dem V2-Original exakt erzeugen.

**Aus diesem Ordner bauen** (Python 3.11+, FFmpeg und FFprobe; der Ausgabe-Dateiname muss neu sein):
```sh
python3 verbinde.py /pfad/zur/S4-nacht-1.mp4 shots Szene4-Nacht-Monitor.mp4 --receipt neuer-pruefbericht.json
```
**Quellen weiter bearbeiten:** Aus `video-szene4` den Quellpatch prüfen und anwenden: `patch --dry-run -p1 < /pfad/zur/monitor.patch`, danach `patch -p1 < /pfad/zur/monitor.patch`. Nur `src/sets/labor/Tisch.tsx` ist betroffen. Der Änderungssatz ersetzt keine anderen Arbeitsstände.

Die Masterdatei bleibt bei 24 fps und 6.399 Bildern. Die Hash- und Paketprüfung in `belege/stream-qc.json` belegt unberührte Bilder, sämtliche AAC-Pakete samt Zeitstempeln und einen vollständigen fehlerfreien Videodecode.
