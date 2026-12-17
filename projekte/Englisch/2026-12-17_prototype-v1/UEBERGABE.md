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

### Zwischenstand Szene 2 – 17.12.2026
- Separates lokales Projekt `video-szene2`; GitHub und Szene 1 unverändert. Stil-B-Figuren gegen `video-feinschliff/src/figuren` abgeglichen (11 Dateien identisch).
- S2-01: vorhandener Lewis-Take einmalig via ElevenLabs-MCP abgerufen, keine neue Generierung. Flow `G5vBV87sIVQnkmh2YuQR`, Generation `ssvPaWHAfUq8Y3NjxJEh`, Modell `eleven_v4`. Lokale Originaldatei `video-szene2/public/audio/S2-01-Lewis.mp3`; Container 3,788 s, decodiertes PCM 3,760 s, SHA-256 `a1e3782a6b64cae67d47bca7661d35b061754d6608ed23fdadb50dc571f8f047`. Nicht erneut generieren. In 2.01 startet der Take bei Frame 3 bei 24 fps. Die erste Mundöffnung folgt der gemessenen Sprachhüllkurve; Phoneme (M/B/P, F/V usw.) und endgültige Regie noch prüfen.
- Gasse: Ziegel auf wenige Gruppen reduziert, Türnummer erscheint nur außenseitig, Innenraum heller. 2.01–2.02 in `src/Root.tsx`; 2.03–2.04 als separate stumme Bewegungsprobe in `src/NextShots.tsx` (je 72 Frames). V-1s Dialog in 2.03 ist bewusst noch ohne Take und ohne endgültige Zeitleiste.
- Offen: vollständige Sichtprüfung der bewegten MP4, Phonemabgleich 2.01 und genau einmal S2-02 (Erijon2, „Vic-tor... per-fect... fu-ture...“) nach Abgleich auf bereits vorhandene Takes. Erst dann 2.03 endgültig takten; 2.04 beim Schnitt daran anschließen. Keine neuen ElevenLabs-Credits in diesem Lauf.
- Vorschau-Export: `video-szene2/out/Prototype-V1-Szene-2-Arbeitsprobe.mp4`, 960×540 / 24 fps / 14 s. Erste acht Sekunden mit Lewis, folgende sechs Sekunden stumm. TypeScript-Check bestanden. Offline-SVG/FFmpeg-Vorschau, weil der Remotion-Browser keinen lokalen Render-Server starten konnte. Einzelbilder wurden auf Figuren, Tür und Handy-Auftritt geprüft. Der Ausschnitt in 2.01 wurde nach dem ersten Sichttest tiefer gesetzt; danach Schnitt zurück zum Assistant beim Händewischen. Mundöffnung gegen Aufnahme vorhanden, Konsonantenfeinschliff und abschließender Vollformat-Render bleiben offen.

### Vollfassung nach Rückmeldung
Audio-Aufträge und Wiederanlaufdaten werden unmittelbar in `video-szene2/audio-ledger.jsonl` geschrieben.

