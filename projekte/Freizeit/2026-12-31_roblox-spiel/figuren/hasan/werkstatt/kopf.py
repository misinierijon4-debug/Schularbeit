"""Kopf: Holzmaske nach Gesicht.png, Klappkiefer, Zähne, Haare, Hut und das zweite Gesicht hinten."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates

from netz import *

S = 0.782  # Größe der Maske gegenüber den Einheiten des Bildes
MITTE = V(0, 6.97, 0.11)
KIPPEN = R(3, -3, -7) * 0.9  # Drehung und Maßstab des Kopfes
KIEFER = MITTE + KIPPEN @ V(0, -0.2, 0.1)  # Scharnier des Unterkiefers
AUGE = V(0.417, 0.004)

# Landmarken in Bildpunkten von Gesicht.png
LIPPE_OBEN = [(365, 873), (378, 890), (400, 912), (450, 937), (500, 951), (550, 961), (600, 975), (627, 981), (655, 975), (700, 957), (750, 951), (800, 935), (840, 912), (868, 888), (890, 871)]
LIPPE_UNTEN = [(365, 875), (380, 905), (415, 940), (455, 975), (500, 1003), (550, 1020), (600, 1025), (660, 1023), (720, 1010), (770, 987), (815, 955), (850, 922), (876, 890), (890, 873)]
AUGEN = [
    [(330, 645), (350, 627), (385, 612), (425, 608), (465, 611), (500, 624), (530, 642), (545, 655), (547, 666), (520, 669), (485, 674), (440, 679), (395, 674), (360, 662)],
    [(708, 664), (712, 652), (740, 632), (775, 615), (815, 609), (855, 611), (890, 622), (918, 636), (935, 647), (915, 658), (880, 672), (840, 679), (795, 676), (750, 667)],
]
RISS = [(803, 350), (809, 455), (823, 480), (850, 525), (860, 560), (880, 600), (900, 670), (905, 700), (935, 755), (950, 780), (958, 810), (971, 840), (960, 890), (948, 925), (925, 965), (895, 992), (860, 1020), (835, 1055), (826, 1090), (812, 1122), (775, 1190)]
RISS2 = [(735, 392), (770, 425), (803, 445)]
RISS3 = [(828, 955), (820, 1000), (826, 1030), (835, 1055)]
KLAMMERN = [(811, 456, 20), (861, 556, 18), (944, 773, 14), (832, 1070, -8)]
ZAEHNE = [(469, 512, 951, 990), (513, 561, 957, 1006), (562, 625, 966, 1016), (627, 691, 966, 1016), (692, 741, 957, 1005), (742, 783, 949, 988)]
KRATZER = [[(372, 438), (430, 452), (520, 492)], [(352, 462), (420, 480), (505, 520)], [(395, 420), (455, 430), (528, 458)]]

_rand = np.random.default_rng(5)


def px(x, y):
    """Bildpunkt -> Maskenkoordinaten in Studs"""
    return (np.asarray(x, float) - 627) / 463 * S, (644 - np.asarray(y, float)) / 506 * S


def nach_px(x, y):
    return 627 + np.asarray(x) / S * 463, 644 - np.asarray(y) / S * 506


def _flaeche(poly, n=1254):
    b = Image.new("L", (n, n), 0)
    ImageDraw.Draw(b).polygon([(float(a), float(c)) for a, c in poly], fill=255)
    return np.asarray(b) > 127


def _abstand(m):
    """Abstand zum Rand in Studs, innen negativ"""
    d = (distance_transform_edt(~m) - distance_transform_edt(m)) / 485 * S
    return gaussian_filter(d, 1.2)


def _linie(p, n=1254):
    b = Image.new("L", (n, n), 0)
    ImageDraw.Draw(b).line([(float(a), float(c)) for a, c in p], fill=255, width=1)
    return distance_transform_edt(np.asarray(b) < 127) / 485 * S


def bild_lesen():
    roh = np.asarray(Image.open(Path(__file__).with_name("Gesicht.png")).convert("RGB")).astype(float) / 255
    return roh


ROH = bild_lesen()
HELL = ROH @ [0.3, 0.59, 0.11]
PY, PX = np.mgrid[0:1254, 0:1254].astype(float)
GX, GY = (PX - 627) / 463, (644 - PY) / 506  # Einheiten des Bildes
D_AUGE = np.minimum(*[_abstand(_flaeche(a)) for a in AUGEN])
D_MUND = _abstand(_flaeche(LIPPE_OBEN + LIPPE_UNTEN[::-1]))
SCHLITZ_L = [(365, 875), (381, 915), (386, 960), (392, 1010), (397, 1060), (404, 1130), (410, 1254)]
SCHLITZ_R = [(890, 873), (884, 905), (879, 960), (873, 1010), (868, 1060), (860, 1130), (852, 1254)]
D_KIEFER = _abstand(_flaeche(LIPPE_UNTEN + SCHLITZ_R + SCHLITZ_L[::-1]))
D_RISS = np.minimum(np.minimum(_linie(RISS), _linie(RISS3)), _linie(RISS2) + 0.004)
D_KRATZ = np.minimum.reduce([_linie(k) for k in KRATZER])


def _relief():
    """Höhe der Maske (Studs, nach vorn) für jeden Bildpunkt"""
    prof = np.array([(-1.19, 0.05, 0.38, 0.44), (-1.145, 0.16, 0.37, 0.50), (-1.109, 0.27, 0.32, 0.615), (-1.00, 0.455, 0.225, 0.729), (-0.854, 0.63, 0.118, 0.77), (-0.645, 0.772, 0.043, 0.817), (-0.37, 0.858, 0.009, 0.858), (-0.136, 0.885, 0.002, 0.868), (0.10, 0.913, -0.015, 0.868), (0.37, 0.929, -0.049, 0.90), (0.60, 0.922, -0.051, 0.888), (0.88, 0.80, -0.049, 0.74), (1.06, 0.6, -0.03, 0.56), (1.2, 0.1, 0, 0.1)])
    rx, mid, f = (np.interp(GY, prof[:, 0], prof[:, i]) for i in (1, 2, 3))
    q = np.clip(np.abs(GX) / rx, 0, 1)
    h = mid + (f - mid) * (1 - q**2.35) ** (1 / 2.15)
    x, y = PX, PY

    def huegel(cx, cy, w, k, mal=1.0, dreh=0.0):
        a = np.radians(dreh)
        u, v = (x - cx) * np.cos(a) + (y - cy) * np.sin(a), -(x - cx) * np.sin(a) + (y - cy) * np.cos(a)
        return mal * np.exp(-((u / w) ** 2) - (v / k) ** 2)

    # Nase: Rücken, Spitze, Flügel, Nasenlöcher
    breite = np.interp(y, [560, 640, 740, 820, 875], [26, 24, 34, 47, 40])
    ruecken = np.interp(y, [540, 600, 660, 740, 810, 845, 872, 895], [0, 0.05, 0.10, 0.17, 0.235, 0.235, 0.12, 0]) * np.exp(-(np.abs(x - 627) / breite) ** 2.3 * 0.9)
    h += ruecken + huegel(560, 822, 34, 32, 0.115) + huegel(695, 822, 34, 32, 0.115)
    h -= huegel(575, 860, 20, 9, 0.10, 12) + huegel(679, 860, 20, 9, 0.10, -12)
    # Augenhöhlen und Lider
    h -= huegel(430, 640, 125, 52, 0.135) + huegel(824, 640, 125, 52, 0.135)
    h -= huegel(563, 640, 34, 60, 0.05) + huegel(692, 640, 34, 60, 0.05)
    h += 0.045 * np.exp(-(((D_AUGE - 0.018) / 0.014) ** 2)) * (D_AUGE > -0.01)
    # Brauenwulst
    for s, m in ((-1, 420), (1, 835)):
        bogen = 545 + 0.0011 * (x - m) ** 2 - s * 0.05 * (x - m)
        h += 0.075 * np.exp(-(((y - bogen) / 30) ** 2)) * np.exp(-(((x - m) / 130) ** 4))
    # Wangen, Mundwinkel, Lippen, Kinn
    h += huegel(345, 800, 90, 62, 0.085, -25) + huegel(912, 800, 90, 62, 0.085, 25)
    for cx, s in ((348, 1), (907, -1)):
        h -= huegel(cx, 872, 17, 24, 0.075)
        h += huegel(cx - s * 30, 872, 20, 42, 0.05)
    oben, unten = (np.interp(x, [p[0] for p in L], [p[1] for p in L]) for L in (LIPPE_OBEN, LIPPE_UNTEN))
    lage = weich(355, 440, x) * weich(900, 815, x)
    h += 0.062 * lage * np.exp(-(((y - unten - 20) / 20) ** 2)) + 0.05 * lage * np.exp(-(((y - oben + 13) / 16) ** 2))
    h -= 0.05 * lage * np.exp(-(((y - unten - 58) / 20) ** 2))
    h += huegel(627, 1135, 120, 45, 0.07)
    h -= huegel(627, 900, 14, 40, 0.022)
    h *= S
    # Die Scherbe außerhalb des Risses steht ein wenig vor
    p = np.array(RISS, float)
    scherbe = weich(0, 7, x - np.interp(y, p[:, 1], p[:, 0])) * weich(340, 430, y) * weich(1180, 1080, y)
    h += scherbe * (0.022 + 0.02 * np.exp(-(((y - 740) / 170) ** 2)))
    h -= 0.07 * np.exp(-((D_RISS / (0.007 + 0.003 * np.sin(y * 0.11))) ** 2))
    h -= 0.03 * np.exp(-((D_KRATZ / 0.0075) ** 2))
    fein = HELL - gaussian_filter(HELL, 9)
    return h + np.clip(gaussian_filter(fein, 1.2), -0.25, 0.25) * 0.045 * (D_AUGE > 0.01)


HOEHE = _relief()
RADIUS = np.interp(GY, [-1.17, -1.109, -1.00, -0.854, -0.645, -0.37, -0.136, 0.10, 0.37, 0.60, 0.88, 1.06, 1.2], [0.12, 0.27, 0.455, 0.63, 0.772, 0.858, 0.885, 0.913, 0.929, 0.922, 0.80, 0.6, 0.1]) * S


def _lies(feld, P):
    a, b = nach_px(P[..., 0], P[..., 1])
    return map_coordinates(feld, [np.atleast_1d(b), np.atleast_1d(a)], order=1, mode="nearest").reshape(np.shape(a))


def tiefe(x, y):
    return _lies(HOEHE, np.stack([np.asarray(x, float), np.asarray(y, float)], -1))


def texturen():
    """Farbe und Feinrelief der Maske. Die Züge bleiben, dazu Ruß, Pechtränen und Kratzer."""
    c = ROH.copy()
    grau = (c @ [0.3, 0.59, 0.11])[..., None]
    c = (c * 0.78 + grau * 0.22) * [1.06, 1.05, 1.06]
    c = np.clip(c, 0, 1) ** 1.06
    P = np.stack([PX / 90, PY / 90, PX * 0], -1)
    fleck = weich(0.05, 0.42, rauschen(P, 1.0, 3, 5))[..., None]
    c *= 1 - 0.3 * fleck
    rand = weich(0.17, 0.0, (RADIUS - np.abs(GX) * S))[..., None]
    c *= 1 - 0.55 * rand
    c *= 1 - 0.5 * weich(0.06, 0.0, D_AUGE)[..., None]
    c *= 1 - 0.18 * weich(0.03, 0.0, np.abs(D_KIEFER))[..., None]
    # Die roten Dreiecke kräftig nachziehen: Erkennungszeichen auch im Dunkeln
    rot = weich(0.10, 0.2, ROH[..., 0] - ROH[..., 1]) * weich(0.16, 0.06, ROH[..., 1] - ROH[..., 2]) * (PY > 690) * (PY < 870) * (np.abs(np.abs(PX - 626) - 212) < 80)
    rot = gaussian_filter(rot, 1.5)[..., None]
    c = c * (1 - rot) + c * [1.25, 0.55, 0.6] * rot
    pech = np.zeros(PX.shape)
    tropfen = [(372, 668, 120, 6), (497, 673, 235, 8), (522, 668, 110, 6), (745, 668, 185, 7), (772, 673, 90, 5), (893, 668, 150, 6)]
    tropfen += [(505, 1004, 95, 7), (560, 1022, 150, 9), (640, 1025, 110, 8), (705, 1014, 175, 9), (760, 992, 80, 6)]
    for x0, y0, l, b in tropfen:
        y = np.clip((PY - y0) / l, 0, 1)
        weg = x0 + 7 * np.sin(PY * 0.021 + x0) + 3 * np.sin(PY * 0.07 + x0 * 2)
        d = b * (1.25 - 0.75 * y) + 2.5 * np.exp(-(((y - 0.96) / 0.05) ** 2))
        pech = np.maximum(pech, weich(d + 2.5, d - 2, np.abs(PX - weg)) * (PY > y0 - 8) * weich(y0 + l, y0 + l - 9, PY) * (0.95 - 0.35 * y))
    c = c * (1 - 0.9 * pech[..., None]) + np.array([0.035, 0.018, 0.014]) * 0.9 * pech[..., None]
    kerbe = np.exp(-((D_KRATZ / 0.008) ** 2))[..., None]
    c = c * (1 - 0.72 * kerbe) + np.array([0.2, 0.11, 0.06]) * 0.5 * kerbe
    c *= 1 - 0.85 * np.exp(-((D_RISS / 0.008) ** 2))[..., None]
    # unter Haar und Hut liegt kein schwarzer Bildhintergrund
    h = np.clip(0.5 + 1.1 * (HELL - gaussian_filter(HELL, 7)) + 0.35 * pech - 0.25 * kerbe[..., 0], 0, 1)
    return np.clip(c, 0, 1), h


def maske(nur_kiefer):
    def f(P):
        h = _lies(HOEHE, P)
        d_rand = np.abs(P[..., 0]) - _lies(RADIUS, P)
        steil = 0.62 + 0.38 * np.sqrt(np.clip(1 - (P[..., 0] / (_lies(RADIUS, P) + 0.02)) ** 2, 0, 1))
        vorne = (P[..., 2] - h) * steil
        dick = 0.1 if nur_kiefer else 0.07
        d = np.maximum(vorne, -(vorne + dick))
        d = np.maximum(d, d_rand * 0.8)
        d = np.maximum(d, -P[..., 2] + 0.12)
        k = _lies(D_KIEFER, P) + 0.006 * rauschen(P, 14, 2, 2)
        if nur_kiefer:
            return np.maximum(np.maximum(d, k + 0.007), -(P[..., 1] + 0.93))
        d = ohne(d, np.minimum(k, _lies(D_MUND, P)) - 0.006, 0.012)
        return ohne(d, _lies(D_AUGE, P) + 0.002, 0.014)

    return f


def zahnreihe(P):
    d = np.full(P.shape[:-1], 9.0)
    for i, (a, b, c, e) in enumerate(ZAEHNE):
        (x0, y0), (x1, y1) = px(a + 1.5, c - 16), px(b - 1.5, e)
        m = V((x0 + x1) / 2, (y0 + y1) / 2, 0)
        m[2] = float(tiefe(m[0], px(0, 940)[1])) - 0.075 - 0.02 * abs(i - 2.5) / 2.5
        d = np.minimum(d, kasten(P, m, ((x1 - x0) / 2, (y0 - y1) / 2, 0.04), 0.022, R(0, 55 * m[0], 2.5 * np.sin(i * 9))))
    return d + 0.004 * rauschen(P, 22, 1, 2)


def gesicht_klein(breite, hoehe, stimmung, mat, dreiecke, saat, dichte=1.0):
    """Gestohlene Maske: leere Augen, je eine andere Grimasse. Blickt nach +z."""
    zz = np.random.default_rng(saat)
    schief = zz.uniform(-0.05, 0.05)

    def f(P):
        q = P / V(breite, hoehe, breite)
        x, y, z = q[..., 0], q[..., 1], q[..., 2]
        r = np.sqrt(np.clip(1 - (x / np.interp(y, [-1, -0.7, 0, 0.5, 1], [0.35, 0.68, 0.96, 1.0, 0.72])) ** 2, 0, 1)) * np.sqrt(np.clip(1 - np.abs(y) ** 2.6, 0, 1))
        h = 0.62 * r
        h = h + 0.2 * np.exp(-((x / 0.13) ** 2)) * np.interp(y, [-0.34, -0.2, 0.15, 0.4], [0, 1, 0.5, 0])
        h = h + 0.07 * np.exp(-(((y - 0.42 + 0.18 * np.abs(x) * stimmung) / 0.09) ** 2)) * (np.abs(x) < 0.75)
        h = h + 0.08 * np.exp(-(((np.abs(x) - 0.5) / 0.2) ** 2) - ((y + 0.16) / 0.17) ** 2)
        vorne = (z - h) * 0.72
        d = np.maximum(np.maximum(vorne, -(vorne + 0.16)), np.sqrt((x / 1.0) ** 2 + np.abs(y) ** 2.2) - 1)
        for s in (-1, 1):
            ey = 0.16 + s * schief
            a = np.sqrt(((x - s * 0.4) / 0.23) ** 2 + ((y - ey + stimmung * s * 0.28 * (x - s * 0.4)) / 0.115) ** 2) - 1
            d = ohne(d, a * 0.11, 0.05)
        mitte = -0.52 - stimmung * 0.5 * (0.13 - x * x)
        offen = 0.16 if stimmung == 0 else 0.055
        m = np.maximum(np.abs(y - mitte) - offen * np.sqrt(np.clip(1 - (x / (0.2 if stimmung == 0 else 0.5)) ** 2, 0, 1)), np.abs(x) - (0.2 if stimmung == 0 else 0.5))
        d = ohne(d, m, 0.04)
        d = ohne(d, np.abs(x - 0.28 - 0.12 * np.sin(y * 9 + saat)) - 0.012 * (y > 0.1), 0.03)
        return d * breite

    skulptur(f, (-breite * 1.05, -hoehe * 1.05, -breite * 0.3), (breite * 1.05, hoehe * 1.05, breite * 1.0), breite / 34, mat, dreiecke, dichte=dichte)
    kugel((0, 0, breite * 0.1), (breite * 0.72, hoehe * 0.7, breite * 0.2), "leer", 8, 4, fein=1, dichte=0.3)


def haarlocke(wurzel, richtung, laenge, breite, biegung, mat="haar", aussen=None):
    a = np.array(wurzel, float)
    d = eins(richtung)
    b = np.array(biegung, float)
    p = [a, a + d * laenge * 0.35 + b * 0.25, a + d * laenge * 0.72 + b * 0.7, a + d * laenge + b * 1.25]
    rohr(p, [(breite * 0.7, breite * 0.3), (breite, breite * 0.38), (breite * 0.66, breite * 0.26), (0.004, 0.004)], mat, 4, 4, 5, (0, 0), vorn=(a[0] * 0.8, 0.25, 1) if aussen is None else aussen, dichte=0.8, extra=lambda w, t, l: 0.1 * breite * np.sin(w * 5) * (1 - t))


def kopf():
    with teil("Kopf", "Kopf"), bei(MITTE, KIPPEN):
        skulptur(maske(False), (-0.77, -0.95, 0.1), (0.77, 0.96, 0.95), 0.0078, "gesicht", 4000, dichte=2.0)
        skulptur(zahnreihe, (-0.3, -0.62, 0.3), (0.3, -0.36, 0.8), 0.006, "zahn", 420, dichte=1.5)
        # zweite Zahnreihe: schiefe Splitter tief im Rachen
        for i in range(9):
            x = (i - 4) * 0.072
            z = 0.47 - 1.1 * x * x
            rohr([(x, -0.33, z), (x * 0.95 + _rand.uniform(-0.01, 0.01), -0.47, z + 0.015), (x * 0.9, -0.56 - 0.05 * (i % 2), z + 0.05)], [0.026, 0.02, 0.002], "zahn", 5, 2, 3, (0, 0))

        # Schädel: verkohltes Holz, hinter Augen und Mund ausgehöhlt
        def schaedel(P):
            d = ellipsoid(P, (0, 0.1, -0.1), (0.68, 0.84, 0.6))
            d = vereint(d, kapsel(P, (0, -0.35, -0.12), (0, -0.62, -0.1), 0.25, 0.19), 0.15)
            d = ohne(d, ellipsoid(P, (0, -0.5, 0.45), (0.42, 0.3, 0.42)), 0.04)
            for s in (-1, 1):
                d = ohne(d, ellipsoid(P, (s * 0.33, 0.0, 0.5), (0.22, 0.15, 0.3)), 0.03)
            for s in (-1, 1):
                d = np.minimum(d, ellipsoid(P, (s * 0.41, -0.48, 0.2), (0.07, 0.22, 0.11)))
            return np.maximum(d, P[..., 2] - 0.5)

        skulptur(schaedel, (-0.72, -0.85, -0.74), (0.72, 0.96, 0.54), 0.022, "leer", 560, dichte=0.35)
        # Ohren
        for s in (-1, 1):

            def ohr(P, s=s):
                q = (P - V(s * 0.775, -0.13, 0.13)) @ R(0, s * 22, -s * 8)
                d = ellipsoid(q, (0, 0.03, 0), (0.1, 0.2, 0.062))
                d = vereint(d, ellipsoid(q, (-s * 0.015, -0.15, 0.01), (0.055, 0.065, 0.05)), 0.03)
                d = ohne(d, ellipsoid(q, (-s * 0.012, 0.045, 0.06), (0.06, 0.13, 0.045)), 0.02)
                return vereint(d, kapsel(q, (-s * 0.02, -0.05, 0.02), (s * 0.02, 0.1, 0.025), 0.016), 0.02)

            x0, x1 = sorted((s * 0.62, s * 0.93))
            skulptur(ohr, (x0, -0.45, 0.0), (x1, 0.17, 0.3), 0.009, "gesicht", 260, dichte=1.3)
        # Klammern über dem Riss
        for x, y, w in KLAMMERN[:3]:
            a, b = px(x, y)
            z = float(np.max(tiefe(a + np.linspace(-0.04, 0.04, 5), b + 0 * np.linspace(0, 1, 5))))
            with bei((a, b, z + 0.004), R(0, 50 * a, w)):
                rohr([(-0.058, 0, -0.06), (-0.055, 0, 0.012), (0.055, 0, 0.012), (0.058, 0, -0.06)], (0.017, 0.012), "gold", 5, 3, 3, (0, 0), vorn=(0, 1, 0), gerade=True, dichte=1.3)
        # Haare: kurze, schwere Strähnen wie im Bild, in zwei Lagen
        for lage in range(2):
            for i in range(17):
                x = (i - 8 + 0.5 * lage) * 0.079
                y = 0.63 - 0.55 * x * x + _rand.uniform(-0.02, 0.02)
                l = _rand.uniform(0.2, 0.34) + 0.06 * lage * (1 - abs(x))
                z = float(tiefe(x, y - 0.12)) + 0.012 - 0.012 * lage
                schraeg = -0.35 + _rand.uniform(-0.45, 0.45) - 0.4 * x
                haarlocke((x, y, z), (schraeg, -1, 0.12), l, 0.042 + 0.012 * (i % 3 == 0), (0.09 * np.sign(schraeg + 0.1), 0, -0.03))
        for s in (-1, 1):
            for i in range(8):
                z = 0.36 - i * 0.085
                x = s * (0.70 + 0.035 * np.sin(1 + i * 0.5))
                haarlocke((x, 0.5, z), (s * 0.04, -1, 0.3), 0.3 + 0.16 * (i > 3) + _rand.uniform(-0.04, 0.05), 0.058, (s * 0.015, 0, -0.05), aussen=(s, 0.1, 0.25 * z))

        def hinterkopf(P):
            d = ellipsoid(P, (0, 0.16, -0.16), (0.75, 0.78, 0.63))
            w = np.arctan2(P[..., 0], -P[..., 2])
            d = d - 0.022 * np.abs(np.sin(w * 9 + 2.2 * rauschen(P, 2.2, 1, 2))) * weich(0.9, 0.2, P[..., 1])
            return np.maximum(d, P[..., 2] - 0.17 - 0.06 * np.abs(np.sin(P[..., 1] * 17)))

        skulptur(hinterkopf, (-0.82, -0.68, -0.84), (0.82, 1.0, 0.26), 0.018, "haar", 760, dichte=0.7, muster=lambda p: np.stack([0.75 * np.arctan2(p[:, 0], 0.02 - p[:, 2]), p[:, 1], 0 * p[:, 0]], 1))
        for i in range(13):
            w = (i - 6) * 0.24
            haarlocke((0.66 * np.sin(w), -0.22 - 0.05 * np.cos(w * 3), -0.16 - 0.55 * np.cos(w)), (0.1 * np.sin(w), -1, 0.05), _rand.uniform(0.3, 0.55), 0.085, (_rand.uniform(-0.06, 0.06), 0, 0.05), aussen=(np.sin(w), 0.1, -np.cos(w)))
        # Das zweite Gesicht: eine gestohlene Maske, die nach hinten schaut
        with bei((0.02, 0.0, -0.66), R(6, 180, 8)):
            gesicht_klein(0.42, 0.52, 0, "bemalt_weiss", 760, 4, dichte=1.1)
        # Lederriemen halten beide Masken
        for y, kipp in ((0.3, 4), (-0.3, -7)):
            r = np.linspace(-1.95, 1.95, 15)
            punkte = [(0.765 * np.sin(a) * (1 if y > 0 else 0.94), y + 0.03 * np.sin(a * 2), -0.16 - 0.655 * np.cos(a)) for a in r]
            with bei((0, 0, 0), R(0, 0, kipp)):
                rohr(punkte, (0.05, 0.016), "leder_braun", 4, 14, 4, (0, 0), vorn=(np.sin(r[0]), 0, -np.cos(r[0])), dichte=0.8)
        # Hals: gedrechselte Wirbel mit Seil
        for i in range(3):
            kugel(V(0, -0.86 + 0.19 * i, 0.02 - 0.05 * i), (0.19, 0.115, 0.19), "holz_dunkel", 10, 4, dichte=0.7)
        hut()
    with teil("Glut", "Glut"), bei(MITTE, KIPPEN):
        x, y = AUGE * S
        kugel((x, y, float(tiefe(x + 0.2, y)) - 0.02), 0.041, "gold", 12, 8, fein=1)
    with teil("Kiefer", "Kopf"), bei(MITTE, KIPPEN):
        skulptur(maske(True), (-0.5, -0.95, 0.1), (0.5, -0.4, 0.9), 0.0078, "gesicht", 1100, dichte=2.0)
        x, y, w = KLAMMERN[3]
        a, b = px(x, y)
        with bei((a, b, float(tiefe(a, b)) + 0.02), R(12, 50 * a, w)):
            rohr([(-0.055, 0, -0.05), (-0.052, 0, 0.012), (0.052, 0, 0.012), (0.055, 0, -0.05)], (0.017, 0.012), "gold", 5, 3, 3, (0, 0), vorn=(0, 1, 0), gerade=True, dichte=1.3)
        # Splitterzähne, die erst beim Aufklappen sichtbar werden
        for i in range(13):
            x = (i - 6) * 0.052
            z = 0.575 - 1.25 * x * x
            y0 = -0.62 + 0.9 * x * x
            l = 0.17 + 0.07 * (i % 2) + _rand.uniform(-0.02, 0.03)
            rohr([(x, y0, z - 0.01), (x + _rand.uniform(-0.012, 0.012), y0 + l * 0.6, z - 0.035), (x * 0.97, y0 + l, z - 0.03)], [0.029, 0.02, 0.0015], "zahn", 5, 2, 3, (0, 0), dichte=1.2)

        # Zahnfleisch und Boden des Kiefers
        def boden(P):
            d = ellipsoid(P, (0, -0.68, 0.25), (0.41, 0.15, 0.36))
            return np.maximum(d, -(P[..., 2] - 0.02))

        skulptur(boden, (-0.45, -0.86, 0.0), (0.45, -0.5, 0.65), 0.018, "leer", 160, dichte=0.35)
        for s in (-1, 1):  # Scharnierarme
            rohr([(s * 0.43, -0.6, 0.35), (s * 0.5, -0.4, 0.22), (s * 0.5, -0.2, 0.12)], (0.03, 0.045), "eisen", 5, 2, 3, dichte=0.5)


def hut():
    with bei((-0.02, 0.655, -0.1), R(-5, 0, 7)):

        def krempe(a, v, p):
            welle = 0.10 * np.sin(2 * a + 0.3) - 0.045 * np.cos(3 * a - 0.3) + 0.02 * np.sin(7 * a)
            weit = weich(0.6, 1.0, np.hypot(p[..., 0], p[..., 2]))
            riss = np.exp(-(((a + 1.0) / 0.12) ** 2)) * weich(0.75, 1.0, np.hypot(p[..., 0], p[..., 2])) * 0.2
            q = p.copy()
            q[..., 1] += welle * weit
            q[..., 0] *= 1 - riss
            q[..., 2] *= 1 - riss
            return q

        drehteil([(-0.012, 0.6, 0.6), (-0.02, 0.8, 0.76), (-0.012, 0.99, 0.9), (0.012, 1.005, 0.915), (0.03, 0.985, 0.895), (0.022, 0.8, 0.76), (0.03, 0.64, 0.62)], "filz", 30, deckel=(0, 0), extra=krempe, dichte=0.9)
        drehteil([(-0.006, 1.0, 0.91), (0.02, 1.012, 0.92), (0.03, 0.99, 0.9)], "borte", 30, deckel=(0, 0), extra=krempe, fein=3, dichte=0.8)

        def knick(a, v, p):
            q = p.copy()
            y = p[..., 1]
            stauch = 0.05 * np.sin(y * 21) * weich(0.2, 0.5, y) * (0.6 + 0.4 * np.cos(a + 0.8))
            delle = 0.17 * np.exp(-(((a + 0.5) / 0.4) ** 2) - ((y - 0.55) / 0.17) ** 2)
            f = 1 + stauch - delle + 0.02 * np.sin(5 * a + y * 7)
            q[..., 0] = p[..., 0] * f - 0.16 * weich(0.1, 0.95, y) * y
            q[..., 2] = p[..., 2] * f - 0.07 * y
            q[..., 1] = y * (1 - 0.1 * weich(0.3, 0.9, y)) + 0.06 * p[..., 0] * weich(0.3, 0.9, y)
            zacke = 0.05 * (np.abs((a * 3.5) % 2 - 1) - 0.5) + 0.05 * np.sin(a * 3.1)
            q[..., 1] += zacke * weich(0.8, 0.9, y)
            return q

        drehteil([(0, 0.645, 0.625), (0.1, 0.645, 0.625), (0.24, 0.6, 0.585), (0.36, 0.595, 0.58), (0.47, 0.555, 0.545), (0.58, 0.575, 0.565), (0.68, 0.56, 0.55), (0.78, 0.6, 0.585), (0.84, 0.62, 0.605)], "filz", 30, deckel=(0, 0), extra=knick)
        drehteil([(0.84, 0.615, 0.6), (0.68, 0.535, 0.525), (0.45, 0.48, 0.47)], "leer", 14, deckel=(0, 1), extra=knick, fein=2, dichte=0.3)
        drehteil([(0.02, 0.655, 0.635), (0.03, 0.67, 0.65), (0.1, 0.668, 0.648), (0.2, 0.655, 0.635), (0.21, 0.635, 0.615)], "band", 30, deckel=(0, 0), extra=knick)
        # abgerissener Deckel, steht halb offen wie ein Maul
        with bei((-0.15, 0.715, -0.66), R(-19, 0, 5)):

            def deckel(a, v, p):
                q = p.copy()
                r = np.hypot(p[..., 0], p[..., 2])
                q[..., 1] += 0.05 * np.sin(2 * a) * r - 0.06 * np.exp(-((r / 0.35) ** 2)) + 0.05 * (np.abs((a * 3.5 + 1) % 2 - 1) - 0.5) * weich(0.5, 0.68, r)
                q[..., 2] += 0.6
                return q

            drehteil([(-0.02, 0.28), (-0.02, 0.55), (-0.05, 0.63), (0.0, 0.645), (0.02, 0.61), (0.02, 0.32)], "filz", 24, deckel=(1, 1), extra=deckel, dichte=0.8)
        # grobe Naht über die Delle
        for i in range(6):
            a, y = -0.62 + 0.02 * i, 0.3 + 0.085 * i

            def auf(a, y, r=0.66):
                p = V(r * np.sin(a), y, (r - 0.02) * np.cos(a))
                return knick(np.array(a), None, p)

            rohr([auf(a - 0.09, y - 0.02, 0.59), auf(a - 0.03, y, 0.635), auf(a + 0.03, y + 0.01, 0.635), auf(a + 0.1, y + 0.035, 0.59)], 0.011, "seil", 4, 3, 3, (0, 0))
        # Kirmesstern und Eintrittskarten am Hutband
        with bei((0.33, 0.13, 0.575), R(-6, 30, -12)):
            stern(0.13, 0.035, "gold")
            kugel((0, 0, 0.025), (0.035, 0.035, 0.025), "band", 8, 4)
            for i, w in enumerate((14, 31, -3)):
                with bei((0.05 + 0.03 * i, 0.08, -0.03 - 0.008 * i), R(-8, 0, -w)):
                    papier(0.15, 0.34 - 0.04 * i, 0.03)


def stern(r, d, mat, n=5, innen=0.45, **k):
    platte([((r if i % 2 == 0 else r * innen) * np.sin(i * np.pi / n), (r if i % 2 == 0 else r * innen) * np.cos(i * np.pi / n)) for i in range(2 * n)], d, mat, 0.6, **k)


def papier(b, h, welle=0.03, n=2, **k):
    """Abreißkarte, von beiden Seiten sichtbar"""

    def f(u, v):
        return np.stack([(u - 0.5) * b, v * h, welle * np.sin(v * 4 + u)], -1)

    tuch(f, 1, n, "papier", "papier", (0, 0, -9), 0.006, 4, **k)
