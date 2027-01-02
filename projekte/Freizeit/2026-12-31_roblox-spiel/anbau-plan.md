# Plan: Alter Flügel und Schokoladenkeller

Die Fabrik wird etwa doppelt so groß. Maße in Studs, Norden ist oben (-Z), wie in `map-plan.md`.
Gebaut wird alles in `karte/anbau.luau`. In `karte/bauen.luau` ändern sich nur die vier Wände an den Verbindungen.

## Grundriss

```
 x=-230      -190        -160                    -80           -30          30          80
  +-----------+-----------+-----------------------+-------------+-----------+-----------+ z=-140
  |  Keller   = Rampe A   =  Versuchslabor        =  Kühlraum   = Kessel-   =  Lager    |
  |  Y=-14    ~ Rutsche   ~                       |             |  halle    |           |
  |  ||       +-----------+--------- = -----------+             |           |           | z=-90
  |  || Fluss = Pumpen-   |  Verpackungshalle     +-----=-------+-----=-----+-----=-----+ z=-70
  |  ||       = raum      |  Regal-Labyrinth      |  Formenraum = Fließband = Umkleide  |
  |  ||       = Rampe B   =                       ~             |           |           |
  |  ||       = Gewölbe   |        Galerie, Treppe|             |           |           |
  +-----------+-----------+----=------=-----------+-------------+-----=-----+-----=-----+ z=-20
                          | Treppen-  | Büro Y=12 ~  Museum     |  Eingang  = Stromraum |
                          | haus      +----=------+             |           |           | z=6
                          |      Treppe zum Büro  =             =           |           |
                          +-----------------------+-------------+--[TOR]----+-----------+ z=30

  =  Durchgang für alle, 8 breit und 10 hoch       ~  Lüftung, nur für Spieler, 5 breit und 6,3 hoch
```

## Räume

| Raum | Erkennbar an | Überraschender Moment |
|---|---|---|
| Besuchermuseum | dunkelrote Wände, Vitrinen, Kassenhäuschen, Kordeln | Das „größte Schokoladen-Ei der Welt“ ist von innen aufgebrochen. Riesige Fußspuren führen weg. |
| Treppenhaus | grüner Ölanstrich, große Treppe, Brücke | Garderobe: An jedem Haken hängt noch eine Schultasche. |
| Büro des Direktors | dunkles Holz, Schreibtisch, Fenster auf die Halle | Hinter dem Bücherregal führt ein Schacht direkt ins Museum. |
| Verpackungshalle | hohe Regale, riesige Figuren in Folie | Eine der Folienfiguren steht wie Alan. |
| Versuchslabor | weiße Kacheln, Glastanks, Tafeln | Ein Tank ist leer, das Glas liegt außen. |
| Schokoladenkeller | nasser Stein, niedrige Gewölbe, Schokoladenfluss | Alan kann durch den Fluss waten. Man sieht ihn erst spät. |

## Rundwege

- Eingang – Museum – Treppenhaus – Verpackung – Labor – Kühlraum – Kesselhalle – Fließband – Eingang
- Treppenhaus – Büro – Galerie – Verpackung – Treppenhaus
- Verpackung – Rampe B – Keller – Rampe A – Labor – Verpackung
- Abkürzungen nur für Spieler: Formenraum – Verpackung, Büro – Museum, Labor – Keller

## Regeln beim Bauen

- Alans Wege haben mindestens 9 Höhe und Platz für Radius 2. Höhenunterschiede sind schräge Ebenen, nie Sprünge.
- Die Lüftungen sind innen 5 breit und mindestens 6,3 hoch: Spieler laufen aufrecht durch, Alan (8,5) passt nicht hinein.
- Der Fluss liegt 0,45 tiefer als der Boden und ist begehbar, damit niemand stecken bleibt. Drei erhöhte Stege sind für
  spätere Gefahren gedacht (klebriger Boden, Schokoladenwelle).
- Höchstens 4.000 zusätzliche Teile, zusammen mit der alten Fabrik.

## Unsichtbare Marken

| Tag | Zweck |
|---|---|
| `DosenPlatz` | Blechdose zum Ablenken |
| `BatteriePlatz` | Batterie für die Taschenlampe |
| `ZettelPlatz` | 8 Zettel des Nachtwächters, 5 im Anbau und 3 in alten Räumen |
| `WellenRohr` | hier kommt die Schokoladenwelle heraus, die Vorderseite der Marke zeigt in den Raum |
| `Lueftung` | Mitte einer Lüftung, sie darf für Alan nie erreichbar sein |

Die Marken haben das Attribut `Raum`. `SicherungPlatz`, `ZutatPlatz`, `Versteck`, `MonsterWeg` und `Schatten`
funktionieren wie bisher.

## Reihenfolge

1. Alle Räume begehbar, mit Tests. 2. Museum fertig ausgebaut. 3. Rückmeldung des Nutzers. 4. Die übrigen Räume.
