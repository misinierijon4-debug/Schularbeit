# Qualitätsbericht: Gruppenbild & Stilvergleich (Stil B)

Stand: 17.12.2026 · Projekt „Prototype V-1“ · Vergleich aller fünf Figuren und aller acht Filmrollen

Bilder im selben Ordner:
- [Gruppenbild.png](Gruppenbild.png) – alle fünf Figuren (Duc, Ben, Erijon, Lewis, Daniel) in Originalkostümen
- [Kopfvergleich.png](Kopfvergleich.png) – alle fünf Köpfe im exakt gleichen Maßstab (`1,22×`), neutral, gemeinsame Augenlinie
- [Alle_Rollen.png](Alle_Rollen.png) – alle acht Rollen inkl. Doppelrollen (Victor, V-1, Vance, Assistant, Bystander 1, Bystander 2, Felix, De Lacey)

Remotion-Kompositionen im Ordner **„Gruppe“**: `Gruppenbild`, `Kopfvergleich`, `Alle-Rollen` (`video/src/blaetter/Gruppenbild.tsx`).

> **Nachtrag vom 17.12.2026:** Das Kopf-Körper-Verhältnis von Ben und Lewis ist an Erijon, Duc und Daniel angeglichen
> (Kopfskala 1,12 → 0,95 bei Höhe 998, Kopfanteil jetzt ca. 23 %). Schultern und Arme sind entsprechend länger, der Blazer
> ebenfalls. Im Nachtlicht zeigen beide nur noch eine schmale Lichtkante am Kiefer statt einer Fläche bis zum Mund.
> Gesichter und Frisuren sind unverändert. Die Bilder in diesem Ordner zeigen den neuen Stand, die Messwerte in den
> Abschnitten 1 und 3 sowie der Höhenvergleich beim Blazer in Abschnitt 4 beschreiben den Stand davor.
> Aus Abschnitt 6 ist damit der erste Teil von Punkt 1 erledigt. Das gemeinsame Koordinatensystem und alle weiteren Punkte sind offen.

---

## 1. Gesamteindruck: Passen alle fünf Figuren in denselben Film?

**Kurzfazit:** Im Kern **ja** – alle fünf Figuren arbeiten konturlos in **Stil B (Flächengrafik)**, sind klar als Einzelpersonen wiedererkennbar und funktionieren gut nebeneinander. Im direkten Vergleich zeigen sich jedoch **zwei deutlich erkennbare Teil-Stile**, weil die Figuren in getrennten Zweigen entstanden sind:

- **Gruppe 1 (`src/figuren/stilB/` – Duc, Erijon, Daniel):** kräftige, 100 % deckende Schattenflächen, vollfarbige Lippen, schlankere Kopf-Körper-Proportion (`Kopfskala 0,74` bei Höhe `778`), einfache ovale Hände ohne Daumen, schlichtere Kostüme.
- **Gruppe 2 (`src/figuren/` – Ben, Lewis):** hellere, halbtransparente Schattierungen (`opacity 0.30–0.55`), größere Augen mit mehrschichtiger Iris, sehr dünner neutraler Mundstrich, deutlich größerer Kopf im Verhältnis zum Körper (`Kopfskala 1,12` bei Höhe `998`), ausgeformte Hände mit Daumen und sehr detailreiche Outfits (Gürtel, Knöpfe, Manschetten, Taschen, Ausweis, Einstecktuch).

Ohne kleine Angleichungen würden Ben und Lewis in gemeinsamen Szenen (z. B. im Labor mit V-1 und Vance) leicht „cartooniger“ und weicher schattiert wirken als Erijon, Duc und Daniel. Die individuellen Gesichter und Frisuren sind aber durchweg gelungen und sollten **nicht** neu entworfen, sondern nur gezielt harmonisiert werden.

Erijon ist wie vorgegeben ausdrücklich **ohne Schnurrbart und ohne Bartschatten** umgesetzt.

---

## 2. Gestalterische Prüfung im Detail

### Augen
- **Ben & Lewis:** größere Mandelaugen mit zweistufiger Iris (`irisTief` + `iris`), Pupille, Glanzpunkt, Oberlidschatten und halbtransparentem Augenhöhlenschatten.
- **Erijon & Daniel:** mittelgroße, klar definierte Mandelaugen mit Lidfalte, dunkler bzw. mittelbrauner Iris und Pupille.
- **Duc:** schmale Mandelaugen ohne eigene Iris-Farbe (dunkler Kreis) – hinter der Brille gut lesbar, im direkten Kopfvergleich aber etwas schlichter.

