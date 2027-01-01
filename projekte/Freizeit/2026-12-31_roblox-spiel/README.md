# Nachtschicht in der Schokoladenfabrik

Private Testversion für 1 bis 4 Personen. Der überarbeitete Debug-Build auf Grundlage von Revision 24 ist in `DEBUG-2027-01-01.md` dokumentiert. `spiel.rbxl` ist die aktuelle, kompakte Studio-Datei im Repo. Die XML-Fassung `spiel.rbxlx` wird von `./pruefen.sh` lokal neu erzeugt und nicht mehr mit einem älteren Stand eingecheckt. Öffne den neuen `spiel.rbxl`-Build auf einem PC oder Mac in Roblox Studio. Mit F5 startest du allein in der Lobby (siehe „Lobby“). Für zwei Fenster wähle im Testmenü „Server & Clients“, stelle zwei Spieler ein und starte den Test.

## Lobby

Das Spiel beginnt auf dem Hof vor Werk 13. Dort wählt jeder Deutsch oder Französisch, die Runde läuft noch nicht. Unten im Sprachfenster zeigt D03 die Debug-Fassung und v… die tatsächliche Roblox-Ortsrevision (bei vollständigem Neueinstieg). Vier Lastenaufzüge führen ins Spiel, in jeden passen vier Personen. Allein fährt ein Aufzug nach 30 Sekunden los, zu zweit oder dritt nach 10, zu viert nach 5. Wer aussteigt, startet die Zeit für die anderen neu. Jede Gruppe spielt auf einem eigenen Server. Nach der Runde wählt jeder „Nochmal“ oder „Zur Lobby“, ohne Wahl geht es nach 22 Sekunden weiter.

### Schwierigkeit

Im Aufzug stehen oben drei Knöpfe: Leicht, Mittel, Schwer. Jeder stimmt ab, die Mehrheit gilt. Bei Gleichstand gilt die leichtere Stufe, ohne Wahl „Leicht“. „Nochmal“ bleibt in derselben Stufe, zum Wechseln geht es über die Lobby.

| | Leicht (wie bisher) | Mittel | Schwer |
|---|---|---|---|
| Alan auf der Jagd am Anfang (Gehen ist 13, Rennen 26) | 12 | 13,5 | 15 |
| Alan auf der Jagd am Schluss | 14,5 | 16 | 17,5 |
| Er sieht so weit / hört Rennen so weit | 36 / 26 | 42 / 32 | 50 / 40 |
| Vorsprung, nachdem er einen entdeckt hat | 2,6 s | 2,1 s | 1,6 s |
| So lange sucht er weiter | 3,5 s | 5 s | 7 s |
| Er wacht spätestens auf nach | 75 s | 65 s | 50 s |
| Leben | 3 | 3 | 2 |
| Rennen am Stück | 12 s | 11 s | 10 s |
| Batterie | 180 s | 150 s | 120 s |

Dazu kommen Wellen und Schreckmomente häufiger, Gitter und Dosen halten Alan kürzer auf. Alle Zahlen stehen in `src/shared/Schwierigkeit.luau`, „Leicht“ ist immer genau `src/shared/Level/Fabrik.luau`.

In Studio gibt es keinen Wechsel auf einen anderen Server: Der Aufzug startet die Runde dort auf demselben Server. Wer die Lobby in Studio überspringen will, stellt in `src/server/Betriebsart.luau` den Schalter `STUDIO` auf `"Spiel"`. Im echten Spiel hat er keine Wirkung.

Am Handy testen (nur im privat veröffentlichten Spiel möglich):

1. Allein: Sprache wählen, in einen Aufzug gehen, nach zehn Sekunden wieder heraus. Die Anzeige muss auf „FREI“ springen. Danach 30 Sekunden drin bleiben. Es wird schwarz, dann beginnt der Vorspann in der gewählten Sprache, ohne neues Sprachfenster.
2. Zu zweit, einer auf Deutsch, einer auf Französisch: beide in denselben Aufzug. Nach 10 Sekunden müsst ihr zusammen im Spiel sein, jeder in seiner Sprache.
3. Nach der Runde tippt einer „Nochmal“, der andere „Zur Lobby“.
4. Einer schließt das Spiel, sobald es schwarz wird. Der andere darf höchstens 25 Sekunden warten, dann geht es allein los.

