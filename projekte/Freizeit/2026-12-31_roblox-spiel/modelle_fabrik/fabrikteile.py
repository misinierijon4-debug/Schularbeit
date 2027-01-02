"""Baut die mehrfach verwendbaren 3D-Teile der Fabrik und backt ihre Texturen.

Start: python fabrikteile.py <Texturordner> <Ziel.glb> [Teil ...]
Texturordner: entpackte 1K-JPG-Pakete von ambientCG (Lizenz CC0), siehe README.md.
Maße in Studs, Roblox-Achsen X/Y/Z entsprechen hier X/Z/-Y. Jedes Teil sitzt mittig im Ursprung.
"""
from werkstatt import *  # lädt zuerst bpy

import random


# ---------- Teile ----------
def bodenplatte():
    """Leicht unebene Platte. Die Risse entstehen beim Backen als Farbe und Relief."""
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=60, y_segments=60, size=5)
    for v in bm.verts:
        z = 0.02 * noise.noise(v.co * 0.45) + 0.008 * noise.noise(v.co * 1.7)
        if 5 - max(abs(v.co.x), abs(v.co.y)) < 0.05:
            z -= 0.03
        loch = (v.co - Vector((2.6, -2.2, 0))).length + 0.7 * noise.noise(v.co * 1.3)
        if loch < 1:
            z -= 0.05 * min(1, (1 - loch) * 5) - 0.02 * noise.noise(v.co * 5)
        v.co.z = z
    o = objekt("Bodenplatte", bm)
    zusatz(o, "DECIMATE", ratio=0.25)
    return o


def kesselplatte():
    """Ein Sechzehntel der Kesselwand: zwei gebogene Bleche mit Beulen, Stoßband und Nieten."""
    r0, halb = 11.55, PI / 16
    teile = []

    def blech(z0, z1, rad, dick, w0, w1, nx, nz, beule):
        bm = bmesh.new()
        netz = []
        for i in range(nx + 1):
            zeile = []
            for j in range(nz + 1):
                w = w0 + (w1 - w0) * i / nx
                z = z0 + (z1 - z0) * j / nz
                r = rad + dick
                innen = min(i, nx - i) > 0 and min(j, nz - j) > 0
                if innen:
                    r += beule * noise.noise(Vector((w * 6, z * 0.45, rad)))
                zeile.append(bm.verts.new((math.sin(w) * r, -math.cos(w) * r, z)))
            netz.append(zeile)
        rueck = [
            [bm.verts.new((math.sin(w0 + (w1 - w0) * i / nx) * rad, -math.cos(w0 + (w1 - w0) * i / nx) * rad, z)) for z in (z0, z1)]
            for i in range(nx + 1)
        ]
        for i in range(nx):
            for j in range(nz):
                bm.faces.new((netz[i][j], netz[i + 1][j], netz[i + 1][j + 1], netz[i][j + 1]))
            bm.faces.new((rueck[i][0], rueck[i + 1][0], netz[i + 1][0], netz[i][0]))
            bm.faces.new((netz[i][nz], netz[i + 1][nz], rueck[i + 1][1], rueck[i][1]))
        for i in (0, nx):
            f = bm.faces.new([netz[i][j] for j in range(nz + 1)] + [rueck[i][1], rueck[i][0]])
            if i == 0:
                f.normal_flip()
        bm.normal_update()
        return objekt("t", bm)

    teile.append(blech(-5.45, 0.12, r0, 0.16, -halb, halb, 12, 14, 0.13))
    teile.append(blech(0, 5.45, r0 + 0.12, 0.16, -halb, halb, 12, 14, 0.13))
    teile.append(blech(-5.45, 5.45, r0 + 0.2, 0.2, -halb, -halb + 0.062, 2, 10, 0.02))

    def niete(w, z, rad):
        m = Matrix.Rotation(w, 4, "Z") @ Matrix.Translation((0, -rad, z)) @ Matrix.Diagonal((1, 0.65, 1, 1))
        teile.append(kugel(0.15, m, 8))

    for i in range(13):
        for w in (0.016, 0.046):
            niete(-halb + w, -5.1 + i * 0.85, r0 + 0.4)
    for i in range(7):
        niete(-halb + 0.1 + i * 0.045, 0.3, r0 + 0.3)
        niete(-halb + 0.1 + i * 0.045, -5.1, r0 + 0.18)
    return verbinde("Kesselplatte", teile)


