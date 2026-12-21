"""scene.py - baut die komplette Blender-Szene auf und stellt Zugriff auf alle beweglichen Objekte bereit."""
import math, time
import bpy
import numpy as np
from . import bl, mats, robot, world, orb, look
from .kit import *
from .layout import *


class Scene:
    def __init__(self, sibs=True):
        t0 = time.time(); self.s = bl.reset(); self.L = L = mats.library(); self.o = {}
        OUT, self.inst = world.build_all(); self.me = {k: m.to_mesh(k, L) for k, (m, _) in OUT.items()}; self.rest = {k: M for k, (_, M) in OUT.items()}
        for k, M in self.rest.items():
            if M is None or k in ("plate", "link"): continue
            self.o[k] = bl.obj(k, self.me[k], M)
        for i, (k, M, M0, w, a, R_) in enumerate(self.inst): self.o[f"bg{i}"] = bl.obj(f"bg{i}", self.me[k], M)
        for i in range(world.IRIS_N): self.o[f"iris{i}"] = bl.obj(f"iris{i}", self.me["irisblade"])
        for i in range(4): self.o[f"claw{i}"] = bl.obj(f"claw{i}", self.me["claw"])
        for i in range(NP): self.o[f"plate{i}"] = bl.obj(f"plate{i}", self.me["plate"], T((GAP[0] + (i + .5) * (GAP[1] - GAP[0]) / NP), 0, FLOOR - .05))
        self.iris(0.0); self.claws(1.0)
        # Roboter
        P = robot.build(); self.rm = {k: m.to_mesh("r_" + k, L) for k, m in P.items()}; self.rob = {k: bl.obj("ohm_" + k, self.rm[robot.mesh_of(k)], M) for k, M in robot.solve({}).items()}
        self.sib = []
        if sibs:
            Q = robot.build(mats={"EYE": "eye_sib", "CORE": "eye_sib", "A": "enamel_s", "B": "enamel_s2", "C": "verdigris"}); 
            sm = {k: m.to_mesh("s_" + k, L) for k, m in Q.items()}
            for i, q in enumerate(world.SIBS): self.sib.append({k: bl.obj(f"sib{i}_{k}", sm[robot.mesh_of(k)], M) for k, M in robot.solve(world.sib_pose(q)).items() if not k.startswith(("petal", "pistil", "stem", "mossclump"))})
            g = Mesh()                                        # Moos auf den Schlafenden
            for i, q in enumerate(world.SIBS):
                W = robot.solve(world.sib_pose(q)); h = W["head"][:3, 3]; t = W["torso"][:3, 3]
                world.mossbed(g, q["x"], q["y"], FLOOR, .34, .26, 1500, (.02, .06), seed=300 + i, bump=.05)
            self.o["sibmoss"] = bl.obj("sibmoss", g.to_mesh("sibmoss", L))
        # Kugel
        a, b, c = orb.shell(); self.o["orb"] = bl.obj("orb", a.to_mesh("orb", L, 180)); self.o["orbband"] = bl.obj("orbband", b.to_mesh("orbband", L)); self.o["orbcore"] = bl.obj("orbcore", c.to_mesh("orbcore", L, 180))
        self.en = orb.Energy(720); self.o["plasma"] = bl.obj("plasma", self.en.mesh().to_mesh("plasma", L, 180))
        for k in ("orb", "orbband", "orbcore", "plasma"): self.o[k].visible_shadow = False
        self.lights()
        self.cam = bl.camera(); self.s.camera = self.cam
        print("Szene", round(time.time() - t0, 1), "s", sum(len(m.polygons) for m in bpy.data.meshes), "Polygone")

    # ------------------------------------------------------------ Mechanik-Stellungen
    def iris_mats(self, a, jam=1.0):
        """a=0 geschlossen (zwei Lamellen klemmen -> Lichtspalte), a=1 offen."""
        base = T(0, world.IRIS_Y, 0) @ R("x", math.pi / 2); out = []
        jams = {1: .050, 2: .012, 6: .034, 9: .020}
        for i in range(world.IRIS_N):
            al = .012 + jams.get(i, 0) * (1 - a) * jam + (world.IRIS_OPEN - .012) * a
            out.append(base @ R("z", i * TAU / world.IRIS_N + .13) @ T(world.IRIS_RP) @ R("z", -al))
        return out

    def iris(self, a):
        for i, M in enumerate(self.iris_mats(a)): bl.set_m(self.o[f"iris{i}"], M)

    @staticmethod
    def claw_mats(op, rot=0.0):
        return [R("z", i * TAU / 4 + TAU / 8 + rot) @ T(.10, 0, -.20) @ R("y", .62 * op) for i in range(4)]

    def claws(self, op):
        for i, M in enumerate(self.claw_mats(op)): bl.set_m(self.o[f"claw{i}"], M)

    def orb_at(self, p, Rm=None, spin=None):
        M = T(*p) @ (np.eye(4) if Rm is None else Rm)
        for k in ("orb", "orbband", "orbcore"): bl.set_m(self.o[k], M)
        bl.set_m(self.o["plasma"], T(*p) @ (np.eye(4) if spin is None else spin)); bl.set_m(self.lo, M)

    # ------------------------------------------------------------ Licht
    def lights(self):
        s = self.s
        self.lo = bl.light("orblight", "POINT", 55, (1.0, .56, .22), size=.055); l = self.lo.data; l.use_nodes = True; nt = l.node_tree; n = nt.nodes; n.clear()
        # Lichtmuster: Dichteunterschiede der Energie werfen wandernde Flecken auf die Umgebung ("Kaustik-Gobo")
        out = n.new("ShaderNodeOutputLight"); em = n.new("ShaderNodeEmission"); g = n.new("ShaderNodeTexCoord"); no = n.new("ShaderNodeTexNoise"); no.noise_dimensions = "4D"; no.inputs["Scale"].default_value = 3.2; no.inputs["Detail"].default_value = 1.5; no.inputs["Distortion"].default_value = 1.1
        mr = n.new("ShaderNodeMapRange"); mr.interpolation_type = "SMOOTHSTEP"; mr.inputs["From Min"].default_value = .36; mr.inputs["From Max"].default_value = .66; mr.inputs["To Min"].default_value = .42; mr.inputs["To Max"].default_value = 1.9
        nt.links.new(g.outputs["Normal"], no.inputs["Vector"]); nt.links.new(no.outputs[0], mr.inputs["Value"]); nt.links.new(mr.outputs[0], em.inputs["Strength"]); nt.links.new(em.outputs[0], out.inputs["Surface"]); self.gobo = no.inputs["W"]
        self.sun = bl.light("sun", "SUN", 9.0, (.62, .82, 1.0), bl.look(look.SUN_DIR * 60, (0, 0, 0)), .010); self.volmode = False
        self.heart = bl.light("heart", "POINT", 0, (1.0, .58, .24), T(0, 0, 0), .16)
        self.neck = bl.light("neck", "SPOT", 26000, (.50, .78, 1.0), bl.look((-7, -4, 27), (-9, -2.5, -8)), 1.6, spot_size=.95, spot_blend=.8)
        self.neck2 = bl.light("neck2", "SPOT", 9000, (.42, .74, .92), bl.look((9, 6, 26), (3, -3, -10)), 2.0, spot_size=1.1, spot_blend=.9)
        self.fill = bl.light("fill", "AREA", 1500, (.26, .52, .62), bl.look((-10, 13, 11), (-10, -8, -2)), 16.0); self.deep = bl.light("deep", "AREA", 1300, (.10, .42, .46), bl.look((-6, -8, -27), (-6, -6, 0)), 18.0)
        for o in (self.fill, self.deep): o.visible_glossy = False; o.visible_camera = False
        for o in (self.lo, self.heart, self.neck, self.neck2): o.visible_camera = False; o.visible_transmission = False; o.visible_glossy = o is not self.lo and o is not self.heart
        g = Mesh(); g.add(np.array([(-70, 0, -50), (70, 0, -50), (70, 0, 60), (-70, 0, 60)], float), [(0, 1, 2, 3)], "skyglow", np.zeros(1), T(0, -46, 0)); self.o["skyglow"] = bl.obj("skyglow", g.to_mesh("skyglow", self.L)); self.o["skyglow"].visible_shadow = False
        w = bpy.data.worlds.new("w"); s.world = w; w.node_tree.nodes["Background"].inputs[0].default_value = (.25, .42, .55, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .6

    def set_energy(self, f, boost=1.0):
        me = self.o["plasma"].data; me.vertices.foreach_set("co", self.en.verts(f, boost).astype(np.float32).ravel()); me.update(); self.gobo.default_value = f * .035

    def rob_pose(self, pose):
        for k, M in robot.solve(pose).items(): bl.set_m(self.rob[k], M)
