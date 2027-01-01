#!/usr/bin/env bash
# Prüft das Nachsitzen-Gameplay (7 Formen, 4 Stunden, Kreidewelt, Schule-Hooks, Enden, Formatierung, Selene).
set -euo pipefail
cd "$(dirname "$0")"
stylua --check \
	src/shared/Nachsitzen \
	src/server/Nachsitzen \
	src/client/Nachsitzen \
	src/server/Nacht/Nachsitzen.luau \
	src/client/Nacht/Nachsitzen.luau \
	tests/spielnachsitzen.luau
selene \
	src/shared/Nachsitzen \
	src/server/Nachsitzen \
	src/client/Nachsitzen \
	src/server/Nacht/Nachsitzen.luau \
	src/client/Nacht/Nachsitzen.luau \
	tests/spielnachsitzen.luau
lune run tests/spielnachsitzen
