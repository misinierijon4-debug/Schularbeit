"""Rumpf: aufgerissener Frack, offener Holzbrustkorb, Korsett, Halskrause, Schöße und Gürtel."""
import numpy as np

from kopf import gesicht_klein, papier, stern
from netz import *

_rand = np.random.default_rng(11)

# Querschnitt des Fracks: Höhe, Mitte z, halbe Breite, Tiefe vorn, Tiefe hinten
_ZEILEN = np.array(
    [
        (3.95, 0.00, 0.40, 0.27, 0.29),
        (4.22, -0.02, 0.315, 0.24, 0.235),
        (4.7, -0.04, 0.42, 0.33, 0.37),
        (5.15, -0.09, 0.59, 0.42, 0.60),
        (5.5, -0.16, 0.71, 0.43, 0.75),
        (5.78, -0.22, 0.73, 0.36, 0.74),
        (5.98, -0.24, 0.60, 0.28, 0.62),
        (6.12, -0.22, 0.42, 0.25, 0.46),
    ]
)
_SCHNITT = verlauf(_ZEILEN[:, 0], _ZEILEN[:, 1:])
_OFFEN = verlauf([3.95, 4.25, 4.5, 4.85, 5.25, 5.6, 5.9, 6.12], [0.16, 0.05, 0.10, 0.24, 0.36, 0.40, 0.34, 0.24])


def falten(w, y):
    """Zugfalten zum Knopf an der Taille, Querfalten am krummen Rücken"""
    hinten = weich(1.7, 2.8, np.abs(w))
    zug = np.sin(6.5 * np.abs(w) + 9 * (y - 4.3)) * weich(5.5, 4.4, y) * 0.022
    quer = np.sin(y * 17 + 1.6 * np.cos(w * 2)) * hinten * weich(4.4, 4.9, y) * 0.02
    P = np.stack([np.sin(w) * 1.3, y * 1.2, np.cos(w) * 1.3], -1)
    return zug + quer + 0.035 * rauschen(P, 2.4, 2, 2)


def frack(w, y, mehr=0.0):
    """Punkt auf dem Frack; w = 0 ist vorn, positiv ist seine linke Seite"""
    w, y = np.broadcast_arrays(np.asarray(w, float), np.asarray(y, float))
    s = _SCHNITT(y)
    c = np.cos(w)
    k = 0.86
    f = falten(w, y) + mehr
    x = (s[..., 1] + f) * np.sign(np.sin(w)) * np.abs(np.sin(w)) ** k
    z = s[..., 0] + np.where(c > 0, s[..., 2] + f, s[..., 3] + f) * np.sign(c) * np.abs(c) ** k
    return np.stack([x, y + 0.05 * x, z], -1)


def kante(y):
    """Winkel der vorderen Frackkante in Höhe y"""
    s = _SCHNITT(y)[..., 1]
    return np.arcsin(np.clip(_OFFEN(y) / s, 0, 0.97) ** (1 / 0.86))


def normale(w, y):
    e = 0.01
    a = frack(w + e, y) - frack(w - e, y)
    b = frack(w, y + e) - frack(w, y - e)
    return eins(np.cross(b, a)) * -1


def auf_frack(w, y, ab=0.0):
    p = frack(w, y)
    n = normale(w, y)
    if np.ndim(w) == 0 and np.ndim(y) == 0:
        if n @ (p - V(0, y, -0.15)) < 0:
            n = -n
        return p + n * ab
    m = np.sum(n * (p - np.stack([0 * y, y, 0 * y - 0.15], -1)), -1, keepdims=True)
    return p + np.where(m < 0, -n, n) * np.asarray(ab)[..., None]


def lage(w, y):
    """Achsen auf dem Frack: z zeigt nach außen, y nach oben"""
    n = auf_frack(w, y, 1.0) - auf_frack(w, y, 0.0)
    x = eins(np.cross(V(0, 1, 0), n))
    return np.stack([x, np.cross(n, x), n], 1)


WIRBEL = [(0, 4.1, -0.12), (0, 4.5, -0.2), (0, 4.9, -0.36), (0, 5.3, -0.55), (0, 5.62, -0.58), (0, 5.85, -0.42), (0, 6.02, -0.2), (0, 6.14, 0.02)]


