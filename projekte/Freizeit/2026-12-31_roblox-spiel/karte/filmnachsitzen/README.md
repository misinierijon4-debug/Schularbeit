# Gleich wieder da · Standbilder

Stand 1 von 3. Die zehn Einstellungen sind **einzelne Zeitpunkte**. Bild 6 zeigt das Ziel der Rückfahrt, Bild 8 das Ende des Kreidestrichs nach dem leeren Gesicht und Bild 10 die erste Berührung der Tür. Noch kein durchlaufender Film. Vor dem nächsten Schritt die Bildfreigabe abwarten.

## Was echt ist

- Die Zeichnungen kommen aus `src/client/FilmNachsitzen/Kreide.luau`. Ein Eintrag enthält Start, Ende und Strichbreite. Negatives Vorzeichen markiert nur das Fensterlicht. Die lokale Tafel kann die Striche als nicht kollidierende Neon-Teile darstellen. Für die Standbilder simuliert ein Software-Renderer Kreidestaub und körnige Strichränder. Es werden keine Bilddateien im Spiel benötigt.
- Die Vorschau wertet den vorderen Bereich von Klasse 1a direkt aus den Schulskripten aus. Die Geometrie von Roan entsteht aus dem Modellcode mit Originalknochen, inklusive Tafelrahmen, Beschlägen und Fingern. Für den leeren Schiefer ist das Relief der vier vorgefertigten Gesichter ausgeschaltet. Der Mund ist eine eigene Zeichnung.
- Die Kameras beziehen sich auf die Schule. Die erste Zeile der Rückfahrt ist der geplante Anschluss an Bild 5. **Noch zu lösen** ist die freie Sicht beim Rückzug aus der Nahaufnahme. Die Figur darf die Kamera dabei nicht durchdringen. Die ebene Zeichnung muss beim Übergang deckungsgleich bleiben.
- Für die Vorschau wird Deutsch oder Französisch ausgewählt. Bild 9 zeigt standardmäßig zwei Plätze. Die Zeichnung unterstützt ein bis vier.

## Vorläufig

1. Eigene Materialien, Beleuchtung und Standposen. Die Sitzhaltung, die Finger am Brett und das Wischen sind im Blender-Skelett gestellt. Aktuell kein Anschluss an RoanPosen. Kopf und Hände brauchen für die Bewegung eine Kollisionsprüfung.
2. Der Exportadapter vereinfacht Rohre und Pultzubehör. Frontwand, Stuhl und Schülertischkante sind ergänzt. Keine Beschriftungen, Schmutzaufkleber oder vollständige Raumhülle. Die Tafel muss für die Szene lokal von Strafsätzen befreit werden. Kein Schreiben in die fremde Karte.
3. Spielerumrisse statt persönlicher Avatare. Die Untertitel und Lichtstreuung sind Annäherungen. Die Standbilder belegen weder die Bildrate noch die Wirkung der Bewegung bei 36,4 Sekunden.
4. Noch offen nach Freigabe sind Zeitsteuerung, Übergänge, Amplituden der Lichtwechsel, Tonliste, Kurzfassung, Überspringen und Tests in Roblox Studio. Die Hauptsitzung schließt den Film später an die Levelauswahl an.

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
