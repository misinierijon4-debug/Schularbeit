"""Materialien der Skulptur als Blender-Knoten. Gebacken wird Farbe, Rauheit, Metall und Relief.

Attribute der Skulptur: `muster` (Studs entlang der Stoffbahn bzw. lokale Koordinaten) und
`ort` (Lage an der stehenden Figur).
"""
import bpy
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

MAT = {}


def lin(hexwert):
    c = np.array([int(hexwert[i : i + 2], 16) for i in (0, 2, 4)]) / 255
    return tuple(np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)) + (1.0,)


class K:
    def __init__(self, name):
        self.m = bpy.data.materials.new(name)
        self.m.use_nodes = True
        self.t = self.m.node_tree
        self.t.nodes.clear()

    def n(self, art, _props=None, **ein):
        k = self.t.nodes.new(art)
        for a, b in (_props or {}).items():
            setattr(k, a, b)
        for a, b in ein.items():
            self.an(k.inputs[a.replace("_", " ")], b)
        return k

    def an(self, sockel, wert):
        if isinstance(wert, bpy.types.NodeSocket):
            self.t.links.new(wert, sockel)
        else:
            sockel.default_value = wert

    def attr(self, name):
        return self.n("ShaderNodeAttribute", dict(attribute_name=name)).outputs["Vector"]

    def math(self, op, a, b=0.0, klemmen=False):
        k = self.n("ShaderNodeMath", dict(operation=op, use_clamp=klemmen))
        self.an(k.inputs[0], a)
        self.an(k.inputs[1], b)
        return k.outputs[0]

    def mal(self, v, f):
        k = self.n("ShaderNodeVectorMath", dict(operation="MULTIPLY"))
        self.an(k.inputs[0], v)
        self.an(k.inputs[1], f if isinstance(f, tuple) else (f, f, f))
        return k.outputs[0]

    def plus(self, v, w):
        k = self.n("ShaderNodeVectorMath", dict(operation="ADD"))
        self.an(k.inputs[0], v)
        self.an(k.inputs[1], w)
        return k.outputs[0]

    def rausch(self, v, f=1.0, fein=3.0, rau=0.55):
        k = self.n("ShaderNodeTexNoise", Scale=f, Detail=fein, Roughness=rau)
        self.an(k.inputs["Vector"], v)
        return k.outputs[0]

    def zelle(self, v, f, art="F1"):
        k = self.n("ShaderNodeTexVoronoi", dict(feature=art), Scale=f)
        self.an(k.inputs["Vector"], v)
        return k.outputs["Distance"]

    def rampe(self, w, a, b, c=0.0, d=1.0):
        k = self.n("ShaderNodeMapRange", dict(interpolation_type="SMOOTHSTEP"))
        for i, x in enumerate((w, a, b, c, d)):
            self.an(k.inputs[i], x)
        return k.outputs[0]

    def misch(self, f, a, b, art="MIX"):
        k = self.n("ShaderNodeMix", dict(data_type="RGBA", blend_type=art))
        self.an(k.inputs["Factor"], f)
        col = [s for s in k.inputs if s.type == "RGBA"]
        self.an(col[0], a)
        self.an(col[1], b)
        return [s for s in k.outputs if s.type == "RGBA"][0]

    def teile(self, v):
        return self.n("ShaderNodeSeparateXYZ", Vector=v).outputs

    def bild(self, img, v, farbe=True, weiter="REPEAT"):
        k = self.n("ShaderNodeTexImage", dict(image=img, extension=weiter, interpolation="Cubic"))
        img.colorspace_settings.name = "sRGB" if farbe else "Non-Color"
        self.an(k.inputs["Vector"], v)
        return k.outputs["Color"]

    def spitzig(self):
        """0 in Ritzen, 1 auf Kanten der Skulptur"""
        return self.n("ShaderNodeNewGeometry").outputs["Pointiness"]

    def winkel(self, weite=0.06):
        return self.n("ShaderNodeAmbientOcclusion", dict(samples=8, only_local=True), Distance=weite).outputs["AO"]

    def fertig(self, farbe, rau, metall, hoehe, staerke=1.0):
        """hoehe in Studs"""
        b = self.n("ShaderNodeBump", Strength=1.0, Distance=staerke, Height=hoehe)
        s = self.n("ShaderNodeBsdfPrincipled", Roughness=rau, Metallic=metall, Normal=b.outputs[0])
        self.an(s.inputs["Base Color"], farbe)
        e = self.n("ShaderNodeEmission")
        aus = self.n("ShaderNodeOutputMaterial")
        self.t.links.new(s.outputs[0], aus.inputs[0])
        grau = []
        for w in (rau, metall):
            c = self.n("ShaderNodeCombineColor")
            for i in range(3):
                self.an(c.inputs[i], w)
            grau.append(c.outputs[0])
        MAT[self.m.name] = dict(m=self.m, t=self.t, s=s, e=e, aus=aus, farbe=farbe, rau=grau[0], metall=grau[1])


