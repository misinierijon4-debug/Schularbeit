# Die letzte Vorstellung

## Schritt 3 – Vier Filme in der Runde und beide Enden

Die sechs Abläufe verwenden KirmesFilm.rundenbild und FilmKirmes/Runde für die Kamera und die Posen
in der Vorschau und im Spiel. Die MP4-Dateien dienen nur der Ansicht. Mit den Eingaben und Werkzeugen
unter „Lokale Vorschau“ nach netze.py starten.

~~~sh
bash karte/filmkirmes/film.sh runde
bash karte/filmkirmes/rundenbogen.sh
~~~

Der Bildbogen zeigt je zwei Bilder aus 13 Einstellungen. Alle sechs Vorschauen laufen mit 24 Bildern/s
bei 1280 × 720, stumm mit deutschen und französischen Untertiteln. Tonmarken unter KirmesFilm.runden[i].toene.

Zusätzlich zu den Optionen unter „Anschluss“ bestimmt runde den Film. Ohne diese Option läuft der Vorspann.

| runde | Film | Dauer |
|---|---|---|
| 1 | Einlass | 8 s |
| 2 | Tausch | 5 s |
| 3 | Richtige Anklage | 6 s |
| 4 | Finale | 7 s |
| 5 | Gutes Ende | 20 s |
| 6 | Schlechtes Ende | 15 s |

wahl ist der Index in gaeste für die richtige Anklage und den privaten Tausch. Beim Tausch darf der
Server nur dem betroffenen Spieler wahl und tauschSicht=true übergeben. Alle anderen erhalten zur selben
Zeit nur runde=2 ohne Auswahl und sehen fünf Sekunden Schwarz. Kein Überspringen beim Tausch.
Spielzustand, Berechtigungen, Zeitstopp und Abstimmung bleiben bei der Hauptsitzung.

Die animierte Vorschau verwendet die Holzmasken von Hasans Modell und eigene Filmposen. Im guten Ende
wird sein Kopf vollständig durch eine rückwärtige Silhouette ersetzt. In der Vorschau sind die Spielerkörper
und das angebotene Gesicht vereinfacht. Im Spiel werden dafür lokale Kopien der Avatare und des Kopfes verwendet.
Die Pferde drehen mit dem Karussell, ihre Köpfe sind starr. Die Schritte und Hände der Gäste sind stilisiert.
Die lokalen Tests prüfen Abläufe, Kameras, Übersetzungen und die verdeckte Tauschansicht für 1–4 Spieler.
Roblox Studio, echte Geräte und das Zusammenspiel mit dem Server stehen noch aus.

### Archiv der elf Standbilder

Elf gerenderte Kameraproben für vier Rundenfilme und beide Enden. Der freigegebene Vorspann bleibt unverändert.
Die Zeiten in `runde.luau` zählen ab Beginn des jeweiligen Films. Sie legen die gezeigte Pose fest.
Im Spiel erscheinen die internen Motivnamen nicht.

| Bilder | Szene | Gezeigter Moment |
|---|---|---|
| 01–02 | Einlass | Hasan an den Fäden, danach die Verbeugung |
| 03–04 | Tausch | Die Maske aus dem Intro und der freie Haken, danach das Angebot. Nur für den Getauschten vorgesehen |
| 05–06 | Richtige Anklage | Der Riss und Hasans Beifall |
| 07 | Finale | Die zweite Holzmaske am Hinterkopf |
| 08–09 | Gutes Ende | Jemand reicht Hasan die Hand. Er steht wieder und gibt das Stück Schokolade ab. Die Kamera bleibt hinter ihm |
| 10–11 | Schlechtes Ende | Erst erkennt ihr die Masken in der Scheibe, dann klatscht ihr selbst auf den Rängen |

Die Eingaben der Intro-Vorschau wiederverwenden. Für die Einzelbilder werden außerdem Blender 4.3,
Hasan.gltf, Hasan.bin und beide Farbtexturen benötigt. Die Vorschau nutzt die bereits berechneten
Pferde, die Platzierung des Karussells und die lachende Maske aus dem Intro. Modellzweig und Karte bleiben unverändert.

