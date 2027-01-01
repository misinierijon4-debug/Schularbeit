# Die letzte Vorstellung – Standproben

Schritt 1 zur Bildfreigabe. Die zehn Einzelbilder entstehen in Blender aus den Kamerawerten in
`src/shared/Level/KirmesFilm.luau`. Die Standproben legen noch keine Kamerafahrten oder Schnitte im Spiel fest.
Es gibt weder ein eingebettetes Video noch ein hochgeladenes Asset.

## Nachbauen

Aus dem Roblox-Projektordner arbeiten. Die folgenden **Kopien nur lokal** neben die Projektdateien legen.
Die beiden fremden Zweige bleiben unverändert.

- `karte/Kirmes.rbxm` aus `erijon/level-kirmes` (b841fa7) als `Kirmes.rbxm`.
- Aus `erijon/anim-hasan` (ea4c14f) den Inhalt von `figuren/hasan/Studio/` mit Hasan.gltf,
  Hasan.bin und den Farbtexturen. Die Vorschau nutzt keine Relief- oder Rauheitskarten.

Benötigt Blender 4.3 mit NumPy, liblz4, libzstd und DejaVu Sans Bold unter Linux.
Die Zahl nach -- ist die Breite, dahinter kommen die Bildnummern. Unter 601 Pixeln läuft eine schnelle Lichtprobe.

```sh
blender -b -t 8 -P karte/filmkirmes/probe.py -- 960 1 2 3 4 5 6 7 8 9 10
lune run tests/filmkirmes/standbilder
```

Der kleine Leser in karte.py versteht nur die hier benötigten Eigenschaften der lokalen, vertrauenswürdigen
Kartenkopie. Die Positionen der Karussellteile bleiben erhalten. Materialien, Dachkeile, Glühlampe und Licht
sind Annäherungen. Die Vorschau für zwei Gäste zeigt die rechte Silhouette mit Zylinder (Los 1).
Die Kopfdrehung setzt bei 41,20 s ein. Das Standbild bei 41,36 s zeigt das fertige Profil.

## Platzhalter und offene Punkte

- 1–2: Vorhang, Lichter, Gäste, Buden und beleuchtetes Riesenrad sind Filmdekoration. Das Karussell kommt aus der Karte.
- 3: Hasans Körper in Ruhehaltung. Der komplette Kopf, Kiefer, leuchtendes Auge und die Masken am Gürtel
  sind ausgeblendet. Haare und Hut ersetzen den Kopf. Kein Gesicht oder Foto wird gezeigt.
- 4–6: Hand, Zylinder, geschnitzte Maske, Publikum und Blick durch die Maske sind eigene Bühnenmodelle für die Bildprobe.
- 7–9: Schuhe, nasser Boden, Karte, Rahmen der Kasse, Vorhangwand, Spieler und Silhouetten sind Vorschauobjekte.
  Die Eintrittskarte zeigt beide Sprachen zusammen. Im Spiel soll die gewählte Sprache erscheinen.
- 10: Dieselbe Karussellgeometrie wie in Bild 2 mit hervorgehobener Einzelbirne.
- Noch offen nach Freigabe: bewegte Bühne in Luau, echte Spieler, Kamerabahnen, Farbübergänge, Tonliste,
  Untertitelsteuerung, Überspringen und kurze Fassung. Keine Verknüpfung mit dem Hauptspiel.
  Dann erst Sichtlinien, Kamerafreiheit, Teile- und Lichtgrenzen der Spielkulisse sowie Synchronität prüfen.
  Noch kein Studio- oder Handytest.
