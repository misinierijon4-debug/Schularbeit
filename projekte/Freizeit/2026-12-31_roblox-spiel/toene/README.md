# Geräusche für Choco-Alan

Alle 18 Geräusche stecken in **einer** Datei: `ChocoAlanToene.ogg` (2:21 min, 1,3 MB).

## Zu Roblox hochladen

1. `ChocoAlanToene.ogg` herunterladen.
2. <https://create.roblox.com> öffnen, **Development Items > Audio > Upload Asset**, Datei wählen, Namen eingeben, **Upload**.
3. Warten, bis Roblox die Datei geprüft hat. Danach die **Asset ID** (die lange Nummer) kopieren.
4. Die Nummer Claude schicken oder in `src/shared/Toene.luau` bei `Nummer` eintragen.

Mit demselben Konto (oder derselben Gruppe) hochladen, dem das Spiel gehört, sonst bleibt der Ton stumm.
Solange keine Nummer eingetragen ist, laufen die einfachen Geräusche aus `Ton.luau` weiter.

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

„Weniger Grusel“ macht alles leiser und schaltet Schrei, Kichern und Jagdmusik ab.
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
