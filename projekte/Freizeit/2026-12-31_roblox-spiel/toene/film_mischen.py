"""Mischt die Tonspuren für Vorspann und Schlussbild aus freien Aufnahmen (CC0, siehe README.md).

Drei Spuren (lang, kurz, schluss) liegen hintereinander in FilmToene.ogg, damit ein Upload reicht. Wo welche
beginnt, steht danach in src/shared/FilmZeiten.luau. Die Zeiten passen zum Drehbuch (src/shared/Drehbuch.luau).

Start: python film_mischen.py <Ordner für Rohdateien>   (braucht numpy, scipy, ffmpeg)
"""
import math
import pathlib
import re

# Werkzeuge und Kichern aus mischen.py übernehmen, ohne dessen Datei neu zu erzeugen
HIER = pathlib.Path(__file__).parent
exec((HIER / "mischen.py").read_text().split('speichere("Kichern1"')[0])

ALAN = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", str(HIER / "ChocoAlanToene.ogg"), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).astype(float)
FERTIG = {n: (float(a), float(b)) for n, a, b in re.findall(r"(\w+) = \{ von = ([\d.]+), bis = ([\d.]+)", (HIER.parent / "src/shared/ToeneZeiten.luau").read_text())}


def alan(name):
    a, b = FERTIG[name]
    return ALAN[int(a * SR) : int(b * SR)].copy()


def raum(sek, dumpf):
    return halle(sek, dumpf), halle(sek, dumpf)  # links und rechts verschieden, das klingt breit


lade_roh, _fertig = lade, {}


def lade(nr, von=0.0, bis=None):  # jede Aufnahme nur einmal entpacken
    if (nr, von, bis) not in _fertig:
        _fertig[nr, von, bis] = lade_roh(nr, von, bis)
    return _fertig[nr, von, bis].copy()


WEIT, NAH, FERN = raum(3.4, 2400), raum(1.0, 4000), raum(4.5, 900)


class Spur:
    def __init__(self, sek):
        self.n = int(sek * SR); self.x = np.zeros((2, self.n))

    def dazu(self, x, t, db, seite=0.0, nass=0.25, ort=WEIT, spitze=False):
        """Ton bei Sekunde t. db = Lautheit (bei spitze: Spitzenwert). seite von -1 links bis 1 rechts."""
        if spitze:
            x = x / np.abs(x).max()
        else:
            laut = np.abs(x) > np.abs(x).max() * 0.05
            x = x / np.sqrt((x[laut] ** 2).mean())
        x = x * 10 ** (db / 20)
        assert np.isfinite(x).all(), "stille Aufnahme"
        for k, zug in enumerate((math.cos((seite + 1) * math.pi / 4), math.sin((seite + 1) * math.pi / 4))):
            y = x * zug * 1.41 * (1 - nass)
            if nass:
                w = fftconvolve(x, ort[k]) * nass; w[: len(y)] += y; y = w
            a = int(t * SR)
            if a < 0:
                y = y[-a:]; a = 0
            y = y[: max(0, self.n - a)]
            self.x[k, a : a + len(y)] += y

    def breit(self, x, t, db, verlauf, **k):
        """Fläche: zwei verschiedene Stücke derselben Aufnahme links und rechts, Lautstärke nach verlauf."""
        h = len(x) // 2
        for y, seite in ((x[:h], -0.8), (x[h : 2 * h], 0.8)):
            self.dazu(kurve(y, verlauf), t, db - 3, seite=seite, **k)


def kurve(x, punkte):
    """Lautstärke über die Zeit: [(Sekunde, Wert), ...]"""
    return x * np.interp(np.arange(len(x)) / SR, *zip(*punkte))


def stueck(nr, von, sek):
    return lade(nr, von, von + sek)


def brummen(sek, grund=41.2):
    t = np.arange(int(sek * SR)) / SR
    return sum(a * np.sin(2 * np.pi * grund * f * t + f) * (1 + 0.3 * np.sin(2 * np.pi * t * w)) for f, a, w in ((1, 1, 0.13), (1.06, 0.8, 0.19), (1.5, 0.35, 0.11), (2.01, 0.3, 0.23), (3.02, 0.1, 0.31)))


