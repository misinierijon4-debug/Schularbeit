# Roans Schule: viel mehr Details, und man kann etwas tun

Zuerst lesen: `CLAUDE.md` (auch die in diesem Ordner), `level-regeln.md`, `plan-vier-naechte.md`, `plan-nachsitzen.md`, `film-nachsitzen.md`,
`modelle_nachsitzen/README.md`, `karte/ansicht.py`, `src/server/Ausstattung.luau`. Maßstab fürs Aussehen ist das Museum der Fabrik
(`karte/museum.luau`, `modelle_fabrik/museumsteile.py`).

## Zweig und Dateien

- Start von `erijon/level-nachsitzen` (Stand f5195f9), neuer Zweig `erijon/schule-detail`, Entwurfs-PR gegen `erijon/level-nachsitzen`.
  Diesen Auftrag und die neuen Regeln von `erijon/eloquent-planck-vxrxfa` lesen.
- Diesem Auftrag gehören: `karte/nachsitzen/`, `karte/Nachsitzen.rbxm`, `modelle_nachsitzen/`, `tests/nachsitzen/`, `pruefen-nachsitzen.sh`,
  `nachsitzen.project.json`, `src/shared/Level/Nachsitzen.luau`, `src/shared/Level/NachsitzenTexte.luau` und neu `src/shared/Schule/`,
  `src/server/Schule/`, `src/client/Schule/`, `tests/schule/`.
- Nur lesen: `erijon/kunststunde` (Malen), `erijon/film-nachsitzen` (Filme), `erijon/anim-roan` (Roan). Alles andere ist tabu, auch
  das fertige Spiel, `default.project.json`, `pruefen.sh` und `spiel.rbxlx`.

## Stand (angesehen am 01.01.2027)

`pruefen-nachsitzen.sh` ist grün: 4.012 Teile, 38 Lichter, davon 12 mit Schatten. Angesehen wurde je ein Bild pro Raum, mit Prüflicht und
Ersatztexturen für die Roblox-Materialien.

**Behalten:** Grundriss, Türen, Wege, alle Marken, Baum mit Ranzen, Spinde, Flure, der dunkle Grundton.

**Zu schwach:**

- **Leer:** In den meisten Räumen stehen Stühle, eine Tafel und der Hingucker, sonst nichts. Das Foyer ist ein leerer Saal.
- **Alles gleich:** Fast jeder Raum hat dieselben Fenster, dieselbe helle Wand und eine Tafel mit großer Druckschrift.
- **Stühle und Tische** sind hell wie neues Holz. Sie müssen alt sein: dunkler, zerkratzt, bekritzelt, jeder ein wenig anders.
- **Kreidefiguren** (1b, Musik) sehen aus wie Schneemänner. Sie sollen wie lebendig gewordene Zeichnungen wirken: dünne, zittrige Striche.
- **Bibliothek:** Im Regal stehen einfarbige Blöcke statt Bücher, und der Raum wirkt nicht wie ein Labyrinth.
- **Turnhalle:** Die Seile sehen aus wie knorrige Äste. Es fehlt alles, was eine Turnhalle ausmacht.
- **Kunstraum:** Farbflecken sind runde Scheiben, die Leinwände sind leer. Im Plan kommt Roan auf jedem Bild näher.
- **Vitrine:** keine Klassenfotos, nur Holztafeln. Der Raumname hängt im Foyer und im Direktorat innen über jeder Tür, dort gehört der Name des
  Zielraums hin.
- **Kreidewelt:** dicke gerade Balken. Die Striche sollen aussehen wie von Hand gezogen.

## Teil 1: Details

Jeder Raum bekommt eine eigene Stimmung, eine eigene Farbe und eine kleine Geschichte, die man ohne Text versteht.

| Raum | Was dazukommt |
|---|---|
| Klassenzimmer 1a | Ranzen und Jacken am Haken, Zettel unter der Bank, gekritzelte Tische, Landkarte, Waschbecken, Schwamm, Kreidestaub |
| Klassenzimmer 1b | neue Kreidefiguren, jede anders. Ein Platz ist frei, darauf liegt ein frisches Heft |
| Innenhof | Kreide-Hüpfspiel, Pfützen, Laub, Fahrradständer, Tischtennisplatte aus Beton |
| Foyer | Empfangsfenster, Garderobe mit kleinen Schuhen, Fundkiste, verwelkte Girlande, Vertretungsplan, auf dem überall Roan steht |
| Lehrerzimmer | Hefttürme bis zur Decke, Kaffeetassen, Postfächer, Roans Mantel an der Wand, der aus dem Augenwinkel wie Roan aussieht |
| Naturwissenschaften | Gläser mit Steinen und Pflanzen, Waage, Mikroskop, Planetenmodell, Gashähne, Brandflecken |
| Turnhalle | Sprossenwand, Basketballkorb, Kästen, Matten, Ballwagen, Anzeigetafel, abgewetzte Linien, echte gedrehte Seile |
| Flure und Treppen | Spinde mit Aufklebern, Beulen und offenen Türen, Aushänge, Kinderbilder, nasse Stellen, Papierkörbe |
| Musikraum | Notenständer, Trommeln, Notenblätter am Boden, Metronom, Eierkartons an der Wand |
| Kunstraum | Bilderreihe mit Roan, der näher kommt, echte Farbkleckse, Pinsel, Tonfiguren, Trockengestell |
| Bibliothek | einzelne Buchrücken, schiefe Stapel, Ausleihtheke, Leselampen, enge Gänge mit Lücken zum Durchschauen |
| Direktorat | Aktenschränke, 1.000 Strafzettel, Schlüsselbrett, Teppich, Uhrensammlung, alle auf derselben Zeit |
| Kreidewelt | zittrige Striche mit Lücken und Staub, halb weggewischte Häuser, eine Sonne mit traurigem Gesicht |

