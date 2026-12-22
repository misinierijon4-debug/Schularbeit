"""world.py - Innenraum des Titanen: Steg, Kugelbahn, Kettenreaktion, Herz, Ringe, Iris, Rippen, Wirbelsaeule."""
import math
import numpy as np
from .kit import *
from .layout import *
from . import robot

rs = np.random.RandomState(11)
IRIS_N, IRIS_RP, IRIS_Y, IRIS_OPEN = 12, 17.2, -27.4, math.asin(14.2 / 17.2)
RINGS = [dict(ro=3.15, ri=2.45, y=-2.9, N=0, h=.22, w=.55), dict(ro=4.7, ri=3.55, y=-3.3, N=94, h=.30, w=-.34), dict(ro=6.6, ri=5.3, y=-3.0, N=0, h=.26, w=.21),
         dict(ro=9.4, ri=7.6, y=-3.6, N=94, h=.46, w=-.13)]


def prof_r(z, k=.93):
    """Innenradius des Brustkorbs auf Hoehe z (gleiches Profil wie die Rumpfschale des Roboters)."""
    q = np.clip(np.abs(z) / (.178 * SCALE), 0, .999)
    return .196 * SCALE * (1 - q ** 2.7) ** (1 / 2.7) * (1 - .10 * z / (.178 * SCALE)) * k


def ibeam(h, w, t):
    a, b = w / 2, h / 2
    return [(-a, -b), (a, -b), (a, -b + t), (t / 2, -b + t), (t / 2, b - t), (a, b - t), (a, b), (-a, b), (-a, b - t), (-t / 2, b - t), (-t / 2, -b + t), (-a, -b + t)]


def rect(w, h): return [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]


def rod(ms, a, b, r, mat, n=10):
    a, b = np.asarray(a, float), np.asarray(b, float); L = np.linalg.norm(b - a)
    return cyl(ms, r, L, mat, frame(b - a, pos=(a + b) / 2), n, min(.004, r * .2))


def bar(ms, a, b, w, h, mat, c=.006, up=(0, 0, 1)):
    a, b = np.asarray(a, float), np.asarray(b, float); L = np.linalg.norm(b - a)
    return box(ms, w, h, L, mat, frame(b - a, up, (a + b) / 2), c)


# ------------------------------------------------------------------ Steg
def in_gap(x): return GAP[0] - .05 < x < GAP[1] + .05


def plate_mesh(w=1.1):
    g = Mesh(); box(g, w - .02, 2 * HW - .06, .045, "tread", T(0, 0, .0275), .008)
    for y in (-.62, 0, .62): box(g, w - .06, .07, .09, "iron", T(0, y, -.04), .006)
    for x in (-w / 2 + .07, w / 2 - .07):
        for y in np.linspace(-.68, .68, 7): rivet(g, .016, "steel", T(x, y, .05))
    return g


def gantry():
    g = Mesh(); xs = np.arange(X0 + .6, X1 - .3, 1.2)
    # Trittplatten: buendig, damit Fusskontakt exakt bleibt
    segs = [(X0, GAP[0]), (GAP[1], X1)]
    for a, b in segs:
        n = int(round((b - a) / 1.1)); w = (b - a) / n
        for i in range(n):
            g.join(plate_mesh(w), T(a + (i + .5) * w, 0, FLOOR - .05))
        L = b - a; m = (a + b) / 2
        for y in (-.86, .86):
            sweep(g, ibeam(.30, .13, .025), [(a, y, FLOOR - .13), (b, y, FLOOR - .13)], "iron", up=(0, 0, 1), c=.004)
            s = 1 if y > 0 else -1
            box(g, L - .1, .014, .035, "energy", T(m, y + s * .017, FLOOR - .13), .003)
            sweep(g, ibeam(.22, .12, .022), [(a, y, FLOOR - 1.25), (b, y, FLOOR - 1.25)], "ironmoss", up=(0, 0, 1), c=.004)
            k = int(L / 1.1); q = np.linspace(a + .1, b - .1, k + 1)
            for i in range(k):
                bar(g, (q[i], y, FLOOR - .26), (q[i], y, FLOOR - 1.16), .07, .05, "iron")
                z0, z1 = (FLOOR - .26, FLOOR - 1.16) if i % 2 else (FLOOR - 1.16, FLOOR - .26)
                bar(g, (q[i], y, z0), (q[i + 1], y, z1), .055, .03, "rust")
                box(g, .16, .012, .18, "iron", T(q[i], y + s * .03, FLOOR - .30), .003)
                for dx in (-.045, .045):
                    for dz in (-.05, .05): rivet(g, .012, "steel", T(q[i] + dx, y + s * .036, FLOOR - .30 + dz) @ R("x", -s * math.pi / 2))
        for x in np.linspace(a + .1, b - .1, int(L / 1.1) + 1):
            bar(g, (x, -.84, FLOOR - .20), (x, .84, FLOOR - .20), .10, .07, "iron")
            bar(g, (x, -.84, FLOOR - 1.25), (x, .84, FLOOR - 1.25), .07, .05, "rust")
    # abgerissene, verbogene Traegerenden an der Luecke
    for x, d in ((GAP[0], 1), (GAP[1], -1)):
        for y in (-.86, .86):
            P = [(x, y, FLOOR - .13), (x + d * .22, y + .02, FLOOR - .15), (x + d * .42, y + .06 * d, FLOOR - .24)]
            sweep(g, ibeam(.26, .11, .022), catmull(P, 4), "rust", up=(0, 0, 1), scale=np.linspace(1, .55, 9))
    # Gelaender hinten (mit Durchlass fuer das Pendel und fehlenden Stuecken)
    keep = lambda x: not (-12.5 < x < -10.2) and not in_gap(x) and not (-19.9 < x < -19.0) and x < -1.0
    q = np.arange(X0 + .1, X1, 1.1); top = FLOOR + .62
    for i, x in enumerate(q):
        if not keep(x): continue
        ln = rs.normal(0, .02, 2); box(g, .10, .10, .02, "iron", T(x, -.78, FLOOR + .01), .003)
        rod(g, (x, -.78, FLOOR), (x + ln[0], -.78 + ln[1], top), .017, "iron"); sphere(g, .028, "wbrass", T(x + ln[0], -.78 + ln[1], top), 14, 8)
        if i + 1 < len(q) and keep(q[i + 1]) and keep(x + .55):
            for h, sag in ((.60, .012), (.33, .02)):
                a = np.array([x, -.78, FLOOR + h]); b = np.array([q[i + 1], -.78, FLOOR + h])
                P = [a, (a + b) / 2 + (0, rs.normal(0, .02), -sag - .03 * (rs.rand() < .25)), b]; tube(g, catmull(P, 4), .0125, "iron", None, 8)
    # Stuetztuerme in die Tiefe und Abhaengungen nach oben
    for x in (-23.8, -19.6, -13.4, -4.1):
        for y in (-.86, .86):
            bar(g, (x, y, FLOOR - 1.3), (x, y * 1.5, -30), .22, .16, "ironmoss", .01)
        for z in np.arange(-4, -28, -2.2):
            f = lambda zz: .86 * (1 + .5 * (FLOOR - 1.3 - zz) / 28)
            bar(g, (x, -f(z), z), (x, f(z - 2.2), z - 2.2), .07, .05, "rust"); bar(g, (x, f(z), z), (x, -f(z - 2.2), z - 2.2), .07, .05, "rust")
    for x in (-21.6, -14.0, -3.0):
        tube(g, [(x, -.95, FLOOR - .1), (x, -1.0, 24)], .03, "chain", None, 8)
    return g


