# Der große Plan: vier Nächte, vier verschiedene Spiele

Jede Map bekommt ein eigenes Spielprinzip. Was es in einer Map schon gibt, darf in keiner anderen die Hauptsache sein.

| Nacht | Monster | Spielprinzip | Gefühl | Plan |
|---|---|---|---|---|
| Fabrik | Choco-Alan | verstecken, rennen, Sicherungen | Er hört dich | fertig |
| Kirmes | Hasan | einer von euch ist das Monster | Niemandem trauen | `plan-kirmes.md` |
| Schule | Roan | was ihr malt, wird echt | Malen und retten | `plan-nachsitzen.md` |
| Puppenhaus | Rita | ein kleines Haus steuert das große | Du bist das Spielzeug | `plan-puppenhaus.md` |

„Drei Dinge sammeln, dann wegrennen“ gibt es nur in der Fabrik.

## Die Geschichte, die alles verbindet

Alans letzte Tafel Schokolade ist in **vier Stücke** zerbrochen. Jedes Stück liegt in einer anderen Nacht und hält dort jemanden
wach: den Direktor, den Lehrer und die Puppe. Jede Nacht hat ein schlechtes und ein **gutes Ende**. Im guten Ende
wird das Monster nicht besiegt, sondern erlöst, und ihr bekommt das Stück.

- **Hasan** wollte nie Masken. Er hatte nur Angst, ohne Maske ausgelacht zu werden.
- **Roan** hat eine Klasse vergessen und kann deshalb nicht nach Hause.
- **Rita** wurde auf dem Dachboden vergessen und will nur, dass jemand bis zum Ende mitspielt.

## Die letzte Nacht

Hat jemand alle vier Stücke, öffnet sich in der Lobby ein **fünfter Aufzug**. Er darf seine ganze Gruppe mitnehmen. Dort mischen sich die
Welten: Schokolade fließt durch die Schule, das Karussell steht in der Fabrik, und eine riesige Puppenhand hebt das
Dach ab. Jede Ecke braucht eine andere Fähigkeit: schleichen, misstrauen, malen, umbauen. Gebaut wird sie ganz zum Schluss.

Vorschlag für die Lobby: Die vier Aufzüge führen zu den vier Nächten, jeder für 1 bis 4 Spieler. Das entscheidet der Nutzer vor dem Einbau.

## Szenen mitten im Level

Nicht nur der Anfang hat einen Film. In jeder Nacht passiert **während der Runde** etwas, das man nie vergisst. Es gibt drei Arten:

| Art | Länge | Steuerung |
|---|---|---|
| **Moment** | 2 bis 6 s | Ihr behaltet die Steuerung. Die Szene passiert um euch herum |
| **Film** | 4 bis 9 s | Die Kamera übernimmt, höchstens 3 je Runde |
| **Ende** | 15 bis 25 s | Film, je eine Fassung für gut und schlecht |

Regeln für alle Szenen:

- **Momente sind der Normalfall**, Filme nur für die großen Wendepunkte.
- Alle in der Gruppe sehen dieselbe Szene zur selben Zeit (`workspace:GetServerTimeNow()`). Ausnahme: Geheimnisse, die nur
  einer wissen darf.
- **Im Film ist jeder sicher:** Das Monster ruht, Uhren und Rettungszeiten stehen still, und danach gibt es 4 Sekunden Ruhe. Ein Film
  beginnt nie, während jemand gejagt wird oder gefangen ist. Dann wartet er.
- Ein Film führt die Kamera aus den Augen des Spielers heraus und wieder zurück. Danach steht jeder da, wo er vorher stand,
  oder an einem festen, sicheren Platz.
- **Überspringen:** Auf den Bildschirm tippen, wenn alle tippen. Ab der zweiten Runde läuft eine kurze Fassung mit höchstens 3 Sekunden.
- Höchstens 10 Grad Kameraneigung, kein Stroboskop, nach spätestens 10 Sekunden ist die Kamera wieder frei, auch bei einem Fehler.
- Gebaut wird mit den echten Figuren und der echten Karte, per Code wie das Intro (`src/client/Film/`, `Drehbuch.luau`). Keine fertigen Videos.
- Untertitel auf Deutsch und Französisch. Jede Szene ist auch ohne Ton und ohne Lesen zu verstehen.

### Dazu in Alans Fabrik

| Wann | Art | Was passiert |
|---|---|---|
| Erste Sicherung | Moment | Am Ende des Gangs geht das Licht an, Alan steht dort mit dem Rücken zu euch. Licht aus. Licht an: weg |
| Hälfte der Sicherungen | Film, 6 s | Das Fließband läuft an. Alan liegt darauf, fährt unter den Schokoladenguss und steht glänzend neu auf |
| Strom ist an | Film, 7 s | Halle für Halle springt das Licht an. In jeder ist er ein Stück näher, in der letzten schaut er in die Kamera |

## Reihenfolge

1. **Kunststunde:** kleiner Prototyp zu Roan. Macht Malen mit dem Finger Spaß?
2. **Ein Akt Kirmes:** der Tausch und eine Fahrt. Macht Misstrauen zu zweit Spaß?
3. **Ritas Modell**, dann ein Zimmer Puppenhaus mit dem kleinen Haus. Macht Umbauen Spaß?
4. Was Spaß macht, wird ganz gebaut. Was nicht, wird vorher geändert.
5. Die Szenen für die Fabrik, danach die letzte Nacht.

Karten und Figuren können gleichzeitig weitergebaut werden.

## Für alle Nächte

- **Handy zuerst:** Alles geht mit zwei Daumen. Neue Knöpfe erscheinen nur, wenn man sie braucht.
- **Ohne Lesen spielbar.** Bilder und Formen statt Text, damit Deutsch und Französisch zusammen gehen.
- **Keiner sitzt draußen.** Wer gefangen ist, hat weiter etwas zu tun.
- **Allein geht alles auch.** Jeder Plan sagt, wie.
- 3 Leben und Befreien in 3 Sekunden gelten überall wie in der Fabrik.
- `level-regeln.md` gilt weiter.
