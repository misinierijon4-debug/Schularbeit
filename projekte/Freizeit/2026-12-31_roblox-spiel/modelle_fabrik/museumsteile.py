"""Baut die 3D-Teile für das Besuchermuseum und backt ihre Texturen.

Start: python museumsteile.py - <Ziel.glb> [Teil ...]
Alles ist selbst geformt und selbst berechnet, es stecken keine fremden Vorlagen oder Fotos darin.
Die Werkzeuge (Formen, Backen) kommen aus fabrikteile.py. Vorne ist -Y, das ist in Roblox +Z.
"""
import bpy  # muss zuerst geladen werden

import os

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fabrikteile.py")) as datei:
    WERKZEUG = datei.read().split("\nTEILE = [")[0]
exec(compile(WERKZEUG, "fabrikteile.py", "exec"))

T, R = Matrix.Translation, Matrix.Rotation


def schnitt(o, ab):
    """Zieht den Körper `ab` von `o` ab."""
    aktiv(o)
    m = o.modifiers.new("Schnitt", "BOOLEAN")
    m.operation, m.object, m.solver = "DIFFERENCE", ab, "EXACT"
    bpy.ops.object.modifier_apply(modifier="Schnitt")
    bpy.data.objects.remove(ab)


def rau(o, skala, tiefe):
    for v in o.data.vertices:
        v.co += v.normal * tiefe * noise.noise(v.co * skala)


def boden_flach(o, z=0.0):
    for v in o.data.vertices:
        v.co.z = max(v.co.z, z)


