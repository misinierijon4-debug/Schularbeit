#!/bin/bash
set -eu
# Zwei Ansichten je Einstellung, zusätzlich darunter die drei Einstellungen der Kurzfassung.
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
i=0
for t in 1 2.5 3.48 7.6 10.65 14.86 15.61 17.76 21 24 26 30.35 32.32 34.46 35.98 39.28 41.1 41.42 43.09 45.2; do
    i=$((i+1))
    ffmpeg -loglevel error -ss "$t" -i Kirmes-Lang.mp4 -frames:v 1 -vf scale=480:270 -q:v 2 "$d/$(printf %02d "$i").jpg"
done
for t in 0.55 1.42 2.11 3.22 3.95 4.6; do
    i=$((i+1))
    ffmpeg -loglevel error -ss "$t" -i Kirmes-Kurz.mp4 -frames:v 1 -vf scale=480:270 -q:v 2 "$d/$(printf %02d "$i").jpg"
done
montage "$d"/*.jpg -tile 2x -geometry +2+2 -background '#140608' -quality 93 Kirmes-Bildbogen.jpg
