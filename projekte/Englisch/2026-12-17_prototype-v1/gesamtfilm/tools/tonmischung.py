#!/usr/bin/env python3
"""Stimmen angleichen und jede Szene neu mischen.

Eingang: getrennte Spuren aus stems.py (build/stems/) und die Ebenen aus mix_szene3.py /
mix_szene4.py. Bearbeitet wird nur der Klang, nie das Timing: jede Zeile bleibt auf dem
Sample, auf dem sie in der freigegebenen Szene lag.

Für jede Sprechzeile, im Fenster [Start - 0,15 s, Ende + 0,45 s]:
  1. Sprecher-EQ: Hochpass gegen Rumpeln; bei V-1 (Erijon) zusätzlich weniger Bass um 220 Hz
     und etwas Präsenz bei 3,2 kHz. Das Audit maß bei ihm +4 bis +8 dB mehr Bass als bei
     den anderen Stimmen.
  2. De-Esser: Zischlaute über 4,5 kHz werden nur dann leiser, wenn sie gegenüber dem
     Rest der Stimme hervorstechen.
  3. Kompressor (2,2:1, Einsatz 8 dB unter den lautesten Silben, höchstens 8 dB Absenkung).
  4. Pegel: Abstand der Zeile zum Szenenmittel halbiert (Rufe bleiben lauter, leise Takes
     werden lauter), alle Szenen auf denselben Dialogpegel. Atemgeräusche behalten ihren
     Abstand.
Danach bekommt jede Szene ihren Raum (Labor: dieselbe Impulsantwort wie die Geräusche in
Szene 4; Gasse: Wandreflexionen wie bei der Gassen-Foley in Szene 2; Park: kurzer, offener
Nachhall). Atmo und Musik weichen der Stimme aus (Ducking), Geräusche nur leicht.

Ausgabe: build/szeneN-ton.wav (fertige Szenenmischung), build/szeneN-stimme.wav (nur
Stimmen samt Raum, Bezug für die Pegel im Gesamtfilm), build/ton-bericht.json.
"""
import json
from collections import defaultdict

import numpy as np
import pyloudnorm as pyln
from scipy import ndimage, signal

from audio import G, ROOT, SR, db, load, loudness, write_wav

ST = G / "build/stems"
METER = pyln.Meter(SR)
DIALOG = -20.0          # Zeilenpegel in der Szenenmischung (LUFS); den Endpegel setzt gesamtfilm.py
SPREAD = 0.5            # Anteil des ursprünglichen Abstands zum Szenenmittel, der erhalten bleibt
LEAD, TAIL = 0.15, 0.45

# Positionen wie in den Szenenskripten (Szene 1: mix_scene1_revision.py)
PAN_S1 = {"VICTOR": 0.0, "VANCE": -0.115, "ASSISTANT": 0.112, "V-1": -0.03}
# Zeilen aus dem dunklen Türrahmen (4.47) klingen ferner: mehr Raum
SEND_EXTRA = {"S4-31": 7.0, "S4-32": 7.0}


# ---------------------------------------------------------------- Filter
def biquad(kind, f0, gain_db=0.0, q=0.707):
    """RBJ-Kochbuch-Biquad als SOS."""
    a_ = 10 ** (gain_db / 40)
    w = 2 * np.pi * f0 / SR
    cw, sw = np.cos(w), np.sin(w)
    al = sw / (2 * q)
    if kind == "peak":
        b = [1 + al * a_, -2 * cw, 1 - al * a_]
        a = [1 + al / a_, -2 * cw, 1 - al / a_]
    elif kind == "lowshelf":
        s2 = 2 * np.sqrt(a_) * al
        b = [a_ * ((a_ + 1) - (a_ - 1) * cw + s2), 2 * a_ * ((a_ - 1) - (a_ + 1) * cw), a_ * ((a_ + 1) - (a_ - 1) * cw - s2)]
        a = [(a_ + 1) + (a_ - 1) * cw + s2, -2 * ((a_ - 1) + (a_ + 1) * cw), (a_ + 1) + (a_ - 1) * cw - s2]
    else:
        raise ValueError(kind)
    return np.array([[*(np.array(b) / a[0]), 1.0, a[1] / a[0], a[2] / a[0]]])


def hpf(f0, order=2):
    return signal.butter(order, f0, "highpass", fs=SR, output="sos")


EQ = {
    "Erijon": [hpf(90), biquad("lowshelf", 220, -4.0, 0.8), biquad("peak", 3200, 1.5, 1.0)],
    None: [hpf(70)],
}


def eq(x, speaker):
    sos = np.vstack(EQ.get(speaker, EQ[None]))
    return signal.sosfilt(sos, x, axis=0).astype(np.float32)