def prisma(umriss, vorn, hinten):
    """Umriss in X/Z, in die Tiefe gezogen."""
    bm = bmesh.new()
    a, b = ([bm.verts.new((x, y, z)) for x, z in umriss] for y in (vorn, hinten))
    n = len(umriss)
    bm.faces.new(a)
    bm.faces.new(list(reversed(b)))
    for i in range(n):
        bm.faces.new((a[i], b[i], b[(i + 1) % n], a[(i + 1) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return objekt("t", bm)


# ---------- Teile ----------
def riesenei():
    """Zwölf Studs hohes Hohlei, vorn von innen aufgebrochen."""
    nw, nh, hoch, dick = 88, 62, 12.0, 0.38
    bm = bmesh.new()
    netz = []
    for j in range(nh + 1):
        p = PI * j / nh
        z = hoch / 2 * (1 - math.cos(p))
        r = 4.25 * math.sin(p) ** 0.92 * (1 + 0.16 * math.cos(p))
        zeile = []
        for i in range(nw):
            w = 2 * PI * i / nw - PI / 2  # Mitte der Öffnung bei -Y
            a = (w + PI / 2 + PI) % (2 * PI) - PI
            rr = r
            # Zuckerguss: zwei Wulstbänder und eine Wellenlinie
            for band in (3.1, 8.9):
                rr += 0.13 * math.exp(-(((z - band) / 0.16) ** 2))
            rr += 0.15 * math.exp(-(((z - 6 - 0.75 * math.sin(6 * w)) / 0.2) ** 2))
            # Risse laufen vom Loch weg und beulen nach außen
            nah = math.hypot(a * 3.4, (z - 4.7) * 0.95)
            rr += 0.4 * math.exp(-((max(nah - 3.1, 0) / 0.9) ** 2)) * (0.6 + noise.noise(Vector((a * 4, z, 3))))
            strahl = math.atan2(z - 4.7, a * 3.4)
            rr -= 0.16 * (1 if abs(((strahl * 2.1 + 0.35 * noise.noise(Vector((nah, 0, 1)))) % 1) - 0.5) < 0.035 else 0) * (nah < 6.4)
            zeile.append(bm.verts.new((math.cos(w) * rr, math.sin(w) * rr, z)))
        netz.append(zeile)
    for j in range(nh):
        for i in range(nw):
            k = (i + 1) % nw
            bm.faces.new((netz[j][i], netz[j][k], netz[j + 1][k], netz[j + 1][i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.004)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = objekt("Riesenei", bm)
    zusatz(o, "SOLIDIFY", thickness=dick, offset=-1)
    # Loch mit spitzen Zacken
    rnd = random.Random(21)
    umriss, n = [], 27
    for i in range(n):
        a = 2 * PI * (i + rnd.uniform(-0.42, 0.42)) / n
        r = 0.98 + 0.2 * noise.noise(Vector((math.cos(a) * 1.5, math.sin(a) * 1.5, 4)))
        r += rnd.uniform(0.02, 0.2) if i % 2 else -rnd.uniform(0, 0.14)
        umriss.append((math.cos(a) * r * 2.9, 4.9 + math.sin(a) * r * 4.1))
    schnitt(o, prisma(umriss, -9, -0.6))
    n = sum(len(f.vertices) - 2 for f in o.data.polygons)
    if n > 19000:
        zusatz(o, "DECIMATE", ratio=18500 / n)
    boden_flach(o, 0.12)
    return o


def eischale():
    """Splitter der Schale auf dem Boden."""
    rnd = random.Random(8)
    teile = []
    for i in range(11):
        gross = rnd.uniform(0.35, 1.25)
        bm = bmesh.new()
        n = rnd.choice((5, 6, 7))
        ecken = []
        for k in range(n):
            w = 2 * PI * (k + rnd.uniform(-0.35, 0.35)) / n
            r = gross * rnd.uniform(0.55, 1.1)
            ecken.append(Vector((math.cos(w) * r, math.sin(w) * r, 0)))
        rand = [ecken[k].lerp(ecken[(k + 1) % n], t / 5) for k in range(n) for t in range(5)]
        mitte = bm.verts.new((0, 0, 0))
        innen = None
        for q in (0.25, 0.5, 0.75, 1.0):
            aussen = [bm.verts.new(p * q) for p in rand]
            for k in range(len(rand)):
                m = (k + 1) % len(rand)
                bm.faces.new((mitte, aussen[k], aussen[m]) if innen is None else (innen[k], aussen[k], aussen[m], innen[m]))
            innen = aussen
        for v in bm.verts:
            v.co.z = 0.22 * (v.co.x**2 + v.co.y**2) + 0.03 * noise.noise(v.co * 3)
        a, l = i * 2.4, 2.1 * math.sqrt(i / 11)
        kipp = rnd.uniform(-0.35, 0.35) + (PI if i % 3 == 0 else 0)
        bm.transform(R(rnd.uniform(0, 6), 4, "Z") @ R(kipp, 4, "X"))
        tief = min(v.co.z for v in bm.verts)
        bm.transform(T((math.cos(a) * l, math.sin(a) * l * 0.8, -tief + 0.02)))
        t = objekt("t", bm)
        zusatz(t, "SOLIDIFY", thickness=0.17, offset=0)
        teile.append(t)
    return verbinde("Eischale", teile)


def schokohase():
    """Hohler Osterhase, sitzend. Ein Ohr fehlt, in der Seite klafft ein Loch."""
    k = [
        kapsel(0, 0.05, 1.25, 0.98, 0.9, 1.25),
        kapsel(0, -0.3, 1.5, 0.72, 0.68, 0.9),
        kapsel(0, -0.22, 2.95, 0.62, 0.64, 0.6),
        kapsel(0, -0.68, 2.78, 0.33, 0.3, 0.27),
        kapsel(0, 0.95, 0.65, 0.34, 0.34, 0.34),
    ]
    for s in (-1, 1):
        k += [
            kapsel(s * 0.72, 0.1, 0.62, 0.46, 0.8, 0.6),
            kapsel(s * 0.55, -0.72, 0.2, 0.27, 0.62, 0.2),
            kapsel(s * 0.17, -0.8, 2.7, 0.17, 0.17, 0.15),
        ]
        k += strang([(s * 0.52, -0.55, 1.95), (s * 0.46, -0.98, 1.45), (s * 0.24, -1.05, 1.32)], [0.23, 0.2, 0.19])
    k += strang([(0.24, -0.1, 3.3), (0.36, 0.02, 4.1), (0.46, 0.16, 4.85)], [0.2, 0.27, 0.13])
    k += strang([(-0.24, -0.1, 3.3), (-0.35, 0.0, 3.85), (-0.38, 0.05, 4.2)], [0.2, 0.26, 0.26])
    o = verschmelzen("Schokohase", k, 0.05, 11000, 3)
    rau(o, 2.4, 0.03)
    # Schleife am Hals
    innen = kugel(1, T((0, 0, 1.35)) @ Matrix.Diagonal((0.84, 0.72, 1.12, 1)), 28)
    schnitt(o, innen)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=0.62)
    for v in bm.verts:
        v.co *= 1 + 0.5 * noise.noise(v.co * 3.2)
        v.co += Vector((-0.92, -0.35, 1.75))
    schnitt(o, objekt("t", bm))
    schnitt(o, zylinder(0.17, 1, T((-0.38, 0.05, 4.3)), 14))
    schnitt(o, quader(1.2, 1.2, 0.6, T((-0.45, 0.05, 4.52)) @ R(0.35, 4, "Y")))
    for s in (-1, 1):
        schnitt(o, kugel(0.085, T((s * 0.4, -0.7, 3.08)), 10))
    boden_flach(o)
    schleife = [ring(0.5, 0.075, T((0, -0.24, 2.42)) @ R(0.2, 4, "X"), 30, 8)]
    for s in (-1, 1):
        schleife.append(kugel(1, T((s * 0.3, -0.84, 2.3)) @ R(s * 0.4, 4, "Y") @ Matrix.Diagonal((0.28, 0.09, 0.17, 1)), 14))
    return verbinde("Schokohase", [o] + schleife)


def schulkind():
    """Statue eines Schulkinds mit Ranzen und Strickmütze, unten schon angeschmolzen."""
    k = [
        kapsel(0, 0, 1.95, 0.46, 0.34, 0.62),
        kapsel(0, 0, 1.42, 0.62, 0.48, 0.42),
        kapsel(0, 0, 1.2, 0.66, 0.52, 0.22),
        kapsel(0, 0.02, 2.36, 0.4, 0.27, 0.2),
        kapsel(0, -0.02, 2.6, 0.17, 0.17, 0.26),
        kapsel(0, -0.04, 3.16, 0.56, 0.54, 0.56),
        kapsel(0, -0.2, 2.96, 0.42, 0.38, 0.33),
        kapsel(0, -0.59, 3.02, 0.065, 0.07, 0.06),
        # Strickmütze mit Umschlag und Bommel
        kapsel(0, 0.06, 3.45, 0.61, 0.6, 0.42),
        kapsel(0, 0.02, 3.34, 0.65, 0.64, 0.13),
        kapsel(0, 0.1, 3.95, 0.2, 0.2, 0.19),
        # Schal
        kapsel(0, -0.04, 2.55, 0.37, 0.35, 0.14),
        kapsel(0.2, -0.36, 2.2, 0.13, 0.09, 0.34),
    ]
    for s in (-1, 1):
        k += strang([(s * 0.24, 0, 1.2), (s * 0.25, 0.02, 0.65), (s * 0.25, 0, 0.22)], [0.2, 0.17, 0.17])
        k += [kapsel(s * 0.27, -0.12, 0.17, 0.21, 0.34, 0.17), kapsel(s * 0.52, 0.02, 3.06, 0.1, 0.16, 0.2)]
    k += strang([(0.4, 0, 2.3), (0.62, -0.04, 1.85), (0.66, -0.12, 1.4)], [0.18, 0.17, 0.14])
    k += strang([(-0.4, 0, 2.3), (-0.62, -0.12, 1.9), (-0.32, -0.42, 2.02)], [0.18, 0.17, 0.14])
    # Angeschmolzene Schokolade am Boden
    for i in range(9):
        a = i * 0.7
        k.append(kapsel(math.cos(a) * 0.55, math.sin(a) * 0.5, 0.03, 0.34, 0.32, 0.1))
    k += strang([(0.3, -0.44, 1.2), (0.31, -0.42, 0.85), (0.31, -0.4, 0.72)], [0.08, 0.06, 0.085])
    k += strang([(-0.2, -0.46, 1.15), (-0.2, -0.45, 0.92)], [0.07, 0.085])
    o = verschmelzen("Schulkind", k, 0.045, 11500, 2)
    rau(o, 3, 0.02)
    # Leere Augenhöhlen und ein kleiner offener Mund
    for s in (-1, 1):
        schnitt(o, kugel(1, T((s * 0.21, -0.56, 3.13)) @ Matrix.Diagonal((0.09, 0.14, 0.1, 1)), 14))
    schnitt(o, kugel(1, T((0, -0.58, 2.84)) @ Matrix.Diagonal((0.08, 0.13, 0.06, 1)), 14))
    boden_flach(o)
    zeug = [quader(0.95, 0.42, 0.85, T((0, 0.52, 1.95)), 0.07), quader(0.99, 0.46, 0.4, T((0, 0.54, 2.2)), 0.06)]
    for s in (-1, 1):
        zeug.append(quader(0.1, 0.06, 0.3, T((s * 0.27, 0.79, 1.98)), 0.015))
        zeug.append(quader(0.13, 0.06, 0.75, T((s * 0.3, -0.3, 2.14)) @ R(-0.12, 4, "X"), 0.015))
    return verbinde("Schulkind", [o] + zeug)


def riesenspur():
    """Abdruck eines riesigen nackten Fußes aus Schokolade."""
    k = [kapsel(0, 0.72, 0, 0.38, 0.42, 0.08), kapsel(0.1, 0.2, 0, 0.34, 0.55, 0.07), kapsel(0, -0.42, 0, 0.5, 0.44, 0.09)]
    for i, (x, y, r) in enumerate([(-0.36, -0.98, 0.19), (-0.08, -1.06, 0.14), (0.14, -1.03, 0.125), (0.33, -0.94, 0.115), (0.49, -0.79, 0.1)]):
        k.append(kapsel(x, y, 0, r, r * 1.2, 0.08))
    for x, y, r in ((0.75, 0.3, 0.07), (-0.6, 0.6, 0.05), (0.7, -1.15, 0.06), (-0.55, 0.1, 0.08)):
        k.append(kapsel(x, y, 0, r, r, 0.05))
    o = verschmelzen("Riesenspur", k, 0.022, 2600, 1)
    boden_flach(o)
    return o


def kordelpfosten():
    teile = [zylinder(0.52, 0.1, T((0, 0, 0.05)), 32, 0.02), zylinder(0.4, 0.16, T((0, 0, 0.16)), 32, 0.05, 0.16)]
    teile += [zylinder(0.075, 2.8, T((0, 0, 1.6)), 18), zylinder(0.13, 0.22, T((0, 0, 2.85)), 18, 0.03), kugel(0.19, T((0, 0, 3.12)), 20)]
    teile += [ring(0.13, 0.03, T((0, 0, z)), 20, 6) for z in (0.5, 1.6, 2.7)]
    return verbinde("Kordelpfosten", teile)


def kordel():
    """Durchhängendes, gedrehtes Seil von vier Studs Länge."""
    bm = bmesh.new()
    n, k, kreise = 90, 9, []
    for i in range(n + 1):
        x = -2 + 4 * i / n
        z = 0.75 * ((x / 2) ** 2 - 1)
        auf = 1.5 * x / 4
        nx, nz = -auf / math.hypot(1, auf), 1 / math.hypot(1, auf)
        kreis = []
        for j in range(k):
            b = 2 * PI * j / k
            r = 0.1 * (0.86 + 0.2 * abs(math.sin(1.5 * b + x * 9)))
            kreis.append(bm.verts.new((x + nx * math.sin(b) * r, math.cos(b) * r, z + nz * math.sin(b) * r)))
        kreise.append(kreis)
    for a, b in zip(kreise, kreise[1:]):
        for j in range(k):
            bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j]))
    return objekt("Kordel", bm)


# ---------- Oberflächen ----------
fabrik_oberflaeche = oberflaeche


def oberflaeche(art, n, l):
    ao = n.new("ShaderNodeAmbientOcclusion")
    ao.samples = 12
    ao.inputs["Distance"].default_value = 0.4
    tief = rechne(n, l, "POWER", ao.outputs["AO"], 1.4)
    if art == "messing":
        f = mische(n, l, rauschen(n, l, 5, 0.42, 0.62), (0.3, 0.17, 0.06), (0.06, 0.04, 0.022))
        f = mische(n, l, rauschen(n, l, 2.2, 0.55, 0.66), f, (0.035, 0.05, 0.035))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.2, 1.0), "MULTIPLY"), rauschen(n, l, 6, 0.4, 0.65, 0.3, 0.65), 0.75, rauschen(n, l, 14, 0.3, 0.7), 0.006
    if art == "samt":
        f = mische(n, l, rauschen(n, l, 7, 0.35, 0.65), (0.075, 0.008, 0.009), (0.028, 0.006, 0.007))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.3, 1.0), "MULTIPLY"), 0.92, 0.0, rauschen(n, l, 30, 0.3, 0.7), 0.01
    # Alte Schokolade: dunkel, an vielen Stellen hell angelaufen, feine Sprünge
    farbe = mische(n, l, rauschen(n, l, 1.3, 0.35, 0.7), (0.03, 0.0125, 0.0055), (0.066, 0.029, 0.0125))
    reif = rauschen(n, l, 1.1 if art == "ei" else 2.6, 0.5, 0.68)
    fein = rauschen(n, l, 11, 0.4, 0.66)
    grau = rechne(n, l, "MULTIPLY", rechne(n, l, "MULTIPLY", reif, fein), 0.7)
    farbe = mische(n, l, grau, farbe, (0.17, 0.115, 0.076))
    riss = risse(n, l, 0.75 if art == "ei" else 1.5, 0.008)
    maske = rechne(n, l, "MULTIPLY", riss, rauschen(n, l, 0.8, 0.5, 0.58))
    farbe = mische(n, l, maske, farbe, (0.006, 0.0025, 0.0015))
    hoehe = rechne(n, l, "SUBTRACT", rauschen(n, l, 6, 0.3, 0.7), maske)
    rauh = mische(n, l, reif, 0.24, 0.55)
    if art == "ei":
        # Innen dunkel und matt, die Bruchkante heller: So erkennt man das Loch auch im Taschenlampenlicht
        ort, punkt = n.new("ShaderNodeNewGeometry"), n.new("ShaderNodeVectorMath")
        einheit = n.new("ShaderNodeVectorMath")
        einheit.operation, punkt.operation = "NORMALIZE", "DOT_PRODUCT"
        l.new(ort.outputs["Position"], einheit.inputs[0])
        l.new(einheit.outputs[0], punkt.inputs[0])
        l.new(ort.outputs["True Normal"], punkt.inputs[1])
        innen = rechne(n, l, "LESS_THAN", punkt.outputs["Value"], -0.45)
        kante = rechne(n, l, "LESS_THAN", rechne(n, l, "ABSOLUTE", punkt.outputs["Value"], 0), 0.4)
        farbe = mische(n, l, kante, farbe, (0.17, 0.08, 0.036))
        farbe = mische(n, l, innen, farbe, (0.007, 0.0035, 0.002))
        rauh = mische(n, l, innen, rauh, 0.85)
    return mische(n, l, 1.0, farbe, mische(n, l, tief, 0.22, 1.0), "MULTIPLY"), rauh, 0.0, hoehe, 0.03


TEILE = [
    (riesenei, "ei", 1024),
    (eischale, "figur", 512),
    (schokohase, "figur", 1024),
    (schulkind, "figur", 1024),
    (riesenspur, "figur", 512),
    (kordelpfosten, "messing", 512),
    (kordel, "samt", 256),
]
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fabrikteile.py")) as datei:
    exec(compile("TEILE" + "\nplatz = 0" + datei.read().split("\nplatz = 0")[1], "fabrikteile.py", "exec"))