def rumpf():
    with teil("Rumpf"):
        # --- Frack, vorn offen ---
        def mantel(u, v):
            y = 3.98 + v * 2.12
            w0 = kante(y)
            w = w0 + u * (2 * np.pi - 2 * w0)
            return frack(np.where(w > np.pi, w - 2 * np.pi, w), y)

        tuch(mantel, 30, 15, "rot", "futter", (0, 5, -0.15), 0.03, 4, rand="u", nu_innen=14, dichte=1.1)
        for s in (-1, 1):
            # Borte an der Kante
            y = np.linspace(4.05, 6.05, 13)
            rohr([auf_frack(s * (kante(a) + 0.02), a, 0.012) for a in y], (0.026, 0.02), "borte", 4, 12, 3, (0, 0), dichte=0.9)

            # Revers: spitz, weit ausladend
            def revers(u, v, s=s):
                y = 4.62 + v * 1.42
                breit = np.interp(y, [4.62, 5.0, 5.42, 5.62, 5.64, 5.85, 6.04], [0.03, 0.2, 0.42, 0.56, 0.40, 0.42, 0.3])
                y2 = y + 0.16 * u * weich(5.2, 5.6, y) * weich(5.9, 5.65, y)
                return auf_frack(s * (kante(y) + u * breit), y2, 0.035 + 0.05 * np.sin(np.pi * np.clip(u * 1.1, 0, 1)) + 0.02 * u)

            vs = (np.array([4.62, 4.8, 5.0, 5.2, 5.42, 5.56, 5.62, 5.64, 5.74, 5.85, 6.04]) - 4.62) / 1.42
            tuch(revers, 4, 10, "schwarz_damast", "schwarz_damast", (0, 5.2, -0.2), 0.022, 4, vs=vs, dichte=1.25)
            aussen = [revers(np.array(1.0), np.array(t)) for t in vs]
            rohr(aussen, 0.014, "borte", 4, 10, 3, (0, 0), gerade=True, dichte=0.8)
            # Knopfreihen mit Ösen
            for i in range(5):
                y = 4.42 + 0.155 * i
                w = s * (kante(y) + 0.2 + 0.045 * i)
                if (s, i) in ((1, 2), (-1, 4)):  # abgerissen, nur der Faden hängt noch
                    a = auf_frack(w, y, 0.01)
                    rohr([a, a + V(0.01, -0.06, 0.05), a + V(-0.01 * s, -0.17, 0.04)], 0.007, "faden", 3, 3, 2, (0, 0))
                    continue
                with bei(auf_frack(w, y, 0.022), lage(w, y)):
                    with bei((0, 0, 0), R(90)):
                        drehteil([(0, 0.05), (0.018, 0.056), (0.034, 0.046), (0.036, 0.034), (0.03, 0.028), (0.044, 0.016)], "gold", 10, deckel=(0, 1), dichte=1.2)
        # --- Verschnürung über dem offenen Brustkorb ---
        for i, (y, h) in enumerate([(4.72, 0.05), (4.98, 0.09), (5.26, 0.13)]):
            for d in (0, 0.05):
                l, r = auf_frack(-kante(y) - 0.16, y, 0.03), auf_frack(kante(y) + 0.16, y - 0.02, 0.03)
                m = (l + r) / 2 + V(0, -h - d, 0.10)
                if i == 1 and d:  # gerissen
                    rohr([l, l * 0.6 + m * 0.4, l * 0.5 + m * 0.5 + V(0, -0.2, 0)], 0.015, "borte", 4, 4, 3, (1, 1))
                    continue
                rohr([l, (l + m) / 2 + V(0, -h * 0.45, 0.015), m, (r + m) / 2 + V(0, -h * 0.45, 0.015), r], 0.017, "borte", 5, 8, 3, (1, 1))
            for s in (-1, 1):
                w = s * (kante(y) + 0.16)
                with bei(auf_frack(w, y, 0.035), lage(w, y)):
                    ring((0, 0, 0), R(0, 0, 0), 0.04, 0.014, "borte", 9, 4, 2)
                    kugel((0, 0, 0.0), (0.03, 0.03, 0.022), "gold", 7, 3)
        # --- Innen: Wirbelsäule und Rippen wie ein zweites Maul ---
        ruecken = Rohr(WIRBEL, 0.07)
        for i in range(13):
            t = i / 12
            d = 0.15 if t < 0.72 else 0.165
            with bei(ruecken.mitte(t), ruecken.achsen(np.array(t))):
                kugel((0, 0, 0), (d, 0.082, d), "holz_dunkel", 8, 3, dichte=0.7, fein=4)
        for i in range(7):
            y = 4.78 + 0.155 * i
            s_ = _SCHNITT(y)
            for s in (-1, 1):
                rx, zv, zh = s_[1] - 0.11, s_[2] + 0.02, s_[3] - 0.17
                w = np.linspace(2.9, 0.13 + 0.05 * (i % 2), 7)
                p = []
                for a in w:
                    c = np.cos(a)
                    senk = -0.16 * weich(2.9, 0.2, a) + 0.05 * s * (i % 2)
                    p.append((s * rx * np.sin(a) ** 0.85, y + 0.06 + senk, s_[0] + (zv if c > 0 else zh) * np.sign(c) * abs(c) ** 0.85))
                p[-1] = (p[-1][0] * 0.5, p[-1][1] - 0.07 * (1 if (i + (s > 0)) % 2 else -0.6), p[-1][2] + 0.05)
                r = [(0.035, 0.03), (0.045, 0.032), (0.05, 0.034), (0.052, 0.036), (0.05, 0.036), (0.036, 0.028), (0.004, 0.004)]
                rohr(p, r, "holz_blass", 6, 7, 5, (0, 0), dichte=0.95)
        # gefangene Maske hinter den Rippen
        with bei((0.05, 5.2, -0.1), R(-4, 12, -19)):
            gesicht_klein(0.23, 0.3, 0, "bemalt_weiss", 420, 9, dichte=1.0)

        # schwarzer Hohlraum dahinter
        def loch(u, v):
            a = (u - 0.5) * 2 * np.pi
            y = 4.35 + v * 1.65
            s_ = _SCHNITT(y)
            return np.stack([(s_[..., 1] - 0.08) * np.sin(a), y, s_[..., 0] - 0.02 + (s_[..., 3] - 0.1) * -np.abs(np.cos(a)) * 0.8], -1)

        flaeche(lambda u, v: loch(u * 0.5 + 0.25, v), 8, 5, "leer", 1, von=(0, 5, -3), dichte=0.25)

        # --- Korsett ---
        def korsett(u, v):
            a = (u - 0.5) * 2 * np.pi
            y = 3.72 + v * 1.0
            s_ = _SCHNITT(np.maximum(y, 4.0))
            eng = 1 - 0.06 * np.exp(-(((y - 4.25) / 0.16) ** 2))
            stab = 0.012 * np.abs(np.sin(a * 7)) ** 6
            zack = 0.11 * (np.abs((a * 2.9) % 2 - 1) - 0.5) * weich(0.75, 1, v) + 0.05 * np.sin(a * 2 + 1) * weich(0.75, 1, v)
            r = (s_[..., 1] * eng - 0.035 + stab) * (1 + 0.14 * weich(4.0, 3.72, y))
            return np.stack([r * np.sin(a), y + zack, s_[..., 0] + np.where(np.cos(a) > 0, s_[..., 2], s_[..., 3]) * (r / s_[..., 1]) * np.cos(a)], -1)

        flaeche(korsett, 26, 7, "korsett", 5, zu=True, von=(0, 4.2, 0), dichte=1.05)
        for s in (-1, 1):
            for i in range(6):
                u, v = 0.5 + s * 0.032, 0.34 + 0.115 * i
                a, b = korsett(np.array(u), np.array(v)), korsett(np.array(0.5 - s * 0.032), np.array(v + 0.1))
                rohr([a, (a + b) / 2 + V(0, 0, 0.022 + 0.006 * s), b], 0.011, "seil", 4, 3, 3, (0, 0))
        # Schnürenden hängen herab
        for s in (-1, 1):
            a = korsett(np.array(0.5 + s * 0.03), np.array(0.34)) + V(0, 0, 0.02)
            rohr([a, a + V(s * 0.05, -0.1, 0.06), a + V(s * 0.07, -0.42, 0.05), a + V(s * 0.045, -0.62, 0.06)], 0.011, "seil", 4, 5, 3)
        becken()
        kragen()
        haende_im_brustkorb()
        flicken()
        schultern()
        rueckgrat()
        schmuck()


