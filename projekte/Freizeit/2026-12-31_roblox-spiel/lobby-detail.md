# Neue Lobby: vier Aufzüge, vier Nächte

**Ergänzung:** Die Nächte werden nacheinander freigeschaltet. `plan-freischalten.md` geht vor.

Vom Nutzer am 01.01.2027 entschieden. Zuerst lesen: `CLAUDE.md` (auch die in diesem Ordner), `plan-lobby-und-duo.md`, `plan-vier-naechte.md`,
`level-regeln.md`, dazu `karte/lobby.luau`, `src/server/Lobby.luau`, `Reise.luau`, `Reisedaten.luau`, `Betriebsart.luau`, `Ankunft.luau`,
`src/shared/Portalregeln.luau`, `src/client/Lobby.luau`, `tests/lobby.luau`, `tests/lobbybild.luau`. Für die Testtür die PR #40 (`erijon/kunststunde`).

## Zweig und Dateien

- Start von `erijon/eloquent-planck-vxrxfa`, neuer Zweig `erijon/lobby-naechte`, Entwurfs-PR gegen `erijon/eloquent-planck-vxrxfa`.
- Dieser Auftrag darf das fertige Spiel ändern, aber nur, was Lobby, Reise und Auswahl der Nacht betrifft: die oben genannten Dateien, neue Dateien
  dazu, `init.server.luau`, `init.client.luau`, `Sprache.luau` (nur neue Texte), `default.project.json`, `pruefen.sh` und `spiel.rbxlx`.
- Karten, Figuren und Filme von Kirmes und Schule gehören anderen Agenten. Nichts davon ändern oder einbauen.
- **Die Fabrik spielt sich danach genau wie vorher.**

## Stand (angesehen am 01.01.2027)

893 Teile. **Behalten:** Hof vor Werk 13 nach dem Regen, Alans Schatten im Fenster, warme Lampen, Regeln und Zeiten der Aufzüge.
**Schwach:** Alle vier Aufzüge sehen gleich aus. Der Boden besteht aus großen glatten Platten, die Pfützen sind schwarze Scheiben. Der Hof ist
leer, und beim Warten gibt es nichts zu tun.

## Die vier Aufzüge

Von links nach rechts. Jeder Aufzug ist ein eigenes kleines Bühnenbild, das man vom Start aus sofort unterscheidet, auch ohne Lesen und
ohne Farben zu erkennen. Aus jedem quillt ein Stück seiner Welt in den Hof.

| Nr. | Nacht | Aussehen | Zustand |
|---|---|---|---|
| 1 | Fabrik (Choco-Alan) | rostiger Lastenaufzug, Schokolade läuft über die Schwelle, Handabdrücke | offen |
| 2 | Hasans Kirmes | rot-weiße Zeltplane, kaputte Glühbirnen, Kassenhäuschen, Zylinder auf einem Haken, leise Drehorgel | bald |
| 3 | Roans Nachsitzen | alte Schultür in einer Tafelwand, Kreidestriche kriechen über den Ziegel, ein Kinderstuhl davor | bald |
| 4 | Ritas Puppenhaus | viel zu kleine Haustür in Puppenhausfassade, Spitzengardine, innen brennt Licht | bald |

- Für den fünften Aufzug („Die letzte Nacht“) nur eine zugemauerte Stelle mit vier leeren Fächern in Form einer Schokoladentafel. Keine Funktion.
- **Geschlossen heißt:** Gitter zu, Schild „Bald geöffnet“ / „Bientôt ouvert“, man kann nicht einsteigen und nicht hineinfallen. Wer näher kommt, erlebt eine
  Kleinigkeit: Hasans Hut dreht sich, an der Tafel entsteht ein Strich, hinter Ritas Gardine geht das Licht aus.
- Über jedem offenen Aufzug stehen Name, Spielerzahl und Restzeit. Der Name steht auf Deutsch und Französisch in der gewählten Sprache.
- Ist ein Aufzug voll oder gerade abgefahren, steht dort, wann er wieder da ist. Wartezeit so kurz wie möglich.
- Kein Bild und kein Gesicht echter Menschen. Nur die Figuren andeuten, sie sollen eine Überraschung bleiben.

