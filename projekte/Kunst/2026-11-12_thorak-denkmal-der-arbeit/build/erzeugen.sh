#!/usr/bin/env bash
# Erzeugt Word- und PDF-Datei aus ausarbeitung.md
set -euo pipefail
cd "$(dirname "$0")/.."
NAME=Kunst_Thorak_Denkmal_der_Arbeit
pandoc ausarbeitung.md -o "$NAME.docx"
python3 build/formatieren.py "$NAME.docx"
soffice --headless --convert-to pdf "$NAME.docx" >/dev/null 2>&1
