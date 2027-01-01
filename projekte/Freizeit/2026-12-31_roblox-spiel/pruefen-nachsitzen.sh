#!/usr/bin/env bash
# Prüft alle Dateien von „Roans Nachsitzen“, baut die Karte und startet die Tests.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"

stylua --check src/shared/Level/Nachsitzen.luau src/shared/Level/NachsitzenTexte.luau karte/nachsitzen tests/nachsitzen
selene src/shared/Level/Nachsitzen.luau src/shared/Level/NachsitzenTexte.luau
lune run karte/nachsitzen/bauen
rojo build nachsitzen.project.json --output /tmp/nachsitzen.rbxlx
lune run tests/nachsitzen/karte
