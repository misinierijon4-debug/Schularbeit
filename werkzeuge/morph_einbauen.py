#!/usr/bin/env python3
"""Baut Morph-Übergänge und automatische Animationen in die fertige Präsentation ein.

Aufruf:
  python3 werkzeuge/morph_einbauen.py <eingabe.pptx> <ausgabe.pptx>

Was passiert:
  * Morph-Übergang (mit Fade als Fallback) auf allen Folien ab Folie 2.
  * Wiederkehrende Elemente bekommen identische „!!“-Namen, damit PowerPoint
    sie über die Folien hinweg verschiebt statt sie aus- und einzublenden:
    Titel, Kapitelzeile, Fußzeile, Fotos, Stichpunkte.
  * Folie 1 → 2: Die dunkle Titelfläche gleitet samt Karte nach links weg,
    die Gliederungskarten steigen von unten auf.
  * Folie 2 → 3: Die römischen Ziffern der Gliederung fliegen nach oben rechts
    und werden zur Kapitelnavigation; die rote Marke wandert mit jedem Kapitel.
  * Folie 10 → 11: Das Oktober-Band des Zeitstrahls wächst zur dunklen
    Fazit-Fläche, die auf Folie 12 nach links hinausgleitet.
  * Automatische Animationen (ohne Klick) für Frontpfeile, DEFCON-Stufen,
    Ölpreis-Diagramm und Zeitstrahl.
"""

import copy
import sys

from lxml import etree
from pptx import Presentation
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches

NAVY = "1B2A41"
ROST = "B5532B"
GRAU_NAV = "8A94A3"
WEISS = "FFFFFF"
FONT = "Calibri"

NS_P = "http://schemas.openxmlformats.org/presentationml/2006/main"
NS_A = "http://schemas.openxmlformats.org/drawingml/2006/main"
NS_MC = "http://schemas.openxmlformats.org/markup-compatibility/2006"

KAPITEL = ["I", "II", "III", "IV"]
# Folie -> aktives Kapitel der Navigation
NAVIGATION = {3: 0, 4: 0, 5: 1, 6: 1, 7: 2, 8: 2, 9: 3, 10: 3}
NAV_X = [10.58, 11.13, 11.68, 12.23]
NAV_Y, NAV_W, NAV_H = 0.36, 0.50, 0.32

# Folie -> Morph-Dauer in ms
MORPH_DAUER = {2: 1250, 6: 1500, 11: 1250}


def morph(dauer):
    return etree.fromstring(
        f'<mc:AlternateContent xmlns:mc="{NS_MC}" xmlns:p="{NS_P}">'
        f'<mc:Choice xmlns:p159="http://schemas.microsoft.com/office/powerpoint/2015/09/main" '
        f'xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main" Requires="p159">'
        f'<p:transition spd="slow" p14:dur="{dauer}"><p159:morph option="byObject"/></p:transition>'
        f'</mc:Choice><mc:Fallback><p:transition spd="med"><p:fade/></p:transition></mc:Fallback>'
        f'</mc:AlternateContent>')


def fade():
    return etree.fromstring(f'<p:transition xmlns:p="{NS_P}" spd="med"><p:fade/></p:transition>')


# ---------------------------------------------------------------- Hilfen

def baum(folie):
    return folie.shapes._spTree


def form_nach_name(folie, name):
    for sh in folie.shapes:
        if sh.name == name:
            return sh
    raise KeyError(f"Form „{name}“ nicht gefunden")


def umbenennen(element, name):
    element.find(".//" + qn("p:cNvPr")).set("name", name)


def naechste_id(folie):
    return max(int(e.get("id")) for e in baum(folie).iter(qn("p:cNvPr"))) + 1


def einfuegen(folie, element, ganz_hinten=False):
    """Element mit neuer ID in die Folie setzen (hinten = unter allen anderen Formen)."""
    element.find(".//" + qn("p:cNvPr")).set("id", str(naechste_id(folie)))
    tree = baum(folie)
    if ganz_hinten:
        tree.insert(2, element)  # nach nvGrpSpPr und grpSpPr
    else:
        tree.append(element)
    return element


def nach_vorne(folie, *namen):
    """Formen über alle anderen legen (in der angegebenen Reihenfolge)."""
    for name in namen:
        element = form_nach_name(folie, name)._element
        baum(folie).append(element)


def verschieben(element, dx=0, dy=0):
    off = element.find(".//" + qn("a:xfrm")).find(qn("a:off"))
    off.set("x", str(int(off.get("x")) + int(dx)))
    off.set("y", str(int(off.get("y")) + int(dy)))


