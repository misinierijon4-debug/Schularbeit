"""Bausatz für alle Hallen und die Hingucker am Haupttor, Kassenhaus und Riesenrad.

Wenn nichts anderes dabeisteht: Ursprung unten in der Mitte, vorne ist -Y.
"""
import numpy as np
from formwerk import *
from karussellteile import birne, buchstabe, frei, muschel, rahmen_profil, volute, zufall

(ROT, CREME, BLAU, GOLD, HOLZ, DUNKEL, EISEN, GRUEN, ZAHN, TUCHR, TUCHC, GLAS, MESSING, HAUT, CHROM, SCHWARZ, GUMMI, LICHT, ROSA) = range(19)
LIEGEND = np.stack([[1, 0, 0], [0, 0, 1], [0, -1, 0]], 1).astype(float)  # Achse eines Zylinders zeigt nach vorn
QUER = np.stack([[0, 1, 0], [0, 0, 1], [1, 0, 0]], 1).astype(float)  # Achse zeigt nach +X


def stab(a, b, r, r2=None):
    """Runder Stab zwischen zwei Punkten, schnell gerechnet."""
    a, b = np.asarray(a, F), np.asarray(b, F)
    r2 = r if r2 is None else r2
    d = b - a
    l = float(d @ d)

    def f(p):
        t = np.clip(((p - a) @ d) / l, 0, 1)
        return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (r + (r2 - r) * t)

    return f, np.minimum(a, b) - max(r, r2), np.maximum(a, b) + max(r, r2)


def kiste(s, x, y, z, art, rund=0.02, m=None):
    """Quader aus Grenzen: x=(von, bis) und so weiter."""
    g = np.array([x, y, z], float)
    s.plus(quader(g.mean(1), (g[:, 1] - g[:, 0]) / 2, m, rund), art)


def bretter(s, x, z, y, dick, breit, arten, saat=0, senkrecht=True, fuge=0.03, schief=0.02):
    """Bretterwand in der XZ-Ebene, jedes Brett etwas anders. arten: Funktion (Nummer) -> Material."""
    def f(p):
        u, v = (p[..., 0], p[..., 2]) if senkrecht else (p[..., 2], p[..., 0])
        lage = (u - (x if senkrecht else z)[0]) / breit
        i = np.floor(lage)
        q = np.abs(lage - i - 0.5) * breit
        tief = (zufall(i, saat) - 0.5) * 0.05 + (zufall(i, saat + 5) - 0.5) * schief * (v - 5) * 0.1
        rille = np.clip(q - breit / 2 + fuge + 0.04, 0, 1)
        d = np.abs(p[..., 1] - y - tief) - dick + rille * 1.1
        e = np.maximum(np.maximum(x[0] - p[..., 0], p[..., 0] - x[1]), np.maximum(z[0] - p[..., 2], p[..., 2] - z[1]))
        return np.maximum(d * 0.7, e)

    lo, hi = (x[0], y - dick - 0.08, z[0]), (x[1], y + dick + 0.08, z[1])
    s.plus(frei(f, lo, hi), HOLZ)
    alt = s._ort(lo, hi, 0)[0]
    nah = s.art[alt]
    i = np.floor(((np.arange(nah.shape[0 if senkrecht else 2]) + alt[0 if senkrecht else 2].start) * s.h + s.lo[0 if senkrecht else 2] - (x if senkrecht else z)[0]) / breit).astype(int)
    farbe = np.array([arten(k) for k in i], np.uint8)
    s.art[alt] = farbe[:, None, None] if senkrecht else farbe[None, None, :]


def schrift(s, text, hoch, mitte, art, tief=0.07, breit=None, bogen=0.0, schief=None):
    """Erhabene Buchstaben vorn auf einer Fläche bei y = mitte[1]."""
    felder = [buchstabe(c, hoch) if c != " " else (None, hoch * 0.45) for c in text]
    luecke = hoch * 0.13
    ges = sum(b for _, b in felder) + luecke * (len(text) - 1)
    e = min(1.0, (breit or ges) / ges)
    x = -ges * e / 2
    for j, (f, b) in enumerate(felder):
        mx = x + b * e / 2
        x += (b + luecke) * e
        if f is None:
            continue
        z = mitte[2] + bogen * (1 - (2 * mx / max(ges * e, 1e-6)) ** 2)
        m = dreh("y", 0.03 * np.sin(j * 2.3) + (0.38 if j == schief else 0)).astype(F)
        ort = np.array([mitte[0] + mx, mitte[1], z - (0.2 * hoch if j == schief else 0)], F)

        def form(p, f=f, ort=ort, m=m):
            q = (p - ort) @ m
            return np.maximum(f(q[..., 0] / e, q[..., 2]) * 0.9, np.abs(q[..., 1]) - tief)

        s.plus(frei(form, ort - [b, tief, hoch * 0.8], ort + [b, tief, hoch * 0.8]), art)


