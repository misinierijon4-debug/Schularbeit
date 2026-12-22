"""sim.py - gekoppelte Physik der Kettenreaktion (semi-implizites Euler-Verfahren, 1920 Hz).

System 1  Kugel: Rollen ohne Gleiten auf der Schiene (I = 2/5 m r^2), Rollreibung, Luftwiderstand, danach freier Fall.
System 2  Ausloeser -> Klinke -> Trommel mit Gegengewicht -> vierstufiges Getriebe (effektive Traegheit, Reibung).
System 3  Nocke loest Haken -> physikalisches Pendel -> Stoss auf Stuetze (Restitution, Impuls).
System 4  Stuetze kippt, Platten brechen nacheinander frei (Kante haelt kurz als Scharnier) und stuerzen.
System 5  Ketten und Seile: positionsbasierte Dynamik (PBD) mit gekoppelter Masse des Roboters.
Alle Ereignisse werden protokolliert (Zeit, Ort, Impuls) und steuern spaeter auch die Tonspur.
"""
import math
import numpy as np
from .layout import *

HZ = 1920; DT = 1 / HZ


class Log(list):
    def ev(self, t, kind, pos, power=1.0): self.append(dict(t=float(t), kind=kind, pos=[float(v) for v in pos], power=float(power)))


def chain_reaction(T_END=11.0, v0=.35, x0=-23.45, mu=.0125, drag=.012, catch_t=None):
    """Zeitintegration ab Beginn der Plansequenz. Liefert Signale mit 24 fps (+Rand) und Ereignisprotokoll."""
    n = int(T_END * HZ) + 1; log = Log(); every = HZ // FPS
    x, v = x0, v0; roll = 0.0; free = None
    trip = 0.0; pawl = 0.0; phi = 0.0; w = 0.0; released = False; rel_t = None
    th, om = PEND["th0"], 0.0; pend_free = False; hook = 0.0; hit = None; post = 0.0; pw = 0.0
    out = {k: [] for k in ("t", "x", "y", "z", "roll", "trip", "pawl", "phi", "w", "th", "om", "hook", "post", "v")}
    J = 1.0 / 1.75                                  # a/r der Trommel aus m_g*g*r/(I_ges + m r^2)
    acc = G * .15 / DRUM_R * J
    y = RAIL_Y; vy = 0.0; vz = 0.0; z = orb_z(x)
    for i in range(n):
        t = i * DT
        # --- Kugel
        if free is None:
            s = orb_slope(x); c = 1 / math.sqrt(1 + s * s)
            N_ = max(0.0, G * c + v * v * orb_curv(x) * c ** 3)
            a = -(5 / 7) * (G * s * c) - math.copysign(mu * N_, v) - drag * v * abs(v)
            if trip < .98 and TRIP_X - .20 < x < TRIP_X + .12: a -= 1.1       # Widerstand des Hebels
            v += a * DT; x += v * c * DT; z = orb_z(x); roll += v * DT / math.sqrt(ORB_R ** 2 - GAUGE ** 2 * (ORB_R / (ORB_R + RR)) ** 2)
            if x >= RAIL_END:
                free = t; s = orb_slope(x); vx, vz = v * c, v * s * c; log.ev(t, "orb_leaves", (x, y, z), v)
        else:
            vz -= G * DT; x += vx * DT; z += vz * DT; roll += vx / ORB_R * DT * .9
        # --- Ausloeser (Paddel wird von der Kugel heruntergedrueckt und bleibt eingerastet)
        want = np.clip((x - (TRIP_X - .19)) / .26, 0, 1)
        if want > trip:
            if trip == 0: log.ev(t, "trip", (TRIP_X, RAIL_Y, orb_z(TRIP_X) - .2), .7)
            trip = want
        pawl += (min(1.0, trip * 1.15) - pawl) * min(1, DT * 60)
        if not released and pawl > .8:
            released = True; rel_t = t; log.ev(t, "pawl", (-16.1, RATCH["y"], 2.2), 1.0)
        # --- Trommel + Getriebe
        if released:
            w += (acc - 1.0 * w - .10 * w * abs(w)) * DT; phi += w * DT
        if hook == 0 and phi > 1.95: log.ev(t, "hook", (PEND["x"], -6.4, 2.5), 1.0); pend_free = True
        if pend_free: hook = min(1.0, hook + DT / .14)
        # --- Pendel
        if pend_free:
            om += (-(G / PEND["L"]) * math.sin(th) - .035 * om) * DT; th += om * DT
            yb = PEND["L"] * math.sin(th)
            if yb + PEND["bob"] > POST[1] - .13 and om > 0:
                if hit is None:
                    hit = t; pw = om * PEND["L"] * .42; log.ev(t, "post_hit", (POST[0], POST[1], FLOOR + .7), om * PEND["L"])
                    om = -.20 * om
        if hit is not None:      # Stuetze kippt um ihren Fusspunkt nach aussen (+y), Schwerkraft beschleunigt
            pw += (G / 2.6 * math.sin(min(post, 1.4)) * 1.5 - .15 * pw) * DT if post < 1.25 else 0.0; post += pw / 2.0 * DT
        if i % every == 0:
            for k, q in zip(out, (t, x, y, z, roll, trip, pawl, phi, w, th, om, hook, post, v)): out[k].append(q)
    r = {k: np.array(q) for k, q in out.items()}
    r["log"] = log; r["rel_t"] = rel_t; r["hit_t"] = hit; r["free_t"] = free
    return r