def haende_im_brustkorb():
    """Jemand steckt noch drin: Holzfinger umklammern von innen die Frackkante."""
    for s, y0, lang in ((1, 5.02, 1.0), (-1, 5.3, 0.9)):
        for i in range(4):
            y = y0 + 0.068 * (i - 1.5)
            w = kante(y)
            k = auf_frack(s * w, y, 0.0)
            innen = V(k[0] * 0.55, k[1] - 0.05 + 0.01 * i, k[2] - 0.2)
            l = (0.16, 0.2, 0.19, 0.15)[i] * lang
            a = auf_frack(s * (w + 0.05), y + 0.01, 0.085)
            b = auf_frack(s * (w + l * 1.0), y - 0.012 * i + 0.02, 0.095)
            c = auf_frack(s * (w + l * 1.9), y - 0.02 * i, 0.045)
            vor = V(k[0] * 0.93, k[1], k[2] + 0.055)
            rohr([innen, vor, a, b, c], [0.026, 0.031, 0.024, 0.027, 0.01], "holz_dunkel", 6, 8, 4, (0, 1), dichte=1.3, extra=lambda q, t, l_: 0.005 * np.cos(t * 26))


def flicken():
    """Aufgenähte Lappen und lange Risse, grob vernäht"""
    for w, y, b, h, dreh, mat in ((2.45, 5.05, 0.2, 0.26, 9, "leinen"), (-2.3, 5.35, 0.22, 0.19, -14, "schwarz_damast"), (-2.55, 4.55, 0.15, 0.2, 5, "rot_damast"), (1.75, 4.62, 0.13, 0.17, -8, "hose")):
        sw = _SCHNITT(y)[1]
        c, d = np.cos(np.radians(dreh)), np.sin(np.radians(dreh))

        def ort(u, v, ab):
            x, q = (u - 0.5) * b, (v - 0.5) * h
            x, q = x * c - q * d, x * d + q * c
            return auf_frack(np.asarray(w + x / sw), np.asarray(y + q), ab)

        tuch(lambda u, v: ort(u, v, 0.026 * np.minimum(1, 8 * np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v))) + 0.012), 3, 3, mat, mat, (0, y, -0.15), 0.004, 5, dichte=1.1)
        from netz import STUECKE

        STUECKE.pop()  # die Rückseite liegt auf dem Frack
        for i in range(10):
            t = (i % 5 + 0.5) / 5
            for seite in (0, 1):
                if (i + seite * 3) % 7 == 6:
                    continue
                e0, e1 = -0.07, 0.08
                if i < 5:
                    p, q = ((e0 if seite == 0 else 1 - e0), t), ((e1 if seite == 0 else 1 - e1), t + 0.03)
                else:
                    p, q = (t, (e0 if seite == 0 else 1 - e0)), (t + 0.03, (e1 if seite == 0 else 1 - e1))
                rohr([ort(np.array(p[0]), np.array(p[1]), 0.004), ort(np.array(q[0]), np.array(q[1]), 0.04)], 0.0075, "seil", 3, 1, 3, (0, 0), dichte=0.8)


