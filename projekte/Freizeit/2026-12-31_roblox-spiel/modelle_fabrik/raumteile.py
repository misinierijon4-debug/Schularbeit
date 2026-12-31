"""Baut die 3D-Teile für alle Räume außer der Kesselhalle und backt ihre Texturen.

Start: python raumteile.py <Texturordner> <Ziel.glb> [Teil ...]
Maße in Studs, Roblox-Achsen X/Y/Z entsprechen hier X/Z/-Y. Vorn ist -Y, in Roblox also +Z.
"""
from werkstatt import *  # lädt zuerst bpy

import random


def versetzt(teile, m):
    for t in teile:
        t.data.transform(m)
    return teile


def stoff(o, nr):
    """Weist einem Teil die erste oder zweite Oberfläche zu."""
    o.data.materials.clear()
    for i in (0, 1):
        n = f"Schicht{i}"
        o.data.materials.append(bpy.data.materials.get(n) or bpy.data.materials.new(n))
    for f in o.data.polygons:
        f.material_index = nr
    return o


def aushoehlen(o, koerper):
    """Zieht Augenhöhlen, Münder und Hohlformen ab."""
    werkzeug = verbinde("weg", koerper)
    zusatz(o, "BOOLEAN", operation="DIFFERENCE", object=werkzeug, solver="EXACT")
    bpy.data.objects.remove(werkzeug)
    return o


def unruhe(o, stark, skala, saat=0.0):
    for v in o.data.vertices:
        v.co += stark * noise.noise_vector(v.co * skala + Vector((saat, saat, 0)))
    return o


def tropfen(x, y, oben, lang, dick):
    return strang([(x, y, oben), (x, y, oben - lang * 0.6), (x, y, oben - lang)], [dick * 1.4, dick * 0.75, dick * 1.15])


# ---------- Figuren aus Schokolade ----------
def kopf_teile():
    teile = [
        kapsel(0, 0.06, 0.18, 0.74, 0.8, 0.72),
        kapsel(0, 0.06, 0.8, 0.46, 0.48, 0.24),
        kapsel(0, -0.16, -0.34, 0.53, 0.6, 0.52),
        kapsel(0, -0.3, -0.72, 0.3, 0.32, 0.2),
        kapsel(0, -0.74, 0.0, 0.1, 0.17, 0.16),
        kapsel(0, -0.68, 0.36, 0.5, 0.18, 0.09),
    ]
    for i in (-1, 1):
        teile.append(kapsel(i * 0.76, 0.05, -0.02, 0.1, 0.17, 0.22))
        teile.append(kapsel(i * 0.42, -0.56, -0.2, 0.2, 0.2, 0.16))
        # Augenbrauen, vor Angst nach innen hochgezogen
        teile += strang([(i * 0.14, -0.78, 0.44), (i * 0.48, -0.66, 0.27)], [0.085, 0.07])
    # Haar und Überzug laufen am Kopf herunter
    rnd = random.Random(4)
    for k in range(17):
        a = 2 * PI * k / 17
        x, y = math.sin(a), -math.cos(a)
        vorn = y < -0.6
        l = rnd.uniform(0.08, 0.3) if vorn else rnd.uniform(0.4, 1.2)
        s = rnd.uniform(0.07, 0.13)
        teile += strang(
            [(x * 0.35, y * 0.35 + 0.06, 0.86), (x * 0.66, y * 0.7 + 0.06, 0.62), (x * 0.76, y * 0.82 + 0.06, 0.45 - l)],
            [0.17, 0.13, s],
        )
    return teile


def kopf_hoehlen():
    aus = [kapsel(0, -0.85, -0.46, 0.25, 0.5, 0.36)]
    for i in (-1, 1):
        aus.append(kapsel(i * 0.3, -0.85, 0.12, 0.2, 0.38, 0.2))
    return aus


def kopf_faeden(rnd):
    """Fäden quer durch Mund und Augenhöhlen."""
    teile = []
    for x, y, oben, l in ((-0.09, -0.66, -0.12, 0.66), (0.1, -0.68, -0.12, 0.6), (0.26, -0.7, 0.3, 0.5), (-0.33, -0.68, 0.3, 0.36)):
        teile += strang([(x, y, oben), (x + rnd.uniform(-0.02, 0.02), y - 0.02, oben - l)], [0.045, 0.03])
    return teile


def statuenkopf():
    o = verschmelzen("Statuenkopf", kopf_teile(), 0.04, 60000, 4)
    aushoehlen(o, kopf_hoehlen())
    return verschmelzen("Statuenkopf", [o] + kopf_faeden(random.Random(2)), 0.032, 8000, 2)