### Vollfassung in Arbeit (neue 40-Minuten-Frist)
- Alle 14 Einstellungen sind im Quellcode zusammengestellt (Opening, NextShots, MiddleShots, EndingShots). `src/FullScene.tsx` verwendet die Shotgrenzen und Startframes aus `src/scene2-cues.json`.
- Gesichert und decodiergeprüft sind genau elf Dialog-Takes: S2-01 (vorhanden) plus S2-02–11 (je eine neue v4-Generierung). Keine Dialogdatei doppelt. Der Mix kombiniert die Originalstimmen mit eigenen Foley-Geräuschen. `audio-ledger.jsonl` enthält Generierungs-, Session- und Dateinachweise. S2-X1/X2 scheiterten wegen reiner Regieanweisungen ohne gesprochenen Text; sie wurden bewusst nicht erneut generiert. Das Bild zeigt die Reaktion/den Abgang, separate Lacher fehlen im Mix.
- Erste acht Sekunden: Sturz neu mit Bodenkontakt und Lewis’ Schub/Wischgeste; Kamera neu gesetzt. Lewis erhält geschätzte Lautformen aus Offline-Abgleich mit dem Originaltake (keine verifizierte phonemscharfe Transkription). Andere sichtbare Sprechbewegungen folgen der gemessenen Sprachhüllkurve.
- `python3 tools/mix_scene2.py` (Python/NumPy, FFmpeg) baut `out/scene-2-mix.wav` und `src/scene2-cues.json`. Export-Renderer: `node tools/render_full.cjs --audio out/scene-2-mix.wav --output out/Prototype-V1-Szene-2-Vollfassung.mp4 --width 1920`. Rendering in Full HD wird getrennt geprüft. Szene 1 und GitHub unverändert.
- Vorzeigefassung exportiert: `video-szene2/out/final/Prototype-V1-Szene-2-The-Rejection.mp4` (alle 14 Einstellungen, 75,083 Sekunden, 1.802 decodierte Frames, 1920×1080 bei 24 fps, H.264/AAC). `out/final/QC.json` hat keine Fehler; Schwarz nur am Ende der vorgesehenen Blende. Repräsentatives Bild aus jeder Einstellung im Prüfbogen kontrolliert. Der separate Projektstand enthält alle Originaltakes, Mix, Code, Ledger und diesen Bericht, ohne Zugangsdaten oder Änderungen an Szene 1.

## Revision nach Erijons Sichtung: Bewegung, Livechat, deutscher Akzent
- Nur im separaten `video-szene2` weitergearbeitet. Szene 1 und GitHub unverändert; erste Vollfassung ist separat erhalten.
- Neu choreografiert: Lewis’ Kontakt/Stoß, V-1s Sturz mit eigener Arm-/Handführung und Bodenkontakt, V-1s Abfangen an der Tür und Reaktion, beide Beobachter beim Auftauchen und Abgehen vor den Tonnen, die Übergabe und das Entreißen des Handys. Vordergrund-Gehspuren, einzelne Fußkontakte und Kontaktschatten sichern die Bodenebene.
- `src/LiveChat.tsx` ergänzt neun animierte englische Zuschauerkommentare mit fiktiven Handles in 2.05/07. 2.14 endet enger auf V-1s Gesicht.
- Auf Erijons Wunsch alle elf Dialogzeilen einmal mit den gleichen vier Klonstimmen in ElevenLabs v4 neu gesprochen, mit vorangestellter Regie für einen starken deutschen Akzent im Englischen. Neue Takes unter `public/audio-accent/`; Originaltakes bleiben separat unter `public/audio/`. Sitzungen, Generierungs-IDs und Speicherpfade in `audio-accent-ledger.jsonl`. Technisch decodiert, Pegel geprüft und an die tatsächlich erzeugten Dateien synchronisiert. Die hörbare Akzentstärke ist nicht unabhängig bestätigt.
- `python3 tools/mix_scene2.py --accent` schreibt neuen Mix, Cue-Liste und Lewis' neu zugeordnete Lautformen. Dabei bleiben Ausgangs-Audio und alter Mix erhalten. Die Figurenversion von Szene 1 bleibt Referenz.
- Revisions-Export: `out/revision/final/Prototype-V1-Szene-2-Revision.mp4`, Full HD, 24 fps, 1.856 dekodierte Frames, 77,333 s. Finaler Prüfbogen visuell kontrolliert; Cue- und Bildprüfung ohne Fehler, Dunkelbild nur in der Schlussblende. Die zweite Türhand löst sich beim Eintreten der Beobachter und zieht sich in eine Schutzhaltung zurück. Die 1080p-Datei nutzt den neu gemischten Akzent-Ton. Alte Fassung und alte Tondaten bleiben erhalten.