def kesselguss():
    """Achtel des Kesselrands mit übergelaufener, erstarrter Schokolade."""
    rnd = random.Random(21)
    teile = []

    def ort(w, r, z):
        return (math.sin(w) * r, -math.cos(w) * r, z)

    n = 24
    for i in range(n + 1):
        w = -PI / 8 + PI / 4 * i / n
        teile.append(kapsel(*ort(w, 11.7, 3.75), 0.75, 0.75, 0.36 + 0.06 * noise.noise(Vector((i * 0.7, 0, 0)))))
        t = 0.5 + 0.9 * (0.5 + noise.noise(Vector((i * 0.55, 4, 1))))
        teile.append(kapsel(*ort(w, 12.15, 3.6 - t / 2), 0.36, 0.3, 0.4 + t / 2))
    for i in range(11):
        w = -PI / 8 + PI / 4 * (i + 0.5) / 11 + rnd.uniform(-0.02, 0.02)
        l = 1.1 + rnd.random() ** 1.8 * 5.6
        s = rnd.uniform(0.15, 0.32)
        teile += strang(
            [ort(w, 12.24, 3.4), ort(w + rnd.uniform(-0.01, 0.01), 12.18, 3.4 - l * 0.6), ort(w, 12.2, 3.4 - l)],
            [s * 1.5, s * 0.8, s * 1.25],
        )
    return verschmelzen("Kesselguss", teile, 0.1, 9000)


def guss():
    """Dicker Strahl, der sich verdreht, mit Fäden und einem Berg am Boden. 3.25 x 7.8 Studs."""
    teile = []
    rnd = random.Random(8)
    h = 3.85
    for s in range(5):
        a0 = s * 2 * PI / 5
        p = []
        for i in range(9):
            t = i / 8
            a = a0 + t * 2.4
            weit = 0.34 - 0.2 * t + 0.03 * math.sin(i * 2 + s)
            p.append((math.cos(a) * weit, math.sin(a) * weit, h - t * 7.1))
        teile += strang(p, [0.4 - 0.17 * i / 8 for i in range(9)])
    for i in range(6):
        a = i * 1.1
        l = rnd.uniform(0.8, 4)
        teile += strang(
            [(math.cos(a) * 0.68, math.sin(a) * 0.68, h - 0.1), (math.cos(a) * 0.62, math.sin(a) * 0.62, h - l)],
            [0.12, 0.13],
        )
    for i in range(6):
        teile.append(kapsel(0.05 * i, -0.04 * i, -h + 0.12 + 0.17 * i, 1.55 - 0.24 * i, 1.5 - 0.23 * i, 0.16))
    return verschmelzen("Guss", teile, 0.07, 9000, 3)


def pfuetze():
    """Zähe Pfütze mit wulstigem Rand, 10 x 8 Studs, 0.14 hoch."""
    bm = bmesh.new()
    n, k = 96, 12
    mitte = bm.verts.new((0, 0, 0.07))
    vorher = None
    for j in range(1, k + 1):
        t = j / k
        kreis = []
        for i in range(n):
            a = 2 * PI * i / n
            q = Vector((math.cos(a) * 1.3, math.sin(a) * 1.3, 0.3))
            r = 0.78 + 0.34 * noise.noise(q) + 0.16 * noise.noise(q * 2.7)
            z = 0.07 + 0.045 * t**3 + 0.012 * noise.noise(Vector((math.cos(a) * t * 3, math.sin(a) * t * 3, 5)))
            if j == k - 1:
                z = 0.1
            if j == k:
                z = 0
            f = t if j < k - 1 else (0.965 if j == k - 1 else 1)
            kreis.append(bm.verts.new((math.cos(a) * r * 5 * f, math.sin(a) * r * 4 * f, z)))
        for i in range(n):
            if vorher is None:
                bm.faces.new((mitte, kreis[i], kreis[(i + 1) % n]))
            else:
                bm.faces.new((vorher[i], kreis[i], kreis[(i + 1) % n], vorher[(i + 1) % n]))
        vorher = kreis
    return objekt("Pfuetze", bm)


def ventilrad():
    """Handrad 1 x 1 x 0.42, Achse nach vorn (-Y)."""
    vorn = Matrix.Rotation(PI / 2, 4, "X")
    teile = [ring(0.44, 0.05, vorn @ Matrix.Translation((0, 0, 0.12)), 36, 8)]
    for i in range(5):
        a = 2 * PI * i / 5
        m = vorn @ Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0.22, 0, 0.12))
        teile.append(quader(0.44, 0.075, 0.045, m, 0.012))
        knauf = vorn @ Matrix.Rotation(a + 0.3, 4, "Z") @ Matrix.Translation((0.44, 0, 0.12))
        teile.append(kugel(0.062, knauf, 8))
    teile.append(zylinder(0.1, 0.13, vorn @ Matrix.Translation((0, 0, 0.12)), 16, 0.015))
    teile.append(zylinder(0.045, 0.42, vorn, 10))
    teile.append(zylinder(0.065, 0.07, vorn @ Matrix.Translation((0, 0, 0.175)), 6))
    teile.append(zylinder(0.13, 0.12, vorn @ Matrix.Translation((0, 0, -0.15)), 14, 0.015))
    return verbinde("Ventilrad", teile)


