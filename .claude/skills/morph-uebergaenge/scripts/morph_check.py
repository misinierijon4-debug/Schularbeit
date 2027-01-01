#!/usr/bin/env python3
"""Prüft die Morph-Übergänge einer .pptx und zeichnet Bewegungspfade.

LibreOffice kann Morph nicht abspielen, die gerenderten Vorschaubilder zeigen also nur
Start- und Endzustand. Dieses Skript macht sichtbar, was dazwischen passiert:

* welcher Übergang auf jeder Folie liegt (Morph-Art, Dauer),
* welche Objekte per !!Name fest verbunden sind und wie sie sich bewegen,
* welche Objekte nur ein- oder ausgeblendet werden,
* typische Fehler (doppelte !!Namen, Diagramme mit !!Namen, Typ-Wechsel, Morph ohne Partner).

Mit --bilder (Ordner mit slide-1.jpg oder folie-01.jpg … aus pdftoppm) entsteht pro Morph-Übergang ein
Bild mit Bewegungspfaden: orange = Position vorher, grün = Position nachher, Pfeil = Weg.

    python morph_check.py Vortrag.pptx
    python morph_check.py Vortrag.pptx --bilder vorschau --ausgabe vorschau/morph

Exit-Code 1, wenn FEHLER gefunden wurden.
"""

import argparse
import hashlib
import posixpath
import re
import sys
import zipfile
from dataclasses import dataclass, field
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
    "c": "http://schemas.openxmlformats.org/drawingml/2006/chart",
}
EMU_CM = 360000
ART_NAME = {"byObject": "objekte", "byWord": "woerter", "byChar": "zeichen"}
TYP_NAME = {
    "sp": "Form/Text",
    "pic": "Bild",
    "graphicFrame": "Tabelle/Diagramm",
    "grpSp": "Gruppe",
    "cxnSp": "Linie",
}


@dataclass
class Objekt:
    name: str
    typ: str
    x: int | None = None
    y: int | None = None
    w: int | None = None
    h: int | None = None
    rot: float = 0.0
    text: str = ""
    bild: str | None = None
    diagramm: bool = False

    @property
    def hat_lage(self) -> bool:
        return None not in (self.x, self.y, self.w, self.h)


@dataclass
class Folie:
    nr: int
    pfad: str
    objekte: list[Objekt] = field(default_factory=list)
    uebergang: str = "keiner"  # keiner | ueberblenden | morph:<art> | anderer
    dauer: float | None = None


def rels_von(z: zipfile.ZipFile, teil: str) -> dict[str, str]:
    ordner, datei = posixpath.split(teil)
    rpfad = posixpath.join(ordner, "_rels", datei + ".rels")
    if rpfad not in z.namelist():
        return {}
    root = etree.fromstring(z.read(rpfad))
    erg = {}
    for r in root.findall("rel:Relationship", NS):
        t = r.get("Target")
        if r.get("TargetMode") == "External":
            continue
        erg[r.get("Id")] = t.lstrip("/") if t.startswith("/") else posixpath.normpath(posixpath.join(ordner, t))
    return erg


def lage(el) -> tuple:
    """(x, y, w, h, rot) aus spPr/a:xfrm, p:xfrm oder grpSpPr/a:xfrm."""
    for pfad in ("p:spPr/a:xfrm", "p:xfrm", "p:grpSpPr/a:xfrm"):
        xf = el.find(pfad, NS)
        if xf is not None:
            off, ext = xf.find("a:off", NS), xf.find("a:ext", NS)
            if off is not None and ext is not None:
                rot = int(xf.get("rot", "0")) / 60000
                return int(off.get("x")), int(off.get("y")), int(ext.get("cx")), int(ext.get("cy")), rot
    return None, None, None, None, 0.0


def platzhalter_lage(z, rels, el) -> tuple:
    """Lage eines Platzhalters ohne eigene xfrm aus Layout (bzw. Master) holen."""
    ph = el.find(".//p:nvPr/p:ph", NS)
    if ph is None:
        return None, None, None, None, 0.0
    typ, idx = ph.get("type", "body"), ph.get("idx")
    layouts = [t for t in rels.values() if "slideLayout" in t]
    kandidaten = list(layouts)
    for lay in layouts:
        kandidaten += [t for t in rels_von(z, lay).values() if "slideMaster" in t]
    for teil in kandidaten:
        root = etree.fromstring(z.read(teil))
        for sp in root.iterfind(".//p:sp", NS):
            lph = sp.find(".//p:nvPr/p:ph", NS)
            if lph is None:
                continue
            gleich = (idx is not None and lph.get("idx") == idx) or lph.get("type", "body") == typ
            if gleich:
                x = lage(sp)
                if x[0] is not None:
                    return x
    return None, None, None, None, 0.0