## Der Hof

- Nasses Kopfsteinpflaster, unregelmäßige Pfützen mit Spiegelung, Laub, Dampf aus dem Gully, tropfende Rinne, alte Plakate.
- Beim Warten etwas zu tun, für alle gleich sichtbar: eine Dose zum Kicken, ein Lichtschalter, der die Hoflampen kurz flackern lässt, eine Bank zum Sitzen.
  Höchstens drei Dinge, dafür gut.
- Alle 60 bis 120 Sekunden ein kleiner Gruselmoment im Hintergrund (Alans Schatten verschwindet und steht in einem anderen Fenster). Kein
  Jumpscare in der Lobby und kein Stroboskop.
- Heft, Startpunkte und Sprachfenster bleiben. Höchstens 2.500 Teile, 20 Lichter, 4 davon mit Schatten.
- Neue 3D-Modelle sind erlaubt (`modelle_lobby/`, Muster `modelle_fabrik/`), mit ordentlichem Ersatz aus Roblox-Teilen. Hochgeladen wird nichts, deshalb muss
  die Lobby **mit den Ersatzteilen schon gut aussehen**.

## Auswahl der Nacht

- Neue Datei `src/shared/Naechte.luau`: je Nacht Schlüssel, Name, `offen`, Karte. **Eine Nacht öffnen heißt später: eine Zeile ändern** und die Karte
  samt Startmodul eintragen. Lobby, Reise und Start lesen nur von dort.
- Alle Nächte liegen im selben Ort. Nicht gewählte Karten liegen in `ServerStorage.Karten`, der Server holt nur die gewählte nach `workspace`.
- Die gewählte Nacht reist in den Reisedaten mit. Die sind fälschbar: Nur bekannte und offene Nächte annehmen, sonst Fabrik. Alle in der
  Gruppe landen in derselben Nacht, auch wenn die Daten sich widersprechen oder jemand später kommt.
- Nach der Runde geht es zurück in die Lobby. „Nochmal“ bleibt in derselben Nacht.
- Gekaufte private Server und Studio funktionieren weiter.

## Testtür „Kunststunde“

- Eine kleine Seitentür im Hof, Schild „Test: Kunststunde“ / „Essai : cours de dessin“. 1 bis 4 Spieler, dieselben Regeln wie die Aufzüge, eigener Server.
- Code und Karte aus `erijon/kunststunde` zusammenführen und wie in PR #40 unter „Weg B“ anschließen. Taschenlampe, Alan, Anzeigen und Töne der Fabrik
  laufen dort nicht. Nach dem Ende zurück in die Lobby, und man kommt auch mittendrin wieder heraus.
- Mit einer Zeile in `Naechte.luau` abschaltbar.

## Prüfen

- `./pruefen.sh` bleibt vollständig grün, kein Test wird abgeschwächt. `pruefen-kunststunde.sh` auch.
- Neue Tests: geschlossene Aufzüge nehmen niemanden mit, jede Nacht lädt nur ihre Karte, gefälschte Reisedaten, zwei Gruppen gleichzeitig, Nachzügler,
  Aussteigen kurz vor der Abfahrt, Fehler beim Serverwechsel, Testtür hin und zurück.
- Jeder Aufzug ist vom Start aus frei sichtbar und zu Fuß erreichbar. Texte passen auf ein kleines Handy im Querformat.
- Bilder aus Augenhöhe: vom Start, vor jedem Aufzug und vor der Testtür, dazu vorher und nachher. Alle selbst ansehen.

## Ablauf

1. Aufzug 1 und 2 samt Pflaster davor als Muster bauen, Bilder zeigen und auf das Okay des Nutzers warten. Technik (Auswahl der Nacht, Testtür) in der
   Zwischenzeit fertig bauen und testen.
2. Nach dem Okay der Rest der Lobby.
3. Alles prüfen, `spiel.rbxlx` bauen, pushen. **Veröffentlichen macht die Hauptsitzung**, sie prüft vorher noch einmal.
