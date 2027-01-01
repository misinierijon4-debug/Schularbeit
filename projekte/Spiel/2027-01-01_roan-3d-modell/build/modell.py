"""Herr Roan: baut alle Einzelteile (Ruhehaltung) als Gitter mit UVs und Knochengewichten."""
import sys, os
import numpy as np
from geo import *

TEX = None
# ================================================================= Skelett (Ruhehaltung, Meter, Blick nach -Y)
SCH = {1: V(.285, .005, 2.690), -1: V(-.285, .005, 2.690)}
ELL = {s: SCH[s] + .66 * norm(V(s * .33, .03, -.94)) for s in (1, -1)}
HG = {s: ELL[s] + .645 * norm(V(s * .20, -.16, -.96)) for s in (1, -1)}
HUE = {s: V(s * .100, .020, 1.860) for s in (1, -1)}
KNI = {s: V(s * .118, -.020, 1.040) for s in (1, -1)}
KNO = {s: V(s * .125, .035, .150) for s in (1, -1)}
KOPF0 = V(0, -.235, 2.905)            # Halsansatz am Kopf
TAFEL = V(0, -.300, 2.870)            # Mitte Unterkante der Schieferplatte (Vorderseite)
SEITE = {1: "L", -1: "R"}

K = {"Wurzel": (V(0, 0, 0), V(0, -.3, 0), None),
     "Huefte": (V(0, .02, 1.90), V(0, .03, 2.06), "Wurzel"),
     "Wirbel1": (V(0, .03, 2.06), V(0, .065, 2.30), "Huefte"),
     "Brust": (V(0, .065, 2.30), V(0, -.02, 2.74), "Wirbel1"),
     "Hals": (V(0, -.06, 2.76), KOPF0, "Brust"),
     "Kopf": (KOPF0, KOPF0 + V(0, -.02, .40), "Hals"),
     "Glocke": (V(-.100, -.150, 1.965), V(-.100, -.160, 1.78), "Huefte"),
     "Krawatte1": (V(0, -.165, 2.72), V(.01, -.16, 2.40), "Brust"),
     "Krawatte2": (V(.01, -.16, 2.40), V(.02, -.15, 2.14), "Krawatte1")}
# Hand-Achsen: d laengs, b Handruecken, t Daumenseite
HAND = {}
for s in (1, -1):
    d = norm(HG[s] - ELL[s]); b = norm(V(s * .35, -1, 0) - d * (V(s * .35, -1, 0) @ d)); t = np.cross(d, b)
    if t[0] * s > 0: t = -t
    HAND[s] = (d, b, t)
# Finger: (Grundgelenk t, d, b), Spreizung, Laengen, Radius
FING = {"Zeige": ((.046, .190, .004), .17, (.118, .095, .215), .0172),
        "Mittel": ((.014, .202, .008), .03, (.130, .105, .250), .0178),
        "Ring": ((-.019, .194, .005), -.12, (.118, .096, .225), .0168),
        "Klein": ((-.049, .176, -.002), -.30, (.092, .074, .175), .0148),
        "Daumen": ((.050, .070, -.010), .85, (.100, .088, .160), .0192)}


def welt(s, t, d, b):
    D, B, T = HAND[s]; return HG[s] + T * t + D * d + B * b


GEL = {}
for s in (1, -1):
    X = SEITE[s]
    K[f"Schulter.{X}"] = (V(s * .05, .0, 2.74), SCH[s], "Brust")
    K[f"Oberarm.{X}"] = (SCH[s], ELL[s], f"Schulter.{X}")
    K[f"Unterarm.{X}"] = (ELL[s], HG[s], f"Oberarm.{X}")
    K[f"Hand.{X}"] = (HG[s], welt(s, 0, .12, 0), f"Unterarm.{X}")
    K[f"Schoss.{X}"] = (V(s * .20, .02, 1.98), V(s * .24, .02, 1.62), "Huefte")
    K[f"Oberschenkel.{X}"] = (HUE[s], KNI[s], "Huefte")
    K[f"Unterschenkel.{X}"] = (KNI[s], KNO[s], f"Oberschenkel.{X}")
    K[f"Fuss.{X}"] = (KNO[s], V(s * .145, -.17, .045), f"Unterschenkel.{X}")
    K[f"Zehen.{X}"] = (V(s * .145, -.17, .045), V(s * .155, -.29, .045), f"Fuss.{X}")
    for fn, (g0, sp, L, r) in FING.items():
        D, B, T = HAND[s]; p = welt(s, *g0); kr = [0.10, .28, .46] if fn != "Daumen" else [.25, .12, -.05]
        pts = [p]
        for k in range(3):
            a = kr[k]; di = np.cos(a) * (np.cos(sp) * D + np.sin(sp) * T) - np.sin(a) * B
            pts.append(pts[-1] + L[k] * di)
        GEL[s, fn] = pts
        for k in range(3):
            K[f"{fn}{k + 1}.{X}"] = (pts[k], pts[k + 1], f"Hand.{X}" if k == 0 else f"{fn}{k}.{X}")
K["Buch"] = (HG[1], HG[1] + V(0, 0, .2), "Hand.L")

# ================================================================= Rumpf
_z = [1.60, 1.72, 1.85, 1.98, 2.10, 2.28, 2.45, 2.60, 2.69, 2.745, 2.785, 2.815, 2.845, 2.885]
_cy = [.022, .020, .020, .025, .032, .055, .072, .060, .030, .000, -.035, -.070, -.100, -.135]
_wx = [.190, .197, .192, .172, .158, .182, .230, .280, .308, .290, .222, .150, .105, .088]
_wv = [.120, .125, .122, .112, .108, .125, .142, .140, .128, .112, .098, .086, .078, .074]
_wh = [.130, .140, .140, .118, .106, .122, .150, .168, .160, .138, .112, .090, .076, .070]
_zu = np.linspace(0, 1, len(_z)); _zz = np.interp
CY, WX, WV, WH = (pch(_z, q) for q in (_cy, _wx, _wv, _wh))


def rumpf(a, z, off=0., falten=None, n=2.45):
    """Koerperflaeche: Winkel a (0 = vorn, + = seine linke Seite), Hoehe z."""
    a, z = np.broadcast_arrays(np.asarray(a, float), np.asarray(z, float))
    dy = (CY(z + .004) - CY(z - .004)) / .008
    dy = np.clip(dy, -1.3, .6); q = 1 / np.sqrt(1 + dy ** 2)
    sa, ca = np.sin(a), np.cos(a); e = 2 / n
    sx = np.sign(sa) * np.abs(sa) ** e; sf = np.sign(ca) * np.abs(ca) ** e
    o = off + (falten(a, z) if falten is not None else 0)
    wx = WX(z) + o; wf = np.where(ca > 0, WV(z), WH(z)) + o
    f = sf * wf
    return stapel([sx * wx, CY(z) - f * q, z + f * dy * q * .55], -1)


def rumpf_w(z, x=None, schoss=0.):
    z = np.asarray(z, float)
    w = {}
    h = 1 - ss(1.98, 2.14, z); b = ss(2.22, 2.42, z); n = ss(2.76, 2.90, z)
    w["Huefte"] = h; w["Wirbel1"] = (1 - h) * (1 - b); w["Brust"] = b * (1 - n); w["Hals"] = b * n
    if schoss and x is not None:
        k = ss(1.96, 1.74, z) * schoss; l = ss(-.10, .10, x)
        w["Schoss.L"] = w["Huefte"] * k * l; w["Schoss.R"] = w["Huefte"] * k * (1 - l); w["Huefte"] = w["Huefte"] * (1 - k)
    return w


JF = lambda a, z: (.014 * ss(2.1, 1.66, z) + .020 * ss(2.25, 1.62, z)
    + .0060 * rausch3(stapel([np.sin(a) * 2.2 + 9, np.cos(a) * 2.2 + 9, z * 4.5 + a * .35], -1), 3) * (1 + .8 * ss(1.95, 1.65, z))
    - .0075 * np.abs(rausch3(stapel([np.sin(a) * 4.5 + 3, np.cos(a) * 4.5 + 5, z * 9 + np.abs(np.sin(a)) * 3.5], -1), 8)) * (ss(2.0, 2.12, z) * ss(2.45, 2.2, z) + .30)
    + .010 * ss(2.62, 2.70, z) * ss(2.80, 2.72, z) * np.abs(np.sin(a)) ** 3)
A0 = pch([1.60, 1.72, 1.86, 2.00, 2.12, 2.30, 2.50, 2.66, 2.76, 2.83], [1.22, 1.08, .92, .70, .46, .36, .40, .50, .64, .92])
JOFF = .020


