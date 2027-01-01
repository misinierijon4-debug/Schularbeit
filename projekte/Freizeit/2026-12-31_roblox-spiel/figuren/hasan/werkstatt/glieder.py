"""Arme und Beine: zu lang, zu viele Gelenke, ein Knie falsch herum."""
import numpy as np

from netz import *
from rumpf import faden

_rand = np.random.default_rng(23)

# Gelenkpunkte; Hüfte 3,6 und Schulterhöhe wie bei Choco-Alan, damit MonsterPosen ohne Umrechnung passt
P = dict(
    SchulterL=V(0.78, 5.62, -0.06),
    EllbogenL=V(1.14, 4.2, -0.36),
    Ellbogen2L=V(1.12, 2.98, 0.04),
    HandL=V(1.2, 2.02, 0.05),
    SchulterR=V(-0.78, 5.62, -0.06),
    EllbogenR=V(-1.14, 3.9, -0.32),
    HandR=V(-1.16, 2.18, 0.02),
    HuefteL=V(0.28, 3.6, 0.0),
    KnieL=V(0.42, 1.98, 0.3),
    KnoechelL=V(0.42, 0.42, -0.06),
    HuefteR=V(-0.28, 3.6, 0.0),
    KnieR=V(-0.42, 1.92, -0.34),
    KnoechelR=V(-0.42, 0.42, 0.02),
)


def gelenkkugel(ort, r, mat="holz_dunkel", quer=(1, 0, 0), bolzen=True):
    """Kugelgelenk mit Messingbolzen"""
    kugel(ort, r, mat, 12, 7, dichte=0.9, extra=lambda p: -0.06 * np.exp(-((p[..., 0] / 0.07) ** 2)))
    if bolzen:
        q = eins(quer)
        rohr([V(*ort) - q * r * 1.13, V(*ort) + q * r * 1.13], r * 0.3, "gold", 8, 1, 2)


def aermel(a, b, radien, mat, zacken=0.2, saat=1, beule=None, futter="futter", n=14, m=9, knick=1.0):
    """Ärmel mit Stauchfalten; am Ende ausgefranst"""
    weg = [a, a * 0.5 + b * 0.5 + (V(0, 0, 0) if beule is None else beule), b]

    def extra(w, t, l):
        f = 0.032 * np.sin(l * 15 + 2.2 * np.sin(w + saat) + saat) * (0.35 + 0.65 * weich(0.35, 0.9, t)) * knick
        f = f + 0.022 * np.sin(w * 3 + l * 5 + saat)
        return f

    r = Rohr(weg, radien, extra=extra)

    def f(u, v):
        w = (u - 0.5) * 2 * np.pi
        if zacken:
            z = np.abs((w * 2.55 + saat) % 2 - 1)
            ende = 1 - zacken * (0.25 + 0.75 * z) * (0.7 + 0.3 * np.sin(w * 2 + saat))
        else:
            ende = 1.0
        t = v * ende
        return r.punkt(w, t)

    m0 = (a + b) / 2
    flaeche(f, n, m, mat, 5, zu=True, deckel=(1, 0), von=None, dichte=1.05)
    # Innenseite am offenen Ende
    flaeche(lambda u, v: f(u, 0.72 + 0.28 * v) * 1.0 - 0, n, 2, futter, 1, zu=True, von=m0, dichte=0.4)
    from netz import STUECKE

    s = STUECKE[-1]
    for art in ("hi", "lo"):
        q = s[art]
        mitte = r.mitte(np.linspace(0, 1, 60)) @ zustand["dreh"].T + zustand["ort"]
        d = np.linalg.norm(q[0][:, None] - mitte[None], axis=2).argmin(1)
        s[art] = (mitte[d] + (q[0] - mitte[d]) * 0.93, q[1][:, ::-1], q[2][:, ::-1], q[3][:, ::-1])
    return r


