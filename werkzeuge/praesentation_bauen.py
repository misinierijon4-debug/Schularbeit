#!/usr/bin/env python3
"""Baut die Präsentation „Der Jom-Kippur-Krieg 1973“ (jom-kippur-krieg-1973.pptx).

Aufruf:  python3 werkzeuge/praesentation_bauen.py

Fotos kommen aus bilder/<motiv>.jpg, ihre Nachweise aus bilder/bildnachweise.json
(beides erzeugt bilder_laden.py). Fehlt ein Foto, bleibt an seiner Stelle ein
gekennzeichneter Platzhalter stehen.
"""

import json
import math
import os
import sys
import urllib.parse
from pathlib import Path

from lxml import etree
from PIL import Image, ImageOps
from pptx import Presentation
from pptx.chart.data import CategoryChartData
from pptx.dml.color import RGBColor
from pptx.enum.chart import XL_CHART_TYPE, XL_LABEL_POSITION
from pptx.enum.dml import MSO_LINE_DASH_STYLE
from pptx.enum.lang import MSO_LANGUAGE_ID
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, MSO_AUTO_SIZE, PP_ALIGN
from pptx.opc.constants import RELATIONSHIP_TYPE as RT
from pptx.oxml.ns import qn
from pptx.util import Emu, Pt

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kartendaten as K  # noqa: E402

WURZEL = Path(__file__).resolve().parent.parent
BILDER = Path(os.environ.get("JK_BILDER", WURZEL / "bilder"))
AUSGABE = Path(os.environ.get("JK_AUSGABE", WURZEL / "jom-kippur-krieg-1973.pptx"))
ABRUFDATUM = "21.10.2026"

# Farbpalette: dunkles Navy, Sandtöne, Rost als Akzent
NAVY = "1B2A41"
NAVY_HELL = "26395A"
NAVY_LINIE = "52698C"
SAND = "D8C3A0"
SAND_HELL = "F4EEE4"
SAND_RAND = "E2D6C2"
ROST = "B5532B"
BLAU = "3F6E9A"
OCKER = "946A1C"
TEXT = "1F2933"
GRAU = "5F6B7A"
GRAU_DUNKEL_BG = "93A1B5"
WEISS = "FFFFFF"
LAND = "F1EBDF"
MEER = "CFDDE8"
WASSER = "6F98BB"
GRENZE = "8C8173"
KARTENRAND = "C9BFAE"
FONT = "Calibri"

FOLIEN_GESAMT = 12

FADE = '<p:transition xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" spd="med"><p:fade/></p:transition>'
MORPH = (
    '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"'
    ' xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">'
    '<mc:Choice xmlns:p159="http://schemas.microsoft.com/office/powerpoint/2015/09/main"'
    ' xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main" Requires="p159">'
    '<p:transition spd="slow" p14:dur="1500"><p159:morph option="byObject"/></p:transition>'
    '</mc:Choice>'
    '<mc:Fallback><p:transition spd="med"><p:fade/></p:transition></mc:Fallback>'
    '</mc:AlternateContent>'
)

NACHWEISE = {}
if (BILDER / "bildnachweise.json").exists():
    NACHWEISE = json.loads((BILDER / "bildnachweise.json").read_text())

# Bildausschnitt je Foto (relative Mitte des Ausschnitts, x/y)
FOKUS = {"sadat": (0.5, 0.35), "assad": (0.5, 0.35), "meir": (0.5, 0.35), "dajan": (0.5, 0.35)}


def E(zoll):
    return Emu(int(round(zoll * 914400)))


def rgb(farbe):
    return RGBColor.from_string(farbe)


# ---------------------------------------------------------------- Grundformen

def ohne_stil(form):
    """Entfernt die Theme-Stilreferenz (sonst erbt die Form Schatten und Verläufe)."""
    stil = form._element.find(qn("p:style"))
    if stil is not None:
        form._element.remove(stil)


def deckkraft(farb_element, prozent):
    srgb = farb_element.find(qn("a:srgbClr"))
    etree.SubElement(srgb, qn("a:alpha")).set("val", str(int(prozent * 1000)))


def fuellung(form, farbe, alpha=None):
    if farbe is None:
        form.fill.background()
        return
    form.fill.solid()
    form.fill.fore_color.rgb = rgb(farbe)
    if alpha is not None:
        deckkraft(form.fill._xPr.find(qn("a:solidFill")), alpha)


def kontur(form, farbe, breite=0.75, strich=None, alpha=None):
    if farbe is None:
        form.line.fill.background()
        return
    form.line.color.rgb = rgb(farbe)
    form.line.width = Pt(breite)
    if strich:
        form.line.dash_style = strich
    if alpha is not None:
        deckkraft(form.line._ln.find(qn("a:solidFill")), alpha)


def form(folie, x, y, w, h, fill=None, line=None, line_w=0.75, typ=MSO_SHAPE.RECTANGLE,
         name=None, radius=None, alpha=None, strich=None):
    s = folie.shapes.add_shape(typ, E(x), E(y), E(w), E(h))
    ohne_stil(s)
    fuellung(s, fill, alpha)
    kontur(s, line, line_w, strich)
    if radius is not None:
        s.adjustments[0] = radius
    if name:
        s.name = name
    return s


def freiform(folie, punkte, fill=None, line=None, line_w=1.0, closed=True, name=None,
             alpha=None, strich=None, line_alpha=None):
    pts = [(int(round(x * 914400)), int(round(y * 914400))) for x, y in punkte]
    fb = folie.shapes.build_freeform(pts[0][0], pts[0][1], scale=1.0)
    fb.add_line_segments(pts[1:], close=closed)
    s = fb.convert_to_shape()
    ohne_stil(s)
    fuellung(s, fill, alpha)
    kontur(s, line, line_w, strich, line_alpha)
    if name:
        s.name = name
    return s


def linie(folie, x1, y1, x2, y2, farbe, breite=1.0, name=None, strich=None):
    c = folie.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, E(x1), E(y1), E(x2), E(y2))
    ohne_stil(c)
    kontur(c, farbe, breite, strich)
    if name:
        c.name = name
    return c


# ---------------------------------------------------------------------- Text

def schrift(f, size, color, bold=False, italic=False):
    f.name = FONT
    f.size = Pt(size)
    f.bold = bold
    f.italic = italic
    f.color.rgb = rgb(color)
    f.language_id = MSO_LANGUAGE_ID.GERMAN


def segmente(text, fett_farbe=None):
    """Zerlegt '**fett** normal' in Textstücke mit Formatangaben."""
    stuecke = []
    for i, teil in enumerate(text.split("**")):
        if not teil:
            continue
        if i % 2:
            stuecke.append((teil, {"bold": True, **({"color": fett_farbe} if fett_farbe else {})}))
        else:
            stuecke.append((teil, {}))
    return stuecke


def rahmen(tf, anker=MSO_ANCHOR.TOP, umbruch=True):
    tf.word_wrap = umbruch
    tf.auto_size = MSO_AUTO_SIZE.NONE
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    tf.vertical_anchor = anker


def aufzaehlungszeichen(absatz, farbe, einzug=0.24):
    ppr = absatz._p.get_or_add_pPr()
    ppr.set("marL", str(E(einzug)))
    ppr.set("indent", str(-E(einzug)))
    etree.SubElement(etree.SubElement(ppr, qn("a:buClr")), qn("a:srgbClr")).set("val", farbe)
    etree.SubElement(ppr, qn("a:buSzPct")).set("val", "100000")
    etree.SubElement(ppr, qn("a:buFont")).set("typeface", "Arial")
    etree.SubElement(ppr, qn("a:buChar")).set("char", "•")


def fuellen(tf, absaetze, *, size=16, color=TEXT, bold=False, italic=False, align=PP_ALIGN.LEFT,
            nach=0, zeilen=None, aufzaehlung=False, fett_farbe=None, spc=None, bullet_farbe=ROST):
    if isinstance(absaetze, (str, tuple)):
        absaetze = [absaetze]
    for i, absatz in enumerate(absaetze):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = align
        if zeilen:
            p.line_spacing = zeilen
        if nach and i < len(absaetze) - 1:
            p.space_after = Pt(nach)
        stuecke = absatz if isinstance(absatz, list) else segmente(absatz, fett_farbe)
        for stueck, opt in stuecke:
            for j, zeile in enumerate(stueck.split("\n")):
                if j:
                    p.add_line_break()
                if not zeile:
                    continue
                r = p.add_run()
                r.text = zeile
                schrift(r.font, opt.get("size", size), opt.get("color", color),
                        opt.get("bold", bold), opt.get("italic", italic))
                if spc:
                    r.font._rPr.set("spc", str(spc))
                if opt.get("link"):
                    r.hyperlink.address = opt["link"]
        if aufzaehlung:
            aufzaehlungszeichen(p, bullet_farbe)


def textfeld(folie, x, y, w, h, absaetze, *, anker=MSO_ANCHOR.TOP, name=None, umbruch=True, **opt):
    tb = folie.shapes.add_textbox(E(x), E(y), E(w), E(h))
    rahmen(tb.text_frame, anker, umbruch)
    fuellen(tb.text_frame, absaetze, **opt)
    if name:
        tb.name = name
    return tb


def kopf(folie, kapitel, titel, dunkel=False):
    t = folie.shapes.title
    t.left, t.top, t.width, t.height = E(0.6), E(0.66), E(12.13), E(0.8)
    rahmen(t.text_frame)
    fuellen(t.text_frame, titel, size=36, bold=True, color=WEISS if dunkel else NAVY)
    textfeld(folie, 0.6, 0.4, 9.0, 0.28, kapitel.upper(), size=12, bold=True,
             color=SAND if dunkel else ROST, spc=120, name="Kapitel")


def fusszeile(folie, nr, dunkel=False):
    farbe = GRAU_DUNKEL_BG if dunkel else GRAU
    textfeld(folie, 0.6, 7.04, 6.0, 0.24, "Der Jom-Kippur-Krieg 1973 · Erijon & Koray",
             size=10, color=farbe, name="Fußzeile")
    textfeld(folie, 11.53, 7.02, 1.2, 0.26, f"{nr} / {FOLIEN_GESAMT}", size=11, bold=True,
             color=farbe, align=PP_ALIGN.RIGHT, name="Foliennummer")


def notizen(folie, text):
    folie.notes_slide.notes_text_frame.text = text.strip()


# ---------------------------------------------------------------------- Fotos

def fotodatei(motiv):
    n = NACHWEISE.get(motiv)
    return BILDER / n.get("datei", f"{motiv}.jpg") if n else None


def zuschneiden(motiv, verhaeltnis):
    """Schneidet das Foto auf das Seitenverhältnis des Bildrahmens zu (keine Verzerrung)."""
    bild = ImageOps.exif_transpose(Image.open(fotodatei(motiv))).convert("RGB")
    w, h = bild.size
    nw, nh = (int(h * verhaeltnis), h) if w / h > verhaeltnis else (w, int(w / verhaeltnis))
    fx, fy = FOKUS.get(motiv, (0.5, 0.5))
    links = min(max(0, int(fx * w - nw / 2)), w - nw)
    oben = min(max(0, int(fy * h - nh / 2)), h - nh)
    bild = bild.crop((links, oben, links + nw, oben + nh))
    if bild.width > 1600:
        bild = bild.resize((1600, int(1600 / verhaeltnis)), Image.LANCZOS)
    ziel = BILDER / "zuschnitt" / f"{motiv}.jpg"
    ziel.parent.mkdir(exist_ok=True)
    bild.save(ziel, quality=88)
    return ziel


