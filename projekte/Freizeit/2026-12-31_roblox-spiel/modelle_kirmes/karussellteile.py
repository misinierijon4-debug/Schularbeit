"""Alles am Karussell außer Pferden und Masken: Böden, Mittelsäule mit Orgel, Dach, Giebel, Schriftzug, Gondel.

Viele Teile sind ein Achtel des Kreises. Der Ursprung liegt dann auf der Karussellachse, die Mitte des Achtels bei -Y.
"""
import functools

import numpy as np
from formwerk import *
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import distance_transform_edt

W8 = np.pi / 8  # halber Winkel eines Achtels


def polar(p):
    return np.hypot(p[..., 0], p[..., 1]), np.arctan2(p[..., 0], -p[..., 1])


def frei(f, lo, hi):
    return lambda p: np.asarray(f(p), F), np.asarray(lo, float), np.asarray(hi, float)


def zufall(i, saat=0):
    """Fester Zufallswert 0..1 zu einer ganzen Zahl."""
    a = np.sin(np.asarray(i, float) * 127.1 + saat * 311.7) * 43758.5453
    return a - np.floor(a)


# ---------- Böden ----------
HOLZA, HOLZB, HOLZC, NAGEL, RAND, LACKREST = range(6)


def dielen(kaputt):
    """Achtel des Drehbodens: Dielen, Fugen, Nägel, Laufspuren."""
    s = Skulptur((-5.15, -13.1, -0.46), (5.15, -2.9, 0.1), 0.02)
    saat = 3 if kaputt else 1

    def f(p):
        r, w = polar(p)
        y = -p[..., 1]
        i = np.floor(y / 0.64)
        v = y - (i + 0.5) * 0.64
        stoss = (zufall(i, saat) - 0.5) * 0.9 * y * 0.41
        teil = p[..., 0] > stoss
        zu = zufall(i * 2 + teil, saat + 1)
        oben = (zu - 0.5) * 0.045 + (zufall(i * 2 + teil, 5) - 0.5) * 0.05 * v + 0.012 * rauschen(p * [0.5, 1, 0], 0.5, 31)
        oben = oben - 0.05 * np.clip(rauschen(p * [0.6, 1, 0], 0.17, 33) - 0.9, 0, 1)
        a = np.abs(v) - 0.302 - 0.006 * rauschen(p * [1, 0, 0], 1.0, 30)
        b = np.minimum(np.abs(p[..., 0] - stoss) - 0.016, 9)
        rand = np.maximum(a, -b)
        rand = np.maximum(rand, np.abs(w) * r - r * W8 + 0.012)
        kante = np.clip(rand + 0.035, 0, 1) ** 2 * 8  # Kanten rund getreten
        d = np.maximum(p[..., 2] - oben + kante, rand)
        return np.maximum(np.maximum(d, r - 12.78), np.maximum(3.3 - r, -0.3 - p[..., 2]))

    s.plus(frei(f, s.lo, (5.15, -2.9, 0.1)))
    s.bemale(lambda p: (zufall(np.floor(-p[..., 1] / 0.64) * 2 + (p[..., 0] > (zufall(np.floor(-p[..., 1] / 0.64), saat) - 0.5) * -0.369 * p[..., 1]), 9) * 3).astype(int).clip(0, 2))
    if kaputt:  # eingebrochene Diele
        def loch(p):
            i = np.floor(-p[..., 1] / 0.64)
            x = p[..., 0] - 1.9 + 0.12 * rauschen(p * [0, 1, 0.3], 5, 40)
            return np.where(i == 13, np.maximum(np.abs(x) - 0.85, -0.29 - p[..., 2]), 1)
        s.minus(frei(loch, (0.7, -9.0, -0.3), (3.2, -8.3, 0.1)), HOLZC)
        for x, k in ((1.15, 0.3), (2.6, -0.22)):
            s.plus(quader((x, -8.6, -0.16), (0.42, 0.11, 0.045), dreh("y", k) @ dreh("z", 0.1)), HOLZB)
    # Unterbau und Achtel-Fuge
    s.plus(frei(lambda p: np.maximum(np.maximum(polar(p)[0] - 12.8, 3.3 - polar(p)[0]), np.maximum(np.abs(polar(p)[1]) * polar(p)[0] - polar(p)[0] * W8, np.abs(p[..., 2] + 0.36) - 0.07)), s.lo, (5.15, -2.9, 0)), HOLZC)
    # Messingrand mit Profil
    def rand(p):
        r, w = polar(p)
        a = np.maximum(np.abs(r - 12.89) - 0.09, np.abs(p[..., 2] + 0.19) - 0.215)
        b = np.hypot(r - 12.96, p[..., 2] + 0.06) - 0.05
        return np.maximum(np.minimum(a, b), np.abs(w) * r - r * W8 + 0.006)
    s.plus(frei(rand, (-5.1, -13.1, -0.45), (5.1, -11.7, 0.1)), RAND)
    # Nägel, in drei Reihen auf den Balken
    for i in range(6, 20):
        y = (i + 0.5) * 0.64
        for w in (-0.345, 0.0, 0.345):
            for q in (-0.17, 0.17):
                n = np.array([np.tan(w) * y + (zufall(i, 7 + q) - 0.5) * 0.05, -y - q, 0.004])
                if np.hypot(*n[:2]) < 12.7 and not (kaputt and i == 13 and w >= 0):
                    s.minus(ellipsoid(n + [0, 0, 0.03], (0.055, 0.055, 0.055)), None, 0.02)
                    s.plus(scheibe(n, 0.036, 0.014), NAGEL)
    return s