def schalten(was):
    """Ausgang für den jeweiligen Backdurchgang: 'form' oder farbe/rau/metall als Leuchten"""
    for d in MAT.values():
        if was == "form":
            d["t"].links.new(d["s"].outputs[0], d["aus"].inputs[0])
            continue
        w = d[was]
        if isinstance(w, bpy.types.NodeSocket):
            d["t"].links.new(w, d["e"].inputs[0])
        else:
            for li in list(d["e"].inputs[0].links):
                d["t"].links.remove(li)
            d["e"].inputs[0].default_value = w
        d["t"].links.new(d["e"].outputs[0], d["aus"].inputs[0])


def _img(name, a, farbe=True):
    a = np.asarray(a, np.float32)
    if a.ndim == 2:
        a = np.repeat(a[:, :, None], 3, 2)
    h, w = a.shape[:2]
    i = bpy.data.images.new(name, w, h, float_buffer=True, is_data=not farbe)
    i.pixels.foreach_set(np.dstack([a, np.ones((h, w), np.float32)])[::-1].ravel())
    i.pack()
    return i


def damast():
    """Kachelbares Rankenmuster: eine Viertelkachel gezeichnet und gespiegelt"""
    n = 512
    b = Image.new("L", (n, n), 0)
    z = ImageDraw.Draw(b)

    def ranke(x, y, w, laenge, kruemmung, d):
        p = []
        for i in range(140):
            t = i / 139
            p.append((x, y))
            w += kruemmung * (0.25 + 2.6 * t * t) / 139
            x += np.cos(w) * laenge / 139
            y += np.sin(w) * laenge / 139
        for i, (a, c) in enumerate(p):
            r = d * (1 - 0.72 * i / 139)
            z.ellipse((a - r, c - r, a + r, c + r), fill=255)
        r = d * 1.35
        z.ellipse((x - r, y - r, x + r, y + r), fill=255)
        return p

    def blatt(x, y, w, g, breit=0.34):
        q = np.linspace(0, 1, 30)
        o = np.sin(np.pi * q**0.75) * g * breit
        l = [(x + np.cos(w) * g * t - np.sin(w) * s, y + np.sin(w) * g * t + np.cos(w) * s) for t, s in zip(q, o)]
        r = [(x + np.cos(w) * g * t + np.sin(w) * s, y + np.sin(w) * g * t - np.cos(w) * s) for t, s in zip(q, o)]
        z.polygon(l + r[::-1], fill=255)
        z.line([(x, y), (x + np.cos(w) * g * 0.8, y + np.sin(w) * g * 0.8)], fill=40, width=4)

    for w in np.linspace(0.12, np.pi / 2 - 0.12, 4):
        blatt(20 * np.cos(w), 20 * np.sin(w), w, 118, 0.2)
    z.ellipse((-34, -34, 34, 34), fill=255)
    z.ellipse((-15, -15, 15, 15), fill=0)
    p = ranke(150, 18, 0.5, 430, 5.2, 11)
    q = ranke(18, 190, 1.0, 500, -5.6, 12)
    ranke(300, 500, -1.9, 380, 4.8, 10)
    for pf, s in ((p, 1), (q, -1)):
        for i, g in ((24, 82), (48, 74), (72, 58)):
            a, c = pf[i], pf[i + 3]
            w = np.arctan2(c[1] - a[1], c[0] - a[0])
            blatt(*a, w - s * 0.9, g)
            blatt(*a, w + s * 1.05, g * 0.7)
    for w in np.linspace(np.pi + 0.1, 1.5 * np.pi - 0.1, 5):
        blatt(511 + 26 * np.cos(w), 511 + 26 * np.sin(w), w, 125, 0.17)
    z.ellipse((470, 470, 552, 552), fill=255)
    b = b.filter(ImageFilter.GaussianBlur(1.6))
    a = np.asarray(b) / 255.0
    a = np.block([[a[::-1, ::-1], a[::-1]], [a[:, ::-1], a]])
    return _img("Damast", a, False)


