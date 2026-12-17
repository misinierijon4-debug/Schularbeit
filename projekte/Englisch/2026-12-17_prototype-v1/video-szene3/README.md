# Prototype V-1 · Szene 3 · The Lesson

Eigenständiges Remotion-Projekt für die 31 Einstellungen 3.01 bis 3.31. Das Archiv enthält die lokalen Originaltakes, die fertige Dialogspur und die Schnittdaten. Für die Wiedergabe in Studio und zum Rendern sind keine neuen Sprachaufträge nötig.

## Vorschau und Export

Im entpackten Ordner `video-szene3` mit Node 24 und npm ausführen. Unter Windows bei einem langen Pfad zuerst ein freies Laufwerk zuordnen, etwa mit `subst R: "$PWD"` und `Set-Location R:\`. Die erste Installation und der erste Browserstart benötigen Internet.

```powershell
npm ci
npx tsc
npm run dev
```

In Studio gibt es die Kompositionen **Probe** (3.13–3.18) und **TheLesson** (Gesamtfassung). Für den Export in einem zweiten Terminal im selben Verzeichnis ausführen.

```powershell
npx remotion render TheLesson out/TheLesson.mp4 --concurrency=6 --crf=15 --jpeg-quality=96 --audio-bitrate=256k --pixel-format=yuv420p
```

## Änderungen am Film

- `src/index.tsx` legt die 31 Sequenzen an. Die Schnittgrenzen stammen aus `src/cues.json`. Die Montage blendet die vorangehende Einstellung jeweils über 20 Bilder aus.
- `src/Bild.tsx` führt Kamera, Mimik, Gesten und Requisiten. `s` ist die Einstellungsnummer, `f` das lokale Bild ab 0. Die Animation arbeitet mit 30 Bildern pro Sekunde. Die berechneten Posen und die Schnittliste werden im Quellcode bearbeitet.
- `src/Spiel.tsx` verbindet die drei Originalköpfe mit Körpern, Armen und Beinen. Handkoordinaten bezeichnen das Handgelenk. Die Winkel werden im Uhrzeigersinn ab der positiven X-Achse gemessen. Links und rechts beziehen sich auf das Bild.
- `src/sets/parkbank` enthält die lokale Kopie der Parkkulisse und die animierten Inserts. `src/Telefon.tsx` enthält das Telefon und die Aufnahmeansicht.
- Für die Vertonung wurden die vorhandenen Klonstimmen Erijon2, Daniel und Lewis mit ElevenLabs v4 eingesetzt. Die Einwilligung für den Film ist in der Projektübergabe unter Szene 2 dokumentiert. Die Anweisungen zu Ausdruck und Akzent sowie die Auftrags- und Generierungs-IDs stehen in `audio-ledger.jsonl`. Keine Schlüssel oder temporären Downloadlinks. Die MP3- und JSON-Dateien in `public/audio` gehören zusammen. Sie bleiben im lokalen Projektarchiv, ebenso `public/dialog.wav`.
- Zur Neumischung werden Python mit NumPy, FFmpeg und FFprobe benötigt. `python tools/ton.py` liest die Zeilenliste aus dem übergeordneten Projekt und die ausgewählten Takes, kontrolliert die Wortmarken und schreibt die WAV-Datei und `src/cues.json` neu. `choice` enthält eindeutige Anfänge der Generierungs-IDs. Bei einem Takewechsel die beiden Anlaufkorrekturen, die Wortmarken und die Regie in der betreffenden Einstellung neu prüfen. Lautstärke und Wortanfänge steuern die Mundformen, einzelne Konsonanten und runde Vokale werden angenähert.
- `node tools/gelenke.cjs` meldet auffällige Abstände und Positionswechsel der Handgelenke. In 3.20 bei Bild 68 liegt der beabsichtigte Schnitt zur Landung. `python tools/pruefen.py out/TheLesson.mp4` benötigt zusätzlich Pillow und prüft das gerenderte Video, die Dialoge und die Prüfsummen. Die Kontaktbögen und der Bericht landen unter `out/`.

## Gestaltung und Ton

Die Figurenköpfe stammen aus der Feinschliff-Akzentfassung von Szene 1. Die Kamera nähert sich auf der Bank langsam den Gesichtern. Bei „Felix? Never.“ endet die Ruhe. Der Schwenk öffnet den Raum nach rechts. Beim Aufstehen in 3.25 wechseln Himmel, Wiese, Holz und Schatten von Gold zu Graublau. Die Kamera bleibt tief. Der REC-Ausschnitt greift den Bildaufbau von Szene 2 auf.

Nur Dialog. Die Lesemontage von 3.05 bis 3.08 bleibt für das Klavier frei. Geräusche, Musik und der finale Lautstärkeabgleich gehören in die Gesamtmischung. Den Akzent bei der gemeinsamen Sichtung prüfen. Die Stimmen setzen ihn unterschiedlich stark um. Für den Abspann die Gruppenarbeit, die KI-Unterstützung, Remotion und den im Drehbuch genannten Stoff ausweisen.