## Dritte Revision nach vier Screenshots
- Referenzstellen des gemeldeten Videos: 2.03 Frame 286 / 11,917 s, 2.09 f1211 / 50,458 s, 2.11 f1335 / 55,625 s, 2.12 f1385 / 57,708 s.
- Maßstab bleibt Stil B aus Szene 1; in diesem Durchgang keine zusätzlichen Dialogtakes. Alte Fassungen behalten. Quellarbeit und Export laufen separat in `video-szene2` und `out/revision3`. Szenen 3 und 4 sind bis zur Abnahme von Szene 2 pausiert. Musik, Übergänge und Effekte für den Gesamtfilm kommen erst danach.
- `tools/review_scene2.py` erstellt auf gepaarten Vorher-/Nachher-Zeitpunkten Bildstreifen für die konkret beanstandeten Einstellungen.
- V3: Für den Schub, Sturz und die Türszene V‑1s Gesicht aus dem Original-Stil-B-Rig und neu geführte Schulter-, Ellbogen- und Handgelenkbewegungen verwendet. Türkontakt in getrennten Handpositionen mit Abstützen und Lösen. Lewis nutzt unverändert seinen Freigabe-Kopf; zurückhaltendere Mimik. Gasse mit einheitlichem Seitenlicht, deutlicher Bodenkante und weniger blockhaften Tonnen.
- 2.08–2.11: Gleiches Handy und gleiche Asphaltmarkierung beim Schnitt auf das Aufheben. Tiefe Schulterperspektive mit sichtbarem Körper, Hand am Rand, andere Hand stützt. Dieselbe Angebotsgeste reicht über den folgenden Schnitt; erst der Stoß zieht das Handy heran. Die wegnehmende Hand und V‑1s freie Hand haben zusammenhängende Handgelenke.
- 2.12: Durchgängige Ärmel und separate Hand-/Handygriffe, unterschiedliche Blickrichtungen und Originalgesichter von Duc/Daniel; beide Objektivrückseiten sind auf V‑1 gerichtet. Dezente unregelmäßige Schmutzspuren statt kreisförmiger Flecken in 2.13. Unveränderte Akzent-Sprachdateien, Livechat und Cue-Längen. Kein neuer ElevenLabs-Auftrag.
- V3 exportiert: `out/revision3/final/Prototype-V1-Szene-2-V3.mp4`, Full HD, 24 fps, 1.856 dekodierte Frames, 77,333 s. Der Bild- und Tonspurcheck ist bestanden; Schwarzbild nur in der geplanten Schlussblende. Die 14 mittleren Frames und die vier beanstandeten Einstellungen wurden visuell mit der Vorversion verglichen; Handy- und Blickanschlüsse zusätzlich an den benachbarten Schnittframes geprüft.

## Szene 2 – V4 vom 17.12.2026

[Film in Full HD](Prototype-V1-Szene-2-V4.mp4) · Branch `prototype-v1/szene-2-v3` · Komposition `TheRejectionFull` in `video-szene2`. V3 und ihr ZIP bleiben als Ausgangsstand erhalten. Nur die Figurenkopien von Szene 2 wurden geändert. An Szene 1, 3 und 4 in diesem Branch wurde nichts geändert. Musik und Effekte für den Gesamtfilm bleiben offen.

- **2.01–04** Türschlag und Schloss folgen den vorhandenen Tonmarken. Victor blickt vor dem Schließen zur Tür. Durchgehende Perspektive beim Aufrichten, getrennte Höhen der Hände, Abrollen der unteren Hand und Blickwechsel zum ersten Handylicht. Die Augen, die Nase und der Mund bewegen sich bei Drehung innerhalb des ursprünglichen Stil-B-Kopfes.
- **2.05–07** Die neun englischen Kommentare bleiben im Bild. Die Aufnahme setzt nach dem Freeze ohne Zeitsprung ein. V‑1 blinzelt im Gegenlicht und lässt das antrainierte Lächeln nach der Frage wieder fallen.
- **2.08–11** Das Handy schlägt bei Frame 1135 auf. Das Aufheben führt vom Boden zum Gesicht. Beim Stoß um Frame 1254 trennt sich die stützende Hand vom Gerät. Der andere Griff bleibt bis zu Daniels Zugriff erhalten. Dasselbe Display und dieselben Fingerformen laufen über die Schnittgrenze 1266/1267. Aufprall bei 1277. Die Kamera öffnet sich anschließend bis zur belasteten Hand.
- **2.12–14** Gesichtsmerkmale und Brille folgen der Kopfdrehung ohne Streifenverzerrung. Arme schwingen um Schulter und Ellenbogen. Die Schrittphasen entsprechen den beiden Spuren im Mix. V‑1 verlagert sein Gewicht, ehe er die Stützhand hebt. In der subjektiven Sicht sinken die Hände versetzt. Die Schlussnahaufnahme hält nach „Why?“ und blendet langsam aus.

