# Roans Bewegungen: der Lehrer, der sich selbst an die Tafel malt

Zuerst `level-regeln.md` (Abschnitt Animationen) und `plan-nachsitzen.md` lesen.

## Die Idee

Hasan tanzt, Alan greift an. **Roan ist beherrscht.** Er macht keine einzige unnötige Bewegung. Er steht still, schaut,
zeigt mit dem Finger. Gerade deshalb ist es schlimm, wenn er die Beherrschung verliert.

Drei Regeln gelten für jede Bewegung:

1. **Still oder genau.** Zwischen zwei Bewegungen steht er vollkommen starr. Jede Bewegung hat einen klaren Anfang und ein
   hartes Ende, wie ein Zeiger, der weiterspringt. Kein Atmen, kein Wackeln.
2. **Das Gesicht ist gezeichnet.** Es bewegt sich nie weich. Es wird **weggewischt und neu gemalt**, Strich für Strich,
   zwölfmal pro Sekunde wie ein Daumenkino. Der Körper darf flüssig sein, das Gesicht nie.
3. **Kreide kostet.** Jede Berührung hinterlässt etwas: Staub beim Schritt, einen Strich an der Wand, Krümel vom Finger.

## Sein Gesicht

| Gesicht | Zustand | Wie es entsteht |
|---|---|---|
| Freundliches Lächeln | ruhig | Zwei Punkte, dann ein Bogen von links nach rechts |
| Gerader Strich | gleich kommt eine Regel | Der Bogen wird von innen weggewischt, ein Strich quietscht quer darüber |
| Große, runde Augen | Fehler gesehen | Zwei Kreise, schnell und zu oft übereinander gemalt |
| Zackengrinsen | Jagd | Steht auf der **Rückseite** der Tafel, siehe Signatur 1 |
| Halb verwischt | benommen, Regel geschafft | Ein Streifen quer durch das Gesicht, ein Auge fehlt |

Ein Wechsel dauert 0,5 Sekunden: 0,15 wischen, 0,35 malen. Das Lineal für die Striche liegt in
`RoanPosen.gesicht(art, seit)` und gibt an, welcher Strich wie weit gemalt ist. Wie die Striche dargestellt werden, hängt
vom Modell ab: vorhandene Gesichtsteile ein- und ausblenden oder dünne Strichteile vor dem Schiefer. Keine Bilder hochladen.

## Bewegungen

| Zustand | Dauer | Was man sieht |
|---|---|---|
| `Ruhe` | Schleife 8 s | Steht starr, Hände auf dem Rücken. Alle 4 Sekunden springt der Kopf ein kleines Stück weiter, wie ein Uhrzeiger |
| `Streife` | Schleife nach Strecke | Langsame Aufsicht. Aufrechter Gang, Klassenbuch unter dem Arm. Vor jedem Schritt eine winzige Pause |
| `Wandstrich` | Schleife | **Signatur 2** |
| `Horchen` | 2,5 s | Hebt einen Finger: „Psst.“ Der Kopf kippt genau 90 Grad zur Seite und bleibt so |
| `Suche` | Schleife 6 s | Geht die Reihe ab: bückt sich unter Tisch eins, Tisch zwei, Tisch drei. Hakt jedes Mal im Klassenbuch ab |
| `Durchsage` | 4 s | **Signatur 3** |
| `Fehler` | 1,2 s | **Signatur 4** |
| `Wende` | 0,9 s | **Signatur 1** |
| `Jagd` | Schleife nach Strecke | **Signatur 5** |
| `Benommen` | 4 s | Die Tafel ist voller Staub. Er wischt sich mit dem Ärmel selbst das Gesicht ab und malt es blind und schief neu |
| `Beruhigen` | 1,5 s | Nach 20 Sekunden Jagd: bleibt abrupt stehen, richtet die Krawatte, Tafel dreht zurück aufs Lächeln |
| `Lesen` | 20 s | Sitzt am Pult, der Finger fährt Zeile für Zeile. Wird immer langsamer. Dann hält er an |
| `Fang` | 2,4 s | **Signatur 6** |
| `Finale` | 3 s | **Signatur 7** |

### Signatur 1: Die Wendetafel
Sein Kopf ist eine Schultafel, und Schultafeln kann man **umdrehen**. Zu Beginn der Jagd greift er mit zwei Fingern
oben an den Rahmen. Die Schieferplatte kippt um ihre waagerechte Achse, einmal halb herum, und rastet ein. Auf der Rückseite
steht das Zackengrinsen, und es war die ganze Zeit dort. Dann 0,3 Sekunden völlige Stille, dann rennt er.

Ist die Platte im Modell nicht vom Rahmen getrennt, in der PR beim Modell-Agenten danach fragen. Bis dahin: Kopf ruckt nach
unten, eine Staubwolke verdeckt ihn, und er kommt mit dem Grinsen hoch. Haare und Rahmen drehen sich nicht mit.

### Signatur 2: Wandstrich
Auf Streife streckt er einen Kreidefinger zur Wand und zieht im Gehen einen langen Strich. Man hört ihn, bevor man ihn
sieht, und der Strich bleibt 30 Sekunden stehen: **Er zeigt den Spielern, wo er zuletzt war.** Höchstens 12 Strichstücke
gleichzeitig. Ist links und rechts innerhalb von 5 Studs keine Wand, bleibt die Hand unten.

### Signatur 3: Durchsage
Mit dem Gong bleibt er stehen, egal wo. Er hebt die Schulglocke vom Gürtel, das Gesicht wird zum geraden Strich. Er
läutet einmal. Danach steht er starr, solange die Regel gilt, und nur der Kopf verfolgt den nächsten Spieler, in Sprüngen.
Bei **falschen Durchsagen** hebt er die Glocke nicht, sondern lächelt weiter. Wer ihn sieht, kann die Lüge erkennen.

