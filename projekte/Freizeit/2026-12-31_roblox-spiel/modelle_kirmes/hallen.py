"""Hingucker und Einrichtung: Geisterbahn, Spiegelkabinett, Autoscooter, Budengasse, Zirkuszelt, Wagenburg.

Wenn nichts anderes dabeisteht: Ursprung unten in der Mitte, vorne ist -Y. Farben wie in bauten.py.
"""
import numpy as np
from bauten import *
from formwerk import *
from karussellteile import frei, muschel, volute, zufall


# ---------- Geisterbahn ----------
def schlund():
    """Fratze um das Tor der Geisterbahn: Öffnung 10 breit, 10 hoch. Außen 17 breit, 17 hoch."""
    s = Skulptur((-9.6, -5.0, 0), (9.6, 1.0, 18.6), 0.05)

    def offen(p):
        x, z = p[..., 0], p[..., 2]
        return np.where(z < 6, np.abs(x) - 5.1, (np.hypot(x / 5.1, (z - 6) / 4.3) - 1) * 4.3)

    def kopf(p):
        q = np.hypot(p[..., 0] / 8.3, (p[..., 2] - 8.3) / 9.2)
        return np.maximum((np.hypot(q, (p[..., 1] - 0.7) / 2.9) - 1) * 2.6 + 0.07 * np.sin(p[..., 2] * 2.6 + 1.5 * np.sin(p[..., 0] * 1.1)), p[..., 1] - 0.75)

    s.plus(frei(kopf, (-9, -3, 0), (9, 0.9, 18)), GRUEN)
    for a in (-1, 1):
        s.plus(zug(Kurve([(a * 7.2, 0, 0.0), (a * 7.3, -0.5, 3), (a * 7.6, -0.6, 6), (a * 6.9, -0.9, 9)], [1.5, 1.3, 1.2, 0.9])), GRUEN, 0.5)
        s.plus(ellipsoid((a * 5.4, -2.0, 11.0), (1.7, 1.2, 1.3), dreh("y", a * 0.4)), GRUEN, 0.5)
        # Hörner
        s.plus(zug(Kurve([(a * 5.2, -0.3, 15.0), (a * 7.2, -0.8, 16.4), (a * 8.6, -1.5, 16.0), (a * 9.0, -2.1, 14.9)], [1.0, 0.8, 0.5, 0.08]), rillen=0), HOLZ, 0.15)
        # Brauenwulst, Augenhöhle, glimmendes Auge
        s.plus(zug(Kurve([(a * 0.9, -2.9, 12.6), (a * 2.9, -2.9, 14.0), (a * 5.4, -1.7, 15.2)], [0.55, 0.75, 0.4])), GRUEN, 0.4)
        s.minus(ellipsoid((a * 3.0, -2.6, 12.9), (1.35, 1.5, 0.95), dreh("y", -a * 0.4)), DUNKEL, 0.1)
        s.plus(ellipsoid((a * 2.95, -1.45, 12.8), (0.85, 0.8, 0.75)), LICHT)
        s.plus(ellipsoid((a * 2.9, -2.2, 12.8), (0.15, 0.16, 0.45)), DUNKEL)
        for k in range(3):
            s.minus(zug(Kurve([(a * (6.0 + k * 0.5), -2.2 + k * 0.3, 13.0 - k * 0.7), (a * (7.0 + k * 0.4), -1.3 + k * 0.1, 13.3 - k * 0.9)], 0.11)), None, 0.1)
        s.minus(ellipsoid((a * 0.6, -3.7, 11.1), (0.3, 0.5, 0.28)), DUNKEL, 0.1)
        # Ohren
        s.plus(frei(lambda p, a=a: (np.linalg.norm((p - [a * 8.6, 0.1, 10.9]) @ dreh("y", a * 0.5).astype(F) / np.array([0.75, 0.35, 1.9], F), axis=-1) - 1) * 0.35, (a * 8.4 - 2, -0.6, 8.6), (a * 8.4 + 2, 0.7, 13.2)), GRUEN, 0.2)
    s.plus(ellipsoid((0, -3.0, 11.6), (1.15, 1.3, 1.1)), GRUEN, 0.5)
    for k in range(3):
        s.minus(zug(Kurve([(-2.2 + k * 0.4, -2.5, 15.2 + k * 0.55), (0, -2.6, 14.9 + k * 0.6), (2.2 - k * 0.4, -2.5, 15.2 + k * 0.55)], 0.13)), None, 0.15)
    s.minus(frei(offen, (-5.4, -5, 0), (5.4, 1, 10.5)), DUNKEL)
    s.plus(frei(lambda p: np.hypot(offen(p) - 0.35, p[..., 1] + 1.7) - 0.55, (-6.5, -2.5, 0), (6.5, -1, 11.4)), ROT, 0.15)
    for j in range(8):  # Zähne, unregelmäßig und spitz
        w = (j - 3.5) * 0.36
        lang = (1.3, 2.2, 1.1, 0.8, 1.0, 1.2, 2.1, 1.4)[j]
        o = np.array([np.sin(w) * 4.9, -1.8, 6 + np.cos(w) * 4.15])
        r = np.array([-np.sin(w) * 0.35, 0.1, -1.0])
        s.plus(zug(Kurve([o, o + r * lang * 0.5 + [0, -0.15, 0], o + r * lang], [0.42, 0.3, 0.05])), ZAHN)
    return s


def geisterwagen():
    """Wagen der Geisterbahn, 4 breit, 5,4 lang, vorn (-Y) eine Fratze."""
    s = Skulptur((-2.3, -3.3, 0), (2.3, 3.0, 4.6), 0.033)

    def wanne(p):
        x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]
        rand = 1.75 + 1.9 * np.clip((y - 0.6) / 1.9, 0, 1) ** 1.5 + 0.55 * np.clip((-y - 1.2) / 1.2, 0, 1)
        d = np.linalg.norm(np.maximum(np.stack([x - 1.45, np.abs(y) - 2.1], -1), 0), axis=-1) - 0.45 + 0.1 * (z < 1.0)
        return np.maximum(np.maximum(d, -(d + 0.16) * (z > 1.0) - 9 * (z <= 1.0)), np.maximum(0.6 - z, z - rand - 0.6))

    s.plus(frei(wanne, (-2.1, -2.7, 0.5), (2.1, 2.7, 4.4)), ROT)
    kiste(s, (-1.7, 1.7), (0.6, 2.2), (0.9, 1.75), TUCHR, 0.15)
    s.plus(quader((0, 2.1, 2.7), (1.6, 0.22, 1.2), dreh("x", -0.1), 0.2), TUCHR, 0.1)
    s.plus(stab((-1.8, -0.7, 2.2), (1.8, -0.7, 2.2), 0.1), CHROM)
    for a in (-1, 1):
        for y in (-1.7, 1.7):
            s.plus(scheibe((a * 1.35, y, 0.55), 0.5, 0.14, QUER, 0.04), EISEN)
            s.plus(scheibe((a * 1.5, y, 0.55), 0.2, 0.1, QUER, 0.03), CHROM)
        volute(s, (a * 1.95, -0.9, 1.5), 0.45, 1, 1, GOLD, 0.09, ax=(0, 1, 0))
        volute(s, (a * 1.95, 0.8, 1.5), 0.45, -1, 1, GOLD, 0.09, ax=(0, 1, 0))
    kiste(s, (-1.95, 1.95), (-2.85, 2.8), (0.55, 0.85), EISEN, 0.1)
    s.plus(ellipsoid((0, -2.5, 2.0), (1.15, 0.6, 1.15)), ZAHN, 0.1)
    for a in (-1, 1):
        s.minus(ellipsoid((a * 0.45, -3.0, 2.35), (0.3, 0.35, 0.25), dreh("y", -a * 0.3)), DUNKEL, 0.04)
        s.plus(zug(Kurve([(a * 0.15, -3.1, 2.55), (a * 0.5, -3.05, 2.85), (a * 0.85, -2.8, 2.95)], 0.09)), DUNKEL)
    s.minus(zug(Kurve([(-0.65, -2.95, 1.65), (0, -3.1, 1.35), (0.65, -2.95, 1.65)], 0.13, 0.22, (0, 0, 1))), DUNKEL)
    s.plus(ellipsoid((0, -3.1, 2.0), (0.17, 0.2, 0.28)), ROT, 0.04)
    return s


