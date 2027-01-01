# Herr Roan – 3D-Modell

Spielfigur: ein viel zu großer Lehrer, dessen Gesicht eine lebende Schultafel ist.

## Was liegt wo?

| Datei | Inhalt |
|---|---|
| `modell/Roan_Spiel.glb` | Spielversion mit Skelett, 4 Gesichtern und 4 Animationen (Texturen sind enthalten) |
| `modell/Roan_Spiel.blend` | dieselbe Figur als Blender-Datei (Blender 5.x, Texturen sind enthalten) |
| `renderings/` | fertige Bilder: drei Szenen, Modellblatt, Gesichter, Nahaufnahmen |
| `betrachter/` | Webseite zum Drehen der Figur (braucht Internet, weil three.js von einem CDN kommt) |
| `build/` | Python-Skripte, aus denen alles entsteht |

## Maße

- 3,58 m hoch mit Haaren in der Ruhepose
- 58 Knochen
- 113.590 Dreiecke mit einem Gesicht, 147.789 mit allen vier
- größtes Einzelteil: Haare mit 15.000 Dreiecken

## Gesichter

Im Spiel immer nur **ein** Gesicht sichtbar machen, die anderen drei ausblenden.

| Teil | Bedeutung |
|---|---|
| `Gesicht_laecheln` | Alles ruhig |
| `Gesicht_strich` | Gleich kommt eine Regel |
| `Gesicht_runde_augen` | Er hat einen Fehler gesehen |
| `Gesicht_jagd` | Er jagt euch |

Bei den Krawatten ist es genauso: `Krawatte_ruhig` oder `Krawatte_jagd`, nie beide.

## Animationen

| Name | Länge | Hinweis |
|---|---|---|
| `Ruhe` | 4,83 s | Endlosschleife, der Kopf ruckt |
| `Gehen` | 2,13 s | Endlosschleife, langsam und steif, auf der Stelle |
| `Jagd` | 0,96 s | Endlosschleife, riesige Schritte, auf der Stelle |
| `Fangen` | 2,63 s | einmal abspielen: ausholen, zupacken, an die Tafel zeichnen |

## Roblox

In Roblox Studio über **Import 3D** die Datei `Roan_Spiel.glb` wählen. Kein Einzelteil hat mehr als
20.000 Dreiecke. Roan soll etwa doppelt so groß sein wie ein Spieler, also nach dem Import die Größe
vergleichen und anpassen. **Der Import wurde noch nicht in Roblox Studio getestet.** Wahrscheinlich
muss man dort das Leuchten der Augen und die Animationen nachstellen. Für Handys ist das Modell
recht schwer; dann zuerst `Haare`, `Haende` und `Gesicht_*` vereinfachen.

## Neu bauen

Gebraucht werden Python 3.13 und die Pakete `bpy==5.3.1 numpy scipy scikit-image pillow skia-python
opensimplex fonttools`. `tex` ist ein Ordner für die Texturen. Vom Ordner `build/` aus:

```
python gesicht.py tex          # vier Kreidegesichter
python texturen.py tex         # Stoff, Haut, Holz, Leder …
python szene_texturen.py tex   # Klassenzimmer
python bauen.py tex roan.blend # hochauflösendes Modell (über 100 MB, deshalb nicht im Repo)
python szene.py roan.blend tex bild.png ruhig   # oder: fehler, jagd
python spielversion.py tex Roan_Spiel.glb       # Spielversion
```

## Nachweise

- Modell, Texturen und Szenen: eigene Skripte, keine fremden 3D-Modelle oder Fotos
- Schrift auf Tafel und Heft: *Gochi Hand*, SIL Open Font License 1.1
- Betrachter: three.js r147, MIT-Lizenz

Geräusche und Stimme sind nicht enthalten.
