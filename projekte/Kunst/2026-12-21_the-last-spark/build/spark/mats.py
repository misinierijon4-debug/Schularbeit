"""mats.py - Materialbibliothek (Cycles-Shader). Alle Metalle: Bildtextur (CC0) in Box-Projektion auf Objektkoordinaten,
dazu Kantenverschleiss (Face-Attribut "edge"), Staub/Moos nach Weltnormale, Energie-Intarsien mit Wellenfront."""
import os
import bpy

TEX = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "tex")
SKY = []
GLOBAL = {}          # Name -> Value-Nodes, die pro Frame gesetzt werden


def img(name, tag):
    f = f"{name}_{tag}.jpg"
    im = bpy.data.images.get(f)
    if im is None:
        im = bpy.data.images.load(os.path.join(TEX, f)); im.name = f
        im.colorspace_settings.name = "sRGB" if tag == "diff" else "Non-Color"
    return im


class N:
    """Kleiner Helfer, um Knotenbaeume kompakt zu schreiben."""
    def __init__(self, mat):
        self.t = mat.node_tree; self.t.nodes.clear()
        self.out = self.t.nodes.new("ShaderNodeOutputMaterial")

    def __call__(self, typ, props=None, **inp):
        n = self.t.nodes.new("ShaderNode" + typ)
        for k, v in (props or {}).items(): setattr(n, k, v)
        for k, v in inp.items(): self.set(n, k, v)
        return n

    def sock(self, n, k):
        if isinstance(k, str) and k.startswith("i") and k[1:].isdigit(): return n.inputs[int(k[1:])]
        return n.inputs[k.replace("_", " ")]

    def set(self, n, k, v):
        s = self.sock(n, k)
        if isinstance(v, bpy.types.Node): v = v.outputs[0]
        if isinstance(v, bpy.types.NodeSocket): self.t.links.new(v, s)
        else:
            if hasattr(s, "default_value") and hasattr(s.default_value, "__len__") and hasattr(v, "__len__") and len(s.default_value) == 4 and len(v) == 3: v = (*v, 1)
            s.default_value = v

    def math(self, op, a, b=0.0, c=0.0, clamp=False):
        return self("Math", {"operation": op, "use_clamp": clamp}, i0=a, i1=b, i2=c).outputs[0]

    def mix(self, f, a, b, mode="MIX"):
        n = self("Mix", {"data_type": "RGBA", "blend_type": mode, "clamp_factor": True})
        self.set(n, "i0", f); self.set(n, "i6", a); self.set(n, "i7", b); return n.outputs[2]

    def mixf(self, f, a, b):
        n = self("Mix", {"data_type": "FLOAT", "clamp_factor": True}); self.set(n, "i0", f); self.set(n, "i2", a); self.set(n, "i3", b)
        return n.outputs[0]

    def ramp(self, x, a, b, c=0.0, d=1.0, smooth=True):
        n = self("MapRange", {"interpolation_type": "SMOOTHSTEP" if smooth else "LINEAR", "clamp": True} if smooth else {"clamp": True})
        for k, v in zip(("Value", "From_Min", "From_Max", "To_Min", "To_Max"), (x, a, b, c, d)): self.set(n, k, v)
        return n.outputs[0]

    def glob(self, name, default=0.0):
        n = self("Value"); n.outputs[0].default_value = default; GLOBAL.setdefault(name, []).append(n.outputs[0]); return n.outputs[0]


def new(name):
    m = bpy.data.materials.new(name)
    if m.node_tree is None: m.use_nodes = True
    return m, N(m)


def set_global(name, val):
    for s in GLOBAL.get(name, []): s.default_value = val