def gleis():
    """Gleisstück 10 lang entlang Y, Spurweite 2."""
    s = Skulptur((-1.75, -5.05, 0), (1.75, 5.05, 0.46), 0.03)
    for j in range(8):
        kiste(s, (-1.6 + 0.1 * zufall(j), 1.6 - 0.1 * zufall(j, 2)), (-4.55 + j * 1.25, -4.1 + j * 1.25), (0, 0.2), HOLZ, 0.03, dreh("z", 0.05 * (zufall(j, 3) - 0.5)))
    for x in (-1, 1):
        kiste(s, (x - 0.16, x + 0.16), (-5, 5), (0.18, 0.25), EISEN)
        kiste(s, (x - 0.06, x + 0.06), (-5, 5), (0.2, 0.38), EISEN)
        kiste(s, (x - 0.1, x + 0.1), (-5, 5), (0.35, 0.44), CHROM, 0.02)
    return s


def weichenhebel():
    s = Skulptur((-1.1, -0.9, 0), (1.1, 0.9, 4.4), 0.022)
    kiste(s, (-0.9, 0.9), (-0.55, 0.55), (0, 0.35), EISEN, 0.05)
    s.plus(scheibe((0, 0, 0.5), 0.7, 0.22, LIEGEND, 0.05), ROT)
    s.plus(reif((0, -0.2, 0.5), 0.62, 0.07, LIEGEND), MESSING)
    s.plus(stab((0, 0, 0.5), (0.3, 0, 3.6), 0.1, 0.07), EISEN)
    s.plus(stab((0.3, 0, 3.55), (0.36, 0, 4.15), 0.14), ROT)
    s.plus(stab((0.1, -0.14, 1.9), (0.3, -0.14, 3.5), 0.04), CHROM)
    for a in (-1, 1):
        s.plus(scheibe((a * 0.68, 0.05, 1.6), 0.36, 0.06, LIEGEND, 0.02), ZAHN)
        s.plus(stab((a * 0.68, 0.05, 0.3), (a * 0.68, 0.05, 1.4), 0.05), EISEN)
        s.plus(quader((a * 0.68, -0.04, 1.6), (0.2, 0.05, 0.05), dreh("y", a * 0.7)), ROT)
    return s


# ---------- Spiegelkabinett ----------
def spiegel(art):
    """Dunkler Spiegel im geschnitzten Rahmen, 5 breit, 9,6 hoch. art 1: gesprungen und mit schiefem Aufsatz."""
    s = Skulptur((-2.9, -0.65, 0), (2.9, 0.4, 10.4), 0.03)

    def umriss(p):
        x, z = p[..., 0], p[..., 2]
        welle = 0.1 * np.sin(z * 2.2 + art) if art else 0.0
        return np.where(z < 6.6, np.maximum(np.abs(x - welle) - 1.95, 0.9 - z), (np.hypot((x - welle) / 1.95, (z - 6.6) / 2.3) - 1) * 1.95)

    s.plus(frei(lambda p: np.maximum(umriss(p) - 0.1, np.abs(p[..., 1]) - 0.1), (-2.3, -0.2, 0.6), (2.3, 0.2, 9.2)), GLAS)
    s.plus(frei(lambda p: np.hypot(umriss(p) - 0.2, p[..., 1] + 0.05) - 0.24 - 0.04 * np.sin(p[..., 2] * 9) * np.cos(p[..., 0] * 9), (-2.8, -0.4, 0.3), (2.8, 0.3, 9.5)), GOLD)
    s.plus(frei(lambda p: np.hypot(umriss(p) + 0.1, p[..., 1] + 0.16) - 0.07, (-2.3, -0.4, 0.7), (2.3, 0.1, 9.1)), DUNKEL)
    kiste(s, (-2.6, 2.6), (-0.45, 0.3), (0, 0.6), GOLD, 0.1)
    for a in (-1, 1):
        for z, r in ((1.0, 0.45), (6.6, 0.5), (8.7, 0.5)):
            volute(s, (a * (2.25 if z < 8 else 1.3), -0.25, z), r, a, 1 if z > 2 else -1, GOLD, 0.1)
        s.plus(ellipsoid((a * 2.2, -0.25, 3.8), (0.2, 0.25, 0.75)), GOLD, 0.05)
    o = np.array([0.0 if not art else 0.25, -0.25, 9.3])
    s.plus(ellipsoid(o, (0.5, 0.3, 0.68)), ZAHN)
    for a in (-1, 1):
        s.minus(ellipsoid(o + [a * 0.19, -0.28, 0.14], (0.12, 0.18, 0.1)), DUNKEL)
    k = 1 if art else -1
    s.minus(zug(Kurve([o + [-0.25, -0.24, -0.25 - 0.06 * k], o + [0, -0.3, -0.25 + 0.06 * k], o + [0.25, -0.24, -0.25 - 0.06 * k]], 0.05, 0.1, (0, 0, 1))), DUNKEL)
    if art:
        for w in np.linspace(0, 2 * np.pi, 8)[:-1]:
            q = [(0.5 + np.cos(w + 0.25 * np.sin(j * 5 + w)) * j * 0.42, -0.1, 5.2 + np.sin(w + 0.25 * np.sin(j * 5 + w)) * j * 0.65) for j in range(5)]
            s.minus(zug(Kurve(q, 0.045)), DUNKEL)
    return s


