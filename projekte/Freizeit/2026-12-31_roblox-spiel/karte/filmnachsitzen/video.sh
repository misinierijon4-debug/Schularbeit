#!/bin/bash
# Im Vorschau-Arbeitsverzeichnis ausführen, siehe README.
set -euo pipefail
D=karte/filmnachsitzen
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=6
texlua "$D/film.lua" "${1:-2}"
if [ ! -s netz.bin ]; then
    blender -b figur.blend -t 6 --python-exit-code 1 -P "$D/netz.py"
fi
blender -b figur.blend -t 6 --python-exit-code 1 -P "$D/haltung.py"
g++ -std=c++17 -fopenmp -O3 -ffast-math -march=native "$D/vorschau.cpp" -o kino
for art in kurz lang; do
    if [ "$art" = kurz ]; then export KURZ=1; else unset KURZ; fi
    ./kino 1280 | ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 24 -i - \
      -c:v libx264 -threads 3 -preset veryfast -crf 15 -pix_fmt yuv420p "$art-raw.mp4"
    for lang in de fr; do
        ffmpeg -y -loglevel error -i "$art-raw.mp4" \
          -vf "subtitles=$art$lang.srt:force_style='FontName=DejaVu Sans,FontSize=15,PrimaryColour=&H00E0EAF0,Alignment=2,MarginV=10,Outline=0,Shadow=0'" \
          -c:v libx264 -threads 6 -preset veryfast -crf 17 -pix_fmt yuv420p -movflags +faststart "Roan-$art-$lang.mp4"
    done
done