def flansch():
    teile = []
    for z in (-0.045, 0.045):
        teile.append(zylinder(0.5, 0.078, Matrix.Translation((0, 0, z)), 36, 0.012))
    teile.append(zylinder(0.475, 0.03, Matrix(), 28))
    for i in range(8):
        a = 2 * PI * (i + 0.5) / 8
        for z in (-0.088, 0.088):
            teile.append(zylinder(0.046, 0.026, Matrix.Translation((math.cos(a) * 0.42, math.sin(a) * 0.42, z)), 6))
    for z in (-0.09, 0.09):
        teile.append(ring(0.34, 0.012, Matrix.Translation((0, 0, z)), 28, 6))
    return verbinde("Flansch", teile)


def kette():
    teile = []
    for i in range(12):
        m = Matrix.Translation((0, 0, 3.66 - i * 0.665)) @ Matrix.Rotation(PI / 2 * (i % 2), 4, "Z")
        m = m @ Matrix.Rotation(0.05 * math.sin(i * 2), 4, "Y") @ Matrix.Rotation(PI / 2, 4, "X")
        teile.append(ring(0.2, 0.066, m, 16, 7, 0.2))
    return verbinde("Kette", teile)


def fass():
    """Verbeultes Blechfass, 2.9 x 4.1."""
    bm = bmesh.new()
    profil = [(0, -1.95), (1.3, -1.95), (1.35, -2.05), (1.44, -2.05), (1.44, -1.92), (1.36, -1.86)]
    for z in (-1.3, -0.64, -0.1, 0.5, 0.64, 1.3):
        if abs(abs(z) - 0.64) < 0.01:
            profil += [(1.36, z - 0.1), (1.44, z - 0.03), (1.44, z + 0.03), (1.36, z + 0.1)]
        else:
            profil.append((1.36, z))
    profil += [(1.36, 1.86), (1.44, 1.92), (1.44, 2.05), (1.35, 2.05), (1.3, 1.9), (0, 1.9)]
    n = 40
    kreise = []
    for r, z in profil:
        kreis = []
        for i in range(n):
            a = 2 * PI * i / n
            e = 0
            if r > 1:
                e = -0.24 * max(0, 1 - ((a - 2.1) ** 2 * 5 + (z - 0.2) ** 2 * 0.9)) - 0.17 * max(
                    0, 1 - ((a - 4.9) ** 2 * 6 + (z + 1.1) ** 2 * 1.6)
                )
                e += 0.018 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, z)))
            kreis.append(bm.verts.new((math.cos(a) * (r + e), math.sin(a) * (r + e), z)))
        kreise.append(kreis)
    for a, b in zip(kreise, kreise[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    o = objekt("Fass", bm)
    return verbinde("Fass", [o, zylinder(0.2, 0.1, Matrix.Translation((0.75, 0, 1.95)), 12, 0.02)])


def schutt():
    rnd = random.Random(5)
    teile = []
    for i in range(34):
        a, l = i * 2.4, 1.75 * math.sqrt(i / 34)
        hoch = max(0, 0.62 - l * 0.36) * rnd.random()
        m = Matrix.Translation((math.cos(a) * l, math.sin(a) * l * 0.8, 0.13 + hoch))
        m = m @ Matrix.Rotation(rnd.uniform(0, 6), 4, "Z") @ Matrix.Rotation(rnd.uniform(-0.45, 0.45), 4, "X")
        ganz = 0.3 + 0.7 * rnd.random()
        t = quader(0.95 * ganz, 0.42, 0.27, m, 0.0)
        zusatz(t, "SUBSURF", levels=2, subdivision_type="SIMPLE")
        for v in t.data.vertices:
            v.co += 0.055 * noise.noise_vector(v.co * 3.3 + Vector((i, 0, 0)))
            v.co.z = max(v.co.z, 0)
        teile.append(t)
    return verbinde("Schutt", teile)


TEILE = [
    (bodenplatte, "beton", 1024),
    (kesselplatte, "kessel", 1024),
    (kesselguss, "schokolade", 512),
    (guss, "schokolade", 512),
    (pfuetze, "schokolade", 512),
    (ventilrad, "rad", 512),
    (flansch, "flansch", 512),
    (kette, "kette", 512),
    (fass, "fass", 1024),
    (schutt, "ziegel", 512),
]
fertigen(TEILE)
