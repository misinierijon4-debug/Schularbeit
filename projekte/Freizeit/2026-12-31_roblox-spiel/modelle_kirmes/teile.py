"""Liste aller 3D-Teile der Kirmes: Form, Farben, Dreiecke, Texturgröße."""
import numpy as np

import karussellteile as kt
import masken
import pferde
import platzteile as pt
from formwerk import einheit
from lack import stoff

MESSING = stoff((0.42, 0.27, 0.09), 0.36, 0.9, 0.42, rost=1)
EISEN = stoff((0.07, 0.065, 0.06), 0.5, 0.8, 0.62, rost=1)
GOLDFARBE = stoff((0.36, 0.225, 0.075), 0.4, 0.55, 0.55)


def pferd_farben(lack, maehne, sattel, decke, riemen):
    return [
        stoff(lack, 0.34, 0, 0.5), stoff(maehne, 0.42, 0, 0.42), stoff((0.018, 0.016, 0.015), 0.35, 0, 0.5),
        stoff(sattel, 0.33, 0, 0.55), stoff(decke, 0.42, 0, 0.5), GOLDFARBE, stoff(riemen, 0.36, 0, 0.5),
        stoff((0.13, 0.02, 0.016), 0.4, 0, 0.3), stoff((0.5, 0.42, 0.24), 0.3, 0, 0.2), stoff((0.012, 0.008, 0.005), 0.06, 0, 0),
        stoff((0.05, 0.16, 0.15), 0.08, 0, 0.1), EISEN, stoff((0.12, 0.085, 0.03), 0.6, 0.2, 0.5), stoff((0.05, 0.024, 0.012), 0.62, 0, 0, tuch=1),
    ]  # fmt: skip


PFERDE = {
    "PferdA": pferd_farben((0.5, 0.43, 0.31), (0.045, 0.035, 0.032), (0.02, 0.035, 0.11), (0.2, 0.022, 0.018), (0.02, 0.06, 0.045)),
    "PferdB": pferd_farben((0.055, 0.045, 0.042), (0.34, 0.27, 0.17), (0.17, 0.02, 0.018), (0.03, 0.075, 0.07), (0.16, 0.03, 0.02)),
    "PferdC": pferd_farben((0.24, 0.115, 0.045), (0.022, 0.018, 0.016), (0.03, 0.06, 0.035), (0.3, 0.2, 0.08), (0.025, 0.035, 0.09)),
}


def maskenfarben(nr):
    haut = [(0.42, 0.33, 0.21), (0.36, 0.33, 0.28), (0.3, 0.22, 0.13), (0.34, 0.2, 0.1), (0.52, 0.46, 0.37), (0.24, 0.03, 0.02), (0.3, 0.24, 0.17), (0.5, 0.47, 0.42)][nr]
    return [
        stoff(haut, 0.42, 0, 0.56), stoff((0.22, 0.018, 0.014), 0.3, 0, 0.5), stoff((0.02, 0.014, 0.01), 0.5, 0, 0.42),
        stoff((0.36, 0.1, 0.06), 0.4, 0, 0.5), stoff((0.42, 0.34, 0.18), 0.35, 0, 0.3), stoff((0.02, 0.012, 0.008), 0.9, 0, 0, tuch=1),
        EISEN, stoff((0.2, 0.125, 0.07), 0.85, 0, 0.5, roh=1),
    ]  # fmt: skip


MASKENGROESSE = 0.86


def maskenlage(name):
    """Wo sitzt die Maske am Pferd? Ort und Drehung in den Achsen der Skulptur, vom Pferdeursprung aus."""
    from formwerk import dreh

    k = pferde.pferd(name, 0.06)[1]
    m = np.stack([-k["b"], -k["n"], -k["a"]], 1)
    if np.linalg.det(m) < 0:
        m[:, 0] *= -1
    return k["null"] + k["a"] * 0.27 + k["n"] * 0.13, m @ dreh("x", 0.2)


TEILE = {}


def teil(datei, palette, dreiecke, px, **wie):
    def setz(f):
        TEILE[f.__name__] = dict(bau=f, datei=datei, palette=palette, dreiecke=dreiecke, px=px, wie=wie)
        return f

    return setz


for i_, n_ in enumerate(PFERDE):
    TEILE[n_] = dict(bau=lambda n=n_: pferde.pferd(n, 0.0105)[0], datei="Pferde", palette=PFERDE[n_], dreiecke=9000, px=2048, wie=dict(saat=3.0 + i_, alter=0.015))