Die Regeln stehen in `src/shared/Portalregeln.luau`, der Hof in `karte/lobby.luau`, der Wechsel in `src/server/Reise.luau`.

## Neue Gefahren in Studio testen

1. Startet zwei Runden. Bis zu zwei Rolltore versperren andere Wege. Prüft, ob beide Spieler an die Sicherungen und alle Zutaten kommen.
2. Bleib im Spind, wenn Alan weit weg ist. Nach 15 Sekunden tropft Schokolade ins Bild. Nach 20 Sekunden kommst du raus. Der Spind bleibt dann zehn Sekunden gesperrt.
3. Warte mit Lampe in einem dunklen Gang, während Alan streift. Beim hohen Kichern umdrehen und den Geist eine Sekunde anleuchten. Beim nächsten Mal abwarten. Die Lampe soll acht Sekunden ausfallen und Alan hört dich. Beim ersten Mal hast du acht Sekunden, danach sechs. Zwischen zwei Geistern liegen für dich mindestens 130 Sekunden.
4. Nach dem Einschalten des Stroms warnt das Licht vor der ersten Welle zwölf Sekunden lang, danach acht. Bleib im Spind oder oben auf dem Steg. Der Empfang ist sicher. Während Warnung und Welle pausiert die Spindzeit.
5. Lasst einen Spieler im Gang von der Welle treffen. Prüft den Tipp in der gewählten Sprache und befreit die Statue. Beim nächsten Fang durch Alan sollte ein anderer Tipp erscheinen.
6. Nehmt den goldenen Schlüssel. Die Rolltore öffnen sich, Alan jagt und die roten Pfeile führen zum Haupttor. Prüft, ob ihr an der brechenden Wand, dem undichten Rohr und den Kisten vorbeikommt. In der nächsten Runde müssen die Pfeile und die Hindernisse weg sein.

## Am Handy spielen

Das Spiel ist privat veröffentlicht: <https://www.roblox.com/games/83765488165545>. Eine neue Version lädt
`./veroeffentlichen.sh` hoch (nur in der Cloud-Umgebung „Roblox“, dort ist der Zugang hinterlegt). Mit `./veroeffentlichen.sh --check-only` kannst du denselben Kandidaten ohne Upload vorbereiten und prüfen. Die Veröffentlichung meldet erst nach erfolgreicher Roblox-Operation die genaue neue Revision und den SHA-256 des geprüften Binärexports.

## Licht, Ton und Schreckmomente testen

Man spielt immer aus der Ich-Perspektive. Im Spind sieht man nur durch die Lüftungsschlitze.

1. Prüft, ob es ohne Taschenlampe fast ganz dunkel ist und man die Lampen am Empfang am schwachen Schein findet.
2. Vergleicht den Dunst im Kühlraum mit dem Licht am Kessel. Nach dem Strom leuchtet nur etwa jede dritte Deckenlampe, jede Runde andere. Je näher Alan ist, desto stärker flackert die Taschenlampe.
3. Schaut aus ein paar Schritten Abstand auf die Vorderseite eines freien Spinds oder eine Statue im Kühlraum. Für den Schatten schaut weit in einen freien Gang. Schreckmomente brauchen freie Sicht, mindestens 60 Sekunden Abstand und einen gewissen Abstand zum echten Gegner. Pro Runde kann jede der drei Szenen einmal auftreten. Der Schatten kann niemanden fangen.
4. Achtet bei der Jagd auf Schritte, Arme und Puls. Die Nahaufnahme kommt bei jedem Fang.
5. Achtet auf die Ausgabe in Studio. Prüft die Lautstärke zuerst leise und vergleicht Handy und PC. Echte Bewegung, Tonwiedergabe und Kamerawirkung sind in der Cloud nicht überprüfbar.

## Neue Räume ansehen

Alle Räume sind jetzt im realistischen Stil der Kesselhalle. In `bestandsaufnahme.md` steht, was in jedem Raum besonders ist.

