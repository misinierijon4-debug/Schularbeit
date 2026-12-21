"""apply.py - uebertraegt einen Shot (Matrizenspuren) auf die Blender-Szene: pro Bild direkt (Vorschau) oder gebacken (Endbild)."""
import math
import bpy
import numpy as np
from . import bl, robot, world, mats, look, fx
from .kit import *
from .layout import *
from .scene import Scene


class Applier:
    def __init__(self, clay=False, **kw):
        self.S = Scene(**kw); self.clay = clay
        if clay:                                             # helles Arbeitslicht fuer Bewegungskontrolle
            S = self.S; S.sun.data.energy = 0; S.fill.data.energy = 9000; S.neck.data.energy = 60000; S.key = bl.light("clay", "SUN", 2.2, (1, .97, .92), bl.look((6, 14, 12), (0, 0, 0)), .2); S.key.data.use_shadow = False

    def load(self, sh, bake=False, f0=0):
        """Legt fehlende Objekte (Kettenglieder) an und merkt sich alle Spuren."""
        S = self.S; self.sh = sh; self.obs = []
        for k, Ms in sh.tr.items():
            if k not in S.o: S.o[k] = bl.obj(k, S.me["link"], np.asarray(Ms[0]))
            self.obs.append((S.o[k], np.asarray(Ms)))
        if sh.robot is not None:
            W = [robot.solve(p) for p in sh.robot]
            for k in S.rob: self.obs.append((S.rob[k], np.array([w[k] for w in W])))
        if sh.sibs is not None:
            for i, P in enumerate(sh.sibs):
                W = [robot.solve(p) for p in P]
                for k in S.sib[i]: self.obs.append((S.sib[i][k], np.array([w[k] for w in W])))
        if sh.orb is not None:
            O = np.array([T(*p) @ q for p, q in zip(sh.orb, sh.orbr)]); Q = np.array([T(*p) @ q for p, q in zip(sh.orb, sh.spin)])
            for k in ("orb", "orbband", "orbcore"): self.obs.append((S.o[k], O))
            self.obs += [(S.o["plasma"], Q), (S.lo, O)]
        self.obs.append((S.cam, np.asarray(sh.cam)))
        self.fx = fx.FX(sh, getattr(sh, "info", None)); S.o["fxc"] = bl.obj("fxc", self.fx.mesh_c().to_mesh("fxc", S.L)); S.o["fxs"] = bl.obj("fxs", self.fx.mesh_s().to_mesh("fxs", S.L, 180)); S.o["fxs"].visible_shadow = False

    def bake(self):
        """Schreibt alle Spuren als F-Kurven (Bild i -> Blender-Frame i+1), damit Cycles echte Bewegungsunschaerfe rechnet."""
        for o, Ms in self.obs: bl.bake(o, Ms, 0)
        bl.bake_prop(self.S.cam.data, "lens", self.sh.lens, 0); self.baked = True

    baked = False

    def set(self, i):
        """Bild i des Shots (Index 0..n-1; Spuren haben 1 Randbild)."""
        if self.baked: self.S.s.frame_set(i + 1)
        else:
            for o, Ms in self.obs: bl.set_m(o, Ms[i + 1])
        self.scalars(i)

    def scalars(self, i):
        sh, S = self.sh, self.S; j = i + 1; c = S.cam.data
        if not self.baked: c.lens = float(sh.lens[j])
        if sh.focus is not None: c.dof.use_dof = not self.clay; c.dof.focus_distance = float(sh.focus[j]); c.dof.aperture_fstop = float(sh.fstop[j]) * .04
        for k, v in sh.g.items(): mats.set_global(k, float(v[j]))
        mats.set_global("time", (sh.f0 + i) / FPS); mats.set_global("orb", float(np.clip(sh.orbl[j], 0, 1.5)))
        if sh.orb is not None: S.set_energy(sh.f0 + i, float(np.clip(.75 + .25 * sh.orbl[j], .6, 1.35)))
        for k, V in (("fxc", self.fx.chips(float(sh.t[j]))), ("fxs", self.fx.sparks(float(sh.t[j])))): me = S.o[k].data; me.vertices.foreach_set("co", V.astype(np.float32).ravel()); me.update()
        if not self.clay: look.apply(S, sh, j)