def hand(ort, ziel, drehung, gross=1.0, krumm=0.5):
    """Hand mit fünf Fingern, die in Richtung `ziel` zeigen."""
    lage = Vector(ziel).normalized().to_track_quat("Z", "Y").to_matrix().to_4x4()
    m = Matrix.Translation(ort) @ lage @ Matrix.Rotation(drehung, 4, "Z") @ Matrix.Scale(gross, 4)
    teile = [kapsel(0, 0, 0.13, 0.17, 0.085, 0.2)]
    for i in range(4):
        x = -0.135 + i * 0.09
        l = (0.27, 0.34, 0.33, 0.24)[i]
        teile += strang(
            [(x, 0, 0.26), (x * 1.35, -0.04 * krumm, 0.28 + l * 0.55), (x * 1.5, -0.32 * krumm * l * 2, 0.27 + l)],
            [0.05, 0.043, 0.036],
        )
    teile += strang([(-0.12, 0, 0.05), (-0.27, -0.05, 0.17), (-0.3, -0.1, 0.32)], [0.06, 0.05, 0.04])
    return versetzt(teile, m)


def figur(name, arme, knie, neigung, saat):
    rnd = random.Random(saat)
    n = neigung
    teile = [
        kapsel(0, 0, 2.2, 0.46, 0.36, 0.34),
        kapsel(0, -0.25 * n, 2.75, 0.43, 0.35, 0.45),
        kapsel(0, -0.5 * n, 3.4, 0.56, 0.39, 0.52),
        kapsel(0, -0.6 * n, 3.85, 0.62, 0.3, 0.2),
    ]
    teile += strang([(0, -0.62 * n, 3.9), (0, -0.72 * n, 4.6)], [0.25, 0.23])
    # Kittel mit ausgefranstem Saum
    for k in range(16):
        a = 2 * PI * k / 16
        x, y = math.sin(a), math.cos(a)
        teile += strang([(x * 0.4, y * 0.3, 2.5), (x * 0.56, y * 0.45, 1.95), (x * 0.6, y * 0.5, 1.62 - rnd.uniform(0, 0.45))], [0.16, 0.12, 0.07])
    for i, k in zip((-1, 1), knie):
        fuss = (i * 0.42, k[1], 0.14)
        teile += strang([(i * 0.25, 0, 2.05), (i * 0.34, k[0], 1.15), fuss], [0.25, 0.19, 0.17])
        teile.append(kapsel(fuss[0], fuss[1] - 0.2, 0.13, 0.19, 0.36, 0.14))
    for i, (ellbogen, ende, zeigt, dreh) in zip((-1, 1), arme):
        schulter = (i * 0.62, -0.55 * n, 3.82)
        teile += strang([schulter, ellbogen, ende], [0.21, 0.155, 0.115])
        teile += hand(ende, zeigt, dreh)
        for t in (0.25, 0.5, 0.75, 1):
            p = Vector(ellbogen).lerp(Vector(ende), t)
            teile += tropfen(p.x, p.y, p.z, rnd.uniform(0.2, 0.75), rnd.uniform(0.03, 0.055))
    # Unten ist die Figur mit dem Boden verlaufen
    for k in range(11):
        a = 2 * PI * k / 11
        r = rnd.uniform(0.35, 0.95)
        teile.append(kapsel(math.sin(a) * r, math.cos(a) * r - 0.1, 0.05, rnd.uniform(0.25, 0.42), rnd.uniform(0.25, 0.42), 0.09))
    o = verschmelzen(name, teile, 0.042, 40000, 3)
    unruhe(o, 0.02, 3.1, saat)
    zusatz(o, "DECIMATE", ratio=min(1, 5000 / len(o.data.polygons)))
    for v in o.data.vertices:
        v.co.z = max(v.co.z, 0)
    return o


def statueangst():
    """Weicht zurück und hält die Hände vors Gesicht."""
    arme = (
        ((-0.95, -0.55, 3.2), (-0.52, -1.0, 4.1), (0.1, -0.1, 1), 0.3),
        ((0.98, -0.45, 3.3), (0.5, -1.15, 4.4), (-0.2, -0.05, 1), -0.2),
    )
    return figur("Statueangst", arme, ((-0.28, 0.12), (-0.12, 0.3)), 0.12, 3)


def statuegreift():
    """Streckt einen Arm nach vorn, der andere hängt."""
    arme = (
        ((-0.98, 0.05, 3.0), (-0.95, -0.35, 2.15), (0, -0.2, -1), 0.0),
        ((0.9, -0.85, 3.75), (0.62, -1.75, 4.05), (-0.1, -1, 0.25), 1.2),
    )
    return figur("Statuegreift", arme, ((-0.45, -0.4), (0.1, 0.5)), 0.4, 7)


