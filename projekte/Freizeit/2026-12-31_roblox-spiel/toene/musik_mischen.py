"""Musik für das ganze Spiel und die Geräusche der neueren Regeln. Quellen: README.md.

Alles liegt hintereinander in MusikToene.ogg, damit ein Upload reicht. Wo was liegt, steht danach in
src/shared/MusikZeiten.luau. Die Musik ist selbst ausgedacht und berechnet, die Spieluhr aus echten Einzeltönen gebaut.

Start: python musik_mischen.py <Ordner für Rohdateien>   (braucht numpy, scipy, ffmpeg)
"""
import pathlib

HIER = pathlib.Path(__file__).parent
exec((HIER / "film_mischen.py").read_text().split("# ------------------------------------------------------------------ Langer Vorspann")[0])

NACHKLANG = 5.0
STUECKE = []


def hz(note):
    halb = {"b": -1, "#": 1}.get(note[1:-1], 0)
    return 440 * 2 ** ((STUFE[note[0]] + halb - 9) / 12 + int(note[-1]) - 4)


def streicher(f, sek, hell=1200, an=0.8, aus=1.2, beben=0.0):
    """Ein Ton von vielen leicht verstimmten Streichern. beben: schnelles Zittern (Tremolo)."""
    n = int((sek + aus) * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for _ in range(5):
        w = f * 2 ** (rng.normal(0, 5) / 1200) * (1 + 0.0025 * np.sin(2 * np.pi * rng.uniform(4.5, 6) * t + rng.uniform(0, 6)))
        x += 2 * ((np.cumsum(w) / SR + rng.random()) % 1) - 1
    x = tief(hoch(x, min(f * 0.8, 400)), hell)
    if beben:
        x *= 1 - beben * (0.5 + 0.5 * np.sin(2 * np.pi * 11 * t + rng.uniform(0, 6)))
    return x * np.interp(t, [0, an, max(an, sek), sek + aus], [0, 1, 1, 0]) / 5


def akkord(sp, noten, t, sek, db, hell=1200, an=0.8, aus=1.4, beben=0.0):
    for k, note in enumerate(noten):
        for seite in (-0.7, 0.7):  # links und rechts je eigene Stimmen
            sp.dazu(streicher(hz(note), sek, hell, an, aus, beben), t, db - 3 - 1.2 * k, seite=seite, nass=0.3)


def glocke(sp, note, t, db, tiefer=1, seite=0.0, nass=0.45):
    sp.dazu(tempo(uhrton(note), 1 / tiefer), t, db, seite=seite, nass=nass, spitze=True)


def kuerzen(x, sek, aus=0.3):
    return rand(x[: int(sek * SR)], 0.003, aus)


PAUKE = zerr(mix((schlag(120, 38, 1.2, 3.5), 0, 1), (tief(rauschen(0.15), 700) * abfall(0.15, 25), 0, 0.4)), 1.8)
TROMMEL = zerr(mix((schlag(170, 60, 0.4, 10), 0, 1), (tief(rauschen(0.12), 2200) * abfall(0.12, 32), 0, 0.5)), 2)
BLECH = band(tempo(lade(616, 0.2, 1.4), 0.5), 200, 4000)


def fertig(name, sp, lufs, sek=None, musik=True, enden=0.4):
    """sek: Länge der Schleife, was darüber hinausklingt, läuft vorne weiter. Ohne sek: einmaliges Stück."""
    x = np.stack([hoch(k, 28) for k in sp.x]) if isinstance(sp, Spur) else np.stack([hoch(sp, 28)] * 2)
    if sek:
        n = int(sek * SR); rest = x[:, n:]; x = x[:, :n].copy(); x[:, : rest.shape[1]] += rest
    laut = np.abs(x).max(0) > np.abs(x).max() * 0.05
    x = x / np.sqrt((x[:, laut] ** 2).mean()) * 10 ** (lufs / 20)
    b = np.abs(x); d = b > 0.7
    x[d] = np.sign(x[d]) * (0.7 + 0.22 * np.tanh((b[d] - 0.7) / 0.22))
    assert np.isfinite(x).all()
    if not sek:
        ende = np.nonzero(np.abs(x).max(0) > 0.0012)[0][-1]
        x = np.stack([rand(k[: ende + 1], 0.002, enden) for k in x])
    STUECKE.append((name, x, bool(sek)))
    print(f"{name:12s} {x.shape[1] / SR:5.1f} s  Spitze {np.abs(x).max():.2f}")


# ------------------------------------------------------------------ Lobby: die Spieluhr, traurig und langsam
V = 0.56; T = 3 * V
KLAGE = ["A5 C6 E6", "D6 C6 A5", "F5 A5 C6", "H5 A5 E5", "D5 F5 A5", "G5 F5 D5", "E5 G#5 H5", "E5 - -"]
UNTER = [("A2", "E3", "C4"), ("F2", "C4", "A3"), ("F2", "C3", "A3"), ("E2", "H3", "G3"), ("D3", "A3", "F4"), ("H2", "F3", "D4"), ("E2", "G#3", "H3"), ("E2", "H3", "E4")]
L = 16 * T
s = Spur(L + NACHKLANG)
for runde in range(2):
    for k, takt in enumerate(KLAGE):
        t = (runde * 8 + k) * T
        for i, note in enumerate(takt.split()):
            if note != "-":
                note = note.replace("G#", "G")  # die Spieluhr hat kein Gis, leicht verstimmt klingt es unheimlich
                glocke(s, note, t + i * V + rng.uniform(0, 0.02), -14 - 3 * (i > 0), seite=0.25)
        glocke(s, UNTER[k][1][0] + "4", t, -22, seite=-0.3)
        akkord(s, UNTER[k], t, T, -27 if runde == 0 else -24, hell=700 if runde == 0 else 1100, an=0.9)
    for k in (3, 7):
        s.dazu(PAUKE, (runde * 8 + k) * T, -20, nass=0.6, ort=FERN, spitze=True)
s.dazu(kurve(brummen(L), [(0, 1), (L, 1)]), 0, -34, nass=0)
fertig("Lobby", s, -23, L)

# ------------------------------------------------------------------ Suchen: fast nichts, aber nie ganz ruhig
L = 64
s = Spur(L + NACHKLANG)
for k, (noten, sek) in enumerate(((("A1", "E2"), 14), (("A1", "F2", "C3"), 13), (("G#1", "E2", "H2"), 14), (("A1", "D#2", "C3"), 14))):
    akkord(s, noten, k * 16, sek, -25, hell=420, an=5, aus=4.5)
for t, noten in ((3, "E5 F5"), (11, "C5 H4"), (22, "A5 G5"), (33, "E5 F5 E5"), (45, "C6 H5"), (55, "A4 G4")):
    for i, note in enumerate(noten.split()):
        glocke(s, note, t + i * 1.7, -23 - 2 * i, tiefer=2, seite=rng.uniform(-0.7, 0.7), nass=0.75)
for t, note in ((8, "H5"), (26, "C6"), (40, "D#5"), (52, "F5")):
    s.dazu(streicher(hz(note), 5, 2600, 3, 3, 0.5), t, -40, seite=rng.uniform(-0.8, 0.8), nass=0.7)
for t in (16.5, 37, 60):
    s.dazu(tempo(BLECH, 0.6), t, -33, seite=rng.uniform(-0.9, 0.9), nass=0.8, ort=FERN)
for t in (0, 16, 32, 48):
    s.dazu(PAUKE, t, -19, nass=0.6, ort=FERN, spitze=True)
fertig("Suche", s, -25, L)

# ------------------------------------------------------------------ Alan ist nah: Zittern über einem dumpfen Puls
L = 16
s = Spur(L + NACHKLANG)
for k, tief_ in enumerate(("A1", "A1", "A#1", "G#1")):
    akkord(s, (tief_, "E3", "D#4"), k * 4, 3.6, -25, hell=900, an=1.2, aus=1.2, beben=0.8)
    akkord(s, (("E6", "F6"), ("F6", "F#6"), ("E6", "F6"), ("D#6", "E6"))[k], k * 4, 3.6, -36, hell=5000, an=1.8, aus=1.0, beben=0.9)
    for i in range(4):
        s.dazu(PAUKE, k * 4 + i, -13 if i % 2 == 0 else -18, nass=0.25, spitze=True)
fertig("Spannung", s, -21, L)

# ------------------------------------------------------------------ Verfolgung und Flucht: gleiche Takte, Flucht mit mehr Druck
def rennen(voll):
    S4 = 0.36; L = 48 * S4
    s = Spur(L + NACHKLANG)
    grund = ["A1", "A1", "C2", "A1", "D2", "D2", "D#2", "E2", "A1", "A1", "C2", "D#2"]
    for k, g in enumerate(grund):
        t = k * 4 * S4
        for i in range(8):  # sägende tiefe Streicher
            f = hz(g) * (2 if i in (3, 6) else 1)
            for seite in (-0.5, 0.5):
                s.dazu(streicher(f * 2, 0.10, 1700, 0.012, 0.09), t + i * S4 / 2, -19 + (2 if i % 2 == 0 else -2), seite=seite, nass=0.12, ort=NAH)
        for i, laut in enumerate((-7, -15, -10, -14)):
            s.dazu(PAUKE if i == 0 else TROMMEL, t + i * S4, laut, nass=0.2, spitze=True)
        s.dazu(TROMMEL, t + 3.5 * S4, -14, seite=0.3, nass=0.2, spitze=True)
        for i in range(8 if voll else 4):
            r = hoch(rauschen(0.05), 6000) * abfall(0.05, 80)
            s.dazu(r, t + i * S4 * (0.5 if voll else 1) + (0 if voll else S4 / 2), -27, seite=0.4, nass=0.1, spitze=True)
        if k % 2 == 0:
            akkord(s, (("A4", "D#5"), ("C5", "F#5"), ("D5", "G#5"), ("D#5", "A5"), ("E5", "A#5"), ("F5", "H5"))[k // 2], t, 8 * S4 * 0.85, -27, hell=3200, an=1.6, aus=0.3, beben=0.5)
        if k % 4 == 3:
            s.dazu(tempo(BLECH, 1.1), t + 2 * S4, -20, seite=-0.5, nass=0.5)
    if voll:  # das Lied der Spieluhr rast mit
        t = 0
        for note, lang in (MELODIE * 3)[:44]:
            if t >= L:
                break
            glocke(s, note, t, -17, seite=-0.3, nass=0.3); t += lang * S4
        for k in range(3):
            s.dazu(tempo(streicher(440, 3.4, 3500, 1.5, 0.4), np.linspace(0.7, 1.5, 6)), k * 16 * S4 + 11 * S4, -26, seite=0.6, nass=0.4)
    return s, L


s, L = rennen(False); fertig("Jagd", s, -17, L)
s, L = rennen(True); fertig("Flucht", s, -16, L)

# ------------------------------------------------------------------ Sieg, Niederlage und kurze Zeichen
s = Spur(12)
for k, (noten, sek) in enumerate(((("F2", "C3", "A3", "F4"), 1.8), (("G2", "D3", "H3", "G4"), 1.8), (("C2", "G3", "E4", "C5"), 4.5))):
    akkord(s, noten, k * 2, sek, -20, hell=2200, an=0.5, aus=1.8)
for t, note in ((0, "A5"), (0.5, "C6"), (1, "F5"), (2, "H5"), (2.5, "D6"), (3, "G5"), (4, "E5"), (4.5, "G5"), (5, "C6")):
    glocke(s, note, t, -11, seite=0.2)
s.dazu(PAUKE, 4, -9, nass=0.4, spitze=True)
fertig("Sieg", s, -18)

s = Spur(11)
leier = abspielen(UHR, [(0, 0.8), (2, 0.62), (4, 0.3), (4.8, 0.1)], 4.8)
s.dazu(kurve(leier, [(0, 1), (4, 0.9), (4.8, 0)]), 0.3, -20, nass=0.5)
akkord(s, ("A1", "D#2", "C3"), 0, 5.5, -22, hell=700, an=0.2, aus=3)
s.dazu(PAUKE, 0, -7, nass=0.5, spitze=True); s.dazu(PAUKE, 5, -10, nass=0.6, ort=FERN, spitze=True)
fertig("Verloren", s, -19)

s = Spur(4)
for t, note in ((0, "E5"), (0.16, "G5"), (0.32, "C6")):
    glocke(s, note, t, -11, nass=0.4)
s.dazu(PAUKE, 0.32, -14, nass=0.5, spitze=True)
fertig("Geschafft", s, -21)

s = Spur(4)
akkord(s, ("D#4", "A4", "E5", "A#5"), 0, 0.5, -16, hell=5000, an=0.01, aus=1.4, beben=0.4)
s.dazu(PAUKE, 0, -5, nass=0.3, spitze=True); s.dazu(tempo(BLECH, 1.4), 0, -16, nass=0.4)
fertig("Entdeckt", s, -15)

# ------------------------------------------------------------------ Filmmusik, läuft genau mit FilmToene.ogg mit
F = Spur(58)
akkord(F, ("A1", "E2"), 0, 2.6, -29, hell=500, an=1, aus=1.5)
WARM = {"C": ("C3", "E3", "G3"), "G": ("G2", "D3", "H3"), "F": ("F2", "C3", "A3"), "A": ("A2", "E3", "C4")}
for k in range(8):  # warme Streicher unter der Spieluhr, im selben Takt
    akkord(F, WARM[BASS[k][0]], 3.2 + k * 1.38, 1.3, -30 + k * 0.6, hell=1500, an=0.35, aus=0.6)
for k, noten in enumerate((("A2", "C4", "E4"), ("A2", "C4", "F4"), ("A#2", "D4", "F#4"))):  # Kessel 13 kocht
    akkord(F, noten, 14.3 + 2 * k, 2, -27 + 2 * k, hell=1500 + 900 * k, an=0.3, aus=0.3, beben=0.5 + 0.2 * k)
for k in range(26):  # Überlauf: Trommeln, die immer dichter werden
    t = 20.4 + 9.35 * (k / 26) ** 0.85
    F.dazu(PAUKE if k % 3 == 0 else TROMMEL, t, -15 + k * 0.15, nass=0.3, spitze=True)
for k, noten in enumerate((("A1", "E3", "C4", "A4"), ("A#1", "F3", "C#4", "A#4"), ("H1", "F#3", "D4", "H4"), ("C2", "F#3", "D#4", "C5"))):
    akkord(F, noten, 20.4 + 2.34 * k, 2.3 if k < 3 else 2.2, -24 + 1.5 * k, hell=2400 + 600 * k, an=0.15, aus=0.12, beben=0.6)
akkord(F, ("E6", "F6"), 32.6, 2.9, -41, hell=6000, an=2.8, aus=0.05, beben=0.8)
akkord(F, ("C2", "F#3", "C4", "H4", "F5"), 35.6, 0.7, -17, hell=5200, an=0.005, aus=1.6, beben=0.3)
F.dazu(PAUKE, 35.6, -7, nass=0.3, spitze=True)
for k in range(5):  # er geht vorbei
    F.dazu(PAUKE, 37 + 0.9 * k, -19, nass=0.4, spitze=True)
akkord(F, ("A1", "D#3"), 37, 3.6, -28, hell=600, an=1, aus=1)
for note, t, sek in (("E3", 41.8, 1.5), ("F3", 43.4, 0.8), ("E3", 44.2, 1.2), ("C3", 45.5, 0.8), ("D3", 46.3, 0.8), ("H2", 47.1, 2.4)):  # heute Nacht: ein einsames Cello
    F.dazu(streicher(hz(note), sek, 1500, 0.2, 0.5), t, -25, seite=-0.2, nass=0.45)
akkord(F, ("A1", "E2"), 41.6, 7.4, -31, hell=500, an=1.5, aus=1)
akkord(F, ("G#1", "D3", "F4"), 48.8, 3.1, -26, hell=1600, an=2.8, aus=0.06, beben=0.6)
F.dazu(PAUKE, 52.0, -6, nass=0.4, spitze=True)
for t, note in ((53.3, "E5"), (53.9, "G5"), (54.5, "C6"), (55.4, "H5")):  # das Lied bricht ab
    glocke(F, note, t, -20, tiefer=1.06, nass=0.7)
akkord(F, ("A1", "D#2"), 53, 3.0, -27, hell=500, an=1.5, aus=1)
fertig("Filmlang", F, -21, enden=0.5)

F = Spur(5.6)
F.dazu(PAUKE, 1.3, -6, nass=0.4, spitze=True)
akkord(F, ("G#1", "D3", "F4"), 0, 1.25, -26, hell=1800, an=1.2, aus=0.05, beben=0.6)
for t, note in ((1.9, "E5"), (2.4, "G5"), (2.9, "C6"), (3.6, "H5")):
    glocke(F, note, t, -18, tiefer=1.06, nass=0.6)
akkord(F, ("A1", "D#2"), 1.5, 2.6, -26, hell=500, an=0.8, aus=0.8)
fertig("Filmkurz", F, -21)

F = Spur(10)
akkord(F, ("F2", "C3", "A3"), 0, 1.6, -26, hell=1500, an=0.6, aus=0.8)
akkord(F, ("C2", "G3", "E4"), 1.7, 1.6, -25, hell=1500, an=0.4, aus=1.2)
akkord(F, ("A1", "D#3", "C4"), 5.2, 3.2, -27, hell=1200, an=2.6, aus=0.15, beben=0.7)
F.dazu(PAUKE, 5.7, -13, nass=0.5, spitze=True)
akkord(F, ("C2", "F#3", "H4"), 8.75, 0.15, -18, hell=4500, an=0.005, aus=0.5)
F.dazu(PAUKE, 8.75, -8, nass=0.3, spitze=True)
fertig("Filmschluss", F, -21)

# ------------------------------------------------------------------ Geräusche, bisher nur Platzhalter
fertig("Dose", hall(mix((lade(246), 0, 1), (lade(249), 0.42, 0.55), (lade(248), 0.75, 0.3), (tempo(lade(247), 1.2), 1.0, 0.18)), FABRIK, 0.3), -15, enden=0.2)
klick = lade(3061, 0, 0.35)
fertig("Batterie", hall(mix((tempo(lade(322, 0.3, 0.55), 1.5), 0, 0.5), (tempo(klick, 1.5), 0.28, 1), (tempo(klick, 1.9), 0.5, 0.7)), GANG, 0.1), -20, enden=0.05)
fertig("Knopf", mix((tempo(klick, 1.3), 0, 1), (kuerzen(uhrton("E5"), 0.5), 0.02, 0.25)), -21, enden=0.1)
seufzer = lade(1405)
fertig("LuftEin", hoch(rand(seufzer[int(0.6 * SR) : int(1.95 * SR)], 0.1, 0.1), 200), -22, enden=0.05)
fertig("LuftAus", rand(seufzer[int(2.0 * SR) : int(3.7 * SR)], 0.02, 0.4), -20, enden=0.1)
knall = mix((tempo(lade(1808), 0.6), 0, 1), (schlag(130, 34, 1.2, 3), 0, 1), (tempo(lade(303), 0.7), 0, 0.7), (tempo(lade(227), 0.9), 0.05, 0.8), (kuerzen(lade(1486), 3.5, 2.5), 0.1, 0.5), (tempo(lade(1023), 0.8), 0, 0.5))
fertig("Rohrbruch", hall(zerr(knall, 1.5), FABRIK, 0.25), -13, enden=0.4)
fertig("Dampf", hall(schleife(6, (rand(lade(1486, 2, 9), 1, 1), 0, 1)), GANG, 0.1)[: 6 * SR], -21, 6)
aufzug = lade(1711)
fahrt = mix((kuerzen(aufzug[int(2.6 * SR) :], 3), 0, 0.8), (tempo(lade(2472, 15.5, 18.3), 0.8), 0.2, 0.7), (tempo(lade(103, 1.9), 0.7), 3.4, 0.9), (kuerzen(tempo(lade(1134, 1, 9), 0.6), 5.5, 2.5), 3.9, 0.55), (kurve(brummen(6), [(0, 0), (1, 1), (4, 0.8), (6, 0)]) * 0.3, 3.7, 1))
fertig("Aufzug", hall(fahrt, FABRIK, 0.25), -18, enden=0.8)
w = 12
wogen = sum(tief(schleife(w, (rand(tempo(lade(nr, a, a + 9), v), 1.5, 1.5), o, 1)), 1600) for nr, a, v, o in ((507, 2, 0.6, 0), (996, 3, 0.55, 4), (219, 5, 0.6, 8)))
wogen += schleife(w, (tief(tempo(lade(495), 0.6), 900), 0, 0.9)) * 0.8 + schleife(w, (rand(tief(rauschen(w + 2), 110), 2, 2), 0, 3))
fertig("Welle", wogen, -17, w)
fluestern = tempo(lade(3255, 7, 11.5), 0.82)[::-1]  # rückwärts, man versteht kein Wort
fertig("Fluestern", mix((hall(fluestern, FABRIK, 0.45), 0, 1), (hall(tempo(fluestern, 0.7), FABRIK, 0.6), 0.3, 0.5)), -23, enden=0.6)
pochen = lade(95, 0, 2.4)
fertig("Rohrschlag", hall(mix((zerr(schlag(210, 150, 0.7, 6), 1.5), 0, 0.6), (tempo(lade(303), 1.3), 0, 0.8), (kuerzen(tempo(pochen, 0.7), 0.5), 0, 0.7)), FABRIK, 0.45), -16, enden=0.3)
fertig("Rolltor", hall(mix((tempo(lade(2475, 5.5, 10.5), 1.3), 0, 0.8), (tempo(lade(103, 1.9), 0.75), 3.5, 1)), FABRIK, 0.3), -16, enden=0.4)
strom = mix((tempo(lade(3061, 0, 0.8), 0.55), 0, 1), (kurve(lade(2118, 1, 4), [(0, 0), (0.15, 1), (1, 0.4), (3, 0)]), 0.1, 0.5), (schlag(90, 45, 1, 4), 0, 0.8))
fertig("Strom", hall(strom, FABRIK, 0.35), -16, enden=0.4)

# ------------------------------------------------------------------ Eine Datei
teile, start, zeilen = [], 0.0, []
for name, x, runde in STUECKE:
    if runde:  # etwas Überlauf an beiden Enden, damit die Schleife nicht knackt
        u = int(0.15 * SR); y = np.concatenate([x[:, -u:], x, x[:, :u]], axis=1); von = start + u / SR
    else:
        y, von = x, start
    y = np.concatenate([y, np.zeros((2, int(0.3 * SR)))], axis=1)
    zeilen.append(f"\t{name} = {{ von = {von:.3f}, bis = {von + x.shape[1] / SR:.3f}, schleife = {str(runde).lower()} }},")
    teile.append(y); start += y.shape[1] / SR
ganz = np.concatenate(teile, axis=1)
roh = (np.clip(ganz.T, -1, 1) * 32767).astype("<i2").tobytes()
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", str(HIER / "MusikToene.ogg")], input=roh, check=True)
(HIER.parent / "src/shared/MusikZeiten.luau").write_text("-- Erzeugt von toene/musik_mischen.py, nicht von Hand ändern. Wo in MusikToene.ogg was liegt.\nreturn {\n" + "\n".join(zeilen) + "\n}\n")
assert start < 415, "Roblox erlaubt höchstens 7 Minuten"
print(f"zusammen {start:.1f} s")