def pbr(name, tex, scale=1.0, tint=(1, 1, 1), sat=1.0, val=1.0, metal=None, rough=(.0, 1.0), bump=.35, bdist=.01, edge=None, edge_amt=1.0,
        dust=0.0, dust_col=(.17, .15, .125), moss=0.0, moss_tex=("concrete_moss", 1.5), grime=0.0, coat=0.0, spec=.5, world=False, verdigris=None, blend=.25):
    """edge=(Farbe, Rauheit): blankes Metall an Fasen. rough: Umskalierung der Texturrauheit."""
    m, n = new(name)
    co = n("TexCoord").outputs["Object"] if not world else n("NewGeometry").outputs["Position"]
    if not world:
        rnd = n("ObjectInfo").outputs["Random"]
        off = n("CombineXYZ", X=n.math("MULTIPLY", rnd, 37.0), Y=n.math("MULTIPLY", rnd, 91.0), Z=n.math("MULTIPLY", rnd, 53.0))
        co = n("VectorMath", {"operation": "ADD"}, i0=co, i1=off).outputs[0]
    mp = n("VectorMath", {"operation": "SCALE"}, i0=co, Scale=scale).outputs[0]
    P = {"projection": "BOX", "projection_blend": blend}
    d = n("TexImage", {**P, "image": img(tex, "diff")}, Vector=mp).outputs[0]
    arm = n("SeparateColor", i0=n("TexImage", {**P, "image": img(tex, "arm")}, Vector=mp).outputs[0])
    ao, rg, mt = arm.outputs[0], arm.outputs[1], arm.outputs[2]
    col = n("HueSaturation", Saturation=sat, Value=val, Color=d).outputs[0]
    col = n.mix(1.0, col, tint, "MULTIPLY")
    lum = n("RGBToBW", Color=d).outputs[0]
    r = n.ramp(rg, 0, 1, rough[0], rough[1], False)
    mtl = mt if metal is None else metal
    if verdigris:                                   # Patina in Vertiefungen / nach Textur
        vc, a, b = verdigris; k = n.ramp(lum, a, b)
        col = n.mix(k, col, vc); mtl = n.mixf(k, mtl, 0.05); r = n.mixf(k, r, .82)
    if edge:
        ec, er = edge
        att = n("Attribute", {"attribute_name": "edge"}).outputs["Fac"]
        k = n.math("MULTIPLY", att, n.ramp(rg, .25, .62, edge_amt, .15 * edge_amt))
        col = n.mix(k, col, ec); mtl = n.mixf(k, mtl, 1.0); r = n.mixf(k, r, er)
    nz = None
    if dust or moss:
        nz = n("SeparateXYZ", i0=n("NewGeometry").outputs["Normal"]).outputs[2]
    if dust:
        k = n.math("MULTIPLY", n.ramp(nz, .25, .95), n.ramp(lum, .02, .5, .75, 1.0)); k = n.math("MULTIPLY", k, dust)
        col = n.mix(k, col, dust_col); mtl = n.mixf(k, mtl, 0.0); r = n.mixf(k, r, .92)
    if moss:
        mt_, ms_ = moss_tex
        wp = n("NewGeometry").outputs["Position"]
        big = n("TexNoise", {"noise_dimensions": "3D"}, Vector=wp, Scale=.55, Detail=3.0, Roughness=.65).outputs[0]
        k = n.math("MULTIPLY", n.ramp(nz, .1, .75), n.ramp(n.math("ADD", big, n.math("MULTIPLY", lum, .25)), .62 - .3 * moss, .72 - .3 * moss))
        md = n("TexImage", {**P, "image": img(mt_, "diff")}, Vector=n("VectorMath", {"operation": "SCALE"}, i0=wp, Scale=ms_).outputs[0]).outputs[0]
        md = n.mix(1.0, md, (.60, .74, .42), "MULTIPLY")
        col = n.mix(k, col, md); mtl = n.mixf(k, mtl, 0.0); r = n.mixf(k, r, .95)
    if grime:
        col = n.mix(n.math("MULTIPLY", n.ramp(ao, .35, .95, 1.0, 0.0), grime), col, (.02, .016, .012))
    p = n("BsdfPrincipled", Base_Color=col, Metallic=mtl, Roughness=r, Specular_IOR_Level=spec, Coat_Weight=coat, Coat_Roughness=.12)
    if bump:
        b = n("Bump", Strength=bump, Distance=bdist, Height=lum); n.set(p, "Normal", b)
    n.set(n.out, "Surface", p)
    return m


def simple(name, col, metal=0.0, rough=.5, **kw):
    m, n = new(name); p = n("BsdfPrincipled", Base_Color=col, Metallic=metal, Roughness=rough, **kw); n.set(n.out, "Surface", p); return m


def emit(name, col, strength=1.0, glob=None, default=1.0):
    m, n = new(name); s = strength
    if glob: s = n.math("MULTIPLY", n.glob(glob, default), strength)
    n.set(n.out, "Surface", n("Emission", Color=col, Strength=s)); m.cycles.emission_sampling = "NONE"
    return m


