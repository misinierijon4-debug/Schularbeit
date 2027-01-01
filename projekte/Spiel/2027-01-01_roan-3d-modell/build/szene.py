"""Schauplaetze und fertige Bilder.  python szene.py <blend> <texturen> <ausgabe.png> <ruhig|fehler|jagd> [spp] [breite]"""
import sys, bpy, numpy as np
from mathutils import Vector, Matrix
import posen, studio, bauen
from geo import *
from studio import kamera, render

def flaeche(*a, nebel=False, **k): o = studio.flaeche(*a, **k); o.visible_volume_scatter = nebel; return o

TEX = None; _m = {}
def mat(n):
    if n not in _m:
        _m[n] = bauen.material(n, TEX) if n not in EIGEN else EIGEN[n]()
    return _m[n]
def einfach(name, farbe, rauh=.5, metall=0., emi=None, st=0., glas=False):
    def f():
        m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*farbe, 1); b.inputs["Roughness"].default_value = rauh; b.inputs["Metallic"].default_value = metall
        if emi: b.inputs["Emission Color"].default_value = (*emi, 1); b.inputs["Emission Strength"].default_value = st
        return m
    return f
def leuchtbild(name, datei, st):
    def f():
        m = bpy.data.materials.new(name); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = N["Principled BSDF"]; t = N.new("ShaderNodeTexImage"); t.image = bauen.bild(TEX, datei); L.new(t.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = st; b.inputs["Base Color"].default_value = (.01, .01, .012, 1); b.inputs["Roughness"].default_value = .08; return m
    return f
EIGEN = {"eisen": einfach("eisen", (.030, .032, .034), .45, .9), "fensterholz": einfach("fensterholz", (.022, .024, .027), .55), "roehre": einfach("roehre", (1, 1, 1), .5, 0, (1, .90, .70), 9), "weissblech": einfach("weissblech", (.30, .29, .25), .5, .2),
         "scheibe": leuchtbild("scheibe", "regen_farbe", 5.), "birne": einfach("birne", (1, 1, 1), .5, 0, (1, .60, .22), 60), "rotlicht": einfach("rotlicht", (.6, .02, .01), .2, 0, (1, .03, .015), 14), "silber": einfach("silber", (.75, .75, .78), .28, 1.), "schokolade": einfach("schokolade", (.060, .022, .010), .32), "bleistift": einfach("bleistift", (.55, .33, .06), .5), "schwarz": einfach("schwarz", (.008, .008, .008), .8),
         "kreidestueck": einfach("kreidestueck", (.72, .69, .64), .95), "drahtglas": einfach("drahtglas", (.35, .05, .04), .25, 0, (1, .05, .03), .25)}


def obj(name, teile, mname, M4=None):
    vs, fs, us, k = [], [], [], 0
    for v, f, u in teile:
        f = np.asarray(f); u = np.asarray(u, float)
        if f.shape[1] == 3: f = np.c_[f, f[:, 2]]; u = np.concatenate([u, u[:, 2:]], 1)
        vs.append(v); fs.append(f + k); us.append(u); k += len(v)
    v = np.concatenate(vs)
    if M4 is not None: v = v @ np.asarray(M4)[:3, :3].T + np.asarray(M4)[:3, 3]
    return bauen.netz(name, v, np.concatenate(fs), np.concatenate(us), mat(mname))

def box(mi, ma, r=.006, uvs=.45, n=(6, 6, 6), wob=0., seed=0): v, f, u = rundbox(mi, ma, r, n, wob, seed); return v, f, u / uvs
def quad(p, uv=((0, 0), (1, 0), (1, 1), (0, 1))): return np.array(p, float), np.array([[0, 1, 2, 3]]), np.array([uv], float)
def dreh4(ort, grad): return m4(posen.RZ(grad), ort)
m4 = posen.m4


def boden(x0, x1, y0, y1, uvs=1.5): obj("Boden", [quad([(x0, y0, 0), (x1, y0, 0), (x1, y1, 0), (x0, y1, 0)], [(x0 / uvs, y0 / uvs), (x1 / uvs, y0 / uvs), (x1 / uvs, y1 / uvs), (x0 / uvs, y1 / uvs)])], "boden")
def wand(p0, p1, z0, z1, mname="putz", uvs=2.2):
    p0, p1 = np.array(p0, float), np.array(p1, float); L = np.linalg.norm(p1 - p0); obj("Wand", [quad([(*p0, z0), (*p1, z0), (*p1, z1), (*p0, z1)], [(0, z0 / uvs), (L / uvs, z0 / uvs), (L / uvs, z1 / uvs), (0, z1 / uvs)])], mname)


def fenster(x, y0, y1, z0, z1, sp=3, ze=5, licht=60, bogen=True):
    """Hohes Sprossenfenster in der linken Wand (Normale +x)."""
    b = y1 - y0; obj("Scheibe", [quad([(x - .05, y1, z0), (x - .05, y0, z0), (x - .05, y0, z1), (x - .05, y1, z1)], [(0, 0), (.9, 0), (.9, 1), (0, 1)])], "scheibe")
    t = [box((x - .10, y0 - .09, z0 - .10), (x + .09, y0 + .03, z1 + .08)), box((x - .10, y1 - .03, z0 - .10), (x + .09, y1 + .09, z1 + .08)), box((x - .10, y0 - .09, z1 - .02), (x + .10, y1 + .09, z1 + .12)), box((x - .10, y0 - .13, z0 - .13), (x + .22, y1 + .13, z0 - .04))]
    for k in range(1, sp): q = y0 + b * k / sp; t.append(box((x - .045, q - .022, z0), (x + .012, q + .022, z1)))
    for k in range(1, ze): q = z0 + (z1 - z0) * k / ze; w = .040 if k == ze - 2 else .020; t.append(box((x - .045, y0, q - w), (x + .016, y1, q + w)))
    obj("Fensterrahmen", t, "fensterholz")
    l = flaeche((x + .03, (y0 + y1) / 2, (z0 + z1) / 2), (x + 3, (y0 + y1) / 2 - .2, (z0 + z1) / 2 - 1.2), b, licht, (.38, .66, 1.), form=(z1 - z0), nebel=True); l.visible_camera = False; l.visible_glossy = False


_kl = {}
def schulbank(ort, grad=0., stuhl=True):
    if "t" not in _kl:
        ho = [box((-.36, -.25, .735), (.36, .25, .775), .012), box((-.33, -.22, .60), (.33, .22, .615)), box((-.33, .20, .60), (.33, .215, .735))]
        ei = [draht(np.array([[sx * .32, sy * .21, 0], [sx * .32, sy * .21, .735]]), .014) for sx in (-1, 1) for sy in (-1, 1)] + [draht(np.array([[sx * .32, -.21, .12], [sx * .32, .21, .12]]), .011, (0, 0, 1)) for sx in (-1, 1)]
        _kl["t"] = (obj("Bank", ho, "holz"), obj("Bankgestell", ei, "eisen"))
        ho = [box((-.20, -.20, .44), (.20, .20, .465), .012), box((-.20, .18, .66), (.20, .205, .88), .012)]
        ei = [draht(spline([(sx * .18, -.17, 0), (sx * .18, -.165, .22), (sx * .175, -.16, .44)], 8), .012) for sx in (-1, 1)] + [draht(spline([(sx * .18, .21, 0), (sx * .18, .18, .44), (sx * .18, .215, .86)], 12), .012) for sx in (-1, 1)]
        _kl["s"] = (obj("Stuhl", ho, "holz"), obj("Stuhlgestell", ei, "eisen"))
        for o in _kl["t"] + _kl["s"]: o.hide_render = True
    for art, dy in (("t", 0), ("s", -.42)):
        if art == "s" and not stuhl: continue
        for o in _kl[art]:
            n = o.copy(); n.hide_render = False; A = dreh4(ort, grad) @ m4(np.eye(3) if art == "t" else posen.RZ(180), (0, dy, 0)); n.matrix_world = Matrix(A.tolist()); bpy.context.scene.collection.objects.link(n)


def lampe(ort, st=26, neig=0., dreh=0., gr=1.):
    """Messing-Pultlampe."""
    M4 = dreh4(ort, dreh); z = .40 * gr; P, UV = drehkoerper(dichte_linie([(1e-4, .030), (.03, .030), (.05, .026), (.085, .016), (.095, .010), (.095, 0)], 40), 48); a = gitter(P, UV, True, aussen=V(0, 0, -.1))
    st_ = draht(np.array([[0, 0, .02], [0, 0, z]]), .009); kn = [drehkoerper([(1e-4, .016), (.012, .012), (.016, 0), (.012, -.012), (1e-4, -.016)], 20)]; t = [a, st_]
    for h in (.06, .20 * gr, z): P, UV = kn[0]; v, f, u = gitter(P, UV, True); t.append((v + V(0, 0, h), f[:, ::-1], u[:, ::-1]))
    obj("Lampenfuss", t, "messing", M4); th = np.linspace(0, np.pi / 2, 24); P, UV = drehkoerper(np.c_[np.maximum(.155 * np.sin(th), 1e-4), .125 * np.cos(th)] * gr, 64); N = posen.RY(neig)
    v, f, u = gitter(P, UV, True, dicke=.003, aussen=V(0, 0, 0)); obj("Lampenschirm", [(v @ N.T + V(0, 0, z - .04), f, u)], "messing", M4)
    P, UV = drehkoerper([(1e-4, .032), (.018, .026), (.028, .008), (.026, -.010), (.014, -.024), (1e-4, -.028)], 24); v, f, u = gitter(P, UV, True); obj("Gluehbirne", [(v @ N.T + N @ V(0, 0, .030) + V(0, 0, z - .04), f[:, ::-1], u[:, ::-1])], "birne", M4)
    l = bpy.data.lights.new("Lampenlicht", "POINT"); l.energy = st; l.color = (1, .62, .26); l.shadow_soft_size = .03; o = bpy.data.objects.new("Lampenlicht", l); o.location = (M4 @ np.r_[N @ V(0, 0, -.035) + V(0, 0, z - .04), 1])[:3]; bpy.context.scene.collection.objects.link(o)


def pult(ort, grad=0., schublade=True, hoehe=.98):
    """Lehrerpult; in der offenen Schublade liegt die Schokolade aus Alans Fabrik."""
    M4 = dreh4(ort, grad); b, t_, h = 1.50, .72, hoehe; T = [box((-b / 2, -t_ / 2, h - .045), (b / 2, t_ / 2, h), .014, n=(60, 30, 2), wob=.0012), box((-b / 2 + .02, -t_ / 2 + .02, h - .075), (b / 2 - .02, t_ / 2 - .02, h - .045), .01)]
    sb = .46
    for sx in (-1, 1):
        x0, x1 = (-b / 2 + .04, -b / 2 + .04 + sb) if sx < 0 else (b / 2 - .04 - sb, b / 2 - .04)
        T += [box((x0, -t_ / 2 + .05, .08), (x0 + .025, t_ / 2 - .04, h - .07)), box((x1 - .025, -t_ / 2 + .05, .08), (x1, t_ / 2 - .04, h - .07)), box((x0, t_ / 2 - .06, .08), (x1, t_ / 2 - .04, h - .07)), box((x0 - .015, -t_ / 2 + .035, 0), (x1 + .015, t_ / 2 - .025, .085), .012), box((x0, -t_ / 2 + .05, h - .36), (x1, t_ / 2 - .04, h - .345))]
        for k, (z0, z1) in enumerate(((h - .335, h - .095), (.34, h - .365), (.10, .325))):
            zug = .34 if (sx < 0 and k == 0 and schublade) else 0.; y = -t_ / 2 + .035 - zug
            T += [box((x0 + .012, y, z0), (x1 - .012, y + .022, z1), .006), box((x0 + .045, y - .008, z0 + .03), (x1 - .045, y + .004, z1 - .03), .005)]
            if zug: T += [box((x0 + .03, y + .02, z0 + .02), (x0 + .042, y + .48, z1 - .05)), box((x1 - .042, y + .02, z0 + .02), (x1 - .03, y + .48, z1 - .05)), box((x0 + .03, y + .02, z0 + .02), (x1 - .03, y + .48, z0 + .032))]
            obj("Griff", [draht(spline([((x0 + x1) / 2 - .045, y - .008, (z0 + z1) / 2), ((x0 + x1) / 2 - .035, y - .030, (z0 + z1) / 2 - .008), ((x0 + x1) / 2 + .035, y - .030, (z0 + z1) / 2 - .008), ((x0 + x1) / 2 + .045, y - .008, (z0 + z1) / 2)], 20), .005)], "messing", M4)
            if zug:                       # Tafel Schokolade: ausgewickelt, Folie, Stuecke
                s4 = M4 @ m4(posen.RZ(-10) @ posen.RX(62) @ posen.RZ(8), ((x0 + x1) / 2 - .02, y + .085, z1 + .012)); st = []
                for i in range(6):
                    for j in range(3): st.append(box((-.155 + i * .032, -.055 + j * .036, 0), (-.126 + i * .032, -.022 + j * .036, .015), .005, n=(3, 3, 1)))
                st.append(box((-.157, -.057, -.004), (.06, .053, .004), .002)); obj("Schokolade", st, "schokolade", s4)
                obj("Schokoladenpapier", [quad([(-.01, -.062, .0165), (.165, -.062, .0165), (.165, .058, .0165), (-.01, .058, .0165)]), quad([(-.01, -.062, -.006), (.165, -.062, -.006), (.165, -.062, .0165), (-.01, -.062, .0165)], ((0, 0), (1, 0), (1, .1), (0, .1)))], "schoko", s4)
                u, v_ = np.meshgrid(np.linspace(0, 1, 40), np.linspace(0, 1, 30)); z_ = .0175 + .010 * np.abs(rausch3(np.stack([u * 14, v_ * 12, 0 * u], -1), 5)) * (1 - u) ; obj("Alufolie", [gitter(np.stack([-.050 + .05 * u - .012 * np.abs(np.sin(v_ * 17)) * (1 - u), -.066 + .128 * v_, z_], -1), np.stack([u, v_], -1))], "silber", s4)
        T.append(box((-b / 2 + .04 + sb, t_ / 2 - .07, .30), (b / 2 - .04 - sb, t_ / 2 - .05, h - .07)))
    obj("Pult", T, "holz", M4); return M4


def buecher(ort, grad, n=2, seed=0):
    r = np.random.default_rng(seed); z = 0
    for k in range(n):
        w, d, h = r.uniform(.20, .26), r.uniform(.15, .19), r.uniform(.028, .05); M4 = dreh4(V(*ort) + V(0, 0, z), grad + r.uniform(-14, 14)); obj("Buchdeckel", [box((-w / 2, -d / 2, 0), (w / 2, d / 2, .004), .002), box((-w / 2, -d / 2, h - .004), (w / 2, d / 2, h), .002), box((-w / 2, d / 2 - .006, 0), (w / 2, d / 2, h), .003)], ["buch", "guertel", "flicken"][(k + seed) % 3], M4); obj("Buchseiten", [box((-w / 2 + .006, -d / 2 + .006, .004), (w / 2 - .006, d / 2 - .004, h - .004), .002, .12)], "papier", M4); z += h


def stiftebecher(ort):
    M4 = dreh4(ort, 0); P, UV = drehkoerper([(1e-4, .002), (.036, .002), (.036, .10), (.033, .10), (.033, .006), (1e-4, .006)], 40); obj("Becher", [gitter(P, UV, True)], "messing", M4); r = np.random.default_rng(3); t = []
    for k in range(5): a = r.uniform(0, 6.3); t.append(draht(np.array([[.018 * np.cos(a), .018 * np.sin(a), .01], [.034 * np.cos(a), .034 * np.sin(a), r.uniform(.14, .18)]]), .0038, (1, 0, 0), 6, spitz=(1, .1)))
    obj("Stifte", t, "bleistift", M4)


def heft(M4):
    """Aufgeschlagenes Klassenbuch. Lokal: x quer, y hoch, Falz bei x=0."""
    b, h = .40, .56; u = np.linspace(0, 1, 50)[:, None]; v_ = np.linspace(0, 1, 40)[None]; pr = lambda u: .050 * np.sin(np.pi * np.clip(u, 0, 1) ** .55) ** .8 * (1 - .35 * u) + .006
    for sg in (-1, 1):
        z = pr(u) + .0016 * rausch3(stapel([u * 3, v_ * 3, 0 * u + sg], -1), 9); P = stapel([sg * u * b, (v_ - .5) * h, z], -1); uv = stapel([u if sg > 0 else 1 - u, v_], -1); obj("Heftseite", [gitter(P, uv, aussen=V(0, 0, -5))], "heft", M4)
        t = np.linspace(0, 1, 30)[:, None]
        for yy in (-1, 1): uu = np.linspace(0, 1, 50)[None]; q = stapel([sg * uu * (b - .004 * (1 - t)), yy * (h / 2 - .003 * np.sin(t * 40)), .004 + t * (pr(uu) - .004)], -1); obj("Heftkante", [gitter(q, stapel([uu, t * .5], -1), aussen=V(0, 0, .01))], "papier", M4)
        q = stapel([sg * (b + .004 * np.sin(t * 50) - .010 * (1 - t)), (v_ - .5) * h, .004 + t * (pr(1.) - .004)], -1); obj("Heftkante", [gitter(q, stapel([v_, t * .5], -1), aussen=V(0, 0, .01))], "papier", M4)
    obj("Heftdeckel", [box((-b - .015, -h / 2 - .012, -.004), (b + .015, h / 2 + .012, .005), .004, .2)], "buch", M4)


def staub(pkt, r, mname="kreidestueck", seed=0):
    """Viele kleine Kreidebrocken als ein Netz."""
    rng = np.random.default_rng(seed); n = len(pkt); o = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], float); F = np.array([[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]])
    v = o[None] * rng.uniform(.5, 1.3, (n, 6, 1)); q, _ = np.linalg.qr(rng.normal(size=(n, 3, 3))); v = (v @ q) * np.broadcast_to(r, (n,))[:, None, None] + np.asarray(pkt)[:, None]; f = (F[None] + 6 * np.arange(n)[:, None, None]).reshape(-1, 3); ob = obj("Kreidestaub", [(v.reshape(-1, 3), f, np.zeros((len(f), 3, 2)))], mname); ob.data.shade_flat(); return ob


