# Übergabe: Animationsfilm „Prototype V-1“

Stand: 17.12.2026. Diese Datei ist für den Agenten, der hier weitermacht.
Lies vorher `AGENTS.md` und `CLAUDE.md` im Repo-Hauptordner.

## 1. Worum es geht

Eine Gruppe von fünf Schülern hat für den Englischunterricht einen Kurzfilm
geschrieben: **„Prototype V-1“**, frei nach Nick Dears Bühnenfassung von *Frankenstein*,
ca. 9 bis 10 Minuten, 4 Szenen, Dialoge auf Englisch. Ursprünglich sollte er gefilmt werden. Jetzt soll
er **animiert** werden, und zwar so, dass die Figuren den fünf Gruppenmitgliedern ähnlich sehen
und man sie **wiedererkennt**.

- **Drehbuch für die Animation: `drehbuch.md`** (Skript Version 4). Dialog wörtlich aus v3,
  dazu nummerierte Shots (`1.04`) mit Bild, Ton und Gesichtsausdruck, Sets, Figuren und Outfits,
  Requisiten, Bildschirmgrafiken, Farbschema, Abspann. **Danach baust du den Film.**
- Sprachaufnahme der Gruppe: `aufnahmeplan.md` (Anleitung und Rollenblätter, ersetzt den Drehplan)
- Alle Sprechzeilen maschinenlesbar: `zeilen.csv` (ID, Szene, Shot, Rolle, Sprecher, Dateiname,
  Text). Die Aufnahmen heißen `<datei>.<endung>` und kommen nach `video/public/stimmen/`.
  `build/zeilen.py` erzeugt `zeilen.csv` und die Rollenblätter neu, wenn sich das Drehbuch ändert.
- Originale: `material/Prototype_V-1_Film_Script_v3.pdf` (Skript v3) und
  `material/Prototype_V-1_Drehplan.pdf` (Drehplan der gefilmten Fassung, nur noch Referenz)
- Rahmen, Aufgabenstellung und Bewertungskriterien: `auftrag.md`

| Person | Rolle(n) |
|---|---|
| Ben | Victor (Start-up-Gründer) |
| Erijon | V-1, die Schöpfung (Hauptrolle) – **das ist der Nutzer** |
| Duc | Vance (Investor) / Bystander 1 |
| Lewis | Assistant / Felix |
| Daniel | Bystander 2 / De Lacey (blinder Lehrer, dunkle Brille) |

## 2. Was es schon gibt

```
video/                           Remotion-Projekt (React → MP4), Remotion 4.0.550
├── src/Root.tsx                 registriert alle Kompositionen in den Ordnern:
│                                "Gruppe" (Gruppenbild, Kopfvergleich, Alle-Rollen),
│                                "Figuren" (alle 5 Darsteller inkl. Animationen & Szenentests),
│                                "Stile" (A, B, C & Stilvergleich)
├── src/figuren/typen.ts         Typen: Aussehen, Outfit, Pose (+ Mimik-Voreinstellungen)
├── src/figuren/stilB/           Erijon (V-1), Duc (Vance/Bystander 1), Daniel (Bystander 2/De Lacey)
│                                sowie gemeinsame Hilfen (teile.tsx) – Standhöhe ca. 778
├── src/figuren/Ben.tsx          Ben als Victor (Blazer & Hemd) – Standhöhe ca. 996
├── src/figuren/Blazer.tsx       Wiederverwendbarer Blazer für Victor (und später V-1 ab Shot 4.34)
├── src/figuren/Lewis.tsx        Lewis als Assistant & Felix (mit Tragetasche) – Standhöhe ca. 1001
├── src/figuren/Figur.tsx        frühere Baukasten-Version (Archiv)
└── src/blaetter/                Figurenblätter aller 5 Darsteller + Gruppenbild.tsx
entwuerfe/stile/                 Stil B ist verbindlich, siehe stil.md und Stil-B-*.png
entwuerfe/gruppenbild/           Gruppenbild.png, Kopfvergleich.png, Alle_Rollen.png, qualitaetsbericht.md
```

