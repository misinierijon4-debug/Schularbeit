"""robot.py - "OHM", der kleine Waechter. Dasselbe Bauteil- und Gelenkmodell traegt auch die Geschwister und den Titanen.

Ruhelage: Blick nach -Y, oben +Z, links +X. Hoehe ~1.03 Einheiten (ohne Spross).
build()  -> {Teil: kit.Mesh} in Gelenkkoordinaten
solve(p) -> {Teil: 4x4-Weltmatrix}, Zweiknochen-IK fuer Arme/Beine, echte Kolbenstangen.
"""
import math
import numpy as np
from .kit import *

UA, FA = .168, .160            # Ober-/Unterarm
TH, SH = .158, .158            # Ober-/Unterschenkel
ANK = .055                     # Knoechelhoehe
HIP = np.array([.088, 0, 0]); SHO = np.array([.192, .0, .088])
TORSO0 = np.array([0, 0, .235]); NECK = np.array([0, -.004, .172]); HEAD0 = np.array([0, 0, .118])
EYE = np.array([0, -.112, .012]); EAR = np.array([.138, .012, .070]); SPROUT = np.array([.035, .035, .128])
F = R("x", math.pi / 2)        # lokale z-Achse -> -Y (Achse der Linse/Bullaugen)


def shell_profile(R0, H, p, grooves=(), taper=0.0, z0=-1, z1=1, k=22, g=.0035, gw=.004):
    """Gewoelbtes Blechprofil r(z) mit eingeschnittenen Fugen."""
    f = lambda z: R0 * max(0, 1 - abs(z / H) ** p) ** (1 / p) * (1 - taper * z / H)
    zs = list(np.sin(np.linspace(math.asin(z0), math.asin(z1), k)) * H); pts = [(f(z), z) for z in zs]
    for q in grooves:
        pts = [a for a in pts if abs(a[1] - q) > gw * 1.6]
        pts += [(f(q) , q - gw), (f(q) - g, q - gw * .55), (f(q) - g, q + gw * .55), (f(q), q + gw)]
    pts.sort(key=lambda a: a[1])
    return pts


def iris_blade(ms, Rp, n, t, mat, over=.45, tilt=.10, lip=None, tipcut=.004):
    """Lamelle: Drehpunkt im Ursprung; geschlossen zeigt die Kante zum Zentrum (-x)."""
    d = TAU / n * (1 + over); k = 5
    P = [(-Rp - tipcut * Rp, -.0)]
    P += [(-Rp + Rp * 1.05 * math.cos(a), Rp * 1.05 * math.sin(a)) for a in np.linspace(0, d, k)]
    P += [(-Rp + Rp * .55 * math.cos(d), Rp * .55 * math.sin(d))]
    M = R("x", tilt)
    prism(ms, P, t, mat, M, min(t * .3, .004 * Rp * 4), 0)
    if lip:
        L = Rp * .93
        prism(ms, [(-Rp * .97, .012 * Rp), (-Rp + L, .012 * Rp), (-Rp + L, .05 * Rp), (-Rp * .92, .05 * Rp)], t * 1.7, lip, M, t * .2, 0)
    return ms


def iris_mats(Rp, n, alpha, base):
    """Weltmatrizen der Lamellen; alpha=0 zu, oeffnet auf Radius Rp*sin(alpha)."""
    return [base @ R("z", i * TAU / n) @ T(Rp) @ R("z", -alpha) for i in range(n)]


NB = 9; EYE_RP = .066          # Augen-Iris