def schwebstaub(mi, ma, n, seed=1, r=(.0006, .0022)): g = np.random.default_rng(seed); staub(g.uniform(mi, ma, (n, 3)), g.uniform(*r, n) * (1 + 2 * (g.random(n) > .985)), seed=seed)


def dunst(mi, ma, dichte, farbe=(1, 1, 1)):
    bpy.ops.mesh.primitive_cube_add(); o = bpy.context.object; o.name = "Dunst"; o.scale = (np.array(ma) - mi) / 2; o.location = (np.array(ma) + mi) / 2; m = bpy.data.materials.new("Dunst"); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; N.remove(N["Principled BSDF"]); v = N.new("ShaderNodeVolumePrincipled"); v.inputs["Density"].default_value = dichte; v.inputs["Anisotropy"].default_value = .45; v.inputs["Color"].default_value = (*farbe, 1); L.new(v.outputs[0], N["Material Output"].inputs["Volume"]); o.data.materials.append(m)


def roehrenlampe(ort, grad, L=2.3, st=70, farbe=(1, .86, .62)):
    M4 = dreh4(ort, grad); obj("Lampenkasten", [box((-L / 2, -.11, .02), (L / 2, .11, .10), .01), box((-L / 2, -.13, -.01), (L / 2, -.105, .05)), box((-L / 2, .105, -.01), (L / 2, .13, .05))], "weissblech", M4)
    obj("Roehren", [draht(np.array([[-L / 2 + .05, y, -.005], [L / 2 - .05, y, -.005]]), .018, (0, 0, 1), 12) for y in (-.05, .05)], "roehre", M4); obj("Aufhaengung", [draht(np.array([[x, 0, .1], [x, 0, 1.6]]), .008) for x in (-L * .36, L * .36)], "eisen", M4)
    l = flaeche(V(*ort) + V(0, 0, -.05), V(*ort) + V(0, 0, -3), L, st, farbe, form=.22); l.rotation_euler = (0, 0, np.radians(grad)); l.visible_camera = False


