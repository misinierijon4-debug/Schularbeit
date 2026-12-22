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


def read(path, alpha=False):
    """-> (rgb, mist|None[, alpha])"""
    f = OpenEXR.File(path, separate_channels=True); out = {}
    for part in f.parts:
        for n, c in part.channels.items(): out[n] = c.pixels
    pick = lambda suf: next((v for k, v in out.items() if k.endswith(suf)), None)
    R_, G_, B_ = (pick("Combined." + c) for c in "RGB")
    if R_ is None: R_, G_, B_ = (pick(c) for c in "RGB")
    m = next((v for k, v in out.items() if "Mist" in k), None)
    rgb = np.nan_to_num(np.stack([R_, G_, B_], -1).astype(np.float32), posinf=1e3); m = None if m is None else m.astype(np.float32)
    if not alpha: return rgb, m
    a = pick("Combined.A"); a = pick("A") if a is None else a; return rgb, m, (np.ones(rgb.shape[:2], np.float32) if a is None else np.clip(a.astype(np.float32), 0, 1))


def _guided(x, g, r, eps):
    B = lambda q: cv2.boxFilter(q, -1, (2 * r + 1, 2 * r + 1), borderType=cv2.BORDER_REPLICATE); mg, mx = B(g), B(x); a = (B(g * x) - mg * mx) / (B(g * g) - mg * mg + eps); b = mx - a * mg; return B(a) * g + B(b)


def clean(al, rgb, r=3):
    """Rauschen der (nicht entrauschten) Deckkraft in Bewegungsunschaerfe glaetten, gefuehrt vom entrauschten Bild; harte Kanten bleiben."""
    m = cv2.blur(al, (3, 3)); v = cv2.blur((al - cv2.medianBlur(al, 3)) ** 2, (2 * r + 1,) * 2); w = np.clip(cv2.GaussianBlur(np.clip(v * 420, 0, 1), (0, 0), 2.0) * 1.3, 0, 1); g = np.log1p(rgb.mean(-1) * 4).astype(np.float32); return np.clip(al * (1 - w) + np.clip(_guided(al, g, r, 2e-3), 0, 1) * w, 0, 1).astype(np.float32)


def clean_depth(d, rgb, mz, r=3):
    l = np.log(d + .05).astype(np.float32); v = cv2.blur((l - cv2.medianBlur(l, 3)) ** 2, (2 * r + 1,) * 2); w = np.clip(v * 120, 0, 1); g = np.log1p(rgb.mean(-1) * 4).astype(np.float32); q = _guided(l, g, r, 2e-3); return np.clip(np.exp(l * (1 - w) + q * w) - .05, 0, mz).astype(np.float32)


def edge_depth(d, al, mz):
    """Flaechentiefe an halbdurchsichtigen Kanten: sichere (deckende) Nachbarn bestimmen die Tiefe, sonst der entmischte Wert.
    d und al muessen aus denselben Strahlen stammen (vor dem Glaetten der Deckkraft), sonst entstehen dort Scheintiefen vor den Wolken."""
    raw = np.clip((d - (1 - al) * mz) / np.maximum(al, 1e-3), .02, mz); L = np.log(raw).astype(np.float32); c = np.clip((al - .96) / .035, 0, 1).astype(np.float32); out, left = L * c, 1 - c
    for s in (1.6, 5.0):                                         # erst die nahen, dann weitere Nachbarn
        w = cv2.GaussianBlur(c, (0, 0), s); q = cv2.GaussianBlur(L * c, (0, 0), s) / np.maximum(w, 1e-6); k = np.clip(w * 12, 0, 1) * left; out += q * k; left -= k
    m = cv2.GaussianBlur(L * al, (0, 0), 2.0) / np.maximum(cv2.GaussianBlur(al, (0, 0), 2.0), 1e-4); return np.exp(out + m * left).astype(np.float32)


def chord(d, M, lens, r=(33.4, 30.2, 30.6)):
    """Weglaenge des Sehstrahls innerhalb des Brustkorbs (Ellipsoid) bis zur Tiefe d: nur dort liegt Innennebel."""
    h, w = d.shape; fx = 18.0 / lens; ys, xs = np.mgrid[0:h, 0:w].astype(np.float32); D = np.stack([(xs + .5 - w / 2) / (w / 2) * fx, -(ys + .5 - h / 2) / (w / 2) * fx, -np.ones_like(xs)], -1); D /= np.linalg.norm(D, axis=-1, keepdims=True); D = D @ M[:3, :3].T
    q = np.asarray(r); o = M[:3, 3] / q; e = D / q; a = (e * e).sum(-1); b = e @ o; c = o @ o - 1; k = b * b - a * c; s = np.sqrt(np.maximum(k, 0)); t0 = np.maximum((-b - s) / a, 0); t1 = np.minimum((-b + s) / a, d); return np.where(k > 0, np.maximum(t1 - t0, 0), 0).astype(np.float32)


