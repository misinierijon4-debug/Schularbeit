"""Tonspur, komplett synthetisiert (numpy/scipy). Geraeusche folgen der Simulation: Rollgeschwindigkeit der Kugel, Zahndurchgaenge der Raeder,
Fussaufsaetze, Aufprallimpulse und Kettenschwingung liefern Zeitpunkt, Staerke und Raumposition. python audio.py ziel.wav"""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
from spark import shots, sim, robot, world
from spark.layout import *
SR = 48000; DUR = shots.TOTAL / FPS; N = int(DUR * SR); rs = np.random.RandomState(7); TAU = 2 * math.pi
dry, wet, mus = np.zeros((N, 2)), np.zeros((N, 2)), np.zeros((N, 2)); tt = np.arange(N) / SR


def bp(x, a, b, o=2): return sosfilt(butter(o, [a / (SR / 2), min(b / (SR / 2), .98)], "band", output="sos"), x, axis=0)
def lp(x, a, o=2): return sosfilt(butter(o, a / (SR / 2), "low", output="sos"), x, axis=0)
def hp(x, a, o=2): return sosfilt(butter(o, a / (SR / 2), "high", output="sos"), x, axis=0)


def put(bus, x, t, g=1.0, pan=0.0):
    i = int(t * SR); 
    if i >= N or i < 0: return
    x = x[:N - i]; p = (np.clip(pan, -.9, .9) + 1) * math.pi / 4; bus[i:i + len(x), 0] += x * g * math.cos(p); bus[i:i + len(x), 1] += x * g * math.sin(p)


def modal(f, d, a, L, click=.3, br=1.0):
    """Angeschlagener Koerper: Summe gedaempfter Moden + kurzer Kontaktstoss."""
    t = np.arange(int(L * SR)) / SR; x = sum(q * np.exp(-t / e) * np.sin(TAU * p * t + rs.rand() * .5) for p, e, q in zip(f, d, a)); n = rs.normal(0, 1, len(t)) * np.exp(-t / .004); return (x + click * bp(n, 600, 7000 * br)) * np.minimum(t / .0006, 1)


def metal(f0, L=2.0, n=14, bright=.7, inh=1.0, seed=None):
    r = np.random.RandomState(seed if seed is not None else rs.randint(1 << 30)); k = np.arange(1, n + 1); f = f0 * (k ** (1.0 + .42 * inh)) * r.uniform(.93, 1.07, n); return modal(f, L * .34 / (1 + .35 * k), bright ** k * r.uniform(.5, 1, n), L)


def noiseburst(L, a, b, dec): t = np.arange(int(L * SR)) / SR; return bp(rs.normal(0, 1, len(t)), a, b) * np.exp(-t / dec) * np.minimum(t / .002, 1)
def thump(f=70, L=.35, dec=.07): t = np.arange(int(L * SR)) / SR; return np.sin(TAU * (f * t + f * .9 * .03 * (1 - np.exp(-t / .03)))) * np.exp(-t / dec) * np.minimum(t / .001, 1)


# ------------------------------------------------------------------ Shots und Kamera
SH = {n: getattr(shots, n)() for n, _ in shots.SHOTS}; ST = {n: shots.START[n] / FPS for n in SH}


def place(s, t, p):
    """Abstandsdaempfung und Panorama aus der Filmkamera."""
    sh = SH[s]; j = int(np.clip(round(t * FPS) + 1, 0, sh.m - 1)); q = np.linalg.inv(sh.cam[j]) @ np.array([*np.asarray(p, float), 1]); d = np.linalg.norm(q[:3]); return 1 / (1 + (d / 3.2) ** 1.15), float(np.clip(q[0] / max(abs(q[2]), .3) * .8, -.85, .85))