def gesicht():
    """Ein riesiges Gesicht und zwei Hände drücken sich durch eine zähe Schicht. 6 x 6.4 Studs."""
    rnd = random.Random(12)
    m = Matrix.Translation((0, 0.35, 0.35)) @ Matrix.Scale(2.35, 4)
    teile = versetzt(kopf_teile(), m)
    for k in range(46):
        a, r = k * 2.4, 2.75 * math.sqrt(k / 46)
        teile.append(kapsel(math.cos(a) * r, 0.1, math.sin(a) * r * 1.02, rnd.uniform(0.5, 0.8), 0.24, rnd.uniform(0.5, 0.85)))
    for k in range(9):
        x = -1.8 + k * 0.45
        teile += tropfen(x, -0.02, -1.6 - rnd.random(), rnd.uniform(0.5, 1.3), rnd.uniform(0.09, 0.17))
    for i in (-1, 1):
        teile += hand((i * 2.05, -0.42, -1.6), (i * 0.2, -0.12, 1), 0.0, 2.3, 0.3)
        teile += strang([(i * 1.9, 0.1, -2.6), (i * 2.05, -0.36, -1.5)], [0.36, 0.3])
    o = verschmelzen("Gesicht", teile, 0.085, 70000, 3)
    aushoehlen(o, versetzt(kopf_hoehlen(), m))
    o = verschmelzen("Gesicht", [o] + versetzt(kopf_faeden(rnd), m), 0.07, 60000, 2)
    aushoehlen(o, [quader(12, 8, 12, Matrix.Translation((0, 4.12, 0)))])
    zusatz(o, "DECIMATE", ratio=min(1, 9000 / len(o.data.polygons)))
    return o


def tafel():
    """Schokoladentafel, aus der ein kleines Gesicht herauskommt. Liegt, 3.8 x 2.5."""
    teile = [quader(3.76, 2.46, 0.3, Matrix.Translation((0, 0, 0.15)), 0.05)]
    for i in range(5):
        for j in range(3):
            if (i, j) not in ((1, 1), (2, 1), (2, 2), (1, 2)):
                teile.append(quader(0.66, 0.7, 0.24, Matrix.Translation((-1.5 + i * 0.75, -0.8 + j * 0.8, 0.36)), 0.09))
    m = Matrix.Translation((-0.35, 0.28, 0.02)) @ Matrix.Rotation(-PI / 2, 4, "X") @ Matrix.Rotation(0.2, 4, "Y") @ Matrix.Scale(0.95, 4)
    kopf = verbinde("k", versetzt(kopf_teile(), m))
    zusatz(kopf, "REMESH", mode="VOXEL", voxel_size=0.045)
    aushoehlen(kopf, versetzt(kopf_hoehlen(), m))
    aushoehlen(kopf, [quader(5, 5, 4, Matrix.Translation((0, 0, -1.98)))])
    for i in (-1, 1):
        teile += hand((-0.35 + i * 1.05, -0.35, 0.3), (0, 0.8, 0.7), 0.0, 1.0, 0.8)
    return verschmelzen("Tafel", [kopf] + teile, 0.035, 4500, 1)


def haende():
    """Drei Arme greifen aus einer Pfütze nach oben. 3.6 breit, etwa 3.6 hoch."""
    rnd = random.Random(31)
    teile = []
    for k in range(15):
        a, r = k * 2.4, 1.35 * math.sqrt(k / 15)
        teile.append(kapsel(math.cos(a) * r, math.sin(a) * r, 0.05, 0.5, 0.45, 0.12))
    for x, y, h, nx, ny, d in ((-0.7, 0.1, 2.5, -0.35, -0.3, 0.4), (0.15, -0.2, 3.0, 0.1, -0.55, -0.3), (0.95, 0.25, 1.75, 0.5, -0.2, 0.9)):
        oben = (x + nx, y + ny, h)
        teile += strang([(x, y, 0), (x + nx * 0.1, y, h * 0.55), oben], [0.3, 0.17, 0.125])
        teile += hand(oben, (nx * 0.5, ny * 0.6, 1), d, 1.15, 1.0)
        for t in (0.7, 0.85, 1):
            teile += tropfen(x + nx * t, y + ny * t, h * t, rnd.uniform(0.3, 0.6), 0.045)
    o = verschmelzen("Haende", teile, 0.045, 7000, 2)
    for v in o.data.vertices:
        v.co.z = max(v.co.z, 0)
    return o