def jacke(teile, UVS=.21):
    T = Teil("Jacke", "tweed")
    nv, nu = 210, 260
    t = np.linspace(0, 1, nv)[:, None]; u = np.linspace(0, 1, nu)[None]
    # ausgefranster Saum
    a_g = lambda z: A0(z) + (2 * np.pi - 2 * A0(z)) * u
    a1 = a_g(np.full((1, 1), 1.64))
    r = rausch3(stapel([a1 * 3.1, 0 * a1, 0 * a1 + 2], -1), 21, 1.2); r2 = rausch3(stapel([a1 * 11, 0 * a1 + 4, 0 * a1 + 2], -1), 22, 1.1)
    saum = 1.645 + .018 * r - .030 * np.clip(r2, 0, 2) * (r > -.3) + .05 * np.exp(-((a1 - 2.25) / .05) ** 2) * 1.4 + .045 * np.exp(-((a1 - 4.4) / .04) ** 2) * 1.5
    # hinten tiefer, vorn links-rechts ungleich
    saum = saum - .05 * np.exp(-((a1 - np.pi) / .9) ** 2)
    z = saum + (2.822 - saum) * t ** .93
    a = a_g(z)
    P = rumpf(a, z, JOFF, JF)
    wn = rausch3(stapel([a * 9, z * 30, 0 * z], -1), 5) * .0012; P = P + gradn(P, False) * wn[..., None]
    bo = (a - np.pi) * .245
    UV = stapel([bo / UVS, z / UVS], -1)
    v, f, uv = gitter(P, UV, dicke=.0055, aussen=stapel([0 * z, CY(z), z], -1))
    T.dazu(v, f, uv, verdoppeln(rumpf_w(z, P[..., 0], .85), 1))
    # Mittelnaht hinten als Kedernaht
    zz = np.linspace(1.70, 2.80, 90); C = rumpf(np.full(90, np.pi), zz, JOFF + .0005, JF)
    T.dazu(*draht(C, .0022, uvs=UVS), {k: np.repeat(q, 8) for k, q in rumpf_w(zz, C[:, 0], .85).items()})

    # Revers (beidseitig): laengs s von Knopf bis Kragen, quer t vom Rand nach aussen
    for s in (1, -1):
        zb, zo = (2.090, 2.690) if s > 0 else (2.075, 2.690)
        sl = np.linspace(0, 1, 90)[:, None]; tq = np.linspace(0, 1, 26)[None]
        br = np.interp(sl, [0, .10, .5, .86, .93, 1.], [.006, .030, .074, .112, .114, .088])
        zr = zb + (zo - zb) * sl + tq * .050 * ss(.35, 1, sl) ** 1.5 * (sl < 2)
        an = A0(zr) + (br * tq) / .215
        rolle = .0165 * np.sin(np.pi * np.clip(tq * 1.02, 0, 1)) ** .8 * (1 - .45 * tq) + .0060 + .010 * np.exp(-tq / .08) * 0
        P = rumpf(s * an, zr, JOFF + rolle, lambda a, z: JF(a % (2 * np.pi), z))
        UV = stapel([br * tq / UVS + .2, sl * .62 / UVS + .3], -1) + np.broadcast_to(tq, P.shape[:2])[..., None] * 0
        v, f, uv = gitter(P, UV, dicke=.0050, aussen=V(0, .06, 2.45))
        T.dazu(v, f, uv, verdoppeln(rumpf_w(zr + 0 * an), 1))
        # Kragen: vom Spiegel ueber die Schulter um den Nacken
        m = 70; q = np.linspace(0, 1, m)[:, None]; tk = np.linspace(0, 1, 22)[None]
        aa = (.70 + (np.pi + .02 - .70) * q)
        zf = 2.722 + .100 * ss(0, .42, q)               # Bruchlinie
        ab = .078 - .010 * ss(.3, 1, q)
        zk = zf + .020 * np.sin(np.pi * np.clip(tk * 2.4, 0, 1)) * ss(0, .5, q) - ab * ss(.18, 1, tk) * (1 - .62 * ss(0, .5, q))
        au = aa + tk * .34 * (1 - ss(0, .35, q))
        ok = JOFF + .008 + .012 * np.sin(np.pi * np.clip(tk, 0, 1)) + .030 * ss(.2, 1, tk) * ss(.1, .6, q)
        P = rumpf(s * au, zk, ok)
        UV = stapel([q * .55 / UVS + 0 * tk, tk * .09 / UVS + 0 * q], -1)
        v, f, uv = gitter(P, UV, dicke=.0050, aussen=V(0, -.02, 2.60))
        T.dazu(v, f, uv, verdoppeln({k: np.broadcast_to(w, P.shape[:2]) for k, w in rumpf_w(np.minimum(zk, 2.77)).items()}, 1))
        # Taschenpatte + Paspel
        tz = np.linspace(0, 1, 14)[:, None]; tu = np.linspace(0, 1, 30)[None]
        am = s * 1.12 + np.pi * 0; aw = am + (tu - .5) * .66 * s
        zp = 1.885 - tz * .070 - .006 * np.cos(tu * np.pi * 2) * tz + .012 * (tu - .5)
        P = rumpf(aw % (2 * np.pi), zp, JOFF + .0055 + .004 * tz, JF)
        v, f, uv = gitter(P, stapel([tu * .16 / UVS + 0 * tz, zp / UVS], -1), dicke=.005, aussen=V(0, .02, 1.85))
        T.dazu(v, f, uv, verdoppeln(rumpf_w(zp, P[..., 0], .85), 1))
    # Brusttasche
    tz = np.linspace(0, 1, 8)[:, None]; tu = np.linspace(0, 1, 24)[None]
    zp = 2.475 + .024 * tz + .016 * tu; P = rumpf(1.02 + .36 * tu, zp, JOFF + .0062, JF)
    v, f, uv = gitter(P, stapel([tu * .5 + 0 * tz, tz * .15 + 0 * tu], -1), dicke=.004, aussen=V(0, .06, 2.45)); T.dazu(v, f, uv, verdoppeln(rumpf_w(zp), 1))
    teile.append(T)
    # Knoepfe
    B = Teil("Jackenknoepfe", "knopf")
    for a, z in ((A0(2.02) + .10, 2.02), (A0(1.885) + .11, 1.885), (-A0(2.02) - .10, 2.00)):
        a = float(a) % (2 * np.pi); p = rumpf(np.array(a), np.array(z), JOFF + .004, JF); q = rumpf(np.array(a), np.array(z), JOFF + .03, JF)
        v, f, uv = knopf(p, q - p, .0165); B.dazu(v, f, uv, {k: np.full(len(v), float(w)) for k, w in rumpf_w(np.array(z), p[0], .85).items()})
    teile.append(B)


def aermel(teile, UVS=.21):
    T = Teil("Aermel", "tweed"); Fl = Teil("Flicken", "flicken"); N = Teil("Flickennaht", "garn"); H = Teil("Manschetten", "hemd")
    Kn = Teil("Manschettenknoepfe", "messing"); Fr = Teil("Fransen", "tweed"); B = Teil("Aermelknoepfe", "knopf")
    rng = np.random.default_rng(4)
    for s in (1, -1):
        X = SEITE[s]; S0, E0, W0 = SCH[s], ELL[s], HG[s]
        ach = spline([S0 + V(-s * .075, 0, .012), S0 + V(-s * .020, 0, .006), S0 + (E0 - S0) * .12, S0 + (E0 - S0) * .5, E0 - (E0 - S0) * .07, E0 + (W0 - E0) * .07, E0 + (W0 - E0) * .5, W0], 240)
        L = laenge(ach); le = L[np.argmin(np.linalg.norm(ach - E0, axis=1))]; lw = L[-1]
        C = lambda l: stapel([np.interp(l, L, ach[:, k]) for k in range(3)], -1)
        ende = le + .735 * (lw - le)
        vorn = V(0, -1, .01)
        rx = pch([0, .04, .09, .20, le * .7, le, le + .10, ende], [.070, .098, .102, .092, .078, .0735, .069, .0655])
        ry = pch([0, .04, .09, .20, le * .7, le, le + .10, ende], [.082, .108, .110, .098, .083, .0775, .072, .0670])
        th_in = 0.0 if s > 0 else 0.0        # Innenseite der Beuge = vorn
        def falt(th, q):
            c = stapel([np.cos(th) * 2.0 + 7, np.sin(th) * 2.0 + 7 + 0 * q, q * 7 + .55 * np.sin(th)], -1) if np.ndim(q) == 0 else np.stack(np.broadcast_arrays(np.cos(th) * 2.0 + 7, np.sin(th) * 2.0 + 7, q * 7 + .5 * np.sin(th)), -1)
            d = .0055 * rausch3(c, 31 + s)
            g2 = np.stack(np.broadcast_arrays(np.cos(th) * 3.2 + 3, np.sin(th) * 3.2 + 3, q * 17 + 1.3 * np.cos(th - .5)), -1)
            kn = np.exp(-((q - le) / .115) ** 2)
            d = d - .0105 * np.abs(rausch3(g2, 41 + s, 1.3)) * (.25 + 1.3 * kn * (.55 + .45 * np.cos(th - th_in)))
            d = d - .012 * kn * np.cos(th - th_in) * np.maximum(0, np.cos(2 * np.pi * (q - le + .012 * np.sin(th) ** 2) / .047)) ** 1.5 * (np.cos(th - th_in) > 0)
            d = d + .006 * np.exp(-((q - .075) / .035) ** 2) + .0012 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 9, np.sin(th) * 9, q * 50), -1), 5)
            return d
        l = np.linspace(0, ende, 230)
        P, UV, ax, sl = rohr(C(l), rx(l), ry(l), vorn, 120, falt, UVS)
        th = np.linspace(0, 2 * np.pi, 120, endpoint=False)
        frans = .010 * rausch3(stapel([th * 2.5, 0 * th, 0 * th], -1), 50 + s, 1.2) - .014 * np.clip(rausch3(stapel([th * 8, 0 * th, 0 * th], -1), 60 + s, 1.1), 0, 2)
        Ta = norm(ach[-1] - E0); P = P + (ss(ende - .05, ende, sl) * frans[None])[..., None] * Ta * 1.0
        w_a = lambda q: {f"Oberarm.{X}": 1 - ss(le - .075, le + .075, q) - 0 * q, f"Unterarm.{X}": ss(le - .075, le + .075, q)}
        wg = w_a(np.broadcast_to(sl, P.shape[:2])); sh = ss(.11, 0, np.broadcast_to(sl, P.shape[:2])) * .55
        wg[f"Oberarm.{X}"] = wg[f"Oberarm.{X}"] * (1 - sh); wg["Brust"] = sh
        v, f, uv = gitter(P, UV, True, dicke=.0055, aussen=ax); T.dazu(v, f, uv, verdoppeln(wg, 1))
        # Fransenfaeden am Saum
        for _ in range(150):
            i = rng.integers(120); p = P[-1, i] + rng.normal(0, .002, 3); L1 = rng.uniform(.006, .030)
            o = norm(P[-1, i] - ach[-1] * 0 - C(ende)); dr = norm(Ta + o * rng.normal(.05, .25) + rng.normal(0, .25, 3)); q = np.linspace(0, 1, 6)[:, None]
            fv, ff, fu = draht(p - Ta * .004 + dr * L1 * q + rng.normal(0, .15, 3) * L1 * q ** 2, rng.uniform(.0005, .0011), nu=4, spitz=(1, .3)); Fr.dazu(fv, ff, fu * .1 + rng.random(2), f"Unterarm.{X}")
        # Flicken aussen/hinten am Ellbogen
        thz = np.pi + s * .55 if s > 0 else np.pi - .55
        def auf(tt, ll, off):
            Tt, A, Bv = rahmen(C(np.linspace(0, ende, 400)), vorn); qq = np.linspace(0, ende, 400)
            g_ = lambda M: stapel([np.interp(ll, qq, M[:, k]) for k in range(3)], -1)
            d_ = falt(tt, ll) + off
            return C(ll) + g_(A) * ((np.cos(tt)) * (ry(ll) + d_))[..., None] + g_(Bv) * (np.sin(tt) * (rx(ll) + d_))[..., None]
        rr = np.r_[np.linspace(0.001, .93, 22), .965, 1.]; ph = np.linspace(0, 2 * np.pi, 72, endpoint=False)
        R, PH = np.meshgrid(rr, ph, indexing="ij")
        # Superellipse; Aussenseite = Richtung des Elle-Hinterrands
        # Winkel so waehlen, dass der Flicken nach hinten-aussen zeigt
        Tt, A_, B_ = rahmen(C(np.linspace(0, ende, 50)), vorn); sg = np.sign(B_[25][0] * s); thz = np.pi - sg * .95
        # seitlich zeigt +B nach aussen (sg>0) -> Winkel zwischen pi und pi/2
        ell = 2 / 2.5; cx = np.sign(np.cos(PH)) * np.abs(np.cos(PH)) ** ell; cz = np.sign(np.sin(PH)) * np.abs(np.sin(PH)) ** ell
        TT = thz + R * cx * .060 / .077; LL = le + .010 + R * cz * .112
        off = .0048 - .0042 * ss(.94, 1., R) + .0018 * rausch3(stapel([R * cx * 3, R * cz * 4, 0 * R], -1), 71) * (1 - R)
        Pf = auf(TT, LL, off); UVf = stapel([R * cx * .06 / .16 + .5, R * cz * .112 / .16 + .5], -1); UVf = np.concatenate([UVf, UVf[:, :1]], 1)
        v, f, uv = gitter(Pf, UVf, True, aussen=C(LL)); wq = w_a(LL); Fl.dazu(v, f, uv, {k: q.ravel() for k, q in wq.items()})
        for k in range(46):
            p0 = 2 * np.pi * (k + .15) / 46; p1 = p0 + 2 * np.pi * .62 / 46; q = np.linspace(p0, p1, 6); rq = .915 + .012 * (-1) ** k * 0
            c1 = np.sign(np.cos(q)) * np.abs(np.cos(q)) ** ell; c2 = np.sign(np.sin(q)) * np.abs(np.sin(q)) ** ell
            lq = le + .010 + rq * c2 * .112; C2 = auf(thz + rq * c1 * .060 / .077, lq, .0050 + .0022 * np.sin(np.linspace(0, np.pi, 6)))
            v, f, uv = draht(C2, .0016, nu=6, spitz=(.5, .5)); N.dazu(v, f, uv, {k2: np.repeat(q2, 6) for k2, q2 in w_a(lq).items()})
        # Aermelknoepfe
        for k in range(3):
            lk = ende - .030 - k * .030; tk = np.array(thz + .15); p = auf(tk, np.array(lk), .0035); q = auf(tk, np.array(lk), .03)
            v, f, uv = knopf(p, q - p, .0095); B.dazu(v, f, uv, f"Unterarm.{X}")
        # Hemdmanschette: schaut weit heraus, weil der Aermel zu kurz ist
        l2 = np.linspace(ende - .06, le + .895 * (lw - le), 46)
        rk = pch([l2[0], l2[20], l2[-4], l2[-1]], [.056, .0585, .0600, .0590])
        fa = lambda th, q: .0035 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 1.6 + 2, np.sin(th) * 1.6 + 2, q * 9), -1), 81 + s) + .0016 * np.exp(-((q - (l2[-1] - l2[0]) + .012) / .004) ** 2)
        P, UV, ax, sl = rohr(C(l2), rk(l2), rk(l2) * .93, vorn, 72, fa, .12)
        v, f, uv = gitter(P, UV, True, dicke=.004, aussen=ax); H.dazu(v, f, uv, f"Unterarm.{X}")
        i = int(round((thz + .2) % (2 * np.pi) / (2 * np.pi) * 72)) % 72; j = -14
        v, f, uv = knopf(P[j, i], P[j, i] - ax[j, 0], .0120); Kn.dazu(v, f, uv, f"Unterarm.{X}")
        # Unterarm-Haut bis in die Manschette
    teile += [T, Fl, N, H, Kn, Fr, B]


