"""Haltungen: kleine Inverse Kinematik + Posen + Gesichtswahl."""
import numpy as np, bpy
from mathutils import Matrix, Vector
import modell as M
from geo import norm, V, ss

def R(achse, grad): return np.array(Matrix.Rotation(np.radians(grad), 3, Vector(achse)))
RX, RY, RZ = (lambda g: R((1, 0, 0), g)), (lambda g: R((0, 1, 0), g)), (lambda g: R((0, 0, 1), g))
def m4(r, t): A = np.eye(4); A[:3, :3] = r; A[:3, 3] = t; return A


class Haltung:
    def __init__(s, arm):
        s.arm = arm; s.ruhe = {b.name: np.array(b.matrix_local) for b in arm.data.bones}; s.p = {}; s.eltern = {b.name: b.parent.name if b.parent else None for b in arm.data.bones}
        s.lok = {}; s.abs = {}
    def rest(s, n): return s.ruhe[n][:3, 3]
    def dreh(s, n, r): s.lok[n] = r
    def basis(s, n):
        """Verschiebung Ruhe->Pose, die ein Knochen von den Eltern erbt."""
        e = s.eltern[n]; return s.p[e] @ np.linalg.inv(s.ruhe[e]) if e else np.eye(4)
    def rechne(s, n, ort=None):
        if n in s.abs: s.p[n] = s.abs[n]; return
        B = s.basis(n); h = s.rest(n); r = s.lok.get(n, np.eye(3)); D = m4(r, h - r @ h + (ort if ort is not None else 0)); s.p[n] = B @ D @ s.ruhe[n]
    def kopfpunkt(s, n): return (s.basis(n) @ np.r_[s.rest(n), 1])[:3]
    def glied(s, o, u, hand, ziel, pol, strecke=1.):
        """Zweigelenk-IK; Scharnierachse aus der Ruhehaltung."""
        a0, b0, c0 = s.rest(o), s.rest(u), s.rest(hand); l1, l2 = np.linalg.norm(b0 - a0), np.linalg.norm(c0 - b0)
        A = s.kopfpunkt(o); z = np.asarray(ziel, float) - A; d = np.clip(np.linalg.norm(z), abs(l1 - l2) + .02, (l1 + l2) * .9995); zd = norm(z)
        pv = np.asarray(pol, float); pv = norm(pv - zd * (pv @ zd)); ca = (l1 ** 2 + d ** 2 - l2 ** 2) / (2 * l1 * d)
        E = A + l1 * (zd * ca + pv * np.sqrt(max(0, 1 - ca ** 2))); C = A + zd * d
        d1, d2 = norm(E - A), norm(C - E); h0 = norm(np.cross(norm(b0 - a0), norm(c0 - b0))); h1 = norm(np.cross(zd, pv)) * -1
        fr = lambda x, h: np.stack([x, h, np.cross(x, h)], 1)
        ho = norm(h1 - d1 * (h1 @ d1)); h01 = norm(h0 - norm(b0 - a0) * (h0 @ norm(b0 - a0))); h02 = norm(h0 - norm(c0 - b0) * (h0 @ norm(c0 - b0)))
        r1 = fr(d1, ho) @ fr(norm(b0 - a0), h01).T; r2 = fr(d2, norm(h1 - d2 * (h1 @ d2))) @ fr(norm(c0 - b0), h02).T
        s.abs[o] = m4(r1 @ s.ruhe[o][:3, :3], A); s.abs[u] = m4(r2 @ s.ruhe[u][:3, :3], E); s.p[o], s.p[u] = s.abs[o], s.abs[u]; return C
    def hand(s, sd, D, B):
        """Hand absolut: D = Fingerrichtung, B = Handruecken."""
        X = M.SEITE[sd]; d0, b0, _ = M.HAND[sd]; D = norm(D); B = norm(np.asarray(B, float) - D * (np.asarray(B, float) @ D)); n = f"Hand.{X}"
        r = np.stack([D, B, np.cross(D, B)], 1) @ np.stack([d0, b0, np.cross(d0, b0)], 1).T; s.abs[n] = m4(r @ s.ruhe[n][:3, :3], s.kopfpunkt(n)); s.p[n] = s.abs[n]
    def fuss(s, sd, kipp=0., dreh=0., zeh=0., roll=0.):
        X = M.SEITE[sd]; n = f"Fuss.{X}"; s.abs[n] = m4(RZ(dreh) @ RX(kipp) @ RY(roll) @ s.ruhe[n][:3, :3], s.kopfpunkt(n)); s.p[n] = s.abs[n]; s.dreh(f"Zehen.{X}", RX(zeh)); s.rechne(f"Zehen.{X}")
    def finger(s, sd, beuge, spreiz=None, daumen=(0, 0, 0), dspreiz=0., dquer=0.):
        """beuge: dict Finger -> (g1,g2,g3) Grad."""
        X = M.SEITE[sd]; D, B, T = M.HAND[sd]; ax = np.cross(D, -B)
        for fn in M.FING:
            g = daumen if fn == "Daumen" else beuge.get(fn, (10, 15, 10)); sp = dspreiz if fn == "Daumen" else (spreiz or {}).get(fn, 0)
            sg = np.sign(np.cross(D, T) @ B)
            for k in range(3):
                n = f"{fn}{k + 1}.{X}"; r = R(ax, g[k])
                if k == 0: r = R(B, sg * sp) @ r
                if fn == "Daumen" and k == 0: r = R(D, dquer * sg) @ r
                s.dreh(n, r); s.rechne(n)
    def setzen(s, frame=None):
        for b in s.arm.data.bones:
            if b.name not in s.p: s.rechne(b.name)
        for b in s.arm.data.bones:
            n = b.name; e = s.eltern[n]; loc = (np.linalg.inv(s.p[e] @ np.linalg.inv(s.ruhe[e]) @ s.ruhe[n]) if e else np.linalg.inv(s.ruhe[n])) @ s.p[n]
            pb = s.arm.pose.bones[n]; pb.rotation_mode = "QUATERNION"; q = Matrix(loc.tolist()).to_quaternion()
            if frame is not None and pb.rotation_quaternion.dot(q) < 0: q = -q
            pb.rotation_quaternion = q; pb.location = loc[:3, 3]; pb.scale = (1, 1, 1)
            if frame is not None: pb.keyframe_insert("rotation_quaternion", frame=frame); pb.keyframe_insert("location", frame=frame)
    def rumpf(s, ort=(0, 0, 0), huefte=np.eye(3), wirbel=np.eye(3), brust=np.eye(3), hals=np.eye(3), kopf=np.eye(3), schulter=None, wurzel=np.eye(3)):
        s.dreh("Wurzel", wurzel); s.rechne("Wurzel"); s.dreh("Huefte", huefte); s.rechne("Huefte", np.asarray(ort, float))
        for n, r in (("Wirbel1", wirbel), ("Brust", brust), ("Hals", hals), ("Kopf", kopf)): s.dreh(n, r); s.rechne(n)
        for sd in (1, -1): s.dreh(f"Schulter.{M.SEITE[sd]}", (schulter or {}).get(sd, np.eye(3))); s.rechne(f"Schulter.{M.SEITE[sd]}")
    def buch(s, mitte, hoch, deckel):
        """Buch absolut: hoch = Hoehenachse, deckel = Normale des Deckels."""
        y = norm(hoch); z = norm(np.asarray(deckel, float) - y * (np.asarray(deckel, float) @ y)); x = np.cross(y, z); s.abs["Buch"] = m4(np.stack([x, y, z], 1), mitte) @ np.array(BUCH0); s.p["Buch"] = s.abs["Buch"]