# ------------------------------------------------------------------ Raumklang
def wind(a, b, seed): r = np.random.RandomState(seed); x = np.stack([bp(r.normal(0, 1, N), a, b), bp(r.normal(0, 1, N), a, b)], 1); m = np.interp(tt, np.arange(0, DUR + 1, .5), .6 + .4 * r.rand(len(np.arange(0, DUR + 1, .5)))); return x * m[:, None]
inside = np.interp(tt, [0, 25.4, 26.4, DUR], [1, 1, 0, 0]); outside = np.interp(tt, [20.4, 22.4, 25.6, 26.6, DUR], [0, .22, .30, 1, .8]); dry += (wind(40, 160, 1) * .11 + wind(180, 420, 2) * .018) * inside[:, None] + wind(160, 900, 3) * .050 * outside[:, None] + wind(900, 3200, 4) * .008 * outside[:, None]
for t, f, g, p in ((.9, 61, .05, -.5), (4.2, 47, .05, .6), (16.6, 53, .045, -.4)): put(wet, metal(f, 3.5, 10, .75), t, g, p)
# Kugel: Energiebrummen
orbl = np.interp(tt, np.concatenate([ST[n] + SH[n].t[1:-1] for n in SH]), np.concatenate([np.clip(SH[n].orbl[1:-1], 0, 4) for n in SH])); near = np.interp(tt, np.concatenate([ST[n] + SH[n].t[1:-1] for n in SH]), np.concatenate([[place(n, t, SH[n].orb[i + 1])[0] for i, t in enumerate(SH[n].t[1:-1])] for n in SH]))
ph = np.cumsum(1 + .012 * np.sin(TAU * 5.1 * tt) + .02 * (orbl - 1)) / SR; h = sum(np.sin(TAU * f * ph + i) * g for i, (f, g) in enumerate(((146.8, .5), (220.2, .30), (293.7, .34), (440.4, .12), (587.0, .10), (1174.7, .035)))) * (.75 + .25 * np.sin(TAU * 7.3 * tt + np.sin(TAU * .7 * tt) * 3)); cr = bp(rs.normal(0, 1, N) * (rs.rand(N) > .9992), 1800, 9000) * 9
x = (h * .10 + cr * .16) * np.minimum(orbl, 2.2) * near * np.interp(tt, [0, 25, 26.2, DUR], [1, .7, .1, 0]); dry += np.stack([x, np.roll(x, 90)], 1) * .55

# ------------------------------------------------------------------ Mechanik aus der Simulation
r = sim.chain_reaction(12.0); s3 = ST["s3"] - shots.S3T0; ta = tt - s3; on = (ta > 0) & (tt < ST["s4"])
sp = np.abs(np.gradient(np.interp(ta, r["t"], r["x"]), 1 / SR)); sp = lp(np.where(on & (ta < r["free_t"]), sp, 0), 30); ro = bp(rs.normal(0, 1, N), 180, 5200); res = sum(bp(ro, f * .97, f * 1.03, 1) * g for f, g in ((312, 1.6), (655, 1.5), (1130, 1.1), (1840, .7), (2710, .4))); dp = np.interp(tt, s3 + r["t"], [place("s3", t - shots.S3T0, (x_, RAIL_Y, -.4))[1] for t, x_ in zip(r["t"], r["x"])]); a = np.clip(sp / 3.0, 0, 1.4) ** 1.4; x = (res * 1.5 + ro * .07) * a * near * 1.5; dry[:, 0] += x * (1 - dp) * .5; dry[:, 1] += x * (1 + dp) * .5; wet += np.stack([x, x], 1) * .22
xs = np.interp(ta, r["t"], r["x"]); jt = np.where(np.diff(np.floor(xs / 1.45)) != 0)[0]                      # Schienenstoesse
for i in jt:
    if on[i] and ta[i] < r["free_t"]: g, p = place("s3", ta[i] - shots.S3T0, (xs[i], RAIL_Y, -.4)); put(dry, metal(690, .35, 7, .6, .8), tt[i], .16 * g * min(1, sp[i] / 2.5), p)