def env(x, ms):
    n = max(1, int(SR * ms / 1000))
    return np.sqrt(np.maximum(ndimage.uniform_filter1d(x * x, n, mode="constant"), 1e-12))


def hold_smooth(g, hold_ms, smooth_ms):
    """Absenkung halten (Minimum) und weich ausklingen lassen."""
    g = ndimage.minimum_filter1d(g, max(1, int(SR * hold_ms / 1000)))
    return ndimage.uniform_filter1d(g, max(1, int(SR * smooth_ms / 1000)))


def deess(x):
    """Zerlegt nullphasig in < 4,5 kHz und Rest; senkt nur den hohen Teil, wenn er heraussticht."""
    lo = signal.sosfiltfilt(signal.butter(4, 4500, "lowpass", fs=SR, output="sos"), x, axis=0).astype(np.float32)
    hi = x - lo
    m, mh = x.mean(1), hi.mean(1)
    ratio = env(mh, 6) / env(m, 25)
    thr, r = db(-10), 3.0
    g = np.where(ratio > thr, (thr / ratio) ** (1 - 1 / r), 1.0)
    g = hold_smooth(np.maximum(g, db(-8)), 8, 6)
    return lo + hi * g[:, None], float(20 * np.log10(g.min()))


def compress(x):
    m = x.mean(1)
    lvl = 20 * np.log10(env(m, 12))
    active = lvl > lvl.max() - 30
    if active.sum() < SR * 0.1:
        return x, 0.0
    thr = np.percentile(lvl[active], 95) - 8
    gr = np.clip((thr - lvl) * (1 - 1 / 2.2), -8, 0)
    g = hold_smooth(db(gr), 30, 40)
    return x * g[:, None], float(gr.min())


def lufs(x):
    if len(x) < int(0.45 * SR):
        x = np.pad(x, ((0, int(0.45 * SR) - len(x)), (0, 0)))
    v = METER.integrated_loudness(x)
    return v if np.isfinite(v) else -70.0


# ---------------------------------------------------------------- Räume
def ir_lab(rt60=0.52):
    """Wie make_lab_reverb_ir() in video-szene4/tools/mix_s4.py (gleicher Raum wie die Geräusche)."""
    n = int(SR * rt60)
    rng = np.random.default_rng(4049)
    t = np.arange(n, dtype=np.float32) / SR
    ir = np.zeros((n, 2), np.float32)
    for sec, l_amp, r_amp in [(0.009, 0.42, 0.28), (0.017, 0.25, 0.38), (0.028, 0.30, 0.20),
                              (0.041, 0.18, 0.24), (0.058, 0.14, 0.16)]:
        ir[int(sec * SR)] += (l_amp, r_amp)
    tail = rng.normal(0, 0.08, (n, 2)).astype(np.float32) * np.exp(-6.9 * t / rt60)[:, None]
    tail = signal.sosfilt(signal.butter(2, 2600, "lowpass", fs=SR, output="sos"), tail, axis=0)
    k = int(0.025 * SR)
    tail[:k] *= np.linspace(0, 1, k)[:, None]
    ir += tail
    return ir / np.sqrt(np.sum(ir ** 2) / 2)


def ir_gasse():
    """Enge Gasse: zwei Reflexionen der Gegenwand (33 / 69 ms wie die Foley in Szene 2), kurzer Rest."""
    n = int(SR * 0.4)
    rng = np.random.default_rng(1417)
    t = np.arange(n) / SR
    ir = np.zeros((n, 2), np.float32)
    for sec, l_amp, r_amp in [(0.004, 0.35, 0.35), (0.033, 0.32, 0.22), (0.069, 0.16, 0.24), (0.102, 0.08, 0.06)]:
        ir[int(sec * SR)] += (l_amp, r_amp)
    tail = rng.normal(0, 0.05, (n, 2)) * np.exp(-6.9 * t / 0.35)[:, None]
    tail = signal.sosfilt(signal.butter(2, [250, 3500], "bandpass", fs=SR, output="sos"), tail, axis=0)
    ir += tail.astype(np.float32)
    return ir / np.sqrt(np.sum(ir ** 2) / 2)


def ir_park():
    """Draußen auf der Bank: kaum Wände, nur ein kurzer, dunkler Hauch von Raum."""
    n = int(SR * 0.3)
    rng = np.random.default_rng(3)
    t = np.arange(n) / SR
    ir = np.zeros((n, 2), np.float32)
    ir[int(0.006 * SR)] += (0.3, 0.26)  # Boden
    tail = rng.normal(0, 0.05, (n, 2)) * np.exp(-6.9 * t / 0.25)[:, None]
    tail = signal.sosfilt(signal.butter(2, [200, 3000], "bandpass", fs=SR, output="sos"), tail, axis=0)
    k = int(0.012 * SR)
    tail[:k] *= np.linspace(0, 1, k)[:, None]
    ir += tail.astype(np.float32)
    return ir / np.sqrt(np.sum(ir ** 2) / 2)