def podest(nr):
    """Achtel der festen Stufe rundherum, mit strahlenförmigen Brettern und Messingkante."""
    s = Skulptur((-6.1, -15.95, -0.46), (6.1, -11.9, 0.08), 0.02)
    n = 19

    def f(p):
        r, w = polar(p)
        t = (w / W8 + 1) / 2 * n
        i = np.floor(t)
        u = (t - i - 0.5) * 2 * W8 / n * r
        halb = W8 / n * r - 0.014
        oben = (zufall(i, nr) - 0.5) * 0.035 + 0.01 * rauschen(p * [1, 1, 0], 0.6, 41) + (zufall(i, nr + 3) - 0.5) * 0.06 * u
        rand = np.abs(u) - halb
        kante = np.clip(rand + 0.03, 0, 1) ** 2 * 9
        rille = np.minimum(rand, p[..., 2] + 0.11)  # Fuge nur als Rille: ein durchgehender Spalt zerfranst im Raster
        rille = np.maximum(rille, np.abs(w) * r - r * W8 + 0.006)
        d = np.maximum(np.maximum(p[..., 2] - oben + kante, rille), np.maximum(r - 15.5, 12.95 - r))
        return np.maximum(d, -0.3 - p[..., 2])

    s.plus(frei(f, s.lo, (6.1, -11.9, 0.08)))
    s.bemale(lambda p: (zufall(np.floor((polar(p)[1] / W8 + 1) / 2 * n), nr + 9) * 3).astype(int).clip(0, 2))

    def stufe(p):
        r, w = polar(p)
        z = p[..., 2]
        nase = np.maximum(np.abs(r - 15.62) - 0.13, np.abs(z + 0.045) - 0.05) - 0.015
        wulst = np.hypot(r - 15.72, z + 0.06) - 0.06
        return np.maximum(np.minimum(nase, wulst), np.abs(w) * r - r * W8 + 0.005)

    def wand(p):
        r, w = polar(p)
        z = p[..., 2]
        t = np.abs((w / W8 * 3) % 2 - 1)  # drei Füllungen je Achtel
        feld = np.maximum((t - 0.86) * 1.9, np.abs(z + 0.25) - 0.1)
        return np.maximum(np.abs(r - 15.52 + 0.05 * np.clip(-feld * 25, 0, 1)) - 0.06, np.maximum(np.abs(z + 0.25) - 0.2, np.abs(w) * r - r * W8))

    s.plus(frei(wand, (-6.1, -15.9, -0.46), (6.1, -14.0, 0)), LACKREST)
    s.plus(frei(stufe, (-6.1, -15.95, -0.2), (6.1, -14.2, 0.08)), RAND)
    for i in range(6):
        w = (i - 2.5) * W8 / 3
        o = np.array([np.sin(w) * 15.6, -np.cos(w) * 15.6, -0.25])
        m = dreh("z", w) @ np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float).T
        s.plus(scheibe(o, 0.075, 0.03, dreh("z", w) @ np.stack([[1, 0, 0], [0, 0, 1], [0, -1, 0]], 1).astype(float), 0.02), RAND)
    for i in range(n):
        w = (i + 0.5) / n * 2 * W8 - W8
        for r in (13.15, 15.25):
            s.plus(scheibe((np.sin(w) * r, -np.cos(w) * r, 0.004), 0.036, 0.016), NAGEL)
    return s


# ---------- Schnitzwerk ----------
def volute(s, o, gross, seite=1, kopf=1, art=0, dick=0.06, ax=(1, 0, 0), az=(0, 0, 1)):
    """C-Schnörkel mit eingerollten Enden und kleinen Blättern, in der Ebene ax/az."""
    o, ax, az = (np.asarray(a, float) for a in (o, ax, az))
    w = np.linspace(0, 2.6 * np.pi, 26)
    r = gross * np.exp(-0.28 * w)
    pkt = [o + ax * seite * (rr * np.sin(a)) + az * kopf * (-rr * np.cos(a)) for a, rr in zip(w, r)]
    s.plus(zug(Kurve(pkt, dick * np.linspace(1.15, 0.5, 26), quer=ax + az * 0.01, n=110)), art, 0.015)
    s.plus(ellipsoid(pkt[-1], (dick * 1.3,) * 3), art, 0.02)
    for a, l in ((0.5, 0.5), (1.15, 0.42), (1.9, 0.36)):
        b = gross * np.exp(-0.28 * a)
        p0 = o + ax * seite * b * np.sin(a) - az * kopf * b * np.cos(a)
        r0 = einheit(p0 - o)
        t0 = np.cross(r0, np.cross(ax, az)) * seite * kopf
        s.plus(zug(Kurve([p0, p0 + r0 * l * gross * 0.5 - t0 * l * gross * 0.25, p0 + r0 * l * gross - t0 * l * gross * 0.8], [dick * 0.5, dick * 0.95, dick * 0.15], quer=r0, n=30)), art, 0.02)


def muschel(s, o, gross, art, normal=(0, -1, 0)):
    o = np.asarray(o, float)
    for j in range(7):
        w = (j - 3) * 0.42
        r = np.array([np.sin(w), 0, np.cos(w)])
        s.plus(zug(Kurve([o, o + r * gross * 0.55 + [0, -0.05, 0], o + r * gross], [0.02, gross * 0.13, gross * 0.1], quer=(np.cos(w), 0, -np.sin(w)), n=30)), art, 0.015)
    s.plus(ellipsoid(o + [0, -0.03, 0], (gross * 0.22, 0.07, gross * 0.2)), art, 0.02)