for gear, N_, f0, k in (("A", 32, 172, 1.0), ("C", 44, 118, .8)):                                            # Zahndurchgaenge
    phi = np.interp(ta, r["t"], r["phi"]) * (1 if gear == "A" else 32 / 14); j = np.where(np.diff(np.floor(phi * N_ / TAU)) != 0)[0]; last = -1
    for i in j:
        if not on[i] or tt[i] - last < .035: continue
        w = (phi[min(i + 480, N - 1)] - phi[i]) * SR / 480; last = tt[i]; g, p = place("s3", ta[i] - shots.S3T0, GEAR[gear]["c"]); put(wet, metal(f0 * rs.uniform(.97, 1.03), .30, 6, .62), tt[i], .34 * k * g * min(1, .3 + w / 2.2), p); put(dry, noiseburst(.05, 700, 4200, .010), tt[i], .12 * k * g, p)
th = np.interp(ta, r["t"], r["th"]); om = np.abs(np.gradient(th, 1 / SR)) * on; g_ = np.interp(tt, s3 + r["t"], [place("s3", t - shots.S3T0, (PEND["x"], PEND["L"] * math.sin(q), PEND["pz"] - PEND["L"] * math.cos(q)))[0] for t, q in zip(r["t"], r["th"])]); x = bp(rs.normal(0, 1, N), 70, 420) * lp(om, 20) ** 2 * g_ * 2.6; dry += np.stack([x, x], 1)      # Luftzug des Pendels
def ev(s, k): return [e for e in SH[s].log if e["kind"] == k]
for e in SH["s3"].log:
    t = e["t"] - shots.S3T0; T = ST["s3"] + t; k = e["kind"]; g, p = place("s3", t, e["pos"])
    if k == "trip": put(dry, metal(820, .5, 8, .7), T, .5 * g, p)
    elif k == "pawl": put(wet, metal(140, 2.6, 14, .8), T, 1.2 * g, p); put(dry, metal(420, .7, 10, .75), T, .9 * g, p); put(dry, thump(60), T, .7 * g, p)
    elif k == "hook": put(wet, metal(96, 3.0, 14, .8), T, 1.3 * g, p); put(dry, metal(350, .6, 9, .75), T, .9 * g, p)
    elif k == "post_hit": put(wet, metal(74, 4.0, 18, .84), T, 1.7 * g, p); put(dry, metal(233, 1.4, 14, .8), T, 1.0 * g, p); put(dry, thump(46, .8, .16), T, 1.6, p); put(dry, noiseburst(.5, 300, 6000, .08), T, .7 * g, p)
    elif k == "bolt": put(dry, metal(rs.uniform(500, 760), .5, 8, .74), T, .6 * g, p)
    elif k == "plate_free": put(wet, metal(rs.uniform(66, 92), 3.2, 16, .85), T, 1.3 * g, p); put(dry, thump(52, .6, .1), T, .8 * g, p); put(wet, metal(58, 3.6, 12, .8), T + 1.15, .16, p * .5)
    elif k == "catch": put(dry, metal(1240, 1.6, 6, .55, .5), T, .30, p); put(dry, thump(120, .2, .04), T, .5, p)
I = SH["s3"].info; c0 = s3 + I["tG"]
for i in range(26): t = c0 + i * .028 + rs.rand() * .01; put(dry, metal(rs.uniform(900, 1700), .14, 6, .7), t, .16 * (1 - i / 34), .1)                # Kette unter Last
put(dry, thump(95, .25, .05), s3 + I["tJ"], .5); put(dry, thump(80, .3, .06), s3 + I["tL"], .8); put(dry, metal(210, .5, 8, .7), s3 + I["tL"], .30); put(dry, thump(66, .4, .08), s3 + I["tS"], .9); x = bp(rs.normal(0, 1, int(.45 * SR)), 500, 4800) * np.linspace(1, 0, int(.45 * SR)) ** 1.5; put(dry, x, s3 + I["tS"], .28)
# Fussaufsaetze: Fuss senkt sich auf Standhoehe und kommt zur Ruhe
for s in ("s2", "s3", "s4", "s5"):
    sh = SH[s]
    for sd in "LR":
        P = np.array([q["foot" + sd][:3, 3] if q.get("foot" + sd) is not None else (0, 0, 9) for q in sh.robot]); v = np.linalg.norm(np.diff(P, axis=0), axis=1) * FPS
        for i in range(1, sh.m - 1):
            if v[i - 1] > .5 and v[i] < .12 and P[i, 2] < FLOOR + robot.ANK + .02: g, p = place(s, sh.t[i], P[i]); w = min(1, v[i - 1] / 6); put(dry, metal(rs.uniform(340, 420), .16, 7, .66), ST[s] + sh.t[i], .55 * g * (.35 + w), p); put(dry, thump(rs.uniform(105, 125), .14, .025), ST[s] + sh.t[i], .7 * g * (.35 + w), p)
