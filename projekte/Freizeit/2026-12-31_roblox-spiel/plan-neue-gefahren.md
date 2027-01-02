# Plan: neue Gefahren (Ideen aus inspiration-doors.md)

Die Reihenfolge steht jetzt in `plan-features.md`. Hier stehen die genauen Regeln der Gefahren.

Die sechs Gefahren und Spielregeln sind in der Testversion eingebaut. Der Spieltest in Roblox Studio steht aus. Die Schritte dafür stehen in der README.

## Regeln für alle neuen Gefahren

- Immer erst ein Zeichen (Ton und Bild), dann die Gefahr. Auf jedes Zeichen gibt es **eine** richtige Antwort.
- Nie zwei Gefahren gleichzeitig. Keine neue Gefahr, während Choco-Alan jagt.
- Jede Gefahr kommt beim ersten Mal langsam, damit man sie lernt.
- Wer gefangen wird und wer sicher ist, entscheidet der Server.
- Alle Zahlen stehen im Level (`Level/Fabrik.luau`), damit spätere Level eigene Gefahren haben können.

## Schritt 0: Rückmeldung vom ersten Test

Kommt zuerst, noch vor allem Neuen.

- [x] „Weniger Grusel“ komplett entfernt
- [x] Alan größer (8,5 statt 5,6 Studs) und gruseliger: gebückt, lange Arme, dunkel verschmiert, ruckartig
- [x] Schwerer: schneller, hört mehr, sucht länger, zieht gesehene Spieler aus dem Spind, weniger Leben und Kraft
- [x] Ich-Perspektive
- [x] Viel dunkler
- [ ] Fehler in der Karte (Map-Agent)
- [ ] Vom Nutzer am Handy bestätigt

## Schritt 1: Schokoladenwelle

| | |
|---|---|
| Zeichen | Rohre gluckern immer lauter, alle Lampen flackern |
| Vorwarnung | 8 Sekunden, beim ersten Mal 12 |
| Gefahr | Eine Welle schießt auf festem Weg durch die Räume |
| Richtige Antwort | In den Spind oder auf die Stege der Kesselhalle |
| Sicher | Eingang (dort gibt es keine Spinde) und alle, die gerade Statue sind |
| Erwischt | Man wird zur Statue, wie beim Fangen, aber mit eigenem Bild statt Alans Gesicht |
| Wann | Ab Phase „Rezept“, alle 90 bis 150 Sekunden, nicht bei der Flucht |

Choco-Alan verschwindet währenddessen in den Rohren und kommt woanders wieder heraus.
Spinde reichen für alle: 14 Stück bei höchstens 4 Spielern.
Der Server steuert den Ablauf in `server/Regie.luau`. Bild und Ton liegen in `client/Gefahrenbild.luau`, `client/Stimmung.luau` und `client/Klang.client.luau`.

## Schritt 2: Schokogeist, der hinter dir kichert

| | |
|---|---|
| Zeichen | Leises Kichern direkt hinter dem Spieler, nur er hört es |
| Richtige Antwort | Umdrehen und 1 Sekunde anleuchten, dann zerläuft der Geist |
| Zu langsam (zuerst 8, dann 6 Sekunden) | Taschenlampe geht 8 Sekunden aus und Choco-Alan hört das Geräusch |
| Wann | Nur in dunklen Räumen mit Lampe in der Hand, höchstens alle 130 Sekunden pro Spieler |

Der Geist fängt niemanden selbst. Er bekommt ein **eigenes Aussehen** (kleiner tropfender Klumpen mit
Glutaugen) im Stil von Choco-Alan und ein eigenes Kichern, damit man ihn nicht mit Alan verwechselt.

## Schritt 3: Der Spind schmilzt

Nach 15 Sekunden im Spind läuft Schokolade über das Bild, nach 20 Sekunden muss man raus. Danach ist dieser Spind
10 Sekunden gesperrt. Während einer Welle zählt die Zeit nicht. Damit lohnt sich Dauerverstecken nicht mehr.

## Schritt 4: Tipp nach dem Fangen

Ein kurzer Satz, passend zur Ursache, auf Deutsch und Französisch:

| Ursache | Deutsch | Französisch |
|---|---|---|
| Gerannt und gehört worden | Er hört dich, wenn du rennst. | Il t'entend quand tu cours. |
| Gesehen worden | Lauf um eine Ecke und versteck dich. | Tourne au coin et cache-toi. |
| Welle | Die Rohre gluckern? Ab in den Spind! | Les tuyaux font du bruit ? Cache-toi ! |

## Schritt 5: Jede Runde anders

Pro Runde sind bis zu zwei zufällige Innentüren versperrt und andere Lampen kaputt. Vor dem Start prüft der Server mit
der Wegsuche, dass jeder Raum und jeder Fund erreichbar bleibt. Sonst bleiben alle Türen offen.

## Schritt 6: Große Flucht

Choco-Alan verfolgt alle durch die Produktion. Kisten kippen um, Rohre platzen, rotes Licht zeigt den Weg. Jedes
Hindernis kündigt sich an und lässt immer einen Weg frei.

## Wer macht was

- **Dieser Agent:** Regeln, Geist-Figur, Geräusche, Bildeffekte, Upload zu Roblox.
- **Map-Agent:** Aussehen der Räume. Er lässt die Stellen frei, an denen Rohre die Welle ankündigen.

## Fertig ist ein Schritt, wenn

Prüfungen laufen durch, er auf einem echten Roblox-Server ohne Fehlermeldung startet, die
neue Version privat veröffentlicht ist und der Nutzer sie am Handy gespielt hat. Erst dann kommt der nächste Schritt.