def spiegelfront():
    """Sonne mit Gesicht über dem Tor des Spiegelkabinetts: Strahlen aus Spiegelscherben. 14 breit, Mitte im Ursprung."""
    s = Skulptur((-7.2, -1.7, -3.6), (7.2, 0.5, 7.0), 0.045)
    for j in range(23):
        w = np.pi * (j - 2) / 18
        r = 6.6 if j % 2 == 0 else 5.0
        m = dreh("y", np.pi / 2 - w)
        for art, b, y in ((GOLD if j % 2 == 0 else BLAU, 0.56, 0.05), (GLAS, 0.34, -0.08)):
            def strahl(p, m=m, r=r, b=b, y=y):
                q = p @ m.astype(F)
                t = np.clip((q[..., 2] - 1.5) / (r - 1.5), 0, 1)
                return np.maximum(np.maximum((np.abs(q[..., 0]) - b * (1 - t) - 0.02) * 0.9, np.abs(q[..., 1] - y) - 0.13), np.maximum(1.5 - q[..., 2], q[..., 2] - r))

            e = np.array([np.cos(w), 0, np.sin(w)]) * r
            s.plus(frei(strahl, np.minimum(e, 0) - 0.7, np.maximum(e, 0) + 0.7), art)
    s.plus(ellipsoid((0, 0, 0), (2.9, 1.0, 2.9)), GOLD)
    s.plus(reif((0, -0.2, 0), 2.85, 0.28, LIEGEND), ROT)
    s.plus(ellipsoid((0, -0.9, -0.1), (0.42, 0.55, 0.85)), GOLD, 0.2)
    for a in (-1, 1):
        s.plus(ellipsoid((a * 1.35, -0.75, -0.6), (0.8, 0.45, 0.65)), ROSA, 0.2)
        s.minus(ellipsoid((a * 1.0, -1.1, 0.6), (0.52, 0.4, 0.34)), DUNKEL, 0.08)
        s.plus(ellipsoid((a * 0.95, -0.75, 0.6), (0.3, 0.2, 0.28)), GLAS)
        s.plus(zug(Kurve([(a * 0.35, -1.1, 1.15), (a * 1.0, -1.02, 1.5), (a * 1.7, -0.7, 1.2)], 0.16)), GOLD, 0.06)
    s.minus(zug(Kurve([(-1.3, -0.8, -1.0), (-0.6, -1.0, -1.5), (0, -1.05, -1.62), (0.6, -1.0, -1.5), (1.3, -0.8, -1.0)], 0.2, 0.3, (0, 0, 1))), DUNKEL, 0.05)
    for j in range(7):
        x = (j - 3) * 0.3
        s.plus(quader((x, -0.85, -1.38 + 0.25 * (x / 1.1) ** 2), (0.12, 0.12, 0.16), rund=0.04), ZAHN)
    return s


# ---------- Autoscooter ----------
def scooter():
    """Autoscooter, 4,2 breit, 6 lang, vorn -Y, mit Stromstange (bis 11,4 hoch)."""
    s = Skulptur((-2.35, -3.3, 0), (2.35, 3.3, 11.6), 0.04)

    def form(p, e=0.0):
        x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]
        breit = 1.85 - 0.45 * np.clip(-y / 3, 0, 1) ** 2 - 0.2 * np.clip(y / 3, 0, 1) ** 2
        oben = np.interp(y, [-2.9, -2.2, -0.9, 0.2, 1.6, 2.8], [1.35, 1.9, 2.15, 2.0, 2.35, 1.8])
        q = np.stack([x / (breit - e), y / (2.95 - e), (z - 0.9) / (oben - 0.9 - e)], -1)
        return ((np.abs(q) ** 3.2).sum(-1) ** (1 / 3.2) - 1) * 0.8

    s.plus(frei(lambda p: np.maximum(form(p), 0.45 - p[..., 2]), (-2, -3, 0.3), (2, 3, 2.7)), ROT)
    s.bemale(lambda p: np.where((p[..., 2] > 0.5) & (np.abs(np.abs(p[..., 0]) - 0.45) < 0.16) & (p[..., 1] < 0), CREME, -1))
    s.minus(frei(lambda p: np.maximum(np.linalg.norm(np.maximum(np.stack([np.abs(p[..., 0]) - 0.95, np.abs(p[..., 1] - 0.75) - 1.0], -1), 0), axis=-1) - 0.35, 0.95 - p[..., 2]), (-1.4, -0.7, 0.9), (1.4, 2.2, 3)), DUNKEL, 0.08)

    def gummi(p):
        x, y = p[..., 0], p[..., 1]
        breit = 2.0 - 0.45 * np.clip(-y / 3, 0, 1) ** 2 - 0.2 * np.clip(y / 3, 0, 1) ** 2
        d = ((np.abs(x / breit) ** 3.2 + np.abs(y / 3.05) ** 3.2) ** (1 / 3.2) - 1) * 1.9
        return np.linalg.norm(np.maximum(np.stack([np.abs(d) - 0.1, np.abs(p[..., 2] - 0.72) - 0.2], -1), 0), axis=-1) - 0.14

    s.plus(frei(gummi, (-2.35, -3.3, 0.3), (2.35, 3.3, 1.2)), GUMMI)
    s.plus(quader((0, 1.75, 2.3), (1.15, 0.24, 0.95), dreh("x", -0.15), 0.22), TUCHR)
    kiste(s, (-1.15, 1.15), (0.5, 1.7), (0.9, 1.35), TUCHR, 0.15)
    m = dreh("x", 0.9)
    s.plus(reif((0.45, -0.25, 2.35), 0.48, 0.07, m), GUMMI)
    s.plus(stab((0.45, -0.25, 2.35), (0.45, -0.85, 1.85), 0.06), CHROM)
    s.plus(quader((0.45, -0.25, 2.35), (0.45, 0.06, 0.04), m), CHROM)
    for a in (-1, 1):
        s.plus(ellipsoid((a * 0.9, -2.45, 1.45), (0.36, 0.3, 0.36)), CHROM, 0.05)
        s.plus(ellipsoid((a * 0.9, -2.68, 1.45), (0.27, 0.16, 0.27)), LICHT)
        s.plus(zug(Kurve([(a * 1.5, 0.6, 1.9), (a * 1.55, 1.9, 2.2), (a * 1.25, 2.9, 2.5)], [0.1, 0.22, 0.06], [0.1, 0.3, 0.1])), CHROM, 0.05)
    s.plus(zug(Kurve([(-0.7, -2.92, 1.1), (0, -3.02, 0.98), (0.7, -2.92, 1.1)], 0.07)), CHROM)
    s.plus(stab((0, 2.55, 1.6), (0.1, 2.75, 11.0), 0.08, 0.06), CHROM)
    s.plus(zug(Kurve([(0.1, 2.75, 10.9), (0.1, 2.4, 11.35), (0.1, 1.8, 11.4)], 0.06)), EISEN)
    return s


def stromnetz():
    """Drahtnetz unter der Decke, 10 x 10."""
    s = Skulptur((-5.05, -5.05, -0.15), (5.05, 5.05, 0.15), 0.035)
    for j in range(-5, 6):
        for a in (-1, 1):
            c = j * 1.8
            x0, x1 = max(-5, c - 5), min(5, c + 5)
            s.plus(stab((x0, a * (x0 - c), 0.02 * a), (x1, a * (x1 - c), 0.02 * a), 0.045), EISEN)
    for a in (-1, 1):
        s.plus(stab((-5, a * 5, 0), (5, a * 5, 0), 0.1), EISEN)
        s.plus(stab((a * 5, -5, 0), (a * 5, 5, 0), 0.1), EISEN)
    return s


