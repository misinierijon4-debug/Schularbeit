#!/bin/bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
bilder=()
probe(){
    local film=$1
    shift
    for zeit in "$@"; do
        local bild="$tmp/${#bilder[@]}.png"
        ffmpeg -v error -ss "$zeit" -i "Kirmes-$film.mp4" -frames:v 1 -vf scale=448:252 "$bild"
        bilder+=("$bild")
    done
}
probe Einlass 0.90 3.30 6.21 6.76
probe Tausch 0.97 1.66 3.94 4.38
probe Anklage 1.19 1.94 2.74 4.20
probe Finale 0.71 5.88
probe Gut 0.60 1.47 3.63 6.48 12.74 17.90
probe Schlecht 0.88 2.59 4.41 6.94 10.08 13.37
montage "${bilder[@]}" -tile 2x -background '#161115' -geometry +3+3 -quality 93 Kirmes-Rundenbogen.jpg
