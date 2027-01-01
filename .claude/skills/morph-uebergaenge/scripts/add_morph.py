#!/usr/bin/env python3
"""Setzt Morph-Übergänge (PowerPoint „Morphen“) in eine fertige .pptx.

pptxgenjs kann keine Folienübergänge schreiben. Dieses Skript ergänzt sie danach
direkt im XML – genau so, wie PowerPoint selbst Morph speichert:

    <mc:AlternateContent>
      <mc:Choice Requires="p159">  -> Morph (PowerPoint 2019 / Microsoft 365 und neuer)
      <mc:Fallback>                -> Überblenden (ältere Programme, LibreOffice …)

Der Übergang gehört immer auf die *Zielfolie* (die Folie, zu der gewechselt wird).
Folie 1 bekommt standardmäßig keinen Übergang.

Beispiele:
    python add_morph.py Vortrag.pptx                       # alle Folien ab 2: Morph, 1,25 s
    python add_morph.py Vortrag.pptx --dauer 1.5 -o neu.pptx
    python add_morph.py Vortrag.pptx --folien 2-9 --art woerter
    python add_morph.py Vortrag.pptx --plan build/morph-plan.json

Plan-Datei (JSON), Schlüssel = Foliennummer, Werte überschreiben die Standardwerte:
    {
      "standard": {"art": "objekte", "dauer": 1.25},
      "3":  {"art": "woerter"},
      "6":  {"dauer": 2.0},
      "12": {"art": "ueberblenden"},
      "13": {"art": "keiner"},
      "platzhalter": {"title": "!!titel"}
    }

Arten: objekte | woerter | zeichen (Morph) · ueberblenden (einfaches Fade) · keiner

Außerdem:
* Titel-Platzhalter heißen danach auf allen Folien „!!titel“ (pptxgenjs ignoriert
  objectName bei Platzhaltern). Abschalten mit --platzhalter keine.
* Ordner-Einträge im ZIP (schreibt pptxgenjs) werden entfernt – sie stören beim Öffnen
  über OneDrive / PowerPoint im Web.
* Gleiche Bilder (pptxgenjs bettet sie pro Folie neu ein) werden zu einer Datei
  zusammengefasst – wichtig bei großen Zoom-Karten, die auf vielen Folien stehen.
* PowerPoint soll Bilder beim Speichern nicht verkleinern (autoCompressPictures="0"):
  sonst rechnet es große Zoom-Karten auf Folienauflösung herunter und der Zoom wird unscharf.
  Abschalten mit --komprimieren-erlauben.
* Mehrfach ausführbar: vorhandene Übergänge werden ersetzt, nicht verdoppelt.
"""

import argparse
import hashlib
import json
import posixpath
import re
import sys
import zipfile
from pathlib import Path

from lxml import etree

NS = {
    "p": "http://schemas.openxmlformats.org/presentationml/2006/main",
    "a": "http://schemas.openxmlformats.org/drawingml/2006/main",
    "r": "http://schemas.openxmlformats.org/officeDocument/2006/relationships",
    "mc": "http://schemas.openxmlformats.org/markup-compatibility/2006",
    "p14": "http://schemas.microsoft.com/office/powerpoint/2010/main",
    "p159": "http://schemas.microsoft.com/office/powerpoint/2015/09/main",
    "rel": "http://schemas.openxmlformats.org/package/2006/relationships",
}

ARTEN = {
    "objekte": "byObject",
    "woerter": "byWord",
    "zeichen": "byChar",
    "ueberblenden": None,
    "keiner": None,
}


def foliensortierung(z: zipfile.ZipFile) -> list[str]:
    """Pfade der Folien-XML in Präsentationsreihenfolge (ppt/slides/slideN.xml)."""
    pres = etree.fromstring(z.read("ppt/presentation.xml"))
    rels = etree.fromstring(z.read("ppt/_rels/presentation.xml.rels"))
    ziel = {r.get("Id"): r.get("Target") for r in rels.findall("rel:Relationship", NS)}
    pfade = []
    for sid in pres.findall("p:sldIdLst/p:sldId", NS):
        rid = sid.get(f"{{{NS['r']}}}id")
        t = ziel[rid]
        pfade.append(t.lstrip("/") if t.startswith("/") else posixpath.normpath(posixpath.join("ppt", t)))
    return pfade