1. Geh mit der Taschenlampe einmal durch alle Räume. Erkennst du jeden Raum sofort, auch ohne Schild?
2. Schalte den Strom ein. Etwa ein Drittel der Lampen geht an, jede Runde andere. Es soll trotzdem dunkel bleiben.
3. Prüfe, ob du irgendwo hängen bleibst oder durch etwas hindurchläufst, und ob Alan dir überallhin folgt.
4. Schau im Kühlraum die Statuen länger an und warte vor den Spinden: Köpfe und Türen sollen sich sauber bewegen.
5. Teste auf dem Handy, ob es flüssig läuft, vor allem im Lager.

## Alan entkommen testen

Alan ist langsamer, sieht weniger weit und gibt früher auf. Wer rennt, ist mindestens 9 Studs pro Sekunde schneller als er,
allein und zu viert. Wenn etwas zu leicht oder zu schwer ist: Die Zahlen stehen in `src/shared/Level/Fabrik.luau` unter
`Tempo`, `Flucht`, `Warnung`, `Wippen` und `Taschenlampe`.

1. **Rennen:** Etwa 12 Sekunden am Stück. Das Bild wippt im Takt der Schritte und geht etwas auf. Wird jemandem davon
   schlecht? Dann `Wippen` kleiner stellen. Ist die Puste weg, geht es nach kurzer Pause von selbst weiter.
2. **Fallgitter:** Neben jeder Innentür glüht auf beiden Seiten ein roter Hebel. Ist Alan in der Nähe, erscheint dort
   „Gitter runter!“. Das Gitter hält ihn 7 Sekunden auf, ihr passt darunter durch. Steht er genau darunter, ist er benommen.
   Prüft, ob es schnell genug geht, den Knopf im Rennen zu treffen, und ob Alan danach weiterläuft.
3. **Dampfventile:** In jedem Raum hängt eins (gelber Knopf, rotes Rad). Wer es aufdreht, macht Alan im Dampf 4 Sekunden benommen.
4. **Dose:** Ein Treffer auf Alan macht ihn benommen. Daneben geworfen lockt sie ihn wie bisher weg.
5. **Losreißen:** Packt er zu, erscheint 3 Sekunden lang „Losreißen!“. Das geht einmal in jedem Leben. Ein Freund kann
   einen auch mit Dose, Dampf oder Gitter befreien.
6. **Zu zweit gefangen:** Lasst euch beide kurz nacheinander fangen. Es darf nicht vorbei sein. Prüft, ob Alan von der Statue
   weggeht und ob die Leben unter den Namen stimmen.
7. **Herz und Pfeil:** Ab 62 Studs klopft das Herz und der Bildrand pulsiert rot. Ab 36 Studs zeigt ein Pfeil in einem Ring,
   woher Alan kommt: oben ist vorn, unten hinten. Prüft das Herz am Handy ohne Kopfhörer, auch während der Jagdmusik.
8. **Taschenlampe:** Der Lichtkegel ist fast doppelt so breit. Prüft, ob es trotzdem gruselig dunkel bleibt.

## Neu in Paket 1 testen

1. **Regisseur:** Etwa jede Minute passiert etwas. Erst ein Vorbote (Schläge in den Rohren, Schritte, rüttelnde Spinde, sterbende Lampen), dann eine Gefahr:
   - „Er lauscht. Beweg dich nicht!“: stehen bleiben oder schleichen, bis der Ton zurückkommt.
   - „Er kommt. Versteck dich!“: ab in den Spind oder weit weg schleichen.
   - „Das Rohr platzt gleich. Weg hier!“: weggehen, der Knall lockt Alan an.
2. **Luft anhalten:** Steht Alan vor deinem Spind, drück sofort den großen Knopf und halt ihn, bis Alan weitergeht (am PC die Leertaste).
3. **Alan entkommen:** Entdeckt er dich, steht sofort „Alan hat dich gesehen! Lauf!“ im Bild, und er bleibt gut zweieinhalb Sekunden stehen. Renn um eine Ecke und versteck dich erst, wenn er dich nicht mehr sieht.
4. **Dose:** Aufheben, dorthin schauen, wo Alan hin soll, „Werfen“ antippen (am PC G).
5. **Batterie:** Hält 3 Minuten Licht. Aus und im Spind spart sie Strom. Die Anzeige kommt erst, wenn sie schwach wird.