# ---------- Budengasse ----------
def bude():
    """Jahrmarktbude 10 breit, 8 tief, 9,2 hoch, vorn (-Y) offen mit Tresen, gestreifter Markise und Fries."""
    s = Skulptur((-5.5, -6.3, 0), (5.5, 4.3, 11.2), 0.055)
    kiste(s, (-5, 5), (3.7, 4), (0, 9.2), BLAU)
    for a in (-1, 1):
        kiste(s, (min(a * 4.7, a * 5), max(a * 4.7, a * 5)), (-4, 4), (0, 9.2), ROT)
        for z in np.arange(1.2, 9, 1.2):
            s.minus(quader((a * 5.0, 0, z), (0.07, 4.2, 0.035)))
        s.plus(stab((a * 4.85, -4.05, 0), (a * 4.85, -4.05, 9.4), 0.26), GOLD)
    kiste(s, (-5, 5), (-4, 4), (0, 0.3), HOLZ)
    kiste(s, (-4.9, 4.9), (-4.0, -3.5), (0, 3.3), ROT)
    for x in (-3.2, 0, 3.2):
        s.minus(quader((x, -4.0, 1.7), (1.3, 0.1, 1.0), rund=0.05), CREME)
        s.plus(ellipsoid((x, -3.95, 1.7), (0.8, 0.18, 0.6)), GOLD)
    kiste(s, (-5.1, 5.1), (-4.5, -3.0), (3.3, 3.55), HOLZ, 0.08)
    kiste(s, (-5.2, 5.2), (-4.2, 4.2), (9.0, 9.35), HOLZ, 0.05)

    def markise(p):
        t = (-3.9 - p[..., 1]) / 2.1
        ebene = (p[..., 2] - 9.0 + 1.7 * np.clip(t, 0, 1) ** 1.15 - 0.1 * np.sin((p[..., 0] + 5.2) * np.pi / 1.04) ** 2 * t) * 0.75
        lappen = np.maximum(np.abs(p[..., 1] + 6.0) - 0.08, np.maximum(p[..., 2] - 7.4, 6.55 + 0.3 * np.abs(np.sin((p[..., 0] + 5.2) * np.pi / 1.04)) * -1 + 0.3 - p[..., 2]))
        return np.maximum(np.minimum(np.maximum(np.abs(ebene) - 0.08, np.maximum(-t, t - 1)), lappen), np.abs(p[..., 0]) - 5.2)

    s.plus(frei(markise, (-5.3, -6.2, 6.1), (5.3, -3.8, 9.3)), TUCHR)
    s.bemale(lambda p: np.where((p[..., 1] < -4.35) & (p[..., 2] > 6.1), np.where(np.floor((p[..., 0] + 5.2) / 1.04) % 2 > 0, TUCHC, TUCHR), -1), (-5.3, -6.3, 6.1), (5.3, -4.3, 9.0))
    for a in (-1, 1):
        s.plus(stab((a * 4.9, -4.1, 6.3), (a * 4.95, -5.95, 7.25), 0.06), EISEN)

    def fries(p):
        o = 10.0 + 0.9 * np.maximum(np.cos(np.clip(p[..., 0] / 5.2, -1, 1) * np.pi / 2), 0) + 0.15 * np.cos(p[..., 0] * 3)
        return np.maximum(np.maximum(p[..., 2] - o, 9.3 - p[..., 2]) * 0.8, np.maximum(np.abs(p[..., 1] + 3.95) - 0.12, np.abs(p[..., 0]) - 5.2))

    s.plus(frei(fries, (-5.3, -4.3, 9.1), (5.3, -3.6, 11.1)), BLAU)
    for a in (-1, 1):
        volute(s, (a * 2.9, -4.1, 10.0), 0.5, a, 1, GOLD, 0.1)
    muschel(s, (0, -4.05, 9.75), 0.8, GOLD)
    for z in (5.2, 7.0):
        kiste(s, (-4.7, 4.7), (2.6, 3.8), (z - 0.1, z + 0.1), HOLZ)
    return s


def zielreihe():
    """Ständer der Schießbude: fünf Halter für Masken, darunter Blechenten. 8,4 breit."""
    s = Skulptur((-4.4, -0.7, 0), (4.4, 0.7, 2.5), 0.035)
    kiste(s, (-4.3, 4.3), (-0.45, 0.45), (0, 0.35), ROT, 0.04)
    for j in range(5):
        x = -3.4 + j * 1.7
        s.plus(stab((x, 0.1, 0.3), (x, 0.1, 2.3), 0.08), EISEN)
        o = np.array([x + 0.85, -0.25, 0.75])
        if j < 4:
            k = 1 if j % 2 else -1
            s.plus(ellipsoid(o, (0.42, 0.11, 0.26)), ZAHN)
            s.plus(ellipsoid(o + [k * 0.3, 0, 0.32], (0.19, 0.1, 0.19)), ZAHN, 0.08)
            s.plus(ellipsoid(o + [k * 0.53, 0, 0.3], (0.13, 0.07, 0.06)), GOLD)
            s.plus(ellipsoid(o + [k * 0.34, -0.1, 0.37], (0.04, 0.04, 0.04)), DUNKEL)
            s.plus(stab(o - [0, 0, 0.2], o - [0, 0, 0.5], 0.05), EISEN)
    return s


def watte(s, o, r, saat, art=ROSA):
    o = np.asarray(o, float)
    s.plus(frei(lambda p: (np.linalg.norm((p - o) / [1, 1, 1.25], axis=-1) - r) * 0.6 + 0.09 * r * np.sin(p[..., 0] / r * 5 + saat) * np.sin(p[..., 1] / r * 5) * np.sin(p[..., 2] / r * 5 + 1) + 0.035 * r * rauschen(p / r, 1.5, saat), o - r * 1.7, o + r * 1.7), art)


def zuckermaschine():
    """Zuckerwattemaschine mit drei Portionen und Fäden wie Spinnweben. 5 breit."""
    s = Skulptur((-2.9, -1.9, 0), (2.9, 1.9, 5.6), 0.033)
    s.plus(drehteil([(0, 1.5), (0.25, 1.5), (0.35, 1.25), (1.3, 1.3), (1.4, 1.45)]), ROT)
    s.plus(frei(lambda p: np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1]) - 1.2 - 0.35 * np.clip((p[..., 2] - 1.3) / 0.9, 0, 1)) - 0.07, np.maximum(1.3 - p[..., 2], p[..., 2] - 2.2)), (-1.7, -1.7, 1.2), (1.7, 1.7, 2.3)), CHROM)
    s.plus(drehteil([(1.3, 0.5), (1.7, 0.45), (2.0, 0.3), (2.1, 0.1)]), CHROM)
    for j, (x, y, z, r, k) in enumerate(((0.35, 0.1, 3.9, 0.85, 0.2), (-1.75, -0.4, 3.0, 0.72, -0.35), (1.95, -0.5, 2.9, 0.62, 0.3))):
        watte(s, (x, y, z), r, 210 + j, ROSA if j != 1 else ZAHN)
        s.plus(stab((x, y, z - r * 0.8), (x - k, y * 0.5, z - r - 1.4), 0.07), HOLZ)
    rnd = np.random.default_rng(5)
    for j in range(16):
        w = j * 0.3927
        a = np.array([np.cos(w) * 1.5, np.sin(w) * 1.5, 2.15])
        b = np.array([0.35, 0.1, 3.5]) + rnd.normal(0, 0.35, 3)
        s.plus(zug(Kurve([a, (a + b) / 2 + [0, 0, -0.3], b], 0.05)), ZAHN)
    return s


