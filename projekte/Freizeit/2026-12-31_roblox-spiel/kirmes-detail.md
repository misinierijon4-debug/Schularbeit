# Hasans Kirmes: super detailliert und super realistisch

Zuerst `CLAUDE.md`, `level-regeln.md`, `plan-kirmes.md`, `modelle_fabrik/README.md`, `karte/ansicht.py` und
`src/server/Ausstattung.luau` lesen. Maßstab sind das Museum (`karte/museum.luau`, `modelle_fabrik/museumsteile.py`) und die
Räume der Fabrik.

## Stand (PR #34, angesehen am 01.01.2027)

- **Behalten:** Grundriss, Wege, alle Marken, Drehteile und Tests. 1.112 Teile, davon 611 im Karussell.
- **Zu schwach:** Es gibt kein einziges modelliertes 3D-Teil. Die Pferde sind Zylinder und Kugeln mit einer Scheibe als
  Maske und sehen wie Spielzeug aus. Podest und Boden sind glatte Platten, das Dach ist leer, der Schriftzug ist flach. Die anderen
  neun Bereiche sind nur Rohbau.

## So wird es echt

1. `modelle_kirmes/` anlegen (Blender über Python, `bpy`) mit README wie in `modelle_fabrik`. Der Ordner gehört der Kirmes.
2. Echte Skulpturen mit Farb-, Normal- und Rauheitstextur: Lack bis aufs Holz abgeplatzt, Risse, Staub in den Vertiefungen, Rost
   an Schrauben, Wasserflecken. Höchstens 20.000 Dreiecke je Teil, jede GLB-Datei unter 20 MB, Namen überall eindeutig.
3. Einsetzen über das Attribut `Bauteil` wie in der Fabrik. Bis zum Hochladen steht dort ein ordentliches Ersatzteil.
   Kollision und Wege bleiben gleich. Nötige Änderungen an `Ausstattung.luau` nur in die PR schreiben.

## Karussell als Muster

- Drei verschiedene Pferde im Galopp, wie handgeschnitzte Karussellpferde um 1900: Muskeln, Mähne, Sattel, Zaumzeug. Die
  Holzmasken wirken nachträglich aufgeschnallt, jede hat ein anderes Gesicht.
- Gedrehte Messingstangen. Mittelsäule mit Schnitzrahmen, blinden Spiegeln und alter Orgel mit kleinen Figuren.
- Dach mit Balken, Stoffbahnen, Giebelschilden und einer Lichterkette, deren meiste Lampen kaputt sind.
- Dielenboden mit Fugen, Nägeln und Laufspuren. Schriftzug aus plastischen Buchstaben, auf Deutsch und Französisch.
- Davor: nasser Kies, Matsch mit Reifenspuren, Pfützen, Laub, Kabelbrücken, zertretene Tickets, ein einzelner Luftballon.
- Licht: sehr dunkel, kalter Mond gegen wenige warme Glühbirnen, Nebel. Die Formen bleiben trotzdem erkennbar.

Danach alle anderen Bereiche in derselben Qualität, jeder mit seinem Hingucker als eigener Skulptur. Erst das Große, dann
mittlere Gegenstände, dann Kleinkram und Schmutz. Nichts wirkt kopiert: Drehung, Größe, Farbe und Schaden variieren.

## Grenzen

Es gilt `level-regeln.md`, dazu: unter 600.000 Dreiecke in der ganzen Karte, Texturen nur mit CC0-Lizenz und Quelle in der README.

## Ablauf

1. Den jetzigen Zustand als Vorher-Bild rendern.
2. Ein einzelnes Pferd bauen, mit historischen Karussellpferden vergleichen und überarbeiten, bis es überzeugt.
3. Karussell und Platz davor fertig bauen. Jedes Bild selbst prüfen: aus Augenhöhe, nah, von weitem, mit Lampe und hell.
   Sieht man noch einfache Blöcke, Zylinder oder schwebende Teile, weiterarbeiten.
4. Vorher- und Nachher-Bilder zeigen, Okay abwarten. Danach die restlichen Bereiche, nach jedem ein Bild.
5. `./pruefen-kirmes.sh` bleibt grün, ohne Tests abzuschwächen.
