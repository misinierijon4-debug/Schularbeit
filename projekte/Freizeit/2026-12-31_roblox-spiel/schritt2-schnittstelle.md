# Schritte 2 bis 4 der Kirmes: Wie neue Fahrgeschäfte andocken

Ergänzt `schritt1-schnittstelle.md` (lies die zuerst, sie gilt weiter). Spielidee: `plan-hasan-show.md`, die Ergänzung oben geht vor.

## Neuer Ablauf

Film → **Nacht**: Drei Fahrgeschäfte sind offen und leuchten, jedes gibt einen Chip. Die Wurfbude braucht vorher Bälle im Korb, die anderen sind sofort spielbar.
Liegt ein Chip da, hebt ihn einer auf, er zählt sofort für alle (`Chips` 0 bis 3). Dazwischen jagt Hasan wie bisher, mit schwarzer Karte.
Drei Chips → **Finale**: Stopptanz am Karussell. Schlüssel geholt → **Flucht**: Lichter aus, Hasan jagt, das Haupttor öffnet sich in 12 Sekunden, raus.
Der Automat am Riesenrad entfällt.

## Neue Attribute an der Karte

`Chips`, `ChipsZiel`; `Scooter`, `Geist`, `Rad`, `Bude` = `Aus` (diese Runde nicht dabei), `Zu`, `Offen`, `Laeuft`, `Fertig`; dazu `ScooterStand`, `GeistStand`, `RadStand`, `BudeStand` (0 bis 1). `Phase` bekommt `Finale`.
Am Spieler: `Fahrt` = `""` oder `Scooter`/`Geist`/`Rad`, solange er mitfährt. Das setzt die Runde aus `dabei(p)`.

## Server-Modul eines Fahrgeschäfts: `src/server/Kirmes/<Name>.luau`, `M.neu(o) -> api`

`o` wie bei der Wurfbude (`karte, eltern, zufall, jetzt, alle, wurzel, sende, ton, setze, laerm, hasanZeig, hasanWeg, fertig(ort)`), dazu:
- `hasanFrei() -> bool`: Jagt er gerade jemanden? Dann darf das Fahrgeschäft ihn nicht ausleihen, sondern kommt ohne ihn aus oder wartet kurz. Nach `hasanZeig` gehört er dem Fahrgeschäft bis `hasanWeg()`. `hasanZeig` darf jeden Takt mit neuem CFrame gerufen werden, um ihn zu bewegen.
- `fang(p)`: Das Fahrgeschäft hat ihn verloren, er sitzt danach im Zelt. Sparsam benutzen.

`api`:
- `oeffne()`: ab jetzt spielbar. Vorher steht alles dunkel da.
- `angebot(p, ort) -> ""|Aktion`: was der eine Knopf für diesen Spieler hier tut (auch während der Fahrt). Neue Aktionsnamen mit dem Namen des Fahrgeschäfts beginnen lassen (`ScooterRein`, `GeistWeiche` …).
- `druck(p, aktion)`, `halten(p, bool)`.
- `eingabe(p, wert)`: Nachricht `Fahrt` vom Handy, zum Beispiel Lenkrichtung. Immer streng prüfen (Typ, Größe, keine Zahl).
- `dabei(p) -> bool`: fährt gerade mit. Solange ist er vor der freien Jagd sicher, kann sich nicht verstecken und keine Karte bekommen. Wer die Karte trägt, darf nicht einsteigen.
- `verlasse(p)`: wird gerufen, wenn er geht, gefangen wird oder neu erscheint. Danach darf nichts an ihm hängen bleiben (Verankerung, Gewicht, Kollision).
- `schritt(dt)` jeden Takt (etwa 20-mal je Sekunde), `ende()` räumt alles auf, auch mittendrin; danach geht `neu()` wieder.

Alle Bewegungen rechnet der Server ohne Roblox-Physik (Attribut `Lage` als CFrame am bewegten Modell), das Handy bewegt weich dorthin. Spieler im Wagen: Wurzel verankert, der Server setzt sie mit, das Handy zieht den eigenen Körper weich nach.

## Client-Modul: `src/client/Kirmes/<Name>.luau`, `M.neu(k) -> { bild(dt, phase, t), post(name, daten) }`

Nachrichten eines Fahrgeschäfts heißen wie das Fahrgeschäft (`sende("Scooter", { art = … })`). Eigene Anzeige nur, solange man mitfährt, in einer eigenen ScreenGui, sonst leer.
Der eine Aktionsknopf gehört `Nachtschirm`: Beschriftung und Symbol eines neuen Aktionsnamens dort in der vorhandenen Tabelle ergänzen (nur anfügen), Texte in `Nachttexte.luau` auf Deutsch **und** Französisch.

## Finale: `src/server/Kirmes/Stopptanz.luau`, `M.neu(o) -> { start(), schritt(dt), verlasse(p), ende(), angebot, druck }`

`o` wie oben, `fang(p)` für alle, die sich in der Stille bewegen, `geschafft()` sobald jemand den Schlüssel hat. Hasan gehört im ganzen Finale dem Modul.
Attribute: `Tanz` = `""`, `Musik`, `Stottern`, `Stille`; `TanzSeit`, `TanzBis` (Serverzeit).

## Qualität

- 45 bis 70 Sekunden je Fahrgeschäft (Finale 35 bis 50), in 10 Sekunden ohne Lesen verstanden, nie länger als 5 Sekunden einen Knopf halten, niemand steht nur daneben. Allein und mit 2 bis 4 spielbar.
- Sehr dunkel, Ich-Perspektive, gruselig, freier Bildschirm, kein schnelles Blitzen, kein Blut, keine Verletzungen. Echte vorhandene Töne (`Geraeusch`, `ToeneZeiten`, `MusikZeiten`). Keine neuen Uploads.
- Vorhandene 3D-Teile verwenden (`Ausstattung.luau` tauscht Bauteile später aus; „Platz“ behalten, importierte Teile sind dort schon ausgeglichen). Feste Kollisionsteile der Karte nicht verschieben, sonst stimmt `Netz.luau` nicht.
- Test in `tests/kirmesspiel/<name>.luau` mit mittelmäßigen Testspielern: Dauer, Abbruch in jedem Abschnitt, Weggehen, Unsinn vom Handy, zwei Runden hintereinander, Handy-Modul. Höchstens eine Minute Laufzeit.

## Dateien

| Wer | Dateien |
|---|---|
| Hauptsitzung | `Runde`, `Jaeger`, `Karte`, `Start.luau`, `Blick.luau`, Stromausfall, Puppen, `tests/kirmesspiel/{jagd,regeln,handy,nacht,spieler,welt}` |
| Helfer 1 | `Scooter.luau` (Server, Client), danach `Geist.luau` |
| Helfer 2 | `Stopptanz.luau` (Server, Client), danach `Rad.luau` |
| Beide | in `Nachtschirm`, `Nachttexte`, `Ansagen` nur eigene Zeilen anfügen |