def folienliste(spec: str, anzahl: int) -> set[int]:
    if spec in ("alle", "all"):
        return set(range(1, anzahl + 1))
    nummern: set[int] = set()
    for teil in spec.split(","):
        teil = teil.strip()
        if not teil:
            continue
        if "-" in teil:
            a, b = teil.split("-", 1)
            nummern.update(range(int(a), int(b) + 1))
        else:
            nummern.add(int(teil))
    falsch = sorted(n for n in nummern if n < 1 or n > anzahl)
    if falsch:
        sys.exit(f"Fehler: Folie(n) {falsch} gibt es nicht (Deck hat {anzahl} Folien).")
    return nummern


def geschwindigkeit(dauer: float) -> str:
    return "fast" if dauer <= 0.5 else "med" if dauer <= 1.0 else "slow"


def uebergang_xml(art: str, dauer: float) -> str | None:
    if art == "keiner":
        return None
    ms = int(round(dauer * 1000))
    spd = geschwindigkeit(dauer)
    if art == "ueberblenden":
        return (
            f'<mc:AlternateContent xmlns:mc="{NS["mc"]}" xmlns:p="{NS["p"]}">'
            f'<mc:Choice xmlns:p14="{NS["p14"]}" Requires="p14">'
            f'<p:transition spd="{spd}" p14:dur="{ms}"><p:fade/></p:transition>'
            f"</mc:Choice>"
            f'<mc:Fallback><p:transition spd="{spd}"><p:fade/></p:transition></mc:Fallback>'
            f"</mc:AlternateContent>"
        )
    option = ARTEN[art]
    return (
        f'<mc:AlternateContent xmlns:mc="{NS["mc"]}" xmlns:p="{NS["p"]}">'
        f'<mc:Choice xmlns:p159="{NS["p159"]}" Requires="p159">'
        f'<p:transition xmlns:p14="{NS["p14"]}" spd="{spd}" p14:dur="{ms}">'
        f'<p159:morph option="{option}"/>'
        f"</p:transition>"
        f"</mc:Choice>"
        f'<mc:Fallback><p:transition spd="{spd}"><p:fade/></p:transition></mc:Fallback>'
        f"</mc:AlternateContent>"
    )


def benenne_platzhalter(xml: bytes, namen: dict[str, str]) -> bytes:
    """Platzhalter (z. B. type="title") bekommen feste !!Namen.

    pptxgenjs ignoriert objectName bei addText({placeholder}) – ohne diesen Schritt
    hieße der Titel auf jeder Folie anders („Text 0“, „Text 3“ …).
    """
    if not namen:
        return xml
    root = etree.fromstring(xml)
    geaendert = False
    for sp in root.iterfind(".//p:cSld/p:spTree/p:sp", NS):
        ph = sp.find("p:nvSpPr/p:nvPr/p:ph", NS)
        cnv = sp.find("p:nvSpPr/p:cNvPr", NS)
        if ph is None or cnv is None or cnv.get("name", "").startswith("!!"):
            continue
        typ = ph.get("type", "body")
        if typ == "ctrTitle":
            typ = "title" if "ctrTitle" not in namen else typ
        if typ in namen:
            cnv.set("name", namen[typ])
            geaendert = True
    if not geaendert:
        return xml
    return etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)


def doppelte_medien(eintraege) -> dict[str, str]:
    """Gleiche Bilddateien finden: {doppelte Datei: behaltene Datei}.

    pptxgenjs bettet ein Bild bei jedem addImage neu ein. Für Morph steht dasselbe
    Bild aber auf vielen Folien (z. B. die Zoom-Karte) – ohne Zusammenfassen wird
    die .pptx unnötig groß.
    """
    erste: dict[str, str] = {}
    ersatz: dict[str, str] = {}
    for info, daten in eintraege:
        if not info.filename.startswith("ppt/media/") or info.filename.endswith("/"):
            continue
        h = hashlib.sha256(daten).hexdigest()
        if h in erste:
            ersatz[info.filename] = erste[h]
        else:
            erste[h] = info.filename
    return ersatz