def weste(teile):
    T = Teil("Weste", "strick"); zv = 2.400
    nv, nu = 150, 200; t = np.linspace(0, 1, nv)[:, None]; u = np.linspace(0, 1, nu)[None]
    z = 1.996 + (2.80 - 1.996) * t
    a0 = np.where(z > zv, np.clip((z - zv) * .40, 0, 1) / np.maximum(WV(z), .05) * 1.05, 0.0)
    a0 = np.clip(a0, .0005, 1.2); a = a0 + (2 * np.pi - 2 * a0) * u
    fa = lambda a, z: .0045 * rausch3(stapel([np.sin(a) * 2 + 5, np.cos(a) * 2 + 5, z * 8], -1), 91) - .006 * np.abs(rausch3(stapel([np.sin(a) * 2.6 + 1, np.cos(a) * 2.6 + 1, z * 13], -1), 92)) * ss(2.30, 2.05, z)
    P = rumpf(a, z, .004 - .016 * ss(.2, -.5, np.cos(a)), fa)
    v, f, uv = gitter(P, stapel([(a - np.pi) * .20 / .16, z / .16], -1), dicke=.004, aussen=stapel([0 * z, CY(z), z], -1)); T.dazu(v, f, uv, verdoppeln(rumpf_w(z + 0 * a), 1))
    # Buendchen am V-Ausschnitt und Saum
    for s in (1, -1):
        for o, rr in ((0, .0070), (.011, .0062)):
            zz = np.linspace(zv - o * 2.3, 2.79, 70); a_ = np.clip((zz - zv + o * 2.3) * .40, 0, 1) / np.maximum(WV(zz), .05) * 1.05
            C = rumpf(s * a_, zz, .0085, fa); v, f, uv = draht(C, rr, uvs=.05, nu=10); T.dazu(v, f, uv, {k: np.repeat(q, 10) for k, q in rumpf_w(zz).items()})
    teile.append(T)


def hemd(teile):
    T = Teil("Hemd", "hemd")
    z = np.linspace(2.30, 2.872, 60)[:, None]; a = np.linspace(0, 2 * np.pi, 120, endpoint=False)[None]
    fa = lambda a, z: .004 * rausch3(stapel([np.sin(a) * 2.4, np.cos(a) * 2.4, z * 10], -1), 95)
    P = rumpf(a, z, -.010, fa); UV = np.stack(np.broadcast_arrays(np.linspace(0, 8, 121)[None], z / .12), -1).copy()
    v, f, uv = gitter(P, UV, True, aussen=stapel([0 * z, CY(z), z], -1)); T.dazu(v, f, uv, {k: np.broadcast_to(w, P.shape[:2]).ravel() for k, w in rumpf_w(z + 0 * a).items()})
    # Kragen mit zwei Spitzen, einer steht schief
    for s in (1, -1):
        q = np.linspace(0, 1, 60)[:, None]; t = np.linspace(0, 1, 30)[None]
        sch = 1. if s > 0 else 0.
        a = s * (.16 + .05 * sch + (np.pi + .01 - .16) * q ** 1.15)
        zb = 2.812 + .036 * ss(0, .6, q)
        st = np.clip(t / .36, 0, 1); um = np.clip((t - .36) / .64, 0, 1)
        sp = np.exp(-(q / .20) ** 2)
        lae = .060 + (.050 + .008 * sch) * sp
        zz = zb + .046 * st - lae * um * (1 - .15 * um)
        off = .004 + .004 * st + .016 * np.sin(np.pi * np.clip(um * 1.1, 0, 1)) ** .6 * (um > 0) + .030 * um * (1 + .35 * sch * sp)
        a2 = a + s * um * (.30 + .14 * sch) * sp * (1 + 0 * q)
        P = rumpf(a2, np.minimum(zz, 2.90), off)
        P[..., 2] += np.clip(zz - 2.90, 0, 1)
        P[..., 1] -= (.022 + .012 * sch) * um * sp
        v, f, uv = gitter(P, stapel([q * .5 / .12 + 0 * t, t * .15 / .12 + 0 * q], -1), dicke=.0035, aussen=V(0, -.06, 2.74))
        T.dazu(v, f, uv, verdoppeln({k: np.broadcast_to(w, P.shape[:2]) for k, w in rumpf_w(zb + 0 * t).items()}, 1))
    teile.append(T)
    # Hals: graue Haut verschwindet hinter der Tafel
    Hs = Teil("Hals", "haut")
    C = spline([V(0, .00, 2.70), V(0, -.065, 2.80), V(0, -.145, 2.88), V(0, -.205, 2.98)], 50); rr = np.linspace(.060, .058, 50)
    fa = lambda th, q: -.006 * np.abs(np.cos(3 * th)) ** 6 * (np.cos(th) > 0) + .003 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 3, np.sin(th) * 3, q * 30), -1), 97)
    P, UV, ax, sl = rohr(C, rr, rr, V(0, -1, .1), 64, fa, .2); v, f, uv = gitter(P, UV, True, aussen=ax)
    w = np.repeat(ss(.10, .28, sl[:, 0]), 64); w0 = np.repeat(ss(.02, .10, sl[:, 0]), 64)
    Hs.dazu(v, f, uv, {"Kopf": w, "Hals": (1 - w) * w0, "Brust": (1 - w) * (1 - w0)}); teile.append(Hs)