for i_, n_ in enumerate(masken.GESICHTER):
    TEILE[n_] = dict(bau=lambda n=n_: masken.maske(n, 0.0062), datei="Masken", palette=maskenfarben(i_), dreiecke=2200, px=1024, wie=dict(saat=11.0 + i_, alter=0.0, massstab=0.55, faser=2))


# ---------- Karussell ----------
def bretter(a, b, c):
    return [stoff(x, 0.72, 0, 0.2, roh=1) for x in (a, b, c)]


BODEN = bretter((0.15, 0.1, 0.064), (0.105, 0.074, 0.05), (0.19, 0.145, 0.105)) + [EISEN, MESSING, stoff((0.13, 0.02, 0.016), 0.5, 0, 0.62)]
BUNT = [
    stoff((0.15, 0.018, 0.015), 0.42, 0, 0.5), stoff((0.38, 0.23, 0.07), 0.38, 0.6, 0.5), stoff((0.06, 0.07, 0.072), 0.1, 0.85, 0.42, rost=1),
    stoff((0.44, 0.36, 0.23), 0.45, 0, 0.5), stoff((0.1, 0.06, 0.035), 0.7, 0, 0.3, roh=1), MESSING, stoff((0.008, 0.006, 0.005), 0.8, 0, 0, tuch=1),
    stoff((0.46, 0.27, 0.17), 0.4, 0, 0.45), stoff((0.03, 0.06, 0.12), 0.42, 0, 0.5),
]  # fmt: skip
DACH = [stoff((0.16, 0.02, 0.016), 0.88, 0, 0, tuch=1), stoff((0.34, 0.285, 0.19), 0.88, 0, 0, tuch=1), stoff((0.12, 0.075, 0.045), 0.75, 0, 0.3, roh=1),
        stoff((0.25, 0.19, 0.11), 0.9, 0, 0, tuch=1), EISEN]  # fmt: skip
LAMPE = [stoff((0.02, 0.018, 0.016), 0.5, 0, 0.2), stoff((0.22, 0.2, 0.15), 0.12, 0, 0)]
GONDEL = [stoff((0.5, 0.45, 0.35), 0.4, 0, 0.5), GOLDFARBE, stoff((0.16, 0.02, 0.018), 0.6, 0, 0.3, tuch=1), stoff((0.4, 0.14, 0.03), 0.4, 0, 0.5),
          stoff((0.01, 0.01, 0.01), 0.2, 0, 0.1), stoff((0.12, 0.075, 0.045), 0.7, 0, 0.3, roh=1)]  # fmt: skip


def dazu(name, bau, datei, palette, dreiecke, px, **wie):
    TEILE[name] = dict(bau=bau, datei=datei, palette=palette, dreiecke=dreiecke, px=px, wie=wie)


dazu("DielenA", lambda: kt.dielen(False), "Karussellbau", BODEN, 1500, 2048, saat=21, massstab=1.4, faser=0)
dazu("DielenB", lambda: kt.dielen(True), "Karussellbau", BODEN, 1800, 2048, saat=22, massstab=1.4, faser=0)
dazu("PodestA", lambda: kt.podest(1), "Karussellbau", BODEN, 1300, 2048, saat=23, massstab=1.4, faser=1)
dazu("PodestB", lambda: kt.podest(2), "Karussellbau", BODEN, 1300, 2048, saat=24, massstab=1.4, faser=1)
dazu("SaeuleGanz", lambda: kt.saeule(0), "Karussellmitte", BUNT, 2600, 2048, saat=25, faser=2)
dazu("SaeuleZerbrochen", lambda: kt.saeule(1), "Karussellmitte", BUNT, 2600, 2048, saat=26, faser=2)
dazu("SaeuleOrgel", lambda: kt.saeule(2), "Karussellmitte", BUNT, 7500, 2048, saat=27, faser=2)
dazu("DachGanz", lambda: kt.dach(0), "Karusselldach", DACH, 1800, 2048, saat=28, massstab=2.2, faser=1)
dazu("DachRiss", lambda: kt.dach(1), "Karusselldach", DACH, 2100, 2048, saat=29, massstab=2.2, faser=1)
dazu("Dachkrone", kt.krone, "Karusselldach", BUNT, 2600, 1024, saat=30)
for i_, n_ in enumerate(("GiebelRot", "GiebelCreme", "GiebelSpiegel")):
    dazu(n_, lambda i=i_: kt.giebel(i), "Karusselldach", BUNT, 1500, 1024, saat=31 + i_, faser=0)