def lies_folie(z: zipfile.ZipFile, nr: int, pfad: str) -> Folie:
    root = etree.fromstring(z.read(pfad))
    rels = rels_von(z, pfad)
    folie = Folie(nr, pfad)

    # Übergang
    morph = root.find("mc:AlternateContent/mc:Choice/p:transition/p159:morph", NS)
    if morph is not None:
        folie.uebergang = "morph:" + ART_NAME.get(morph.get("option", "byObject"), morph.get("option"))
        tr = morph.getparent()
    else:
        tr = root.find("p:transition", NS)
        if tr is None:
            tr = root.find("mc:AlternateContent/mc:Choice/p:transition", NS)
        if tr is not None:
            folie.uebergang = "ueberblenden" if tr.find("p:fade", NS) is not None else "anderer"
    if tr is not None:
        d = tr.get(f"{{{NS['p14']}}}dur")
        folie.dauer = int(d) / 1000 if d else None

    baum = root.find("p:cSld/p:spTree", NS)
    for el in baum:
        tag = etree.QName(el).localname
        if tag == "AlternateContent":
            inner = el.find("mc:Choice/*", NS)
            if inner is None:
                continue
            el, tag = inner, etree.QName(inner).localname
        if tag not in TYP_NAME:
            continue
        cnv = el.find("./*/p:cNvPr", NS)
        name = cnv.get("name", "") if cnv is not None else ""
        x, y, w, h, rot = lage(el)
        if x is None and tag == "sp":
            x, y, w, h, rot = platzhalter_lage(z, rels, el)
        text = " ".join(t.text or "" for t in el.iterfind(".//a:t", NS)).strip()
        o = Objekt(name, tag, x, y, w, h, rot, text[:40])
        blip = el.find(".//a:blip", NS)
        if blip is not None:
            rid = blip.get(f"{{{NS['r']}}}embed")
            if rid in rels and rels[rid] in z.namelist():
                o.bild = hashlib.md5(z.read(rels[rid])).hexdigest()[:10]
        if el.find(".//c:chart", NS) is not None or el.find(".//a:graphicData[@uri='http://schemas.openxmlformats.org/drawingml/2006/chart']", NS) is not None:
            o.diagramm = True
        folie.objekte.append(o)
    return folie


def lies_deck(pfad: Path) -> tuple[list[Folie], int, int]:
    with zipfile.ZipFile(pfad) as z:
        pres = etree.fromstring(z.read("ppt/presentation.xml"))
        sz = pres.find("p:sldSz", NS)
        breite, hoehe = int(sz.get("cx")), int(sz.get("cy"))
        rels = rels_von(z, "ppt/presentation.xml")
        folien = []
        for i, sid in enumerate(pres.findall("p:sldIdLst/p:sldId", NS), 1):
            folien.append(lies_folie(z, i, rels[sid.get(f"{{{NS['r']}}}id")]))
    return folien, breite, hoehe


def cm(emu: int) -> str:
    return f"{emu / EMU_CM:+.1f}".replace(".", ",")


def ausserhalb(o: Objekt, breite: int, hoehe: int) -> bool:
    return o.hat_lage and (o.x + o.w <= 0 or o.y + o.h <= 0 or o.x >= breite or o.y >= hoehe)