def wandtafel(x0, x1, y, z0, h=None):
    h = h or (x1 - x0) * 1408 / 3072; obj("Wandtafel", [quad([(x0, y, z0), (x1, y, z0), (x1, y, z0 + h), (x0, y, z0 + h)])], "tafel"); b = .06; obj("Tafelholz", [box((x0 - b, y - .04, z0 - b), (x1 + b, y + .02, z0)), box((x0 - b, y - .04, z0 + h), (x1 + b, y + .02, z0 + h + b)), box((x0 - b, y - .04, z0), (x0, y + .02, z0 + h)), box((x1, y - .04, z0), (x1 + b, y + .02, z0 + h)), box((x0 - b, y - .13, z0 - b - .02), (x1 + b, y, z0 - b + .005))], "holz")
    r = np.random.default_rng(2); obj("Kreide", [draht(np.array([[x, y - .09, z0 - b + .013], [x + r.uniform(.03, .08), y - .09 + r.uniform(-.02, .02), z0 - b + .013]]), .0065, (0, 0, 1)) for x in r.uniform(x0 + .2, x1 - .2, 9)], "kreidestueck")


def uhr(x, y, z, r=.31, std=11, minute=47):
    n = 72; a = np.linspace(0, 2 * np.pi, n, endpoint=False); v = np.r_[np.stack([r * np.cos(a), 0 * a, r * np.sin(a)], 1), [[0, 0, 0]]]; k = np.arange(n); f = np.stack([k, (k + 1) % n, np.full(n, n)], 1); obj("Zifferblatt", [(v, f, v[f][..., [0, 2]] / (2 * r) + .5)], "uhr", m4(np.eye(3), (x, y - .035, z)))
    R = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1); obj("Uhrgehaeuse", [ring(r + .012, .030, m4(R, (x, y - .030, z)), 72, 14)], "holz")
    t = []
    for w, L, d in (((std + minute / 60) * 30, .55, .011), (minute * 6, .82, .007)): q = V(np.sin(np.radians(w)), 0, np.cos(np.radians(w))); t.append(draht(np.array([-q * .06, q * L * .7 * r, q * L * r]), d, (0, -1, 0), 6, spitz=(1, .2)))
    obj("Zeiger", t, "schwarz", m4(np.eye(3), (x, y - .050, z)))