def knochen(a, b, r0, r1, mat="holz", taille=0.62, n=10, vorn=(0, 0, 1), dreiecke=None):
    """gedrechseltes Gliedmaß mit Wülsten und Spalten"""

    def extra(w, t, l):
        k = -0.022 * np.exp(-(((t - 0.2) / 0.012) ** 2)) - 0.022 * np.exp(-(((t - 0.8) / 0.012) ** 2))
        k = k + 0.012 * np.exp(-(((t - 0.16) / 0.03) ** 2)) + 0.012 * np.exp(-(((t - 0.84) / 0.03) ** 2))
        spalt = -0.03 * np.exp(-(((w - 0.6 - 0.35 * np.sin(l * 4)) / 0.07) ** 2)) * weich(0.25, 0.4, t) * weich(0.78, 0.6, t)
        return k + spalt

    return rohr([a, a + (b - a) * 0.15, a + (b - a) * 0.5, a + (b - a) * 0.85, b], [r0 * 0.8, r0, (r0 + r1) / 2 * taille, r1, r1 * 0.8], mat, n, 8, 6, extra=extra, vorn=vorn)


def schelle(r, t, breite, dick, mat, n=12, niet=3):
    """Metallband um ein Rohr"""
    with bei(r.mitte(np.array(t)), r.achsen(np.array(t))):
        q = r.r(t)
        drehteil([(-breite / 2, q[0] + 0.002, q[1] + 0.002), (-breite / 2, q[0] + dick, q[1] + dick), (breite / 2, q[0] + dick, q[1] + dick), (breite / 2, q[0] + 0.002, q[1] + 0.002)], mat, n, deckel=(0, 0), kante=40)
        for i in range(niet):
            w = 0.3 + i * 2 * np.pi / niet
            kugel(((q[0] + dick) * np.sin(w), 0, (q[1] + dick) * np.cos(w)), 0.018, "gold", 5, 3, fein=2)


def finger(basis, richtung, glieder, dicke, kralle, kruemmung, mat="holz", seite=V(1, 0, 0)):
    """Glieder mit Kugelgelenken; gekrümmt wird nach hinten (-z)"""
    p = V(*basis)
    d = eins(richtung)
    ax = eins(np.cross(d, V(0, 0, -1)))
    for i, l in enumerate(glieder):
        q = p + d * l
        r0 = dicke * (1 - 0.13 * i)
        m = (p + q) / 2
        rohr([p + d * 0.012, p + d * l * 0.22, m, p + d * l * 0.8, q - d * 0.012], [r0 * 0.72, r0 * 1.02, r0 * 0.74, r0 * 0.93, r0 * 0.66], mat, 7, 4, 5, dichte=1.15)
        kugel(q, r0 * 0.86, "holz_dunkel", 7, 4, dichte=0.8)
        p = q
        k = np.radians(kruemmung[i])
        d = d * np.cos(k) + np.cross(ax, d) * np.sin(k)
    if kralle:
        k = np.radians(24)
        d2 = d * np.cos(k) + np.cross(ax, d) * np.sin(k)
        r = dicke * 0.62
        rohr([p - d * 0.02, p + d * kralle * 0.35, p + d * kralle * 0.62 + d2 * kralle * 0.1, p + d * kralle * 0.55 + d2 * kralle * 0.52], [(r, r), (r * 0.95, r * 0.8), (r * 0.55, r * 0.5), (0.003, 0.003)], "kralle", 6, 5, 4, (0, 0), dichte=1.2)


