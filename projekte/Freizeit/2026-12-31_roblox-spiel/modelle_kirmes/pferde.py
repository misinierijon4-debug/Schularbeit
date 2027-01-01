"""Drei geschnitzte Karussellpferde, aufgebaut wie ihre Vorbilder um 1900: verleimte Blöcke, darauf Zaumzeug.

Der Ursprung liegt in der Stange. Vorne ist -Y, die Schauseite (beim Karussell außen) ist -X.
"""
import numpy as np
from formwerk import *

LACK, MAEHNE, HUF, SATTEL, DECKE, GOLD, RIEMEN, MAUL, ZAHN, AUGE, JUWEL, EISEN, BORTE, LEDER = range(14)


def P(x, vor, hoch):
    return np.array([x, -vor, hoch], float)


# Beinhaltungen in der Seitenansicht (vor, hoch): oben, Knie/Sprunggelenk, Fessel, Kronrand, Hufspitze
VORN = {
    "hoch": [(0.72, -0.28), (1.17, -0.42), (1.48, -0.55), (1.2, -1.0), (1.02, -1.13), (0.86, -1.17)],
    "gebeugt": [(0.7, -0.3), (1.02, -0.62), (1.25, -0.85), (0.8, -1.08), (0.6, -1.06), (0.44, -1.0)],
    "greift": [(0.72, -0.28), (1.15, -0.5), (1.45, -0.7), (1.68, -1.12), (1.8, -1.27), (1.92, -1.37)],
}
HINTEN = {
    "stoss": [(-1.0, -0.12), (-0.93, -0.5), (-1.42, -0.86), (-1.72, -1.3), (-1.86, -1.43), (-2.02, -1.5)],
    "unter": [(-0.98, -0.12), (-0.78, -0.52), (-1.08, -0.98), (-0.98, -1.46), (-0.88, -1.6), (-0.75, -1.72)],
    "flug": [(-1.0, -0.1), (-0.95, -0.46), (-1.5, -0.66), (-1.95, -0.98), (-2.12, -1.06), (-2.28, -1.07)],
}

SORTEN = {
    "PferdA": dict(saat=1, vorn=("greift", "gebeugt"), hinten=("stoss", "flug"), dreh=-0.5, neig=1.02, hals=-0.02, schweif=0),
    "PferdB": dict(saat=2, vorn=("gebeugt", "hoch"), hinten=("unter", "stoss"), dreh=-0.75, neig=1.2, hals=0.02, schweif=1),
    "PferdC": dict(saat=3, vorn=("hoch", "greift"), hinten=("flug", "unter"), dreh=-0.35, neig=0.88, hals=-0.14, schweif=2),
}


