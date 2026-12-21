"""apply.py - uebertraegt einen Shot (Matrizenspuren) auf die Blender-Szene: pro Bild direkt (Vorschau) oder gebacken (Endbild)."""
import math
import bpy
import numpy as np
from . import bl, robot, world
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

    def set(self, i):
        """Bild i des Shots (Index 0..n-1; Spuren haben 1 Randbild)."""
        sh, S = self.sh, self.S; j = i + 1
        for o, Ms in self.obs: bl.set_m(o, Ms[j])
        self.scalars(i)

    def scalars(self, i):
        sh, S = self.sh, self.S; j = i + 1; c = S.cam.data; c.lens = float(sh.lens[j])
        if sh.focus is not None: c.dof.use_dof = not self.clay; c.dof.focus_distance = float(sh.focus[j]); c.dof.aperture_fstop = float(sh.fstop[j]) * .04
        if sh.orb is not None: S.set_energy(sh.f0 + i)
