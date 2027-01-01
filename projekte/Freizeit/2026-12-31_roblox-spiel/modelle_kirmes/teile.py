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
dazu("PflasterA", lambda: pt.pflaster(0), "Platzboden", STEINE, 1400, 2048, saat=41, massstab=1.5)
dazu("PflasterB", lambda: pt.pflaster(1), "Platzboden", STEINE, 1400, 2048, saat=42, massstab=1.5)
dazu("Matschspur", pt.matschspur, "Platzboden", STEINE, 1800, 2048, saat=43)
dazu("Kiesfeld", pt.kiesfeld, "Platzboden", STEINE, 900, 2048, saat=44)
dazu("Laubhaufen", pt.laub, "Platzsachen", BLATT, 1200, 1024, saat=45, massstab=0.6)
dazu("Kabelbruecke", pt.kabelbruecke, "Platzsachen", GUMMI, 2200, 1024, saat=46)
dazu("Fahrscheine", pt.karten, "Platzsachen", SCHEIN, 700, 1024, saat=47, massstab=0.5)
dazu("Luftballon", pt.ballon, "Platzsachen", [stoff((0.3, 0.008, 0.01), 0.16, 0, 0, tuch=0), stoff((0.3, 0.27, 0.2), 0.9, 0, 0, tuch=1)], 1600, 1024, saat=48)
dazu("Lichtmast", pt.laterne, "Platzsachen", [stoff((0.03, 0.045, 0.038), 0.45, 0.3, 0.55, rost=1), stoff((0.06, 0.08, 0.07), 0.45, 0.3, 0.6, rost=1), stoff((0.4, 0.36, 0.28), 0.4, 0, 0.5, rost=1)], 1400, 1024, saat=49, massstab=1.6)
PAPPE = [stoff(c, 0.6, 0, 0.5) for c in ((0.3, 0.24, 0.16), (0.14, 0.025, 0.02), (0.035, 0.06, 0.09), (0.4, 0.3, 0.2), (0.015, 0.012, 0.01), (0.25, 0.16, 0.05))] + [stoff((0.13, 0.085, 0.05), 0.75, 0, 0, roh=1)]
for i_, n_ in enumerate(("PappMann", "PappFrau", "PappKind")):
    dazu(n_, lambda i=i_: pt.pappfigur(i), "Platzsachen", PAPPE, 900, 1024, saat=51 + i_, faser=2, alter=0.02)


# ---------- Bausatz und Hingucker der anderen Bereiche (Farben in der Reihenfolge von bauten.py) ----------
import bauten as bt  # noqa: E402

BAU = [
    stoff((0.17, 0.018, 0.015), 0.42, 0, 0.56), stoff((0.42, 0.34, 0.22), 0.46, 0, 0.56), stoff((0.03, 0.065, 0.12), 0.44, 0, 0.56), stoff((0.38, 0.23, 0.07), 0.38, 0.5, 0.55),
    stoff((0.12, 0.078, 0.048), 0.78, 0, 0.3, roh=1), stoff((0.008, 0.006, 0.005), 0.85, 0, 0, tuch=1), stoff((0.075, 0.072, 0.07), 0.5, 0.7, 0.62, rost=1), stoff((0.05, 0.09, 0.062), 0.48, 0, 0.58),
    stoff((0.46, 0.38, 0.25), 0.42, 0, 0.52), stoff((0.16, 0.02, 0.016), 0.88, 0, 0, tuch=1), stoff((0.34, 0.285, 0.19), 0.88, 0, 0, tuch=1), stoff((0.02, 0.025, 0.03), 0.07, 0.6, 0.25, rost=1),
    MESSING, stoff((0.42, 0.28, 0.18), 0.5, 0, 0.4), stoff((0.3, 0.3, 0.3), 0.2, 0.9, 0.5, rost=1), stoff((0.02, 0.018, 0.018), 0.55, 0, 0.3),
    stoff((0.014, 0.014, 0.015), 0.65, 0, 0, tuch=1), stoff((0.3, 0.26, 0.17), 0.12, 0, 0), stoff((0.42, 0.11, 0.08), 0.42, 0, 0.5),
]  # fmt: skip
for i_, n_ in enumerate(("WandRot", "WandBlau", "WandSchwarz")):
    dazu(n_, lambda i=i_: bt.wand(i), "Bausatz", BAU, 300, 1024, saat=61 + i_, massstab=1.6, faser=2)