**Wichtig zum aktuellen Stand (17.12.2026):** Alle fünf Charaktere sind in `main` zusammengeführt und in Remotion Studio registriert. Das Kopf-Körper-Verhältnis ist seit dem Nachmittag bei allen fünf gleich: Ben und Lewis haben jetzt Kopfskala 0,95 bei Höhe ~998, das entspricht 0,74 bei Höhe ~778 (`stilB/`). Schultern und Arme wurden mit angepasst, Gesichter und Frisuren sind unverändert. Offen sind noch die zwei Koordinatensysteme (`<g>` und `<svg>`) sowie die weicheren Schatten und schmaleren Münder von Ben und Lewis. Details stehen in `entwuerfe/gruppenbild/qualitaetsbericht.md`.

## 3. Umgebung einrichten (getestet aus frischem Klon)

Voraussetzungen: Node.js ≥ 20.19 oder ≥ 22.13, npm, Git, FFmpeg, Internetzugang (beim ersten
Rendern lädt Remotion seinen eigenen Headless-Chrome herunter).

```bash
cd projekte/Englisch/2026-12-17_prototype-v1/video
npm ci
npx remotion compositions                                         # listet alle Kompositionen (Gruppe, Figuren, Stile)
npx remotion still Gruppenbild ../entwuerfe/gruppenbild/Gruppenbild.png
npx remotion still Kopfvergleich ../entwuerfe/gruppenbild/Kopfvergleich.png
npx remotion still Alle-Rollen ../entwuerfe/gruppenbild/Alle_Rollen.png
npx remotion studio                                               # Vorschau im Browser (falls möglich)
```

*(Hinweis unter Windows: Wenn der Repo-Pfad sehr lang ist, kann `chrome-headless-shell.exe` das 260-Zeichen-Limit überschreiten – dann hilft ein kurzes Laufwerks-Mapping per `subst`.)*

`out/` und `node_modules/` werden nicht committet. Unter Linux fehlen manchmal Bibliotheken für
Chrome; dann die Fehlermeldung lesen und die genannten Pakete installieren.

Remotion-Wissen steht in `.claude/skills/remotion-*/SKILL.md` (Einstieg:
`remotion-best-practices`). Diese Dateien bitte lesen, bevor du Remotion-Code schreibst
(z. B. Animationen nur über `useCurrentFrame()` + `interpolate()`, keine CSS-Animationen).

## 4. Stilentscheidung vom 17.12.2026

**Stil B – Flächengrafik gilt für alle Figuren und Rollen.** Vor dem Zeichnen die
[verbindlichen Stilvorgaben](entwuerfe/stile/stil.md) lesen. Die alten Figurenblätter
v2 und v3 dokumentieren frühere Entwürfe. Der Nutzer fand die Haare zu haubenartig
und die Ähnlichkeit zu gering. Bei V-1 besonders die Lockensilhouette am Foto prüfen.
Foto und Figur nur lokal im gleichen Maßstab nebeneinander prüfen. Den Vergleich nie committen.
Die Stilwahl ist beschlossen, die persönliche Ähnlichkeit ist noch offen.

## 5. Erijon (V-1): Merkmale aus seinen Fotos

Drei Fotos wurden lokal abgeglichen. Der neue Entwurf ist [hier](entwuerfe/Figurenblatt-Erijon-B.png) zu sehen. Fotos bleiben in
`referenzfotos/` (wird ignoriert). Bisherige Beobachtungen:

- **Haare (wichtigstes Merkmal):** dunkelbraun, fast schwarz, wellig bis lockig, mittellang,
  viel Volumen oben, Mittel- bzw. leichter Seitenscheitel. Die Wellen fallen locker nach beiden
  Seiten, einzelne Locken hängen in die Stirn (eine markante Locke Richtung Auge), insgesamt etwas
  unordentlich. Seiten bedecken die Schläfen und den oberen Teil der Ohren.
- **Gesicht:** schmal und eher lang, deutliche Wangenknochen, kantiger Kiefer, kein Babyspeck.
- **Brauen:** dunkel, recht kräftig, fast gerade.
- **Augen:** dunkelbraun, mandelförmig, leicht schwere Oberlider (oft entspannter Blick).
- **Nase:** gerade, eher markant, runde Spitze. **Mund:** volle Unterlippe, ausdrücklich **ohne Schnurrbart oder Bartschatten**
  über der Oberlippe.
- **Haut:** warmer, heller bis leicht olivfarbener Ton.
- **Statur:** schlank, sportlich, breite Schultern. Trägt oft schwarzes T-Shirt.

Auf dem Gruppenfoto sind zwei Personen rot eingekreist; **welche davon Erijon ist, ist noch
nicht geklärt** (nicht raten, nachfragen).

## Labor für Szene 1 und 4

