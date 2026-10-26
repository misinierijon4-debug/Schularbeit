#!/usr/bin/env python3
"""Überträgt den Vortragstext aus sprechertext.md in die Sprechernotizen der Präsentation.

Aufruf:
  python3 werkzeuge/notizen_aktualisieren.py <sprechertext.md> <eingabe.pptx> <ausgabe.pptx>

Kopfzeile („Sprecher: … (ca. …)“) und Vortragstext werden ersetzt; Bildnachweise am Ende
der bisherigen Notizen bleiben erhalten.
"""

import re
import sys

from pptx import Presentation

NACHWEIS_ANFANG = ("Porträts (", "Bildnachweis", "Bild:", "Eingefügte Bilder")


def abschnitte(markdown):
    """Liefert {Foliennummer: [(Sprecher, Dauer, Text), ...]} in Vortragsreihenfolge je Folie."""
    folien = {}
    sprecher = None
    for block in re.split(r"^(?=## |### )", markdown, flags=re.M):
        if block.startswith("## "):
            sprecher = block[3:].split("\n", 1)[0].strip()
            continue
        kopf = re.match(r"### Folie (\d+) – .*?\((ca\. [^)]*)\)\n", block)
        if not kopf:
            continue
        text = block[kopf.end():]
        text = re.sub(r"^\*\(.*\)\*$", "", text, flags=re.M)
        text = re.sub(r"\n---\s*$", "", text.strip()).strip()
        folien.setdefault(int(kopf.group(1)), []).append((sprecher, kopf.group(2), text))
    return folien


def nachweise(alt):
    absaetze = alt.split("\n\n")
    for i, absatz in enumerate(absaetze):
        if absatz.startswith(NACHWEIS_ANFANG):
            return "\n\n".join(absaetze[i:])
    return ""


def main(markdown, eingabe, ausgabe):
    folien = abschnitte(open(markdown, encoding="utf-8").read())
    prs = Presentation(eingabe)
    for nr, folie in enumerate(prs.slides, 1):
        teile = folien[nr]
        if len(teile) == 1:
            sprecher, dauer, text = teile[0]
            neu = f"Sprecher: {sprecher} ({dauer})\n\n{text}"
        else:
            # Folie mit zwei Sprechern: Reihenfolge wie im Vortrag (Erijon zuerst)
            teile = sorted(teile, key=lambda t: t[0] != "Erijon")
            namen = " und ".join(f"{s} ({'erster' if i == 0 else 'zweiter'} Teil)"
                                 for i, (s, _, _) in enumerate(teile))
            neu = f"Sprecher: {namen}, je {teile[0][1]}\n\n" + "\n\n".join(f"{s}:\n{t}" for s, _, t in teile)
        tf = folie.notes_slide.notes_text_frame
        rest = nachweise(tf.text)
        tf.text = neu + (f"\n\n{rest}" if rest else "")
    prs.save(ausgabe)
    print(f"gespeichert: {ausgabe}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
