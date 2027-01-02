"""Geschnitzte Holzmasken mit verschiedenen Gesichtern, nach Art alter Fastnachtslarven.

Vorne ist -Y, oben +Z. Eine Maske ist etwa 0,6 breit und 1 hoch und hinten hohl.
"""
import numpy as np
from formwerk import *

HAUT, LIPPE, BRAUE, BACKE, ZAHN, TIEF, NAGEL, HOLZ = range(8)

GESICHTER = ("MaskeLacht", "MaskeWeint", "MaskeSchreit", "MaskeNase", "MaskePuppe", "MaskeTeufel", "MaskeGreis", "MaskeHalb")
ART = (0, 1, 2, 3, 4, 3, 1, 4)  # Grundgesicht, auf dem die drei letzten aufbauen


def maske(name, fein=0.008):
    s = Skulptur((-0.48, -0.75, -0.72), (0.48, 0.4, 0.72), fein)
    wer = GESICHTER.index(name)
    nr = ART[wer]
    breit = (0.325, 0.29, 0.285, 0.29, 0.31)[nr]
    kinn = (-0.5, -0.56, -0.6, -0.55, -0.49)[nr]

    def q(x, z, tief=0.0):
        """Punkt auf der Wölbung des Gesichts."""
        y = 0.18 - 0.36 * np.sqrt(max(1 - (x / (breit * 1.12)) ** 2 - ((z - 0.02) / 0.66) ** 2, 0.02))
        return np.array([x, y - tief, z])

    # Grundform: Schale aus Stirn, Wangen und Kinn
    s.plus(ellipsoid((0, 0.18, 0.12), (breit, 0.35, 0.44)), HAUT)
    s.plus(ellipsoid((0, 0.16, -0.18), (breit * 0.86, 0.32, 0.38)), HAUT, 0.12)
    s.plus(ellipsoid((0, -0.06, kinn + 0.12), (0.12, 0.13, 0.12)), HAUT, 0.12)
    for a in (-1, 1):
        bz = (0.0, -0.06, 0.02, -0.02, -0.06)[nr]
        bg = (0.125, 0.09, 0.09, 0.1, 0.115)[nr]
        s.plus(ellipsoid(q(a * breit * 0.56, bz, -0.03), (bg, 0.075, bg * 0.9)), BACKE if nr in (0, 4) else HAUT, 0.11)
        # Brauen
        zb = 0.235
        form = ([0.0, 0.06, 0.02], [0.1, 0.03, -0.05], [0.05, 0.085, 0.05], [-0.07, 0.03, 0.06], [0.03, 0.06, 0.04])[nr]
        weg = [q(a * x, zb + h, 0.015) for x, h in zip((0.05, 0.14, 0.24), form)]
        s.plus(zug(Kurve(weg, [0.03, 0.036, 0.014], [0.05, 0.045, 0.02], (0, 0, 1))), HAUT, 0.05)
        s.plus(zug(Kurve([p + [0, -0.032, 0.004] for p in weg], [0.018, 0.024, 0.008], [0.022, 0.022, 0.01], (0, 0, 1)), rillen=3, tief=0.008), BRAUE, 0.01)
    # Nase
    laenge, haken = ((0.13, 0), (0.14, 0), (0.1, 0), (0.4, 1), (0.07, 0))[nr]
    if wer == 5:
        laenge, haken = 0.15, 0
    nz = (-0.03, -0.1, 0.0, -0.06, -0.03)[nr]
    if haken:
        weg = [q(0, 0.24, 0.0), q(0, 0.15, 0.1), q(0, 0.02, 0.27), q(0, -0.12, 0.37), q(0, -0.24, 0.35)]
        s.plus(zug(Kurve(weg, [0.03, 0.055, 0.07, 0.06, 0.025], [0.05, 0.08, 0.09, 0.07, 0.025]), (0.8, 1)), HAUT, 0.06)
    else:
        s.plus(zug(Kurve([q(0, 0.24, -0.01), q(0, nz + 0.1, laenge * 0.5), q(0, nz, laenge)], [0.026, 0.036, 0.05], [0.04, 0.045, 0.045]), (0.5, 0.8)), HAUT, 0.05)
    nf = q(0, nz - (0.04 if haken else 0), laenge * (0.35 if haken else 0.55))
    for a in (-1, 1):
        s.plus(ellipsoid(nf + [a * 0.055, 0.01, 0], (0.035, 0.05, 0.035)), HAUT, 0.025)
        s.minus(ellipsoid(nf + [a * 0.042, -0.012, -0.032], (0.016, 0.026, 0.02)), TIEF, 0.01)
        # Nasenlippenfalte und Wangenfurchen
        tiefe = (0.02, 0.014, 0.018, 0.018, 0.005)[nr]
        weg = [q(a * 0.075, nz + 0.01, 0.02), q(a * 0.155, nz - 0.1, 0.005), q(a * 0.18, nz - 0.22, 0.0)]
        s.minus(zug(Kurve(weg, [tiefe * 0.6, tiefe, tiefe * 0.4])), None, 0.045)
    # Stirnfalten
    if nr != 4:
        for j in range(3):
            z = 0.36 + j * 0.05
            weg = [q(x, z + (0.02 if nr != 1 else -0.02) * np.cos(x * 12), 0.0) for x in np.linspace(-0.17, 0.17, 7)]
            s.minus(zug(Kurve(weg, 0.007)), None, 0.022)
    # Augen: durchbrochene Löcher mit Wulst
    for a in (-1, 1):
        if nr == 0:  # lachende Sicheln
            weg = [q(a * x, z, 0.0) for x, z in ((0.055, 0.12), (0.12, 0.175), (0.2, 0.125))]
            r = [0.012, 0.028, 0.01]
        elif nr == 1:  # hängend
            weg = [q(a * x, z, 0.0) for x, z in ((0.055, 0.165), (0.12, 0.14), (0.205, 0.075))]
            r = [0.012, 0.035, 0.014]
        elif nr == 2:  # aufgerissen
            weg = [q(a * x, z, 0.0) for x, z in ((0.11, 0.165), (0.125, 0.13), (0.13, 0.09))]
            r = [0.05, 0.06, 0.045]
        elif nr == 3:  # schmale Schlitze
            weg = [q(a * x, z, 0.0) for x, z in ((0.07, 0.11), (0.14, 0.145), (0.215, 0.175))]
            r = [0.012, 0.022, 0.01]
        else:  # Puppe: große Mandeln
            weg = [q(a * x, z, 0.0) for x, z in ((0.07, 0.12), (0.135, 0.135), (0.205, 0.125))]
            r = [0.022, 0.05, 0.02]
        r = np.array(r)
        s.plus(zug(Kurve([p + [0, -0.004, 0] for p in weg], r + 0.024, r * 0.5 + 0.03, (0, 0, 1))), HAUT, 0.03)
        rein = [p + [0, t, 0] for p in weg for t in (0,)]
        for t in (-0.06, 0.0, 0.06, 0.12, 0.18):
            s.minus(zug(Kurve([p + [0, t, 0] for p in rein], r, 0.05, (0, 0, 1))), TIEF, 0.008)
    # Mund
    mz = (-0.27, -0.33, -0.33, -0.33, -0.25)[nr]
    if nr == 0:
        bogen = [(-0.21, 0.1), (-0.13, 0.01), (0, -0.03), (0.13, 0.01), (0.21, 0.1)]
        r = [0.012, 0.045, 0.062, 0.045, 0.012]
    elif nr == 1:
        bogen = [(-0.15, -0.07), (-0.08, 0.0), (0, 0.02), (0.08, 0.0), (0.15, -0.07)]
        r = [0.01, 0.022, 0.03, 0.022, 0.01]
    elif nr == 2:
        bogen = [(-0.055, 0), (-0.02, 0), (0, 0), (0.02, 0), (0.055, 0)]
        r = [0.1, 0.135, 0.145, 0.135, 0.1]
    elif nr == 3:
        bogen = [(-0.17, 0.0), (-0.08, -0.015), (0, -0.02), (0.1, 0.0), (0.2, 0.075)]
        r = [0.008, 0.016, 0.02, 0.022, 0.008]
    else:
        bogen = [(-0.055, 0.008), (-0.025, 0), (0, 0), (0.025, 0), (0.055, 0.008)]
        r = [0.005, 0.01, 0.012, 0.01, 0.005]
    r = np.array(r)
    weg = [q(x, mz + z, 0.01) for x, z in bogen]
    dick = (0.03, 0.03, 0.034, 0.022, 0.034)[nr]
    s.plus(zug(Kurve(weg, r + dick, 0.045, (0, 0, 1))), LIPPE, 0.014)
    for t in (-0.05, 0.0, 0.05, 0.1, 0.16, 0.22) if nr in (0, 1, 2) else (-0.045, 0.0):
        s.minus(zug(Kurve([p + [0, t, 0] for p in weg], r, 0.045, (0, 0, 1))), TIEF, 0.008)
    if nr in (0, 2):  # Zahnreihen, einzelne fehlen
        for oben in (1, -1):
            for j in range(9 if nr == 0 else 5):
                x = (j - (4 if nr == 0 else 2)) * (0.038 if nr == 0 else 0.045)
                if (j * 7 + oben) % 5 == 1:
                    continue
                k = Kurve(weg, r, 0.01, (0, 0, 1))
                t = np.interp(x, [p[0] for p in bogen], np.linspace(0, 1, 5)) if nr == 0 else 0.5
                o = k.p(t) if nr == 0 else q(x, mz, 0.01)
                h = float(k.rx(t)) if nr == 0 else 0.145 * np.sqrt(max(1 - (x / 0.17) ** 2, 0.1))
                s.plus(quader([x, o[1] + (0.03 if nr == 0 else 0.0), o[2] + oben * (h - 0.004)], (0.0165, 0.014, 0.03 if nr == 0 else 0.036), dreh("y", 0.06 * ((j * 3) % 3 - 1)), 0.008), ZAHN)
    if nr == 1:  # geschnitzte Träne
        s.plus(zug(Kurve([q(-0.13, 0.05, 0.02), q(-0.135, -0.05, 0.03), q(-0.135, -0.12, 0.035)], [0.006, 0.016, 0.026]), (1, 0.8)), LIPPE, 0.006)
    if wer == 5:  # Hörner und spitzer Kinnbart
        for a in (-1, 1):
            s.plus(zug(Kurve([(a * 0.15, 0.0, 0.42), (a * 0.23, -0.1, 0.55), (a * 0.25, -0.1, 0.66), (a * 0.19, -0.16, 0.71)], [0.06, 0.05, 0.032, 0.008])), BRAUE, 0.03)
        for j in range(5):
            x = (j - 2) * 0.05
            s.plus(zug(Kurve([q(x, -0.5, 0.0), q(x * 0.8, -0.58, 0.05) + [0, 0, -0.02], [x * 0.25, -0.2, -0.7]], [0.03, 0.034, 0.008])), BRAUE, 0.008)
    if wer == 6:  # Greis: hohle Wangen, Schnauzer aus Strähnen
        for a in (-1, 1):
            s.minus(ellipsoid(q(a * 0.2, -0.26, 0.05), (0.06, 0.06, 0.11)), None, 0.09)
            for j in range(4):
                z = -0.215 - j * 0.014
                s.plus(zug(Kurve([q(a * 0.02, z, 0.045), q(a * 0.11, z - 0.02 - j * 0.015, 0.06), q(a * (0.24 - j * 0.02), z - 0.13 - j * 0.03, 0.03)], [0.022, 0.026, 0.006]), rillen=2, tief=0.006), ZAHN, 0.006)
    if wer == 7:  # Ein Stück ist abgebrochen
        def bruch(p):
            return 0.1 - p[..., 0] * 0.8 + p[..., 2] * 0.55 + 0.17 + 0.022 * rauschen(p * np.array([1, 0.3, 0.6]), 5, 61) + 0.01 * rauschen(p, 14, 62)
        s.minus((bruch, np.array([-0.45, -0.5, -0.7]), np.array([0.45, 0.4, 0.5])), HOLZ)
    # Hinten aushöhlen und gerade abschneiden
    s.minus(ellipsoid((0, 0.3, 0.05), (breit * 0.82, 0.375, 0.5)), HOLZ, 0.02)
    s.minus(quader((0, 0.5, 0), (1, 0.28, 1)), HOLZ, 0.01)
    # Ösen für die Riemen
    for a in (-1, 1):
        for z in (0.2, -0.14):
            o = np.array([a * (breit * (0.95 if z > 0 else 0.84)), 0.165, z])
            s.plus(ellipsoid(o + [a * 0.005, 0, 0], (0.024, 0.03, 0.03)), NAGEL, 0.006)
    # Trockenrisse von oben und unten, Schnitzkerben
    rnd = np.random.default_rng(nr + 5)

    def alter(p):
        riss = np.zeros(len(p))
        for x0, z0, l in ((rnd.uniform(-0.2, 0.2), 0.56, 0.5), (rnd.uniform(-0.15, 0.15), -0.6, 0.3), (rnd.uniform(-0.25, 0.25), 0.1, 0.25)):
            mitte = x0 + 0.02 * rauschen(p * np.array([0, 0, 1.0]), 1.5, 21)
            offen = np.clip(1 - np.abs(p[:, 2] - z0) / l, 0, 1)
            riss = np.maximum(riss, np.exp(-(((p[:, 0] - mitte) / (0.002 + 0.0035 * offen)) ** 2)) * 0.022 * (offen > 0))
        return riss + 0.0028 * rauschen(p, 5.0, 22)

    s.verschieben(alter, nur=[HAUT, BACKE, LIPPE, BRAUE])
    return s