Ist es zu schwer, zu leicht, zu oft oder zu selten? Alle Zahlen stehen in `src/shared/Level/Fabrik.luau` unter `Regie`, `Luft`, `Dosen` und `Batterie`.

Zwischen zwei Gefahren liegen immer mindestens 25 Sekunden, auch bei Welle und Geist (`Gefahren.AbstandEreignisse`).

## Zusammenspielen testen

Am besten zu zweit, einer auf Deutsch, einer auf Französisch. Danach jeden Punkt einmal allein.

1. **Rufe:** Tippt oben rechts auf die Namen eurer Freunde (am PC T, dann 1 bis 4). Der andere liest den Ruf in seiner Sprache und sieht 5 Sekunden lang einen Pfeil zu euch. „Komm her!“ und „Hilfe!“ hört auch Alan.
2. **Rolltor im Treppenhaus** (Schild „ERSATZTEILE“, unter dem Büro): Einer hält die Kette, der andere läuft darunter durch, holt die Sicherung und legt innen den Hebel um. Lasst einmal los, während jemand darunter steht: Das Tor darf niemanden einklemmen. Allein rastet die Kette nach 9 Sekunden ein, dann bleiben 12 Sekunden.
3. **Tresor im Büro:** Sobald der Strom läuft, liegt eine Zutat im Tresor. Die vier Bilder stehen auf der Tafel im Labor. Wer davorsteht, tippt einmal auf die Namen und dann die vier Bilder an. Erst die ganze Reihe geht an die Freunde. Allein liegt die Zutat zusätzlich an ihrem normalen Platz. Prüft, ob die Bilder auf dem Handy gut zu erkennen sind.
4. **Kurbeln am Haupttor:** Nach dem Aufschließen kreischt das Tor und Alan hält sich kurz die Ohren zu. Dreht links und rechts gleichzeitig. Lasst einmal los und macht weiter, der Stand muss bleiben.
5. **Mehr Spieler:** Zu zweit braucht ihr 4 Sicherungen, zu dritt 5, zu viert 6. Einer verlässt mitten in der Runde das Spiel, auch einmal, während der andere eine Statue ist. Es muss immer weitergehen.

Die Zahlen dazu stehen in `src/shared/Level/Fabrik.luau` unter `Duo` und `Gruppe`. Gebaut ist alles in `karte/duo.luau`.

## Neu in Paket 2 testen

Am besten zu zweit und vier Nächte hintereinander mit „Nochmal“, dann kommen alle drei Besonderheiten dran.

1. **Eine Besonderheit pro Nacht:** Die erste Nacht ist normal. Ab der zweiten steht am Anfang acht Sekunden lang oben, was heute anders ist:
   - *Echo im Blech:* Werft eine Dose. Drei Sekunden später klingt sie am selben Ort noch einmal.
   - *Expressguss:* Nach dem Füllen des Kessels zählt die Zeit von 12 statt von 25 herunter.
   - *Offene Lieferung:* Alle drei Zutaten liegen auch außerhalb des Tresors. Der Lieferschein nennt oben den genauen Raum einer Zutat.
2. **Vier Bilder in einem Zug:** Stell dich im Labor vor die Tafel, tipp oben rechts auf die Namen und dann die vier Bilder an. Ein Tipp auf die untere Reihe nimmt das letzte Bild zurück. Der andere sieht alle vier auf einmal, am Tresor stehen sie 45 Sekunden über den Rädern. Geh einmal mittendrin weg: Die Auswahl muss verschwinden.
3. **Allein am Tresor:** Schau erst auf die Tafel, dann öffne das Feld am Tresor. Deine Bilder stehen 45 Sekunden darüber.
4. **Schichtzettel:** Nach der Runde steht über den Knöpfen eine Zeile. Sie muss stimmen: Eine gemeinsame Rettung geht vor, danach drei oder mehr geworfene Dosen, sonst wie weit ihr gekommen seid.

Die Zahlen stehen in `src/shared/Level/Fabrik.luau` unter `Besonderheit`, `Schichtzettel` und `Duo.Reihe`, die Regeln in `src/server/Besonderheit.luau`, `src/server/Schichtzettel.luau` und `src/server/Tresor.luau`.

