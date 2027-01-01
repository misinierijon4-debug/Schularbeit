#!/bin/sh
set -eu
cd "$(dirname "$0")"
texlua tests/filmnachsitzen/stand.lua
texlua tests/filmnachsitzen/film.lua
texlua tests/filmnachsitzen/runde.lua