def eye(name, glob, default, strength=10.0, c=(0.0, .012)):
    """Netzhaut aus Gluehfaeden: heller Kern, dunkler Pupillenring, radiale Faeden, die nach aussen verglimmen (Augenachse = lokale y-Achse)."""
    m, n = new(name); q = n("SeparateXYZ", i0=n("TexCoord").outputs["Object"]).outputs; x = n.math("SUBTRACT", q[0], c[0]); z = n.math("SUBTRACT", q[2], c[1]); M_ = n.math
    r = M_("SQRT", M_("ADD", M_("MULTIPLY", x, x), M_("MULTIPLY", z, z))); a = M_("ARCTAN2", z, x)
    no = n("TexNoise", Vector=n("CombineXYZ", X=M_("MULTIPLY", M_("COSINE", a), 9.0), Y=M_("MULTIPLY", M_("SINE", a), 9.0), Z=M_("MULTIPLY", r, 26.0)), Scale=1.0, Detail=2.0).outputs[0]
    fil = M_("POWER", M_("ABSOLUTE", M_("SINE", M_("ADD", M_("MULTIPLY", a, 27.0), M_("MULTIPLY", no, 7.0)))), 2.2); rim = n.ramp(r, .066, .030); inner = n.ramp(r, .0165, .021); core = n.ramp(r, .0150, .0050)
    ring = M_("MULTIPLY", n.ramp(r, .0175, .0190), n.ramp(r, .0225, .0205)); g2 = M_("MULTIPLY", n.ramp(r, .0435, .0450), n.ramp(r, .0480, .0465))
    k = M_("ADD", M_("MULTIPLY", M_("MULTIPLY", inner, M_("ADD", M_("MULTIPLY", rim, rim), .035)), M_("ADD", M_("MULTIPLY", fil, .62), .05)), M_("ADD", M_("MULTIPLY", core, 1.25), M_("ADD", M_("MULTIPLY", ring, .55), M_("MULTIPLY", g2, .22)))); k = M_("MAXIMUM", k, n.ramp(r, .092, .100))
    n.set(n.out, "Surface", n("Emission", Color=n.mix(n.math("MINIMUM", k, 1.0), (1.0, .30, .035), (1.0, .68, .30)), Strength=M_("MULTIPLY", M_("MULTIPLY", n.glob(glob, default), strength), k))); m.cycles.emission_sampling = "NONE"; return m


def energy(name, col=(1.0, .5, .13), hot=(1, .82, .5), strength=9.0, dormant=(.012, .017, .016), centre=(0, 0, 0)):
    """Energie-Intarsie: dunkles Glas, bis die Wellenfront (Global 'front', Radius ums Herz) sie erreicht."""
    m, n = new(name)
    pos = n("NewGeometry").outputs["Position"]
    d = n("VectorMath", {"operation": "DISTANCE"}, i0=pos, i1=centre).outputs["Value"]
    fr = n.glob("front", -10.0)
    x = n.math("SUBTRACT", fr, d)
    on = n.ramp(x, 0, 1.2); head = n.math("MULTIPLY", on, n.ramp(x, 1.0, 9.0, 2.6, 0.0))
    ph = n.math("ADD", n.math("MULTIPLY", d, .8), n.math("MULTIPLY", n.glob("time", 0.0), -5.0))
    pulse = n.math("ADD", n.math("MULTIPLY", n.math("SINE", ph), .22), .78)
    s = n.math("MULTIPLY", n.math("ADD", n.math("MULTIPLY", on, pulse), head), strength)
    e = n("Emission", Color=n.mix(n.ramp(x, .5, 7.0, 1.0, 0.0), col, hot), Strength=s)
    b = n("BsdfPrincipled", Base_Color=dormant, Roughness=.18, Metallic=0.0)
    n.set(n.out, "Surface", n("AddShader", i0=b, i1=e)); m.cycles.emission_sampling = "NONE"
    return m


def glass(name, col=(1, 1, 1), ior=1.45, rough=0.0, thin=False, tint_gloss=1.0):
    m, n = new(name)
    if thin:      # duennes Schutzglas: Fresnel-Reflexion + freie Durchsicht (keine Refraktionstiefe noetig)
        fr = n("Fresnel", IOR=ior); g = n("BsdfAnisotropic", Color=(1, 1, 1), Roughness=rough) if False else n("BsdfGlossy", Color=(1, 1, 1), Roughness=rough)
        n.set(n.out, "Surface", n("MixShader", i0=fr, i1=n("BsdfTransparent", Color=col), i2=g))
    else:
        n.set(n.out, "Surface", n("BsdfGlass", Color=col, Roughness=rough, IOR=ior))
    return m