def becken():
    def hose(u, v):
        a = (u - 0.5) * 2 * np.pi
        y = 3.28 + v * 0.66
        rx = np.interp(y, [3.28, 3.4, 3.62, 3.94], [0.2, 0.42, 0.52, 0.43])
        rz = np.interp(y, [3.28, 3.4, 3.62, 3.94], [0.14, 0.28, 0.34, 0.29])
        f = 0.018 * np.sin(a * 9 + y * 6) + 0.02 * np.sin(y * 22 + np.cos(a * 2) * 2)
        return np.stack([(rx + f) * np.sin(a), y, (rz + f) * np.cos(a) - 0.01], -1)

    flaeche(hose, 18, 5, "hose", 4, zu=True, deckel=(1, 0))
    with bei((0, 3.93, 0), R(3, 0, 5)):

        def guertel(u, v):
            a, b = (v - 0.5) * 2 * np.pi, (u - 0.5) * 2 * np.pi
            q = np.stack([np.sin(a), 0 * a, np.cos(a)], -1) * V(0.475, 1, 0.335)
            n = eins(np.stack([np.sin(a) / 0.475, 0 * a, np.cos(a) / 0.335], -1))
            dicke, hoch = 0.024 * np.sign(np.cos(b)) * np.abs(np.cos(b)) ** 0.5, 0.088 * np.sign(np.sin(b)) * np.abs(np.sin(b)) ** 0.5
            p = q + n * dicke[..., None]
            p[..., 1] += hoch + 0.012 * np.sin(a * 4)
            return p

        flaeche(guertel, 6, 22, "leder", 4, zu=True, dichte=1.1)
        for i in range(12):
            a = 0.42 + i * (2 * np.pi - 0.84) / 11
            n = eins(V(np.sin(a) / 0.475, 0, np.cos(a) / 0.335))
            kugel(V(0.475 * np.sin(a), 0.012 * np.sin(a * 4), 0.335 * np.cos(a)) + n * 0.026, (0.026, 0.026, 0.02), "gold", 6, 3)
        with bei((0, 0, 0.37)):  # Schnalle: fauchender Stern
            platte([(0.17 * np.cos(a) * (1 + 0.1 * np.cos(8 * a)), 0.15 * np.sin(a) * (1 + 0.1 * np.cos(8 * a))) for a in np.linspace(0, 2 * np.pi, 24, endpoint=False)], 0.04, "gold", 0.5, dichte=1.3)
            with bei((0, 0, 0.032)):
                stern(0.12, 0.035, "eisen", dichte=1.3)
            kugel((0, 0, 0.045), (0.04, 0.04, 0.03), "bemalt_rot", 8, 4)


