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
video/src/test30/                Testszene (Komposition "Testszene-30s", Ordner "Testszene"):
│                                takte.ts (Timing aus den Audiolängen), shots/A–H, Haende.tsx (POV),
│                                anschluss.ts (Positionen über die Schnitte), stimmen.ts (generiert)
video/public/platzhalter/        Platzhalterstimmen S1-04a … S1-07 (Piper, KI, nicht final)
video/public/sfx/                selbst erzeugte Soundeffekte (build/sfx.py)
Testszene_30s_Platzhalter.mp4    gerenderte Testszene mit Platzhalterstimmen (34 s inkl. Abspann)
```

**Wichtig zum aktuellen Stand (17.12.2026):** Alle fünf Charaktere sind in `main` zusammengeführt und in Remotion Studio registriert. Im direkten Vergleich (`entwuerfe/gruppenbild/`) zeigen sich technische und stilistische Unterschiede zwischen den `stilB/`-Figuren (Erijon, Duc, Daniel: Höhe ~778, Kopfskala 0,74, `<g>`) und `Ben.tsx`/`Lewis.tsx` (Höhe ~998, Kopfskala 1,12, `<svg>`). Details und konkrete Verbesserungsvorschläge stehen in `entwuerfe/gruppenbild/qualitaetsbericht.md`.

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

## Testszene (Stand 17.12.2026)

Gebaut: Ende von 1.05 („Behold…“, „Hit the switch.“) bis 1.11, dazu ein kurzer Abspann.
`Testszene_30s_Platzhalter.mp4`, 1920×1080, 30 fps. Ablauf „erst Ton, dann Bild“: Die Länge
jeder Sprechzeile bestimmt die Shotlänge (`takte.ts`), der Mund folgt der Lautstärke
(`stimmen.ts`). Neu erzeugen:

```bash
# Platzhalterstimmen (Piper + Stimmen außerhalb des Repos, Download siehe Kopf des Skripts)
PIPER=/pfad/zu/piper PIPER_STIMMEN=/pfad/zu/voices python3 build/platzhalter_stimmen.py
python3 build/sfx.py                                   # Soundeffekte
cd video && npx remotion render Testszene-30s out/Testszene.mp4 --crf=20
```

**Echte Stimmen einsetzen:** gleiche Zeilen-IDs, Dateien nach `video/public/stimmen/`, dann
in `build/platzhalter_stimmen.py` die Quelle umstellen (Hüllkurve und Länge werden genauso
berechnet) und `stimmen.ts` neu erzeugen. Die Shots passen ihr Timing von selbst an.

## 6. Nächste Schritte (in dieser Reihenfolge)

1. **Gruppenbild & Qualitätsbericht mit dem Nutzer abstimmen** (`entwuerfe/gruppenbild/Gruppenbild.png`, `Kopfvergleich.png`, `Alle_Rollen.png`, `qualitaetsbericht.md`):
   - Einheitliches Kopf-Körper-Verhältnis und gemeinsames Koordinatensystem für alle 5 Figuren festlegen (damit auch `Blazer.tsx` für Shot 4.34 direkt auf Erijon passt).
   - Technische Vereinheitlichung (Arm-Semantik links/rechts, `koerperNeigung` an der Hüfte für Duc & Daniel, `kopfDrehung` für Duc & Daniel, Nacht-Kleidung, Blinzel-Schwelle).
   - Optionale leichte Stil-Harmonisierung (Hände/Daumen in `teile.tsx`, Schatten-Deckkraft und neutrale Lippen zwischen Ben/Lewis und Erijon/Duc/Daniel angleichen – Gesichter und Frisuren bleiben erhalten).
2. **Testszene: gebaut** (siehe „Testszene“ oben). Feedback der Gruppe einholen. Danach die
   ElevenLabs-Stimmen: Key per Credential-Formular der Umgebung (nie im Chat), Einverständnis
   und eigene Stimmprobe von allen fünf. Erst wenn Stil, Figuren und Stimmen passen, den ganzen
   Film bauen, Shot für Shot als eigene `<Sequence>` (Ablauf: Abschnitt „Videos (Remotion)“ in
   `CLAUDE.md`). Die Regeln unter „Animation rules“ im Drehbuch beachten (Schnitt statt
   Sturz-Animation, keine Ganzkörper-Posen am Boden, Inserts für Hände).

## 7. Regeln für dieses Projekt

- **Fotos:** nur in `referenzfotos/`, nie committen, nie ohne Zustimmung hochladen. Auf dem
  Gruppenfoto sind auch Mitschüler, die nicht mitspielen: die nicht verwenden.
- **Einverständnis:** Alle fünf müssen einverstanden sein, dass Figuren nach ihrem Aussehen
  entstehen.
- **Stimmen:** Die Gruppe hat sich am 17.12.2026 für geklonte eigene Stimmen (ElevenLabs)
  entschieden. Nur mit Zustimmung jeder Person und nur aus ihrer eigenen Stimmprobe; keine
  fremden Stimmen klonen. API-Key nie ins Repo. KI-Stimmen im Abspann kennzeichnen.
  Platzhalterstimmen nur mit klarer Lizenz (`en_GB-alan` ist „All rights reserved“, nicht nehmen).
- **Lehrkraft:** Es ist noch offen, ob ein Animationsfilm statt Dreh erlaubt ist.
- **Qualität:** jedes Bild vor dem Zeigen selbst ansehen (nichts abgeschnitten, keine Lücken in
  Formen, keine Artefakte). Abspann mit Quellen und Kennzeichnung der KI-Hilfe einplanen.
- Mit dem Nutzer auf Deutsch sprechen, kurz und konkret.

## 8. Offene Fragen an den Nutzer

- Klassenstufe, Abgabetermin, wörtliche Aufgabenstellung (bisher nur eine Zusammenfassung)
- Erlaubt die Lehrkraft Animation statt Dreh? Wie wird die Einzelnote vergeben?
- Sind alle fünf mit dem Klonen ihrer Stimme einverstanden? Wann kommen die Stimmproben und
  der ElevenLabs-Key? Erlaubt die Lehrkraft geklonte Stimmen bei einer Einzelnote für die Darstellung?
- Welche der zwei eingekreisten Personen auf dem Gruppenfoto ist Erijon, wer ist der andere?
- Outfit von V-1: helles Shirt mit „V-1“ (bisher), eigenes schwarzes Shirt oder etwas anderes?