def bein(s, x, punkte, vorne, innen):
    o, knie_hoch, knie, fessel, kron, spitze = [np.array(p) for p in punkte]
    seit = np.sign(x)
    lage = lambda p, w=1.0: P(x * w, p[0], p[1])
    mix = lambda a, b, t: a * (1 - t) + b * t
    if vorne:
        # Oberarm und Unterarm mit Muskel, Vorderfußwurzel, Röhre mit Sehne
        k = [o, mix(o, knie_hoch, 0.5), knie_hoch, mix(knie_hoch, knie, 0.6), knie]
        s.plus(zug(Kurve([lage(p) for p in k], [0.15, 0.15, 0.115, 0.088, 0.092], [0.25, 0.215, 0.15, 0.105, 0.105]), (0.8, 0.8)), LACK, 0.16)
        s.plus(quader(lage(knie), (0.088, 0.095, 0.115), dreh('x', np.arctan2(*(fessel - knie_hoch)[::-1]) + np.pi / 2), 0.06), LACK, 0.06)
        s.plus(ellipsoid(lage(mix(knie, knie_hoch, -0.02) + [0.05, 0.02]), (0.065, 0.075, 0.08)), LACK, 0.03)
    else:
        # Keule, Unterschenkel, Sprunggelenk mit Fersenhöcker
        s.plus(zug(Kurve([lage(o, 0.85), lage(mix(o, knie_hoch, 0.55), 1.05), lage(knie_hoch, 1.05)], [0.22, 0.2, 0.15], [0.44, 0.37, 0.23]), (0.8, 0.9)), LACK, 0.16)
        k = [mix(knie_hoch, knie, t) for t in (-0.12, 0.15, 0.5, 0.85, 1)]
        s.plus(zug(Kurve([lage(p) for p in k], [0.14, 0.15, 0.112, 0.085, 0.086], [0.19, 0.22, 0.165, 0.11, 0.112]), (0.8, 0.8)), LACK, 0.17)
        s.plus(quader(lage(knie), (0.078, 0.1, 0.13), dreh('x', np.arctan2(*(fessel - knie)[::-1]) + np.pi / 2), 0.055), LACK, 0.06)
        ferse = einheit(np.array(knie) - (np.array(knie_hoch) + fessel) / 2)
        s.plus(zug(Kurve([lage(knie + ferse * 0.02 + (knie_hoch - knie) * 0.25), lage(knie + ferse * 0.13), lage(knie + (fessel - knie) * 0.35 + ferse * 0.03)], [0.03, 0.045, 0.035]), (1, 1)), LACK, 0.06)
    for a in (-1, 1):
        # Muskelfurchen oben am Bein, Gelenkkanten
        weg = [lage(mix(knie_hoch, knie, t) + q) + [a * b, 0, 0] for t, q, b in ((0.15, 0.0, 0.15), (0.45, 0.02, 0.118), (0.75, 0.01, 0.09))]
        s.minus(zug(Kurve(weg, [0.008, 0.016, 0.006])), None, 0.06)
        weg = [lage(mix(knie, fessel, t)) + [a * 0.084, 0, 0] + o_ for t, o_ in ((0.16, P(0, -0.07, 0)), (0.2, P(0, 0.0, 0)), (0.16, P(0, 0.07, 0)))]
        s.minus(zug(Kurve(weg, 0.012)), None, 0.03)
    # Röhrbein
    s.plus(zug(Kurve([lage(knie), lage(mix(knie, fessel, 0.25)), lage(mix(knie, fessel, 0.7)), lage(fessel)], [0.08, 0.06, 0.056, 0.075], [0.095, 0.078, 0.07, 0.09])), LACK, 0.05)
    quer = mix(knie, fessel, 0.5)
    rinne = einheit(fessel - knie)
    senk = np.array([rinne[1], -rinne[0]]) * (1 if vorne else 1)
    for a in (-1, 1):
        weg = [lage(mix(knie, fessel, t) + senk * 0.022 * -1) + np.array([a * 0.066, 0, 0]) for t in (0.18, 0.5, 0.85)]
        s.minus(zug(Kurve(weg, [0.01, 0.014, 0.008])), None, 0.025)
    s.plus(ellipsoid(lage(fessel), (0.074, 0.084, 0.09)), LACK, 0.05)
    s.plus(zug(Kurve([lage(fessel), lage(mix(fessel, kron, 0.6)), lage(kron)], [0.07, 0.06, 0.082], [0.085, 0.07, 0.09])), LACK, 0.05)
    # Köte mit Sporn nach hinten
    hinter = einheit(mix(knie, spitze, 0.5) - fessel)
    s.plus(ellipsoid(lage(fessel + hinter * 0.075 + (kron - fessel) * 0.15), (0.05, 0.05, 0.065)), LACK, 0.05)
    # Huf: kurzer, nach unten breiterer Kegel mit ebener Sohle, Strahl und Eisen
    r = einheit(spitze - kron)
    ende = spitze + r * 0.03
    s.plus(zug(Kurve([lage(kron), lage(mix(kron, ende, 0.5)), lage(ende)], [0.088, 0.102, 0.114], [0.096, 0.114, 0.13]), (0.25, 0.04)), HUF, 0.012)
    tiefe = P(0, *r)
    m = np.stack([np.array([1, 0, 0]), np.cross(tiefe, [1, 0, 0]), tiefe], 1)
    s.plus(reif(lage(ende + r * 0.02), 0.088, 0.02, m, (1.0, 1.14)), EISEN, 0.0)
    return lage(fessel)


def strähne(s, pts, breit, dick, art=MAEHNE, rillen=3, tief=0.014, quer=(1, 0, 0), k=0.012):
    n = len(pts)
    form = np.interp(np.linspace(0, 1, n), [0, 0.25, 0.65, 1], [0.55, 1, 0.8, 0.1])
    s.plus(zug(Kurve(pts, breit * form, dick * np.maximum(form, 0.3), quer, 40), (1, 1), rillen, tief), art, k)