def hand_links(wurzel):
    with bei(wurzel, R(4, 12, 3)):

        def ballen(Q):
            d = kasten(Q, (0, -0.25, 0), (0.17, 0.2, 0.068), 0.06)
            d = vereint(d, ellipsoid(Q, (0, -0.03, 0), (0.11, 0.1, 0.09)), 0.06)
            d = vereint(d, ellipsoid(Q, (-0.14, -0.2, -0.02), (0.075, 0.14, 0.07)), 0.05)
            for i in range(4):
                x = (i - 1.5) * 0.098
                d = vereint(d, kapsel(Q, (x * 0.6, -0.1, 0.05), (x, -0.43, 0.035), 0.022, 0.034), 0.03)
                d = vereint(d, ellipsoid(Q, (x, -0.45, 0), (0.056, 0.056, 0.06)), 0.02)
            for i in range(3):
                x = (i - 1) * 0.098
                d = ohne(d, kapsel(Q, (x * 0.8, -0.2, 0.085), (x, -0.5, 0.06), 0.014), 0.02)
            return d + 0.007 * rauschen(Q, 13, 4, 2)

        skulptur(ballen, (-0.27, -0.55, -0.14), (0.25, 0.1, 0.14), 0.0095, "holz", 420, dichte=1.15)
        for i in range(4):
            x = (i - 1.5) * 0.098
            l = (0.9, 1.05, 1.0, 0.84)[i]
            finger((x, -0.47, 0), (x * 2.5, -1, 0.16 - 0.05 * (i % 2)), (0.4 * l, 0.35 * l, 0.26 * l), 0.047, 0.32, (18 + 5 * i, 27, 24))
        finger((-0.17, -0.22, -0.02), (-0.95, -0.75, -0.1), (0.24, 0.22), 0.055, 0.25, (26, 24))
        # Draht, mit dem die Finger geflickt sind
        rohr([(-0.15, -0.4, 0.08), (0, -0.39, 0.095), (0.15, -0.41, 0.08)], 0.01, "eisen", 4, 4, 2)


def hand_rechts(wurzel):
    """Zerrissener weißer Handschuh mit einem Finger zu viel"""
    with bei(wurzel, R(4, -12, -3)):
        n = 5
        fuss = [V((i - 2) * 0.088, -0.42, 0.0) for i in range(n)]
        richt = [eins(V((i - 2) * 0.17 + 0.02, -1, 0.14)) for i in range(n)]
        laenge = [0.52, 0.64, 0.68, 0.64, 0.5]

        def handschuh(Q):
            d = kasten(Q, (0, -0.24, 0), (0.185, 0.2, 0.075), 0.07)
            d = vereint(d, kapsel(Q, (0, 0.1, 0), (0, -0.06, 0), 0.105, 0.12), 0.05)
            d = vereint(d, kapsel(Q, (0.13, -0.16, -0.01), (0.27, -0.37, -0.04), 0.062, 0.05), 0.04)
            for a, r, l in zip(fuss, richt, laenge):
                m = a + r * l * 0.52
                e = m + eins(r + V(0, 0.05, -0.34)) * l * 0.36
                d = vereint(d, np.minimum(kapsel(Q, a, m, 0.052, 0.045), kapsel(Q, m, e, 0.045, 0.04)), 0.022)
                # ausgefranstes Ende
                d = ohne(d, np.linalg.norm(Q - e - r * 0.05, axis=-1) - 0.055 - 0.012 * np.sin(Q[..., 0] * 150), 0.012)
            q = Q.copy()
            falte = np.sin(Q[..., 1] * 62 + 2.5 * rauschen(Q, 7, 6, 2)) * 0.006 + 0.012 * rauschen(Q, 9, 8, 2)
            for i in range(3):  # drei Ziernähte auf dem Handrücken
                x = (i - 1) * 0.075
                falte = falte + 0.014 * np.exp(-(((Q[..., 0] - x) / 0.011) ** 2)) * (Q[..., 2] > 0) * weich(-0.4, -0.34, Q[..., 1]) * weich(-0.08, -0.14, Q[..., 1])
            return d - falte

        skulptur(handschuh, (-0.42, -1.1, -0.35), (0.42, 0.12, 0.2), 0.0105, "handschuh", 1150, dichte=1.15)
        for a, r, l in zip(fuss, richt, laenge):  # Holzfinger bohren sich durch die Kuppen
            m = a + r * l * 0.52
            f = eins(r + V(0, 0.05, -0.34))
            e = m + f * l * 0.33
            g = eins(f + V(0, 0.05, -0.55))
            rohr([e - f * 0.06, e + f * 0.05, e + f * 0.09 + g * 0.06, e + f * 0.1 + g * 0.3], [0.034, 0.033, 0.03, 0.002], "holz_dunkel", 6, 5, 4, (0, 0), dichte=1.1)
        rohr([V(0.26, -0.35, -0.04), V(0.3, -0.43, -0.06), V(0.3, -0.56, -0.13)], [0.034, 0.03, 0.002], "holz_dunkel", 6, 4, 4, (0, 0))


