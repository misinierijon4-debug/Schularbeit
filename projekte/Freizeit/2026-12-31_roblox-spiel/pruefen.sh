#!/usr/bin/env bash
# Prüft den Code und baut daraus spiel.rbxlx.
set -euo pipefail
cd "$(dirname "$0")"
stylua --check src tests karte werkzeug
selene src
lune run karte/bauen
lune run karte/intro
lune run karte/lobby
lune run karte/kunststunde/bauen
lune run karte/kirmes/bauen
lune run karte/nachsitzen/bauen
rojo build --output spiel.rbxlx
rojo build --output spiel.rbxl
lune run tests/spieldatei spiel.rbxl
# Die Tests lesen nur und hängen nicht voneinander ab, deshalb laufen vier gleichzeitig. Schlägt einer fehl, endet alles mit Fehler.
tests=(
	positionen monsterposen hasanposen hasan/bewegung spieldatei ablauf stimmung ausstattung ausstattung-fehler alanimport riese anbau sprache lobby lobbybild
	naechte freischalten spielkirmes spielnachsitzen regisseur rohrruf spieluhr luft lauf verfolgung flucht naehe dosen batterie bildschirm
	duobildschirm ganzerunde rufe hebetor tresor besonderheit schichtzettel kurbeln gruppe gefahren
	film filmkamera schulfilm musik zettel speicher herausforderung schwierigkeit
	# Diese Fälle verwenden die gerade gebauten Modelle, keine feste Datei in /tmp oder Live-Server.
	roanposen roan/skelett hasan/figur kirmes/karte nachsitzen/karte schule/dinge schule/pickup-integration
	kunststunde/karte kunststunde/erkennen kunststunde/malen kunststunde/stunde kunststunde/tafel kunststunde/handyrunde
	filmkirmes/ablauf filmkirmes/kamera filmkirmes/runde filmkirmes/rundenbilder filmkirmes/standbilder
	fabrikklang monsterdebug nachtgegner handydurchlauf handyrettung nachtpfad nachtpfad-api rev24-kirmes-client rev24-nachsitzen nachtgegner-vorlage handystart meshnachlauf handytricks roanvorlage handystart-wrapper monsternavigation handy-kreidewelt handy-menues promptsprache maltuerseite handyfokus duo-checkpoints handy-maskentausch
)
printf '%s\n' "${tests[@]}" | xargs -P 4 -I{} lune run tests/{}
bash tests/veroeffentlichen.sh
