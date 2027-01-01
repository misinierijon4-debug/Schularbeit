# Gemeinsame Regeln für neue Level

Gilt für jede neue Karte neben der Schokoladenfabrik. Der große Plan samt Regeln für
Szenen steht in `plan-vier-naechte.md`, dazu `plan-kirmes.md` (Hasan), `plan-nachsitzen.md` (Roan) und `plan-puppenhaus.md` (Rita). Mehrere Agenten arbeiten gleichzeitig. Deshalb bleibt jeder in seinen eigenen Dateien.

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

Für **Ritas Puppenhaus** gilt dasselbe mit dem Namen `puppenhaus` / `Puppenhaus`: Zweig `erijon/level-puppenhaus`, Ordner
`karte/puppenhaus/`, `src/shared/Level/Puppenhaus.luau` und so weiter. Ihr Modell kommt nach `figuren/rita/`.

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

## Animationen der Monster

Pläne: `animation-hasan.md` und `animation-roan.md`. Die Modelle samt Grundbewegungen kommen von den Modell-Agenten.
Die Animations-Agenten fangen an, wenn das Modell im Repo liegt, und bauen darauf auf.

| | Hasan | Roan |
|---|---|---|
| Zweig | `erijon/anim-hasan` | `erijon/anim-roan` |
| Haltungen, nur Mathematik | `src/shared/HasanPosen.luau` | `src/shared/RoanPosen.luau` |
| Effekte und Fangszene | `src/client/Monster/Hasan.luau` | `src/client/Monster/Roan.luau` |
| Zeiten und Zahlen | `src/shared/Level/HasanBewegung.luau` | `src/shared/Level/RoanBewegung.luau` |
| Tests | `tests/hasanposen.luau`, `tests/hasan/` | `tests/roanposen.luau`, `tests/roan/` |
| Vorschau bauen | `figuren/hasan/bewegung/` | `figuren/roan/bewegung/` |

- **Bewegt wird mit Code**, wie bei Alan (`MonsterPosen.luau`, `client/Monster/Figur.luau`): über `Motor6D.Transform` oder,
  falls das Modell ein Skelett hat, über `Bone.Transform`. Keine Roblox-Animationen hochladen. Animationen aus einer
  GLB-Datei dienen nur als Vorlage.
- **Alan bleibt genau, wie er ist.** `MonsterPosen.luau`, `Figur.luau`, `Jumpscare.luau` und `client/Monster/init.client.luau`
  nicht weiter ändern. Was zum Anschließen fehlt, steht in der PR. Das erledigt die Hauptsitzung.
- **Schnittstelle:** Der Server setzt am Modell `Zustand` und `ZustandSeit` (`workspace:GetServerTimeNow()`). Daraus
  rechnet jedes Handy dieselbe Haltung aus, also sehen alle dasselbe. Die Funktionen sind rein: gleiche Eingabe,
  gleiches Ergebnis, kein `math.random`. Unbekannter Zustand = Streife.
- **Fair bleibt fair:** Die Animation ändert weder Tempo noch Reichweite noch Fangzeit. Warnzeichen sind aus 40 Studs,
  im Dunkeln und ohne Ton zu erkennen.
- **Technik:** Füße rutschen höchstens 0,15 Studs und stecken nicht im Boden. Kopf und Hut bleiben beim Gehen unter
  8 Studs, notfalls geduckt. Kein Teil reißt ab, keine Hand geht durch das Gesicht. Übergänge 0,1 bis 0,25 Sekunden,
  außer ein harter Ruck ist gewollt.
- **Handy:** höchstens 0,5 Millisekunden je Bild und Monster, höchstens 40 Partikel gleichzeitig. Weiter als 90 Studs
  weg nur noch 10 Haltungen pro Sekunde.
- **Kein Stroboskop:** höchstens 3 helle Blitze pro Sekunde, kein rotes Flackern. Die Kamera dreht sich in Fangszenen
  höchstens 10 Grad und ist nach spätestens 2,5 Sekunden wieder frei, auch bei einem Fehler.
- **Kein Blut, keine Verletzung, keine Schmerzen** beim Gefangenen.
- **Zeigen:** Von jeder Bewegung ein kurzes Video (MP4, 30 Bilder pro Sekunde) in Spielbeleuchtung aus Augenhöhe und
  eines hell von der Seite. Dazu ein Bogen mit Einzelbildern, den der Agent selbst Bild für Bild prüft.