BUCH0 = None
def vorbereiten(arm, ob):
    """Das Buch ist um den Ursprung gebaut; Korrektur, damit der Knochen es dorthin traegt."""
    global BUCH0
    BUCH0 = np.array(arm.data.bones["Buch"].matrix_local)

def gesicht(ob, art, jagd=False):
    for n, o in ob.items():
        if n.startswith("Gesicht_"): o.hide_render = o.hide_viewport = n != f"Gesicht_{art}"
        if n == "Krawatte_jagd": o.hide_render = o.hide_viewport = not jagd
        if n == "Krawatte_ruhig": o.hide_render = o.hide_viewport = jagd


LOCKER = {"Zeige": (14, 16, 8), "Mittel": (10, 12, 6), "Ring": (12, 14, 8), "Klein": (16, 18, 10)}


def buchhand(h, mitte=(.365, -.105, 2.020), hoch=(-.36, .05, .93), deckel=(-.55, .83, .0), pol=(.8, .45, -.95)):
    """Linker Arm klemmt das Klassenbuch unter; Finger greifen um die Seitenkante."""
    Br = h.p["Brust"] @ np.linalg.inv(h.ruhe["Brust"]); w = lambda p: (Br @ np.r_[np.asarray(p, float), 1])[:3]; r = lambda d: Br[:3, :3] @ np.asarray(d, float)
    y = norm(hoch); z = norm(np.asarray(deckel, float) - y * (np.asarray(deckel, float) @ y)); x = np.cross(y, z); m = np.asarray(mitte, float)
    hg = m - z * (M.BD / 2 + .034) - y * .060 - x * .165; D = norm(x * .93 - y * .36)
    h.glied("Oberarm.L", "Unterarm.L", "Hand.L", w(hg), r(pol)); h.hand(1, r(D), r(-z + .10 * x))
    h.finger(1, {"Zeige": (10, 74, 52), "Mittel": (12, 76, 54), "Ring": (14, 76, 52), "Klein": (16, 72, 48)}, {"Zeige": 2, "Klein": -2}, (-16, -2, 6), 34, 0)
    h.buch(w(m), r(y), r(z))