# ---------- Säcke, Kisten, Möbel ----------
def sack():
    teile = [kapsel(0, 0, 0, 1.25, 0.95, 0.72), kapsel(0.3, 0.05, 0.05, 1.05, 0.9, 0.7), kapsel(-0.45, 0, -0.05, 0.85, 0.9, 0.65)]
    teile += strang([(1.1, 0, 0.05), (1.5, 0.05, 0.12), (1.72, 0.0, 0.2)], [0.42, 0.2, 0.32])
    for i in (-1, 1):
        teile += strang([(-1, i * 0.6, 0.2), (-1.42, i * 0.82, 0.32)], [0.3, 0.13])
    o = verschmelzen("Sack", teile, 0.075, 30000, 3)
    for v in o.data.vertices:
        v.co += v.normal * (0.07 * noise.noise(v.co * 2.2) + 0.03 * noise.noise(v.co * 5))
        v.co.z = max(v.co.z, -0.68)
    zusatz(o, "DECIMATE", ratio=min(1, 650 / len(o.data.polygons)))
    return o


def haengesack():
    """Hängender Sack. Die Beulen sehen aus wie jemand, der sich darin zusammenkauert."""
    teile = [
        kapsel(0, 0, -1.1, 0.95, 0.85, 1.5),
        kapsel(0, 0.1, -2.2, 0.85, 0.8, 0.7),
        kapsel(0.3, -0.5, -1.7, 0.4, 0.5, 0.4),
        kapsel(-0.35, -0.5, -1.45, 0.4, 0.5, 0.42),
        kapsel(0.12, -0.4, 0.05, 0.52, 0.55, 0.58),
        kapsel(0.75, 0, -0.5, 0.35, 0.4, 0.8),
        kapsel(-0.72, 0, -0.55, 0.35, 0.4, 0.7),
    ]
    teile += strang([(0, 0, 0.3), (0, 0, 1.6), (0, 0, 2.2), (0, 0, 2.7)], [0.75, 0.32, 0.17, 0.34])
    teile += hand((-0.62, -0.62, -0.55), (0.15, -0.5, 1), 0.2, 1.2, 0.2)
    o = verschmelzen("Haengesack", teile, 0.06, 50000, 6)
    for v in o.data.vertices:
        a = math.atan2(v.co.y, v.co.x)
        falte = math.sin(a * 11 + 2 * noise.noise(v.co)) * max(0, min(1, (v.co.z + 0.4) / 1.6))
        v.co += v.normal * (0.05 * falte + 0.05 * noise.noise(v.co * 2.6))
    zusatz(o, "DECIMATE", ratio=min(1, 2800 / len(o.data.polygons)))
    stoff(o, 0)
    seil = [ring(0.21, 0.055, Matrix.Translation((0, 0, 2.12 + i * 0.1)), 16, 6) for i in range(3)]
    return verbinde("Haengesack", [o] + [stoff(s, 1) for s in seil])


def kiste():
    rnd = random.Random(9)
    teile = [quader(4.86, 4.3, 3.0)]
    for i in range(4):
        z = -1.23 + i * 0.82
        for s in (-1, 1):
            m = Matrix.Translation((rnd.uniform(-0.04, 0.04), s * 2.2, z)) @ Matrix.Rotation(rnd.uniform(-0.02, 0.02), 4, "Y")
            teile.append(quader(5.05, 0.14, 0.73, m, 0.025))
            m = Matrix.Translation((s * 2.48, 0, z)) @ Matrix.Rotation(rnd.uniform(-0.02, 0.02), 4, "X")
            teile.append(quader(0.14, 4.4, 0.73, m, 0.025))
    for s in (-1, 1):
        for x in (-2.32, 2.32):
            teile.append(quader(0.5, 0.12, 3.26, Matrix.Translation((x, s * 2.31, 0)), 0.025))
        for y in (-1.95, 1.95):
            teile.append(quader(0.1, 0.5, 3.26, Matrix.Translation((s * 2.59, y, 0)), 0.02))
        teile.append(quader(5.1, 0.1, 0.42, Matrix.Translation((0, s * 2.31, 0)) @ Matrix.Rotation(s * 0.55, 4, "Y"), 0.02))
    for i in range(5):
        teile.append(quader(5.1, 0.8, 0.13, Matrix.Translation((0, -1.8 + i * 0.9, 1.56)), 0.025))
    return verbinde("Kiste", teile)