## Neu in Paket 3 testen

Am besten zu zweit, einer auf Deutsch, einer auf Französisch.

1. **Falsche Antwort:** Schaltet den Strom ein, dann ruft einer „Komm her!“. Irgendwann danach klickt es zweimal, und über einem tropfenden Rohr steht der Satz noch einmal, aber abgebrochen. Beim ersten Mal kichert es. Ein echter Ruf hat immer einen Namen und einen Pfeil. Spielt es einmal ohne Ton: Erkennt ihr den Unterschied? Allein kommt ein Satz aus der Stellenanzeige, aber nur, wenn man sie im Vorspann gelesen hat.
2. **Spieluhr:** Wartet nach dem Füllen oben am Kessel kurz und zieht dort die Spieluhr auf. Nach fünf Sekunden klappert es, und Alan geht hin, wenn er gerade niemanden jagt. Zieht sie einmal auf, während er einen von euch jagt: Er darf die Jagd nicht abbrechen.
3. **Ottos Heft:** Lest zwei Zettel und geht zur Lobby. Am Aushang „Nachtwache gesucht“ steht „Lesen“. Jeder sieht nur seine eigenen Zettel. Schließt Roblox ganz, startet neu und schaut noch einmal nach. Nach einem Sieg ist ein roter Stempel drin.
4. **Herausforderung:** Haben alle schon einmal gewonnen, steht nach der Runde ein dritter Knopf im Fenster. Tippt ihn einmal beide an und einmal nur einer. Nur wenn beide wollen, kommt die schwerere Nacht. Oben steht am Anfang, was gilt.

Die Zahlen stehen in `src/shared/Level/Fabrik.luau` unter `Regie.Rohrruf`, `Spieluhr` und `Herausforderung`. Gespeichert wird in `src/server/Speicher.luau`, und zwar nur Zettelnummern und Sieg unter der Roblox-Nummer des Spielers. In Studio wird nie ein echter Spielstand angefasst. Dort gilt der Stand bis zum Beenden.

## Den alten Flügel testen

1. Geh vom Empfang nach links durch die Tür „Museum“. Lauf einmal um das Riesenei herum und schau, wohin die Fußspuren führen.
2. Weiter ins Treppenhaus, die Treppe hoch ins Büro, über die Galerie in die Packhalle, dann ins Labor und in den Keller.
3. Such die drei Lüftungen: Formenraum zur Packhalle, Büro zum Museum, Labor zum Keller. Lass dich jagen und prüfe, ob Alan draußen bleibt.
4. Prüfe, ob Alan die Treppen und Rampen schafft und ob er im Keller durch den Schokoladenfluss watet.
5. Fertig gestaltet ist erst das Museum. Die anderen neuen Räume sind Rohbauten.

## Probiert diese Runde aus