def arme():
    a, b, c, d = (P[k] for k in ("SchulterL", "EllbogenL", "Ellbogen2L", "HandL"))
    with teil("ArmL1"):
        gelenkkugel(a, 0.2, bolzen=False)
        aermel(a + V(-0.06, 0.1, 0), b * 0.93 + a * 0.07, [(0.2, 0.22), (0.215, 0.235), (0.145, 0.155), (0.2, 0.21)], "rot", 0.26, 1, V(0.03, 0, -0.02))
        knochen(a * 0.5 + b * 0.5, b, 0.09, 0.085, n=8)
    with teil("ArmL2"):
        gelenkkugel(b, 0.118)
        r = knochen(b, c, 0.092, 0.084, "holz")
        schelle(r, 0.3, 0.09, 0.016, "eisen")
        # Lederriemen, dreimal gewickelt
        w = np.linspace(0, 6 * np.pi, 31)
        rohr([r.punkt(x, 0.46 + 0.26 * i / 30, 0.008) for i, x in enumerate(w)], (0.026, 0.01), "leder_braun", 4, 30, 2, (1, 1), vorn=(0, 0, 1), dichte=0.7)
        faden(b + V(0.02, 0.1, -0.1), (0.2, 0.5, -1), 0.4, 1)
    with teil("ArmL3"):
        gelenkkugel(c, 0.108)
        r = knochen(c, d + V(0, 0.02, 0), 0.084, 0.08, "holz")
        schelle(r, 0.7, 0.13, 0.018, "eisen", niet=4)
        # Kette als Rest einer Fessel
        ring(r.mitte(np.array(0.7)) + V(0.12, 0, 0), R(0, 20, 0), 0.045, 0.014, "eisen", 8, 4, 2)
        k = r.mitte(np.array(0.7)) + V(0.15, -0.05, 0)
        kette([k, k + V(0.03, -0.2, 0.01), k + V(0.02, -0.5, 0.03)], 0.013, "eisen", 0.085, dichte=0.7)
        kugel(d, 0.1, "holz_dunkel", 10, 5)
        hand_links(d + V(0, -0.06, 0))

    a, b, c = (P[k] for k in ("SchulterR", "EllbogenR", "HandR"))
    with teil("ArmR1"):
        gelenkkugel(a, 0.2, bolzen=False)
        aermel(a + V(0.06, 0.1, 0), b * 0.99 + a * 0.01, [(0.2, 0.22), (0.215, 0.235), (0.14, 0.15), (0.18, 0.19)], "rot", 0.12, 2, V(-0.03, 0, -0.02), m=10)
        knochen(a * 0.45 + b * 0.55, b, 0.1, 0.1, n=8)
    with teil("ArmR2"):
        gelenkkugel(b, 0.135)
        aermel(b * 1.02 - c * 0.02, c * 0.93 + b * 0.07, [(0.1, 0.1), (0.155, 0.165), (0.15, 0.16), (0.13, 0.135)], "rot", 0, 3, V(-0.02, 0, -0.02), m=9, knick=1.25)
        # Stulpe mit Goldranken
        with bei(c * 0.72 + b * 0.28, achse(c, b)):

            def weit(w, v, p):
                q = p.copy()
                q[..., 1] += 0.06 * np.cos(w - 0.6) * weich(-0.1, 0.18, p[..., 1]) + 0.045 * np.exp(-(((w + 2.2) / 0.25) ** 2)) * weich(0.0, 0.2, p[..., 1])
                return q

            z = [(-0.2, 0.145, 0.15), (-0.19, 0.165, 0.17), (0.0, 0.2, 0.21), (0.2, 0.255, 0.265), (0.215, 0.245, 0.255), (0.12, 0.17, 0.18)]
            drehteil(z, "gold_damast", 18, deckel=(0, 0), extra=weit, dichte=1.25)
            w = np.linspace(-np.pi, np.pi, 17)
            for h, rx in ((0.21, 0.255), (-0.195, 0.163)):
                rohr([weit(np.array(x), None, V(rx * np.sin(x), h, (rx + 0.01) * np.cos(x))) for x in w], 0.019, "borte", 4, 16, 3, (0, 0))
            for i in range(3):
                x = 0.9 + 0.0 * i
                kugel(((0.19 + 0.028 * i) * np.sin(x) + 0.006, -0.1 + 0.11 * i, (0.2 + 0.028 * i) * np.cos(x) + 0.006), (0.036, 0.036, 0.028), "gold", 8, 4)
        # Spitzenmanschette
        with bei(c * 0.94 + b * 0.06, achse(b, c)):

            def spitze(u, v):
                w = (u - 0.5) * 2 * np.pi
                r = 0.13 + 0.115 * v + 0.035 * np.sin(w * 9) * v
                return np.stack([r * np.sin(w + 0.05 * np.sin(18 * w) * v), v * (0.2 + 0.035 * np.sin(w * 2 + 1) + 0.02 * np.cos(w * 9)), r * np.cos(w)], -1)

            tuch(spitze, 36, 2, "leinen", "leinen", (0, 0.1, 0), 0.01, 4, rand="v", dichte=0.85)
        hand_rechts(c + V(0, -0.02, 0))


