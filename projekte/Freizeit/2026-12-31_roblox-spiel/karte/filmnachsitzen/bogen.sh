#!/bin/bash
set -euo pipefail
bogen() {
    local name=$1 layout=$2 frames=$3
    local punkte=""
    for i in $frames; do punkte+="eq(n,$i)+"; done
    ffmpeg -loglevel error -y -i "Roan-$name-de.mp4" -vf "select='${punkte%+}',scale=512:288,tile=$layout:padding=5:margin=5:color=0x262724" -frames:v 1 -q:v 2 "Roan-$name.jpg"
}
bogen lang 3x8 "20 65 113 197 234 306 383 415 494 607 625 655 684 738 758 825 856 883 906 926 957 1031 1081 1129"
bogen kurz 2x3 "12 38 62 87 112 133"