def lautsprecher(x, y, z, s=.19):
    obj("Lautsprecher", [box((x - s, y - .20, z - s * 1.05), (x + s, y, z + s * 1.05), .012)], "fensterholz"); R = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1); obj("Lautsprecherring", [ring(s * .74, .010, m4(R, (x, y - .203, z)), 48, 10)] + [draht(np.array([[x - w, y - .206, z + q], [x + w, y - .206, z + q]]), .0032, (0, -1, 0), 6) for q in np.linspace(-s * .66, s * .66, 15) for w in [np.sqrt(max(0, (s * .72) ** 2 - q * q))]], "eisen")


def klassenzimmer(y_hint=2.9, x_f=-1.60, pult_da=True):
    boden(-4, 6, -8, y_hint + .01); wand((x_f - .3, y_hint), (5, y_hint), 0, 5.2); wand((x_f, -8), (x_f, y_hint), 0, 5.2); obj("Decke", [quad([(-4, -8, 5.1), (-4, y_hint, 5.1), (6, y_hint, 5.1), (6, -8, 5.1)])], "putz")
    for y0 in (-3.9, -1.55, .62): fenster(x_f + .07, y0, y0 + 1.75, 1.18, 4.55)
    obj("Sockel", [box((x_f, y_hint - .03, 0), (5, y_hint, 1.12), .008), box((x_f, y_hint - .05, 1.10), (5, y_hint, 1.16), .01)] + [box((x, y_hint - .045, .12), (x + .05, y_hint, 1.1)) for x in np.arange(x_f + .05, 5, .62)] + [box((x_f, -8, 0), (x_f + .03, y_hint, 1.0), .008)], "holz")


