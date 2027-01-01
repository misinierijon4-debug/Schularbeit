#!/bin/bash
set -eu
for test in standbilder ablauf kamera rundenbilder runde; do
    if command -v lune >/dev/null; then
        lune run "tests/filmkirmes/$test"
    else
        python karte/filmkirmes/lokal.py "tests/filmkirmes/$test.luau"
    fi
done