### Ton und erneuter Export

Alle elf englischen v4-Akzent-Takes S2-01 bis S2-11 stammen aus `Prototype-V1-Szene-2-V3-Projekt.zip`. Kein neuer Auftrag. Zum Nachmischen nur `video-szene2/public/audio-accent/S2-*.mp3` und die Vergleichsdatei `video-szene2/public/audio/S2-01-Lewis.mp3` aus dem Archiv entpacken. Den alten Quellcode im ZIP nicht über V4 schreiben. Das bestehende Skript `python tools/mix_scene2.py --accent` benötigt NumPy, SciPy und FFmpeg. Für den Export wurde das Skript in einer Kopie unter `out/video-szene2` ausgeführt. Die versionierten Zeitmarken bleiben unverändert.

Befehle aus `video-szene2` mit vollständigem FFmpeg, ffprobe, installiertem Projekt und Resvg (`npm install --prefix out/renderer-runtime @resvg/resvg-js`). Ohne erneutes Mischen kann der vorhandene Mix `public/audio-accent/scene-2-accent-mix.m4a` anstelle der WAV-Datei verwendet werden.

```sh
node tools/render_full.cjs --backend resvg --audio out/video-szene2/out/scene-2-accent-mix.wav --output ../Prototype-V1-Szene-2-V4.mp4 --width 1920 --jobs 6
python tools/qc_full.py ../Prototype-V1-Szene-2-V4.mp4 --cues src/scene2-accent-cues.json --report out/QC.json --sheet out/QC.jpg
python tools/check_motion.py ../Prototype-V1-Szene-2-V4.mp4
```

Die Bewegungsprüfung braucht NumPy und Pillow. Sie vergleicht jedes benachbarte Bildpaar innerhalb jeder Einstellung, schreibt Bildfolgen und prüft die Tonspur per Kreuzkorrelation gegen den Akzent-Mix. Die Bilddifferenzen dienen zum Auffinden schneller Bewegungen. Sie bewerten keine Anatomie.

### Prüfergebnis und Grenzen

- V4 hat 1.856 Bilder bei 24 fps, 1920 × 1080, 77,333 s, H.264/AAC. TypeScript und beide Prüfskripte bestanden. Nur Frames 1848–1855 sind nahezu schwarz. Der Tonabgleich ergab in jeder Einstellung 0 Samples Versatz bei 12 kHz gegenüber dem gespeicherten Mix.
- Kontrolle über dekodierte Bildfolgen und Bewegungsdifferenzen, mit dichteren Ausschnitten an Tür, Stoß, Hand und Abgang. Keine vollständige audiovisuelle Echtzeitsichtung. Die automatische Prüfung kann einzelne unnatürliche Zwischenposen nicht ausschließen. Besonders den schnellen Wechsel des freien Arms um 52,5 s und die perspektivisch verkürzten Handygriffe bei der Abnahme ansehen.
- Die Lippen folgen gemessenen Sprachhüllkurven und ausgewählten Lautformen. Keine vollständige Phonemabnahme. Die Akzentstärke wurde nicht nach Gehör bestätigt. S2-X1 und S2-X2 fehlen weiterhin, keine Ersatzlacher und keine neuen Sprachaufträge.

## Szene 2 – V5 vom 17.12.2026

[Film in Full HD](Prototype-V1-Szene-2-V5.mp4) · Branch `prototype-v1/szene-2-v3` · Komposition `TheRejectionFull` in `video-szene2`. V3 und V4 bleiben im Repo erhalten.