def hosenbein(a, b, s, saat):
    """Zirkushose: oben weit, am Knie zerfetzt"""
    return aermel(a + V(0, 0.06, 0), b * 0.98 + a * 0.02, [(0.2, 0.22), (0.225, 0.25), (0.15, 0.165), (0.195, 0.21)], "hose", 0.2, saat, V(s * 0.03, 0, 0.02), "leer", m=10, knick=0.9)


def beine():
    for s, n in ((1, "L"), (-1, "R")):
        h, k, f = P["Huefte" + n], P["Knie" + n], P["Knoechel" + n]
        with teil(f"Bein{n}1"):
            gelenkkugel(h, 0.17, bolzen=False)
            r = hosenbein(h, k, s, 3 + s)
            # Goldstreifen an der Außennaht
            rohr([r.punkt(s * np.pi / 2, t, 0.014) for t in np.linspace(0.08, 0.74, 9)], (0.02, 0.014), "borte", 4, 8, 3, dichte=0.7)
            knochen(h * 0.4 + k * 0.6, k, 0.095, 0.095, n=8)
        with teil(f"Bein{n}2"):
            gelenkkugel(k, 0.13)
            if n == "L":  # eiserne Kniescheibe, mit Nägeln befestigt
                with bei(k + V(0, 0.01, 0.075), R(-8)):
                    kugel((0, 0, 0), (0.115, 0.15, 0.075), "eisen", 10, 5, extra=lambda p: 0.05 * np.sin(p[..., 1] * 9))
            else:  # falsch herum: Sporn zeigt nach hinten
                rohr([k + V(0, 0.03, -0.08), k + V(0, 0.07, -0.24), k + V(0, 0.2, -0.36)], [0.085, 0.06, 0.004], "holz_blass", 7, 4, 4, (0, 0))
            schaft = k * 0.52 + f * 0.48
            r = knochen(k, schaft * 0.9 + f * 0.1, 0.095, 0.088, "holz", 0.7)
            schelle(r, 0.5, 0.07, 0.015, "eisen")
            stiefel(schaft, f, s)
            faden(k + V(s * 0.13, 0.05, 0.0), (s, 0.4, 0), 0.36, s)
        with teil(f"Fuss{n}"):
            fuss(f, s)


