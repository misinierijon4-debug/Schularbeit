# Szene 3 · Die getrennten Gesten

Zusatz zu `Revision-Buch`. In 3.20 überschnitten sich Felix’ hängende Hand und die linke Hand von De Lacey. Nun nimmt De Lacey seine Hand beim Ausweichen an den eigenen Mantel. Beide Handgelenke und Ärmel lassen sich im selben Bild getrennt verfolgen. Nur diese eine Armhaltung wurde verändert. Keine Änderung an der Handlung, der Bewegung der anderen Figuren, der Kameraführung oder am Einsatz der Geräusche.

**Einmal vom Original bis zum fertigen Doppelpatch:** aus diesem Ordner mit Python, FFmpeg und FFprobe:

```sh
python3 assemble_all.py ../Prototype-V1-Szene-3.mp4 ../Prototype-V1-Szene-3-Buch-und-Geste.mp4
```

**Wenn der Buchschluss schon vorhanden ist:** In diesem Ordner nur den zweiten Patch anwenden:

```sh
python3 assemble.py ../Prototype-V1-Szene-3-Buchschluss.mp4 ../Prototype-V1-Szene-3-Buch-und-Geste.mp4
```

Der angegebene Ausgabename muss unbenutzt sein. Am Originalmaster sind keine Schreibvorgänge erforderlich. Die beiden Bildpatches laufen an unterschiedlichen Stellen der Szene. Die weiterhin im Ordner `../src/` befindlichen Quelldateien unterstützen die Bearbeitung beider Änderungen. Der separate Torso-/Arm-Patch baut ausdrücklich auf der veröffentlichten Buchschluss-Fassung auf. Der separate Foley-Mix wird erst danach im Filmexport ergänzt.