def rails():
    g = Mesh(); x = np.concatenate([np.linspace(-23.75, RAIL_END, 190)]); z = orb_z(x); s = orb_slope(x); c = 1 / np.sqrt(1 + s * s)
    def off(d, y): return np.stack([x + s * c * d, np.full_like(x, y), z - c * d], 1)
    for sg in (1, -1):
        P = off(DROP, RAIL_Y + sg * GAUGE); e = P[-1]
        P = np.concatenate([P, catmull([e, e + (.12, sg * .01, -.035), e + (.22, sg * .05, -.13)], 5)[1:]]); tube(g, P, RR, "rail", None, 12)
    tube(g, off(DROP + .16, RAIL_Y)[::3], .034, "iron", None, 10)
    k = 0
    for i, X in enumerate(np.arange(-23.6, RAIL_END - .05, .42)):
        zz, ss = orb_z(X), orb_slope(X); M = T(X, RAIL_Y, zz) @ R("y", -math.atan(ss))
        pr = [(GAUGE * 1.02, -DROP - .02), (.07, -DROP - .09), (0, -DROP - .13), (-.07, -DROP - .09), (-GAUGE * 1.02, -DROP - .02)]
        tube(g, [(0, a, b) for a, b in catmull(pr, 3)], .013, "wbrass", M, 8)
        if i % 3 == 1 and not in_gap(X):
            b0 = np.array([X, RAIL_Y, zz - DROP - .16]); b1 = np.array([X, .93, FLOOR - .14])
            tube(g, catmull([b0, b0 + (0, -.02, -.16), b1 + (0, .10, .0), b1], 5), .021, "iron", None, 8); box(g, .09, .012, .12, "iron", T(X, .935, FLOOR - .14), .003)
            for dz in (-.035, .035): bolt(g, .011, "steel", T(X, .941, FLOOR - .14 + dz) @ R("x", -math.pi / 2))
    # Buegel-Abhaengung ueber der Luecke (umgreift die Kugel aussen)
    for X in (-8.7, -6.6):
        zz = orb_z(X); P = [(X, RAIL_Y, zz - DROP - .16), (X, RAIL_Y + .30, zz - .20), (X, RAIL_Y + .33, zz + .15), (X, RAIL_Y + .06, zz + .46), (X, RAIL_Y, zz + .8)]
        tube(g, catmull(P, 6), .02, "wbrass", None, 10); rod(g, (X, RAIL_Y, zz + .8), (X, RAIL_Y, 22), .014, "chain", 6)
    # Rest der Bahn auf der Herzseite
    for sg in (1, -1): tube(g, catmull([(-1.25, RAIL_Y + sg * GAUGE - .02, FLOOR + .06), (-1.05, RAIL_Y + sg * GAUGE, FLOOR + .13), (-.72, RAIL_Y + sg * GAUGE - .1, FLOOR + .2), (-.5, .9 + sg * GAUGE, FLOOR + .3)], 5), RR, "rail", None, 10)
    tube(g, catmull([(-.8, RAIL_Y, FLOOR + .10), (-.8, 1.0, FLOOR - .05), (-.8, .9, FLOOR - .14)], 5), .02, "iron", None, 8)
    return g


# ------------------------------------------------------------------ Organisches
def blades(ms, P, D, W, mat, bend=.35):
    """Vektorisiert: Moos-/Grashalme als gebogene Dreikanthalme (2 Segmente)."""
    P, D = np.asarray(P, float), np.asarray(D, float); n = len(P); L = np.linalg.norm(D, axis=1, keepdims=True); d = D / L
    r = rs.normal(0, 1, (n, 3)); x = np.cross(d, r); x /= np.linalg.norm(x, axis=1, keepdims=True); y = np.cross(d, x); W = np.broadcast_to(np.asarray(W, float).reshape(-1, 1), (n, 1))
    m = P + D * .55 + x * L * bend * .15; t = P + D * .9 + x * L * bend * .55
    V = np.stack([P + x * W, P - .5 * x * W + .87 * y * W, P - .5 * x * W - .87 * y * W, m + .7 * x * W, m - .35 * x * W + .6 * y * W, m - .35 * x * W - .6 * y * W, t], 1).reshape(-1, 3)
    b = np.array([(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4), (2, 0, 3), (2, 3, 5), (3, 4, 6), (4, 5, 6), (5, 3, 6)])
    F_ = (b[None] + 7 * np.arange(n)[:, None, None]).reshape(-1, 3)
    return ms.add(V, F_.tolist(), mat)


def mossbed(ms, cx, cy, z, rx, ry, n, h=(.02, .06), mat="moss", bump=.05, seed=0):
    """Polster: gewoelbter Untergrund + dichte Halme."""
    r = np.random.RandomState(seed); k = 26; a = np.arange(k) * TAU / k; w = 1 + .22 * np.sin(3 * a + r.rand() * 6) + .12 * np.sin(5 * a + r.rand() * 6)
    V = [(cx, cy, z + bump)]; F_ = []
    for j, q in enumerate((.35, .7, .92, 1.0)):
        for i in range(k): V.append((cx + rx * q * w[i] * math.cos(a[i]), cy + ry * q * w[i] * math.sin(a[i]), z + bump * (1 - q ** 2.2) - (.004 if q == 1 else 0)))
    for i in range(k):
        F_.append((0, 1 + i, 1 + (i + 1) % k))
        for j in range(3): F_.append((1 + j * k + i, 1 + (j + 1) * k + i, 1 + (j + 1) * k + (i + 1) % k, 1 + j * k + (i + 1) % k))
    ms.add(V, F_, "mossbase")
    q = np.sqrt(r.rand(n)); b = r.rand(n) * TAU; ww = 1 + .22 * np.interp(b, np.append(a, TAU), np.append(w, w[0]) - 1) / .22
    P = np.stack([cx + rx * q * ww * np.cos(b), cy + ry * q * ww * np.sin(b), z + bump * (1 - q ** 2.2) - .003], 1)
    D = np.stack([.5 * q * np.cos(b), .5 * q * np.sin(b), np.ones(n)], 1) + r.normal(0, .28, (n, 3)); D /= np.linalg.norm(D, axis=1, keepdims=True)
    H = r.uniform(*h, n) * (1.15 - .6 * q); return blades(ms, P, D * H[:, None], H * .055 + .0008, mat)


def fern(ms, p, n=7, L=.5, seed=0):
    r = np.random.RandomState(seed)
    for i in range(n):
        a = i * TAU / n + r.normal(0, .25); l = L * r.uniform(.7, 1.1); t = np.linspace(0, 1, 15); up = r.uniform(.55, .95)
        P = np.stack([l * t * .85, 0 * t, l * (up * t - .95 * up * t ** 2.4)], 1); M = T(*p) @ R("z", a)
        tube(ms, P, .0045 * L / .5, "stem", M, 5, scale=np.linspace(1, .3, 15))
        for k in range(1, 15):
            s = math.sin(math.pi * (t[k] * .9 + .08)) * l * .30 + .006
            for sd in (1, -1):
                d = norm(np.array([.55, sd * 1.0, .12 - .5 * t[k]])); robot.leaf_mesh(ms, s, s * .34, "fern", M @ frame(d, (0, 0, 1), P[k]), .15, 5)