dazu("Traufe", bt.traufe, "Bausatz", BAU, 480, 1024, saat=64, faser=0)
dazu("Torbogen", bt.bogen, "Bausatz", BAU, 1500, 2048, saat=65, massstab=1.4, faser=2)
dazu("Dachbinder", bt.binder, "Bausatz", BAU, 420, 512, saat=66, massstab=1.6)
dazu("Garderobenschrank", lambda: bt.schrank(0), "Bausatz", BAU, 900, 1024, saat=67, faser=2)
dazu("Umkleide", lambda: bt.schrank(1), "Bausatz", BAU, 900, 1024, saat=68, faser=2)
dazu("Garderobe", bt.garderobe, "Bausatz", BAU, 1100, 1024, saat=69)
dazu("Bauzaun", bt.zaun, "Bausatz", BAU, 400, 2048, saat=70, massstab=1.8, faser=2)
dazu("Mantelpuppe", bt.mantelpuppe, "Puppen", [BAU[i] if i != bt.SCHWARZ else stoff((0.022, 0.02, 0.024), 0.9, 0, 0, tuch=1) for i in range(19)], 1700, 2048, saat=71)
dazu("Sitzpuppe", bt.sitzpuppe, "Puppen", [BAU[i] if i not in (bt.SCHWARZ, bt.BLAU) else stoff(((0.03, 0.035, 0.05), (0.022, 0.02, 0.022))[i == bt.SCHWARZ], 0.88, 0, 0, tuch=1) for i in range(19)], 1700, 1024, saat=72)
dazu("Maultor", bt.maultor, "Haupttor", BAU, 9500, 2048, saat=73, massstab=2.6, faser=2)
dazu("Torblatt", bt.torblatt, "Haupttor", BAU, 2200, 1024, saat=74, massstab=1.5)
dazu("Kassenbau", bt.kassenbau, "Kasse", BAU, 6500, 2048, saat=75, massstab=1.6, faser=2)
dazu("Taschenlampe", bt.taschenlampe, "Kasse", BAU, 350, 512, saat=76, massstab=0.5)
dazu("Radsegment", bt.radsegment, "Riesenrad", BAU, 750, 1024, saat=77, massstab=2)
dazu("Radnabe", bt.radnabe, "Riesenrad", BAU, 1100, 512, saat=78, massstab=1.6)
dazu("Radbock", bt.radbock, "Riesenrad", BAU, 1600, 1024, saat=79, massstab=2)
dazu("Gondel", bt.gondel, "Riesenrad", BAU, 800, 1024, saat=80, faser=2)
dazu("Schaltpult", bt.schaltpult, "Riesenrad", BAU, 1900, 1024, saat=81, faser=2)
# Schilder: Lack weniger abgeplatzt und helle Buchstaben, damit man sie im Dunkeln lesen kann
TAFELFARBE = [stoff((0.13, 0.014, 0.012), 0.45, 0, 0.36) if i == bt.ROT else stoff((0.62, 0.52, 0.34), 0.5, 0, 0.2) if i == bt.CREME else BAU[i] for i in range(19)]
TAFELN = {
    "Kasse": ("KASSE", "CAISSE"), "Rad": ("RIESENRAD", "GRANDE ROUE"), "Geister": ("GEISTERBAHN", "TRAIN|FANTÔME"), "Spiegel": ("SPIEGEL-|KABINETT", "PALAIS|DES GLACES"),
    "Scooter": ("AUTOSCOOTER", "AUTO-|TAMPONNEUSES"), "Schiess": ("SCHIESSBUDE", "STAND DE TIR"), "Los": ("LOSBUDE", "LOTERIE"), "Zucker": ("ZUCKERWATTE", "BARBE À PAPA"),
    "Zelt": ("ZIRKUSZELT", "CHAPITEAU"), "Wagen": ("WAGENBURG", "CAMPEMENT"), "Tor": ("HASANS KIRMES", "LA FÊTE FORAINE|DE HASAN"),
}  # fmt: skip
for i_, (n_, t_) in enumerate(TAFELN.items()):
    for j_, sp_ in enumerate(("Deutsch", "Franz")):
        dazu(f"Tafel{n_}{sp_}", lambda t=t_[j_]: bt.tafel(t), "Tafeln", TAFELFARBE, 300, 1024, saat=90 + 2 * i_ + j_, faser=0)