# Servos: Drehgeschwindigkeit von Kopf, Lidern und Blende
def servo(s, key, f, g):
    sh = SH[s]; q = np.array([float(np.asarray(p[key])) for p in sh.robot]); w = np.abs(np.gradient(q)) * FPS; w = np.interp(tt, ST[s] + sh.t, w, 0, 0); w = lp(np.where((tt >= ST[s]) & (tt < ST[s] + sh.n / FPS), w, 0), 25); a = np.clip(w / 6, 0, 1); p_ = np.cumsum(f * (1 + .5 * a)) / SR; x = (np.sin(TAU * p_) + .5 * np.sin(TAU * 2.02 * p_) + .3 * np.sin(TAU * 5.03 * p_)) * a * g; return np.stack([x, x], 1)
for s in ("s1", "s2", "s3", "s4", "s6"): dry += servo(s, "hd_yaw", 310, .030) + servo(s, "lidU", 520, .034 if s != "s1" else .06) + servo(s, "iris", 940, .016 if s != "s1" else .04)
for t in (.50, .86, 1.12): put(dry, metal(2100, .12, 5, .6), t, .10, .1)
def chirp(t, f, d, g, pan=0.):                                                                               # OHMs "Stimme"
    n = np.arange(int(sum(d) * SR)) / SR; k = np.cumsum([0] + list(d)); fr = np.interp(n, k, f); p_ = np.cumsum(fr) / SR; e = np.minimum(n / .012, 1) * np.minimum((n[-1] - n) / .05, 1); put(dry, (np.sin(TAU * p_ + 1.3 * np.sin(TAU * p_ * 2)) * .7) * e, t, g, pan); put(wet, np.sin(TAU * p_) * e, t, g * .5, pan)