def cable(ms, a, b, sag, r, mat, n=16, wob=0):
    t = np.linspace(0, 1, n)[:, None]; P = np.asarray(a, float) * (1 - t) + np.asarray(b, float) * t; P[:, 2] -= sag * 4 * (t * (1 - t))[:, 0]
    if wob: P[1:-1] += rs.normal(0, wob, (n - 2, 3))
    return tube(ms, P, r, mat, None, 8)


def nest():
    """Fundort: ueberwucherter Sockel mit Mulde aus Kabeln, Moos und Farn."""
    g = Mesh(); c = np.array([-23.86, .62, FLOOR])
    lathe(g, [(0, 0), (.40, 0), (.40, .07), (.31, .10), (.27, .18), (.27, .34), (.34, .40), (.38, .44), (.38, .50), (.30, .50), (.22, .43), (0, .41)], "ironmoss", T(*c), 40, .01)
    for i in range(12): bolt(g, .017, "steel", T(*c) @ R("z", i * TAU / 12) @ T(.355, 0, .07))
    r = np.random.RandomState(3)
    for i in range(34):          # geflochtene Kabel
        a0 = r.rand() * TAU; R0 = r.uniform(.22, .33); t = np.linspace(0, r.uniform(1.2, 3.4), 22); wv = r.uniform(2, 5)
        P = np.stack([c[0] + (R0 + .03 * np.sin(wv * t)) * np.cos(a0 + t), c[1] + (R0 + .03 * np.sin(wv * t + 1)) * np.sin(a0 + t), c[2] + .50 + .045 * np.sin(wv * t + i) + r.uniform(0, .05)], 1)
        tube(g, P, r.uniform(.007, .017), ("rubber", "verdigris", "chain", "rubber")[i % 4], None, 7)
    mossbed(g, c[0], c[1], c[2] + .455, .27, .27, 2600, (.02, .055), seed=1, bump=-.03)
    mossbed(g, c[0] - .05, c[1] + .36, c[2], .34, .16, 1500, (.03, .07), seed=2); mossbed(g, c[0] - .1, c[1] - .55, c[2], .42, .22, 2200, (.03, .07), seed=4)
    fern(g, c + (-.33, .22, .02), 8, .52, 1); fern(g, c + (-.38, -.42, .02), 7, .46, 2); fern(g, c + (.02, .42, -.02), 6, .34, 3); fern(g, c + (-.62, .02, .0), 7, .58, 8)
    for a, b in (((-.3, .1, .48), (-1.1, .5, 1.9)), ((-.2, -.2, .48), (-1.3, -.3, 2.4)), ((-.25, .2, .5), (-.9, 1.0, 1.3))):
        P = c + np.array([a, (a[0] - .25, a[1], a[2] + .25), (b[0] + .1, b[1], b[2] - .5), b, (b[0] - .3, b[1], b[2] + 3)]); tube(g, catmull(P, 7), .016, "rubber", None, 8)
    return g


def flora():
    g = Mesh(); r = np.random.RandomState(8)
    for i, x in enumerate(np.concatenate([r.uniform(X0 + .2, -20, 12), r.uniform(-20, GAP[0] - .3, 14), r.uniform(GAP[1] + .3, -1.2, 7)])):
        y = r.choice([-.70, .72]) + r.normal(0, .03); 
        if -12.3 < x < -10.5: continue
        s = r.uniform(.10, .24); mossbed(g, x, y, FLOOR, s * 1.5, s * .55, int(900 * s / .15), (.015, .045), seed=100 + i, bump=.03)
        if r.rand() < .33: fern(g, (x, -.74, FLOOR + .01), 6, r.uniform(.22, .38), 50 + i)
    for x in (-22.6, -20.2, -15.3, -13.2, -4.9, -2.6):        # haengende Ranken am Steg
        q_ = rs.get_state(); mossbed(g, x, .80, FLOOR + .012, .36, .10, 1500, (.012, .035), seed=int(-x * 10), bump=.022); rs.set_state(q_)      # Zufallsfolge der uebrigen Welt bleibt gleich
        for k in range(5):
            X = x + r.normal(0, .18); L = r.uniform(.5, 1.7); t = np.linspace(0, 1, 12)
            P = np.stack([X + .05 * np.sin(5 * t + k), .958 + .012 * np.cos(4 * t) + 0 * t, FLOOR - .045 - L * t], 1); x0 = P[0, 0]
            crest = catmull([(x0 - .10, .70, FLOOR + .008), (x0 - .06, .79, FLOOR + .034), (x0 - .02, .885, FLOOR + .036), (x0, .95, FLOOR + .008), P[0], P[1]], 4)[:-4]; tube(g, np.concatenate([crest[:-1], P]), .005, "stem", None, 5)       # waechst aus dem Polster ueber die Traegerkante
            for c_ in crest[3:-2:4]: robot.leaf_mesh(g, .045 + .02 * (k % 2), .032, "fern", T(*c_) @ R("z", 1.7 * k + 9 * c_[1]) @ R("x", .9), .2, 5)
            for j in range(1, 12):
                for q in range(2): robot.leaf_mesh(g, r.uniform(.035, .07), .032, "fern", T(*P[j]) @ R("z", r.rand() * TAU) @ R("x", r.uniform(1.2, 2.3)), .2, 5)
    return g


