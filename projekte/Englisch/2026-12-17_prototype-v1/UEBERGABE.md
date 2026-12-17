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
video/                      Remotion-Projekt (React → MP4), Remotion 4.0.550
├── src/Root.tsx            registriert die Stills "Figurenblatt-Erijon" und "Kopf-Erijon"
├── src/figuren/typen.ts    Typen: Aussehen, Outfit, Pose (+ Mimik-Voreinstellungen)
├── src/figuren/Figur.tsx   Figur in Vorderansicht als SVG: Kopf, Augen (Blinzeln, Blick),
│                           Brauen, Mund (offen/Breite/Lächeln), Arme mit Ellbogen, Atmen
├── src/figuren/formen.ts   Hilfen: Strähnen (spitz zulaufende Bänder), glatte Linien
├── src/figuren/erijon.tsx  Erijon: Farben, Outfits (V-1, Alltag), Haare hinten/vorne
└── src/blaetter/           Figurenblatt (Ganzkörper, 6 Ausdrücke, Mundformen), Kopf-Test
entwuerfe/                  gerendertes Figurenblatt v2 (aktueller Stand zum Anschauen)
```

Koordinaten der Figur: Fußmitte = (0,0), y nach oben negativ, Augen bei y ≈ -862, Kinn -756.
Der Kopf wird um 1,12 vergrößert (`KOPF_SKALA` in `Figur.tsx`).

## 3. Umgebung einrichten (getestet aus frischem Klon)

Voraussetzungen: Node.js ≥ 20.19 oder ≥ 22.13, npm, Git, FFmpeg, Internetzugang (beim ersten
Rendern lädt Remotion seinen eigenen Headless-Chrome herunter).

```bash
cd projekte/Englisch/2026-12-17_prototype-v1/video
npm ci
npx remotion compositions                                   # listet Figurenblatt-Erijon, Kopf-Erijon
npx remotion still Figurenblatt-Erijon out/figurenblatt.png # Figurenblatt rendern
npx remotion still Kopf-Erijon out/kopf.png                 # großer Kopf zum Vergleich
npx remotion studio                                         # Vorschau im Browser (falls möglich)
```

`out/` und `node_modules/` werden nicht committet. Unter Linux fehlen manchmal Bibliotheken für
Chrome; dann die Fehlermeldung lesen und die genannten Pakete installieren.

Remotion-Wissen steht in `.claude/skills/remotion-*/SKILL.md` (Einstieg:
`remotion-best-practices`). Diese Dateien bitte lesen, bevor du Remotion-Code schreibst
(z. B. Animationen nur über `useCurrentFrame()` + `interpolate()`, keine CSS-Animationen).

## 4. Rückmeldung des Nutzers (wichtig!)

Der Nutzer ist **sehr unzufrieden** mit den bisherigen Figuren:

- v1: Haare als runder Lockenhelm, Gesicht zu rund („zu viel Gesichtsfett“), kein Scheitel.
- v2 (aktueller Stand, `entwuerfe/`): Mittelscheitel und schmaleres Gesicht eingebaut, aber
  **„Meine Haare sehen nicht gut aus und man erkennt mich gefühlt nicht.“**

Ehrliche Einschätzung des bisherigen Ansatzes: Haare und Gesicht sind komplett aus Code-Pfaden
zusammengesetzt (Kreise, Bänder). Das wirkt generisch, die Haare sehen wie eine Haube aus statt
wie lockere, wellige Strähnen. Du darfst den Ansatz **grundlegend ändern**, zum Beispiel:

- Haare als sorgfältig gezeichnete SVG-Ebenen (Grundform, Strähnen-Büschel mit Mitteltönen,
  Glanzlichter, einzelne abstehende Locken), Form direkt am Foto abgeglichen.
- Oder, falls du ein Bildmodell hast: einen stilisierten Figurenentwurf aus den Fotos erzeugen
  und ihn danach in animierbare Teile zerlegen (Kopf, Haare, Augen, Mundformen, Körper, Arme)
  als SVG oder PNG-Ebenen. **Fotos nur mit Zustimmung des Nutzers an externe Dienste geben.**
- Prüfe die Ähnlichkeit immer im direkten Vergleich: Fotoausschnitt neben der Figur im gleichen
  Maßstab rendern (nur lokal, nicht committen) und selbst ansehen, bevor du dem Nutzer etwas zeigst.

Alle fünf Figuren müssen am Ende **im gleichen Stil** sein.

## 5. Erijon (V-1): Merkmale aus seinen Fotos

Die Fotos sind nicht im Repo. Der Nutzer schickt sie dir erneut; lege sie in
`referenzfotos/` (wird ignoriert). Bisherige Beobachtungen:

- **Haare (wichtigstes Merkmal):** dunkelbraun, fast schwarz, wellig bis lockig, mittellang,
  viel Volumen oben, Mittel- bzw. leichter Seitenscheitel. Die Wellen fallen locker nach beiden
  Seiten, einzelne Locken hängen in die Stirn (eine markante Locke Richtung Auge), insgesamt etwas
  unordentlich. Seiten bedecken die Schläfen und den oberen Teil der Ohren.
- **Gesicht:** schmal und eher lang, deutliche Wangenknochen, kantiger Kiefer, kein Babyspeck.
- **Brauen:** dunkel, recht kräftig, fast gerade.
- **Augen:** dunkelbraun, mandelförmig, leicht schwere Oberlider (oft entspannter Blick).
- **Nase:** gerade, eher markant, runde Spitze. **Mund:** volle Unterlippe, leichter Bartschatten
  über der Oberlippe.
- **Haut:** warmer, heller bis leicht olivfarbener Ton.
- **Statur:** schlank, sportlich, breite Schultern. Trägt oft schwarzes T-Shirt.

Auf dem Gruppenfoto sind zwei Personen rot eingekreist; **welche davon Erijon ist, ist noch
nicht geklärt** (nicht raten, nachfragen).

## 6. Nächste Schritte (in dieser Reihenfolge)

1. Umgebung einrichten (Abschnitt 3), Figurenblatt rendern, `entwuerfe/` ansehen.
2. Erijons Fotos vom Nutzer holen und die Figur so überarbeiten, dass er sich wiedererkennt.
   Schwerpunkt: Haare. Dem Nutzer ein Figurenblatt zeigen und gezielt nach Rückmeldung fragen.
3. Erst wenn Erijon passt: die anderen vier Personen nach ihren Fotos (der Nutzer schickt sie;
   was schon ausgewertet ist, steht in `figuren_merkmale.md`, bisher Duc),
   je ein Figurenblatt, jeweils Rückmeldung einholen. Den Figuren-Code dafür verallgemeinern
   (pro Person eine Datei wie `erijon.tsx`, Figurenblatt mit Person als Prop).
4. Danach die **Testszene von ca. 30 Sekunden**: Shots 1.06–1.11 aus `drehbuch.md` (Bildschirm
   `INITIALIZING PROTOTYPE V-1...`, POV, V-1 rutscht vom Stuhl, Vance, Assistant, Victor). Sie
   braucht das Labor, alle vier Figuren aus Szene 1 und die Aufnahmen `S1-05` bis `S1-07`.
   Solange die Aufnahmen fehlen: Platzhalter-Timing aus der Zeitschätzung, keine KI-Stimmen
   als Ersatz für die echten Stimmen ausgeben. Erst wenn Stil und Figuren passen, den ganzen
   Film bauen, Shot für Shot als eigene `<Sequence>` (Ablauf: Abschnitt „Videos (Remotion)“ in
   `CLAUDE.md`). Die Regeln unter „Animation rules“ im Drehbuch beachten (Schnitt statt
   Sturz-Animation, keine Ganzkörper-Posen am Boden, Inserts für Hände).

## 7. Regeln für dieses Projekt

- **Fotos:** nur in `referenzfotos/`, nie committen, nie ohne Zustimmung hochladen. Auf dem
  Gruppenfoto sind auch Mitschüler, die nicht mitspielen: die nicht verwenden.
- **Einverständnis:** Alle fünf müssen einverstanden sein, dass Figuren nach ihrem Aussehen
  entstehen.
- **Stimmen:** Empfehlung an die Gruppe: Rollen selbst einsprechen (Einzelnote hängt laut Skript
  an der Darstellung). Keine KI-Klone ihrer echten Stimmen. KI-Stimmen höchstens als Platzhalter.
- **Lehrkraft:** Es ist noch offen, ob ein Animationsfilm statt Dreh erlaubt ist.
- **Qualität:** jedes Bild vor dem Zeigen selbst ansehen (nichts abgeschnitten, keine Lücken in
  Formen, keine Artefakte). Abspann mit Quellen und Kennzeichnung der KI-Hilfe einplanen.
- Mit dem Nutzer auf Deutsch sprechen, kurz und konkret.

## 8. Offene Fragen an den Nutzer

- Klassenstufe, Abgabetermin, wörtliche Aufgabenstellung (bisher nur eine Zusammenfassung)
- Erlaubt die Lehrkraft Animation statt Dreh? Wie wird die Einzelnote vergeben?
- Nimmt die Gruppe ihre Stimmen wie in `aufnahmeplan.md` selbst auf? Bis wann?
- Welche der zwei eingekreisten Personen auf dem Gruppenfoto ist Erijon, wer ist der andere?
- Outfit von V-1: helles Shirt mit „V-1“ (bisher), eigenes schwarzes Shirt oder etwas anderes?
