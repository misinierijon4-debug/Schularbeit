#!/bin/sh
set -eu
# From Dot-project checkout root. --stem offset units are stereo frames at 48 kHz.
python3 nachtfilm/schnitt/tools/assemble_film.py \
  --scenes nachtfilm/bild4/S1-inspektion/Szene1-R2-Nacht-Tuer2.mp4 \
  nachtfilm/bild2/verified-label/Prototype-V1-Szene-2-V7.mp4 \
  nachtfilm/bild3/batch2/stage/Prototype-V1-Szene-3-Buch-und-Geste.mp4 \
  nachtfilm/bild4/monitor-r2/Szene4-Nacht-Monitor.mp4 \
  --credits nachtfilm/credits/attributed/Prototype-V1-Credits.mp4 \
  --audio-override 4=nachtfilm/ton/proofs/scene-4-official-with-breath.wav \
  --score-dir nachtfilm/score/release --score-gain-s3 .72 \
  --stem 3:0:1:nachtfilm/ton/park/release/S3-Objekte-und-Gras.flac \
  --stem 3:5478400:1:nachtfilm/score/projection/scratch-proposal/S3-Bei-Felix.flac \
  --cache nachtfilm/schnitt/out/cache --mode 30 --threads 3 \
  --output nachtfilm/schnitt/out/Prototype-V1-Gesamtfilm-30fps-V6.mp4
