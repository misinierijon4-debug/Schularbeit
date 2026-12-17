"""Ton, Schnittzeiten und Mundformen für die ElevenLabs-Fassung von Szene 1.

Ersetzt robot.ps1, robot.py und szene1.py. Braucht public/stimmen/*.mp3 (nicht im
Repo) und zeiten.json: gemessene Wortzeiten der neuen Aufnahmen und die Wortbilder
der alten Platzhalterstimme, an denen alle Gesten hängen.
Aufruf: python ton.py   ->  src/Schnitt.ts und public/ton/Szene1.wav
"""
from pathlib import Path
import json, re, subprocess, wave
import numpy as np

RATE, FPS, EINSATZ = 48000, 24, 8
SPF = RATE // FPS
# Der Mund formt einen Laut kurz, bevor man ihn hört (Sekunden).
VORLAUF = .035
FFMPEG = Path('node_modules/@remotion/compositor-win32-x64-msvc/ffmpeg.exe').resolve()
STIMMEN, TON = Path('public/stimmen'), Path('public/ton')
TON.mkdir(exist_ok=True)
zeiten = json.loads(Path('zeiten.json').read_text(encoding='utf8'))
rng = np.random.default_rng(42)

# ---------------------------------------------------------------- Aussprache
LAUTE = dict(z.split(':') for z in """
vance:V AE N S|stop:S T AA P|checking:CH EH K IH NG|your:Y ER|rolex:R OW L EH K S|in:IH N|thirty:TH ER T IY
seconds:S EH K AH N D Z|you'll:Y UW L|watch:W AA CH|human:HH Y UW M AH N|limitation:L IH M IH T EY SH AH N
die:D AY|code:K OW D|is:IH Z|over:OW V ER|we:W IY|write:R AY T|life:L AY F|now:N AW|spare:S P EH R|me:M IY
the:DH AH|ted:T EH D|talk:T AO K|victor:V IH K T ER|four:F AO R|million:M IH L Y AH N|dollars:D AA L ER Z
and:AE N D|all:AO L|i:AY|see:S IY|a:AH|guy:G AY|chair:CH EH R|who:HH UW|slept:S L EH P T|through:TH R UW
his:HH IH Z|alarm:AH L AA R M|does:D AH Z|it:IH T|work:W ER K|or:AO R|am:AE M|funding:F AH N D IH NG
world's:W ER L D Z|most:M OW S T|expensive:IH K S P EH N S IH V|mannequin:M AE N IH K IH N|oh:OW|works:W ER K S
mr:M IH S T ER|neural:N UH R AH L|architecture's:AA R K IH T EH K CH ER Z|locked:L AA K T|motor:M OW T ER
cortex:K AO R T EH K S|primed:P R AY M D|zero:Z IH R OW|latency:L EY T AH N S IY|well:W EH L
almost:AO L M OW S T|v-1:V IY W AH N|only:OW N L IY|start:S T AA R T|version:V ER ZH AH N|two:T UW
already:AO L R EH D IY|half-built:HH AE F B IH L T|by:B AY|christmas:K R IH S M AH S|our:AW ER
nexus:N EH K S AH S|grid:G R IH D|runs:R AH N Z|this:DH IH S|entire:EH N T AY ER|city:S IH T IY|power:P AW ER
transit:T R AE N Z IH T|hospitals:HH AA S P IH T AH L Z|mine:M AY N|ours:AW ER Z|behold:B IH HH OW L D
prototype:P R OW T AH T AY P|frictionless:F R IH K SH AH N L AH S|perfection:P ER F EH K SH AH N|hit:HH IH T
switch:S W IH CH|magnificent:M AE G N IH F AH S AH N T|truly:T R UW L IY|future:F Y UW CH ER|of:AH V
mankind:M AE N K AY N D|sync:S IH NG K|at:AE T|percent:P ER S EH N T|that's:DH AE T S|technically:T EH K N IH K L IY
progress:P R AA G R EH S|calibration:K AE L AH B R EY SH AH N|classic:K L AE S IH K|newborn:N UW B AO R N
give:G IH V|him:HH IH M|second:S EH K AH N D|get:G EH T|thing:TH IH NG|off:AO F|that:DH AE T
curiosity:K Y UH R IY AA S AH T IY|cognitive:K AA G N IH T IH V|engagement:EH N G EY JH M AH N T|right:R AY T
out:AW T|box:B AA K S|are:AA R|you:Y UW|mind:M AY N D|it's:IH T S|glitching:G L IH CH IH NG|smells:S M EH L Z
like:L AY K|burnt:B ER N T|plastic:P L AE S T IH K|moves:M UW V Z|broken:B R OW K AH N|roomba:R UW M B AH
stand:S T AE N D|up:AH P|straight:S T R EY T|say:S EY|greeting:G R IY T IH NG|hello:HH AH L OW|i've:AY V
seen:S IY N|enough:IH N AH F|promised:P R AA M AH S T|god:G AA D|built:B IH L T|circus:S ER K AH S|act:AE K T
fix:F IH K S|friday:F R AY D EY|pull:P UH L|my:M AY|money:M AH N IY|bury:B EH R IY|lawsuits:L AO S UW T S
look:L UH K|hideous:HH IH D IY AH S|years:Y IH R Z|what:W AH T|sight:S AY T|dump:D AH M P|back:B AE K
alley:AE L IY|wipe:W AY P|logs:L AO G Z|oof:UW F""".replace('\n', '|').strip('|').split('|'))
VOKALE = set('AE AH AA AO EH EY UH ER IY IH UW OW AW OY AY'.split())
ZISCH, REIB = set('S Z SH ZH CH JH'.split()), set('F V TH DH HH'.split())
PLOSIV = set('P B T D K G'.split())
# SAPI-Viseme, wie sie mundform() in Regie.ts versteht
VISEM = dict(AE=1, AH=1, AA=2, AO=3, EH=4, UH=4, ER=5, IY=6, IH=6, Y=6, W=7, UW=7, OW=8, HH=12, R=13, L=14,
             S=15, Z=15, SH=16, CH=16, JH=16, ZH=16, TH=17, DH=17, F=18, V=18, T=19, D=19, N=19,
             K=20, G=20, NG=20, P=21, B=21, M=21)
