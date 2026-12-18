# Prototype V‑1 · Schulprojektion: Stichproben an Native V4

Master: `Prototype-V1-Gesamtfilm-Native-V4.mp4`, SHA-256 `016aa2f0e0c0f22ad24a99dec7f003a92b6f6215b53995d703975722efa9d18f`. Filmdauer **11:51,750**: vier Szenen plus stummer 20-Sekunden-Abspann. 11:31,750 vor Credits. Das Drehbuch kalkuliert *etwa* zehn Minuten plus Abspann. Die alte grobe Angabe von 7–8 Minuten trifft auf diese Produktion nicht zu. Keine Zeitkürzung blind anwenden.

## Verlauf und Lesbarkeit

- **S1**: Boot-Titel und Fehlerdiagnose sind ausgeprägt lesbar (0:58,833 / 1:53,250). V‑1s Hände als Wundermotiv (1:02,292) nehmen die schmutzigen Hände in S2 (3:40,250) vorweg. Das Ende bleibt auf V‑1s Reaktion, bevor die 04-Tür den Ortswechsel markiert.
- **S2 / S3**: S2-LIVE-Fenster samt Kommentaren (3:01,833 / 3:17,125) und S3-REC-Rückbezug (6:37,058) sind unterscheidbar. Schrift in den Streamfenstern ist kleiner als die Titel, die für die Handlung nötigen Gesten und Gesichter bleiben sichtbar. Die warme Bank, der lesbare *Paradise Lost*-Umschlag (4:29,925) und das kühle Schlussbild sind da. Ein im Drehbuch vorgeschriebener **Record Scratch** am Schwenk zu Felix (S3, 5:46,758) fehlt in V4: –110,4 dBFS RMS im 229-ms-Fenster und danach digital stille PCM-Samples. Musik bricht wie vorgesehen ab. Eine kurze lokale Ergänzung mit A/B-Nachweis liegt in `scratch-proposal/`; nicht im geprüften Master enthalten.
- **S4**: „FOUR WEEKS LATER“, „V‑2: hello?“, „CONNECTION LOST“ sowie „SHUT DOWN ALL SECTORS?“ sind vorhanden. Kabelzug, erloschene V‑2-LED, Victor im Stuhl und V‑1s wiederaufgenommene Reversgeste stehen im Bild. Schluss: Laptop zu, dann die genaue stille Texttafel „We taught it everything it knows.“ von 11:27,750 bis 11:31,750. Abspann zeigt alle Rollen sowie Shelley, Dear, Milton, Musik und Produktionshinweis. Die komplette Quellenliste zu den Toneffekten steht separat in `AUDIO-SOURCES.md`; eine individuelle Sound-Credit-Liste ist nicht im laufenden Abspann eingeblendet. Keine Nutzungsrechte aus dem Wort „licensed“ ableiten.

## Helligkeitscheck für den nächsten Export

Aus 1920×1080-Originalbildern gemessen (linearisierte RGB-Helligkeit, benannte lokale Flächenpaare). Rechts im `projection-dark-proof.jpg` simulieren 5% der Spitzenweiß-Luminanz als gleichmäßiges Raumlicht; das ist keine Messung eures Beamers. Die Exit-Weite bleibt verständlich, aber Figuren am helleren Türausschnitt haben nur 1,19–1,57:1 Modellkontrast bei 5% Störlicht, während die beiden Hauptgesichter noch deutlich getrennt bleiben. **Licht am Bildschirm dimmen und vor der Vorführung genau 11:11,292 anspielen**, statt den kompletten Schluss aufzuhellen.

| Wiederholen | Bildzeit | Referenz bei 5% Streulicht |
| --- | ---: | --- |
| „FOUR WEEKS LATER“, Schrift vs. Schwarz | 7:07,583 | 17,76:1; Höhe heller Schriftpixel 44 px |
| 4.47 Tür offen: geblitzt beleuchteter Ausgang / dunkelblauer Raum, beide austretenden Silhouetten | 11:11,292 | Tür/Set 1,46:1; markante Silhouette/Tür 1,19:1 |
| 4.47 Tür wieder geschlossen: Victor sitzt noch, V‑1 steht dahinter | 11:12,375 | Victor 1,75:1, V‑1 2,87:1 gegen Hintergrund |
| 4.48 Victor solo; Augen lesbar | 11:14,667 | Wange/Hintergrund 2,95:1; Auge/Haar 2,44:1 |
| 4.49 beide Gesichter im Laptoplicht | 11:21,875 | Victor 3,01:1, V‑1 3,29:1 gegen Hintergrund |
| 4.51 Schlusskarte, weißes Schriftbild vs. schwarz | 11:29,917 | 20,00:1; Höhe heller Schriftpixel 66 px; insgesamt vier volle Sekunden |

Die Kontaktbögen sind gezielte Stand- und Kontrastprüfungen, keine flächendeckende Einzelbild- oder Hörabnahme. `timing-evidence.json` bietet die exakten Bild-/Szenenmarken; `contrast.json` enthält die Messflächen. Kein weiterer hochpriorisierter Änderungspunkt in diesen Stichproben.