def ruhig(arm):
    """Referenz 3: steht krumm im Klassenzimmer, Hand haengt."""
    h = Haltung(arm)
    h.rumpf((-.030, 0, -.035), RY(3) @ RZ(4), RX(5) @ RY(-4), RX(7) @ RY(-5) @ RZ(3), RX(4) @ RY(-5), RX(-7) @ RY(-10) @ RZ(5), {1: RY(-5), -1: RY(6)})
    h.glied("Oberschenkel.L", "Unterschenkel.L", "Fuss.L", (.215, .050, .150), (.25, -1, 0)); h.fuss(1, 0, 14)
    h.glied("Oberschenkel.R", "Unterschenkel.R", "Fuss.R", (-.185, -.060, .150), (-.2, -1, 0)); h.fuss(-1, 0, -10)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.430, -.290, 1.430), (-.8, .8, 0)); h.hand(-1, (.06, -.12, -1), (-.20, -1, .1))
    h.finger(-1, LOCKER, {"Zeige": 3, "Klein": -4}, (14, 14, 10), -18, 0); buchhand(h); h.setzen(); return h


def jagd(arm):
    """Referenz 2: Riesenschritt, Klaue nach vorn."""
    h = Haltung(arm)
    h.rumpf((0, -.05, -.32), RX(25) @ RZ(8), RX(15), RX(14) @ RZ(12) @ RY(3), RX(-12), RX(-38) @ RY(-13) @ RZ(-8), {1: RY(-8), -1: RZ(12)})
    h.glied("Oberschenkel.R", "Unterschenkel.R", "Fuss.R", (-.110, -.960, .190), (-.1, -1, .2)); h.fuss(-1, -17, 4, 0)
    h.glied("Oberschenkel.L", "Unterschenkel.L", "Fuss.L", (.260, .900, .340), (.2, -1, 0)); h.fuss(1, 52, 8, -38)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.560, -1.470, 1.500), (-.8, .5, .55)); h.hand(-1, (.10, -.62, -.72), (-.10, -.74, .62))
    h.finger(-1, {"Zeige": (-8, 30, 22), "Mittel": (-4, 30, 24), "Ring": (-4, 32, 24), "Klein": (-8, 32, 24)}, {"Zeige": 10, "Mittel": 2, "Ring": -7, "Klein": -13}, (-6, 16, 16), 6)
    buchhand(h, (.385, -.070, 2.10))
    for n, r_ in (("Krawatte1", RY(-52) @ RX(12)), ("Krawatte2", RY(-26) @ RX(-16)), ("Glocke", RY(-42) @ RX(-15)), ("Schoss.R", RX(42) @ RY(12)), ("Schoss.L", RX(48) @ RY(-14))): h.dreh(n, r_)
    h.setzen(); return h