def rahmen_profil(breit, hoch, mitte_z, y, tief, oval=False):
    """Bilderrahmen in der XZ-Ebene: Abstand zur Mittellinie des Rahmens wird zum Wulst."""

    def f(p):
        x, z = p[..., 0], p[..., 2] - mitte_z
        if oval:
            q = np.hypot(x / breit, z / hoch)
            d = (q - 1) * min(breit, hoch)
        else:
            a, b = np.abs(x) - breit, np.abs(z) - hoch
            d = np.hypot(np.maximum(a, 0), np.maximum(b, 0)) + np.minimum(np.maximum(a, b), 0)
        profil = np.hypot(d, p[..., 1] - y) - tief
        innen = np.hypot(d + tief * 1.2, p[..., 1] - y - tief * 0.25) - tief * 0.45
        return np.minimum(profil, innen)

    return frei(f, (-breit - 2 * tief, y - tief, mitte_z - hoch - 2 * tief), (breit + 2 * tief, y + tief, mitte_z + hoch + 2 * tief))


# ---------- Mittelsäule ----------
ROT, GOLD, GLAS, CREME, HOLZ, MESSING, DUNKEL, HAUTF, BLAU = range(9)


def saeule(art):
    """Eine von acht Seiten der Mittelsäule. art: 0 ganzer Spiegel, 1 zerschlagener Spiegel, 2 Orgel."""
    orgel = art == 2
    s = Skulptur((-1.55, -4.35 if orgel else -3.75, -0.02), (1.55, -2.55, 11.75), 0.024)
    vor = -3.05

    def grund(p):
        z = p[..., 2]
        # Gesimse als Profil über die Höhe
        prof = np.interp(z, [0, 0.55, 0.62, 0.8, 0.9, 3.55, 3.62, 3.78, 3.9, 3.98, 9.0, 9.08, 9.2, 9.34, 9.42, 10.5, 10.6, 10.85, 11.0, 11.7],
                         [0.3, 0.3, 0.22, 0.2, 0.06, 0.06, 0.18, 0.24, 0.16, 0.03, 0.03, 0.12, 0.2, 0.14, 0.05, 0.05, 0.16, 0.34, 0.4, 0.4])
        d = np.maximum((vor - prof.astype(F)) - p[..., 1], p[..., 1] + 2.6)
        d = np.maximum(d * 0.75, np.maximum(-z, z - 11.7))
        return np.maximum(d, np.abs(p[..., 0]) * np.cos(W8) + p[..., 1] * np.sin(W8) + 0.004)

    s.plus(frei(grund, s.lo, (1.55, -2.55, 11.75)), ROT)
    goldband = [(0.55, 0.9), (3.52, 3.95), (9.0, 9.44), (10.5, 11.1)]
    s.bemale(lambda p: np.where(np.any([(p[..., 2] > a) & (p[..., 2] < b) for a, b in goldband], axis=0), GOLD, -1))
    s.bemale(lambda p: np.where(p[..., 2] < 0.55, HOLZ, -1))
    # gedrechselte Ecksäulen
    for a in (-1, 1):
        o = np.array([a * 1.263, vor - 0.02])
        prof = [(0.9, 0.17), (1.05, 0.17), (1.1, 0.12), (1.3, 0.15), (1.9, 0.17), (3.3, 0.11), (3.5, 0.16), (4.0, 0.17), (4.15, 0.11), (4.3, 0.15), (4.5, 0.1), (5.2, 0.14), (7.6, 0.1), (8.2, 0.13), (8.5, 0.17), (8.7, 0.11), (8.9, 0.18), (9.0, 0.18)]
        s.plus(drehteil(prof, mitte=o), GOLD, 0.01)
        # Seilmuster
        k = [np.array([o[0] + 0.11 * np.cos(u), o[1] + 0.11 * np.sin(u), 4.6 + u * 0.115]) for u in np.linspace(0, 30, 130)]
        s.plus(zug(Kurve(k, 0.042, n=420)), CREME, 0.012)
    # unteres Feld: Rahmen, Raute, Ranken
    s.minus(quader((0, vor - 0.06, 2.25), (0.86, 0.09, 1.05), rund=0.02))
    s.plus(rahmen_profil(0.9, 1.1, 2.25, vor - 0.06, 0.065), GOLD)
    for a in (-1, 1):
        for b in (-1, 1):
            volute(s, (a * 0.38, vor - 0.02, 2.25 + b * 0.5), 0.3, a, b, CREME, 0.048)
    s.plus(ellipsoid((0, vor - 0.02, 2.25), (0.2, 0.1, 0.28)), GOLD, 0.03)
    if not orgel:
        # Spiegel mit Schnitzrahmen
        s.minus(quader((0, vor, 6.45), (0.86, 0.1, 2.0)), None)
        s.plus(quader((0, vor + 0.065, 6.45), (0.88, 0.08, 2.02)), GLAS)  # ohne Hohlraum dahinter
        if art == 1:
            o = np.array([0.25, 6.9])

            def splitter(p):
                x, z = p[..., 0] - o[0], p[..., 2] - o[1]
                r, w = np.hypot(x, z), np.arctan2(z, x)
                t = (w * 11 / (2 * np.pi) + 0.25 * np.sin(r * 5)) % 1
                strahl = np.abs(t - 0.5) * r * 0.57
                kreis = np.abs(((r + 0.1 * np.sin(w * 7)) % 0.55) - 0.27)
                return np.where(r < 2.0, np.minimum(strahl, np.where(r < 1.4, kreis, 1)) - 0.009, 1)

            # Risse nur als flache Rille: durchgehende Splitter zerknittern beim Vereinfachen
            s.minus(frei(lambda p: np.maximum(splitter(p) - 0.006, p[..., 1] - vor + 0.003), (-0.85, vor - 0.1, 4.5), (0.85, vor + 0.1, 8.5)), DUNKEL)

            def fehlt(p):
                x, z = p[..., 0] - o[0], p[..., 2] - o[1]
                w = np.arctan2(z, x)
                i = np.floor(w * 11 / (2 * np.pi) + 0.25 * np.sin(np.hypot(x, z) * 5))
                return np.where(np.isin(i, (-4, -3, 1)) & (np.hypot(x, z) < 1.15 + 0.3 * zufall(i)), p[..., 1] - vor - 0.04, 1)

            s.minus(frei(fehlt, (-0.85, vor - 0.1, 4.5), (0.85, vor + 0.1, 8.5)), HOLZ)
        s.plus(rahmen_profil(0.9, 2.04, 6.45, vor - 0.06, 0.085), GOLD)
        for z in np.arange(4.6, 8.4, 0.2):  # Perlstab
            for a in (-1, 1):
                s.plus(ellipsoid((a * 0.9, vor - 0.15, z), (0.045, 0.035, 0.06)), CREME)
        muschel(s, (0, vor - 0.15, 8.45), 0.42, GOLD)
        for a in (-1, 1):
            volute(s, (a * 0.55, vor - 0.14, 8.52), 0.3, a, -1, GOLD, 0.06)
            volute(s, (a * 0.6, vor - 0.14, 4.42), 0.26, a, 1, GOLD, 0.055)
    else:
        # Orgel: Kasten, Messingpfeifen, drei Figuren
        s.plus(quader((0, vor - 0.45, 4.15), (1.2, 0.62, 0.16), rund=0.03), GOLD)
        s.minus(quader((0, vor, 6.6), (1.02, 0.22, 2.1)), DUNKEL)
        for j in range(11):
            x = (j - 5) * 0.185
            hoch = 2.3 + 1.5 * abs(j - 5) / 5
            o = (x, vor - 0.12)
            s.plus(drehteil([(4.3, 0.02), (4.55, 0.085), (4.56 + hoch, 0.085), (4.6 + hoch, 0.095)], mitte=o), MESSING)
            s.minus(scheibe((*o, 4.6 + hoch), 0.07, 0.12), DUNKEL)
            s.minus(quader((x, vor - 0.2, 4.72), (0.045, 0.05, 0.05)), DUNKEL)
        for j, x in enumerate((-0.72, 0, 0.72)):
            figur(s, np.array([x, vor - 0.62, 4.31]), 1.0 if j != 1 else 1.18, j)
        for a in (-1, 1):
            volute(s, (a * 0.72, vor - 0.2, 8.6), 0.42, a, -1, GOLD, 0.075)
            volute(s, (a * 0.95, vor - 0.35, 3.72), 0.26, a, 1, GOLD, 0.055)
        muschel(s, (0, vor - 0.22, 8.55), 0.5, GOLD)
    # oberer Fries: Platz für eine Maske, Ranken links und rechts
    for a in (-1, 1):
        volute(s, (a * 0.74, vor - 0.06, 9.95), 0.3, a, 1, GOLD, 0.055)
    return s