def bild_ruhig(arm, ob):
    """Referenz 3."""
    posen.ruhig(arm); posen.gesicht(ob, "laecheln"); klassenzimmer(); wandtafel(-1.30, 2.35, 2.86, 1.36); uhr(1.22, 2.87, 3.46); lautsprecher(1.86, 2.87, 3.46)
    roehrenlampe((.42, .62, 3.78), 9, 2.2, 48)
    for p, g in (((-1.28, -1.95, 0), 4), ((-1.22, -.70, 0), -3), ((-1.20, .55, 0), 3), ((-1.18, 1.75, 0), -2), ((.85, 1.95, 0), 4), ((1.75, 1.90, 0), -4)): schulbank(p, g)
    M4 = pult((1.24, -.62, 0), -20); T = lambda x, y, z=.98: (M4 @ np.r_[x, y, z, 1])[:3]; lampe(T(-.30, .10), 22, 0, 0, 1.12); buecher(T(-.02, .02), -10, 2, 4); stiftebecher(T(-.52, .16))
    r = np.random.default_rng(1); n = 2600; s = r.choice([-1, 1], n); staub(np.c_[np.where(s < 0, -.20, .24) + r.normal(0, .09, n), np.where(s < 0, -.20, -.10) + r.normal(0, .11, n), np.full(n, .001)], r.exponential(.0006, n) + .0003, seed=3)
    schwebstaub((-1.5, -2.5, .2), (1.6, 1.5, 3.7), 1300); dunst((-1.55, -5, .0), (3.5, 2.85, 5.0), .0065, (.8, .9, 1.))
    flaeche((-.35, -3.7, 3.8), (0, -.2, 2.2), .8, 125, (1, .80, .58)); flaeche((1.9, 1.7, 3.6), (0, 0, 2.6), .6, 90, (.60, .78, 1)); flaeche((1.3, -2.4, 1.3), (.1, -.1, 1.7), .5, 30, (1, .62, .30)); flaeche((-1.45, .9, 2.6), (0, 0, 2.0), .9, 60, (.40, .68, 1))
    kamera((.62, -4.30, 1.30), (.115, 0, 1.80), 36.5, 0, 2.8, (0, -.4, 2.6)); studio.welt((.1, .2, .3), .02); return dict(bel=.35)