def lenke_rels_um(name: str, xml: bytes, ersatz: dict[str, str]) -> bytes:
    """Beziehungen (.rels) von doppelten Medien auf die behaltene Datei umbiegen."""
    ordner_rels = posixpath.dirname(name)  # z. B. ppt/slides/_rels
    quelle = posixpath.dirname(ordner_rels)  # z. B. ppt/slides
    root = etree.fromstring(xml)
    geaendert = False
    for r in root.findall("rel:Relationship", NS):
        t = r.get("Target", "")
        if r.get("TargetMode") == "External":
            continue
        absolut = t.lstrip("/") if t.startswith("/") else posixpath.normpath(posixpath.join(quelle, t))
        if absolut in ersatz:
            r.set("Target", posixpath.relpath(ersatz[absolut], quelle))
            geaendert = True
    if not geaendert:
        return xml
    return etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)


def entferne_overrides(xml: bytes, weg: set[str]) -> bytes:
    root = etree.fromstring(xml)
    ct = "{http://schemas.openxmlformats.org/package/2006/content-types}Override"
    for o in root.findall(ct):
        if o.get("PartName", "").lstrip("/") in weg:
            root.remove(o)
    return etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)


def keine_bildkomprimierung(xml: bytes) -> bytes:
    """<p:presentation autoCompressPictures="0">: Bilder beim Speichern nicht herunterrechnen."""
    root = etree.fromstring(xml)
    root.set("autoCompressPictures", "0")
    return etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)


def setze_uebergang(xml: bytes, art: str, dauer: float) -> bytes:
    root = etree.fromstring(xml)
    p = NS["p"]
    # vorhandene Übergänge entfernen (direkt oder in mc:AlternateContent)
    for kind in list(root):
        if kind.tag == f"{{{p}}}transition":
            root.remove(kind)
        elif kind.tag == f"{{{NS['mc']}}}AlternateContent" and kind.find(".//p:transition", NS) is not None:
            root.remove(kind)

    neu = uebergang_xml(art, dauer)
    if neu is not None:
        el = etree.fromstring(neu)
        # Reihenfolge laut Schema: cSld, clrMapOvr, transition, timing, extLst
        anker = root.find("p:clrMapOvr", NS)
        if anker is None:
            anker = root.find("p:cSld", NS)
        if anker is None:
            raise ValueError("Folie ohne <p:cSld> – keine gültige Folie")
        anker.addnext(el)
    return etree.tostring(root, xml_declaration=True, encoding="UTF-8", standalone=True)