TISCH = 1.07
def fehler(arm):
    """Referenz 1: beugt sich uebers Pult, Kreidefinger bohrt sich ins Heft."""
    h = Haltung(arm)
    h.rumpf((0, .10, -.10), RX(25), RX(17) @ RY(-3), RX(17) @ RZ(10) @ RY(-4), RX(-10) @ RY(6), RX(-36) @ RY(19) @ RZ(-4), {1: RY(-4), -1: RZ(8)})
    for s, y in ((1, .10), (-1, -.02)):
        X = M.SEITE[s]; h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", (s * .18, y, .150), (s * .15, -1, 0)); h.fuss(s, 0, s * 9)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.400, -1.190, 1.585), (-.9, .2, .45)); h.hand(-1, (.46, -.44, -.77), (-.25, -.72, .60))
    h.finger(-1, {"Zeige": (6, 8, 6), "Mittel": (-10, 34, 26), "Ring": (-16, 36, 30), "Klein": (-20, 36, 30)}, {"Zeige": 2, "Mittel": -2, "Ring": -8, "Klein": -14}, (6, 18, 16), -6)
    buchhand(h, (.385, -.085, 2.08)); h.setzen(); return h


def zeichnen(arm):
    """A-Haltung fuers Modellblatt."""
    h = Haltung(arm); h.rumpf((0, 0, -.02), kopf=RX(-4), brust=RX(3))
    for s in (1, -1):
        X = M.SEITE[s]; h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", (s * .165, .035, .150), (s * .15, -1, 0)); h.fuss(s, 0, s * 8)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.470, -.140, 1.420), (-.6, .9, 0)); h.hand(-1, (.02, -.08, -1), (-.55, -.85, 0)); h.finger(-1, LOCKER, {"Zeige": 3, "Klein": -4}, (10, 12, 8), -12)
    buchhand(h); h.setzen(); return h


# ================================================================= Animationen (t = 0..1, alle als Schleife)
def ruck(t, stufen):
    """Ruckartiger Verlauf: springt zwischen Stufenwerten [(zeit, wert), ...]."""
    w = stufen[-1][1]
    for z, v in stufen: w = w + (v - w) * ss(z, z + .035, t)
    return float(w)

def _schritt(t, weit, hoch, stand):
    """Fussweg eines Schritts auf der Stelle: (y, z, Kippwinkel, Zehen)."""
    t = t % 1.
    if t < stand: q = t / stand; ab = ss(.72, 1, q); return -weit + 2 * weit * q, .150 + .10 * ab * min(1, weit / .5), 34 * ab - 12 * ss(.14, 0, q), -30 * ab
    q = (t - stand) / (1 - stand); b = ss(0, 1, q); return weit - 2 * weit * b, .150 + .10 * (1 - ss(0, .5, q)) * min(1, weit / .5) + hoch * np.sin(np.pi * q), 34 * (1 - ss(0, .6, q)) - 12 * ss(.6, 1, q), -30 * (1 - ss(0, .3, q))

def _kralle(h, auf, T=0.):
    h.finger(-1, {"Zeige": (-8 + 60 * auf, 30 + 40 * auf, 22 + 20 * auf), "Mittel": (-4 + 60 * auf, 30 + 42 * auf, 24 + 20 * auf), "Ring": (-4 + 58 * auf, 32 + 40 * auf, 24 + 20 * auf), "Klein": (-8 + 58 * auf, 32 + 38 * auf, 24 + 20 * auf)}, {"Zeige": 10 * (1 - auf), "Mittel": 2, "Ring": -7 * (1 - auf), "Klein": -13 * (1 - auf)}, (-6 + 30 * auf, 16 + 20 * auf, 16), 6)

