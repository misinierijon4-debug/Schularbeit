"""Mischt die Geräusche für Choco-Alan aus freien Aufnahmen (CC0, siehe README.md).

Alle Geräusche landen hintereinander in ChocoAlanToene.ogg, damit man nur eine Datei zu Roblox
hochladen muss. Wo welches Geräusch liegt, steht danach in src/shared/ToeneZeiten.luau.

Start: python mischen.py <Ordner für Rohdateien>   (braucht numpy, scipy, ffmpeg)
"""
import pathlib
import subprocess
import sys
import urllib.request

import numpy as np
from scipy.signal import butter, fftconvolve, sosfiltfilt

SR = 44100
ROH = pathlib.Path(sys.argv[1]); ROH.mkdir(parents=True, exist_ok=True)
ZIEL = pathlib.Path(__file__).parent
rng = np.random.default_rng(13)
bogen, zeiten = [], []  # alle Geräusche hintereinander und ihre Zeiten


def lade(nr, von=0.0, bis=None):
    datei = ROH / f"{nr}.ogg"
    if not datei.exists():
        anfrage = urllib.request.Request(f"https://bigsoundbank.com/UPLOAD/ogg/{nr:04d}.ogg", headers={"User-Agent": "curl/8"})
        datei.write_bytes(urllib.request.urlopen(anfrage, timeout=60).read())
    roh = subprocess.run(["ffmpeg", "-v", "error", "-i", str(datei), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(roh, np.float32).astype(float)
    x = x[int(von * SR) : None if bis is None else int(bis * SR)]
    return rand(x / (np.abs(x).max() + 1e-9))


# ------------------------------------------------------------------ Werkzeuge
def rand(x, ein=0.004, aus=0.02):
    x = x.copy(); a, b = max(1, int(ein * SR)), max(1, int(aus * SR))
    x[:a] *= np.linspace(0, 1, a); x[-b:] *= np.linspace(1, 0, b)
    return x


def tempo(x, faktor):
    """Schneller/höher (>1) oder langsamer/tiefer (<1), wie ein Tonband. Auch mit Verlauf."""
    if np.ndim(faktor) == 0:
        faktor = np.full(int(len(x) / faktor), float(faktor))
    else:
        faktor = np.interp(np.linspace(0, 1, int(len(x) / np.mean(faktor))), np.linspace(0, 1, len(faktor)), faktor)
    return np.interp(np.cumsum(faktor), np.arange(len(x)), x, right=0)


def tief(x, f, n=2):
    return sosfiltfilt(butter(n, f, "low", fs=SR, output="sos"), x)


def hoch(x, f, n=2):
    return sosfiltfilt(butter(n, f, "high", fs=SR, output="sos"), x)


def band(x, a, b, n=2):
    return sosfiltfilt(butter(n, (a, b), "band", fs=SR, output="sos"), x)


def zerr(x, k):
    return np.tanh(x * k) / np.tanh(k)


def halle(sek, dumpf):
    n = int(sek * SR); t = np.arange(n) / SR
    ir = tief(rng.normal(0, 1, n) * np.exp(-t * 6.9 / sek), dumpf)
    for k in range(7):  # frühe Echos von Wänden
        ir[int(rng.uniform(0.008, 0.07) * SR)] += rng.uniform(2, 5) * (1 - k / 9)
    return ir / np.sqrt((ir**2).sum())


FABRIK, GANG = halle(2.8, 2600), halle(1.1, 3800)


def hall(x, ir=FABRIK, nass=0.35):
    w = fftconvolve(x, ir)
    aus = np.zeros(len(w)); aus[: len(x)] = x
    return aus * (1 - nass) + w * nass


def geist(x, ir=FABRIK):
    """Rückwärtshall: schwillt gespenstisch an, bevor der Ton beginnt."""
    return fftconvolve(x[::-1], ir)[::-1]


def mix(*spuren, laenge=None):
    """Spuren als (Ton, Startsekunde, Lautstärke)."""
    n = int(laenge * SR) if laenge else max(int(s * SR) + len(x) for x, s, _ in spuren)
    aus = np.zeros(n)
    for x, s, v in spuren:
        a = int(s * SR); x = x[: max(0, n - a)]
        aus[a : a + len(x)] += x * v
    return aus


def schleife(sek, *spuren):
    """Nahtlos: was hinten übersteht, läuft vorne weiter."""
    n = int(sek * SR); aus = np.zeros(n)
    for x, s, v in spuren:
        np.add.at(aus, (np.arange(len(x)) + int(s * SR)) % n, x * v)
    return aus


def rauschen(sek):
    return rng.normal(0, 1, int(sek * SR))


def abfall(sek, schnell):
    return np.exp(-np.arange(int(sek * SR)) / SR * schnell)


def schlag(f0, f1, sek, schnell):
    n = int(sek * SR); f = f1 + (f0 - f1) * np.exp(-np.arange(n) / SR * 22)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * abfall(sek, schnell)


def speichere(name, x, rms, runde=False):
    """Auf gleiche Lautheit bringen, Spitzen weich begrenzen."""
    x = x if runde else hoch(x, 28)
    laut = np.abs(x) > np.abs(x).max() * 0.05
    x = x / np.sqrt((x[laut] ** 2).mean()) * 10 ** (rms / 20)
    drueber = np.abs(x) > 0.7
    x[drueber] = np.sign(x[drueber]) * (0.7 + 0.22 * np.tanh((np.abs(x[drueber]) - 0.7) / 0.22))
    if not runde:
        ende = np.nonzero(np.abs(x) > 0.0015)[0][-1]
        x = rand(x[: ende + 1], 0.002, 0.05)
    start = sum(map(len, bogen)) / SR
    pause = np.zeros(int(0.3 * SR))
    if runde:  # etwas Überlauf an beiden Enden, damit die Schleife nicht knackt
        u = int(0.15 * SR)
        bogen.append(np.concatenate([x[-u:], x, x[:u], pause])); start += u / SR
    else:
        bogen.append(np.concatenate([x, pause]))
    zeiten.append((name, start, start + len(x) / SR, runde))
    print(f"{name:14s} {len(x)/SR:5.1f} s  Spitze {np.abs(x).max():.2f}")


# ------------------------------------------------------------------ Kichern
def kichern(x, f, wirr):
    """Kinderlachen, leicht zu tief, mit tiefer Doppelstimme und Geisterhall."""
    n = len(x)
    leier = f * (1 + wirr * np.interp(np.arange(n), np.linspace(0, n, 14), rng.normal(0, 1, 14)))
    a = tempo(x, leier); b = tief(tempo(x, f * 0.52), 1800)
    b = b[: int(len(a) * 1.3)]
    trocken = mix((a, 0, 1), (zerr(b, 2), 0.05, 0.42))
    vor = geist(tief(a[: SR // 2], 3000))
    vor = vor[-int(1.1 * SR) - SR // 2 : -SR // 2 or None]
    return mix((rand(vor / np.abs(vor).max(), 0.3, 0.05), 0, 0.22), (hall(trocken, FABRIK, 0.42), 0.95, 1))


speichere("Kichern1", kichern(lade(1660, 0.35, 4.25), 0.84, 0.03), -20)
speichere("Kichern2", kichern(lade(1418, 1.1, 3.9), 0.78, 0.05), -20)
speichere("Kichern3", kichern(lade(1422, 1.6, 4.4), 0.72, 0.06), -20)

# ------------------------------------------------------------------ Schrei für den Jumpscare
maedchen, junge, hirsch, tuer = lade(1662), lade(1664), lade(3618, 1.2, 4.5), lade(616, 0, 2.4)
knall = mix((schlag(150, 34, 1.4, 3.2), 0, 1.3), (rauschen(0.25) * abfall(0.25, 26), 0, 0.5), (hoch(rauschen(0.05), 2500) * abfall(0.05, 70), 0, 0.5))
schrei = mix(
    (tempo(maedchen, np.array([0.86, 0.94, 0.90, 0.70, 0.52])), 0, 0.85),
    (tempo(junge, np.array([0.70, 0.62, 0.58, 0.44])), 0, 0.75),
    (tempo(maedchen, np.array([1.12, 1.2, 1.05, 0.8])), 0.02, 0.35),
    (zerr(tempo(hirsch, np.array([0.95, 0.8, 0.55])), 3), 0, 0.7),
    (tempo(tuer, 1.35), 0.0, 0.30),
    laenge=2.4,
)
t = np.arange(len(schrei)) / SR
schrei *= 1 + 0.35 * np.sin(2 * np.pi * 37 * t)  # raues Flattern in der Kehle
schrei = zerr(schrei, 2.4) * np.interp(t, [0, 0.012, 1.25, 2.4], [0, 1, 0.9, 0])
speichere("Schrei", mix((hall(schrei, FABRIK, 0.22), 0, 1), (zerr(knall, 1.6), 0, 0.9)), -9.5)

# ------------------------------------------------------------------ Atmen und Zähneknirschen
wuergen, knirsch = lade(1639), lade(605)
zug = [lade(1639, a, b) for a, b in ((0.0, 0.3), (0.78, 1.15), (1.62, 1.95), (6.8, 7.25), (7.4, 7.9))]
teile = []
for k in range(6):
    s = k * 2.0
    laenge = 0.95 if k % 2 else 1.05
    huelle = np.sin(np.linspace(0, np.pi, int(laenge * SR))) ** 1.6
    ein = band(rauschen(laenge), 500, 2600) * huelle
    aus = band(rauschen(laenge * 1.05), 180, 1100) * np.sin(np.linspace(0, np.pi, int(laenge * 1.05 * SR))) ** 1.3
    rassel = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * np.cumsum(23 + 6 * tief(rauschen(len(aus) / SR + 0.001)[: len(aus)], 5)) / SR))
    teile += [(ein, s, 0.30), (aus * (0.35 + 0.65 * tief(rassel, 400)), s + 0.98, 0.75)]
    teile.append((tief(tempo(zug[k % 5], 0.42), 1500), s + 1.0, 0.38))
teile.append((tempo(rand(knirsch[: int(1.6 * SR)], 0.1, 0.2), 0.7), 5.1, 0.10))
speichere("Atem", schleife(12, *[(hall(x, GANG, 0.2), s, v) for x, s, v in teile]), -23, runde=True)

# ------------------------------------------------------------------ Schritte: harter Schuh und nasse Schokolade
schuh, matsch = lade(514), lade(495)


def einsaetze(x, abstand):
    h = np.sqrt(np.maximum(tief(x**2, 30), 0)); aus = []
    for i in np.argsort(h)[::-1][::50]:
        if all(abs(i - j) > abstand * SR for j in aus) and SR * 0.1 < i < len(x) - SR * 0.6:
            aus.append(i)
        if len(aus) == 4:
            return aus
    return aus


for k, (a, b) in enumerate(zip(einsaetze(schuh, 0.3), einsaetze(matsch, 0.6))):
    hart = rand(schuh[a - int(0.03 * SR) : a + int(0.28 * SR)], 0.003, 0.1)
    nass = rand(matsch[b - int(0.06 * SR) : b + int(0.42 * SR)], 0.01, 0.15)
    x = mix((tief(tempo(hart, 0.72), 5000), 0, 1), (tempo(nass, 0.8), 0.03, 0.55), (schlag(85, 45, 0.25, 16), 0.01, 0.55))
    speichere(f"Schritt{k + 1}", hall(x, GANG, 0.22), -19)

# ------------------------------------------------------------------ Herzschlag (ein Doppelschlag)
def herz(f, v):
    return mix((schlag(f * 1.7, f, 0.32, 13), 0, v), (tief(rauschen(0.09), 260) * abfall(0.09, 38), 0, v * 1.4))


speichere("Herzschlag", tief(hall(zerr(mix((herz(47, 1), 0, 1), (herz(56, 0.72), 0.27, 1)), 1.6), GANG, 0.10), 700), -13)

# ------------------------------------------------------------------ Jagdmusik, nahtlos (16 Schläge zu 0,4 s x 2)
S = 0.4; L = 32 * S
sp = []
trommel = zerr(mix((schlag(130, 41, 0.6, 7), 0, 1), (tief(rauschen(0.12), 900) * abfall(0.12, 30), 0, 0.5)), 2)
metall = hall(band(tempo(lade(616, 0.2, 1.4), 0.5), 200, 4000) * 0.8, FABRIK, 0.5)
for k in range(32):
    sp.append((trommel, k * S, 1.0 if k % 4 == 0 else 0.62))
    if k % 4 == 3:
        sp.append((trommel, (k + 0.5) * S, 0.55))
    sp.append((hoch(rauschen(0.05), 5000) * abfall(0.05, 80), (k + 0.5) * S, 0.10))


def geige(f, sek, drang):
    """Kratziger Streicher: viele verstimmte Sägezähne."""
    n = int(sek * SR); aus = np.zeros(n); t = np.arange(n) / SR
    for k in range(7):
        w = f * (1 + rng.normal(0, 0.006)) * (1 + 0.004 * np.sin(2 * np.pi * rng.uniform(5, 7) * t + k)) * (1 + drang * t / sek)
        ph = np.cumsum(w) / SR + rng.random()
        aus += 2 * (ph % 1) - 1
    return band(aus / 7, 180, 5200)


for k in range(16):  # tiefe, sägende Streicher
    f = (55, 55, 58.27, 55, 55, 65.4, 58.27, 51.9)[k // 2]
    g = geige(f * (2 if k % 2 else 1), 0.36, 0) * np.interp(np.linspace(0, 1, int(0.36 * SR)), [0, 0.04, 0.6, 1], [0, 1, 0.6, 0])
    sp += [(g, 2 * k * S, 0.8), (g, (2 * k + 1) * S, 0.62), (g[: len(g) // 2], (2 * k + 1.5) * S, 0.5)]
for k, f in enumerate((622, 659, 698, 740)):  # schreiende hohe Streicher, Halbton gegen Halbton
    n = geige(f, 3.2, 0.05) + geige(f * 1.06, 3.2, 0.06)
    sp.append((n * np.linspace(0, 1, len(n)) ** 1.5 * (0.6 + 0.4 * np.sin(np.arange(len(n)) / SR * 2 * np.pi * 10)), k * 8 * S, 0.16 + 0.03 * k))
sp += [(metall, 8 * S, 0.32), (metall[::-1], 22 * S, 0.22), (tempo(lade(1664), 0.38), 24 * S, 0.12)]
speichere("Jagdmusik", zerr(schleife(L, *[(hall(x, GANG, 0.12), s, v) for x, s, v in sp]) * 0.5, 1.5), -15, runde=True)

# ------------------------------------------------------------------ Fabrik in der Nacht, nahtlos
L = 40
n = L * SR; t = np.arange(n) / SR
brumm = sum(a * np.sin(2 * np.pi * round(f * L) / L * t + p) for f, a, p in ((41.2, 1, 0), (43.65, 0.8, 1), (61.7, 0.45, 2), (82.6, 0.22, 3), (123.4, 0.08, 1)))
brumm *= 0.75 + 0.25 * np.sin(2 * np.pi * t / 20)
spektrum = np.fft.rfft(rauschen(L)); fr = np.fft.rfftfreq(n, 1 / SR)
wind = np.fft.irfft(spektrum * np.exp(-((np.log(np.maximum(fr, 1) / 260)) ** 2) / 0.5), n); wind /= np.abs(wind).max()
wind *= 0.6 + 0.4 * np.sin(2 * np.pi * t * 3 / L + 1)
knarren = lade(616)
sp = [(brumm, 0, 0.16), (wind, 0, 0.30)]
for s, a, b, f, v in ((3, 0, 4, 0.33, 0.30), (15, 7.2, 9.5, 0.28, 0.22), (24, 10.4, 12, 0.4, 0.20), (32.5, 15.5, 18, 0.30, 0.25)):
    sp.append((hall(tief(tempo(rand(knarren[int(a * SR) : int(b * SR)], 0.2, 0.4), f), 1500), FABRIK, 0.88), s, v))
for s, v in ((9.5, 0.10), (28.7, 0.13)):
    sp.append((hall(mix((schlag(95, 48, 0.8, 5), 0, 1), (band(rauschen(0.3), 300, 1400) * abfall(0.3, 14), 0, 0.3)), FABRIK, 0.9), s, v * 3))
sp.append((hall(tief(tempo(lade(1660, 1.0, 3.0), 0.62), 1400), FABRIK, 0.95), 19.5, 0.09))  # ganz fernes Kinderlachen
speichere("Fabriknacht", schleife(L, *sp), -25, runde=True)

# ------------------------------------------------------------------ Alarm, nahtlos
sirene = lade(3259, 1.0, 9.0)
auf = tempo(sirene[: int(4.0 * SR)], 0.92)
ganz = rand(np.concatenate([auf, auf[::-1][: int(3.4 * SR)]]), 0.4, 0.8)
speichere("Alarm", schleife(8, (hall(band(zerr(ganz, 1.5), 180, 3600), FABRIK, 0.45), 0, 1)), -19, runde=True)

# ------------------------------------------------------------------ Kleinere Geräusche
def kreis(x, sek, uebergang=0.8):
    u, n = int(uebergang * SR), int(sek * SR); x = x[: n + u].copy()
    x[:u] = x[:u] * np.sqrt(np.linspace(0, 1, u)) + x[n : n + u] * np.sqrt(np.linspace(1, 0, u))
    return x[:n]


tropf = tempo(lade(1383), 0.8)
speichere("Tropfen", kreis(hall(tropf, FABRIK, 0.45), 14), -26, runde=True)
knochen = [lade(1408), lade(1409), lade(596, 3.3, 5.0)]
presse = mix((tempo(lade(322), 0.45), 0, 0.5), (tempo(lade(1486, 1, 3.2), 0.8) * np.linspace(1, 0, int(2.2 * SR / 0.8))[: int(2.2 * SR / 0.8)], 0.9, 0.14), (zerr(schlag(120, 36, 1.2, 4), 2), 0.85, 1.1), (band(rauschen(0.2), 400, 3000) * abfall(0.2, 22), 0.85, 0.5))
speichere("Presse", hall(presse, FABRIK, 0.28), -16)
# Zur Statue werden: Schokolade fließt, dann erstarrt sie knackend
zaeh = tempo(lade(495, 1, 4), 0.5) * np.interp(np.arange(int(3 * SR / 0.5)) / SR, [0, 0.3, 1.7, 2.4, 6], [0, 1, 0.8, 0, 0])
knack = [(tempo(knochen[k % 3], rng.uniform(0.7, 1.4)), 1.25 + 0.17 * k + rng.uniform(0, 0.07), 0.25 + 0.09 * k) for k in range(7)]
speichere("Statue", hall(mix((zaeh, 0, 0.7), *knack, (schlag(110, 40, 0.8, 6), 2.35, 0.9)), GANG, 0.3), -17)
# Befreit: die Schokolade zerspringt, danach ein warmer Klang
bersten = [(tempo(knochen[k % 3], rng.uniform(0.9, 1.7)), 0.05 * k, 0.8 - 0.05 * k) for k in range(9)]
warm = [(sum(np.sin(2 * np.pi * f * h * np.arange(int(2.2 * SR)) / SR) / h**2 for h in (1, 2, 3)) * abfall(2.2, 2.0) * np.minimum(1, np.arange(int(2.2 * SR)) / 900), 0.45 + 0.13 * k, 0.20) for k, f in enumerate((261.6, 329.6, 392, 523.3))]
speichere("Befreit", hall(mix((schlag(140, 60, 0.4, 10), 0, 0.8), *bersten, *warm), GANG, 0.28), -18)
# Schreckmoment: rückwärts anschwellen, dann Metallschlag
hieb = mix((zerr(schlag(170, 38, 1.6, 2.8), 2), 0, 1), (band(tempo(lade(616, 0, 1.2), 1.6), 600, 7000), 0, 0.55), (rauschen(0.12) * abfall(0.12, 35), 0, 0.5), (tempo(maedchen, 1.25)[: int(0.9 * SR)] * abfall(0.9, 3.5)[: int(0.9 * SR)], 0, 0.30))
sog = geist(tief(hieb[: SR // 3], 3500))[: int(1.0 * SR) + 0]
sog = sog[-int(0.9 * SR) :]; sog = sog / np.abs(sog).max() * np.linspace(0, 1, len(sog)) ** 2
speichere("Schreck", mix((sog, 0, 0.6), (hall(hieb, FABRIK, 0.35), len(sog) / SR, 1)), -13)

# ------------------------------------------------------------------ Alles in eine Datei
ganz = np.concatenate(bogen)
roh = (np.clip(ganz, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(ZIEL / "ChocoAlanToene.ogg")], input=roh, check=True)
zeilen = "\n".join(f"\t{n} = {{ von = {a:.3f}, bis = {b:.3f}, schleife = {str(r).lower()} }}," for n, a, b, r in zeiten)
(ZIEL.parent / "src/shared/ToeneZeiten.luau").write_text(f"-- Erzeugt von toene/mischen.py, nicht von Hand ändern.\nreturn {{\n{zeilen}\n}}\n")
print(f"zusammen {len(ganz) / SR:.1f} s")