def build(detail=1, mats=None, titan=False):
    m_ = dict(A="enamel", B="enamel2", C="copper", BR="brass", ST="steel", RB="rubber", DK="dark", EYE="eye", CORE="core", CH="chrome", LENS="lens")
    m_.update(mats or {}); A, B, C, BR, ST, RB, DK = (m_[k] for k in ("A", "B", "C", "BR", "ST", "RB", "DK"))
    n = 56; P = {}

    # ------------------------------------------------------------ Becken
    g = P["pelvis"] = Mesh()
    lathe(g, [(0, -.045), (.05, -.045), (.082, -.02), (.088, .012), (.07, .035), (0, .035)], DK, None, n, .005, sy=.86)
    ring(g, .092, .07, .014, BR, T(0, 0, .012), n, .003)
    for s in (1, -1):
        cyl(g, .030, .034, ST, T(s * .078, 0, 0) @ R("y", math.pi / 2), 24, .004)
    for i in range(3):          # Faltenbalg der Taille
        P[f"waist{i}"] = w = Mesh(); r = .064 + .006 * (i == 1)
        lathe(w, [(.045, -.013), (r - .008, -.011), (r, 0), (r - .008, .011), (.045, .013)], RB, None, 36)

    # ------------------------------------------------------------ Rumpf
    g = P["torso"] = Mesh()
    prof = shell_profile(.196, .178, 2.7, (-.088, .098), .10, -.985, .94, 26)
    lathe(g, prof, A, None, 96, 0, sy=.90); cut(g, T(0, -.118, -.002) @ F, .101)
    lathe(g, [(.196, -.0), (.2005, .004), (.2005, .016), (.196, .020)], B, T(0, 0, -.118), 72, .001, sx=.905, sy=.905 * .9)
    lathe(g, [(.0, .150), (.078, .150), (.088, .162), (.084, .174), (.055, .178), (0, .178)], BR, None, 48, .003)
    # Bullauge in der Brust (Sitz des Herzens)
    P0 = T(0, -.118, -.002) @ F
    if not titan: lathe(g, [(.104, 0), (.104, .058), (.110, .062), (.110, .074), (.094, .080), (.084, .074), (.084, .046), (0, .046)], BR, P0, 56, .003)
    for i in range(0 if titan else 10): bolt(g, .0052, ST, P0 @ R("z", i * TAU / 10) @ T(.1015, 0, .0745))
    for i in range(8):
        iris_blade(g, .084, 8, .0024, ST, .4, .07) if False else None
    if not titan: cyl(g, .012, .012, m_["CORE"], P0 @ T(0, 0, .0475), 24, .002)
    for i in range(0 if titan else 8):
        b = Mesh(); iris_blade(b, .086, 8, .0022, DK, .35, .06, BR); g.join(b, iris_mats(.086, 8, math.radians(9), P0 @ T(0, 0, .055))[i])
    # Schultersockel, Rippen, Entlueftung, Nieten
    for s in (1, -1):
        MS = T(s * .158, 0, .088) @ R("y", s * math.pi / 2)
        lathe(g, [(.0, 0), (.060, 0), (.060, .010), (.050, .022), (.0, .022)], BR, MS, 36, .003)
        for i in range(6): rivet(g, .0045, ST, MS @ R("z", i * TAU / 6) @ T(.054, 0, .012))
        for i in range(4):
            z = -.052 + i * .016; a = math.radians(38); r = .19 * (1 - (abs(z) / .178) ** 2.7) ** (1 / 2.7)
            box(g, .046, .006, .007, RB, R("z", s * a if s > 0 else -a) @ T(s * r * .0, 0, 0) @ R("z", 0) @ T(0, r * .93, z) , .0015)
    for i in range(26):
        a = i * TAU / 26
        if abs(math.sin(a) + 1) < .22: continue
        for z, rr in ((.112, .1645), (-.103, .1905)):
            rivet(g, .0042, ST, T(rr * math.cos(a), .9 * rr * math.sin(a), z) @ frame((math.cos(a), math.sin(a), .25 if z > 0 else -.1)))
    # Rueckenplatte mit Schluesselbuchse
    MB = T(0, .150, -.005) @ R("x", -math.pi / 2)
    lathe(g, [(0, 0), (.062, 0), (.062, .018), (.040, .026), (0, .026)], C, MB, 40, .003)
    for i in range(6): rivet(g, .005, ST, MB @ R("z", i * TAU / 6) @ T(.052, 0, .02))
    # Tragehaken + Kabel vom Ruecken zum Hals
    tube(g, catmull([(.05, .13, .10), (.075, .165, .13), (.06, .13, .175), (.035, .07, .18)], 7), .0065, RB, None, 8)
    tube(g, catmull([(-.06, .13, .08), (-.09, .16, .12), (-.07, .12, .175), (-.04, .06, .18)], 7), .0065, C, None, 8)

    g = P["key"] = Mesh()       # Aufziehschluessel
    cyl(g, .010, .075, ST, T(0, 0, .035), 16, .002)
    for s in (1, -1):
        torus(g, .026, .0068, BR, T(s * .031, 0, .078) @ R("x", math.pi / 2), 28, 10)
    box(g, .020, .012, .03, BR, T(0, 0, .072), .003)

    # ------------------------------------------------------------ Hals
    for i in range(4):
        P[f"neck{i}"] = w = Mesh()
        lathe(w, [(.030, -.010), (.050, -.0085), (.057, 0), (.050, .0085), (.030, .010)], RB if i % 2 == 0 else DK, None, 36)

    # ------------------------------------------------------------ Kopf
    g = P["head"] = Mesh()
    prof = [(0, -.108), (.085, -.108), (.118, -.100), (.142, -.075), (.150, -.045), (.1535, -.030), (.1495, -.028), (.1495, -.022), (.1545, -.020),
            (.156, .010), (.154, .038), (.150, .040), (.150, .046), (.1525, .048), (.143, .075), (.124, .099), (.092, .118), (.05, .129), (0, .132)]
    lathe(g, prof, A, None, 96, 0, sy=.93); cut(g, T(*EYE) @ F, .097)
    lathe(g, [(.05, -.122), (.075, -.120), (.080, -.112), (.075, -.105), (0, -.105)], DK, None, 40, .002)
    ME = T(*EYE) @ F            # Objektiv
    lathe(g, [(.100, -.06), (.100, .030), (.104, .034), (.104, .050), (.098, .056), (.086, .056), (.082, .050), (.082, .012), (0, .012)], DK, ME, 64, .0025)
    ring(g, .1075, .095, .014, BR, ME @ T(0, 0, .040), 64, .003)
    ring(g, .0875, .079, .006, m_["CH"], ME @ T(0, 0, .0545), 64, .0015)
    cyl(g, .034, .004, m_["EYE"], ME @ T(0, 0, .0145), 40, .001)       # Augenlicht hinter der Iris
    ring(g, .060, .050, .004, m_["EYE"], ME @ T(0, 0, .0135), 48, .001)
    ring(g, .046, .036, .008, ST, ME @ T(0, 0, .016), 48, .001)
    ring(g, .083, .0565, .0025, DK, ME @ T(0, 0, .0395), 64, .001)      # Blendenring verdeckt die Lamellenlager
    for i in range(9): rivet(g, .0026, BR, ME @ R("z", i * TAU / 9) @ T(.072, 0, .041))
    for i in range(12): rivet(g, .0032, BR, ME @ R("z", i * TAU / 12) @ T(.0905, 0, .056))
    for s in (1, -1):           # Lidlager
        MP = T(EYE[0] + s * .103, EYE[1], EYE[2]) @ R("y", s * math.pi / 2)
        lathe(g, [(0, -.01), (.024, -.01), (.024, .020), (.017, .026), (0, .026)], ST, MP, 28, .003)
        bolt(g, .007, BR, MP @ T(0, 0, .025))
    for s in (1, -1):           # Ohrsockel
        MQ = T(s * EAR[0], EAR[1], EAR[2]) @ R("y", s * math.radians(62))
        lathe(g, [(0, -.03), (.030, -.03), (.030, .002), (.022, .010), (0, .010)], BR, MQ, 28, .003)
    MS = T(-.098, -.098, .078) @ R("z", -.55) @ F  # kleines Hilfsauge
    lathe(g, [(0, -.03), (.021, -.03), (.021, .022), (.015, .024), (.015, .014), (0, .014)], DK, MS, 28, .002)
    lathe(g, dome_pts(.0155, .007, 5, .017), m_["LENS"], MS, 24)
    cyl(g, .007, .004, m_["EYE"], MS @ T(0, 0, .0155), 16, .001)
    for i in range(22):
        a = i * TAU / 22
        if math.sin(a) < -.55: continue
        rivet(g, .0040, ST, T(.1525 * math.cos(a), .93 * .1525 * math.sin(a), -.052) @ frame((math.cos(a), math.sin(a), -.12)))
    # Wartungsklappe am Hinterkopf
    for z in (-.004, .010, .024): box(g, .07, .008, .006, RB, T(0, .142, z), .0015)
    lathe(g, [(0, .120), (.034, .120), (.030, .133), (0, .136)], "rust" if not titan else A, T(SPROUT[0], SPROUT[1], 0), 28, .002)

    g = P["lens"] = Mesh(); lathe(g, dome_pts(.081, .017, 7), m_["LENS"], None, 56)
    g = P["blade"] = Mesh(); iris_blade(g, EYE_RP, NB, .0010, DK, .42, .045, ST)

    def lid(t0, t1, r, th, mat, lam=80):
        g = Mesh(); a = np.radians(np.linspace(t0, t1, 15)); b = np.radians(np.linspace(-lam, lam, 25)); V = []
        for rr in (r, r - th):
            for x in a:
                for y in b:
                    # Kugelstueck, seitlich leicht abgeflacht
                    V.append((rr * math.sin(y), -rr * math.cos(y) * math.cos(x), rr * math.cos(y) * math.sin(x)))
        na, nb = 15, 25; f, e = [], []; o = na * nb
        for i in range(na - 1):
            for j in range(nb - 1):
                q = (i * nb + j, i * nb + j + 1, (i + 1) * nb + j + 1, (i + 1) * nb + j)
                f.append(q); e.append(0); f.append(tuple(x + o for x in reversed(q))); e.append(0)
        for i in range(na - 1):
            for j in (0, nb - 1):
                q = (i * nb + j, (i + 1) * nb + j, (i + 1) * nb + j + o, i * nb + j + o); f.append(q if j == 0 else q[::-1]); e.append(1)
        for j in range(nb - 1):
            for i in (0, na - 1):
                q = (i * nb + j, i * nb + j + o, i * nb + j + 1 + o, i * nb + j + 1); f.append(q if i == 0 else q[::-1]); e.append(1)
        g.add(V, f, mat, e)
        x = np.radians(t0 if abs(t0) < abs(t1) else t1)      # Wulst an der Lidkante
        tube(g, [((r - th / 2) * math.sin(y), -(r - th / 2) * math.cos(y) * math.cos(x), (r - th / 2) * math.cos(y) * math.sin(x)) for y in b], .0045, BR, None, 8)
        return g
    P["lidU"] = lid(40, 128, .1185, .005, B); P["lidL"] = lid(-42, -112, .1165, .005, B)

    # ------------------------------------------------------------ Ohren (Kupferblatt mit Rippe)
    for s, nme in ((1, "earL"), (-1, "earR")):
        g = P[nme] = Mesh(); L = .215; k = 16; V, f, e = [], [], []
        w = lambda t: .044 * (math.sin(math.pi * min(1, t * .93 + .07) ** .75)) ** .8 + .004
        ys = np.linspace(-1, 1, 9)
        for side in (1, -1):
            for t in np.linspace(0, 1, k):
                for y in ys:
                    c_ = .013 * (1 - y * y) * (1 - .4 * t) + side * .0018
                    V.append((c_ * s + s * .03 * t * t, y * w(t), .018 + t * L))
        nb = 9; o = k * nb
        for i in range(k - 1):
            for j in range(nb - 1):
                q = (i * nb + j, i * nb + j + 1, (i + 1) * nb + j + 1, (i + 1) * nb + j)
                f += [q if s > 0 else q[::-1], tuple(x + o for x in (q[::-1] if s > 0 else q))]; e += [0, 0]
        for i in range(k - 1):
            for j in (0, nb - 1):
                q = (i * nb + j, i * nb + j + o, (i + 1) * nb + j + o, (i + 1) * nb + j); f.append(q if (j == 0) == (s > 0) else q[::-1]); e.append(1)
        q = [((k - 1) * nb + j) for j in range(nb)]; f += [(q[j], q[j + 1], q[j + 1] + o, q[j] + o) for j in range(nb - 1)]; e += [1] * (nb - 1)
        g.add(V, f, C, e)
        tube(g, [(s * (.013 * (1 - .4 * t) + .001 + .03 * t * t), 0, .018 + t * L * .95) for t in np.linspace(0, 1, 12)], .0042, C, None, 8, scale=np.linspace(1.2, .4, 12))
        for t in (.25, .45, .65):
            for q in (1, -1):
                tube(g, [(s * (.013 * (1 - (u * .8) ** 2) * (1 - .4 * t) + .001 + .03 * t * t), q * u * w(t) * .82, .018 + (t + u * .13) * L) for u in np.linspace(0, 1, 6)], .0022, C, None, 6)
        sphere(g, .021, ST, None, 20, 10); cyl(g, .012, .03, BR, T(0, 0, .018), 16, .003)

    # ------------------------------------------------------------ Arme
    for s, sd in ((1, "L"), (-1, "R")):
        g = P["uarm" + sd] = Mesh()
        sphere(g, .041, C, None, 28, 14)
        lathe(g, [(0, -.022), (.030, -.030), (.030, -.040), (.019, -.046), (.019, -.112), (.028, -.118), (.028, -.134), (.0, -.134)][::-1], ST, None, 28, .003)
        lathe(g, [(.026, -.104), (.0315, -.100), (.0315, -.062), (.026, -.058)], A, None, 28, .002)
        for x in (.021, -.021): box(g, .008, .030, .052, DK, T(x, 0, -.150), .003)
        cyl(g, .0175, .060, BR, T(0, 0, -UA) @ R("y", math.pi / 2), 24, .003)
        for x in (.031, -.031): bolt(g, .0065, ST, T(x, 0, -UA) @ R("y", math.copysign(math.pi / 2, x)))
        box(g, .016, .016, .014, BR, T(0, -.030, -.052), .003)

        g = P["farm" + sd] = Mesh()
        cyl(g, .0235, .030, ST, R("y", math.pi / 2), 28, .004)
        lathe(g, [(0, -.150), (.022, -.150), (.034, -.140), (.0405, -.118), (.040, -.075), (.0365, -.0735), (.0365, -.070), (.0395, -.0685), (.031, -.040), (.018, -.026), (.012, -.012), (0, -.012)], A, None, 36, .001)
        lathe(g, [(.036, -.143), (.0405, -.140), (.0405, -.126), (.036, -.123)], BR, None, 36, .002)
        cyl(g, .017, .016, ST, T(0, 0, -.153), 20, .002)
        box(g, .014, .018, .014, BR, T(0, -.034, -.060), .003)
        for i in range(5): rivet(g, .0030, ST, R("z", i * TAU / 5 + .3) @ T(.0385, 0, -.082) @ R("y", math.pi / 2))
        # Kolben
        for q, w_ in (("up", "uarm"), ("lo", "farm")): pass
        g = P["apB" + sd] = Mesh(); cyl(g, .0085, .058, DK, T(0, 0, .034), 16, .002); cyl(g, .0100, .010, BR, T(0, 0, .062), 16, .002); sphere(g, .008, ST, None, 12, 8)
        g = P["apM" + sd] = Mesh(); cyl(g, .0069, .058, ST, T(0, 0, .034), 16, .001); cyl(g, .0080, .007, BR, T(0, 0, .0625), 16, .001)      # Zwischenstufe des Teleskopzylinders
        g = P["apR" + sd] = Mesh(); cyl(g, .0050, .070, m_["CH"], T(0, 0, .036), 12, .001); sphere(g, .008, ST, None, 12, 8)

        g = P["hand" + sd] = Mesh()
        sphere(g, .0175, BR, None, 20, 10)
        lathe(g, [(0, -.058), (.026, -.056), (.032, -.044), (.030, -.022), (.018, -.012), (0, -.012)], DK, None, 28, .003, sy=.62, sq=2.6)
        lathe(g, [(.0, .0), (.017, 0), (.015, .004), (0, .005)], RB, T(0, -.019, -.036) @ F, 20)
        for x in (-.017, .017): cyl(g, .0088, .016, ST, T(x, 0, -.056) @ R("y", math.pi / 2), 16, .002)
        cyl(g, .0088, .016, ST, T(s * -.028, -.004, -.030) @ R("x", math.pi / 2), 16, .002)
        for k_ in ("f1", "f2", "th"):
            g = P[k_ + "a" + sd] = Mesh(); cyl(g, .0075, .036, A, T(0, 0, -.019), 16, .003); sphere(g, .0090, ST, T(0, 0, -.038), 14, 8); sphere(g, .0085, ST, None, 12, 8)
            g = P[k_ + "b" + sd] = Mesh(); lathe(g, [(0, -.038), (.0055, -.036), (.0085, -.028), (.0085, -.008), (.006, -.004), (0, -.004)], RB, None, 16, .002)

    # ------------------------------------------------------------ Beine
    for s, sd in ((1, "L"), (-1, "R")):
        g = P["thigh" + sd] = Mesh()
        sphere(g, .040, C, None, 28, 14)
        lathe(g, [(0, -.128), (.022, -.128), (.030, -.118), (.0365, -.085), (.0365, -.060), (.033, -.058), (.033, -.054), (.0355, -.052), (.030, -.030), (.018, -.020), (0, -.020)], A, None, 32, .001)
        for x in (.022, -.022): box(g, .009, .034, .050, DK, T(x, 0, -.140), .003)
        cyl(g, .020, .064, BR, T(0, 0, -TH) @ R("y", math.pi / 2), 28, .003)
        for x in (.033, -.033): bolt(g, .0075, ST, T(x, 0, -TH) @ R("y", math.copysign(math.pi / 2, x)))
        box(g, .016, .018, .016, BR, T(0, .034, -.060), .003)
        lathe(g, [(0, 0), (.024, 0), (.018, .010), (0, .012)], B, T(0, -.020, -TH) @ F, 24, .002)     # Kniescheibe

        g = P["shinA" + sd] = Mesh()                 # Zylinder
        cyl(g, .025, .032, ST, R("y", math.pi / 2), 28, .004)
        lathe(g, [(0, -.080), (.017, -.080), (.017, -.040), (.026, -.034), (.026, -.026), (.012, -.018), (0, -.018)], DK, None, 28, .002)
        box(g, .014, .020, .016, BR, T(0, .030, -.040), .003)
        g = P["shinB" + sd] = Mesh()                 # Tauchrohr + Knoechel (Ursprung Knoechel)
        cyl(g, .0115, .110, m_["CH"], T(0, 0, .055), 20, .002)
        lathe(g, [(0, .012), (.029, .012), (.029, .020), (.024, .024), (0, .024)], BR, None, 28, .002)
        sphere(g, .019, ST, None, 20, 10)
        g = P["spring" + sd] = Mesh(); spring(g, .0225, .0038, 1.0, 5, ST, S(1, 1, 1)) if False else None
        t = np.linspace(0, 1, 5 * 14 + 1)
        tube(g, np.stack([.0225 * np.cos(t * 5 * TAU), .0225 * np.sin(t * 5 * TAU), t * .098], 1), .0036, C, None, 7)
        g = P["lpB" + sd] = Mesh(); cyl(g, .0088, .056, DK, T(0, 0, .034), 16, .002); cyl(g, .0105, .010, BR, T(0, 0, .061), 16, .002); sphere(g, .0085, ST, None, 12, 8)
        g = P["lpR" + sd] = Mesh(); cyl(g, .0052, .070, m_["CH"], T(0, 0, .036), 12, .001); sphere(g, .0085, ST, None, 12, 8)

        g = P["foot" + sd] = Mesh()                  # Ursprung Knoechel, Sohle bei -ANK
        def shoe(y0, y1, w0, w1, r=10):
            pts = [(-w0, y0), (w0, y0), (w1, y1), (-w1, y1)]; return pts
        q = [(.030 * math.cos(a) * 1.55, .018 + .044 * math.sin(a)) for a in np.linspace(0, math.pi, 9)]
        out = [(-.0465, -.050), (.0465, -.050)] + q
        prism(g, out, .014, RB, T(0, 0, -ANK + .007), .003, 0)
        prism(g, [(x * .95, y * .97) for x, y in out], .022, B, T(0, 0, -ANK + .025), .007, 0)
        lathe(g, [(.040, 0), (.034, .012), (.022, .020), (0, .022)], A, T(0, .004, -ANK + .036), 32, .002, sy=1.1)
        cyl(g, .013, .098, ST, T(0, -.050, -ANK + .018) @ R("y", math.pi / 2), 18, .003)
        for x in (-.030, .030): bolt(g, .0055, ST, T(x, .036, -ANK + .036))
        g = P["toe" + sd] = Mesh()                   # Ursprung Zehengelenk
        q = [(.0465 * math.cos(a), -.028 + .034 * math.sin(a)) for a in np.linspace(-math.pi, 0, 11)]
        out = [(.0465, .0), (-.0465, .0)] + q
        prism(g, out, .012, RB, T(0, 0, -.012), .003, 0)
        prism(g, [(x * .95, y * .96) for x, y in out], .020, A, T(0, 0, .004), .007, 0)
        for x in (-.016, .016): box(g, .006, .050, .006, BR, T(x, -.030, .0145), .0015)

    # ------------------------------------------------------------ Spross (organisch)
    if not titan:
        rs = np.random.RandomState(5)
        g = P["mossclump"] = Mesh()
        for i in range(150):
            a, r = rs.rand() * TAU, .034 * math.sqrt(rs.rand()); h = .010 + .012 * rs.rand() * (1 - r / .05)
            b0 = np.array([r * math.cos(a), r * math.sin(a), -.002]); d = np.array([.4 * math.cos(a) * r / .03, .4 * math.sin(a) * r / .03, 1]) + rs.normal(0, .25, 3)
            grass(g, b0, norm(d) * h, .0022, "moss", rs)
        for i in range(5):
            g = P[f"stem{i}"] = Mesh(); L = .030; r0 = .0042 - .0005 * i
            lathe(g, [(0, -.002), (r0, 0), (r0 - .0005, L), (0, L + .002)], "stem", None, 10)
            if i == 2: leaf_mesh(g, .070, .034, "leaf", T(0, 0, .02) @ R("z", .6) @ R("x", -1.05))
            if i == 3: leaf_mesh(g, .060, .030, "leaf", T(0, 0, .02) @ R("z", 3.4) @ R("x", -.95))
            if i == 4:
                leaf_mesh(g, .044, .022, "leaf", T(0, 0, .024) @ R("z", 1.9) @ R("x", -.75)); leaf_mesh(g, .036, .018, "leaf", T(0, 0, .026) @ R("z", 4.9) @ R("x", -.5))
        for i in range(6):
            g = P[f"petal{i}"] = Mesh(); leaf_mesh(g, .034, .021, "petal", None, .35)
        g = P["pistil"] = Mesh(); sphere(g, .0075, "eye", None, 14, 8)
    return P


