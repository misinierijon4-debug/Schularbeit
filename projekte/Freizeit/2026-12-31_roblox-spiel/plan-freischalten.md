# Die Nächte nacheinander: freischalten und eine gemeinsame Geschichte

Vom Nutzer am 01.01.2027 entschieden: Die Nächte sind Level. Wer eine schafft, schaltet die nächste frei, und die Geschichte führt von einer zur nächsten.
Das geht vor, wo `plan-vier-naechte.md` oder `lobby-detail.md` noch etwas anderes sagen.

## Die Geschichte

Am Ende der Fabrik öffnet ihr das Tor, und Alan entkommt. Ihr habt ihn hinausgelassen, also müsst ihr ihm nach. Er trägt seine letzte Tafel
Schokolade bei sich. Alan will nie wieder allein sein, deshalb bringt er jedem ein Stück, der genauso allein ist wie er. Rezept 13 hält alle drei wach.

| Nacht | Wer dort allein ist | Was ihr dort findet | Wohin es führt |
|---|---|---|---|
| 1 Fabrik | Alan stand jeden Abend allein auf dem Sockel | das erste Stück, daran klebt eine **Eintrittskarte** | Kirmes |
| 2 Kirmes | Hasan, über den alle lachten | das zweite Stück und ein **Strafzettel**: „Klasse 1a: Nachsitzen. Man lacht niemanden aus. Herr Roan“ | Schule |
| 3 Schule | Roan, der seine Klasse vergessen hat | das dritte Stück und eine **Kinderzeichnung**: ein Mädchen mit seiner Puppe, hinten steht „Meine Rita“ | Puppenhaus |
| 4 Puppenhaus | Rita, die auf dem Dachboden vergessen wurde | das vierte Stück und eine **Einladung**: „Klasse 1a, die ersten Gäste zur Eröffnung von Werk 13“ | letzte Nacht |
| Letzte Nacht | alle zusammen | die ganze Tafel | Alan bekommt endlich die Gäste, auf die er am Eröffnungstag vergeblich gewartet hat |

**Das Geheimnis, das alles verbindet:** Es war immer dieselbe Klasse. Sie lachte auf der Kirmes, musste dafür nachsitzen, ein Mädchen daraus vergaß später
seine Puppe, und genau diese Kinder hätten Alans erste Gäste sein sollen. Die Eröffnung fiel aus, weil in der Nacht davor Kessel 13 überlief. Den Kindern
ist nichts passiert, sie sind längst erwachsen.

Die vorhandenen Filme bleiben, wie sie sind. Die Verbindung steckt in den Fundstücken, in den Zetteln und in Ottos Heft.

## Regeln

- **Geschafft** heißt: Die Gruppe hat die Runde gewonnen. Das gilt dann für alle, die am Ende noch dabei sind, auch für Gefangene.
  Das schlechte Ende zählt auch als geschafft, damit niemand festhängt.
- **Stück Schokolade:** in der Fabrik beim Sieg, in den anderen Nächten nur beim guten Ende. Die letzte Nacht braucht alle vier Stücke. So lohnt es sich,
  eine Nacht noch einmal zu spielen.
- Nacht 1 ist immer offen. Nacht n ist für jemanden frei, wenn er alle Nächte davor geschafft hat. Geschaffte Nächte kann man jederzeit wiederholen.
- Wer schon einmal gewonnen hat (`Sieg` im Speicher), hat Nacht 1 geschafft und Stück 1.
- **Mitnehmen:** Ist die Nacht für mindestens einen im Aufzug frei, dürfen seine Freunde mit. Was ein Gast schafft, wird gespeichert, seine nächste Nacht öffnet sich
  trotzdem erst, wenn ihm keine davor fehlt. Ein Schalter in `Naechte.luau` (`MITNEHMEN`), falls der Nutzer es strenger will.
- Die Testtür „Kunststunde“ ist für alle offen und zählt nicht mit.

