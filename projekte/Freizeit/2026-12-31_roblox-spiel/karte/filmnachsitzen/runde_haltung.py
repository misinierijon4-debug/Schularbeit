"""Roans Haltungen in den Rundenfilmen. Eine Funktion für Vorschau und Spiel.

Aufruf mit Blender (figur.blend): schreibt src/client/FilmNachsitzen/HaltungRunde.luau
aus film_*.jsonl und spieler<1..4>/film_Kunst.jsonl (siehe README): In der Kunststunde malt er
je nach Gruppengröße an anderen Stellen.
"""
import json, math, os, sys
import numpy as np
import bpy
from mathutils import Matrix

sys.path.insert(0, os.path.abspath("build"))
import posen as P

pi = math.pi


def w(t, a, b):
    k = min(1, max(0, (t - a) / (b - a)))
    return k * k * (3 - 2 * k)


def mix(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


def wurzel(r):
    """Lage der Figur in Blender-Achsen (x, -z, y)."""
    x, y, z, rot, *haengt = r
    d = Matrix.Rotation(rot, 4, "Z") @ (Matrix.Rotation(pi, 4, "Y") if haengt and haengt[0] else Matrix())
    return Matrix.Translation((x, -z, y)) @ d @ Matrix.Diagonal((2.14, 2.14, 2.14, 1))


LOCKER = {"Zeige": (22, 52, 35), "Mittel": (22, 52, 35), "Ring": (22, 52, 35), "Klein": (22, 52, 35)}
ZEIGEN = {"Zeige": (0, 0, 0), "Mittel": (26, 39, 29), "Ring": (46, 45, 30), "Klein": (54, 55, 30)}


def arm(h, s, hand, pol, D, B, finger, daumen=(12, 25, 10)):
    X = P.M.SEITE[s]
    h.glied("Oberarm." + X, "Unterarm." + X, "Hand." + X, hand, pol)
    h.hand(s, D, B)
    h.finger(s, finger, daumen=daumen)


def fingerspitze(h, s):
    n = "Zeige3." + P.M.SEITE[s]
    return (h.p[n] @ np.linalg.inv(h.ruhe[n]) @ np.r_[P.M.GEL[s, "Zeige"][-1], 1])[:3]


def haltung(rig, film, z):
    """z: ein Bild aus film_<Name>.jsonl. Gibt die fertige Haltung zurück (noch nicht gesetzt)."""
    t, nr = z["t"], z["nr"]
    h = P.Haltung(rig)
    atem = math.sin(t * 1.9)
    haengt = len(z["roan"]) > 4 and z["roan"][4] == 1
    kopf = P.RY(-6) @ P.RX(2)
    if film == "Kunst" and nr == 1:
        sp = z["spitze"]
        kopf = P.RZ(-10 + 6 * math.sin(t * 0.8)) @ P.RY(5 * math.sin(t * 1.1)) @ P.RX(4 * math.sin(t * 2.3))
        # Kurz bevor das Licht ausgeht, dreht er den Kopf ein Stück zu uns
        kopf = P.RZ(-62 * w(t, 5.72, 5.9)) @ kopf
    elif film == "Kunst":
        ruck = w(t, 7.28, 7.38)
        kopf = P.RY(-6 + 24 * ruck) @ P.RX(4 - 12 * w(t, 6.6, 7.5))
    elif haengt:
        ruck = w(t, 6.86, 6.95) if nr == 3 else 0
        weg = 1 - ruck if nr == 3 else 1
        kopf = P.RZ(-118 * weg) @ P.RY(10 + 9 * math.sin(t * 31) * math.exp(-max(0, t - 6.95) * 9) * ruck) @ P.RX(-14)
    elif film == "Gut" and nr == 1:
        kopf = P.RZ(9 * (1 - w(t, 2.5, 3.1))) @ P.RY(-5 + 11 * w(t, 2.5, 3.0)) @ P.RX(9 * (1 - w(t, 0.9, 1.9)) - 9 * w(t, 2.5, 3.1))
    elif film == "Gut" and nr == 3:
        nick = math.sin(pi * w(t, 16.9, 17.5)) + math.sin(pi * w(t, 17.5, 18.1))
        kopf = P.RY(-6 + 3 * math.sin(t * 1.3)) @ P.RX(2 + 9 * nick)
    h.rumpf((0, 0, 0.004 * atem), brust=P.RX(0.8 * atem), kopf=kopf)
    for s in (-1, 1):
        X = P.M.SEITE[s]
        fuss = (s * 1.08, -0.07, 0.87) if haengt else (s * 0.19, 0.03, 0.15)
        h.glied("Oberschenkel." + X, "Unterschenkel." + X, "Fuss." + X, fuss, (s, -0.75, 0))
        if haengt:
            arm(h, s, (s * 1.18, -0.18, 2.32 + s * 0.22), (s, 0.15, 1), (s * 0.55, 0.1, -0.84), (0, -1, 0.05),
                {k: (22, 52, 35) for k in LOCKER})
        else:
            arm(h, s, (s * 0.42, -0.25, 1.63 + 0.008 * atem), (s, 0.15, -1), (0.03, -0.17, -1), (0, -1, 0.05),
                {k: (15, 22, 12) for k in LOCKER})
    if z["spitze"]:
        x, y, d = z["spitze"]
        # Ziel der Fingerspitze in Maßen der Figur
        ziel = np.array(wurzel(z["roan"]).inverted() @ Matrix.Translation((x, -d, y)).translation)
        wischt = film == "Gut" and t < 6.1
        s = 1 if film == "Kunst" else -1
        D = np.array((s * 0.36, -0.92, 0.43)) if not wischt else np.array((-0.25, -0.55, 0.8))
        hand = h.kopfpunkt("Oberarm." + P.M.SEITE[s]) + np.array((s * 0.3, -0.6, 0.3))
        for _ in range(5):
            arm(h, s, hand, (s, 0.15, -1), D, (0, -1, 0.1) if not wischt else (0.3, 1, 0.1),
                ZEIGEN if not wischt else {k: (4, 8, 5) for k in LOCKER})
            hand = h.p["Hand." + P.M.SEITE[s]][:3, 3] + ziel - fingerspitze(h, s)
    if film == "Gut" and nr == 3 and z["gabe"] > 0:
        g = z["gabe"]
        offen = {k: tuple(mix((15, 22, 12), (-5, -7, -3), g)) for k in LOCKER}
        arm(h, -1, mix((-0.42, -0.25, 1.63), (-0.17, -1.02, 2.36), g), (-1, 0.15, -1), mix((0.03, -0.17, -1), (0.08, -1, -0.05), g),
            mix((0, -1, 0.05), (0, 0, -1), g) + np.array((-0.02, 0, 0)), offen)
    for b in rig.data.bones:
        if b.name not in h.p:
            h.rechne(b.name)
    return h


FILME = ("Kunst", "Kreidewelt", "Sport", "Gut", "Schlecht")


def export():
    rig = bpy.data.objects["Roan"]
    knochen = [b.name for b in rig.data.bones]
    with open("src/client/FilmNachsitzen/HaltungRunde.luau", "w") as f:
        f.write("-- Von karte/filmnachsitzen/runde_haltung.py berechnet, nicht von Hand ändern.\n")
        f.write("-- Je Film und Einstellung: Zeit, Quaternion w/x/y/z im Koordinatensystem des Modells.\nreturn {\n")
        for name in ("Kunst1", "Kunst2", "Kunst3", "Kunst4") + FILME[1:]:
            film = name.rstrip("1234")
            datei = "spieler%s/film_Kunst.jsonl" % name[-1] if film == "Kunst" else "film_%s.jsonl" % film
            bilder = [json.loads(l) for l in open(datei)]
            f.write("\t%s = {\n" % name)
            for nr in sorted({z["nr"] for z in bilder if z["roan"]}):
                zeiten, spur = [], {b: [] for b in knochen}
                for z in bilder:
                    if z["nr"] != nr or not z["roan"]:
                        continue
                    h = haltung(rig, film, z)
                    zeiten.append(z["t"])
                    roh = {b: h.p[b] @ np.linalg.inv(h.ruhe[b]) for b in knochen}
                    for b in knochen:
                        e = h.eltern[b]
                        a = roh[b][:3, :3] if not e else roh[e][:3, :3].T @ roh[b][:3, :3]
                        q = np.array(Matrix(a.tolist()).to_quaternion())
                        if spur[b] and spur[b][-1] @ q < 0:
                            q = -q
                        spur[b].append(q)

                def duenn(q, i, j):  # nur behalten, was mehr als etwa 0,4 Grad ausmacht
                    if j <= i + 1:
                        return [i]
                    a = np.linspace(q[i], q[j], j - i + 1)
                    a /= np.linalg.norm(a, axis=1)[:, None]
                    fehler = np.linalg.norm(q[i : j + 1] - a, axis=1)
                    k = i + int(np.argmax(fehler))
                    if fehler.max() < 0.0035 or k in (i, j):
                        return [i]
                    return duenn(q, i, k) + duenn(q, k, j)

                f.write("\t\t[%d] = {\n" % nr)
                for b in knochen:
                    q = np.array(spur[b])
                    if np.abs(q[:, 1:]).max() < 1e-4:
                        continue
                    n = len(q) - 1
                    halten = duenn(q, 0, n) + [n]
                    f.write('\t\t\t["%s"] = {\n' % b)
                    for i in halten:
                        f.write("\t\t\t\t{ " + ", ".join("%.4g" % (v + 0.0) for v in (zeiten[i], *np.round(q[i], 4))) + " },\n")
                    f.write("\t\t\t},\n")
                f.write("\t\t},\n")
            f.write("\t},\n")
        f.write("}\n")


def pruefwerte():
    """Ruheskelett und einige Sollorte aus Blender für tests/schulfilm.luau (Roblox-Achsen)."""
    rig = bpy.data.objects["Roan"]
    um = lambda p: [round(float(v), 4) for v in (p[0], p[2], -p[1])]
    h = P.Haltung(rig)
    knochen = [[b.name, h.eltern[b.name] or "", *um(h.ruhe[b.name][:3, 3] * 2.14)] for b in rig.data.bones]
    soll = []
    for film, i in (("Kunst", 60), ("Kunst", 130), ("Kunst", 180), ("Sport", 120), ("Sport", 172), ("Gut", 60), ("Gut", 400)):
        z = [json.loads(l) for l in open("film_%s.jsonl" % film)][i]
        h = haltung(rig, film, z)
        welt = np.array(wurzel(z["roan"]))
        kopf = h.p["Kopf"] @ np.linalg.inv(h.ruhe["Kopf"])
        punkte = [(welt @ kopf @ np.r_[P.M.kopfwelt((x, y, 0.009)), 1])[:3] for x, y in ((0, 0.34), (0.164, 0.3))]
        finger = (welt @ np.r_[h.p["Zeige3.R"][:3, 3], 1])[:3]
        soll.append([film, i, *map(um, (*punkte, finger))])
    json.dump({"knochen": knochen, "soll": soll}, open("tests/filmnachsitzen/figur.json", "w"))


if __name__ == "__main__":
    export()
    pruefwerte()