def stiefel(oben, f, s):
    def extra(w, t, l):
        return 0.02 * np.sin(l * 26 + np.sin(w) * 2) * weich(0.45, 0.8, t) + 0.012 * np.sin(l * 9 + w * 2)

    r = Rohr([oben, oben * 0.5 + f * 0.5, f + V(0, 0.02, 0), f + V(0, -0.2, 0.03)], [(0.135, 0.145), (0.118, 0.13), (0.095, 0.11), (0.115, 0.15)], extra=extra)
    r.netz(14, 8, "leder", 5, (0, 0), dichte=1.0)
    with bei(oben, r.achsen(np.array(0.0))):  # umgeschlagener, zerrissener Schaftrand
        drehteil([(-0.02, 0.1, 0.11), (-0.03, 0.15, 0.16), (0.02, 0.163, 0.173), (0.16, 0.172, 0.182), (0.165, 0.145, 0.155)], "leder_braun", 14, deckel=(0, 0), extra=lambda w, v, p: p + np.stack([0 * w, 0.035 * np.sin(w * 3 + s) * (p[..., 1] > 0.1), 0 * w], -1))
    for i in range(7):  # Schnürung
        t = 0.2 + 0.085 * i
        for q in (-1, 1):
            a, b = r.punkt(q * 0.33, t, 0.008), r.punkt(-q * 0.33, t + 0.075, 0.008)
            rohr([a, (a + b) / 2 + V(0, 0, 0.022), b], 0.0095, "seil", 3, 2, 3, (0, 0), dichte=0.8)


def fuss(f, s):
    """Schuh: lang, mit hochgebogener Narrenspitze und Gamasche"""
    with bei((f[0], 0, f[2]), R(0, s * 7, 0)):
        weg = [(0, 0.17, -0.2), (0, 0.19, -0.13), (0, 0.19, -0.0), (0, 0.165, 0.22), (0, 0.115, 0.5), (0, 0.1, 0.78), (0, 0.17, 0.99), (0, 0.33, 1.05), (0, 0.42, 0.97)]
        schuh = Rohr(weg, [(0.045, 0.06), (0.1, 0.14), (0.13, 0.17), (0.145, 0.14), (0.14, 0.095), (0.1, 0.07), (0.055, 0.05), (0.034, 0.034), (0.02, 0.02)], vorn=(0, 1, 0), extra=lambda w, t, l: 0.011 * np.sin(l * 34) * weich(0.2, 0.4, t) * weich(0.75, 0.55, t) * (np.cos(w) > 0))

        def flach(u, v):
            p = schuh.f(u, v)
            p[..., 1] = np.maximum(p[..., 1], 0.045 + 0.0 * p[..., 1])
            return p

        flaeche(flach, 12, 12, "leder", 4, zu=True, deckel=(1, 1), dichte=1.05)
        # Sohle und Absatz
        t = np.linspace(0, 1, 9)
        breit = np.interp(t, [0, 0.12, 0.4, 0.62, 0.85, 1], [0.085, 0.13, 0.135, 0.15, 0.1, 0.03])
        lang = -0.21 + 1.12 * t
        umriss = [(x, z) for x, z in zip(breit, lang)] + [(-x, z) for x, z in zip(breit[::-1], lang[::-1])]
        with bei((0, 0.055, 0), R(90)):
            platte([(x, z) for x, z in umriss], 0.04, "leder_braun", 0.2)
        with bei((0, 0.02, -0.1), R(90)):
            platte([(0.105 * np.cos(a), 0.115 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 10, endpoint=False)], 0.04, "leder", 0.1, dichte=0.6)
        # Gamasche mit Knöpfen
        g = Rohr([(0, 0.52, 0.0), (0, 0.38, 0.01), (0, 0.25, 0.05)], [(0.118, 0.133), (0.135, 0.165), (0.16, 0.235)], extra=lambda w, t, l: 0.01 * np.sin(l * 30 + w * 2) + 0.008 * np.sin(w * 4))
        g.netz(14, 4, "gamasche", 5, (0, 0), dichte=1.05)
        for i in range(4):
            q = g.punkt(s * 1.35, 0.12 + 0.25 * i, 0.006)
            kugel(q, (0.02, 0.022, 0.022), "gold", 6, 3, fein=2)
        # kleine Schelle an der Spitze
        kugel((0, 0.43, 0.93), 0.052, "gold", 9, 5, extra=lambda p: -0.14 * np.exp(-((p[..., 1] / 0.1) ** 2)))