def gluecksrad():
    """Rad der Losbude mit Feldern, Nägeln, Zeiger und Gesicht. 5,4 hoch."""
    s = Skulptur((-2.5, -0.7, 0), (2.5, 0.7, 5.6), 0.03)
    for a in (-1, 1):
        s.plus(stab((a * 1.3, 0.3, 0.1), (0, 0.3, 2.9), 0.13), HOLZ)
        kiste(s, (a * 1.3 - 0.35, a * 1.3 + 0.35), (-0.5, 0.65), (0, 0.22), HOLZ, 0.04)
    s.plus(scheibe((0, 0, 2.9), 2.2, 0.13, LIEGEND, 0.03), CREME)
    s.bemale(lambda p: np.where((p[..., 1] < 0.16) & (p[..., 1] > -0.16) & (np.hypot(p[..., 0], p[..., 2] - 2.9) < 2.05), np.array([ROT, CREME, BLAU, GOLD])[(np.floor((np.arctan2(p[..., 2] - 2.9, p[..., 0]) + 7) / (np.pi / 6)) % 4).astype(int)], -1))
    s.plus(reif((0, 0, 2.9), 2.2, 0.15, LIEGEND), GOLD)
    for j in range(12):
        w = j * np.pi / 6 + 0.28
        s.plus(ellipsoid((np.cos(w) * 1.95, -0.2, 2.9 + np.sin(w) * 1.95), (0.07, 0.16, 0.07)), MESSING)
    s.plus(ellipsoid((0, -0.15, 2.9), (0.6, 0.3, 0.68)), ZAHN)
    for a in (-1, 1):
        s.minus(ellipsoid((a * 0.22, -0.45, 3.05), (0.12, 0.16, 0.13)), DUNKEL)
    s.minus(zug(Kurve([(-0.32, -0.38, 2.72), (0, -0.46, 2.56), (0.32, -0.38, 2.72)], 0.06, 0.1, (0, 0, 1))), DUNKEL)
    s.plus(quader((0, -0.3, 5.15), (0.14, 0.06, 0.32), rund=0.05), ROT)
    s.plus(stab((0, 0.3, 2.9), (0, 0.3, 5.3), 0.1), HOLZ)
    s.plus(stab((0, 0.3, 5.3), (0, -0.3, 5.3), 0.08), HOLZ)
    return s


def teddys():
    """Reihe alter Stofftiere als Preise, 4,6 breit, auf einem Regal. Eins trägt eine Maske."""
    s = Skulptur((-2.4, -0.95, 0), (2.4, 0.7, 2.2), 0.024)
    for j, x in enumerate((-1.75, -0.55, 0.6, 1.75)):
        g = 0.85 + 0.2 * zufall(j, 9)
        art = (HOLZ, TUCHC, ROSA, HOLZ)[j]
        m = dreh("z", (zufall(j, 4) - 0.5) * 0.8) @ dreh("y", (zufall(j, 5) - 0.5) * 0.3)
        q = lambda a, b, c: np.array([x, 0, 0]) + m @ (np.array([a, b, c]) * g)
        s.plus(ellipsoid(q(0, 0, 0.55), np.array([0.42, 0.36, 0.52]) * g, m), art)
        s.plus(ellipsoid(q(0, -0.08, 1.3), np.array([0.4, 0.36, 0.37]) * g, m), art, 0.06)
        s.plus(ellipsoid(q(0, -0.4, 1.2), np.array([0.17, 0.15, 0.13]) * g, m), TUCHC, 0.03)
        s.plus(ellipsoid(q(0, -0.55, 1.26), np.array([0.07, 0.05, 0.05]) * g, m), DUNKEL)
        for a in (-1, 1):
            s.plus(ellipsoid(q(a * 0.3, 0, 1.62), np.array([0.15, 0.09, 0.15]) * g, m), art, 0.03)
            s.plus(ellipsoid(q(a * 0.15, -0.42, 1.38), np.array([0.05, 0.05, 0.05]) * g, m), DUNKEL)
            s.plus(ellipsoid(q(a * 0.45, -0.22, 0.75), np.array([0.14, 0.34, 0.14]) * g, m @ dreh("x", 0.5)), art, 0.05)
            s.plus(ellipsoid(q(a * 0.28, -0.5, 0.17), np.array([0.17, 0.4, 0.17]) * g, m), art, 0.05)
        if j == 1:
            s.plus(ellipsoid(q(0, -0.45, 1.32), np.array([0.33, 0.12, 0.4]) * g, m), ZAHN)
            for a in (-1, 1):
                s.minus(ellipsoid(q(a * 0.13, -0.56, 1.42), np.array([0.07, 0.1, 0.05]) * g, m), DUNKEL)
            s.minus(zug(Kurve([q(-0.16, -0.54, 1.17), q(0, -0.58, 1.1), q(0.16, -0.54, 1.17)], 0.03)), DUNKEL)
    return s


# ---------- Zirkuszelt ----------
def zeltdach():
    """Ganzes Dach 36 x 36: hängender Stoff mit Nähten, Flicken und Zackensaum. Ursprung auf Höhe der Wandkrone (14)."""
    s = Skulptur((-18.6, -18.6, -1.9), (18.6, 18.6, 15.6), 0.13)

    def hoehe(p):
        x, y = p[..., 0], p[..., 1]
        r = (np.abs(x) ** 5 + np.abs(y) ** 5) ** 0.2
        w = np.arctan2(y, x)
        t = np.clip(r / 18, 0, 1)
        return 11.9 * (1 - t) ** 1.45 + 0.55 * np.abs(np.sin(w * 8)) * np.sin(np.pi * t) * -1, r, w

    def stoff_(p):
        h, r, _ = hoehe(p)
        return np.maximum(np.abs(p[..., 2] - h) * np.interp(r, [0, 5, 18], [0.4, 0.62, 0.85]) - 0.16, r - 18)

    def saum(p):
        _, r, w = hoehe(p)
        return np.maximum(np.abs(r - 17.95) - 0.16, np.maximum(p[..., 2] - 0.2, -1.0 - 0.6 * np.abs(np.sin(w * 32)) - p[..., 2]) * 0.7)

    s.plus(frei(stoff_, (-18.2, -18.2, -1), (18.2, 18.2, 12.4)), TUCHR)
    s.plus(frei(saum, (-18.3, -18.3, -1.8), (18.3, 18.3, 0.4)), TUCHR)
    s.bemale(lambda p: np.where(np.floor((np.arctan2(p[..., 1], p[..., 0]) + 7) / (np.pi / 8)) % 2 > 0, TUCHC, TUCHR))
    s.plus(drehteil([(11.0, 1.0), (12.2, 0.9), (12.5, 0.35), (15.0, 0.12)]), GOLD)
    s.plus(frei(lambda p: np.maximum(np.abs(p[..., 1] - 0.25 * np.sin(p[..., 0] * 2.2)) - 0.15, np.maximum(np.abs(p[..., 2] - 14.5) - 0.65 + 0.2 * p[..., 0] * (p[..., 0] > 0), np.abs(p[..., 0] - 1.5) - 1.5)), (-0.1, -0.6, 13.6), (3.1, 0.6, 15.4)), ROT)
    return s


def zeltbahn():
    """Zeltwand 8 breit, 14 hoch: Stoff in Falten, unten schmutzig und geflickt, mit Spannseilen."""
    s = Skulptur((-4.05, -1.0, 0), (4.05, 0.7, 14.1), 0.04)

    def tuch(p):
        t = p[..., 2] / 14
        y = 0.16 * np.sin(p[..., 0] * np.pi / 1.0) * (0.5 + t) + 0.12 * np.sin(p[..., 0] * np.pi / 4 + t * 3)
        return np.maximum(np.abs(p[..., 1] - y) * 0.8 - 0.1, np.maximum(np.abs(p[..., 0]) - 4, np.maximum(-p[..., 2], p[..., 2] - 14)))

    s.plus(frei(tuch, (-4, -0.5, 0), (4, 0.5, 14)), TUCHR)
    s.bemale(lambda p: np.where(np.floor((p[..., 0] + 4) / 2) % 2 > 0, TUCHC, TUCHR))
    for x in (-4, 0, 4):
        s.plus(stab((x * 0.98, -0.3, 0), (x * 0.98, -0.3, 14), 0.09), HOLZ)
    for z in (3.2, 9.6):
        s.plus(zug(Kurve([(x, -0.36 - 0.1 * np.cos(x * np.pi / 2), z - 0.35 * np.abs(np.sin(x * np.pi / 4))) for x in np.linspace(-4, 4, 17)], 0.07)), ZAHN)
    for x, z, b, h in ((-2.2, 2.3, 0.7, 0.6), (1.7, 5.4, 0.5, 0.8)):
        s.plus(frei(lambda p, x=x, z=z, b=b, h=h: np.maximum(np.maximum(np.abs(p[..., 0] - x + 0.1 * (p[..., 2] - z)) - b, np.abs(p[..., 2] - z) - h), np.abs(p[..., 1] - 0.16 * np.sin(p[..., 0] * np.pi) * (0.5 + p[..., 2] / 14) - 0.12 * np.sin(p[..., 0] * np.pi / 4 + p[..., 2] / 14 * 3) + 0.06) * 0.8 - 0.11), (x - 1.2, -0.6, z - 1), (x + 1.2, 0.4, z + 1)), HOLZ)
    return s