def leaf(name, a=(.05, .16, .025), b=(.16, .30, .05), trans=(.30, .55, .06), veins=True):
    """Blatt: diffuse + Transluzenz (organisches Material, Licht scheint durch)."""
    m, n = new(name)
    rnd = n("NewGeometry").outputs["Random Per Island"]
    no = n("TexNoise", Vector=n("TexCoord").outputs["Object"], Scale=14.0, Detail=3.0).outputs[0]
    c = n.mix(n.math("ADD", n.math("MULTIPLY", rnd, .6), n.math("MULTIPLY", no, .4)), a, b)
    p = n("BsdfPrincipled", Base_Color=c, Roughness=.42, Specular_IOR_Level=.45)
    t = n("BsdfTranslucent", Color=n.mix(rnd, trans, tuple(x * .55 for x in trans)))
    n.set(n.out, "Surface", n("MixShader", i0=.42, i1=p, i2=t))
    return m


def library():
    GLOBAL.clear(); L = {}
    steelE = ((.62, .60, .57), .28); warmE = ((.78, .56, .34), .3)
    # --- Roboter (Objektkoordinaten, Masse ~1 Einheit)
    L["enamel"] = pbr("enamel", "rusty_metal_02", 1.55, (1.02, .97, .86), .85, 1.12, 0.0, (.12, .75), .25, .004, steelE, 1.0, coat=.35, grime=.35)
    L["enamel2"] = pbr("enamel2", "rusty_metal_04", 1.3, (.34, .62, .60), .7, 1.25, 0.0, (.12, .8), .3, .004, steelE, 1.0, coat=.2, grime=.35)
    L["enamel_s"] = pbr("enamel_s", "rusty_metal_04", 1.2, (.80, .78, .72), .5, .62, .25, (.4, 1.0), .5, .006, steelE, .5, dust=.6, moss=.66, grime=.5)
    L["enamel_s2"] = pbr("enamel_s2", "rusty_metal_05", 1.3, (.55, .62, .62), .5, .6, .4, (.4, 1.0), .5, .006, steelE, .5, dust=.6, moss=.5, grime=.5)
    L["copper"] = pbr("copper", "metal_plate_02", 1.7, (1.0, .50, .29), .5, 2.6, 1.0, (.18, .62), .15, .003, warmE, 1.0, verdigris=((.10, .27, .22), .30, .55))
    L["brass"] = pbr("brass", "metal_plate_02", 2.3, (1.0, .69, .32), .3, 3.1, 1.0, (.12, .5), .1, .002, ((.95, .74, .42), .18), 1.0, grime=.4)
    L["steel"] = pbr("steel", "metal_plate_02", 2.0, (.86, .88, .92), .2, 2.0, 1.0, (.15, .55), .12, .002, ((.75, .75, .75), .2), 1.0, grime=.3)
    L["chrome"] = simple("chrome", (.82, .82, .84), 1.0, .09)
    L["dark"] = pbr("dark", "metal_plate_02", 1.5, (.5, .55, .6), .3, .55, .7, (.3, .8), .2, .003, steelE, .8)
    L["rubber"] = simple("rubber", (.018, .018, .02), 0, .62)
    L["void"] = simple("void", (.004, .004, .005), 0, .4)
    L["lens"] = glass("lens", (.97, .985, 1.0), 1.5, 0.0, thin=True)
    L["eye"] = eye("eye", "eye", 1.0)
    L["eye_sib"] = eye("eye_sib", "eye_sib", 0.0)
    L["core"] = emit("core", (1.0, .55, .2), 3.0, "core", .25)
    # --- Welt
    L["iron"] = pbr("iron", "rusty_metal_05", .42, (.62, .66, .70), .55, .62, .55, (.25, .95), .5, .02, steelE, .9, dust=.55, moss=0)
    L["ironmoss"] = pbr("ironmoss", "rusty_metal_05", .33, (.55, .62, .66), .5, .55, .45, (.3, 1.0), .5, .03, steelE, .7, dust=.6, moss=.62)
    L["rust"] = pbr("rust", "rust_coarse_01", .35, (.75, .72, .72), .85, .6, .25, (.45, 1.0), .5, .02, steelE, .6, dust=.45)
    L["plate"] = pbr("plate", "metal_plate_02", .45, (.80, .84, .86), .35, 1.0, .85, (.22, .85), .35, .012, steelE, .9, dust=.5, moss=.36)
    L["tread"] = pbr("tread", "metal_plate", .9, (.95, .97, 1.0), .6, .9, .8, (.25, .9), .9, .014, steelE, .8, dust=.45, moss=.42)
    L["verdigris"] = pbr("verdigris", "metal_plate_02", .5, (1.0, .55, .33), .45, 1.9, .95, (.25, .75), .25, .012, warmE, 1.0, dust=.35, verdigris=((.085, .235, .20), .16, .36))
    L["irisbronze"] = pbr("irisbronze", "rusty_metal_04", .13, (.95, .78, .55), .75, 1.0, .55, (.3, .85), .5, .03, warmE, 1.0, dust=.2, verdigris=((.09, .24, .21), .16, .34), grime=.4)
    L["wbrass"] = pbr("wbrass", "metal_plate_02", .7, (1.0, .66, .30), .3, 2.4, 1.0, (.18, .6), .2, .01, ((.95, .74, .42), .2), 1.0, dust=.35, grime=.4)
    L["rail"] = pbr("rail", "metal_plate_02", 1.1, (1.0, .67, .33), .3, 2.6, 1.0, (.12, .42), .08, .004, ((.95, .74, .42), .18), 1.0, grime=.3)
    L["chain"] = pbr("chain", "rust_coarse_01", 1.2, (.72, .70, .70), .6, .8, .8, (.3, .85), .3, .004)
    L["shell"] = pbr("shell", "rusty_metal_02", .11, (.80, .84, .86), .8, .75, .1, (.4, 1.0), .5, .08, steelE, .5, dust=.4, moss=.45, moss_tex=("concrete_moss", .3))
    L["shellin"] = pbr("shellin", "metal_plate_02", .075, (.62, .70, .74), .4, .62, .6, (.35, 1.0), .6, .1, None, dust=.3)
    L["mossbase"] = simple("mossbase", (.022, .035, .010), 0, .95)
    L["energy"] = energy("energy", (1.0, .36, .06), (1, .66, .32), 3.4)
    L["lampglass"] = energy("lampglass", (1.0, .45, .12), (1, .7, .36), 6.0, (.05, .05, .045))
    L["skyglow"] = emit("skyglow", (.55, .78, 1.0), 1.0, "sky", 6.0); L["skyglow"].cycles.emission_sampling = "AUTO"; SKY.append(L["skyglow"])
    # --- Kugel
    L["orbglass"] = glass("orbglass", (.985, .99, 1.0), 1.46, 0.0)
    L["bubble"] = glass("bubble", (1, 1, 1), .75, 0.0)
    m, n = new("plasma"); h = n("Attribute", {"attribute_name": "edge"}).outputs["Fac"]
    n.set(n.out, "Surface", n("Emission", Color=n.mix(h, (1.0, .30, .030), (1.0, .66, .22)), Strength=n.math("MULTIPLY", n.glob("orb", 1.0), n.math("ADD", n.math("MULTIPLY", n.math("POWER", h, 2.0), 7.5), .7)))); m.cycles.emission_sampling = "NONE"; L["plasma"] = m
    L["plasmacore"] = emit("plasmacore", (1, .66, .30), 7.0, "orb", 1.0)
    L["chip"] = pbr("chip", "rust_coarse_01", 1.0, (.9, .8, .75), .9, .9, .1, (.6, 1.0), .2); L["spark"] = emit("spark", (1.0, .46, .12), 26.0)
    # --- organisch
    L["moss"] = leaf("moss", (.018, .045, .008), (.06, .12, .018), (.12, .22, .025))
    L["leaf"] = leaf("leaf")
    L["fern"] = leaf("fern", (.025, .085, .018), (.07, .17, .03), (.16, .36, .05))
    L["stem"] = simple("stem", (.10, .17, .045), 0, .5)
    L["petal"] = leaf("petal", (.85, .62, .52), (.95, .78, .66), (1.0, .6, .42))
    L["bark"] = pbr("bark", "bark_willow", .5, (1, .95, .9), .8, .9, 0.0, (.6, 1.0), .8, .03, moss=.35)
    return L