def cut(ms, M, r, z0=-.02):
    """Entfernt Schalenflaechen innerhalb eines Zylinders (Achse = lokale z von M): Oeffnung fuer Objektiv/Bullauge."""
    V = ms.verts(); I = np.linalg.inv(M); W = V @ I[:3, :3].T + I[:3, 3]
    inside = (np.hypot(W[:, 0], W[:, 1]) < r) & (W[:, 2] > z0)
    k = [i for i, q in enumerate(ms.f) if not all(inside[list(q)])]
    ms.f = [ms.f[i] for i in k]; ms.m = [ms.m[i] for i in k]; ms.e = [ms.e[i] for i in k]


def grass(ms, p, d, w, mat, rs):
    """Dreikantiger Halm."""
    x = norm(np.cross(d, rs.normal(0, 1, 3))) * w; y = norm(np.cross(d, x)) * w
    ms.add([p + x, p - .5 * x + .87 * y, p - .5 * x - .87 * y, p + d], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], mat)


def leaf_mesh(ms, L, W, mat, M=None, curl=.25, k=8):
    """Blatt entlang +z, Mittelrippe gefaltet, Spitze gebogen."""
    V, f = [], []; ys = (-1, -.5, 0, .5, 1)
    for t in np.linspace(0, 1, k):
        w = W * .5 * math.sin(math.pi * (t * .94 + .04) ** .8) ** .9 + .0004
        for y in ys: V.append((y * w, -(abs(y) ** 1.3) * w * .55 + curl * L * t * t + .0, t * L * (1 - .1 * t)))
    for i in range(k - 1):
        for j in range(4): f.append((i * 5 + j, i * 5 + j + 1, i * 5 + j + 6, i * 5 + j + 5))
    ms.add(V, f, mat, None, M)
    return ms


