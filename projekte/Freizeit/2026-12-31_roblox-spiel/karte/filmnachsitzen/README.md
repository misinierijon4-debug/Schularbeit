# Gleich wieder da · Roans Nachsitzen

Beide Vorspannfassungen und die neun Standbilder der Rundenfilme sind freigegeben. Die fünf Rundenfilme (Kunst 8 s, Kreidewelt 6 s, Sport 8 s, Gut 22 s, Schlecht 15 s) laufen als Programm im Spiel. Es werden dafür keine Videos geladen. Noch fehlen der Ton, der Anschluss an die Runde und der Test in Roblox.

## Ablauf

- 48 Sekunden beim ersten Mal, 6 Sekunden bei Wiederholung. Das Drehbuch liefert den Zustand für jeden Zeitpunkt. Der kurze Film beschleunigt Bild 9 und übernimmt Bild 10. Beide Vorschauen sind stumm. Die Tonliste steht in NachsitzenFilm.toene und kurzToene. Der Ruck beginnt bei 36,4 s, die erste bewegte Aufnahme liegt bei 36,417 s. Der Mund entsteht von 37,18 bis 38,38 s.
- Die Kreide entsteht aus den Luau-Linien. Ein Strich enthält Anfang, Ende, Breite und optional Deckkraft. Negative Breite markiert das Fensterlicht. Die Vergangenheit verwendet acht Zeichenschritte pro Sekunde. Die Rückfahrt beginnt rechts von Roan vor derselben Zeichnung auf der Tafel in Klasse 1a. Ausgangshöhe, Kameradistanz und Bildwinkel sind aufeinander abgestimmt. Die Kamera fährt ohne Schnitt zurück.
- Der Vorschaurenderer liest die Originalgeometrie aus dem Modellbau und den vorderen Teil des Raumbauers. Er bewegt die Skelettgelenke mit inverser Kinematik und projiziert die Striche mit Tiefentest auf Schiefertafel und Kopf. haltung.py exportiert hierfür auch die relativen Drehungen fürs Spiel. Der Renderer ist nur ein Prüfwerkzeug. Es werden weder Bilddateien noch Videos für die Wiedergabe im Spiel geladen.

## Anschluss durch die Hauptsitzung

Das Modul FilmNachsitzen bietet spiele mit einer Tabelle als Argument an. Es liefert eine Funktion zum sofortigen Beenden zurück.

- klasse ist das aktive Model der 1a an den Koordinaten der Schule. roan ist eine klonbare lokale Vorlage mit den benannten Originalknochen, neutralem Schiefer ohne gemaltes Gesicht und ohne eigene Animation. Die freigegebene Spielfigur muss diese Variante noch bereitstellen.
- wiederholung ist ein Wahrheitswert, spieler eine Zahl von 1 bis 4, sprache ist de oder fr. start ist der gemeinsame Startzeitpunkt in Serversekunden. Bei Gruppen nimmt der Server über den Callback stimme die Stimmen entgegen. Bei Einstimmigkeit die zurückgegebene Funktion auf allen Geräten aufrufen. fertig signalisiert das lokale Ende.
- Die Hauptsitzung verbindet die Auswahl mit Levelstart, Spielerschutz, Eingabesperre, Verbergen der Avatare und Spielanzeige, Ton sowie synchronem Abbruch. Das Modul setzt Kamera und Tafelbeschriftung auch beim lokalen Abbruch zurück. Es startet keine Runde.

## Grenzen der Prüfung

Die Vorschaumaterialien, Beleuchtung, Pultdetails, Stuhl, Heft und Stift sind Annäherungen. Spieler erscheinen als Umrisse. Die Vorschau verwendet die Filmposen des Originalskeletts. Die separaten Bewegungen für die laufende Runde bleiben unberührt. In der Vorschau wird das Skelett mit vollständigen Matrizen bewegt, im Client interpolieren die reduzierten Drehspuren. Die schnelle Fassung verwendet in der Zeichnung das jeweils vorherige verfügbare Bild des langen Films.

Geprüft sind Zeitplan, endliche Zahlen, Textpaare, Strichgrenze, Wiederverwendung der Teile, Kamerakorridore, Anschluss der Projektion und Schreckzeit. Keine vollständige Kollisionsprüfung der importierten Karte. Roblox Studio, endgültige Bone-Ausrichtung, Abdeckung der vorgefertigten Gesichter, Kontakt der Hand, freie Sicht auf echten Geräten, Leistung und gemeinsames Überspringen sind offen.

## Nachbauen ohne Änderungen an anderen Zweigen

`./pruefen-filmnachsitzen.sh` prüft die Bilddaten und die Wiederverwendung der Teile mit texlua. Das ist kein Studio-Test.

Die folgenden Schritte laufen in einem **leeren Arbeitsverzeichnis**. Von diesem Zweig nur die Filmdateien mit Ordnerstruktur kopieren. Zusätzlich als reine Eingaben bereitstellen, ohne Merge:

- Schule aus `84eef13bc294b3aeab1c643a4a692fad0b77b004` im selben Spielordner, Dateien `karte/nachsitzen/klasse1a.luau` und `karte/nachsitzen/schulwerk.luau`.
- Modell aus `2d3b0a297a89aee75b08eaffb4c15706973b3cc6` unter `projekte/Spiel/2027-01-01_roan-3d-modell/build/`. Als `build/` im Arbeitsverzeichnis werden modell.py, geo.py, bauen.py und posen.py gebraucht.

