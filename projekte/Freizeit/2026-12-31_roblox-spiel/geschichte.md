# Geschichte und Drehbuch

## Die Geschichte in kurz

**Damals.** Choco-Alan war das lachende Maskottchen von Werk 13: eine große Figur aus Schokolade auf einem Sockel
gleich hinter dem Tor. Er war nie ein echtes Kind. Der Direktor wollte Schokolade erfinden, die niemals schmilzt:
**Rezept 13**. In der Nacht vor der Eröffnung lief Kessel 13 über. Die Schokolade kroch durch die Halle, den Sockel
hinauf und über die Figur. Alan öffnete die Augen.

**Was Alan will.** Jeden Abend gingen alle nach Hause, nur er blieb stehen. Jetzt will er nie wieder allein sein. Wen er
fängt, den macht er zu Schokolade, damit niemand mehr geht. Deshalb stehen überall Statuen.

**Der Direktor.** Er sperrte die Fabrik zu und goss den goldenen Torschlüssel in Schokolade nach Rezept 13 ein. Die Form
öffnet sich nur, wenn genau dieses Rezept noch einmal durch Kessel 13 läuft. Allein kann Alan das nicht. So sollte er
nie hinauskommen.

**Heute Nacht.** Du bist die neue Nachtwache. In der Anzeige stand: „Eine Nacht. Gutes Geld. Keine Fragen zu Kessel 13.“
Kaum bist du drin, fällt das Tor zu.

**Die Wahrheit.** Der Direktor ist seit Jahren weg. Die Stellenanzeige kam von Alan, darunter steht „Gez. A.“ Er kann Rezept 13
nicht selbst kochen, weil alles an seinen Händen festklebt. Also holt er sich jede Nacht einen Menschen. Wer zu langsam ist,
bleibt als Statue bei ihm. Wer es schafft, macht ihm das Tor auf. Eine frühere Nachtwache, Otto, hat das herausgefunden.

**Das Ende.** Du kommst hinaus. Der Sockel hinter dir ist leer, und von ihm führen Fußspuren aus Schokolade nach
draußen. Du hast das Tor geöffnet, aber nicht nur für dich.

## Warum man die Aufgaben macht

| Aufgabe | Grund | Satz im Spiel |
|---|---|---|
| Strom an | Ohne Strom laufen Kessel und Presse nicht | „Ohne Strom bleibt das Tor zu.“ |
| Rezept 13 | Nur damit löst sich die Form mit dem Schlüssel | „Der Schlüssel steckt in einer Form. Nur Rezept 13 löst sie.“ |
| Schlüssel | Der Direktor hat ihn vor Alan versteckt | „Der Direktor hat den Schlüssel vor Alan versteckt.“ |
| Flucht | Alan merkt, dass du gehen willst | „Genau darauf hat er gewartet.“ |

Die Sätze erscheinen beim Wechsel der Aufgabe etwa sechs Sekunden unter der Aufgabe, in der gewählten Sprache.

## Die acht Zettel

Otto und der Direktor haben Zettel hinterlassen. Sie liegen am Boden, leuchten schwach und bleiben für alle liegen. Man muss sie
nicht finden, um zu gewinnen. Wer mit seiner Gruppe alle acht liest, erfährt im Schlussbild die Wahrheit: „Die Anzeige war von
ihm. Er brauchte dich für das Tor.“ Räume: Eingang, Umkleide, Museum, Packhalle, Büro, Labor, Keller, Kesselhalle.
Texte und Plätze stehen in `src/shared/Zettel.luau`. Für das Schlussbild zählt,
was die Gruppe gelesen hat, bis alle den Server verlassen. Dauerhaft gespeichert werden nur die Nummern der selbst gelesenen
Zettel und ob man schon einmal gewonnen hat. Beides zeigt **Ottos Heft** am Aushang in der Lobby. Ungelesene Zettel verrät es
nicht. Wer alle acht selbst gelesen hat, findet dort noch einen Satz von Otto.

## Der Vorspann (57 Sekunden)

Alles in der Spielgrafik. Die Kulisse ist **dieselbe Halle, einmal damals und einmal heute**. Die Kamera nimmt heute
fast denselben Weg wie damals, nur ist der Sockel leer. Der eine starke Schreck kommt bei Sekunde 35,6.
Das Tor kündigt sich dagegen mit rasselnden Ketten an.

