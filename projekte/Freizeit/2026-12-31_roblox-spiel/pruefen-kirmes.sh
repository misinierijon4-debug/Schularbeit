#!/usr/bin/env bash
# Baut die Karte Hasans Kirmes und führt alle Kirmes-Prüfungen aus.
set -euo pipefail
cd "$(dirname "$0")"
stylua --check karte/kirmes tests/kirmes src/shared/Level/Kirmes.luau src/shared/Level/KirmesTexte.luau
lune run karte/kirmes/bauen
rojo build kirmes.project.json --output /tmp/kirmes.rbxlx
lune run tests/kirmes/karte