# ------------------------------------------------------------------ Kettenreaktion
def mechanism(OUT):
    """OUT[name] = (Mesh, Ruhematrix). Statische Lager + bewegliche Teile."""
    s = Mesh(); g_ = GEAR
    def bearing(c, y0, y1, legs=True):
        for y in (y0, y1):
            lathe(s, [(0, -.05), (.24, -.05), (.24, .05), (0, .05)], "iron", T(c[0], y, c[2]) @ F_, 28, .012)
            lathe(s, [(0, -.075), (.15, -.075), (.15, .075), (0, .075)], "wbrass", T(c[0], y, c[2]) @ F_, 28, .01)
            for i in range(6): bolt(s, .017, "steel", T(c[0], y + (.05 if y == max(y0, y1) else -.05), c[2]) @ R("y", i * TAU / 6) @ T(.195, 0, 0) @ R("x", -math.pi / 2 if y == max(y0, y1) else math.pi / 2))
            if legs:
                for dx in (-.75, .75): bar(s, (c[0] + dx * .12, y, c[2] - .1), (c[0] + dx, y, FLOOR - 1.4), .16, .08, "iron", .01)
                bar(s, (c[0] - .46, y, .35), (c[0] + .46, y, .35), .09, .06, "rust")
        rod(s, (c[0], y0, c[2]), (c[0], y1, c[2]), .075, "steel", 20)
    F_ = R("x", math.pi / 2)
    A, B, C, D = (g_[k] for k in "ABCD")
    bearing(A["c"], -2.72, -1.28); bearing(C["c"], -3.32, -2.02); bearing(D["c"], -3.32, -2.68)
    bar(s, (-17.9, -2.72, FLOOR - 1.35), (-11.9, -2.72, FLOOR - 1.35), .16, .12, "iron"); bar(s, (-17.9, -3.32, FLOOR - 1.35), (-11.9, -3.32, FLOOR - 1.35), .16, .12, "iron")
    Yax = R("x", math.pi / 2)                       # Radachse z -> -y
    for k, q in g_.items():
        m = {"A": "verdigris", "B": "wbrass", "C": "iron", "D": "wbrass"}[k]
        OUT["gear" + k] = (gear(q["r"], q["N"], q["h"], m, "wbrass", 6 if q["r"] > 1 else 5, bore=.075 / q["r"] if q["r"] > 1 else .1, solid=q["r"] < .8), T(*q["c"]) @ Yax)
    g = Mesh()                                       # Trommel + Sperrrad
    lathe(g, [(0, -.27), (.66, -.27), (.66, -.22), (DRUM_R - .03, -.215), (DRUM_R - .03, .215), (.66, .22), (.66, .27), (0, .27)], "iron", None, 48, .01)
    for i in range(12): bolt(g, .02, "steel", R("z", i * TAU / 12) @ T(.6, 0, .27)); 
    for i in range(6): lathe(g, [(.0, 0), (.05, 0), (.05, .012), (0, .012)], "void", R("z", i * TAU / 6) @ T(.33, 0, .268), 20)
    g.join(ratchet(RATCH["r"], RATCH["N"], .09, "wbrass"), T(0, 0, -(RATCH["y"] - DRUM_Y) + .06)); OUT["drum"] = (g, T(A["c"][0], DRUM_Y, A["c"][2]) @ Yax)
    pv = np.array([A["c"][0] + 1.30, RATCH["y"] - .06, A["c"][2] + .42]); g = Mesh()     # Klinke
    prism(g, [(-.44, -.055), (-.36, -.07), (.10, -.07), (.10, .07), (-.30, .06), (-.45, .0)], .08, "steel", R("x", math.pi / 2) @ R("z", .18), .008)
    lathe(g, [(0, -.09), (.075, -.09), (.075, .09), (0, .09)], "wbrass", R("x", math.pi / 2), 20, .008); prism(g, [(0, -.03), (.34, -.03), (.34, .03), (0, .03)], .05, "steel", R("x", math.pi / 2), .006)
    OUT["pawl"] = (g, T(*pv)); s_ = pv
    bar(s, pv + (0, -.14, 0), pv + (0, -.14, -3.0), .10, .06, "iron"); rod(s, pv + (0, -.16, 0), pv + (0, .1, 0), .035, "steel")
    g = Mesh(); rod(g, (pv[0] + .32, pv[1] + .02, FLOOR - .55), (pv[0] + .32, pv[1] + .02, pv[2]), .018, "wbrass"); sphere(g, .035, "steel", T(pv[0] + .32, pv[1] + .02, pv[2]), 14, 8); OUT["linkV"] = (g, np.eye(4))
    g = Mesh(); L = RAIL_Y - pv[1]; rod(g, (0, 0, 0), (0, -L, 0), .024, "steel"); bar(g, (0, -L, 0), (.18, -L, 0), .06, .03, "wbrass"); bar(g, (0, -.02, 0), (.16, -.02, 0), .05, .03, "wbrass"); OUT["linkS"] = (g, T(pv[0] + .14, RAIL_Y, FLOOR - .55))
    # Ausloeser zwischen den Schienen: Paddel, Querwelle, Zugstange
    zt = orb_z(TRIP_X) - DROP; g = Mesh(); box(g, .022, .15, .17, "wbrass", T(0, 0, .075), .005); cyl(g, .016, .26, "steel", R("x", math.pi / 2), 14, .003); box(g, .05, .16, .03, "steel", T(0, 0, .16), .006)
    bar(g, (0, .12, 0), (0, .12, -.16), .035, .016, "wbrass"); OUT["trip"] = (g, T(TRIP_X, RAIL_Y, zt - .02))
    g = Mesh(); rod(g, (TRIP_X, RAIL_Y + .12, zt - .18), (pv[0] + .30, RAIL_Y - .02, FLOOR - .52), .012, "wbrass"); OUT["linkH"] = (g, np.eye(4))
    for q in (-.04, .04): bar(s, (TRIP_X + q * 3, RAIL_Y, zt - .16), (TRIP_X + q, RAIL_Y + .12, zt - .03), .03, .02, "iron")
    # Gegengewicht
    g = Mesh(); lathe(g, [(0, -.50), (.34, -.50), (.42, -.44), (.42, -.12), (.40, -.10), (.40, -.04), (.42, -.02), (.42, .40), (.30, .50), (.09, .52), (.07, .60), (0, .60)], "iron", None, 44, .01)
    ring(g, .435, .40, .08, "wbrass", T(0, 0, -.07), 44, .008); torus(g, .075, .024, "steel", T(0, 0, .66) @ R("x", math.pi / 2), 24, 10)
    for i in range(10): rivet(g, .022, "steel", R("z", i * TAU / 10) @ T(.42, 0, .30) @ R("y", math.pi / 2))
    OUT["weight"] = (g, T(A["c"][0] - DRUM_R, DRUM_Y, .1))
    # Nocke, Stoesselstange, Haken
    g = Mesh(); cam = [((.16 + .15 * max(0, math.cos(a)) ** 3) * math.cos(a), (.16 + .15 * max(0, math.cos(a)) ** 3) * math.sin(a)) for a in np.arange(30) * TAU / 30]
    prism(g, cam, .10, "steel", None, .008, 0); OUT["cam"] = (g, T(D["c"][0], -3.46, D["c"][2]) @ Yax)
    hk = np.array([PEND["x"], -7.35, 3.25]); yb = PEND["L"] * math.sin(PEND["th0"]); zb = PEND["pz"] - PEND["L"] * math.cos(PEND["th0"])
    g = Mesh(); a = np.array([D["c"][0] + .32, -3.46, D["c"][2] + .02]); b = np.array([hk[0] - .28, hk[1] + .05, hk[2] + .34]); rod(g, a, b, .026, "wbrass", 12); sphere(g, .05, "steel", T(*a), 16, 8); sphere(g, .05, "steel", T(*b), 16, 8); OUT["pushrod"] = (g, np.eye(4))
    g = Mesh(); d = np.array([0, yb - hk[1] + .02, zb + .56 - hk[2]])
    prism(g, [(0, -.07), (.55, -.09), (.72, -.05), (.80, -.26), (.92, -.24), (.88, .10), (.55, .10), (0, .09)], .12, "iron", R("z", math.pi / 2) @ R("x", math.pi / 2) @ R("z", math.atan2(d[2], d[1])), .012)
    lathe(g, [(0, -.12), (.13, -.12), (.13, .12), (0, .12)], "wbrass", R("y", math.pi / 2), 28, .012); bar(g, (-.28, 0, 0), (-.28, .05, .34), .07, .04, "iron"); rod(g, (-.30, 0, 0), (.2, 0, 0), .04, "steel"); OUT["hook"] = (g, T(*hk))
    for dx in (-.55, .55):
        bar(s, hk + (dx, -.05, .2), hk + (dx * 2, -.9, -14), .22, .16, "iron", .015); rod(s, hk + (dx, 0, 0), hk + (dx * .3, 0, 0), .05, "steel")
    # Pendel
    g = Mesh(); L = PEND["L"]; bar(g, (0, 0, .5), (0, 0, -L + .3), .11, .07, "iron", .012)
    for z in np.arange(-.8, -L + .8, -.9): box(g, .13, .09, .10, "wbrass", T(0, 0, z), .01)
    lathe(g, [(0, -.17), (.12, -.17), (.30, -.115), (.43, -.045), (.46, -.02), (.46, .02), (.43, .045), (.30, .115), (.12, .17), (0, .17)], "wbrass", T(0, 0, -L) @ R("y", math.pi / 2), 56, .004)
    for q in (1, -1):
        ring(g, .335, .30, .03, "energy", T(q * .108, 0, -L) @ R("y", math.pi / 2), 48, .004); lathe(g, [(0, 0), (.09, 0), (.07, .05), (0, .055)], "iron", T(q * .165, 0, -L) @ R("y", q * math.pi / 2), 28, .006)
        for i in range(8): bolt(g, .018, "steel", T(q * .13, 0, -L) @ R("y", q * math.pi / 2) @ R("z", i * TAU / 8) @ T(.21, 0, .01))
    torus(g, .07, .02, "steel", T(0, -.02, -L + .52) @ R("y", math.pi / 2), 20, 8); lathe(g, [(0, -.16), (.20, -.16), (.20, .16), (0, .16)], "wbrass", R("y", math.pi / 2), 36, .015); OUT["pendulum"] = (g, T(PEND["x"], 0, PEND["pz"]))
    pz = PEND["pz"]
    for dx in (-.42, .42):
        lathe(s, [(0, -.1), (.34, -.1), (.34, .1), (0, .1)], "iron", T(PEND["x"] + dx, 0, pz) @ R("y", math.pi / 2), 32, .02)
        for dy in (-3.2, 3.2): bar(s, (PEND["x"] + dx, 0, pz), (PEND["x"] + dx * 1.6, dy, pz + 14), .30, .2, "iron", .02)
    rod(s, (PEND["x"] - .6, 0, pz), (PEND["x"] + .6, 0, pz), .09, "steel", 20)
    # Stuetze + Zugseil, das die Platten haelt
    g = Mesh(); H = 1.75; lathe(g, [(0, 0), (.13, 0), (.13, .05), (.075, .09), (.066, H - .18), (.10, H - .14), (.10, H - .04), (.05, H), (0, H + .03)], "rust", None, 24, .008)
    for z in (.5, .9, 1.3): ring(g, .092, .06, .06, "iron", T(0, 0, z), 24, .006)
    OUT["post"] = (g, T(POST[0], POST[1], FLOOR - .30))
    bar(s, (POST[0], .9, FLOOR - .35), (POST[0], POST[1] + .1, FLOOR - .35), .22, .10, "iron", .01); bar(s, (POST[0], .9, FLOOR - 1.2), (POST[0], POST[1], FLOOR - .40), .08, .06, "rust")
    OUT["mech_static"] = (s, np.eye(4)); OUT["plate"] = (plate_mesh((GAP[1] - GAP[0]) / NP), np.eye(4))