def kragen():
    # hoher, vom Draht verbogener Stehkragen
    def steh(u, v):
        w = 0.95 + u * (2 * np.pi - 1.9)
        unten = frack(np.where(w > np.pi, w - 2 * np.pi, w), 6.02)
        h = (0.5 + 0.13 * np.cos(2 * (w - np.pi)) + 0.14 * np.exp(-(((np.abs(w - np.pi) - 1.9) / 0.35) ** 2))) * (1 - 0.18 * np.exp(-(((w - 4.1) / 0.22) ** 2)))
        aus = np.stack([np.sin(w), 0 * w, np.cos(w)], -1)
        weit = 0.10 * v + 0.27 * v**2
        zack = 0.025 * np.sin(w * 11) * v
        p = unten + aus * (weit + 0.018 * np.sin(w * 8) * v)[..., None]
        p[..., 1] += v * h + zack
        return p

    tuch(steh, 20, 4, "rot_damast", "schwarz_damast", (0, 6.3, -0.2), 0.035, 5, rand="v", dichte=1.15)
    o = [steh(np.array(u), np.array(1.0)) for u in np.linspace(0, 1, 21)]
    rohr(o, 0.019, "borte", 4, 20, 3, (1, 1))

    # Halskrause: Tüllfalten, vorn zerrissen
    with bei((0.0, 6.0, -0.1), R(17, 0, -5)):

        def krause(u, v):
            a = (u - 0.5) * 2 * np.pi
            n = 17
            riss = np.exp(-(((a - 0.75) / 0.2) ** 2))
            r = 0.19 + v * (0.37 + 0.03 * np.sin(a * 3)) * (1 - 0.55 * riss)
            b = a + 0.055 * v * np.sin(2 * n * a)
            h = 0.088 * np.sin(n * a) * weich(0.02, 0.7, v) * (1 + 0.25 * np.sin(a * 2 + 1)) - 0.12 * v * v - 0.1 * riss * v
            return np.stack([r * np.sin(b), h, r * np.cos(b)], -1)

        us = np.linspace(0, 1, 17 * 4 + 1)
        flaeche(krause, 68, 2, "leinen", 4, us=us, von=(0, -9, 0), dichte=1.0)
        flaeche(lambda u, v: krause(u, v) - V(0, 0.012, 0), 68, 2, "leinen", 2, us=us, von=(0, 9, 0), dichte=0.55)
        drehteil([(-0.05, 0.2), (0.0, 0.225), (0.05, 0.2)], "band", 14, deckel=(0, 0))
    # schwarze Schleife, eine Seite hängt am Faden
    with bei((0.0, 5.74, 0.34), R(-14, 0, -7)):
        for s in (-1, 1):

            def fluegel(u, v, s=s):
                a = (u - 0.5) * 2 * np.pi
                h = np.interp(v, [0, 0.3, 0.8, 1], [0.045, 0.09, 0.15, 0.135])
                t = np.interp(v, [0, 0.4, 0.85, 1], [0.035, 0.06, 0.05, 0.02])
                f = 1 + 0.13 * np.sin(a * 5) * v
                return np.stack([s * (0.03 + 0.3 * v), h * np.sin(a) * f - (0.1 * v * v if s > 0 else 0), t * np.cos(a) * f + 0.03 * np.sin(v * 3)], -1)

            flaeche(fluegel, 10, 4, "schwarz_damast", 4, zu=True, deckel=(0, 1), dichte=1.1)

            def band(u, v, s=s):
                b = 0.06 + 0.035 * v
                return np.stack([s * (0.03 + 0.07 * v) + (u - 0.5) * 2 * b, -0.03 - v * (0.46 if s < 0 else 0.34) - 0.05 * np.abs(u - 0.5) * 2 * v * s, 0.02 * np.sin(v * 7) - 0.02 + 0.02 * np.sin(u * 5)], -1)

            tuch(band, 2, 4, "schwarz_damast", "schwarz_damast", (0, 0, -5), 0.01, 4, dichte=0.9)
        kugel((0, 0, 0.03), (0.055, 0.07, 0.05), "schwarz_damast", 8, 4)
        kugel((0, 0, 0.08), (0.04, 0.04, 0.025), "gold", 8, 4)
        kugel((0, 0, 0.098), (0.023, 0.023, 0.016), "bemalt_rot", 7, 3)