def foto(folie, motiv, x, y, w, h, beschreibung, rund=False):
    if motiv in NACHWEISE and fotodatei(motiv).exists():
        bild = folie.shapes.add_picture(str(zuschneiden(motiv, w / h)), E(x), E(y), E(w), E(h))
        if rund:
            bild.auto_shape_type = MSO_SHAPE.OVAL
        bild.name = f"Foto {beschreibung}"
        bild._element.nvPicPr.cNvPr.set("descr", beschreibung)
        return True
    if rund:
        kreis = form(folie, x, y, w, h, fill=SAND, typ=MSO_SHAPE.OVAL, name=f"Platzhalter {beschreibung}")
        initialen = "".join(t[0] for t in beschreibung.replace("-", " ").split() if t[0].isupper())[:2]
        rahmen(kreis.text_frame, MSO_ANCHOR.MIDDLE)
        fuellen(kreis.text_frame, initialen, size=26, bold=True, color=NAVY, align=PP_ALIGN.CENTER)
    else:
        platz = form(folie, x, y, w, h, fill=SAND_HELL, line=SAND_RAND, strich=MSO_LINE_DASH_STYLE.DASH,
                     name=f"Platzhalter {beschreibung}")
        rahmen(platz.text_frame, MSO_ANCHOR.MIDDLE)
        fuellen(platz.text_frame, [f"Foto: {beschreibung}", "(Wikimedia Commons – noch nicht geladen)"],
                size=11, italic=True, color=GRAU, align=PP_ALIGN.CENTER)
    return False


def urheber_kurz(motiv):
    urheber = NACHWEISE[motiv]["urheber"]
    if urheber.lower().startswith("unknown"):
        return "Urheber unbekannt"
    return urheber if len(urheber) <= 48 else urheber[:46].rstrip(" ,;/") + " …"


def bildnachweis(folie, motiv, x, y, w, align=PP_ALIGN.LEFT, h=0.2):
    if motiv not in NACHWEISE:
        return
    n = NACHWEISE[motiv]
    textfeld(folie, x, y, w, h, f"Foto: {urheber_kurz(motiv)}, {n['lizenz']}, via Wikimedia Commons",
             size=9, color=GRAU, align=align, name=f"Bildnachweis {motiv}")


# --------------------------------------------------------------------- Karten

def clip_polygon(punkte, x0, x1, y0, y1):
    """Sutherland-Hodgman: schneidet ein Polygon am Kartenrechteck ab."""
    def schnitt_x(p, q, x):
        t = (x - p[0]) / (q[0] - p[0])
        return (x, p[1] + t * (q[1] - p[1]))

    def schnitt_y(p, q, y):
        t = (y - p[1]) / (q[1] - p[1])
        return (p[0] + t * (q[0] - p[0]), y)

    kanten = [
        (lambda p: p[0] >= x0, lambda p, q: schnitt_x(p, q, x0)),
        (lambda p: p[0] <= x1, lambda p, q: schnitt_x(p, q, x1)),
        (lambda p: p[1] >= y0, lambda p, q: schnitt_y(p, q, y0)),
        (lambda p: p[1] <= y1, lambda p, q: schnitt_y(p, q, y1)),
    ]
    poly = list(punkte)
    for innen, schnitt in kanten:
        neu = []
        for i, cur in enumerate(poly):
            prev = poly[i - 1]
            if innen(cur):
                if not innen(prev):
                    neu.append(schnitt(prev, cur))
                neu.append(cur)
            elif innen(prev):
                neu.append(schnitt(prev, cur))
        poly = neu
        if not poly:
            break
    return poly


def clip_strecke(p, q, x0, x1, y0, y1):
    """Liang-Barsky für eine Strecke; liefert den sichtbaren Teil oder None."""
    dx, dy = q[0] - p[0], q[1] - p[1]
    t0, t1 = 0.0, 1.0
    for pk, qk in ((-dx, p[0] - x0), (dx, x1 - p[0]), (-dy, p[1] - y0), (dy, y1 - p[1])):
        if pk == 0:
            if qk < 0:
                return None
            continue
        t = qk / pk
        if pk < 0:
            t0 = max(t0, t)
        else:
            t1 = min(t1, t)
        if t0 > t1:
            return None
    return (p[0] + t0 * dx, p[1] + t0 * dy), (p[0] + t1 * dx, p[1] + t1 * dy), t1 < 1.0


def clip_polyline(punkte, x0, x1, y0, y1):
    teile, aktuell = [], []
    for p, q in zip(punkte, punkte[1:]):
        ergebnis = clip_strecke(p, q, x0, x1, y0, y1)
        if ergebnis is None:
            if aktuell:
                teile.append(aktuell)
            aktuell = []
            continue
        a, b, verlassen = ergebnis
        if aktuell and math.dist(aktuell[-1], a) < 1e-9:
            aktuell.append(b)
        else:
            if aktuell:
                teile.append(aktuell)
            aktuell = [a, b]
        if verlassen:
            teile.append(aktuell)
            aktuell = []
    if aktuell:
        teile.append(aktuell)
    return [t for t in teile if len(t) >= 2]


def chaikin(punkte, runden):
    for _ in range(runden):
        neu = [punkte[0]]
        for p, q in zip(punkte, punkte[1:]):
            neu.append((0.75 * p[0] + 0.25 * q[0], 0.75 * p[1] + 0.25 * q[1]))
            neu.append((0.25 * p[0] + 0.75 * q[0], 0.25 * p[1] + 0.75 * q[1]))
        neu.append(punkte[-1])
        punkte = neu
    return punkte


def einheit(dx, dy):
    lang = math.hypot(dx, dy) or 1.0
    return dx / lang, dy / lang


def pfeil_polygon(punkte, hw, hh, hl):
    """Umriss eines (gebogenen) Frontpfeils: Schaft mit halber Breite hw, Spitze hh/hl."""
    gesamt = sum(math.dist(p, q) for p, q in zip(punkte, punkte[1:]))
    ziel, strecke, schaft = gesamt - hl, 0.0, [punkte[0]]
    for p, q in zip(punkte, punkte[1:]):
        d = math.dist(p, q)
        if strecke + d >= ziel:
            t = (ziel - strecke) / d if d else 0
            schaft.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
            break
        schaft.append(q)
        strecke += d
    spitze, basis = punkte[-1], schaft[-1]
    rx, ry = einheit(spitze[0] - basis[0], spitze[1] - basis[1])
    links, rechts = [], []
    for i, p in enumerate(schaft):
        if i == len(schaft) - 1:
            dx, dy = rx, ry
        elif i == 0:
            dx, dy = einheit(schaft[1][0] - p[0], schaft[1][1] - p[1])
        else:
            a = einheit(p[0] - schaft[i - 1][0], p[1] - schaft[i - 1][1])
            b = einheit(schaft[i + 1][0] - p[0], schaft[i + 1][1] - p[1])
            dx, dy = einheit(a[0] + b[0], a[1] + b[1])
        breite = hw * (0.65 + 0.35 * i / max(1, len(schaft) - 1))
        links.append((p[0] - dy * breite, p[1] + dx * breite))
        rechts.append((p[0] + dy * breite, p[1] - dx * breite))
    kopf_ = [(basis[0] - ry * hh, basis[1] + rx * hh), spitze, (basis[0] + ry * hh, basis[1] - rx * hh)]
    return links + kopf_ + rechts[::-1]


class Karte:
    """Einfache Kartenprojektion (Plattkarte mit Breitenkorrektur) auf einen Folienbereich."""

    def __init__(self, folie, x, y, w, lon, lat, praefix):
        self.folie, self.x, self.y, self.w = folie, x, y, w
        (self.lon0, self.lon1), (self.lat0, self.lat1) = lon, lat
        self.kx = math.cos(math.radians((self.lat0 + self.lat1) / 2))
        self.s = w / ((self.lon1 - self.lon0) * self.kx)
        self.h = (self.lat1 - self.lat0) * self.s
        self.praefix = praefix

    def xy(self, lon, lat):
        return self.x + (lon - self.lon0) * self.kx * self.s, self.y + (self.lat1 - lat) * self.s

    def km(self, km):
        return km / 111.2 * self.s

    def name(self, n):
        return f"{self.praefix}{n}"

    def flaeche(self, punkte, fill, name, alpha=None, line=None, line_w=0.75):
        poly = clip_polygon(punkte, self.lon0, self.lon1, self.lat0, self.lat1)
        if len(poly) < 3:
            return None
        return freiform(self.folie, [self.xy(*p) for p in poly], fill=fill, alpha=alpha,
                        line=line, line_w=line_w, name=self.name(name))

    def linie(self, punkte, farbe, breite, name, strich=None, alpha=None):
        for i, teil in enumerate(clip_polyline(punkte, self.lon0, self.lon1, self.lat0, self.lat1)):
            freiform(self.folie, [self.xy(*p) for p in teil], line=farbe, line_w=breite, closed=False,
                     strich=strich, line_alpha=alpha, name=self.name(f"{name}{i}"))

    def punkt(self, lon, lat, name, d=0.08, farbe=TEXT, typ=MSO_SHAPE.OVAL):
        x, y = self.xy(lon, lat)
        form(self.folie, x - d / 2, y - d / 2, d, d, fill=farbe, typ=typ, name=self.name(name))

    def text(self, lon, lat, txt, name, *, size=10, color=TEXT, bold=False, italic=False,
             wo="m", dx=0.0, dy=0.0, breite=1.6, spc=None):
        x, y = self.xy(lon, lat)
        x, y = x + dx, y + dy
        h = size / 72 * 1.3 * (txt.count("\n") + 1)
        bx, al = {"m": (x - breite / 2, PP_ALIGN.CENTER), "l": (x, PP_ALIGN.LEFT),
                  "r": (x - breite, PP_ALIGN.RIGHT)}[wo]
        textfeld(self.folie, bx, y - h / 2, breite, h, txt, size=size, color=color, bold=bold,
                 italic=italic, align=al, anker=MSO_ANCHOR.MIDDLE, umbruch=False, spc=spc,
                 name=self.name(name))

    def pfeil(self, punkte, farbe, name, hw=0.045, hh=0.11, hl=0.16, glatt=3):
        zoll = chaikin([self.xy(*p) for p in punkte], glatt)
        return freiform(self.folie, pfeil_polygon(zoll, hw, hh, hl), fill=farbe, name=self.name(name))

    def massstab(self, km, name, farbe=TEXT):
        laenge = self.km(km)
        x1, y = self.x + self.w - 0.15 - laenge, self.y + self.h - 0.18
        linie(self.folie, x1, y, x1 + laenge, y, farbe, 1.5, name=self.name(name))
        for xx in (x1, x1 + laenge):
            linie(self.folie, xx, y - 0.05, xx, y + 0.05, farbe, 1.0, name=self.name(f"{name}_strich"))
        textfeld(self.folie, x1, y - 0.24, laenge, 0.18, f"{km} km", size=9, color=farbe,
                 align=PP_ALIGN.CENTER, name=self.name(f"{name}_text"))

    def land(self):
        form(self.folie, self.x, self.y, self.w, self.h, fill=LAND, name=self.name("land"))

    def rand(self):
        form(self.folie, self.x, self.y, self.w, self.h, line=KARTENRAND, name=self.name("rand"))

    def wasser(self):
        self.flaeche(K.MITTELMEER, MEER, "mittelmeer")
        self.flaeche(K.ROTES_MEER, MEER, "rotes_meer")
        for name, see in (("grosser_bittersee", K.GROSSER_BITTERSEE), ("kleiner_bittersee", K.KLEINER_BITTERSEE),
                          ("timsahsee", K.TIMSAHSEE), ("genezareth", K.SEE_GENEZARETH),
                          ("totes_meer", K.TOTES_MEER)):
            self.flaeche(see, MEER, name, line=WASSER, line_w=0.5)
        for name, fluss in (("nil", K.NIL), ("nil_rosette", K.NIL_ROSETTE),
                            ("jordan_nord", K.JORDAN_NORD), ("jordan_sued", K.JORDAN_SUED)):
            self.linie(fluss, WASSER, 1.0, name)
        self.linie(K.SUEZKANAL, WASSER, 2.0, "suezkanal")

    def grenzen(self):
        for name, grenze in (("gr_aeg_isr", K.GRENZE_AEG_ISR), ("gr_isr_jor", K.GRENZE_ISR_JOR),
                             ("gr_isr_lib", K.GRENZE_ISR_LIB), ("gr_syr_lib", K.GRENZE_SYR_LIB),
                             ("gr_syr_jor", K.GRENZE_SYR_JOR)):
            self.linie(grenze, GRENZE, 0.9, name, strich=MSO_LINE_DASH_STYLE.SQUARE_DOT)


