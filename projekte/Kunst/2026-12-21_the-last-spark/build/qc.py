"""qc.py - messbare Pruefungen an Animation und Physik (ohne Rendern). python qc.py -> Tabelle + qc.json"""
import sys, os, json, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2
from spark import shots, sim, robot
from spark.kit import *
from spark.layout import *
from scipy.spatial import cKDTree
SH = {n: getattr(shots, n)() for n, _ in shots.SHOTS}; res = {}; bad = []
def rep(k, v, lim, unit="", more=""): ok = v <= lim; res[k] = dict(wert=round(float(v), 5), grenze=lim, einheit=unit, ok=bool(ok), info=more); bad.append(k) if not ok else None; print(("ok   " if ok else "FEHL ") + f"{k:52s} {v:9.4f} <= {lim:<7} {unit} {more}")
W = {n: [robot.solve(p) for p in s.robot] for n, s in SH.items()}
# 1 Fussrutschen: Sohle flach am Boden in zwei aufeinanderfolgenden Bildern -> Knoechel darf sich nicht verschieben
for n in SH:
    m = 0; wo = ""; pen = 0
    for sd in "LR":
        for i in range(SH[n].m - 1):
            A, B = W[n][i]["foot" + sd], W[n][i + 1]["foot" + sd]; fl = lambda M: abs(M[2, 3] - FLOOR - robot.ANK) < .0015 and M[2, 2] > .9995
            if fl(A) and fl(B): d = np.linalg.norm(A[:2, 3] - B[:2, 3]); (m, wo) = (d, f"{sd} Bild {i - 1}") if d > m else (m, wo)
            pen = max(pen, FLOOR + robot.ANK - A[2, 3]) if n != "s3" or SH[n].t[i] + shots.S3T0 < 9.9 else pen
    rep(f"{n} Fussrutschen je Bild", m, .004, "u", wo); rep(f"{n} Fuss unter Boden", pen, .004, "u")
# 2 IK erreicht: gewuenschte gegen geloeste Fuss-/Handlage
for n in SH:
    for part in ("hand", "foot"):
        m = 0; wo = ""
        for i, p in enumerate(SH[n].robot):
            for sd in "LR":
                q = p.get(part + sd)
                if q is None: continue
                d = np.linalg.norm(W[n][i][part + sd][:3, 3] - q[:3, 3]); (m, wo) = (d, f"{sd} Bild {i - 1}") if d > m else (m, wo)
        rep(f"{n} IK-Restabstand {part}", m, .06 if part == "hand" else .02, "u", wo)
# 2b Kolben: Zylinder (.067), Zwischenstufe (.066, nur Arm) und Stange (.071) muessen sich immer ueberdecken
for n in SH:
    for k, nm, mx in (("ap", "Armkolben", .067 + .066 + .071), ("lp", "Beinkolben", .0665 + .071)):
        d = np.array([[np.linalg.norm(w[k + "B" + sd][:3, 3] - w[k + "R" + sd][:3, 3]) for sd in "LR"] for w in W[n]]); j = int(np.argmax(d.max(1))); e = d.max()
        if k == "ap": z = max(0, e - .128); ueb = min(.067 - (.005 + z), .066 + z - (e - .071))
        else: ueb = mx - e
        rep(f"{n} {nm}: fehlende Ueberdeckung", max(0.0, .001 - ueb), 0.0, "u", f"Laenge {e:.3f}, Ueberdeckung {ueb:.3f}, Bild {j - 1}")
# 3 Kugel gegen Roboter: Eindringtiefe
P = robot.build(); V = {}
for k, g in P.items(): v = g.verts(); V[k] = v[np.random.RandomState(0).permutation(len(v))[:900]]
for n in SH:
    m = 0; wo = ""
    for i in range(1, SH[n].m - 1):
        for k, M in W[n][i].items():
            if k.startswith(("stem", "petal", "pistil", "moss")): continue
            v = V[robot.mesh_of(k)]; d = ORB_R - np.linalg.norm(v @ M[:3, :3].T + M[:3, 3] - SH[n].orb[i], axis=1).min(); (m, wo) = (d, f"{k} Bild {i - 1}") if d > m else (m, wo)
    rep(f"{n} Kugel in Figur", m, .012, "u", wo)
# 4 Kugel haengt nie in der Luft: Abstand Hand-Kugeloberflaeche in den Haltephasen
def palm(n, a, b, sds="LR"):
    m = 0
    for i in range(a + 1, b + 1): m = max(m, min(np.linalg.norm(V[robot.mesh_of(k)] @ W[n][i][k][:3, :3].T + W[n][i][k][:3, 3] - SH[n].orb[i], axis=1).min() for k in W[n][i] if k[-1] in sds and k[:2] in ("ha", "f1", "f2", "th") and not k.startswith("thigh")) - ORB_R)
    return m