def stuhl():
    """Alter Holzstuhl, steht 4.6 hoch, 2.2 breit. Vorn ist -Y."""
    rnd = random.Random(3)
    teile = [quader(2.2, 2.1, 0.2, Matrix.Translation((0, 0, 2.1)), 0.05)]
    for x in (-0.92, 0.92):
        teile.append(zylinder(0.13, 2.1, Matrix.Translation((x, -0.85, 1.05)), 8, 0.0, 0.1))
        m = Matrix.Translation((x, 0.92, 2.3)) @ Matrix.Rotation(-0.09, 4, "X")
        teile.append(quader(0.22, 0.22, 4.6, m, 0.04))
        teile.append(zylinder(0.06, 1.8, Matrix.Translation((x, 0.05, 0.8)) @ Matrix.Rotation(PI / 2, 4, "X"), 8))
    teile.append(quader(2.1, 0.13, 0.62, Matrix.Translation((0, 1.09, 4.2)), 0.05))
    for k in range(4):
        if k != 2:  # eine Sprosse fehlt
            teile.append(quader(0.2, 0.09, 1.8, Matrix.Translation((-0.6 + k * 0.4, 1.0, 3.05)) @ Matrix.Rotation(rnd.uniform(-0.05, 0.05), 4, "Y"), 0.02))
    for y in (-0.85, 0.9):
        teile.append(zylinder(0.06, 1.8, Matrix.Translation((0, y, 0.95)) @ Matrix.Rotation(PI / 2, 4, "Y"), 8))
    return verbinde("Stuhl", teile)


# ---------- Blech und Maschinen ----------
def spindblatt():
    """Verbeulte Spindtür mit Schlitzen, 3.75 x 7.45."""
    bm = bmesh.new()
    nx, nz = 24, 44
    netz = []
    beulen = ((0.4, 0.3, 1.0, 0.2), (-0.7, -1.8, 0.8, 0.16), (0.5, -2.9, 0.9, -0.1), (-0.4, 1.6, 0.55, -0.12))
    for i in range(nx + 1):
        reihe = []
        for j in range(nz + 1):
            x, z = -1.78 + 3.56 * i / nx, -3.63 + 7.26 * j / nz
            y = -0.03 + 0.015 * noise.noise(Vector((x, 0, z)))
            for bx, bz, r, t in beulen:
                y += t * max(0, 1 - ((x - bx) ** 2 + (z - bz) ** 2) / r**2) ** 1.5
            reihe.append(bm.verts.new((x, y, z)))
        netz.append(reihe)
    for i in range(nx):
        for j in range(nz):
            bm.faces.new((netz[i][j], netz[i + 1][j], netz[i + 1][j + 1], netz[i][j + 1]))
    teile = [objekt("t", bm)]
    for s in (-1, 1):
        teile.append(quader(0.14, 0.2, 7.45, Matrix.Translation((s * 1.8, -0.02, 0)), 0.025))
        teile.append(quader(3.74, 0.2, 0.14, Matrix.Translation((0, -0.02, s * 3.65)), 0.025))
    for z0, anzahl in ((2.2, 5), (-3.1, 3)):
        for k in range(anzahl):
            z = z0 + k * 0.24
            teile.append(stoff(quader(2.3, 0.03, 0.07, Matrix.Translation((0, -0.068, z - 0.05))), 1))
            m = Matrix.Translation((0, -0.11, z + 0.03)) @ Matrix.Rotation(-0.7, 4, "X")
            teile.append(quader(2.4, 0.15, 0.03, m, 0.008))
    teile.append(quader(0.42, 0.08, 1.3, Matrix.Translation((1.3, -0.12, 0)), 0.03))
    teile.append(quader(0.13, 0.13, 0.75, Matrix.Translation((1.3, -0.24, -0.05)), 0.03))
    for z in (-2.6, 0, 2.6):
        teile.append(zylinder(0.09, 0.55, Matrix.Translation((-1.82, -0.1, z)), 10))
    for t in teile:
        if not t.data.materials:
            stoff(t, 0)
    return verbinde("Spindblatt", teile)


