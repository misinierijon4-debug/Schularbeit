# The Reversal (Szene 4)

Quellen und Aufnahmen stehen getrennt von Szenen 1–3. Verwende Node passend zu package.json, Python 3 mit NumPy, SciPy und Pillow sowie FFmpeg/ffprobe. Die lokal provisorisch verlinkten Abhängigkeiten sind nicht Teil einer Übergabe.

1. `npm ci`, dann `npx tsc --noEmit`.
2. `python3 tools/mix_s4.py` baut die Cue-Datei und das Master-WAV aus den 34 bereits vorhandenen Originaltakes. `ffmpeg -y -i out/scene-4-mix.wav -b:a 160k public/audio/scene-4-mix.m4a` aktualisiert Remotion-Studio. `python3 tools/qc_s4_audio.py` prüft alle Dialogpositionen und die absolute Stille der Schlusskarte.
3. `npx remotion studio src/index.ts`, Komposition `TheReversal`. Offline: `npm i --prefix out/renderer-runtime @resvg/resvg-js`; `node tools/render_full.cjs --audio out/scene-4-mix.wav --width 1920 --output out/Prototype-V1-Szene-4.mp4`.
4. Einzelblock prüfen: `python3 tools/shot_range.py 1 13` liefert die globalen Framegrenzen. Renderer mit `--selector part-a` (b/c/d entsprechend) und `--frames START:ENDE` starten. Ein fertiger Bildblock darf stumm gerendert und ohne Neukodierung mit dem Mix zusammengefügt werden: `python3 tools/join_s4.py BLOCK-A BLOCK-B BLOCK-C BLOCK-D --output out/Prototype-V1-Szene-4.mp4 --verify-decoded`.
5. Render prüfen und **alle** decodierten Bilder sichern: `python3 tools/s4_frame_review.py build out/Prototype-V1-Szene-4.mp4 --cues src/s4-cues.json --out out/review/final`. `status` zeigt den Prüfstand. `mark` ist nur nach tatsächlich durchgeführter Sichtkontrolle erlaubt, nie automatisch. Im Endbericht beurteilt die Sichtprüfung zusätzlich Schauspiel, Silhouetten, Handkontakt und die absichtlich dunklen Anschlussbilder. Einzelbildprüfung und Bewegungsprüfung unterscheiden.
6. MCP-/ElevenLabs-Aufträge und Dateien in `audio-ledger.jsonl`. Vorhandene oder noch laufende Takes nicht erneut bestellen. Die Aussprache-Regie ist englischer Dialog mit deutschem Akzent. Intensität des Akzents nach Gehör nur bestätigen, wenn wirklich abgehört. Keine neuen Dateien auf GitHub ohne Auftrag.

## Zusammenführen und übergeben
- Die Bildblöcke sind erst verwendbar, wenn der jeweilige Einstieg/Abschnitt anhand seiner aktuellen Exportdatei bestätigt und seine SHA bekannt ist. Im Zweifel die r1-/r2-Proofs nicht in den Film mischen.
- Das V-1-Kieferlicht ist nur in der Figurenkopie für diese Szene gedämpft. S4-Ton und Dialoge werden unabhängig von den stummen Bildblöcken eingebunden. Ändert sich nur ein Geräusch, müssen die Figuren nicht neu gerendert werden.
- Vor der Übergabe das Projektarchiv mit `python3 tools/pack_s4.py out/Prototype-V1-Szene-4.mp4 out/Prototype-V1-Szene-4-Projekt.zip --review out/review/final` erzeugen, falls der vollständige Prüfbericht unter diesem Pfad vorliegt. Das Archiv enthält Quellcode, 34 Takes, Mix und geprüften MP4-Export; Screenshots bleiben lokal.
