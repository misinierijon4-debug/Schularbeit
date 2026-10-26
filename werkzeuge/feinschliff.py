#!/usr/bin/env python3
"""Feinschliff am fertigen Deck (vor morph_einbauen.py ausführen).

Aufruf:
  python3 werkzeuge/feinschliff.py <eingabe.pptx> <ausgabe.pptx>

  * Folie 1: Beschriftung „Sinai-Front“ von der Küstenlinie abgerückt.
  * Folie 3: „Damaskus“ (ragte aus der Karte) entfernt, „Libanon“ frei von der Grenzlinie.
  * Folie 4: Porträts rund und etwas größer, Supermacht-Kästen gleich hoch,
    Antwortzeile des „Warum?“-Balkens einzeilig.
  * Folien 5/6: Länder- und Seebeschriftungen frei von Grenz- und Flusslinien.
  * Folie 7: DEFCON-Stufen auf die volle Fotobreite verteilt.
  * Folie 10: Oktober-Fläche durch schlanke Zeitklammern ersetzt, damit keine Texte angeschnitten werden
    (Sprechernotiz entsprechend angepasst).
"""

import sys

import copy

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.oxml.ns import qn
from pptx.util import Inches, Pt

ROST = "B5532B"
GRAU = "5F6B7A"
LINIE_GRAU = "C9CED6"


def form(folie, name):
    for sh in folie.shapes:
        if sh.name == name:
            return sh
    for sh in folie.shapes:
        if sh.name.startswith(name):
            return sh
    raise KeyError(f"Form „{name}“ nicht gefunden")


def setze(sh, x=None, y=None, w=None, h=None):
    if x is not None:
        sh.left = Inches(x)
    if y is not None:
        sh.top = Inches(y)
    if w is not None:
        sh.width = Inches(w)
    if h is not None:
        sh.height = Inches(h)


def text_ersetzen(sh, *absaetze):
    """Text erneuern, Formatierung der ersten Läufe behalten.

    Jeder Absatz ist eine Liste von Textstücken; Stück i übernimmt die
    Formatierung von Lauf i des ersten Absatzes.
    """
    tf = sh.text_frame
    vorlage = tf.paragraphs[0]
    laeufe = vorlage.runs
    for p in tf.paragraphs[1:]:
        p._p.getparent().remove(p._p)
    for stueck, lauf in zip(absaetze[0], laeufe):
        lauf.text = stueck
    for lauf in laeufe[len(absaetze[0]):]:
        lauf._r.getparent().remove(lauf._r)


def rund_zuschneiden(bild, durchmesser):
    """Bild quadratisch zuschneiden (Ausschnitt bleibt zentriert) und als Kreis maskieren."""
    breite_px, hoehe_px = bild.image.size
    l, t, r, b = (bild.crop_left, bild.crop_top, bild.crop_right, bild.crop_bottom)
    sichtbar_w = (1 - l - r) * breite_px
    sichtbar_h = (1 - t - b) * hoehe_px
    if sichtbar_w > sichtbar_h:
        extra = (sichtbar_w - sichtbar_h) / breite_px / 2
        bild.crop_left, bild.crop_right = l + extra, r + extra
    else:
        extra = (sichtbar_h - sichtbar_w) / hoehe_px / 2
        # mehr unten als oben wegnehmen, damit der Kopf nicht angeschnitten wird
        bild.crop_top, bild.crop_bottom = t + extra * 0.6, b + extra * 1.4
    mitte_x = bild.left + bild.width / 2
    bild.width = bild.height = Inches(durchmesser)
    bild.left = int(mitte_x - bild.width / 2)
    bild._element.spPr.find(qn("a:prstGeom")).set("prst", "ellipse")


def folie1(f):
    text = form(f, "titelkarte_titelkarte_text_Sinai-Front")
    text.left -= Inches(0.1)


def folie3(f):
    for sh in list(f.shapes):
        if "damaskus" in sh.name.lower():
            sh._element.getparent().remove(sh._element)
    libanon = form(f, "karte_libanon")
    setze(libanon, x=11.80 - 0.8, y=1.65)
    lauf = libanon.text_frame.paragraphs[0].runs[0]
    lauf.font.size = Pt(7.5)
    lauf._r.get_or_add_rPr().set("spc", "40")