def manegenring():
    """Viertel der Manegenbande, Radius 8, 1,3 hoch, mit rotem Polster und Sternen."""
    s = Skulptur((-0.4, -0.4, 0), (8.8, 8.8, 1.5), 0.035)
    lage = lambda p: (np.hypot(p[..., 0], p[..., 1]) - 8, np.arctan2(p[..., 1], p[..., 0]))

    def bande(p):
        r, w = lage(p)
        return np.maximum(np.maximum(np.abs(r) - 0.28, p[..., 2] - 1.05), np.maximum(-p[..., 0], -p[..., 1]))

    def polster(p):
        r, w = lage(p)
        rund = np.linalg.norm(np.maximum(np.stack([np.abs(r) - 0.25, np.abs(p[..., 2] - 1.15) - 0.05], -1), 0), axis=-1) - 0.2 + 0.04 * np.abs(np.sin(w * 20)) ** 0.5 * -1
        return np.maximum(rund, np.maximum(-p[..., 0], -p[..., 1]))

    s.plus(frei(bande, (0, 0, 0), (8.5, 8.5, 1.1)), CREME)
    s.bemale(lambda p: np.where(np.floor(np.arctan2(p[..., 1], p[..., 0]) / (np.pi / 16)) % 2 > 0, BLAU, CREME))
    s.plus(frei(polster, (0, 0, 0.8), (8.6, 8.6, 1.5)), TUCHR)
    for j in range(8):
        w = (j + 0.5) * np.pi / 16
        for a in (-1, 1):
            r = 8 + a * 0.3
            s.plus(ellipsoid((np.cos(w) * r, np.sin(w) * r, 0.5), (0.25, 0.1, 0.25), dreh("z", w + np.pi / 2)), GOLD)
    return s


def rang():
    """Sitzreihen, drei Stufen, 10 breit, 5 tief. Hinten (+Y) am höchsten (3,6)."""
    s = Skulptur((-5.05, -2.6, 0), (5.05, 2.65, 4.5), 0.04)
    for j in range(3):
        y, z = -1.9 + j * 1.75, 1.2 * (j + 1)
        for k in range(2):
            kiste(s, (-5 + 0.15 * zufall(j + k, 3), 5 - 0.15 * zufall(j + k, 5)), (y - 0.5 + k * 0.5, y - 0.03 + k * 0.5), (z - 0.16, z), ROT if (j + k) % 3 else HOLZ, 0.03)
        kiste(s, (-4.9, 4.9), (y + 0.7, y + 1.2), (z - 0.75, z - 0.62), HOLZ, 0.03)
        for x in (-4.5, -1.5, 1.5, 4.5):
            s.plus(stab((x, y, 0), (x, y, z - 0.1), 0.11), EISEN)
    for x in (-4.5, -1.5, 1.5, 4.5):
        s.plus(stab((x, -2.3, 0.4), (x, 2.0, 3.5), 0.1), EISEN)
        s.plus(stab((x, 2.0, 0), (x, 2.0, 3.5), 0.1), EISEN)
    s.plus(stab((-4.5, 2.0, 0.2), (-1.5, 2.0, 3.3), 0.08), EISEN)
    s.plus(stab((4.5, 2.0, 0.2), (1.5, 2.0, 3.3), 0.08), EISEN)
    return s


def strahler():
    """Scheinwerfer, Licht nach unten. Ursprung in der Mitte des Gehäuses."""
    s = Skulptur((-1.7, -1.5, -1.9), (1.7, 1.5, 2.9), 0.028)
    s.plus(drehteil([(-1.3, 1.2), (-1.25, 1.25), (-1.1, 1.1), (0.5, 0.95), (1.0, 0.7), (1.3, 0.3)]), EISEN)
    s.minus(drehteil([(-1.5, 1.12), (-1.1, 1.0), (-1.0, 0.95)]), CHROM)
    s.plus(drehteil([(-1.15, 0.95), (-1.05, 0.95)]), LICHT)
    for j in range(5):
        s.minus(reif((0, 0, -0.1 + j * 0.2), 1.02 - j * 0.02, 0.05), DUNKEL)
    for j in range(4):
        w = np.pi / 4 + j * np.pi / 2
        s.plus(quader((np.cos(w) * 1.3, np.sin(w) * 1.3, -1.5), (0.75, 0.05, 0.4), dreh("z", w + np.pi / 2) @ dreh("x", 0.35), 0.02), EISEN)
    s.plus(frei(lambda p: np.maximum(np.maximum(np.abs(np.maximum(np.abs(p[..., 0]) - 1.4, p[..., 2] - 2.0)) - 0.06, np.abs(p[..., 1]) - 0.16), -p[..., 2] - 0.2), (-1.5, -0.2, -0.2), (1.5, 0.2, 2.1)), EISEN)
    for a in (-1, 1):
        s.plus(scheibe((a * 1.5, 0, 0), 0.24, 0.1, QUER, 0.04), MESSING)
        s.plus(stab((a * 0.9, 0, 0), (a * 1.4, 0, 0), 0.1), EISEN)
    s.plus(stab((0, 0, 2.0), (0, 0, 2.8), 0.14), EISEN)
    return s


