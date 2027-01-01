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

## Einbau in Roblox Studio (später in Etappe 3)

1. `modelle_nachsitzen/Schulteile.glb` einmal in Roblox Studio als Modell hochladen (nicht in Etappe 1).
2. Die neue Asset-ID in `src/server/Ausstattung.luau` bei `MODELLE` als neue Zeile eintragen (Hinweis in der PR).
3. `Ausstattung.luau` tauscht danach alle Teile mit dem passenden `Bauteil`-Attribut automatisch aus.

## Neu erzeugen

```bash
blender --background --python-exit-code 1 --python modelle_nachsitzen/schulteile.py -- modelle_nachsitzen/Schulteile.glb
```

## Texturen & Lizenz

Alle Formen und Texturen in `Schulteile.glb` sind zu 100 % selbst berechnet (prozedural in `schulteile.py`,
ohne fremde Fotos, Vorlagen oder externe Dateien).