- **Stimme S2-02 (Sekunde 9):** Zeile *„Victor… perfect… future…“* mit ElevenLabs v4 (**Erijon2**, `public/foley-v5/voice0.mp3`) ohne künstliche Silbentrennung neu aufgenommen; Mundbewegung und Timing in `FullScene.tsx`, `NextShots.tsx` und `src/scene2-v5-cues.json` angepasst.
- **Soundeffekte (Foley):** Synthetische Effekte für Tür, Handy-Fall und Stürze durch ElevenLabs-Foley ersetzt (`public/foley-v5/door*.mp3`, `phone*.mp3`, `body*.mp3`), nach Kontaktbildern ausgerichtet und per `python tools/mix_scene2.py --v5` nach `public/scene-2-v5.m4a` gemischt. Generierungsnachweise stehen in `tools/v5-recordings.json` (ohne Schlüssel oder temporäre URLs).
- **Abnahme:** 1.856 Bilder bei 24 fps, 1920 × 1080, 77,333 s, H.264 (`yuv420p`) / AAC 48 kHz Stereo (14,6 MB). `qc_full.py` (`passed: true`, 0 Fehler, Dunkelbild nur in der Schlussblende 1848–1855), `npx tsc --noEmit`, komplette Audio-Abhörprüfung und Sichtprüfung aller 14 Einstellungen bestanden.

## 10. Szene 3 – The Lesson (17.12.2026)

[Film in Full HD](Prototype-V1-Szene-3.mp4) · [Projektarchiv inkl. Originaltakes](Prototype-V1-Szene-3-Projekt.zip) · Branch `codex/prototype-v1-szene-3` · eigenständiges Remotion-Projekt in `video-szene3` (Kompositionen `Probe` und `TheLesson`, Details in `video-szene3/README.md`).

- **Umfang & Gestaltung:** Alle 31 Einstellungen (3.01 bis 3.31), Originalköpfe aus der Feinschliff-Fassung von Szene 1, Parkbank-Set mit Stimmungswechsel von Gold zu Graublau ab 3.25, Buchübergabe (*Paradise Lost*), Stoß, Handykonflikt, REC-Ansicht und Abschied.
- **Ton (nur Dialog):** Alle 23 Dialogzeilen (S3-01 bis S3-23) mit den drei Klonstimmen (**Erijon2**, **Daniel**, **Lewis**) über ElevenLabs v4 erstellt (46 Takes insgesamt, Nachweise und SHA-256 in `video-szene3/audio-ledger.jsonl`). Die 20-sekündige Lesemontage (3.05–3.08) bleibt frei für Klaviermusik; Musik, Geräusche und finales Mastering folgen im Gesamtschnitt. Die lokalen Audiodateien (`public/audio/`, `public/dialog.wav`) sind gitignored, liegen aber vollständig in `Prototype-V1-Szene-3-Projekt.zip`.
- **Export & Abnahme:** 1920 × 1080, 30 fps, 5.775 Frames (3 Min. 12,5 Sek.), H.264 (`yuv420p`, `tv`, `bt709`) / AAC 48 kHz Stereo (52,2 MB, `-20,5 LUFS`, Peak `-1,81 dBFS`). `npx tsc --noEmit`, `node tools/gelenke.cjs`, `python tools/pruefen.py ../Prototype-V1-Szene-3.mp4` (0 Schwarzbilder, 0 schwarze Ränder, Audio-Korrelation `0,99999–1,00000` für alle 23 Zeilen, alle 46 Take-Hashes verifiziert) sowie Sicht- und Hörprüfung bestanden.

## 11. Szene 4 – The Reversal (v2, 17.12.2026)

