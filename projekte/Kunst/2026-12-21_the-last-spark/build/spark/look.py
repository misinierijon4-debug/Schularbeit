"""look.py - Lichtregie. Zwei Weltzustaende (Schlaf: kaltes Petrol, einzige Waermequelle ist die Kugel / Erwacht: Sonnenaufgang + Herzlicht);
die Uebergaenge haengen an der Energiefront und an der Oeffnung der Brustiris, nicht an einer globalen Farbblende."""
import math
import numpy as np
from . import bl, mats
from .kit import *

SUN_AZ, SUN_EL = math.radians(12), math.radians(6.2)                    # Sonne steht vor dem Titanen (-Y), leicht rechts
SUN_DIR = np.array([math.sin(SUN_AZ) * math.cos(SUN_EL), -math.cos(SUN_AZ) * math.cos(SUN_EL), math.sin(SUN_EL)])      # Richtung ZUR Sonne
BASE = dict(sun=40.0, sunv=130.0, sky=7.0, skyc=(.50, .76, 1.0), sunc=(.60, .82, 1.0), neck=105000, neckc=(.50, .78, 1.0), neck2=48000, neck2c=(.42, .74, .92), fill=7500, fillc=(.22, .52, .62), deep=8000, deepc=(.10, .42, .46),
            wd=.6, wdc=(.25, .42, .55), heart=0.0, heartv=0.0, fog=.0125, fogc=(.93, .97, 1.0), exp=.30, orb=95.0, amber=.42, tint=((.90, 1.0, 1.06), (1.03, 1.0, .97)))
AWAKE = dict(sun=16.0, sunv=5.5, sky=9.0, skyc=(1.0, .80, .58), sunc=(1.0, .57, .25), neck=80000, neckc=(.56, .78, 1.0), neck2=30000, neck2c=(1.0, .80, .60), fill=9000, fillc=(.22, .46, .72), deep=1500, deepc=(.95, .46, .20),
             wd=.6, wdc=(.55, .50, .48), heart=1500.0, heartv=60.0, fog=.007, fogc=(.94, .97, 1.0), exp=.10, orb=60.0, amber=.20, tint=((.90, 1.0, 1.10), (1.03, 1.0, .97)))
SHOT = {"s1": dict(exp=.55, fog=.004, orb=60.0), "s2": dict(exp=.35, fog=.0095), "s3": dict(), "s4": dict(exp=.35, neck=76000, neck2=36000), "s5": dict(), "s6": dict()}


def mixv(a, b, k): return tuple(np.asarray(a) * (1 - k) + np.asarray(b) * k) if hasattr(a, "__len__") and not isinstance(a[0], tuple) else (tuple(mixv(x, y, k) for x, y in zip(a, b)) if hasattr(a, "__len__") else a * (1 - k) + b * k)


def state(sh, j):
    """Lichtzustand fuer Spurindex j."""
    T_ = float(sh.awake[j]) if hasattr(sh, "awake") else (sh.t[j] - 2.48 if sh.name == "s4" else -9.0)
    k = lambda a, b: float(np.clip((T_ - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((T_ - a) / (b - a), 0, 1)))
    d = {q: v for q, v in BASE.items()}; d.update(SHOT.get(sh.name, {}))
    kh, ks, kr = k(.0, 1.6), k(1.7, 3.0), k(1.2, 4.6)                 # Herz, Sonne (Iris), Raum
    for q in ("sun", "sunv", "sunc", "sky", "skyc"): d[q] = mixv(d[q], AWAKE[q], ks)
    for q in ("neck", "neckc", "neck2", "neck2c", "fill", "fillc", "deep", "deepc", "wd", "wdc", "fog", "fogc", "exp", "amber", "tint"): d[q] = mixv(d[q], AWAKE[q], kr)
    for q in ("heart", "heartv"): d[q] = AWAKE[q] * kh * (1 + .10 * math.sin(T_ * 5.0))
    if sh.name == "s6": q = k(8.0, 9.6); d["heart"] *= 1 + 9 * q; d["heartv"] *= 1 + 22 * q
    if sh.name == "s6": d["exp"] -= .40 * (1 - float(np.clip((sh.t[j] - .6) / 2.2, 0, 1)))
    d["flare"] = 9000 * k(8.0, 9.6) if sh.name == "s6" else 0.0
    d["orbv"] = 1 - .72 * k(-.05, .5); d["exp"] -= .35 * k(-.02, .4) * (sh.name == "s4"); d["orb"] = mixv(d["orb"], AWAKE["orb"], kr)
    if sh.name == "s5": d["orb"] *= 1 - .75 * k(1.5, 3.0)            # Kugel tritt hinter die Sonne zurueck
    if sh.name == "s3": q = float(np.clip((j - 40) / 80, 0, 1)); d["exp"] += .40 * (1 - q * q * (3 - 2 * q))                 # Blende: Auftakt der langen Einstellung etwas offener
    d["shaft"] = .65 * (1 - k(1.5, 2.3)) if sh.name == "s5" else 0.0  # Lichtkeil aus dem Riss gedaempft, bis die Iris aufgeht
    return d


def apply(S, sh, j):
    d = state(sh, j); S.st = d
    S.lo.data.energy = d["orb"] * float(sh.orbl[j]) * (d["orbv"] if S.volmode else 1)
    for n in ("sun", "neck", "neck2", "fill", "deep"): l = getattr(S, n).data; l.energy = d[n]; l.color = d[n + "c"]
    S.sun.data.energy = d["sunv" if S.volmode else "sun"]; mats.set_global("sky", d["sky"]); mats.SKY[-1].node_tree.nodes["Emission"].inputs[0].default_value = (*d["skyc"], 1)
    S.heart.data.energy = d["heartv" if S.volmode else "heart"]; b = S.s.world.node_tree.nodes["Background"]; b.inputs[0].default_value = (*d["wdc"], 1); b.inputs[1].default_value = d["wd"] if not S.volmode else 0.0
    if S.volmode: f = S.fogn; f.inputs["Density"].default_value = d["fog"]; f.inputs["Color"].default_value = (*d["fogc"], 1)
    return d