import hallen as hl  # noqa: E402

GRAS = [stoff((0.035, 0.05, 0.02), 0.8, 0, 0, tuch=1) if i == bt.GRUEN else stoff((0.12, 0.09, 0.04), 0.85, 0, 0, tuch=1) if i == bt.HOLZ else BAU[i] for i in range(19)]
dazu("Schlund", hl.schlund, "Geisterbahn", BAU, 9000, 2048, saat=121, massstab=2)
dazu("Geisterwagen", hl.geisterwagen, "Geisterbahn", BAU, 3200, 1024, saat=122)
dazu("Gleis", hl.gleis, "Geisterbahn", BAU, 420, 1024, saat=123)
dazu("Weichenhebel", hl.weichenhebel, "Geisterbahn", BAU, 900, 512, saat=124)
dazu("SpiegelHeil", lambda: hl.spiegel(0), "Spiegelkabinett", BAU, 850, 1024, saat=125)
dazu("SpiegelRiss", lambda: hl.spiegel(1), "Spiegelkabinett", BAU, 850, 1024, saat=126)
dazu("Spiegelfront", hl.spiegelfront, "Spiegelkabinett", BAU, 6000, 2048, saat=127, massstab=1.5)
dazu("Scooterwagen", hl.scooter, "Autoscooter", BAU, 3000, 2048, saat=128)
dazu("ScooterBlau", hl.scooter, "Autoscooter", [BAU[bt.BLAU] if i == bt.ROT else BAU[i] for i in range(19)], 3000, 1024, saat=129)
dazu("Stromnetz", hl.stromnetz, "Autoscooter", BAU, 700, 512, saat=130)
dazu("Bude", hl.bude, "Budengasse", BAU, 2100, 2048, saat=131, massstab=1.6, faser=2)
dazu("Zielreihe", hl.zielreihe, "Budengasse", BAU, 1000, 1024, saat=132)
dazu("Zuckermaschine", hl.zuckermaschine, "Budengasse", BAU, 2800, 1024, saat=133)
dazu("Gluecksrad", hl.gluecksrad, "Budengasse", BAU, 1500, 1024, saat=134)
dazu("Teddys", hl.teddys, "Budengasse", BAU, 1800, 1024, saat=135)
dazu("Zeltdach", hl.zeltdach, "Zirkuszelt", BAU, 4500, 2048, saat=136, massstab=3)
dazu("Zeltbahn", hl.zeltbahn, "Zirkuszelt", BAU, 450, 2048, saat=137, massstab=2)
dazu("Manegenring", hl.manegenring, "Zirkuszelt", BAU, 900, 1024, saat=138)
dazu("Rang", hl.rang, "Zirkuszelt", BAU, 900, 1024, saat=139, faser=2)
dazu("Strahler", hl.strahler, "Zirkuszelt", BAU, 1800, 1024, saat=140)
dazu("Wohnwagen", hl.wohnwagen, "Wagenburg", BAU, 9500, 2048, saat=141, massstab=2, faser=2)
dazu("Packwagen", hl.packwagen, "Wagenburg", BAU, 3800, 1024, saat=142, massstab=1.6, faser=2)
dazu("Feuerstelle", hl.feuerstelle, "Wagenburg", BAU, 1600, 512, saat=143)
dazu("Kistenstapel", hl.kistenstapel, "Wagenburg", BAU, 900, 1024, saat=144, faser=2)
dazu("Grasbueschel", hl.gras, "Wagenburg", GRAS, 260, 512, saat=145)
dazu("Maskenleine", hl.maskenleine, "Wagenburg", BAU, 2000, 1024, saat=146)

# Sparsame Ausgaben für Stellen, die man nur von weitem oder in großer Zahl sieht
for n_ in ("MaskeLacht", "MaskeWeint", "MaskeSchreit", "MaskeTeufel", "MaskeGreis"):
    TEILE[n_ + "Fern"] = dict(TEILE[n_], datei="Puppen", dreiecke=600, px=512)
for n_ in ("Mann", "Frau", "Kind"):
    TEILE["Gast" + n_] = dict(TEILE["Papp" + n_], datei="Puppen", dreiecke=300, px=512)