def krawatte(teile):
    def band(C, br, nrm, T, w, dick=.006, woelb=.006):
        C = np.asarray(C); T_, A, B = rahmen(C, nrm); q = np.linspace(-1, 1, 17)[None]
        b = np.asarray(br).reshape(-1, 1)
        P = C[:, None] + B[:, None] * (q * b)[..., None] + A[:, None] * (woelb * (1 - q ** 2) - .012 * np.exp(-(q / .18) ** 2) * ss(.9, .0, np.linspace(0, 1, len(C)))[:, None] * .5)[..., None]
        l = laenge(C)[:, None]; v, f, uv = gitter(P, stapel([q * b / .12, l / .12 + 0 * q], -1), dicke=dick, aussen=C[:, None] - A[:, None] * .2)
        T.dazu(v, f, uv, w(len(C), 17))
    # Knoten: sitzt schief
    Kn = Teil("Krawatte", "krawatte")
    o = rumpf(np.array(.07), np.array(2.752), .026); ne = .22
    C = np.array([o + V(np.sin(ne) * t, -.010 * np.sin(np.pi * (t + .035) / .07) - .12 * (-t - .035) * 0, t) for t in np.linspace(.036, -.036, 26)])
    rx = np.interp(np.linspace(0, 1, 26), [0, .1, .5, .9, 1], [.022, .038, .033, .026, .019]); ry = rx * .72
    P, UV, ax, sl = rohr(C, rx, ry, V(0, -1, 0), 40, lambda th, q: -.003 * np.maximum(0, np.cos(3 * th + 40 * q)) ** 3 + .0015 * np.sin(th * 2 + q * 60), .12, n=2.6)
    v, f, uv = gitter(P, UV, True, aussen=ax); Kn.dazu(v, f, uv, "Brust")
    # Schlinge am Hals
    a = np.linspace(-1.5, 1.5, 60)
    Cs = rumpf(a, 2.800 - .030 * np.exp(-(a / .28) ** 2), .0135); Kn.dazu(*draht(Cs, .0085, V(0, -1, .01), 10), "Brust")
    teile.append(Kn)
    # ruhig: Blatt steckt in der Weste, verrutscht
    R = Teil("Krawatte_ruhig", "krawatte")
    zz = np.linspace(2.742, 2.36, 50); x = .010 - .034 * ss(2.73, 2.45, zz) + .012 * np.sin(zz * 22)
    C = stapel([x, CY(zz) - WV(zz) * np.sqrt(np.clip(1 - .0 * zz, 0, 1)) - .004 - .018 * ss(2.60, 2.72, zz), zz], -1)
    C[:, 2] += -.0
    ot = .011 - .016 * ss(2.62, 2.44, zz); C = stapel([x, rumpf(0 * zz, zz, ot)[:, 1], rumpf(0 * zz, zz, ot)[:, 2]], -1)
    C[:, 1] -= .016 * ss(2.64, 2.72, zz)
    band(C, np.interp(zz, [2.36, 2.6, 2.742], [.046, .037, .021]), V(0, -1, .1), R, lambda n, m: "Brust"); teile.append(R)
    # Jagd: lange Krawatte, die flattert (eigene Knochen)
    J = Teil("Krawatte_jagd", "krawatte")
    q = np.linspace(0, 1, 110); z = 2.728 - .70 * q
    C = stapel([.012 + .020 * np.sin(q * 5), -.150 - .016 * np.sin(q * 9) - .020 * q, z], -1)
    br = np.interp(q, [0, .1, .86, .93, 1], [.015, .026, .058, .054, .001])
    b1 = ss(.38, .58, q)
    band(C, br, V(0, -1, .05), J, lambda n, m: verdoppeln({"Krawatte1": np.repeat(1 - b1, m), "Krawatte2": np.repeat(b1, m)}, 1)); teile.append(J)


def hose(teile, UVS=.21):
    T = Teil("Hose", "tweed")
    # Becken
    zt = np.linspace(0, 1, 70)[:, None]; a = np.linspace(0, 2 * np.pi, 140, endpoint=False)[None]
    z = 1.690 + .345 * zt
    sch = np.sqrt(np.clip(1 - (1 - np.clip(zt / .42, 0, 1)) ** 2, 0, 1)) * .97 + .03
    fa = lambda a, z: .003 * rausch3(stapel([np.sin(a) * 2.5, np.cos(a) * 2.5, z * 12], -1), 101) - .005 * np.abs(rausch3(stapel([np.sin(a) * 3, np.cos(a) * 3, z * 16 + np.abs(np.sin(a)) * 2], -1), 102)) * ss(1.95, 1.8, z)
    P = rumpf(a, z, .013, fa); m = stapel([0 * z, CY(z), z], -1); P = m + (P - m) * sch[..., None]
    UV = np.stack(np.broadcast_arrays(np.linspace(0, 7.5, 141)[None], z / UVS), -1).copy()
    v, f, uv = gitter(P, UV, True, dicke=.004, aussen=m); T.dazu(v, f, uv, verdoppeln(rumpf_w(z + 0 * a), 1))
    # Hosenschlitz-Naht
    zz = np.linspace(1.72, 1.975, 30); C = rumpf(np.full(30, .05) + .1 * ss(1.80, 1.72, zz), zz, .008, fa); T.dazu(*draht(C, .003, uvs=UVS), "Huefte")
    for s in (1, -1):
        X = SEITE[s]
        ach = spline([HUE[s] + V(-s * .012, .0, .05), HUE[s] + V(0, 0, -.05), HUE[s] + (KNI[s] - HUE[s]) * .5, KNI[s], KNI[s] + (KNO[s] - KNI[s]) * .5, V(s * .125, .030, .135)], 280)
        L = laenge(ach); lk = L[np.argmin(np.linalg.norm(ach - KNI[s], axis=1))]; le = L[-1]
        rx = pch([0, .06, .16, .40, lk, lk + .30, le - .1, le], [.045, .078, .093, .091, .080, .078, .084, .088])
        ry = pch([0, .06, .16, .40, lk, lk + .30, le - .1, le], [.055, .088, .103, .099, .084, .084, .092, .098])
        def falt(th, q):
            n3 = lambda kx, kz, sc, seed, sg=1.6: rausch3(np.stack(np.broadcast_arrays(np.cos(th) * kx + 7, np.sin(th) * kx + 7, q * kz + sc * np.cos(th)), -1), seed, sg)
            kn = np.exp(-((q - lk) / .12) ** 2); un = ss(le - .26, le - .02, q); ob = ss(.30, .05, q)
            d = .0060 * n3(1.8, 4.5, .4, 111 + s) - .0120 * np.abs(n3(2.6, 15, 1.1, 121 + s, 1.3)) * (.16 + .95 * kn + .6 * ob)
            d = d - .016 * un * np.abs(n3(1.9, 19, .9, 131 + s, 1.3)) + .010 * un * np.cos(2 * np.pi * (q + .010 * np.cos(th + s)) / .072)
            d = d + .0035 * (np.maximum(0, np.cos(th)) ** 40) * ss(.05, .2, q) * (1 - .6 * kn)        # Buegelfalte
            d = d - .012 * kn * (np.cos(th) < 0) * np.abs(np.cos(th)) * np.maximum(0, np.cos(2 * np.pi * (q - lk) / .052)) ** 1.5
            return d + .0012 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 9, np.sin(th) * 9, q * 40), -1), 5)
        l = np.linspace(0, le, 300); C = stapel([np.interp(l, L, ach[:, k]) for k in range(3)], -1)
        P, UV, ax, sl = rohr(C, rx(l), ry(l), V(0, -1, .01), 130, falt, UVS)
        th = np.linspace(0, 2 * np.pi, 130, endpoint=False)
        P[..., 2] += ss(le - .06, le, sl) * (.012 * np.cos(th) + .004 * rausch3(stapel([th * 3, 0 * th, 0 * th], -1), 141 + s) - .010 * np.clip(rausch3(stapel([th * 9, 0 * th, 0 * th], -1), 142 + s, 1.1), 0, 2))[None]
        o = ss(.20, .02, sl); k = ss(lk - .10, lk + .10, sl); br = np.broadcast_to
        w = {"Huefte": br(o * .8, P.shape[:2]), f"Oberschenkel.{X}": br((1 - .8 * o) * (1 - k), P.shape[:2]), f"Unterschenkel.{X}": br(k, P.shape[:2])}
        v, f, uv = gitter(P, UV, True, dicke=.0055, aussen=ax); T.dazu(v, f, uv, verdoppeln(w, 1))
    teile.append(T)


def guertel_glocke(teile):
    G = Teil("Guertel", "guertel"); M = Teil("Schnalle", "messing"); Gl = Teil("Schulglocke", "messing"); N = Teil("Guertelnaht", "garn")
    a = np.linspace(0, 2 * np.pi, 160, endpoint=False)[None]; t = np.linspace(-1, 1, 9)[:, None]
    zg = lambda a: 1.998 + .010 * np.cos(a) - .010 * np.exp(-((a - 5.55) / .3) ** 2)
    P = rumpf(a, zg(a) + t * .0215, .0195 + .0022 * np.sqrt(1 - .98 * t ** 2)); UV = np.stack(np.broadcast_arrays(np.linspace(0, 9, 161)[None], t * .2), -1).copy()
    v, f, uv = gitter(P, UV, True, dicke=.004, aussen=V(0, .02, 2.0)); G.dazu(v, f, uv, "Huefte")
    for o in (-.0165, .0165):
        for k in range(150):
            q = 2 * np.pi * (k + np.linspace(.1, .65, 4)) / 150; N.dazu(*draht(rumpf(q, zg(q) + o, .0220), .0009, nu=5, spitz=(.4, .4)), "Huefte")
    for aa in (.55, 1.25, -1.30, -.62, 2.2, -2.2):              # Schlaufen
        z = np.linspace(-.032, .032, 14)[:, None]; u = np.linspace(-.042, .042, 6)[None]; b = aa % (2 * np.pi)
        P = rumpf(b + u, zg(b) + z, .0250 - .008 * (np.abs(z) / .032) ** 6); v, f, uv = gitter(P, stapel([u * 2 + 0 * z, z * 6 + 0 * u], -1), dicke=.003, aussen=V(0, .02, 2.0)); G.dazu(v, f, uv, "Huefte")
    o = rumpf(np.array(.06), np.array(2.008), .0265); x, y, z = achsen(V(.10, -1, 0))
    def rrect(w, h, r, n=10):
        p = []
        for cx, cy, a0 in ((w - r, h - r, 0), (-w + r, h - r, 1), (-w + r, -h + r, 2), (w - r, -h + r, 3)):
            q = a0 * np.pi / 2 + np.linspace(0, np.pi / 2, n); p.append(np.c_[cx + r * np.cos(q), cy + r * np.sin(q)])
        p = np.concatenate(p); return np.r_[p, p[:1]]
    p = rrect(.036, .034, .011); C = o + p[:, :1] * x + p[:, 1:] * y
    v, f, uv = draht(C, .0046, z, 12); M.dazu(v, f, uv, "Huefte")
    C = o + np.linspace(-.036, .040, 20)[:, None] * x + (.0055 * np.sin(np.linspace(0, np.pi, 20)))[:, None] * z; M.dazu(*draht(C, .0030, nu=10, spitz=(1, .6)), "Huefte")
    M.dazu(*draht(o + x * .030 * np.array([[0], [0], [0]]) + y * np.array([[-.034], [0], [.034]]) - x * .002, .0036, nu=10), "Huefte")
    for s in range(5):                                          # Guertelloecher mit Oesen
        q = rumpf(np.array(.22 + .11 * s), np.array(2.007), .0230); xx, yy, zz = achsen(q - V(0, .02, 2.0)); v, f, uv = ring(.0036, .0011, matrix(q, xx, yy, zz), 16, 6); M.dazu(v, f, uv, "Huefte")
    # Karabinerring + Glocke
    h = K["Glocke"][0].copy(); h = rumpf(np.array(2 * np.pi - .40), np.array(1.985), .027)
    K["Glocke"] = (h + V(0, -.004, -.018), h + V(0, -.004, -.20), "Huefte")
    M.dazu(*ring(.0200, .0034, matrix(h + V(0, -.004, -.004), V(.35, .93, 0), V(0, 0, 1), V(.93, -.35, 0)), 36, 10), "Huefte")
    g = h + V(0, -.006, -.040)
    Gl.dazu(*ring(.0165, .0032, matrix(g, V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)), 36, 10, 1., 1.15), "Glocke")
    c = g + V(0, 0, -.020)
    prof = [(1e-4, 0), (.007, 0), (.0085, -.003), (.006, -.008), (.0065, -.012), (.016, -.016), (.027, -.022), (.0345, -.032), (.0375, -.046), (.0385, -.050), (.0378, -.053), (.0395, -.066), (.0425, -.083), (.0480, -.099), (.0490, -.102), (.0488, -.104), (.0560, -.117), (.0605, -.124), (.0610, -.129), (.0580, -.132), (.0540, -.128),
            (.0440, -.100), (.0370, -.070), (.0340, -.040), (.0240, -.026), (1e-4, -.022)]
    p = dichte_linie(prof, 130); P, UV = drehkoerper(p * [1.06, 1.12], 72); v, f, uv = gitter(P, UV, True)
    v2 = v + c; f = f[:, ::-1]; uv = uv[:, ::-1]; Gl.dazu(v2, f, uv, "Glocke")
    Gl.dazu(*draht(c + np.array([[0, 0, -.03], [0, .004, -.08], [0, .006, -.135]]), .0030, nu=8), "Glocke")
    P, UV = drehkoerper([(1e-4, .012), (.006, .010), (.0115, .004), (.012, -.002), (.008, -.010), (1e-4, -.012)], 24); v, f, uv = gitter(P, UV, True); Gl.dazu(v + c + V(0, .006, -.142), f[:, ::-1], uv[:, ::-1], "Glocke")
    teile += [G, M, Gl, N]


