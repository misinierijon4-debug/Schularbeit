# The Last Spark – technische Dokumentation

29,75 s · 1920 × 1080 · 24 Bilder/s · 714 Bilder · 6 Einstellungen, davon eine 10,7 s lange Plansequenz

## 1. Kurzfassung

Der Film ist echte 3D-Geometrie aus eigenem Python-Code, gerendert mit Blender Cycles auf vier
Prozessorkernen ohne Grafikkarte. Fremd sind nur zehn CC0-Oberflächenfotos und die Schrift
(siehe `quellen.md`). Bild-, Video- oder Audiogeneratoren kamen nicht zum Einsatz.

**Die Überraschung:** Die Halle ist der Brustkorb eines Titanen, der genauso gebaut ist wie der kleine
Roboter OHM, nur 170-mal so groß. Die letzte Einstellung fliegt ohne Schnitt von 1,4 auf 386 Einheiten
Abstand zurück. Titan und OHM stammen aus derselben Modellfunktion. Himmel, Wolkenmeer und der Lichtring
darin kommen aus einem selbst geschriebenen Volumenrenderer.

## 2. Werkzeuge

Blender 5.3.1 als Python-Modul (Cycles, Open Image Denoise), Python 3.13, NumPy, SciPy, Numba, OpenCV,
OpenColorIO, OpenEXR, Pillow, FFmpeg 6.1.1. Rechner: 4 Kerne (Intel Xeon, 2,3 GHz), 15 GB RAM, keine GPU.

## 3. Aufbau des Projekts (`build/`)

| Datei | Aufgabe |
|---|---|
| `spark/kit.py` | Modellierbibliothek: Drehkörper, Profile entlang von Kurven, Zahnräder, Ketten, Federn, Fasen |
| `spark/robot.py` | OHM: 78 einzeln bewegte Teile, Zwei-Knochen-IK, Irisblenden, Lider, Finger |
| `spark/world.py`, `titan.py` | Brustkorb, Steg, Schienen, Getriebe, Herz; Titanen, Bewuchs, Vögel |
| `spark/sim.py` | gekoppelte Physik mit 1920 Schritten je Sekunde, Ereignisprotokoll |
| `spark/anim.py`, `shots.py` | Schrittplanung, Schauspiel, Kamera, alle sechs Einstellungen |
| `spark/orb.py`, `fx.py` | Energie in der Kugel, Funken, Splitter, Staub |
| `spark/mats.py`, `look.py` | Shader, Lichtstimmung je Einstellung |
| `spark/sky.py` | eigener Volumenrenderer für Himmel und Wolken |
| `spark/final.py`, `post.py` | Rendern der Ebenen, Zusammensetzen, Farbe |
| `audio.py` | Geräusche und Musik |
| `qc.py`, `bildcheck.py` | Messung von Bewegung und Kontakt, Prüfung der fertigen Bilder |
| `render.py`, `lauf.sh`, `teil.sh`, `film.sh`, `makingof.py` | Rendern (wiederaufnehmbar), Schnitt, Making-of |

**Nachbauen:** Schritte in `build/README.md`.

## 4. Rendertechnik

- **Path Tracing** (Cycles) mit 8 bis 14 Strahlen je Bildpunkt innen und 20 bis 64 in den Außenbildern, danach Entrauschen mit Albedo- und
  Normaleninformation. Im Vergleich sahen 8 und 16 Strahlen nach dem Entrauschen gleich aus
  (Ausschnittvergleich in S3), deshalb 8 für die meisten Einstellungen.
- **Echte Bewegungsunschärfe** aus gebackenen Bewegungskurven, **echte Tiefenschärfe** aus der Kameralinse.
- **Glas** mit Brechung (IOR 1,45), rostige und blanke Metalle, durchscheinende Blätter, Moos und Gras
  als Geometrie. Das Licht der Kugel hat ein bewegtes Muster und wandert mit der Energie mit.
- **Nebel** in eigenem Durchgang (480 × 270) mit echten Schatten, danach kantengenau hochgerechnet.
  Lichtstrahlen entstehen also aus Verdeckung und sind nicht gemalt.
- **Wolken, Himmel, Lichtring:** Strahlmarsch durch dreidimensionales Rauschen, mit Sonnenschatten und den
  Schatten der Titanen.
- **Farbe:** AgX über OpenColorIO, danach leichte Bernstein-Korrektur, Kontrastkurve, Vignette, Korn.

## 5. Physiksysteme

| System | Verfahren | Kopplung |
|---|---|---|
| Kugel | Rollen ohne Gleiten (I = 2/5 mr²), Rollreibung, Luftwiderstand, freier Fall | drückt den Hebel |
| Getriebe | Gegengewicht, Trommel, vier Räder (32/14, 44/18 Zähne) mit Trägheit | startet durch die Klinke, löst den Haken |
| Pendel | physikalisches Pendel, 9,4 Einheiten, Stoß mit Restitution | trifft die Stütze |
| Bodenplatten | Scharnierphase, dann freier Fall mit Drall | folgen auf den Stoß im Abstand von 0,17 s |
| Kette mit OHM | positionsbasierte Dynamik, 39 Glieder, OHM als 80-fache Masse | trägt OHM über die Lücke, Abwurf als Wurfparabel |
| Nachschwingen | gedämpfte Federn an Ohren, Keimling, Körper; Splitter und Staub ballistisch | reagieren auf Bewegung und Ereignisse |

Zeiten der Kettenreaktion (Sekunden ab Start der Simulation): Hebel 2,90 → Klinke 2,98 → Haken 4,53 →
Stoß 5,89 → Platten 6,05 bis 6,80 → Kugel verlässt die Schiene 10,25 → Fang 10,46.

## 6. Animation