def generator():
    """Alter Schiffsdiesel mit Generator, 20 x 7.4 x 8 Studs, von beiden Seiten gleich."""
    quer = Matrix.Rotation(PI / 2, 4, "Y")
    seit = Matrix.Rotation(PI / 2, 4, "X")
    v = Matrix.Translation
    teile = []
    for s in (-1, 1):
        teile.append(quader(19.8, 0.7, 0.9, v((0, s * 3.2, 0.45)), 0.08))
    for x in (-9.4, -3, 2.6, 9.4):
        teile.append(quader(0.8, 6, 0.7, v((x, 0, 0.4)), 0.06))
    teile.append(quader(11.4, 4.6, 2.9, v((-3.4, 0, 2.2)), 0.25))
    teile.append(quader(10.8, 3.4, 1.6, v((-3.4, 0, 4.3)), 0.2))
    for i in range(6):
        x = -8 + i * 1.84
        teile.append(zylinder(0.78, 1.0, v((x, 0, 5.45)), 20, 0.1))
        teile.append(quader(1.3, 1.9, 0.5, v((x, 0, 6.1)), 0.15))
        teile.append(zylinder(0.1, 0.5, v((x, 0.4, 6.5)), 8))
        for s in (-1, 1):
            teile.append(zylinder(0.62, 0.2, v((x, s * 2.34, 2.3)) @ seit, 18, 0.05))
            for k in range(6):
                a = k * PI / 3
                teile.append(zylinder(0.07, 0.12, v((x + 0.48 * math.cos(a), s * 2.46, 2.3 + 0.48 * math.sin(a))) @ seit, 6))
            teile.append(zylinder(0.24, 1.5, v((x, s * 1.9, 4.9)) @ Matrix.Rotation(s * 0.9, 4, "X"), 12))
            teile.append(zylinder(0.055, 2.2, v((x + 0.6, s * 1.75, 5.2)) @ Matrix.Rotation(s * 0.35, 4, "X"), 6))
    for s in (-1, 1):
        teile.append(zylinder(0.42, 11, v((-3.3, s * 2.5, 4.4)) @ quer, 18, 0.06))
        teile.append(zylinder(0.12, 11.6, v((-3.3, s * 2.45, 3.4)) @ quer, 8))
    teile.append(zylinder(3.1, 0.7, v((3.1, 0, 3.4)) @ quer, 44, 0.12))
    teile.append(ring(2.7, 0.2, v((3.5, 0, 3.4)) @ quer, 40, 8))
    # Generatortrommel mit Rippen
    teile.append(zylinder(2.55, 4.8, v((6.4, 0, 3.4)) @ quer, 40, 0.2))
    for i in range(26):
        a = i * 2 * PI / 26
        m = v((6.4, 0, 3.4)) @ Matrix.Rotation(a, 4, "X") @ v((0, 0, 2.62))
        teile.append(quader(4.2, 0.12, 0.4, m))
    teile.append(zylinder(2.2, 0.8, v((9.0, 0, 3.4)) @ quer, 32, 0.15))
    teile.append(zylinder(0.7, 0.6, v((9.6, 0, 3.4)) @ quer, 20, 0.1))
    for s in (-1, 1):
        teile.append(quader(2.6, 0.9, 1.3, v((6.4, s * 3.1, 1.6)), 0.08))
        for k in range(3):
            teile.append(zylinder(0.13, 0.9, v((5.7 + k * 0.7, s * 3.6, 1.2)) @ seit, 8))
    # Kühler am anderen Ende
    teile.append(quader(0.9, 6.6, 6.4, v((-9.4, 0, 3.9)), 0.12))
    for i in range(12):
        teile.append(quader(0.14, 5.8, 0.12, v((-9.9, 0, 1.5 + i * 0.42)) @ Matrix.Rotation(0.5, 4, "Y")))
    return verbinde("Generator", teile)


def greifer():
    """Dreifingrige Klaue, 3.2 x 3.8. Sie hängt an einem Kolben und tropft."""
    v = Matrix.Translation
    teile = [zylinder(0.62, 0.3, v((0, 0, 1.75)), 24, 0.05), zylinder(0.42, 0.7, v((0, 0, 1.35)), 20, 0.05)]
    teile += [zylinder(0.8, 0.35, v((0, 0, 0.95)), 24, 0.07), zylinder(0.2, 1.1, v((0, 0, 0.4)), 14)]
    for i in range(3):
        m = Matrix.Rotation(i * 2 * PI / 3, 4, "Z")

        def balken(x1, z1, x2, z2, b, d):
            p, q = Vector((x1, 0, z1)), Vector((x2, 0, z2))
            lage = v((p + q) / 2) @ (q - p).to_track_quat("Z", "Y").to_matrix().to_4x4()
            return quader(b, d, (q - p).length + 0.1, m @ lage, 0.04)

        for y in (-0.17, 0.17):
            t = balken(0.55, 0.95, 1.35, 0.1, 0.32, 0.1)
            t.data.transform(m @ v((0, y, 0)) @ m.inverted())
            teile.append(t)
        teile += [balken(1.35, 0.1, 1.4, -0.95, 0.26, 0.28), balken(1.4, -0.95, 0.85, -1.65, 0.2, 0.24), balken(0.85, -1.65, 0.4, -1.9, 0.12, 0.16)]
        teile += [balken(0.15, -0.05, 1.3, -0.1, 0.12, 0.12)]
        for x, z, r in ((0.6, 0.92, 0.19), (1.36, 0.08, 0.22), (1.42, -0.95, 0.17)):
            teile.append(zylinder(r, 0.56, m @ v((x, 0, z)) @ Matrix.Rotation(PI / 2, 4, "X"), 12, 0.03))
    for t in teile:
        stoff(t, 0)
    rnd = random.Random(6)
    kleckse = []
    for i in range(3):
        a = i * 2 * PI / 3
        for r, z, l in ((0.5, -1.8, 0.4), (0.8, -1.6, 0.7), (1.15, -1.3, 0.55), (1.42, -0.9, 0.5)):
            x, y = math.cos(a) * r, math.sin(a) * r
            kleckse.append(kapsel(x, y, z, 0.2, 0.2, 0.17))
            kleckse += tropfen(x + rnd.uniform(-0.05, 0.05), y, z, l, 0.06)
    return verbinde("Greifer", teile + [stoff(verschmelzen("s", kleckse, 0.05, 2500, 1), 1)])