def aufprall(schwer=1.0):
    """Das eiserne Tor schlägt zu: echte Türen, tief gestimmt, mit einem Schlag im Boden."""
    t1, t2, t3 = lade(2355, 0.3), lade(303, 0.1), lade(103, 1.95)
    return mix((tempo(t1, 0.55), 0, 0.8), (tempo(t2, 0.5), 0, 0.8), (tempo(t3, 0.7), 0, 0.5), (zerr(schlag(95, 30, 1.8, 2.6), 2), 0, 1.1 * schwer), (rauschen(0.1) * abfall(0.1, 40), 0, 0.25))


# ------------------------------------------------------------------ Spieluhr: eigene Melodie aus einzelnen Tönen
TON = {}
for nr, hz in ((1865, 416.0), (1866, 467.0), (1867, 523.75), (1868, 556.5), (1869, 620.5), (1870, 695.0), (1871, 788.0), (1874, 1053.75), (1878, 1578.5)):
    x = lade(nr); TON[hz] = x[max(0, int(np.argmax(np.abs(x) > 0.1)) - 40) :]
STUFE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "H": 11}


def uhrton(note):
    hz = 261.63 * 2 ** (STUFE[note[0]] / 12 + int(note[1]) - 4)
    quelle = min(TON, key=lambda q: abs(math.log(q / hz)))
    return tempo(TON[quelle], hz / quelle)


SCHLAG = 0.46
MELODIE = [("E5", 1), ("G5", 1), ("C6", 1), ("H5", 2), ("G5", 1), ("A5", 1), ("F5", 1), ("A5", 1), ("G5", 3),
           ("E5", 1), ("G5", 1), ("C6", 1), ("D6", 2), ("H5", 1), ("C6", 1), ("A5", 1), ("H5", 1), ("G5", 3)]
BASS = ["C5", "G4", "F4", "C5", "A4", "G4", "F4", "G4"]


def spieluhr(sek):
    teile, s = [], 0.0
    while s < sek:
        a = s
        for note, lang in MELODIE:
            teile.append((uhrton(note), a + rng.uniform(0, 0.012), 1.0)); a += lang * SCHLAG
        for k, note in enumerate(BASS):
            teile.append((uhrton(note), s + k * 3 * SCHLAG, 0.55))
        s = a
    return mix(*[t for t in teile if t[1] < sek], laenge=sek)


UHR = spieluhr(30)


def abspielen(x, punkte, sek):
    """Mit veränderlicher Geschwindigkeit, so leiert die Spieluhr aus."""
    v = np.interp(np.arange(int(sek * SR)) / SR, *zip(*punkte))
    return np.interp(np.cumsum(v), np.arange(len(x)), x, right=0)


einzeltropf = np.abs(alan("Tropfen")); _i = int(np.argmax(einzeltropf)); TROPF = rand(alan("Tropfen")[max(0, _i - 600) : _i + int(0.5 * SR)], 0.004, 0.3)
SCHUHE = [rand(lade(514)[a - int(0.03 * SR) : a + int(0.26 * SR)], 0.003, 0.1) for a in (int(s * SR) for s in (0.42, 0.78, 1.13, 1.47))]


def gehen(sp, von, bis, db):
    """Eigene Schritte genau dann, wenn die Kamera beim Wippen unten ist (sin(11 t) = -1 im Drehbuch)."""
    k = 0
    while (t := (1.5 * math.pi + 2 * math.pi * k) / 11) < bis:
        if t >= von:
            sp.dazu(tief(tempo(SCHUHE[k % 4], 0.9), 4200), t - 0.03, db, seite=-0.15 if k % 2 else 0.15, nass=0.2, spitze=True)
        k += 1