1. Geh vom Haupttor geradeaus zum Empfang links. Halte E für eine Lampe. F schaltet sie um. Auf dem Touchscreen kannst du die Hinweise antippen.
2. Folge den grünen Schildern im Kreis über Stromraum, Umkleide und Fließband zurück zum Empfang. Von der Produktion führen weitere Durchgänge zur Presse und in die Kesselhalle. Nur das Haupttor ist verriegelt. Prüfe, ob du bei ausgeschalteter Lampe noch zurückfindest.
3. Am Empfang liegt eine gelbe Sicherung. Lampe und erster Fund sind leise. Alan wacht beim zweiten Fund, beim ersten Einsetzen oder 75 Sekunden nach Rundenbeginn auf, je nachdem, was zuerst passiert. Danach streift er zuerst 12 Sekunden weit weg vom Eingang. Shift schaltet Rennen ein und aus, C schaltet Schleichen um. Renn hinter einem Generator entlang und wechsle dann die Richtung. Prüfe, ob das Monster dich durch die Wand sieht oder am letzten Ort sucht. Es hört auch normales Gehen in der Nähe, nur Schleichen ist lautlos.
4. Geh von vorn an einen Spind. E versteckt dich, F bringt dich heraus. Testet zu zweit, ob derselbe Spind für den anderen besetzt bleibt. Wer sich vor Alans Augen versteckt, wird herausgezogen.
5. Lass dich fangen. Jeder hat drei Leben, allein und in der Gruppe. Zu zweit muss der andere drei Sekunden direkt neben der Schokoladenstatue bleiben, das kostet kein Leben. Kommt niemand, wirst du nach 18 Sekunden von selbst frei und verlierst eins. Seid ihr alle gefangen, geht es nach 4 Sekunden am Eingang weiter, solange jemand noch Leben hat. Klopf als Statue einmal. Der Hilferuf sichert eine von drei Sekunden, ab der Hälfte bleibt die Hälfte erhalten. Unterbrecht die Rettung einmal davor und einmal danach. Wenn alle ohne Leben gefangen sind, startet die Runde nach höchstens 22 Sekunden neu.
6. Sucht die gelben Sicherungen (allein 3, zu zweit 4, zu dritt 5, zu viert 6). Sie gehören dem ganzen Team. Wartet ohne Gefahr und ohne neuen Fund 35 Sekunden. Fünf Sekunden lang sollte ein Raum als Tipp erscheinen. Setzt sie mit je einmal E am Kasten an der Ostwand im Stromraum ein. Prüft, ob Licht und beide Bänder anspringen. Mit der letzten Sicherung erscheinen die Zutaten.
7. Teilt euch die Suche auf. Kakao liegt im Lager oder in der Packhalle, Milch im Kühlraum oder im Keller, Zucker im Formenraum oder im Labor. Jede Zutat hat fünf mögliche Plätze. Im Team liegt eine Zutat im Tresor. Einer schickt die vier Bilder aus dem Labor, der andere stellt sie im Büro ein. Allein ist dieser Umweg freiwillig. Ein Fang löscht keine Funde.
8. Geht durch die Produktion in die Kesselhalle. Nehmt eine der beiden Treppen und füllt auf dem Steg die Zutaten mit E ein. Testet auch den Rückweg über die andere Treppe. Prüft, ob das Monster auf die Treppe kommt.
9. Nach 25 Sekunden (beim Expressguss nach 12) ist der Schlüssel an der Presse im Formenraum bereit. Das Monster bewacht jetzt die Gegend um die Presse. Beim Aufnehmen beginnt die Jagd unter rotem Alarmlicht.
10. Lauft durch die Produktion zum Empfang. Schließt das Haupttor auf. Die freien Kurbeln leuchten kurz auf. Dreht zusammen und prüft, ob beim Wechsel der Stand erhalten bleibt. Ist nur noch einer frei, braucht er für einen vollen Hub 3,2 Sekunden. Sobald die erste freie Person auf den Vorplatz läuft, gewinnt das Team. Nach höchstens 22 Sekunden müssen Tor, Licht und Fortschritt zurückgesetzt sein. Stoppt einmal die Zeit bis zur Flucht, damit wir die Schwierigkeit auf 10 bis 15 Minuten abstimmen können.

## Anzeige

`src/client/Anzeige.luau` zeichnet Aufgabe, Leben, Kraft, Hinweise und alle Knöpfe. Die selbst gezeichneten Symbole liegen in
`symbole/symbole.png` (Bildnummer 72876607774501 bei Roblox). Springen ist ausgeschaltet, an der Stelle liegt „Rennen“.

## Vorspann und Schlussbild

Handlung, Bilder und Regeln stehen in `geschichte.md`, die genauen Zeiten in `src/shared/Drehbuch.luau`.

- `src/server/Vorspann.luau` entscheidet, wer welche Fassung sieht und wann die Runde beginnt.
- `src/client/Film/` spielt den Film ab, `Buehne.luau` stellt dafür die Kulisse aus `karte/intro.luau`.
- Der Ton liegt in `toene/FilmToene.ogg`. Nach dem Hochladen die Nummer bei `Film` in `src/shared/Toene.luau` eintragen.
  Bis dahin nimmt der Film Geräusche aus Alans Datei.
- Vorschau ohne Roblox: `lune run karte/film_ausgeben <Ziel.json> lang 35.7`, dann `python karte/film_rendern.py`
  (braucht das Python-Paket `bpy`). Das zeigt Bildausschnitt und Ablauf, das Licht in Roblox sieht etwas anders aus.