rep("s2 Haltespalt (Bild 24-50)", palm("s2", 24, 50), .012, "u"); rep("s3 Haltespalt nach Fang (238-256)", palm("s3", 238, 256, "R"), .015, "u"); rep("s4 Haltespalt (0-45)", palm("s4", 0, 45), .012, "u")
# 5 Kugel auf der Schiene: Abstand Kugelmitte-Rohrachse = R + r
r = sim.chain_reaction(12.0); x = r["x"]; on = r["t"] < r["free_t"]; rep("Schienenkontakt (Hoehenfehler)", np.abs(r["z"][on] - orb_z(x[on])).max(), 1e-6, "u")
rep("Rollen ohne Gleiten (Bogenlaenge gegen Rollwinkel)", abs(np.sum(np.hypot(np.diff(x[on]), np.diff(r["z"][on]))) - r["roll"][on][-1] * math.sqrt(ORB_R ** 2 - GAUGE ** 2 * (ORB_R / (ORB_R + RR)) ** 2)) , .02, "u")
E0 = .7 * r["v"][0] ** 2 + G * r["z"][0]; E = .7 * r["v"][on] ** 2 + G * r["z"][on]; rep("Energie der Kugel waechst nie", max(0, np.diff(E).max()), 2e-2, "u^2/s^2", f"Verlust gesamt {100 * (E[0] - E[-1]) / (E[0] - G * r['z'][on].min()):.0f} %")
# 6 Zahneingriff: Durchdringung der Zahnprofile im Eingriff
def mesh_pen(a, b, na, nb):
    m = 0
    Pa, Pb = gear_outline(GEAR[na]["r"], GEAR[na]["N"])[0], gear_outline(GEAR[nb]["r"], GEAR[nb]["N"])[0]; ca, cb = (np.array(GEAR[k]["c"])[[0, 2]] for k in (na, nb))
    for i in range(0, len(a), 6):
        rot = lambda P, t: np.stack([P[:, 0] * math.cos(t) - P[:, 1] * math.sin(t), P[:, 0] * math.sin(t) + P[:, 1] * math.cos(t)], 1)
        A = rot(Pa, a[i]) + ca; B = (rot(Pb, b[i]) + cb).astype(np.float32); d = np.linalg.norm(A - cb, axis=1); q = A[d < GEAR[nb]["r"] * 1.12]
        for p in q: m = max(m, cv2.pointPolygonTest(B.reshape(-1, 1, 2), (float(p[0]), float(p[1])), True))
    return m
s3 = SH["s3"]; an = lambda k: np.array([math.atan2(M[2, 0], M[0, 0]) for M in s3.tr[k]]); md = 2 * 1.6 / 32
for a, b in (("A", "B"), ("C", "D")): rep(f"Zahneingriff {a}-{b}: Durchdringung", mesh_pen(an("gear" + a), an("gear" + b), a, b), .16 * 2 * GEAR[a]["r"] / GEAR[a]["N"], "u")
# 7 Spruenge: groesste Beschleunigung der Koerperteile (Ruck durch Schnittfehler zeigt sich als Ausreisser)
for n in SH:
    m = 0; wo = ""
    for k in ("pelvis", "torso", "head", "handL", "handR", "footL", "footR"):
        p = np.array([w[k][:3, 3] for w in W[n]]); a = np.linalg.norm(np.diff(p, 2, axis=0), axis=1); j = int(np.argmax(a)); (m, wo) = (a[j], f"{k} Bild {j}") if a[j] > m else (m, wo)
    rep(f"{n} groesster Geschwindigkeitssprung je Bild", m, .19, "u", wo)
    c = SH[n].cam[1:-1, :3, 3]; d = np.linalg.norm(np.diff(c, 2, axis=0), axis=1); s = np.linalg.norm(np.diff(c, axis=0), axis=1).max(); rep(f"{n} Kameraruck relativ zum Tempo", d.max() / max(s, 1e-3), .45, "")
# 8 Anschluesse an den Schnitten
def cut(a, b, parts=("pelvis", "torso", "head", "handL", "handR", "footL", "footR")):
    A = W[a][-2]; q = min(max(np.linalg.norm(A[k][:3, 3] - B[k][:3, 3]) for k in parts) for B in W[b][:2]); rep(f"Anschluss {a}->{b}: Figur", q, .06, "u"); rep(f"Anschluss {a}->{b}: Kugel", np.linalg.norm(SH[a].orb[-2] - SH[b].orb[0]), .05, "u")
cut("s1", "s2", ("pelvis", "head")); cut("s2", "s3"); cut("s4", "s5")
json.dump(res, open(sys.argv[1] if len(sys.argv) > 1 else "qc.json", "w"), indent=1, ensure_ascii=False); print("Pruefungen:", len(res), " auffaellig:", bad)
