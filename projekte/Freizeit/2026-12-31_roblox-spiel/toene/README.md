# Geräusche für Choco-Alan

Alle 18 Geräusche stecken in **einer** Datei: `ChocoAlanToene.ogg` (2:21 min, 1,3 MB).

Hochgeladen als Audio 96493876260261, eingetragen in `src/shared/Toene.luau`. Bei einer neuen Fassung
erneut hochladen und dort die neue Nummer eintragen.

## Was wann spielt (`src/client/Klang.client.luau`)

| Geräusch | Wann |
|---|---|
| Fabriknacht | immer leise: Brummen, Wind, knarrendes Metall, ganz fernes Kinderlachen |
| Atem | aus Choco-Alan heraus, bei der Jagd schneller |
| Schritt 1–4 | wenn seine Füße aufsetzen |
| Kichern 1–3 | alle 16 bis 34 Sekunden und wenn er dich entdeckt. Beim Horchen ist er still |
| Herzschlag | je näher er ist, desto schneller |
| Jagdmusik | wenn er in der Nähe jagt |
| Schrei, dann Statue | beim Jumpscare |
| Befreit | wenn ein Freund dich rettet |
| Schreck | wenn der Schatten auftaucht |
| Alarm, Presse, Tropfen | Flucht, fertiger Schlüssel, Marke `Tropfen` |

Puls und Monsterschritte aus `Ton.luau` werden stumm geschaltet, sobald die neuen laufen.
Lautstärken stehen in `src/shared/Toene.luau`.

## Quellen

Alle Aufnahmen: Joseph Sardin, BigSoundBank.com, Lizenz CC0 1.0, abgerufen am 31.12.2026.
Adresse jeweils `https://bigsoundbank.com/search?q=<Titel>`, Nummer der Aufnahme in Klammern.

- Laughter of Children (1660), Boy 2-3 years old, tickling #1 und #5 (1418, 1422)
- Howling of a Girl #1 (1662), Howling of a Boy #1 (1664), Sika deer rut call #2 (3618)
- Strangled man #1 (1639), Gnashing (605)
- Footsteps, Shoe on Concrete (514), Steps in the Mud (495)
- Creaking metallic door (616), Small metal grinding #1 (322), Air leak (1486)
- National Alert Signal (3259), Drops, metal sink (1383), Bones cracking #1 bis #3 (596, 1408, 1409)

Herzschlag, Trommeln, Streicher, Brummen und Wind sind selbst berechnet (`mischen.py`).
Neu mischen: `python mischen.py <Ordner>` (braucht numpy, scipy, ffmpeg).

## Vorspann und Schlussbild

`FilmToene.ogg` (1:16 min, 1,7 MB, Stereo) enthält drei fertige Tonspuren hintereinander: langer Vorspann, kurze
Fassung, Schlussbild. Die Nummer steht bei `Film` in `src/shared/Toene.luau`.
Die Startzeiten stehen in `src/shared/FilmZeiten.luau`. Neu mischen: `python film_mischen.py <Ordner>`.

Aufnahmen: Joseph Sardin, BigSoundBank.com, CC0 1.0, abgerufen am 31.12.2026. Seite je Aufnahme:
`https://bigsoundbank.com/search?q=<Nummer>`

- Regen und Gewitter: Summer Rain on Terrace (1019), Thunder #4 und #5 (3115, 3116)
- Spieluhr: Music box, einzelne Töne (1865 bis 1871, 1874, 1878), Winder #1 (1674)
- Fabrik: Noisy office industry (502), Heidelberg printing press #1 (3404), Neon or transformer #1 (2118),
  Industrial switch #1 (3061)
- Kessel und Schokolade: Boiling water (149), Gargle #3 (1654), Steps in the Mud (495), Creaking metallic door (616)
- Tor: Metal barrier: Opening #1 (2355), Grinding Metal Gate #1 (303), Door Slamming #1 und #4 (103, 1501),
  Heavy chain (359), Manual chain hoist, downhill (1134)
- Mensch: Footsteps, Shoe on Concrete (514), Breathless Man (1103)

Dazu Kichern, Schritte, Alarm, Herzschlag, Tropfen, Fabriknacht und Schreck aus `ChocoAlanToene.ogg` (Quellen oben).
Die Melodie der Spieluhr ist selbst ausgedacht und aus einzelnen Tönen zusammengesetzt. Brummen und tiefe Schläge
sind berechnet.

## Musik und neuere Geräusche

`MusikToene.ogg` (5:19 min, 4,3 MB, Stereo) enthält die Musik für Lobby, Suche, Nähe, Verfolgung, Flucht, Sieg,
Niederlage und Film sowie die Geräusche für Dose, Batterie, Atem, Rohre, Aufzug, Welle, Geist, Tor und Strom.
Hochgeladen als Audio 82803455927834, eingetragen bei `Musik` in `src/shared/Toene.luau`. Die Lautstärken stehen dort
in `Musiklaut`. Welches Stück wann läuft, steht in `src/shared/Musikwahl.luau`, abgespielt wird es von
`src/client/Musik.client.luau`. Lädt die Datei nicht, laufen die alten Geräusche.
Neu mischen: `python musik_mischen.py <Ordner>`.

Die Musik ist selbst ausgedacht. Streicher und Trommeln sind berechnet, die Spieluhr besteht aus echten Einzeltönen
(1865 bis 1871, 1874, 1878). Aufnahmen wie oben: Joseph Sardin, BigSoundBank.com, CC0 1.0, abgerufen am 31.12.2026.

- Tin can #1 bis #4 (246 bis 249), Sigh by the Mouth (1405), Whisper #1 (3255, rückwärts), Elevator, 3 floors (1711)
- Hiss of steam train #1 (227), Air leak (1486), Explosion #2 (1808), Explosion far Away #1 (1023)
- Small Cascade (507), Mini waterfall (996), Small waterfall #2 (219), Steps in the Mud (495)
- Manual roller shutter (2472, 2475), Door Slamming #1 (103), Grinding Metal Gate #1 (303), Door Knock (95),
  Manual chain hoist (1134), Small metal grinding #1 (322), Industrial switch #1 (3061), Neon or transformer #1 (2118),
  Creaking metallic door (616)