def anim_ruhe(arm, t):
    h = Haltung(arm); a = np.sin(2 * np.pi * t); k = ruck(t, [(.18, 9), (.42, -13), (.50, -10), (.80, 0)]); n = ruck(t, [(.20, 4), (.55, -5), (.80, 0)])
    h.rumpf((-.030, 0, -.035 + .005 * a), RY(3) @ RZ(4), RX(5 + .7 * a) @ RY(-4), RX(7 + 1.2 * a) @ RY(-5) @ RZ(3), RX(4) @ RY(-5), RX(-7 + n) @ RY(-10 + k) @ RZ(5 + .5 * k), {1: RY(-5 - a), -1: RY(6 + a)})
    for s, z, d in ((1, (.215, .050, .150), 14), (-1, (-.185, -.060, .150), -10)): X = M.SEITE[s]; h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", z, (s * .2, -1, 0)); h.fuss(s, 0, d)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.430, -.290 + .008 * a, 1.430), (-.8, .8, 0)); h.hand(-1, (.06, -.12, -1), (-.20, -1, .1))
    z = [max(0, np.sin(2 * np.pi * (t * 3 - i * .09))) ** 4 * (.3 < t < .75) for i in range(4)]; h.finger(-1, {f: tuple(np.array(LOCKER[f]) + 26 * q) for f, q in zip(("Klein", "Ring", "Mittel", "Zeige"), z)}, {"Zeige": 3, "Klein": -4}, (14, 14, 10), -18); buchhand(h); h.dreh("Glocke", RY(3 * a)); return h

def anim_gehen(arm, t):
    h = Haltung(arm); c, a = np.cos(2 * np.pi * t), np.sin(2 * np.pi * t); k = ruck(t, [(.05, 7), (.30, -4), (.55, -12), (.80, 3)])
    h.rumpf((.045 * a, 0, -.075 + .018 * np.cos(4 * np.pi * t)), RY(3.5 * a) @ RZ(9 * c) @ RX(3), RX(7) @ RZ(-5 * c), RX(9) @ RZ(-9 * c) @ RY(-2 * a), RX(4), RX(-14) @ RY(k) @ RZ(5 * c + .4 * k), {1: RY(-5), -1: RY(5)})
    for s, ph in ((1, 0.), (-1, .5)): X = M.SEITE[s]; y, z, ki, ze = _schritt(t + ph, .40, .10, .62); h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", (s * .135, y, z), (s * .1, -1, .1)); h.fuss(s, ki, s * 8, ze)
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.470, -.22 - .26 * c, 1.44 + .05 * c), (-.7, .9, 0)); h.hand(-1, (.02, -.14 - .24 * c, -1), (-.45, -1, 0)); h.finger(-1, LOCKER, {"Zeige": 3, "Klein": -4}, (14, 14, 10), -14); buchhand(h)
    for n_, r_ in (("Glocke", RX(-14 * c) @ RY(8 * a)), ("Schoss.R", RX(6 - 8 * c)), ("Schoss.L", RX(6 + 8 * c))): h.dreh(n_, r_)
    return h