def pferd(name, fein=0.0125):
    w = SORTEN[name]
    rnd = np.random.default_rng(w["saat"])
    s = Skulptur((-1.15, -2.3, -1.95), (0.95, 2.75, 2.25), fein)

    # ---------- Rumpf ----------
    rumpf = [(1.07, 0.0), (0.92, 0.02), (0.6, 0.0), (0.2, -0.04), (-0.25, -0.03), (-0.65, 0.03), (-1.0, 0.06), (-1.28, 0.04), (-1.44, 0.0)]
    s.plus(zug(Kurve([P(0, *p) for p in rumpf], [0.24, 0.33, 0.39, 0.43, 0.44, 0.415, 0.43, 0.36, 0.23], [0.24, 0.38, 0.47, 0.46, 0.43, 0.395, 0.42, 0.35, 0.2]), (0.5, 0.5)), LACK)
    # Widerrist und Kruppe
    s.plus(ellipsoid(P(0, 0.5, 0.36), (0.16, 0.36, 0.17)), LACK, 0.16)
    s.plus(ellipsoid(P(0, -0.98, 0.36), (0.2, 0.36, 0.14)), LACK, 0.16)
    # Hals
    neu = w["hals"]
    hals = [P(0, 0.66, 0.08), P(0, 0.72, 0.42), P(0, 0.78, 0.82), P(0, 0.88 - neu * 0.5, 1.18), P(0, 1.0 - neu, 1.42)]
    gier = w["dreh"]
    # Der Hals dreht sich nach oben hin zur Schauseite
    quer = []
    for i, p in enumerate(hals):
        t = (i / 4) ** 1.5
        d = dreh("z", gier * t * 0.8)
        hals[i] = d @ (p - hals[1]) + hals[1] if i > 1 else p
        quer.append(d @ [1, 0, 0])
    K = Kurve(hals, [0.3, 0.26, 0.195, 0.15, 0.13], [0.46, 0.39, 0.3, 0.225, 0.18], quer, 80)
    s.plus(zug(K, (0.4, 0.6)), LACK, 0.2)
    for a in (-1, 1):
        x = a
        # Schulter, Oberarm, Brust, Hinterhand
        s.plus(ellipsoid(P(x * 0.3, 0.62, 0.05), (0.14, 0.24, 0.42), dreh("x", -0.35)), LACK, 0.1)
        s.plus(ellipsoid(P(x * 0.32, 0.66, -0.2), (0.14, 0.27, 0.2), dreh("x", 0.3)), LACK, 0.09)
        s.plus(ellipsoid(P(x * 0.155, 1.0, -0.06), (0.15, 0.18, 0.25)), LACK, 0.05)
        s.plus(ellipsoid(P(x * 0.29, -1.05, 0.02), (0.18, 0.36, 0.4)), LACK, 0.12)
        s.plus(ellipsoid(P(x * 0.33, -0.86, -0.34), (0.13, 0.2, 0.22)), LACK, 0.1)
        # geschnitzte Furchen: Schulterkante, Flanke, Gesäß, Rippen
        s.minus(zug(Kurve([P(x * 0.43, 0.44, 0.3), P(x * 0.475, 0.4, 0.0), P(x * 0.46, 0.46, -0.26)], [0.03, 0.055, 0.02])), None, 0.09)
        s.minus(zug(Kurve([P(x * 0.46, 0.84, 0.16), P(x * 0.47, 0.82, -0.02), P(x * 0.46, 0.66, -0.06)], [0.02, 0.045, 0.02])), None, 0.07)
        s.minus(zug(Kurve([P(x * 0.45, -0.62, 0.22), P(x * 0.48, -0.66, 0.0), P(x * 0.43, -0.58, -0.22)], [0.03, 0.075, 0.03])), None, 0.12)
        s.minus(zug(Kurve([P(x * 0.34, -1.4, 0.1), P(x * 0.44, -1.28, -0.16), P(x * 0.44, -1.16, -0.42)], [0.02, 0.042, 0.02])), None, 0.07)
        for j in range(4):
            f = 0.2 - j * 0.16
            s.minus(zug(Kurve([P(x * 0.45, f + 0.03, 0.02), P(x * 0.46, f, -0.18), P(x * 0.36, f + 0.05, -0.36)], [0.012, 0.026, 0.01])), None, 0.07)
        # Drosselrinne am Hals
        weg = []
        for t in (0.25, 0.5, 0.75, 0.92):
            o, r, q, h = K.rahmen(t)
            weg.append(o + q * a * K.rx(t) * 0.93 + h * K.ry(t) * (0.4 if h @ P(0, 1, 0) > 0 else -0.4))
        s.minus(zug(Kurve(weg, [0.012, 0.025, 0.025, 0.012])), None, 0.07)
    for i, a in enumerate((-1, 1)):
        bein(s, a * 0.27, VORN[w["vorn"][i]], True, a > 0)
        bein(s, a * 0.27, HINTEN[w["hinten"][i]], False, a > 0)

    # ---------- Kopf (eigene Achsen: a entlang der Nase, n Stirn, b quer) ----------
    oben, r, q, h = K.rahmen(1.0)
    D = dreh("z", gier)
    stirn_a = D @ P(0, np.cos(w["neig"]), -np.sin(w["neig"]))
    stirn_n = D @ P(0, np.sin(w["neig"]), np.cos(w["neig"]))
    quer_b = D @ np.array([1.0, 0, 0])
    KM = np.stack([quer_b, -stirn_a, stirn_n], 1)  # Spalten: quer, nach hinten, hoch
    null = oben + stirn_n * 0.02 - stirn_a * 0.04

    def H(a, n, b=0.0):
        return null + stirn_a * a + stirn_n * n + quer_b * b

    def zk(pts, rx, ry=None, **kw):
        return Kurve(pts, rx, ry, quer_b, **kw)

    s.plus(zug(zk([H(-0.02, 0), H(0.16, 0.01), H(0.34, 0.0), H(0.54, -0.005), H(0.74, -0.015), H(0.9, -0.035), H(0.97, -0.05)], [0.135, 0.165, 0.155, 0.118, 0.096, 0.104, 0.085], [0.16, 0.19, 0.175, 0.135, 0.1, 0.1, 0.08]), (0.6, 0.45)), LACK, 0.09)
    # Unterkiefer, offen
    s.plus(zug(zk([H(0.16, -0.14), H(0.36, -0.19), H(0.56, -0.235), H(0.74, -0.285), H(0.84, -0.3)], [0.13, 0.11, 0.075, 0.066, 0.055], [0.15, 0.1, 0.062, 0.05, 0.042]), (0.6, 0.6)), LACK, 0.05)
    s.plus(ellipsoid(H(0.82, -0.325), (0.05, 0.055, 0.04), KM), LACK, 0.03)
    for a in (-1, 1):
        s.plus(ellipsoid(H(0.2, -0.13, a * 0.105), (0.065, 0.185, 0.18), KM), LACK, 0.035)
        s.plus(zug(zk([H(0.3, 0.03, a * 0.145), H(0.45, -0.02, a * 0.125), H(0.62, -0.04, a * 0.098)], [0.03, 0.022, 0.008])), LACK, 0.04)  # Jochbein
        s.minus(zug(zk([H(0.42, 0.075, a * 0.14), H(0.58, 0.03, a * 0.118), H(0.74, 0.01, a * 0.1)], [0.015, 0.022, 0.01])), None, 0.05)
        # Auge: Höhle, Glasauge, schwere Lider
        s.minus(ellipsoid(H(0.3, 0.075, a * 0.178), (0.05, 0.085, 0.065), KM), None, 0.035)
        s.plus(ellipsoid(H(0.3, 0.07, a * 0.125), (0.058, 0.072, 0.062), KM), AUGE)
        for hoch, dick in ((1, 0.02), (-1, 0.014)):
            bogen = [H(0.3 + 0.075 * c, 0.068 + hoch * 0.05 * np.sin(np.arccos(c)), a * (0.162 - 0.018 * abs(c))) for c in (-1, -0.5, 0, 0.5, 1)]
            s.plus(zug(Kurve(bogen, [0.008, dick, dick, dick, 0.008], quer=quer_b)), LACK, 0.016)
        s.plus(zug(zk([H(0.2, 0.13, a * 0.13), H(0.3, 0.155, a * 0.14), H(0.4, 0.13, a * 0.125)], [0.02, 0.032, 0.012])), LACK, 0.05)  # Braue
        # Nüstern: geblähter Rand, dunkles Loch
        s.plus(ellipsoid(H(0.9, 0.0, a * 0.075), (0.048, 0.075, 0.065), KM @ dreh("x", 0.5)), LACK, 0.03)
        s.minus(ellipsoid(H(0.925, 0.002, a * 0.108), (0.034, 0.05, 0.03), KM @ dreh("x", 0.7)), MAUL, 0.014)
        # Ohren, innen ausgehöhlt
        ohr = [H(0.02, 0.12, a * 0.085), H(-0.03, 0.24, a * 0.115), H(-0.02, 0.34, a * 0.115), H(0.02, 0.43, a * 0.095)]
        s.plus(zug(zk(ohr, [0.055, 0.072, 0.055, 0.014], [0.055, 0.055, 0.042, 0.014])), LACK, 0.03)
        s.minus(zug(zk([p + stirn_a * 0.04 + quer_b * a * 0.012 for p in ohr[1:]], [0.03, 0.028, 0.006], [0.03, 0.022, 0.006])), MAUL, 0.012)
    # Maulspalte, Zähne, Zunge
    s.minus(zug(zk([H(0.5, -0.135), H(0.68, -0.168), H(0.86, -0.205), H(1.08, -0.25)], [0.2] * 4, [0.01, 0.03, 0.05, 0.062])), MAUL, 0.012)
    for reihe, (n0, kipp) in enumerate(((-0.125, 1), (-0.262, -1))):
        for j in range(6):
            b = (j - 2.5) * 0.026
            a = (0.945 if reihe == 0 else 0.84) - abs(b) * 0.45
            s.plus(quader(H(a, n0 + kipp * -0.008, b), (0.0125, 0.016, 0.03), KM @ dreh("x", kipp * 0.25), 0.007), ZAHN)
    s.plus(zug(zk([H(0.55, -0.2), H(0.7, -0.225), H(0.82, -0.235)], [0.045, 0.045, 0.03], [0.02, 0.02, 0.012])), MAUL, 0.01)

    # ---------- Mähne: Strähnen vom Kamm seitlich herunter, im Wind nach hinten ----------
    kamm = -1 if K.rahmen(0.5)[3] @ P(0, 1, 0) > 0 else 1

    def halsort(t, phi, a, ab=1.0):
        t = np.clip(t, 0, 1)
        o, r, q, h = K.rahmen(t)
        return o + (h * kamm * np.cos(phi) * (K.ry(t) * ab + 0.0) + q * a * np.sin(phi) * (K.rx(t) * ab + 0.0))

    for lage_nr, (anzahl, weite, hub) in enumerate(((15, 1.55, 1.02), (13, 1.1, 1.1))):
        for a in (-1, 1):
            for j in range(anzahl):
                t0 = 0.24 + 0.78 * (j + 0.5 * lage_nr) / (anzahl - 1)
                fall = rnd.uniform(0.2, 0.3) + lage_nr * 0.04
                wm = weite * rnd.uniform(0.8, 1.12)
                welle = rnd.uniform(0.06, 0.12)
                pts = []
                for u in np.linspace(0, 1, 7):
                    phi = 0.02 + wm * u ** 0.85
                    t = t0 - fall * u + welle * np.sin(u * 6.0 + rnd.uniform(-0.2, 0.2)) * 0.5
                    ab = hub + 0.13 * np.sin(np.pi * u) * (0.6 + 0.4 * lage_nr) + 0.1 * u**3 * rnd.uniform(0.2, 1.3)
                    pts.append(halsort(t, phi, a, ab))
                o, r, q, h = K.rahmen(np.clip(t0 - fall / 2, 0, 1))
                strähne(s, pts, rnd.uniform(0.07, 0.1), 0.05, rillen=rnd.integers(2, 4), tief=0.02, quer=r)
    # Schopf
    for j in range(5):
        b = (j - 2) * 0.045
        pts = [H(-0.06, 0.18, b * 0.5), H(0.06, 0.25, b), H(0.18, 0.235, b * 1.7), H(0.3, 0.2 + 0.02 * (j % 2), b * 2.1 - 0.02), H(0.38, 0.2, b * 2.0 - 0.05)]
        strähne(s, pts, 0.05, 0.032, rillen=2, tief=0.012, quer=quer_b)

    # ---------- Schweif ----------
    bahn = [
        [(-1.38, 0.3), (-1.62, 0.4), (-1.88, 0.22), (-2.0, -0.15), (-2.1, -0.5), (-2.36, -0.74)],
        [(-1.38, 0.3), (-1.58, 0.36), (-1.74, 0.1), (-1.76, -0.3), (-1.86, -0.68), (-2.1, -0.92)],
        [(-1.38, 0.3), (-1.7, 0.5), (-2.05, 0.42), (-2.28, 0.12), (-2.4, -0.16), (-2.62, -0.3)],
    ][w["schweif"]]
    Sw = Kurve([P(0, *p) for p in bahn], [0.085, 0.11, 0.17, 0.2, 0.17, 0.06])
    s.plus(zug(Kurve([P(0, *p) for p in bahn[:5]], [0.07, 0.08, 0.11, 0.11, 0.04])), MAEHNE, 0.03)
    for j in range(17):
        phi, lang = j * 2.399, rnd.uniform(0.75, 1.0)
        start = rnd.uniform(0.0, 0.22)
        pts = []
        for u in np.linspace(start, lang, 8):
            o, r, q, h = Sw.rahmen(u)
            ab = Sw.rx(u) * (0.75 + 0.25 * np.sin(u * 7 + j))
            win = phi + 0.9 * np.sin(u * 3.2 + j * 0.3)
            pts.append(o + (q * np.cos(win) + h * np.sin(win)) * ab + [0, 0, -0.03 * u])
        o, r, q, h = Sw.rahmen(0.5)
        strähne(s, pts, rnd.uniform(0.07, 0.095), 0.055, rillen=3, tief=0.016, quer=-q * np.sin(phi) + h * np.cos(phi))

    # ---------- Zaumzeug ----------
    s.merke()
    vor = lambda p: -p[..., 1]
    hoch = lambda p: p[..., 2]
    # Satteldecke mit Borte und Fransen
    def tuch(rand):
        def f(p):
            v, z = vor(p), hoch(p)
            saum = -0.3 + 0.03 * np.cos(v * 14)
            return np.maximum(np.abs(v + 0.42) - (0.5 - rand), saum + rand - z)
        return f

    kasten = (P(-0.7, 0.25, -0.55)[[0, 1, 2]], P(0.7, -1.1, 0.75))
    lo, hi = np.minimum(*kasten), np.maximum(*kasten)
    s.belag(tuch(0.0), lo, hi, 0.03, BORTE)
    s.belag(tuch(0.075), lo, hi, 0.042, GOLD)
    s.belag(tuch(0.1), lo, hi, 0.05, DECKE)
    # Fransen als Kerben in der Borte
    s.verschieben(lambda p: 0.012 * (np.sin((vor(p) + 0.1 * np.sin(hoch(p) * 9)) * 120) > 0.2), lo, hi, [BORTE])

    def band(f_mitte, breit, dicke, lo, hi, bedingung=None):
        def f(r):
            def g(p):
                a = np.abs(f_mitte(p)) - (breit - r)
                return np.maximum(a, bedingung(p)) if bedingung is not None else a
            return g
        s.belag(f(0), lo, hi, dicke, GOLD)
        s.belag(f(0.022), lo, hi, dicke + 0.01, RIEMEN)

    alles = (P(-0.8, 1.35, -0.7), P(0.8, -1.7, 0.9))
    lo, hi = np.minimum(*alles), np.maximum(*alles)
    # Brustblatt, Schulterriemen, Hintergeschirr, Kruppenriemen, Gurt
    band(lambda p: hoch(p) - (0.02 + 0.1 * (vor(p) - 0.6) ** 2), 0.085, 0.035, lo, hi, lambda p: 0.06 - vor(p))
    band(lambda p: hoch(p) - 0.14 + (vor(p) - 0.9) * 0.95, 0.07, 0.03, lo, hi, lambda p: np.maximum(0.1 - vor(p), 0.03 - hoch(p)))
    band(lambda p: hoch(p) - (0.02 + 0.06 * np.abs(vor(p) + 1.0)), 0.075, 0.035, lo, hi, lambda p: np.maximum(vor(p) + 0.9, -1.52 - vor(p)))
    band(lambda p: vor(p) + 1.08, 0.065, 0.03, lo, hi, lambda p: 0.02 - hoch(p))
    band(lambda p: vor(p) + 0.36, 0.065, 0.06, lo, hi, lambda p: hoch(p) - 0.2)
    # Glassteine auf Brustblatt und Hintergeschirr
    for a in (-1, 1):
        for v, z in ((0.3, 0.03), (0.44, 0.02), (0.82, 0.02), (0.95, 0.03), (-1.26, 0.035), (-1.38, 0.04)):
            o = s.treffer(P(a * 0.9, v, z), (-a, 0, 0))
            if o is not None and abs(o[0]) > 0.15:
                s.plus(scheibe(o, 0.046, 0.016, np.stack([[0, 1, 0], [0, 0, a], [a, 0, 0]], 1).astype(float), 0.01), GOLD)
                s.plus(ellipsoid(o + [a * 0.014, 0, 0], (0.014, 0.028, 0.028)), JUWEL)
    # Rosetten mit Anhängern
    for a in (-1, 1):
        for v, z, x in ((0.62, 0.02, 0.475), (-1.08, 0.03, 0.47)):
            m = np.stack([[0, 1, 0], [0, 0, a], [a, 0, 0]], 1).astype(float)
            o = P(a * x, v, z)
            s.plus(scheibe(o, 0.125, 0.035, m, 0.02), GOLD)
            for j in range(10):
                w1 = j * np.pi / 5
                s.plus(ellipsoid(o + [a * 0.032, np.cos(w1) * 0.085, np.sin(w1) * 0.085], (0.018, 0.03, 0.03)), GOLD, 0.008)
            s.plus(ellipsoid(o + [a * 0.035, 0, 0], (0.032, 0.045, 0.045)), JUWEL)
            for j in (-1, 0, 1):
                u = o + [a * -0.0, j * 0.085, -0.17 + abs(j) * 0.02]
                s.plus(quader(u, (0.035, 0.036, 0.07), dreh("x", j * 0.25), 0.014), BORTE, 0.01)
    # Sattel: Sitz mit hohem Hinterzwiesel, Blätter, Knauf
    sitz = [P(0, 0.02, 0.56), P(0, -0.16, 0.51), P(0, -0.42, 0.475), P(0, -0.68, 0.52), P(0, -0.86, 0.68), P(0, -0.98, 0.74)]
    s.plus(zug(Kurve(sitz, [0.13, 0.19, 0.25, 0.27, 0.22, 0.12], [0.07, 0.06, 0.055, 0.055, 0.045, 0.045]), (0.7, 0.7)), SATTEL, 0.05)
    s.plus(zug(Kurve([P(-0.13, -1.0, 0.75), P(0, -1.03, 0.77), P(0.13, -1.0, 0.75)], [0.04, 0.045, 0.04], quer=(0, 0, 1))), SATTEL, 0.03)

    def blatt(r):
        def f(p):
            v, z = vor(p) + 0.34, hoch(p)
            unten = (np.hypot(v / 0.235, (z - 0.06) / 0.27) - 1) * 0.235 + r
            mitte = np.maximum(np.abs(v) - 0.17 + r, np.abs(z - 0.28) - 0.22)
            m = np.maximum(0.1 - np.abs(unten - mitte), 0) / 0.1
            return np.minimum(unten, mitte) - m * m * 0.025
        return f

    s.belag(blatt(0.0), lo, hi, 0.075, GOLD)
    s.belag(blatt(0.022), lo, hi, 0.088, SATTEL)
    # Zäume: Backenriemen, Stirnriemen, Nasenriemen mit kleinen Rosetten
    def riemen_am_kopf(pkt, breit, dicke):
        s.plus(zug(Kurve(pkt, breit, dicke, quer=stirn_a, n=70)), RIEMEN, 0.006)

    for a_vorn, n_ab, bx, nx in ((0.1, 0.0, 0.178, 0.205), (0.66, -0.01, 0.118, 0.13)):
        ring_ = []
        for u in np.linspace(0.02, 2 * np.pi - 0.02, 26):
            tief = nx * (1.35 if np.cos(u) < 0 and a_vorn < 0.5 else 1.0)
            ring_.append(H(a_vorn - (0.05 if a_vorn < 0.5 else 0) * np.cos(u), n_ab + np.cos(u) * tief, np.sin(u) * bx))
        riemen_am_kopf(ring_, 0.032, 0.016)
    for a in (-1, 1):
        riemen_am_kopf([H(0.1, -0.06, a * 0.18), H(0.3, -0.07, a * 0.172), H(0.5, -0.07, a * 0.135), H(0.66, -0.07, a * 0.118)], 0.02, 0.014)
        s.plus(scheibe(H(0.1, 0.03, a * 0.19), 0.05, 0.018, np.stack([stirn_a, stirn_n, quer_b * a], 1), 0.01), GOLD)
        s.plus(ellipsoid(H(0.1, 0.03, a * 0.207), (0.016, 0.024, 0.024), KM), JUWEL)
        s.plus(reif(H(0.72, -0.13, a * 0.118), 0.042, 0.011, np.stack([stirn_a, stirn_n, quer_b], 1)), EISEN)
        # Zügel: vom Gebiss am Hals entlang zum Sattelknauf
        pz = [H(0.72, -0.17, a * 0.13)] + [halsort(t, ph, a, ab) for t, ph, ab in ((0.72, 2.0, 1.05), (0.55, 1.8, 1.02), (0.38, 1.55, 1.02), (0.2, 1.2, 1.03), (0.06, 0.9, 1.1))] + [P(a * 0.13, 0.06, 0.58)]
        s.plus(zug(Kurve(pz, 0.028, 0.02, quer=(0, 0, 1))), RIEMEN, 0.0)
    # Nachträglich umgeschnallte Lederriemen für die Maske, mit Schnalle auf der Schauseite
    for a_ort, schraeg, unten in ((0.16, 0.1, -0.345), (0.5, -0.1, -0.33)):
        pkt = [H(a_ort + schraeg * u, n, b) for u, n, b in ((0, 0.03, -0.212), (0.2, -0.03, -0.212), (0.6, -0.14, -0.19), (0.9, unten + 0.06, -0.1), (1, unten, 0), (0.9, unten + 0.06, 0.1), (0.6, -0.14, 0.19), (0.2, -0.03, 0.212), (0, 0.03, 0.212))]
        s.plus(zug(Kurve(pkt, 0.034, 0.013, quer=stirn_a, n=70)), LEDER)
        schnalle = H(a_ort + schraeg * 0.4, -0.05, -0.215)
        s.plus(reif(schnalle, 0.045, 0.011, np.stack([stirn_a, stirn_n, quer_b], 1)), EISEN)
    # Dritter Riemen außen um Genick und Mähne
    pkt = [H(a, n, b) for a, n, b in ((0.14, 0.03, -0.215), (0.03, -0.02, -0.255), (-0.1, -0.06, -0.26), (-0.2, -0.08, -0.17), (-0.24, -0.08, 0), (-0.2, -0.08, 0.17), (-0.1, -0.06, 0.26), (0.03, -0.02, 0.255), (0.14, 0.03, 0.215))]
    s.plus(zug(Kurve(pkt, 0.036, 0.016, quer=stirn_n, n=90)), LEDER)
    s.plus(reif(H(-0.04, -0.045, -0.272), 0.05, 0.012, np.stack([stirn_a, stirn_n, quer_b], 1)), EISEN)
    # Messingbuchsen, durch die die Stange läuft
    s.plus(scheibe(P(0, 0, 0.52), 0.15, 0.05, rund=0.02), GOLD)
    s.plus(scheibe(P(0, 0, -0.5), 0.15, 0.03, rund=0.015), GOLD)
    s.minus(scheibe(P(0, 0, 0), 0.085, 3), GOLD)

    # ---------- Alterung des Holzes: Leimfugen gehen auf, kleine Kerben ----------
    def fugen(p):
        v, z, x = -p[:, 1], p[:, 2], p[:, 0]
        wackel = 0.012 * rauschen(p, 1.4, 5)
        t = np.zeros(len(p))
        for abst in (v - 0.44 + wackel, v + 0.72 + wackel, z - 0.18 + wackel, z - 0.78 + 0.35 * (v - 0.8) + wackel):
            auf = np.clip(rauschen(p, 0.5, 7) * 0.7 + 0.55, 0, 1)
            t = np.maximum(t, np.exp(-((abst / 0.007) ** 2)) * auf * 0.02)
        # Trockenrisse längs der Faser
        riss = np.abs(rauschen(p * np.array([5, 0.55, 5]), 0.5, 11))
        t = np.maximum(t, np.exp(-((riss / 0.03) ** 2)) * np.clip(rauschen(p, 0.55, 12) - 0.5, 0, 1) * 0.022)
        return t

    s.verschieben(fugen, nur=[LACK])
    # Hand des Schnitzers: ganz flache Facetten
    s.verschieben(lambda p: 0.0035 * rauschen(p, 2.3, 9), nur=[LACK, MAEHNE, SATTEL])
    kopf = dict(null=null, a=stirn_a, n=stirn_n, b=quer_b)
    return s, kopf
