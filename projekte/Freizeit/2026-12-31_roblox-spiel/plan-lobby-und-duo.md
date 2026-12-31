# Plan: Lobby und Zusammenspielen

Wunsch des Nutzers: Das Spiel ist zum Zusammenspielen da. Am Anfang kommt man in eine Lobby und wählt Deutsch oder
Französisch. Das Spiel beginnt erst, wenn man in ein Portal geht und dort kurz wartet. Dazu Dinge, die zu zweit, zu
dritt oder zu viert Spaß machen.

## Lobby (Branch `erijon/nachtschicht-lobby`)

- **Ein Ort, zwei Betriebsarten.** Der öffentliche Server ist die Lobby. Jede Gruppe bekommt mit
  `TeleportService:ReserveServer` für denselben Ort einen eigenen Spielserver. `src/server/Betriebsart.luau` erkennt das
  an `game.PrivateServerId ~= ""` und `game.PrivateServerOwnerId == 0`.
- **Sprache:** Das Fenster kommt sofort beim Betreten der Lobby. Die Wahl reist im `TeleportData` mit, im Spiel wird
  nicht noch einmal gefragt.
- **4 Portale**, jedes für höchstens 4 Spieler. Über jedem stehen Spielerzahl und Zeit.
  Allein 30 Sekunden (damit Freunde dazukommen können), ab 2 Spielern 10 Sekunden, bei 4 Spielern 5 Sekunden.
  Wer hinausgeht, ist nicht mehr dabei. Ist das Portal leer, beginnt alles von vorn.
- **Im Spielserver** wird auf die ganze Gruppe gewartet (höchstens 25 Sekunden), dann kommt der Vorspann.
- **Nach der Runde:** „Nochmal“ oder „Zur Lobby“. Wer nichts wählt, spielt nochmal.
- **Klappt der Wechsel nicht**, versucht der Server es noch zweimal und sagt es den Spielern. Niemand hängt fest.

## Zusammenspielen, Paket 1 (Branch `erijon/nachtschicht-duo`)

1. **Rufe:** kurze Rufe wie „Komm her!“, „Alan ist hier!“, „Hilfe!“, „Hab was gefunden!“. Jeder liest sie in seiner
   eigenen Sprache und sieht kurz, wo der andere steht.
2. **Tor hochhalten:** Einer hält ein schweres Rolltor, der andere schlüpft durch und holt etwas oder öffnet von innen.
   Wer hält, kann nicht weglaufen und hört Alan kommen.
3. **Geteilter Code:** Einer sieht die Zeichen in einem Raum, der andere stellt sie in einem anderen Raum ein. Nur
   Bilder, keine Wörter, damit Deutsch und Französisch zusammen funktionieren.
4. **Zwei Kurbeln am Haupttor:** Beim Finale drehen zwei gleichzeitig, das Tor geht doppelt so schnell auf.
5. **Mehr Spieler, mehr Aufgaben:** Zahl der Sicherungen, Alans Tempo und seine Suche passen sich an 1 bis 4 Spieler an.

Allein bleibt alles schaffbar: Es gibt immer einen langsameren Weg für einen Spieler. Verlässt jemand das Spiel, bleibt
keine Aufgabe unlösbar.
