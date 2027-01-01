#!/bin/bash
set -euo pipefail
d=karte/filmkirmes
python "$d/lokal.py" "$d/texte.lua"
bash "$d/start.sh"
render(){
    ./kino 1280 "$2" 0 "$3" 1 | ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 24 -i - \
        -i "${1}de.srt" -i "${1}fr.srt" -map 0:v -map 1:s -map 2:s \
        -c:v libx264 -threads 4 -preset veryfast -crf 16 -pix_fmt yuv420p -c:s mov_text \
        -metadata:s:s:0 language=deu -metadata:s:s:1 language=fra -disposition:s:0 default -disposition:s:1 0 \
        -movflags +faststart "Kirmes-$1.mp4"
}
if [[ ${1:-intro} == runde ]]; then
    render Einlass 2 192
    render Tausch 3 120
    render Anklage 4 144
    render Finale 5 168
    render Gut 6 480
    render Schlecht 7 360
else
    render Kurz 1 144
    render Lang 0 1104
fi
