# Auftrag für den Feature-Agenten

Start erst, wenn der Map-Agent fertig ist.

Du baust neue Features in das Roblox-Horrorspiel „Nachtschicht in der Schokoladenfabrik“. Der Nutzer ist kein
Programmierer, spielt nur am Handy und will, dass es nie langweilig wird und richtig gut ist. Antworte auf Deutsch, kurz und einfach.

1. Lies `CLAUDE.md` (Repo und Projektordner), `plan-features.md`, `plan-neue-gefahren.md`, `README.md`.
2. Arbeite auf dem Branch `erijon/nachtschicht-features`, abgezweigt vom Stand, der dir beim Start genannt wird.
3. Baue **nur Paket 1**, ein Feature nach dem anderen, jedes als eigener Commit. Danach stoppen und melden.
4. Neue Dateien statt großer Umbauten: `src/server/Regie.luau`, `src/server/Dosen.luau`, `src/client/Luft.luau` und so weiter.
   Gegenstände nur an vorhandenen Marken oder über neue Tags in `karte/bauen.luau` platzieren. Räume nicht umgestalten.
5. Nicht ändern: `modelle/`, `modelle_fabrik/`, `toene/`, `Figur.luau`, `Ausstattung.luau`. Brauchst du neue Geräusche oder
   3D-Teile, schreibe eine genaue Liste. In `Monster.luau` nur über kleine Schnittstellen wie `Monster.laerm` eingreifen.
6. Für jedes Feature einen Test unter `tests/` anlegen und in `pruefen.sh` eintragen. Bestehende Tests nicht abschwächen.
7. Du lädst nichts zu Roblox hoch. Melde dem Figuren-Agenten (die Sitzung, die dich gestartet hat), wenn Paket 1 fertig
   gepusht ist: was neu ist, welche Zahlen man verstellen kann, was ungetestet ist. Er prüft auf dem Server und veröffentlicht.
8. Sage ehrlich, was du nicht testen konntest. Keine Fotos und keine echten Namen von Kindern ins Repo.