def plates(hit_t, T_END, f_n):
    """Platten: Bolzen reissen nacheinander; erst Drehung um die noch haltende Kante, dann freier Fall mit Drall."""
    log = Log(); xs = np.linspace(GAP[0], GAP[1], NP + 1); w = xs[1] - xs[0]; res = []
    for k in range(NP):
        t0 = hit_t + .16 + .17 * k; far = -1 if k % 2 == 0 else 1     # welche Laengskante zuerst reisst (y)
        hingex = k % 2; Ms = []
        a = 0.0; wa = 0.0; st = 0; p = np.array([(xs[k] + xs[k + 1]) / 2, 0, FLOOR - .05]); v = np.zeros(3); rot = np.eye(4); spin = np.zeros(3)
        ax = np.array([0, 1, 0]) ; side = 1 if k < 2 else -1
        for i in range(int(T_END * HZ) + 1):
            t = i * DT
            if t >= t0 and st == 0: st = 1; log.ev(t, "bolt", p, .8)
            if st == 1:                                    # Scharnierphase: haengt an einer x-Kante
                wa += 1.5 * G / w * math.cos(a) * DT; a += wa * DT
                if a > .62:
                    st = 2; hp = np.array([p[0] + side * w / 2, 0, p[2]])
                    cpos = hp + np.array([-side * math.cos(a) * w / 2, 0, -math.sin(a) * w / 2])
                    v = np.array([side * math.sin(a), 0, -math.cos(a)]) * wa * w / 2; p2 = cpos.copy(); ang = a; log.ev(t, "plate_free", cpos, 1.0)
                    rr = np.random.RandomState(k); tw = rr.uniform(-1.3, 1.3); twa = 0.0
            elif st == 2:
                v[2] -= G * DT; p2 += v * DT; ang += wa * DT; twa += tw * DT
            if i % (HZ // FPS) == 0:
                if st == 0: M = T(*p)
                elif st == 1: M = T(p[0] + side * w / 2, 0, p[2]) @ R("y", -side * a) @ T(-side * w / 2)
                else: M = T(*p2) @ R("y", -side * ang) @ R("x", twa)
                Ms.append(M)
        res.append(np.array(Ms[:f_n]))
    return res, log


class Rope:
    """PBD-Seil/Kette aus n Gliedern; Knoten 0 fest (oder gefuehrt). attach() haengt einen schweren Koerper an."""
    def __init__(self, p0, L, n, d=(0, 0, -1), damp=.35):
        self.n = n; self.l = np.full(n, L / n); d = norm(d)
        self.p = np.array([np.asarray(p0, float) + d * L / n * i for i in range(n + 1)]); self.q = self.p.copy()
        self.w = np.ones(n + 1); self.w[0] = 0; self.damp = damp

    def attach(self, p, v, dt, w=.012):
        """Koerper (Becken des Roboters) an den letzten Knoten haengen; Geschwindigkeit v bleibt erhalten."""
        self.l = np.append(self.l, np.linalg.norm(np.asarray(p) - self.p[-1])); self.p = np.vstack([self.p, p]); self.q = np.vstack([self.q, np.asarray(p) - np.asarray(v) * dt]); self.w = np.append(self.w, w); self.n += 1

    def detach(self, dt):
        v = (self.p[-1] - self.q[-1]) / dt; p = self.p[-1].copy(); self.p, self.q, self.w, self.l = self.p[:-1], self.q[:-1], self.w[:-1], self.l[:-1]; self.n -= 1; return p, v

    def step(self, dt, it=24, f=None, wind=None):
        v = (self.p - self.q) * (1 - self.damp * dt); self.q = self.p.copy()
        a = np.array([0, 0, -G]); 
        acc = np.tile(a, (self.n + 1, 1))
        if f is not None: acc = acc + f
        self.p += (v + acc * dt * dt) * (self.w > 0)[:, None]
        for _ in range(it):
            for s in (0, 1):                               # rot/schwarz
                i = np.arange(s, self.n, 2); d = self.p[i + 1] - self.p[i]; L = np.linalg.norm(d, axis=1, keepdims=True) + 1e-12
                w0, w1 = self.w[i][:, None], self.w[i + 1][:, None]; c = (L - self.l[i][:, None]) / L * d / (w0 + w1 + 1e-12)
                self.p[i] += w0 * c; self.p[i + 1] -= w1 * c


def rope_links(P, twist0=0.0):
    """Knotenpfad (n+1,3) -> n Gliedmatrizen (abwechselnd um 90 Grad gedreht)."""
    out = []; x = None
    for i in range(len(P) - 1):
        d = norm(P[i] - P[i + 1])
        ref = np.array([0, 1.0, 0]) if x is None else x
        u = norm(ref - d * np.dot(ref, d)); x = u; v = np.cross(d, u)
        m = np.eye(4); m[:3, 0], m[:3, 1], m[:3, 2] = u, v, d; m[:3, 3] = (P[i] + P[i + 1]) / 2
        out.append(m @ R("z", twist0 + (i % 2) * math.pi / 2))
    return out


def spring2(target, k=120.0, c=9.0, sub=16, x0=None):
    """Gedaempfter Oszillator, der einem Signal (F,d) nachlaeuft: Sekundaerbewegung."""
    Tt = np.asarray(target, float); F_ = len(Tt); one = Tt.ndim == 1
    if one: Tt = Tt[:, None]
    x = Tt[0].copy() if x0 is None else np.array(x0, float); v = np.zeros_like(x); o = np.zeros_like(Tt); dt = 1 / FPS / sub
    for f in range(F_):
        a, b = Tt[max(0, f - 1)], Tt[f]
        for s in range(sub):
            g = a + (b - a) * (s + 1) / sub; v += (k * (g - x) - c * v) * dt; x = x + v * dt
        o[f] = x
    return o[:, 0] if one else o
