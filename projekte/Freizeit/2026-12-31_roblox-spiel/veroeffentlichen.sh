#!/usr/bin/env bash
# Baut, prüft und veröffentlicht genau diese Binärdatei (bleibt privat).
# Den Schlüssel setzt die Cloud-Umgebung "Roblox" selbst ein. Er steht nie im Repo.
# --check-only baut und prüft nur, auch ohne Roblox-Zugang.
set -euo pipefail
cd "$(dirname "$0")"
PLATZ=83765488165545
modus="${1:-}"
case "$modus" in
	""|--check-only) ;;
	*) echo "Aufruf: $0 [--check-only]" >&2; exit 2 ;;
esac
./pruefen.sh
datei=$(mktemp --suffix=.rbxl)
trap 'rm -f "$datei"' EXIT
# Keine zweite, ungeprüfte Rojo-Datei nach dem erfolgreichen Build.
cp spiel.rbxl "$datei"
lune run tests/spieldatei "$datei"
hash=$(sha256sum "$datei" | cut -d ' ' -f1)
echo "Geprüfter Place $PLATZ – SHA-256 $hash"
if [[ "$modus" == --check-only ]]; then
	echo "Nur geprüft: Kein Upload."
	exit 0
fi
antwort=$(curl -fsS -m 60 -X PATCH "https://apis.roblox.com/assets/v1/assets/$PLATZ" \
	--form-string "request={\"assetId\":$PLATZ,\"assetType\":\"Place\",\"published\":true}" \
	-F "fileContent=@$datei;type=application/octet-stream")
vorgang=$(lune run werkzeug/uploadstatus start "$antwort")
revision=""
for _ in $(seq 10); do
	sleep 3
	antwort=$(curl -fsS -m 20 "https://apis.roblox.com/assets/v1/$vorgang")
	status=$(lune run werkzeug/uploadstatus status "$antwort" "$PLATZ")
	case "$status" in
		wartet) ;;
		fertig:*) revision="${status#fertig:}"; break ;;
		*) echo "Unbekannter Roblox-Uploadstatus" >&2; exit 1 ;;
	esac
done
if [[ -z "$revision" ]]; then
	echo "Upload noch nicht bestätigt: $vorgang. Prüfe den Vorgang erneut, statt erneut hochzuladen." >&2
	exit 1
fi
echo "Veröffentlicht: https://www.roblox.com/games/$PLATZ – Revision $revision – SHA-256 $hash"