def bauen(gesicht_farbe, gesicht_hoehe):
    D = damast()

    def stoff(name, hell, dunkel, faden=52, rau=0.88, tiefe=0.0016, damast_farbe=None, damast_mass=0.55, streifen=None, schmutz=0.55, glanz=0.0, abrieb="6a5547", metall_muster=0.0, spuren=False):
        k = K(name)
        m, o = k.attr("muster"), k.attr("ort")
        x, y, _ = k.teile(m)
        gross = k.rausch(o, 1.9, 4)
        mittel = k.rausch(o, 7.5, 5, 0.65)
        f = k.misch(k.rampe(gross, 0.36, 0.66), lin(dunkel), lin(hell))
        hoehe = 0.0
        if streifen:
            farbe2, breite = streifen
            s = k.math("SINE", k.math("MULTIPLY", x, 6.28318 / breite))
            f = k.misch(k.rampe(s, -0.12, 0.12), f, k.misch(k.rampe(gross, 0.3, 0.7), lin(farbe2[1]), lin(farbe2[0])))
            hoehe = k.math("MULTIPLY", k.rampe(k.math("ABSOLUTE", s), 0.0, 0.16), 0.004)
        metall = 0.0
        if damast_farbe:
            b = k.bild(D, k.mal(m, (1 / damast_mass, 1 / damast_mass / 1.35, 1)), False)
            b = k.teile(b)[0]
            getragen = k.math("MULTIPLY", b, k.rampe(mittel, 0.3, 0.52))
            f = k.misch(getragen, f, lin(damast_farbe))
            hoehe = k.math("ADD", hoehe, k.math("MULTIPLY", b, 0.009))
            metall = k.math("MULTIPLY", getragen, metall_muster)
        # Köperbindung
        a = k.math("SINE", k.math("MULTIPLY", k.math("ADD", x, y), 6.28318 * faden))
        c = k.math("SINE", k.math("MULTIPLY", k.math("SUBTRACT", x, y), 6.28318 * faden * 0.5))
        gewebe = k.math("ADD", k.math("MULTIPLY", a, 0.35), k.math("MULTIPLY", c, 0.18))
        hoehe = k.math("ADD", hoehe, k.math("MULTIPLY", gewebe, tiefe))
        # Knitter
        knitter = k.rausch(k.mal(o, (5.2, 2.4, 5.2)), 1, 3, 0.6)
        hoehe = k.math("ADD", hoehe, k.math("MULTIPLY", knitter, 0.045))
        f = k.misch(k.math("MULTIPLY", k.rampe(gewebe, 0.0, -0.5), 0.28), f, (0, 0, 0, 1))
        # Abrieb auf Falten, Schmutz in den Tälern, Schlamm und Ruß von unten
        sp = k.spitzig()
        f = k.misch(k.math("MULTIPLY", k.rampe(sp, 0.51, 0.58), 0.38), f, lin(abrieb))
        ao = k.winkel(0.16)
        fleck = k.rampe(k.rausch(k.plus(o, (7, 3, 1)), 2.6, 6, 0.72), 0.5, 0.64)
        rinn = k.rampe(k.rausch(k.mal(o, (9, 0.9, 9)), 1, 4, 0.7), 0.53, 0.68)
        oy = k.teile(o)[1]
        unten = k.rampe(k.math("ADD", oy, k.math("MULTIPLY", mittel, 1.6)), 2.6, 0.6)
        dreck = k.math("MAXIMUM", k.math("MAXIMUM", fleck, k.math("MULTIPLY", rinn, 0.8)), unten)
        f = k.misch(k.math("MULTIPLY", dreck, schmutz), f, lin("120c0a"))
        f = k.misch(k.math("MULTIPLY", k.rampe(ao, 0.85, 0.3), 0.75), f, lin("080506"))
        if spuren:  # eingetrocknete rotbraune Spuren an den Fingerspitzen
            tief = k.rampe(k.math("ADD", oy, k.math("MULTIPLY", mittel, 0.9)), 2.25, 1.75)
            f = k.misch(k.math("MULTIPLY", tief, 0.8), f, lin("3c0b0a"))
        r = k.math("SUBTRACT", k.math("ADD", rau, k.math("MULTIPLY", dreck, 0.08)), k.math("MULTIPLY", k.rampe(sp, 0.5, 0.56), glanz), True)
        k.fertig(f, r, metall, hoehe)

    stoff("rot", "8c121d", "3d070e", abrieb="98503f", glanz=0.15, schmutz=0.86, damast_farbe="4a0912", damast_mass=0.62)
    stoff("rot_damast", "6d0d17", "35070d", damast_farbe="96692e", metall_muster=0.45, damast_mass=0.5, abrieb="a8564a")
    stoff("schwarz_damast", "1d171b", "0d0a0c", damast_farbe="4d1119", damast_mass=0.42, abrieb="5a4a42", glanz=0.25, rau=0.7)
    stoff("gold_damast", "5c4019", "2e1e0c", damast_farbe="c0934a", damast_mass=0.3, metall_muster=0.55, abrieb="b98f4f", schmutz=0.5)
    stoff("futter", "3a0a10", "140406", rau=0.6, glanz=0.2, abrieb="5b1c20")
    stoff("leinen", "b9ab90", "7c6c55", faden=44, tiefe=0.002, abrieb="cfc3a8", schmutz=0.72)
    stoff("handschuh", "b9ab90", "7c6c55", faden=44, tiefe=0.002, abrieb="cfc3a8", schmutz=0.72, spuren=True)
    stoff("korsett", "a5967a", "6a5a46", streifen=(("7a121a", "430a0f"), 0.27), abrieb="b9a98b", schmutz=0.7)
    stoff("hose", "221d22", "100d10", streifen=(("4a3f43", "2a2226"), 0.19), abrieb="5d5048", schmutz=0.6)
    stoff("filz", "1e1a1d", "0c0a0b", faden=56, tiefe=0.0012, abrieb="574a41", schmutz=0.5)
    stoff("band", "86121b", "430910", abrieb="b04a42", glanz=0.3, rau=0.6)
    stoff("gamasche", "8d8068", "51463a", abrieb="a4967c", schmutz=0.8)

    def holz(name, hell, dunkel, lack=0.2, riss=1.0, kante="b08a5c", mass=1.0, fleck="140a07"):
        k = K(name)
        m, o = k.attr("muster"), k.attr("ort")
        v = k.mal(m, (1, 0.13, 1))
        wirr = k.rausch(k.mal(m, (2.2, 0.5, 2.2)), 1, 3)
        v = k.plus(v, k.mal(k.n("ShaderNodeCombineXYZ", X=wirr, Y=0.0, Z=wirr).outputs[0], 0.18))
        maser = k.rausch(k.mal(v, 30 * mass), 1, 4, 0.6)
        ringe = k.math("SINE", k.math("MULTIPLY", k.rausch(k.mal(v, 4.5 * mass), 1, 2), 62))
        poren = k.rampe(k.rausch(k.mal(k.mal(m, (1, 0.07, 1)), 75 * mass), 1, 2, 0.6), 0.6, 0.7)
        riss_ = k.rampe(k.zelle(k.mal(v, (11 * mass, 7 * mass, 11 * mass)), 1, "DISTANCE_TO_EDGE"), 0.045, 0.0)
        riss_ = k.math("MULTIPLY", riss_, k.rampe(k.rausch(o, 4.2, 2), 0.47, 0.6))
        f = k.misch(k.rampe(maser, 0.3, 0.7), lin(dunkel), lin(hell))
        f = k.misch(k.math("MULTIPLY", k.rampe(ringe, 0.1, 1), 0.34), f, lin(dunkel))
        f = k.misch(k.math("MULTIPLY", poren, 0.55), f, lin("0d0705"))
        sp, ao = k.spitzig(), k.winkel(0.07)
        f = k.misch(k.math("MULTIPLY", k.rampe(sp, 0.52, 0.6), 0.55), f, lin(kante))
        ruß = k.rampe(k.rausch(k.plus(o, (3, 9, 4)), 3.1, 6, 0.7), 0.5, 0.66)
        f = k.misch(k.math("MULTIPLY", ruß, 0.68), f, lin(fleck))
        f = k.misch(k.math("MULTIPLY", riss_, riss), f, lin("050303"))
        f = k.misch(k.math("MULTIPLY", k.rampe(ao, 0.9, 0.3), 0.85), f, lin("070404"))
        h = k.math("ADD", k.math("MULTIPLY", maser, 0.006), k.math("MULTIPLY", ringe, 0.0012))
        h = k.math("SUBTRACT", h, k.math("MULTIPLY", poren, 0.004))
        h = k.math("SUBTRACT", h, k.math("MULTIPLY", riss_, 0.018 * riss))
        # Kerben vom Schnitzmesser
        h = k.math("ADD", h, k.math("MULTIPLY", k.zelle(k.mal(m, (9, 4.5, 9)), 1), 0.012))
        r = k.math("SUBTRACT", k.math("ADD", 0.72, k.math("MULTIPLY", ruß, 0.2)), k.math("MULTIPLY", k.rampe(sp, 0.48, 0.56), lack), True)
        k.fertig(f, r, 0.0, h)

    holz("holz", "9a7047", "4b2f1b")
    holz("holz_blass", "ab9a80", "63523f", kante="cbbb9c")
    holz("holz_dunkel", "4c2f1e", "1c100a", kante="8a6340")
    holz("zahn", "b9a377", "6d5532", riss=0.6, kante="d0bd90", mass=1.3, fleck="2a130a")
    holz("bemalt_weiss", "c9bda6", "9a8c74", lack=0.35, riss=1.3, kante="8a6a48", mass=0.8)
    holz("bemalt_rot", "7e1a1e", "4c0f13", lack=0.35, riss=1.1, kante="a98060")
    holz("leer", "060405", "020102", riss=0, kante="0a0707", fleck="020102")

    def metall(name, hell, dunkel, rost, menge, rau=0.36, me=0.75):
        k = K(name)
        o = k.attr("ort")
        a = k.rausch(k.mal(o, 9), 1, 6, 0.7)
        b = k.rausch(k.plus(k.mal(o, 26), (4, 1, 7)), 1, 4, 0.7)
        sp, ao = k.spitzig(), k.winkel(0.05)
        f = k.misch(k.rampe(b, 0.3, 0.7), lin(dunkel), lin(hell))
        angriff = k.rampe(a, 0.62 - menge * 0.3, 0.72 - menge * 0.2)
        f = k.misch(k.math("MULTIPLY", k.rampe(sp, 0.51, 0.58), 0.6), f, lin(hell))
        f = k.misch(k.math("MULTIPLY", angriff, 0.85), f, k.misch(k.rampe(b, 0.35, 0.65), lin(rost[0]), lin(rost[1])))
        f = k.misch(k.math("MULTIPLY", k.rampe(ao, 0.9, 0.35), 0.85), f, lin("070504"))
        r = k.math("ADD", k.math("ADD", rau, k.math("MULTIPLY", angriff, 0.42)), k.math("MULTIPLY", b, 0.16), True)
        h = k.math("ADD", k.math("MULTIPLY", b, 0.004), k.math("MULTIPLY", angriff, 0.004))
        k.fertig(f, r, k.math("MULTIPLY", k.math("SUBTRACT", 1.0, k.math("MULTIPLY", angriff, 0.8)), me), h)

    metall("gold", "d2a04f", "8f6128", ("3c2a14", "1f3a32"), 0.35)
    metall("eisen", "8d8781", "45413f", ("3f1d10", "6e3218"), 0.5, 0.4)
    metall("kralle", "a69b8c", "3a3431", ("3a0c0a", "190807"), 0.55, 0.28)

    def leder(name, hell, dunkel):
        k = K(name)
        m, o = k.attr("muster"), k.attr("ort")
        narbe = k.zelle(k.mal(o, 21), 1, "DISTANCE_TO_EDGE")
        a = k.rausch(o, 4, 6, 0.7)
        sp, ao = k.spitzig(), k.winkel(0.07)
        f = k.misch(k.rampe(a, 0.3, 0.7), lin(dunkel), lin(hell))
        f = k.misch(k.math("MULTIPLY", k.rampe(narbe, 0.09, 0.0), 0.5), f, (0.004, 0.003, 0.003, 1))
        f = k.misch(k.math("MULTIPLY", k.rampe(sp, 0.51, 0.58), 0.55), f, lin("7c5c40"))
        oy = k.teile(o)[1]
        unten = k.rampe(k.math("ADD", oy, k.math("MULTIPLY", a, 0.9)), 1.0, 0.35)
        f = k.misch(k.math("MULTIPLY", unten, 0.6), f, lin("2b2119"))
        f = k.misch(k.math("MULTIPLY", k.rampe(ao, 0.9, 0.35), 0.85), f, lin("060404"))
        h = k.math("ADD", k.math("MULTIPLY", k.rampe(narbe, 0.0, 0.12), 0.006), k.math("MULTIPLY", a, 0.02))
        r = k.math("ADD", 0.42, k.math("ADD", k.math("MULTIPLY", a, 0.35), k.math("MULTIPLY", unten, 0.25)), True)
        k.fertig(f, r, 0.0, h)

    leder("leder", "2a1e1c", "100b0b")
    leder("leder_braun", "54341f", "24140c")

    def schnur(name, hell, dunkel, me=0.0, rau=0.7):
        k = K(name)
        m, o = k.attr("muster"), k.attr("ort")
        x, y, _ = k.teile(m)
        w = k.math("SINE", k.math("MULTIPLY", k.math("ADD", k.math("MULTIPLY", x, 9), k.math("MULTIPLY", y, 20)), 6.28318))
        a = k.rausch(o, 5, 5, 0.7)
        f = k.misch(k.rampe(w, -0.9, 0.5), lin(dunkel), lin(hell))
        f = k.misch(k.math("MULTIPLY", k.rampe(a, 0.48, 0.66), 0.7), f, lin("150e0a"))
        k.fertig(f, rau, k.math("MULTIPLY", k.rampe(a, 0.6, 0.45), me), k.math("MULTIPLY", w, 0.006))

    schnur("borte", "c8994a", "5c3c17", 0.5, 0.5)
    schnur("seil", "93815f", "3d3122")
    schnur("faden", "241a18", "0c0808")

    # Haar: Strähnen laufen entlang der Musterlänge
    k = K("haar")
    m, o = k.attr("muster"), k.attr("ort")
    a = k.rausch(k.mal(m, (62, 2.2, 1)), 1, 3, 0.6)
    b = k.rausch(k.mal(m, (16, 1.2, 1)), 1, 2, 0.5)
    f = k.misch(k.rampe(a, 0.36, 0.72), lin("0b0706"), lin("49352a"))
    f = k.misch(k.math("MULTIPLY", k.rampe(k.winkel(0.08), 0.85, 0.3), 0.8), f, lin("040303"))
    k.fertig(f, k.rampe(a, 0.3, 0.8, 0.75, 0.45), 0.0, k.math("ADD", k.math("MULTIPLY", a, 0.016), k.math("MULTIPLY", b, 0.02)))

    # Papier der Kirmeskarten: Lochrand und Stern, bewusst ohne Text
    k = K("papier")
    m, o = k.attr("muster"), k.attr("ort")
    a = k.rausch(o, 6, 5, 0.7)
    f = k.misch(k.rampe(a, 0.35, 0.65), lin("8f7a52"), lin("c3ad80"))
    x, y, _ = k.teile(m)
    rand = k.math("SINE", k.math("MULTIPLY", y, 6.28318 / 0.2))
    f = k.misch(k.rampe(rand, 0.86, 0.97), f, lin("701a1a"))
    f = k.misch(k.math("MULTIPLY", k.rampe(a, 0.52, 0.7), 0.7), f, lin("2b1c10"))
    k.fertig(f, 0.9, 0.0, k.math("MULTIPLY", a, 0.01))

    # Gesicht: das geschnitzte Bild von vorn aufgelegt, seitlich läuft echte Maserung weiter
    k = K("gesicht")
    m, o = k.attr("muster"), k.attr("ort")
    uv = k.attr("bild")
    b = k.bild(_img("GesichtFarbe", gesicht_farbe), uv, True, "EXTEND")
    h = k.teile(k.bild(_img("GesichtHoehe", gesicht_hoehe, False), uv, False, "EXTEND"))[0]
    ao, sp = k.winkel(0.07), k.spitzig()
    a = k.rausch(k.mal(m, (22, 3, 22)), 1, 4, 0.6)
    seite = k.misch(k.rampe(a, 0.3, 0.7), lin("57381f"), lin("9c6e42"))
    tiefe = k.teile(k.attr("seite"))[0]
    f = k.misch(tiefe, b, seite)
    f = k.misch(k.math("MULTIPLY", k.rampe(ao, 0.45, 0.08), 0.6), f, lin("080403"))
    r = k.math("SUBTRACT", 0.74, k.math("MULTIPLY", k.rampe(sp, 0.48, 0.56), 0.16))
    k.fertig(f, r, 0.0, k.math("ADD", k.math("MULTIPLY", h, 0.014), k.math("MULTIPLY", a, 0.003)))