### Mund (neutraler Ausdruck)
- **Stärkster Stilbruch im Kopfvergleich:** Duc, Erijon und Daniel tragen deutlich farbig abgesetzte, volle Ober- und Unterlippen. Ben und besonders Lewis zeigen im neutralen Ausdruck vor allem einen schmalen dunklen Strich mit kaum sichtbarer Lippenfläche.
- Bei geöffnetem Mund besitzen Ben und Lewis eine Zungenfläche, Duc, Erijon und Daniel nicht.

### Nase
- **Erijon:** geschwungener Nasenschatten mit zwei kleinen Nasenlöchern.
- **Duc & Daniel:** eine geschlossene Schattenfläche ohne Nasenlöcher.
- **Ben & Lewis:** scharf-geometrisches Dreieck mit dunklerer Unterkante (bei Ben zusätzlich ein warmer Farbton-Layer).

### Haare & Schattierungen
- **Haare:** Alle fünf Frisuren sind eigenständig, markant und treffen die Vorlagen hervorragend – hier keine Grundform ändern. Einziger Stilunterschied: Ben und Lewis werfen einen halbtransparenten Pony-Schlagschatten auf die Stirn; Duc, Erijon und Daniel nicht.
- **Schatten:** Duc, Erijon und Daniel nutzen harte, voll deckende Stil-B-Schattenflächen (wie in `entwuerfe/stile/stil.md` beschrieben). Ben und Lewis nutzen `opacity`-Überlagerungen (`0.30–0.56`), wodurch ihre Gesichter im Vergleich blasser und kontrastärmer wirken.

---

## 3. Proportionen & Größenverhältnisse

Es wurden **keine Körpergrößen erfunden**. Für das Gruppenbild und die Rollenübersicht wurden beide Koordinatensysteme rein technisch auf dieselbe Standhöhe normiert, damit die vorhandenen internen Proportionen unverfälscht sichtbar sind:

| Figur | Datei | Native Höhe | Kopfskala | Gesichtsbreite (Kopf) | Kinn (Kopf) | Kopfanteil an Gesamthöhe |
|---|---|---:|---:|---:|---:|---:|
| Duc | `stilB/duc.tsx` | ~777 | `0,74` | 142 | +113 | ~23,6 % (ca. 4,2 Köpfe) |
| Erijon | `stilB/erijon.tsx` | ~778 | `0,74` | 138 | +106 | ~23,2 % (ca. 4,3 Köpfe) |
| Daniel | `stilB/daniel.tsx` | ~766 | `0,74` | 140 | +117 | ~22,8 % (ca. 4,4 Köpfe) |
| Ben | `Ben.tsx` | ~996 | `1,12` | 152 | +108 | ~27,2 % (ca. 3,7 Köpfe) |
| Lewis | `Lewis.tsx` | ~1001 | `1,12` | 148 | +106 | ~27,5 % (ca. 3,6 Köpfe) |

**Beobachtung:** Bei gleicher Standhöhe sind die Köpfe von Ben und Lewis um **ca. 18 % größer** als die von Duc, Erijon und Daniel, und ihre Schultern sitzen tiefer (etwas kürzerer Oberkörper). Das fällt im `Gruppenbild.png` sofort auf.

---

## 4. Technische Unterschiede für die spätere Animation

1. **Zwei unterschiedliche Koordinatensysteme (`778` vs. `998`):** Erschwert gemeinsame Szenen und blockiert die direkte Wiederverwendung von **Victors Blazer (`Blazer.tsx`)** auf Erijon in Shot 4.34 (Blazer liegt bei `y = -696..-414`, Erijons Oberkörper bei `y = -578..-323`).
2. **Unterschiedliche Rückgabeelemente:** `DucFigur`, `ErijonFigur` und `DanielFigur` liefern `<g>` (direkt in Szenen-SVGs einbettbar); `Ben` und `Lewis` liefern ein komplettes `<svg viewBox="...">`.
3. **Vertauschte Links/Rechts-Arm-Semantik:** Bei Duc, Erijon und Daniel steuert `armLinksSchulter` den **anatomisch linken Arm (rechts im Bild)**; bei Ben und Lewis steuert `armLinksSchulter` den **Arm links im Bild**. Bei gemeinsamen Animations-Helfern führt das leicht zu spiegelverkehrten Posen.
4. **Körperneigung (`koerperNeigung`) bei Duc & Daniel:** Rotiert derzeit die gesamte Figur inkl. Beinen und Füßen, sodass die Schuhe vom Boden abheben. Bei Erijon, Ben und Lewis neigt sich korrekt nur der Oberkörper ab der Hüfte.
5. **Fehlende `kopfDrehung` bei Duc & Daniel:** `DucKopf` und `DanielKopf` werten `pose.kopfDrehung` noch nicht aus (Erijon, Ben und Lewis schon).
6. **Nachtmodus unvollständig bei Kleidung:** Bei `DucFigur` und `DanielFigur` reagiert `nacht` bisher nur auf Kopf und Hals, nicht auf Anzug, Hoodie oder Mantel. Bei `ErijonFigur` fehlte der `nacht`-Parameter im Hauptzweig komplett (nur `ErijonKopf` hatte `nacht`).
7. **Uneinheitliche Blinzel-Parameter:** Schwellenwert und Strichstärke weichen leicht ab (`< 0.22` / `3.6` bei Erijon, `< 0.20` / `4.0` bei Ben & Lewis, `< 0.15` / `3.2–3.5` bei Daniel & Duc).
8. **Uneinheitliche Mimik-Props:** Duc & Daniel nutzen zusätzliche Top-Level-Props (`lachen`, `schief`), während Ben & Lewis erweiterte Felder in `pose` nutzen (`zaehne`, `mundAsymmetrie`, `gruebchen`, `braueLinksHoehe` usw.).

