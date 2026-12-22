#!/bin/bash
# Endlauf, wiederaufnehmbar: ./lauf.sh <schrittweite> <zeitlimit_s> [shots...]
# Vorhandene Bilder werden uebersprungen; bei Zeitlimit sauberer Abbruch zwischen zwei Bildern.
cd "$(dirname "$0")"; ST=${1:-1}; LIM=${2:-6900}; shift 2; L=${*:-s6 s5 s3 s4 s2 s1}; T0=$(date +%s)
for m in vol beauty; do for s in $L; do R=$((LIM - $(date +%s) + T0)); [ $R -lt 60 ] && { echo Zeitlimit; exit 0; }
  python3 render.py $s $m --p final --step $ST --limit $R 2>&1 | grep -E "Bilder|Error|error" | grep -v CUEW; done; done
echo LAUF_FERTIG
