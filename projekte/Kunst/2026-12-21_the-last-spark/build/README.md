# The Last Spark: Film neu erzeugen

Voraussetzungen: Linux, Python 3.13, FFmpeg, Schrift „Inter“ (Paket `fonts-inter`), etwa 20 GB freier Platz.

```bash
pip install bpy==5.3.1 numpy scipy numba opencv-python-headless opencolorio OpenEXR pillow
export OUT=$PWD/out; mkdir -p out/bench   # Ausgabeordner, wird nicht committet

python3 assets/fetch_textures.py         # nur nötig, wenn assets/tex fehlt (Prüfsummen inklusive)
python3 title.py                         # Titelbild
python3 qc.py out/qc.json                # Bewegung, Kontakte und Zahneingriff messen
python3 audio.py out/ton.wav             # Tonspur

./all.sh preview 2                       # schnelle Vorschau: 480 × 270, jedes zweite Bild
./lauf.sh 1 86400                        # Endbilder 1920 × 1080, wiederaufnehmbar
for s in s1 s2 s3 s4 s5 s6; do python3 render.py $s comp --p final; done
python3 bildcheck.py $OUT/final/f out/bildcheck.json
./film.sh $OUT/final/f out/ton.wav ../The_Last_Spark.mp4
python3 makingof.py 150 $OUT/final/f/000273.png ../standbilder/making_of.jpg
```

Der Endlauf überspringt vorhandene Bilder. Bei Abbruch einfach noch einmal starten.
Alle Zufallszahlen haben feste Startwerte. Mehrere Rechner teilen sich die Arbeit mit `teil.sh`
(z. B. `./teil.sh teile s3:0:34 s3:34:67`); so ist auch der fertige Film entstanden.

Weitere Werkzeuge: `lab.py` (Bewegungsstudie ohne Umgebung), `frame.py` (einzelne Bilder im Endlook),
`sheet.py` (Kontaktbogen), `view.py`, `skytest.py`, `preview.py`.
