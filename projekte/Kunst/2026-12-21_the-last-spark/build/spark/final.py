"""final.py - Rendert Einzelbilder: Beauty-EXR (Combined + Tiefe) und Volumenpass, danach Compositing."""
import os, sys, time, json
import numpy as np
import cv2
from . import bl, shots, apply, post, look, sky, world, fx
from .kit import *
from .layout import SCALE
from .anim import sstep

EXT = ("s5", "s6")                       # Einstellungen mit Aussenwelt
def mist(name): return 9000.0 if name in EXT else 90.0
def rays(name, i, base=8):
    """Strahlen je Pixel: In s6 rechnet jedes Aussenbild viel schneller als ein Innenbild, dort lohnen sich bis zu 64 fuer Blatt- und Kantensilhouetten."""
    return base if name != "s6" or i < 82 else int(np.interp(i, (82, 100, 112, 126, 140), (20, 24, 36, 48, 64)))


def chest():
    """Innenform des Brustkorbs als Nebelbehaelter."""
    g = Mesh(); zz = np.linspace(-.975, .945, 36) * .178 * SCALE; lathe(g, [(0, zz[0])] + [(float(world.prof_r(z, .975)), z) for z in zz] + [(0, zz[-1])], "shellin", None, 72, sy=.9, edge=False); return g


class Renderer:
    def __init__(self, name, mode, res=(1920, 1080), spp=16, vres=(640, 360), vspp=16):
        self.sh = getattr(shots, name)(); self.A = apply.Applier(); self.S = self.A.S; self.mode = mode; s = self.S.s; self.name = name; self.T = None
        if name in EXT: from . import titan; self.T = titan.Titan(self.S)
        self.A.load(self.sh); self.A.bake(); bl.render_setup(s, *res, spp); bl.exr_output(s, (0, mist(name))); s.render.film_transparent = name in EXT; s.render.image_settings.color_mode = "RGBA"
        if name == "s5":                                         # Gegenlicht: das Herzlicht laesst OHM aus, er steht als Silhouette vor dem Morgen (die Kugel beleuchtet ihn weiter)
            import bpy; c = bpy.data.collections.new("ohne_ohm"); [c.objects.link(o) for o in self.S.rob.values()]; self.S.heart.light_linking.receiver_collection = c
            for q in c.collection_objects: q.light_linking.link_state = "EXCLUDE"
        if mode == "vol": self.S.volmode = True; cm = chest().to_mesh("chest", self.S.L) if self.T else None; _, self.S.fogn = bl.volume_mode(s, spp=vspp, res=vres, mesh=cm)

    def set(self, i):
        self.A.set(i)
        if self.T: j = i + 1; self.T.set(float(self.sh.awake[j]), float(self.sh.g["front"][j]), float(self.sh.t[j]) if self.name == "s6" else -9.0)

    def render(self, i, path): self.set(i); self.S.s.cycles.seed = i; bl.render_exr(self.S.s, path)


_far = None
def far_mats():
    """Lage der fernen Titanen (fuer Wolkenschatten), identisch zu titan.py."""
    global _far
    if _far is None: from . import titan; _far = titan.far_frames()
    return _far


def overlay(img, k):
    """Titel und Abspann: blendet von links nach rechts ein."""
    if k <= 0: return img
    h, w = img.shape[:2]; t = cv2.imread(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "titel.png"), -1).astype(np.float32) / 255
    if w != t.shape[1]: t = cv2.resize(t, (w, h), interpolation=cv2.INTER_AREA)
    x = np.linspace(0, 1, w, dtype=np.float32)[None]; a = t[..., 3] * np.clip(k * 1.6 - x * 1.2, 0, 1); a = a[..., None]; return img * (1 - a) + t[..., 2::-1] * a


def comp(sh, i, fb, fv, half=2):
    mz = mist(sh.name); b, d, al = post.read(fb, True); v, dv, alv = post.read(fv, True); d, dv = d * mz, dv * mz; d = post.clean_depth(d, b, mz) if sh.name not in EXT else d; st = look.state(sh, i + 1); s = st["fog"]; M = np.asarray(sh.cam[i + 1])
    if sh.name not in EXT: img = b * np.exp(-s * d)[..., None] + post.upsample(v, dv, d)
    else:
        h, w = d.shape; lens = float(sh.lens[i + 1]); ds = post.edge_depth(d, al, mz); al = post.clean(al, b) if rays(sh.name, i) < 20 else al; ds = np.where(al > .02, ds, mz).astype(np.float32); ds = post.clean_depth(ds, b, mz)
        import cv2; am = cv2.erode(al, np.ones((9, 9))); lo = lambda x: x[half // 2::half, half // 2::half]; fr = float(sh.g["front"][i + 1])      # Tiefe je Pixel in Flaechen- und Himmelsanteil zerlegen: saubere Silhouetten
        o = sky.render(lo(ds), lo(am), M, lens, (sh.f0 + i) / 24.0, fr, far_mats() if sh.name == "s6" else (), seed=0); To = post.up_depth(o[..., :4], lo(ds), ds); E8 = cv2.resize(o[..., 4:], (w, h), interpolation=cv2.INTER_LINEAR); a = al[..., None]; To, E = To[..., 3:], To[..., :3] * a + E8 * (1 - a)
        ch, chv = post.chord(ds, M, lens), post.chord(np.where(alv > .02, np.clip((dv - (1 - alv) * mz) / np.maximum(alv, 1e-3), 0, mz), mz), M, lens); Ti = np.exp(-s * ch)[..., None]; vi = post.upsample(v, chv, ch); L = vi @ np.array([.2126, .7152, .0722], np.float32); vi = vi * (1 - st["shaft"] * np.maximum(L - .04, 0) / np.maximum(L, 1e-6))[..., None]; ins = np.linalg.norm(M[:3, 3] / (33, 30, 30)) < 1
        if st["flare"] > 0: vi = vi + post.airlight(ds, (M, 18.0 / lens), (0, 0, 0), np.array((1.0, .50, .16)) * st["flare"], .01) * ((ch > 0) if ins else sstep(ch, 2.5, 7.0))[..., None]        # Aussenhaut, die knapp im Nebelkoerper liegt, bekommt kein Innenlicht
        img = (b * To + E) * Ti + vi if ins else (b * Ti + vi) * To + E
    if not hasattr(sh, "fx"): sh.fx = fx.FX(sh, getattr(sh, "info", None))
    pf = sh.fx.puffs(float(sh.t[i + 1]))
    if pf: q = float(st["heart"]) * .25 + float(st["orb"]) * float(sh.orbl[i + 1]); amb = np.asarray(st["neckc"]) * .050 + np.asarray(st["fillc"]) * .03; img = fx.splat(img, d if sh.name not in EXT else ds, pf, M, float(sh.lens[i + 1]), (np.asarray(sh.orb[i + 1]), np.array((1., .56, .22)) * q), amb, sky.noise(), (float(sh.focus[i + 1]) if sh.focus is not None else 1e9, float(sh.fstop[i + 1])))
    out = post.finish(img, sh.f0 + i, st["exp"], st["tint"], amber=st["amber"]); return overlay(out, float(sh.title[i + 1])) if hasattr(sh, "title") else out