# ------------------------------------------------------------------ Langer Vorspann
MARKEN = {"Schreck": 35.6, "Tor": 52.0, "TorKurz": 1.3}
L = Spur(58.6)
# 0 bis 9,5: Regen, fernes Gewitter, jemand zieht die Spieluhr auf, dann hinein in die laufende Fabrik
regen = stueck(1019, 10, 24)
L.breit(regen, 0, -27, [(0, 0), (0.8, 1), (5.5, 1), (7.3, 0.22), (9.5, 0.10), (12, 0)], nass=0)
L.dazu(tief(lade(3115), 1400), 0.0, -27, seite=-0.4, nass=0.4, ort=FERN)
L.dazu(lade(1674, 0.15, 2.6), 0.75, -29, seite=0.2, nass=0.3)
uhr = abspielen(UHR, [(0, 1), (12.0, 1), (15, 0.96), (15.6, 1.0), (16.6, 0.92), (17.2, 0.97), (18.4, 0.85), (19.4, 0.72), (20.4, 0.5), (22.2, 0.12)], 19.4)
L.dazu(kurve(uhr, [(0, 0.25), (4, 0.6), (7, 1), (12, 1), (17, 0.8), (19.2, 0)]), 3.2, -23, seite=0.1, nass=0.38)
halle_an = stueck(502, 5, 40)
L.breit(tief(halle_an, 3000), 3.6, -31, [(0, 0), (3.5, 0.5), (6, 1), (15.8, 1), (16.4, 0.6), (18, 0)], nass=0.2)
stampfen = lade(3404, 1, 22)
L.dazu(tief(kurve(stampfen, [(0, 0), (4, 1), (14, 1), (17, 1.6), (19, 0)]), 1200), 4.5, -31, seite=-0.5, nass=0.4)
L.dazu(kurve(brummen(17), [(0, 0), (6, 0.6), (11, 1), (15, 1), (17, 0)]), 13.5, -25, nass=0)
# 14,5 bis 20: Kessel 13 kocht immer wilder
koch = lade(149, 0, 13)
L.dazu(kurve(tief(koch, 2500), [(0, 0), (1, 0.35), (4, 0.7), (6, 1), (9, 0.8), (12, 0)]), 14.3, -24, seite=0.25, nass=0.25)
L.dazu(kurve(tempo(lade(1654), 0.5), [(0, 0.6), (3, 1), (6, 1)]), 15.5, -27, seite=-0.2)
# 20 bis 30: Überlauf, Alarm, die Schokolade kommt näher, Lampen gehen aus
for s in (20.5, 22.4, 23.4):
    L.dazu(stueck(2118, rng.uniform(0, 8), 0.3), s, -27, seite=rng.uniform(-0.6, 0.6)); L.dazu(tempo(lade(1501, 0.18), 0.8), s, -14, spitze=True)
L.dazu(tempo(lade(616, 12.2, 15.2), 0.45), 19.4, -26, nass=0.5)
alarm = np.tile(alan("Alarm"), 2)
L.dazu(kurve(alarm, [(0, 0), (0.3, 1), (4, 0.8), (7, 0.35), (8.8, 0)]), 21, -26, seite=0.3, nass=0.3)
schwall = tempo(lade(495), 0.42)
for v, s, db, wo in ((1.0, 20.4, -22, 0.0), (0.8, 23.5, -22, -0.4), (0.7, 25.6, -23, 0.4)):
    L.dazu(kurve(tief(tempo(schwall, v), 1500), [(0, 0), (1, 1), (5, 0.9), (7.5, 0)])[: int(max(0, 30.1 - s) * SR)], s, db, seite=wo, nass=0.2)
flut = tief(rauschen(10), 220)
L.dazu(kurve(flut, [(0, 0), (1.5, 1), (5, 0.8), (9.2, 0.5), (10, 0)]), 20.2, -22, nass=0.1)
# Lampe Nummer n erlischt, wenn die Spur „lampen“ (6 nach 2 zwischen 25,4 und 28,2) unter 8 - n fällt
for ziel in (5, 4, 3, 2.001):
    a = (6 - ziel) / 4; k = 0.5 - math.sin(math.asin(1 - 2 * a) / 3)
    L.dazu(mix((tempo(lade(3061, 0, 0.6), 0.6), 0, 1), (schlag(110, 45, 0.4, 10), 0, 0.8)), 25.4 + 2.8 * k, -11, seite=-0.7 + 0.4 * (6 - ziel), nass=0.45, spitze=True)
