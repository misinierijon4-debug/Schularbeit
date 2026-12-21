#!/bin/bash
# Kompletter Durchlauf: ./all.sh <preset> [schrittweite] [shots...]
cd "$(dirname "$0")"; P=${1:-final}; S=${2:-1}; shift 2; L=${*:-s1 s2 s3 s4 s5 s6}
for s in $L; do for m in beauty vol comp; do python3 render.py $s $m --p $P --step $S 2>&1 | grep -E "Bilder|Error|error" | grep -v CUEW; done; done
