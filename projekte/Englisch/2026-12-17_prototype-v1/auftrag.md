# Auftrag

| Punkt | Angabe |
|---|---|
| Fach | Englisch (laut Arbeitsblatt, siehe unten) |
| Klassenstufe / Schulform | vermutlich Oberstufe (Annahme aus dem ersten Konzept) – **bitte bestätigen** |
| Thema | Kurzfilm „Prototype V-1“, frei nach Nick Dears Bühnenfassung von *Frankenstein* |
| Art der Arbeit | Kurzfilm, ursprünglich gefilmt, jetzt als **Animationsfilm** (Remotion) |
| Länge | ca. 9 Minuten laut Skript v3; Animationsfassung (`drehbuch.md`) geschätzt ca. 10 Minuten plus Abspann, 4 Szenen |
| Abgabe- bzw. Vortragstermin | **offen** |
| Format | MP4, 1920×1080, 30 fps; die Handyaufnahmen im Film als 9:16-Ausschnitte |
| Einzel- oder Gruppenarbeit | Gruppe mit 5 Personen: Ben (Victor), Erijon (V-1), Duc (Vance / Bystander 1), Lewis (Assistant / Felix), Daniel (Bystander 2 / De Lacey) |

## Aufgabenstellung der Lehrkraft (möglichst wörtlich)

Arbeitsblatt „Creative Project: Reimagining *Frankenstein* (Nick Dear's Stage Adaptation)“.
Zusammenfassung aus dem ersten Konzept der Gruppe (Ordner `projekte/Englisch/2026-11-27_frankenstein-reimagining/`
auf dem Branch `erijon/wizardly-feynman-c6jy20`, PR #8), nicht wörtlich:

> Choose one core theme from the play, translate it into a modern or alternative context and
> express it through a creative medium. Your creation must carry a clear message for a modern
> audience.

- Step 1: Brainstorming: ein zentrales Thema und eine moderne Parallele (z. B. KI)
- Step 2: Format wählen, detailliertes Skript bzw. Storyboard auf Englisch; Figurendynamik und
  philosophische Tiefe von Dears Stück, **Umkehr von Opfer und Täter**
- Step 3: Produktion: Ton, Stimmung, Ästhetik, vor allem **sprachliche Korrektheit**
- Step 4: Begleittext (Englisch): 1. core message, 2. dramatic links, 3. creative choices

Noch offen: Ist ein Animationsfilm statt eines gefilmten Films erlaubt? („creative medium“ spricht
dafür, trotzdem bei der Lehrkraft nachfragen.)

## Bewertungskriterien

Laut Arbeitsblatt (Zusammenfassung, siehe oben):

1. Content and analytical depth (Textverständnis, Transfer des Kernkonflikts)
2. Creativity and originality (künstlerische Vision, klare Botschaft)
3. Language and expression (Wortschatz, Stilmittel, Register, Wirkung)
4. Reflexion (Begründung der kreativen Entscheidungen und Textbezüge)

Laut Skript gibt es außerdem eine **Einzelnote** pro Person („Big moment for the individual
grade“). Sprechanteile, gezählt aus `drehbuch.md`: Erijon 396 Wörter, Ben 241, Duc 190, Daniel 172,
Lewis 132. Offen: Wie wird die Einzelnote vergeben, wenn man die Gruppe im Animationsfilm nur hört?

## Besondere Vorgaben

- Grundlage für die Animation: `drehbuch.md` (Skript Version 4, Animationsfassung, Dialog
  unverändert aus v3) und `aufnahmeplan.md` (Sprachaufnahme, ersetzt den Drehplan).
- Originale: `material/Prototype_V-1_Film_Script_v3.pdf` (Skript), `material/Prototype_V-1_Drehplan.pdf`
  (Drehplan für die gefilmte Fassung, nur noch Referenz).
- Regeln zur KI-Nutzung: **offen** (Kennzeichnung im Abspann einplanen).

## Entscheidungen für die Animation

- Figuren sehen den fünf Gruppenmitgliedern ähnlich: [Stil B – Flächengrafik](entwuerfe/stile/stil.md), erkennbar an Frisur,
  Haarfarbe, Hautton, Brille/Bart, Statur und Kleidung. Vorlage sind Fotos der Gruppe.
- Fotos bleiben **außerhalb des Repos** (Ordner `referenzfotos/` wird nicht committet), alle fünf
  müssen einverstanden sein. Committet werden nur die gezeichneten Figuren.
- Stimmen (Entscheidung vom 17.12.2026, löst den früheren Vorschlag ab): Die Gruppe will die
  Rollen nicht selbst einsprechen, sondern ihre **eigenen Stimmen mit ElevenLabs klonen** lassen.
  Bedingungen: Jede der fünf Personen stimmt dem Klonen ihrer Stimme zu und nimmt selbst eine
  saubere Stimmprobe auf (`aufnahmeplan.md` hilft dabei). Der API-Key kommt nie ins Repo und nie
  in den Chat, sondern wird als Credential der Umgebung hinterlegt. Mit der Lehrkraft klären, ob
  das für die Einzelnote reicht (laut Skript zählt die Darstellung). Im Abspann als KI kennzeichnen.
- Bis dahin: Platzhalterstimmen (Piper, offline) nur zum Testen von Timing und Lippenbewegung.
- Testszene von ca. 30 Sekunden (Shots 1.05-Ende bis 1.11): **gebaut**,
  `Testszene_30s_Platzhalter.mp4`. Danach der ganze Film.
- Im Begleittext (Punkt „creative choices“) begründen, warum der Film animiert ist.

## Eigene Ideen / Schwerpunkte

-