def schultern():
    for s in (-1, 1):
        with bei((s * 0.7, 5.86, -0.11), R(0, 0, -s * 19)):

            def polster(a, v, p):
                q = p.copy()
                q[..., 1] += 0.012 * np.sin(a * 12) * weich(0.16, 0.3, np.hypot(p[..., 0], p[..., 2]))
                return q

            drehteil([(-0.05, 0.3, 0.335), (-0.005, 0.345, 0.385), (0.03, 0.34, 0.38), (0.075, 0.27, 0.3), (0.11, 0.14, 0.16)], "gold_damast", 18, deckel=(1, 1), extra=polster, dichte=1.2)
            for a, h, d in ((1.0, 0.012, 0.028), (0.78, 0.075, 0.016)):
                w = np.linspace(0, 2 * np.pi, 17)
                rohr([(0.35 * a * np.sin(x), h, 0.39 * a * np.cos(x)) for x in w], d, "borte", 5, 16, 3, (0, 0), vorn=(0, 1, 0))
            with bei((0, 0.115, 0), R(-90)):
                stern(0.11, 0.03, "gold", 6, 0.5)
            # Fransen, links halb ausgerissen
            n = 19
            for i in range(n):
                x = s * np.pi / 2 + (i - (n - 1) / 2) * 0.235
                if s > 0 and i in (3, 4, 7, 11, 12, 16):
                    continue
                l = 0.36 + _rand.uniform(-0.09, 0.07) - (0.1 if s > 0 else 0)
                a = V(0.345 * np.sin(x), 0.0, 0.385 * np.cos(x))
                aus = V(np.sin(x), 0, np.cos(x))
                d = R(0, 0, s * 17) @ V(0, -1, 0)
                rohr([a, a + d * l * 0.4 + aus * 0.045, a + d * l + aus * _rand.uniform(0.0, 0.05)], [0.021, 0.023, 0.029], "borte", 4, 2, 4, (0, 1), dichte=0.75)
        # Ösenschraube und gekappter Marionettenfaden
        faden((s * 0.63, 5.99, -0.1), (s * 0.1, 1, -0.15), 0.34, s)
    # Fangschnüre von der rechten Schulter zum Revers
    for i in range(2):
        a, b = V(-0.66, 5.83, 0.2), V(-0.33, 5.42 - 0.07 * i, 0.40)
        rohr([a, V(-0.64, 5.5 - 0.12 * i, 0.34), V(-0.48, 5.2 - 0.14 * i, 0.42), b], 0.021, "borte", 5, 8, 3)
    rohr([V(-0.46, 5.2, 0.42), V(-0.46, 5.0, 0.43), V(-0.45, 4.9, 0.43)], [0.014, 0.022, 0.03], "gold", 6, 3, 3)