### Signatur 4: Fehler
Die Augen werden groß. Der Arm schnellt hoch, der Zeigefinger zeigt **genau auf den, der die Regel gebrochen hat**, egal
in welcher Richtung. Der Arm darf dafür unnatürlich weit nach hinten reichen. Dann malt der Finger einen Strich in die Luft, und
Kreidestaub fällt herunter. So wissen alle, wer es war, ohne einen Text.

### Signatur 5: Jagd
Der Oberkörper bleibt steif und gerade, Hände auf dem Rücken, wie auf Streife. Nur die Beine rennen, mit riesigen
Schritten. Das sieht falsch aus, und das soll es. Erst wenn er auf 15 Studs heran ist, schießen die Arme nach vorn und die
Kreidefinger spreizen sich. Unter Türen kippt er den ganzen geraden Oberkörper nach vorn, ohne langsamer zu werden.
Bei Kurven rutscht er und setzt eine Hand an die Wand. Dort bleiben vier Striche.

### Signatur 6: Fang
1. Er beugt sich ganz nah herunter, lächelnd. Man sieht jeden Kreidestrich. (0 bis 0,6 s)
2. Er hebt den Zeigefinger und **malt auf euren Bildschirm**: eine weiße Linie um den Rand, dann ein Strichmännchen in die Mitte.
   (0,6 bis 1,6 s)
3. Er tritt zurück und betrachtet sein Werk, Kopf schief. Das Bild wird tafelgrün. (1,6 bis 2,1 s)
4. Er macht hinter dem Strichmännchen ein Häkchen. Schwarz. (2,1 bis 2,4 s)

Die Linien sind einfache Flächen auf dem Bildschirm. An der Tafel im Raum erscheint dazu eine Kreidefigur, die sich
ganz leicht bewegt, mit 4 Bildern pro Sekunde. Wischt ein Freund, verschwindet sie in drei Streifen.

### Signatur 7: Finale
Er hat eure Hausaufgaben gelesen. Er klappt das Klassenbuch zu, legt es hin und rückt es gerade. Dann beginnt die Tafel auf
seinem Kopf sich zu drehen, immer schneller: Lächeln, Grinsen, Lächeln, Grinsen, höchstens 3 Wechsel pro Sekunde. Sie rastet
ein. Er fällt nach vorn auf die Kreidefinger und **jagt auf allen vieren**, die Finger klacken auf dem Boden. Das gibt es nur
im Finale.

## Töne, nur als Zeitmarken

Keine Tondateien bauen. In `RoanBewegung.luau` steht für jede Bewegung, wann ein Ton kommt: `Kreide`, `Wischen`, `Glocke`,
`Tafel` (Platte rastet ein), `Schritt`, `Fingerklack`, `Buch`. Die Hauptsitzung macht daraus später echte Geräusche.

## Reihenfolge

1. **Muster:** `Streife` mit `Wandstrich`, `Fehler`, `Wende` mit Übergang in `Jagd`. Dazu alle fünf Gesichter mit Wischen und
   Malen. Videos zeigen, Okay abwarten.
2. `Durchsage`, `Horchen`, `Suche`, `Benommen`, `Beruhigen`, `Ruhe`.
3. `Fang` mit Kamera und Kreidefigur. Danach `Lesen` und `Finale`.

## Fertig heißt

- Alle Bewegungen und alle Übergänge, die im Spiel vorkommen, laufen im Test 60 Sekunden ohne ungültige Zahl.
- „Still“ ist wirklich still: In den Pausen ändert sich kein Gelenk.
- Bei `Fehler` zeigt der Finger in jede der 16 getesteten Richtungen höchstens 5 Grad daneben.
- Die fünf Gesichter sind auf einem Bild von 120 Pixel Breite auseinanderzuhalten.
- Auf allen vieren bleibt er unter 5 Studs hoch, und keine Hand steckt im Boden.

## Nachtrag: neues Spielprinzip

Seit `plan-vier-naechte.md` malt Roan selbst mit. Dazu kommen Bewegungen für das Spiel und die Szenen in `plan-nachsitzen.md`:

| Zustand | Dauer | Was man sieht |
|---|---|---|
| `Malen` | Schleife | Ruhig mit dem ganzen Arm an der Tafel, der Kopf bleibt zu den Spielern gedreht |
| `Wegwischen` | 2 s | Legt die flache Hand an, wartet 0,8 Sekunden als Warnung, zieht dann einmal quer durch |
| `Rotstift` | 1,5 s | Nimmt rote Kreide hinter dem Ohr hervor, zwei schnelle Striche, tippt einmal darauf |
| `Seitenwechsel` | 1,2 s | Lehnt sich gegen die Tafel und wird flach. In der Kreidewelt steht er mit 8 Bildern pro Sekunde auf |
| `Seile` | 5 s | Hängt in der Turnhalle an den Seilen und lässt sich lautlos herab |
| `OhneGesicht` | Schleife | Schlussbild: steht gebeugt da und hält still, während man ihm das Gesicht malt |
| `Feierabend` | 7 s | Gutes Ende: richtet die Krawatte, schließt ab, winkt ein einziges Mal |

`Durchsage`, `Fehler`, `Wende` und `Jagd` bleiben. `Lesen` entfällt. Das fertige Modell liegt in `projekte/Spiel/2027-01-01_roan-3d-modell/` (PR #35) und hat
ein Skelett mit 58 Knochen.