GLEIT = dict(AY=(2, 6), EY=(4, 6), AW=(2, 7), OY=(3, 6))

def mittel(l):
    return 11 if l in GLEIT or l in ('OW', 'ER', 'AE', 'AA', 'AO') else 8 if l in VOKALE else \
        8 if l in ZISCH else 5 if l in PLOSIV else 6

# ------------------------------------------------------------------ Aufnahmen
def lesen(name):
    ziel = TON / (name + '.wav')
    if not ziel.exists():
        subprocess.run([str(FFMPEG), '-v', 'error', '-i', str(STIMMEN / (name + '.mp3')), '-ac', '1', '-ar',
                        str(RATE), '-c:a', 'pcm_s16le', str(ziel)], check=True)
    with wave.open(str(ziel)) as w:
        a = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float)
    # Hochpass bei etwa 65 Hz: entfernt Gleichanteil und Rumpeln, nicht die Stimme
    X, fr = np.fft.rfft(a), np.fft.rfftfreq(len(a), 1 / RATE)
    return np.fft.irfft(X / (1 + (65 / np.maximum(fr, 1e-6)) ** 4) ** .5, n=len(a))

def rampe(a, ms=8):
    n = round(ms * RATE / 1000)
    a = a.copy(); a[:n] *= np.linspace(0, 1, n); a[-n:] *= np.linspace(1, 0, n)
    return a

NAMEN = {i: next(k for k in zeiten['neu'] if k.startswith(f'S1-{i:02}')) for i in range(1, 14)}
# Störgeräusche, die stumm geschaltet werden: {Zeile: [(von, bis)]}
STUMM = {}
# Herausgeschnittene Stellen. Ben sagt „Ours“ in Zeile 4 doppelt, das erste entfällt.
RAUS = {4: [(11.80, 12.56)]}
# Hörbare Pause vor „technically progress“.
PAUSE = {6: [(3.78, .25)]}