- Neue 3D-Teile wie bisher in `modelle_nachsitzen/`, höchstens 20.000 Dreiecke je Teil und jede GLB-Datei unter 20 MB. Ganze Karte unter 600.000 Dreiecke.
- Ziel 6.000 Teile, höchstens 9.000. Höchstens 40 Lichter, 12 mit Schatten. Viel Wirkung mit wenigen Teilen: Wiederholtes drehen, färben und beschädigen.
- Texturen selbst berechnen oder CC0 mit Quelle in der README. Keine Fotos von Menschen, keine echten Namen oder Marken. Roans Bilder zeigen die Spielfigur.

## Teil 2: Funktionen

Die Schule soll antworten, wenn man etwas anfasst. Jede Funktion **hilft, verrät euch oder erschreckt**. Alle Zahlen sind Testwerte.

| Wo | Funktion |
|---|---|
| Alle Räume | Türen auf und zu. Langsam ist leise, im Rennen knallt sie. Lichtschalter: dunkel versteckt besser |
| Flure | Spinde öffnen: Kreide, ein Zettel oder ein Schreck. Trinkbrunnen gurgelt und lockt Roan. Man kann ihn absichtlich anstellen |
| 1a und 1b | Schwamm nehmen: wischt einmal eine rote Zeichnung von Roan weg. In 1b drehen die Kreidefiguren den Kopf, wenn keiner hinsieht |
| Foyer | Klassenfotos: Nach jeder Stunde ist ein Gesicht mehr zu sehen. Fundkiste: ein Fund pro Runde |
| Lehrerzimmer | Kaffeemaschine lärmt 8 Sekunden als Ablenkung. Postfach mit einem Hinweis zur nächsten Stunde |
| Naturwissenschaften | Zwei Gläser mischen: leuchtendes Glas als kurze Lampe, grüner Nebel als Versteck oder ein lauter Knall |
| Turnhalle | Ball werfen, er rollt und macht Lärm. Anzeigetafel zählt die Felder, die noch da sind |
| Musikraum | Klavier, Trommel, Metronom: Jeder Ton zeigt kurz Umrisse, aber Roan hört ihn |
| Kunstraum | Wer wegschaut und wieder hinsieht: Roan ist auf einem Bild näher. Auf dem letzten Bild ist er weg |
| Bibliothek | Ein Buch ziehen öffnet ein Regal als Abkürzung. Es schließt nach 20 Sekunden, und nie klemmt jemand fest |
| Direktorat | Selbst eine Durchsage machen, einmal pro Stunde: schickt Roan in einen anderen Raum |
| Innenhof | Läuft man das Hüpfspiel ganz durch, klingelt kurz die Pausenglocke und Roan bleibt 5 Sekunden stehen |

**So wird es gebaut:**

- Die Karte enthält weiter keine Skripte. Jedes Ding hat den Tag `Ding` und die Attribute `Art` und `Raum`. Die Logik liegt in `src/…/Schule/`.
- Bedienung genau wie in der Fabrik. Kein Knopf, der immer auf dem Bildschirm steht. Jede Aktion geht mit einem Tippen.
- Der Server entscheidet: Abstand, Tempo und Abklingzeit prüfen. Ein Spieler kann mit keinem Ding andere aussperren, einmauern oder stören.
- Alle sehen dasselbe. Nur kleine Blick-Effekte laufen auf dem eigenen Handy.
- Schreck ohne Blitzgewitter, nie öfter als einmal in 90 Sekunden. Lärm wirkt auf Roan über eine einfache Meldung `laerm(ort, staerke)`,
  die seine spätere Steuerung nur annehmen muss. Bis dahin ein Platzhalter.
- Das Malen, die vier Stunden und das Ende baut dieser Auftrag **nicht**. Nur die Anschlüsse vorbereiten.
- Alle Texte Deutsch und Französisch. Töne nur als Liste mit Ort, Zeitpunkt und Beschreibung, die Hauptsitzung baut sie.

## Darf nicht kaputtgehen

- Der Film in 1a nutzt die Tafel bei (−48; 6,2; 0,9), Plätze und Kamerawege aus `NachsitzenFilm.luau`. Dort nichts verschieben oder zustellen.
- In 1a muss die Ostwand bei Z 17 frei werden, dort geht die gemalte Tür auf. Das Plakat „HEFTABGABE“ umhängen.
- Alle 8 Stellen für gemalte Türen, die 36 Bodenfelder, Szenenkameras und alle Wege bleiben frei.
- Roan ist 3,8 Studs von der Wand entfernt sicher unterwegs. Zierteile dürfen seinen Weg nicht enger machen als jetzt.
- Tests nur ergänzen, nie abschwächen. Für jede Funktion ein Test: einzeln, zu viert, mit falschen Meldungen vom Handy.

## Ablauf

1. Vorher-Bild jedes Raums rendern.
2. **Muster:** Flur unten, Kunstraum und Naturwissenschaften fertig mit Details und Funktionen. Vorher- und Nachher-Bilder aus Augenhöhe, dazu kurz
   beschreiben, was man dort tun kann. Dann auf das Okay des Nutzers warten.
3. Danach die anderen Räume, nach jeweils drei Räumen pushen und Bilder zeigen.
4. Am Schluss die ganze Karte prüfen, Teile, Lichter und Dreiecke nennen und ehrlich aufschreiben, was nur in Roblox zu prüfen ist.

Jedes Bild vorher selbst ansehen. Sieht ein Raum noch leer, glatt oder kopiert aus, weiterarbeiten.