def figur(s, o, g, art):
    """Kleine Orgelfigur: Trommler, Kapellmeister, Glockenspielerin. Blickt nach -Y."""
    q = lambda x, y, z: o + np.array([x, y, z]) * g
    jacke, hose = (ROT, CREME, BLAU)[art], (CREME, DUNKEL, CREME)[art]
    s.plus(drehteil([(o[2] - 0.02, 0.19 * g), (o[2] + 0.08 * g, 0.19 * g), (o[2] + 0.1 * g, 0.16 * g)], mitte=o[:2]), GOLD)
    for a in (-1, 1):
        s.plus(zug(Kurve([q(a * 0.06, 0, 0.1), q(a * 0.065, 0, 0.3), q(a * 0.05, 0, 0.5)], [0.045 * g, 0.05 * g, 0.07 * g])), hose, 0.01)
        hand = (q(a * 0.11, -0.2, 0.58), q(0.26, -0.17, 0.98) if a > 0 else q(-0.2, -0.16, 0.66), q(a * 0.15, -0.19, 0.7))[art]
        s.plus(zug(Kurve([q(a * 0.13, 0, 0.84), q(a * 0.21, -0.03, 0.66), hand], [0.05 * g, 0.045 * g, 0.032 * g])), jacke, 0.015)
        s.plus(ellipsoid(hand, (0.036 * g,) * 3), HAUTF)
        if art != 1:
            s.plus(zug(Kurve([hand, hand + np.array([-a * 0.05, -0.1, -0.06]) * g], 0.012)), HOLZ)
    s.plus(zug(Kurve([q(0, 0, 0.46), q(0, -0.01, 0.62), q(0, 0, 0.8), q(0, 0, 0.9)], [0.12 * g, 0.1 * g, 0.125 * g, 0.06 * g], [0.09 * g, 0.08 * g, 0.09 * g, 0.055 * g])), jacke, 0.02)
    for j in range(4):
        s.plus(ellipsoid(q(0, -0.09, 0.55 + j * 0.08), (0.016,) * 3), GOLD)
    s.plus(ellipsoid(q(0, -0.01, 1.03), (0.1 * g, 0.105 * g, 0.125 * g)), HAUTF, 0.02)
    s.plus(ellipsoid(q(0, -0.12, 1.02), (0.018 * g, 0.03 * g, 0.03 * g)), HAUTF, 0.01)
    for a in (-1, 1):
        s.minus(ellipsoid(q(a * 0.04, -0.11, 1.06), (0.02 * g, 0.03 * g, 0.018 * g)), DUNKEL)
    s.minus(ellipsoid(q(0, -0.105, 0.965), (0.04 * g, 0.03 * g, 0.011 * g)), DUNKEL)
    if art == 0:
        s.plus(drehteil([(o[2] + 1.1 * g, 0.11 * g), (o[2] + 1.28 * g, 0.1 * g), (o[2] + 1.3 * g, 0.04)], mitte=o[:2]), ROT)
        m = dreh("x", 0.35)
        s.plus(scheibe(q(0, -0.22, 0.47), 0.14 * g, 0.08 * g, m), CREME)
        for z in (-1, 1):
            s.plus(reif(q(0, -0.22, 0.47) + m[:, 2] * z * 0.07 * g, 0.14 * g, 0.014, m), GOLD)
    elif art == 1:
        s.plus(drehteil([(o[2] + 1.11 * g, 0.16 * g), (o[2] + 1.13 * g, 0.16 * g), (o[2] + 1.14 * g, 0.1 * g), (o[2] + 1.34 * g, 0.11 * g)], mitte=o[:2]), DUNKEL)
        s.plus(zug(Kurve([q(0.26, -0.17, 0.98), q(0.34, -0.26, 1.16)], 0.012)), CREME)
    else:
        for a in np.linspace(-1.9, 1.9, 7):
            s.plus(ellipsoid(q(np.sin(a) * 0.1, 0.02, 1.05 + np.cos(a) * 0.1), (0.045 * g,) * 3), HOLZ)
        for j in range(5):
            s.plus(quader(q((j - 2) * 0.06, -0.24, 0.55), (0.024 * g, 0.06 * g, 0.012)), MESSING)