def schuhe(teile):
    O = Teil("Schuhe", "schuh"); So = Teil("Sohlen", "sohle"); La = Teil("Schnuersenkel", "senkel"); Oe = Teil("Oesen", "messing"); N = Teil("Schuhnaht", "garn")
    for s in (1, -1):
        X = SEITE[s]
        M = lambda p: stapel([s * (.128 + p[..., 0] + .07 * (-p[..., 1])), p[..., 1], p[..., 2]], -1)  # Fussspitzen leicht nach aussen
        # Laengsachse y: Ferse +.135 ... Spitze -.315
        y0, y1 = .135, -.318
        hw = pch([-.318, -.312, -.295, -.25, -.19, -.10, -.02, .06, .11, .130, .135], [.004, .030, .055, .077, .084, .076, .066, .064, .054, .030, .004])
        mx = pch([-.318, -.20, 0, .135], [.006, .010, .004, 0])
        ho = pch([-.318, -.310, -.285, -.235, -.19, -.13, -.07, -.03, .02, .08, .125, .135], [.046, .072, .098, .108, .112, .134, .165, .185, .190, .186, .176, .150])
        y = np.r_[np.linspace(y1, y1 + .05, 26)[:-1], np.linspace(y1 + .05, y0 - .03, 90)[:-1], np.linspace(y0 - .03, y0, 16)][:, None]
        t = np.linspace(-1, 1, 64)[None]
        w, h, m = hw(y), ho(y), mx(y); zb = .030
        ph = t * np.pi / 2 * 1.16; e = .74
        sx = np.sign(np.sin(ph)) * np.abs(np.sin(ph)) ** e; cz = np.cos(ph)
        x = m + w * sx * (1 - .10 * np.clip(-cz, 0, 1)); hz = np.where(cz > 0, np.abs(cz) ** e, cz * .3)
        z = zb + .018 + (h - zb - .018) * hz
        # Gehfalten, Zehenkappe, Beulen
        fd = -.0055 * np.abs(rausch3(stapel([x * 14 + 3, y * 55 + 6 * np.abs(x) * 10 + 0 * x, 0 * x + s], -1), 151, 1.2)) * np.exp(-((y + .165) / .050) ** 2)
        kap = -.0032 * np.exp(-((y + .222 + .9 * (x - m) ** 2 * 6) / .0030) ** 2) + .0022 * ss(-.222, -.226, y + 5.4 * (x - m) ** 2)
        beu = .0035 * rausch3(stapel([x * 15, y * 15 + 0 * x, z * 15 + 5 * s], -1), 152)
        P = np.stack(np.broadcast_arrays(x, y + 0 * x, z), -1); Nn = gradn(P, False)
        if np.sum(Nn * (P - V(0, -.08, .05))) < 0: Nn = -Nn
        P = P + Nn * (fd + kap + beu)[..., None]; P[..., 2] = np.maximum(P[..., 2], zb - .004)
        Pw = M(P)
        wz = ss(-.13, -.20, P[..., 1]); wt = {f"Fuss.{X}": 1 - wz, f"Zehen.{X}": wz}
        v, f, uv = gitter(Pw, stapel([t * .14 / .2 + 0 * y, y / .2 + 0 * t], -1), aussen=M(V(0, -.09, .05))); O.dazu(v, f, uv, {k: q.ravel() for k, q in wt.items()})
        # Schaft
        C = M(stapel([0 * np.linspace(0, 1, 24), np.linspace(.030, .036, 24), np.linspace(.135, .255, 24)], -1)); P2, UV, ax, sl = rohr(C, np.linspace(.066, .060, 24), np.linspace(.088, .070, 24), V(0, -1, 0), 56, lambda th, q: .003 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 3, np.sin(th) * 3, q * 30), -1), 153) + .004 * np.exp(-((q - .115) / .006) ** 2), .2)
        v, f, uv = gitter(P2, UV, True, dicke=.006, aussen=ax); O.dazu(v, f, uv, f"Fuss.{X}")
        # Rahmen + Sohle + Absatz
        th = np.linspace(0, 1, 120)
        yy = y1 - .010 + (y0 + .008 - y1 + .010) * (.5 - .5 * np.cos(np.pi * th))
        yq = y1 + (yy - yy.min()) / (yy.max() - yy.min()) * (y0 - y1)
        def umr(z, o):
            w = hw(yq) ; r = np.c_[mx(yy) + w + o * np.sin(np.pi * th) ** .3, yy]; l = np.c_[mx(yy) - w - o * np.sin(np.pi * th) ** .3, yy]
            q = np.r_[r, l[::-1][1:-1]]; return np.c_[q, np.full(len(q), z)]
        ri = [umr(.040, -.010), umr(.0400, .0105), umr(.0385, .0125), umr(.033, .0125), umr(.0315, .0108), umr(.0300, .0108), umr(.0285, .0128), umr(.014, .0120), umr(.0125, .0100), umr(.0125, -.03)]
        R = np.stack(ri); R[..., 2] += .020 * ss(-.24, -.33, R[..., 1]) + .0012 * rausch3(R * 30, 154)
        # Absatz: hinten bis zum Boden
        ab = ss(-.005, .005, R[..., 1]); R[-3:, :, 2] = R[-3:, :, 2] * (1 - ab[-3:]) + .0005 * ab[-3:]
        Rw = M(R); wz = ss(-.13, -.20, R[..., 1]); v, f, uv = gitter(Rw, stapel([np.broadcast_to(np.linspace(0, 6, R.shape[1] + 1)[None], (len(ri), R.shape[1] + 1)), np.broadcast_to(np.arange(len(ri))[:, None] * .06, (len(ri), R.shape[1] + 1))], -1), True, aussen=M(V(0, -.09, .025)))
        So.dazu(v, f, uv, {f"Fuss.{X}": (1 - wz).ravel(), f"Zehen.{X}": wz.ravel()})
        B_ = R[-1]; Z = np.array([[0, -.09, .014]]); nb = len(B_); vb = np.r_[M(B_), M(Z)]; fb = stapel([np.arange(nb), (np.arange(nb) + 1) % nb, np.full(nb, nb), np.full(nb, nb)], 1)[:, :3]
        wzb = np.r_[wz[-1], .3]; So.dazu(vb, np.c_[fb, fb[:, 2]], stapel([vb[fb][..., :2] * 5, ] * 1)[0][:, [0, 1, 2, 2]], {f"Fuss.{X}": 1 - wzb, f"Zehen.{X}": wzb})
        # Rahmennaht
        q = umr(.0408, .0065); q = np.r_[q, q[:1]]; q = dichte_linie(q, 481); q[:, 2] += .020 * ss(-.24, -.33, q[:, 1])
        for k in range(0, 480, 4):
            c = M(q[k:k + 3] + np.array([[0, 0, -.0003], [0, 0, .0009], [0, 0, -.0003]])); ww = float(ss(-.13, -.20, q[k, 1])); v, f, uv = draht(c, .0012, nu=5); N.dazu(v, f, uv, {f"Fuss.{X}": np.full(len(v), 1 - ww), f"Zehen.{X}": np.full(len(v), ww)})
        # Zunge, Oesen, Senkel
        top = lambda yy, xx: V(mx(yy) + xx, yy, 0) + V(0, 0, zb + .018 + (ho(yy) - zb - .018) * np.cos(np.arcsin(np.clip(abs(xx) / hw(yy), 0, 1) ** (1 / e))) ** e + .004)
        ys = np.linspace(-.125, -.030, 5); rng = np.random.default_rng(7 + s)
        for yk in ys:
            for sg in (-1, 1):
                p = top(yk, sg * .026); n_ = norm(V(sg * .35, -.55, 1)); xx, yy_, zz = achsen(n_); v, f, uv = ring(.0052, .0017, matrix(M(p), *(M(V(0, 0, 0) + q)[...] - M(V(0, 0, 0)) for q in (xx, yy_, zz))), 18, 8); Oe.dazu(v, f, uv, f"Fuss.{X}")
        fl = lambda C, r=.0030: La.dazu(*draht(M(np.asarray(C)), r, V(0, 0, 1), 8, .03, (.7, .7)), f"Fuss.{X}")
        for i in range(5):
            a, b = top(ys[i], -.026), top(ys[i], .026); mi = top(ys[i], 0) + V(0, 0, .003); fl(spline([a, a * .5 + mi * .5 + V(0, 0, .004), mi, b * .5 + mi * .5 + V(0, 0, .004), b], 18))
            if i < 4:
                for sg in (-1, 1):
                    a, b = top(ys[i], sg * .026), top(ys[i + 1], -sg * .026); mi = top((ys[i] + ys[i + 1]) / 2, 0) + V(0, 0, .005 + .002 * sg); fl(spline([a, mi, b], 16))
        kn = top(ys[0] + .085, 0) + V(0, -.006, .006)
        fl(spline([kn + V(-.008, 0, 0), kn + V(0, -.004, .006), kn + V(.008, 0, 0)], 12), .0052)
        for sg in (-1, 1):
            fl(spline([kn, kn + V(sg * .025, -.012, .014), kn + V(sg * .052, -.030, .002), kn + V(sg * .050, -.040, -.012), kn + V(sg * .022, -.018, .002), kn], 36))
            e_ = top(-.16, sg * .05); fl(spline([kn, kn + V(sg * .020, -.030, .004), e_ + V(0, .01, .012), e_ + V(sg * .018, -.02, -.012)], 30))
    teile += [O, So, La, Oe, N]


