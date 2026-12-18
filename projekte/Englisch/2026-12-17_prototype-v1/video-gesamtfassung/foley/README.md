# Szene 4 · Victor findet keine Worte (4.36)

In der Nahaufnahme öffnet Victor den Mund zweimal. In der v2 war nach der ersten Bewegung kurz eine zusätzliche Einatmung zu hören, obwohl sein Mund schon wieder geschlossen ist. Zwei neu geschnittene Fragmente derselben vorhandenen ElevenLabs-Geräuschaufnahme folgen jetzt seinen Brust- und Kieferbewegungen. Kein Text, kein zusätzlicher Sprecher, keine neuen Credits.

**Für die Gesamtmischung:** Mit Python 3.11+ und FFmpeg aus der rekonstruierten offiziellen v2-MP4 zuerst den korrigierten Stereo-Basiston erzeugen; danach erst Musik oder Überblendungen ergänzen:

```sh
python3 apply_breath_delta.py /pfad/zur/Prototype-V1-Szene-4.mp4 /pfad/zur/Szene4-Ton-mit-Atem.wav
```

Der Eingangs-Hash wird gegen die nachgewiesenen Quellen in `cue.json` geprüft. Die 3 Sekunden lange Delta-FLAC enthält die Differenz zwischen alter und neuer Mischung, **keinen frei platzierbaren Atmer**. Sie wird exakt auf Szenenframe 4480 addiert. Die Ausgabe behält die volle ursprüngliche Stereolänge. Nicht auf eine andere Fassung oder bereits bearbeiteten Ton anwenden. Alternative, **nicht zusätzlich anzuwenden**: `S4-4.36-Mixrevision.patch` ersetzt allein die beiden Geräusch-Definitionen im Original-Mischskript.

**Nachweis:** Gemessen am dekodierten Ton der offiziellen GitHub-v2-MP4 (SHA-256 beginnt mit `ce4d40d6`). Die beiden Atemspitzen liegen nun bei Bild 16/50 dieser Einstellung, gegenüber den Kieferöffnungen bei 15/49. Bei geschlossenem Mund (Bild 38) fällt die vorher hörbare Einatmung im Bereich 350–5600 Hz um 34,2 dB ab. 12.654.000 von 12.798.000 Stereo-Sampleframes außerhalb des 3-Sekunden-Ausschnitts sind PCM-identisch. Kein Dialog der Szene ist im Ausschnitt; alle 34 Dialogeinsätze und die stille Schlusskarte bleiben unangetastet. Das ist eine technisch und per Bildfolge geprüfte Synchronkorrektur, keine behauptete vollständige Hörabnahme.
