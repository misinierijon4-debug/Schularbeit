#!/bin/sh
set -eu
master=nachtfilm/schnitt/out/Prototype-V1-Gesamtfilm-30fps-V6.mp4
set -- "$master" nachtfilm/bild4/S1-inspektion/Szene1-R2-Nacht-Tuer2.mp4 \
  nachtfilm/bild2/verified-label/Prototype-V1-Szene-2-V7.mp4 \
  nachtfilm/bild3/batch2/stage/Prototype-V1-Szene-3-Buch-und-Geste.mp4 \
  nachtfilm/bild4/monitor-r2/Szene4-Nacht-Monitor.mp4 \
  nachtfilm/credits/attributed/Prototype-V1-Credits.mp4
python3 nachtfilm/schnitt/tools/check_30_fidelity.py "$@" --report nachtfilm/schnitt/checks/fidelity-30-V6.json &
all=$!
python3 nachtfilm/schnitt/tools/check_30_detail.py "$@" --report nachtfilm/schnitt/checks/full1080-detail-V6.json &
detail=$!
wait "$all";wait "$detail"