# ================================================================= Haende
def haende(teile, h=.0021):
    H = Teil("Haende", "haut"); Kr = Teil("Kreidefinger", "kreide")
    rng = np.random.default_rng(3)
    for s in (1, -1):
        X = SEITE[s]; D, B, T = HAND[s]
        loc = lambda p: stapel([(p - HG[s]) @ T, (p - HG[s]) @ D, (p - HG[s]) @ B], -1)
        G = {fn: np.array([loc(p) for p in GEL[s, fn]]) for fn in FING}
        segs = []
        def sdf(p):
            p = p.astype(np.float32)
            # Arm + Handgelenk
            e = np.array([1., 1., 1.25], np.float32)
            d = kapsel(p * e, V(.0, -.26, 0) * e, V(0, -.02, 0) * e, .040, .0345)
            d = smin(d, kapsel(p * e, V(-.016, -.030, .006) * e, V(-.016, -.020, .006) * e, .0235, .0235), .012)     # Ellenknoechel
            d = smin(d, kapsel(p * e, V(.014, -.03, 0) * e, V(.030, .085, -.004) * e, .030, .0290), .030)
            d = smin(d, kapsel(p * e, V(-.012, -.02, 0) * e, V(-.030, .10, -.002) * e, .029, .0270), .030)
            d = smin(d, kapsel(p * e, V(0, .04, -.002) * e, V(0, .150, .002) * e, .034, .0275), .025)
            for fn in FING:
                g = G[fn]; r = FING[fn][3]
                if fn != "Daumen":
                    a = V(g[0][0] * .42, .045, .004)
                    d = smin(d, kapsel(p * e, a * e, g[0] * e, .0200, r * 1.12), .016)
                    d = smin(d, kapsel(p, a + V(0, .01, .0150), g[0] + V(0, -.006, .0095), .0040, .0052), .010)       # Strecksehne
                else:
                    d = smin(d, kapsel(p, V(.018, .030, -.008), g[0], .027, r * 1.12), .022)
            f = None
            for fn in FING:
                g = G[fn]; r = FING[fn][3]
                m = (g[0] + g[1]) / 2
                q = kapsel(p, g[0], m, r * 1.02, r * .84); q = smin(q, kapsel(p, m, g[1], r * .84, r * .92), .006)
                m = (g[1] + g[2]) / 2
                q = smin(q, kapsel(p, g[1], m, r * .92, r * .76), .006); q = smin(q, kapsel(p, m, g[2], r * .76, r * .84), .006)
                ek = g[2] + (g[3] - g[2]) * .20
                q = smin(q, kapsel(p, g[2], ek, r * .84, r * .80), .005)
                for k, rr in ((0, 1.10), (1, 1.10), (2, .98)):                       # Knoechel
                    q = smin(q, np.linalg.norm((p - g[k] - V(0, 0, r * .30)) , axis=-1) - r * rr * .86, .0075)
                for k in (1, 2):                                                     # Gelenkfalten
                    ax = norm(g[k + 1] - g[k - 1]).astype(np.float32); tt = (p - g[k]) @ ax; na = np.exp(-(np.linalg.norm(p - g[k], axis=-1) / (r * 1.6)) ** 4)
                    q = q + .0012 * na * (np.exp(-((tt - .0052) / .0011) ** 2) + np.exp(-((tt + .0052) / .0011) ** 2) + 1.2 * np.exp(-(tt / .0011) ** 2) + .7 * np.exp(-((tt + .010) / .0011) ** 2) + .7 * np.exp(-((tt - .010) / .0011) ** 2))
                f = q if f is None else np.minimum(f, q) if fn != "Daumen" else np.minimum(f, q)
            d = smin(d, f, .0095)
            # Adern und trockene Haut
            d = d + (-.0016 * np.exp(-(rausch3(stapel([p[..., 0] * 38 + 9, p[..., 1] * 14 + 9, 0 * p[..., 0] + 4 * s], -1), 161) / .13) ** 2) * ss(.006, .020, p[..., 2]) * ss(.17, .12, p[..., 1])).astype(np.float32)
            return d
        al = np.concatenate([G[fn][:3] for fn in FING] + [stapel([G[fn][2] + (G[fn][3] - G[fn][2]) * .3 for fn in FING])])
        mi = np.minimum(al.min(0), V(-.045, -.15, -.045)) - .024; ma = np.maximum(al.max(0), V(.045, 0, .04)) + .024
        v, f = marschieren(sdf, mi, ma, h)
        v = v + 0.
        uvl = wuerfel_uv(v, f, .16)
        # Gewichte: naechster Fingerknochen, weich an Gelenken
        d_h = np.full(len(v), 1e9); W = {}
        ds = []; namen = []
        for fn in FING:
            g = G[fn]
            for k in range(3): ds.append(kapsel(v.astype(np.float32), g[k], g[k + 1], 0, 0)); namen.append(f"{fn}{k + 1}.{X}")
            
        ds = np.array(ds); fi = ds.reshape(5, 3, -1).min(1).argmin(0)
        ww = np.zeros((15, len(v)))
        for i, fn in enumerate(FING):
            g = G[fn]; m = fi == i; p = v[m]
            a0 = norm(g[1] - g[0]); t0 = (p - g[0]) @ a0; t1 = (p - g[1]) @ norm(g[2] - g[0]); t2 = (p - g[2]) @ norm(g[3] - g[1])
            b0 = ss(-.014, .014, t0) if fn != "Daumen" else ss(-.030, .022, t0); b1 = ss(-.012, .012, t1); b2 = ss(-.010, .010, t2)
            ww[i * 3][m] = b0 * (1 - b1); ww[i * 3 + 1][m] = b0 * b1 * (1 - b2); ww[i * 3 + 2][m] = b0 * b1 * b2
        for n_, q in zip(namen, ww): W[n_] = q
        re = 1 - ww.sum(0); ua = ss(.020, -.035, v[:, 1]); W[f"Hand.{X}"] = re * (1 - ua); W[f"Unterarm.{X}"] = re * ua
        vw = HG[s] + v[:, :1] * T + v[:, 1:2] * D + v[:, 2:] * B
        if np.linalg.det(stapel([T, D, B])) < 0: f = f[:, ::-1]; uvl = uvl[:, ::-1]
        H.dazu(vw, f, uvl, W)
        # Kreidefinger: lang, spitz, mit abgenutzter Schraege
        for i, fn in enumerate(FING):
            p2, p3 = GEL[s, fn][2:]; r = FING[fn][3]; ax = norm(p3 - p2)
            q = np.linspace(.085, 1, 46); q = np.r_[q, 1.006]; C = p2 + (p3 - p2) * q[:, None]
            C = C - B * (.010 * ss(.3, 1, q) ** 2)[:, None] * (fn != "Daumen")
            rr = r * np.interp(q, [.085, .17, .24, .55, .85, .97, 1, 1.006], [.60, .80, .80, .62, .33, .17, .09, .001])
            sd = 170 + i * 2 + (s > 0)
            fa = lambda th, l: .0011 * rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 1.5 + 3, np.sin(th) * 1.5 + 3, l * 45), -1), sd) * ss(0, .03, l) - .0016 * np.clip(rausch3(np.stack(np.broadcast_arrays(np.cos(th) * 3 + 3, np.sin(th) * 3 + 3, l * 90), -1), sd + 30, 1.2) - 1.1, 0, 1) * ss(.02, .05, l)
            P, UV, axx, sl = rohr(C, rr, rr, B, 40, lambda th, l: fa(th, l) * np.minimum(1, rr[:, None] / .006), .10)
            v, f, uv = gitter(P, UV, True, aussen=axx); Kr.dazu(v, f, uv, f"{fn}3.{X}")
    teile += [H, Kr]


# ================================================================= Tafelkopf
KN = norm(V(0, -1, -.06))                          # Blickrichtung der Tafel (leicht nach unten)
KH = norm(V(0, -.06, 1.)); KX = V(1, 0, 0)


def kopfwelt(p):
    """Tafel-Koordinaten: x quer, y hoch (0..0.69), t Tiefe (+ = nach vorn). Unten schmaler."""
    p = np.asarray(p, float); x = p[..., 0] * (.875 + .125 * p[..., 1] / .69)
    return TAFEL + x[..., None] * KX + p[..., 1:2] * KH + p[..., 2:] * KN