def beschreibe(a: Objekt, b: Objekt, breite: int, hoehe: int) -> str:
    teile = []
    if a.hat_lage and b.hat_lage:
        if ausserhalb(a, breite, hoehe) and not ausserhalb(b, breite, hoehe):
            teile.append("fliegt herein")
        elif ausserhalb(b, breite, hoehe) and not ausserhalb(a, breite, hoehe):
            teile.append("fliegt hinaus")
        dx, dy = b.x - a.x, b.y - a.y
        if abs(dx) > EMU_CM * 0.05 or abs(dy) > EMU_CM * 0.05:
            teile.append(f"verschiebt {cm(dx)} / {cm(dy)} cm")
        fw = b.w / a.w if a.w else 1
        fh = b.h / a.h if a.h else 1
        if abs(fw - 1) > 0.02 or abs(fh - 1) > 0.02:
            teile.append(f"skaliert ×{fw:.2f}".replace(".", ",") + ("" if abs(fw - fh) < 0.02 else f" / ×{fh:.2f}".replace(".", ",")))
        if abs(b.rot - a.rot) > 0.5:
            teile.append(f"dreht {b.rot - a.rot:+.0f}°")
    if a.typ != b.typ:
        teile.append(f"Typ {TYP_NAME[a.typ]} → {TYP_NAME[b.typ]}")
    if a.text != b.text and (a.text or b.text):
        teile.append("Text ändert sich")
    if a.bild and b.bild and a.bild != b.bild:
        teile.append("anderes Bild (Inhalt wird überblendet)")
    return ", ".join(teile) or "bleibt gleich"


def pruefe(folien: list[Folie], breite: int, hoehe: int) -> tuple[list[str], int]:
    zeilen: list[str] = []
    fehler = 0
    for f in folien:
        namen = [o.name for o in f.objekte if o.name.startswith("!!")]
        doppelt = sorted({n for n in namen if namen.count(n) > 1})
        for n in doppelt:
            zeilen.append(f"FEHLER  Folie {f.nr}: '{n}' kommt mehrfach vor – !!Namen müssen pro Folie eindeutig sein.")
            fehler += 1

    for vor, f in zip(folien, folien[1:]):
        dauer = f" {f.dauer:g} s".replace(".", ",") if f.dauer else ""
        kopf = f"\nFolie {vor.nr} → {f.nr}: {f.uebergang}{dauer}"
        zeilen.append(kopf)
        if not f.uebergang.startswith("morph"):
            fest = {o.name for o in vor.objekte if o.name.startswith("!!")} & {o.name for o in f.objekte if o.name.startswith("!!")}
            if fest:
                zeilen.append(f"  HINWEIS gemeinsame !!Objekte ({', '.join(sorted(fest))}), aber kein Morph auf Folie {f.nr}.")
            continue
        a_map = {o.name: o for o in vor.objekte if o.name.startswith("!!")}
        b_map = {o.name: o for o in f.objekte if o.name.startswith("!!")}
        paare = sorted(set(a_map) & set(b_map))
        for n in paare:
            a, b = a_map[n], b_map[n]
            zeilen.append(f"  morpht   {n:<22} {beschreibe(a, b, breite, hoehe)}")
            if a.diagramm or b.diagramm:
                zeilen.append(f"  HINWEIS {n}: Diagramme morphen nicht, sie werden nur überblendet.")
            if a.typ != b.typ and {a.typ, b.typ} != {"sp"}:
                zeilen.append(f"  FEHLER  {n}: verschiedene Objekttypen ({TYP_NAME[a.typ]} / {TYP_NAME[b.typ]}) – Morph verbindet sie nicht.")
                fehler += 1
        for n in sorted(set(a_map) - set(b_map)):
            zeilen.append(f"  aus      {n:<22} wird ausgeblendet")
        for n in sorted(set(b_map) - set(a_map)):
            zeilen.append(f"  ein      {n:<22} wird eingeblendet")
        frei_a = [o for o in vor.objekte if not o.name.startswith("!!")]
        frei_b = [o for o in f.objekte if not o.name.startswith("!!")]
        if frei_a or frei_b:
            zeilen.append(
                f"  frei     {len(frei_a)} → {len(frei_b)} Objekte ohne !!Namen (PowerPoint ordnet sie selbst zu oder blendet über)"
            )
        if not paare:
            zeilen.append("  HINWEIS kein !!Objekt auf beiden Folien – Morph wirkt hier wie eine Überblendung.")
    return zeilen, fehler


def finde_bild(ordner: Path, nr: int, anzahl: int) -> Path | None:
    breite = len(str(anzahl))
    for praefix in ("slide", "folie"):
        for kandidat in (f"{nr}", f"{nr:0{breite}d}", f"{nr:02d}", f"{nr:03d}"):
            for endung in (".jpg", ".png"):
                p = ordner / f"{praefix}-{kandidat}{endung}"
                if p.exists():
                    return p
    return None