def umriss(dicker):
    """Liegender Kinderkörper für die Gussform."""
    d = dicker
    teile = [
        kapsel(0, 0, 2.15, 0.6 + d, 0.62, 0.68 + d),
        kapsel(0, 0, 0.75, 0.66 + d, 0.55, 0.75 + d),
        kapsel(0, 0, 0, 0.56 + d, 0.5, 0.6 + d),
    ]
    teile += strang([(0, 0, 1.7), (0, 0, 1.2)], [0.27 + d, 0.27 + d])
    for i in (-1, 1):
        teile += strang([(i * 0.55, 0, 1.15), (i * 1.0, 0, 0.35), (i * 1.15, 0, -0.5)], [0.24 + d, 0.2 + d, 0.17 + d])
        teile.append(kapsel(i * 1.18, 0, -0.75, 0.2 + d, 0.2, 0.26 + d))
        teile += strang([(i * 0.3, 0, -0.3), (i * 0.4, 0, -1.4), (i * 0.42, 0, -2.4)], [0.32 + d, 0.26 + d, 0.23 + d])
        teile.append(kapsel(i * 0.5, 0, -2.6, 0.32 + d, 0.3, 0.2 + d))
    return teile


def kinderform():
    """Halbe Gussform in der Größe eines Kindes, die Mulde zeigt nach vorn. 3.6 x 6.6 x 1."""
    block = quader(3.6, 0.9, 6.6, Matrix.Translation((0, 0.45, 0)), 0.1)
    zusatz(block, "REMESH", mode="VOXEL", voxel_size=0.07)
    rand = verschmelzen("r", umriss(0.12), 0.08, 20000, 1)
    aushoehlen(rand, [quader(8, 4, 9, Matrix.Translation((0, 2.05, 0))), quader(8, 4, 9, Matrix.Translation((0, -2.09, 0)))])
    zusatz(block, "BOOLEAN", operation="UNION", object=rand, solver="EXACT")
    bpy.data.objects.remove(rand)
    mulde = verschmelzen("m", umriss(0.0), 0.06, 20000, 2)
    zusatz(block, "BOOLEAN", operation="DIFFERENCE", object=mulde, solver="EXACT")
    bpy.data.objects.remove(mulde)
    zusatz(block, "DECIMATE", ratio=min(1, 3600 / len(block.data.polygons)))
    stoff(block, 0)
    teile = [block]
    for i in (-1, 1):
        for z in (-2.2, 0, 2.2):
            teile.append(stoff(zylinder(0.17, 0.7, Matrix.Translation((i * 1.8, 0.1, z)), 12, 0.03), 0))
            teile.append(stoff(quader(0.5, 0.16, 0.3, Matrix.Translation((i * 1.62, -0.06, z)), 0.04), 0))
    teile.append(stoff(ring(0.28, 0.08, Matrix.Translation((0, 0.45, 3.5)) @ Matrix.Rotation(PI / 2, 4, "X"), 20, 8), 0))
    # Reste vom letzten Guss
    rest = [kapsel(0.1, 0.42, 0.2, 0.42, 0.13, 0.6), kapsel(-0.3, 0.32, -2.5, 0.3, 0.16, 0.25)]
    rest += tropfen(0.15, 0.3, 0.1, 0.9, 0.1) + tropfen(0.45, -0.05, -2.4, 1.0, 0.09) + tropfen(-0.5, -0.05, -2.3, 1.1, 0.12)
    rest += tropfen(-1.15, -0.04, -0.6, 0.9, 0.08) + tropfen(0.1, 0.0, 1.75, 0.8, 0.08)
    return verbinde("Kinderform", teile + [stoff(verschmelzen("s", rest, 0.05, 2500, 1), 1)])