L.dazu(mix((tempo(lade(3061, 0, 0.6), 0.45), 0, 1), (zerr(schlag(100, 34, 0.9, 5), 2), 0, 1)), 29.75, -9, nass=0.5, spitze=True)
# 30 bis 35,6: fast still. Ein Tropfen, ein Herz, dann nichts mehr
for s, wo in ((30.9, 0.4), (32.2, -0.3), (34.1, 0.2)):
    L.dazu(TROPF, s, -21, seite=wo, nass=0.5, spitze=True)
L.dazu(kurve(brummen(4.6, 36), [(0, 0), (2, 1), (3.6, 1), (4.6, 0)]), 30.2, -34, nass=0)
for s, db in ((31.3, -23), (32.5, -20), (33.6, -17)):
    L.dazu(alan("Herzschlag"), s, db, nass=0, spitze=True)
L.dazu(tempo(lade(616, 7.2, 8.4), 0.5), 32.9, -33, seite=-0.2, nass=0.5)
schreck = alan("Schreck"); beginn = int(0.9 * SR)
schreck[:beginn] *= np.linspace(0, 0.5, beginn)
L.dazu(schreck, 35.6 - 0.9, -1.5, nass=0.1, spitze=True)
L.dazu(zerr(schlag(120, 28, 1.6, 2.2), 2.5), 35.6, -5, nass=0, spitze=True)
# 37 bis 41,5: er geht hinter den Statuen vorbei
posen = (HIER.parent / "src/shared/MonsterPosen.luau").read_text()
bein, winkel = float(re.search(r"BEINLAENGE = ([\d.]+)", posen)[1]), float(re.search(r"Streife = ([\d.]+)", posen)[1])
je_stud = 2 * math.pi / (4 * bein * math.sin(math.radians(winkel)))
for k in range(1, 40):
    s = 37 + (k - 0.5) * math.pi / je_stud / (24 / 4.5)
    if 37.3 < s < 41.4:
        L.dazu(tempo(alan(f"Schritt{k % 4 + 1}"), 0.77), s - 0.03, -9, seite=0.7 - 1.4 * (s - 37) / 4.5, nass=0.35, spitze=True)
L.dazu(kurve(brummen(6, 38), [(0, 0), (1.5, 1), (4, 1), (6, 0)]), 36.6, -28, nass=0)
L.dazu(alan("Kichern2"), 38.6, -27, seite=-0.2, nass=0.4)
# 41,5 bis 52: heute, Regen, Taschenlampe, hinein, das Tor fällt
regen2 = stueck(1019, 60, 32)
L.breit(regen2, 41.5, -25, [(0, 0), (0.5, 1), (6.5, 1), (8.6, 0.45), (10.5, 0.35), (10.56, 0.07), (13.5, 0.05), (16, 0)], nass=0)
L.dazu(tief(lade(3116, 0.3), 1600), 41.9, -24, seite=0.5, nass=0.3, ort=FERN)
L.dazu(lade(3061, 0, 0.5), 43.4, -16, seite=0.15, nass=0.1, spitze=True)
gehen(L, 47.1, 50.75, -11)
L.dazu(lade(359, 1.1, 2.4), 51.15, -20, seite=0.1, nass=0.3)
L.dazu(kurve(tempo(lade(1134, 1, 3), 0.8), [(0, 0.2), (0.75, 1), (0.8, 0), (3, 0)]), 51.2, -21, nass=0.3)
L.dazu(aufprall(), 52.0, -5.5, nass=0.35, spitze=True)
L.dazu(lade(359, 2.2, 3.5), 52.3, -27, nass=0.5)
# 53 bis 57: allein in der echten Fabrik
L.dazu(kurve(alan("Fabriknacht")[: 6 * SR], [(0, 0), (1.5, 1), (4.2, 1), (6, 0)]), 52.6, -27, nass=0.1)
L.dazu(kurve(brummen(4), [(0, 0), (1.2, 1), (2.4, 1), (4, 0)]), 54.0, -24, nass=0)
L.dazu(schlag(70, 32, 1.4, 3), 54.8, -13, nass=0.3, spitze=True)
L.dazu(alan("Kichern3")[: int(3.4 * SR)], 54.3, -31, seite=-0.2, nass=0.6)