def waffenstillstandslinien(k):
    k.linie(K.PURPLE_LINE, NAVY, 1.5, "purple_line", strich=MSO_LINE_DASH_STYLE.DASH)
    k.linie([(lon + 0.035, lat) for lon, lat in K.KANAL_OSTUFER], NAVY, 1.5, "kanal_linie",
            strich=MSO_LINE_DASH_STYLE.DASH)


def stadt(k, name, wo="l", dx=0.07, dy=0.0, size=10):
    lon, lat = K.STAEDTE[name]
    k.punkt(lon, lat, f"stadt_{name}", d=0.075)
    k.text(lon, lat, name, f"stadtname_{name}", size=size, wo=wo,
           dx=dx if wo == "l" else (-dx if wo == "r" else 0), dy=dy, breite=1.2)


# ----------------------------------------------------- Karten Sinai und Golan

SINAI_BEREICH = ((31.55, 34.6), (29.3, 31.6))
GOLAN_BEREICH = ((35.4, 36.45), (32.6, 33.62))


def frontkarten(folie, stand):
    """Zeichnet Sinai- und Golan-Front; stand = 'angriff' (Folie 5) oder 'wende' (Folie 6).

    Alle Formen, die auf beiden Folien vorkommen, tragen gleiche '!!'-Namen,
    damit der Morph-Übergang sie einander zuordnet.
    """
    textfeld(folie, 5.0, 1.62, 4.25, 0.3, "Sinai-Front", size=14, bold=True, color=NAVY, name="!!titel_sinai")
    textfeld(folie, 9.5, 1.62, 3.22, 0.3, "Golan-Front", size=14, bold=True, color=NAVY, name="!!titel_golan")

    s = Karte(folie, 5.0, 1.98, 4.25, *SINAI_BEREICH, "!!s_")
    s.land()
    if stand == "angriff":
        s.flaeche(K.SINAI_BRUECKENKOPF_AEG, ROST, "zone_aeg", alpha=38)
    else:
        s.flaeche(K.SINAI_2_ARMEE, ROST, "zone_aeg", alpha=38)
        s.flaeche(K.SINAI_3_ARMEE, ROST, "zone_aeg3", alpha=38)
        s.flaeche(K.SINAI_BRUECKENKOPF_ISR, BLAU, "zone_isr", alpha=38)
    s.wasser()
    s.grenzen()
    waffenstillstandslinien(s)
    s.text(33.15, 31.45, "Mittelmeer", "mittelmeer_text", italic=True, color=WASSER)
    s.text(31.95, 30.92, "ÄGYPTEN", "aegypten", bold=True, color=GRAU, spc=80)
    s.text(33.6, 30.35, "SINAI", "sinai", bold=True, color=GRAU, spc=80)
    s.text(34.57, 30.95, "ISRAEL", "israel", bold=True, color=GRAU, wo="r", spc=80)
    s.text(31.58, 30.04, "← Kairo", "kairo", wo="l", color=GRAU)
    stadt(s, "Port Said", wo="r", dy=0.02)
    stadt(s, "Ismailia", wo="r")
    stadt(s, "Suez", wo="m", dy=0.17)
    s.massstab(50, "massstab")

    g = Karte(folie, 9.5, 1.98, 3.22, *GOLAN_BEREICH, "!!g_")
    g.land()
    g.flaeche(K.GOLAN_VORSTOSS_SYR if stand == "angriff" else K.GOLAN_VORSTOSS_ISR,
              ROST if stand == "angriff" else BLAU, "zone_front", alpha=38)
    g.wasser()
    g.grenzen()
    waffenstillstandslinien(g)
    g.text(36.12, 33.05, "SYRIEN", "syrien", bold=True, color=GRAU, spc=80)
    g.text(35.5, 33.0, "ISRAEL", "israel", bold=True, color=GRAU, spc=80)
    g.text(35.58, 33.5, "LIBANON", "libanon", bold=True, color=GRAU, spc=80)
    g.text(35.95, 32.648, "JORDANIEN", "jordanien", bold=True, color=GRAU, spc=60, size=9)
    g.text(35.585, 32.655, "See Genezareth", "genezareth_text", italic=True, color=WASSER, size=9)
    g.punkt(*K.HERMON, "hermon", d=0.11, farbe=TEXT, typ=MSO_SHAPE.ISOSCELES_TRIANGLE)
    g.text(*K.HERMON, "Hermon", "hermon_text", wo="r", dx=-0.09)
    stadt(g, "Kuneitra", wo="r", dy=0.0)
    lon, lat = K.STAEDTE["Damaskus"]
    g.punkt(lon, lat, "damaskus", d=0.1, farbe=TEXT)
    g.text(lon, lat, "Damaskus", "damaskus_text", wo="r", dx=-0.09, bold=True)
    g.massstab(20, "massstab")

    if stand == "angriff":
        # ägyptische Kanalüberquerung auf breiter Front
        for i, lat in enumerate((30.97, 30.70, 30.50)):
            s.pfeil([(32.05, lat), (32.22, lat + 0.01), (32.52, lat)], ROST, f"pfeil_aeg{i}", glatt=2)
        for i, lat in enumerate((30.15, 30.05)):
            s.pfeil([(32.33, lat), (32.48, lat + 0.01), (32.78, lat)], ROST, f"pfeil_aeg{i + 3}", glatt=2)
        for i, (lon, lat) in enumerate(((32.36, 31.06), (32.35, 30.80), (32.34, 30.58), (32.62, 30.17), (32.60, 30.0))):
            s.punkt(lon, lat, f"barlev{i}", d=0.07, farbe=NAVY, typ=MSO_SHAPE.RECTANGLE)
        s.text(32.72, 30.80, "Bar-Lev-Linie", "barlev_text", wo="l", color=NAVY, bold=True)
        # syrische Panzerangriffe
        g.pfeil([(36.15, 33.28), (35.98, 33.25), (35.78, 33.20)], ROST, "pfeil_syr0", hw=0.05, hh=0.12, hl=0.18)
        g.pfeil([(36.15, 32.95), (35.96, 32.90), (35.74, 32.86)], ROST, "pfeil_syr1", hw=0.05, hh=0.12, hl=0.18)
        g.pfeil([(36.10, 32.80), (35.95, 32.78), (35.74, 32.76)], ROST, "pfeil_syr2", hw=0.05, hh=0.12, hl=0.18)
    else:
        # israelische Kanalüberquerung bei Deversoir und Einkesselung der 3. Armee
        s.pfeil([(33.05, 30.50), (32.70, 30.47), (32.36, 30.45), (32.20, 30.36)], BLAU, "pfeil_isr0",
                hw=0.055, hh=0.13, hl=0.2)
        s.pfeil([(32.20, 30.33), (32.17, 30.14), (32.27, 30.00), (32.41, 29.95)], BLAU, "pfeil_isr1",
                hw=0.055, hh=0.13, hl=0.2)
        s.text(32.74, 30.62, "Übergang bei\nDeversoir", "deversoir", wo="l", color=BLAU, bold=True)
        s.text(32.78, 30.12, "3. Armee\neingeschlossen", "dritte_armee", wo="l", color=ROST, bold=True)
        # israelischer Gegenangriff auf dem Golan bis vor Damaskus
        g.pfeil([(35.72, 32.92), (35.88, 32.98), (36.04, 33.08)], BLAU, "pfeil_isr2", hw=0.05, hh=0.12, hl=0.18)
        g.pfeil([(35.70, 33.18), (35.90, 33.24), (36.13, 33.32)], BLAU, "pfeil_isr3", hw=0.05, hh=0.12, hl=0.18)

    s.rand()
    g.rand()

    # Legende (auf beiden Folien identisch)
    lx, ly = 5.0, 5.86
    eintraege = [
        ("pfeil", ROST, "Vorstoß Ägypten / Syrien"), ("pfeil", BLAU, "Gegenangriff Israel"),
        ("strich", NAVY, "Waffenstillstandslinie 1967"),
        ("flaeche", ROST, "von Ägypten / Syrien erobert"), ("flaeche", BLAU, "von Israel erobert"),
    ]
    for i, (art, farbe, beschriftung) in enumerate(eintraege):
        x = lx + (i % 3) * 2.62
        y = ly + (i // 3) * 0.32
        if art == "pfeil":
            freiform(folie, pfeil_polygon([(x, y + 0.11), (x + 0.38, y + 0.11)], 0.035, 0.08, 0.12),
                     fill=farbe, name=f"!!legende_symbol{i}")
        elif art == "strich":
            linie(folie, x, y + 0.11, x + 0.38, y + 0.11, farbe, 1.5, strich=MSO_LINE_DASH_STYLE.DASH,
                  name=f"!!legende_symbol{i}")
        else:
            form(folie, x + 0.04, y + 0.02, 0.3, 0.18, fill=farbe, alpha=38, name=f"!!legende_symbol{i}")
        textfeld(folie, x + 0.48, y, 2.1, 0.22, beschriftung, size=11, color=TEXT, name=f"!!legende_text{i}")
    textfeld(folie, 5.0, 6.56, 7.72, 0.2,
             "Karten: eigene, vereinfachte Darstellung (Frontverlauf schematisch)",
             size=9, color=GRAU, name="!!karten_nachweis")


# ------------------------------------------------------------- Übersichtskarte

UEBERSICHT_BEREICH = ((31.0, 37.0), (27.6, 33.8))


def uebersichtskarte(folie, x, y, w):
    k = Karte(folie, x, y, w, *UEBERSICHT_BEREICH, "karte_")
    k.land()
    for name, gebiet in (("sinai", K.SINAI), ("gaza", K.GAZASTREIFEN), ("westjordanland", K.WESTJORDANLAND),
                         ("golan", K.GOLAN)):
        k.flaeche(gebiet, ROST, f"besetzt_{name}", alpha=45)
    k.wasser()
    k.grenzen()
    k.text(32.95, 32.55, "Mittelmeer", "mittelmeer", italic=True, color=WASSER, size=11)
    k.text(31.8, 29.0, "ÄGYPTEN", "aegypten", bold=True, color=GRAU, spc=80)
    k.text(33.75, 29.75, "SINAI", "sinai", bold=True, color=NAVY, spc=80)
    k.text(34.95, 30.75, "ISRAEL", "israel", bold=True, color=GRAU, spc=80)
    k.text(36.1, 30.55, "JORDANIEN", "jordanien", bold=True, color=GRAU, spc=80)
    k.text(36.55, 33.25, "SYRIEN", "syrien", bold=True, color=GRAU, spc=80)
    k.text(35.62, 33.45, "LIBANON", "libanon", bold=True, color=GRAU, spc=80, size=9)
    k.text(35.98, 32.95, "Golanhöhen", "golan_text", wo="l", color=NAVY, bold=True)
    k.text(35.62, 32.08, "Westjordanland", "wjl_text", wo="l", color=NAVY, bold=True)
    k.text(34.28, 31.62, "Gazastreifen", "gaza_text", wo="r", color=NAVY, bold=True)
    k.text(32.18, 30.78, "Suezkanal", "kanal_text", wo="r", italic=True, color=WASSER)
    for name, wo in (("Kairo", "l"), ("Jerusalem", "r")):
        lon, lat = K.STAEDTE[name]
        k.punkt(lon, lat, f"stadt_{name}", d=0.075)
        k.text(lon, lat, name, f"stadtname_{name}", wo=wo, dx=0.07 if wo == "l" else -0.07)
    lon, lat = K.STAEDTE["Damaskus"]
    k.punkt(lon, lat, "stadt_damaskus", d=0.075)
    k.text(lon, lat, "Damaskus", "stadtname_damaskus", wo="l", dx=0.07, size=9)
    k.massstab(100, "massstab")
    k.rand()

    # Legende links unten in der Karte
    bx, by = x + 0.12, y + k.h - 0.78
    form(folie, bx, by, 1.95, 0.62, fill=WEISS, alpha=88, name="karte_legende_bg")
    form(folie, bx + 0.12, by + 0.11, 0.3, 0.17, fill=ROST, alpha=45, name="karte_legende_symbol")
    textfeld(folie, bx + 0.52, by + 0.08, 1.4, 0.22, "1967 von Israel besetzt", size=10, name="karte_legende_text")
    linie(folie, bx + 0.12, by + 0.44, bx + 0.42, by + 0.44, GRENZE, 0.9, strich=MSO_LINE_DASH_STYLE.SQUARE_DOT,
          name="karte_legende_grenze")
    textfeld(folie, bx + 0.52, by + 0.33, 1.4, 0.22, "Grenzen (vereinfacht)", size=10, name="karte_legende_text2")
    return k


def titelkarte(folie, x, y, w):
    """Zurückhaltende Linienkarte als Bildmotiv für die Titelfolie."""
    k = Karte(folie, x, y, w, *UEBERSICHT_BEREICH, "titelkarte_")
    for name, gebiet in (("sinai", K.SINAI), ("gaza", K.GAZASTREIFEN), ("westjordanland", K.WESTJORDANLAND),
                         ("golan", K.GOLAN)):
        k.flaeche(gebiet, "34496B", f"besetzt_{name}")
    for name, kueste in (("kueste_mittelmeer", K.KUESTE_MITTELMEER), ("kueste_suez", K.GOLF_SUEZ_WEST),
                         ("kueste_akaba", K.AKABA_OST), ("kueste_sinai_ost", K.SINAI_OSTKUESTE),
                         ("kueste_sinai_west", K.SINAI_WESTKUESTE)):
        k.linie(kueste, NAVY_LINIE, 1.25, name)
    for name, see in (("bittersee", K.GROSSER_BITTERSEE), ("genezareth", K.SEE_GENEZARETH),
                      ("totes_meer", K.TOTES_MEER)):
        k.flaeche(see, None, name, line=NAVY_LINIE, line_w=1.0)
    for name, fluss in (("nil", K.NIL), ("jordan_nord", K.JORDAN_NORD), ("jordan_sued", K.JORDAN_SUED),
                        ("suezkanal", K.SUEZKANAL)):
        k.linie(fluss, NAVY_LINIE, 1.0, name)
    for name, grenze in (("gr_aeg_isr", K.GRENZE_AEG_ISR), ("gr_isr_jor", K.GRENZE_ISR_JOR),
                         ("gr_isr_lib", K.GRENZE_ISR_LIB), ("gr_syr_lib", K.GRENZE_SYR_LIB),
                         ("gr_syr_jor", K.GRENZE_SYR_JOR)):
        k.linie(grenze, NAVY_LINIE, 0.9, name, strich=MSO_LINE_DASH_STYLE.SQUARE_DOT)
    for name, (lon, lat), wo in (("Sinai-Front", (32.45, 30.45), "r"), ("Golan-Front", (35.8, 33.05), "l")):
        x0, y0 = k.xy(lon, lat)
        form(folie, x0 - 0.1, y0 - 0.1, 0.2, 0.2, fill=ROST, typ=MSO_SHAPE.OVAL, name=f"titelkarte_{name}")
        k.text(lon, lat, name, f"titelkarte_text_{name}", wo=wo, dx=0.16 if wo == "l" else -0.16,
               size=13, bold=True, color=SAND)
    return k


# ===================================================================== Folien

def folie_titel(prs):
    f = prs.slides.add_slide(prs.slide_layouts[0])
    f.background.fill.solid()
    f.background.fill.fore_color.rgb = rgb(NAVY)
    titel, untertitel = f.placeholders[0], f.placeholders[1]
    titel.left, titel.top, titel.width, titel.height = E(0.8), E(2.05), E(7.2), E(1.95)
    rahmen(titel.text_frame, MSO_ANCHOR.BOTTOM)
    fuellen(titel.text_frame, [[("Der Jom-Kippur-Krieg", {}), ("\n", {}), ("1973", {"color": SAND})]],
            size=54, bold=True, color=WEISS, zeilen=0.95)
    untertitel.left, untertitel.top, untertitel.width, untertitel.height = E(0.8), E(4.25), E(7.0), E(0.5)
    rahmen(untertitel.text_frame)
    fuellen(untertitel.text_frame, "Krieg, Ölkrise und der Weg nach Camp David", size=24, color="E9DFCD")
    textfeld(f, 0.8, 1.6, 7.0, 0.3, "REFERAT · GESCHICHTE · OBERSTUFE", size=13, bold=True, color=SAND, spc=150,
             name="Kapitel")
    textfeld(f, 0.8, 5.45, 7.0, 0.3, "Vortragende", size=12, color=GRAU_DUNKEL_BG, name="Vortragende Label")
    textfeld(f, 0.8, 5.75, 7.0, 0.45, "Erijon & Koray", size=22, bold=True, color=WEISS, name="Vortragende")
    titelkarte(f, 8.15, 0.85, 4.55)
    notizen(f, """
Sprecher: Erijon (ca. 1 Minute)

Hallo zusammen! Koray und ich, Erijon, stellen euch heute den Jom-Kippur-Krieg von 1973 vor.

Im Oktober 1973 griffen Ägypten und Syrien Israel überraschend an – ausgerechnet an Jom Kippur, dem höchsten jüdischen Feiertag. Der Krieg dauerte nicht einmal drei Wochen, hatte aber Folgen weit über den Nahen Osten hinaus: Er brachte die Supermächte USA und Sowjetunion an den Rand einer direkten Konfrontation, er löste die erste Ölkrise aus, die man auch in Deutschland deutlich gespürt hat, und er ebnete schließlich den Weg zum ersten Friedensvertrag zwischen Israel und einem arabischen Staat.

Genau diesen Bogen wollen wir schlagen – das sagt auch unser Untertitel: Krieg, Ölkrise und der Weg nach Camp David. Die Karte rechts zeigt die beiden Fronten, um die es gehen wird: den Suezkanal und die Golanhöhen.

Koray stellt euch jetzt kurz den Ablauf vor.
""")
    return f


def folie_gliederung(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "Überblick", "Gliederung")
    teile = [
        ("I", "Hintergrund", ["Vorgeschichte seit 1967", "Akteure und Kriegsziele"], "Erijon"),
        ("II", "Kriegsverlauf", ["Überraschungsangriff", "Wendepunkt und Kriegsende"], "Erijon"),
        ("III", "Weltpolitik", ["Rolle der Supermächte", "Ölkrise 1973"], "Koray"),
        ("IV", "Folgen", ["Weg nach Camp David", "Zeitstrahl 1973–1982", "Fazit"], "Koray"),
    ]
    breite, abstand = 2.83, 0.3
    for i, (nr, titel, punkte, sprecher) in enumerate(teile):
        x = 0.6 + i * (breite + abstand)
        form(f, x, 1.8, breite, 4.25, fill=SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.04,
             name=f"Teil {nr}")
        textfeld(f, x + 0.3, 2.05, breite - 0.6, 0.75, nr, size=44, bold=True, color=ROST, name=f"Teil {nr} Nummer")
        textfeld(f, x + 0.3, 2.9, breite - 0.6, 0.45, titel, size=22, bold=True, color=NAVY, name=f"Teil {nr} Titel")
        textfeld(f, x + 0.3, 3.5, breite - 0.6, 2.2, punkte, size=16, nach=8, aufzaehlung=True,
                 name=f"Teil {nr} Inhalte")
        textfeld(f, x + 0.3, 5.5, breite - 0.6, 0.3, [[("Vortrag: ", {"color": GRAU}), (sprecher, {"bold": True})]],
                 size=13, color=NAVY, name=f"Teil {nr} Sprecher")
    fusszeile(f, 2)
    notizen(f, """
Sprecher: Koray (ca. 1 Minute)

Unser Vortrag hat vier Teile.

Erijon beginnt mit dem Hintergrund: Was war seit dem Sechstagekrieg 1967 passiert, und wer waren die wichtigsten Akteure mit welchen Zielen? Danach erklärt er den Kriegsverlauf – vom Überraschungsangriff am 6. Oktober bis zum Waffenstillstand Ende Oktober.

Ich übernehme den dritten Teil, die Weltpolitik: Welche Rolle spielten die USA und die Sowjetunion, und wie kam es zur Ölkrise?

Im vierten Teil geht es um die Folgen des Krieges bis zur Rückgabe des Sinai 1982. Wir fassen alles in einem Zeitstrahl zusammen und ziehen am Ende ein Fazit, warum dieser Krieg bis heute wichtig ist.

Wenn ihr Fragen habt, stellt sie gerne am Ende.
""")
    return f


def folie_vorgeschichte(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "I · Hintergrund", "Vorgeschichte: Vom Sechstagekrieg zum Stillstand")
    textfeld(f, 0.6, 1.8, 7.15, 4.9, [
        "**1967 – Sechstagekrieg:** Israel erobert Sinai, Gazastreifen, Westjordanland und Golanhöhen",
        "**Khartum (Sept. 1967):** „Drei Nein“ – kein Frieden, keine Anerkennung, keine Verhandlungen",
        "**UN-Resolution 242 (Nov. 1967):** Rückzug aus besetzten Gebieten gegen Frieden",
        "**Zermürbungskrieg 1969–1970** am Suezkanal, Waffenstillstand im August 1970",
        "**Diplomatie scheitert:** „weder Krieg noch Frieden“ – Sadat plant ab 1972 den Angriff",
    ], size=18, nach=16, aufzaehlung=True, fett_farbe=NAVY, name="Stichpunkte")
    uebersichtskarte(f, 8.38, 1.62, 4.35)
    fusszeile(f, 3)
    notizen(f, """
Sprecher: Erijon (ca. 2 Minuten)

Um den Krieg von 1973 zu verstehen, müssen wir ins Jahr 1967 zurückgehen. Im Sechstagekrieg vom 5. bis 10. Juni 1967 besiegte Israel Ägypten, Jordanien und Syrien und besetzte große Gebiete: die Sinai-Halbinsel und den Gazastreifen, das Westjordanland mit Ost-Jerusalem und die Golanhöhen. Auf der Karte sind diese Gebiete rötlich markiert. Seitdem verlief die Front zwischen Israel und Ägypten direkt am Suezkanal – der Kanal war gesperrt.

Die arabischen Staaten antworteten im September 1967 auf ihrem Gipfel in Khartum mit den sogenannten „drei Nein“: kein Frieden mit Israel, keine Anerkennung Israels, keine Verhandlungen. Im November 1967 verabschiedete der UN-Sicherheitsrat die Resolution 242. Sie verlangt den Rückzug Israels aus besetzten Gebieten und im Gegenzug das Recht aller Staaten der Region, in sicheren Grenzen zu leben – man spricht vom Prinzip „Land gegen Frieden“.

Von 1969 bis 1970 führte Ägypten am Suezkanal den sogenannten Zermürbungs- oder Abnutzungskrieg mit Artillerieduellen und Luftangriffen. Er endete im August 1970 mit einem Waffenstillstand, den die USA mit dem Rogers-Plan vermittelt hatten.

Danach herrschte ein Zustand, den man „weder Krieg noch Frieden“ nannte. Diplomatische Versuche – auch ein Angebot Sadats von 1971 für ein Teilabkommen am Kanal – führten zu nichts. 1972 wies Sadat die sowjetischen Militärberater aus und bereitete gemeinsam mit Syrien einen neuen Krieg vor.
""")
    return f


def folie_akteure(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "I · Hintergrund", "Akteure und Kriegsziele")
    panels = [
        (0.6, [("sadat", "ÄGYPTEN", "Anwar as-Sadat", "Präsident seit 1970",
                "**Ziel:** begrenzter Krieg für Verhandlungen über den Sinai"),
               ("assad", "SYRIEN", "Hafis al-Assad", "Präsident seit 1971",
                "**Ziel:** die Golanhöhen militärisch zurückerobern")]),
        (6.83, [("meir", "ISRAEL", "Golda Meir", "Ministerpräsidentin 1969–1974",
                 "**Ziel:** besetzte Gebiete als Sicherheitspuffer halten"),
                ("dajan", "ISRAEL", "Mosche Dajan", "Verteidigungsminister 1967–1974",
                 "**Ziel:** Abschreckung durch militärische Überlegenheit")]),
    ]
    for px, personen in panels:
        form(f, px, 1.6, 5.9, 3.37, fill=SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.04,
             name="Panel")
        for j, (motiv, land, name, rolle, ziel) in enumerate(personen):
            bx = px + j * 2.95
            mx = bx + 1.475
            textfeld(f, bx + 0.15, 1.72, 2.65, 0.24, land, size=12, bold=True, color=ROST, spc=100,
                     align=PP_ALIGN.CENTER, name=f"{name} Land")
            foto(f, motiv, mx - 0.55, 2.0, 1.1, 1.1, name, rund=True)
            textfeld(f, bx + 0.15, 3.17, 2.65, 0.3, name, size=16, bold=True, color=NAVY, align=PP_ALIGN.CENTER,
                     name=f"{name} Name")
            textfeld(f, bx + 0.15, 3.45, 2.65, 0.25, rolle, size=12, color=GRAU, align=PP_ALIGN.CENTER,
                     name=f"{name} Rolle")
            textfeld(f, bx + 0.15, 3.76, 2.65, 0.62, ziel, size=14, align=PP_ALIGN.CENTER, fett_farbe=NAVY,
                     name=f"{name} Ziel")
            bildnachweis(f, motiv, bx + 0.15, 4.45, 2.65, align=PP_ALIGN.CENTER, h=0.32)
    for px, macht, text_ in ((0.6, "UdSSR (Breschnew):", " liefert Waffen an Ägypten und Syrien"),
                             (6.83, "USA (Nixon, Kissinger):", " unterstützen Israel, wollen aber Einfluss in der arabischen Welt")):
        form(f, px, 5.1, 5.9, 0.62, fill=WEISS, line=SAND_RAND, line_w=1.0, typ=MSO_SHAPE.ROUNDED_RECTANGLE,
             radius=0.08, name=f"Supermacht {macht}")
        textfeld(f, px + 0.25, 5.1, 5.45, 0.62, [[(macht, {"bold": True, "color": NAVY}), (text_, {})]],
                 size=14, anker=MSO_ANCHOR.MIDDLE, name=f"Supermacht Text {macht}")
    form(f, 0.6, 5.88, 12.13, 0.84, fill=NAVY, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.08, name="Warum")
    textfeld(f, 0.9, 5.88, 3.6, 0.84, "Warum griffen Ägypten und Syrien an?", size=16, bold=True, color=SAND,
             anker=MSO_ANCHOR.MIDDLE, name="Warum Frage")
    textfeld(f, 4.65, 5.88, 7.85, 0.84,
             "Demütigung von 1967 tilgen  ·  Stillstand „weder Krieg noch Frieden“ beenden  ·  "
             "USA und UdSSR zum Handeln zwingen", size=15, color=WEISS, anker=MSO_ANCHOR.MIDDLE,
             name="Warum Antwort")
    fusszeile(f, 4)
    notizen(f, """
Sprecher: Erijon (ca. 2 Minuten)

Auf der einen Seite stehen Ägypten und Syrien. Anwar as-Sadat wurde 1970 nach dem Tod Nassers Präsident Ägyptens. Sein Ziel war kein vollständiger Sieg über Israel – dazu war die ägyptische Armee nicht stark genug. Er wollte einen begrenzten Krieg: den Stillstand aufbrechen, die Ehre der Armee nach der Niederlage von 1967 wiederherstellen und so Verhandlungen über die Rückgabe des Sinai erzwingen.

Hafis al-Assad, seit 1971 Präsident Syriens, verfolgte ein anderes Ziel: Er wollte die Golanhöhen militärisch zurückerobern.

Auf israelischer Seite regierte Ministerpräsidentin Golda Meir, Verteidigungsminister war Mosche Dajan, der als Held des Sechstagekriegs galt. Die israelische Führung fühlte sich durch die besetzten Gebiete sicher, weil sie als Puffer dienten, und setzte auf Abschreckung durch militärische Überlegenheit. Einen arabischen Angriff hielt man für unwahrscheinlich.

Im Hintergrund standen die Supermächte des Kalten Krieges: Die Sowjetunion unter Breschnew lieferte Waffen an Ägypten und Syrien, die USA unter Präsident Nixon und seinem Sicherheitsberater und Außenminister Henry Kissinger unterstützten Israel. Beide wollten ihren Einfluss sichern, aber keinen direkten Zusammenstoß.

Warum griffen Ägypten und Syrien also an? Erstens wegen der Demütigung von 1967. Zweitens, weil die Diplomatie festgefahren war – „weder Krieg noch Frieden“. Und drittens, weil Sadat die Supermächte, vor allem die USA, zwingen wollte, sich ernsthaft um eine Lösung zu kümmern.
""")
    return f


def folie_angriff(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "II · Kriegsverlauf", "Überraschungsangriff am 6. Oktober 1973")
    textfeld(f, 0.6, 1.66, 4.1, 2.75, [
        "**Jom Kippur:** Angriff gegen 14 Uhr am höchsten jüdischen Feiertag",
        "**Fehleinschätzung:** Israels Geheimdienst hält einen Angriff für unwahrscheinlich",
        "**Sinai:** Ägypten überquert den Suezkanal und überrennt die Bar-Lev-Linie",
        "**Golan:** rund 1.400 syrische gegen etwa 180 israelische Panzer",
    ], size=15, nach=9, aufzaehlung=True, fett_farbe=NAVY, name="!!stichpunkte")
    foto(f, "suezkanal", 0.6, 4.5, 4.1, 2.05, "Ägyptische Truppen am Suezkanal 1973")
    bildnachweis(f, "suezkanal", 0.6, 6.58, 4.1)
    frontkarten(f, "angriff")
    fusszeile(f, 5)
    notizen(f, """
Sprecher: Erijon (ca. 2 Minuten)

Am 6. Oktober 1973 gegen 14 Uhr begann der Angriff – an Jom Kippur, dem Versöhnungstag. An diesem Tag ruht in Israel das öffentliche Leben fast vollständig, viele Soldaten waren zu Hause bei ihren Familien. Gleichzeitig war Ramadan; in der arabischen Welt spricht man deshalb vom Oktober- oder Ramadan-Krieg.

Der israelische Militärgeheimdienst hatte durchaus Hinweise auf einen Angriff. Er hielt aber an der sogenannten „Konzeption“ fest: Ägypten werde nicht angreifen, solange es Israel in der Luft unterlegen sei, und Syrien nicht ohne Ägypten. Erst in den frühen Morgenstunden des 6. Oktober war klar, dass der Krieg kommt. Golda Meir entschied sich gegen einen Präventivschlag – auch, damit Israel international nicht als Angreifer dasteht.

Auf der Karte links seht ihr die Sinai-Front: Ägyptische Truppen überquerten auf breiter Front den Suezkanal. Mit Wasserwerfern spülten sie Breschen in die hohen Sandwälle der Bar-Lev-Linie, der israelischen Befestigungslinie am Ostufer. Moderne sowjetische Flugabwehr- und Panzerabwehrraketen fügten Israel schwere Verluste zu.

Rechts seht ihr die Golan-Front: Syrien griff mit rund 1.400 Panzern an, Israel hatte dort zu Beginn nur etwa 180. In den ersten beiden Tagen stießen die Syrer im Süden des Golan bis kurz vor den Abhang zum See Genezareth vor. Für Israel waren das die gefährlichsten Tage seit seiner Gründung.
""")
    return f


def folie_wende(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "II · Kriegsverlauf", "Wendepunkt und Kriegsende")
    textfeld(f, 0.6, 1.66, 4.1, 2.75, [
        "**Golan:** Syrer bis 10.10. zurückgedrängt, Vorstoß bis ca. 40 km vor Damaskus",
        "**Sinai:** In der Nacht zum 16.10. überqueren Israelis den Suezkanal",
        "**Einkesselung:** Bis 24.10. ist die 3. ägyptische Armee eingeschlossen",
        "**Kriegsende:** UN-Resolution 338 (22.10.), Kämpfe enden am 25.10.",
    ], size=15, nach=9, aufzaehlung=True, fett_farbe=NAVY, name="!!stichpunkte")
    foto(f, "golan_panzer", 0.6, 4.5, 4.1, 2.05, "Israelische Panzer auf den Golanhöhen 1973")
    bildnachweis(f, "golan_panzer", 0.6, 6.58, 4.1)
    frontkarten(f, "wende")
    fusszeile(f, 6)
    notizen(f, """
Sprecher: Erijon (ca. 2 Minuten)

Nach dem Schock der ersten Tage wendete sich das Blatt, weil Israel seine Reservisten mobilisiert hatte.

Auf dem Golan wurden die Syrer bis zum 10. Oktober auf die alte Waffenstillstandslinie von 1967 zurückgedrängt. Danach stießen israelische Truppen auf syrisches Gebiet vor – bis etwa 40 Kilometer vor Damaskus. Das seht ihr rechts an den blauen Pfeilen.

Im Sinai scheiterte am 14. Oktober eine große ägyptische Panzeroffensive. In der Nacht vom 15. auf den 16. Oktober gelang israelischen Truppen unter General Ariel Sharon die Überquerung des Suezkanals – genau an der Nahtstelle zwischen der 2. und der 3. ägyptischen Armee bei Deversoir am Großen Bittersee. Die Israelis drehten nach Süden ein und schlossen bis zum 24. Oktober die 3. ägyptische Armee am Ostufer des Kanals ein.

Am 22. Oktober verabschiedete der UN-Sicherheitsrat die Resolution 338. Sie ging auf einen gemeinsamen Vorschlag der USA und der Sowjetunion zurück und forderte eine sofortige Waffenruhe, die Umsetzung der Resolution 242 und Friedensverhandlungen. Die Waffenruhe wurde zunächst gebrochen, erst am 25. Oktober endeten die Kämpfe.

Militärisch stand Israel am Ende besser da, aber zu einem hohen Preis: rund 2.650 israelische Soldaten fielen. Die Verluste der arabischen Seite waren deutlich höher; die Schätzungen schwanken stark, etwa zwischen 8.000 und über 15.000 Toten.

Damit übergebe ich an Koray.
""")
    return f


def folie_supermaechte(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "III · Weltpolitik", "Rolle der Supermächte")
    foto(f, "nickel_grass", 0.6, 1.7, 5.6, 3.25, "US-Transportflugzeug der Operation Nickel Grass in Israel")
    bildnachweis(f, "nickel_grass", 0.6, 4.99, 5.6)
    textfeld(f, 6.65, 1.68, 6.08, 0.34, "UdSSR", size=18, bold=True, color=ROST, name="UdSSR")
    textfeld(f, 6.65, 2.04, 6.08, 0.6, "Luft- und Seebrücke für Ägypten und Syrien ab dem 10. Oktober",
             size=15, name="UdSSR Text")
    textfeld(f, 6.65, 2.85, 6.08, 0.34, "USA · Operation „Nickel Grass“", size=18, bold=True, color=NAVY,
             name="USA")
    textfeld(f, 6.65, 3.21, 6.08, 0.3, "Luftbrücke nach Israel vom 14. Oktober bis 14. November 1973",
             size=15, name="USA Text")
    for x, zahl, beschriftung in ((6.65, "567", "Transportflüge (C-5 und C-141)"),
                                  (9.55, "22.325 t", "Panzer, Munition und Ausrüstung")):
        textfeld(f, x, 3.62, 2.9, 0.75, zahl, size=44, bold=True, color=NAVY, name=f"Kennzahl {zahl}")
        textfeld(f, x, 4.36, 2.9, 0.3, beschriftung, size=13, color=GRAU, name=f"Kennzahl Text {zahl}")

    textfeld(f, 0.6, 5.42, 5.6, 0.3, "Alarmstufe der US-Streitkräfte (DEFCON)", size=13, bold=True, color=NAVY,
             name="DEFCON Titel")
    for i, stufe in enumerate((5, 4, 3, 2, 1)):
        x = 0.6 + i * 1.07
        aktiv = stufe == 3
        box = form(f, x, 5.76, 0.95, 0.6, fill=ROST if aktiv else SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE,
                   radius=0.1, name=f"DEFCON {stufe}")
        rahmen(box.text_frame, MSO_ANCHOR.MIDDLE)
        fuellen(box.text_frame, str(stufe), size=22, bold=True, color=WEISS if aktiv else NAVY, align=PP_ALIGN.CENTER)
    textfeld(f, 0.6, 6.42, 2.0, 0.22, "Normalzustand", size=10, color=GRAU, name="DEFCON 5 Text")
    textfeld(f, 4.38, 6.42, 1.8, 0.22, "Krieg", size=10, color=GRAU, align=PP_ALIGN.RIGHT, name="DEFCON 1 Text")
    form(f, 6.65, 5.42, 6.08, 1.22, fill=SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.06,
         name="DEFCON Erklärung Hintergrund")
    textfeld(f, 6.9, 5.42, 5.6, 1.22,
             "**24./25. Oktober:** Breschnew droht, notfalls allein Truppen nach Ägypten zu schicken – "
             "die USA erhöhen ihre Alarmstufe auf **DEFCON 3**",
             size=15, fett_farbe=ROST, anker=MSO_ANCHOR.MIDDLE, name="DEFCON Erklärung")
    fusszeile(f, 7)
    notizen(f, """
Sprecher: Koray (ca. 2 Minuten)

Danke, Erijon. Der Jom-Kippur-Krieg war auch ein Konflikt im Kalten Krieg, denn hinter beiden Seiten standen Supermächte. Beide Seiten verbrauchten in kurzer Zeit riesige Mengen an Waffen und Munition.

Die Sowjetunion versorgte Ägypten und Syrien ab dem 10. Oktober über eine Luftbrücke und mit Schiffen. Israel geriet in den ersten Kriegstagen in große Materialnot. Daraufhin starteten die USA am 14. Oktober die Operation „Nickel Grass“: Bis zum 14. November flogen amerikanische Transportflugzeuge vom Typ C-5 und C-141 in 567 Einsätzen rund 22.300 Tonnen Panzer, Munition und Ausrüstung nach Israel. Das Foto zeigt eines dieser Flugzeuge.

Besonders gefährlich wurde es kurz vor Kriegsende. Als die 3. ägyptische Armee eingeschlossen war, schrieb der sowjetische Parteichef Breschnew am 24. Oktober an Präsident Nixon: Wenn die USA nicht gemeinsam mit der Sowjetunion eingriffen, werde die Sowjetunion notfalls allein Truppen schicken. Die US-Regierung versetzte daraufhin in der Nacht zum 25. Oktober ihre Streitkräfte weltweit – einschließlich der Atomstreitkräfte – in die Alarmstufe DEFCON 3. Zur Einordnung: DEFCON 5 ist der Normalzustand, DEFCON 1 bedeutet Krieg.

Die Krise entspannte sich schnell, als der UN-Sicherheitsrat am 25. Oktober eine UN-Friedenstruppe beschloss. Sie zeigt aber, wie schnell ein regionaler Krieg zu einer globalen Gefahr werden konnte.
""")
    return f


def folie_oelkrise(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "III · Weltpolitik", "Ölkrise 1973: Öl als Waffe")
    textfeld(f, 0.6, 1.68, 5.75, 2.2, [
        "**17. Oktober:** Die arabischen Ölstaaten (OAPEC) kürzen ihre Förderung",
        "**Embargo** gegen Israels Unterstützer, vor allem USA und Niederlande",
        "**Folge:** Rohöl kostet Anfang 1974 fast viermal so viel wie vor dem Krieg",
    ], size=16, nach=10, aufzaehlung=True, fett_farbe=NAVY, name="Stichpunkte")
    textfeld(f, 0.6, 4.02, 5.75, 0.3, "Richtpreis für Rohöl (Arabian Light), US-$ je Barrel", size=13, bold=True,
             color=NAVY, name="Diagrammtitel")
    daten = CategoryChartData()
    daten.categories = ["1. Okt. 1973", "16. Okt. 1973", "1. Jan. 1974"]
    daten.add_series("US-$ je Barrel", (3.01, 5.12, 11.65))
    rahmen_ = f.shapes.add_chart(XL_CHART_TYPE.COLUMN_CLUSTERED, E(0.6), E(4.32), E(5.75), E(2.38), daten)
    rahmen_.name = "Diagramm Ölpreis"
    chart = rahmen_.chart
    chart.has_legend = False
    chart.has_title = False
    chart.font.name = FONT
    chart.font.size = Pt(12)
    chart.font.color.rgb = rgb(GRAU)
    plot = chart.plots[0]
    plot.gap_width = 70
    plot.has_data_labels = True
    dl = plot.data_labels
    dl.number_format = '0.00" $"'
    dl.number_format_is_linked = False
    dl.position = XL_LABEL_POSITION.OUTSIDE_END
    dl.font.size = Pt(14)
    dl.font.bold = True
    dl.font.color.rgb = rgb(NAVY)
    dl.font.name = FONT
    for i, farbe in enumerate((SAND, SAND, ROST)):
        punkt = plot.series[0].points[i]
        punkt.format.fill.solid()
        punkt.format.fill.fore_color.rgb = rgb(farbe)
    va = chart.value_axis
    va.minimum_scale, va.maximum_scale = 0, 14
    va.has_major_gridlines = False
    va.visible = False
    ca = chart.category_axis
    ca.format.line.color.rgb = rgb(KARTENRAND)
    ca.tick_labels.font.size = Pt(12)
    ca.tick_labels.font.color.rgb = rgb(GRAU)
    ca.tick_labels.font.name = FONT

    foto(f, "autofrei", 6.75, 1.7, 5.98, 3.3, "Autofreier Sonntag in der Bundesrepublik 1973")
    bildnachweis(f, "autofrei", 6.75, 5.04, 5.98)
    form(f, 6.75, 5.38, 5.98, 1.34, fill=SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.06, name="BRD Karte")
    textfeld(f, 7.0, 5.48, 5.5, 0.3, "Folgen in der Bundesrepublik", size=15, bold=True, color=NAVY, name="BRD Titel")
    textfeld(f, 7.0, 5.82, 5.5, 0.85, [
        "Energiesicherungsgesetz vom 9. November 1973",
        "Vier autofreie Sonntage (25.11. bis 16.12.1973)",
        "Tempolimit: 100 km/h Autobahn, 80 km/h Landstraße",
    ], size=14, aufzaehlung=True, name="BRD Stichpunkte")
    fusszeile(f, 8)
    notizen(f, """
Sprecher: Koray (ca. 2 Minuten)

Der Krieg hatte auch eine wirtschaftliche Front: das Öl. Am 17. Oktober 1973 beschlossen die arabischen Ölförderländer, die in der OAPEC zusammengeschlossen sind, ihre Förderung Monat für Monat zu kürzen. Gegen Staaten, die Israel unterstützten – vor allem die USA und die Niederlande – verhängten sie ein Ölembargo. Öl wurde damit zur politischen Waffe.

Das Diagramm zeigt die Folgen: Der Richtpreis für saudisches Rohöl, die Sorte „Arabian Light“, lag Anfang Oktober 1973 bei etwa 3 US-Dollar je Barrel. Am 16. Oktober stieg er auf etwa 5,12 Dollar und am 1. Januar 1974 auf 11,65 Dollar – fast eine Vervierfachung. Ein Barrel sind übrigens knapp 159 Liter.

Auch die Bundesrepublik war stark von importiertem Öl abhängig. Die Regierung von Willy Brandt ließ deshalb im November 1973 das Energiesicherungsgesetz beschließen. Es gab vier autofreie Sonntage – am 25. November und am 2., 9. und 16. Dezember 1973 – und ein befristetes Tempolimit von 100 km/h auf Autobahnen und 80 km/h auf Landstraßen. Das Foto zeigt einen solchen Sonntag.

Viel Öl sparten die Fahrverbote nicht, aber sie machten die Krise für alle sichtbar. Langfristig hatte die Ölkrise ernste Folgen: Die Wirtschaft wuchs langsamer, die Arbeitslosigkeit stieg, und noch im November 1973 beschloss die Bundesregierung den Anwerbestopp für ausländische Arbeitskräfte.
""")
    return f


def folie_folgen(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "IV · Folgen", "Folgen: Der Weg nach Camp David")
    foto(f, "camp_david", 0.6, 1.7, 5.6, 3.73, "Sadat, Carter und Begin in Camp David 1978")
    bildnachweis(f, "camp_david", 0.6, 5.47, 5.6)
    form(f, 0.6, 5.85, 5.6, 0.85, fill=SAND_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.08, name="Nobelpreis")
    textfeld(f, 0.85, 5.85, 1.2, 0.85, "1978", size=28, bold=True, color=ROST, anker=MSO_ANCHOR.MIDDLE,
             name="Nobelpreis Jahr")
    textfeld(f, 2.1, 5.85, 3.95, 0.85, "Friedensnobelpreis für Sadat und Begin", size=16, color=NAVY,
             anker=MSO_ANCHOR.MIDDLE, name="Nobelpreis Text")
    textfeld(f, 6.65, 1.72, 6.08, 5.0, [
        "**April 1974:** Nach dem Bericht der Agranat-Kommission tritt Golda Meir zurück",
        "**1974/75:** Kissingers Pendeldiplomatie – Truppenentflechtung im Sinai und auf dem Golan",
        "**November 1977:** Sadat besucht als erster arabischer Staatschef Israel",
        "**September 1978:** Camp David – Sadat und Begin einigen sich unter Vermittlung Carters",
        "**1979 bis 1982:** Friedensvertrag, Israel gibt den Sinai vollständig zurück",
    ], size=17, nach=14, aufzaehlung=True, fett_farbe=NAVY, name="Stichpunkte")
    fusszeile(f, 9)
    notizen(f, """
Sprecher: Koray (ca. 2 Minuten)

Politisch hatte der Krieg weitreichende Folgen.

In Israel untersuchte die Agranat-Kommission, warum man so schlecht vorbereitet war. Sie gab vor allem der Armeeführung und dem Geheimdienst die Schuld, doch der öffentliche Druck auf die Regierung wurde so groß, dass Golda Meir im April 1974 zurücktrat. Ihr Nachfolger wurde Jitzchak Rabin.

Der amerikanische Außenminister Henry Kissinger flog in seiner sogenannten Pendeldiplomatie immer wieder zwischen Kairo, Jerusalem und Damaskus hin und her. Er vermittelte Abkommen zur Truppenentflechtung: im Januar 1974 und im September 1975 für den Sinai und im Mai 1974 für die Golanhöhen. Dort überwacht bis heute eine UN-Truppe die Pufferzone.

Sadat ging noch einen großen Schritt weiter: Im November 1977 reiste er als erster arabischer Staatschef nach Israel und sprach vor dem israelischen Parlament, der Knesset. Im September 1978 handelten Sadat und der israelische Ministerpräsident Menachem Begin unter Vermittlung von US-Präsident Jimmy Carter in Camp David einen Rahmen für den Frieden aus – das Foto zeigt die drei. Sadat und Begin erhielten dafür 1978 den Friedensnobelpreis.

Am 26. März 1979 unterzeichneten beide in Washington den Friedensvertrag. Ägypten erkannte Israel als erster arabischer Staat an, Israel gab den Sinai schrittweise bis zum 25. April 1982 zurück. In der arabischen Welt wurde Sadat dafür scharf kritisiert; Ägyptens Mitgliedschaft in der Arabischen Liga wurde ausgesetzt.
""")
    return f


def folie_zeitstrahl(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "IV · Folgen", "Zeitstrahl: Oktober 1973 bis 1982")
    ereignisse = [
        ("6.10.1973", "Ägypten und Syrien greifen an", ROST),
        ("16.10.1973", "Israel überquert den Suezkanal", ROST),
        ("17.10.1973", "OAPEC kürzt Ölförderung, Embargo", OCKER),
        ("22.10.1973", "UN-Resolution 338 fordert Waffenruhe", NAVY),
        ("25.10.1973", "Kämpfe enden – nach DEFCON-3-Alarm", ROST),
        ("25.11.1973", "Erster autofreier Sonntag in der BRD", OCKER),
        ("18.1.1974", "Sinai-Abkommen dank Kissinger", NAVY),
        ("11.4.1974", "Golda Meir tritt zurück", NAVY),
        ("20.11.1977", "Sadat spricht in der Knesset", NAVY),
        ("17.9.1978", "Camp-David-Abkommen", NAVY),
        ("26.3.1979", "Friedensvertrag Ägypten–Israel", NAVY),
        ("6.10.1981", "Sadat wird ermordet", ROST),
        ("25.4.1982", "Sinai vollständig an Ägypten zurück", NAVY),
    ]
    x0, x1, achse = 1.45, 11.88, 4.05
    schritt = (x1 - x0) / (len(ereignisse) - 1)
    grenze_okt = x0 + 4.5 * schritt
    form(f, 0.6, 1.72, grenze_okt - 0.6, 4.68, fill=SAND_HELL, name="Oktober 1973 Hintergrund")
    textfeld(f, 0.8, 1.84, 3.0, 0.28, "OKTOBER 1973", size=12, bold=True, color=ROST, spc=120, name="Oktober 1973")
    textfeld(f, grenze_okt + 0.2, 1.84, 3.0, 0.28, "1973 BIS 1982", size=12, bold=True, color=GRAU, spc=120,
             name="1973 bis 1982")
    linie(f, 0.6, achse, 12.73, achse, NAVY, 2.25, name="Zeitachse")
    for i, (datum, text_, farbe) in enumerate(ereignisse):
        x = x0 + i * schritt
        oben = i % 2 == 0
        if oben:
            linie(f, x, 3.56, x, achse - 0.12, farbe, 1.0, name=f"Ereignis {i} Linie")
            textfeld(f, x - 0.82, 2.35, 1.64, 1.15, [[(datum, {"bold": True, "color": farbe, "size": 14})],
                                                     text_], size=13, align=PP_ALIGN.CENTER,
                     anker=MSO_ANCHOR.BOTTOM, name=f"Ereignis {i}")
        else:
            linie(f, x, achse + 0.12, x, 4.54, farbe, 1.0, name=f"Ereignis {i} Linie")
            textfeld(f, x - 0.82, 4.6, 1.64, 1.15, [[(datum, {"bold": True, "color": farbe, "size": 14})],
                                                    text_], size=13, align=PP_ALIGN.CENTER,
                     name=f"Ereignis {i}")
        form(f, x - 0.12, achse - 0.12, 0.24, 0.24, fill=farbe, line=WEISS, line_w=1.5, typ=MSO_SHAPE.OVAL,
             name=f"Ereignis {i} Punkt")
    for i, (farbe, name) in enumerate(((ROST, "Krieg"), (OCKER, "Öl und Wirtschaft"), (NAVY, "Diplomatie und Politik"))):
        x = 0.6 + i * 2.6
        form(f, x, 6.62, 0.16, 0.16, fill=farbe, typ=MSO_SHAPE.OVAL, name=f"Legende {name}")
        textfeld(f, x + 0.26, 6.56, 2.3, 0.26, name, size=12, color=TEXT, name=f"Legende Text {name}")
    fusszeile(f, 10)
    notizen(f, """
Sprecher: Koray (ca. 1,5 Minuten)

Hier seht ihr die wichtigsten Ereignisse noch einmal im Überblick. Die Farben zeigen, worum es jeweils geht: Rot steht für Krieg und Gewalt, Ocker für Öl und Wirtschaft, Dunkelblau für Diplomatie und Politik.

Links, hell hinterlegt, der Oktober 1973: der Angriff am 6. Oktober, die israelische Kanalüberquerung am 16., der Beschluss der Ölstaaten am 17., die UN-Resolution 338 am 22. und das Ende der Kämpfe am 25. Oktober – kurz nachdem die USA ihre Streitkräfte in Alarmstufe DEFCON 3 versetzt hatten.

Rechts die Jahre danach: der erste autofreie Sonntag in der Bundesrepublik im November 1973, Kissingers erstes Entflechtungsabkommen im Januar 1974, Golda Meirs Rücktritt im April 1974, Sadats Rede in der Knesset 1977, Camp David 1978 und der Friedensvertrag 1979.

Am 6. Oktober 1981 – genau acht Jahre nach Kriegsbeginn – wurde Sadat bei einer Militärparade zum Jahrestag des Krieges von Islamisten ermordet. Am 25. April 1982 schließlich gab Israel die letzten Teile des Sinai an Ägypten zurück.

Ihr seht: Innerhalb von neun Jahren wurde aus einem Krieg ein Friedensprozess – zumindest zwischen Israel und Ägypten.
""")
    return f


def folie_fazit(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    f.background.fill.solid()
    f.background.fill.fore_color.rgb = rgb(NAVY)
    kopf(f, "Fazit", "Bedeutung bis heute", dunkel=True)
    kacheln = [
        ("Israel", "Der Mythos der Unbesiegbarkeit zerbricht. Bis heute ein Lehrstück für Geheimdienstversagen – "
                   "Vergleiche gab es nach dem 7. Oktober 2023."),
        ("Ägypten", "Militärisch kein Sieg, politisch ein Erfolg: Der Sinai kam zurück, der Frieden mit Israel "
                    "hält seit 1979."),
        ("Energie", "Öl als Waffe: Die Ölkrise führt zu Energiesparen, zur Internationalen Energieagentur (1974) "
                    "und zu Ölreserven."),
        ("Nahostkonflikt", "Vieles bleibt ungelöst: Die Golanhöhen sind bis heute umstritten, die "
                           "Palästinenserfrage ist offen."),
    ]
    for i, (titel, text_) in enumerate(kacheln):
        x = 0.6 + (i % 2) * 6.23
        y = 1.75 + (i // 2) * 2.08
        form(f, x, y, 5.9, 1.86, fill=NAVY_HELL, typ=MSO_SHAPE.ROUNDED_RECTANGLE, radius=0.05, name=f"Fazit {titel}")
        textfeld(f, x + 0.35, y + 0.25, 5.2, 0.35, titel, size=19, bold=True, color=SAND, name=f"Fazit {titel} Titel")
        textfeld(f, x + 0.35, y + 0.72, 5.2, 1.0, text_, size=15, color=WEISS, zeilen=1.05,
                 name=f"Fazit {titel} Text")
    textfeld(f, 0.6, 6.1, 12.13, 0.5, [[("Diskussionsfrage: ", {"bold": True, "color": SAND, "italic": False}),
                                         ("War der Jom-Kippur-Krieg für Ägypten eine Niederlage oder ein Sieg?", {})]],
             size=19, italic=True, color=WEISS, anker=MSO_ANCHOR.MIDDLE, name="Diskussionsfrage")
    fusszeile(f, 11, dunkel=True)
    notizen(f, """
Sprecher: Erijon (erster Teil) und Koray (zweiter Teil), zusammen ca. 2 Minuten

Erijon:
Was bleibt vom Jom-Kippur-Krieg? Für Israel war er ein Schock: Der Glaube an die eigene Unbesiegbarkeit nach 1967 zerbrach. Bis heute gilt der Krieg als Beispiel dafür, wie gefährlich es ist, wenn ein Geheimdienst an einer falschen Annahme festhält. Nach dem Überfall der Hamas am 7. Oktober 2023, also fast genau 50 Jahre später, wurde in Israel immer wieder an 1973 erinnert.

Für Ägypten war der Krieg militärisch kein Sieg – die 3. Armee war am Ende eingeschlossen. Politisch war er aber ein Erfolg: Ägypten bekam den Sinai zurück, und der Frieden mit Israel hält seit 1979. Der 6. Oktober wird in Ägypten bis heute als Tag der Streitkräfte gefeiert.

Koray:
Weltweit zeigte die Ölkrise, wie abhängig die Industriestaaten vom Öl sind. 1974 wurde die Internationale Energieagentur gegründet, viele Staaten legten strategische Ölreserven an. Fragen der Energiesicherheit sind bis heute aktuell.

Vieles bleibt aber ungelöst: Die Golanhöhen werden bis heute von Israel kontrolliert; Israel hat sie 1981 annektiert, international wird das überwiegend nicht anerkannt. Und die Palästinenserfrage, die in Camp David nur am Rande vorkam, ist weiterhin offen.

Zum Schluss eine Frage an euch, über die wir gerne diskutieren möchten: War der Jom-Kippur-Krieg für Ägypten eine Niederlage oder ein Sieg?
""")
    return f


TEXTQUELLEN = [
    ("Wikipedia", "Jom-Kippur-Krieg", "https://de.wikipedia.org/wiki/Jom-Kippur-Krieg"),
    ("Wikipedia", "Sechstagekrieg", "https://de.wikipedia.org/wiki/Sechstagekrieg"),
    ("Wikipedia", "Abnutzungskrieg (Zermürbungskrieg)", "https://de.wikipedia.org/wiki/Zermürbungskrieg"),
    ("Wikipedia", "Anwar as-Sadat", "https://de.wikipedia.org/wiki/Anwar_as-Sadat"),
    ("Wikipedia", "Camp-David-Abkommen", "https://de.wikipedia.org/wiki/Camp-David-Abkommen"),
    ("Wikipedia", "Ölpreiskrise", "https://de.wikipedia.org/wiki/Ölpreiskrise"),
    ("Wikipedia", "Autofreier Tag", "https://de.wikipedia.org/wiki/Autofreier_Tag"),
    ("Wikipedia (engl.)", "Operation Nickel Grass", "https://en.wikipedia.org/wiki/Operation_Nickel_Grass"),
    ("Wikipedia (engl.)", "Agranat Commission", "https://en.wikipedia.org/wiki/Agranat_Commission"),
    ("Wikipedia (engl.)", "Posted oil price", "https://en.wikipedia.org/wiki/Posted_oil_price"),
    ("Bundeszentrale für politische Bildung", "Vor 40 Jahren: Erster autofreier Sonntag in Deutschland",
     "https://www.bpb.de/kurz-knapp/hintergrund-aktuell/172918/vor-40-jahren-erster-autofreier-sonntag-in-deutschland/"),
    ("U.S. Department of State, Office of the Historian", "Shuttle Diplomacy and the Arab-Israeli Dispute",
     "https://history.state.gov/milestones/1969-1976/shuttle-diplomacy"),
]
# kürzere Anzeige für lange Adressen (der Link selbst bleibt vollständig)
LINK_KURZ = {"https://www.bpb.de/kurz-knapp/hintergrund-aktuell/172918/vor-40-jahren-erster-autofreier-sonntag-in-deutschland/":
             "bpb.de/kurz-knapp/hintergrund-aktuell/172918"}

BILDREIHENFOLGE = [
    (4, "sadat"), (4, "assad"), (4, "meir"), (4, "dajan"), (5, "suezkanal"), (6, "golan_panzer"),
    (7, "nickel_grass"), (8, "autofrei"), (9, "camp_david"),
]


def link_anzeige(url):
    return LINK_KURZ.get(url) or urllib.parse.unquote(url.split("://", 1)[1]).rstrip("/")


def link_ziel(url):
    teile = urllib.parse.urlsplit(url)
    return urllib.parse.urlunsplit(teile._replace(path=urllib.parse.quote(teile.path)))


def folie_quellen(prs):
    f = prs.slides.add_slide(prs.slide_layouts[5])
    kopf(f, "Anhang", "Quellen")
    textfeld(f, 0.6, 1.62, 5.9, 0.32, "Textquellen", size=16, bold=True, color=NAVY, name="Textquellen Titel")
    textfeld(f, 0.6, 1.96, 5.9, 0.24, f"Alle Internetquellen abgerufen am {ABRUFDATUM}", size=10.5, italic=True,
             color=GRAU, name="Abrufdatum")
    absaetze = []
    for herkunft, titel, url in TEXTQUELLEN:
        trenner = " – " if herkunft.startswith("Wikipedia") else "\n"
        absaetze.append([(f"{herkunft}: „{titel}“", {"bold": True, "color": TEXT}), (trenner, {}),
                         (link_anzeige(url), {"color": BLAU, "link": link_ziel(url)})])
    textfeld(f, 0.6, 2.3, 5.9, 4.55, absaetze, size=10.5, nach=5, name="Textquellen")

    textfeld(f, 6.83, 1.62, 5.9, 0.32, "Bildquellen", size=16, bold=True, color=NAVY, name="Bildquellen Titel")
    textfeld(f, 6.83, 1.96, 5.9, 0.24, "Fotos von Wikimedia Commons, frei lizenziert (PD, CC BY, CC BY-SA)",
             size=10.5, italic=True, color=GRAU, name="Bildlizenzen")
    absaetze = []
    for nr, motiv in BILDREIHENFOLGE:
        n = NACHWEISE.get(motiv)
        if not n:
            continue
        link = n.get("kurzlink") or n["seite"]
        absaetze.append([(f"Folie {nr}: „{n['titel']}“", {"bold": True, "color": TEXT}),
                         (f" – {urheber_kurz(motiv)}, {n['lizenz']} – ", {}),
                         (link_anzeige(link), {"color": BLAU, "link": link})])
    if not absaetze:
        absaetze.append("Fotos noch nicht eingefügt: Wikimedia Commons war beim Erstellen der Datei nicht "
                        "erreichbar. Die Bildnachweise ergänzt das Skript bilder_laden.py automatisch.")
    absaetze.append([("Folien 1, 3, 5, 6, 8, 10: ", {"bold": True, "color": TEXT}),
                     ("Karten, Diagramm und Zeitstrahl – eigene Darstellung nach den Textquellen", {})])
    textfeld(f, 6.83, 2.3, 5.9, 4.55, absaetze, size=10, nach=5, name="Bildquellen")
    fusszeile(f, 12)
    notizen(f, """
Sprecher: Koray (ca. 30 Sekunden)

Hier findet ihr unsere Quellen. Die Texte stützen sich vor allem auf Wikipedia-Artikel. Die wichtigsten Daten und Zahlen haben wir zusätzlich mit anderen Seiten abgeglichen, zum Beispiel mit der Bundeszentrale für politische Bildung und dem Historischen Büro des US-Außenministeriums.

Alle Fotos stammen von Wikimedia Commons und sind frei lizenziert. Die Karten, das Diagramm und den Zeitstrahl haben wir selbst gestaltet.

Vielen Dank für eure Aufmerksamkeit! Wir freuen uns auf eure Fragen und auf die Diskussion.
""")
    return f


# ========================================================= Datei-Einstellungen

def theme_anpassen(prs):
    """Farbpalette und Schrift ins Theme schreiben, Effektstile (Schatten, 3D) leeren."""
    teil = prs.slide_master.part.part_related_by(RT.THEME)
    wurzel = etree.fromstring(teil.blob)
    ns = {"a": "http://schemas.openxmlformats.org/drawingml/2006/main"}
    wurzel.set("name", "Jom Kippur 1973")
    farben = {"dk1": TEXT, "lt1": WEISS, "dk2": NAVY, "lt2": SAND_HELL, "accent1": ROST, "accent2": BLAU,
              "accent3": SAND, "accent4": OCKER, "accent5": GRAU, "accent6": NAVY_HELL,
              "hlink": BLAU, "folHlink": "6B5B95"}
    schema = wurzel.find(".//a:clrScheme", ns)
    schema.set("name", "Jom Kippur 1973")
    for name, wert in farben.items():
        knoten = schema.find(f"a:{name}", ns)
        for kind in list(knoten):
            knoten.remove(kind)
        etree.SubElement(knoten, qn("a:srgbClr")).set("val", wert)
    for latin in wurzel.findall(".//a:fontScheme/*/a:latin", ns):
        latin.set("typeface", FONT)
    effekte = wurzel.find(".//a:effectStyleLst", ns)
    for stil in effekte.findall("a:effectStyle", ns):
        for kind in list(stil):
            stil.remove(kind)
        etree.SubElement(stil, qn("a:effectLst"))
    teil._blob = etree.tostring(wurzel, xml_declaration=True, encoding="UTF-8", standalone=True)


def vorlagen_auf_16_9(prs, faktor):
    """Die Standardvorlage ist 4:3; Platzhalter in Master und Layouts mitskalieren."""
    for container in [prs.slide_master, *prs.slide_layouts]:
        for ph in container.placeholders:
            xfrm = ph._element.spPr.find(qn("a:xfrm"))
            if xfrm is not None:
                ph.left = Emu(int(ph.left * faktor))
                ph.width = Emu(int(ph.width * faktor))


def uebergaenge(prs):
    for nr, folie in enumerate(prs.slides, start=1):
        sld = folie._element
        for alt in sld.findall(qn("p:transition")):
            sld.remove(alt)
        knoten = etree.fromstring(MORPH if nr == 6 else FADE)
        anker = sld.find(qn("p:clrMapOvr"))
        if anker is None:
            anker = sld.find(qn("p:cSld"))
        anker.addnext(knoten)


def main():
    prs = Presentation()
    faktor = 13.333333 / 10
    prs.slide_width, prs.slide_height = Emu(12192000), Emu(6858000)
    vorlagen_auf_16_9(prs, faktor)
    theme_anpassen(prs)
    for baue in (folie_titel, folie_gliederung, folie_vorgeschichte, folie_akteure, folie_angriff, folie_wende,
                 folie_supermaechte, folie_oelkrise, folie_folgen, folie_zeitstrahl, folie_fazit, folie_quellen):
        baue(prs)
    assert len(prs.slides) == FOLIEN_GESAMT
    uebergaenge(prs)
    kp = prs.core_properties
    kp.title = "Der Jom-Kippur-Krieg 1973"
    kp.subject = "Krieg, Ölkrise und der Weg nach Camp David – Referat Geschichte, Oberstufe"
    kp.author = "Erijon und Koray"
    kp.keywords = "Jom-Kippur-Krieg; Nahostkonflikt; Ölkrise; Camp David"
    kp.language = "de-DE"
    prs.save(AUSGABE)
    fehlend = [m for _, m in BILDREIHENFOLGE if m not in NACHWEISE]
    print(f"Gespeichert: {AUSGABE}")
    if fehlend:
        print("Platzhalter statt Foto:", ", ".join(fehlend))


if __name__ == "__main__":
    main()