def als_freie_form(sh):
    """Kopie einer Form ohne Platzhalterbindung, mit ausdrücklicher Position."""
    kopie = copy.deepcopy(sh._element)
    ph = kopie.find(".//" + qn("p:ph"))
    if ph is not None:
        ph.getparent().remove(ph)
    sppr = kopie.find(qn("p:spPr"))
    if sppr.find(qn("a:xfrm")) is None:
        sppr.insert(0, etree.fromstring(
            f'<a:xfrm xmlns:a="{NS_A}"><a:off x="{sh.left}" y="{sh.top}"/>'
            f'<a:ext cx="{sh.width}" cy="{sh.height}"/></a:xfrm>'))
    return kopie


def rechteck(name, x, y, w, h, farbe, rund=False):
    geo = "roundRect" if rund else "rect"
    adj = '<a:avLst><a:gd name="adj" fmla="val 50000"/></a:avLst>' if rund else "<a:avLst/>"
    return etree.fromstring(
        f'<p:sp xmlns:p="{NS_P}" xmlns:a="{NS_A}"><p:nvSpPr><p:cNvPr id="0" name="{name}"/>'
        f'<p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr><a:xfrm><a:off x="{int(x)}" y="{int(y)}"/>'
        f'<a:ext cx="{int(w)}" cy="{int(h)}"/></a:xfrm><a:prstGeom prst="{geo}">{adj}</a:prstGeom>'
        f'<a:solidFill><a:srgbClr val="{farbe}"/></a:solidFill><a:ln><a:noFill/></a:ln></p:spPr>'
        f'<p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:endParaRPr lang="de-DE"/></a:p></p:txBody></p:sp>')


def textfeld(name, x, y, w, h, text, farbe, groesse=12):
    return etree.fromstring(
        f'<p:sp xmlns:p="{NS_P}" xmlns:a="{NS_A}"><p:nvSpPr><p:cNvPr id="0" name="{name}"/>'
        f'<p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr><p:spPr><a:xfrm><a:off x="{int(x)}" y="{int(y)}"/>'
        f'<a:ext cx="{int(w)}" cy="{int(h)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom>'
        f'<a:noFill/></p:spPr><p:txBody><a:bodyPr wrap="none" lIns="0" tIns="0" rIns="0" bIns="0" '
        f'anchor="ctr"/><a:lstStyle/><a:p><a:pPr algn="ctr"/><a:r><a:rPr lang="de-DE" sz="{groesse * 100}" '
        f'b="1"><a:solidFill><a:srgbClr val="{farbe}"/></a:solidFill><a:latin typeface="{FONT}"/>'
        f'</a:rPr><a:t>{text}</a:t></a:r></a:p></p:txBody></p:sp>')


def hintergrund_entfernen(folie):
    bg = folie._element.cSld.find(qn("p:bg"))
    if bg is not None:
        bg.getparent().remove(bg)


# ---------------------------------------------------------------- Animationen

