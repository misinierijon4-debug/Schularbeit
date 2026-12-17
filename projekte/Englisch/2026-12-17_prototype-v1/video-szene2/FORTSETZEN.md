# The Rejection · Revision

Alle 14 Einstellungen, Englisch mit Regie für einen starken deutschen Akzent. Szene 1 und GitHub blieben unverändert.

## Reproduzieren

1. Im Ordner `video-szene2` mit kompatibler Node-Version `npm ci` ausführen und mit `npx tsc --noEmit` prüfen.
2. `npx remotion studio src/index.ts` öffnen und `TheRejectionFull` wählen. Die kurzen Kompositionen sind getrennte Arbeitstests.
3. Der vollständige Mix ist bereits unter `public/audio-accent/scene-2-accent-mix.m4a` für Remotion enthalten. Zur Neuabmischung Python mit NumPy und SciPy sowie FFmpeg nutzen: `python3 tools/mix_scene2.py --accent`; dann `ffmpeg -y -i out/scene-2-accent-mix.wav -b:a 160k public/audio-accent/scene-2-accent-mix.m4a`.
4. Offline in Full HD exportieren: `npm i --prefix out/renderer-runtime @resvg/resvg-js`; anschließend `node tools/render_full.cjs --audio out/scene-2-accent-mix.wav --output out/Prototype-V1-Szene-2-Revision.mp4 --width 1920`. Bei resvg-Fehlern rendert das Werkzeug den jeweiligen Teil mit FFmpeg/librsvg.
5. Export prüfen: `python3 tools/qc_full.py out/Prototype-V1-Szene-2-Revision.mp4 --cues src/scene2-accent-cues.json --sheet out/Pruefbogen.jpg --report out/QC.json`.

`public/audio-accent` enthält genau elf freigegebene alternative ElevenLabs-Takes; `public/audio` enthält die ursprünglichen Aufnahmen und den vorherigen Mix. Keine Datei neu generieren, wenn sie schon lokal vorliegt. Über die Aufnahmeprotokolle lassen sich Generationen eindeutig wiederfinden. Lewis' Lautformen sind nach einem Offline-Abgleich mit dem neuen Take geschätzt, weitere Sprechbewegungen folgen dem tatsächlichen Pegel. Die Audiotechnik ist geprüft; die hörbare Stärke des Akzents ist eine Abnahmefrage. Details in der übergeordneten UEBERGABE.

## Bildrevision V3
Die vier beanstandeten Einstellungen wurden neu gebaut: Gesicht/Körper an der Tür (2.03), sichtbarer Handygriff und Schnittanschlüsse (2.09), Abstützen und zurückgezogene Hand (2.11), Gesichter/Ärmel/Griffe der Gehenden (2.12). Die V2-Tonspur bleibt unverändert. `tools/review_scene2.py ALT.mp4 V3.mp4 --out out/Vergleich` ermöglicht die bildweise Nachprüfung aller vier Stellen, ohne eine neue Aufnahme auszulösen.