# ---------- Dach ----------
ROTT, CREMET, BALKEN, SEIL, EISEND = range(5)
STEIG = (16.48 - 12.52) / 14.6


def dach(riss):
    """Achtel des Daches von Krone bis Traufe: zwei Stoffbahnen, Sparren, Latten, Kurbel darunter. Höhe 0 = Traufe."""
    s = Skulptur((-5.9, -14.95, -0.95), (5.9, -0.7, 4.1), 0.042)
    saat = 50 + riss

    def tuchhoehe(r, w, p):
        u = np.abs((w / W8 * 2) % 2 - 1)  # 1 an den Nähten, 0 dazwischen
        bauch = (1 - u**2) * 0.34 * np.sin(np.clip(r / 14.6, 0, 1) * np.pi * 0.93) ** 0.8
        falte = 0.035 * np.sin(w / W8 * 24 + 2 * rauschen(p * [1, 1, 0], 0.1, 51)) * np.clip((u - 0.35) * 2, 0, 1)
        return (14.6 - r) * STEIG - bauch + falte + 0.035 * rauschen(p * [1, 1, 0], 0.22, saat)

    def tuch(p):
        r, w = polar(p)
        d = np.abs(p[..., 2] - tuchhoehe(r, w, p)) * 0.95 - 0.042
        rand = 14.72 + 0.1 * np.abs(np.sin(w / W8 * np.pi * 4))
        d = np.maximum(d, np.maximum(r - rand, 0.95 - r))
        if riss:
            for o, rx, ry in (((-2.3, -9.2), 0.75, 1.5), ((2.9, -11.9), 0.5, 0.9), ((1.1, -5.6), 0.25, 0.9)):
                q = np.hypot((p[..., 0] - o[0]) / rx, (p[..., 1] - o[1]) / ry) + 0.24 * rauschen(p * [1, 1, 0], 0.9, 53)
                d = np.maximum(d, (1 - q) * 0.4)
        return np.maximum(d, np.abs(w) * r - r * W8 - 0.01)

    s.plus(frei(tuch, s.lo, (5.9, -0.7, 4.1)), ROTT)
    s.bemale(lambda p: np.where(p[..., 0] > 0, CREMET, ROTT))
    if riss:  # herabhängende Fetzen
        for o, l in (((-2.9, -9.6, 1.25), 1.2), ((-1.9, -8.2, 1.6), 0.8), ((2.7, -12.5, 0.45), 0.7)):
            o = np.array(o)
            s.plus(zug(Kurve([o, o + [0.05, 0.1, -l * 0.5], o + [0.2, 0.05, -l]], [0.3, 0.24, 0.04], [0.045, 0.045, 0.03], (1, 0.3, 0), 30)), ROTT if o[0] < 0 else CREMET)
    # Seil auf der Naht
    for w in (-W8, 0, W8):
        pkt = [np.array([np.sin(w) * r, -np.cos(w) * r, (14.6 - r) * STEIG + 0.04]) for r in np.linspace(1, 14.7, 20)]
        s.plus(zug(Kurve(pkt, 0.05, n=120)), SEIL)
    # Sparren und umlaufende Latten
    for w in (-W8 / 2, W8 / 2):
        a, b = (np.array([np.sin(w) * r, -np.cos(w) * r, (14.6 - r) * STEIG - h]) for r, h in ((1.0, 0.5), (14.4, 0.2)))
        r_ = einheit(b - a)
        q = np.array([np.cos(w), np.sin(w), 0])
        s.plus(quader((a + b) / 2, (0.11, np.linalg.norm(b - a) / 2, 0.18), np.stack([q, r_, np.cross(q, r_)], 1), 0.02), BALKEN)
    for r in (4.6, 9.3, 14.1):
        z = (14.6 - r) * STEIG - (0.62 if r < 14 else 0.34)
        s.plus(quader((0, -r * np.cos(W8 / 2), z), (r * np.sin(W8) + 0.02, 0.09, 0.13), rund=0.02), BALKEN)
    # waagrechter Tragbalken mit Kurbelwelle: bewegt die Pferde auf und ab
    s.plus(quader((-0.42, -8.3, -0.5), (0.13, 5.9, 0.2), rund=0.025), BALKEN)
    s.plus(quader((0.42, -8.3, -0.5), (0.13, 5.9, 0.2), rund=0.025), BALKEN)
    s.plus(zug(Kurve([(0, -2.6, -0.5), (0, -9.2, -0.5), (0, -9.25, -0.5), (0.0, -9.4, -0.72), (0, -10.1, -0.72), (0, -10.25, -0.5), (0, -10.3, -0.5), (0, -14.0, -0.5)], 0.075, n=220)), EISEND)
    for y in (-3.6, -8.6, -10.9, -13.6):
        s.plus(quader((0, y, -0.5), (0.5, 0.1, 0.13), rund=0.03), EISEND)
        s.plus(scheibe((0, y, -0.5), 0.17, 0.13, np.stack([[1, 0, 0], [0, 0, 1], [0, -1, 0]], 1).astype(float), 0.03), EISEND)
    s.plus(scheibe((0, -3.1, -0.5), 0.34, 0.07, np.stack([[1, 0, 0], [0, 0, 1], [0, -1, 0]], 1).astype(float), 0.02), EISEND)
    return s