# ---------- Wagenburg ----------
def wohnwagen():
    """Hasans Wohnwagen: 26 lang (X), 10 tief, 11,6 hoch. Vorn -Y mit offener Tür, Fenstern und Treppe."""
    s = Skulptur((-14.2, -7.9, 0), (14.2, 6.3, 14.2), 0.075)
    kiste(s, (-13, 13), (-5, 5), (2.0, 10.4), GRUEN)
    s.minus(quader((0, 0, 6.3), (12.5, 4.5, 3.9)), HOLZ)
    for x in np.arange(-12.6, 13, 0.9):
        for y in (-5, 5):
            s.minus(stab((x, y - 0.02 * np.sign(y), 2), (x, y - 0.02 * np.sign(y), 10.4), 0.1))
    loch = lambda x, b, z0, z1: s.minus(frei(lambda p: np.maximum(np.maximum(np.abs(p[..., 0] - x) - b, z0 - p[..., 2]), p[..., 2] - z1 - 0.5 * np.maximum(np.cos(np.clip((p[..., 0] - x) / b, -1, 1) * np.pi / 2), 0)), (x - b - 0.1, -5.6, z0), (x + b + 0.1, -4.3, z1 + 0.6)), HOLZ)
    loch(0, 1.9, 2.3, 8.4)
    for x in (-8, 8):
        loch(x, 2.2, 4.6, 7.8)
        kiste(s, (x - 2.6, x + 2.6), (-5.5, -4.9), (4.2, 4.6), GOLD, 0.08)
        for a in (-1, 1):  # Läden
            m = dreh("z", a * 0.45 if x < 0 or a < 0 else 0.9)
            o = np.array([x + a * 2.35, -5.1, 6.3])
            mi = o + m @ np.array([a * 1.05, -0.05, 0])
            s.plus(quader(mi, (1.05, 0.09, 1.95), m, 0.03), ROT)
            for z in (5.4, 7.2):
                s.plus(quader([mi[0], mi[1], z] + m @ np.array([0, -0.1, 0]), (0.8, 0.07, 0.7), m, 0.03), CREME)
    kiste(s, (-2.35, 2.35), (-5.35, -4.95), (8.95, 9.25), GOLD, 0.08)
    for a in (-1, 1):
        kiste(s, (a * 2.15 - 0.22, a * 2.15 + 0.22), (-5.3, -4.9), (2.2, 9.0), GOLD, 0.06)
        volute(s, (a * 1.0, -5.3, 9.7), 0.6, a, 1, GOLD, 0.13)
        for y in (-1, 1):
            s.plus(drehteil([(2.0, 0.35), (2.5, 0.35), (2.7, 0.2), (6, 0.27), (6.2, 0.36), (6.4, 0.26), (9.5, 0.2), (9.8, 0.38), (10.5, 0.4)], mitte=(a * 13, y * 5)), GOLD)

    def dach(p):  # Tonnendach
        o = 10.5 + 2.1 * np.sqrt(np.maximum(1 - (p[..., 1] / 6.1) ** 2, 0)) - 0.35 * (np.abs(p[..., 1]) / 6) ** 4 + 0.05 * np.sin(p[..., 0] * 4)
        return np.maximum(np.maximum(np.abs(p[..., 2] - o + 0.15) * 0.65 - 0.14, np.abs(p[..., 0]) - 13.9), np.abs(p[..., 1]) - 6.0)

    s.plus(frei(dach, (-14, -6.1, 9.8), (14, 6.1, 13)), EISEN)
    for a in (-1, 1):
        s.plus(frei(lambda p, a=a: np.maximum(np.maximum(np.abs(p[..., 0] - a * 12.8) - 0.16, 10.3 - p[..., 2]), p[..., 2] - 10.3 - 2.1 * np.sqrt(np.maximum(1 - (p[..., 1] / 6.1) ** 2, 0))), (a * 12.8 - 0.3, -5, 10.2), (a * 12.8 + 0.3, 5, 12.5)), CREME)
        s.plus(frei(lambda p, a=a: np.maximum(np.abs(p[..., 1] - a * 5.95) - 0.1, np.maximum(p[..., 2] - 10.5, 9.6 + 0.35 * np.abs(np.sin(p[..., 0] * np.pi / 1.1)) - p[..., 2])) + 0 * p[..., 0], (-13.8, a * 5.95 - 0.2, 9.5), (13.8, a * 5.95 + 0.2, 10.7)), GOLD)
    # Ofenrohr
    s.plus(zug(Kurve([(9.5, 2, 11.8), (9.5, 2, 13.1), (9.7, 2, 13.5)], 0.35)), EISEN)
    s.plus(drehteil([(13.5, 0.75), (13.6, 0.7), (14.0, 0.15)], mitte=(9.7, 2)), EISEN)
    kiste(s, (-13, 13), (-4.3, -3.7), (1.5, 2.1), HOLZ, 0.05)
    kiste(s, (-13, 13), (3.7, 4.3), (1.5, 2.1), HOLZ, 0.05)
    for x in (-9.5, 9.5):
        for y in (-1, 1):
            o = np.array([x, y * 4.6, 1.65])
            s.plus(reif(o, 1.5, 0.17, LIEGEND), HOLZ)
            s.plus(reif(o, 1.62, 0.1, LIEGEND), EISEN)
            s.plus(scheibe(o, 0.34, 0.35, LIEGEND, 0.06), ROT)
            for j in range(10):
                w = j * np.pi / 5
                s.plus(stab(o, o + [np.cos(w) * 1.5, 0, np.sin(w) * 1.5], 0.11), ROT)
        s.plus(stab((x, -4.6, 1.65), (x, 4.6, 1.65), 0.16), EISEN)
    for j in range(4):  # Treppe
        kiste(s, (-1.7, 1.7), (-7.7 + j * 0.65, -7.0 + j * 0.65), (0.35 + j * 0.5, 0.52 + j * 0.5), HOLZ, 0.04)
    kiste(s, (-1.75, 1.75), (-5.75, -4.8), (1.85, 2.1), HOLZ, 0.03)
    for a in (-1, 1):
        s.plus(quader((a * 1.6, -6.3, 1.05), (0.1, 1.5, 0.16), dreh("x", 0.65)), HOLZ)
    return s


def packwagen():
    """Kleiner Wagen mit Plane, 12 lang (X), 8 tief, 8,8 hoch, vollgestopft mit Kisten."""
    s = Skulptur((-6.9, -4.7, 0), (6.9, 4.7, 9.6), 0.06)
    for y in (-3.9, 3.9):
        for z in (2.4, 3.2, 4.0):
            kiste(s, (-6, 6), (y - 0.1, y + 0.1), (z - 0.36, z + 0.36), (HOLZ, BLAU)[int(z * 10) % 2], 0.03, dreh("y", 0.01 * np.sin(z * 9 + y)))
        for x in (-5.5, 0, 5.5):
            kiste(s, (x - 0.14, x + 0.14), (y - 0.25, y + 0.25), (1.8, 4.6), EISEN)
    for x in (-5.9, 5.9):
        kiste(s, (x - 0.1, x + 0.1), (-3.9, 3.9), (2.0, 4.3), HOLZ, 0.03)
    kiste(s, (-6, 6), (-3.9, 3.9), (1.7, 2.1), HOLZ)

    def plane(p):
        w = 8.6 - 0.25 * np.cos(p[..., 0] * np.pi / 2.0) ** 2
        r = (np.abs(p[..., 1] / 4.1) ** 2.6 + np.abs(np.maximum(p[..., 2] - 4.2, 0) / (w - 4.2)) ** 2.6) ** (1 / 2.6)
        riss = np.hypot((p[..., 0] - 2.4) * 1.0, (p[..., 2] - 5.9) * 0.6) - 0.9 + 0.5 * rauschen(p, 1.0, 220)
        return np.maximum(np.maximum(np.abs(r - 1) * 3.4 - 0.13, np.maximum(4.2 - p[..., 2], np.abs(p[..., 0]) - 6.3)), np.where(p[..., 1] < 0, -riss, -9))

    s.plus(frei(plane, (-6.5, -4.4, 4.1), (6.5, 4.4, 8.8)), TUCHC)
    for x, y, z, b in ((-4, 1, 3.3, 1.2), (3.6, -1.5, 3.4, 1.3), (4.1, 1.7, 3.2, 1.1), (1.4, 0.4, 3.0, 0.9), (2.6, -0.7, 5.3, 0.85)):
        s.plus(quader((x, y, z), (b, b, b), dreh("z", x), 0.05), HOLZ)
    for x in (-4, 4):
        for y in (-4.3, 4.3):
            o = np.array([x, y, 1.45])
            s.plus(reif(o, 1.3, 0.16, LIEGEND), HOLZ)
            s.plus(scheibe(o, 0.3, 0.3, LIEGEND, 0.05), EISEN)
            for j in range(8):
                w = j * np.pi / 4
                s.plus(stab(o, o + [np.cos(w) * 1.3, 0, np.sin(w) * 1.3], 0.1), HOLZ)
        s.plus(stab((x, -4.3, 1.45), (x, 4.3, 1.45), 0.14), EISEN)
    return s