# ------------------------------------------------------------------ Kurze Fassung
K = Spur(5.7)
K.breit(stueck(1019, 100, 11), 0, -23, [(0, 0), (0.15, 1), (1.28, 1), (1.32, 0.12), (5.5, 0)], nass=0)
K.dazu(lade(359, 1.1, 2.4), 0.45, -21, nass=0.3)
K.dazu(kurve(tempo(lade(1134, 1, 3), 0.8), [(0, 0.2), (0.75, 1), (0.8, 0), (3, 0)]), 0.5, -21, nass=0.3)
K.dazu(aufprall(), 1.3, -5.5, nass=0.35, spitze=True)
K.dazu(kurve(brummen(4.2), [(0, 0), (1.2, 1), (2.6, 1), (4.2, 0)]), 1.5, -24, nass=0)
K.dazu(alan("Kichern2")[: int(3.2 * SR)], 1.8, -26, seite=0.3, nass=0.4)

# ------------------------------------------------------------------ Schlussbild
E = Spur(10.2)
E.breit(stueck(1019, 120, 20), 0, -25, [(0, 0), (0.3, 1), (8.2, 0.9), (8.6, 0.25), (10, 0)], nass=0)
gehen(E, 0.3, 2.9, -8)
E.dazu(kurve(lade(1103, 0, 6), [(0, 1), (3, 1), (5.5, 0.2), (6, 0)]), 0.1, -27, nass=0.05, ort=NAH)
E.dazu(tief(kurve(alan("Alarm"), [(0, 0.8), (3.2, 0.6), (6, 0)]), 1200), 0, -31, seite=-0.5, nass=0.6, ort=FERN)
E.dazu(tief(lade(3116, 0.3), 1600), 2.6, -26, seite=0.5, nass=0.3, ort=FERN)
E.dazu(kurve(abspielen(UHR, [(0, 0.86), (2, 0.7), (3.6, 0.35), (4, 0.2)], 4), [(0, 0.6), (3.4, 1), (4, 0)]), 3.3, -27, nass=0.55)
E.dazu(kurve(brummen(6), [(0, 0), (2, 0.7), (4.6, 1), (6, 0)]), 3.2, -25, nass=0)
E.dazu(alan("Kichern1")[: int(4.2 * SR)], 5.7, -19, seite=0.55, nass=0.1)
E.dazu(tempo(alan("Schritt2"), 0.8), 8.75, -13, seite=0.4, nass=0.15, spitze=True)

# ------------------------------------------------------------------ Eine Datei
dauer = {"lang": 57, "kurz": 4.6, "schluss": 9}
stuecke, start, zeilen = [], 0.0, []
for name, sp in (("lang", L), ("kurz", K), ("schluss", E)):
    x = np.stack([hoch(k, 28) for k in sp.x])
    b = np.abs(x); d = b > 0.7
    x[d] = np.sign(x[d]) * (0.7 + 0.22 * np.tanh((b[d] - 0.7) / 0.22))
    x = np.stack([rand(k, 0.004, 0.3) for k in x])
    zeilen.append(f"\t{name} = {start:.3f},")
    stuecke += [x, np.zeros((2, int(0.4 * SR)))]; start += (x.shape[1] + int(0.4 * SR)) / SR
    print(f"{name:8s} {x.shape[1] / SR:5.1f} s  Spitze {np.abs(x).max():.2f}")
ganz = np.concatenate(stuecke, axis=1)
roh = (np.clip(ganz.T, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(HIER / "FilmToene.ogg")], input=roh, check=True)
marken = ", ".join(f"{k} = {v}" for k, v in MARKEN.items())
(HIER.parent / "src/shared/FilmZeiten.luau").write_text("-- Erzeugt von toene/film_mischen.py, nicht von Hand ändern. Wo in FilmToene.ogg welche Tonspur beginnt.\n-- Marken: Sekunden im Film, zu denen Ton und Bild genau zusammentreffen müssen (tests/film.luau vergleicht).\nreturn {\n" + "\n".join(zeilen) + f"\n\tMarken = {{ {marken} }},\n}}\n")
print(f"zusammen {ganz.shape[1] / SR:.1f} s")