def up_depth(img, d_lo, d_hi):
    """Bilaterales Hochskalieren nach log-Tiefe (Wolken/Dunst, Faktor 2)."""
    h, w = d_hi.shape; H, W, C = img.shape; ld, lh = np.log(d_lo + 1), np.log(d_hi + 1); num = np.zeros((h, w, C), np.float32); den = np.zeros((h, w), np.float32); ys, xs = np.arange(h), np.arange(w); u = (xs + .5) * W / w - .5; v = (ys + .5) * H / h - .5; x0, y0 = np.floor(u).astype(int), np.floor(v).astype(int)
    for dy in (0, 1):
        for dx in (0, 1):
            X, Y = np.clip(x0 + dx, 0, W - 1), np.clip(y0 + dy, 0, H - 1); g = (np.maximum(1 - np.abs(u - (x0 + dx)), 0)[None] * np.maximum(1 - np.abs(v - (y0 + dy)), 0)[:, None] + 1e-3) * (np.exp(-((lh - ld[Y][:, X]) / .12) ** 2) + 1e-4); num += img[Y][:, X] * g[..., None].astype(np.float32); den += g
    return num / den[..., None]


def upsample(vol, d_lo, d_hi, sigma=.013, r=2):
    """Gefuehrtes Hochskalieren: Im homogenen Nebel haengt das Streulicht lokal linear von f = 1-exp(-sigma d) ab.
    Lokale Regression vol = a f + b im kleinen Bild (Guided Filter), a und b glatt vergroessern, mit scharfer Tiefe auswerten."""
    h, w = d_hi.shape; f = lambda d: (1 - np.exp(-2.5 * sigma * d)).astype(np.float32); g = f(d_lo); k = (2 * r + 1, 2 * r + 1)
    B = lambda x: cv2.GaussianBlur(x, (0, 0), r / 1.7, borderType=cv2.BORDER_REPLICATE)
    m = B(g); var = B(g * g) - m * m; vm = B(vol); cov = B(vol * g[..., None]) - vm * m[..., None]
    a = cov / (var + 4e-5)[..., None]; b = vm - a * m[..., None]; wt = 1 / (var + 1e-3); a = B(a * wt[..., None]) / B(wt)[..., None]; b = B(b * wt[..., None]) / B(wt)[..., None]
    up = lambda x: cv2.resize(x, (w, h), interpolation=cv2.INTER_CUBIC)
    lo, hi = up(cv2.erode(vol, np.ones((3, 3)))), up(cv2.dilate(vol, np.ones((3, 3)))); return np.clip(up(a) * f(d_hi)[..., None] + up(b), np.minimum(lo, hi) * .9, np.maximum(lo, hi) * 1.1)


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


def finish(img, f=0, exposure=0.0, grade=None, grain=.006, vig=.22, bl=.05, thr=1.2, look="AgX - Medium High Contrast", sat=1.14, con=.14, amber=.42):
    h, w = img.shape[:2]; img = bloom(img, bl, thr)
    if grade:                                            # (Schatten-, Lichter-Tint) in linear
        sh, hi = np.array(grade[0], np.float32), np.array(grade[1], np.float32); L = img.mean(-1, keepdims=True); k = L / (L + .18); img = img * (sh * (1 - k) + hi * k)
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); r2 = ((x / w - .5) ** 2 + ((y / h - .5) * h / w) ** 2) * 4; img = img * (1 - vig * np.clip(r2, 0, 1.4) ** 1.2)[..., None]
    o = agx(img, look, exposure); m = o.mean(-1, keepdims=True).astype(np.float32); c = (o - m).astype(np.float32); c = np.stack([_guided(c[..., q], c[..., q], 7, 4e-4) for q in range(3)], -1); o = np.clip(m + c * sat, 0, 1)      # nur Farbrauschen glaetten, Helligkeit unberuehrt
    d = np.clip(o[..., 0] - o[..., 2], 0, 1); k = np.clip((o[..., 0] - o[..., 1]) * 9 + .15, 0, 1) * np.clip(d * 6, 0, 1); q = np.clip(_guided((d * k).astype(np.float32), m[..., 0].astype(np.float32), 7, 3e-4), 0, 1); o = np.stack([o[..., 0], o[..., 1] - .12 * amber * q, np.clip(o[..., 2] - amber * q, 0, 1)], -1)      # Bernstein statt Pfirsich: AgX entsaettigt warme Lichter zu stark
    o = o + con * (o - .36) * 4 * o * (1 - o); o = np.clip(o, 0, 1)                                              # sanfte S-Kurve
    if grain:
        g = np.random.RandomState(1000 + f).normal(0, 1, (h, w)).astype(np.float32); g = cv2.GaussianBlur(g, (0, 0), .7 * max(w / 1920, .5)) * 1.7; Lm = o.mean(-1); o = o + (g * grain * (.35 + 1.2 * Lm * (1 - Lm) * 2))[..., None]
    return np.clip(o, 0, 1)
