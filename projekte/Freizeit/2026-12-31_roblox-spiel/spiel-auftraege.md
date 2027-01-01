# Aufträge: aus Kirmes und Schule werden spielbare Nächte

Vom Nutzer am 01.01.2027 gestartet. Gilt für beide Spielagenten. Zuerst lesen: `CLAUDE.md`, `level-regeln.md`, `plan-vier-naechte.md`, `plan-freischalten.md` und den Plan
der eigenen Nacht. Dies ist Etappe 2 aus `level-regeln.md`.

## Für beide

- **Ziel:** eine ganze Runde vom Start bis zu beiden Enden, allein und zu zweit bis viert, 12 bis 15 Minuten.
- **Reihenfolge:** zuerst der Prototyp aus dem Plan, vollständig spielbar und getestet. Dann Zwischenstand pushen und dem Nutzer kurz zeigen, aber nicht warten, sondern weiterbauen.
- Eigener Code liegt in `src/server/<Nacht>/`, `src/client/<Nacht>/`, `src/shared/<Nacht>/`, Zahlen und Texte in den vorhandenen Dateien der Nacht. Die Dateien der Fabrik, der
  Lobby, `default.project.json`, `pruefen.sh` und `spiel.rbxlx` nicht ändern. Wünsche dazu in die PR.
- Module der Fabrik (Wegsuche, Halten, Licht, Zettel, Notizen) benutzen, wo es passt. Hinein- und herauskommen wie in `src/server/Nacht/` auf `erijon/lobby-naechte`:
  je ein Startmodul für Server und Handy, am Ende genau eine Meldung `geschafft(gutesEnde)`.
- **Der Server entscheidet alles.** Nachrichten vom Handy sind nur Wünsche und werden geprüft.
- Wer gefangen ist, hat weiter etwas zu tun. Nachzügler, Verlassen mitten in der Runde und Abstürze eines Handys dürfen die Runde nie blockieren.
- Anzeigen sparsam, keine dauernden Knöpfe, zwei Daumen genügen, Deutsch und Französisch, ohne Lesen verständlich.
- Film, Figur, Bewegung und Ton über eine kleine Schnittstelle ansprechen. Was noch nicht da ist, bekommt einen einfachen Platzhalter.
- Kein Blut, keine verletzten Figuren, keine Ausgrenzung: Niemand scheidet aus, niemand wird ausgelacht.
- Nichts hochladen, nichts veröffentlichen. Tests wie in der Fabrik mit nachgebautem Spiel: 1 bis 4 Spieler, beide Enden, gefälschte Nachrichten, Abbruch an jeder Stelle.

## Neustart am 01.01.2027 (geht vor, wo es abweicht)

Ein fremder Versuch wurde verworfen, siehe `aufraeumen-2027-01-01.md`. Er hatte viele grüne Tests und war trotzdem nicht spielbar. Deshalb:

- Start ist `erijon/eloquent-planck-vxrxfa`. Dort liegen Karte, Film, Figur und Bewegung schon zusammen. Arbeitszweige: `erijon/nacht-kirmes` und `erijon/nacht-schule`, PR-Ziel ist der Startzweig.
  Die alten Zweige `erijon/spiel-kirmes` und `erijon/spiel-nachsitzen` nicht verwenden.
- **Keine Attrappen.** Jede Aufgabe ist eine echte Handlung in der Welt (Ball werfen, Wagen schieben, mit dem Finger malen), nie mehrmals denselben Knopf drücken.
- **Die echten Filme laufen**, mit Figur, Licht und Untertitel: `src/client/FilmKirmes` bzw. `src/client/FilmNachsitzen`. Ein Kameraschwenk ersetzt keinen Film.
- **Der Gegner ist das richtige 3D-Modell** mit seinen Bewegungen. Was dafür hochgeladen werden muss, steht in der PR. Bis dahin Ersatz aus der Karte, klar als Ersatz benannt.
- **Oberfläche wie in der Fabrik** (`src/client/Anzeige.luau`, `Zeichen.luau`): gleiche Schrift, Farben und Abstände, höchstens ein Satz und ein Knopf gleichzeitig. Für jeden Bildschirm ein Bild
  in Handygröße machen und selbst ansehen.
- **Nicht durchklickbar.** Die verworfene Kirmes war im Spieltest nach zwei Minuten gewonnen. Ein Test mit einem Spieler, der nur hinläuft und jeden Knopf drückt, darf nicht gewinnen. Der Server prüft
  Ort, Dauer und Ergebnis selbst. Spieldauer für 1 und 4 Spieler messen und mit dem Plan vergleichen.
