# AGENTS.md – Hinweise für KI-Agenten (nicht nur Claude)

Dieses Repo enthält Schularbeiten. Die verbindlichen Arbeitsregeln stehen in
[`CLAUDE.md`](CLAUDE.md). Sie gelten für **jeden** Agenten, nicht nur für Claude: zuerst lesen.

## Skills = Anleitungen zum Lesen

Unter `.claude/skills/<name>/SKILL.md` liegen Anleitungen (Ordner ist versteckt!).
Claude lädt sie automatisch, andere Agenten müssen sie **selbst lesen**, bevor sie die
passende Aufgabe angehen. Verweise wie „`remotion-markup` skill“ meinen die Datei
`.claude/skills/remotion-markup/SKILL.md`; Unterdateien liegen im selben Ordner.

| Aufgabe | Zuerst lesen |
|---|---|
| Video mit Remotion | `.claude/skills/remotion-best-practices/SKILL.md`, dann `remotion-create`, `remotion-markup`, `remotion-render` |
| Video-Gestaltung | `.claude/skills/video-design/SKILL.md` |
| Audio/Video bearbeiten | `.claude/skills/ffmpeg/SKILL.md` |
| KI-Stimmen | `.claude/skills/elevenlabs/SKILL.md` (API-Key nie ins Repo) |
| Präsentation (.pptx) | `.claude/skills/schul-praesentation/SKILL.md` |
| Quellen & Recherche | `.claude/skills/recherche-quellen/SKILL.md` |
| Abschlusskontrolle | `.claude/skills/qualitaets-check/SKILL.md` |

## Laufende Projekte

- **Englisch, Kurzfilm „Prototype V-1“ (Animation):** Übergabe und nächste Schritte in
  [`projekte/Englisch/2026-12-17_prototype-v1/UEBERGABE.md`](projekte/Englisch/2026-12-17_prototype-v1/UEBERGABE.md).

## Wichtig

- Antworten und Texte auf Deutsch (außer die Arbeit verlangt eine andere Sprache).
- Fotos echter Personen gehören in einen Ordner `referenzfotos/` (wird von Git ignoriert),
  nie committen und nie ohne Zustimmung an externe Dienste schicken.
- Commit-Nachrichten auf Deutsch, kurz und konkret. `node_modules/` und `out/` nicht committen.
