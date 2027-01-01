#!/usr/bin/env bash
# Prüft den Code und baut daraus spiel.rbxlx.
set -euo pipefail
cd "$(dirname "$0")"
stylua --check src tests karte
selene src
lune run karte/bauen
lune run karte/intro
lune run karte/lobby
rojo build --output spiel.rbxlx
lune run tests/positionen
lune run tests/monsterposen
lune run tests/spieldatei
lune run tests/ablauf
lune run tests/stimmung
lune run tests/ausstattung
lune run tests/riese
lune run tests/anbau
lune run tests/sprache
lune run tests/lobby
lune run tests/lobbybild
lune run tests/regisseur
lune run tests/rohrruf
lune run tests/spieluhr
lune run tests/luft
lune run tests/lauf
lune run tests/verfolgung
lune run tests/flucht
lune run tests/naehe
lune run tests/dosen
lune run tests/batterie
lune run tests/bildschirm
lune run tests/duobildschirm
lune run tests/ganzerunde
lune run tests/rufe
lune run tests/hebetor
lune run tests/tresor
lune run tests/besonderheit
lune run tests/schichtzettel
lune run tests/kurbeln
lune run tests/gruppe
lune run tests/gefahren
lune run tests/film
lune run tests/filmkamera
lune run tests/musik
lune run tests/zettel
lune run tests/speicher
lune run tests/herausforderung
lune run tests/schwierigkeit
