"""post.py - eigenes Compositing: Beauty * Transmission + Volumenlicht, Kugel-Airlight (geschlossene Loesung),
Bloom, Farbmanagement (AgX ueber OCIO), Korn. Arbeitet auf EXR-Paaren b####.exr (1080p) und v####.exr (270p)."""
import math, os, sys
import numpy as np
import cv2
import OpenEXR

_proc = {}


def agx(img, look="AgX - Medium High Contrast", exposure=0.0):
    import PyOpenColorIO as O
    if look not in _proc:
        import glob, importlib.util
        root = os.path.dirname(importlib.util.find_spec("bpy").origin)
        cfg = O.Config.CreateFromFile(glob.glob(root + "/*/datafiles/colormanagement/config.ocio")[0])
        g = O.GroupTransform(); g.appendTransform(O.LookTransform(src="scene_linear", dst="scene_linear", looks=look)) if False else None
        t = O.DisplayViewTransform(src="scene_linear", display="sRGB", view="AgX")
        lvp = O.LegacyViewingPipeline(); lvp.setDisplayViewTransform(t); lvp.setLooksOverrideEnabled(True); lvp.setLooksOverride(look)
        _proc[look] = lvp.getProcessor(cfg).getDefaultCPUProcessor()
    a = np.ascontiguousarray((img * 2 ** exposure).astype(np.float32)); _proc[look].applyRGB(a); return np.clip(a, 0, 1)


def read(path):
    """-> (rgb, mist|None)"""
    f = OpenEXR.File(path, separate_channels=True); out = {}
    for part in f.parts:
        for n, c in part.channels.items(): out[n] = c.pixels
    pick = lambda suf: next((v for k, v in out.items() if k.endswith(suf)), None)
    R_, G_, B_ = (pick("Combined." + c) for c in "RGB")
    if R_ is None: R_, G_, B_ = (pick(c) for c in "RGB")
    m = next((v for k, v in out.items() if "Mist" in k), None)
    return np.nan_to_num(np.stack([R_, G_, B_], -1).astype(np.float32), posinf=1e3), (None if m is None else m.astype(np.float32))


def upsample(vol, d_lo, d_hi, it=1):
    """Tiefengefuehrtes (bilaterales) Hochskalieren des Volumenpasses."""
    h, w = d_hi.shape; H, W = vol.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32); u = (xs + .5) * W / w - .5; v = (ys + .5) * H / h - .5
    x0 = np.floor(u); y0 = np.floor(v); num = np.zeros((h, w, 3), np.float32); den = np.zeros((h, w), np.float32)
    ld = np.log(d_lo + .3); lh = np.log(d_hi + .3)
    for dy in (-1, 0, 1, 2):
        for dx in (-1, 0, 1, 2):
            X = np.clip(x0 + dx, 0, W - 1).astype(np.int32); Y = np.clip(y0 + dy, 0, H - 1).astype(np.int32)
            g = np.exp(-((u - (x0 + dx)) ** 2 + (v - (y0 + dy)) ** 2) / 1.1) * (np.exp(-((lh - ld[Y, X]) / .10) ** 2) + 2e-3)
            num += vol[Y, X] * g[..., None]; den += g
    return num / den[..., None]


def airlight(d, cam, orb, col, sigma):
    """Einfachstreuung einer Punktquelle im homogenen Medium: Integral entlang des Sehstrahls bis Tiefe d (atan-Form)."""
    h, w = d.shape; M, fx = cam; ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = (xs + .5 - w / 2) / (w / 2) * fx; dy = -(ys + .5 - h / 2) / (w / 2) * fx
    D = np.stack([dx, dy, -np.ones_like(dx)], -1); D /= np.linalg.norm(D, axis=-1, keepdims=True); D = D @ M[:3, :3].T
    q = np.asarray(orb, float) - M[:3, 3]; b = D @ q; s2 = np.maximum((q * q).sum() - b * b, 0) + .045 ** 2; s = np.sqrt(s2)
    I = (np.arctan((d - b) / s) + np.arctan(b / s)) / s
    return (sigma * np.maximum(I, 0))[..., None] * np.asarray(col, np.float32) / (4 * math.pi)


def bloom(img, amt=.035, thr=1.2):
    """Energieerhaltend-schwach: nur Spitzlichter, vier Radien. Details bleiben sichtbar."""
    h, w = img.shape[:2]; L = img.max(-1, keepdims=True); hi = img * np.clip((L - thr) / np.maximum(L, 1e-6), 0, 1); hi = np.minimum(hi, 60)
    out = np.zeros_like(img)
    for r, k in ((3, .45), (10, .28), (34, .17), (110, .10)):
        r = r * w / 1920; s = max(1, int(r / 4)); a = cv2.resize(hi, (max(2, w // s), max(2, h // s)), interpolation=cv2.INTER_AREA) if s > 1 else hi
        a = cv2.GaussianBlur(a, (0, 0), max(.6, r / s)); out += k * (cv2.resize(a, (w, h), interpolation=cv2.INTER_LINEAR) if s > 1 else a)
    return img + amt * out


def finish(img, f=0, exposure=0.0, grade=None, grain=.012, vig=.22, bl=.05, thr=1.2, look="AgX - Medium High Contrast"):
    h, w = img.shape[:2]; img = bloom(img, bl, thr)
    if grade:                                            # (Schatten-, Lichter-Tint) in linear
        sh, hi = np.array(grade[0], np.float32), np.array(grade[1], np.float32); L = img.mean(-1, keepdims=True); k = L / (L + .18); img = img * (sh * (1 - k) + hi * k)
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); r2 = ((x / w - .5) ** 2 + ((y / h - .5) * h / w) ** 2) * 4; img = img * (1 - vig * np.clip(r2, 0, 1.4) ** 1.2)[..., None]
    o = agx(img, look, exposure)
    if grain:
        g = np.random.RandomState(1000 + f).normal(0, 1, (h, w)).astype(np.float32); g = cv2.GaussianBlur(g, (0, 0), .7 * max(w / 1920, .5)) * 1.7; Lm = o.mean(-1); o = o + (g * grain * (.35 + 1.2 * Lm * (1 - Lm) * 2))[..., None]
    return np.clip(o, 0, 1)
