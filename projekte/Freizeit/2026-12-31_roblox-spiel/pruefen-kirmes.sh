#!/usr/bin/env bash
# Baut die Karte Hasans Kirmes und führt alle Kirmes-Prüfungen aus: Karte, Regeln, Testspieler und Handy.
set -euo pipefail
cd "$(dirname "$0")"
eigene=(src/shared/Kirmes src/server/Kirmes src/server/Nacht/Kirmes.luau src/client/Kirmes src/client/Nacht/Kirmes.luau)
stylua --check karte/kirmes tests/kirmes tests/kirmesspiel src/shared/Level/Kirmes.luau src/shared/Level/KirmesTexte.luau "${eigene[@]}"
selene "${eigene[@]}"
lune run karte/kirmes/bauen
bau=$(mktemp -d)
trap 'rm -rf "$bau"' EXIT
rojo build kirmes.project.json --output "$bau/kirmes.rbxlx"
# Die Tests hängen nicht voneinander ab und laufen gleichzeitig
xargs -P 4 -I{} sh -c 'lune run tests/{}' <<'LISTE'
kirmes/karte
kirmesspiel/texte
kirmesspiel/geheim
kirmesspiel/stoerung
kirmesspiel/nacht
kirmesspiel/runde 1
kirmesspiel/runde 2
kirmesspiel/runde 3
kirmesspiel/runde 4
kirmesspiel/faul 1
kirmesspiel/faul 2
kirmesspiel/faul 3
kirmesspiel/faul 4
kirmesspiel/faul 5
kirmesspiel/handy 1
kirmesspiel/handy 2
kirmesspiel/handy 3
kirmesspiel/handy 4
kirmesspiel/handy 5
kirmesspiel/handy 6
LISTE