def main() -> None:
    ap = argparse.ArgumentParser(description="Morph-Übergänge in eine .pptx schreiben")
    ap.add_argument("pptx", type=Path)
    ap.add_argument("-o", "--ausgabe", type=Path, help="Zieldatei (Standard: Eingabe überschreiben)")
    ap.add_argument("--art", default="objekte", choices=ARTEN, help="Standard-Übergang (objekte)")
    ap.add_argument("--dauer", type=float, default=1.25, help="Dauer in Sekunden (Standard 1,25)")
    ap.add_argument("--folien", default=None, help="Zielfolien, z. B. '2-9,11' (Standard: alle ab Folie 2)")
    ap.add_argument("--plan", type=Path, help="JSON-Plan mit Einstellungen pro Folie")
    ap.add_argument(
        "--platzhalter",
        action="append",
        default=[],
        metavar="TYP=!!NAME",
        help="Platzhalter umbenennen, z. B. title=!!titel (mehrfach möglich; Standard: title=!!titel)",
    )
    ap.add_argument(
        "--komprimieren-erlauben",
        action="store_true",
        help="PowerPoint darf Bilder beim Speichern verkleinern (Standard: nein, wegen Zoom-Karten)",
    )
    args = ap.parse_args()

    if not 0.1 <= args.dauer <= 10:
        sys.exit("Fehler: --dauer muss zwischen 0,1 und 10 Sekunden liegen.")

    with zipfile.ZipFile(args.pptx) as z:
        eintraege = [(info, z.read(info.filename)) for info in z.infolist()]
        reihenfolge = foliensortierung(z)

    anzahl = len(reihenfolge)
    standard = {"art": args.art, "dauer": args.dauer}
    pro_folie: dict[int, dict] = {}
    platzhalter = {"title": "!!titel"}
    if args.plan:
        plan = json.loads(args.plan.read_text(encoding="utf-8"))
        standard.update(plan.pop("standard", {}))
        platzhalter = plan.pop("platzhalter", platzhalter)
        for k, v in plan.items():
            if not str(k).isdigit():
                sys.exit(f"Fehler im Plan: Schlüssel '{k}' ist keine Foliennummer.")
            pro_folie[int(k)] = v

    for eintrag in args.platzhalter:
        if eintrag in ("keine", "none"):
            platzhalter = {}
            continue
        typ, _, name = eintrag.partition("=")
        if not name.startswith("!!"):
            sys.exit(f"Fehler: --platzhalter '{eintrag}' – der Name muss mit !! beginnen.")
        platzhalter[typ] = name

    ziele = folienliste(args.folien, anzahl) if args.folien else set(range(2, anzahl + 1))
    ziele |= set(pro_folie)

    einstellungen: dict[str, tuple[int, str, float]] = {}
    for nr in sorted(ziele):
        if nr < 1 or nr > anzahl:
            sys.exit(f"Fehler: Folie {nr} gibt es nicht (Deck hat {anzahl} Folien).")
        e = {**standard, **pro_folie.get(nr, {})}
        art, dauer = e["art"], float(e["dauer"])
        if art not in ARTEN:
            sys.exit(f"Fehler: unbekannte Art '{art}' bei Folie {nr}. Erlaubt: {', '.join(ARTEN)}")
        einstellungen[reihenfolge[nr - 1]] = (nr, art, dauer)

    ersatz = doppelte_medien(eintraege)

    ziel = args.ausgabe or args.pptx
    tmp = ziel.with_suffix(ziel.suffix + ".tmp")
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as out:
        for info, daten in eintraege:
            if info.filename.endswith("/"):
                # Ordner-Einträge (schreibt pptxgenjs) stören OneDrive/PowerPoint im Web
                continue
            if info.filename in ersatz:
                continue
            if ersatz and info.filename.endswith(".rels"):
                daten = lenke_rels_um(info.filename, daten, ersatz)
            if ersatz and info.filename == "[Content_Types].xml":
                daten = entferne_overrides(daten, set(ersatz))
            if info.filename == "ppt/presentation.xml" and not args.komprimieren_erlauben:
                daten = keine_bildkomprimierung(daten)
            if info.filename in reihenfolge:
                daten = benenne_platzhalter(daten, platzhalter)
            if info.filename in einstellungen:
                _, art, dauer = einstellungen[info.filename]
                daten = setze_uebergang(daten, art, dauer)
            out.writestr(info, daten, compress_type=zipfile.ZIP_DEFLATED)
    tmp.replace(ziel)

    for pfad, (nr, art, dauer) in sorted(einstellungen.items(), key=lambda x: x[1][0]):
        text = "kein Übergang" if art == "keiner" else f"{art} ({dauer:g} s)"
        print(f"Folie {nr:>2}: {text}")
    if ersatz:
        gespart = sum(len(d) for i, d in eintraege if i.filename in ersatz) / 1e6
        print(f"{len(ersatz)} doppelte Bilddatei(en) zusammengefasst ({gespart:.1f} MB gespart)".replace(".", ","))
    print(f"Gespeichert: {ziel}")


if __name__ == "__main__":
    main()