---

## 5. Funktionsprüfung: Animation & Doppelrollen

- **Blinzeln, Mimik, Mundformen & Arme:** Bei allen fünf Figuren vorhanden und funktionsfähig (über Figurenblätter und Animationstests verifiziert).
- **Doppelrollen (`Alle_Rollen.png`):** Alle drei Doppelbesetzungen sind eindeutig wiedererkennbar und klar voneinander getrennt:
  - **Duc:** Brille + lockiger Mopp verbinden **Vance** (violetter Anzug, Krawatte, goldene Uhr) und **Bystander 1** (ockerfarbener Hoodie, Cap nach hinten, Handy) sofort.
  - **Lewis:** Aschblonde Frisur + blaue Augen verbinden **Assistant** (hellblaues Hemd, hochgekrempelte Ärmel, Ausweis) und **Felix** (olivgrüne Jacke, Tragetasche) mühelos.
  - **Daniel:** Braune Locken, Kiefer und Mund lassen ihn trotz dunkler Brille sowohl als **Bystander 2** (ziegelroter Hoodie, Cap nach vorn, Handy) als auch als **De Lacey** (kamelfarbener Mantel, dunkle Brille, Buch) klar als dieselbe Person erkennen.

---

## 6. Konkrete Verbesserungsvorschläge vor Produktionsstart

### Priorität 1 (zwingend vor dem Szenenbau)
1. **Einheitliches Kopf-Körper-Verhältnis & gemeinsames Koordinatensystem festlegen:** Entscheiden, ob alle fünf Figuren das schlankere Verhältnis (`~23–24 %` Kopfhöhe wie Erijon/Duc/Daniel) oder das etwas größere Verhältnis (`~26–27 %` wie Ben/Lewis) bekommen – und alle fünf als `<g>`-Komponenten auf eine einheitliche Standhöhe (z. B. `y = 0` bis `-960` oder `-780`) bringen.
2. **Blazer-Kompatibilität für Shot 4.34 sicherstellen:** Sobald Erijon und Ben dasselbe Koordinatensystem nutzen, passt `Blazer.tsx` direkt auf beide Figuren (Victor und V-1).
3. **Arm-Semantik, `koerperNeigung` und `kopfDrehung` vereinheitlichen:** Ein gemeinsames Konventions-Schema für `armLinks`/`armRechts`, Drehpunkt an der Hüfte für Duc & Daniel sowie `kopfDrehung` in `DucKopf` und `DanielKopf` ergänzen.

### Priorität 2 (für maximale stilistische Einheitlichkeit)
4. **Hände & Arme angleichen:** In `src/figuren/stilB/teile.tsx` den schlichten ovalen Händen einen Daumen und eine flache Schattenfläche geben (analog zu Ben & Lewis) und Ärmel-Schattenflächen ergänzen.
5. **Schatten-Deckkraft & Mund-Stil harmonisieren:** Bei Ben & Lewis die halbtransparenten Wangen- und Augenhöhlenschatten durch reine, deckende Stil-B-Farbflächen ersetzen und im neutralen Ausdruck eine dezente, einheitliche Lippenfläche ergänzen (ohne die Gesichter zu verändern).
6. **Blinzel-Schwelle & Nacht-Kleidung vereinheitlichen:** Überall `< 0.20` und `strokeWidth = 3.8–4.0` nutzen sowie echte Nacht-Kleidungsfarben für Duc (Szene 4: Vance im Nacht-Labor!) und Erijon (Szene 4: V-1) ergänzen.

### Priorität 3 (optional vor dem Schnitt)
7. **Reale Größenverhältnisse der Gruppe abfragen:** Falls gewünscht, nach Rückmeldung der Gruppe leichte, echte Körpergrößenunterschiede (±3–5 %) als zentralen `groesse`-Faktor anwenden, statt alle exakt gleich groß zu lassen.