Linux, texlua, Blender 4.3 mit NumPy und SciPy, Python mit NumPy, SciPy, Pillow und VTK, Schrift DejaVu Sans. Der Modellbau verwendet VTK für die Oberfläche der Hände. Nur die selbst erzeugte te.pkl laden.

```sh
D=karte/filmnachsitzen
texlua "$D/ausgeben.lua" de 2
texlua "$D/raum.lua"
python "$D/tafel.py"
OPENBLAS_NUM_THREADS=1 python "$D/vorbereiten.py"
blender -b -t 8 -P "$D/figur.py"
BREITE=80 PROBEN=24 blender -b figur.blend -t 8 -P "$D/render.py" -- 10 8 6 7
python "$D/tafel.py" film
```

Für Französisch `fr` statt `de`. BREITE ist der Prozentsatz der 1600 × 900 großen Ausgabe. Die vier 3D-Ansichten werden mit 1280 × 720 berechnet. Die JPGs sind nur zur Sichtprüfung.

## Video und Sichtprüfung

Nach dem Bau von figur.blend und raum.txt im selben Arbeitsverzeichnis ausführen. Zusätzlich g++ mit OpenMP und FFmpeg mit libx264 und libass bereitstellen.

```sh
bash karte/filmnachsitzen/video.sh 2
bash karte/filmnachsitzen/bogen.sh
```

Die Zahl gibt die Gruppengröße vor. Bei geänderter Raum- oder Modellgeometrie netz.bin vor dem nächsten Export neu erzeugen. Die Bögen enthalten mindestens zwei Zeitpunkte je Einstellung. Die Videos verwenden H.264, 1280 × 720, 24 Bilder pro Sekunde und eingebrannte Untertitel in der jeweiligen Sprache.

## Standbilder der Runde und Enden

Nach dem Bau von figur.blend und raum.txt zusätzlich die folgenden Quelldateien unter input/ mit demselben relativen Pfad wie im Spielordner bereitstellen. Nur Lesekopien aus den vertrauenswürdigen Projektzweigen verwenden. Der Renderer führt Teile daraus lokal aus.

- erijon/kunststunde (10c47639) liefert src/shared/Kunststunde/Szene.luau für die Tafelumrisse.
- erijon/level-nachsitzen (f5195f93) liefert modelle_nachsitzen/schulteile.py und karte/nachsitzen/erdgeschoss.luau für Schulausschnitte und Seilpositionen.

Mit Blender, texlua, Pillow, NumPy, SciPy und DejaVu Sans aus dem Arbeitsverzeichnis ausführen.

```sh
D=karte/filmnachsitzen
texlua "$D/runde.lua"
for i in 1 2 3 4 5 6 7 8 9; do
  BREITE=72 PROBEN=14 OPENBLAS_NUM_THREADS=1 blender -b figur.blend -t 8 --python-exit-code 1 -P "$D/runde.py" -- "$i" || exit 1
done
python "$D/abzug.py" ausgabe
```

M.runde enthält die Zeitpunkte und Kameras der freigegebenen Standbilder. Die Vorschau verwendet zwei Beispielavatare, nachgestellte Posen, eigene Beleuchtung und vereinfachte Raumdetails. Das Foto zeigt dieselben Erkennungszeichen wie die Kunststunde. Die Standbilder und das Archiv für beide Sprachen bleiben außerhalb des Spiels. Keine Prüfung in Roblox Studio.

## Die fünf Rundenfilme

- `src/shared/Level/NachsitzenRunde.luau`: Kameras, Texte, Tonliste, Licht und Roans Platz als Zahlen. `M.frei` nennt die Kästen, in denen Teile der Karte während des Films unsichtbar sind.
- `src/client/FilmNachsitzen/Runde.luau`: die Bühne. Dieselbe Datei zeichnet das Spiel und die Vorschau.
- `src/client/FilmNachsitzen/RundeSpiel.luau`: Wiedergabe im Spiel, räumt nach Ende, Abbruch und Fehler auf.
- `src/client/FilmNachsitzen/HaltungRunde.luau`: Roans Gelenke, berechnet von `runde_haltung.py`.

Aufruf: `require(FilmNachsitzen).runde({ film = "Kunst", karte = schule, roan = vorlage, spieler = 2, gaeste = { figur1, figur2 }, verstecken = alleFiguren, haut = hautfarbe, sprache = "de", start = serverzeit, stimme = f, fertig = f })`. Der Rückgabewert beendet den Film sofort. In der Gruppe sammelt der Server die Stimmen zum Überspringen.

`gaeste` braucht bei allen dieselbe Reihenfolge wie die Zeichnung: Platz 1 und 3 tragen in der Kreide eine Mütze, Platz 2 und 4 Locken.

Neu berechnen, im Arbeitsverzeichnis von oben:

```sh
D=karte/filmnachsitzen
for n in 1 2 3 4; do mkdir -p spieler$n; texlua $D/runde_export.lua $n; mv film_*.jsonl spieler$n/; done
cp spieler2/*.jsonl .
blender -b figur.blend -P $D/runde_haltung.py            # Gelenke fürs Spiel und Sollwerte für den Test
blender -b figur.blend -P $D/runde_film.py -- Kunst 0 192 2   # Film, von, bis, Schritt
python $D/runde_video.py Kunst
```

Die Vorschau ist stumm, hat 12 Bilder je Sekunde, nachgebaute Räume und zwei Beispielfiguren. Im Spiel stehen die echte Schule und Kopien der echten Spieler. `lune run tests/schulfilm` spielt alle Filme auf einem nachgebauten Handy durch und vergleicht Roans Kopf und Finger mit Blender.
