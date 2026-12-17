# Szene 1 mit ElevenLabs-Stimmen und deutschem Akzent

Eigene Fassung auf Grundlage von `../video-feinschliff-elevenlabs`. Alle älteren Ordner bleiben
unverändert. Jede Regieanweisung beginnt hier mit `[strong German accent]`, Sprache `en`.

Zeile 4: Die Aufnahme enthält „Ours“ doppelt, `RAUS` in `ton.py` schneidet das erste heraus.

## Stimmen

Modell `eleven_v4`, nur geklonte Stimmen der Gruppe: Ben = Victor, Duc = Vance, Lewis = Assistant,
Erijon2 = V-1 (nur stimmloser Atem). Ben, Duc und Lewis sind mit der Filmvertonung einverstanden
(am 17.12.2026 vom Projektinhaber bestätigt).

Die Aufnahmen liegen in `public/stimmen/` und werden **nicht** eingecheckt. Sicherung:
`Downloads/Prototype-V1-Szene-1/Einzelaufnahmen-Akzent/`.

## Ablauf

1. `python ton.py` liest Aufnahmen und `zeiten.json` (gemessene Wortzeiten) und schreibt
   - `src/Schnitt.ts`: Schnittzeiten, Mundformen je Bild, Takt für die Gesten
   - `public/ton/Szene1.wav`: fertige Mischung aus Stimmen und Geräuschen
2. `npm run lint`
3. `npx remotion render TheCreation out/TheCreation.mp4 --gl=angle --crf=16 --jpeg-quality=96`
4. Export mit 30 Bildern pro Sekunde:
   `ffmpeg -i out/TheCreation.mp4 -i public/ton/Szene1.wav -map 0:v -map 1:a -vf scale=in_range=pc:out_range=tv,format=yuv420p -color_range tv -r 30 -c:v libx264 -crf 15 -c:a aac -b:a 192k -movflags +faststart ziel.mp4`

## Wie das Timing funktioniert

- Alle Gesten sind weiter auf die Bildnummern der früheren Fassung gesetzt. `frueher()` in `src/Regie.ts`
  rechnet das laufende Bild weich dorthin um, `jetzt()` setzt Betonungen und Lidschläge exakt aufs Wort.
- Stoß, Schritte, Tür, Schalter und Tastendruck laufen in echtem Tempo, damit sie zum Geräusch passen.
- Neue Aufnahme einer Zeile: MP3 ersetzen, Wortzeiten in `zeiten.json` anpassen, `ton.py` starten.
- In `ton.py` einstellbar: `AUSDRUCK` (Lautstärke je Zeile), `LUFT` (Pause nach der Zeile),
  `PAUSE` (Pause in einer Zeile), `RAUS` (Stelle herausschneiden), `VORLAUF` (Mund vor Ton).