## Auftrag für die Lobby (`erijon/lobby-naechte`)

Darf dafür zusätzlich ändern: `Speicher.luau`, `Heft.luau` und deren Tests, die Stelle in `Runde.luau`, die den Sieg meldet, und den Abschlussbildschirm.

1. **Drei Zustände je Aufzug**, für jeden Spieler einzeln auf seinem Handy:

   | Zustand | Aussehen | Schild |
   |---|---|---|
   | noch nicht gebaut (`offen = false`) | Gitter zu, dunkel | Bald geöffnet |
   | verriegelt | dicke Kette mit Schloss aus Schokolade, schwaches Licht dahinter | Schafft zuerst Nacht 1 |
   | frei | Licht an, Gitter offen | Name, Spielerzahl, Restzeit |

   Die Nummern 1 bis 4 stehen groß über den Aufzügen. Geschaffte Nächte bekommen ein Häkchen aus Kreide.
2. **Der Server entscheidet.** Er prüft beim Einsteigen und noch einmal kurz vor der Abfahrt. Geht der Einzige, für den die Nacht frei ist, steigen die anderen mit einem
   Hinweis wieder aus. Ein Gast darf durch das Gitter, sobald jemand mit freier Nacht im Aufzug steht, und sieht das auch.
3. **Der Moment nach dem Sieg:** Auf dem Abschlussbildschirm steht „Nacht 2 freigeschaltet“ mit dem Fundstück als Bild. Beim nächsten Besuch im Hof
   schmilzt das Schokoladenschloss einmal vor euren Augen weg, Dauer höchstens 4 Sekunden, man kann dabei laufen. Ist die nächste Nacht noch nicht
   gebaut, steht dort: „Nacht 2 kommt bald. Dein Fortschritt ist gespeichert.“
4. **Spur im Hof:** Alans Schokoladenfußspuren führen vom zuletzt geschafften Aufzug zum nächsten. So sieht auch jemand, der nicht liest, wohin es geht.
5. **Ottos Heft** bekommt eine Seite „Die Spur“: vier Fächer in Form der Tafel, daneben die Fundstücke. Unbekanntes bleibt ein leerer Umriss, nichts wird verraten.
   Otto schreibt zu jeder geschafften Nacht ein bis zwei Sätze. Die zugemauerte Stelle im Hof zeigt dieselben vier Fächer und füllt sich je Spieler.
6. **Speichern:** neue Felder `Geschafft` und `Stuecke` (Schlüssel aus `Naechte.luau`) im selben Speicher `Nachtwache1`. Nach den Regeln am Anfang von `Speicher.luau`:
   Es kommt nur dazu, nichts verschwindet, alte Stände bleiben gültig. Eine Funktion `geschafft(spieler, nacht, gutesEnde)` für alle Nächte.
   Klappt das Laden nicht, ist Nacht 1 offen, und dort steht „Fortschritt wird geladen“ statt „verriegelt“.
7. Alles auf Deutsch und Französisch, lesbar auf einem kleinen Handy, auch ohne Farben zu unterscheiden. Die Fabrik spielt sich wie vorher.

**Tests dazu:** neuer Spieler, alter Spieler mit `Sieg`, Gast mit und ohne Lücke, der Einzige mit freier Nacht steigt kurz vor der Abfahrt aus, Laden schlägt fehl, Sieg kurz vor dem
Verlassen, Gefangene beim Sieg, gefälschte Anfrage, Nacht 2 im Test auf `offen = true` und die Kette von Nacht 1 bis 4.

## Später, wenn eine Nacht eingebaut wird (Hauptsitzung)

- Die Nacht meldet ihr Ergebnis über `geschafft(…)`.
- Ihr Fundstück erscheint nach dem Ende groß im Bild, dazu ein Satz. Der letzte Satz des Endes weist immer auf die nächste Nacht.
- Mindestens zwei der sechs Zettel je Karte erzählen von Klasse 1a.
