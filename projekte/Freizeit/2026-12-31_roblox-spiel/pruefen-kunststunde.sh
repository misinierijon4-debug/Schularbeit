#!/usr/bin/env bash
# Prüft den Prototyp „Kunststunde“. Er hängt nicht an pruefen.sh und ändert am fertigen Spiel nichts.
set -euo pipefail
cd "$(dirname "$0")"
eigene=(src/shared/Kunststunde src/server/Kunststunde src/client/Kunststunde tests/kunststunde karte/kunststunde)
stylua --check "${eigene[@]}"
selene src/shared/Kunststunde src/server/Kunststunde src/client/Kunststunde
# Die Tests hängen nicht voneinander ab und laufen gleichzeitig
printf '%s\n' erkennen tafel malen | xargs -P 4 -I{} lune run tests/kunststunde/{}