# ------------------------------------------------------------------ Herz und Ringe
def heart(OUT):
    g = Mesh()
    lathe(g, [(0, -30), (1.4, -30), (1.4, -27), (.9, -25.5), (.62, -20), (.62, -19.4), (.8, -19.2), (.8, -18.4), (.55, -18.2), (.42, -9), (.60, -8.8), (.60, -8.2), (.38, -8.0), (.30, -3.2), (.46, -3.0), (.46, -2.6), (.28, -2.45),
              (.22, -1.15), (.36, -1.02), (.40, -.95), (.40, -.86), (.30, -.80), (.20, -.62), (.17, -.42), (.22, -.36), (.22, -.32), (.13, -.27), (.10, -.215), (0, -.205)], "verdigris", None, 64, .012)
    for z in np.arange(-24, -1.4, .9): ring(g, .30 + .012 * (-z), .20, .07, "wbrass", T(0, 0, z), 40, .01)
    for i in range(6): tube(g, [(.25 * math.cos(i * TAU / 6), .25 * math.sin(i * TAU / 6), -1.0), (.36 * math.cos(i * TAU / 6), .36 * math.sin(i * TAU / 6), -8), (.62 * math.cos(i * TAU / 6), .62 * math.sin(i * TAU / 6), -19)], .022, "energy", None, 8)
    for i in range(16): bolt(g, .02, "steel", R("z", i * TAU / 16) @ T(.35, 0, -.86))
    ring(g, .185, .165, .02, "energy", T(0, 0, -.33), 40, .003); ring(g, .33, .31, .02, "energy", T(0, 0, -.848), 48, .003)
    lathe(g, [(0, -.206), (.085, -.206), (.115, -.17), (.125, -.13), (.118, -.13), (.10, -.165), (.07, -.195), (0, -.197)], "wbrass", None, 40, .002)
    # Wendeltreppe um die Saeule: Massstab
    for i in range(150):
        a = i * .30; z = -3.4 - i * .16; r0 = .45 + .012 * (-z); box(g, .55, .20, .03, "tread", R("z", a) @ T(r0 + .27, 0, z), .004); rod(g, tuple((R("z", a) @ np.array([r0 + .5, 0, z, 1]))[:3]), tuple((R("z", a) @ np.array([r0 + .5, 0, z + .4, 1]))[:3]), .008, "iron", 6)
    # Anschluss des Stegs
    bar(g, (X1, -.5, FLOOR - .12), (-.2, -.12, FLOOR - .12), .10, .14, "iron"); bar(g, (X1, .5, FLOOR - .12), (-.2, .12, FLOOR - .12), .10, .14, "iron")
    OUT["heart_static"] = (g, np.eye(4))
    c = Mesh()                                        # Greifer (4x), Drehpunkt unten
    P = catmull([(0, 0, 0), (.075, 0, .03), (.115, 0, .11), (.115, 0, .20), (.075, 0, .275)], 6); sweep(c, rect(.018, .042), P, "wbrass", up=(0, 1, 0), c=.004, scale=np.linspace(1.15, .55, len(P)))
    cyl(c, .017, .055, "steel", R("x", math.pi / 2), 16, .003); tube(c, P[4:] + np.array([.011, 0, 0]), .0045, "energy", None, 6); sphere(c, .012, "rubber", T(.070, 0, .272), 12, 6); OUT["claw"] = (c, None)
    # Konzentrische Ringe (Achse y) - wie ein stehengebliebenes Astrolabium
    for k, q in enumerate(RINGS):
        g = Mesh(); h = q["h"]
        if q["N"]: g = gear(q["ro"], q["N"], h, "verdigris" if k == 1 else "iron", spokes=0, rim=(q["ro"] - q["ri"]) / q["ro"] * .96, bore=0.0001, bolts=False) if False else ring_gear(q["ro"], q["ri"], q["N"], h, "verdigris" if k == 1 else "iron")
        else: ring(g, q["ro"], q["ri"], h, "wbrass" if k == 0 else "iron", None, 128, .02)
        rm = (q["ro"] + q["ri"]) / 2; wd = q["ro"] - q["ri"]
        for z in (1, -1):
            ring(g, rm + .035 * wd + .03, rm - .035 * wd - .03, .03, "energy", T(0, 0, z * (h / 2 + .004)), 128, .004)
            ring(g, q["ri"] + .10, q["ri"] + .02, .05, "wbrass", T(0, 0, z * h / 2), 128, .008)
            n = int(rm * 14)
            for i in range(n):                         # Skalenstriche
                L = wd * (.22 if i % 5 == 0 else .12); box(g, L, .028, .02, "wbrass", T(0, 0, z * (h / 2 + .004)) @ R("z", i * TAU / n) @ T(q["ro"] - .10 - .09 * bool(q["N"]) * 2 - L / 2, 0, 0), .003)
            for i in range(int(rm * 4)): bolt(g, .035 + .008 * k, "steel", (np.eye(4) if z > 0 else R("x", math.pi)) @ R("z", (i + .5) * TAU / int(rm * 4)) @ T(q["ri"] + .18 + .03 * k, 0, h / 2))
        for i in range((2, 3, 3, 5)[k]):               # Planeten
            a = i * TAU / (2, 3, 3, 5)[k] + k; rp = (.17, .26, .30, .46)[k]
            sphere(g, rp, ("wbrass", "copper", "verdigris", "wbrass")[k], R("z", a) @ T(rm, 0, h / 2 + rp * .9), 32, 16); cyl(g, rp * .5, h * 1.6, "steel", R("z", a) @ T(rm, 0, 0), 24, .01)
        OUT[f"ring{k}"] = (g, T(0, q["y"], 0) @ R("x", math.pi / 2))
    g = Mesh()                                         # Traeger der Ringe + Rollen
    for i in range(4):
        a = math.radians(45 + 90 * i); d = np.array([math.cos(a), 0, math.sin(a)])
        bar(g, d * 2.6 + (0, -4.35, 0), d * 13.5 + (0, -4.9, 0), .55, .30, "iron", .03, up=(0, 1, 0)); bar(g, d * 2.6 + (0, -4.18, 0), d * 13.2 + (0, -4.72, 0), .08, .03, "energy", .004, up=(0, 1, 0))
        for q in RINGS:
            for r_ in (q["ri"] - .14,): cyl(g, .13, .34, "wbrass", T(*(d * r_ + (0, q["y"], 0))) @ R("x", math.pi / 2), 24, .012); rod(g, d * r_ + (0, q["y"] + .22, 0), d * r_ + (0, -4.6, 0), .045, "steel", 12)
    for i in range(4):
        a = math.radians(45 + 90 * i); d = np.array([math.cos(a), 0, math.sin(a)]); bar(g, d * 13.4 + (0, -4.9, 0), d * 26 + (0, -7, 0), .8, .45, "iron", .03, up=(0, 1, 0))
    OUT["ring_static"] = (g, np.eye(4))


