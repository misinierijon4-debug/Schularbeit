# Plan: Damit es nie langweilig wird

Rückmeldung des Nutzers: Alan läuft nur herum, das Spiel ist etwas langweilig und etwas zu leicht. Ziel: Etwa jede
Minute passiert etwas, und jede Runde läuft anders. Dieser Plan ersetzt die Reihenfolge in
`plan-neue-gefahren.md`. Die genauen Regeln für Welle, Geist und Spind stehen weiter dort.

Rückmeldung nach dem ersten Test von Paket 1: Es passiert zu viel, Alan ist kaum zu entkommen, und die Warnung kommt
erst, wenn er einen schon hat. Dosenwurf und Flüssigkeit sind gut. Daraufhin geändert: Warnung beim Entdecken und knapp
zwei Sekunden Vorsprung, Alan langsamer, sieht und hört weniger weit, sieben Sekunden Rennen, seltener Ereignisse.

Rückmeldung nach dem zweiten Test am Handy: Alan ist immer noch viel zu schwer. Daraufhin gebaut: schneller und länger
rennen mit wippendem Bild, Alan deutlich langsamer, Fallgitter an allen 19 Innentüren, 14 Dampfventile, Treffer mit der Dose,
einmal Losreißen pro Leben, Herzklopfen am Handy hörbar, Warnring mit Pfeil und eine breitere Taschenlampe. Zu zweit waren beide sehr schnell tot, deshalb hat jetzt jeder drei Leben,
Statuen werden von selbst frei, und Alan geht nach einem Fang weg. Alles wartet
auf den Test am Handy (siehe „Alan entkommen testen“ in `README.md`).

## Schon eingebaut: Alans neues Gehirn

- **Starren:** Er bleibt stehen und starrt. Wer ihn ansieht, hält ihn bis zu 7 Sekunden fest. Wer wegsieht, dem schleicht er nach.
- **Rohre:** Ist er zu weit weg, kommt er ungesehen in der Nähe wieder heraus und kichert.
- **Spinde:** Er sucht am letzten Ort, bleibt vor den nächsten Spinden stehen und reißt sie manchmal auf.
- **Gehör:** Sicherungen und Kessel machen Lärm, dann kommt er nachsehen.
- **Dunkelheit:** Lampen sterben in seiner Nähe, der Boden bebt bei seinen Schritten.

## Paket 1: Spannung in jeder Minute (gebaut, wartet auf den Test am Handy)

1. **Regisseur** (`server/Regisseur.luau`): wechselt zwischen Ruhe, Aufbau und Höhepunkt. Er entscheidet, welches Ereignis
   wann kommt. Nie zwei gleichzeitig, nie dasselbe zweimal hintereinander, keins mitten in einer Jagd.
   Welle und Geist (`server/Regie.luau`) sind eigene Gefahren. Alle zusammen teilen sich einen Abstand:
   mindestens 25 Sekunden Ruhe nach jeder Gefahr (`Gefahren.AbstandEreignisse`).
2. **Luft anhalten:** Steht Alan vor dem Spind, erscheint ein Knopf zum Halten. Die Luft reicht 4 Sekunden. Wer zu früh
   loslässt, wird gehört. Das ersetzt den Zufall `Spindgriff`.
3. **Ablenken:** Blechdosen liegen herum. Eine tragen, werfen, Alan geht zum Aufprall (`Monster.laerm`).
4. **Taschenlampe mit Batterie:** hält etwa 3 Minuten, Batterien liegen verteilt. Leer heißt schwaches Restlicht, nie ganz blind.

## Paket 2: Neue Gefahren

5. **Schokoladenwelle (gebaut):** Rohre gluckern, dann schießt eine Welle durch die Räume. Rettung: Spind oder Steg.
6. **Schokogeist (gebaut):** kichert direkt hinter dir. Umdrehen und anleuchten, sonst geht deine Lampe aus und Alan kommt.
7. **Klebriger Boden:** Pfützen machen langsam und hinterlassen Fußspuren, denen Alan folgt.
8. **Stromausfall:** Einmal pro Runde geht alles aus. Einer muss zurück zum Sicherungskasten.

## Paket 3: Jede Runde anders, und Belohnung

9. **Zufall:** andere versperrte Türen, andere Fundorte, pro Runde eine Besonderheit (zum Beispiel „Alan ist blind,
   hört aber doppelt so gut“). Der Server prüft vorher, dass alles erreichbar bleibt.
10. **Notizen des Nachtwächters (gebaut):** 8 kurze Zettel (Deutsch und Französisch) erzählen, was in der Fabrik geschah.
11. **Noten am Ende:** Zeit, Fänge, gefundene Zettel, dazu Bestzeit. Schwierigkeiten Normal, Albtraum und Hölle.
12. **Speichern** von Zetteln, Bestzeiten und freigespielten Schwierigkeiten.

## Paket 4: Das große Finale

13. **Flucht (gebaut):** Alan bricht durch eine Wand, Rohre platzen, Kisten kippen, rotes Licht zeigt den Weg. Jedes Hindernis
    kündigt sich an und lässt einen Weg frei. Braucht die fertig umgebaute Karte.

## Regeln

- Immer erst ein Zeichen, dann die Gefahr. Auf jedes Zeichen gibt es eine richtige Antwort.
- Wer gefangen wird, entscheidet der Server. Alles muss am Handy mit zwei Daumen gehen, allein und mit bis zu 4 Spielern.
- Zahlen stehen in `Level/Fabrik.luau`. Bezahlinhalte gibt es keine.
- Nach jedem Paket spielt der Nutzer. Erst nach seinem Okay kommt das nächste.
