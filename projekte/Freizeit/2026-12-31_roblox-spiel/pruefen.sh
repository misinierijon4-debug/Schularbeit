#!/usr/bin/env bash
# Prüft den Code und baut daraus spiel.rbxlx.
set -euo pipefail
cd "$(dirname "$0")"
stylua --check src tests
selene src
rojo build --output spiel.rbxlx
lune run tests/positionen
lune run tests/monsterposen
lune run tests/spieldatei