class Zeitplan:
    """Automatisch startende Eingangseffekte (ohne Klick), relativ zum Folienbeginn."""

    def __init__(self):
        self.effekte = []

    def add(self, form, effekt="fade", verzoegerung=0, dauer=500):
        self.effekte.append((form, effekt, verzoegerung, dauer))

    def xml(self):
        ids = iter(range(5, 10_000))
        teile = []
        for form, effekt, verzoegerung, dauer in self.effekte:
            spid = form.shape_id
            if effekt == "fade":
                preset, sub, filt = 10, 0, "fade"
            else:  # wipe-<richtung>: Richtung, aus der aufgedeckt wird
                richtung = effekt.split("-")[1]
                preset = 22
                sub, filt = {"links": (8, "wipe(left)"), "rechts": (2, "wipe(right)"),
                             "unten": (4, "wipe(up)"), "oben": (1, "wipe(down)")}[richtung]
            a, b, c = next(ids), next(ids), next(ids)
            teile.append(
                f'<p:par><p:cTn id="{a}" presetID="{preset}" presetClass="entr" presetSubtype="{sub}" '
                f'fill="hold" grpId="0" nodeType="withEffect"><p:stCondLst><p:cond delay="{verzoegerung}"/>'
                f'</p:stCondLst><p:childTnLst><p:set><p:cBhvr><p:cTn id="{b}" dur="1" fill="hold">'
                f'<p:stCondLst><p:cond delay="0"/></p:stCondLst></p:cTn><p:tgtEl><p:spTgt spid="{spid}"/>'
                f'</p:tgtEl><p:attrNameLst><p:attrName>style.visibility</p:attrName></p:attrNameLst>'
                f'</p:cBhvr><p:to><p:strVal val="visible"/></p:to></p:set>'
                f'<p:animEffect transition="in" filter="{filt}"><p:cBhvr><p:cTn id="{c}" dur="{dauer}"/>'
                f'<p:tgtEl><p:spTgt spid="{spid}"/></p:tgtEl></p:cBhvr></p:animEffect>'
                f'</p:childTnLst></p:cTn></p:par>')
        bld = []
        for form, *_ in self.effekte:
            tag = etree.QName(form._element).localname
            if tag == "sp" and form._element.find(qn("p:txBody")) is not None:
                bld.append(f'<p:bldP spid="{form.shape_id}" grpId="0" animBg="1"/>')
            elif tag == "graphicFrame":
                bld.append(f'<p:bldGraphic spid="{form.shape_id}" grpId="0"><p:bldAsOne/></p:bldGraphic>')
        bld_xml = f'<p:bldLst>{"".join(dict.fromkeys(bld))}</p:bldLst>' if bld else ""
        return etree.fromstring(
            f'<p:timing xmlns:p="{NS_P}"><p:tnLst><p:par><p:cTn id="1" dur="indefinite" restart="never" '
            f'nodeType="tmRoot"><p:childTnLst><p:seq concurrent="1" nextAc="seek"><p:cTn id="2" '
            f'dur="indefinite" nodeType="mainSeq"><p:childTnLst><p:par><p:cTn id="3" fill="hold">'
            f'<p:stCondLst><p:cond delay="indefinite"/><p:cond evt="onBegin" delay="0"><p:tn val="2"/>'
            f'</p:cond></p:stCondLst><p:childTnLst><p:par><p:cTn id="4" fill="hold"><p:stCondLst>'
            f'<p:cond delay="0"/></p:stCondLst><p:childTnLst>{"".join(teile)}</p:childTnLst></p:cTn>'
            f'</p:par></p:childTnLst></p:cTn></p:par></p:childTnLst></p:cTn><p:prevCondLst>'
            f'<p:cond evt="onPrev" delay="0"><p:tgtEl><p:sldTgt/></p:tgtEl></p:cond></p:prevCondLst>'
            f'<p:nextCondLst><p:cond evt="onNext" delay="0"><p:tgtEl><p:sldTgt/></p:tgtEl></p:cond>'
            f'</p:nextCondLst></p:seq></p:childTnLst></p:cTn></p:par></p:tnLst>{bld_xml}</p:timing>')


def zeitplan_setzen(folie, plan):
    sld = folie._element
    for alt in sld.findall(qn("p:timing")):
        sld.remove(alt)
    neu = plan.xml()
    ext = sld.find(qn("p:extLst"))
    if ext is not None:
        ext.addprevious(neu)
    else:
        sld.append(neu)


def uebergang_setzen(folie, element):
    sld = folie._element
    for alt in list(sld):
        if alt.tag in (qn("p:transition"), f"{{{NS_MC}}}AlternateContent"):
            sld.remove(alt)
    sld.find(qn("p:clrMapOvr")).addnext(element)


# ---------------------------------------------------------------- Aufbau

