# Filme für Kirmes und Schule: gemeinsame Regeln

Zuerst `CLAUDE.md`, `level-regeln.md` und `plan-vier-naechte.md` (Abschnitt Szenen) lesen. Drehbücher: `film-kirmes.md` und
`film-nachsitzen.md`. Maßstab ist Alans Vorspann: `geschichte.md`, `src/shared/Drehbuch.luau`, `src/client/Film/`,
`karte/intro.luau`, `karte/film_ausgeben.luau`, `karte/film_rendern.py`, `tests/film.luau`, `tests/filmkamera.luau`.

**Gleich gut, aber nicht gleich:** Technik und Qualität wie bei Alan, aber eigene Geschichte, eigener Stil, eigener Schreckmoment. Keine
Einstellung von Alan nachbauen: kein Maskottchen auf einem Sockel, keine Stellenanzeige, kein Tor, das am Ende zukracht.

## Wem gehört was

| | Kirmes | Schule |
|---|---|---|
| Zweig | `erijon/film-kirmes` | `erijon/film-nachsitzen` |
| Zeiten, Kamera, Licht | `src/shared/Level/KirmesFilm.luau` | `src/shared/Level/NachsitzenFilm.luau` |
| Texte Deutsch → Französisch | `src/shared/Level/KirmesFilmTexte.luau` | `src/shared/Level/NachsitzenFilmTexte.luau` |
| Bühne und Effekte | `src/client/FilmKirmes/` | `src/client/FilmNachsitzen/` |
| Kulisse | `karte/filmkirmes/`, `karte/KirmesFilm.rbxm` | `karte/filmnachsitzen/`, `karte/NachsitzenFilm.rbxm` |
| Tests und Prüfskript | `tests/filmkirmes/`, `pruefen-filmkirmes.sh` | `tests/filmnachsitzen/`, `pruefen-filmnachsitzen.sh` |

Alles andere nicht ändern, auch nicht `src/client/Film/`, `Drehbuch.luau`, `Sprache.luau` und `pruefen.sh`. Daraus darf man
lesen und kopieren. Karten, Figuren und Animationen bauen andere Agenten: benutzen, nicht ändern. Was zum Anschließen fehlt, kommt in die PR.

## Technik

- Der Film läuft **im Spiel** mit echter Karte und echter Figur. Keine fertigen Videos, keine Roblox-Animationen, nichts hochladen.
- Alles ist eine reine Funktion der Zeit: gleiche Sekunde, gleiches Bild auf jedem Handy. Das Format ist das von `Drehbuch.luau`:
  Einstellungen mit Kamera (Ort, Blickpunkt, Winkel) und Spuren `{ Sekunde, Wert }`.
- Beim ersten Mal die lange Fassung, danach die kurze. Überspringen geht wie bei Alan.
- Steht eine Figur, ein Raum oder eine Bewegung noch nicht im Repo, nimm einen Platzhalter und schreib ihn in eine Liste.
- Kulisse höchstens 1.500 Teile, höchstens 12 Lichter gleichzeitig an, höchstens 4 mit Schatten.
- Kein Blut, keine verletzten oder leidenden Kinder, keine echten Fotos oder Nachnamen. Höchstens 3 helle Blitze pro Sekunde, Kameraneigung
  höchstens 10 Grad.
- Höchstens ein Satz gleichzeitig, mindestens 2,5 Sekunden lesbar. Der Film ist auch ganz ohne Text zu verstehen.
- Töne nur als Liste: Sekunde, Name, Beschreibung. Die Tondatei baut die Hauptsitzung.

## Prüfen

- Der Test prüft: keine Lücken zwischen Einstellungen, Kamera nie in einer Wand oder Figur, Blick nie verdeckt, jede Zahl gültig, Text in beiden
  Sprachen, Schreck und Ton auf 0,05 Sekunden genau.
- Vorschau als MP4 mit 24 Bildern pro Sekunde, dazu ein Bogen mit mindestens zwei Bildern je Einstellung. Alles selbst ansehen: Erkennt man jedes
  Bild in einer Sekunde, auch auf einem kleinen Handy? Ist etwas abgeschnitten, zu dunkel oder unscharf im Aufbau?
- Ehrlich aufschreiben, was noch nicht in Roblox getestet ist.

## Reihenfolge

1. Standbilder: ein gerendertes Bild je Einstellung des Vorspanns. Zeigen, Okay des Nutzers abwarten.
2. Der lange und der kurze Vorspann als Video. Zeigen, Okay abwarten.
3. Die Filme während der Runde und die beiden Enden.
