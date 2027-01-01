#!/bin/bash
set -eu
pfad=karte/filmkirmes
g++ -std=c++20 -O3 "$pfad/kino.cpp" -l:libGL.so.1 -l:libEGL.so.1 -l:liblua5.4.so.0 -o kino
convert Koerper_Farbe.jpg -depth 8 rgb:body.rgb
convert Kopf_Farbe.jpg -resize 2048x2048! -depth 8 rgb:kopf.rgb
convert -size 1024x540 xc:'#ecc799' -fill none -stroke '#842c21' -strokewidth 5 -draw 'rectangle 19,19 1005,521 rectangle 32,32 992,508' -stroke none -gravity center -font DejaVu-Serif-Bold -fill '#941527' -pointsize 77 -annotate +0-115 '★   HEUTE!   ★' -fill '#25130c' -pointsize 80 -annotate +0+8 'FREIER EINTRITT' -pointsize 39 -annotate +0+135 'AUJOURD’HUI  •  ENTRÉE LIBRE' -depth 8 rgb:ticket.rgb