def krone():
    s = Skulptur((-1.5, -1.5, -0.35), (1.6, 1.5, 2.2), 0.018)
    s.plus(drehteil([(-0.3, 1.25), (-0.1, 1.2), (0.0, 1.0), (0.1, 1.05), (0.2, 0.55), (0.32, 0.5), (0.4, 0.3), (0.55, 0.22), (0.7, 0.42), (0.9, 0.52), (1.08, 0.42), (1.2, 0.2), (1.3, 0.12), (1.4, 0.17), (1.5, 0.07), (1.95, 0.05), (2.1, 0.015)]), 1)
    for j in range(8):
        w = j * np.pi / 4
        o = np.array([np.cos(w), np.sin(w), 0]) * 0.95 + [0, 0, 0.05]
        volute(s, o + [0, 0, 0.18], 0.2, 1, 1, 1, 0.05, ax=(np.cos(w), np.sin(w), 0))
    s.verschieben(lambda p: 0.03 * (0.5 + 0.5 * np.cos(np.arctan2(p[:, 1], p[:, 0]) * 12)) * ((p[:, 2] > 0.6) & (p[:, 2] < 1.15)))
    def fahne(p):
        x = p[..., 0]
        y = p[..., 1] - 0.09 * np.sin(x * 5) * np.clip(x, 0, 1)
        h = 0.2 * (1 - x / 1.45) + 0.02
        return np.maximum(np.abs(y) - 0.022, np.maximum(np.abs(p[..., 2] - 1.78 + 0.1 * x) - h, np.maximum(-x, x - 1.35 + 0.12 * rauschen(p, 1.5, 60)))) * 0.8
    s.plus(frei(fahne, (0, -0.2, 1.3), (1.5, 0.2, 2.1)), 0)
    return s


# ---------- Giebel ----------
def giebel(art):
    """Geschnitztes Schild am Dachrand (16 rundherum). Höhe 0 = 12 Studs über dem Boden."""
    s = Skulptur((-3.0, -15.35, -1.75), (3.0, -14.35, 1.95), 0.022)
    y = -14.62
    breit = 14.62 * np.tan(W8 / 2) + 0.015

    def umriss(x):
        u = np.abs(x) / breit
        oben = 0.72 + 0.95 * np.exp(-((u / 0.4) ** 2)) + 0.12 * np.cos(u * np.pi * 2)
        unten = -0.62 - 0.62 * np.exp(-((u / 0.33) ** 2)) - 0.13 * np.abs(np.sin(u * np.pi * 3))
        return oben, unten

    def brett(p):
        o, u = umriss(p[..., 0])
        d = np.maximum(np.maximum(p[..., 2] - o, u - p[..., 2]) * 0.6, np.abs(p[..., 1] - y) - 0.07)
        return np.maximum(d, np.abs(p[..., 0]) - breit)

    def kante(p):
        o, u = umriss(p[..., 0])
        a = np.minimum(np.abs(p[..., 2] - o + 0.04), np.abs(p[..., 2] - u - 0.04)) * 0.65
        return np.maximum(np.hypot(a, p[..., 1] - y + 0.07) - 0.06, np.abs(p[..., 0]) - breit)

    s.plus(frei(brett, s.lo, (3, -14.35, 1.95)), (ROT, CREME, BLAU)[art % 3])
    s.plus(frei(kante, s.lo, (3, -14.35, 1.95)), GOLD, 0.01)
    # Kartusche
    s.plus(ellipsoid((0, y - 0.02, 0.1), (0.95, 0.24, 0.98)), (CREME, ROT, GLAS)[art % 3])
    s.plus(rahmen_profil(0.97, 1.0, 0.1, y - 0.1, 0.085, oval=True), GOLD)
    for j in range(20):
        w = j * np.pi / 10
        s.plus(ellipsoid((np.sin(w) * 1.1, y - 0.1, 0.1 + np.cos(w) * 1.13), (0.05, 0.06, 0.05)), CREME, 0.01)
    if art == 2:  # Spiegel mit Sprüngen
        for w in np.linspace(0.3, 5.8, 8):
            s.minus(quader((0.2 + np.sin(w) * 0.42, y - 0.24, 0.2 + np.cos(w) * 0.42), (0.008, 0.1, 0.42), dreh("y", w)), DUNKEL)
    for a in (-1, 1):
        volute(s, (a * 1.62, y - 0.1, 0.12), 0.44, a, 1, GOLD, 0.08)
        volute(s, (a * 2.35, y - 0.1, 0.05), 0.33, -a, -1, GOLD, 0.06)
    muschel(s, (0, y - 0.16, 1.18), 0.5, GOLD)
    s.plus(drehteil([(-1.66, 0.02), (-1.58, 0.09), (-1.5, 0.05), (-1.42, 0.12), (-1.25, 0.14), (-1.15, 0.05)], mitte=(0, y - 0.02)), GOLD)
    # Brettfugen
    for z in (-0.28, 0.42):
        s.minus(quader((0, y - 0.08, z), (breit, 0.03, 0.01)), None, 0.01)
    return s