def zeichne(folien, breite, hoehe, bilder: Path, ausgabe: Path) -> list[Path]:
    from PIL import Image, ImageDraw, ImageFont

    ausgabe.mkdir(parents=True, exist_ok=True)
    erzeugt = []
    try:
        schrift = ImageFont.truetype("DejaVuSans.ttf", 18)
    except OSError:
        schrift = ImageFont.load_default()

    for vor, f in zip(folien, folien[1:]):
        if not f.uebergang.startswith("morph"):
            continue
        quelle = finde_bild(bilder, f.nr, len(folien))
        if quelle is None:
            print(f"Hinweis: kein Vorschaubild für Folie {f.nr} in {bilder}", file=sys.stderr)
            continue
        folienbild = Image.open(quelle).convert("RGB")
        sw, sh = folienbild.size
        rand_x, rand_y = int(sw * 0.25), int(sh * 0.25)
        leinwand = Image.new("RGB", (sw + 2 * rand_x, sh + 2 * rand_y), (40, 40, 40))
        blass = Image.blend(folienbild, Image.new("RGB", folienbild.size, (255, 255, 255)), 0.45)
        leinwand.paste(blass, (rand_x, rand_y))
        d = ImageDraw.Draw(leinwand)
        d.rectangle([rand_x - 1, rand_y - 1, rand_x + sw, rand_y + sh], outline=(255, 255, 255), width=2)
        sx, sy = sw / breite, sh / hoehe

        def box(o):
            return (rand_x + o.x * sx, rand_y + o.y * sy, rand_x + (o.x + o.w) * sx, rand_y + (o.y + o.h) * sy)

        a_map = {o.name: o for o in vor.objekte if o.name.startswith("!!") and o.hat_lage}
        b_map = {o.name: o for o in f.objekte if o.name.startswith("!!") and o.hat_lage}
        for n in sorted(set(a_map) | set(b_map)):
            a, b = a_map.get(n), b_map.get(n)
            if a:
                d.rectangle(box(a), outline=(255, 140, 0), width=3)
            if b:
                d.rectangle(box(b), outline=(0, 170, 70), width=4)
            if a and b:
                ba, bb = box(a), box(b)
                ca = ((ba[0] + ba[2]) / 2, (ba[1] + ba[3]) / 2)
                cb = ((bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2)
                d.line([ca, cb], fill=(200, 0, 120), width=4)
                d.ellipse([cb[0] - 7, cb[1] - 7, cb[0] + 7, cb[1] + 7], fill=(200, 0, 120))
                d.text((cb[0] + 10, cb[1] - 10), n, fill=(120, 0, 70), font=schrift)
            else:
                o = b or a
                bx = box(o)
                d.text((bx[0] + 4, bx[1] + 4), n + (" (ein)" if b else " (aus)"), fill=(80, 80, 80), font=schrift)
        d.text((12, 10), f"Folie {vor.nr} → {f.nr}  ({f.uebergang})   orange = vorher · grün = nachher", fill=(255, 255, 255), font=schrift)
        ziel = ausgabe / f"morph-{vor.nr:02d}-{f.nr:02d}.jpg"
        leinwand.save(ziel, quality=88)
        erzeugt.append(ziel)
    return erzeugt


def main() -> None:
    ap = argparse.ArgumentParser(description="Morph-Übergänge einer .pptx prüfen")
    ap.add_argument("pptx", type=Path)
    ap.add_argument("--bilder", type=Path, help="Ordner mit slide-N.jpg oder folie-N.jpg (pdftoppm) für Bewegungsbilder")
    ap.add_argument("--ausgabe", type=Path, default=Path("vorschau/morph"), help="Zielordner der Bewegungsbilder")
    args = ap.parse_args()

    folien, breite, hoehe = lies_deck(args.pptx)
    zeilen, fehler = pruefe(folien, breite, hoehe)
    print(f"{args.pptx.name}: {len(folien)} Folien, {sum(f.uebergang.startswith('morph') for f in folien)} mit Morph")
    print("\n".join(zeilen))
    if args.bilder:
        for p in zeichne(folien, breite, hoehe, args.bilder, args.ausgabe):
            print(f"Bewegungsbild: {p.resolve()}")
    print(f"\n{fehler} Fehler" if fehler else "\nKeine Fehler.")
    sys.exit(1 if fehler else 0)


if __name__ == "__main__":
    main()