Das [Labor](entwuerfe/labor/README.md) liegt als wiederverwendbares SVG-Set unter
`video/src/sets/labor/`. In Remotion Studio im Ordner **Labor** und auf dem
[Kontaktbogen](entwuerfe/labor/Kontaktbogen.png) prüfen. Die Totalen 1.01 und 4.32 teilen
Kamera und Stuhlposition. Das Nachtgruppenbild zeigt 4.07. Ben und Erijon unterstützen
`sitzend`, Erijon und Duc haben Nachtfarben für die Laborkleidung. Das Set gleicht die
unterschiedlichen Koordinatensysteme über den Maßstab aus. Gesichter und Haare bleiben
unverändert. Die alten Stiltests sind keine Vorlage für die weitere Raumgestaltung.

## Szene 1 – The Creation

[Komplette erste Szene](Prototype-V1-Szene-1.mp4) mit den vorhandenen 2D-Figuren,
24 Einstellungen, 13 gesprochenen Zeilen und den beiden Geräuschen S1-X1 und S1-X2.
Die Roboterstimme ist ein lokaler Platzhalter für alle Rollen. Keine geklonten Stimmen.
Dauer 2:35,8. Die Animation arbeitet wie die Schnittprobe mit 24 Bildern pro Sekunde.
Die MP4 enthält 30 Bilder pro Sekunde durch Bildwiederholung.

- Unter Windows im Ordner `video` mit Microsoft David Desktop, Python und NumPy
  `./robot.ps1` ausführen. Die Datei erzeugt aus `../zeilen.csv` lokale WAVs und Zeitmarken,
  danach rufen `robot.py` und `szene1.py` die Mundformen, Schnittzeiten und die Mischung ab.
  Die generierten Audiodateien in `public/robot/` werden von Git ignoriert.
- `src/SzeneEins.tsx` enthält die Regie. Shots 1.06–1.11 nutzen weiterhin `Probe`
  aus `src/Testlabor.tsx`. Bei einem Sprecherwechsel die Gesten auf die neuen Wortzeiten
  abstimmen. Der Schnitt auf das erste „it“ in „Get it out of my sight“ folgt den Wortmarken.
- Mit `npx remotion render TheCreation out/TheCreation.mp4 --gl=angle --crf=16 --jpeg-quality=96`
  die gesamte Szene neu rendern. Für den Export im Projektformat mit FFmpeg
  `ffmpeg -i out/TheCreation.mp4 -vf fps=30 -c:v libx264 -crf 15 -pix_fmt yuv420p -c:a aac -ar 48000 -movflags +faststart out/TheCreation-30.mp4`.
  Der erste Export wurde abschnittsweise gerendert und mit der Testszene und der neuen Tonspur zusammengesetzt.

**Arbeitsprobe 1.06–1.11** mit dem vorläufigen Labor, 29 Sekunden bei 24 fps.
In Windows im Ordner video zuerst `./robot.ps1` ausführen (SAPI Microsoft David und Python),
dann `npx remotion render Testlabor out/Prototype-V1-2D-v3.mp4 --crf=16 --jpeg-quality=96`.
Fassung 3 bleibt auf Wunsch bei den vorhandenen 2D-Modellen. Die zusätzliche
Augennahaufnahme, die subjektive Sicht und die Nahaufnahme am Stuhl stehen in
`src/Testlabor.tsx`. Das Tageslicht in `src/sets/labor/Licht.tsx` ist für die
Testszene aktiviert. Die übrigen Laboransichten behalten ihre bisherige Beleuchtung.
Bei den Figuren steuert `src/Regie.ts` die Gesten, den Sturz und die Mimik.
Der Aufprall ist bei Frame 236 (9,83 s). Für die Mundformen nutzt `robot.py`
die Lautstärke und die Zeitmarken von Microsoft David. WAVs und Zeitmarken in
`public/robot/` werden von Git ignoriert. Nach Änderungen an den WAVs mit `python robot.py`
die Mundbewegungen aktualisieren und die Schnittzeiten prüfen. Die Geräusche sind selbst
synthetisiert. Vor dem Ausbau Labor, Figuren und Bewegung abstimmen.

## 6. Nächste Schritte (in dieser Reihenfolge)

