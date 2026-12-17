"""Gemeinsame Audio-Hilfen für den Gesamtschnitt (48 kHz, Stereo, float32)."""
import subprocess
from pathlib import Path

import numpy as np
from scipy.signal import butter, sosfilt

SR = 48000
ROOT = Path(__file__).resolve().parents[2]  # .../2026-12-17_prototype-v1
G = ROOT / "gesamtfilm"


def load(path, mono=False):
    """Datei mit FFmpeg dekodieren -> (n, 2) float32."""
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"],
        capture_output=True, check=True,
    ).stdout
    x = np.frombuffer(raw, np.float32).reshape(-1, 2).copy()
    return x.mean(1, keepdims=True).repeat(2, 1) if mono else x


def db(v):
    return 10 ** (v / 20)


def s(t):
    return int(round(t * SR))


def cut(x, a, b, fade_in=0.005, fade_out=0.02):
    y = x[s(a):s(b)].copy()
    n1, n2 = s(fade_in), s(fade_out)
    if n1:
        y[:n1] *= np.linspace(0, 1, n1)[:, None]
    if n2:
        y[-n2:] *= np.linspace(1, 0, n2)[:, None]
    return y


def filt(x, kind, hz, order=2):
    sos = butter(order, hz, btype=kind, fs=SR, output="sos")
    return sosfilt(sos, x, axis=0).astype(np.float32)


def pan(x, p):
    """p = -1 (links) … +1 (rechts), gleiche Leistung."""
    a = (p + 1) * np.pi / 4
    m = x.mean(1)
    return np.stack([m * np.cos(a), m * np.sin(a)], 1).astype(np.float32) * np.sqrt(2)


def place(bus, clip, t, gain_db=0.0):
    i = s(t)
    j = min(len(bus), i + len(clip))
    if j > i:
        bus[i:j] += clip[: j - i] * db(gain_db)


def envelope(n, points):
    """Lautstärkekurve aus (Zeit, dB)-Punkten, linear in dB interpoliert; None = stumm."""
    t = np.arange(n) / SR
    ts = [p[0] for p in points]
    vs = [(-120 if p[1] is None else p[1]) for p in points]
    return db(np.interp(t, ts, vs)).astype(np.float32)[:, None]


def drone(dur, seed=1, root=55.0, bright=260.0):
    """Tiefer, langsam atmender Brummton (eigene Synthese)."""
    rng = np.random.default_rng(seed)
    t = np.arange(s(dur)) / SR
    out = np.zeros((len(t), 2), np.float32)
    for k, (mult, amp) in enumerate([(1.0, 1.0), (1.5, 0.45), (2.0, 0.35), (1.0 * 1.003, 0.6), (3.0, 0.12)]):
        f = root * mult
        lfo = 0.75 + 0.25 * np.sin(2 * np.pi * (0.05 + 0.017 * k) * t + rng.uniform(0, 6))
        ph = rng.uniform(0, 6, 2)
        out[:, 0] += amp * lfo * np.sin(2 * np.pi * f * t + ph[0])
        out[:, 1] += amp * lfo * np.sin(2 * np.pi * f * 1.0007 * t + ph[1])
    noise = filt(rng.standard_normal((len(t), 2)).astype(np.float32), "lowpass", bright, 4)
    out += 0.9 * noise / (np.abs(noise).max() + 1e-9)
    out = filt(out, "lowpass", bright * 1.6, 2)
    out = filt(out, "highpass", 28, 2)
    return (out / np.abs(out).max()).astype(np.float32)


def loudness(x):
    import pyloudnorm as pyln
    return pyln.Meter(SR).integrated_loudness(x.astype(np.float64))


def write_wav(path, x):
    import scipy.io.wavfile as w
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    w.write(str(path), SR, np.clip(x, -1, 1).astype(np.float32))


def limiter(x, ceiling_db=-1.5, window=0.08):
    """Weicher True-Peak-Begrenzer: Spitzen 4-fach überabgetastet gemessen, Absenkung über
    ein 80-ms-Fenster vor und nach der Spitze verteilt (kein Knacken, kein Pumpen bei kleinen
    Beträgen). Garantiert: Spitze nach der Absenkung <= ceiling (bezogen auf die Messung)."""
    from scipy.ndimage import minimum_filter1d, uniform_filter1d
    from scipy.signal import resample_poly

    up = np.abs(resample_poly(x, 4, 1, axis=0)).max(1)
    pk = up[: len(x) * 4].reshape(-1, 4).max(1)
    need = np.minimum(1.0, db(ceiling_db) / np.maximum(pk, 1e-9))
    r = int(window * SR)
    g = uniform_filter1d(minimum_filter1d(need, 2 * r + 1), r).astype(np.float32)
    return x * g[:, None], g
