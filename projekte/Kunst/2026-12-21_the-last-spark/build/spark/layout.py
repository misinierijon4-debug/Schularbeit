"""layout.py - gemeinsame Masse der Welt (1 Einheit = Koerperhoehe von OHM, real gedacht ~0,6 m).
Ursprung = Herz des Titanen. Titan blickt nach -Y. Laufsteg entlang +X zum Herzen."""
import numpy as np
from .kit import *

G = 16.3                       # Erdbeschleunigung in Einheiten/s^2
FPS = 24
FLOOR = -0.80                  # Oberkante Laufsteg
HW = 0.80                      # halbe Stegbreite
X0, X1 = -24.6, -0.50          # Steg Anfang/Ende
RAIL_Y, GAUGE, RR = 1.16, 0.115, 0.026   # Schienenmitte, halbe Spur, Rohrradius
ORB_R = 0.17
RAIL_END = -2.55
GAP = (-9.9, -5.5); NP = 4     # abstuerzende Platten
SCALE = 170.0                  # Titan : OHM

# Hoehe der Kugelmitte ueber x (Marmorbahn-Profil): (x, Hoehe ueber Steg)
RAIL_PTS = [(-23.55, .98), (-22.9, .93), (-22.0, .76), (-20.6, .585), (-19.0, .53), (-17.0, .50), (-14.5, .462), (-12.5, .425), (-11.0, .400),
            (-9.6, .385), (-8.3, .445), (-7.3, .487), (-6.4, .470), (-5.4, .405), (-4.4, .345), (-3.4, .310), (-2.55, .300), (-2.0, .30)]
from scipy.interpolate import PchipInterpolator, CubicSpline
_r = np.array(RAIL_PTS); _sp = CubicSpline(_r[:, 0], _r[:, 1])


def orb_z(x): return FLOOR + _sp(np.clip(x, _r[0, 0], _r[-1, 0]))
def orb_slope(x): return _sp(np.clip(x, _r[0, 0], _r[-1, 0]), 1)
def orb_curv(x): return _sp(np.clip(x, _r[0, 0], _r[-1, 0]), 2)


DROP = np.sqrt((ORB_R + RR) ** 2 - GAUGE ** 2)      # Schienenmitte unter Kugelmitte

# Kettenreaktion
TRIP_X = -18.2
GEAR = dict(A=dict(c=(-17.0, -2.35, 1.9), r=1.6, N=32, h=.26), B=dict(c=(0, -2.35, 0), r=.7, N=14, h=.30),
            C=dict(c=(0, -3.0, 0), r=2.2, N=44, h=.24), D=dict(c=(0, -3.0, 0), r=.9, N=18, h=.28))
_a, _b = math.radians(-20), math.radians(50)
GEAR["B"]["c"] = (-17.0 + 2.3 * math.cos(_a), -2.35, 1.9 + 2.3 * math.sin(_a))
GEAR["C"]["c"] = (GEAR["B"]["c"][0], -3.0, GEAR["B"]["c"][2])
GEAR["D"]["c"] = (GEAR["C"]["c"][0] + 3.1 * math.cos(_b), -3.0, GEAR["C"]["c"][2] + 3.1 * math.sin(_b))
DRUM_R = .52; DRUM_Y = -1.72; RATCH = dict(r=.92, N=16, y=-1.98)
PEND = dict(x=-11.4, pz=FLOOR + .70 + 9.4, L=9.4, th0=math.radians(-43), bob=.46)   # th<0: hinten (-y)
POST = (-11.4, 1.62)           # Stuetze, die das Pendel trifft
SWING = dict(x=-7.62, y=-.05, pz=FLOOR + 5.55, L=4.5)     # Kette ueber der Luecke


def phase_mesh(r1, a1, N1, N2, ang):
    """Winkel von Rad 2, damit seine Luecke am Beruehrpunkt (Richtung ang) auf den Zahn von Rad 1 faellt."""
    k1 = (ang - a1) / (TAU / N1)      # ungerundet: Drehung bleibt stetig
    return ang + math.pi + (k1 - 0.5) * TAU / N2