chirp(ST["s2"] + 1.35, (520, 700, 880, 860), (.07, .08, .14), .045); chirp(ST["s2"] + 2.16, (1250, 700, 1500), (.05, .09), .07); chirp(ST["s3"] + 10.28, (900, 620, 560), (.10, .22), .04); chirp(ST["s4"] + .72, (480, 560, 470), (.12, .22), .035); chirp(ST["s6"] + .95, (560, 840, 1120, 1100), (.09, .10, .20), .045)
g_ = ST["s2"] + 2.10; put(wet, np.sin(TAU * np.cumsum(np.linspace(900, 120, SR // 2)) / SR) * np.exp(-np.arange(SR // 2) / SR / .12), g_, .22); put(dry, thump(58, .5, .12), g_, .6); put(dry, metal(640, .9, 8, .7), ST["s2"] + 2.52, .42, .1)
put(dry, metal(760, 1.0, 8, .68), ST["s4"] + 1.93, .40, -.2); put(dry, metal(1240, 1.4, 5, .55, .5), ST["s4"] + 1.95, .22, -.2); IG = ST["s4"] + 2.48
put(wet, thump(38, 1.8, .55), IG, 1.8); put(wet, metal(110, 4.0, 10, .8, .3), IG, .5); x = np.arange(int(1.5 * SR)) / SR; put(wet, bp(rs.normal(0, 1, len(x)), 300, 5000) * np.exp(-(x - .1) ** 2 / .08), IG, .22)
# Ringe reissen sich los, laufen an; Brustiris
for k, (d, f) in enumerate(((3.0, 88), (4.8, 74), (7.2, 58), (10.2, 46))): t = IG + float(np.interp(d, [0, 3.4, 10, 26], [0, .7, 1.4, 2.3])); put(wet, metal(f, 4.2, 16, .85), t, .62, (-1) ** k * .3); put(dry, thump(f * .8, .6, .12), t, .55)
w = np.interp(tt, [IG + .5, IG + 2.6, 25.2, 26.0], [0, 1, .8, 0]) * (tt > IG); ph = np.cumsum(np.interp(tt, [IG, IG + 3.5], [1.0, 6.5])) / SR; x = (lp(rs.normal(0, 1, N), 120) * 1.4 + bp(rs.normal(0, 1, N), 150, 700) * .22) * (.65 + .35 * np.maximum(np.sin(TAU * ph), 0) ** 3) * w * .16; dry += np.stack([x, np.roll(x, 300)], 1)
TI = ST["s5"] + 1.26; put(wet, metal(41, 4.5, 16, .87), TI, 1.2); put(dry, thump(40, 1.0, .22), TI, 1.2)
for i in range(30): put(wet, metal(rs.uniform(180, 260), .35, 8, .7), TI + .35 + i * .075, .13 * math.sin(math.pi * (i + .5) / 30) + .02, rs.uniform(-.6, .6))
# Voegel, Titan
T6 = ST["s6"]
for i in range(46): t = T6 + 3.05 + rs.rand() ** 1.5 * 2.4; n = int(.05 * SR); put(dry, bp(rs.normal(0, 1, n), 500, 2600) * np.hanning(n), t, .10 * math.exp(-(t - T6 - 3.05) * .7), rs.uniform(-.7, .7))
for i in range(9): t = T6 + 3.3 + rs.rand() * 2.2; f = rs.uniform(1900, 2800); n = np.arange(int(.10 * SR)) / SR; put(wet, np.sin(TAU * (f * n + 260 * np.sin(TAU * 11 * n) / 11)) * np.hanning(len(n)), t, .018, rs.uniform(-.7, .7))
n = np.arange(int(3.4 * SR)) / SR; f = 73.4 * (1 + .012 * np.sin(TAU * 4.2 * n) * np.minimum(n / 1.2, 1)) * (1 - .06 * np.exp(-n / .15)); p_ = np.cumsum(f) / SR; e = np.minimum(n / .35, 1) ** 1.5 * np.minimum((3.4 - n) / 1.6, 1); x = sum(np.sin(TAU * p_ * k + k) / k ** 1.15 * (1 if k < 7 else .4) for k in range(1, 15)) * e; put(wet, lp(x, 900), T6 + 4.45, .26); put(dry, lp(x, 500), T6 + 4.45, .16)      # Ruf des Titanen
for t, g in ((T6 + 4.0, .8), (T6 + 4.7, .6)): put(wet, metal(34, 4.5, 14, .86), t, g * .8); put(wet, thump(32, 1.4, .4), t, g)

# ------------------------------------------------------------------ Musik
NOTE = {n: i for i, n in enumerate("C C# D D# E F F# G G# A A# B".split())}
def hz(s): return 440 * 2 ** ((NOTE[s[:-1]] + 12 * (int(s[-1]) + 1) - 69) / 12)
def pad(notes, t0, t1, g, br=900, att=.6, rel=.9, br2=None, trem=0):
    n = int((t1 - t0 + rel) * SR); t = np.arange(n) / SR; e = np.minimum(t / att, 1) ** 1.3 * np.clip((t1 - t0 + rel - t) / rel, 0, 1) ** 1.3; out = np.zeros((n, 2))
    for s in notes:
        f = hz(s)
        for dt, pn in ((-.0035, 0), (.0, .5), (.0038, 1)):
            p_ = np.cumsum(f * (1 + dt) * (1 + .003 * np.sin(TAU * (4.6 + dt * 90) * t + pn * 5))) / SR + rs.rand(); K = max(1, min(18, int(5200 / f))); x = sum(np.sin(TAU * p_ * k) / k for k in range(1, K + 1)); out += np.stack([x * (1 - pn), x * pn], 1)
    q = br if br2 is None else br2; a = lp(out, br, 2); b = lp(out, q, 2); m = np.linspace(0, 1, n)[:, None]; out = (a * (1 - m) + b * m) * e[:, None] / len(notes); 
    if trem: out *= (1 - .5 * (np.sin(TAU * trem * t) > 0))[:, None]
    i = int(t0 * SR); out = out[:max(0, N - i)]; mus[i:i + len(out)] += out * g
def box(s, t, g, pan=0., L=2.6): f = hz(s); x = modal([f, f * 2.003, f * 3.01, f * 5.42, f * 8.1], [L * .30, L * .16, L * .09, L * .035, .02], [1, .32, .14, .16, .06], L, .05); put(mus, x, t, g, pan); put(wet, x, t, g * .55, pan)
def pluck(s, t, g, pan=0., L=.5): f = hz(s); n = np.arange(int(L * SR)) / SR; x = lp(sum(np.sin(TAU * f * k * n) / k * np.exp(-n * (6 + 2.2 * k)) for k in range(1, 14)), 2600) * np.minimum(n / .003, 1); put(mus, x, t, g, pan)
def drum(t, g, f=58): put(mus, thump(f, .9, .19), t, g); put(mus, noiseburst(.25, 90, 900, .05), t, g * .35)
pad(["D2", "A2"], 0, 4.2, .10, 260, 1.5, 1.2)
for s, t, g in (("A5", 1.15, .05), ("D6", 1.62, .05), ("F#5", 2.95, .06), ("A5", 3.35, .06), ("E6", 3.72, .065), ("D6", 4.02, .05)): box(s, t, g, rs.uniform(-.3, .3))
TJ = s3 + I["tJ"]; TG = s3 + I["tG"]; TC = ST["s3"] + SH["s3"].log[-1]["t"] - shots.S3T0 if SH["s3"].log[-1]["kind"] == "catch" else s3 + 10.455; b = ST["s3"] + .30; bt = .1875      # Achtelraster 160 bpm
seq = {0: "B2 F#3 B3 F#3 D4 B3 F#3 B3", 1: "G2 D3 G3 D3 B3 G3 D3 G3", 2: "E2 B2 E3 G3 B3 G3 E3 B2", 3: "F#2 C#3 F#3 C#3 A#3 F#3 C#3 F#3"}; k = 0
while b + k * bt < TC - .05:
    t = b + k * bt; bar = k // 8; c = [0, 0, 1, 1, 2, 3, 3, 3][min(bar, 7)]
    if not (TJ - .02 < t < TG + .02): e = .035 + .055 * min(1, (t - b) / 7); pluck(seq[c].split()[k % 8], t, e * (1.25 if k % 4 == 0 else .9), .35 * math.sin(k * 1.3)); (drum(t, .15 + .25 * min(1, (t - b) / 7)) if k % 8 in (0, 3, 6) and t > b + 2.2 else None)
    k += 1
B4 = b + 8 * bt
pad(["B2", "F#3", "D4"], b, b + 16 * bt, .055, 380, .5, .3, 900); pad(["G2", "D3", "B3"], b + 16 * bt, b + 32 * bt, .075, 600, .1, .3, 1300); pad(["E2", "B2", "G3", "B3"], b + 32 * bt, TJ, .10, 900, .1, .12, 2000); pad(["F#2", "C#3", "F#3", "B3"], TG + .1, TC, .11, 900, .15, .10, 2600, 0); drum(s3 + I["hit"], .6, 44); drum(TG, .5, 50); drum(s3 + I["tS"], .5, 50)
pad(["D3", "A3", "D4"], TC + .30, ST["s4"] + 1.0, .040, 500, .5, .8); T4 = ST["s4"]
for s, t, g in (("F#5", .12, .07), ("A5", .50, .07), ("E6", .92, .08), ("D6", 1.30, .07), ("A5", 1.70, .06)): box(s, T4 + t, g)
pad(["G2", "D3", "F#3", "B3"], T4 + .8, IG - .22, .045, 420, .8, .20)
pad(["B2", "F#3", "D4"], IG, IG + 1.45, .10, 500, .1, .3, 1500); pad(["G2", "D3", "B3", "D4"], IG + 1.45, IG + 2.75, .13, 1300, .1, .3, 2400); pad(["A2", "E3", "A3", "C#4", "E4"], IG + 2.75, T6 - .02, .15, 2000, .1, .55, 3800)
for i in range(22): t = IG + .4 + i * bt; (pluck(("B3 D4 F#4 B4 " * 2 + "G3 B3 D4 G4 " * 2 + "A3 C#4 E4 A4 " * 2).split()[i], t, .03 + .0032 * i, .4 * math.sin(i)) if t < T6 else None)
for i, t in enumerate((IG, IG + 1.45, IG + 2.75)): drum(t, .5 + .1 * i, 46)
pad(["D3", "A3", "F#4"], T6, T6 + 2.0, .060, 700, .35, .5)                                                     # innehalten: OHM blueht auf
for s, t, g in (("F#5", .30, .07), ("A5", .68, .075), ("E6", 1.10, .085), ("D6", 1.48, .08), ("F#6", 1.90, .075)): box(s, T6 + t, g)
X = T6 + 3.28; pad(["G2", "D3", "B3", "D4"], T6 + 1.9, T6 + 2.65, .11, 900, .3, .15, 2200); pad(["A2", "E3", "C#4", "E4"], T6 + 2.6, X, .15, 2000, .1, .10, 4600)
for i in range(8): drum(X - 1.0 + i * .125, .08 + .05 * i, 60)
pad(["D2", "A2", "D3", "F#3", "A3", "D4"], X, X + 1.45, .24, 4200, .03, .5); pad(["G2", "D3", "B3", "D4", "G4"], X + 1.40, X + 2.35, .23, 4200, .1, .5); pad(["D2", "A2", "D3", "A3", "D4", "F#4"], X + 2.30, DUR, .22, 3600, .1, .9, 1100); drum(X, 1.1, 42); drum(X + 1.40, .7, 44); drum(X + 2.30, .8, 42)
for s, t, g in (("F#5", 0, .10), ("A5", .38, .10), ("E6", .80, .12), ("D6", 1.18, .11), ("B5", 1.60, .10), ("D6", 1.98, .10), ("F#6", 2.35, .12), ("A6", 2.85, .07), ("D7", 3.25, .05)): box(s, X + t, g, rs.uniform(-.4, .4), 3.2); box(s[:-1] + str(int(s[-1]) - 1), X + t, g * .6, 0, 2.4)

# ------------------------------------------------------------------ Hall und Summe
def ir(L, a, b, seed): r_ = np.random.RandomState(seed); n = int(L * 1.3 * SR); t = np.arange(n) / SR; x = r_.normal(0, 1, (n, 2)) * np.exp(-6.9 * t / L)[:, None]; x = lp(hp(x, a), b); x[:int(.018 * SR)] = 0; return x / np.sqrt((x ** 2).sum(0))
h1, h2 = ir(3.4, 90, 4200, 1), ir(1.6, 200, 5200, 2); send = wet + dry * .16 + mus * .22; i1, i2 = inside[:, None], 1 - inside[:, None]
rv = np.stack([fftconvolve(send[:, c] * i1[:, 0], h1[:, c])[:N] + .7 * fftconvolve(send[:, c] * i2[:, 0], h2[:, c])[:N] for c in (0, 1)], 1)
if __name__ == "__main__":
    fxs = dry + wet * .55 + rv * .75; duck = 1 - .25 * np.clip(lp(np.abs(fxs).mean(1), 6) * 4, 0, 1); y = fxs * .85 + mus * duck[:, None] * 1.25; y = hp(y, 28); y /= np.percentile(np.abs(y), 99.7); y = np.tanh(y * .80) / np.tanh(.80 * 1.25) * .92; fade = np.minimum(1, (DUR - tt) / .55) ** 1.2 * np.minimum(1, tt / .05); y = np.clip(y * fade[:, None], -.985, .985)
    import wave; o = sys.argv[1] if len(sys.argv) > 1 else "ton.wav"; w = wave.open(o, "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes()); w.close(); print(o, "Spitze", np.abs(y).max().round(3), "RMS", np.sqrt((y ** 2).mean()).round(3), "Musik/Effekt RMS", np.sqrt((mus ** 2).mean()).round(4), np.sqrt((fxs ** 2).mean()).round(4))