# ==================================================================== Pose
def ik(A_, B_, a, b, pole, yflip=1.0, lo=.05):
    """Zweiknochen-IK. Rueckgabe: Gelenkframes (lokal -z entlang Knochen, x = Scharnierachse), Ende."""
    A_, B_ = np.asarray(A_, float), np.asarray(B_, float); d = B_ - A_; L = np.linalg.norm(d)
    Lc = min(max(L, abs(a - b) + lo * a), (a + b) * .9995); u = d / max(L, 1e-9)
    pole = np.asarray(pole, float); p = pole - u * np.dot(pole, u); p = norm(p) if np.linalg.norm(p) > 1e-5 else norm(np.cross(u, (1, 0, 0)))
    c = (a * a + Lc * Lc - b * b) / (2 * a * Lc); s = math.sqrt(max(0, 1 - c * c))
    E = A_ + (u * c + p * s) * a; W = A_ + u * Lc
    x = np.cross(p * yflip, -u)
    def fr(o, dirn):
        z = -norm(dirn); y = np.cross(z, x); m = np.eye(4); m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = x, y, z, o; return m
    return fr(A_, E - A_), fr(E, W - E), E, W


def aim(a, b, ref):
    return frame(np.asarray(b) - np.asarray(a), ref, a)


def euler(y=0, p=0, r=0):
    """Gieren (z), Nicken (x, + = nach vorn/unten), Rollen (y)."""
    return R("z", y) @ R("x", p) @ R("y", r)