def birne(s, o, ganz, art_glas=1, art_sockel=0):
    o = np.asarray(o, float)
    s.plus(drehteil([(o[2] - 0.02, 0.07), (o[2] + 0.1, 0.075), (o[2] + 0.13, 0.05), (o[2] + 0.17, 0.045)], mitte=o[:2]), art_sockel, 0.01)
    if ganz:
        s.plus(ellipsoid(o - [0, 0, 0.13], (0.1, 0.1, 0.12)), art_glas)
        s.plus(ellipsoid(o - [0, 0, 0.03], (0.06, 0.06, 0.06)), art_glas, 0.05)
    else:  # abgebrochene Scherben im Sockel
        for j in range(4):
            w = j * 1.7
            s.plus(ellipsoid(o + [np.sin(w) * 0.05, np.cos(w) * 0.05, -0.05], (0.02, 0.02, 0.07 + 0.02 * (j % 2)), dreh("x", 0.2)), art_glas)


def lampenkette(nr):
    """Kabel mit Fassungen zwischen zwei Giebelschildern. Fast alle Birnen sind tot oder zerbrochen."""
    s = Skulptur((-3.0, -0.25, -1.0), (3.0, 0.25, 0.25), 0.016)
    hang = (0.42, 0.62)[nr]
    k = lambda x: np.array([x, 0.0, -hang * (1 - (x / 2.9) ** 2) + 0.05])
    s.plus(zug(Kurve([k(x) for x in np.linspace(-2.9, 2.9, 13)], 0.026, n=150)), 0)
    for j, x in enumerate(np.linspace(-2.4, 2.4, 6)):
        birne(s, k(x) - [0, 0, 0.14], ((1, 0, 1, 1, 0, 1), (0, 1, 1, 0, 1, 0))[nr][j])
    return s


def stange():
    s = Skulptur((-0.45, -0.45, 0), (0.45, 0.45, 11.2), 0.014)

    def f(p):
        r, w = np.hypot(p[..., 0], p[..., 1]), np.arctan2(p[..., 1], p[..., 0])
        rad = 0.135 + 0.02 * np.abs(np.cos((w - p[..., 2] * 4.2) * 1.5))
        return np.maximum((r - rad) * 0.8, np.abs(p[..., 2] - 5.6) - 5.55)

    s.plus(frei(f, (-0.2, -0.2, 0), (0.2, 0.2, 11.2)), 0)
    s.plus(drehteil([(0, 0.4), (0.06, 0.4), (0.1, 0.33), (0.16, 0.3), (0.22, 0.2), (0.34, 0.19), (0.38, 0.22), (0.42, 0.16)]), 0)
    s.plus(drehteil([(10.7, 0.16), (10.75, 0.22), (10.85, 0.18), (11.0, 0.2), (11.15, 0.2)]), 1)
    for j in range(4):
        s.plus(scheibe((np.cos(j * 1.57 + 0.4) * 0.34, np.sin(j * 1.57 + 0.4) * 0.34, 0.08), 0.04, 0.025), 1)
    return s


# ---------- Schriftzug ----------
def buchstabe(zeichen, hoch, px=260):
    """Abstandsfeld eines Buchstabens in der Ebene: (Funktion(x, z), Breite)."""
    schrift = ImageFont.truetype("DejaVuSerif-Bold.ttf", px)
    a, o, b, u = schrift.getbbox(zeichen)
    rand = 40
    bild = Image.new("L", (b - a + 2 * rand, u - o + 2 * rand))
    ImageDraw.Draw(bild).text((rand - a, rand - o), zeichen, 255, schrift)
    m = np.array(bild) > 127
    e = (u - o) / hoch
    d = (distance_transform_edt(~m) - distance_transform_edt(m)).astype(F) / e
    breit = (b - a) / e

    def f(x, z):
        q = np.stack([(hoch / 2 - z) * e + rand, (x + breit / 2) * e + rand])
        return map_coordinates(d, q, order=1, mode="nearest")

    return f, breit


def schriftzug(text, schief):
    """Geschwungene Tafel mit plastischen Buchstaben und toten Birnen. Ein Buchstabe hängt nur noch an einem Nagel."""
    s = Skulptur((-5.2, -0.62, -1.35), (5.2, 0.22, 1.75), 0.022)
    bogen = lambda x: 0.34 * (1 - (x / 4.9) ** 2)

    def tafel(p):
        z = p[..., 2] - bogen(p[..., 0])
        ende = 4.9 - 0.35 * np.cos(np.clip(z, -0.95, 0.95) * 3.3) ** 2
        return np.maximum(np.maximum(np.abs(z) - 0.95, np.abs(p[..., 0]) - ende) * 0.9, np.abs(p[..., 1]) - 0.09)

    def leiste(p):
        z = p[..., 2] - bogen(p[..., 0])
        d = np.maximum(np.abs(z) - 0.93, np.abs(p[..., 0]) - 4.9 + 0.35 * np.cos(np.clip(z, -0.95, 0.95) * 3.3) ** 2)
        return np.hypot(d, p[..., 1] + 0.1) - 0.075

    s.plus(frei(tafel, s.lo, (5.2, 0.2, 1.6)), ROT)
    s.plus(frei(leiste, s.lo, (5.2, 0.1, 1.6)), GOLD)
    felder = [buchstabe(c, 1.05) for c in text]
    ges = sum(b for _, b in felder) + 0.14 * (len(text) - 1)
    e = min(1.0, 8.7 / ges)
    x = -ges * e / 2
    for j, (f, b) in enumerate(felder):
        mx = x + b * e / 2
        x += (b + 0.14) * e
        kipp = 0.06 * np.sin(j * 2.1) - bogen(mx + 0.1) / 0.1 * 0 + (-0.0)
        mz = bogen(mx)
        if j == schief:
            kipp, mz = 0.42, mz - 0.27
        m = dreh("y", kipp)

        def stab(p, f=f, mx=mx, mz=mz, m=m):
            q = (p - np.array([mx, 0, mz], F)) @ m.astype(F)
            d = f(q[..., 0] / e, q[..., 2]) * 0.95
            t = np.abs(p[..., 1] + 0.22) - 0.14
            fase = np.clip(d + 0.07, 0, 1) * (p[..., 1] < -0.22)  # abgeschrägte Vorderkante
            return np.maximum(np.maximum(d, t + fase), -9)

        s.plus(frei(stab, (mx - b, -0.42, mz - 0.95), (mx + b, 0, mz + 0.95)), CREME)
    s.bemale(lambda p: np.where((s.art[s._ort(s.lo, s.lo + np.array(s.form) * s.h, 0)[0]] == CREME) & (p[..., 1] > -0.3), GOLD, -1))
    for j, mx in enumerate(np.linspace(-4.3, 4.3, 13)):
        for a in (-1, 1):
            o = np.array([mx, -0.17, bogen(mx) + a * 0.93])
            s.plus(ellipsoid(o, (0.06, 0.05, 0.06)), DUNKEL)
            if (j * 5 + a) % 4:
                s.plus(ellipsoid(o - [0, 0.1, 0], (0.075, 0.09, 0.075)), GLAS)
    for a in (-1, 1):
        volute(s, (a * 4.75, -0.14, 0.1), 0.42, a, 1, GOLD, 0.075)
    return s


