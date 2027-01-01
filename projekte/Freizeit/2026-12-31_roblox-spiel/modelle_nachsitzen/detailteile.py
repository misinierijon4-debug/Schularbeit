"""Baut die Einrichtung für die Räume von „Roans Nachsitzen“ (alles, was Räume bewohnt aussehen lässt).

Start: python modelle_nachsitzen/detailteile.py modelle_nachsitzen/Detailteile.glb [Funktion ...]
Namen bestehen nur aus Buchstaben, weil src/server/Ausstattung.luau Ziffern am Ende abschneidet.
Alles ist selbst berechnet; die Bilder stammen aus zeichnungen.py und roanbilder.py.
"""
import sys

import bpy  # noqa: F401  muss vor mathutils geladen werden
import schulteile
from werkzeug3d import *  # noqa: F403

zz = random.uniform


# ---------- Kleine Helfer ----------
def drehkoerper(profil, m=Matrix(), n=24, idx=0, falten=None, zu=True):
    """Gedrehte Form aus (Radius x, Radius y, Höhe); falten(winkel, stufe 0..1) verschiebt den Radius."""
    bm = bmesh.new()
    ringe = []
    for i, (a, b, h) in enumerate(profil):
        st = i / (len(profil) - 1)
        kreis = []
        for k in range(n):
            w = 2 * PI * k / n
            f = falten(w, st) if falten else 0
            kreis.append(bm.verts.new(m @ Vector(((a + f) * math.cos(w), (b + f) * math.sin(w), h))))
        ringe.append(kreis)
    for a, b in zip(ringe, ringe[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if zu:
        bm.faces.new(ringe[0])
        bm.faces.new(ringe[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return mat_idx(objekt("t", bm), idx)


def klecks(r, m=Matrix(), idx=0, zacken=7, wild=0.35, dicke=0.03, tropfen=10, n=44):
    """Unregelmäßiger Fleck mit ausgefransten Armen und einzelnen Tropfen drumherum (flach auf z = 0)."""
    ph = [zz(0, 6.3) for _ in range(4)]
    bm = bmesh.new()

    def scheibe(mx, my, rad, nn, form):
        mitte = bm.verts.new(m @ Vector((mx, my, dicke)))
        innen, aussen = [], []
        for k in range(nn):
            w = 2 * PI * k / nn
            q = rad * form(w)
            innen.append(bm.verts.new(m @ Vector((mx + q * 0.86 * math.cos(w), my + q * 0.86 * math.sin(w), dicke))))
            aussen.append(bm.verts.new(m @ Vector((mx + q * math.cos(w), my + q * math.sin(w), 0))))
        for k in range(nn):
            j = (k + 1) % nn
            bm.faces.new((mitte, innen[k], innen[j]))
            bm.faces.new((innen[k], aussen[k], aussen[j], innen[j]))

    def form(w):
        arm = max(0, math.sin(zacken * w + ph[0])) ** 3 * (0.6 + 0.6 * math.sin(2 * w + ph[1]))
        return 0.72 + wild * arm + 0.12 * math.sin(3 * w + ph[2]) + 0.07 * math.sin(5 * w + ph[3])

    scheibe(0, 0, r, n, form)
    for _ in range(tropfen):
        w, d, t = zz(0, 6.3), zz(1.05, 1.9) * r, zz(0.03, 0.11) * r
        scheibe(d * math.cos(w), d * math.sin(w), t, 8, lambda a, w=w: 1 + 0.5 * abs(math.cos(a - w)) ** 4)
    return mat_idx(objekt("t", bm), idx)


def knuelle(r, m, idx):
    o = kugel(r, Matrix(), 9, idx)
    for v in o.data.vertices:
        v.co *= 1 + zz(-0.24, 0.16)
    o.data.transform(m)
    return o


def papier(w, h, m, idx=0, rolle=0.12, seg=5):
    """Blatt mit hochgebogener Ecke, Bild nach vorn."""
    a, b = zz(0.5, 1.2), zz(0.3, 1.0)
    return bildflaeche(w, h, m, idx, lambda u, v: rolle * (a * max(0, u - 0.65) ** 2 * 4 * (1 - v) + b * max(0, 0.3 - v) ** 2 * 6 + 0.06 * math.sin(u * 5 + a)), seg, seg)


LIEGEND = R(-PI / 2, 4, "X")  # Bildfläche (vorn) wird zur Oberseite
ROT, BLAU, GELB, GRUEN = "farbe:0.27,0.025,0.02,0.35", "farbe:0.025,0.07,0.2,0.35", "farbe:0.42,0.26,0.03,0.35", "farbe:0.04,0.14,0.06,0.35"
DUNKEL, WEISS = "farbe:0.02,0.02,0.022,0.6", "farbe:0.42,0.41,0.37,0.3"


# ---------- Flur ----------
def spind_beule():
    o = schulteile.schulspind("SpindBeule")
    zusatz(o, "TRIANGULATE")
    aktiv(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    lang = [e for e in bm.edges if e.calc_length() > 1.2]
    bmesh.ops.subdivide_edges(bm, edges=lang, cuts=9, use_grid_fill=True)
    bm.to_mesh(o.data)
    bm.free()
    for v in o.data.vertices:
        for x, z, r, t in ((-0.3, 0.3, 0.95, 0.42), (0.3, -1.4, 0.7, 0.3), (-0.5, -2.7, 0.6, 0.22)):
            d = math.hypot(v.co.x - x, v.co.z - z) / r
            if d < 1:
                v.co.y += t * (1 - d * d) ** 1.5
    return o


def _aufkleber(name):
    def bauen():
        o = schulteile.schulspind(name)
        projiziere(o, (0, 0, 0), (2.04, 6.48))
        return o

    bauen.__name__ = name
    return bauen


def spindinhalt():
    """Inhalt eines offenen Spinds: Fach mit Büchern, Haken mit Jacke, Foto, Brotdose, Turnschuhe."""
    t = [quader(1.72, 1.2, 0.06, T((0, 0.0, 4.9)), 0.01, 0)]
    x = -0.78
    for i in range(6):
        b, h = zz(0.12, 0.26), zz(0.85, 1.2)
        t.append(quader(b, 0.85, h, T((x + b / 2, 0.05, 4.94 + h / 2)) @ R(zz(-0.03, 0.03), 4, "Y"), 0.015, 1 + i % 3))
        x += b + 0.02
    t.append(quader(0.5, 0.7, 0.14, T((0.55, 0, 5.0)) @ R(0.3, 4, "Z"), 0.02, 2))
    t.append(quader(0.44, 0.62, 0.12, T((0.52, 0, 5.14)) @ R(-0.2, 4, "Z"), 0.02, 3))
    t.append(drehkoerper([(0.1, 0.07, 4.5), (0.34, 0.2, 4.2), (0.5, 0.26, 3.8), (0.52, 0.3, 3.0), (0.56, 0.32, 2.2)], T((0.1, 0.25, 0)), 22, 4, lambda w, s: 0.05 * s * math.sin(7 * w)))
    for s in (-1, 1):
        t.append(rohr([(0.1 + s * 0.42, 0.2, 4.0), (0.1 + s * 0.6, 0.1, 3.2), (0.1 + s * 0.55, 0.0, 2.45)], [0.17, 0.15, 0.13], 9, 4))
    t.append(quader(0.75, 0.5, 0.34, T((-0.35, -0.1, 0.2)) @ R(0.2, 4, "Z"), 0.05, 1))
    for s in (0, 1):
        t.append(kapsel(0.35 + s * 0.3, -0.15 + s * 0.1, 0.16, 0.13, 0.36, 0.15, 10, 3))
    t.append(papier(0.62, 0.82, T((-0.45, 0.5, 3.6)) @ R(0.08, 4, "Y"), 5))
    return verbinde("Spindinhalt", t)


def trinkbrunnen():
    """Alter Wandbrunnen: Kachelspiegel, Porzellanbecken, Messinghahn, Abflussrohr."""
    t = []
    for i in range(4):
        for k in range(5):
            if (i, k) != (3, 4):
                t.append(quader(0.66, 0.1, 0.56, T((-1.02 + i * 0.68, -0.05 + zz(-0.012, 0.012), 2.55 + k * 0.58)), 0.02, 0))
    aussen = [(0.45, 0.4, 1.95), (0.85, 0.72, 2.2), (1.1, 0.95, 2.6), (1.16, 1.0, 2.95), (1.06, 0.9, 2.97), (0.95, 0.8, 2.7), (0.6, 0.5, 2.45), (0.1, 0.1, 2.38)]
    t.append(drehkoerper(aussen, T((0, -0.75, 0)), 30, 0))
    t.append(zylinder(0.14, 0.04, T((0, -0.75, 2.42)), 12, 0, None, 2))
    t.append(rohr([(0, -0.1, 3.5), (0, -0.45, 3.56), (0, -0.72, 3.5), (0, -0.8, 3.3)], [0.1, 0.09, 0.08, 0.075], 10, 1))
    t.append(zylinder(0.19, 0.12, T((0, -0.12, 3.5)) @ R(PI / 2, 4, "X"), 14, 0.02, None, 1))
    t.append(zylinder(0.15, 0.2, T((0.55, -0.2, 3.5)) @ R(PI / 2, 4, "X"), 14, 0.02, None, 1))
    t.append(rohr([(0, -0.6, 2.0), (0, -0.6, 1.35), (0, -0.45, 1.15), (0, -0.3, 1.35), (0, -0.05, 1.4)], [0.1] * 5, 10, 1))
    # Kalkspur und ein herausgefallenes Stück Kachel
    t.append(kapsel(0.12, -0.78, 2.5, 0.1, 0.34, 0.03, 8, 3))
    t.append(quader(0.5, 0.35, 0.08, T((0.9, -0.5, 0.05)) @ R(0.4, 4, "Z"), 0.02, 0))
    return verbinde("Trinkbrunnen", t)


def papierkorb():
    schale = [(0.5, 0.5, 0.02), (0.52, 0.52, 0.1), (0.68, 0.68, 1.5), (0.72, 0.72, 1.52), (0.72, 0.72, 1.58), (0.64, 0.64, 1.56), (0.5, 0.5, 0.15)]
    t = [drehkoerper(schale, Matrix(), 22, 0), ring(0.63, 0.025, T((0, 0, 1.0)), 22, 6, 0)]
    for x, y, z, r in ((0.15, 0.1, 1.25, 0.3), (-0.25, 0.05, 1.3, 0.27), (0.05, -0.3, 1.2, 0.26), (0.1, 0.12, 1.66, 0.25), (-0.1, 0.35, 1.2, 0.26), (1.05, -0.3, 0.2, 0.22), (0.75, -0.85, 0.18, 0.2)):
        t.append(knuelle(r, T((x, y, z)), 1))
    t.append(rohr([(-0.3, -0.2, 1.3), (-0.55, -0.35, 1.75), (-0.72, -0.42, 1.6)], [0.05, 0.1, 0.03], 7, 2))
    return verbinde("Papierkorb", t)


def heizkoerper():
    t = []
    for i in range(15):
        x = -2.38 + i * 0.34
        t.append(quader(0.25, 0.46, 2.0, T((x, -0.38, 1.35)), 0.09, 0))
    for z in (0.5, 2.2):
        t.append(zylinder(0.11, 5.1, T((0, -0.38, z)) @ R(PI / 2, 4, "Y"), 10, 0, None, 0))
    t.append(rohr([(2.55, -0.38, 0.5), (2.85, -0.38, 0.5), (2.9, -0.38, 0.0)], [0.08, 0.08, 0.08], 8, 1))
    t.append(zylinder(0.19, 0.3, T((2.72, -0.6, 0.5)) @ R(PI / 2, 4, "X"), 10, 0.03, None, 2))
    for x in (-1.9, 1.9):
        t.append(quader(0.14, 0.4, 0.4, T((x, -0.2, 0.2)), 0.02, 1))
    t.append(kapsel(-0.9, -0.7, 2.35, 0.3, 0.14, 0.07, 10, 3))  # vergessener Handschuh
    for i in range(3):
        t.append(rohr([(-1.0 + i * 0.13, -0.66, 2.33), (-1.0 + i * 0.14, -0.72, 2.0)], [0.055, 0.045], 6, 3))
    return verbinde("Heizkoerper", t)


def _klassenfoto(name):
    def bauen():
        rahmen = [quader(2.66, 0.1, 0.13, T((0, -0.06, s * 0.9)), 0.02, 1) for s in (-1, 1)]
        rahmen += [quader(0.13, 0.1, 1.9, T((s * 1.27, -0.06, 0)), 0.02, 1) for s in (-1, 1)]
        return verbinde(name, [quader(2.5, 0.04, 1.76, T((0, -0.02, 0)), 0, 1), bildflaeche(2.42, 1.72, T((0, -0.045, 0)), 0), *rahmen])

    bauen.__name__ = name.lower()
    return bauen


def _kinderbild(name, kipp):
    def bauen():
        m = R(kipp, 4, "Y")
        t = [papier(2.3, 1.725, m @ T((0, -0.05, 0)), 0, 0.3, 7)]
        for x in (-0.95, 0.95):
            t.append(quader(0.5, 0.01, 0.16, m @ T((x, -0.075, 0.82)) @ R(0.7 * (1 if x < 0 else -1) + zz(-0.2, 0.2), 4, "Y"), 0, 1))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def pinnwand():
    t = [bildflaeche(5.2, 3.9, T((0, -0.1, 0)), 0), quader(5.2, 0.08, 3.9, T((0, -0.05, 0)), 0, 1)]
    for z in (-2.02, 2.02):
        t.append(quader(5.6, 0.2, 0.2, T((0, -0.1, z)), 0.03, 1))
    for x in (-2.7, 2.7):
        t.append(quader(0.2, 0.2, 3.9, T((x, -0.1, 0)), 0.03, 1))
    t.append(papier(0.95, 1.25, T((1.7, -0.13, -0.95)) @ R(0.14, 4, "Y"), 2, 0.5))
    t.append(papier(0.85, 1.1, T((-1.9, -0.13, 0.9)) @ R(-0.1, 4, "Y"), 3, 0.4))
    for x, z, i in ((1.75, -0.4, 4), (-1.9, 1.35, 4), (0.3, 1.4, 4), (-0.6, -1.2, 4)):
        t.append(kugel(0.06, T((x, -0.17, z)), 8, i))
    return verbinde("Pinnwand", t)


def _kleidung(name, laenge, breit, kapuze, knopf):
    def bauen():
        h = laenge
        prof = [(0.1, 0.06, h), (0.3, 0.14, h - 0.12), (0.62 * breit, 0.24, h - 0.42), (0.7 * breit, 0.28, h - 0.95), (0.68 * breit, 0.28, h * 0.5), (0.76 * breit, 0.32, h * 0.2), (0.82 * breit, 0.34, 0)]
        t = [drehkoerper(prof, T((0, -0.38, 0)), 34, 0, lambda w, s: 0.07 * s * math.sin(9 * w + 1.3) + 0.03 * s * math.sin(5 * w))]
        for s in (-1, 1):
            x = s * 0.58 * breit
            t.append(rohr([(x, -0.38, h - 0.5), (x + s * 0.2, -0.42, h - 1.1), (x + s * 0.24, -0.5, h - 1.8), (x + s * 0.18, -0.56, h - 2.35)], [0.2, 0.2, 0.17, 0.18], 12, 0))
            t.append(quader(0.42, 0.06, 0.36, T((s * 0.38 * breit, -0.72, h * 0.3)) @ R(0.06 * s, 4, "Y"), 0.02, 0))
        if kapuze:
            t.append(kapsel(0, -0.5, h - 0.18, 0.36, 0.3, 0.26, 14, 0))
        else:
            for s in (-1, 1):
                t.append(quader(0.14, 0.05, 0.75, T((s * 0.16, -0.62, h - 0.55)) @ R(0.3 * s, 4, "Y") @ R(-0.25, 4, "X"), 0.015, 0))
        for i in range(4):
            t.append(zylinder(0.045, 0.03, T((0.04, -0.72 - 0.015 * i, h - 1.1 - i * h * 0.17)) @ R(PI / 2, 4, "X"), 8, 0, None, 1))
        t.append(quader(0.3, 0.06, 0.4, T((0, -0.03, h + 0.12)), 0.02, 1))
        t.append(rohr([(0, -0.03, h + 0.1), (0, -0.28, h + 0.02), (0, -0.36, h + 0.2)], [0.045] * 3, 7, 1))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def turnbeutel():
    prof = [(0.05, 0.05, 1.75), (0.12, 0.1, 1.55), (0.16, 0.13, 1.45), (0.42, 0.26, 1.2), (0.55, 0.34, 0.7), (0.5, 0.32, 0.25), (0.2, 0.15, 0.0)]
    t = [drehkoerper(prof, T((0, -0.38, 0)), 26, 0, lambda w, s: 0.035 * math.sin(8 * w) * (1 - s))]
    for s in (-1, 1):
        t.append(rohr([(s * 0.1, -0.4, 1.5), (s * 0.2, -0.36, 2.0), (0, -0.16, 2.6)], [0.03] * 3, 6, 1))
        t.append(rohr([(s * 0.14, -0.5, 1.5), (s * 0.25, -0.66, 1.1), (s * 0.2, -0.74, 0.75)], [0.028] * 3, 6, 1))
    t.append(quader(0.5, 0.03, 0.3, T((0, -0.72, 0.72)), 0.01, 2))
    t.append(quader(0.26, 0.06, 0.34, T((0, -0.03, 2.62)), 0.02, 3))
    t.append(rohr([(0, -0.03, 2.6), (0, -0.24, 2.54), (0, -0.28, 2.7)], [0.04] * 3, 7, 3))
    return verbinde("Turnbeutel", t)


def putzeimer():
    """Blecheimer mit Schmutzwasser, Wischmopp an der Wand."""
    schale = [(0.5, 0.5, 0.02), (0.75, 0.75, 1.35), (0.8, 0.8, 1.38), (0.78, 0.78, 1.43), (0.7, 0.7, 1.38), (0.64, 0.64, 1.0), (0.05, 0.05, 1.0)]
    t = [drehkoerper(schale, Matrix(), 24, 0), zylinder(0.66, 0.03, T((0, 0, 1.03)), 20, 0, None, 1)]
    t.append(rohr([(0.78 * math.cos(w), -0.35 * math.sin(w) - 0.1, 1.3 - 0.45 * math.sin(w)) for w in [PI * i / 10 for i in range(11)]], [0.025] * 11, 6, 0))
    t.append(rohr([(1.3, -0.15, 0.55), (1.15, 0.95, 5.6)], [0.07, 0.065], 9, 2))
    t.append(quader(0.5, 0.2, 0.16, T((1.3, -0.17, 0.5)), 0.03, 0))
    for i in range(22):
        w = 2 * PI * i / 22
        r = zz(0.35, 0.62)
        t.append(rohr([(1.3 + 0.15 * math.cos(w), -0.17 + 0.08 * math.sin(w), 0.5), (1.3 + r * 0.6 * math.cos(w), -0.2 + r * 0.6 * math.sin(w), 0.22), (1.3 + r * math.cos(w + 0.2), -0.2 + r * math.sin(w + 0.2), 0.05)], [0.05, 0.05, 0.035], 5, 3))
    return verbinde("Putzeimer", t)


def papierblaetter():
    t = []
    for i, (x, y, w) in enumerate(((-0.9, 0.3, 0.3), (0.3, -0.5, -0.5), (0.9, 0.6, 1.4), (-0.3, 0.9, 2.3), (1.4, -0.6, 0.8), (-1.2, -0.7, -0.2))):
        t.append(papier(0.86, 1.15, T((x, y, 0.03 + i * 0.012)) @ R(w, 4, "Z") @ LIEGEND, i % 2, 0.35))
    t.append(knuelle(0.2, T((0.1, 0.2, 0.18)), 2))
    return verbinde("Papierblaetter", t)


def feuerloescher():
    t = [drehkoerper([(0.36, 0.36, 0.1), (0.42, 0.42, 0.2), (0.42, 0.42, 1.75), (0.34, 0.34, 2.0), (0.14, 0.14, 2.12), (0.12, 0.12, 2.28)], T((0, -0.5, 0)), 22, 0)]
    t.append(quader(0.2, 0.5, 0.09, T((0, -0.62, 2.42)) @ R(0.2, 4, "X"), 0.02, 1))
    t.append(quader(0.18, 0.42, 0.07, T((0, -0.6, 2.28)), 0.02, 1))
    t.append(rohr([(0.1, -0.5, 2.25), (0.42, -0.55, 2.2), (0.55, -0.6, 1.6), (0.48, -0.62, 0.85), (0.42, -0.66, 0.55)], [0.05, 0.05, 0.05, 0.05, 0.08], 8, 1))
    t.append(quader(0.5, 0.02, 0.6, T((0, -0.925, 1.1)), 0, 2))
    t.append(ring(0.43, 0.035, T((0, -0.5, 1.45)), 22, 6, 1))
    t.append(quader(0.5, 0.1, 1.6, T((0, -0.05, 1.2)), 0.02, 1))
    return verbinde("Feuerloescher", t)


def _wandschaden(name, breit, hoch):
    def bauen():
        ph = [zz(0, 6.3) for _ in range(3)]

        def rand(w):
            return 1 + 0.16 * math.sin(3 * w + ph[0]) + 0.1 * math.sin(5 * w + ph[1]) + 0.06 * math.sin(9 * w + ph[2])

        n = 46
        t = []
        bm = bmesh.new()
        kreis = [bm.verts.new((breit / 2 * rand(2 * PI * k / n) * math.cos(2 * PI * k / n), -0.02, hoch / 2 * rand(2 * PI * k / n) * math.sin(2 * PI * k / n))) for k in range(n)]
        bm.faces.new(kreis)
        t.append(mat_idx(objekt("t", bm), 1))
        for z in range(-8, 9):
            for x in range(-6, 7):
                bx, bz = x * 0.72 + (z % 2) * 0.36, z * 0.3
                w = math.atan2(bz / hoch, bx / breit)
                if math.hypot(bx / (breit / 2), bz / (hoch / 2)) < rand(w) - 0.12:
                    t.append(quader(0.66, 0.08, 0.25, T((bx + zz(-0.01, 0.01), -0.05 - zz(0, 0.03), bz)) @ R(zz(-0.02, 0.02), 4, "Y"), 0.02, 0))
        punkte = [(breit / 2 * rand(2 * PI * k / n) * math.cos(2 * PI * k / n), -0.03, hoch / 2 * rand(2 * PI * k / n) * math.sin(2 * PI * k / n)) for k in range(n + 1)]
        t.append(rohr(punkte, [0.045 + 0.05 * abs(math.sin(k * 1.7)) ** 3 for k in range(n)] + [0.045], 5, 2))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def kinderschuhe():
    """Ein Paar kleine Hausschuhe: Kappe aus Stoff, hinten offen mit niedrigem Rand."""

    def halb(y):  # halbe Breite der Sohle
        return 0.19 * max(0.0, 1 - abs((y + 0.02) / 0.52) ** 3.2) ** 0.5 * (1.05 - 0.18 * max(0, y))

    def bahn(reihen):
        bm = bmesh.new()
        netz = [[bm.verts.new(p) for p in r] for r in reihen]
        for r, q in zip(netz, netz[1:]):
            for i in range(len(r) - 1):
                bm.faces.new((r[i], r[i + 1], q[i + 1], q[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        o = mat_idx(objekt("t", bm), 0)
        zusatz(o, "SOLIDIFY", thickness=0.03)
        return o

    t = []
    for s in (-1, 1):
        m = T((s * 0.26, 0, 0)) @ R(s * -0.08, 4, "Z")
        sohle = []
        for z, k in ((0.0, 1.08), (0.07, 1.1)):
            rand = [(halb(y) * k, y * 1.03) for y in np.linspace(-0.535, 0.495, 15)]
            sohle.append([m @ Vector((x, y, z)) for x, y in rand + [(-x, y) for x, y in rand[::-1]]])
        bm = bmesh.new()
        unten, oben = [[bm.verts.new(p) for p in r] for r in sohle]
        n = len(unten)
        for i in range(n):
            bm.faces.new((unten[i], unten[(i + 1) % n], oben[(i + 1) % n], oben[i]))
        bm.faces.new(oben)
        bm.faces.new(unten[::-1])
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        t.append(mat_idx(objekt("t", bm), 1))
        # Kappe: vorn flach, zur Öffnung hin höher
        kappe = [[m @ Vector((0.05 * math.cos(w), -0.525, 0.06)) for w in np.linspace(0, PI, 13)]]
        for y in np.linspace(-0.5, 0.06, 9):
            h = 0.06 + 0.24 * ((y + 0.5) / 0.56) ** 0.55
            kappe.append([m @ Vector((halb(y) * math.cos(w), y, 0.06 + h * math.sin(w))) for w in np.linspace(0, PI, 13)])
        t.append(bahn(kappe))
        # Fersenrand
        rand = [(halb(y), y) for y in np.linspace(-0.02, 0.47, 9)]
        rand = rand + [(-x, y) for x, y in rand[::-1]]
        t.append(bahn([[m @ Vector((x, y, z)) for x, y in rand] for z in (0.05, 0.2)]))
        t.append(quader(0.26, 0.42, 0.02, m @ T((0, 0.2, 0.085)), 0, 2))
    return verbinde("Kinderschuhe", t)


def tuerblatt():
    """Altes Schultürblatt, von beiden Seiten gleich: Glasausschnitt, Füllung, Trittblech, Klinken."""
    t = []
    for x in (-1.66, 1.66):
        t.append(quader(0.58, 0.28, 9.7, T((x, 0, 0)), 0.03, 0))
    for z, h in ((4.55, 0.6), (0.35, 0.7), (-1.05, 0.5), (-4.4, 0.9)):
        t.append(quader(2.8, 0.27, h, T((0, 0, z)), 0.02, 0))
    for z, h in ((-0.35, 1.0), (-2.6, 2.8)):
        t.append(quader(2.8, 0.12, h, T((0, 0, z)), 0, 0))
        for s in (-1, 1):
            t.append(quader(2.3, 0.08, h - 0.4, T((0, s * 0.07, z)), 0.03, 0))
    for s in (-1, 1):
        t.append(quader(3.5, 0.03, 0.95, T((0, s * 0.15, -4.25)), 0.01, 1))
        t.append(quader(0.3, 0.04, 1.1, T((1.64, s * 0.155, -0.75)), 0.01, 2))
        t.append(rohr([(1.64, s * 0.14, -0.6), (1.64, s * 0.34, -0.6), (1.5, s * 0.37, -0.6), (1.1, s * 0.37, -0.62)], [0.055, 0.055, 0.055, 0.045], 8, 2))
        for z in (4.27, 0.7):
            t.append(quader(2.8, 0.05, 0.08, T((0, s * 0.14, z)), 0, 0))
    # Kreuz aus Draht im Fensterausschnitt
    t.append(quader(0.1, 0.1, 3.6, T((0, 0, 2.5)), 0, 0))
    o = verbinde("Tuerblatt", t)
    projiziere(o, (0, 0, -1.2), (5.0, 2.5))
    return o


# ---------- Kunstraum ----------
def _roanbild(name):
    def bauen():
        t = [bildflaeche(2.2, 2.85, T((0, -0.03, 0)), 0), quader(2.2, 0.05, 2.85, T((0, -0.004, 0)), 0.012, 1)]
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def _farbspritzer(name, stuecke):
    def bauen():
        return verbinde(name, [klecks(r, T((x, y, 0.002 * i)) @ R(zz(0, 6), 4, "Z"), idx, random.choice((5, 7, 9)), zz(0.3, 0.75), 0.02 + 0.004 * i, 14) for i, (x, y, r, idx) in enumerate(stuecke)])

    bauen.__name__ = name
    return bauen


def farbverlauf():
    """Farbe an die Wand geworfen: Spritzer und lange Tropfnasen nach unten."""
    m = R(PI / 2, 4, "X")
    t = []
    for x, z, r, i in ((-0.5, 0.6, 0.75, 0), (0.7, 0.2, 0.6, 1), (0.1, 1.2, 0.4, 2)):
        t.append(klecks(r, T((x, 0, z)) @ m, i, 9, 0.8, 0.03, 16))
        for _ in range(6):
            dx, l = zz(-0.6, 0.6) * r, zz(0.5, 2.2)
            t.append(rohr([(x + dx, -0.01, z), (x + dx + zz(-0.03, 0.03), -0.015, z - l * 0.6), (x + dx, -0.02, z - l)], [0.04, 0.025, 0.045], 6, i))
    return verbinde("Farbverlauf", t)


def farbeimer():
    """Umgekippter Farbeimer mit ausgelaufener, halb getrockneter Farbe."""
    m = T((-0.55, 0, 0.46)) @ R(PI / 2 + 0.06, 4, "Y")
    schale = [(0.44, 0.44, -0.55), (0.45, 0.45, 0.5), (0.48, 0.48, 0.53), (0.45, 0.45, 0.56), (0.4, 0.4, 0.5), (0.4, 0.4, -0.45)]
    t = [drehkoerper(schale, m, 22, 0), zylinder(0.38, 0.06, m @ T((0, 0, -0.35)), 18, 0, None, 1)]
    t.append(ring(0.45, 0.03, m @ T((0, 0, 0.15)), 22, 6, 0))
    t.append(klecks(1.25, T((1.1, 0.1, 0)) @ Matrix.Diagonal((1.25, 0.8, 1, 1)), 1, 5, 0.5, 0.05, 12))
    t.append(kapsel(0.1, 0, 0.08, 0.35, 0.3, 0.08, 12, 1))
    t.append(rohr([(0.8, -0.9, 0.1), (1.9, -0.55, 0.12)], [0.045, 0.06], 8, 2))
    t.append(quader(0.34, 0.24, 0.07, T((2.05, -0.5, 0.12)) @ R(0.3, 4, "Z"), 0.02, 1))
    return verbinde("Farbeimer", t)


def trockenregal():
    """Trockenregal: Drahtböden, darauf und darüber hängend nasse Bilder."""
    t = []
    for x in (-1.6, 1.6):
        for y in (-0.95, 0.95):
            t.append(zylinder(0.06, 6.2, T((x, y, 3.1)), 8, 0, None, 0))
    for k in range(8):
        z = 0.5 + k * 0.76
        for y in (-0.95, 0.95):
            t.append(zylinder(0.03, 3.2, T((0, y, z)) @ R(PI / 2, 4, "Y"), 6, 0, None, 0))
        for i in range(9):
            t.append(zylinder(0.016, 1.9, T((-1.4 + i * 0.35, 0, z)) @ R(PI / 2, 4, "X"), 5, 0, None, 0))
        for s in range(2):
            if (k * 2 + s) % 5 == 3:
                continue
            bm_l, zug = 1.75, zz(0.25, 0.55)
            lage = T((-0.75 + s * 1.5 + zz(-0.08, 0.08), -0.15, z + 0.04)) @ R(zz(-0.08, 0.08), 4, "Z")

            def knick(u, v, zug=zug):  # vorderer Rand hängt über die Kante
                return -max(0, zug - v) ** 1.6 * 1.5

            t.append(bildflaeche(1.3, bm_l, lage @ LIEGEND, 1 + (k + s) % 4, knick, 3, 8))
    return verbinde("Trockenregal", t)


def bilderleine():
    """Gespannte Schnur mit sechs trocknenden Kinderbildern: überall derselbe leere Hocker."""
    def durch(x):
        return -0.55 * (1 - (x / 4.6) ** 2)

    t = [rohr([(x, 0, durch(x)) for x in [-4.6 + 9.2 * i / 20 for i in range(21)]], [0.025] * 21, 6, 0)]
    for i in range(6):
        x = -3.7 + i * 1.48
        m = T((x, 0, durch(x) - 0.03)) @ R(zz(-0.07, 0.07), 4, "Y") @ R(zz(-0.12, 0.12), 4, "Z")
        t.append(papier(1.15, 1.53, m @ T((0, -0.02, -0.78)), 1 + (i * 3) % 4, 0.35))
        for dx in (-0.4, 0.4):
            t.append(quader(0.07, 0.09, 0.26, m @ T((dx, -0.03, 0.02)), 0.01, 5))
    return verbinde("Bilderleine", t)


def tonfiguren():
    """Kleine Tonmenschen auf einem Brett. Keiner hat ein Gesicht, alle sehen nach vorn."""
    t = [quader(4.8, 0.95, 0.1, T((0, -0.5, 0.05)), 0.02, 0)]
    for x in (-2.0, 2.0):
        t.append(quader(0.1, 0.7, 0.5, T((x, -0.36, -0.22)), 0.02, 0))
    for i in range(6):
        x, g = -1.95 + i * 0.78, zz(0.85, 1.15) if i != 3 else 1.5
        m = T((x, -0.5, 0.1)) @ R(zz(-0.25, 0.25), 4, "Z") @ Matrix.Diagonal((g, g, g, 1))
        o = [kapsel(0, 0, 0.3, 0.17, 0.14, 0.26, 10), kapsel(0, -0.02, 0.68, 0.13, 0.13, 0.155, 10)]
        for s in (-1, 1):
            o.append(rohr([(s * 0.14, 0, 0.46), (s * 0.24, -0.07, 0.3), (s * 0.16, -0.18, 0.2)], [0.055, 0.05, 0.045], 7))
            o.append(rohr([(s * 0.08, 0, 0.1), (s * 0.1, -0.24, 0.1), (s * 0.11, -0.28, 0.04)], [0.075, 0.065, 0.06], 7))
        figur = verschmelzen("t", o, 0.032, 900, 1, 1)
        rau(figur, 9, 0.016)
        figur.data.transform(m)
        t.append(figur)
    return verbinde("Tonfiguren", t)


def tonkopf():
    """Halb fertige Büste aus Ton: schmales Gesicht, tiefe runde Augen, offener Mund."""
    o = [
        kapsel(0, 0, 1.75, 0.5, 0.56, 0.78, 20),
        kapsel(0, -0.14, 1.25, 0.33, 0.36, 0.36, 16),
        rohr([(0, 0.05, 1.3), (0, 0.06, 0.6)], [0.3, 0.34], 14),
        kapsel(0, 0.04, 0.42, 0.85, 0.42, 0.34, 18),
        kapsel(0, -0.58, 1.7, 0.1, 0.16, 0.27, 10),
        kapsel(0.51, 0.05, 1.7, 0.08, 0.16, 0.2, 10),
        kapsel(-0.51, 0.05, 1.7, 0.08, 0.16, 0.2, 10),
    ]
    k = verschmelzen("t", o, 0.045, 5200, 2, 0)
    for v in k.data.vertices:
        for x, z, r, tief in ((-0.19, 1.9, 0.17, 0.3), (0.19, 1.9, 0.17, 0.3), (0, 1.24, 0.2, 0.26)):
            d = math.hypot(v.co.x - x, (v.co.z - z) * (0.8 if z < 1.5 else 1)) / r
            if d < 1 and v.co.y < 0:
                v.co.y += tief * (1 - d * d)
    rau(k, 7, 0.05)
    t = [k, zylinder(0.62, 0.12, T((0, 0, 0.06)), 20, 0.02, None, 1)]
    t.append(rohr([(0.62, -0.35, 0.2), (0.8, -0.62, 0.16)], [0.035, 0.02], 6, 1))
    for i in range(5):
        t.append(knuelle(zz(0.06, 0.13), T((zz(-0.7, 0.7), zz(-0.65, -0.5), 0.1)), 0))
    return verbinde("Tonkopf", t)


def statue():
    """Mannshohe verhüllte Figur. Unten schauen zwei schwarze Schuhspitzen heraus."""
    prof = [(0.06, 0.06, 6.55), (0.28, 0.3, 6.46), (0.42, 0.45, 6.2), (0.45, 0.48, 5.8), (0.44, 0.44, 5.45), (0.72, 0.5, 5.2), (1.02, 0.56, 4.9), (1.1, 0.6, 4.4), (1.08, 0.66, 3.4), (1.12, 0.78, 2.3), (1.22, 0.95, 1.2), (1.36, 1.1, 0.4), (1.5, 1.22, 0.06)]
    o = drehkoerper(prof, Matrix(), 72, 0, lambda w, s: (s**1.5) * (0.11 * math.sin(9 * w + 2 * math.sin(2 * w)) + 0.05 * math.sin(17 * w + s * 3)), False)
    zusatz(o, "SUBSURF", levels=1)
    for v in o.data.vertices:  # Falten rutschen schräg, Saum ungleichmäßig
        v.co.x += 0.06 * math.sin(v.co.z * 2.1 + v.co.y * 3)
    t = [o]
    t.append(rohr([(0.48 * math.cos(w), 0.47 * math.sin(w), 5.42 + 0.05 * math.sin(3 * w)) for w in [2 * PI * i / 24 for i in range(25)]], [0.035] * 25, 6, 2))
    t.append(rohr([(0.1, -0.5, 5.4), (0.16, -0.62, 4.9), (0.1, -0.68, 4.4)], [0.035, 0.03, 0.03], 6, 2))
    for s in (-1, 1):
        t.append(kapsel(s * 0.38, -1.28, 0.14, 0.2, 0.42, 0.15, 14, 1))
    return verbinde("Statue", t)


def _pinselglas(t, x, y, z, anzahl, mats):
    t.append(drehkoerper([(0.24, 0.24, z), (0.27, 0.27, z + 0.05), (0.27, 0.27, z + 0.62), (0.22, 0.22, z + 0.64), (0.22, 0.22, z + 0.2)], T((x, y, 0)), 16, 0))
    for i in range(anzahl):
        w = 2 * PI * i / anzahl + zz(-0.3, 0.3)
        k, l = zz(0.16, 0.34), zz(1.1, 1.6)
        fuss = Vector((x - 0.1 * math.cos(w), y - 0.1 * math.sin(w), z + 0.15))
        kopf = Vector((x + k * math.cos(w), y + k * math.sin(w), z + l))
        r = (kopf - fuss).normalized()
        t.append(rohr([fuss, kopf], [0.028, 0.035], 6, 1))
        t.append(rohr([kopf, kopf + r * 0.14], [0.045, 0.05], 7, 2))
        t.append(rohr([kopf + r * 0.14, kopf + r * 0.28, kopf + r * 0.42], [0.06, 0.07, 0.015], 7, mats[i % len(mats)]))


def pinselglas():
    t = []
    _pinselglas(t, 0, 0, 0, 7, (3, 4, 5))
    _pinselglas(t, 0.68, 0.12, 0, 4, (4, 3))
    return verbinde("Pinselglas", t)


def malzeug():
    """Farbpalette, ausgedrückte Tuben, Pinsel und ein Lappen."""
    o = drehkoerper([(0.95, 0.68, 0.0), (1.0, 0.72, 0.03), (0.95, 0.68, 0.07)], Matrix(), 28, 0, lambda w, s: 0.09 * math.sin(2 * w) - 0.16 * max(0, math.cos(w + 2.1)) ** 9)
    t = [o]
    for i, (x, y) in enumerate(((-0.6, 0.2), (-0.3, 0.42), (0.1, 0.48), (0.5, 0.36), (0.72, 0.02))):
        t.append(klecks(0.2, T((x, y, 0.06)), 1 + i % 4, 5, 0.4, 0.05, 2, 20))
    for i, (x, y, w) in enumerate(((1.5, 0.2, 0.4), (1.75, -0.35, -0.3), (1.35, -0.7, 1.3), (-1.4, 0.4, 2.2))):
        m = T((x, y, 0.1)) @ R(w, 4, "Z")
        t.append(verbinde("t", [kapsel(0, 0, 0, 0.3, 0.13, 0.09, 10, 5), quader(0.05, 0.3, 0.05, T((-0.32, 0, -0.03)), 0, 5), zylinder(0.05, 0.12, T((0.34, 0, 0)) @ R(PI / 2, 4, "Y"), 8, 0, None, 1 + i % 4), quader(0.24, 0.24, 0.1, T((-0.02, 0, 0.02)), 0.03, 1 + i % 4)]))
        t[-1].data.transform(m)
    for a, b in (((-0.9, -0.75, 0.05), (0.7, -0.95, 0.05)), ((-0.2, -0.3, 0.1), (1.2, -0.5, 0.06))):
        r = (Vector(b) - Vector(a)).normalized()
        t.append(rohr([a, b], [0.03, 0.04], 6, 0))
        t.append(rohr([b, Vector(b) + r * 0.2, Vector(b) + r * 0.34], [0.06, 0.07, 0.015], 7, 2))
    return verbinde("Malzeug", t)


def kunstbecken():
    """Breites Ausgussbecken mit Farbspuren, zwei Hähnen und Abfluss."""
    t = []
    for w, d, h, x, y, z in ((4.4, 0.16, 1.1, 0, -2.0, 2.75), (4.4, 0.14, 1.9, 0, -0.07, 3.15), (0.16, 1.95, 1.1, -2.12, -1.0, 2.75), (0.16, 1.95, 1.1, 2.12, -1.0, 2.75), (4.3, 1.95, 0.14, 0, -1.02, 2.28)):
        t.append(quader(w, d, h, T((x, y, z)), 0.05, 0))
    for x in (-1.0, 1.0):
        t.append(rohr([(x, -0.1, 3.75), (x, -0.5, 3.85), (x, -0.85, 3.8), (x, -0.9, 3.5)], [0.09, 0.08, 0.075, 0.08], 9, 1))
        t.append(quader(0.5, 0.09, 0.09, T((x, -0.3, 4.0)), 0.02, 1))
    t.append(rohr([(0, -1, 2.25), (0, -1, 1.1), (0, -0.7, 0.9), (0, -0.05, 1.0)], [0.12] * 4, 9, 1))
    for x in (-1.9, 1.9):
        t.append(quader(0.16, 1.5, 2.3, T((x, -0.9, 1.15)), 0.02, 2))
    vorn = T((0, -2.09, 3.25)) @ R(PI / 2, 4, "X")
    for x, i in ((-1.5, 3), (-0.9, 4), (0.4, 5), (1.3, 3), (1.65, 4)):
        t.append(klecks(zz(0.14, 0.24), vorn @ T((x, 0, 0)), i, 5, 0.3, 0.02, 3, 18))
        t.append(rohr([(x, -2.09, 3.2), (x + 0.02, -2.1, 3.2 - zz(0.4, 0.9))], [0.05, 0.035], 6, i))
    for x, y, i in ((-0.8, -1.0, 3), (0.5, -1.2, 4), (1.2, -0.8, 5)):
        t.append(klecks(0.42, T((x, y, 2.36)), i, 7, 0.5, 0.02, 5, 26))
    return verbinde("Kunstbecken", t)


def leinwandstapel():
    """Leinwände lehnen mit dem Gesicht zur Wand. Nur die Rückseiten sind zu sehen."""
    t = []
    for i, (w, h, x) in enumerate(((3.2, 3.8, -0.2), (2.6, 3.3, 0.5), (2.9, 2.5, -0.5))):
        m = T((x, -0.25 - i * 0.3, 0)) @ R(-0.14 - 0.02 * i, 4, "X") @ R(zz(-0.03, 0.03), 4, "Y") @ T((0, 0, h / 2 + 0.04))
        t.append(quader(w - 0.1, 0.04, h - 0.1, m @ T((0, 0.05, 0)), 0, 1))
        for s in (-1, 1):
            t.append(quader(0.2, 0.12, h, m @ T((s * (w / 2 - 0.1), 0, 0)), 0.02, 0))
            t.append(quader(w, 0.12, 0.2, m @ T((0, 0, s * (h / 2 - 0.1))), 0.02, 0))
        t.append(quader(0.16, 0.1, h - 0.3, m, 0.02, 0))
    t.append(quader(0.9, 0.015, 0.36, T((-0.55, -1.02, 1.95)) @ R(-0.16, 4, "X"), 0, 2))
    return verbinde("Leinwandstapel", t)


def hocker():
    """Der leere Hocker, den alle gemalt haben."""
    t = [drehkoerper([(0.78, 0.78, 2.28), (0.84, 0.84, 2.34), (0.84, 0.84, 2.46), (0.78, 0.78, 2.5), (0.02, 0.02, 2.47)], Matrix(), 26, 0)]
    for k in range(4):
        w = PI / 4 + k * PI / 2
        t.append(rohr([(0.5 * math.cos(w), 0.5 * math.sin(w), 2.3), (0.82 * math.cos(w), 0.82 * math.sin(w), 0.02)], [0.085, 0.07], 8, 0))
        v = w + PI / 2
        t.append(rohr([(0.7 * math.cos(w), 0.7 * math.sin(w), 0.85), (0.7 * math.cos(v), 0.7 * math.sin(v), 0.85)], [0.05, 0.05], 7, 0))
    for x, y, r, i in ((0.3, 0.25, 0.16, 1), (-0.35, -0.1, 0.12, 2), (0.1, -0.45, 0.1, 3)):
        t.append(klecks(r, T((x, y, 2.475)), i, 5, 0.4, 0.02, 3, 16))
    return verbinde("Hocker", t)


def schuhabdruck():
    """Abdruck eines Männerschuhs in Farbe: Sohle, Absatz, verschmierter Rand."""
    bm = bmesh.new()

    def flaeche(mitte, a, b, n=20, spitz=0.0):
        c = bm.verts.new((mitte[0], mitte[1], 0.02))
        k = [bm.verts.new((mitte[0] + a * math.cos(w) * (1 - spitz * math.sin(w)), mitte[1] + b * math.sin(w), 0.016 + zz(0, 0.004))) for w in [2 * PI * i / n for i in range(n)]]
        for i in range(n):
            bm.faces.new((c, k[i], k[(i + 1) % n]))

    flaeche((0, 0.32), 0.24, 0.5, 22, 0.18)
    flaeche((0, -0.5), 0.19, 0.2)
    for _ in range(6):
        r = zz(0.015, 0.05)
        flaeche((zz(-0.4, 0.4), zz(-0.8, 0.9)), r, r * 1.5, 7)
    return mat_idx(objekt("Schuhabdruck", bm), 0)


# ---------- Naturwissenschaften ----------
def mikroskop():
    t = [quader(0.85, 1.15, 0.16, T((0, 0, 0.08)), 0.05, 0), quader(0.26, 0.3, 0.7, T((0, 0.38, 0.45)), 0.05, 0)]
    t.append(rohr([(0, 0.38, 0.7), (0, 0.55, 1.1), (0, 0.48, 1.55), (0, 0.15, 1.72)], [0.14, 0.13, 0.13, 0.12], 10, 0))
    t.append(quader(0.75, 0.7, 0.07, T((0, -0.05, 0.85)), 0.02, 0))
    t.append(quader(0.5, 0.17, 0.02, T((0, -0.1, 0.9)), 0, 2))
    m = T((0, -0.08, 1.55)) @ R(-0.28, 4, "X")
    t += [zylinder(0.15, 0.9, m @ T((0, 0, 0.25)), 16, 0.02, None, 1), zylinder(0.11, 0.3, m @ T((0, 0, 0.82)), 14, 0.02, None, 0), zylinder(0.19, 0.14, m @ T((0, 0, -0.25)), 16, 0.03, None, 1)]
    for w in (-0.5, 0, 0.5):
        t.append(zylinder(0.055, 0.26, m @ T((0.13 * math.sin(w * 2), 0, -0.4)) @ R(w * 0.7, 4, "Y"), 10, 0.01, None, 1))
    for s in (-1, 1):
        t.append(zylinder(0.16, 0.1, T((s * 0.24, 0.5, 1.2)) @ R(PI / 2, 4, "Y"), 14, 0.02, None, 0))
        t.append(quader(0.05, 0.3, 0.025, T((s * 0.25, -0.1, 0.92)), 0, 1))
    t.append(zylinder(0.2, 0.05, T((0, -0.1, 0.42)) @ R(0.6, 4, "X"), 16, 0.01, None, 1))
    return verbinde("Mikroskop", t)


def waage():
    """Alte Balkenwaage. Sie steht schief, obwohl beide Schalen leer aussehen."""
    k = 0.13
    t = [quader(2.3, 0.85, 0.2, T((0, 0, 0.1)), 0.04, 0), zylinder(0.08, 2.0, T((0, 0, 1.2)), 12, 0.0, 0.06, 1), zylinder(0.2, 0.1, T((0, 0, 0.25)), 16, 0.02, None, 1)]
    t.append(rohr([(-1.0, 0, 2.15 - k), (-0.5, 0, 2.25 - k / 2), (0, 0, 2.28), (0.5, 0, 2.25 + k / 2), (1.0, 0, 2.15 + k)], [0.03, 0.05, 0.075, 0.05, 0.03], 8, 1))
    t.append(kugel(0.1, T((0, 0, 2.36)), 10, 1))
    t.append(rohr([(0, -0.09, 2.2), (0.06, -0.09, 1.3)], [0.02, 0.008], 5, 1))
    t.append(quader(0.5, 0.03, 0.22, T((0, -0.1, 1.28)), 0.01, 2))
    for s in (-1, 1):
        oben = 2.15 + s * k
        unten = oben - 1.3
        for i in range(3):
            w = 2 * PI * i / 3 + 0.5
            t.append(rohr([(s, 0, oben), (s + 0.34 * math.cos(w), 0.34 * math.sin(w), unten)], [0.012, 0.012], 4, 1))
        t.append(drehkoerper([(0.15, 0.15, unten - 0.08), (0.36, 0.36, unten), (0.37, 0.37, unten + 0.02), (0.3, 0.3, unten), (0.05, 0.05, unten - 0.05)], T((s, 0, 0)), 20, 1))
    for i in range(4):
        t.append(zylinder(0.1 - i * 0.018, 0.22 - i * 0.03, T((-0.45 + i * 0.27, -0.28, 0.3)), 12, 0.01, None, 1))
    return verbinde("Waage", t)


def planetenmodell():
    t = [zylinder(0.75, 0.16, T((0, 0, 0.08)), 24, 0.04, None, 0), zylinder(0.07, 2.3, T((0, 0, 1.2)), 12, 0, None, 1), kugel(0.34, T((0, 0, 2.45)), 18, 2)]
    for i, (r, w, k, mat, h) in enumerate(((0.62, 0.4, 0.09, 3, 1.9), (0.9, 2.3, 0.13, 4, 1.72), (1.2, 4.0, 0.15, 5, 1.54), (1.5, 5.3, 0.12, 6, 1.36), (1.95, 1.3, 0.25, 4, 1.18))):
        x, y = r * math.cos(w), r * math.sin(w)
        t.append(rohr([(0, 0, h), (x, y, h), (x, y, 2.35 - k)], [0.03, 0.028, 0.02], 7, 1))
        t.append(zylinder(0.12, 0.07, T((0, 0, h)), 12, 0.01, None, 1))
        t.append(kugel(k, T((x, y, 2.35)), 14, mat))
        if i == 4:
            t.append(ring(0.4, 0.035, T((x, y, 2.35)) @ R(0.35, 4, "X") @ Matrix.Diagonal((1, 1, 0.3, 1)), 26, 6, 1))
    # Ein sechster Arm endet leer
    t.append(rohr([(0, 0, 1.0), (-1.7, 0.9, 1.0), (-1.7, 0.9, 1.7)], [0.03, 0.028, 0.02], 7, 1))
    return verbinde("Planetenmodell", t)


def gashahn():
    t = [zylinder(0.24, 0.08, T((0, 0, 0.04)), 18, 0.02, None, 0), zylinder(0.1, 0.75, T((0, 0, 0.42)), 12, 0, None, 0), kugel(0.16, T((0, 0, 0.82)), 12, 0)]
    for s in (-1, 1):
        t.append(rohr([(0, 0, 0.82), (s * 0.34, 0, 0.84), (s * 0.5, -0.05, 0.76)], [0.065, 0.06, 0.045], 9, 0))
        for i in range(3):
            t.append(ring(0.055, 0.014, T((s * (0.42 + i * 0.05), -0.03, 0.8 - i * 0.02)) @ R(PI / 2, 4, "Y"), 10, 5, 0))
        t.append(quader(0.07, 0.34, 0.05, T((s * 0.24, 0, 0.95)) @ R(0.5 * s, 4, "Z"), 0.015, 1))
    return verbinde("Gashahn", t)


def brenner():
    t = [zylinder(0.36, 0.1, T((0, 0, 0.05)), 20, 0.03, None, 0), zylinder(0.075, 1.0, T((0, 0, 0.6)), 12, 0, None, 1), zylinder(0.12, 0.2, T((0, 0, 0.32)), 14, 0.02, None, 1), zylinder(0.09, 0.08, T((0, 0, 1.08)), 12, 0.01, None, 1)]
    t.append(rohr([(0.08, 0, 0.24), (0.5, 0.05, 0.2), (0.9, 0.35, 0.07), (1.3, 0.2, 0.06), (1.7, 0.45, 0.06)], [0.05] * 5, 8, 2))
    return verbinde("Brenner", t)


def _blatt(bm, fuss, richtung, lang, breit):
    hoch = Vector((0, -0.25, 1)) if abs(richtung.z) < 0.9 else Vector((1, 0, 0))
    quer = richtung.cross(hoch).normalized() * breit
    spitze, mitte = fuss + richtung * lang, fuss + richtung * lang * 0.45 + hoch.normalized() * breit * 0.35
    a, c, l, r = (bm.verts.new(p) for p in (fuss, spitze, mitte + quer, mitte - quer))
    m = bm.verts.new(fuss + richtung * lang * 0.5)
    for f in ((a, l, m), (l, c, m), (c, r, m), (r, a, m)):
        bm.faces.new(f)


def _praeparate(name, sorten):
    def bauen():
        t = []
        for i, s in enumerate(sorten):
            x = (i - 2) * 1.25
            t.append(zylinder(0.43, 0.12, T((x, 0, 1.36)), 18, 0.02, None, 0))
            t.append(quader(0.5, 0.02, 0.26, T((x, -0.445, 0.45)), 0, 1))
            if s == "steine":
                for _ in range(9):
                    t.append(knuelle(zz(0.1, 0.17), T((x + zz(-0.2, 0.2), zz(-0.2, 0.2), zz(0.1, 0.4))), 2))
            elif s in ("farn", "distel"):
                bm = bmesh.new()
                for k in range(7):
                    w = 2 * PI * k / 7 + zz(-0.3, 0.3)
                    p = Vector((x, 0, 0.06))
                    for j in range(7):
                        r = Vector((0.045 * math.cos(w), 0.045 * math.sin(w), 0.16 - j * 0.014))
                        for q in (-1, 1):
                            _blatt(bm, p, (Vector((math.cos(w + q * 1.3), math.sin(w + q * 1.3), 0.3))).normalized(), 0.16 - 0.015 * j, 0.03 if s == "farn" else 0.012)
                        p = p + r
                t.append(mat_idx(objekt("t", bm), 3))
            elif s == "wurzel":
                t.append(rohr([(x, 0, 1.2), (x + 0.03, 0, 0.85), (x - 0.04, 0, 0.55)], [0.07, 0.17, 0.13], 10, 4))
                for k in range(7):
                    w = 2 * PI * k / 7
                    t.append(rohr([(x, 0, zz(0.55, 0.8)), (x + 0.17 * math.cos(w), 0.17 * math.sin(w), 0.4), (x + zz(0.15, 0.3) * math.cos(w + 0.4), 0.25 * math.sin(w + 0.4), 0.08)], [0.06, 0.035, 0.012], 6, 4))
            elif s == "pilz":
                for px, py, h in ((0, 0, 0.75), (0.18, 0.1, 0.5), (-0.17, -0.06, 0.42)):
                    t.append(rohr([(x + px, py, 0.05), (x + px * 1.1, py, h)], [0.05, 0.035], 8, 5))
                    t.append(drehkoerper([(0.02, 0.02, h + 0.16), (0.12, 0.12, h + 0.1), (0.19, 0.19, h - 0.02), (0.04, 0.04, h)], T((x + px * 1.1, py, 0)), 14, 4))
            elif s == "hand":  # eine Hand aus Kreide
                t.append(kapsel(x, 0, 0.5, 0.19, 0.09, 0.22, 12, 5))
                t.append(rohr([(x, 0, 0.05), (x, 0, 0.4)], [0.13, 0.11], 10, 5))
                for k in range(4):
                    fx = x - 0.14 + k * 0.095
                    t.append(rohr([(fx, 0, 0.62), (fx * 1 + (k - 1.5) * 0.015, -0.03, 0.85), (fx + (k - 1.5) * 0.03, -0.08, 1.02 + (0.06 if k in (1, 2) else 0))], [0.043, 0.038, 0.028], 7, 5))
                t.append(rohr([(x + 0.15, 0, 0.45), (x + 0.28, -0.04, 0.62), (x + 0.3, -0.07, 0.75)], [0.05, 0.042, 0.03], 7, 5))
            elif s == "kreide":
                for _ in range(16):
                    t.append(zylinder(0.045, zz(0.25, 0.5), T((x + zz(-0.2, 0.2), zz(-0.2, 0.2), zz(0.12, 0.6))) @ R(zz(0, 3), 4, "X") @ R(zz(0, 3), 4, "Y"), 7, 0, None, 5))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def flaschenreihe():
    t = []
    x = -1.9
    for i in range(8):
        r, h = zz(0.17, 0.27), zz(0.6, 1.05)
        x += r
        prof = [(r * 0.96, r * 0.96, 0), (r, r, 0.04), (r, r, h * 0.68), (r * 0.42, r * 0.42, h * 0.84), (r * 0.42, r * 0.42, h), (r * 0.52, r * 0.52, h + 0.02), (r * 0.5, r * 0.5, h + 0.07)]
        m = T((x, zz(-0.06, 0.06), 0))
        if i == 6:
            m = T((x + 0.15, -0.1, r)) @ R(PI / 2, 4, "Y") @ R(0.4, 4, "X")
        t.append(drehkoerper(prof, m, 16, i % 2))
        t.append(zylinder(r * 0.44, 0.12, m @ T((0, 0, h + 0.1)), 10, 0.02, None, 3))
        t.append(drehkoerper([(r + 0.005, r + 0.005, h * 0.2), (r + 0.005, r + 0.005, h * 0.55)], m, 16, 2, None, False))
        x += r + 0.05 + (0.5 if i == 6 else 0)
    return verbinde("Flaschenreihe", t)


def brandfleck():
    """Verkohlte Stelle mit Strahlen nach außen, wie nach einem Knall."""
    return verbinde("Brandfleck", [klecks(1.5, Matrix(), 1, 13, 0.95, 0.008, 26, 90), klecks(0.95, T((0, 0, 0.006)), 0, 9, 0.6, 0.012, 8, 60)])


def scherben():
    t = [drehkoerper([(0.3, 0.3, 0.0), (0.36, 0.36, 0.08), (0.38, 0.38, 0.28), (0.34, 0.34, 0.27), (0.3, 0.3, 0.06)], T((0.1, 0, 0)), 14, 0, lambda w, s: 0.05 * s * math.sin(5 * w))]
    for _ in range(18):
        bm = bmesh.new()
        k = [Vector((zz(0.06, 0.24) * math.cos(a), zz(0.06, 0.24) * math.sin(a), 0)) for a in (0.2, 2.1, 4.3)]
        m = T((zz(-1.1, 1.1), zz(-0.8, 0.8), 0.04)) @ R(zz(0, 6), 4, "Z") @ R(zz(-0.25, 0.25), 4, "X")
        u, o = [bm.verts.new(m @ p) for p in k], [bm.verts.new(m @ (p + Vector((0, 0, 0.02)))) for p in k]
        bm.faces.new(o)
        bm.faces.new(u[::-1])
        for i in range(3):
            bm.faces.new((u[i], u[(i + 1) % 3], o[(i + 1) % 3], o[i]))
        t.append(mat_idx(objekt("t", bm), 0))
    return verbinde("Scherben", t)


def schutzbrille():
    t = []
    for s in (-1, 1):
        t.append(ring(0.2, 0.045, T((s * 0.26, 0, 0.22)) @ R(PI / 2, 4, "X"), 18, 7, 0))
        t.append(zylinder(0.18, 0.02, T((s * 0.26, 0, 0.22)) @ R(PI / 2, 4, "X"), 16, 0, None, 1))
        t.append(rohr([(s * 0.48, 0.02, 0.24), (s * 0.55, 0.35, 0.12), (s * 0.3, 0.62, 0.05), (0, 0.7, 0.05)], [0.045, 0.035, 0.035, 0.035], 7, 2))
    t.append(quader(0.14, 0.06, 0.07, T((0, 0, 0.25)), 0.02, 0))
    return verbinde("Schutzbrille", t)


def _ranke(name, breit, hoch, zweige):
    def bauen():
        t = []
        bm = bmesh.new()
        for z in range(zweige):
            p = Vector((zz(-0.3, 0.3), -0.1, 0))
            w = PI / 2 + (z - (zweige - 1) / 2) * 1.7 / max(1, zweige - 1)
            punkte = [p.copy()]
            for j in range(26):
                w += zz(-0.3, 0.3)
                p = p + Vector((math.cos(w) * 0.3, zz(-0.05, 0.05), abs(math.sin(w)) * 0.3))
                p.y = min(-0.05, max(-0.35, p.y))
                if abs(p.x) > breit / 2 or p.z > hoch:
                    w = PI - w
                    p.x = max(-breit / 2, min(breit / 2, p.x))
                    if p.z > hoch:
                        break
                punkte.append(p.copy())
                for _ in range(4):
                    a = zz(0, 6.3)
                    l = zz(0.34, 0.7)
                    _blatt(bm, p, Vector((math.cos(a), -0.45, math.sin(a) - 0.3)).normalized(), l, l * 0.38)
            t.append(rohr(punkte, [0.06 * (1 - 0.8 * i / len(punkte)) + 0.01 for i in range(len(punkte))], 6, 0))
        t.append(mat_idx(objekt("t", bm), 1))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def _rolltafel(name, w, h):
    """Aufgehängte Lehrtafel mit Holzstangen, leicht wellig."""
    def bauen():
        t = [bildflaeche(w, h, T((0, -0.12, 0)), 0, lambda u, v: 0.05 * math.sin(v * 5) + 0.04 * math.sin(u * 4 + 1) * (1 - v), 8, 10)]
        for s in (-1, 1):
            t.append(zylinder(0.08, w + 0.4, T((0, -0.12, s * h / 2)) @ R(PI / 2, 4, "Y"), 10, 0, None, 1))
            for x in (-1, 1):
                t.append(kugel(0.11, T((x * (w / 2 + 0.2), -0.12, s * h / 2)), 8, 1))
        for x in (-1, 1):
            t.append(rohr([(x * w * 0.35, -0.12, h / 2), (0, -0.05, h / 2 + 0.55)], [0.02, 0.02], 5, 2))
        return verbinde(name, t)

    bauen.__name__ = name
    return bauen


def mischkessel():
    """Bauchiger Mischkolben auf einem Dreibein; Öffnung oben, innen Ruß."""
    t = []
    for k in range(3):
        w = 2 * PI * k / 3 + PI / 6
        t.append(rohr([(0.55 * math.cos(w), 0.55 * math.sin(w), 0.9), (0.75 * math.cos(w), 0.75 * math.sin(w), 0.02)], [0.04, 0.04], 7, 0))
    t.append(ring(0.55, 0.045, T((0, 0, 0.9)), 26, 7, 0))
    return verbinde("Mischkessel", t)


def tischb():
    return schulteile.schultisch("SchultischB")


def stuhlb():
    return schulteile.schulstuhl("SchulstuhlB")


PAPIER = "farbe:0.5,0.46,0.37,0.9"
TON = "farbe:0.24,0.15,0.1,0.9"
HOLZ = "altholz"
LISTE = [
    (tischb, ("altholz3", "stahl", "papier"), 512),
    (stuhlb, ("altholz3", "stahl"), 512),
    (tuerblatt, ("altholz2", "stahl", "messing"), 512),
    (spind_beule, ("spind_blech", "messing"), 512),
    (_aufkleber("SpindSticker"), ("aufkleber:aufkleber1.png", "messing"), 1024),
    (_aufkleber("SpindStickerB"), ("aufkleber:aufkleber2.png", "messing"), 1024),
    (spindinhalt, ("stahl", "farbe:0.16,0.04,0.035", "farbe:0.05,0.1,0.15", "farbe:0.25,0.2,0.1", "farbe:0.12,0.06,0.05,0.95", "bild:blatt1.jpg"), 512),
    (trinkbrunnen, (WEISS, "messing", DUNKEL, "farbe:0.22,0.13,0.06,0.8"), 512),
    (papierkorb, ("stahl", "papier", "farbe:0.35,0.25,0.05"), 512),
    (heizkoerper, ("farbe:0.3,0.29,0.24,0.5,0.1", "stahl", "messing", "farbe:0.2,0.04,0.04,0.95"), 512),
    *((_klassenfoto(f"Klassenfoto{'AB'[i]}"), (f"bild:klassenfoto{i + 1}.jpg", "altholz"), 768) for i in range(2)),
    *((_kinderbild(f"Kinderbild{'ABCDE'[i]}", k), (f"bild:kind{i + 1}.jpg", "farbe:0.5,0.42,0.24,0.5"), 768) for i, k in enumerate((-0.04, 0.05, -0.02, 0.07, -0.16))),
    (pinnwand, ("bild:pinnwand.jpg", HOLZ, "bild:blatt1.jpg", "bild:blatt2.jpg", ROT), 1024),
    (_kleidung("Jacke", 2.9, 1.0, True, 4), ("farbe:0.2,0.05,0.045,0.95", "messing"), 512),
    (_kleidung("JackeB", 2.6, 0.92, True, 4), ("farbe:0.05,0.085,0.13,0.95", "messing"), 512),
    (_kleidung("Laborkittel", 4.2, 1.15, False, 4), ("farbe:0.46,0.46,0.42,0.95", "stahl"), 512),
    (turnbeutel, ("farbe:0.3,0.25,0.13,0.95", "seil", "papier", "messing"), 512),
    (putzeimer, ("stahl", "farbe:0.03,0.035,0.025,0.1", HOLZ, "seil"), 512),
    (papierblaetter, ("bild:blatt1.jpg", "bild:blatt2.jpg", "papier"), 512),
    (feuerloescher, ("farbe:0.3,0.02,0.015,0.35", DUNKEL, "papier"), 512),
    (_wandschaden("Wandschaden", 3.2, 2.2), ("farbe:0.17,0.07,0.045,0.95", "farbe:0.14,0.13,0.11,0.95", "farbe:0.3,0.28,0.23,0.95"), 512),
    (_wandschaden("WandschadenB", 2.0, 3.0), ("farbe:0.17,0.07,0.045,0.95", "farbe:0.14,0.13,0.11,0.95", "farbe:0.3,0.28,0.23,0.95"), 512),
    (kinderschuhe, ("farbe:0.2,0.045,0.04,0.95", DUNKEL, "farbe:0.35,0.3,0.22,0.95"), 256),
    *((_roanbild(f"Roanbild{'ABCDEFG'[i]}"), (f"bild:roan{i + 1}.jpg", "leinwand"), 1024) for i in range(7)),
    (_farbspritzer("Farbspritzer", ((0, 0, 1.1, 0), (1.3, 0.9, 0.6, 1), (-1.0, 1.1, 0.45, 2), (0.5, -1.3, 0.4, 0))), (ROT, BLAU, GELB), 512),
    (_farbspritzer("FarbspritzerB", ((0, 0, 0.9, 0), (-1.2, 0.3, 0.7, 1), (0.9, -0.8, 0.5, 2), (1.2, 0.8, 0.3, 1))), (BLAU, GELB, GRUEN), 512),
    (_farbspritzer("FarbspritzerC", ((0, 0, 0.5, 0), (0.9, 0.2, 0.32, 0), (-0.7, -0.4, 0.26, 1), (0.1, 0.9, 0.2, 1), (1.7, 0.4, 0.2, 0))), (WEISS, ROT), 512),
    (farbverlauf, (ROT, DUNKEL, BLAU), 512),
    (farbeimer, ("stahl", ROT, HOLZ), 512),
    (trockenregal, ("stahl", "bild:kunst1.jpg", "bild:kunst2.jpg", "bild:kunst3.jpg", "bild:kunst4.jpg"), 1024),
    (bilderleine, ("seil", "bild:kunst1.jpg", "bild:kunst2.jpg", "bild:kunst3.jpg", "bild:kunst4.jpg", HOLZ), 1024),
    (tonfiguren, (HOLZ, TON), 512),
    (tonkopf, (TON, HOLZ), 512),
    (statue, ("farbe:0.38,0.36,0.31,0.95", "farbe:0.012,0.011,0.01,0.25", "seil"), 1024),
    (pinselglas, ("glas_labor", HOLZ, "messing", ROT, BLAU, GELB), 512),
    (malzeug, (HOLZ, ROT, BLAU, GELB, GRUEN, "farbe:0.35,0.35,0.34,0.4,0.6"), 512),
    (kunstbecken, (WEISS, "messing", HOLZ, ROT, BLAU, GRUEN), 512),
    (leinwandstapel, (HOLZ, "leinwand", "papier"), 512),
    (hocker, (HOLZ, ROT, BLAU, GELB), 512),
    (schuhabdruck, ("farbe:0.62,0.56,0.42,0.45",), 256),
    (mikroskop, (DUNKEL, "messing", "glas_labor"), 512),
    (waage, ("holz_dunkel", "messing", "papier"), 512),
    (planetenmodell, ("holz_dunkel", "messing", GELB, "farbe:0.25,0.2,0.16", "farbe:0.3,0.2,0.1", "farbe:0.06,0.13,0.2", "farbe:0.25,0.07,0.04"), 512),
    (gashahn, ("messing", GELB), 256),
    (brenner, ("stahl", "messing", "farbe:0.2,0.07,0.04,0.8"), 256),
    (_praeparate("Praeparate", ("farn", "steine", "wurzel", "pilz", "distel")), ("stahl", "papier", "farbe:0.13,0.12,0.11,0.9", "farbe:0.06,0.11,0.04,0.8", "farbe:0.17,0.1,0.055,0.85", "knochen"), 512),
    (_praeparate("PraeparateB", ("steine", "distel", "hand", "farn", "kreide")), ("stahl", "papier", "farbe:0.1,0.13,0.14,0.8", "farbe:0.1,0.11,0.03,0.8", "farbe:0.17,0.1,0.055,0.85", "kreide"), 512),
    (flaschenreihe, ("farbe:0.07,0.03,0.01,0.12", "farbe:0.02,0.05,0.03,0.12", "papier", DUNKEL), 512),
    (brandfleck, ("farbe:0.006,0.006,0.006,0.95", "farbe:0.03,0.024,0.02,0.95"), 512),
    (scherben, ("glas_labor",), 256),
    (schutzbrille, (DUNKEL, "glas_labor", "farbe:0.2,0.06,0.02,0.8"), 256),
    (_ranke("Ranke", 6.6, 6.5, 6), ("farbe:0.07,0.05,0.025,0.9", "farbe:0.035,0.08,0.025,0.6"), 512),
    (_ranke("RankeB", 3.0, 7.5, 4), ("farbe:0.07,0.05,0.025,0.9", "farbe:0.045,0.085,0.025,0.6"), 512),
    (_rolltafel("Mischtafel", 3.5, 4.2), ("bild:mischtafel.jpg", HOLZ, "seil"), 1024),
    (_rolltafel("Elementetafel", 6.4, 4.0), ("bild:elemente.jpg", HOLZ, "seil"), 1024),
    (_rolltafel("Handtafel", 3.4, 4.42), ("bild:handtafel.jpg", HOLZ, "seil"), 1024),
    (mischkessel, ("stahl",), 256),
]

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    speichere(args[0] if args else "modelle_nachsitzen/Detailteile.glb", LISTE, set(args[1:]))