DEF = dict(
    pos=(0, 0, .345), yaw=0., pitch=0., roll=0.,
    sp_pitch=0., sp_roll=0., sp_yaw=0.,
    hd_yaw=0., hd_pitch=0., hd_roll=0., hd_up=0.,
    iris=.55, lidU=0., lidL=0., lid_roll=0.,
    earL=(.35, .5), earR=(.35, .5),        # (nach hinten kippen, nach aussen kippen)
    key=0., stem=None, bloom=0.,
    handL=None, handR=None,                # Welt-4x4 der Hand (Handgelenk) oder None -> FK
    armL=(0.1, .18, .35, 0.), armR=(0.1, .18, .35, 0.),   # Schulter vor, abspreizen, Ellenbogen, Verdrehung
    poleL=(.45, 1, -.45), poleR=(-.45, 1, -.45),
    curlL=.35, curlR=.35,
    footL=None, footR=None, toeL=0., toeR=0.,
    kneeL=(.10, -1, 0), kneeR=(-.10, -1, 0),
)


def solve(p, stand=None):
    """p: Pose-dict -> {Teil: 4x4}. Alles in Weltkoordinaten."""
    q = dict(DEF); q.update(p); O = {}
    B = T(*q["pos"]) @ euler(q["yaw"], q["pitch"], q["roll"]); O["pelvis"] = B
    Ts = B @ T(0, 0, .040) @ euler(q["sp_yaw"], q["sp_pitch"], q["sp_roll"]) @ T(0, 0, TORSO0[2] - .040)
    O["torso"] = Ts
    base, top = B @ T(0, 0, .035), Ts @ T(0, 0, -.165)
    for i in range(3): O[f"waist{i}"] = lerpm(base, top, (i + .5) / 3)
    O["key"] = Ts @ T(0, .160, -.005) @ R("x", -math.pi / 2) @ R("z", q["key"])
    nk = Ts @ T(*NECK); H = nk @ T(0, 0, .030 + q["hd_up"]) @ euler(q["hd_yaw"], q["hd_pitch"], q["hd_roll"]) @ T(*HEAD0)
    O["head"] = H; hb = H @ T(0, 0, -.116)
    for i in range(4): O[f"neck{i}"] = lerpm(nk, hb, (i + .35) / 3.6)
    E = H @ T(*EYE)
    O["lens"] = E @ F @ T(0, 0, .050)
    amax = math.radians(58)
    for i, m in enumerate(iris_mats(EYE_RP, NB, amax * np.clip(q["iris"], .02, 1), E @ F @ T(0, 0, .030))): O[f"blade{i}"] = m
    O["lidU"] = E @ R("y", q["lid_roll"]) @ R("x", q["lidU"]); O["lidL"] = E @ R("x", -q["lidL"])
    for s, sd in ((1, "L"), (-1, "R")):
        bk, ou = q["ear" + sd]
        O["ear" + sd] = H @ T(s * EAR[0], EAR[1], EAR[2]) @ R("y", s * ou) @ R("x", -bk) @ T(0, 0, .012)
    # Spross
    M = H @ T(*SPROUT); O["mossclump"] = M @ T(0, 0, .004)
    st = q["stem"] if q["stem"] is not None else [(0.05, 0.03)] * 5
    M = M @ T(0, 0, .004)
    for i in range(5):
        M = M @ R("x", st[i][0]) @ R("y", st[i][1]); O[f"stem{i}"] = M; M = M @ T(0, 0, .030)
    bl = q["bloom"]; sc = max(1e-3, min(1.0, bl * 1.6)) * (1 + .85 * min(1.0, bl))
    for i in range(6): O[f"petal{i}"] = M @ R("z", i * TAU / 6) @ T(0, -.004, 0) @ R("x", .1 + 1.15 * bl) @ S(sc)
    O["pistil"] = M @ T(0, 0, .004) @ S(sc)
    # Arme
    for s, sd in ((1, "L"), (-1, "R")):
        sh = (Ts @ np.array([s * SHO[0], SHO[1], SHO[2], 1]))[:3]
        if q["hand" + sd] is None:
            fw, ab, el, tw = q["arm" + sd]
            U = Ts @ T(s * SHO[0], SHO[1], SHO[2]) @ R("x", -fw) @ R("y", -s * ab) @ R("z", s * tw)
            Fm = U @ T(0, 0, -UA) @ R("x", -el); W = Fm @ T(0, 0, -FA) @ R("x", -.12)
        else:
            Hm = q["hand" + sd]; pole = Ts[:3, :3] @ np.asarray(q["pole" + sd], float)
            U, Fm, Ep, Wp = ik(sh, Hm[:3, 3], UA, FA, pole, 1.0); W = Hm.copy(); W[:3, 3] = Wp
        O["uarm" + sd], O["farm" + sd], O["hand" + sd] = U, Fm, W
        a = (U @ np.array([0, -.034, -.052, 1]))[:3]; b = (Fm @ np.array([0, -.040, -.060, 1]))[:3]; ref = U[:3, 0]
        O["apB" + sd] = aim(a, b, ref); O["apR" + sd] = aim(b, a, ref)
        O["apM" + sd] = O["apB" + sd] @ T(0, 0, max(0.0, float(np.linalg.norm(b - a)) - .128))        # faehrt erst aus, wenn die Stange am Anschlag ist
        c = q["curl" + sd]
        for k_, x, sp in (("f1", -.017, -.10), ("f2", .017, .10)):
            a_ = W @ T(x, 0, -.056) @ R("y", sp * (1 - c) * 1.6) @ R("x", -(.05 + 1.15 * c)); O[k_ + "a" + sd] = a_
            O[k_ + "b" + sd] = a_ @ T(0, 0, -.038) @ R("x", -(.1 + 1.2 * c))
        c = q.get("thumb" + sd, c)
        a_ = W @ T(-s * .030, -.004, -.030) @ R("y", s * (1.05 - .35 * c)) @ R("x", -(.25 + 1.0 * c)); O["tha" + sd] = a_
        O["thb" + sd] = a_ @ T(0, 0, -.038) @ R("y", -s * (.25 + .5 * c)) @ R("x", -.5 * c)
    # Beine: Federbein taucht ein, wenn der Abstand kleiner wird
    for s, sd in ((1, "L"), (-1, "R")):
        hp = (B @ np.array([s * HIP[0], 0, 0, 1]))[:3]
        Fm = q["foot" + sd]
        if Fm is None: Fm = B @ T(s * HIP[0], 0, 0); Fm = T(hp[0], hp[1], ANK) @ R("z", q["yaw"])
        an = Fm[:3, 3]; pole = R("z", q["yaw"])[:3, :3] @ np.asarray(q["knee" + sd], float)
        L = np.linalg.norm(an - hp); mx = TH + SH
        comp = .018 * np.clip((mx * .97 - L) / (mx * .35), 0, 1)
        Tm, Sm, K, An = ik(hp, an, TH, SH - comp, pole, -1.0)
        O["thigh" + sd], O["shinA" + sd] = Tm, Sm
        A2 = Sm.copy(); A2[:3, 3] = An; O["shinB" + sd] = A2
        # Feder zwischen Teller (z=-.034) und Knoechelteller (z=.020)
        h = max(.02, np.linalg.norm(An - K) - .034 - .022)
        sp = A2 @ T(0, 0, .022) @ S(1, 1, h / .098); O["spring" + sd] = sp
        Ft = Fm.copy(); Ft[:3, 3] = An; O["foot" + sd] = Ft
        O["toe" + sd] = Ft @ T(0, -.050, -ANK + .018) @ R("x", -q["toe" + sd])
        a = (Tm @ np.array([0, .038, -.060, 1]))[:3]; b = (Sm @ np.array([0, .034, -.040, 1]))[:3]; ref = Tm[:3, 0]
        O["lpB" + sd] = aim(a, b, ref); O["lpR" + sd] = aim(b, a, ref)
    return O


def lerpm(A, B, t):
    m = np.eye(4); x = A[:3, :3] * (1 - t) + B[:3, :3] * t
    u, _, v = np.linalg.svd(x); m[:3, :3] = u @ v; m[:3, 3] = A[:3, 3] * (1 - t) + B[:3, 3] * t
    return m


def mesh_of(part):
    return "blade" if part.startswith("blade") else part