def folie4(f):
    for sh in list(f.shapes):
        if sh.shape_type == 13:
            rund_zuschneiden(sh, 1.48)
            sh.top = Inches(1.98)
    udssr = form(f, "Supermacht Text UdSSR (Breschnew)")
    text_ersetzen(udssr, ["UdSSR (Breschnew):", " liefert Waffen an Ägypten und Syrien, will ihren Einfluss "
                                                "im Nahen Osten sichern"])
    usa = form(f, "Supermacht Text USA")
    text_ersetzen(usa, ["USA (Nixon, Kissinger):", " unterstützen Israel, wollen aber auch Einfluss in der "
                                                   "arabischen Welt"])
    antwort = form(f, "Warum Antwort")
    text_ersetzen(antwort, ["Demütigung von 1967 tilgen  ·  Stillstand beenden  ·  Supermächte zum Handeln zwingen"])


def frontkarten(f):
    israel = form(f, "!!s_israel")
    setze(israel, y=2.40)
    israel.left += Inches(0.03)
    jordanien = form(f, "!!g_jordanien")
    jordanien.left -= Inches(0.46)
    see = form(f, "!!g_genezareth_text")
    absatz = see.text_frame.paragraphs[0]
    absatz.alignment = 1  # links
    lauf = absatz.runs[0]
    lauf.text = "See"
    zweiter = copy.deepcopy(lauf._r)
    zweiter.find(qn("a:t")).text = "Genezareth"
    umbruch = lauf._r.makeelement(qn("a:br"), {})
    umbruch.append(copy.deepcopy(lauf._r.find(qn("a:rPr"))))
    lauf._r.addnext(umbruch)
    umbruch.addnext(zweiter)
    setze(see, x=10.33, y=4.98, w=0.9, h=0.34)


def folie7(f):
    breite, abstand = (5.60 - 4 * 0.12) / 5, 0.12
    for i, stufe in enumerate([5, 4, 3, 2, 1]):
        setze(form(f, f"DEFCON {stufe}"), x=0.60 + i * (breite + abstand), w=breite)
    rechts = form(f, "DEFCON 1 Text")
    rechts.left = Inches(6.20) - rechts.width


def folie10(f):
    # Ereignisse und Achse etwas tiefer setzen, damit der Zeitstrahl mittig zwischen Klammern und Legende sitzt
    for sh in f.shapes:
        if Inches(2.3) <= sh.top <= Inches(6.0):
            sh.top += Inches(0.22)
    band = form(f, "Oktober 1973 Hintergrund")
    setze(band, x=0.60, y=2.20, w=4.70, h=0.035)
    band.fill.solid()
    band.fill.fore_color.rgb = RGBColor.from_string(ROST)
    spaeter = f.shapes.add_shape(1, Inches(5.43), Inches(2.20), Inches(7.30), Inches(0.035))
    spaeter.name = "1973 bis 1982 Klammer"
    spaeter.fill.solid()
    spaeter.fill.fore_color.rgb = RGBColor.from_string(LINIE_GRAU)
    spaeter.line.fill.background()
    spaeter._element.getparent().remove(spaeter._element)
    band._element.addnext(spaeter._element)
    stil = spaeter._element.find(qn("p:style"))
    if stil is not None:
        stil.getparent().remove(stil)
    notiz = f.notes_slide.notes_text_frame
    for absatz in notiz.paragraphs:
        for lauf in absatz.runs:
            lauf.text = lauf.text.replace("Links, hell hinterlegt, der Oktober 1973",
                                          "Links, unter der roten Linie, der Oktober 1973")
    setze(form(f, "Oktober 1973"), x=0.60, y=1.90)
    setze(form(f, "1973 bis 1982"), x=5.43, y=1.90)


def main(eingabe, ausgabe):
    prs = Presentation(eingabe)
    f = list(prs.slides)
    folie1(f[0])
    folie3(f[2])
    folie4(f[3])
    frontkarten(f[4])
    frontkarten(f[5])
    folie7(f[6])
    folie10(f[9])
    prs.save(ausgabe)
    print(f"gespeichert: {ausgabe}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