# ---------- Schwanengondel ----------
def gondel():
    """Sitzbank zwischen zwei geschnitzten Schwänen. Blickt nach -Y."""
    s = Skulptur((-1.35, -2.35, 0), (1.35, 1.75, 3.3), 0.019)
    WEISS, GOLDG, ROTG, SCHNABEL, AUGE, SITZ = range(6)
    rnd = np.random.default_rng(4)
    for a in (-1, 1):
        x = a * 1.02
        s.plus(zug(Kurve([(x, -1.25, 0.95), (x, -0.5, 0.75), (x, 0.5, 0.8), (x, 1.3, 1.25), (x, 1.55, 1.5)], [0.1, 0.17, 0.17, 0.1, 0.04], [0.42, 0.66, 0.62, 0.3, 0.06])), WEISS, 0)
        s.plus(zug(Kurve([(x, -1.15, 0.95), (x, -1.62, 1.35), (x, -1.66, 1.85), (x, -1.32, 2.25), (x, -1.28, 2.62), (x, -1.52, 2.85)], [0.16, 0.14, 0.12, 0.11, 0.1, 0.11], [0.42, 0.26, 0.18, 0.14, 0.12, 0.13])), WEISS, 0.12)
        s.plus(ellipsoid((x, -1.58, 2.84), (0.12, 0.23, 0.14), dreh("x", 0.35)), WEISS, 0.05)
        s.plus(zug(Kurve([(x, -1.72, 2.8), (x, -1.9, 2.68), (x, -2.1, 2.55)], [0.075, 0.07, 0.03], [0.07, 0.045, 0.02])), SCHNABEL, 0.01)
        s.plus(ellipsoid((x, -1.72, 2.9), (0.05, 0.07, 0.05)), AUGE, 0.01)
        for b in (-1, 1):
            s.plus(ellipsoid((x + b * 0.1, -1.66, 2.88), (0.03, 0.035, 0.035)), AUGE)
        # Flügel aus drei Lagen Federn
        for lage_, (n, l, h) in enumerate(((9, 1.5, 0.0), (8, 1.1, 0.06), (7, 0.7, 0.11))):
            for j in range(n):
                w = 0.05 + j / n * 1.05
                o = np.array([x + a * (0.14 + h), -0.72 + 0.03 * j, 0.95 + j * 0.03])
                r = np.array([a * 0.05, np.cos(w), np.sin(w)])
                sink = np.array([0, 0.05, 0.14]) * l
                s.plus(zug(Kurve([o, o + r * l * 0.5 + sink * 0.3, o + r * l + sink], [0.07, 0.125, 0.03], [0.04, 0.045, 0.02], (0, -np.sin(w), np.cos(w)), 40), (1, 1), 2, 0.012), WEISS if (j + lage_) % 4 else GOLDG, 0.008)
        # Kufe mit Schnörkeln
        s.plus(zug(Kurve([(x, -1.5, 0.28), (x, -1.2, 0.12), (x, 1.1, 0.12), (x, 1.5, 0.34)], 0.09, 0.09)), GOLDG, 0.02)
        volute(s, (x + a * 0.14, 0.95, 0.52), 0.3, 1, 1, GOLDG, 0.055, ax=(0, 1, 0))
    s.plus(quader((0, 0.1, 0.2), (1.0, 1.2, 0.08), rund=0.02), SITZ)
    s.plus(quader((0, 0.55, 0.95), (0.95, 0.5, 0.12), rund=0.1), ROTG)
    s.plus(quader((0, 0.15, 0.55), (0.95, 0.06, 0.38)), SITZ)
    s.plus(quader((0, 1.1, 1.65), (0.95, 0.12, 0.72), dreh("x", -0.14), 0.1), ROTG)
    for x in np.linspace(-0.7, 0.7, 5):  # Knopfheftung
        for z in (1.35, 1.7, 2.05):
            s.minus(ellipsoid((x + 0.12 * ((z * 20) % 2 > 1), 0.95 + (z - 1.65) * 0.14, z), (0.05, 0.08, 0.05)), None, 0.09)
    s.plus(zug(Kurve([(-1.0, 1.25, 2.2), (-0.5, 1.28, 2.45), (0, 1.3, 2.62), (0.5, 1.28, 2.45), (1.0, 1.25, 2.2)], 0.09)), GOLDG, 0.02)
    return s