def ring_gear(ro, ri, N, h, mat):
    g = Mesh(); o, rf = gear_outline(ro, N); n = len(o); a = np.arctan2(o[:, 1], o[:, 0]); c = min(.12 * h, .02); z = h / 2
    ii = np.stack([(ri + c) * np.cos(a), (ri + c) * np.sin(a)], 1); inn = np.stack([ri * np.cos(a), ri * np.sin(a)], 1); io = inset(o, c)
    rg = [(ii, -z), (io, -z), (o, -z + c), (o, z - c), (io, z), (ii, z), (inn, z - c), (inn, -z + c)]
    v = np.concatenate([np.column_stack([q, np.full(n, zz)]) for q, zz in rg]); f, e = [], []
    for i in range(8):
        for j in range(n): k = (j + 1) % n; f.append((i * n + j, i * n + k, (i + 1) % 8 * n + k, (i + 1) % 8 * n + j)); e.append(float(i in (1, 3, 5, 7)))
    return g.add(v, f, mat, e)


# ------------------------------------------------------------------ Brustkorb
def ribcage(OUT):
    g = Mesh(); zs = (-22.5, -15.5, -8.5, -1.5, 5.5, 12.5, 19.5)
    for iz, z in enumerate(zs):
        r = float(prof_r(z)) - .4; r2 = float(prof_r(z + 1.5)) - .4
        for sd in (1, -1):
            hole = math.sqrt(max(0.0, 18.2 ** 2 - z * z)); a1 = math.pi - math.asin(min(1, hole / r)) if hole > 2 else math.pi * .985
            a = np.linspace(.10, a1, 46); droop = 1.8 * np.sin(np.pi * (a - .1) / (a1 - .1)) - 2.2 * (a / math.pi) ** 2
            P = np.stack([sd * r * np.sin(a), .9 * r * np.cos(a), z + droop], 1); sc = 1.05 - .35 * (a / math.pi)
            sweep(g, ibeam(1.5, 1.15, .22), P, "iron", up=(0, 0, 1), c=.03, scale=sc, fixed_up=True)
            inn = P * np.array([1, 1, 1]) - np.stack([sd * np.sin(a), .9 * np.cos(a), 0 * a], 1) * .60 * sc[:, None]; tube(g, inn, .085, "energy", None, 8)
            for i in range(2, 45, 3):                   # Knotenbleche, Nieten, Rippenschotts
                d = norm(P[i] - P[i - 1]); M = frame(d, (0, 0, 1), P[i]); box(g, 1.1 * sc[i], 1.42 * sc[i], .10, "rust", M, .02)
                for q in (-.45, .45):
                    for w in (-1, 1): rivet(g, .06, "steel", M @ T(w * .42 * sc[i], q * 1.4 * sc[i], .06))
    # Laengstraeger zwischen den Rippen
    for a in np.radians([22, 48, 76, 104, 124]):
        for sd in (1, -1):
            P = []
            for z in np.linspace(-25, 23, 26):
                r = float(prof_r(z)) + .15; P.append((sd * r * math.sin(a), .9 * r * math.cos(a), z))
            hole = [p for p in P if not (p[1] < 0 and math.hypot(p[0], p[2]) < 18.3)]
            if len(hole) == len(P): sweep(g, ibeam(.7, .5, .12), P, "rust", up=(0, 1, 0), c=.02)
    # Wirbelsaeule
    Y = 25.5
    for i, z in enumerate(np.arange(-26, 27, 3.4)):
        M = T(0, Y, z); lathe(g, [(0, -1.35), (1.9, -1.35), (2.35, -1.0), (2.05, -.35), (2.05, .35), (2.35, 1.0), (1.9, 1.35), (0, 1.35)], "ironmoss" if i % 3 == 0 else "iron", M, 48, .06)
        ring(g, 2.42, 2.0, .26, "wbrass", M @ T(0, 0, .82), 48, .03); ring(g, 2.42, 2.0, .26, "wbrass", M @ T(0, 0, -.82), 48, .03)
        for sd in (1, -1):
            prism(g, [(0, -.7), (3.0, -.35), (4.6, .25), (4.6, .65), (2.6, .55), (0, .7)], .8, "iron", M @ T(sd * 1.6, -.2, 0) @ R("x", math.pi / 2) @ (np.eye(4) if sd > 0 else R("y", math.pi)), .06)
        box(g, .5, .16, 2.0, "energy", M @ T(0, -2.12, 0), .03)
        prism(g, [(-.9, 0), (.9, 0), (.4, -1.5), (-.4, -1.5)], .7, "iron", M @ T(0, -1.7, 0) @ np.eye(4), .05) if i % 2 else None
    lathe(g, [(1.0, -28), (1.0, 28)], "steel", T(0, Y, 0), 24)
    OUT["ribs"] = (g, np.eye(4))
    # Innenschale
    s = Mesh(); zz = np.linspace(-.985, .955, 40) * .178 * SCALE; prof = [(float(prof_r(z, .985)), z) for z in zz]
    lathe(s, prof, "shellin", None, 120, sy=.9, edge=False); robot.cut(s, R("x", math.pi / 2), 17.6, 0)
    s.f = [q[::-1] for q in s.f]; 
    for z in np.arange(-24, 25, 3.5):                  # Plattenstoesse
        r = float(prof_r(z, .982)); P = [(r * math.sin(a), -.9 * r * math.cos(a), z) for a in np.linspace(0, TAU, 121)[:-1]]
        P = [p for p in P if not (p[1] < 0 and math.hypot(p[0], p[2]) < 18.4)]
        if len(P) == 120: tube(s, P, .10, "rust", None, 6, closed=True)
    OUT["shellin"] = (s, np.eye(4))
    # Iris-Fassung
    f = Mesh(); M = T(0, IRIS_Y, 0) @ R("x", math.pi / 2)      # lokale z -> -y (aussen)
    lathe(f, [(14.6, -3.2), (14.6, -1.0), (14.3, -.75), (14.3, .75), (14.6, 1.0), (14.6, 5.2), (15.4, 5.8), (18.4, 5.8), (18.4, 4.9), (17.4, 4.6), (17.4, .8), (18.6, .8), (18.6, -.8), (17.6, -1.0), (17.6, -2.6), (18.4, -3.0), (18.4, -3.8), (15.0, -3.8), (14.6, -3.2)], "iron", M, 144, .06)
    for zz_, rr in ((-3.82, 16.6), (5.82, 16.9)):
        for i in range(48): bolt(f, .22, "steel", M @ R("z", i * TAU / 48) @ T(rr, 0, zz_) @ (R("x", math.pi) if zz_ < 0 else np.eye(4)))
    ring(f, 15.72, 15.52, .10, "energy", M @ T(0, 0, -3.84), 144, .01); ring(f, 17.9, 17.7, .10, "energy", M @ T(0, 0, -3.84), 144, .01); ring(f, 14.66, 14.54, .25, "energy", M @ T(0, 0, -2.2), 144, .02); ring(f, 15.9, 15.7, .12, "energy", M @ T(0, 0, 5.84), 144, .01)
    for i in range(24): box(f, 1.7, .9, .5, "wbrass", M @ R("z", (i + .5) * TAU / 24) @ T(16.7, 0, -3.9), .06)
    OUT["iris_static"] = (f, np.eye(4))
    b = Mesh(); iris_big(b); OUT["irisblade"] = (b, None)