- Springen ist aus: kein `Seat`, keine Kante, von der man nicht wegkommt. Verschlossenes ist wirklich dicht.
- GLB-Dateien vor dem Abgeben mit `werkzeug/flaechen.py` prüfen.
- Die Nacht bleibt in `Naechte.luau` geschlossen. Öffnen, Hochladen und Veröffentlichen macht die Hauptsitzung.
- **Sparsam arbeiten:** keine weiteren Agenten, kein Rendern ganzer Filme, kurze Zwischenberichte. Nach dem Prototyp anhalten, pushen und melden. Weitergebaut wird nach dem Spieltest.

## Zu zweit zuerst (Wunsch vom 01.01.2027, gilt für jede Nacht)

- **Zwei Spieler sind der Maßstab.** Alles wird zuerst für zwei entworfen, gemessen und getestet. Allein, zu dritt und zu viert muss es gehen, darf aber einfacher sein.
- Jede Aufgabe hat **zwei Rollen, die einander brauchen** (einer sieht etwas, der andere tut es). Beide sind gleichzeitig beschäftigt, nach jeder Aufgabe wird getauscht.
- Grusel für zwei: kurz getrennt werden, nur einer sieht etwas, man muss sich aufeinander verlassen.
- Wird einer gefangen, hat der andere eine echte Chance, ihn zu befreien, und der Gefangene kann dabei helfen.
- **Hasan zu zweit:** Die Anklage darf nicht 50 zu 50 sein. Besucher mischen sich auch hier unter die Spieler, zur Wahl stehen der Freund, die Besucher und „Niemand“. Dazu kommen die geheimen Bildaufträge aus
  `plan-kirmes.md`, damit sich auch ein Unschuldiger mal komisch benimmt. Wer getauscht ist, hat trotzdem bis zum Schluss Spaß.

## Abwechslung und Grusel (Wunsch vom 01.01.2027, gilt für jede Nacht)

- **Nie zweimal dasselbe:** Jede Aufgabe hat eine eigene Handlung (werfen, schieben, lenken, suchen, malen, merken). Zwei gleiche hintereinander gibt es nicht.
- **Immer etwas zu tun:** Bei 4 Spielern hat jeder in jeder Aufgabe eine Rolle. Höchstens 20 Sekunden ohne Ziel, Entdeckung oder Gefahr.
- **Nebenbei zu entdecken:** je Gebiet mindestens zwei freiwillige Dinge, die reagieren (Automat, Zettel, Versteck, Abkürzung), eines davon hilft in der Runde.
- **Jede Runde anders:** Reihenfolge, Orte, Hinweise und Schreckmomente wechseln.
- **Grusel in drei Stufen:** erst stimmt etwas nicht (eine Figur steht woanders), dann ist er nah (Schritte, Licht, Musik eiert), dann der Schreck. Auf jeden Schreck folgt Ruhe. Derselbe Schreck kommt
  nicht zweimal in einer Runde, und manchmal passiert nach dem Aufbau nichts.
- **Hasan ganz:** drei Akte mit drei verschiedenen Fahrten, dazwischen Wagenburg und Wahrsagerin, danach das Finale, zusammen 12 bis 15 Minuten.

## Hasans Kirmes

- Zweig `erijon/spiel-kirmes`, Start und PR-Ziel `erijon/kirmes-detail`. Davor `erijon/eloquent-planck-vxrxfa` hineinholen.
- Figur: `erijon/anim-hasan` (wird gerade fertig gebaut). Filme: `erijon/film-kirmes`.
- **Wichtigste Prüfung:** Wer Hasan ist, erfährt nur dessen eigenes Handy. Ein Test liest alles, was bei den anderen ankommt, und darf daraus nichts ableiten können, auch nicht aus
  Zeitpunkt, Größe oder Empfänger der Nachrichten. Beim Tausch bekommt deshalb jeder zur selben Zeit eine gleich aussehende Nachricht.
- Prototyp: Budengasse, ein Tausch, zwei Tricks, Anklage im Zelt.

## Roans Nachsitzen

- Zweig `erijon/spiel-nachsitzen`, Start und PR-Ziel `erijon/schule-detail` (dort baut ein anderer Agent die Räume weiter, seine Dateien nicht ändern). Davor
  `erijon/eloquent-planck-vxrxfa` hineinholen, dort liegen die Schulfilme (`src/client/FilmNachsitzen`, Anleitung in `karte/filmnachsitzen/README.md`).
- Malen und Erkennen aus `erijon/kunststunde` übernehmen, nicht neu erfinden. Figur: `erijon/anim-roan` (wird gerade fertig gebaut).
- Lärm, Türen, Dunkelheit und Nebel aus `src/server/Schule` anschließen, damit Roan darauf reagiert. Anleitung in PR #44.
- Prototyp: Kunst und Mathe samt Kreidewelt, dann Musik, Sport und das Ende mit dem gemalten Gesicht.