def faden(ort, richtung, laenge, s=1):
    """Ringschraube mit Rest eines Marionettenfadens"""
    ort = V(*ort)
    d = eins(richtung)
    with bei(ort, achse((0, 0, 0), d)):
        rohr([(0, -0.05, 0), (0, 0.035, 0)], 0.016, "eisen", 5, 1, 2, (0, 0))
        ring((0, 0.07, 0), R(0, 35 * s, 0), 0.038, 0.013, "eisen", 8, 4, 2)
    a = ort + d * 0.1
    rohr([a, a + d * laenge * 0.25 + V(s * 0.07, 0.0, 0.02), a + V(s * 0.17, -laenge * 0.25, 0.05), a + V(s * 0.19, -laenge * 0.9, 0.06)], [0.01, 0.01, 0.01, 0.014], "seil", 3, 6, 3)


def rueckgrat():
    """Die Naht am Buckel ist geplatzt, Wirbeldornen stechen heraus."""
    for i in range(7):
        y = 4.62 + 0.205 * i
        p = frack(np.pi, y)
        gross = np.sin(np.pi * (i + 1) / 8.5)
        aus = eins(V(0.03 * (-1) ** i, 0.42 + 0.06 * i, -1))
        rohr([p - aus * 0.1, p + aus * (0.05 + 0.1 * gross), p + aus * (0.1 + 0.26 * gross) + V(0, -0.045, 0)], [(0.055, 0.1), (0.05, 0.075), (0.005, 0.005)], "holz_blass", 7, 4, 4, (0, 0), vorn=(0, 1, 0), dichte=1.1)

        def fetzen(a, v, q, i=i):
            r = q.copy()
            r[..., 1] += (0.05 + 0.03 * np.sin(a * 4 + i)) * np.abs(np.sin(a * 2.5 + i)) * v
            return r

        with bei(p, achse((0, 0, 0), aus)):
            drehteil([(-0.03, 0.13, 0.16), (0.02, 0.1, 0.13), (0.05, 0.085, 0.11)], "rot", 10, deckel=(0, 0), extra=fetzen, dichte=0.9)
    for i in range(5):  # Flickstiche quer über den Buckel
        y = 4.74 + 0.205 * i
        for s in (-1, 1):
            a, b = auf_frack(s * (np.pi - 0.07), y, 0.015), auf_frack(s * (np.pi - 0.34), y + 0.05 * (-1) ** i, 0.01)
            rohr([a, (a + b) / 2 + V(0, 0, -0.03), b], 0.013, "seil", 4, 2, 3, (0, 0))


def schmuck():
    # Losbuden-Orden auf seiner linken Brust
    for i, (w, y, f) in enumerate([(1.02, 5.24, "band"), (1.24, 5.18, "korsett"), (1.13, 5.0, "band")]):
        with bei(auf_frack(w, y, 0.04), lage(w, y) @ R(0, 0, (-7, 5, 11)[i])):
            tuch(lambda u, v: np.stack([(u - 0.5) * 0.11, 0.1 - v * 0.17, 0.008 * np.sin(v * 5)], -1), 1, 2, f, f, (0, 0, -3), 0.006, 4)
            with bei((0, -0.13, 0.012), R(0, 0, 10 * i)):
                if i == 1:
                    platte([(0.07 * np.cos(a), 0.07 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 12, endpoint=False)], 0.025, "eisen", 0.5)
                    kugel((0, 0, 0.012), (0.04, 0.04, 0.015), "gold", 7, 3)
                else:
                    stern(0.085, 0.028, "gold")
    # Brusttasche rechts, aus ihr quillt ein Streifen Eintrittskarten
    w, y = -1.12, 4.95
    with bei(auf_frack(w, y, 0.03), lage(w, y) @ R(0, 0, 6)):
        rohr([(-0.14, 0, 0), (0, 0.008, 0.014), (0.14, 0, 0)], (0.02, 0.032), "schwarz_damast", 4, 3, 3, vorn=(0, 1, 0))

        def karten(u, v):
            return np.stack([(u - 0.5) * 0.15 + 0.05 * np.sin(v * 5), 0.06 * np.sin(np.pi * np.clip(v * 4, 0, 1)) - 0.8 * np.clip(v - 0.12, 0, 1), 0.045 + 0.05 * np.sin(v * 9) + 0.02 * (u - 0.5)], -1)

        tuch(karten, 1, 9, "papier", "papier", (0, 0, -6), 0.006, 4, dichte=1.1)


