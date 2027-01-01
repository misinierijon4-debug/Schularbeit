# Gemeinsame Regeln für neue Level

Gilt für jede neue Karte neben der Schokoladenfabrik. Die Pläne stehen in `plan-kirmes.md` (Hasan) und
`plan-nachsitzen.md` (Roan). Mehrere Agenten arbeiten gleichzeitig. Deshalb bleibt jeder in seinen eigenen Dateien.

## Wem gehört was

| | Kirmes | Nachsitzen |
|---|---|---|
| Zweig | `erijon/level-kirmes` | `erijon/level-nachsitzen` |
| Kartenbau | `karte/kirmes/` | `karte/nachsitzen/` |
| fertige Karte | `karte/Kirmes.rbxm`, Model `Kirmes` | `karte/Nachsitzen.rbxm`, Model `Nachsitzen` |
| Zahlen | `src/shared/Level/Kirmes.luau` | `src/shared/Level/Nachsitzen.luau` |
| Texte Deutsch → Französisch | `src/shared/Level/KirmesTexte.luau` | `src/shared/Level/NachsitzenTexte.luau` |
| Testbau | `kirmes.project.json` | `nachsitzen.project.json` |
| Tests und Prüfskript | `tests/kirmes/`, `pruefen-kirmes.sh` | `tests/nachsitzen/`, `pruefen-nachsitzen.sh` |
| Monster | `figuren/hasan/` (baut ein anderer Agent) | `figuren/roan/` (baut ein anderer Agent) |

Alles andere ist tabu, auch `default.project.json`, `pruefen.sh`, `spiel.rbxlx`, `Sprache.luau` und der Code der Fabrik.
Braucht ihr dort eine Änderung, schreibt sie in die PR. Werkzeuge aus `karte/werkzeug.luau`, `karte/raumwerk.luau` und
`karte/anbauwerkzeug.luau` darf man benutzen, aber nicht ändern.

## Etappen

1. **Karte:** fertig gestaltet, begehbar, mit allen Marken. Keine Spielregeln. Danach Bilder zeigen und auf das Okay
   des Nutzers warten.
2. **Spielregeln, allein und zu zweit:** Aufgaben, Monster, Fangen, Befreien, Ende.
3. **Einbau:** Level in der Lobby auswählen, Ton, Vorspann, Veröffentlichen. Das macht die Hauptsitzung.

## So kommt die Karte später ins Spiel

- Alle Level liegen im selben Roblox-Ort. Die neuen Karten ruhen in `ServerStorage.Karten`. Der Server holt nur die
  gewählte nach `workspace`. So laden Handys nie mehr als eine Karte.
- Deshalb enthält die Karte **keine Skripte**. Was sich bewegt oder bedient wird, bekommt eine Marke (Tag) oder ein Attribut.
- Der Mittelpunkt liegt bei (0, 0, 0). X ist Osten, Z ist Süden, Y ist oben. Alle Maße in Studs.
- Jeder Raum ist ein eigenes Model direkt unter der Karte, mit dem Raumnamen aus dem Plan.
- Jedes Teil ist verankert. Zierteile haben `CanCollide`, `CanTouch` und `CanQuery` aus.

## Maße und Grenzen

- **Ziel 6.000 Teile, Obergrenze 9.000**, gezählt mit allem, was gleichzeitig zu sehen ist. Die Grenze nicht selbst erhöhen.
- Höchstens 40 Lichter, höchstens 12 davon mit Schatten.
- Springen ist ausgeschaltet. Stufen höchstens 1 Stud hoch, Treppen höchstens 35 Grad.
- Türen mindestens 6 breit und 9 hoch, Gänge mindestens 12 breit. Das Monster ist für die Wegsuche 2 breit (Radius) und 8 hoch.
- Gehen 13, Rennen 26, Schleichen 7 Studs pro Sekunde. Quer durch die Karte soll man höchstens 15 Sekunden rennen.
- **Keine Sackgasse ohne Ausweg:** Jeder Raum hat zwei Ausgänge oder ein Versteck. Aus jedem Gebiet führt ein Rundweg.
- StreamingEnabled bleibt aus.

## Aussehen

- Maßstab ist die Fabrik (`CLAUDE.md` in diesem Ordner): realistisch, sehr dunkel, Licht kommt fast nur von der Lampe.
  Jeder Raum hat **einen eigenen Hingucker**. Keine glatten Kisten als Endergebnis.
- Kein Blut nötig. Keine Körperteile, keine verletzten Kinder, keine echten Waffen.
- Keine echten Marken, Schulnamen, Fotos oder Nachnamen. Hasan und Roan sind hier nur Figurennamen.
- Schilder möglichst als Bild. Steht doch Text darauf, ist er ein Schlüssel aus der Textdatei des Levels.
- Nichts bei Roblox hochladen, auch keine Bilder oder Modelle. Neue Bilder immer erst dem Nutzer zeigen: Roblox hat
  schon ein Bild abgelehnt und das Konto verwarnt.

## Prüfen

- Ein Test baut die Karte und prüft: Teilezahl, alles verankert, jede Marke in der richtigen Zahl, alle Marken zu Fuß
  vom Start erreichbar (Spieler 3 breit und 5,5 hoch, Monster 4 breit und 8 hoch), zwei Ausgänge oder Versteck je Raum.
  Vorbild: `tests/positionen.luau` und `tests/anbau.luau`.
- Für die Kontrolle mit eigenen Augen: `karte/ausgeben.luau` und `karte/ansicht.py`. Mindestens ein Bild von oben und
  eines aus Augenhöhe je Raum, einmal mit Lampe und einmal hell. Alle Bilder selbst ansehen und Fehler beheben.
- Ehrlich aufschreiben, was nur hier und nicht in Roblox geprüft ist.