dazu("LampenketteA", lambda: kt.lampenkette(0), "Karusselldach", LAMPE, 900, 512, saat=34)
dazu("LampenketteB", lambda: kt.lampenkette(1), "Karusselldach", LAMPE, 900, 512, saat=35)
dazu("Pferdestange", kt.stange, "Karussellbau", [MESSING, EISEN], 1800, 1024, saat=36)
dazu("SchriftDeutsch", lambda: kt.schriftzug("KARUSSELL", 7), "Karusselldach", BUNT, 4500, 2048, saat=37, faser=0)
dazu("SchriftFranz", lambda: kt.schriftzug("CARROUSEL", 3), "Karusselldach", BUNT, 4500, 2048, saat=38, faser=0)
dazu("Schwanengondel", kt.gondel, "Karussellmitte", GONDEL, 6000, 2048, saat=39)


# ---------- Platz vor dem Karussell ----------
STEINE = [stoff((0.085, 0.082, 0.08), 0.5, 0, 0, tuch=1), stoff((0.12, 0.108, 0.092), 0.55, 0, 0, tuch=1), stoff((0.06, 0.06, 0.065), 0.45, 0, 0, tuch=1),
          stoff((0.04, 0.027, 0.017), 0.3, 0, 0, tuch=1), stoff((0.006, 0.0065, 0.007), 0.025, 0, 0, tuch=1), stoff((0.03, 0.04, 0.014), 0.8, 0, 0, tuch=1)]  # fmt: skip
GUMMI = [stoff((0.018, 0.018, 0.019), 0.6, 0, 0, tuch=1), stoff((0.3, 0.19, 0.02), 0.5, 0, 0.5), stoff((0.012, 0.012, 0.013), 0.4, 0, 0, tuch=1), EISEN]
BLATT = [stoff(c, 0.38, 0, 0, tuch=1) for c in ((0.16, 0.05, 0.014), (0.2, 0.1, 0.025), (0.085, 0.04, 0.017), (0.12, 0.028, 0.012))]
SCHEIN = [stoff(c, 0.8, 0, 0, tuch=1) for c in ((0.42, 0.33, 0.2), (0.38, 0.16, 0.12), (0.2, 0.28, 0.25), (0.06, 0.03, 0.025))]
dazu("PflasterA", lambda: pt.pflaster(0), "Platzboden", STEINE, 2200, 2048, saat=41, massstab=1.5)
dazu("PflasterB", lambda: pt.pflaster(1), "Platzboden", STEINE, 2200, 2048, saat=42, massstab=1.5)
dazu("Matschspur", pt.matschspur, "Platzboden", STEINE, 2400, 2048, saat=43)
dazu("Kiesfeld", pt.kiesfeld, "Platzboden", STEINE, 1800, 2048, saat=44)
dazu("Laubhaufen", pt.laub, "Platzsachen", BLATT, 3000, 1024, saat=45, massstab=0.6)
dazu("Kabelbruecke", pt.kabelbruecke, "Platzsachen", GUMMI, 2200, 1024, saat=46)
dazu("Fahrscheine", pt.karten, "Platzsachen", SCHEIN, 1500, 1024, saat=47, massstab=0.5)
dazu("Luftballon", pt.ballon, "Platzsachen", [stoff((0.3, 0.008, 0.01), 0.16, 0, 0, tuch=0), stoff((0.3, 0.27, 0.2), 0.9, 0, 0, tuch=1)], 1600, 1024, saat=48)
dazu("Lichtmast", pt.laterne, "Platzsachen", [stoff((0.03, 0.045, 0.038), 0.45, 0.3, 0.55, rost=1), stoff((0.06, 0.08, 0.07), 0.45, 0.3, 0.6, rost=1), stoff((0.4, 0.36, 0.28), 0.4, 0, 0.5, rost=1)], 2000, 1024, saat=49, massstab=1.6)
PAPPE = [stoff(c, 0.6, 0, 0.5) for c in ((0.3, 0.24, 0.16), (0.14, 0.025, 0.02), (0.035, 0.06, 0.09), (0.4, 0.3, 0.2), (0.015, 0.012, 0.01), (0.25, 0.16, 0.05))] + [stoff((0.13, 0.085, 0.05), 0.75, 0, 0, roh=1)]
for i_, n_ in enumerate(("PappMann", "PappFrau", "PappKind")):
    dazu(n_, lambda i=i_: pt.pappfigur(i), "Platzsachen", PAPPE, 900, 1024, saat=51 + i_, faser=2, alter=0.02)