def schoesse():
    """Frackschöße: zwei lange, zerfetzte Bahnen an einem eigenen Gelenk"""
    with teil("Schoesse"):
        for s in (-1, 1):
            knoten = [0, 0.07, 0.13, 0.2, 0.26, 0.33, 0.4, 0.47, 0.53, 0.6, 0.67, 0.74, 0.8, 0.87, 0.93, 1.0]
            spitze = [0.32, 0.4, 0.34, 0.62, 0.5, 0.86, 0.6, 1.0, 0.7, 0.93, 0.66, 1.06, 0.72, 0.98, 0.8, 1.02]
            if s > 0:
                spitze = [0.3, 0.36, 0.45, 0.4, 0.66, 0.48, 0.8, 0.62, 0.92, 0.55, 0.9, 0.74, 1.03, 0.62, 0.95, 0.76]

            def bahn(u, v, s=s, spitze=spitze):
                ende = np.interp(u, knoten, spitze)
                w = s * (0.95 + u * (np.pi - 0.95 + 0.1))
                l = 3.25 * ende * v
                y = 4.22 - l
                oben = _SCHNITT(4.22)
                weite = 0.02 + 0.16 * l**0.8 + 0.07 * weich(0, 0.35, l)
                welle = (0.05 + 0.06 * l) * np.sin(u * 21 + 1.3 * s + 0.5 * np.sin(l * 2)) * weich(0.05, 0.9, l)
                r = weite + welle + 0.02 * np.sin(l * 9 + u * 13) * weich(0.2, 0.8, l)
                x = (oben[1] + r) * np.sin(w) * (1 - 0.06 * l) + 0.02 * np.sin(l * 4 + u * 9)
                z = oben[0] - 0.02 + np.where(np.cos(w) > 0, oben[2], oben[3]) * np.cos(w) + r * np.cos(w) - 0.11 * l * weich(0, 0.5, u) - 0.025 * l * l
                return np.stack([x, y, z], -1)

            us = np.interp(np.linspace(0, 15, 31), range(16), knoten)
            tuch(bahn, 30, 9, "rot", "futter", (0, 3.5, 0), 0.03, 4, us=us, vs=[0, 0.07, 0.16, 0.28, 0.42, 0.56, 0.7, 0.82, 0.92, 1], rand="uv", dichte=0.8)
            # Borte an Vorderkante und Rückenschlitz
            for u in (0.004, 0.996):
                q = [bahn(np.array(u), np.array(t)) for t in np.linspace(0.01, 0.97, 9)]
                rohr(q, (0.022, 0.018), "borte", 4, 8, 3, (1, 1), dichte=0.7)
        # zwei Knöpfe an der Taille hinten
        for s in (-1, 1):
            kugel((s * 0.15, 4.16, -0.33), (0.055, 0.055, 0.03), "gold", 9, 4)


TROPHAEEN = [
    # Ort, Drehung, Größe, Stimmung, Material
    ((-0.50, 3.33, 0.12), (-5, -62, -9), 0.19, 1, "holz"),
    ((-0.285, 3.44, 0.40), (-9, -22, 12), 0.185, -1, "bemalt_weiss"),
    ((0.03, 3.22, 0.47), (-9, 4, -6), 0.2, 0, "holz_blass"),
    ((0.31, 3.42, 0.39), (-9, 24, -14), 0.185, 1, "bemalt_weiss"),
    ((0.53, 3.36, 0.1), (-5, 64, 15), 0.185, -1, "holz_dunkel"),
]


def trophaeen():
    with teil("Trophaeen"):
        for i, (ort, dreh, g, st, mat) in enumerate(TROPHAEEN):
            o = V(*ort)
            oben = V(o[0] * 0.93, 3.9, o[2] * (0.85 if abs(o[0]) < 0.45 else 1.0))
            kette([oben, (oben + o) / 2 + V(0, 0.08, 0.02), o + V(0, g * 1.25, 0.02)], 0.012, "eisen", 0.075, dichte=0.7)
            with bei(o, R(*dreh)):
                gesicht_klein(g, g * 1.3, st, mat, 430, 20 + i, dichte=1.25)
                for s in (-1, 1):  # Schleifenbänder
                    a = V(s * g * 0.97, 0.02, g * 0.1)
                    rohr([a, a + V(s * 0.03, -0.06, 0.02), a + V(s * 0.015, -0.24 - 0.05 * (i % 2), 0.01)], [(0.022, 0.006), (0.024, 0.006), (0.02, 0.005)], "band" if i % 2 else "leinen", 4, 3, 3)