| Nr. | Sekunden | Bild | Kamera | Ton | Text (Deutsch) |
|---|---|---|---|---|---|
| 1 | 0–2,2 | Schwarz mit Titel | steht | Regen, Donner, jemand zieht eine Spieluhr auf | Werk 13. Vor vielen Jahren. |
| 2 | 2,2–9,5 | Werk 13 im Regen, das Tor steht offen, dahinter warmes Licht, laufende Bänder und das Banner „Morgen Eröffnung!“ | fährt in einem Zug von draußen durch das Tor in die Halle | Regen bleibt draußen, Spieluhr und Maschinen kommen näher | Morgen sollte Eröffnung sein. |
| 3 | 9,5–14,5 | Alan lacht auf seinem Sockel | von unten, zieht einen kleinen Bogen | Spieluhr | Choco-Alan war das Maskottchen. Ganz aus Schokolade. |
| 4 | 14,5–20 | Kessel 13 brodelt, der Zeiger zittert | steigt am Kessel hoch | Blubbern, Spieluhr leiert | Rezept 13: Schokolade, die niemals schmilzt. |
| 5 | 20–25 | Schokolade quillt über den Rand, rotes Alarmlicht | weicht zurück, wackelt | Alarm, Schwall, die Spieluhr bleibt stehen | Dann lief Kessel 13 über. |
| 6 | 25–30 | Schokolade kriecht über den Boden zum Sockel und daran hinauf. Eine Lampe nach der anderen geht aus | dicht am Boden, gleitet vor der Schokolade her | zähes Fließen, bei jeder Lampe knallt ein Schalter | kein Text |
| 7 | 30–37 | Alans Gesicht im Dunkeln. 33,0: Augen glimmen rot. **35,6: Der Kopf ruckt zur Kamera** | ganz langsam näher | fast still, Tropfen, drei Herzschläge, **Schlag** | Und Alan machte die Augen auf. |
| 8 | 37–41,5 | Statuen im Gegenlicht, dahinter geht Alan vorbei | gleitet seitlich an den Statuen entlang | schwere Schritte zu seinen Füßen, Kichern | Er will nie wieder allein sein. Wen er fängt, der bleibt. |
| 9 | 41,5–47 | Schwarz „Heute Nacht“, dann die Stellenanzeige im Regen, Lichtkegel der Taschenlampe | aus der Hand, atmet | Regen, Donner fern, Klick der Taschenlampe | steht auf dem Zettel |
| 10 | 47–53 | Durch das Tor in die dunkle Halle, der Lichtkegel findet den leeren Sockel. 51,2: Ketten rasseln, 52: Tor kracht zu | geht, sieht zum Sockel, dreht sich zum Tor um | eigene Schritte, Ketten, Aufprall mit Nachhall | Der Sockel ist leer. |
| 11 | 53–57 | Die echte Eingangshalle. Hinten gehen zwei Augen an und verlöschen | steht auf und wird zur Ich-Perspektive | tiefes Brummen, leises Kichern | Er weiß, dass du da bist. |

Genaue Zeiten stehen in `src/shared/Drehbuch.luau`, alle Texte auf Französisch in `src/shared/Sprache.luau`.
Gezeigt wird immer nur die gewählte Sprache, auch auf Zettel, Banner und Schildern.

**Kurze Fassung (4,6 Sekunden, ab der zweiten Runde):** Halle von innen, das Tor fällt zu, zwei Augen im Dunkeln,
Text „Noch eine Nacht.“

## Das Schlussbild nach dem Sieg (9 Sekunden)

| Sekunden | Bild | Ton | Text |
|---|---|---|---|
| 0–3,2 | Draußen im Regen, du läufst vom Tor weg | Regen, Atem | Du bist draußen. |
| 3,2–6 | Blick zurück durch das offene Tor: Der Sockel ist leer | Regen, die Spieluhr von damals | Der Sockel ist leer. |
| 6–9 | Der Blick sinkt: Fußspuren aus Schokolade führen vom Sockel an dir vorbei nach draußen | Kichern, ganz nah, dann Schwarz | Das Tor war für ihn zu. Du hast es geöffnet. |

## Regeln beim Abspielen

- Zuerst wählt jeder seine Sprache, dann beginnt der Film. Der Server wartet höchstens 60 Sekunden auf die erste Wahl.
- **Überspringen:** kleiner Knopf unten rechts, nur während des Films, am PC auch Leertaste.
- Die lange Fassung läuft, wenn noch niemand in der Gruppe den Film gesehen hat. Danach kommt die kurze.
- Der Server hält alle fest, bis jeder fertig ist oder übersprungen hat, höchstens 75 Sekunden. Vorher gibt es kein
  Monster und keine Schonzeit.
- Wer in den ersten 16 Sekunden dazukommt, sieht den Film mit. Wer später kommt, landet gleich in der Fabrik und sieht
  in der nächsten Runde die kurze Fassung.
- Kamera, Licht, Ton und Steuerung kommen nach jedem Ausgang zurück, auch bei einem Fehler oder wenn der Server
  schweigt. Das prüfen `tests/film.luau` und `tests/filmkamera.luau`.