def main(eingabe, ausgabe):
    prs = Presentation(eingabe)
    folien = list(prs.slides)
    B, H = prs.slide_width, prs.slide_height
    f = {i: s for i, s in enumerate(folien, 1)}

    # Gemeinsame Elemente einheitlich benennen
    for nr, folie in f.items():
        for sh in folie.shapes:
            if sh.is_placeholder and sh.placeholder_format.type in (1, 3):  # TITLE, CENTER_TITLE
                umbenennen(sh._element, "!!titel")
            elif sh.name == "Kapitel":
                umbenennen(sh._element, "!!kapitel")
            elif sh.name == "Fußzeile":
                umbenennen(sh._element, "!!fusszeile")
            elif sh.name == "Foliennummer":
                umbenennen(sh._element, "!!foliennummer")
            elif sh.name in ("Stichpunkte", "!!stichpunkte"):
                umbenennen(sh._element, "!!stichpunkte")
            elif sh.shape_type == 13 and nr in (5, 6, 7, 8, 9):
                umbenennen(sh._element, "!!foto")

    # Doppelte Namen (z. B. Maßstabsstriche) durchnummerieren, damit Morph eindeutig zuordnet
    for folie in folien:
        gesehen = {}
        for sh in folie.shapes:
            if sh.name.startswith("!!"):
                n = gesehen.get(sh.name, 0)
                gesehen[sh.name] = n + 1
                if n:
                    umbenennen(sh._element, f"{sh.name}_{n}")

    # Folie 1: dunkle Fläche als Form (statt Folienhintergrund), damit sie gleiten kann
    titel_elemente = [sh for sh in f[1].shapes
                      if sh.name.startswith("titelkarte") or sh.name in ("Subtitle 2", "Vortragende Label",
                                                                       "Vortragende")]
    hintergrund_entfernen(f[1])
    einfuegen(f[1], rechteck("!!flaeche", 0, 0, B, H, NAVY), ganz_hinten=True)
    # Auf Folie 2 liegt die Fläche wie ein Vorhang über dem neuen Inhalt
    einfuegen(f[2], rechteck("!!flaeche", -B, 0, B, H, NAVY))
    for i, sh in enumerate(titel_elemente):
        umbenennen(sh._element, f"!!t{i:02d}")
        kopie = als_freie_form(sh)
        verschieben(kopie, dx=-B)
        einfuegen(f[2], kopie)
    nach_vorne(f[2], "!!titel", "!!kapitel")

    # Folie 2: Gliederungskarten steigen auf, Ziffern werden zur Navigation
    for sh in list(f[2].shapes):
        if not sh.name.startswith("Teil "):
            continue
        teil = sh.name.split()[1]
        name = f"!!nav_{teil}" if sh.name.endswith("Nummer") else "!!g_" + sh.name.replace(" ", "_")
        umbenennen(sh._element, name)
        kopie = copy.deepcopy(sh._element)
        verschieben(kopie, dy=H)
        einfuegen(f[1], kopie)

    for nr, aktiv in NAVIGATION.items():
        x = Inches(NAV_X[aktiv])
        einfuegen(f[nr], rechteck("!!nav_marke", x, Inches(NAV_Y), Inches(NAV_W), Inches(NAV_H), ROST,
                                  rund=True))
        for i, ziffer in enumerate(KAPITEL):
            einfuegen(f[nr], textfeld(f"!!nav_{ziffer}", Inches(NAV_X[i]), Inches(NAV_Y), Inches(NAV_W),
                                      Inches(NAV_H), ziffer, WEISS if i == aktiv else GRAU_NAV))

    # Folie 10 → 11 → 12: Oktober-Band wird zur Fazit-Fläche und gleitet hinaus
    umbenennen(form_nach_name(f[10], "Oktober 1973 Hintergrund")._element, "!!flaeche")
    hintergrund_entfernen(f[11])
    einfuegen(f[11], rechteck("!!flaeche", 0, 0, B, H, NAVY), ganz_hinten=True)
    einfuegen(f[12], rechteck("!!flaeche", -B, 0, B, H, NAVY))
    nach_vorne(f[12], "!!titel", "!!kapitel", "!!fusszeile", "!!foliennummer")

    # Übergänge
    uebergang_setzen(f[1], fade())
    for nr in range(2, len(folien) + 1):
        uebergang_setzen(f[nr], morph(MORPH_DAUER.get(nr, 1000)))

    # Automatische Animationen
    plan = Zeitplan()
    for i in range(5):
        plan.add(form_nach_name(f[5], f"!!s_pfeil_aeg{i}"), "wipe-links", 300 + i * 150, 600)
    for i in range(3):
        plan.add(form_nach_name(f[5], f"!!g_pfeil_syr{i}"), "wipe-rechts", 1200 + i * 150, 600)
    zeitplan_setzen(f[5], plan)

    plan = Zeitplan()
    for i, name in enumerate(["!!s_pfeil_isr0", "!!s_pfeil_isr1"]):
        plan.add(form_nach_name(f[6], name), "wipe-rechts", 300 + i * 200, 700)
    for i, name in enumerate(["!!g_pfeil_isr2", "!!g_pfeil_isr3"]):
        plan.add(form_nach_name(f[6], name), "wipe-links", 900 + i * 200, 700)
    zeitplan_setzen(f[6], plan)

    plan = Zeitplan()
    for i, stufe in enumerate([5, 4, 3]):
        plan.add(form_nach_name(f[7], f"DEFCON {stufe}"), "fade", 300 + i * 350, 400)
    plan.add(form_nach_name(f[7], "DEFCON Erklärung"), "fade", 1400, 500)
    zeitplan_setzen(f[7], plan)

    plan = Zeitplan()
    diagramm = next(sh for sh in f[8].shapes if sh.has_chart)
    plan.add(diagramm, "wipe-unten", 300, 900)
    zeitplan_setzen(f[8], plan)

    plan = Zeitplan()
    for k in range(13):
        start = 200 + k * 180
        for teil in ("Linie", "Punkt"):
            plan.add(form_nach_name(f[10], f"Ereignis {k} {teil}"), "fade", start, 300)
        plan.add(form_nach_name(f[10], f"Ereignis {k}"), "fade", start, 400)
    zeitplan_setzen(f[10], plan)

    prs.save(ausgabe)
    print(f"gespeichert: {ausgabe}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
