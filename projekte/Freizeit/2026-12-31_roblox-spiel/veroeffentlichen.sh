#!/usr/bin/env bash
# Baut das Spiel und veröffentlicht es bei Roblox (bleibt privat, Sichtbarkeit wird nicht geändert).
# Den Schlüssel setzt die Cloud-Umgebung "Roblox" selbst ein. Er steht nie im Repo.
set -euo pipefail
cd "$(dirname "$0")"
PLATZ=83765488165545
./pruefen.sh
datei=$(mktemp --suffix=.rbxl)
trap 'rm -f "$datei"' EXIT
rojo build --output "$datei"
antwort=$(curl -sS -m 60 -X PATCH "https://apis.roblox.com/assets/v1/assets/$PLATZ" \
	--form-string "request={\"assetId\":$PLATZ,\"assetType\":\"Place\",\"published\":true}" \
	-F "fileContent=@$datei;type=application/octet-stream")
vorgang=$(grep -oE 'operations/[^"]+' <<<"$antwort" | head -1) || { echo "$antwort"; exit 1; }
for _ in $(seq 10); do
	sleep 3
	antwort=$(curl -sS -m 20 "https://apis.roblox.com/assets/v1/$vorgang")
	grep -q '"done":true' <<<"$antwort" && break
done
grep -q '"isPublished":true' <<<"$antwort" || { echo "$antwort"; exit 1; }
echo "Veröffentlicht: https://www.roblox.com/games/$PLATZ"