def formblech():
    """Blech mit sechs Mulden, in jeder ein kleines erstarrtes Gesicht. 3.6 x 4.3."""
    blech = quader(3.6, 4.3, 0.34, Matrix.Translation((0, 0, 0.17)), 0.04)
    orte = [(x, y) for x in (-0.86, 0.86) for y in (-1.38, 0, 1.38)]
    aushoehlen(blech, [zylinder(0.6, 0.6, Matrix.Translation((x, y, 0.36)) @ Matrix.Diagonal((1.15, 1, 1, 1)), 24) for x, y in orte])
    teile = [stoff(blech, 0)]
    for x, y in orte:
        teile.append(stoff(ring(0.6, 0.045, Matrix.Translation((x, y, 0.34)) @ Matrix.Diagonal((1.15, 1, 1, 1)), 24, 6), 0))
    m = Matrix.Rotation(-PI / 2, 4, "X") @ Matrix.Scale(0.6, 4)
    kopf = verschmelzen("k", versetzt(kopf_teile(), m), 0.03, 30000, 2)
    aushoehlen(kopf, versetzt(kopf_hoehlen(), m))
    aushoehlen(kopf, [quader(5, 5, 4, Matrix.Translation((0, 0, -1.95)))])
    zusatz(kopf, "DECIMATE", ratio=min(1, 330 / len(kopf.data.polygons)))
    rnd = random.Random(1)
    for i, (x, y) in enumerate(orte):
        if i == 3:  # eine Mulde ist leer
            continue
        k = kopf.copy()
        k.data = kopf.data.copy()
        szene.collection.objects.link(k)
        k.data.transform(Matrix.Translation((x, y, 0.02)) @ Matrix.Rotation(rnd.uniform(-0.35, 0.35), 4, "Z"))
        teile.append(stoff(k, 1))
    bpy.data.objects.remove(kopf)
    return verbinde("Formblech", teile)


# ---------- Wände und Eis ----------
def fliesenwand():
    """10 x 10 Studs alte Kacheln, einige fehlen oder sind gebrochen."""
    rnd = random.Random(17)
    grund = bmesh.new()
    bmesh.ops.create_grid(grund, x_segments=24, y_segments=24, size=5, matrix=Matrix.Rotation(PI / 2, 4, "X"))
    for q in grund.verts:
        rand = 5 - max(abs(q.co.x), abs(q.co.z)) < 0.01
        q.co.y = 0.02 if rand else 0.02 + 0.035 * noise.noise(q.co * 1.5)
    teile = [stoff(objekt("t", grund), 1)]
    for i in range(8):
        for j in range(8):
            x, z = -4.375 + i * 1.25, -4.375 + j * 1.25
            loch = noise.noise(Vector((x * 0.32 + 7, 0, z * 0.32))) > 0.3 or rnd.random() < 0.03
            if loch:
                continue
            m = Matrix.Translation((x, -0.06 + rnd.uniform(-0.015, 0.015), z))
            m = m @ Matrix.Rotation(rnd.uniform(-0.012, 0.012), 4, "Z") @ Matrix.Rotation(rnd.uniform(-0.012, 0.012), 4, "X")
            t = quader(1.2, 0.12, 1.2, m, 0.022)
            if rnd.random() < 0.13:  # Ecke abgeplatzt
                s = quader(2, 1, 2, m @ Matrix.Rotation(rnd.uniform(0, 6), 4, "Y") @ Matrix.Translation((rnd.uniform(1.0, 1.35), 0, 0)))
                aushoehlen(t, [s])
            teile.append(stoff(t, 0))
    return verbinde("Fliesenwand", teile)


def eiszapfen():
    """Reihe Zapfen an einer Eiskante, 5 breit, bis 3.2 lang."""
    rnd = random.Random(23)
    teile = []
    for i in range(26):
        teile.append(kapsel(-2.4 + i * 0.19, rnd.uniform(-0.08, 0.08), 0, 0.26, 0.3, rnd.uniform(0.16, 0.3)))
    for i in range(17):
        x = -2.35 + i * 0.29 + rnd.uniform(-0.08, 0.08)
        l = 0.6 + rnd.random() ** 1.7 * 2.5
        d = 0.09 + l * 0.055
        y = rnd.uniform(-0.14, 0.14)
        teile += strang([(x, y, 0), (x + 0.02, y, -l * 0.5), (x + rnd.uniform(-0.04, 0.04), y, -l)], [d, d * 0.62, 0.035])
    o = verschmelzen("Eiszapfen", teile, 0.045, 3600, 1)
    return o


TEILE = [
    (statuenkopf, "schokolade", 512),
    (statueangst, "schokolade", 1024),
    (statuegreift, "schokolade", 1024),
    (gesicht, "schokolade", 1024),
    (tafel, "schokolade", 512),
    (haende, "schokolade", 512),
    (sack, "jute", 512),
    (haengesack, ("jute", "holz"), 1024),
    (kiste, "holz", 512),
    (stuhl, "holz", 512),
    (spindblatt, ("spind", "kette"), 1024),
    (generator, "maschine", 1024),
    (greifer, ("maschine", "schokolade"), 1024),
    (kinderform, ("zinn", "schokolade"), 1024),
    (formblech, ("zinn", "schokolade"), 512),
    (fliesenwand, ("fliese", "putz"), 1024),
    (eiszapfen, "eis", 512),
]
fertigen(TEILE)
