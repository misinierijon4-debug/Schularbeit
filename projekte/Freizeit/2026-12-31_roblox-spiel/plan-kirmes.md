# Level 2: Hasans Kirmes

**In einem Satz:** Auf einem verlassenen Jahrmarkt verkleidet sich das Monster als einer von euch.

Zuerst `level-regeln.md` lesen. Dauer einer Runde: 10 bis 15 Minuten, 1 bis 4 Spieler. Alle Zahlen sind erste Testwerte.

## Geschichte

Die Kirmes ist seit Jahren zu, trotzdem gehen nachts die Lichter an. Direktor Hasan sucht neue Masken für seine
Sammlung. Ihr seid durch den Haupteingang gekommen, und hinter euch ist das Tor zugefallen. Nur das Riesenrad hat noch
genug Strom, um das Tor zu öffnen. Im Kassenhaus liegt eine Tafel Schokolade aus Alans Fabrik.

## Ablauf

1. **Ankommen (1 Minute):** Am Kassenhaus liegen Lampen. Es ist still. In der Ferne dreht sich das Karussell einmal kurz.
2. **Fahrchips sammeln:** Jede Attraktion gibt einen Chip für eine kleine Aufgabe. Nötig sind 3 / 3 / 4 / 5 Chips
   (1 / 2 / 3 / 4 Spieler) aus fünf Attraktionen. Ihr sucht euch aus, welche.
3. **Riesenrad starten:** Chips in den Kasten am Riesenrad stecken. Das Rad läuft an, nach und nach gehen alle Lichter an.
4. **Finale:** Hasan wirft die Verkleidung ab und jagt in echter Gestalt. Ihr rennt um das Karussell zum Haupttor.

## Hasans Trick: die Verkleidung

- Etwa alle 60 bis 90 Sekunden verschwindet Hasan hinter einer Bude und kommt **als Kopie eines Mitspielers** heraus.
  Er sucht sich jemanden aus, der gerade weit weg ist, und geht ruhig auf einen anderen zu.
- **Daran erkennt man ihn** (immer mindestens zwei Zeichen gleichzeitig, nie nur Ton):
  - Seine Lampe ist immer aus.
  - Im Spiegel und im Lampenlicht sieht man die Holzmaske durchschimmern.
  - Er antwortet nie auf Rufe, und kein Pfeil zeigt auf ihn.
  - Er geht immer genau gleich schnell und bleibt nie stehen.
- **Leuchtet man ihm 1,5 Sekunden ins Gesicht**, fällt die Maske. Er kreischt, ist 4 Sekunden benommen und verschwindet.
- Merkt es keiner und er kommt auf 5 Studs heran, schnappt er zu. Vorher zuckt die Maske 1 Sekunde lang, damit man
  noch wegkommt.
- **Allein** gibt es keinen Mitspieler zum Kopieren. Dann steht er als **Pappfigur** zwischen den echten Pappfiguren
  auf dem Platz. Eine steht jedes Mal näher, wenn man sich umdreht.
- Anleuchten schadet echten Freunden nie. Niemand wird für einen Irrtum bestraft.

## Fangen und Befreien

Wer gefangen wird, bekommt eine Holzmaske auf und steht starr am Rand des Karussells. Ein Freund nimmt sie in
3 Sekunden ab. Leben, Selbstbefreiung und Klopfen gelten wie in der Fabrik (3 Leben, 18 Sekunden).

## Karte

Umzäunter Platz, X −90 bis 90, Z −80 bis 80, unter freiem Nachthimmel mit Nebel. Der Ring um das Karussell ist der
große Rundweg, mindestens 14 breit.

| Raum | X | Z | Höhe | Hingucker | Aufgabe für den Chip |
|---|---|---|---|---|---|
| Karussell | −16 bis 16 | −16 bis 16 | 18 | Pferde mit Holzmasken, die alle nach außen schauen | keine, Mittelpunkt und Ort der Gefangenen |
| Haupttor | −14 bis 14 | 68 bis 80 | 20 | riesiges lachendes Maul als Torbogen | Ausgang im Finale |
| Kassenhaus | −21 bis −11 | 53 bis 63 | 11 | Kassierer-Automat mit Maske, der den Kopf dreht | Start, Lampen, Karte der Kirmes |
| Riesenrad | −22 bis 22 | −66 bis −46 | 60 | verrostetes Rad, in einer Gondel sitzt jemand | Chips einsetzen |
| Geisterbahn | −84 bis −44 | −34 bis 14 | 14 | der Schlund am Eingang, innen Schienen als Rundweg | Wagen durchschieben: einer schiebt, einer stellt die Weiche |
| Spiegelkabinett | 44 bis 84 | −34 bis 6 | 12 | Spiegelgänge, in denen eine Maske mitläuft | den einen Spiegel finden, der etwas anderes zeigt |
| Autoscooter | −84 bis −30 | 26 bis 66 | 13 | leere Wagen, die sich von allein drehen | Sicherung zwischen den Wagen holen |
| Budengasse | 30 bis 84 | 18 bis 62 | 11 | Schießbude mit Masken als Zielen, Zuckerwatte wie Spinnweben | 5 Masken mit Bällen umwerfen |
| Zirkuszelt | 42 bis 74 | −78 bis −46 | 26 | leere Ränge, in der Manege steht ein einzelner Scheinwerfer | einer lenkt den Scheinwerfer, der andere läuft im Licht |
| Wagenburg | −84 bis −40 | −76 bis −46 | 12 | Hasans Wohnwagen, innen hängen Hunderte Masken | keine, Zettel und Abkürzung |

Spiegel: Roblox spiegelt auf dem Handy nicht richtig. Deshalb sind es dunkle Scheiben mit einer Nische dahinter, in der
eine Figur stehen kann. Keine doppelt gebauten Räume.

**Verstecke:** 12, verteilt auf alle Gebiete (Losbude, Scooterwagen, Requisitenkiste, unter der Bühne).
**Jede Aufgabe geht auch allein**, dann mit Einrasten oder mehr Zeit.

## Marken für Etappe 1

| Tag | Anzahl | Zweck |
|---|---|---|
| `SpielerStart` | 4 | vor dem Kassenhaus |
| `MonsterStart` | 2 | Wagenburg, Zirkuszelt |
| `MonsterWeg` | 24 oder mehr | Streifenpunkte in allen Gebieten |
| `Versteck` | 12 | wie in der Fabrik |
| `Chipplatz` | 5 | einer je Attraktion, Attribut `Attraktion` |
| `Umziehplatz` | 8 | dort verkleidet sich Hasan, vom Ring aus nicht einsehbar |
| `Pappfigur` | 16 | echte Pappfiguren, Attribut `Nr` |
| `Maskenplatz` | 4 | dort stehen Gefangene am Karussell |
| `Lampenplatz` | 4 | Taschenlampen |
| `Zettelplatz` | 6 | Geschichte |
| `Fluchtpfeil` | 20 oder mehr | Riesenrad → Karussell → Haupttor |

Bewegliches als eigenes Model mit Attribut `Dreht` und gesetztem Drehpunkt: Karussell, Riesenrad, Torflügel,
Geisterbahnwagen, Weiche, Scheinwerfer.

## Was später besonders geprüft wird

- Die Kopie eines Mitspielers: nur Aussehen von jemandem, der gerade im selben Spiel ist. Nichts speichern.
- Erkennen Kinder die Zeichen auch auf einem kleinen Handy und ohne Ton?
- Anfangs soll die erste Verkleidung leicht zu durchschauen sein (Maske schimmert stärker).