# ---------- Bausatz ----------
def wand(art):
    """Wandfeld 10 x 12: vorn bemalte Bretter mit Sockel und Leisten, hinten rohes Gerüst. art: 0 rot, 1 blau, 2 schwarz."""
    s = Skulptur((-5.02, -0.62, 0), (5.02, 0.62, 12.02), 0.03)
    a, b = ((ROT, CREME), (BLAU, CREME), (SCHWARZ, SCHWARZ))[art]
    bretter(s, (-5, 5), (0, 12), 0, 0.14, 0.833, lambda k: a if (k // 2) % 2 == 0 else b, 3 + art)
    for z0, z1, y in ((0, 2.3, -0.26), (11.3, 12, -0.3)):
        kiste(s, (-5, 5), (y, -0.1), (z0, z1), a if art != 2 else HOLZ)
    if art != 2:
        for z in (0.12, 2.35, 11.25):
            kiste(s, (-5, 5), (-0.4, -0.1), (z - 0.1, z + 0.1), GOLD, 0.05)
        for x in (-3.33, 0, 3.33):
            s.minus(quader((x, -0.27, 1.24), (1.4, 0.05, 0.75), rund=0.02), b)
            s.plus(ellipsoid((x, -0.22, 1.24), (0.7, 0.13, 0.42)), GOLD)
    else:
        for x in (-4.9, -1.66, 1.66, 4.9):
            kiste(s, (x - 0.12, x + 0.12), (-0.36, -0.1), (0, 12), HOLZ)
        kiste(s, (-5, 5), (-0.34, -0.1), (5.9, 6.15), HOLZ)
        s.plus(stab((-4.8, -0.25, 0.3), (-1.8, -0.25, 5.8), 0.11), HOLZ)
    for x in (-4.85, -1.66, 1.66, 4.85):
        kiste(s, (x - 0.14, x + 0.14), (0.1, 0.48), (0, 12), HOLZ)
    for z in (0.15, 6, 11.85):
        kiste(s, (-5, 5), (0.1, 0.42), (z - 0.14, z + 0.14), HOLZ)
    s.plus(stab((-4.8, 0.28, 0.3), (-1.8, 0.28, 5.8), 0.13), HOLZ)
    s.plus(stab((4.8, 0.28, 6.3), (1.8, 0.28, 11.7), 0.13), HOLZ)
    rnd = np.random.default_rng(art)
    for _ in range(3):  # ausgebrochene Kanten
        x, z = rnd.uniform(-4.5, 4.5), rnd.uniform(3, 10)
        s.minus(frei(lambda p, x=x, z=z: np.maximum(np.hypot((p[..., 0] - x) * 1.5, (p[..., 2] - z) * 0.5) - 0.3 + 0.13 * rauschen(p, 1.2, 101), p[..., 1] + 0.02), (x - 0.6, -0.3, z - 1.3), (x + 0.6, 0.05, z + 1.3)), HOLZ)
    return s


def traufe():
    """Geschwungener Zierfries, 10 breit, mit Birnen und Zacken. Gehört oben auf die Schauseite."""
    s = Skulptur((-5.02, -0.5, -1.0), (5.02, 0.3, 3.1), 0.024)

    def umriss(x):
        u = np.abs((x / 5 + 1) % 1 - 0.5) * 2
        return 1.3 + 1.2 * np.cos(u * np.pi / 2) ** 2 + 0.15 * np.cos(u * 9), -0.35 - 0.45 * np.abs(np.sin((x + 5) / 10 * np.pi * 8))

    def brett(p):
        o, u = umriss(p[..., 0])
        return np.maximum(np.maximum(p[..., 2] - o, u - p[..., 2]) * 0.6, np.maximum(np.abs(p[..., 1]) - 0.1, np.abs(p[..., 0]) - 5))

    def kante(p):
        o, u = umriss(p[..., 0])
        return np.maximum(np.hypot(np.minimum(np.abs(p[..., 2] - o + 0.05), np.abs(p[..., 2] - u - 0.05)) * 0.6, p[..., 1] + 0.1) - 0.08, np.abs(p[..., 0]) - 5)

    s.plus(frei(brett, s.lo, (5.02, 0.3, 3)), ROT)
    s.bemale(lambda p: np.where(p[..., 2] < 0.15, np.where(np.floor((p[..., 0] + 5) / 1.25) % 2 > 0, CREME, BLAU), -1))
    s.plus(frei(kante, s.lo, (5.02, 0.1, 3.05)), GOLD)
    kiste(s, (-5, 5), (-0.24, 0), (0.1, 0.28), GOLD, 0.05)
    for a in (-2.5, 2.5):
        s.plus(ellipsoid((a, -0.1, 1.25), (0.62, 0.22, 0.62)), GLAS)
        s.plus(reif((a, -0.14, 1.25), 0.66, 0.09, LIEGEND), GOLD)
        for b in (-1, 1):
            volute(s, (a + b * 1.35, -0.14, 0.85), 0.42, b, 1, GOLD, 0.075)
    for j in range(12):
        x = -4.58 + j * 0.833
        s.plus(ellipsoid((x, -0.27, 0.19), (0.07, 0.07, 0.07)), DUNKEL)
        if zufall(j, 4) > 0.3:
            s.plus(ellipsoid((x, -0.37, 0.19), (0.095, 0.11, 0.095)), LICHT)
    return s


def bogen():
    """Torbogen um eine Öffnung 10 breit, 10 hoch: Pfosten, geschwungener Sturz, Birnen, oben ein lachendes Gesicht."""
    s = Skulptur((-6.5, -1.1, 0), (6.5, 0.9, 14.2), 0.04)
    for a in (-1, 1):
        kiste(s, (a * 5.55 - 0.5, a * 5.55 + 0.5), (-0.5, 0.62), (0, 10.4), ROT, 0.05)
        kiste(s, (a * 5.55 - 0.68, a * 5.55 + 0.68), (-0.7, 0.7), (0, 1.2), BLAU, 0.06)
        kiste(s, (a * 5.55 - 0.68, a * 5.55 + 0.68), (-0.7, 0.7), (9.9, 10.5), GOLD, 0.1)
        kurve = [(a * 5.55 + 0.34 * np.cos(u), -0.62 + 0.2 * np.sin(u), 1.3 + u * 0.27) for u in np.linspace(0, 31, 150)]
        s.plus(zug(Kurve(kurve, 0.13, n=500)), GOLD, 0.02)

    def sturz(p):
        u = p[..., 0] / 6.2
        o = 11.3 + 2.4 * np.maximum(np.cos(np.clip(u, -1, 1) * np.pi / 2), 0) ** 1.5
        return np.maximum(np.maximum(p[..., 2] - o, 10.0 + 0.5 * np.cos(u * np.pi) - 0.5 - p[..., 2]) * 0.7, np.maximum(np.abs(p[..., 1]) - 0.32, np.abs(p[..., 0]) - 6.2))

    def saum(p):
        o = 11.3 + 2.4 * np.maximum(np.cos(np.clip(p[..., 0] / 6.2, -1, 1) * np.pi / 2), 0) ** 1.5
        return np.maximum(np.hypot((p[..., 2] - o) * 0.7, p[..., 1] + 0.3) - 0.16, np.abs(p[..., 0]) - 6.3)

    s.plus(frei(sturz, (-6.4, -0.5, 9.3), (6.4, 0.5, 14)), BLAU)
    s.plus(frei(saum, (-6.4, -0.6, 10.8), (6.4, 0.2, 14.1)), GOLD)
    s.plus(ellipsoid((0, -0.25, 12.1), (1.0, 0.55, 1.25)), ZAHN)
    for a in (-1, 1):
        s.minus(ellipsoid((a * 0.38, -0.75, 12.4), (0.2, 0.3, 0.27)), DUNKEL, 0.04)
        s.plus(zug(Kurve([(a * 0.15, -0.8, 12.75), (a * 0.4, -0.76, 12.9), (a * 0.7, -0.6, 12.7)], 0.07)), DUNKEL)
        volute(s, (a * 2.5, -0.38, 11.9), 0.75, a, 1, GOLD, 0.13)
        volute(s, (a * 4.5, -0.38, 11.0), 0.5, -a, 1, GOLD, 0.1)
    s.minus(zug(Kurve([(-0.6, -0.72, 11.9), (-0.3, -0.85, 11.55), (0, -0.9, 11.45), (0.3, -0.85, 11.55), (0.6, -0.72, 11.9)], 0.09, 0.15, (0, 0, 1))), DUNKEL)
    s.plus(ellipsoid((0, -0.85, 12.05), (0.17, 0.25, 0.2)), ROT, 0.03)
    for j in range(17):
        u = (j - 8) / 8.6
        z = 11.05 + 2.1 * np.cos(u * np.pi / 2) ** 1.5
        if abs(u) > 0.2:
            s.plus(ellipsoid((u * 6.1, -0.36, z), (0.11, 0.1, 0.11)), DUNKEL)
            if zufall(j, 8) > 0.35:
                s.plus(ellipsoid((u * 6.1, -0.48, z), (0.14, 0.15, 0.14)), LICHT)
    return s


def binder():
    """Dachbinder aus Stahl, 20 lang entlang X, Oberkante bei 0."""
    s = Skulptur((-10.05, -0.35, -1.7), (10.05, 0.35, 0.05), 0.045)
    for z, y in ((-0.15, 0), (-1.5, 0)):
        kiste(s, (-10, 10), (y - 0.13, y + 0.13), (z - 0.13, z + 0.13), EISEN, 0.03)
        kiste(s, (-10, 10), (y - 0.28, y + 0.28), (z + (0.08 if z > -1 else -0.16), z + (0.15 if z > -1 else -0.08)), EISEN, 0.0)
    for j in range(10):
        a, b = -10 + j * 2, -8 + j * 2
        s.plus(stab((a, 0, -0.2 if j % 2 else -1.45), (b, 0, -1.45 if j % 2 else -0.2), 0.1), EISEN)
    return s


def schrank(art):
    """Versteck 4,4 breit, 8 hoch, 3,8 tief. art 0: Garderobenschrank mit Lamellentür, art 1: Umkleide mit Vorhang."""
    s = Skulptur((-2.5, -2.45, 0), (2.5, 2.1, 8.5), 0.03)
    grund = (GRUEN, BLAU)[art]
    kiste(s, (-2.12, 2.12), (-1.8, 1.82), (0.15, 7.6), grund)
    s.minus(quader((0, -1.6, 3.95), (1.7, 1.2, 3.35)), DUNKEL)
    kiste(s, (-2.4, 2.4), (-2.05, 2.0), (7.5, 7.85), GOLD, 0.06)
    kiste(s, (-2.25, 2.25), (-1.95, 1.9), (0, 0.5), HOLZ, 0.05)
    s.plus(frei(lambda p: np.maximum(np.hypot(p[..., 0] / 2.1, (p[..., 2] - 7.7) / 0.75) - 1, np.abs(p[..., 1] + 1.75) - 0.12) * 0.6, (-2.2, -1.95, 7.7), (2.2, -1.5, 8.5)), grund)
    volute(s, (-0.55, -1.92, 7.98), 0.28, -1, 1, GOLD, 0.06)
    volute(s, (0.55, -1.92, 7.98), 0.28, 1, 1, GOLD, 0.06)
    for a in (-1, 1):
        s.plus(drehteil([(0.5, 0.2), (0.9, 0.2), (1.0, 0.13), (3.8, 0.17), (4, 0.22), (4.2, 0.17), (6.9, 0.12), (7.1, 0.2), (7.5, 0.2)], mitte=(a * 2.0, -1.82)), GOLD)
    if art == 0:
        for a in (-1, 1):  # zwei Türflügel, einer steht einen Spalt offen
            m = dreh("z", 0.0 if a < 0 else 0.22)
            o = np.array([a * 1.68, -1.72, 0])
            ort = lambda x, y, z: o + m @ np.array([-a * x, y, z])
            for x in (0.1, 1.55):
                s.plus(quader(ort(x, 0, 3.95), (0.12, 0.08, 3.3), m, 0.02), grund)
            for z in (0.8, 4.0, 7.1):
                s.plus(quader(ort(0.83, 0, z), (0.8, 0.08, 0.16), m, 0.02), grund)
            for z in np.arange(1.2, 7.0, 0.3):
                if abs(z - 4.0) > 0.25:
                    s.plus(quader(ort(0.83, 0, z), (0.68, 0.045, 0.17), m @ dreh("x", 0.6)), HOLZ if zufall(int(z * 10)) > 0.25 else grund)
            s.plus(ellipsoid(ort(1.5, -0.14, 3.6), (0.09, 0.12, 0.09)), MESSING)
    else:
        def vorhang(p):
            x = p[..., 0]
            t = np.clip((7.0 - p[..., 2]) / 6.5, 0, 1)
            y = -1.66 + (0.07 + 0.09 * t) * np.sin(x * 9 + 1.5 * np.sin(x * 2.3 + t))
            spalt = np.abs(x - 0.25) - 0.12 - 0.4 * t**2
            return np.maximum(np.maximum(np.abs(p[..., 1] - y) * 0.7 - 0.05, np.abs(x) - 1.72), np.maximum(-spalt, np.maximum(0.35 + 0.1 * np.sin(x * 4) - p[..., 2], p[..., 2] - 7.05)))

        s.plus(frei(vorhang, (-1.75, -2.0, 0.2), (1.75, -1.3, 7.1)), TUCHR)
        s.plus(stab((-1.8, -1.7, 7.0), (1.8, -1.7, 7.0), 0.07), MESSING)
    return s


def garderobe():
    """Kleiderständer mit Mänteln, Hüten und Masken: hier verkleidet sich Hasan."""
    s = Skulptur((-3.1, -1.1, 0), (3.1, 1.1, 7.2), 0.03)
    for a in (-1, 1):
        s.plus(stab((a * 2.6, 0, 0.1), (a * 2.6, 0, 6.4), 0.09), EISEN)
        s.plus(stab((a * 2.6, -0.95, 0.1), (a * 2.6, 0.95, 0.1), 0.09), EISEN)
    s.plus(stab((-2.6, 0, 6.4), (2.6, 0, 6.4), 0.08), EISEN)
    s.plus(stab((-2.6, 0, 0.9), (2.6, 0, 0.9), 0.06), EISEN)
    for j, (x, art, lang) in enumerate(((-1.9, TUCHR, 4.3), (-1.0, SCHWARZ, 3.9), (0.0, TUCHC, 3.2), (0.95, BLAU, 4.5), (1.85, SCHWARZ, 3.5))):
        m = dreh("z", 1.15 + 0.2 * np.sin(j * 2.4))
        q = lambda u, v, z: np.array([x, 0, z]) + m @ np.array([u, v, 0])

        def mantel(p, x=x, m=m, lang=lang, j=j):
            v = (p - np.array([x, 0, 0], F)) @ m.astype(F)
            t = np.clip((6.05 - p[..., 2]) / lang, 0, 1)
            breit, tief = 0.62 + 0.26 * t, 0.2 + 0.16 * t
            w = np.arctan2(v[..., 1] / tief, v[..., 0] / breit)
            r = np.hypot(v[..., 0] / breit, v[..., 1] / tief) + 0.1 * t * np.cos(w * 9 + j)
            schulter = p[..., 2] - 6.1 + 0.55 * (v[..., 0] / 0.75) ** 2
            return np.maximum((r - 1) * tief * 0.8, np.maximum(schulter * 0.7, 6.05 - lang - p[..., 2] + 0.08 * np.sin(w * 5)))

        s.plus(frei(mantel, (x - 1, -1, 5.9 - lang), (x + 1, 1, 6.2)), art)
        for a in (-1, 1):
            s.plus(zug(Kurve([q(a * 0.55, 0, 5.75), q(a * 0.78, -0.05, 4.9), q(a * 0.74, -0.12, 3.9)], [0.2, 0.19, 0.17])), art, 0.06)
        s.plus(stab(q(0, 0, 6.0), (x, 0, 6.5), 0.035), EISEN)
        for k in range(4):
            s.plus(ellipsoid(q(0.02, -0.27 - 0.03 * k, 5.2 - k * 0.5), (0.06, 0.07, 0.06)), MESSING)
    for x, art in ((-2.1, ZAHN), (0.5, ROSA), (2.2, ZAHN)):  # Masken am Ständer
        o = np.array([x, -0.55, 5.9 if x else 5.5])
        s.plus(ellipsoid(o, (0.42, 0.2, 0.56)), art)
        for a in (-1, 1):
            s.minus(ellipsoid(o + [a * 0.16, -0.17, 0.12], (0.1, 0.14, 0.08)), DUNKEL)
        s.minus(zug(Kurve([o + [-0.22, -0.16, -0.16], o + [0, -0.2, -0.27], o + [0.22, -0.16, -0.16]], 0.04, 0.09, (0, 0, 1))), DUNKEL)
        s.plus(ellipsoid(o + [0, -0.2, -0.02], (0.06, 0.1, 0.12)), art, 0.03)
    for x in (-1.3, 1.5):  # Zylinderhüte auf der Stange
        s.plus(drehteil([(6.5, 0.55), (6.56, 0.55), (6.6, 0.33), (7.1, 0.37), (7.14, 0.3)], mitte=(x, 0)), SCHWARZ)
    return s


def zaun():
    """Bauzaun 20 lang, 14 hoch: rostiges Wellblech an Pfosten, alte Plakate. Den Draht spannt die Karte."""
    s = Skulptur((-10.05, -0.75, 0), (10.05, 0.75, 15.7), 0.055)

    def blech(p):
        i = np.floor((p[..., 0] + 10) / 2.5)
        y = 0.1 * np.sin(p[..., 0] * 7.54) + (zufall(i, 2) - 0.5) * 0.12
        oben = 13.9 - 0.35 * zufall(i, 6)
        return np.maximum(np.abs(p[..., 1] - y) * 0.75 - 0.075, np.maximum(p[..., 2] - oben, np.abs(p[..., 0]) - 10))

    s.plus(frei(blech, (-10, -0.4, 0), (10, 0.4, 14)), EISEN)
    s.bemale(lambda p: np.where(zufall(np.floor((p[..., 0] + 10) / 2.5), 7) > 0.68, GRUEN, EISEN))
    for x in (-9.85, -3.3, 3.3, 9.85):
        kiste(s, (x - 0.15, x + 0.15), (0.12, 0.45), (0, 15.3), EISEN)
    for z in (2, 7, 12):
        kiste(s, (-10, 10), (0.12, 0.36), (z - 0.12, z + 0.12), EISEN)
    rnd = np.random.default_rng(3)
    for x, z, b, h, art in ((-6.2, 5.6, 1.1, 1.6, ZAHN), (-1.4, 5.1, 1.0, 1.5, ROSA), (0.9, 5.9, 1.1, 1.5, ZAHN), (6.4, 5.3, 1.2, 1.7, CREME)):
        w = rnd.uniform(-0.08, 0.08)
        s.plus(frei(lambda p, x=x, z=z, b=b, h=h, w=w: np.maximum(np.maximum(np.abs((p[..., 0] - x) + w * (p[..., 2] - z)) - b, np.abs((p[..., 2] - z) - w * (p[..., 0] - x)) - h), np.abs(p[..., 1] + 0.2) - 0.08), (x - b - 0.3, -0.35, z - h - 0.3), (x + b + 0.3, 0, z + h + 0.3)), art)
        s.bemale(lambda p, x=x, z=z, h=h: np.where((np.hypot((p[..., 0] - x) / 0.55, (p[..., 2] - z - 0.35) / 0.7) < 1) & (p[..., 1] < -0.22), ROT, np.where((np.abs(p[..., 2] - z + h * 0.62) < 0.18) & (np.abs(p[..., 0] - x) < 0.8) & (p[..., 1] < -0.22), DUNKEL, -1)), (x - b, -0.35, z - h), (x + b, 0, z + h))
    return s


def tafel(text):
    """Schild 10 breit, 2,2 hoch (mit | im Text zwei Zeilen, 3,6 hoch): Rahmen, erhabene Buchstaben, Birnen. Mitte im Ursprung."""
    zeilen = text.split("|")
    h = 1.05 if len(zeilen) == 1 else 1.75
    s = Skulptur((-5.3, -0.4, -h - 0.3), (5.3, 0.22, h + 0.3), 0.024)

    def brett(p):
        ende = 5.0 - 0.4 * np.cos(np.clip(p[..., 2] / h, -1, 1) * 3.15) ** 2
        return np.maximum(np.maximum(np.abs(p[..., 2]) - h, np.abs(p[..., 0]) - ende) * 0.9, np.abs(p[..., 1]) - 0.1)

    def leiste(p):
        d = np.maximum(np.abs(p[..., 2]) - h + 0.02, np.abs(p[..., 0]) - 5.0 + 0.4 * np.cos(np.clip(p[..., 2] / h, -1, 1) * 3.15) ** 2)
        return np.hypot(d, p[..., 1] + 0.1) - 0.1

    s.plus(frei(brett, s.lo, (5.3, 0.2, h + 0.25)), ROT)
    s.plus(frei(leiste, s.lo, (5.3, 0.1, h + 0.25)), GOLD)
    for k, zeile in enumerate(zeilen):
        z = 0 if len(zeilen) == 1 else 0.68 - 1.36 * k
        schrift(s, zeile, 0.95 if len(zeilen) == 1 else 1.05, (0, -0.14, z), CREME, 0.1, 8.5, schief=len(zeile) * 2 // 3 if k == len(zeilen) - 1 else None)
    for j, x in enumerate(np.linspace(-4.4, 4.4, 14)):
        for a in (-1, 1):
            s.plus(ellipsoid((x, -0.2, a * (h - 0.02)), (0.07, 0.06, 0.07)), DUNKEL)
            if (j * 5 + a) % 3:
                s.plus(ellipsoid((x, -0.28, a * (h - 0.02)), (0.085, 0.09, 0.085)), LICHT)
    return s


# ---------- Puppen: dieselben zwei sitzen und stehen überall, mit wechselnden Masken ----------
def puppenkopf(s, o, hut):
    """Glatter Kopf ohne Gesicht, davor wird eine Maske geschnallt. o = Kopfmitte."""
    o = np.asarray(o, float)
    s.plus(stab(o - [0, 0, 0.9], o, 0.2), HOLZ)
    s.plus(ellipsoid(o, (0.44, 0.48, 0.58)), HAUT, 0.06)
    s.plus(frei(lambda p: np.hypot(np.abs(np.hypot((p[..., 0] - o[0]) / 0.47, (p[..., 1] - o[1]) / 0.51) - 1) * 0.47, p[..., 2] - o[2] - 0.06) - 0.05, o - 0.6, o + 0.6), DUNKEL)
    if hut:
        z = o[2] + 0.42
        s.plus(drehteil([(z, 0.78), (z + 0.07, 0.78), (z + 0.1, 0.47), (z + 0.95, 0.54), (z + 1.0, 0.45)], mitte=o[:2]), SCHWARZ)
        s.plus(reif(o + [0, 0, 0.6], 0.49, 0.06), TUCHR)


def mantelpuppe():
    """Stehende Puppe im langen, zerrissenen Mantel, Zylinder auf dem Kopf, Hände wie zur Begrüßung."""
    s = Skulptur((-2.3, -1.7, 0), (2.3, 1.1, 7.4), 0.028)

    def mantel(p):
        t = np.clip((5.1 - p[..., 2]) / 4.9, 0, 1)
        w = np.arctan2(p[..., 1], p[..., 0])
        r = np.hypot(p[..., 0] / (0.7 + 0.5 * t**1.4), p[..., 1] / (0.42 + 0.55 * t**1.4)) + (0.03 + 0.09 * t) * np.cos(w * 11 + 2 * np.sin(p[..., 2])) + 0.02
        saum = 0.25 + 0.3 * np.maximum(rauschen(p * [1, 1, 0], 0.7, 103), -0.4)
        return np.maximum((r - 1) * 0.45, np.maximum(p[..., 2] - 5.25 + 0.6 * (p[..., 0] / 0.8) ** 2, saum - p[..., 2]))

    s.plus(frei(mantel, (-1.5, -1.3, 0), (1.5, 1.1, 5.4)), SCHWARZ)
    for a in (-1, 1):
        s.plus(ellipsoid((a * 0.28, -0.35, 0.14), (0.24, 0.5, 0.16)), DUNKEL)
        hand = np.array([a * 1.55, -1.15, 3.3 + (0.7 if a > 0 else 0)])
        s.plus(zug(Kurve([(a * 0.6, 0, 4.85), (a * 1.2, -0.25, 3.9), hand], [0.28, 0.25, 0.27])), SCHWARZ, 0.1)
        s.plus(ellipsoid(hand + [a * 0.05, -0.16, 0], (0.19, 0.25, 0.12)), ZAHN)
        for k in range(4):
            s.plus(zug(Kurve([hand + [a * 0.05 + (k - 1.5) * 0.1, -0.33, 0], hand + [a * 0.1 + (k - 1.5) * 0.15, -0.62, 0.05], hand + [a * 0.12 + (k - 1.5) * 0.17, -0.8, -0.1]], 0.05)), ZAHN, 0.02)
        s.plus(quader((a * 0.22, -0.43, 4.5), (0.14, 0.05, 0.55), dreh("y", a * 0.3), 0.03), TUCHR)
    for z in (3.9, 3.4, 2.9, 2.4):
        s.plus(ellipsoid((0, -0.53 - (4.2 - z) * 0.07, z), (0.08, 0.07, 0.08)), MESSING)
    for a in (-1, 1):
        s.plus(ellipsoid((a * 0.24, -0.45, 5.0), (0.25, 0.12, 0.15), dreh("y", a * 0.2)), TUCHR)
    puppenkopf(s, (0, -0.08, 5.95), True)
    return s


def sitzpuppe():
    """Sitzende Puppe im alten Anzug, Hände auf den Knien. Ursprung auf der Sitzfläche."""
    s = Skulptur((-1.25, -2.05, -2.1), (1.25, 0.85, 3.5), 0.026)
    s.plus(zug(Kurve([(0, 0.05, 0.1), (0, 0.1, 0.8), (0, 0.0, 1.6), (0, -0.05, 1.95)], [0.58, 0.52, 0.68, 0.4], [0.4, 0.38, 0.4, 0.25])), BLAU)
    for a in (-1, 1):
        s.plus(zug(Kurve([(a * 0.3, 0, 0.12), (a * 0.36, -0.8, 0.2), (a * 0.38, -1.4, 0.15)], [0.33, 0.29, 0.25])), SCHWARZ, 0.08)
        s.plus(zug(Kurve([(a * 0.38, -1.4, 0.12), (a * 0.38, -1.38, -0.8), (a * 0.4, -1.35, -1.75)], [0.25, 0.22, 0.25])), SCHWARZ, 0.06)
        s.plus(ellipsoid((a * 0.42, -1.55, -1.9), (0.2, 0.46, 0.17)), DUNKEL)
        s.plus(zug(Kurve([(a * 0.6, 0, 1.75), (a * 0.9, -0.15, 1.0), (a * 0.45, -1.05, 0.55)], [0.24, 0.21, 0.17])), BLAU, 0.08)
        s.plus(ellipsoid((a * 0.42, -1.22, 0.48), (0.17, 0.24, 0.1)), ZAHN)
        for k in range(4):
            s.plus(stab((a * 0.42 + (k - 1.5) * 0.085, -1.36, 0.48), (a * 0.42 + (k - 1.5) * 0.1, -1.62, 0.32), 0.045), ZAHN)
        s.plus(ellipsoid((a * 0.2, -0.4, 1.85), (0.22, 0.1, 0.13), dreh("y", a * 0.25)), TUCHR)
        s.plus(quader((a * 0.22, -0.38, 1.35), (0.11, 0.05, 0.5), dreh("y", a * 0.25), 0.03), SCHWARZ)
    s.plus(ellipsoid((0, -0.42, 1.83), (0.09, 0.1, 0.1)), TUCHR)
    for z in (1.3, 0.95, 0.6):
        s.plus(ellipsoid((0, -0.41, z), (0.06, 0.06, 0.06)), MESSING)
    puppenkopf(s, (0, -0.1, 2.62), False)
    return s


# ---------- Haupttor ----------
def maultor():
    """Riesiges lachendes Clowngesicht aus Holz, man geht durch den Mund. 28 breit, Öffnung 19 breit."""
    s = Skulptur((-15.2, -5.4, 0), (15.2, 2.4, 25.4), 0.06)

    def offen(p):
        x, z = p[..., 0], p[..., 2]
        return np.where(z < 8, np.abs(x) - 9.7, (np.hypot(x / 9.7, (z - 8) / 6.2) - 1) * 6.2)

    def kopf(p):
        q = np.stack([p[..., 0] / 14.2, (p[..., 1] - 1.6) / 3.6, (p[..., 2] - 9.5) / 13.2], -1)
        return np.maximum((np.linalg.norm(q, axis=-1) - 1) * 3.2, p[..., 1] - 1.7)

    s.plus(frei(kopf, (-15, -3, 0), (15, 2, 23.2)), ZAHN)
    for a in (-1, 1):
        kiste(s, (min(a * 10, a * 14), max(a * 10, a * 14)), (-1.2, 1.9), (0, 9), ZAHN, 0.3)
        s.plus(ellipsoid((a * 11.4, -0.9, 12.0), (2.7, 1.5, 2.3)), ROSA, 0.5)
    # Bretterfugen und lange Risse
    for z in np.arange(1.4, 22, 1.55):
        s.minus(frei(lambda p, z=z: np.maximum(np.abs(p[..., 2] - z - 0.05 * np.sin(p[..., 0])) - 0.035, p[..., 1] - 0.9), (-15, -4, z - 0.15), (15, 1, z + 0.15)), None, 0.03)
    s.minus(frei(offen, (-10, -6, 0), (10, 3, 14.4)), DUNKEL)
    # Lippen
    def lippe(p):
        return np.hypot(offen(p) - 0.55, p[..., 1] + 1.55) - 0.95 - 0.18 * np.clip(p[..., 2] - 8, 0, 6) / 6

    s.plus(frei(lippe, (-11.6, -3, 0), (11.6, 0, 16.2)), ROT, 0.1)
    # Zähne: große Bretter, einer fehlt, einer hängt schief
    for j in range(11):
        w = (j - 5) * 0.262
        if j == 7:
            continue
        o = np.array([np.sin(w) * 9.0, -1.0, 8 + np.cos(w) * 5.6])
        m = dreh("y", w * 0.55 + (0.3 if j == 3 else 0))
        s.plus(quader(o - m @ np.array([0, 0, 0.55]), (0.95, 0.28, 1.15 - 0.03 * abs(j - 5)), m, 0.25), ZAHN)
    for a in (-1, 1):
        for j in range(4):
            s.plus(quader((a * 9.15, -1.0, 1.6 + j * 1.95), (0.75, 0.28, 0.85), dreh("y", 0.05 * (-1) ** j), 0.25), ZAHN)
    # Augen: tiefe Höhlen, darin je eine kaputte Lampe
    for a in (-1, 1):
        s.plus(reif((a * 5.0, -0.95, 18.2), 2.05, 0.5, dreh("z", a * 0.25) @ LIEGEND, (1, 1.15)), BLAU, 0.15)
        s.minus(ellipsoid((a * 5.0, -2.2, 18.2), (1.75, 2.1, 2.05)), DUNKEL)
        s.plus(ellipsoid((a * 4.7, -1.0, 18.0), (0.85, 0.7, 0.85)), ZAHN)
        s.plus(ellipsoid((a * 4.6, -1.62, 18.0), (0.34, 0.2, 0.34)), ROT)
        s.plus(zug(Kurve([(a * 2.4, -1.0, 20.3), (a * 4.9, -0.5, 21.3), (a * 7.5, -0.2, 19.7)], [0.3, 0.55, 0.25], [0.7, 0.9, 0.6])), DUNKEL, 0.05)
        s.plus(zug(Kurve([(a * 8.6, -1.9, 14.6), (a * 10.3, -2.2, 15.6), (a * 11.8, -1.6, 16.6)], 0.22)), ROT, 0.1)
        # Haarbüschel aus Spiralen
        for k in range(6):
            w = 0.25 + k * 0.24
            o = np.array([a * (13.2 - k * 0.55), 0.1 - 0.2 * (k % 2), 10.5 + k * 1.75])
            t = np.linspace(0, 2.1 * np.pi, 22)
            r = (1.55 - 0.08 * k) * np.exp(-0.25 * t)
            s.plus(zug(Kurve([o + [a * rr * np.cos(u), -0.25 * np.sin(u * 0.5), rr * np.sin(u)] for u, rr in zip(t, r)], np.linspace(0.55, 0.3, 22), n=90)), ROT if k % 2 else GOLD, 0.05)
        kiste(s, (min(a * 9.95, a * 14.3), max(a * 9.95, a * 14.3)), (-2.0, 2.1), (0, 1.1), BLAU, 0.12)
        kiste(s, (min(a * 9.95, a * 14.3), max(a * 9.95, a * 14.3)), (-2.1, 2.2), (1.1, 1.5), GOLD, 0.15)
    s.plus(ellipsoid((0, -3.1, 16.9), (1.75, 1.8, 1.65)), ROT, 0.15)
    # Zylinder, schief aufgesetzt
    m = dreh("y", 0.16)
    o = np.array([0.8, 0, 21.6])
    s.plus(scheibe(o, 4.6, 0.22, m, 0.15), SCHWARZ)
    s.plus(scheibe(o + m @ np.array([0, 0, 1.7]), 2.9, 1.7, m, 0.12), SCHWARZ)
    s.plus(scheibe(o + m @ np.array([0, 0, 0.75]), 3.02, 0.45, m, 0.05), TUCHR)
    # Birnen auf der Oberlippe
    for j in range(15):
        w = (j - 7) * 0.2
        o = np.array([np.sin(w) * 10.9, -2.55, 8 + np.cos(w) * 7.5])
        s.plus(ellipsoid(o, (0.2, 0.2, 0.2)), DUNKEL)
        if zufall(j, 11) > 0.35:
            s.plus(ellipsoid(o - [0, 0.22, 0], (0.25, 0.27, 0.25)), LICHT)
    return s


def torblatt():
    """Schmiedeeiserner Torflügel, 9,8 breit. Ursprung am Scharnier unten, der Flügel zeigt nach +X."""
    s = Skulptur((-0.3, -0.45, 0), (10.1, 0.45, 13.9), 0.045)
    hoch = lambda x: 11.0 + 2.6 * np.sin(np.clip(x / 9.8, 0, 1) * np.pi / 2)
    for x in (0.12, 9.68):
        kiste(s, (x - 0.16, x + 0.16), (-0.16, 0.16), (0.2, hoch(x)), EISEN)
    for z in (0.45, 4.6, 5.1, 9.9):
        kiste(s, (0, 9.8), (-0.13, 0.13), (z - 0.12, z + 0.12), EISEN)
    s.plus(zug(Kurve([(x, 0, hoch(x) - 0.2) for x in np.linspace(0, 9.8, 12)], 0.13)), EISEN)
    for j in range(1, 13):
        x = j * 9.8 / 13
        krumm = 0.14 * np.sin(j * 3.1)
        s.plus(zug(Kurve([(x, 0, 0.4), (x + krumm, 0, 2.5), (x, 0, 5), (x, 0, hoch(x) + 0.05)], 0.085)), EISEN)
        s.plus(ellipsoid((x, 0, hoch(x) + 0.2), (0.12, 0.1, 0.35)), GOLD)
        if j % 3 == 2:
            volute(s, (x, -0.08, 7.5), 0.85, 1 if j % 2 else -1, 1, EISEN, 0.11)
            volute(s, (x, -0.08, 2.6), 0.7, -1 if j % 2 else 1, -1, EISEN, 0.1)
    s.plus(ellipsoid((8.9, -0.1, 7.3), (0.75, 0.25, 0.95)), ZAHN)
    for a in (-1, 1):
        s.minus(ellipsoid((8.9 + a * 0.28, -0.4, 7.5), (0.16, 0.2, 0.13)), DUNKEL)
    s.minus(zug(Kurve([(8.5, -0.3, 7.05), (8.9, -0.36, 6.8), (9.3, -0.3, 7.05)], 0.06, 0.1, (0, 0, 1))), DUNKEL)
    return s


# ---------- Kassenhaus ----------
def kassenbau():
    """Kassenhäuschen 10 x 10 mit offenem Schalter vorn (-Y), gestreiftes Zeltdach, Krone."""
    s = Skulptur((-6.1, -6.3, 0), (6.1, 5.8, 15.6), 0.06)
    kiste(s, (-5, 5), (-5, 5), (0, 3.5), ROT, 0.05)
    for a in np.linspace(-3.4, 3.4, 3):
        for m, v in ((np.eye(3), -1), (dreh("z", np.pi / 2), 1), (dreh("z", -np.pi / 2), 1)):
            o = m @ np.array([a, -5.02, 1.9])
            s.minus(quader(o, (1.35, 0.14, 1.05), m, 0.04), CREME)
            s.plus(ellipsoid(m @ np.array([a, -4.98, 1.9]), (0.95, 0.24, 0.7), m), GOLD)
    kiste(s, (-5.15, 5.15), (-5.15, 5.15), (0, 0.55), BLAU, 0.08)
    kiste(s, (-5.3, 5.3), (-5.7, 5.2), (3.4, 3.75), ZAHN, 0.1)
    kiste(s, (-5, 5), (4.3, 5), (3.6, 10.3), BLAU)
    for a in (-1, 1):
        kiste(s, (min(a * 4.35, a * 5), max(a * 4.35, a * 5)), (-4.9, 5), (3.6, 10.3), ROT)
        s.minus(quader((a * 4.7, 0, 7.0), (0.9, 2.6, 1.7), rund=0.1), DUNKEL)
        s.plus(drehteil([(3.7, 0.5), (4.2, 0.5), (4.35, 0.3), (6.6, 0.38), (6.8, 0.48), (7, 0.36), (9.3, 0.27), (9.5, 0.45), (10.2, 0.5)], mitte=(a * 4.75, -4.95)), GOLD)
        s.plus(quader((a * 4.72, 0, 7.0), (0.07, 0.09, 1.8)), GOLD)
        s.plus(quader((a * 4.72, 0, 7.0), (0.07, 2.7, 0.09)), GOLD)
    # Schalterbogen, Gitter, Zahlmulde
    def front(p):
        loch = np.maximum(np.abs(p[..., 0]) - 3.5, p[..., 2] - 8.1 - 1.2 * np.cos(np.clip(p[..., 0] / 3.5, -1, 1) * np.pi / 2))
        return np.maximum(np.maximum(-loch, np.abs(p[..., 1] + 4.75) - 0.22) * 0.85, np.maximum(np.abs(p[..., 0]) - 4.9, np.abs(p[..., 2] - 7.0) - 3.3))

    s.plus(frei(front, (-5, -5.1, 3.6), (5, -4.4, 10.4)), ROT)
    for x in np.arange(-3.2, 3.3, 0.8):
        if abs(x) > 1.3:
            s.plus(stab((x, -4.75, 3.7), (x, -4.75, 9.2), 0.07), MESSING)
    s.minus(ellipsoid((0, -5.3, 3.85), (0.9, 0.45, 0.22)), MESSING)
    for a in (-1, 1):
        volute(s, (a * 2.6, -5.05, 9.55), 0.55, a, 1, GOLD, 0.11)
    for j, x in enumerate((-2.9, -2.1, 2.2, 3.0)):  # Regal mit Rollen voller Fahrkarten
        s.plus(scheibe((x, 3.9, 5.2 + (j % 2) * 1.6), 0.42, 0.3, LIEGEND, 0.05), ZAHN)
    for z in (4.7, 6.3, 7.9):
        kiste(s, (-4.3, 4.3), (3.3, 4.4), (z - 0.08, z + 0.08), HOLZ)
    # Dach: geschwungenes Zelt mit Streifen und Troddelsaum
    def dach(p):
        t = np.clip((p[..., 2] - 10.2) / 3.6, 0, 1)
        halb = 5.9 * (1 - t) ** 1.55 + 0.35
        r = np.maximum(np.abs(p[..., 0]), np.abs(p[..., 1] * 1.02))
        return np.maximum((r - halb) * 0.5, np.maximum(10.2 - p[..., 2], p[..., 2] - 13.8))

    s.plus(frei(dach, (-6, -6.2, 10.2), (6, 6, 13.9)), TUCHR)
    s.bemale(lambda p: np.where(p[..., 2] > 10.25, np.where(np.floor(np.where(np.abs(p[..., 0]) > np.abs(p[..., 1]), p[..., 1], p[..., 0]) / np.maximum(np.maximum(np.abs(p[..., 0]), np.abs(p[..., 1])), 0.01) * 3.5 + 20) % 2 > 0, TUCHC, TUCHR), -1))
    def saum(p):
        ax, ay = np.abs(p[..., 0]), np.abs(p[..., 1])
        laengs = np.where(ax > ay, p[..., 1], p[..., 0])
        unten = 9.75 - 0.45 * np.abs(np.sin(laengs * 1.6))
        return np.maximum(np.abs(np.maximum(ax, ay) - 5.95) - 0.08, np.maximum(unten - p[..., 2], p[..., 2] - 10.35) * 0.8)

    s.plus(frei(saum, (-6.1, -6.1, 9.2), (6.1, 6, 10.4)), GOLD)
    s.plus(drehteil([(13.6, 0.5), (13.8, 0.6), (14.0, 0.3), (14.3, 0.55), (14.7, 0.5), (14.9, 0.15), (15.5, 0.04)]), GOLD)
    return s


def taschenlampe():
    """Liegt auf dem Tresen, Länge entlang X."""
    s = Skulptur((-0.9, -0.35, 0), (0.95, 0.35, 0.66), 0.011)
    m = QUER
    for x0, x1, r, art in ((-0.8, 0.35, 0.18, GRUEN), (-0.85, -0.72, 0.2, CHROM), (0.3, 0.45, 0.22, CHROM), (0.45, 0.85, 0.3, CHROM)):
        s.plus(scheibe(((x0 + x1) / 2, 0, 0.3), r, (x1 - x0) / 2, m, 0.03), art)
    s.minus(scheibe((0.86, 0, 0.3), 0.24, 0.1, m, 0.0), LICHT)
    for x in np.arange(-0.6, 0.2, 0.1):
        s.minus(reif((x, 0, 0.3), 0.19, 0.016, m))
    s.plus(quader((0.1, 0, 0.5), (0.11, 0.05, 0.05), rund=0.03), ROT)
    return s


# ---------- Riesenrad ----------
def radsegment():
    """Ein Zwölftel des Rades um die X-Achse: Nabe im Ursprung, zeigt nach oben, Radius 23."""
    s = Skulptur((-3.5, -6.4, 0.5), (3.5, 6.4, 24.0), 0.065)
    for x in (-3, 3):
        for r, d in ((23, 0.2), (21.6, 0.15), (12.5, 0.14)):
            s.plus(zug(Kurve([(x, np.sin(w) * r, np.cos(w) * r) for w in np.linspace(-0.2618, 0.2618, 9)], d, n=60)), EISEN)
        s.plus(stab((x * 0.55, 0, 1), (x, 0, 23), 0.2, 0.16), EISEN)
        for a in (-1, 1):
            s.plus(stab((x * 0.8, 0, 6.5), (x, a * np.sin(0.2618) * 12.5, np.cos(0.2618) * 12.5), 0.11), EISEN)
            s.plus(stab((x, a * np.sin(0.2618) * 12.5, np.cos(0.2618) * 12.5), (x, a * np.sin(0.02) * 21.6, 21.6), 0.11), EISEN)
            s.plus(stab((x, a * np.sin(0.13) * 21.6, np.cos(0.13) * 21.6), (x, a * np.sin(0.2618) * 23, np.cos(0.2618) * 23), 0.1), EISEN)
        for j, w in enumerate(np.linspace(-0.22, 0.22, 7)):
            o = np.array([x * 1.06, np.sin(w) * 23, np.cos(w) * 23])
            s.plus(ellipsoid(o, (0.2, 0.2, 0.2)), ROT)
            if zufall(j, 3 + x) > 0.4:
                s.plus(ellipsoid(o + [np.sign(x) * 0.22, 0, 0], (0.22, 0.2, 0.2)), LICHT)
    for z in (12.5, 21.6):
        s.plus(stab((-3, 0, z), (3, 0, z), 0.13), EISEN)
    s.plus(stab((-3, 0, 21.6), (3, 0, 12.8), 0.1), EISEN)
    s.plus(stab((-3.1, 0, 23), (3.1, 0, 23), 0.2), EISEN)
    return s


def radnabe():
    s = Skulptur((-11.2, -2.3, -2.3), (11.2, 2.3, 2.3), 0.055)
    s.plus(scheibe((0, 0, 0), 0.7, 11.0, QUER, 0.1), EISEN)
    for x in (-1.8, 1.8):
        s.plus(scheibe((x, 0, 0), 2.1, 0.22, QUER, 0.08), ROT)
        s.plus(scheibe((x * 1.15, 0, 0), 1.3, 0.3, QUER, 0.1), GOLD)
        for j in range(12):
            w = j * np.pi / 6
            s.plus(ellipsoid((x * 1.16, np.sin(w) * 1.75, np.cos(w) * 1.75), (0.2, 0.17, 0.17)), EISEN)
    for x in (-10, 10):
        s.plus(scheibe((x, 0, 0), 1.35, 0.7, QUER, 0.15), EISEN)
    return s


def radbock():
    """A-Bock aus Stahlgitter, 34 hoch, Füße 16 auseinander (entlang Y)."""
    s = Skulptur((-1.0, -9.3, 0), (1.0, 9.3, 35.2), 0.075)
    for a in (-1, 1):
        for x in (-0.55, 0.55):
            for b in (-0.6, 0.6):
                s.plus(stab((x, a * 8 + b, 0.3), (x, a * 0.5 + b * 0.5, 34), 0.17), EISEN)
        for j in range(15):
            t0, t1 = j / 15, (j + 1) / 15
            g = lambda t, b: (a * (8 - 7.5 * t) + b * (1 - 0.5 * t), 0.3 + 33.7 * t)
            b = 0.6 * (-1) ** j
            for x in (-0.55, 0.55):
                (y0, z0), (y1, z1) = g(t0, b), g(t1, -b)
                s.plus(stab((x, y0, z0), (x, y1, z1), 0.11), EISEN)
        kiste(s, (-0.95, 0.95), (a * 8 - 1.2, a * 8 + 1.2), (0, 0.5), EISEN, 0.08)
    for z, y in ((9.5, 5.9), (20, 3.5)):
        for x in (-0.55, 0.55):
            s.plus(stab((x, -y, z), (x, y, z), 0.14), EISEN)
    s.plus(scheibe((0, 0, 34), 1.0, 0.85, QUER, 0.1), ROT)
    return s


def gondel():
    """Runde Gondel mit Schirmdach. Ursprung am Aufhängepunkt, der Korb hängt darunter."""
    s = Skulptur((-2.2, -2.2, -5.1), (2.2, 2.2, 0.35), 0.035)
    s.plus(drehteil([(-1.35, 2.1), (-1.25, 2.1), (-0.75, 1.3), (-0.35, 0.5), (-0.1, 0.25), (0.2, 0.2)]), TUCHR)
    s.minus(drehteil([(-1.5, 1.98), (-1.3, 1.95), (-0.85, 1.15), (-0.5, 0.4)]), TUCHC)
    s.bemale(lambda p: np.where((p[..., 2] > -1.5) & (np.floor((np.arctan2(p[..., 1], p[..., 0]) + 9.4248) / (np.pi / 6)) % 2 > 0), TUCHC, -1))
    s.plus(frei(lambda p: np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1]) - 2.05) - 0.06, np.maximum(p[..., 2] + 1.25, -1.6 - 0.18 * np.cos(np.arctan2(p[..., 1], p[..., 0]) * 12) - p[..., 2])), (-2.2, -2.2, -1.9), (2.2, 2.2, -1.2)), GOLD)

    def korb(p):
        r = np.hypot(p[..., 0], p[..., 1])
        w = np.arctan2(p[..., 1], p[..., 0])
        aus = np.interp(p[..., 2], [-4.9, -4.4, -3.2, -2.9], [1.25, 1.75, 1.9, 1.95])
        schale = np.abs(r - aus) - 0.085 - 0.03 * (np.cos(w * 12) > 0.8)
        tuer = np.maximum(np.abs(w + np.pi / 2) - 0.38, -4.2 - p[..., 2])
        wand_ = np.maximum(np.maximum(schale, -tuer), np.maximum(-4.9 - p[..., 2], p[..., 2] + 2.9))
        return np.minimum(wand_, np.maximum(r - aus, np.abs(p[..., 2] + 4.8) - 0.1))

    s.plus(frei(korb, (-2.1, -2.1, -5), (2.1, 2.1, -2.8)), ROT)
    s.bemale(lambda p: np.where((p[..., 2] < -2.8) & (np.abs(p[..., 2] + 3.6) < 0.32), CREME, -1))
    s.plus(reif((0, 0, -2.88), 1.95, 0.1), GOLD)
    for j in range(4):
        w = np.pi / 4 + j * np.pi / 2
        s.plus(stab((np.cos(w) * 1.85, np.sin(w) * 1.85, -2.9), (np.cos(w) * 1.85, np.sin(w) * 1.85, -1.35), 0.07), EISEN)
    s.plus(frei(lambda p: np.maximum(np.maximum(np.hypot(p[..., 0], p[..., 1]) - 1.8, 0.45 - p[..., 1]), np.abs(p[..., 2] + 4.0) - 0.1), (-1.8, 0.4, -4.2), (1.8, 1.8, -3.9)), HOLZ)
    return s


