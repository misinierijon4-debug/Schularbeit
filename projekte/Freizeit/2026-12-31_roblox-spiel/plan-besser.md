# Nachtschicht in der Schokoladenfabrik · Werk 13

[Deutsch](#deutsch) · [Français](#français) · [Bauauftrag](#bauauftrag) · [Mission](#mission) · [Quellen / Sources](#quellen--sources)

## Deutsch

**Den besten Moment sollen beide erzählen können.** Du bist schon eine Statue. Dein Freund hört unter der Schokolade eine Uhr. Du klopfst von innen. Er kommt bis zur Hälfte, muss vor Alan fliehen und kehrt zurück. Beim zweiten Versuch brecht ihr die Hülle gemeinsam auf. Die Uhr kommt aus dem vierten Zettel in der Packhalle. Neu wäre, dass du mithelfen kannst.

**Zuerst testen, ob ihr das Ende erreicht.** Ein früher gemeinsamer Fund, die Rettung und das letzte Tor haben Vorrang. Den Aufzug, die Dunkelheit, das Luftanhalten und den Blick zurück auf den Sockel würde ich behalten.

### Was ich geprüft habe

- Grundlage ist [erijon/eloquent-planck-vxrxfa · 1e6aa56](https://github.com/misinierijon4-debug/schularbeit/commit/1e6aa5625e491fd733d851d8bbf8e854fdcb5677), per Git geholt. Gelesen habe ich beide CLAUDE.md, [README](README.md), [Geschichte](geschichte.md), [DOORS-Notizen](inspiration-doors.md), [Features](plan-features.md), [Gefahren](plan-neue-gefahren.md), [Lobby und Duo](plan-lobby-und-duo.md) sowie den Ablauf auf Server und Handy. Wo ältere Pläne abweichen, gilt für die Analyse der Code.
- **Parallelzweig offen.** Mehrere Versuche mit `git fetch`, die Liste der entfernten Zweige und die GitHub-Suche ergaben am 31.12.2026 keinen abrufbaren Zweig `erijon/nachtschicht-flucht`. Ob er schon lokal existiert, ist unbekannt. Laut Auftrag sind Sprint, Alans Tempo, zusätzliche Fluchtwege, Herzklopfen, Warnring mit Pfeil, Taschenlampe und drei Leben dort in Arbeit. Diese sieben Punkte bleiben ausgeklammert. Vor dem Bau besonders Rettung und Finale erneut abgleichen.
- Ihr habt flüssiges Spielen, den funktionierenden Aufzug und frühe Niederlagen gemeldet. Die folgenden Runden sind **Gedankenspiele**. Kein Test in Studio, auf einem Handy oder einem Roblox-Server. Die installierte Version, echte Wegezeiten, Lesbarkeit, Klang und Leistung kann ich nicht bestätigen. Alle neuen Zeiten sind Testwerte.

### Die fünf größten Schwächen

**1 · Der erste Erfolg ist Glückssache.** Die erste Lampe startet für alle eine Frist von 6 Sekunden. Eine Sicherung weckt Alan sofort und meldet gleich ihren Ort. Ohne beides wacht er nach 45 Sekunden auf. Wer die Lampe zuerst nimmt, bestimmt auch das Tempo des Nachzüglers. [Runde 487–527, 620–637](src/server/Runde.luau#L487) · [Fabrik 69–71](src/shared/Level/Fabrik.luau#L69)

In der gespeicherten [Spieldatei](spiel.rbxlx) zähle ich 13 normale Plätze, davon 2 im Eingang. Solo gibt es drei zufällige plus die optionale Kammer. Im Duo ersetzt die Kammer den vierten Zufallsplatz. Für beide bleiben drei freie Ziehungen. Die Chance auf **keinen** Fund im Eingang beträgt also 11/13 × 10/12 × 9/11 = **57,7 %**. Das ist eine Rechnung für diese Karte, keine gemessene Sterberate. [Plätze im Eingang](karte/bauen.luau#L255)

**2 · Der spannendste Fehler macht einen Zuschauer aus dir.** Eine Statue kann schon leise rufen. Die Rettung selbst macht allein der andere. Abstand über 6 Studs (Roblox-Längeneinheiten), unterbrochene Sicht oder ein Wechsel des Helfers setzen den Stand zurück. Nach 5,9 von 6 Sekunden ist also alles weg. Im Ausgangsstand verlieren zwei Statuen zusammen. [Runde 303–325, 574–593](src/server/Runde.luau#L574) · [Rufe 38–55](src/server/Rufe.luau#L38) · [Test des stummen Hilferufs](tests/rufe.luau#L55)

**3 · Das Handy verlangt Lesen, wenn man schauen muss.** Bis zu drei Zutaten mit Ortsangaben stehen in einer Zeile. Bei der kleinsten vorgesehenen Breite der Aufgabenleiste bleiben 300 × 0,72 = 216 Bildpunkte für das Ziel, die Schrift kann auf Größe 9 sinken. Der Hinweis auf die Rufgeste erscheint beim ersten Lampenfund nur fünf Sekunden lang. Am Tresor schließt sich die Rufauswahl nach jedem Bild. Vier Bilder kosten so acht Berührungen beim Sender. Schon ein anderer Ruf kann den Vorrat von vier verbrauchen. [Aufgabe](src/server/Runde.luau#L100) · [Anzeige 72–98](src/client/Anzeige.luau#L72) · [Rufauswahl](src/client/Rufe.luau#L62) · [Vorrat](src/server/Rufe.luau#L14)

**4 · Gerade das eingespielte Duo hat am Schluss zu wenig Zeit.** Schon beim Kühlen bewacht Alan die Gegend der Presse. Ab dem Schlüssel laufen Wand, Rohr und Kisten nacheinander mit je 1,8 Sekunden Warnzeit, unabhängig vom Fortschritt des Läufers. Am Tor beginnt die Betäubung beim Aufschließen. Selbst ohne Anlaufzeit brauchen zwei Hände an zwei Kurbeln 7/2 = **3,5 Sekunden bei 3 Sekunden Ruhe**. Solo sind es 3,2 bei 4,5. Das ist ein Risiko, kein garantierter Fang. Gut ist, dass die Kurbel ihren Stand behält. [Monster 159–160, 364–369](src/server/Monster.luau#L159) · [Finale](src/server/Finale.luau#L167) · [Kurbeln](src/server/Kurbeln.luau#L39) · [Werte](src/shared/Level/Fabrik.luau#L167)

**5 · Die zweite Nacht ändert Orte stärker als Entscheidungen.** Zugeloste Sperren, Licht, Fundorte, Bildcode und Gefahren sorgen bereits für Abwechslung. Die Reihenfolge bleibt gleich. Nach einer Niederlage warten zwei Auswahlknöpfe. Es gibt Fangtipps, aber kaum etwas, das an eure gemeinsame Aktion erinnert. Die acht Zettel zählen im laufenden Server über Runden hinweg. Bei einem neuen Server fehlt dieser Stand. Das zweite Ende tauscht den letzten Satz aus. [Ablauf](src/server/Ablauf.luau) · [Sperren](src/shared/Wege.luau#L99) · [Nachrunde](src/client/Nachrunde.luau#L45) · [Zettel](src/server/Zettel.luau) · [Schluss](src/client/Film/init.luau#L548)

### Drei Runden, Minute für Minute

Beispielverläufe ab Hof, mit langem Film und angenommener kurzer Verbindung. Ein Minutenfeld ist ein möglicher Ablauf. **★** würde ich schützen. **!** markiert ein Risiko. Zufallsereignisse sind Beispiele. Die Handy-Runde spielt eine neue französischsprachige Person mit einem erfahrenen Partner.

| Minute | Allein | Zu zweit | Neu am Handy |
|---|---|---|---|
| 0–1 | Sprache, Aufzug, 30 s warten. ! Viel Vorlauf. | Gemeinsam einsteigen, 10 s. ★ Der Schatten am Fenster kann schon weg sein. | Französisch wählen, dem Partner folgen. Die Gruppe wartet im Film auch nach eigenem Überspringen. |
| 1–2 | ★ Der leere Sockel. Lampe nehmen, beim Suchen wacht Alan auf. | A nimmt Licht, B liest noch. ! Beide teilen den Start. | Ich suche die Lampe. Die Aufgabe kann schon zu Sicherungen gewechselt sein. |
| 2–3 | Im Stromraum ist der Kasten leer. ! Wo anfangen, wenn hier nichts liegt? | A findet etwas, B kann es einsetzen. ★ Der Vorrat gehört beiden. | Ich tippe den Spind an, solange Alan mich sieht. Er zieht mich raus. ! Hier kann der Versuch schon kippen. |
| 3–4 | Hinter einer Ecke verschwinden, im Spind Luft anhalten. ★ Nur 1,3 s zum Reagieren. | ★ Eine Person hält die Kette, die andere geht durch und legt den Hebel um. | Mein Partner läuft zur Statue, muss weg. ! Wird auch er gefangen, folgen Niederlage und neue Runde. |
| 4–5 | Dritte Sicherung zum Kasten. Die Kammer durfte ich auslassen. | Vier Sicherungen einsetzen. Jeder Einsatz kann Alan anlocken. | Für den restlichen Weg angenommen, dass die Rettung gelingt. Ich folge dem Team zum Kasten. |
| 5–6 | Drei Zutaten, bis zu sechs Räume. ! Wieder dieselben Gänge absuchen. | Eine Zutat nur im Tresor. Wir teilen uns auf Labor und Büro auf. | Ich versuche, die französische Liste beim Laufen zu lesen. ! Die Tafel erklärt sich mir erst am Tresor. |
| 6–7 | ★ Gluckern, in den Spind. Im Anbau wäre ich vor der Welle sicher. | ★ Bilder rufen, Räder drehen. Fehler sperrt fünf Sekunden und kann Alan anlocken. | Ich schicke ein Bild. ! Das Menü geht zu. Bei langer Pause beginnt die Reihe neu. |
| 7–8 | Milch suchen, Batterie wechseln. Ein Zettel im Keller erklärt die Anzeige. | Zwei suchen parallel. ! Bei einem Fang am anderen Ende wird der Weg lang. | Ein Kichern hinter mir. ★ Umdrehen und eine Sekunde anleuchten. Wenn ich es verpasse, acht Sekunden Lichtausfall. |
| 8–9 | Eine Zutat fehlt noch. Den Tresor kann ich auslassen. | Zurück zum Kessel, Zutaten oben einfüllen. ★ Schon auf die Presse aufteilen? | Ich gehe unten an den Kessel. ! Erst oben auf dem Steg klappt es. |
| 9–10 | Guss starten. 25 s zum Wechsel an die Presse. ! Alan kann dort bereits warten. | ★ Schlüssel nehmen, Alarm. B ist voraus, A sieht die Hindernisse eventuell zu spät. | Ich gehe mit zur Presse. ! Wenn der andere den Schlüssel nimmt, beginnt die Jagd für alle. |
| 10–11 | Pfeilen folgen, aufschließen, kurbeln, raus. ★ Auf dem Rückweg erkenne ich den Eingang. | Beide greifen je eine Kurbel. ! Schon ein später Griff kostet Luft. Die erste freie Person draußen gewinnt für alle. | Ich stehe an derselben Kurbel wie mein Partner. ! Lösen, zweite nehmen, bei Gefahr losrennen. |
| 11–12 | ★ Regen, Sockel, Spuren. Mit allen Zetteln anderer letzter Satz. | ★ Wir haben Alan selbst herausgelassen. Danach sofort wieder gemeinsam starten. | Bei Erfolg sehe ich das Ende auch auf Französisch. Sonst Fangtipp und erneuter Versuch. |

**Feste Zeitpunkte im Code.** [Aufzüge](src/shared/Portalregeln.luau) für 1/2/3/4 mit 30/10/10/5 s, [Ankunft](src/server/Reisedaten.luau) bis 25 s bei fehlenden Personen, [Filme](src/shared/Drehbuch.luau) mit 57/4,6/9 s für lang/kurz/Schluss. Der kurze Film gilt bei Wiederholung in derselben Sitzung. [Nachrunde](src/server/Nachrunde.luau) startet die 22 s schon beim Ende der Runde, eine ausstehende Rückreise kann bis zu 8 s hinzufügen. Das Schlussbild verbraucht einen Teil der Wahlzeit.

[Regie](src/server/Regie.luau#L117) erlaubt den Geist frühestens rund 60 s ab der Stromsuche, die erste Wellenwarnung ab 45 s nach dem Strom. Danach beträgt der Wellenabstand laut [Konfiguration](src/shared/Level/Fabrik.luau#L7) 150–240 s, ab Warnbeginn geplant und eventuell weiter verschoben. Der alte Gefahrenplan nennt 90–150 s. [Regisseur](src/server/Regisseur.luau) und [Ereignisse](src/server/Ereignisse.luau) setzen zusätzliche Pausen. Die 25 s zwischen Ereignissen schützen nicht vor einer normalen Begegnung mit Alan.

### Zehn Ideen nach erwartetem Spielspaß

Meine Reihenfolge gewichtet gemeinsame Entscheidungen, den ersten Sieg und einen Grund für die nächste Runde. Aufwand ist relativ. Klein betrifft vor allem Text oder Anzeige, mittel mehrere zusammenhängende Regeln, groß mehrere Systeme oder dauerhaftes Speichern. Die Q-Nummern führen zum Quellenverzeichnis unten.

#### 1 · Die Uhr unter der Schokolade — mittel, Paket 1

**Erlebnis.** Als Statue tippst du einmal auf die bestehende Aktionsfläche. Ein dumpfer Schlag, ein Riss und der echte Hilferuf verraten Freunden deinen Ort. Dein Klopfen sichert einmalig die ersten zwei Sekunden der Rettung. Bei drei von sechs Sekunden bleibt der halbe Fortschritt erhalten, auch wenn der Helfer flieht. Der letzte Schritt braucht immer jemanden vor Ort. Ihr könnt selbst entscheiden, wann ihr den zweiten Versuch wagt.

**Solo** zeigt der Riss beim automatischen Befreien mit Restleben den Fangtipp. Kein Pflichtgriff, kein zusätzliches Leben. **Duo** kann nach dem Klopfen schon eine Sekunde Nähe die Hälfte sichern. Zu dritt oder viert zählt nur ein Helfer gleichzeitig. **Risiko** ist eine Rettung durch Dauertippen. Ein Bonus pro Fang, nie durch Wände. Hilfe ist auch neben einer Bildtafel möglich, wo das Rufmenü sonst auf Zeichen wechselt. Idee aus Q5 und Q6, die Uhr aus [Zettel 4](src/shared/Zettel.luau).

#### 2 · Die erste Sicherung antwortet — mittel, Paket 1

**Erlebnis.** Am Empfang liegt sicher eine gelbe Sicherung. Beim Aufnehmen klackt es, aus der Tiefe antwortet ein zweites Klacken. Ein kurzer Text verrät, dass Lärm Alan anlockt. Die Gruppe hat etwas geschafft und weiß, was das Geräusch bedeutet. Der zweite Fund, der erste Einsatz oder spätestens 45 s nach Spielbeginn bringen Alan ins Spiel. Bis dahin weckt auch die Lampe niemanden.

**Solo** lernst du die Form des Gegenstands. **Duo** kann sofort einer zum Kasten gehen, während der andere sucht. Wer noch kein Licht hat, sieht weiter den Lampenauftrag. **Risiko** ist ein auswendig gelernter Weg. Zwischen den zwei Eingangsplätzen wechseln, alle weiteren normalen Plätze außerhalb des Eingangs mischen. Kein neuer Raum. Q1 und Q4.

#### 3 · Eine Aufgabe, die zu mir passt — mittel, Paket 1

**Erlebnis.** Der Kopf der vorhandenen Anzeige zählt die Funde. Darunter steht ein kurzer nächster Schritt. Nach 35 ruhigen Sekunden ohne Fund oder Einsatz erscheint für fünf Sekunden ein echter Raumhinweis, keine genaue Position. Wer sich verirrt, kann selbst weiterforschen. Bei Gefahr, Rettung oder einem offenen Rätsel wartet der Tipp.

**Solo** eine offene Zutat mit Raum, der Tresor bleibt freiwillig. **Duo** sieht bei der letzten Kammersicherung je nach Rolle Kette oder Hebel. Für den Tresor ist der Weg Labor → Büro schon beim Stromwechsel klar. Für 3–4 gilt dieselbe Nähe-Regel, keine festen Berufe. **Risiko** sind sich widersprechende Ziele. Nur offene Funde nennen, sofort nach Fund neu prüfen, nie auf eine gesperrte Tür zeigen. Q4 und Q6.

#### 4 · Die letzte Kurbel — mittel, Paket 1

**Erlebnis.** Beim Aufschließen kreischt das Tor wie bisher. Wer rechtzeitig beide Räder greift, soll das Tor in einem Zug schaffen. Als erste Testwerte für Alans bestehende Pause schlage ich 4,5 / 5,5 / 6,5 / 7 s ab Aufschließen vor. Das gibt zwei gleichzeitig Kurbelnden bei 2–4 Spielern rechnerisch zwei Sekunden zum Greifen. Das jeweils freie Rad bekommt einen kurzen hellen Rand. Kein weiterer Knopf. Losrennen bleibt möglich.

**Solo** bleibt der Wert unverändert. **Duo** kann gemeinsam durchziehen oder den Stand retten und ausweichen. Bei 3–4 können andere ablösen. Bei nur einer freien Person im Team gilt für den verbleibenden Hub höchstens die Solo-Drehzeit pro vollem Hub. **Risiko** ist ein geschenkter Sieg. Nur einmal betäuben, keine Verlängerung beim Wechsel, Druck vor dem Tor und nach dem Öffnen behalten. Q5.

#### 5 · Eine Besonderheit pro Nacht — mittel, Paket 2

**Erlebnis.** In der ersten Runde gilt die normale Regel. Danach verrät die Aufgabenzeile kurz genau eine Änderung. Drei Karten abwechseln, im selben Server keine direkte Wiederholung.

- **Echo im Blech** lässt eine Dose beim ersten Aufprall und drei Sekunden später am selben Ort klingen. Erst locken, dann an der Stelle vorbeischleichen.
- **Expressguss** macht den Schlüssel nach 12 statt 25 s verfügbar. Wer will, wartet schon an der Presse. Der Spieler entscheidet weiterhin, wann er ihn nimmt.
- **Offene Lieferung** legt die Tresorzutat zusätzlich an ihren normalen Ort. Solo, wo das schon gilt, verrät ein Lieferschein den genauen Raum einer Zutat. Auch Gruppen erhalten diesen Hinweis. Nehmt ihr den Umweg oder löst ihr den Code?

**Solo** verändert sich der Suchweg. **Duo** tauscht die Rollen. **Risiko** ist Chaos durch weitere Gefahren. Nur bestehende Gegenstände und Zeiten ändern, kein Zusatzangriff. Der zweite Dosenklang darf keine Jagd umlenken oder später nachgeholt werden. Q7.

#### 6 · Vier Bilder in einem Zug — mittel, Paket 2

**Erlebnis.** Am Laborbrett bleibt die Bildauswahl nach dem Öffnen für vier Eingaben offen. Jedes bestätigte Zeichen füllt eine Position. Der Partner stellt weiter selbst die Räder ein. Beim Öffnen erscheint auch am Brett kurz das offene Schloss. Die bestehende Merkhilfe am Tresor bleibt.

**Solo** darf die selbst gesehene Reihe am Tresor 45 s als Gedächtnisstütze erscheinen. Die normale Zutat bleibt verfügbar. **Duo** braucht für vier Zeichen fünf statt acht Berührungen beim Sender. **Risiko** sind vermischte Rufe von drei Spielern. Die vier Eingaben als eine bestätigte Reihe vom Brett übertragen. Der Server prüft Nähe, Sicht, Runde und vier gültige Zeichen. Kein Verbrauch der normalen Hilferufe. Eine zweite Reihe ersetzt nur eine vollständige erste. Ablehnung anzeigen, keine Folgen mischen. Beim Entfernen, bei Gefahr und bei Rundenwechsel schließen. [Heute bereits 12 s Reihenpause und 45 s Anzeige](src/client/Tresor.luau#L11). Q4 und Q6.

#### 7 · Alan gibt eine falsche Antwort — mittel, Paket 3

**Erlebnis.** Erst nachdem ein echter Ruf gezeigt wurde, kommt einmal aus einem Rohr dieselbe kurze Wendung zurück. Zwei Schalterklicks, ein abgebrochener Untertitel, ein tropfendes Rohrsymbol. Der echte Ruf behält immer Absender und echten Positionspfeil. Das Echo hat beides nie. Wer misstrauisch stehen bleibt, bemerkt die Falle. Beim ersten Mal verrät ein Kichern die Täuschung.

**Solo** wiederholt das Rohr einen bereits gelesenen Satz aus der Stellenanzeige. **Duo** vergleicht die Zeichen, auch ohne Ton. **Risiko** ist kaputtes Vertrauen. Nur eine vorgegebene Rufnummer für „Komm her!“ verwenden, niemals Hilfe, Codes oder Warnungen. Kein Mikrofon, kein Namensimitat, keine Aufzeichnung. Ersetzt einen Vorboten, kein Schaden, kein Alarm, kein Versetzen. Nur bei freier Regie nach dem Strom. Q2.

#### 8 · Der Schichtzettel — klein, Paket 2

**Erlebnis.** Nach Schlussbild oder Fang steht eine einzige wahre, leicht freche Zeile im Wahlfenster. Bei mindestens drei bestätigten Würfen etwa „3 Dosen. Wer räumt das auf?“ Eine gemeinsame Rettung hat Vorrang. Ohne passendes Ereignis den weitesten erreichten Abschnitt nennen. So kann auch eine verlorene Nacht einen guten Schluss haben.

**Solo** siehst du deinen Fortschritt. **Duo** erinnert sich an die Rettung. **Risiko** sind Bloßstellen und Wartezeit. Teamwerte, keine Namen, kein Video, keine Rangliste, keine Extra-Sekunden. Bei kleinen Geräten die Unterzeile ersetzen. Q8.

#### 9 · Die Spieluhr am Kessel — mittel, Paket 3

**Erlebnis.** Nach dem Guss lässt sich einmal ein vorhandenes Bedienelement am Kessel aufziehen. Nach fünf Sekunden klappert das Werk dort, während ihr schon Richtung Presse schleicht. Eine Dose wirkt sofort, die Uhr belohnt Planung. Das passt zu Alans Vergangenheit.

**Solo** entscheide ich, ob ich den Umweg am Kessel riskiere. **Duo** kann einer aufziehen, während der andere wartet. **Risiko** ist ein Pflichttrick. Nur locken, wenn Alan ungebunden ist, niemals aus einer Jagd holen. Keine gespeicherte Ablenkung nach einer Jagd. Ohne verfügbares geeignetes Geräusch beim vorhandenen Schalterklang bleiben. Keine neue Musik. Q6.

#### 10 · Ottos Heft und eine freiwillige Herausforderung — groß, Paket 3

**Erlebnis.** Eigene gelesene Zettel bleiben für später erhalten. In der Lobby kann man sie am vorhandenen Aushang nachlesen. Nach dem ersten Sieg erscheint ein Stempel, bei acht persönlichen Funden eine zusätzliche Zeile von Otto. Das gemeinsame Schlussbild bleibt an die acht Zettel der aktuellen Serversitzung gebunden. Niemand verrät Neuen automatisch die Auflösung.

**Solo** nach einem Sieg im Wahlfenster freiwillig eine Schicht ohne Raumtipps mit ursprünglicher Kurbelpause wählen. **Duo bis vier** nur bei einstimmiger Wahl aller Mitspielenden, sonst normale Nacht. Keine neuen Dauerknöpfe. **Risiko** sind Datenverlust und geteilte Gruppen. Nur Zettelnummern und Sieg dauerhaft sichern, bei Fehlern weiter lokal in der Sitzung spielen, unbekannte Daten nie mit leerem Stand überschreiben. Speichern zuletzt separat prüfen. Q3 und Q7.

### Drei Pakete mit Spielprobe

**Paket 1 · Gemeinsam bis zum Tor** umfasst 1, 2, 3 und 4. Zuerst die Ankunft und den ersten Fund bauen, dann die Rettung, die kurzen Hinweise und das Tor. Alles auf der bestehenden Karte. Den Rest erst nach eurem Test angehen.

- **Probe auf zwei Handys.** Drei Versuche, einmal ohne Ton, ohne Zurufen außerhalb des Spiels, Deutsch und Französisch gemischt. Tauscht Lampenstart und Kette. Stoppt ab dem Moment, in dem ihr laufen könnt. Notiert je Versuch nur die Minute des ersten Funds, Strom an, erste Rettung, Presse, Tor, Erfolg und den ersten unklaren Moment.
- **Ziel für diesen kleinen Test.** In mindestens zwei Versuchen findet ihr innerhalb einer Minute die erste Sicherung und schaltet danach den Strom ein. Mindestens einmal das Ende sehen. Im Duo absichtlich bei halber Rettung weggehen und wiederkommen. Solo einmal mit optionaler Kammer und einmal ohne testen. Bei 3–4 Spielern Ausstieg eines Helfers und zwei besetzte Kurbeln prüfen. Fehlende Geräte als offen markieren.
- **Falls es scheitert.** Vor dem Strom zuerst Fundhinweis und Lärmquelle überprüfen. Bei der Rettung Sicht und Halbzeitmarke prüfen. An der Presse prüfen, ob der erste Läufer die Hindernisse überhaupt sieht. Am Tor Zeit zwischen Aufschließen und zweitem Griff messen. Immer nur eine Regel ändern und dieselbe Stelle nachspielen. Keine beliebigen neuen Gefahren als Ausgleich.

**Paket 2 · Eine andere Geschichte pro Runde** umfasst 5, 6 und 8. Drei Besonderheiten, Bildfolge und Rückblick bauen. Zum Test jede Besonderheit gezielt einzeln auslösen. Eine Person verlässt nach dem Strom das Spiel. Der Rest muss die Bilder selbst lesen und den Tresor bedienen können. Beim Doppelangebot darf jede Zutat nur einmal zählen. Zwei Sender gleichzeitig, eine unterbrochene Bildfolge und Neustart testen. Bestehen heißt, dass ihr bei zwei Varianten bewusst anders spielt und der Rückblick exakt zur Runde passt. Wenn die Regel nur gelesen wird, streichen.

**Paket 3 · Alan lernt eure Gewohnheiten** umfasst 7, 9 und 10. Erst Echo und Spieluhr getrennt prüfen, dann Heft und freiwillige Schwierigkeit. Auf beiden Sprachen mit Ton aus einen echten und einen falschen Ruf unterscheiden. Die Uhr während einer Jagd aufziehen, sie darf die Jagd weder abbrechen noch später ein altes Ziel auslösen. Eine Gegenstimme hält die Gruppe im normalen Spiel. Nach Serverwechsel eigene Zettel prüfen, bei fehlendem Speicherzugriff weiterspielen. Keine echte Speicherprüfung ohne geeignete freigegebene Testumgebung als erledigt melden.

**Grenzen für alle drei Pakete.** In der vorhandenen XML-Datei zähle ich unter Workspace/Fabrik 7.531 Part, 16 WedgePart, 4 SpawnLocation, zusammen **7.551**. Die getrennte Lobby hat 893, die Filmkulisse 951. [Lobby](src/server/Lobby.luau#L33) und [Spiel](src/server/init.server.luau#L14) entfernen jeweils die andere Karte. [Der bisherige Test](tests/positionen.luau#L71) fordert unter 9.000 für die statische Fabrik und höchstens 4.000 im Anbau. **Die Differenz ist kein freies Baubudget.** [Ausstattung](src/server/Ausstattung.luau), Funde, Effekte und Finale verändern die Zahl. Keine neuen Kartenteile einplanen. Die gesamte gleichzeitig aktive Karte vor und nach dem Modelltausch, bei vier Personen, Welle und Finale samt zeitweiligen Teilen zählen. Grenzen auch während Übergängen kontrollieren. Auf demselben schwächeren Handy dieselbe Strecke vor und nach jeder Änderung vergleichen.

**Was ich weglassen würde.** Energieriegel doppeln die Ausdauer und konkurrieren mit Dose und Lampe um den Daumen. Erst die Spieluhr ausprobieren. Kein zusätzliches Monster, kein erzwungener Stromausfall, kein klebriger Boden, keine Pflicht zum gleichzeitigen Drücken. Keine drei schweren Stufen, kein ruhiger Modus, kein Speichern mitten in der Jagd, keine Kaufangebote, Kistenlotterien, Videos oder Noten für einzelne Spieler. Das bestehende Ende mit den Fußspuren bleibt vor jedem Witz stehen.

### Bauauftrag

Der folgende Text ist zum Kopieren für einen späteren Auftrag gedacht.

```text
Arbeite in misinierijon4-debug/schularbeit unter
projekte/Freizeit/2026-12-31_roblox-spiel/.
Baue nur Paket 1 aus plan-besser.md auf einem neuen Zweig.
Hole mit git fetch zuerst erijon/eloquent-planck-vxrxfa. Lies AGENTS.md,
beide CLAUDE.md, README.md und plan-besser.md vom Plan-Zweig
erijon/nachtschicht-plan-besser, falls es noch nicht im Zielzweig liegt.
Vergleiche erijon/nachtschicht-flucht, falls erreichbar. Bewahre seine
Arbeit. Keine zweite Umsetzung und kein eigenmächtiges Zusammenführen.
Prüfe zuerst, ob die vier Probleme im aktuellen Code noch bestehen.

1. Der erste Fund. Erhalte 3/4/5/6 benötigte Sicherungen und die
Kammerregel. Reserviere genau einen vorhandenen Platz im Eingang.
Wähle den Rest ohne Wiederholung außerhalb des Eingangs. Fehlen
Marken in einer Testkarte, bleibe mit vorhandenen Plätzen spielbar.
Beim ersten Fund leise mit einem vorhandenen Schalterklang antworten,
kein Monster.laerm vor dem Wecken. Lampe allein weckt nicht.
Alan startet genau einmal beim zweiten Fund, ersten erfolgreichen
Einsetzen oder nach 45 s ab begin(), je nachdem was zuerst eintritt.
Kein Bonus für spätere Funde nach Fristablauf. Achte auf Ablauf.aktion:
Finden wechselt schon zu Strom, wake() verlangt bisher Ankommen.
Entkopple Phase und erstmaliges Wecken. Prüfe auch den Zustand ohne
Monster, Wellenrückkehr, Rundenwechsel und gleichzeitig ausgelöste Funde.
Alte Timer dürfen keine neue Runde wecken.

2. Die Uhr. Nur als rettbare Statue einmal „Klopfen“ anbieten.
Nutze den Platz von Benutzen, auch neben Tresor und Tafel. Der Server
prüft Runde, Fang, Statue, freie Mitspieler und Einmaligkeit. Ein
echter, leiser Hilferuf plus sichtbarer Riss. Der Bonus erhöht den
Rettungsstand auf mindestens 2 s, addiert sich nicht. Ab 3 s wird
die Hälfte gesichert. Bei Unterbrechung bleibt die Hälfte ab 3 s,
sonst 2 s nur mit Klopfen, sonst 0 s. Bei nahtlosem Helferwechsel läuft die Zeit weiter.
Nur ein gültiger Helfer zur Zeit, Nähe und Sicht wie bisher.
Nur er vollendet 6 s. Rücksetzen bei Befreiung, neuem Fang und Neustart.
Solo nur Riss und vorhandener Tipp bei automatischer Rückkehr.
Bestehende Leben, Ausscheiden und Wechsel auf Solo respektieren.

3. Ein kurzes Ziel pro Person im vorhandenen Feld. Wer am Anfang
noch keine Lampe hat, sieht zuerst den Empfang. Danach Fortschritt
im Kopf, ein Ziel darunter. Kette, Hebel, Labor und Büro passend zum
Stand zeigen. Nach 35 ruhigen Sekunden ohne Fortschritt für 5 s
den Raum eines noch offenen Funds nennen, nur einmal pro Stillstand.
Kein Auftrag verdeckt Warnungen, Rettung oder Rätsel. Kein Ziel
durch die Wand. Zeige beim ersten Fund die Lärmregel.
Alle sichtbaren Texte in src/shared/Sprache.luau, nur gewählte Sprache.
Nutze die Textpaare unter „Spieltexte“. Prüfe auch die Zahlenvarianten.

4. Tor. Testwerte in src/shared/Level/Fabrik.luau bündeln.
Betäubung 4,5/5,5/6,5/7 s ab Aufschließen, einmalig. Freie Räder
kurz umranden. Nur eine freie Person übrig? Höchstens 3,2 s pro
vollem Hub, bisherigen Anteil bewahren. Versteckte Mitspieler nicht
als gefangen zählen. Bei Wechsel nur die Rate ändern. Nie doppelt
öffnen. Die erste freie Person draußen gewinnt weiterhin für alle.

Handy, zwei Daumen, 1–4, dunkel, Ich-Perspektive im Spiel, kein
Dauerknopf, kein neuer Raum, höchstens 9.000 Teile auf der gesamten
aktiven Karte. Blut nur als Spuren, keine Spielerverletzung, Käufe,
Zufallskisten, Kinderfotos oder echten Kindernamen. Keinerlei Upload.

Schreibe gezielte Tests. Decke 1–4 Personen, alle Weckauslöser,
Abbruch bei 2,9/3,1 s, doppeltes Klopfen, Helferwechsel, Ausstieg,
Neustart, beide Sprachen, Torzeiten und Fortschritt ab. Prüfe Ablauf,
Gruppe, ganzerunde, rufe, kurbeln, sprache, bildschirm und
duobildschirm. Führe ./pruefen.sh in einer lokalen Arbeitskopie aus,
wenn die Werkzeuge vorhanden sind. Es baut spiel.rbxlx neu.
Keine generierte Spieldatei oder fremden Änderungen mit aufnehmen.
Berichte getestete und offene Punkte getrennt. Gib eine kurze
Handy-Testliste. Nur Entwurfs-PR gegen erijon/eloquent-planck-vxrxfa,
kein Merge, kein veroeffentlichen.sh, kein Roblox-Upload.
```

### Spieltexte

Beispiele für die vorhandenen Flächen, je Gerät nur eine Spalte. Les exemples utilisent les zones existantes. Une seule langue par appareil.

| Deutsch | Français |
|---|---|
| Nimm eine Taschenlampe am Empfang | Prends une lampe à l'accueil |
| Gelbe Sicherung am Empfang | Fusible jaune à l’accueil |
| Lärm lockt Alan an. | Le bruit attire Alan. |
| Sicherungen 1/4 | Fusibles 1/4 |
| Such in der Umkleide. | Cherche au vestiaire. |
| Zum Kasten im Stromraum | Au boîtier de la salle électrique |
| Zieh an der Kette. | Tire sur la chaîne. |
| Geh durch und zieh den Hebel. | Passe et tire le levier. |
| Bilder im Labor → Tresor im Büro | Images au labo → coffre au bureau |
| Klopfen | Frapper |
| Schon halb frei! | La moitié est faite ! |
| Bleib bei der Statue. | Reste près de la statue. |
| Nimm das freie Rad! | Prends la manivelle libre ! |
| Echo im Blech · Dosen klingen zweimal. | Écho métallique · Les boîtes résonnent deux fois. |
| Expressguss · Schlüssel nach 12 s | Moulage express · Clé après 12 s |
| Offene Lieferung · Alle Zutaten auch außerhalb des Tresors | Livraison ouverte · Tout se trouve aussi hors du coffre |
| Komm her! | Viens ici ! |
| Eine Nacht. Gutes Geld. | Une nuit. Bien payé. |
| Spieluhr aufziehen | Remonter la boîte à musique |
| 3 Dosen. Wer räumt das auf? | 3 boîtes. Qui va ranger tout ça ? |
| Gemeinsam eine Statue befreit! | Ensemble, vous avez libéré une statue ! |
| Nochmal | Rejouer |
| Herausforderung | Défi |
| Ottos Heft | Le carnet d’Otto |

## Français

**Le meilleur souvenir doit appartenir aux deux joueurs.** Tu es déjà une statue. Ton ami entend une montre sous le chocolat. Tu frappes de l’intérieur. Il arrive à mi-chemin, fuit devant Alan, puis revient. Ensemble, vous brisez la coque. La montre existe dans la quatrième note, dans la salle d’emballage. Participer à sa propre libération serait nouveau.

**Priorité à la première victoire.** Gardons l’ascenseur, l’obscurité, le moment où il faut retenir son souffle et le dernier regard vers le socle.

### Ce qui a été vérifié

J’ai récupéré la branche erijon/eloquent-planck-vxrxfa au commit 1e6aa56. Les liens vers les fichiers et les lignes figurent dans la partie allemande, dans le même ordre. J’ai lu les consignes, le guide, l’histoire, les trois plans, les notes sur DOORS, les règles du serveur et l’affichage du jeu.

**Branche parallèle à vérifier.** Le 31 décembre 2026, plusieurs essais avec `git fetch`, la liste des branches distantes et la recherche GitHub n’ont pas permis de récupérer `erijon/nachtschicht-flucht`. Son existence locale est inconnue. Selon la demande, sprint, vitesse d’Alan, issues supplémentaires, battements de cœur, anneau avec flèche, lampe et trois vies y sont déjà prévus. Je les exclus. Comparer surtout le secours et la fin avant de construire.

Vous avez constaté que le jeu était fluide, que l’ascenseur fonctionnait et que vous perdiez très tôt. J’ai simulé trois parties sur le papier. Je n’ai vérifié ni la version installée, ni les trajets réels, le son, la lisibilité ou la fluidité dans Roblox, dans Studio ou sur téléphone. Toutes les nouvelles durées sont à tester.

### Les cinq principaux problèmes

1. **La première réussite dépend du hasard.** Après la première lampe, tout le groupe a six secondes. Un fusible réveille Alan immédiatement et lui signale le lieu. Sinon, il se réveille au bout de 45 s. Sur 13 emplacements ordinaires, deux sont à l’entrée. En solo et à deux, trois emplacements sont tirés au sort en dehors de la réserve obligatoire à deux et facultative en solo. La probabilité de ne rien trouver à l’entrée vaut 11/13 × 10/12 × 9/11, soit **57,7 %**. Ce calcul ne mesure pas les défaites. Voir Runde, lignes 487–527 et 620–637.
2. **Le joueur capturé attend.** La statue peut déjà appeler discrètement. Si le sauveteur change, perd le contact visuel ou s’éloigne de plus de six unités, même 5,9 secondes sur six sont perdues. Deux statues signifient la défaite à deux dans la version étudiée. Voir Runde, lignes 574–593, et Rufe côté serveur.
3. **Il faut lire au mauvais moment.** Trois ingrédients et leurs lieux peuvent tenir sur une seule ligne de 216 pixels à la largeur minimale prévue. La taille du texte peut descendre à 9. Le conseil pour appeler reste cinq secondes. Envoyer quatre images demande huit gestes. Un appel précédent peut déjà avoir entamé la réserve de quatre. Voir Anzeige, lignes 72–98, et Rufe côté joueur.
4. **Le duo a moins de marge à la fin.** Alan garde la zone de la presse dès le refroidissement. Mur, tuyau et caisses se déclenchent dans cet ordre, après des avertissements de 1,8 s, indépendamment de la position du coureur. Deux manivelles demandent au mieux 3,5 s pour 3 s de répit. En solo, 3,2 s pour 4,5 s. La progression reste acquise. Un échec est possible, pas certain. Voir Monster, Finale et Kurbeln côté serveur.
5. **Les lieux changent davantage que les choix.** Éclairage, passages, objets, code et dangers varient déjà. Les objectifs gardent le même ordre. On reçoit un conseil après une capture, puis le menu propose deux choix. Les huit notes restent sur le serveur actuel et changent la dernière phrase du film. Un autre serveur ne reprend pas cette collection. Voir Ablauf, Wege, Zettel et Nachrunde.

### Trois parties imaginées, minute par minute

Film long et connexion supposée rapide. Le troisième joueur débute en français avec un partenaire expérimenté. ★ indique un moment fort, ! une difficulté. Les événements possibles ne sont pas garantis.

| Minute | En solo | À deux | Première partie sur téléphone |
|---|---|---|---|
| 0–1 | Langue, ascenseur, 30 s. ! Départ lent. | 10 s ensemble. ★ Une ombre à la fenêtre si on regarde au bon moment. | Je choisis le français. Même si je passe le film, j’attends mon ami. |
| 1–2 | ★ Le socle vide. Lampe, puis réveil d’Alan. | A prend sa lampe, B lit encore. ! Un seul départ pour tous. | ! L’objectif peut déjà avoir changé avant que je trouve la lampe. |
| 2–3 | Le boîtier est vide. ! Où chercher les fusibles ? | ★ A trouve, B peut installer. Stock commun. | Alan me voit entrer dans le casier et me sort. ! Première capture. |
| 3–4 | ★ Tourner au coin puis retenir son souffle. 1,3 s pour réagir. | ★ L’un tire la chaîne, l’autre passe et actionne le levier. | ! Mon ami recule. S’il est pris aussi, la partie se termine ici. |
| 4–5 | Troisième fusible. Je peux éviter la réserve. | Quatre fusibles à poser. Chaque geste peut attirer Alan. | Pour imaginer la suite, supposons que je sois libéré. Je suis mon ami. |
| 5–6 | ! Trois ingrédients dans six salles possibles. | Une chose dans le coffre. On se répartit entre labo et bureau. | ! En courant, je lis mal la liste. Je comprends tard le rôle du tableau. |
| 6–7 | ★ Bruit des tuyaux, vite au casier. L’annexe est aussi à l’abri de la vague. | ★ Images et molettes. Une erreur bloque cinq secondes et peut attirer Alan. | ! Le menu se ferme après chaque image. Une longue pause efface la suite. |
| 7–8 | Chercher le lait, changer la pile. Un indice à la cave. | Recherche séparée. ! Le secours peut être loin. | ★ Un rire derrière moi. Éclairer une seconde ou perdre la lumière huit secondes. |
| 8–9 | Dernier ingrédient. Le coffre est facultatif. | ★ Verser en haut. Faut-il déjà se séparer ? | ! J’essaie en bas. Il faut monter sur la passerelle. |
| 9–10 | 25 s pour rejoindre la presse. ! Alan peut y être. | ★ Clé, alarme. Un joueur peut rater la scène du mur. | ! Mon ami prend la clé. Tout le monde est poursuivi. |
| 10–11 | ★ Je reconnais l’entrée. Déverrouiller, tourner, sortir. | ! Deux manivelles. La première personne libre dehors fait gagner le groupe. | ! Même manivelle que mon ami. Trouver l’autre, courir pour lâcher prise. |
| 11–12 | ★ Pluie, socle et traces. Autre phrase avec huit notes. | ★ C’est nous qui avons libéré Alan. Rejouer ensemble. | Fin en français si on gagne. Sinon, conseil puis nouvelle tentative. |

L’ascenseur attend 30/10/10/5 s pour 1/2/3/4 joueurs. Le serveur peut attendre 25 s un retardataire. Les films durent 57 s, 4,6 s lors d’une nouvelle manche dans la même session et 9 s à la fin. Le choix de rejouer commence côté serveur dès la fin de partie, pour 22 s, avec jusqu’à 8 s de plus pour un retour au hall. Le film final occupe une partie de ce délai.

Le fantôme peut arriver environ 60 s après le début de la recherche électrique. La vague peut être annoncée 45 s après le retour du courant. L’intervalle suivant prévu par le code est de 150 à 240 s à partir de l’avertissement, parfois plus avec les reports. L’ancien plan indiquait 90 à 150 s. Les 25 s de pause entre événements n’empêchent pas une rencontre ordinaire avec Alan.

### Dix idées classées par plaisir attendu

J’ai privilégié les décisions à deux, la première victoire et l’envie de recommencer. Effort faible pour un changement d’affichage, moyen pour plusieurs règles liées, élevé pour les systèmes de sauvegarde. Les références Q figurent à la fin.

**1 · La montre sous le chocolat — moyen, lot 1.** La statue touche une fois la zone d’action. Un coup sourd, une fissure et un véritable appel silencieux guident l’ami. Le coup garantit les deux premières secondes. À trois secondes sur six, la moitié reste acquise. Le dernier geste exige un ami sur place. En solo, fissure et conseil lors du retour automatique s’il reste une vie. À deux, chacun contribue. À plusieurs, un seul sauveteur à la fois. Pour éviter les abus, un coup par capture et aucun sauvetage à travers un mur. L’action reste disponible près du tableau. Q5, Q6 et note 4.

**2 · Le fusible qui répond — moyen, lot 1.** Un fusible jaune est garanti à l’accueil. Un déclic répond au premier objet ramassé. On apprend que le bruit attire Alan. Il arrive au deuxième fusible trouvé, à la première installation ou au bout de 45 s, selon ce qui vient en premier. En solo, on reconnaît l’objet. À deux, l’un rejoint le boîtier pendant que l’autre cherche. L’objectif de la lampe reste individuel. Pour éviter une route apprise par cœur, alterner les deux places d’entrée et tirer les autres ailleurs. Q1 et Q4.

**3 · Mon prochain geste — moyen, lot 1.** Un compteur et un seul objectif court. Après 35 s calmes sans progrès, indiquer pendant 5 s une pièce avec un objet manquant. Le plaisir de le découvrir reste intact. En solo, un ingrédient à la fois. À deux, chaîne ou levier selon la position, puis labo et bureau. À trois ou quatre, aucune fonction imposée. Éviter les fausses pistes en vérifiant les objets restants. Suspendre les conseils pendant un danger, un secours ou une énigme. Q4 et Q6.

**4 · La dernière manivelle — moyen, lot 1.** Tester 4,5/5,5/6,5/7 s de répit à l’ouverture de la serrure. À plusieurs, deux joueurs synchronisés ont alors deux secondes pour saisir les poignées. Contour lumineux bref sur les roues libres. En solo, temps inchangé. À deux, finir ensemble ou lâcher et revenir. À plusieurs, se relayer. Si une seule personne reste libre, appliquer au maximum le temps solo pour un tour complet au prorata de ce qui reste. Pour préserver la tension, un seul répit, sans prolongation. Q5.

**5 · Une particularité par nuit — moyen, lot 2.** Première partie normale, puis une seule règle annoncée, sans répétition immédiate sur le serveur. Écho métallique fait résonner la boîte une seconde fois au même endroit après trois secondes. Moulage express libère la clé après 12 s au lieu de 25, sans forcer sa prise. Livraison ouverte donne aussi à l’ingrédient du coffre un emplacement ordinaire et révèle une pièce précise à tous. En solo, le double existe déjà, l’indice change le trajet. À deux, on choisit de se séparer ou de résoudre le code. Éviter la confusion en gardant les dangers existants. Annuler tout écho pendant une poursuite. Q7.

**6 · Quatre images d’un seul élan — moyen, lot 2.** Au tableau, le menu reste ouvert pour les quatre choix. Chaque image confirmée remplit une case. À deux, cinq gestes au lieu de huit pour l’expéditeur. L’autre règle les molettes et profite toujours de l’aide visuelle. Un cadenas ouvert apparaît brièvement au tableau en cas de réussite. En solo, garder les images vues pendant 45 s, sans imposer le coffre. Pour éviter les suites mélangées, grouper les quatre signes par expéditeur et signaler les refus. Le serveur vérifie la distance, la visibilité, la manche et les quatre signes. Garder la réserve des appels ordinaires intacte. Fermer en cas de danger, départ ou nouvelle manche. Q4 et Q6.

**7 · La fausse réponse d’Alan — moyen, lot 3.** Après un véritable appel, un tuyau répète une seule fois le message prédéfini « Viens ici ! ». Deux déclics, un sous-titre coupé et un symbole de tuyau qui goutte. Seul un vrai appel porte un nom et une flèche. Le premier écho se termine par un rire. En solo, le tuyau reprend une ligne déjà lue de l’annonce. À deux, on compare les indices même sans son. Pour garder confiance, aucun appel au secours, code ou avertissement imité. Aucun micro, enregistrement, nom copié, dégât, déplacement ou alarme. Remplace un présage après le retour du courant si aucun danger n’est actif. Q2.

**8 · Le bilan de nuit — faible, lot 2.** Une phrase vraie dans le menu de fin après le film ou la capture. Priorité à une libération réussie, sinon le nombre exact de boîtes lancées dès trois lancers ou l’étape atteinte. En solo, on voit son progrès. À deux, on rit de la soirée. Aucun classement, nom, enregistrement vidéo ou délai supplémentaire. Remplacer la ligne secondaire sur petit écran. Q8.

**9 · La boîte à musique — moyen, lot 3.** Après avoir versé le mélange, remonter une seule fois le mécanisme de la cuve. Il claque cinq secondes plus tard, le temps de s’éloigner. En solo, prévoir sa sortie. À deux, l’un prépare la diversion pendant que l’autre attend à la presse. La boîte à lancer reste immédiate. Pour garder ce choix facultatif, attirer uniquement Alan disponible, jamais interrompre une poursuite ni conserver un ancien bruit. Réutiliser le déclic existant si nécessaire, sans ajouter de musique. Q6.

**10 · Le carnet d’Otto et le défi — élevé, lot 3.** Conserver les notes lues personnellement, à relire au panneau du hall. Un tampon après la première victoire et une ligne supplémentaire après huit découvertes. La dernière phrase du groupe dépend toujours des huit notes de la session. Après une victoire, le menu permet en solo de choisir une nuit sans indices de salle avec la durée de répit d’origine au portail. À plusieurs, il faut l’unanimité, sinon la partie reste normale. Pour éviter les pertes, ne sauvegarder que les numéros et la victoire. En cas d’erreur, poursuivre la session sans écraser une sauvegarde inconnue. Q3 et Q7.

### Trois lots à essayer séparément

**Lot 1 · Sortir ensemble, idées 1 à 4.** Commencer par l’arrivée et le premier fusible, puis la statue, les objectifs et le portail. Trois essais sur deux téléphones, langues différentes, sans discussion extérieure, une fois sans son. Échanger les rôles. Dès la prise de contrôle, noter la minute du premier objet, le courant, le secours, la presse, le portail, le résultat et la première hésitation. Objectif de ce petit essai, deux parties sur trois avec un objet en moins d’une minute et le courant rétabli, puis au moins une victoire sur trois. Quitter volontairement une statue à mi-chemin et revenir. En solo, tenter avec et sans la réserve. À trois ou quatre, changer de sauveteur et occuper les deux roues. Signaler les essais impossibles. En cas d’échec, isoler le premier obstacle, mesurer le retard au second volant ou vérifier la visibilité des obstacles. Modifier une seule règle avant de recommencer.

**Lot 2 · Une anecdote différente, idées 5, 6 et 8.** Forcer chaque variante séparément en test. Vérifier le départ d’un joueur après le courant, le coffre encore faisable, la prise unique d’un ingrédient doublé, deux expéditeurs, une suite interrompue et le redémarrage. Garder les variantes qui changent une décision concrète dans au moins deux cas. Le bilan doit décrire exactement la partie.

**Lot 3 · Les habitudes d’Alan, idées 7, 9 et 10.** Tester séparément le faux appel et la boîte avant d’ajouter le carnet. Distinguer les appels sans son dans les deux langues. Vérifier qu’une poursuite continue sans diversion retardée. Un seul refus maintient le mode normal. Contrôler les notes sur un nouveau serveur et simuler une panne. Sans environnement de test autorisé, laisser la sauvegarde réelle à vérifier.

**Limites.** Le fichier XML contient 7 531 Part, 16 WedgePart et 4 SpawnLocation pour la fabrique, soit 7 551 éléments. Le hall séparé en contient 893 et le décor du film 951. La carte inutile est retirée selon le serveur. Le test statique exige moins de 9 000 éléments pour la fabrique, dont au plus 4 000 dans l’annexe. Les remplacements de modèles et les effets modifient ce total. Aucune pièce de carte supplémentaire prévue. Vérifier le maximum simultané, y compris avant et après chargement, pendant les transitions, la vague et la fuite à quatre. Comparer le même trajet sur le téléphone le moins puissant.

**À écarter.** Les barres énergétiques compliquent l’endurance et les commandes. Essayer d’abord la boîte à musique. Éviter un nouveau monstre, une panne obligatoire, un sol collant, deux gestes simultanés imposés, trois niveaux difficiles, un mode calme et la sauvegarde en pleine poursuite. Aucun achat, loterie, classement individuel ou film des joueurs. Laisser la scène des traces se terminer avant la plaisanterie.

### Mission

Texte prêt à copier pour une mission ultérieure.

```text
Dans misinierijon4-debug/schularbeit, dossier
projekte/Freizeit/2026-12-31_roblox-spiel/, réalise seulement le lot 1
sur une branche neuve issue de erijon/eloquent-planck-vxrxfa.
Commence par git fetch. Lis AGENTS.md, les deux CLAUDE.md, README.md
et plan-besser.md sur erijon/nachtschicht-plan-besser si nécessaire.
Compare erijon/nachtschicht-flucht si disponible. Préserve son travail,
sans le doubler ni fusionner les branches de ta propre initiative.
Vérifie d’abord ce qui reste des quatre problèmes.

1. Garde les objectifs de 3/4/5/6 fusibles et les règles de la réserve.
Réserve une place existante à l’entrée et tire les autres en dehors
sans doublons. Prévois un repli sur les cartes de test incomplètes.
Au premier fusible, fais répondre un déclic existant. Aucun Monster.laerm
avant le réveil. La lampe seule ne réveille plus Alan. Réveille-le
une seule fois au deuxième fusible trouvé, à la première installation
réussie ou 45 s après begin(), au premier de ces événements.
Pas de grâce après le délai. Finden passe déjà à Strom alors que
wake() exige Ankommen. Sépare la phase du premier réveil. Teste le
cas sans monstre, son retour après la vague, deux prises simultanées
et les anciens minuteurs au changement de manche.

2. Une statue que quelqu’un peut sauver a droit à un seul coup dans
la zone de Benutzen, même près du tableau ou du coffre. Le serveur
vérifie la manche, la capture, la statue, la présence d’un coéquipier
libre et l’usage unique. Appel authentique silencieux et fissure visible.
Porter le progrès à au moins 2 s sans addition. À 3 s, conserver la
moitié. Après interruption,
garder 3 s dès la moitié, sinon 2 s si on a frappé, sinon 0 s.
En cas de relais immédiat, continuer. Une personne valide à la fois,
distance et visibilité inchangées. Seul un ami peut terminer les 6 s.
Réinitialiser à la libération, à la capture et à la nouvelle manche.
En solo, seulement fissure et conseil au retour automatique. Préserver
les vies, les départs et le passage en solo.

3. Un objectif bref par joueur dans la zone actuelle. Au début,
priorité à la lampe manquante. Compteur dans le titre, prochain geste
en dessous. Adapter chaîne, levier, labo et bureau à la progression.
Après 35 s calmes sans progrès, montrer pendant 5 s une salle où
il reste un objet, une seule fois par blocage. Préserver les alertes,
secours et énigmes. Ne rien montrer à travers les murs. Expliquer
le bruit au premier fusible. Utiliser le tableau Spieltexte et
src/shared/Sprache.luau pour tous les textes et variantes numériques.
Une seule langue affichée, choisie par chaque joueur.

4. Regrouper les valeurs dans src/shared/Level/Fabrik.luau.
Répit unique de 4,5/5,5/6,5/7 s dès le déverrouillage. Souligner
brièvement les manivelles libres. S’il ne reste qu’une personne libre, prévoir
3,2 s maximum pour la course complète, en gardant la progression.
Un joueur caché reste libre. Changer seulement la vitesse en cas de
départ. Une seule ouverture. La première personne libre dehors fait
toujours gagner le groupe.

Téléphone, deux pouces, 1 à 4, vue subjective dans le jeu, obscurité.
Aucun bouton permanent ajouté, aucune nouvelle salle, au plus 9 000
éléments sur toute la carte active. Seulement des traces de sang.
Ni blessures des joueurs, ni achats, loteries, photos ou vrais noms
d’enfants. Aucun envoi à Roblox.

Teste 1 à 4 joueurs, chaque réveil, les interruptions à 2,9/3,1 s,
le double appui, le relais, le départ, la nouvelle manche, les deux
langues et le portail. Vérifie ablauf, gruppe, ganzerunde, rufe,
kurbeln, sprache, bildschirm et duobildschirm. Lance ./pruefen.sh
en copie de travail locale si les outils sont présents. Il reconstruit
spiel.rbxlx. Ne joins aucun fichier généré ni modification étrangère.
Sépare vérifications réelles et points ouverts. Donne une courte liste
de tests sur téléphone. Ouvre seulement une demande en brouillon vers
erijon/eloquent-planck-vxrxfa. Aucune fusion ni publication.
Ne lance jamais veroeffentlichen.sh.
```

## Quellen / Sources

Abgerufen am 31.12.2026. Die Seiten belegen Spielregeln. Warum man wiederkommen könnte, ist meine Einschätzung. Keine eigenen Spieltests oder Daten über die Spielerbindung. Keine fremden Namen für Spielfiguren, Figurenmodelle, Bilder, Karten oder Musik übernehmen.

Consultation le 31 décembre 2026. Les sources documentent les règles. Les raisons de rejouer sont mes hypothèses, sans essai personnel ni données de fidélisation. Ne reprendre aucun nom de personnage, modèle, visuel, plan ou morceau de musique.

**Q1 · [DOORS · LSPLASH, Roblox](https://www.roblox.com/games/6516141723/DOORS)**<br>
DE — Das Team empfiehlt, aus jedem Tod zu lernen. Wer beim nächsten Versuch die richtige Antwort kennt, kann merken, dass er besser geworden ist.<br>
FR — Les auteurs invitent à apprendre de chaque défaite. Reconnaître la bonne réaction au prochain essai rend les progrès sensibles.

**Q2 · [Pressure · Urbanshade, Roblox](https://www.roblox.com/games/12411473842/Pressure) · [Nádia Linhares, Dot Esports, 29.07.2024](https://dotesports.com/roblox/news/all-monsters-in-pressure-and-how-to-avoid-them)**<br>
DE — Der ältere Spielratgeber beschreibt verräterische Licht- und Atemzeichen an falschen Türen. Wer die Täuschung einmal durchschaut, kann beim nächsten Mal den Freund warnen. Die heutige Version dieser Mechanik ist ungeprüft.<br>
FR — Le guide décrit des indices lumineux et une respiration près de fausses portes. Reconnaître le piège permet ensuite de prévenir son ami. La règle actuelle reste à vérifier.

**Q3 · [The Mimic · CTStudio, Roblox](https://www.roblox.com/games/6243699076/The-Mimic)**<br>
DE — Verschiedene Geschichten und Blickwinkel machen neugierig auf das nächste Kapitel. Für Werk 13 reicht schon eine Lücke in Ottos Heft.<br>
FR — Les récits et points de vue différents donnent envie de découvrir la suite. Une page manquante du carnet peut suffire ici.

**Q4 · [Piggy · Piggy Dev Team, Roblox](https://www.roblox.com/games/4623386862/Piggy)**<br>
DE — Auf der Flucht löst man ein Geheimnis. Zum Aufheben und Benutzen reicht ein Tippen. Wenn die Bedienung vertraut bleibt, kann man beim nächsten Versuch eine neue Aufgabe übernehmen.<br>
FR — Fuir et élucider un mystère en touchant les objets pour les prendre et les utiliser. Des gestes familiers facilitent les changements de rôle.

**Q5 · [Dead by Daylight · Behaviour Interactive](https://deadbydaylight.com/game/) · [Beispiel für eine riskante Rettung / Exemple de sauvetage risqué](https://deadbydaylight.com/game/characters/the-pig/)**<br>
DE — Reparaturen und riskante Rettungen konkurrieren um Zeit. Die Entscheidung, jemanden zu holen oder das Ziel zu beenden, kann jede Gruppe anders treffen.<br>
FR — Réparations et sauvetages risqués se disputent le temps disponible. Chaque groupe peut choisir un autre moment pour revenir aider.

**Q6 · [Lethal Company · Zeekerss, Steam](https://store.steampowered.com/app/1966720/Lethal_Company/)**<br>
DE — Ein Crewmitglied kann vom Schiff führen oder alle gehen zusammen hinein. Rollen zu tauschen verändert die Erlebnisse in derselben Gruppe.<br>
FR — Une personne peut guider depuis le vaisseau ou tout le groupe peut entrer. Échanger les rôles renouvelle l’expérience.

**Q7 · [Phasmophobia · Kinetic Games, Steam](https://store.steampowered.com/app/739630/Phasmophobia/)**<br>
DE — Wöchentliche Herausforderungen und anpassbare Schwierigkeit geben vertrauten Situationen andere Regeln. Eine einzige klare Änderung kann schon eine neue Taktik lohnend machen.<br>
FR — Défis hebdomadaires et difficulté personnalisée modifient des situations connues. Un changement clair peut justifier une nouvelle tactique.

**Q8 · [Content Warning · Landfall und Entwicklungsteam, Steam](https://store.steampowered.com/app/2881650/Content_Warning/)**<br>
DE — Die Gruppe schaut ihre Aufnahmen gemeinsam an. Das gibt ihr nach dem Schrecken noch etwas zu lachen. In Werk 13 genügt ein wahrer Satz über die Runde.<br>
FR — Le groupe regarde ses séquences ensemble et peut rire après la peur. Dans l’usine, une seule phrase fidèle à la partie suffit.