Keine Motion-Capture-Daten und keine fertigen Rigs. Ein Schrittplaner setzt die Füße auf feste Punkte und
rollt sie ab. Das Becken folgt Bahn und Gewicht, die Neigung kommt aus der Beschleunigung. Darüber liegen
von Hand gesetzte Schlüsselposen. Hände greifen per IK, die Finger schließen sich je Bild so weit, bis sie
das Glas berühren. Die Kugel wird aus dem Körper herausgeschoben, falls sie eindringen würde.
Gefühle zeigen nur Blende, Lider, Ohren, Kopf- und Körperhaltung.

## 7. Durchgeführte Prüfungen

**Bewegung und Kontakt (`qc.py`, 68 Messungen, Rohwerte in `build/pruefung/bewegung.json`):** 63 im Rahmen, 5 darüber.
Eine Einheit ist OHMs Körpergröße.

| Messung | Ergebnis |
|---|---|
| Fußrutschen je Bild | höchstens 0,0014 Einheiten |
| Fuß unter dem Boden | 0 |
| Spalt zwischen Händen und Kugel nach dem Fang | 0 (gerundet auf 4 Stellen) |
| Kugel dringt in die Figur ein | höchstens 0,012 Einheiten |
| Kolben an Armen und Beinen greifen ineinander | in allen Einstellungen |

Die fünf Überschreitungen habe ich im Bild angesehen und so gelassen:

- S2, Bild 53, und S4, Bild 39: OHMs Hand ist noch auf dem Weg zum Ziel (0,13 und 0,07 Einheiten).
- S3, Bild 237: Das Bild des Zupackens, die Hand fehlt 0,13 Einheiten und ist hinter Kopf und Kugel verdeckt.
- S3, Bild 151: Der Fuß rollt über die Zehen ab (0,07 Einheiten).
- S3, Bild 172: Geschwindigkeitssprung beim Absprung.

**Fertige Bilder (`bildcheck.py`, `build/pruefung/bilder.json`):** Alle 714 Bilder vorhanden, alle 1920 × 1080,
höchstens 0,1 % rein weiße Pixel. Die Prüfung meldet schnelle Helligkeitswechsel in S1, S2, S3 und S6. Ursachen:
das Aufflackern der Kugel, ihr Puls vor dem Sprung, die Funken beim Aufprall und die schnelle Fahrt durch die Ringe.
An den Nahtstellen zwischen den Rechnern gab es keine Auffälligkeit.

**Sichtprüfung:** Kontaktbögen aller sechs Einstellungen und Ausschnitte in voller Auflösung. Nicht jedes der 714 Bilder
wurde einzeln betrachtet.

**Ton:** 29,75 s, −13,1 LUFS, Spitze −0,1 dBFS vor der Absenkung um 1,5 dB im Schnitt.

**Gefundene und behobene Fehler (Auswahl):**

- Die Kolbenstange am gestreckten Arm löste sich vom Zylinder: ausfahrende Zwischenstufe ergänzt.
- Hände waren nach dem Griff an die Kette bis zu 0,14 Einheiten entfernt: Körper am Griff verankert.
- Ein Fuß sprang im Flug nach hinten, Arm und Füße zuckten vor dem Hechtsprung: Übergänge geglättet.
- Ranken begannen in der Luft: Sie wachsen jetzt aus dem Moos über die Kante.
- Laub und Kanten des Titanen hatten dunkle Säume und Treppen: bis zu 64 Strahlen und keine Glättung der Deckkraft.
- Die Nachweise im Abspann waren über dem Wolkenschatten schlecht lesbar: dunklere Schrift, heller Hintergrund.

## 8. Bekannte Einschränkungen

- **Keine vollständige Starrkörpersimulation.** Die Systeme sind einzeln gerechnet und über Ereignisse
  gekoppelt. Der Ruck, mit dem die fallende Platte die Kette anstößt, ist als Impuls vorgegeben und nicht
  aus einer Kollision berechnet. Fallende Platten stoßen nicht aneinander.
- **OHM ist animiert, nicht simuliert.** Physikalisch gerechnet sind sein Sprung, der Schwung an der Kette
  und der Wurf. Laufen, Fangen und Gesten sind gestaltet.
- **Die Übersetzung 170 : 1 gilt für die Form, nicht für die Physik.** Ein echter Titan dieser Größe würde sich
  viel langsamer bewegen und unter seinem Gewicht zerbrechen.
- **Entrauschen statt vieler Strahlen.** Feine Muster in dunklen, unscharfen Bereichen können weicher
  wirken als bei einem Rendering mit Hunderten Strahlen je Punkt.
- **Kaustiken** der Glaskugel sind angenähert (bewegtes Lichtmuster), nicht gerechnet.
- **Nebel im Innenraum** ist gleichmäßig dicht und streut nur einmal.
- **Der Ton wurde nur gemessen** (Pegel, Lautheit, Zeitpunkte, Spektrum), aber von niemandem abgehört.
- **Keine Zeitstabilisierung beim Entrauschen.** Jedes Bild wird einzeln entrauscht. In dunklen, bewegten Flächen kann
  deshalb feine Unruhe bleiben.
- **Schnelle Bewegungen sind weich.** Bewegungs- und Tiefenunschärfe nehmen Einzelbildern der Verfolgung Schärfe.
- **Rechenzeit.** Ein Innenbild brauchte je nach Rechner etwa 35 bis 130 s, auf dem langsamsten Rechner bis etwa 150 s.
  Der Endlauf lief deshalb auf sechs gleich eingerichteten Rechnern (`teil.sh`). Die übertragenen Stücke waren fast
  verlustfrei gespeichert (im Test im Mittel 0,2 von 255 Stufen Abweichung).
