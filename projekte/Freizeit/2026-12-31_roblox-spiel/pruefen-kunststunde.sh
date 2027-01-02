#!/usr/bin/env bash
# Prüft den Prototyp „Kunststunde“. Er hängt nicht an pruefen.sh und ändert am fertigen Spiel nichts.
set -euo pipefail
cd "$(dirname "$0")"
eigene=(src/shared/Kunststunde src/server/Kunststunde src/client/Kunststunde tests/kunststunde karte/kunststunde)
stylua --check "${eigene[@]}"
selene src/shared/Kunststunde src/server/Kunststunde src/client/Kunststunde
lune run karte/kunststunde/bauen
# Beide Orte nur in einen Zwischenordner bauen, spiel.rbxlx bleibt, wie es ist
bau=$(mktemp -d)
trap 'rm -rf "$bau"' EXIT
rojo build --output "$bau/spiel.rbxl"
rojo build kunststunde.project.json --output "$bau/kunststunde.rbxl"
lune run tests/kunststunde/autostart "$bau/spiel.rbxl" "$bau/kunststunde.rbxl"
# Die Tests hängen nicht voneinander ab und laufen gleichzeitig
printf '%s\n' erkennen handyrunde tafel malen karte stunde | xargs -P 4 -I{} lune run tests/kunststunde/{}