Bitte in Roblox prüfen: Helligkeit der Szenen, ob der Film am Handy ruckelt, ob Ton und Bild zusammenpassen, der
Knopf „Überspringen“ und der Ablauf zu zweit.

## Weiterbauen

`./pruefen.sh` prüft die Formatierung und den Code, erzeugt die Karte samt Platzhalter, baut die Spieldatei und prüft ihren Aufbau. Der Wegtest sucht auf einem Raster mit drei Studs Platz für die Spielfigur nach erreichbaren Punkten, jeweils vor Möbeln. Bewegung, Kamera, Beleuchtung und Monsterverhalten brauchen einen Test in Studio.

- Die Kesselhalle steht in `karte/kesselhalle.luau`. Die weichen Schmutzflecken nutzen eine Textur, die Roblox mitbringt (`rbxasset://textures/particles/explosion01_smoke_main.dds`).
- Kontrollbilder: `lune run karte/ausgeben teile.json`, danach `karte/ansicht.py` (Python mit `bpy`). Sie sind eine Näherung an das Aussehen im Spiel.
- Karte und provisorische Figur entstehen in `karte/bauen.luau`. Für das fertige Modell später nur den Pfad unter ServerStorage → Monster → ChocoAlan in `default.project.json` austauschen.
- Zusatzregeln sind eigene Dateien. `src/server/Zusatz.luau` und `src/client/Zusatz.luau` verbinden sie mit der Runde und dem Bildschirm. Fundorte setzt `karte/fundplaetze.luau`, neue Räume nutzen dieselben Tags `DosenPlatz` und `BatteriePlatz`.
- `tests/attrappe.luau` baut eine kleine Roblox-Welt nach. Damit laufen Server- und Bildschirm-Code im Test, zum Beispiel 25 Spielminuten in `tests/ganzerunde.luau`. Physik, echte Wände, Aussehen und Klang prüft sie nicht.
- In `src/shared/Level/Fabrik.luau` stehen Tempo, Zeiten und Aufgaben. Der Server verwaltet Funde, Spinde, Monster und Rettungen. Die Anzeige und das Licht liegen in `src/client/`. Die Monsterbewegungen und der Fang kommen aus `src/client/Monster/` und `src/shared/MonsterPosen.luau`. Der Platzhalter nutzt dieselben sechs Gelenknamen wie das vorgesehene Modell.
- Fallgitter und Dampfventile stehen in `karte/flucht.luau` (241 Teile), die Regeln in `src/server/Flucht.luau`. `tests/flucht.luau` prüft, dass Spieler immer durchkommen und Alan nie feststeckt.
- Der alte Flügel und der Keller stehen in `karte/anbau.luau`, das fertige Museum in `karte/museum.luau`, die Bauhelfer in `karte/anbauwerkzeug.luau`. Grundriss und Marken für spätere Features: `anbau-plan.md`. `tests/anbau.luau` prüft Wege über alle Stockwerke, Löcher in der Hülle, Sackgassen und dass Alan nicht in die Lüftungen passt.
- 30 Spinde, davon sechs in der Umkleide und 16 im Anbau. Das Monster startet in der Kesselhalle. Im Lager und im Formenraum ist je eine Spur mit dem Tag `Blut` markiert.

## Tonquellen

Für Schritte, Puls, Spind, Luftzug, Band, Schalter, Sicherungen, Guss, Schlüssel, Tor und Fang verwendet das Spiel sechs mit Roblox ausgelieferte Effekte in verschiedenen Geschwindigkeiten. Die Dateinamen stehen in `src/client/Ton.luau`. Das Paket `content-sounds.zip` des Windows-Clients `version-dad5a61e875c45b3` wurde mit dem Paketverzeichnis abgeglichen. Alle sechs Dateien ließen sich mit FFmpeg dekodieren. Für die Welle wird der vorhandene Tropfenton lauter. Der Geist nutzt eine höhere Variante des vorhandenen Kicherns. Beide kommen aus dem Tonpaket in `toene/`.

Die übrigen Geräusche stehen in `toene/README.md`, die Figur in `modelle/README.md`.

Änderungen nur in Studio werden beim nächsten Bau aus dem Quellcode überschrieben. Bewahre deine Studio-Fassung separat auf.