1. **Gruppenbild & Qualitätsbericht mit dem Nutzer abstimmen** (`entwuerfe/gruppenbild/Gruppenbild.png`, `Kopfvergleich.png`, `Alle_Rollen.png`, `qualitaetsbericht.md`):
   - Das einheitliche Kopf-Körper-Verhältnis ist erledigt. Offen ist das gemeinsame Koordinatensystem. Bis dahin passt der Torso aus `Blazer.tsx` mit `scale(778 / 998)` auf Erijon (als Probe gerendert, die Arme müssen für Shot 4.34 noch durch die Blazerärmel ersetzt werden).
   - Technische Vereinheitlichung (Arm-Semantik links/rechts, `koerperNeigung` an der Hüfte für Duc & Daniel, `kopfDrehung` für Duc & Daniel, Nacht-Kleidung, Blinzel-Schwelle).
   - Optionale leichte Stil-Harmonisierung (Hände/Daumen in `teile.tsx`, Schatten-Deckkraft und neutrale Lippen zwischen Ben/Lewis und Erijon/Duc/Daniel angleichen – Gesichter und Frisuren bleiben erhalten).
2. Die komplette erste Szene mit der Gruppe prüfen. Zuerst die Animation ausarbeiten, dann die endgültigen Dialoge
   einsetzen. Für die restlichen Shots die Animationsregeln in drehbuch.md beachten.

## 7. Regeln für dieses Projekt

- **Fotos:** nur in `referenzfotos/`, nie committen, nie ohne Zustimmung hochladen. Auf dem
  Gruppenfoto sind auch Mitschüler, die nicht mitspielen: die nicht verwenden.
- **Einverständnis:** Alle fünf müssen einverstanden sein, dass Figuren nach ihrem Aussehen
  entstehen.
- **Stimmen:** Siehe auftrag.md. Der Aufnahmeplan ist eine Alternative. Die Vorschau
  verwendet ausschließlich lokale Platzhalter. Noch kein ElevenLabs-Einsatz.
- **Lehrkraft:** Es ist noch offen, ob ein Animationsfilm statt Dreh erlaubt ist.
- **Qualität:** jedes Bild vor dem Zeigen selbst ansehen (nichts abgeschnitten, keine Lücken in
  Formen, keine Artefakte). Abspann mit Quellen und Kennzeichnung der KI-Hilfe einplanen.
- Mit dem Nutzer auf Deutsch sprechen, kurz und konkret.

## 8. Offene Fragen an den Nutzer

- Klassenstufe, Abgabetermin, wörtliche Aufgabenstellung (bisher nur eine Zusammenfassung)
- Erlaubt die Lehrkraft Animation statt Dreh? Wie wird die Einzelnote vergeben?
- Erlaubt die Lehrkraft synthetische Dialoge für die Einzelnote?
- Welche der zwei eingekreisten Personen auf dem Gruppenfoto ist Erijon, wer ist der andere?
- Outfit von V-1: helles Shirt mit „V-1“ (bisher), eigenes schwarzes Shirt oder etwas anderes?

## 9. Szene 2 – The Rejection (17.12.2026, laufend)

Eigener Ordner video-szene2, Figuren aus video-feinschliff/src/figuren kopiert. Szene 1 unverändert lassen. Drehbuch 2.01–2.04 zuerst. Abweichend vom alten Aufnahmeplan nur echte Takes vom ElevenLabs-MCP (eleven_v4, cloned), keine Ersatzstimmen. Erijon2 = V-1, Lewis = Assistant/Felix, Ben = Victor, Duc = Vance/Bystander 1, Daniel = Bystander 2/De Lacey. Vor Generierung Zustimmung prüfen. Noch keine S2-Aufnahme beauftragt. Bei jedem Auftrag sofort ID festhalten, lokal unter public/audio sichern und bei Abbruch vorhandenen Auftrag abrufen, nie blind wiederholen.
Zwischenstand: MCP-Inventar bestätigt alle fünf als cloned (stimmen.json). Gasse, Tür, Lewis, V-1 und Victor in src/Root.tsx, stummer Rohschnitt 2.01–02 bei 24 fps. Timing vorläufig, noch keine Lippensynchronisation.
Freigabe 17.12.2026: Nutzer bestätigt im Chat für alle fünf Einwilligung zur Filmvertonung mit den geklonten Stimmen sowie Klärung der Schul- und Anbietervorgaben. S2-01 Lewis wird jetzt angefordert, vor erneutem Auftrag Status prüfen.
S2-01 einmal gestartet, 36 Credits, Flow G5vBV87sIVQnkmh2YuQR, Generation ssvPaWHAfUq8Y3NjxJEh. Nicht erneut generieren.
