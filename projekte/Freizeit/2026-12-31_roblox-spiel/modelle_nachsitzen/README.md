# 3D-Teile für „Roans Nachsitzen“

`Schulteile.glb` enthält 15 modellierte 3D-Bauteile für die gesamte Schule – alle mit selbst gebackenen
Farb-, Rauheits-, Metall- und Normalenkarten. Kein Teil hat mehr als 20.000 Dreiecke, die gesamte Datei
bleibt deutlich unter 20 MB.

**Ohne Import läuft die Karte trotzdem sofort:** Jede Stelle hat einfache Roblox-Ersatzteile und das Attribut
`Bauteil` (genau wie in `modelle_fabrik/`).

## Enthaltene Teile

1. `Schulbaum` – knorriger toter Hofbaum mit Wurzeln und krummen Ästen (Innenhof)
2. `Schulranzen` – alter Leder-Schulranzen mit Klappe, Riemen und Messingschnallen
3. `Schultisch` – Doppelschultisch mit Stahlrohrgestell, Buchfach, Heft und Bleistift
4. `Schulstuhl` – Schulstuhl mit gebogener Schichtholzlehne und Stahlrohrbeinen
5. `Kreidefigur` – sitzende, leicht nach vorn gebeugte Kreidefigur (Klassenzimmer 1b & Musikraum)
6. `Schulskelett` – anatomisches Lehrskelett auf Rollständer mit schiefer roter Krawatte (Naturwissenschaften)
7. `Laborglas` – Stativ mit Rundkolben, Erlenmeyerkolben und gebogenem Glasrohr (Naturwissenschaften)
8. `Schulklavier` – schwarzes Schulklavier mit geöffnetem Deckel, Tastatur und Messingpedalen (Musikraum)
9. `Staffelei` – dreibeinige Holzstaffelei mit gespannter Leinwand (Kunstraum)
10. `Heftberg` – chaotischer Stapelberg aus Schulheften unter Roans Pult (Lehrerzimmer)
11. `Schulmikrofon` – altes 50er-Jahre-Durchsagemikrofon mit Chrombügel und Spiralkabel (Direktorat)
12. `Fluruhr` – doppelseitige Bahnhofsuhr aus Eisen und Messing mit Wandausleger (Flur unten)
13. `Schulspind` – detailliertes Metall-Spindblatt mit Lüftungslamellen und Griff (Flur unten & oben)
14. `Schulvitrine` – antike Holzvitrine mit Kranz, Samtböden, Pokalen und Fotorahmen (Foyer)
15. `Kletterseil` – dickes geflochtenes Turnhallen-Kletterseil mit Knoten und Deckenhaken (Turnhalle)

## Kleinteile in `Detailteile.glb`

68 weitere Teile, die die Räume füllen. Gleiche Regeln: selbst gebacken, höchstens 20.000 Dreiecke je Teil, Datei unter 20 MB.

- **Überall:** Türblatt, Varianten von Schultisch und Stuhl, Papierkorb, Heizkörper, lose Blätter, Wandschäden
- **Flure:** Spindblätter mit Beulen und Aufklebern, Spindinhalt, Trinkbrunnen, Feuerlöscher, Jacken, Turnbeutel, Hausschuhe,
  Putzeimer, Pinnwand, fünf Kinderbilder, zwei Klassenfotos
- **Kunstraum:** sieben Bilder von Roan, Farbspritzer, Farbeimer, Trockenregal, Bilderleine, Tonfiguren, Tonkopf, verhüllte
  Statue, Pinselgläser, Becken, Leinwände, Hocker, Schuhabdruck
- **Naturwissenschaften:** Mikroskop, Waage, Planetenmodell, Gashahn, Brenner, Präparate, Flaschen, Brandfleck, Scherben,
  Ranken, Lehrtafeln, Dreibein, Laborkittel

Wandteile haben ihren Rücken bei Z = 0 und zeigen nach +Z, stehende Teile haben ihre Füße bei Y = 0. Die Namen bestehen nur
aus Buchstaben, weil `Ausstattung.luau` Ziffern am Ende abschneidet. Größe, Mitte und Dreiecke aller Teile schreibt das Skript
selbst nach `karte/nachsitzen/masse/`.

Die Glasteile (Türscheiben, Präparategläser, Kolben, Becher) baut die Karte aus Roblox-Glas dazu.

## Einbau in Roblox Studio (später in Etappe 3)

1. `modelle_nachsitzen/Schulteile.glb` und `modelle_nachsitzen/Detailteile.glb` je einmal in Roblox Studio als Modell hochladen (nicht in Etappe 1).
2. Die neuen Asset-IDs in `src/server/Ausstattung.luau` bei `MODELLE` als neue Zeilen eintragen (Hinweis in der PR).
3. `Ausstattung.luau` tauscht danach alle Teile mit dem passenden `Bauteil`-Attribut automatisch aus.

## Neu erzeugen

Braucht `pip install bpy pillow scipy numpy`.

```bash
cd modelle_nachsitzen
python roanbilder.py Roan_Bewegt.glb bilder  # Bilder unserer Spielfigur; die GLB liegt auf erijon/anim-roan
python zeichnungen.py bilder           # Kinderbilder, Klassenfotos, Aushänge, Lehrtafeln, Aufkleber
python schulteile.py Schulteile.glb
python detailteile.py Detailteile.glb  # dauert einige Minuten; einzelne Teile: Funktionsnamen anhängen
```

## Texturen & Lizenz

Alle Formen, Texturen und Bilder sind selbst berechnet, ohne fremde Fotos, Vorlagen oder Dateien. Die Klassenfotos und
Kinderbilder sind gemalt und zeigen keine echten Menschen. Auf den Bildern im Kunstraum ist die Spielfigur Roan zu sehen.