ROOMS = {"s1": (ir_lab(), -17.0), "s2": (ir_gasse(), -18.0), "s3": (ir_park(), -24.0), "s4": (ir_lab(), -16.0)}


# ---------------------------------------------------------------- Hilfen
def fit(x, n):
    x = x if x.ndim == 2 else np.stack([x, x], 1)
    return np.pad(x, ((0, max(0, n - len(x))), (0, 0)))[:n].astype(np.float32)


def duck_curve(voice, depth_db, attack=0.06, release=0.45):
    """Absenkung (linear) für Atmo/Musik, gesteuert von der fertigen Stimme."""
    lvl = 20 * np.log10(env(voice.mean(1), 30))
    amount = np.clip((lvl + 50) / 15, 0, 1)                       # ab -50 dBFS einsetzend, voll ab -35
    amount = ndimage.maximum_filter1d(amount, int(SR * release))  # halten
    amount = ndimage.uniform_filter1d(amount, int(SR * attack * 2))
    return db(-depth_db * amount).astype(np.float32)[:, None]


def loop_bed(clip, n, xf):
    out = np.zeros((n, 2), np.float32)
    k = int(xf * SR)
    pos = 0
    while pos < n:
        c = clip.copy()
        if pos:
            c[:k] *= np.linspace(0, 1, k)[:, None]
        c[-k:] *= np.linspace(1, 0, k)[:, None]
        j = min(n, pos + len(c))
        out[pos:j] += c[: j - pos]
        pos += len(clip) - k
    return out


# ---------------------------------------------------------------- Stimmen
def voices(scene, raw, lines, n):
    """Bearbeitet alle Zeilen einer Szene. raw: (n,2) oder mono (Szene 1: Panorama je Rolle)."""
    mono = raw.ndim == 1
    raw = np.pad(raw, (0, n - len(raw)) if mono else ((0, n - len(raw)), (0, 0)))[:n]
    out = np.zeros((n, 2), np.float32)
    send = np.zeros(n, np.float32)
    # Fenster je Zeile; wo sich Fenster überlappen, teilen sie sich die Samples (Summe = 1)
    wins = []
    for z in lines:
        a, b = max(0, int((z["start"] - LEAD) * SR)), min(n, int((z["ende"] + TAIL) * SR))
        w = np.ones(b - a, np.float32)
        r = int(0.03 * SR)
        w[:r] *= np.linspace(0, 1, r)
        w[-r:] *= np.linspace(1, 0, r)
        wins.append((a, b, w))
    cover = np.zeros(n, np.float32)
    for a, b, w in wins:
        cover[a:b] += w
    share = np.where(cover > 1, 1 / np.maximum(cover, 1e-9), 1).astype(np.float32)
    # Rest außerhalb aller Fenster (z. B. ausgeblendete Enden) bleibt unbearbeitet erhalten
    leftover = (1 - np.minimum(cover, 1))
    rest = (raw * leftover) if mono else raw * leftover[:, None]
    out += fit(rest, n)

    pre = [lufs(fit(raw[a:b], b - a)) for a, b, _ in wins]
    speech = [p for p, z in zip(pre, lines) if not z["atem"]]
    mid = float(np.median(speech))
    report = []
    for (a, b, w), z, p in zip(wins, lines, pre):
        seg = raw[a:b] * (w * share[a:b] if mono else (w * share[a:b])[:, None])
        if mono:
            ang = (PAN_S1.get(z["rolle"], 0.0) + 1) * np.pi / 4
            seg = np.stack([seg * np.cos(ang), seg * np.sin(ang)], 1) * np.sqrt(2)
        pad = int(0.2 * SR)
        x = np.pad(seg, ((pad, pad), (0, 0))).astype(np.float32)
        x = eq(x, z["sprecher"])
        x, ds = deess(x)
        x, gr = compress(x)
        x = x[pad:-pad]
        now = lufs(x)
        offset = (p - mid) if z["atem"] else SPREAD * float(np.clip(p - mid, -6, 6))
        target = DIALOG + offset
        g = target - now
        x *= db(g)
        out[a:b] += x
        send[a:b] += x.mean(1) * db(SEND_EXTRA.get(z["id"], 0.0))
        report.append(dict(id=z["id"], rolle=z["rolle"], sprecher=z["sprecher"], t=round(z["start"], 2),
                           vorher=round(p, 1), nachher=round(lufs(x), 1), gain=round(g, 1),
                           deesser_db=round(ds, 1), kompressor_db=round(gr, 1)))
    ir, wet_db = ROOMS[scene]
    wet = signal.fftconvolve(send[:, None] * np.ones((1, 2), np.float32), ir, axes=0)[:n].astype(np.float32)
    return out, wet * db(wet_db), report