def schaltpult():
    """Kasten am Riesenrad mit Chipschlitz, Hebel, Lampen und Maske. 4,4 breit, 4,6 hoch."""
    s = Skulptur((-2.6, -1.3, 0), (2.6, 1.0, 5.9), 0.03)
    kiste(s, (-2.15, 2.15), (-0.75, 0.75), (0.25, 4.2), ROT, 0.06)
    kiste(s, (-2.35, 2.35), (-0.95, 0.9), (0, 0.4), EISEN, 0.05)
    kiste(s, (-2.35, 2.35), (-0.95, 0.9), (4.1, 4.4), GOLD, 0.08)
    s.minus(quader((0, -0.8, 1.6), (1.7, 0.12, 0.95), rund=0.03), CREME)
    for j in range(4):
        x = -1.35 + j * 0.9
        s.plus(reif((x, -0.72, 1.75), 0.28, 0.05, LIEGEND), MESSING)
        s.minus(quader((x, -0.75, 1.75), (0.045, 0.2, 0.2)), DUNKEL)
        s.plus(ellipsoid((x, -0.85, 3.65), (0.17, 0.2, 0.17)), LICHT if j else ROT)
        s.plus(reif((x, -0.77, 3.65), 0.2, 0.045, LIEGEND), MESSING)
    s.plus(scheibe((0, -0.8, 2.95), 0.45, 0.07, LIEGEND, 0.03), ZAHN)
    s.plus(stab((0, -0.9, 2.95), (0.22, -0.9, 3.2), 0.035), DUNKEL)
    s.plus(stab((1.9, -0.3, 4.3), (2.25, -0.6, 5.5), 0.08), EISEN)
    s.plus(ellipsoid((2.27, -0.62, 5.6), (0.17, 0.17, 0.17)), ROT)
    s.plus(ellipsoid((-0.2, -0.2, 5.0), (0.62, 0.35, 0.78)), ZAHN)
    for a in (-1, 1):
        s.minus(ellipsoid((-0.2 + a * 0.23, -0.5, 5.18), (0.14, 0.22, 0.11)), DUNKEL)
        volute(s, (a * 1.35 - 0.1, -0.5, 4.75), 0.33, a, 1, GOLD, 0.07)
    s.minus(zug(Kurve([(-0.55, -0.42, 4.8), (-0.2, -0.56, 4.6), (0.15, -0.42, 4.8)], 0.05, 0.12, (0, 0, 1))), DUNKEL)
    s.plus(ellipsoid((-0.2, -0.56, 4.98), (0.09, 0.16, 0.15)), ROT, 0.03)
    return s