def iris_big(ms):
    Rp, n = IRIS_RP, IRIS_N; d = TAU / n * 1.42; tilt = .055; t = .16
    P = [(-Rp * 1.004, 0)] + [(-Rp + Rp * 1.03 * math.cos(a), Rp * 1.03 * math.sin(a)) for a in np.linspace(0, d, 7)] + [(-Rp + Rp * .55 * math.cos(d), Rp * .55 * math.sin(d))]
    M = R("x", tilt); prism(ms, P, t, "irisbronze", M, .03, 0)
    prism(ms, [(-Rp * .985, .08), (-.6, .08), (-.6, .62), (-Rp * .93, .62)], t * 2.6, "iron", M, .03, 0)
    for s in (1, -1): prism(ms, [(-Rp * .93, .28), (-1.2, .28), (-1.2, .40), (-Rp * .915, .40)], .05, "energy", M @ T(0, 0, s * t * 1.32), .008, 0)
    for k in range(1, 5):
        r = Rp * (.22 + .17 * k); a = np.linspace(.09, d * .8, 9)
        for s in (1, -1): tube(ms, [(-Rp + r * math.cos(x), r * math.sin(x), s * t * .55) for x in a], .055, "iron", M, 6)
    for k in range(22):
        for s in (1, -1): rivet(ms, .075, "steel", M @ T(-Rp * .92 + k * .70, .20, s * t * 1.3) @ (np.eye(4) if s > 0 else R("x", math.pi)))
    lathe(ms, [(0, -.55), (.7, -.55), (.7, .55), (0, .55)], "wbrass", None, 32, .05)


# ------------------------------------------------------------------ Hintergrund
def background(OUT, INST):
    """INST: Liste (Meshname, Matrix, Drehzahl) fuer Hintergrundraeder."""
    kinds = {"g0": gear(1, 40, .16, "iron", "wbrass", 6), "g1": gear(1, 28, .20, "verdigris", "wbrass", 5), "g2": gear(1, 60, .12, "iron", "wbrass", 8), "g3": gear(1, 18, .30, "wbrass", "iron", 4)}
    for k, m in kinds.items(): OUT[k] = (m, None)
    N_ = {"g0": 40, "g1": 28, "g2": 60, "g3": 18}; g = Mesh(); r = np.random.RandomState(21)
    def train(c0, ax, seq, w0, start):
        """Kaemmende Kette: seq=[(Typ, Radius, Winkel)], alle in einer Ebene; Zahnzahlen ~ Radius, damit Module passen."""
        c = np.array(c0, float); B = frame(ax); pr = None; a = 0.0
        for i, (k, R_, ang) in enumerate(seq):
            if pr is not None:
                d = pr[1] + R_; c = c + B[:3, 0] * d * math.cos(ang) + B[:3, 1] * d * math.sin(ang); a = phase_mesh(pr[1], pr[2], pr[0], N_[k], ang); w0 = -w0 * pr[0] / N_[k]
            M = B.copy(); M[:3, 3] = c; INST.append((k, M @ R("z", a) @ S(R_), M, w0, a, R_)); pr = (N_[k], R_, a)
            rod(g, c - B[:3, 2] * R_ * .45, c + B[:3, 2] * R_ * .45, .09 * R_, "steel", 16)
            for s in (1, -1): bar(g, c + B[:3, 2] * s * R_ * .3, c + B[:3, 2] * s * R_ * .3 + np.array([0, 0, -R_ * 2.2]), .16 * R_, .08 * R_, "iron", .01 * R_)
    # Radien im Verhaeltnis der Zahnzahlen -> gleicher Modul
    q = lambda k, m: (k, N_[k] * m / 2)
    train((-19, -9, 6), (0, 1, 0), [(*q("g0", .15), 0), (*q("g3", .15), -.3), (*q("g2", .15), -1.2), (*q("g3", .15), .2)], .30, 1)
    train((-21, -12, -5), (.35, 1, 0), [(*q("g2", .17), 0), (*q("g3", .17), .5), (*q("g1", .17), -.6)], -.2, 1)
    train((14, -8, 7), (0, 1, 0), [(*q("g2", .16), 0), (*q("g3", .16), 3.6), (*q("g0", .16), 2.4)], .22, 1)
    train((17, -7, -6), (-.2, 1, 0), [(*q("g0", .22), 0), (*q("g3", .22), 2.6), (*q("g1", .22), 3.9)], -.25, 1)
    train((-9, -11, 13), (0, 1, .1), [(*q("g1", .18), 0), (*q("g3", .18), .4), (*q("g0", .18), -.5), (*q("g3", .18), .6)], .28, 1)
    train((9, -12, 15), (0, 1, 0), [(*q("g0", .19), 0), (*q("g3", .19), -.7)], .3, 1)
    train((-8, -10, -11), (0, 1, -.1), [(*q("g2", .20), 0), (*q("g3", .20), .2), (*q("g1", .20), -.5)], -.2, 1)
    # hintere Haelfte (sichtbar in der Enthuellung)
    train((-13, 15, 5), (0, 1, 0), [(*q("g2", .20), 0), (*q("g3", .20), -.4), (*q("g0", .20), .5)], .24, 1)
    train((12, 16, 8), (0, 1, 0), [(*q("g0", .22), 0), (*q("g3", .22), 3.4), (*q("g1", .22), 2.2)], -.26, 1)
    train((-12, 14, -8), (0, 1, 0), [(*q("g1", .24), 0), (*q("g3", .24), .3), (*q("g2", .20), -.4)], .22, 1)
    train((13, 13, -7), (0, 1, 0), [(*q("g2", .22), 0), (*q("g3", .22), 2.9)], -.2, 1)
    # waagerechte Grossraeder an der Herzsaeule (Blick in den Abgrund)
    for z, R_, k, w in ((-6.2, 3.4, "g0", .3), (-11.5, 5.2, "g2", -.2), (-17.5, 7.0, "g2", .13), (-23.5, 9.0, "g2", -.09)):
        M = T(0, 0, z); INST.append((k, M @ S(R_), M, w, 0, R_))
        for i in range(5):
            a = i * TAU / 5 + z; R2 = R_ * N_["g3"] / N_[k]; ang = a; c = np.array([(R_ + R2) * math.cos(a), (R_ + R2) * math.sin(a), z]); M2 = T(*c); a2 = phase_mesh(R_, 0, N_[k], N_["g3"], a)
            if i % 2 == 0: INST.append(("g3", M2 @ R("z", a2) @ S(R2), M2, -w * N_[k] / N_["g3"], a2, R2)); rod(g, c + (0, 0, 1.2), c + (0, 0, -7), .09 * R2, "iron", 14)
    # Rohre und Leitungen
    for i in range(26):
        z = r.uniform(-18, 18); a = r.uniform(.5, 2.2) * r.choice([1, -1]); rr = float(prof_r(z)) - 2.2; p = np.array([rr * math.sin(a), .9 * rr * math.cos(a), z]); L = r.uniform(4, 14)
        P = catmull([p, p + (0, 0, L * .4), p * np.array([.93, .93, 1]) + (0, 0, L * .55), p * np.array([.93, .93, 1]) + (0, 0, L)], 5); P = P[P[:, 2] < 22]
        if len(P) < 4: continue
        R0 = r.uniform(.12, .32); m = ("rust", "verdigris", "iron")[i % 3]; tube(g, P, R0, m, None, 14)
        for j in range(0, len(P) - 1, 5): cyl(g, R0 * 1.45, R0 * .55, "iron", frame(P[min(j + 1, len(P) - 1)] - P[j], pos=P[j]), 18, .02)
    for i in range(30):                                # grosse Kabelbuendel
        a, b = r.uniform(-1, 1, 3), r.uniform(-1, 1, 3); A = np.array([a[0] * 22, r.choice([-1, 1]) * r.uniform(9, 19), 14 + a[2] * 6]); B_ = A * np.array([.5, 1, 1]) + (b[0] * 12, b[1] * 5, b[2] * 6)
        if abs(A[1]) < 8 or abs(B_[1]) < 6: continue
        for k in range(3): cable(g, A + r.normal(0, .2, 3), B_ + r.normal(0, .3, 3), r.uniform(2, 6), r.uniform(.03, .075), "rubber", 22)
    link = Mesh(); chainlink(link, .20, .13, .024, "chain", None, 4, 6)
    for i in range(16):                                # haengende Ketten
        x, y = r.uniform(-22, 20), r.choice([-1, 1]) * r.uniform(6, 15); z1 = 22; n = int(r.uniform(60, 130)); s = r.uniform(1.0, 2.0)
        for k in range(n): g.join(link, T(x + .05 * math.sin(k * .15 + i), y, z1 - k * .20 * s) @ R("z", (k % 2) * math.pi / 2) @ S(s))
    # Plattformen mit Gelaendern an den Waenden: Massstab
    for i, (x, y, z, w) in enumerate(((-17, -13, -1.5, 5), (15, -13, 1.5, 6), (-15, 12, 0, 6), (16, 11, 3, 5), (10, -16, -9, 5), (-10, -17, 6.5, 4), (4, 19, -4, 8), (-6, 18, 9, 5))):
        box(g, w, 1.5, .08, "tread", T(x, y, z), .01); box(g, w, .12, .3, "iron", T(x, y - .75, z - .1), .01); box(g, w, .12, .3, "iron", T(x, y + .75, z - .1), .01)
        for sgn in (-.7, .7):
            for u in np.arange(-w / 2, w / 2 + .1, .8): rod(g, (x + u, y + sgn, z), (x + u, y + sgn, z + .62), .02, "iron", 6)
            for h in (.33, .62): rod(g, (x - w / 2, y + sgn, z + h), (x + w / 2, y + sgn, z + h), .014, "iron", 6)
        for u in np.arange(0, 10, .22): rod(g, (x + w / 2 - .4, y + .9, z - u), (x + w / 2, y + .9, z - u), .014, "iron", 5)
        for q in (0, .4): rod(g, (x + w / 2 - q, y + .9, z), (x + w / 2 - q, y + .9, z - 10), .02, "iron", 6)
        lathe(g, [(0, 0), (.10, 0), (.13, .05), (.13, .26), (.06, .33), (0, .33)], "lampglass", T(x, y, z + 1.0), 20, .01); rod(g, (x, y, z + 1.3), (x, y, z + 3), .02, "iron", 6)
    OUT["bg_static"] = (g, np.eye(4))


