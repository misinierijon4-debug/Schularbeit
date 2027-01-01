#!/usr/bin/env bash
# Prüft das Kirmes-Gameplay (Regeln, Datenschutz ohne Leck, Server, Client, Formatierung, Selene).
set -euo pipefail
cd "$(dirname "$0")"
stylua --check \
	src/shared/Kirmes \
	src/server/Kirmes \
	src/client/Kirmes \
	src/server/Nacht/Kirmes.luau \
	src/client/Nacht/Kirmes.luau \
	tests/spielkirmes.luau
selene \
	src/shared/Kirmes \
	src/server/Kirmes \
	src/client/Kirmes \
	src/server/Nacht/Kirmes.luau \
	src/client/Nacht/Kirmes.luau \
	tests/spielkirmes.luau
lune run tests/spielkirmes
