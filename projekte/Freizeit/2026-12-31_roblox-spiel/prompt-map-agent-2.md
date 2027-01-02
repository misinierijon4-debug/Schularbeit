# Auftrag für den zweiten Map-Agenten: Fabrik realistisch machen

Du baust an der Map unseres Roblox-Horrorspiels „Nachtschicht in der Schokoladenfabrik“ weiter.
Antworte auf Deutsch und einfach, der Nutzer ist kein Programmierer und liest am Handy mit.

## Start

1. Dein Branch ist `erijon/nachtschicht-map`, ausgehend von `erijon/nachtschicht-test` (ganze Map, Schritt 1 bis 3).
   Auf keinen anderen Branch pushen.
2. Hol Figur, Geräusche und Regeln dazu:
   `git fetch origin erijon/eloquent-planck-vxrxfa && git merge FETCH_HEAD`
   Ein Konflikt nur in `spiel.rbxlx` ist normal: Datei mit `./pruefen.sh` neu bauen und committen.
3. Lies im Ordner `projekte/Freizeit/2026-12-31_roblox-spiel/`: `CLAUDE.md` (Qualitätsstandard, gilt immer),
   `map-plan.md`, `spielplan.md`, `README.md`, `toene/README.md`, `modelle/README.md`.
4. Werkzeuge, falls sie fehlen, mit `cargo install --locked`: rojo 7.8.1, stylua 2.7.0 (`--features luau`),
   selene 0.33.0, lune 0.11.2. Downloads von GitHub-Releases sind in der Cloud gesperrt.

## Aufgabe

Die Map funktioniert, soll aber das Niveau von Choco-Alan erreichen: realistisch, dunkel, gruselig,
wie eine echte verlassene Fabrik.

1. **Bestandsaufnahme:** Rendere die jetzige Map aus Augenhöhe (jeder Raum) und von oben. Schreib kurz auf,
   was noch nach einfachen Blöcken aussieht.
2. **Zuerst nur ein Musterraum: die Kesselhalle.** Kessel Nr. 13, Stege, Rohre, Ventile, Nieten, Ketten, Rost,
   gesprungener Boden, Schokolade, die aus Rohren läuft und Pfützen bildet, Licht mit klaren Schatten.
3. **Zeig dem Nutzer Bilder aus Augenhöhe und warte auf sein Okay.** Erst danach die anderen sieben Räume
   im selben Stil, danach Schritt 4 aus `map-plan.md` (Deutsch und Französisch, Handysteuerung, Schwierigkeit).

Wie: Roblox-Bauteile mit passenden Materialien, dazu eigene 3D-Teile aus Blender (Python-Paket `bpy`), wo Blöcke
nicht reichen. Eigene 3D-Teile und Texturen muss der Nutzer erst in Studio importieren. Deshalb wenige,
mehrfach verwendbare Teile bauen, möglichst in einer einzigen GLB-Datei, mit kurzer Importanleitung.
Ohne Import muss das Spiel mit den einfachen Teilen weiter laufen. Fremde Texturen nur mit freier Lizenz
(am besten CC0), Quelle und Lizenz aufschreiben.

## Grenzen

- `modelle/`, `toene/`, `src/client/Monster/`, `src/client/Klang.client.luau`, `src/shared/MonsterPosen.luau`,
  `src/shared/Toene.luau` und `src/shared/ToeneZeiten.luau` nicht ändern. Fällt dort ein Fehler auf, melden.
  Kichern, Jagdmusik, Alarm, Tropfen, Presse und Befreiung sind fertig, dafür nichts Eigenes bauen.
- Grundriss, Türen, Tags, Wege und Spielregeln bleiben wie in `map-plan.md`. Einrichtung versperrt keinen Weg.
- Höchstens etwa 9000 Teile, es muss auf dem Handy laufen. Nur wenige Lichter mit Schatten gleichzeitig.
- Blut nur sparsam als Spuren mit dem Tag `Blut`. Keine Körperteile, keine Verletzungen an Spielern.
- Keine Fotos und keine echten Namen ins Repo.
- Keine Asset-IDs erfinden.
- Roblox Studio läuft nicht in der Cloud. Behaupte keinen Studio-Test. Ein Render ist nur eine Annäherung an
  das Aussehen im Spiel, sag das dazu.

## Fertig ist ein Schritt, wenn

`./pruefen.sh` durchläuft (Tests nicht abschwächen), du die Bilder selbst angesehen hast, alles committet und
gepusht ist, ein Entwurfs-Pull-Request besteht und der Nutzer Bilder, `spiel.rbxlx` und eine kurze Liste zum
Ausprobieren in Studio bekommen hat.