def tafelkopf(teile, aus):
    from gesicht import AUSDRUECKE
    B2, H2 = .23, .69
    for art in AUSDRUECKE:
        h = np.load(f"{TEX}/gesicht_{art}_hoehe.npy"); ny, nx = h.shape
        st = 2; h = h[::st, ::st]; ny, nx = h.shape
        x = np.linspace(-B2, B2, nx); y = np.linspace(H2, 0, ny); X_, Y_ = np.meshgrid(x, y)
        P = kopfwelt(stapel([X_, Y_, h], -1))
        T = Teil(f"Gesicht_{art}", f"gesicht_{art}")
        v, f, uv = gitter(P, np.stack(np.meshgrid(np.linspace(0, 1, nx), np.linspace(1, 0, ny)), -1), aussen=TAFEL + V(0, .5, .35)); T.dazu(v, f, uv, "Kopf"); teile.append(T)
    R = Teil("Tafelrahmen", "holz"); M = Teil("Beschlaege", "messing"); Rw = Teil("Tafelrueckseite", "holz"); Sr = Teil("Nieten", "messing")
    bw, tv, th_ = .036, .020, -.052                     # Leistenbreite, Vorder- und Hintertiefe
    def leiste(a, b, innen, seed, bruch=(0, 0), dreh=0.):
        """Leiste von a nach b (Tafelkoordinaten xy), 'innen' zeigt zur Tafelmitte."""
        a, b, i_ = V(*a), V(*b), V(*innen); L = np.linalg.norm(b - a); n = int(L / .0045)
        q = np.linspace(0, 1, n)[:, None]; m = 44; ph = np.linspace(0, 2 * np.pi, m, endpoint=False)[None]; e = .22
        cu = np.sign(np.cos(ph)) * np.abs(np.cos(ph)) ** e; cv = np.sign(np.sin(ph)) * np.abs(np.sin(ph)) ** e
        r = 1 / np.maximum(1e-6, (np.abs(cu) ** 8 + np.abs(cv) ** 8) ** (1 / 8)); cu, cv = cu * r, cv * r
        quer = cu * bw / 2; tief = (tv + th_) / 2 + cv * (tv - th_) / 2
        # Absatz zur Tafel hin, Schrammen
        tief = np.where((cu < -.55) & (cv > 0), tief - .007 * ss(-.55, -.9, cu), tief)
        l = q * L
        g = rausch3(np.stack(np.broadcast_arrays(l * 26 + seed, quer * 70, tief * 70), -1), 181); g2 = rausch3(np.stack(np.broadcast_arrays(l * 9 + seed, quer * 260, tief * 260), -1), 182, 1.2)
        w = .0013 * g - .0016 * np.clip(g2 - .6, 0, 2) - .0050 * np.clip(rausch3(np.stack(np.broadcast_arrays(l * 30 + seed, quer * 40, tief * 40), -1), 183) - 1.35, 0, 1)
        quer = quer + w * cu; tief = tief + w * cv
        # Bruchenden gesplittert
        zk = lambda sd: .5 * rausch3(np.stack(np.broadcast_arrays(quer * 330 + sd, tief * 120, 0 * l), -1), 184, 1.1) + .5 * rausch3(np.stack(np.broadcast_arrays(quer * 120 + sd, tief * 60, 0 * l), -1), 185)
        ll = l.copy() + 0 * quer
        if bruch[0]: ll = ll + ss(.05, 0, l) * (.016 * zk(seed))
        if bruch[1]: ll = ll + ss(L - .05, L, l) * (.016 * zk(seed + 9))
        d = (b - a) / L; aus = -i_
        xy = a + ll[..., None] * d + quer[..., None] * aus + (dreh * (l - L * bruch[0] * 0) * (1 if bruch[1] else 0))[..., None] * aus
        # Gehrung
        P = kopfwelt(np.concatenate([xy, tief[..., None]], -1))
        C = kopfwelt(np.concatenate([a + l * d, 0 * l + (tv + th_) / 2], -1))[:, None]
        per = np.linspace(0, 2 * (bw + tv - th_), m + 1)[None]
        v, f, uv = gitter(P, np.stack(np.broadcast_arrays(l / .22 + seed * .37, per / .22), -1).copy(), True, aussen=C); R.dazu(v, f, uv, "Kopf")
        for e_, (pp, cc) in enumerate(((P[0], C[0, 0]), (P[-1], C[-1, 0]))):
            vv = np.r_[pp, [pp.mean(0) + (0)]]; kk = np.arange(m); ff = stapel([kk, (kk + 1) % m, np.full(m, m), np.full(m, m)], 1)
            if e_ == 0: ff = ff[:, ::-1]
            nn = np.cross(vv[ff[0, 1]] - vv[ff[0, 0]], vv[ff[0, 2]] - vv[ff[0, 0]])
            R.dazu(vv, ff, vv[ff][..., [0, 2]] / .1, "Kopf")
    o = bw / 2 - .004; x1, y1 = B2 + o, H2 + o
    leiste((-x1, -o - .018 + .0), (-x1, y1 + bw / 2), (1, 0), 1)                                 # links
    leiste((x1, -o - .018), (x1, .527), (-1, 0), 2, (0, 1), .000)                                 # rechts unten
    leiste((x1 + .002, .541), (x1 - .001, y1 + bw / 2), (-1, 0), 3, (1, 0))                       # rechts oben, gebrochen
    leiste((-x1, y1), (.060, y1 - .002), (0, -1), 4, (0, 1))                                      # oben links
    leiste((.078, y1 + .003), (x1, y1), (0, -1), 5, (1, 0))                                       # oben rechts
    leiste((-x1, -o), (x1, -o), (0, 1), 6)
    # Splitter an den Bruchstellen
    rng = np.random.default_rng(8)
    for cx, cy, dx, dy in ((.069, y1, 1, 0), (x1, .534, 0, 1)):
        for _ in range(46):
            sg = rng.choice([-1, 1]); q = rng.uniform(-.5, .5) * bw * .9; t = rng.uniform(th_, tv)
            b0 = np.array([cx + dx * sg * .012 + dy * q, cy + dy * sg * .012 + dx * q, t]); le = rng.uniform(.006, .020)
            e = b0 + np.array([-dx * sg * le, -dy * sg * le, rng.normal(0, .004)]) + rng.normal(0, .0025, 3)
            R.dazu(*draht(kopfwelt(stapel([b0, (b0 + e) / 2 + rng.normal(0, .0008, 3), e])), rng.uniform(.0010, .0026), nu=5, spitz=(1, .05)), "Kopf")
    # Rueckseite: drei alte Bretter
    for k in range(3):
        a = -B2 + k * 2 * B2 / 3; v, f, uv = rundbox((a + .0015, .0, -.050), (a + 2 * B2 / 3 - .0015, H2, -.030), .004, (10, 50, 2), .0012, 190 + k)
        Rw.dazu(kopfwelt(v), f, uv / .3 + k * .31, "Kopf")
    for yy in (.16, .53):
        v, f, uv = rundbox((-B2 - .01, yy - .028, -.066), (B2 + .01, yy + .028, -.048), .004, (40, 8, 2), .0012, 195); Rw.dazu(kopfwelt(v), f, uv / .3, "Kopf")
        for xx in (-.19, -.03, .03, .19):
            p = kopfwelt(V(xx, yy, -.067)); v, f, uv = knopf(p, -KN, .0075); Sr.dazu(v, f, uv, "Kopf")
    # Messingecken
    from skimage.draw import polygon as poly
    def ecke(sx, oben, gr):
        n = 110; L = gr; u = np.linspace(-.006, L, n); U, W_ = np.meshgrid(u, u)
        b = bw + .012
        # L-Form mit geschwungener Innenkante
        d1 = np.maximum(np.maximum(U - L, W_ - L), 0) * 0 + np.minimum(W_ - b, U - b)
        bog = np.hypot(U - b - .030, W_ - b - .030) - .030
        inn = np.where((U < b + .030) & (W_ < b + .030) & (U > b) & (W_ > b), -bog, np.minimum(U - b, W_ - b))
        inn = np.maximum(inn, np.maximum(U, W_) - L + .002)
        inn = np.maximum(inn, .010 - (L - np.maximum(U, W_)) - np.maximum(0, .006 - np.abs(np.minimum(U, W_) - b + .004)) * 0 - .012)
        ok = inn < 0
        rand = np.clip(-inn / .004, 0, 1); auss = np.minimum(U + .006, W_ + .006); rand2 = np.clip(auss / .005, 0, 1)
        t = tv + .0012 + .0042 * np.sin(rand * np.pi / 2) * np.sin(rand2 * np.pi / 2) + .0006 * rausch3(stapel([U * 60, W_ * 60, 0 * U + sx], -1), 199)
        cx = sx * (x1 + bw / 2); cy = (y1 + bw / 2) if oben else (-o - bw / 2)
        P = kopfwelt(stapel([cx - sx * U, cy - W_ if oben else cy + W_, t], -1)); N_ = gradn(P, False)
        fl = np.sum(N_ * KN) < 0
        i, j = np.nonzero(ok[:-1, :-1] & ok[1:, :-1] & ok[:-1, 1:] & ok[1:, 1:]); F = stapel([i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j], 1)
        if fl: F = F[:, ::-1]
        uv = stapel([U, W_], -1).reshape(-1, 2)[F] / .2
        be = np.unique(F); mp = -np.ones(n * n, int); mp[be] = np.arange(len(be)); v0 = P.reshape(-1, 3)[be]; F = mp[F]; kk = len(be)
        # Dicke: Randkanten nach hinten ziehen
        ed = np.concatenate([F[:, [a, (a + 1) % 4]] for a in range(4)]); key = {}
        es = set(map(tuple, ed)); rd = np.array([e for e in es if (e[1], e[0]) not in es])
        v = np.r_[v0, v0 - KN * .0075]; f2 = stapel([rd[:, 1], rd[:, 0], rd[:, 0] + kk, rd[:, 1] + kk], 1)
        M.dazu(v, np.r_[F, f2], np.r_[uv, np.zeros((len(f2), 4, 2)) + .3], "Kopf")
        # Seitenblech um die Kante
        for hor in (0, 1):
            le = np.linspace(0, L - .004, 30)[:, None]; ti = np.linspace(tv + .0035, th_ - .002, 14)[None]; ab = .0045
            if hor: q = np.stack(np.broadcast_arrays(cx - sx * le, cy + (ab if oben else -ab), ti), -1)
            else: q = np.stack(np.broadcast_arrays(cx + sx * ab, (cy - le) if oben else cy + le, ti), -1)
            v, f, uv = gitter(kopfwelt(q), np.stack(np.broadcast_arrays(le / .2, ti / .2), -1).copy(), dicke=.003, aussen=kopfwelt(V(0, .345, 0))); M.dazu(v, f, uv, "Kopf")
        r0 = .0074 if oben else .005
        for a, b_, r in ((bw * .55, bw * .55, r0), (L - .018, bw * .5, r0 * .72), (bw * .5, L - .018, r0 * .72)):
            p = kopfwelt(V(cx - sx * a, cy - b_ if oben else cy + b_, tv + .0052)); th = np.linspace(0, np.pi / 2, 9)
            P, UV = drehkoerper(np.c_[np.r_[1.12 * r, r * np.cos(th)], np.r_[0, .15 * r + .62 * r * np.sin(th)]][::-1] + [1e-4, 0], 24); v, f, uv = gitter(P, UV, True, aussen=V(0, 0, -.01)); Sr.dazu(v @ stapel([KX, KH, KN]) + p, f, uv, "Kopf")
    ecke(-1, 1, .102); ecke(1, 1, .102); ecke(-1, 0, .060); ecke(1, 0, .060)
    teile += [R, Rw, M, Sr]