def shift_of(raw, n):
    return DIALOG - loudness(fit(raw, n))


def scene_mix(scene, lines, n):
    raw = np.load(ST / f"{scene}_stimme.npy")
    dry, wet, rep = voices(scene, raw, lines, n)
    voice = dry + wet
    beds = {}
    if scene == "s1":
        rest = fit(np.load(ST / "s1_rest.npy"), n)
        # Laborraumton (derselbe ElevenLabs-Raumton wie in Szene 4, gleicher Raum bei Tag)
        room = load(ROOT / "video-szene4/public/audio/sfx/lab_room_tone.mp3")
        room = signal.sosfilt(signal.butter(1, 2400, "lowpass", fs=SR, output="sos"), room, axis=0).astype(np.float32)
        bed = loop_bed(room, n, 2.2)
        bed *= db(DIALOG - 24 - loudness(bed))
        f1, f2 = int(0.8 * SR), int(1.2 * SR)
        bed[:f1] *= np.linspace(0, 1, f1)[:, None]
        bed[-f2:] *= np.linspace(1, 0, f2)[:, None]
        beds = {"rest": (rest, 0.0), "raumton": (bed * db(-shift_of(raw, n)), 3.0)}  # Raumton ist schon auf DIALOG bezogen
    elif scene == "s2":
        beds = {"rest": (fit(np.load(ST / "s2_rest.npy"), n), 2.0)}
    elif scene == "s3":
        beds = {"musik": (fit(load(G / "build/szene3-musik.wav"), n), 3.0),
                "atmo": (fit(load(G / "build/szene3-atmo.wav"), n), 4.0),
                "fx": (fit(load(G / "build/szene3-fx.wav"), n), 0.0)}
    elif scene == "s4":
        beds = {"atmo": (fit(np.load(ST / "s4_atmo.npy"), n), 4.7),   # wie im Original: ~4,5 dB
                "sfx": (fit(np.load(ST / "s4_sfx.npy"), n), 1.8),
                "drone": (fit(load(G / "build/szene4-drone.wav"), n), 2.0)}
    # Die Szenen-Busse lagen relativ zur ursprünglichen Stimme; dieselbe Verschiebung mitgehen,
    # damit Geräusche und Atmo ihren Abstand zum Dialog behalten.
    shift = shift_of(raw, n)
    mix = voice.copy()
    for name, (bus, depth) in beds.items():
        bus = bus * db(shift)
        if depth:
            bus = bus * duck_curve(voice, depth)
        beds[name] = bus
        mix += bus
    if scene == "s4":  # 4.51: Schlusskarte bleibt digital still
        cues = json.loads((ROOT / "video-szene4/src/s4-cues.json").read_text())
        end = int(cues["starts"][50] / 24 * SR)
        mix[end:] = 0
        voice[end:] = 0
    return mix, voice, rep, shift, {k: round(loudness(v), 1) for k, v in beds.items()}


def main():
    lines = json.loads((ST / "zeilen.json").read_text())
    by = defaultdict(list)
    for z in lines:
        by[z["szene"]].append(z)
    lengths = {"s1": 155.29167, "s2": 77.33333, "s3": 192.512, "s4": 266.645}
    report = {}
    for scene in ("s1", "s2", "s3", "s4"):
        n = int(round(lengths[scene] * SR))
        mix, voice, rep, shift, beds = scene_mix(scene, sorted(by[scene], key=lambda z: z["start"]), n)
        nr = scene[1]
        write_wav(G / f"build/szene{nr}-ton.wav", mix)
        write_wav(G / f"build/szene{nr}-stimme.wav", voice)
        spk = defaultdict(list)
        for r in rep:
            spk[r["sprecher"]].append(r["nachher"])
        report[scene] = dict(
            mix_lufs=round(loudness(mix), 1), stimme_lufs=round(loudness(voice), 1),
            busse_lufs=beds, busse_verschiebung_db=round(shift, 1),
            spitze_dbfs=round(float(20 * np.log10(np.abs(mix).max())), 1),
            sprecher={k: round(float(np.mean(v)), 1) for k, v in spk.items()}, zeilen=rep)
        print(scene, {k: v for k, v in report[scene].items() if k != "zeilen"})
    (G / "build/ton-bericht.json").write_text(json.dumps(report, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()