Eigenständiges Remotion-Projekt in [`video-szene4/`](video-szene4/UEBERGABE.md) (gemergt aus `prototype-v1/szene-4-v2`): alle 51 Einstellungen (6.399 Frames, 4:26,625, 1920 × 1080 @ 24 fps), 34 ElevenLabs-v4-Dialogtakes und 24 ElevenLabs-SFX. Die fertige Full-HD-MP4 liegt in `video-szene4/Export/` (6 Teile) und lässt sich über `python tools/assemble_original.py` nach `video-szene4/out/Prototype-V1-Szene-4.mp4` zusammensetzen.

## 12. Begleitmaterial

- [Einführung vor dem Film (Sprechtext & Fragen)](einfuehrung.md)
- [Accompanying Text (Word)](Accompanying_Text_Prototype_V-1_Animation.docx)

## 13. Gesamtfilm (17.12.2026)

Alle vier Szenen sind in [`gesamtfilm/`](gesamtfilm/README.md) zu einem Film zusammengesetzt:
S1 R2 → S2 V5 → 0,5 s Schwarz → S3 → S4 v2 → 1 s Schwarz → Abspann. 11:59,5 min, 21.584 Bilder,
1920 × 1080 @ 30 fps (24-fps-Szenen per Bildwiederholung umgerechnet), H.264/AAC, -15 LUFS,
True Peak -1,4 dBTP, 141 MB. Die MP4 liegt in drei Teilen unter `gesamtfilm/Medien/`;
`python3 gesamtfilm/tools/zusammensetzen.py` stellt sie her (SHA-256 `f9eeac29…`).

- **Szene 3** bekam im Gesamtschnitt Musik und Geräusche (vorher nur Dialog): Satie *Gymnopédie Nr. 1*
  (gemeinfrei, Musopen), Park-Atmo, Plattenkratzer bei 3.16, Schritte, Tasche, Stoß, Landung, Handy,
  Summen ab 3.25. Szene 4 bekam den Drone laut Drehbuch (Stopp bei 4.29, Auslaufen bei 4.46).
- **Abspann** mit Besetzung, Vorlagen, Milton-Zitat, Musik- und Geräuschquellen samt Lizenz und
  KI-Hinweis. Vollständiges Verzeichnis: [`quellen.md`](quellen.md).
- **Prüfung** (`gesamtfilm/pruefbericht.json`): Format, Bildzahl, Ton an jeder Teilgrenze 0 ms
  versetzt, Lautheit, True Peak, Schwarzbilder nur an den geplanten Stellen. Kontaktbogen und
  Schnittgrenzen wurden angesehen. **Nicht gemacht:** eine Hörprobe in Echtzeit. Die Pegel und
  Zeitpunkte der neuen Geräusche in Szene 3 sind gemessen und an Einzelbildern ausgerichtet,
  aber nicht nach Gehör abgenommen.

### 13.1 Ton-Überarbeitung nach Cinetic Studio

Audit aller 85 Sprechzeilen, dann Reparatur (Details und Tabelle: `gesamtfilm/README.md`):
V-1 klang dumpfer (+4 bis +8 dB Bass) und war in Szene 4 3–4 dB leiser als die anderen; alle
Stimmen lagen trocken vor halligen Geräuschen; Szene 1 hatte unter dem Dialog fast keinen Raumton;
Klavier und Plattenkratzer in Szene 3 lagen bis 8 LU über dem Dialog. Jetzt: einheitliche
Stimmenkette (Sprecher-EQ, De-Esser, Kompressor), Pegelabstand jeder Zeile halbiert, Raum pro
Schauplatz, Ducking, Stimmen aller Szenen gleich laut, Film -15 LUFS. Sprecher-Mittel liegen
jetzt innerhalb von 1,5 LU. Timing unverändert: alle 82 prüfbaren Zeilen liegen höchstens
0,06 ms neben den freigegebenen Szenen. Mono-Summe nur 0,16 LU leiser. Abspann jetzt in Inter
(serifenlos). **Nicht gemacht:** neue Takes (kein ElevenLabs-Zugang in dieser Sitzung) und eine
Hörprobe in Echtzeit; `gesamtfilm/build/Vorher-Nachher-Ton.mp4` (nach dem Bauen) vergleicht vier
Stellen lautheitsgleich.