def haare(teile, fein=True):
    """Zerzauster, dunkelbrauner Schopf in Buescheln, Kreidestaub in den Spitzen."""
    T = Teil("Haare", "haar"); rng = np.random.default_rng(12)
    top = .69 + .018 + .012
    nb = 250 if fein else 130; ns = 42 if fein else 7; m = 9; nu = 3
    vs, fs, us = [], [], []; k = 0
    for b in range(nb):
        q = rng.random(); x = -.245 + .375 * q; t = rng.uniform(-.050, .014)
        # Kammrichtung: links nach links, Mitte hoch, rechts nach rechts; vorn faellt ueber die Leiste
        xr = (x + .035) / .21
        H_ = .165 * (1 - .50 * abs(xr) ** 1.6) * rng.uniform(.55, 1.20)
        vorn_ = (t > -.008) and rng.random() < .42
        d = np.array([1.05 * xr + rng.normal(-.05, .28), 1.0, .30 * (t + .018) / .03 + rng.normal(0, .25)]); d /= np.linalg.norm(d)
        kr = np.array([.55 * xr + rng.normal(0, .25), -.25 - .2 * abs(xr), rng.normal(.15, .25)])
        if vorn_:
            d = np.array([.5 * xr + rng.normal(0, .35), .45, .95]); d /= np.linalg.norm(d); kr = np.array([rng.normal(0, .3), -1.5, .15]); H_ *= .72
        sp = np.array([x, top, t]) + H_ * d + H_ * .45 * kr
        nn = ns if rng.random() > .12 else ns // 3
        w = np.array([x, top - .008, t]) + np.c_[rng.normal(0, .0145, nn), np.zeros(nn), rng.normal(0, .0095, nn)]
        w[:, 2] = np.clip(w[:, 2], -.056, .020); w[:, 0] = np.clip(w[:, 0], -.262, .150)
        e = sp + rng.normal(0, .0034, (nn, 3)) + (rng.random((nn, 1)) < .09) * rng.normal(0, .026, (nn, 3))
        mi = w + H_ * d * .58 + rng.normal(0, .0050, (nn, 3))
        s = np.linspace(0, 1, m)[:, None, None]
        L = (1 - s) ** 2 * w + 2 * s * (1 - s) * mi + s * s * e
        L = kopfwelt(L + .0016 * np.sin(s * rng.uniform(4, 9) + rng.uniform(0, 6, (1, nn, 1))) * s)      # [m, nn, 3]
        tg = norm(np.gradient(L, axis=0)); a = norm(np.cross(tg, V(.3, .5, .2) + rng.normal(0, .1, 3))); c = np.cross(tg, a)
        r = (rng.uniform(.0007, .00135, (1, nn)) if fein else rng.uniform(.0022, .0036, (1, nn))) * np.interp(s[:, :, 0], [0, .5, 1], [1, .85, .12])
        ph = np.arange(nu) * 2 * np.pi / nu
        P = L[:, :, None] + r[..., None, None] * (a[:, :, None] * np.cos(ph)[None, None, :, None] + c[:, :, None] * np.sin(ph)[None, None, :, None])
        P = P.transpose(1, 0, 2, 3)                                # nn, m, nu, 3
        i, j, l = np.meshgrid(np.arange(nn), np.arange(m - 1), np.arange(nu), indexing="ij"); i, j, l = i.ravel(), j.ravel(), l.ravel(); l2 = (l + 1) % nu
        id_ = lambda j, l: i * m * nu + j * nu + l
        fs.append(stapel([id_(j, l), id_(j, l2), id_(j + 1, l2), id_(j + 1, l)], 1) + k); vs.append(P.reshape(-1, 3)); k += P.size // 3
        u0 = rng.random(nn)[i]; v0, v1 = j / (m - 1) * .98 + .01, (j + 1) / (m - 1) * .98 + .01
        us.append(stapel([stapel([u0, v0], -1), stapel([u0, v0], -1), stapel([u0, v1], -1), stapel([u0, v1], -1)], 1))
    T.dazu(np.concatenate(vs), np.concatenate(fs), np.concatenate(us), "Kopf")
    # Filzkappe unter den Haaren, damit nichts durchscheint
    x = np.linspace(-.252, .140, 60)[:, None]; ph = np.linspace(0, np.pi, 20)[None]
    hz = .022 * np.sin(ph) * np.sqrt(np.clip(1 - ((x + .056) / .200) ** 4, 0, 1)); P = kopfwelt(np.stack(np.broadcast_arrays(x, top - .008 + hz, -.018 + .036 * np.cos(ph)), -1))
    v, f, uv = gitter(P, np.zeros((60, 20, 2)) + [.3, .02], aussen=kopfwelt(V(0, .60, -.018))); T.dazu(v, f, uv, "Kopf")
    teile.append(T)


# ================================================================= Klassenbuch (eigene Koordinaten; x Breite, y Hoehe, z Dicke)
BB, BH, BD = .300, .425, .072


def klassenbuch(teile):
    D = Teil("Klassenbuch", "buch"); E = Teil("Klassenbuch_Deckel", "einband"); S_ = Teil("Klassenbuch_Seiten", "papier"); G = Teil("Lesebaendchen", "krawatte")
    for sg in (-1, 1):
        v, f, uv = rundbox((-BB / 2, -BH / 2, -.0035), (BB / 2, BH / 2, .0035), .0025, (30, 40, 1), .0007, 201 + sg); v = v + V(0, 0, sg * (BD / 2 - .0035))
        m = np.zeros(len(f), bool); nrm = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); m = (nrm[:, 2] * sg > .6 * np.linalg.norm(nrm, axis=1))
        q = v[f] ; u2 = stapel([sg * q[..., 0] / BB + .5, q[..., 1] / BH + .5], -1)
        D.dazu(v, f[~m], uv[~m] / .2, "Buch"); E.dazu(v, f[m], u2[m], "Buch")
    # Ruecken mit Buenden
    y = np.linspace(-BH / 2, BH / 2, 120)[:, None]; ph = np.linspace(np.pi / 2, 3 * np.pi / 2, 30)[None]
    bu = sum(.0042 * np.exp(-((y - c) / .0065) ** 4) for c in (-.15, -.075, 0, .075, .15))
    P = np.stack(np.broadcast_arrays(-BB / 2 + .006 + (.024 + bu) * np.cos(ph), y, (BD / 2 + bu * .2) * np.sin(ph)), -1); v, f, uv = gitter(P, np.stack(np.broadcast_arrays(ph * .18, y / .2), -1).copy(), dicke=.003, aussen=V(-BB / 2 + .03, 0, 0)); D.dazu(v, f, uv, "Buch")
    # Seitenblock: gewellt
    def seite(P, uv, c): v, f, u = gitter(P, uv, aussen=c); S_.dazu(v, f, u, "Buch")
    hz = BD / 2 - .0075; xr = BB / 2 - .011; yr = BH / 2 - .010; z = np.linspace(-hz, hz, 60)[:, None]
    w = lambda a, z: .0022 * rausch3(np.stack(np.broadcast_arrays(a * 6, z * 260, 0 * z), -1), 205, 1.2) - .006 * (1 - (z / hz) ** 2)
    y = np.linspace(-yr, yr, 60)[None]; seite(np.stack(np.broadcast_arrays(xr + w(y, z), y, z), -1), np.stack(np.broadcast_arrays(y * 2, z / .072 * .55), -1).copy(), V(0, 0, 0))
    x = np.linspace(-BB / 2 + .005, xr - .002, 50)[None]
    for sg in (-1, 1): seite(np.stack(np.broadcast_arrays(x, sg * (yr + .3 * w(x, z)), z), -1), np.stack(np.broadcast_arrays(x * 2, z / .072 * .55), -1).copy(), V(0, 0, 0))
    C = spline([V(-.10, -yr + .01, .004), V(-.095, -yr - .02, .006), V(-.085, -yr - .07, .010), V(-.095, -yr - .12, .004)], 30)
    T_, A, B_ = rahmen(C, V(0, 0, 1)); q = np.linspace(-1, 1, 5)[None]; P = C[:, None] + B_[:, None] * (q * .006)[..., None]; v, f, uv = gitter(P, np.stack(np.broadcast_arrays(q * .05, np.linspace(0, 1, 30)[:, None]), -1).copy(), dicke=.0012); G.dazu(v, f, uv, "Buch")
    teile += [D, E, S_, G]


def _bau(a):
    n, arg = a if isinstance(a, tuple) else (a, ...); t = []
    globals()[n](t) if arg is ... else globals()[n](t, arg)
    return t, ({"Glocke": K["Glocke"]} if n == "guertel_glocke" else {})


def alles(tex, fein=True):
    global TEX
    TEX = tex; t = []
    from concurrent.futures import ProcessPoolExecutor
    from multiprocessing import get_context
    with ProcessPoolExecutor(4, mp_context=get_context('fork')) as ex:
        for te, k in ex.map(_bau, [('haende', .0021 if fein else .004), ('tafelkopf', None), ('haare', fein), 'jacke', 'aermel', 'hose', 'schuhe', 'guertel_glocke', 'weste', 'hemd', 'krawatte', 'klassenbuch']):
            t += te; K.update(k)
    return t


if __name__ == "__main__":
    import time
    t0 = time.time(); te = alles(sys.argv[1])
    for p in te: print(f"{p.name:22s} {p.mat:20s} {p.n:8d} {sum(map(len, p.f)):8d}")
    print(time.time() - t0)
