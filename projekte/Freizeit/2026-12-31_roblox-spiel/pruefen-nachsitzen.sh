#!/usr/bin/env bash
# Prüft alle Dateien von „Roans Nachsitzen“, baut die Karte und startet die Tests.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"
ort="$(mktemp -d)"
trap 'rm -rf "$ort"' EXIT

stylua --check src/shared/Level/Nachsitzen.luau src/shared/Level/NachsitzenTexte.luau karte/nachsitzen tests/nachsitzen \
  src/shared/Schule src/server/Schule src/client/Schule tests/schule
selene src/shared/Level/Nachsitzen.luau src/shared/Level/NachsitzenTexte.luau src/shared/Schule src/server/Schule src/client/Schule \
  karte/nachsitzen/start
lune run karte/nachsitzen/bauen
rojo build nachsitzen.project.json --output "$ort/nachsitzen.rbxlx"
rojo build default.project.json --output "$ort/spiel.rbxlx"
# Die drei Tests hängen nicht voneinander ab und laufen gleichzeitig
lune run tests/nachsitzen/karte & karte=$!
lune run tests/schule/dinge & dinge=$!
lune run tests/schule/ort "$ort/spiel.rbxlx" "$ort/nachsitzen.rbxlx" & orte=$!
fehler=0
for p in $karte $dinge $orte; do wait "$p" || fehler=1; done
exit $fehler