def merkmale(a):
    h, n = RATE // 100, RATE // 40
    b = np.pad(a, (n // 2, n))
    F = np.abs(np.fft.rfft(np.stack([b[i * h:i * h + n] * np.hanning(n) for i in range(len(a) // h)]))) ** 2
    fr = np.fft.rfftfreq(n, 1 / RATE)
    e = 10 * np.log10(F.sum(1) + 1)
    return e - np.percentile(e, 93), F[:, fr > 3600].sum(1) / (F.sum(1) + 1)

def wertung(l, e, hf):
    if l in VOKALE: return -np.maximum(0, -9 - e) / 5 - 3 * hf
    if l in ZISCH: return 3.4 * hf - 1.5
    if l in PLOSIV: return -np.maximum(0, e + 17) / 6
    if l in REIB: return -np.abs(e + 17) / 13 + .5 * hf
    return -np.abs(e + 8) / 11 - 1.8 * hf

def ausrichten(laute, e, hf):
    """Beste Lautgrenzen innerhalb eines Wortes (dynamische Programmierung, 10-ms-Raster)."""
    T, N = len(e), len(laute)
    if T < 2 * N: return [round(T * j / N) for j in range(N + 1)]
    soll = np.array([mittel(l) for l in laute], float); soll *= T / soll.sum()
    best = np.full((N + 1, T + 1), -1e9); von = np.zeros((N + 1, T + 1), int); best[0, 0] = 0
    for j, l in enumerate(laute):
        c = np.r_[0, np.cumsum(wertung(l, e, hf))]
        for t in range(2 * (j + 1), T - 2 * (N - j - 1) + 1):
            s = np.arange(2 * j, t - 1)
            d = t - s
            w = best[j, s] + c[t] - c[s] - 1.7 * np.log(d / soll[j]) ** 2
            q = w.argmax(); best[j + 1, t], von[j + 1, t] = w[q], s[q]
    g = [T]
    for j in range(N, 0, -1): g.append(int(von[j, g[-1]]))
    return g[::-1]

takes, worte, formen, ende, laut = {}, {}, {}, {}, {}
NACHDRUCK = {1: 1, 2: .96, 3: .92, 4: 1, 5: .9, 6: .9, 7: 1.06, 8: 1.16, 9: 1.08, 10: 1.14, 11: .86, 12: .92, 13: .82}
for i, name in NAMEN.items():
    a = lesen(name)
    for x, y in STUMM.get(i, []):
        p, q = round(x * RATE), round(y * RATE); r = RATE // 100
        a[p:q] = 0; a[q:q + r] *= np.linspace(0, 1, r)
        if p: a[p - r:p] *= np.linspace(1, 0, r)
    w = [[t, x, y] for t, x, y in zeiten['neu'][name]]
    for t, d in PAUSE.get(i, []):
        p, r = round(t * RATE), RATE // 50
        a = np.r_[a[:p - r], a[p - r:p] * np.linspace(1, 0, r), np.zeros(round(d * RATE)), a[p:p + r] * np.linspace(0, 1, r), a[p + r:]]
        w = [[n, x + d * (x > t), y + d * (y > t)] for n, x, y in w]
    for t, u in RAUS.get(i, []):
        p, q, r = round(t * RATE), round(u * RATE), RATE // 50
        naht = a[p - r:p] * np.linspace(1, 0, r) + a[q - r:q] * np.linspace(0, 1, r)
        a = np.r_[a[:p - r], naht, a[q:]]
        w = [[n, x - (u - t) * (x > t), y - (u - t) * (y > t)] for n, x, y in w]
    ab = max(0, w[0][1] - .10)
    a, w = a[round(ab * RATE):], [[n, x - ab, y - ab] for n, x, y in w]
    a = rampe(a[:round((w[-1][2] + .32) * RATE)])
    e, hf = merkmale(a)
    folge = []
    for j, (n, x, y) in enumerate(w):
        lo = max(0, x - .05 if j == 0 else max(x - .05, (x + w[j - 1][2]) / 2))
        hi = y + .05 if j + 1 == len(w) else min(y + .05, (y + w[j + 1][1]) / 2)
        p, q = round(lo * 100), min(len(e), round(hi * 100))
        L = LAUTE[re.sub(r"[^a-z0-9'-]", '', n.lower())].split()
        g = ausrichten(L, e[p:q], hf[p:q])
        folge += [(l, (p + g[k]) / 100, (p + g[k + 1]) / 100) for k, l in enumerate(L)]
    # Je Filmbild die sichtbarste Mundform. Lippenschlüsse gehen nie verloren.
    n, vor = int(np.ceil(len(a) / SPF)), round(VORLAUF * RATE)
    pegel = np.array([np.abs(a[f * SPF + vor:(f + 1) * SPF + vor]).mean() if f * SPF + vor < len(a) else 0 for f in range(n)])
    bezug = np.percentile(pegel[pegel > pegel.max() * .12], 88)
    bild = [[min(100, round(86 * NACHDRUCK[i] * min(1.2, v / bezug) ** .7)), 0] for v in pegel]
    for f in range(n):
        x, y, best = f / FPS + VORLAUF, (f + 1) / FPS + VORLAUF, .008
        for l, s, t in folge:
            teile = [(VISEM[l], s, t)] if l in VISEM else [(GLEIT[l][0], s, s + .6 * (t - s)), (GLEIT[l][1], s + .6 * (t - s), t)]
            for v, s2, t2 in teile:
                u = (min(y, t2) - max(x, s2)) * (2.1 if v == 21 else 1.7 if v == 18 else 1.15 if v < 12 else 1)
                if u > best: best, bild[f][1] = u, v
    for l, s, t in folge:
        if VISEM.get(l) in (18, 21):
            f = max(0, int(((s + t) / 2 - VORLAUF) * FPS))
            if f < n and not any(bild[g][1] == VISEM[l] for g in range(max(0, f - 1), min(n, f + 2))): bild[f][1] = VISEM[l]
    takes[i], formen[i], ende[i] = a, bild, EINSATZ + round(w[-1][2] * FPS)
    worte[i] = []
    for n_, x, y in w:
        x = EINSATZ + x * FPS
        worte[i] += [x, x + (y - w[0][1] + w[0][1]) * 0 + (y * FPS + EINSATZ - x) * .45] if n_.startswith('V-1') else [x]
    stimm = np.abs(a) > 0
    r = np.sqrt(np.convolve(a ** 2, np.ones(4800) / 4800, 'same')); laut[i] = np.sqrt((r[r > r.max() * .18] ** 2).mean())

# ---------------------------------------------------------- Schnitt und Takt
altwort = {int(k): [f for _, f in v] for k, v in zeiten['alt'].items()}
altlang = {int(k): v + 11 for k, v in zeiten['altlaenge'].items()}
altlang.update({5: 120, 6: 144, 7: 168, 12: altlang[12] + 32})
EINST = {1: 2, 2: 3, 3: 4, 4: 5, 5: 9, 6: 10, 7: 11, 8: 14, 9: 15, 10: 17, 11: 19, 12: 21, 13: 23}
# Luft nach dem letzten Wort, je nach Wirkung: Pointen und Verlegenheit länger, Panik kürzer.
LUFT = {1: 10, 2: 9, 3: 15, 5: 14, 6: 15, 7: 18, 8: 4, 9: 7, 10: 5, 11: 22}
lang = {1: 120, 6: 72, 7: 120, 8: 72, 12: 120, 13: 48, 16: 132, 18: 48, 20: 120, 22: 72}
anker = {}
for i, s in EINST.items():
    A, N = altwort[i], worte[i]
    assert len(A) == len(N), i
    if i in LUFT: lang[s] = ende[i] + LUFT[i]
    if i == 4: taste = round(N[-1] + 3); lang[5] = taste + 22
    if i == 12: lang[21] = round(N[-1] + 10) + altlang[12] - 225
    # Weicher Takt: nur Satzanfänge und jeweils letzte Wörter als Anker
    grenzen = [0] + [j for j in range(1, len(A)) if A[j] - A[j - 1] > 14 or N[j] - N[j - 1] > 15] + [len(A)]
    punkte = []
    for p, q in zip(grenzen, grenzen[1:]):
        for j in {p, q - 1}: punkte.append((N[j], A[j]))
    punkte.sort()
    if i == 12: punkte += [(N[-1] + 10, 225), (N[-1] + 10 + 55, 280)]
    elif i == 13: punkte += [(N[-1] + 20, A[-1] + 20)]
    elif i == 4: punkte += [(N[-1] + 3, 444), (N[-1] + 25, 466)]
    else: punkte += [(lang[s], altlang[i])]
    sauber = [(0, 0)]
    for x, y in punkte:
        if x - sauber[-1][0] >= 3 and y - sauber[-1][1] >= 3: sauber.append((round(x, 1), y))
    # Kurze Ausreißer glätten, sonst zuckt eine Geste zwischen zwei Wörtern
    while True:
        eng = [j for j in range(1, len(sauber) - 1) if sauber[j][0] - sauber[j - 1][0] < 16
               and not .55 < (sauber[j][1] - sauber[j - 1][1]) / (sauber[j][0] - sauber[j - 1][0]) < 1.6]
        if not eng or i == 12 and eng[0] >= len(sauber) - 2: break
        sauber.pop(max(1, eng[0] - 1) if eng[0] > 1 else eng[0])
    anker[i] = sauber
# Zwischenschnitte in 1.05: Schalterleiste, Vance hört „All mine“, Tastendruck
alle = [w for w, _ in zeiten['alt']['4']]
blende = round(worte[4][alle.index('Version')] - 6)
cuts5 = dict(schalter=[blende, blende + 33], vance=[round(worte[4][alle.index('All')] + 1), round(worte[4][alle.index('Ours')] - 2)], taste=taste)
abgang = round(worte[12][-1] + 10)
lang[23] = round(worte[13][next(j for j, (w, _) in enumerate(zeiten['alt']['13']) if w == 'it')])
lang[24] = ende[13] + 48 - lang[23]
start = [0, 0]
for s in range(1, 25): start.append(start[-1] + lang[s])
Path('src/Schnitt.ts').write_text(
    '// Generiert mit ton.py. Zeitangaben in Bildern (24 B/s) ab 0.\n'
    f'export const start: number[] = {json.dumps(start)};\n'
    '// Zwischenschnitte in 1.05 und Vance’ erster Schritt in 1.21.\n'
    f'export const cuts5 = {json.dumps(cuts5)};\nexport const abgang = {abgang};\n'
    '// Je Bild [Pegel in Prozent, Visem], beginnend mit dem Einsatz der Stimme.\n'
    f'export const sprechdaten: Record<number, [number, number][]> = {json.dumps(formen, separators=(",", ":"))};\n'
    '// Weicher Takt: [Bild jetzt, Bild der früheren Fassung]. Daran hängen Gesten und Blicke.\n'
    f'export const anker: Record<number, [number, number][]> = {json.dumps(anker, separators=(",", ":"))};\n'
    '// Wortgenau: [Bild der früheren Fassung, Bild jetzt]. Daran hängen Betonungen und Lidschläge.\n'
    f'export const worte: Record<number, [number, number][]> = {json.dumps({i: [[0, 0]] + [[a, round(n, 1)] for a, n in zip(altwort[i], worte[i])] + [[b, a] for a, b in anker[i] if b > altwort[i][-1] + 2] for i in worte}, separators=(",", ":"))};\n',
    encoding='utf8')

# -------------------------------------------------------------------- Mischung
mix = np.zeros(start[25] * SPF + RATE)

def add(s, f, a):
    j = round((start[s] + f) * SPF)
    mix[j:j + len(a)] += a

# Gleiche Grundlautheit für alle drei Stimmen, darauf der Ausdruck in dB.
AUSDRUCK = {1: 0, 2: -.3, 3: -.6, 4: 0, 5: -.5, 6: -.8, 7: .5, 8: 2.2, 9: .6, 10: 1.6, 11: -1.3, 12: -.4, 13: -1}
for i, s in EINST.items():
    add(s, EINSATZ, takes[i] * 5300 / laut[i] * 10 ** (AUSDRUCK[i] / 20))

# Geräusche wie in der früheren Fassung, mit denselben Bildnummern wie in SzeneEins.
def time(seconds): return np.arange(round(seconds * RATE)) / RATE
def tone(t, hz): return np.sin(2 * np.pi * t * hz)
def noise(t, n=1):
    r = np.convolve(rng.normal(size=len(t) // 2 + 1), np.ones(n) / np.sqrt(n), mode='same')
    return np.interp(np.arange(len(t)) / 2, np.arange(len(r)), r)
def hit(shot, frame, hz, level):
    t = time(.34)
    add(shot, frame, level * (.65 * tone(t, hz * (1 - .98 * t)) + .24 * noise(t, 12)) * np.exp(-22 * t))
    add(shot, frame + 1.6, .19 * level * noise(t, 8) * np.exp(-24 * t))
def shuffle(shot, frame, volume):
    t = time(.21)
    add(shot, frame, volume * np.sin(np.pi * t / .21) ** 2 * noise(t, 16))
    hit(shot, frame + 2, 123, volume * 4)
def chime(shot, frame):
    t = time(.84)
    add(shot, frame, (tone(t, 1480) + .41 * tone(t, 2963) + .21 * tone(t, 4400)) * 3000 * np.exp(-6.4 * t))
def room(s, f, bis, aus=.125):
    t = time(bis / FPS - (start[s] + f) / FPS)
    fade = np.clip(np.minimum(t * 8, (t[-1] - t) / aus), 0, 1)
    add(s, f, fade * (82 * tone(t, 100) + 34 * tone(t, 203) + 48 * noise(t, 32)))

with wave.open('public/geraeusche/labor.wav') as w:
    alt, r0 = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float), w.getframerate()
add(6, 0, np.interp(np.arange(round(len(alt) * RATE / r0)) * r0 / RATE, np.arange(len(alt)), alt))
room(1, 0, start[6]); room(9, 0, start[18]); room(19, 0, start[24] - lang[23] + ende[13] + 4, .5)
for frame in [4, 7, 10, 15, 20, 24, 28, 33, 36, 45, 49, 54, 57, 63, 69, 76, 80, 87, 89, 92, 97, 101, 108, 111, 116]:
    t = time(.08)
    add(1, frame, (noise(t, 4) * 1200 + tone(t, rng.uniform(560, 850)) * 1420) * np.exp(-80 * t))
for f in [0, 47, 95]:
    t = time(.066); add(1, f, 1460 * tone(t, 2112) * np.exp(-71 * t))
for f in (32, 54): shuffle(1, f, 228)
hit(5, cuts5['schalter'][0] + 15, 206, 3900)
hit(5, taste + 9, 420, 4200)
for f in (18, 32, 49, 63, 91, 104): shuffle(12, f, 790)
chime(12, 74); hit(13, 18, 173, 5900); chime(13, 30)
for f in (15, 36, 78, 87, 105, 112): shuffle(16, f, 535)
hit(16, 92, 105, 8200); hit(16, 118, 92, 6650)
hit(17, 15, 126, 4700); shuffle(17, 22, 670)
for f, hz in ((1, 610), (7, 439)):
    t = time(.19); add(18, f, 3650 * (tone(t, hz) + .19 * tone(t, 3 * hz)) * np.sin(np.pi * t / .19) ** .45)
knopf = float(np.interp(26, [b for _, b in anker[12]], [a for a, _ in anker[12]]))
hit(21, knopf, 343, 2100)
for f in (2, 9, 17, 24, 32): shuffle(21, abgang + f, 725)
hit(21, abgang + 42, 82, 13200); hit(21, abgang + 43, 262, 4900)
t = time(.62); add(21, abgang + 42, noise(t, 29) * 2050 * np.exp(-8 * t))

# Lewis’ „Oof!“ und V-1s stimmloser Atem aus den geklonten Stimmen
def stueck(name, x, y, rms):
    a = rampe(lesen(name)[round(x * RATE):round(y * RATE)], 25)
    return a * rms / np.sqrt((a ** 2).mean())
add(16, 90, stueck('S1-X2_ASSISTANT', .95, 1.6, 3600))
add(20, 2, stueck('S1-X1_V-1', .04, .56, 520))
add(20, 23, stueck('S1-X1_V-1', 1.04, 1.92, 1500))
add(20, 43, stueck('S1-X1_V-1', 2.24, 2.94, 950))

# Spitzenbegrenzung mit Vorausschau: unter der Schwelle bleibt die Stimme unverändert.
mix = mix[:start[25] * SPF]
grenze, n = 24500, RATE // 200
huell = np.abs(mix)
for d in (1, 2, 4, 8, 16, 32, 64, n - 127): huell = np.maximum(huell, np.maximum(np.roll(huell, d), np.roll(huell, -d)))
g = np.minimum(1, grenze / np.maximum(huell, 1))
mix = mix * np.convolve(g, np.hanning(n) / np.hanning(n).sum(), 'same')
with wave.open(str(TON / 'Szene1.wav'), 'wb') as out:
    out.setparams((1, 2, RATE, 0, 'NONE', 'NONE'))
    out.writeframes(np.clip(mix, -32000, 32000).astype('<i2').tobytes())
print('Schnitt 1.05', cuts5, 'Abgang', abgang, 'Spitze', round(20 * np.log10(np.abs(mix).max() / 32768), 1), 'dB')

if __name__ == '__main__':
    print('Start', start, f'{start[-1] / FPS:.1f} s')
    for i in anker:
        st = [(round((b[1] - a[1]) / (b[0] - a[0]), 2)) for a, b in zip(anker[i], anker[i][1:])]
        print(f'{i:2} Einst. {EINST[i]:2} Länge {lang[EINST[i]]:3} Ende {ende[i]:3} RMS {laut[i]:5.0f}  Tempo', st)
        print('    ', ' '.join(f'{w}:{n:.0f}' for (w, _), n in zip(zeiten['alt'][str(i)], worte[i])))
