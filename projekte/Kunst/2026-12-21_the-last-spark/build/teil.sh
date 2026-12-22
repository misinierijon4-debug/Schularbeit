#!/bin/bash
# Rechnet einen Teil des Films auf einem eigenen Rechner, wiederaufnehmbar: ./teil.sh <zielordner> <shot:von:bis> ...   (bis = exklusiv)
# Umgebung: OUT = Arbeitsordner der Einzelbilder, LIM = Zeitlimit in Sekunden. Ergebnis je Stueck: <zielordner>/<shot>_<von>_<bis>.mkv (fast verlustfrei, RGB)
Z=$(realpath -m "$1"); shift; cd "$(dirname "$0")"; export OUT=${OUT:-$HOME/spark_render}; LIM=${LIM:-6900}; T0=$(date +%s); mkdir -p "$Z"
declare -A ST=([s1]=0 [s2]=48 [s3]=123 [s4]=380 [s5]=456 [s6]=546)
for t in "$@"; do IFS=: read -r s a b <<< "$t"; M="$Z/${s}_${a}_${b}.mkv"; [ -s "$M" ] && continue
  for m in vol beauty comp; do R=$((LIM - $(date +%s) + T0)); [ $R -lt 60 ] && { echo ZEITLIMIT; exit 0; }
    if [ $m = comp ]; then L=(); else L=(--limit "$R"); fi
    python3 render.py "$s" $m --p final --a "$a" --b "$b" "${L[@]}" 2>&1 | grep -E "Bilder|Error|error" | grep -v CUEW; done
  n=0; for ((i=a; i<b; i++)); do [ -s "$OUT/final/f/$(printf %06d $((ST[$s] + i))).png" ] && n=$((n + 1)); done
  [ $n -eq $((b - a)) ] || { echo "UNVOLLSTAENDIG $t: $n von $((b - a))"; exit 0; }
  ffmpeg -y -loglevel error -framerate 24 -start_number $((ST[$s] + a)) -i "$OUT/final/f/%06d.png" -frames:v $n -c:v libx264rgb -preset medium -crf 4 "$M.tmp.mkv" && mv "$M.tmp.mkv" "$M" && echo "STUECK_FERTIG $M $(du -h "$M" | cut -f1)"; done
echo TEIL_FERTIG