~~~sh
python karte/filmkirmes/lokal.py tests/filmkirmes/rundenbilder.luau
blender -b -t 8 -P karte/filmkirmes/probe.py -- 832 --runde 1 2 3 4 5 6 7 8 9 10 11
~~~

Vorläufig sind die Avatare, das angebotene Spielergesicht, die Hände der Gäste, die Schokolade,
die Zelt- und Kassenkulisse, die Fäden und der Leuchtriss. Die Spiegelung ist für diesen Blickwinkel
mit einem zweiten Figurenpaar gestellt. Die Haltungen sind lokale Modellposen. Es werden keine realen
Gesichter verwendet. Beim Ablegen der Maske ist der gesamte Kopf durch eine Haarsilhouette ersetzt.


## Die letzte Vorstellung – Vorspann

Schritt 2. Lang 46 s, kurz 6 s. Beide Vorschauen sind stumm, 1280 × 720 bei 24 Bildern pro Sekunde.
Die MP4-Dateien haben auswählbare deutsche und französische Untertitel. Keine Video- oder Tondatei im Spiel.
Tonmarken stehen in KirmesFilm.toene und KirmesFilm.kurztoene. Das Becken liegt bei 41,20 s.
Die Bewegung beginnt analytisch genau dort. Bei 24 fps ist das erste bewegte Bild bei 41,2083 s.

## Lokale Vorschau

Aus dem Projektordner arbeiten. Nur lokale Kopien anlegen. Zusätzlich zu den Hasan-Dateien unten benötigt die
Animation die folgenden Eingaben aus erijon/kirmes-detail (69dfebd).

- karte/Kirmes.rbxm als Detail.rbxm
- modelle_kirmes/formwerk.py, masken.py und pferde.py unter detail/

Die geschnitzten Formen werden lokal mit VTK aus den Abstandsfeldern berechnet. Keine fremden Dateien bearbeiten.
Linux mit NumPy, SciPy, VTK, g++ mit C++20, liblua5.4, libGL, libEGL (Mesa), liblz4, libzstd,
ImageMagick mit DejaVu Serif Bold und FFmpeg mit libx264.

~~~sh
bash pruefen-filmkirmes.sh
OPENBLAS_NUM_THREADS=1 python karte/filmkirmes/netze.py
bash karte/filmkirmes/film.sh
bash karte/filmkirmes/bogen.sh
~~~

Bei neuen Eingabemodellen einen frischen Arbeitsordner verwenden, da netze.py bereits erzeugte Schnitzereien
wiederverwendet. Die Ausgabedateien, lokalen Kopien, Texturen und Zwischenstände bleiben außerhalb des Commits.

## Anschluss durch die Hauptsitzung

Das Client-Modul FilmKirmes liefert start(optionen) und gibt eine Stop-Funktion zurück. Vor Beginn alle
Vorlagen bereitstellen. Der Aufrufer hält Gruppe, Spielsteuerung und Uhren an und gibt sie in fertig wieder frei.
Optionen für start sind

- film und texte als geladene Module aus shared/Level/KirmesFilm und KirmesFilmTexte, fr als Sprachwahl
- start als Serverzeit, los als gemeinsame unabhängige Zufallszahl, kurz nach dem ersten Ansehen
- gui als PlayerGui, gaeste als gleich sortierte Liste der 1 bis 4 Charaktermodelle
- karussell als Karussell-Modell mit Mittelpunkt im lokalen Kartenursprung und kartenNull als Welt-CFrame dieses Ursprungs
- hasan als montierte Figur, maske als skaliertes MeshPart der MaskeLacht in Originalgröße, Vorderseite +Z
- optional ursprung als freier Ort der Filmkopie, ueberspringen als Meldung an die Gruppenlogik,
  fertig(grund) zum Aufräumen. Bei gemeinsamem Überspringen ruft die Gruppenlogik auf allen Handys die Stop-Funktion auf.

