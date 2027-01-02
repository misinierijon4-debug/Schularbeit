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
kirmesspiel/netz
kirmesspiel/wurfbude
kirmesspiel/nachtschirm de
kirmesspiel/nachtschirm fr
kirmesspiel/regeln
kirmesspiel/nacht
kirmesspiel/handy de
kirmesspiel/handy fr
kirmesspiel/jagd 1 gut 1 echt 8
kirmesspiel/jagd 2 gut 1 echt 1
kirmesspiel/jagd 4 gut 1 echt 1
kirmesspiel/jagd 1 kreis 1 - 1
kirmesspiel/jagd 2 stur 1 - 2
LISTE