def bild_fehler(arm, ob):
    """Referenz 1."""
    h = posen.fehler(arm); posen.gesicht(ob, "runde_augen"); klassenzimmer(); wandtafel(-1.30, 2.35, 2.86, 1.36)
    sp = h.p["Zeige3.R"] @ np.linalg.inv(h.ruhe["Zeige3.R"]) @ np.r_[posen.M.GEL[-1, "Zeige"][3], 1]; sp = sp[:3]; print("Spitze", sp)
    R = posen.RZ(180 + 14) @ posen.RY(0); xl = V(-.5 * 0 + .30, -.045, .040); O = sp - R @ xl; zt = O[2]; M4 = m4(R, O); heft(M4); pult((.15, -1.42, 0), 0, False, zt - .004)
    schulbank((1.0, 1.7, 0), 4); schulbank((-1.0, 1.2, 0), 0); schulbank((1.2, .6, 0), 4)
    lampe((.70, -1.16, zt - .004), 34, 14, 0, 1.75)
    r = np.random.default_rng(5); n = 2600; a = r.uniform(0, 6.3, n); el = r.beta(1.6, 1.4, n) * np.pi / 2; d = r.exponential(.055, n) + .004; p = sp + np.c_[d * np.cos(a) * np.cos(el) + .02 * (d / .06), d * np.sin(a) * np.cos(el), np.abs(d * np.sin(el)) * 1.5]; staub(p, (r.exponential(.0009, n) + .0005) * np.exp(-d * 2.5) + .0002, seed=6)
    k = 42; d = r.uniform(.02, .12, k); a = r.uniform(0, 6.3, k); staub(sp + np.c_[d * np.cos(a), d * np.sin(a), r.uniform(.0, .12, k)], r.uniform(.0025, .0062, k), seed=7)
    n = 3000; d = r.exponential(.035, n); a = r.uniform(0, 6.3, n); q = np.c_[d * np.cos(a), d * np.sin(a)]; lo = (q @ posen.RZ(-194)[:2, :2].T) + xl[:2]; staub(np.c_[sp[:2] + q, O[2] + .0015 + .050 * np.sin(np.pi * np.clip(np.abs(lo[:, 0]) / .40, 0, 1) ** .55) ** .8 * (1 - .35 * np.abs(lo[:, 0]) / .40) + .006], r.exponential(.0008, n) + .0004, seed=8)
    schwebstaub((-1.2, -2.2, 1.0), (1.2, .5, 3.4), 900); dunst((-1.55, -5, .0), (3.5, 2.85, 5.0), .0065, (.8, .9, 1.))
    flaeche((-1.0, -3.3, 2.9), (-.1, -.7, 2.0), .6, 42, (1, .78, .54)); flaeche((-1.35, .7, 3.3), (0, -.3, 2.3), .6, 90, (.42, .68, 1)); flaeche((1.7, .6, 3.0), (.2, -.4, 2.2), .5, 60, (1, .62, .32)); flaeche((.75, -1.9, 1.75), (.0, -.8, 2.1), .3, 12, (1, .64, .30))
    kamera((-.05, -2.95, 1.78), (.02, -.70, 1.855), 30.5, 0, 4., (0, -1.0, 2.2)); studio.welt((.1, .2, .3), .02); return dict(bel=.3)


def spinde(x, y0, y1, h=1.92):
    b = .40; t, l = [], []
    for y in np.arange(y0, y1 - b + .01, b):
        t += [box((x - .45, y + .004, .10), (x - .012, y + b - .004, h), .006, .9), box((x - .02, y + .016, .13), (x, y + b - .016, h - .03), .008, .9)]
        for z0 in (h - .30, .30): l += [box((x - .004, y + .10, z0 + k * .035), (x + .009, y + b - .10, z0 + .014 + k * .035), .004) for k in range(5)]
        l.append(box((x, y + .045, 1.02), (x + .022, y + .070, 1.16), .006))
    t.append(box((x - .45, y0, 0), (x - .03, y1, .10))); obj("Spinde", t, "spind"); obj("Spindteile", l, "eisen")