def foreground():
    """Vorbeiziehende Elemente auf der Kameraseite (Parallaxe)."""
    g = Mesh(); link = Mesh(); chainlink(link, .20, .13, .024, "chain", None, 6, 8)
    for x, y, s in ((-20.3, 2.15, .8), (-4.35, 2.1, .8)):
        for k in range(int(26 / s / .2)): g.join(link, T(x + .03 * math.sin(k * .2), y, 13 - k * .20 * s) @ R("z", (k % 2) * math.pi / 2) @ S(s))
    for x, y in ((-16.2, 2.55),):
        tube(g, [(x, y, -30), (x, y, 24)], .16, "verdigris", None, 24)
        for z in np.arange(-9, 9, 2.1):
            lathe(g, [(0, -.07), (.26, -.07), (.26, .07), (0, .07)], "iron", T(x, y, z), 32, .012)
            for i in range(8): bolt(g, .022, "steel", T(x, y, z) @ R("z", i * TAU / 8) @ T(.215, 0, .07))
    return g


SIBS = [dict(x=-20.9, y=-.52, yaw=.35, kind=0), dict(x=-15.4, y=-.50, yaw=-.25, kind=1), dict(x=-3.55, y=-.50, yaw=.5, kind=0)]


def sib_pose(q, wake=0.0, t=0.0):
    """Schlafende Geschwister: zusammengesunken sitzend/kniend; wake 0..1 hebt den Kopf."""
    k = q["kind"]; w = wake; yaw = math.pi + q["yaw"] if False else q["yaw"]
    p = dict(pos=(q["x"], q["y"], FLOOR + .125), yaw=math.pi + yaw, pitch=0, sp_pitch=.42 - .34 * w, sp_roll=(.12, -.16, .05)[k] * (1 - .6 * w), hd_pitch=.62 - .80 * w, hd_roll=(.22, -.25, .1)[k] * (1 - .8 * w), hd_yaw=(.1, -.2, .3)[k] * (1 - w),
             iris=.12 + .5 * w, lidU=.95 - .95 * w, lidL=.5 - .5 * w, earL=(1.0 - .8 * w, 1.75 - 1.3 * w), earR=(1.1 - .9 * w, 1.6 - 1.1 * w), armL=(.55, .22, .5, 0), armR=(.45, .25, .6, 0), key=t * 2.0 * w)
    Y = R("z", p["yaw"]); b = np.array(p["pos"])
    for s, sd in ((1, "L"), (-1, "R")):
        f = b + Y[:3, :3] @ np.array([s * .12, -.235, 0]); f[2] = FLOOR + robot.ANK; p["foot" + sd] = T(*f) @ Y; p["knee" + sd] = (s * .35, -.6, 1)
    return p


def build_all():
    OUT, INST = {}, []
    OUT["gantry"] = (gantry(), np.eye(4)); OUT["rails"] = (rails(), np.eye(4)); OUT["nest"] = (nest(), np.eye(4)); OUT["flora"] = (flora(), np.eye(4)); OUT["fore"] = (foreground(), np.eye(4))
    mechanism(OUT); heart(OUT); ribcage(OUT); background(OUT, INST)
    l = Mesh(); chainlink(l, .115, .075, .0135, "chain", None, 6, 8); OUT["link"] = (l, None)
    return OUT, INST
