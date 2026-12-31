# Map-Plan: Level 1, Schokoladenfabrik

Bauanleitung für den Agenten, der Karte und Spielablauf baut. Spielidee und Regeln stehen in `spielplan.md`.
Maße in Studs, eine Spielfigur ist etwa 5 hoch. Boden bei Y = 0, Norden ist -Z, Osten ist +X.

## Grundriss

```
            x=-80        x=-30         x=30         x=80
  z=-140      +------------+------------+------------+
              |  Kühlraum  = Kesselhalle=   Lager    |
  z=-70       +-----=------+-----=------+-----=------+
              | Formenraum = Fließband  =  Umkleide  |
  z=-20       +------------+-----=------+-----=------+
                           |  Eingang   = Stromraum  |
  z=30                     +---[TOR]----+------------+
```

| Raum | X von/bis | Z von/bis | Höhe | Stimmung und Inhalt |
|---|---|---|---|---|
| Eingang | -30 / 30 | -20 / 30 | 16 | Empfangstresen, zerrissene Plakate, umgekippte Stühle, Startpunkt |
| Stromraum | 30 / 80 | -20 / 30 | 12 | Sicherungskasten an der Ostwand, Rohre, Generatoren als Deckung |
| Umkleide | 30 / 80 | -70 / -20 | 12 | drei Reihen Spinde, Bänke, tropfende Dusche |
| Fließband | -30 / 30 | -70 / -20 | 16 | zwei lange Bänder, darüber Greifarme |
| Formenraum | -80 / -30 | -70 / -20 | 12 | Tische mit Gussformen, Presse mit goldenem Schlüssel |
| Kesselhalle | -30 / 30 | -140 / -70 | 40 | Kessel Nr. 13 in der Mitte, Stege auf Y = 14, zwei Treppen |
| Kühlraum | -80 / -30 | -140 / -70 | 12 | Nebel, bläuliches Licht, 8 Schokoladenstatuen |
| Lager | 30 / 80 | -140 / -70 | 20 | hohe Regale als Labyrinth, Gänge mindestens 7 breit |

**Türen** (8 breit, 10 hoch, Mittelpunkt X / Z):

| Verbindung | X / Z | Verbindung | X / Z |
|---|---|---|---|
| Haupttor (14 breit) | 0 / 30 | Fließband – Kesselhalle | 0 / -70 |
| Eingang – Fließband | 0 / -20 | Kesselhalle – Lager | 30 / -105 |
| Eingang – Stromraum | 30 / 5 | Kesselhalle – Kühlraum | -30 / -105 |
| Stromraum – Umkleide | 55 / -20 | Kühlraum – Formenraum | -55 / -70 |
| Umkleide – Fließband | 30 / -45 | Lager – Umkleide | 55 / -70 |
| Formenraum – Fließband | -30 / -45 | | |

Jeder Raum hat damit mindestens zwei Ausgänge. Einrichtung darf keinen Weg versperren.

## Aussehen

- Alte Fabrik: Backstein, rostiges Metall, gesprungene Fliesen, dunkle Holztüren.
- Farben: Dunkelbraun, schmutziges Beige, Rostrot. Warmes Licht nur an wichtigen Stellen.
- Schokolade läuft aus Rohren und Wänden, dazu Pfützen und kleine Handabdrücke.
- Sparsam Blutspuren (Schleifspuren, Handabdrücke), je Raum höchstens eine auffällige Stelle. Tag
  `Blut` setzen, damit „Weniger Grusel“ sie ausblenden kann.
- `Lighting`: Nacht, fast kein Umgebungslicht, `Atmosphere` mit Dunst. Vor dem Strom leuchten nur
  Notausgangsschilder, danach flackern einzelne Lampen.
- Höchstens etwa 5000 Teile, damit es auf dem Handy läuft. Alles Feste ist `Anchored`.

## Spielpunkte

Mit `CollectionService` markieren, damit der Code sie in jedem Level gleich findet:

| Tag | Anzahl | Wo |
|---|---|---|
| `SpielerStart` | 4 | Eingang |
| `Taschenlampe` | 4 | Empfangstresen |
| `SicherungPlatz` | 9 (3 werden gezogen) | Eingang, Stromraum, Umkleide, Fließband |
| `Sicherungskasten` | 1 | Stromraum |
| `ZutatPlatz` | je 3 für Kakao, Milch, Zucker (Attribut `Zutat`) | Lager, Kühlraum, Formenraum |
| `Kessel` | 1 | Kesselhalle |
| `Schluessel` | 1 | Formenraum |
| `Ausgang` | 1 | Haupttor |
| `Versteck` | 14, davon 6 in der Umkleide | alle Räume außer Eingang |
| `MonsterStart` | 1 | Kesselhalle |
| `MonsterWeg` | mindestens 3 je Raum | überall |

## Aufbau im Code

```
karte/bauen.luau            erzeugt karte/Fabrik.rbxm aus den Tabellen oben (Lune)
src/shared/Level/Fabrik.luau   Einstellungen von Level 1 (Aufgaben, Tempo, Monstername)
src/server/Runde.luau       Phasen, Aufgaben, Sieg und Niederlage
src/server/Monster.luau     Streife, Horchen, Jagd, Suche (PathfindingService)
src/server/Versteck.luau    Spinde
src/client/                 Taschenlampe, Ausdauer, Aufgabenanzeige, Herzschlag, Jumpscare
```

Nichts, was nur für die Fabrik gilt, gehört in die gemeinsamen Dateien. Punkte, Gegenstände und
Fangen entscheidet immer der Server, nie der Client.

## Schnittstelle zur Monsterfigur

Die Figur baut ein anderer Agent in `modelle/`. Der Code holt sie aus `ServerStorage.Monster.ChocoAlan`:

- `Model` mit `HumanoidRootPart` als `PrimaryPart`, `Humanoid` und beweglichen `Motor6D`-Gelenken
- schaut nach -Z, steht auf Y = 0, etwa 5,5 hoch und 2,5 breit

Bis sie fertig ist, einen schlichten Platzhalter mit gleichem Namen und Aufbau verwenden.

## Reihenfolge

1. **Testversion:** Eingang, Stromraum, Umkleide, Fließband. Übrige Türen verschlossen. Taschenlampe,
   3 Sicherungen, Verstecke, Monster jagt und fängt. Danach dem Nutzer zum Testen geben.
2. **Ganze Karte:** Kesselhalle, Lager, Kühlraum, Formenraum mit allen Aufgaben und der Flucht.
3. **Stimmung:** Licht, Nebel, Schreckmomente, Einstellung „Weniger Grusel“.
4. **Feinschliff:** Deutsch und Französisch, Handysteuerung, Schwierigkeit.

## Fertig ist ein Schritt, wenn

- `./pruefen.sh` ohne Fehler durchläuft,
- ein Test in `tests/` zeigt, dass alle Tags in der richtigen Anzahl da sind und jeder Punkt
  vom Start aus zu Fuß erreichbar ist,
- ein Grundriss-Bild von oben angesehen wurde und nichts überlappt oder im Boden steckt,
- `spiel.rbxlx` neu gebaut und dem Nutzer geschickt ist.