def feuerstelle():
    """Erloschenes Lagerfeuer mit Kessel am Dreibein. 4 breit."""
    s = Skulptur((-2.3, -2.3, 0), (2.3, 2.3, 5.1), 0.035)
    for j in range(11):
        w = j * 2 * np.pi / 11
        g = 0.3 + 0.14 * zufall(j, 2)
        s.plus(ellipsoid((np.cos(w) * 1.55, np.sin(w) * 1.55, 0.18), (g * 1.2, g, g * 0.85), dreh("z", j)), EISEN)
    s.plus(ellipsoid((0, 0, 0.0), (1.3, 1.3, 0.22)), DUNKEL)
    for j in range(6):
        w = j * 1.05
        s.plus(stab((np.cos(w) * 1.15, np.sin(w) * 1.15, 0.2), (-np.cos(w) * 0.3, -np.sin(w) * 0.3, 0.65), 0.14, 0.1), HOLZ)
    for j in range(3):
        w = j * 2.094 + 0.4
        s.plus(stab((np.cos(w) * 2.0, np.sin(w) * 2.0, 0), (-np.cos(w) * 0.12, -np.sin(w) * 0.12, 4.9), 0.09), HOLZ)
    s.plus(stab((0, 0, 4.6), (0, 0, 2.9), 0.04), EISEN)
    s.plus(drehteil([(1.35, 0.5), (1.5, 0.72), (1.9, 0.85), (2.3, 0.72), (2.4, 0.8), (2.5, 0.78)]), DUNKEL)
    s.minus(drehteil([(1.7, 0.6), (2.6, 0.66)]), DUNKEL)
    s.plus(reif((0, 0, 2.4), 0.72, 0.045, LIEGEND, (1, 0.75)), EISEN)
    return s


def kistenstapel():
    """Kisten, Fass und Säcke, 5 breit, 4,6 hoch."""
    s = Skulptur((-2.9, -2.1, 0), (2.9, 2.0, 5.0), 0.04)

    def truhe(o, h, w, art):
        m = dreh("z", w)
        o = np.asarray(o, float)
        s.plus(quader(o, np.array(h) * 0.94, m, 0.02), art)
        for z in np.linspace(-h[2], h[2], 4)[1:-1]:
            s.minus(quader(o + [0, 0, z], (h[0], h[1], 0.03), m))
        for a in (-1, 1):
            for z in (-1, 1):
                s.plus(quader(o + m @ np.array([0, a * h[1] * 0.96, z * h[2] * 0.85]), (h[0], 0.08, 0.14), m, 0.02), HOLZ)
            for b in (-1, 1):
                s.plus(quader(o + m @ np.array([a * h[0] * 0.92, b * h[1] * 0.96, 0]), (0.14, 0.09, h[2]), m, 0.02), HOLZ)

    truhe((-1.2, 0.2, 1.1), (1.25, 1.2, 1.1), 0.12, HOLZ)
    truhe((-1.0, 0.3, 3.0), (0.95, 0.9, 0.75), -0.3, BLAU)
    truhe((1.5, 0.9, 0.75), (0.85, 0.8, 0.75), 0.5, ROT)
    s.plus(drehteil([(0, 0.62), (0.9, 0.82), (1.1, 0.83), (2.1, 0.64), (2.15, 0.55)], mitte=(1.5, -0.95)), HOLZ)
    for z, r in ((0.35, 0.72), (1.75, 0.73)):
        s.plus(reif((1.5, -0.95, z), r, 0.06), EISEN)
    s.plus(ellipsoid((1.6, 0.9, 1.95), (0.75, 0.6, 0.55)), TUCHC)
    s.plus(ellipsoid((-1.0, 0.1, 4.05), (0.36, 0.16, 0.5), dreh("x", -1.0)), ZAHN)
    return s


def gras():
    """Büschel aus breiten, flachen Halmen, 2,6 breit."""
    s = Skulptur((-1.6, -1.6, 0), (1.6, 1.6, 1.6), 0.02)
    rnd = np.random.default_rng(8)
    for j in range(46):
        w, r = rnd.uniform(0, 6.28), rnd.uniform(0, 0.7)
        o = np.array([np.cos(w) * r, np.sin(w) * r, 0])
        l, k = rnd.uniform(0.6, 1.4), rnd.uniform(0.2, 0.75)
        d = np.array([np.cos(w), np.sin(w), 0])
        s.plus(zug(Kurve([o, o + d * k * 0.3 + [0, 0, l * 0.6], o + d * k + [0, 0, l]], [0.05, 0.042, 0.015], [0.026, 0.024, 0.015])), GRUEN if j % 4 else HOLZ)
    return s


def maskenleine():
    """Wäscheleine 12 lang mit Masken und Tüchern zwischen zwei Stangen."""
    s = Skulptur((-6.3, -0.6, 0), (6.3, 0.6, 7.3), 0.035)
    durch = lambda x: 6.9 - 0.9 * (1 - (x / 6) ** 2)
    for a in (-1, 1):
        s.plus(stab((a * 6.1, 0, 0), (a * 6, 0, 7.2), 0.12), HOLZ)
    s.plus(zug(Kurve([(x, 0, durch(x)) for x in np.linspace(-6, 6, 13)], 0.05)), ZAHN)
    for j, x in enumerate((-4.9, -3.5, -1.9, -0.5, 1.0, 2.5, 3.8, 5.0)):
        z = durch(x)
        if j in (1, 5):
            h = 2.2
            s.plus(frei(lambda p, x=x, z=z, h=h, j=j: np.maximum(np.abs(p[..., 1] - 0.12 * np.sin(p[..., 0] * 7 + j)) * 0.75 - 0.07, np.maximum(np.abs(p[..., 0] - x) - 0.75, np.maximum(p[..., 2] - z - 0.06, z - h - 0.2 * np.sin(p[..., 0] * 4) - p[..., 2]))), (x - 0.8, -0.4, z - h - 0.3), (x + 0.8, 0.4, z + 0.1)), TUCHR if j == 1 else TUCHC)
            continue
        l = 0.25 + 0.35 * zufall(j, 6)
        s.plus(stab((x, 0, z), (x, 0, z - l), 0.045), DUNKEL)
        o = np.array([x, 0, z - l - 0.6])
        m = dreh("z", (zufall(j, 3) - 0.5) * 1.1) @ dreh("y", (zufall(j, 2) - 0.5) * 0.4)
        q = lambda a, b, c: o + m @ np.array([a, b, c])
        s.plus(ellipsoid(o, (0.5, 0.22, 0.68), m), (ZAHN, ROSA, CREME)[j % 3])
        for a in (-1, 1):
            s.minus(ellipsoid(q(a * 0.19, -0.2, 0.15), (0.12, 0.3, 0.09), m), DUNKEL)
        k = 0.1 if j % 2 else -0.1
        s.minus(zug(Kurve([q(-0.26, -0.2, -0.25 + k), q(0, -0.24, -0.25 - k), q(0.26, -0.2, -0.25 + k)], 0.055, 0.1, (0, 0, 1))), DUNKEL)
        s.plus(ellipsoid(q(0, -0.22, -0.02), (0.07, 0.12, 0.16), m), (ZAHN, ROSA, CREME)[j % 3], 0.03)
    return s
