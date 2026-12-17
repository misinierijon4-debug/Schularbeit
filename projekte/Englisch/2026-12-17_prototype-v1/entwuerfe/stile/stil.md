# Prototype V-1 – verbindlicher Figurenstil B

Am 17.12.2026 hat Erijon **Stil B – Flächengrafik** gewählt. Er gilt für V-1 und alle weiteren Figuren, einschließlich Nebenrollen und Doppelrollen. A und C bleiben als Vergleich archiviert. Die Wahl legt die Gestaltung fest. Die Ähnlichkeit jeder Person wird noch einzeln abgestimmt.

[Gesicht und Mimik](Stil-B-Kopf.png) · [Labor](Stil-B-Labor.png) · [Nachtlicht](Stil-B-Nacht.png) · [Bewegung](Stil-B-Bewegung.mp4)

## So zeichnen wir die Figuren

- **Proportionen.** Beim Kopf von V-1 misst das Gesicht auf Augenhöhe etwa 136 SVG-Einheiten ohne Ohren. Die Augenmitten liegen 64 Einheiten auseinander, das Kinn etwa 100 Einheiten unter der Augenlinie. Diese Maße geben die Größenordnung vor. Kiefer, Haarvolumen, Augenabstand und Körperbau werden an die jeweilige Person angepasst.
- **Silhouette.** Wenige große Formen machen die Person erkennbar. Bei Erijon sind das die dunklen, voluminösen Locken mit der geschwungenen Stirnsträhne. Erijon trägt keinen Schnurrbart. Auch der Bartschatten entfällt. Die neutralen Laborfiguren sind reine Platzhalter für die Kostüme.
- **Linien.** Außenkonturen haben 0 Einheiten Strichstärke. Augen und Brauen sind gefüllte Formen. Beim Blinzeln ist die Lidlinie im Kopfmodell 3,6 SVG-Einheiten stark. Details skalieren mit der Figur.
- **Schatten und Textur.** Geschlossene, einfarbige Flächen mit klaren Kanten. Für Schatten und Licht jeweils eine zusätzliche Form, wo sie für die Lesbarkeit nötig ist. Keine Verläufe, Rasterpunkte, Körnung oder fotorealistischen Texturen.
- **Bewegung.** Kopf, Augenlider, Blick, Brauen, Mund und Arme separat steuerbar halten. Mundbreite und Öffnung folgen später den Sprachaufnahmen. Für Doppelrollen bleibt das Gesicht gleich. Kleidung, Haltung und Zubehör unterscheiden die Rollen.

## Farben

| Einsatz | Referenzfarben |
| --- | --- |
| V-1 am Tag | Haare und Brauen `#211C26`, Haut `#E9AC86`, Schatten `#C87C60`, Augenweiß `#FFF4DD` |
| Labor am Tag | Elfenbein `#F7F6DF`, helles Türkis `#AEEBEA`, Petrol `#176580`, Cyan `#00DFED` |
| Labor bei Nacht | Raum `#101B38`, Haare `#070F22`, Gesicht `#28607A`, Schatten `#18324E`, LED-Reflex `#60EFD9`, Lampenlicht `#FFAC51` |

Die Haut- und Haarfarben gelten für Erijon. Für Ben, Duc, Lewis und Daniel werden eigene Farbtöne anhand ihrer freigegebenen Fotos gewählt. In der Gasse dominieren Schieferblau und Grau mit weißen Handylichtern und rotem REC-Punkt. Im Park kippen Gold und Orange nach dem Angriff ins kühlere Graublau.

## Umsetzung und Prüfung

Die Referenzen im Code sind [V-1s Kopf und Körper](../../video/src/figuren/stilB/erijon.tsx) und [Körper, Licht und Bewegung](../../video/src/stile/Bilder.tsx). Pro Person ein Figurenblatt mit neutralem Gesicht, zweitem Ausdruck, Blinzeln, Mundformen und Ganzkörperansicht erstellen. Die Figur auch in der Labortotalen prüfen. Fotos bleiben lokal in `referenzfotos/`.