def anim_jagd(arm, t):
    h = Haltung(arm); c, a = np.cos(2 * np.pi * t), np.sin(2 * np.pi * t); w = np.sin(4 * np.pi * t); k = ruck(t, [(.10, 8), (.35, -9), (.60, 10), (.85, -4)])
    h.rumpf((.03 * a, 0, -.33 + .075 * w), RX(21) @ RZ(13 * c), RX(13) @ RZ(-5 * c), RX(13) @ RZ(-10 * c), RX(-11), RX(-33 - 3 * w) @ RY(k) @ RZ(-4 * c), {1: RY(-8), -1: RZ(8 - 8 * c)})
    for s, ph in ((1, 0.), (-1, .5)): X = M.SEITE[s]; y, z, ki, ze = _schritt(t + ph, .88, .42, .46); h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", (s * .13, y + .05, z), (s * .1, -1, .35)); h.fuss(s, ki * 1.4, s * 5, ze)
    g = .5 - .5 * c; h.glied("Oberarm.R", "Unterarm.R", "Hand.R", (-.60 + .14 * g, -1.10 - .42 * g, 1.42 + .30 * (1 - g) + .1 * a), (-.8, .5, .5)); h.hand(-1, (.10, -.62 - .2 * (1 - g), -.72 + .35 * (1 - g)), (-.10, -.74, .62)); _kralle(h, .45 * max(0, -a)); buchhand(h, (.385, -.070, 2.10))
    for n_, r_ in (("Krawatte1", RX(38 + 8 * w) @ RY(-30 + 12 * a)), ("Krawatte2", RX(18 - 20 * w) @ RY(-14 * a)), ("Glocke", RX(28 * c) @ RY(-25 * a)), ("Schoss.R", RX(36 + 9 * w) @ RY(10)), ("Schoss.L", RX(38 - 9 * w) @ RY(-12))): h.dreh(n_, r_)
    return h

def anim_fangen(arm, t):
    """Ausholen, zuschnappen, Beute ans Gesicht heben, zurueck."""
    h = Haltung(arm); aus = ss(.0, .16, t) * (1 - ss(.24, .34, t)); stoss = ss(.24, .36, t) * (1 - ss(.48, .66, t)); heb = ss(.48, .68, t) * (1 - ss(.86, 1., t)); zu = ss(.35, .42, t) * (1 - ss(.90, 1., t)); k = ruck(t, [(.60, 12), (.68, -8), (.76, 9), (.90, 0)]) * heb
    h.rumpf((0, .06 * aus - .10 * stoss, -.16 - .12 * stoss), RX(8 - 6 * aus + 16 * stoss), RX(8 - 5 * aus + 9 * stoss), RX(9 - 6 * aus + 8 * stoss) @ RZ(-10 * aus + 16 * stoss), RX(-2 - 6 * stoss), RX(-10 - 22 * stoss + 10 * heb) @ RY(k - 8 * heb) @ RZ(-10 * heb), {1: RY(-6), -1: RZ(-8 * aus + 14 * stoss)})
    for s, y in ((1, .34), (-1, -.34)): X = M.SEITE[s]; h.glied(f"Oberschenkel.{X}", f"Unterschenkel.{X}", f"Fuss.{X}", (s * .18, y, .150 + .05 * (s > 0)), (s * .15, -1, .1)); h.fuss(s, 20 * (s > 0), s * 9, -20 * (s > 0))
    ru, a_, st, he = V(-.52, -.42, 1.52), V(-.78, .02, 2.35), V(-.38, -1.45, 1.02), V(-.40, -.88, 2.15); r0 = 1 - aus - stoss - heb; z = ru * r0 + a_ * aus + st * stoss + he * heb
    D = norm(V(.05, -.35, -.94) * r0 + V(0, -.5, .85) * aus + V(.1, -.72, -.68) * stoss + V(.25, -.25, .93) * heb); B = V(-.3, -.9, .3) * r0 + V(-.2, .85, .5) * aus + V(-.1, -.70, .70) * stoss + V(-.55, -.80, 0) * heb
    h.glied("Oberarm.R", "Unterarm.R", "Hand.R", z, (-.85, .5, .1)); h.hand(-1, D, B); _kralle(h, zu); buchhand(h)
    for n_, r_ in (("Krawatte1", RX(14 + 16 * stoss) @ RY(8 * k / 12)), ("Glocke", RX(22 * np.sin(12 * t) * (1 - t) * t * 4)), ("Schoss.R", RX(8 + 14 * stoss)), ("Schoss.L", RX(8 + 14 * stoss))): h.dreh(n_, r_)
    return h

ANIM = {"Ruhe": (anim_ruhe, 4.8), "Gehen": (anim_gehen, 2.1), "Jagd": (anim_jagd, .95), "Fangen": (anim_fangen, 2.6)}