def bild_jagd(arm, ob):
    """Referenz 2."""
    h = posen.jagd(arm); posen.gesicht(ob, "jagd", True); yw = .46; x0, x1, zt = -.92, 1.02, 2.50
    boden(-5, 7, -7, 6.2); obj("Decke", [quad([(-5, -7, 4.9), (-5, 6.2, 4.9), (7, 6.2, 4.9), (7, -7, 4.9)])], "putz")
    wand((-5, yw), (x0, yw), 0, 4.9); wand((x1, yw), (6, yw), 0, 4.9); wand((x0, yw), (x1, yw), zt, 4.9); wand((-5, 6.1), (7, 6.1), 0, 4.9); xf = -1.95; wand((xf, -7), (xf, yw), 0, 4.9); wand((-4, yw + .2), (-4, 6.1), 0, 4.9)
    bal = [box((x0 - .15, yw - .07, 0), (x0, yw + .24, zt + .02), .01, n=(3, 3, 60), wob=.002), box((x1, yw - .07, 0), (x1 + .15, yw + .24, zt + .02), .01, n=(3, 3, 60), wob=.002), box((x0 - .24, yw - .11, zt), (x1 + .24, yw + .26, zt + .24), .012, n=(60, 3, 6), wob=.003), box((x0 - .28, yw - .16, zt + .24), (x1 + .28, yw + .26, zt + .30), .012)]; obj("Tuerrahmen", bal, "holz")
    # Tuerblatt, zur Kamera aufgerissen
    w, hh = x1 - x0, zt; M4 = m4(posen.RZ(-76), (x1 + .03, yw - .09, 0)); t = [box((0, -.03, 0), (.16, .03, hh), .008), box((w - .16, -.03, 0), (w, .03, hh), .008), box((0, -.03, 0), (w, .03, .28), .008), box((0, -.03, 1.02), (w, .03, 1.24), .008), box((0, -.03, hh - .18), (w, .03, hh), .008), box((.15, -.012, .25), (w - .15, .012, 1.05), .004), box((w / 2 - .05, -.028, .25), (w / 2 + .05, .028, 1.05), .006)]; obj("Tuer", t, "holz", M4)
    obj("Drahtglas", [quad([(.16, 0, 1.24), (w - .16, 0, 1.24), (w - .16, 0, hh - .18), (.16, 0, hh - .18)])], "drahtglas", M4); g = []
    for q in np.arange(-1.3, 2.6, .075):
        for sg in (1, -1):
            a, b = [], []
            pts = np.array([(.16 + s, q + sg * s + 1.24) for s in np.linspace(0, w - .32, 60)]); pts = pts[(pts[:, 1] > 1.24) & (pts[:, 1] < hh - .18)]
            if len(pts) > 2: g.append(draht(np.c_[pts[[0, -1], 0], [-.006, -.006], pts[[0, -1], 1]], .0018, (0, -1, 0), 5))
    obj("Draht", g, "eisen", M4); R = np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1); P, UV = drehkoerper([(1e-4, .075), (.022, .070), (.034, .052), (.030, .036), (.013, .026), (.012, 0)], 32); v, f, u = gitter(P, UV, True, aussen=V(0, 0, .03)); gr = []
    for sg in (-1, 1): RR = np.stack([V(1, 0, 0), V(0, 0, sg * -1.), V(0, sg, 0)], 1); gr += [(v @ RR.T + V(w - .08, sg * .03, 1.12), f, u), box((w - .115, sg * .035 - .006, .98), (w - .045, sg * .035 + .006, 1.27), .004)]
    obj("Tuergriff", gr, "messing", M4)
    spinde(xf + .47, -4.8, yw - .25)
    for y in (-4.6, -2.55, -.9 + .05): fenster(xf + .07, y, y + (1.55 if y < -1 else 1.15), 2.15, 4.6, 3, 4, 85)
    # Rote Warnlampe
    lx, ly, lz = 1.20, yw - .16, 2.98; P, UV = drehkoerper([(1e-4, .12), (.035, .112), (.052, .085), (.055, .04), (.055, -.06)], 32); v, f, u = gitter(P, UV, True, aussen=V(0, 0, 0)); obj("Warnlampe", [(v + V(lx, ly, lz), f, u)], "rotlicht"); obj("Warnlampenkorb", [ring(.070, .006, m4(np.eye(3), (lx, ly, lz + q)), 32, 8) for q in (-.06, .01, .08)] + [draht(spline([(lx + .07 * np.cos(a), ly + .07 * np.sin(a), lz - .07), (lx + .07 * np.cos(a), ly + .07 * np.sin(a), lz + .08), (lx, ly, lz + .14)], 14), .005, (1, .2, 0)) for a in np.arange(0, 6.2, np.pi / 3)] + [box((lx - .075, ly - .075, lz - .12), (lx + .075, ly + .16, lz - .06), .012)], "eisen")
    l = bpy.data.lights.new("Rot", "POINT"); l.energy = 65; l.color = (1, .03, .015); l.shadow_soft_size = .07; o = bpy.data.objects.new("Rot", l); o.location = (lx, ly - .14, lz); bpy.context.scene.collection.objects.link(o)
    # Klassenzimmer dahinter
    wandtafel(-1.9, 3.1, 6.05, 1.0); [schulbank((x, y, 0), r_) for x, y, r_ in ((-.55, 3.9, 8), (.55, 3.2, -6), (1.5, 3.9, 4), (1.25, 2.3, 20), (-1.2, 2.8, -12), (.45, 4.9, 0), (2.3, 3.0, 8))]; roehrenlampe((.9, 3.6, 3.1), -6, 2.0, 60, (1, .78, .48))
    rng = np.random.default_rng(3)
    for p, s, a in (((-.98, -2.15, .42), 1, (60, 20, 40)), ((-.60, -2.45, .20), 1, (78, -12, 200)), ((-.55, -1.15, .62), .9, (60, 30, 110)), ((.62, -1.25, .80), .9, (50, -24, 20)), ((.66, -.55, 1.72), .8, (35, 50, 70)), ((.28, .9, 1.45), .9, (60, 10, 10)), ((-.86, -.4, .9), .8, (50, 40, 160)), ((-1.0, -1.2, 1.95), .8, (20, 60, 30)), ((.9, -2.0, .03), 1, (2, 3, 60)), ((-.3, -3.2, .02), 1, (1, 2, 20))):
        u, w_ = np.meshgrid(np.linspace(-1, 1, 24), np.linspace(-1, 1, 32)); k = rng.uniform(.6, 1.6); P = np.stack([u * .105, w_ * .148, .035 * np.sin(u * 1.5 * k + w_ * 1.1) + .025 * w_ ** 2 * np.sign(k - 1)], -1) * s * (1 if p[2] > .1 else 1); P[..., 2] *= 1 if p[2] > .1 else .2; R_ = posen.RZ(a[2]) @ posen.RY(a[1]) @ posen.RX(a[0]); obj("Blatt", [gitter(P, np.stack([u / 2 + .5, w_ / 2 + .5], -1))], "blatt", m4(R_, p))
    # Kreidewirbel um die Klaue, Staub am Schuh und am Ohr
    hp = h.p["Hand.R"][:3, 3] + V(0, -.10, -.22); pk, rr = [], []
    for k in range(13):
        n = 620; q = np.linspace(0, 1, n); a = rng.uniform(0, 6.3) + q * rng.uniform(1.4, 3.4); rad = rng.uniform(.20, .42) * (1 + .5 * q); ne = rng.uniform(-.5, .5); c = np.c_[rad * np.cos(a), rad * np.sin(a) * .8, rad * np.sin(a) * ne + rng.uniform(-.25, .25)]; pk.append(hp + c + rng.normal(0, 1, (n, 3)) * (.003 + .020 * q)[:, None]); rr.append((rng.exponential(.0009, n) + .0004) * (1.2 - q))
    n = 3200; sh = V(-.13, -1.16, .02); a = rng.uniform(0, 6.3, n); d = rng.exponential(.12, n); el = rng.beta(1.2, 2.2, n) * 1.45; pk.append(sh + np.c_[d * np.cos(a) * np.cos(el) - .06, d * np.sin(a) * np.cos(el) + .05, np.abs(d * np.sin(el)) * 1.3]); rr.append(rng.exponential(.0012, n) + .0005)
    H = h.p["Kopf"] @ np.linalg.inv(h.ruhe["Kopf"]); ohr = (H @ np.r_[posen.M.kopfwelt(V(.21, .30, .02)), 1])[:3]; n = 2200; q = rng.random(n) ** .7; f = np.floor(rng.random(n) * 7); w = .35 + f * .16; pk.append(ohr + np.c_[q * .42 * np.cos(w), q * .18 + 0 * q, q * .42 * np.sin(w) + .12 * q * q] + rng.normal(0, 1, (n, 3)) * (.003 + .022 * q)[:, None]); rr.append((rng.exponential(.0011, n) + .0005) * (1.25 - q))
    staub(np.concatenate(pk), np.concatenate(rr), seed=4); schwebstaub((-1.5, -3, .1), (1.5, .4, 3.2), 900); dunst((-1.9, -6.5, .0), (6, 6.0, 4.8), .0075, (.8, .9, 1.))
    flaeche((-1.35, -2.0, 2.7), (-.1, -.7, 1.7), .8, 120, (.34, .74, 1)); flaeche((-.25, -3.3, 1.9), (-.05, -.7, 1.8), .5, 48, (1, .80, .60)); flaeche((1.25, -.25, 2.9), (0, -.4, 1.9), .5, 95, (1, .05, .03)); flaeche((-.1, 1.9, 2.3), (0, -.2, 1.9), .8, 30, (.5, .75, 1))
    kamera((.10, -2.62, .36), (-.14, -.50, 1.34), 21.5, 6, 5.6, (0, -1.0, 2.0)); studio.welt((.1, .2, .3), .02); return dict(bel=.4)


if __name__ == "__main__":
    bl, TEX, aus, was = sys.argv[1:5]; spp = int(sys.argv[5]) if len(sys.argv) > 5 else 24; b = int(sys.argv[6]) if len(sys.argv) > 6 else 512
    arm, ob = studio.laden(bl); k = globals()["bild_" + was](arm, ob); render(aus, b, b * 3 // 2, spp, k["bel"])
