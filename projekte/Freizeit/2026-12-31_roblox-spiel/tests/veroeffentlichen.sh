#!/usr/bin/env bash
# Ausschließlich lokale Attrappe: JEDER API-Aufruf wird von einem Testprogramm beantwortet.
set -euo pipefail
cd "$(dirname "$0")/.."
ECHTES_LUNE=$(command -v lune)
bau=$(mktemp -d)
trap 'rm -rf "$bau"' EXIT
mkdir -p "$bau/bin" "$bau/werkzeug"
cp veroeffentlichen.sh "$bau/"
if [[ -f werkzeug/uploadstatus.luau ]]; then
    cp werkzeug/uploadstatus.luau "$bau/werkzeug/"
fi
cat >"$bau/pruefen.sh" <<'SH'
#!/usr/bin/env bash
printf 'GEPRUEFTER BINÄRER PLACE' >spiel.rbxl
cp spiel.rbxl "$PRUEF_DIR/erwartet"
SH
cat >"$bau/bin/rojo" <<'SH'
#!/usr/bin/env bash
# Ein zweiter Build nach den Tests kann von den geprüften Bytes abweichen.
touch "$PRUEF_DIR/nochmal-gebaut"
printf 'UNGEPRUEFTER ZWEITER BUILD' >"${@: -1}"
SH
cat >"$bau/bin/lune" <<'SH'
#!/usr/bin/env bash
if [[ "$2" == tests/spieldatei ]]; then
    cmp "$3" "$PRUEF_DIR/erwartet" || exit 1
    [[ "${PRUEF_FEHLER:-0}" == 0 ]] || exit 1
    touch "$PRUEF_DIR/exakt-geprueft"
else
    exec "$ECHTES_LUNE" "$@"
fi
SH
cat >"$bau/bin/curl" <<'SH'
#!/usr/bin/env bash
touch "$PRUEF_DIR/api-aufgerufen"
for arg in "$@"; do
    if [[ "$arg" == fileContent=@* ]]; then
        pfad="${arg#fileContent=@}"
        cp "${pfad%;type=*}" "$PRUEF_DIR/hochgeladen"
        printf '{"path":"operations/test-operation"}'
        exit 0
    fi
done
case "${PRUEF_API:-gut}" in
    gut) printf '{"done": true, "response": {"path":"assets/83765488165545","revisionId":"25","isPublished":true}}' ;;
    falsch) printf '{"done":true,"response":{"path":"assets/123","revisionId":"25","isPublished":true}}' ;;
    wartet) printf '{"done":false,"response":{"path":"assets/83765488165545","revisionId":"25","isPublished":true}}' ;;
    keine_revision) printf '{"done":true,"response":{"path":"assets/83765488165545","isPublished":true}}' ;;
    entwurf) printf '{"done":true,"response":{"path":"assets/83765488165545","revisionId":"25","isPublished":false}}' ;;
    fehler) printf '{"done":true,"error":{"code":3,"message":"Testfehler"}}' ;;
esac
SH
printf '#!/usr/bin/env bash\n:\n' >"$bau/bin/sleep"
chmod +x "$bau/pruefen.sh" "$bau/bin/"*
export ECHTES_LUNE PRUEF_DIR="$bau" PATH="$bau/bin:$PATH"
probe() {
    bash "$bau/veroeffentlichen.sh" "$@" >"$bau/ausgabe" 2>&1
}
# Haupttest: Nur die bereits geprüften Bytes sind ein zulässiger Upload.
if ! probe; then
    cat "$bau/ausgabe"
    if [[ -f "$bau/hochgeladen" ]] && ! cmp -s "$bau/hochgeladen" "$bau/erwartet"; then
        echo "FEHLER: Nach der Prüfung erneut gebaut und FALSCHE Bytes an das Uploadprogramm übergeben."
    fi
    exit 1
fi
if [[ -e "$bau/nochmal-gebaut" ]] || ! cmp -s "$bau/hochgeladen" "$bau/erwartet"; then
    echo "FEHLER: Nach der Prüfung nochmals gebaut; hochgeladene und geprüfte Bytes unterscheiden sich."
    exit 1
fi
cmp "$bau/hochgeladen" "$bau/erwartet"
[[ -e "$bau/exakt-geprueft" ]]
grep -q 'Revision 25' "$bau/ausgabe"
# Check-only und ein fehlgeschlagener Kandidat dürfen keine API berühren.
rm -f "$bau/api-aufgerufen" "$bau/hochgeladen"
probe --check-only
[[ ! -e "$bau/api-aufgerufen" ]]
if PRUEF_FEHLER=1 probe; then exit 1; fi
[[ ! -e "$bau/api-aufgerufen" ]]
# Jeder echte Upload verlangt eine abgeschlossene Operation am RICHTIGEN Ort.
for fehler in falsch wartet fehler keine_revision entwurf; do
    if PRUEF_API="$fehler" probe; then
        echo "Falsches Erfolgssignal für $fehler"
        exit 1
    fi
done
echo "Veröffentlichungsprüfung: identischer geprüfter Upload, reine Vorschau ohne API, richtige Orts-ID + Revision, kein Erfolg bei laufender/fehlerhafter Operation."