Die Kamera wird nach Ende, Abbruch oder Fehler zurückgestellt. Vier lokale Lampen im Intro, fünf in der Runde, jeweils ohne Schatten. Die
Schatten sind dunkle Silhouetten, damit der Schreck auch ohne Geräteschatten lesbar bleibt.
Keine Änderungen an den Hauptskripten, keine neuen Uploads, noch kein automatischer Start im Hauptspiel.

## Abweichungen und Prüfung

Die Vorschau verwendet KirmesFilm.bild und FilmKirmes/Buehne direkt. OpenGL ersetzt das Roblox-Licht.
Das Karussell verwendet die Platzierung der Detailkarte, die geschnitzten Pferde und vereinfachte
Dach- und Plattformteile. Die maskierte Holzfigur im Publikum und die große Maske stammen aus demselben
Schnitzmodell. Hasans Körper ist das echte Modell mit lokalen Filmposen. Im Vorspann bleiben Kopf und Kiefer ausgeblendet.
Haar, Handschuhe, Hut, Publikum, Zelt, Riesenrad und Kassenrahmen sind Filmrequisiten. Die zwei Spieler sind
in der Vorschau Ersatzfiguren. Im Client werden die übergebenen Avatare kopiert. Die Karte im Film
zeigt in der Vorschau beide Sprachen, im Client nur die gewählte. Die Bildblende durch die Augen ist stilisiert.

Geprüft unter Lua 5.4 mit umgeleiteten Modulpfaden. Der Test zählt maximal 1421 Objekte einschließlich
319 Vorschauobjekten des Karussells. Die Kamera wird gegen die Hüllkörper und der Blickstrahl gegen
Bühnenwände geprüft. Das ist keine exakte Prüfung der Mesh-Dreiecke, der endgültigen Roblox-Teilezahl
oder beliebiger Avatar-Accessoires. Studio, Geräteperformance, Spielanschluss, Ton und Gruppensynchronisation
sind offen.

---

## Die letzte Vorstellung – Standproben

Archiv zu Schritt 1. Die zehn Einzelbilder entstehen in Blender aus den Kamerawerten in
`src/shared/Level/KirmesFilm.luau`. Die Standproben legen noch keine Kamerafahrten oder Schnitte im Spiel fest.
Es gibt weder ein eingebettetes Video noch ein hochgeladenes Asset.

## Nachbauen

Aus dem Roblox-Projektordner arbeiten. Die folgenden **Kopien nur lokal** neben die Projektdateien legen.
Die beiden fremden Zweige bleiben unverändert.

- `karte/Kirmes.rbxm` aus `erijon/level-kirmes` (b841fa7) als `Kirmes.rbxm`.
- Aus `erijon/anim-hasan` (ea4c14f) den Inhalt von `figuren/hasan/Studio/` mit Hasan.gltf,
  Hasan.bin und den Farbtexturen. Die Vorschau nutzt keine Relief- oder Rauheitskarten.

Benötigt Blender 4.3 mit NumPy, liblz4, libzstd und DejaVu Sans Bold unter Linux.
Die Zahl nach -- ist die Breite, dahinter kommen die Bildnummern. Unter 601 Pixeln läuft eine schnelle Lichtprobe.

```sh
blender -b -t 8 -P karte/filmkirmes/probe.py -- 960 1 2 3 4 5 6 7 8 9 10
lune run tests/filmkirmes/standbilder
```

Der kleine Leser in karte.py versteht nur die hier benötigten Eigenschaften der lokalen, vertrauenswürdigen
Kartenkopie. Die Positionen der Karussellteile bleiben erhalten. Materialien, Dachkeile, Glühlampe und Licht
sind Annäherungen. Die Vorschau für zwei Gäste zeigt die rechte Silhouette mit Zylinder (Los 1).
Die Kopfdrehung setzt bei 41,20 s ein. Das Standbild bei 41,36 s zeigt das fertige Profil.

