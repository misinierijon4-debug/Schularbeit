#!/usr/bin/env python3
"""Build scene-4 cue sheet at 24 fps and mix the 34 existing ElevenLabs-v4 dialogue takes
with frame-synced ElevenLabs Sound Effects and spatial depth."""
from pathlib import Path
import argparse, json, math, subprocess, wave
import numpy as np
from scipy import signal

P = Path(__file__).resolve().parents[1]
SFX_DIR = P / "public" / "audio" / "sfx"

a = argparse.ArgumentParser()
a.add_argument("--planning", action="store_true", help="write silent, estimated scene timing for preview before all voices arrive")
a.add_argument("--allow-missing", action="store_true", help="render received voices with explicit gaps; delivery must disclose missing lines")
opt = a.parse_args()

FPS, SR = 24, 48000
T = SR // FPS
shots = json.loads((P / "shots-source.json").read_text())
script = json.loads((P / "lines-source.json").read_text())

default = dict.fromkeys(range(1, 52), 2.6)
# Editorial durations preserved exactly so all 51 shots and 34 dialogue takes keep frame lock.
default.update({
    1: 3.0, 2: 7.7, 3: 1.55, 4: 2.0, 5: 1.0, 6: 7, 7: 2.0, 8: 3.4, 9: 5.7, 10: 1.65,
    11: 3.65, 12: 5.1, 13: 2.45, 14: 5.6, 15: 7.9, 16: 2.1, 17: 3.6, 18: 4, 19: 2,
    20: 2, 21: 4.15, 22: 2, 23: 18, 24: 2.6, 25: 1.0, 26: 2.15, 27: 0.7, 28: 0.7,
    29: 1.5, 30: 7, 31: 1, 32: 3, 33: 2, 34: 3.6, 35: 5.15, 36: 3, 37: 3.4, 38: 3.4,
    39: 4.1, 40: 3.6, 41: 4.1, 42: 3.6, 43: 7.5, 44: 3, 45: 1, 46: 4, 47: 4.3,
    48: 2.55, 49: 7.2, 50: 1, 51: 4,
})
frames = {i: max(1, math.ceil(default[i] * FPS - 1e-6)) for i in default}
lead = {
    2: 12, 3: 10, 6: 38, 7: 0, 8: 12, 9: 10, 10: 6, 11: 8, 12: 15, 13: 8, 14: 10,
    15: 15, 16: 7, 17: 12, 21: 48, 23: 18, 24: 10, 25: 5, 26: 9, 30: 72, 34: 8,
    35: 13, 37: 11, 38: 13, 39: 14, 40: 8, 41: 12, 42: 10, 43: 17, 47: 14, 48: 15, 49: 17,
}
tails = {
    3: 11, 6: 21, 13: 12, 14: 12, 15: 22, 16: 10, 17: 15, 21: 23, 23: 16, 24: 13,
    25: 8, 26: 10, 30: 20, 34: 15, 35: 18, 37: 14, 38: 12, 39: 13, 40: 13, 41: 17,
    42: 17, 43: 17, 47: 21, 48: 21, 49: 28,
}


def decode_mono(path: Path) -> np.ndarray:
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"])
    return np.frombuffer(raw, dtype="<f4").copy()


def decode_stereo(path: Path) -> np.ndarray:
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(path), "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"])
    return np.frombuffer(raw, dtype="<f4").reshape(-1, 2).copy()


def envelope(data: np.ndarray, n: int) -> list[float]:
    p = np.pad(data, (0, n * T - len(data))).reshape(n, T)
    rms = np.sqrt(np.mean(p * p, axis=1))
    norm = max(float(np.percentile(rms, 93)), 0.014)
    return [round(float(x), 4) for x in np.clip((rms - norm * 0.072) / (norm * 0.79), 0, 1) ** 0.70]


tracks = {}
lines = {}
missing = []
for key, shot in shots.items():
    i = int(key)
    cursor = lead.get(i, 10)
    for lid in shot["lines"]:
        d = P / "public" / "audio" / f"{lid}.mp3"
        x = None
        if d.is_file() and d.stat().st_size > 0 and not opt.planning:
            x = decode_mono(d)
            if not len(x) or np.max(np.abs(x)) < 0.006:
                x = None
        if x is None:
            missing.append(lid)
            n = max(19, round(len(script[lid]["words"].split()) * 10.0))
            open_ = [0.0] * n
        else:
            n = (len(x) + T - 1) // T
            open_ = envelope(x, n)
            # Keep dialogue crisp and forward, matching Scene 1's ~-18.3 LUFS presence.
            peak = float(np.max(np.abs(x)))
            avg = float(np.sqrt(np.mean(x * x)))
            gain = min(0.68 / max(0.001, peak), 0.118 / max(0.009, avg), 3.9)
            x = x * gain
            q = min(180, len(x) // 12)
            x[:q] *= np.linspace(0, 1, q)
            x[-q:] *= np.linspace(1, 0, q)
            tracks[lid] = x
        lines[lid] = {"shot": i, "local": cursor, "length": n, "mouth": open_, "role": script[lid]["voice"]}
        frames[i] = max(frames[i], cursor + n + tails.get(i, 12))
        cursor += n + 6

if missing and not (opt.planning or opt.allow_missing):
    raise SystemExit("Missing audible takes, no master written: " + ", ".join(missing))

length = sum(frames.values())
duration = [frames[i] for i in range(1, 52)]
starts = np.cumsum([0] + duration[:-1]).tolist()
for line in lines.values():
    line["start"] = starts[line["shot"] - 1] + line["local"]

out = P / "out"
out.mkdir(exist_ok=True)
stem = "Planning" if opt.planning else "Master"
payload = {"fps": FPS, "length": length, "starts": starts, "durations": duration, "lines": lines, "missing": missing, "mode": stem}
(P / "src" / "s4-cues.json").write_text(json.dumps(payload, separators=(",", ":")) + "\n")
if opt.planning:
    print(f"Planning: {length} frames / {length / FPS:.2f} s")
    raise SystemExit(0)

# --- Audio buses: dialogue bus + ambience bus + foley/SFX bus ---
s0 = length * T
dlg_bus = np.zeros((s0, 2), np.float32)
amb_bus = np.zeros((s0, 2), np.float32)
sfx_bus = np.zeros((s0, 2), np.float32)
speech_mask = np.zeros(s0, np.float32)


def at(shot: int, local: float = 0.0) -> int:
    return round((starts[shot - 1] + local) * T)


def pan_gains(pan: float) -> np.ndarray:
    p = float(np.clip(pan, -0.95, 0.95))
    return np.array([math.sqrt(0.5 * (1.0 - p)), math.sqrt(0.5 * (1.0 + p))], dtype=np.float32) * math.sqrt(2.0)


def add_to(bus: np.ndarray, sample_pos: int, stereo_sig: np.ndarray, gain: float = 1.0):
    if stereo_sig.ndim == 1:
        stereo_sig = np.stack([stereo_sig, stereo_sig], axis=1)
    n = len(stereo_sig)
    src_a = 0
    dst_a = round(sample_pos)
    if dst_a < 0:
        src_a = -dst_a
        dst_a = 0
    dst_b = min(len(bus), dst_a + (n - src_a))
    if dst_b <= dst_a:
        return
    bus[dst_a:dst_b] += stereo_sig[src_a : src_a + (dst_b - dst_a)] * gain


# 1. Place all 34 original ElevenLabs-v4 dialogue takes cleanly in front
for lid, x in tracks.items():
    ln = lines[lid]
    # Keep dialogue crisp and centered with subtle spatial stereo anchoring
    pan = {"VANCE": -0.14, "VICTOR": 0.06, "ASSISTANT": 0.16, "V-1": -0.04}.get(ln["role"], 0.0)
    # 4.47 off-axis shouting from the dark doorway on the left
    if lid in ("S4-31", "S4-32"):
        pan = -0.36 if lid == "S4-31" else -0.44
    gains = pan_gains(pan)
    st = np.stack([x * gains[0], x * gains[1]], axis=1)
    pos = ln["start"] * T
    add_to(dlg_bus, pos, st, 1.0)
    # Mark speech presence for gentle ambience ducking
    b = min(s0, pos + len(x))
    speech_mask[pos:b] = np.maximum(speech_mask[pos:b], np.clip(np.abs(x[: b - pos]) * 9.0, 0.0, 1.0))

# Smooth speech ducking curve (fast attack ~60ms, smooth release ~380ms)
duck_win = int(SR * 0.22)
speech_env = np.convolve(speech_mask, np.ones(duck_win, dtype=np.float32) / duck_win, mode="same")
speech_env = np.clip(speech_env * 2.2, 0.0, 1.0)


# --- DSP helpers for ElevenLabs SFX ---
_sfx_cache: dict[str, np.ndarray] = {}


def sfx(name: str) -> np.ndarray:
    if name not in _sfx_cache:
        p = SFX_DIR / f"{name}.mp3"
        if not p.is_file():
            raise SystemExit(f"Missing ElevenLabs SFX asset: {p}. Run tools/generate_sfx_elevenlabs.py first.")
        _sfx_cache[name] = decode_stereo(p)
    return _sfx_cache[name]


def slice_sfx(name: str, t0: float, t1: float, fade_in: float = 0.008, fade_out: float = 0.025) -> np.ndarray:
    x = sfx(name)
    a0 = max(0, int(round(t0 * SR)))
    a1 = min(len(x), int(round(t1 * SR)))
    if a1 <= a0:
        return np.zeros((1, 2), np.float32)
    y = x[a0:a1].copy()
    fi = min(int(fade_in * SR), len(y) // 2)
    fo = min(int(fade_out * SR), len(y) // 2)
    if fi > 1:
        y[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)[:, None]
    if fo > 1:
        y[-fo:] *= np.linspace(1.0, 0.0, fo, dtype=np.float32)[:, None]
    return y


def normalize_peak(x: np.ndarray, target: float = 0.85) -> np.ndarray:
    pk = float(np.max(np.abs(x)))
    if pk < 1e-6:
        return x
    return x * (target / pk)


def biquad_filter(x: np.ndarray, kind: str, cutoff_hz: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, cutoff_hz, btype=kind, fs=SR, output="sos")
    return signal.sosfilt(sos, x, axis=0).astype(np.float32)


def make_lab_reverb_ir(rt60: float = 0.55) -> np.ndarray:
    """Short, realistic concrete-and-glass laboratory room impulse response (stereo)."""
    n = int(SR * rt60)
    rng = np.random.default_rng(4049)
    t = np.arange(n, dtype=np.float32) / SR
    decay = np.exp(-6.9 * t / rt60)
    ir = np.zeros((n, 2), np.float32)
    # Discrete early reflections for lab walls & floor
    early = [
        (0.009, 0.42, 0.28),
        (0.017, 0.25, 0.38),
        (0.028, 0.30, 0.20),
        (0.041, 0.18, 0.24),
        (0.058, 0.14, 0.16),
    ]
    for sec, l_amp, r_amp in early:
        idx = int(sec * SR)
        if idx < n:
            ir[idx, 0] += l_amp
            ir[idx, 1] += r_amp
    # Damped late tail
    tail = rng.normal(0, 0.08, (n, 2)).astype(np.float32) * decay[:, None]
    tail = biquad_filter(tail, "lowpass", 2600.0, order=2)
    tail[: int(0.025 * SR)] *= np.linspace(0, 1, int(0.025 * SR), dtype=np.float32)[:, None]
    ir += tail
    norm = float(np.sqrt(np.sum(ir**2) / 2.0)) or 1.0
    return ir / norm


LAB_IR = make_lab_reverb_ir(0.52)


def spatialize(
    clip: np.ndarray,
    pan: float = 0.0,
    distance: float = 0.25,
    lpf_hz: float | None = None,
    hpf_hz: float | None = None,
    pan_end: float | None = None,
) -> np.ndarray:
    """Apply distance air-absorption, room reflections, and static/moving stereo panning."""
    y = clip.copy()
    if hpf_hz is not None:
        y = biquad_filter(y, "highpass", hpf_hz, order=2)
    if lpf_hz is not None:
        y = biquad_filter(y, "lowpass", lpf_hz, order=2)
    elif distance > 0.35:
        # High-frequency air damping with room distance
        cutoff = max(2100.0, 13500.0 * (1.0 - 0.78 * distance))
        y = biquad_filter(y, "lowpass", cutoff, order=1)

    mono = y.mean(axis=1)
    if pan_end is None or abs(pan_end - pan) < 1e-3:
        g = pan_gains(pan)
        dry = np.stack([mono * g[0], mono * g[1]], axis=1)
    else:
        p_vec = np.linspace(pan, pan_end, len(mono), dtype=np.float32)
        gl = np.sqrt(0.5 * (1.0 - np.clip(p_vec, -0.95, 0.95))) * math.sqrt(2.0)
        gr = np.sqrt(0.5 * (1.0 + np.clip(p_vec, -0.95, 0.95))) * math.sqrt(2.0)
        dry = np.stack([mono * gl, mono * gr], axis=1)

    if distance <= 0.05:
        return dry

    wet_amt = float(np.clip(distance * 0.42, 0.0, 0.48))
    dry_amt = 1.0 - wet_amt * 0.45
    wet_l = signal.fftconvolve(dry[:, 0], LAB_IR[:, 0], mode="full")
    wet_r = signal.fftconvolve(dry[:, 1], LAB_IR[:, 1], mode="full")
    out_len = len(wet_l)
    res = np.zeros((out_len, 2), np.float32)
    res[: len(dry)] += dry * dry_amt
    res[:, 0] += wet_l * wet_amt
    res[:, 1] += wet_r * wet_amt
    return res


def place_sfx(
    clip: np.ndarray,
    shot: int,
    local_frame: float,
    anchor_sec: float = 0.0,
    gain: float = 1.0,
    pan: float = 0.0,
    distance: float = 0.25,
    lpf_hz: float | None = None,
    hpf_hz: float | None = None,
    pan_end: float | None = None,
    bus: np.ndarray = sfx_bus,
):
    """Place a sound so its acoustic contact point (anchor_sec) lands on exact (shot, local_frame)."""
    proc = spatialize(clip, pan=pan, distance=distance, lpf_hz=lpf_hz, hpf_hz=hpf_hz, pan_end=pan_end)
    target_sample = at(shot, local_frame) - int(round(anchor_sec * SR))
    add_to(bus, target_sample, proc, gain)


def loop_bed(clip: np.ndarray, total_samples: int, xfade_sec: float = 2.0) -> np.ndarray:
    """Build a seamless crossfaded stereo bed from a long ElevenLabs room-tone clip."""
    xf = int(xfade_sec * SR)
    step = max(SR, len(clip) - xf)
    buf = np.zeros((total_samples, 2), np.float32)
    pos = 0
    first = True
    while pos < total_samples:
        chunk = clip.copy()
        if not first:
            ramp = np.linspace(0.0, 1.0, xf, dtype=np.float32)[:, None]
            chunk[:xf] *= ramp
        end = min(total_samples, pos + len(chunk))
        seg = chunk[: end - pos]
        if end < total_samples and len(seg) > xf:
            seg[-xf:] *= np.linspace(1.0, 0.0, xf, dtype=np.float32)[:, None]
        buf[pos:end] += seg
        pos += step
        first = False
    return buf


# ==============================================================================
# 2. CREDIBLE NIGHT LABORATORY ROOM TONE (ElevenLabs lab_room_tone.mp3)
# ==============================================================================
room_raw = normalize_peak(sfx("lab_room_tone"), 0.55)
# Active powered lab bed: 4.02 +0 through 4.29 CONNECTION LOST (cuts dead per script!)
bed1_start = at(2, 0)
bed1_end = at(29, round(frames[29] * 0.62))
bed1 = loop_bed(room_raw, bed1_end - bed1_start, xfade_sec=2.2)
bed1 = biquad_filter(bed1, "lowpass", 2400.0, order=1)
# Smooth fade in at 4.02 and crisp dead cut at 4.29 CONNECTION LOST
fi1 = int(0.45 * SR)
fo1 = int(0.14 * SR)
bed1[:fi1] *= np.linspace(0.0, 1.0, fi1, dtype=np.float32)[:, None]
bed1[-fo1:] *= np.linspace(1.0, 0.0, fo1, dtype=np.float32)[:, None]
add_to(amb_bus, bed1_start, bed1, 0.105)

# After 4.29 dead silence (V-2 killed): sparse, colder dark room air from 4.30+50 until blackout 4.46+10
bed2_start = at(30, 50)
bed2_end = at(46, 12)
bed2 = loop_bed(room_raw, bed2_end - bed2_start, xfade_sec=2.2)
bed2 = biquad_filter(bed2, "bandpass", 180.0, order=1) if False else biquad_filter(bed2, "lowpass", 950.0, order=2)
fi2 = int(1.2 * SR)
fo2 = int(0.20 * SR)
bed2[:fi2] *= np.linspace(0.0, 1.0, fi2, dtype=np.float32)[:, None]
bed2[-fo2:] *= np.linspace(1.0, 0.0, fo2, dtype=np.float32)[:, None]
add_to(amb_bus, bed2_start, bed2, 0.052)

# Post-blackout dead night quiet air (very subtle dark concrete room tone 4.46+28 -> 4.50+14, gone at 4.51)
bed3_start = at(46, 28)
bed3_end = at(50, 15)
bed3 = loop_bed(room_raw, bed3_end - bed3_start, xfade_sec=2.2)
bed3 = biquad_filter(bed3, "lowpass", 520.0, order=2)
fi3 = int(0.8 * SR)
fo3 = int(0.12 * SR)
bed3[:fi3] *= np.linspace(0.0, 1.0, fi3, dtype=np.float32)[:, None]
bed3[-fo3:] *= np.linspace(1.0, 0.0, fo3, dtype=np.float32)[:, None]
add_to(amb_bus, bed3_start, bed3, 0.032)


# ==============================================================================
# 3. FRAME-EXACT ELEVENLABS FOLEY & SFX CUES
# ==============================================================================

# --- Extract distinct real mechanical key clicks from terminal_keyclicks.mp3 ---
# Measured peaks: 0.123s, 1.269s, 2.259s, 3.501s
key_clicks = [
    normalize_peak(slice_sfx("terminal_keyclicks", 0.09, 0.24, 0.002, 0.02), 0.70),
    normalize_peak(slice_sfx("terminal_keyclicks", 1.23, 1.38, 0.002, 0.02), 0.70),
    normalize_peak(slice_sfx("terminal_keyclicks", 2.22, 2.37, 0.002, 0.02), 0.70),
    normalize_peak(slice_sfx("terminal_keyclicks", 3.46, 3.62, 0.002, 0.02), 0.70),
]
# 4.01 Title card: "FOUR WEEKS LATER" typing clicks on exact character reveal frames
for j, loc in enumerate((5, 7, 9, 13, 16, 19, 21, 24, 27, 29, 32, 35, 38, 42, 45, 48)):
    ck = key_clicks[j % 4]
    if j in (4, 10):  # spacebar slightly warmer/deeper
        ck = biquad_filter(ck, "lowpass", 2400.0, order=1)
        g = 0.085
    else:
        g = 0.105 - 0.010 * (j % 3)
    place_sfx(ck, 1, loc, anchor_sec=0.032, gain=g, pan=0.0, distance=0.04, hpf_hz=120.0)

# --- Extract distinct real slow lab footsteps from footsteps_lab_slow.mp3 ---
# Measured individual step bursts: 1.446, 1.979, 2.501, 3.026, 3.538, 4.055, 4.578, 5.111
slow_steps = [
    normalize_peak(slice_sfx("footsteps_lab_slow", t_pk - 0.06, t_pk + 0.24, 0.004, 0.04), 0.75)
    for t_pk in (1.446, 1.979, 2.501, 3.026, 3.538, 4.055, 4.578, 5.111)
]

# 4.02 Opening room: Victor pacing footsteps (exact plant() landing frames in PartA.tsx),
# Assistant subtle typing, Vance contract paper rustle
# plant() landing t values in 4.02 (335 frames): 0.14(f47), 0.26(f87), 0.363(f121), 0.466(f156), 0.554(f185), 0.64(f214), 0.81(f271), 0.914(f306)
for idx, (loc, pan_x) in enumerate([(47, 0.22), (87, 0.28), (121, 0.30), (156, 0.34), (185, 0.31), (214, 0.27), (271, 0.24), (306, 0.22)]):
    place_sfx(slow_steps[idx % len(slow_steps)], 2, loc, anchor_sec=0.06, gain=0.065, pan=pan_x, distance=0.45, hpf_hz=85.0)

# 4.02 Vance contract paper rustle (when he lifts/lowers contract)
paper_soft = normalize_peak(slice_sfx("paper_rustle_turn", 0.20, 0.75, 0.02, 0.06), 0.60)
place_sfx(paper_soft, 2, 52, anchor_sec=0.08, gain=0.065, pan=-0.55, distance=0.48, hpf_hz=180.0)
place_sfx(paper_soft, 2, 198, anchor_sec=0.08, gain=0.055, pan=-0.55, distance=0.48, hpf_hz=180.0)
# 4.02 Assistant quiet typing clicks at desk (right side)
for k_idx, loc in enumerate((30, 38, 44, 102, 110, 165, 173, 215, 222)):
    place_sfx(key_clicks[k_idx % 4], 2, loc, anchor_sec=0.032, gain=0.038, pan=0.58, distance=0.52, lpf_hz=4500.0)

# 4.03 Victor lapel smooth (two exact lapel tugs in Smug)
lapel_1 = normalize_peak(slice_sfx("lapel_brush", 0.05, 0.65, 0.02, 0.06), 0.65)
lapel_2 = normalize_peak(slice_sfx("lapel_brush", 0.85, 1.55, 0.02, 0.06), 0.65)
place_sfx(lapel_1, 3, 6, anchor_sec=0.12, gain=0.055, pan=0.14, distance=0.22, lpf_hz=3000.0, hpf_hz=150.0)
place_sfx(lapel_2, 3, 24, anchor_sec=0.12, gain=0.048, pan=0.14, distance=0.22, lpf_hz=3000.0, hpf_hz=150.0)

# 4.04 Paradise Lost book slam on desk (exact impact frame = round(0.45 * 47) = 21; peak @ 0.567s)
book_slam = normalize_peak(slice_sfx("book_slam_desk", 0.35, 2.25, 0.008, 0.12), 0.92)
place_sfx(book_slam, 4, 21, anchor_sec=0.217, gain=0.48, pan=0.20, distance=0.14, hpf_hz=45.0)

# 4.05 Everyone whips around startled (cloth/paper/shoe pivot right on shot start)
startle = normalize_peak(slice_sfx("paper_rustle_turn", 0.82, 1.55, 0.015, 0.08), 0.72)
place_sfx(startle, 5, 3, anchor_sec=0.10, gain=0.14, pan=0.12, distance=0.42, hpf_hz=110.0)

# 4.06 V-1 deliberate step out of the shadows (exact plant() landings: f15, f26, f32)
place_sfx(slow_steps[0], 6, 15, anchor_sec=0.06, gain=0.16, pan=-0.34, distance=0.35, hpf_hz=70.0)
place_sfx(slow_steps[2], 6, 26, anchor_sec=0.06, gain=0.17, pan=-0.26, distance=0.32, hpf_hz=70.0)
place_sfx(slow_steps[4], 6, 32, anchor_sec=0.06, gain=0.11, pan=-0.22, distance=0.32, hpf_hz=70.0)

# 4.13 Vance backing away with phone (exact plant() landings: f35, f57)
place_sfx(slow_steps[1], 13, 35, anchor_sec=0.06, gain=0.09, pan=-0.56, distance=0.36, hpf_hz=90.0)
place_sfx(slow_steps[3], 13, 57, anchor_sec=0.06, gain=0.08, pan=-0.60, distance=0.38, hpf_hz=90.0)

# 4.14 Phone grab from Vance (t=0.142 -> f31), V-1 walk across room, phone laid on desk (f173)
ph_grab = normalize_peak(slice_sfx("phone_grab", 0.82, 1.48, 0.015, 0.06), 0.75)
place_sfx(ph_grab, 14, 31, anchor_sec=0.20, gain=0.16, pan=-0.38, distance=0.22, hpf_hz=120.0)
for idx, (loc, pan_x) in enumerate([(76, -0.25), (93, -0.10), (110, 0.05), (127, 0.18), (144, 0.28)]):
    place_sfx(slow_steps[(idx + 2) % len(slow_steps)], 14, loc, anchor_sec=0.06, gain=0.095, pan=pan_x, distance=0.32, hpf_hz=80.0)
ph_desk = normalize_peak(slice_sfx("phone_place_desk", 0.98, 1.55, 0.006, 0.06), 0.85)
place_sfx(ph_desk, 14, min(173, frames[14] - 1), anchor_sec=0.153, gain=0.24, pan=0.34, distance=0.18, hpf_hz=90.0)

# 4.18 V-2 initializing: soft rising electrical hum (screenplay: "a soft, rising hum")
boot_hum = normalize_peak(slice_sfx("v2_boot_hum", 0.20, 4.25, 0.25, 0.35), 0.75)
place_sfx(boot_hum, 18, 2, anchor_sec=0.0, gain=0.155, pan=0.22, distance=0.20, lpf_hz=3200.0, hpf_hz=45.0)

# 4.19 & 4.21 V-2 LED heartbeat pulse on exact brightness peaks (4.19 +5/+37, 4.21 +6/+33)
led_beat = normalize_peak(slice_sfx("v2_led_pulse", 0.10, 0.72, 0.015, 0.08), 0.75)
for sh, loc, g_led in [(19, 5, 0.18), (19, 37, 0.17), (21, 6, 0.11), (21, 33, 0.095)]:
    place_sfx(led_beat, sh, loc, anchor_sec=0.115, gain=g_led, pan=0.28, distance=0.22, lpf_hz=1800.0)

# 4.24 Assistant hesitantly gripping the V-2 cable (contact around t=0.28 -> f26)
cab_touch = normalize_peak(slice_sfx("cable_touch_rustle", 0.00, 0.85, 0.015, 0.08), 0.70)
place_sfx(cab_touch, 24, 24, anchor_sec=0.06, gain=0.11, pan=0.32, distance=0.22, hpf_hz=120.0)

# 4.27 Cable rip + electric spark snap!
# Exact visual disconnect & spark burst is frames 7..9 (peak at f8).
# Tighten rip yank (0.16..0.52s, peak 0.247s) + spark crackle (1.45..2.12s, peak 1.55s) together!
cab_yank = normalize_peak(slice_sfx("cable_rip_spark", 0.15, 0.56, 0.005, 0.05), 0.90)
cab_spark = normalize_peak(slice_sfx("cable_rip_spark", 1.46, 2.08, 0.006, 0.08), 0.88)
place_sfx(cab_yank, 27, 7, anchor_sec=0.097, gain=0.38, pan=0.16, distance=0.08, hpf_hz=60.0)
place_sfx(cab_spark, 27, 8, anchor_sec=0.085, gain=0.32, pan=0.18, distance=0.08, hpf_hz=250.0)

# 4.28 V-2 LED dies (fading into dead silence at 4.29 CONNECTION LOST)
v2_die = normalize_peak(slice_sfx("v2_power_drop", 0.00, 0.95, 0.005, 0.15), 0.75)
place_sfx(v2_die, 28, 2, anchor_sec=0.011, gain=0.17, pan=0.22, distance=0.18)

# 4.31 V-1 and Victor quick steps toward chair (exact step landings in ReactionWide)
place_sfx(slow_steps[5], 31, 7, anchor_sec=0.06, gain=0.11, pan=0.14, distance=0.40, hpf_hz=80.0)
place_sfx(slow_steps[6], 31, 13, anchor_sec=0.06, gain=0.11, pan=0.02, distance=0.40, hpf_hz=80.0)
place_sfx(slow_steps[7], 31, 20, anchor_sec=0.06, gain=0.10, pan=-0.08, distance=0.40, hpf_hz=80.0)

# 4.32 Chair inversion: sleeve grab (f24) + heavy shove into chair & leather/spring creak (f46)
shove_grab = normalize_peak(slice_sfx("chair_shove_creak", 0.00, 0.60, 0.005, 0.06), 0.80)
chair_drop = normalize_peak(slice_sfx("chair_shove_creak", 1.36, 2.75, 0.012, 0.14), 0.90)
place_sfx(shove_grab, 32, 24, anchor_sec=0.015, gain=0.24, pan=-0.10, distance=0.30, hpf_hz=80.0)
place_sfx(chair_drop, 32, 46, anchor_sec=0.145, gain=0.34, pan=0.0, distance=0.26, hpf_hz=55.0)

# 4.33 V-1 smoothly slides blazer off Victor's shoulders (f14..44)
jacket_off = normalize_peak(slice_sfx("jacket_strip_cloth", 1.05, 2.35, 0.04, 0.14), 0.80)
place_sfx(jacket_off, 33, 18, anchor_sec=0.16, gain=0.24, pan=-0.06, distance=0.16, hpf_hz=120.0)

# 4.34 V-1 smooths blazer lapels (exact 1.01-mirror accents f32 and f54)
place_sfx(lapel_1, 34, 30, anchor_sec=0.12, gain=0.060, pan=-0.04, distance=0.20, lpf_hz=3000.0, hpf_hz=160.0)
place_sfx(lapel_2, 34, 52, anchor_sec=0.12, gain=0.052, pan=-0.04, distance=0.20, lpf_hz=3000.0, hpf_hz=160.0)

# 4.36 Victor's voiceless ragged breath (S4-X1): two trembling breaths synced to jaw/chest heaves f14 & f49
breath_1 = normalize_peak(slice_sfx("ragged_breath_gasp", 0.05, 1.35, 0.04, 0.14), 0.72)
breath_2 = normalize_peak(slice_sfx("ragged_breath_gasp", 1.45, 2.75, 0.04, 0.18), 0.65)
place_sfx(breath_1, 36, 14, anchor_sec=0.16, gain=0.17, pan=0.0, distance=0.08, hpf_hz=140.0, lpf_hz=5800.0)
place_sfx(breath_2, 36, 48, anchor_sec=0.14, gain=0.13, pan=0.0, distance=0.08, hpf_hz=140.0, lpf_hz=5400.0)

# 4.38 V-1 lifts laptop off desk (lift starts t=0.20 -> f19)
lap_lift = normalize_peak(slice_sfx("laptop_lift", 0.00, 0.95, 0.01, 0.08), 0.72)
place_sfx(lap_lift, 38, 19, anchor_sec=0.02, gain=0.14, pan=0.26, distance=0.24, hpf_hz=110.0)

# 4.43 Subtle wool blazer rustle as V-1 leans close to Victor's face (f10)
place_sfx(lapel_1, 43, 10, anchor_sec=0.12, gain=0.034, pan=0.18, distance=0.18, lpf_hz=2600.0, hpf_hz=180.0)

# 4.45 Extreme close-up: V-1's finger hits [CONFIRM] Enter key (exact press frame = f14; peak @ 0.112s)
enter_click = normalize_peak(slice_sfx("enter_key_confirm", 0.04, 0.95, 0.003, 0.08), 0.90)
place_sfx(enter_click, 45, 14, anchor_sec=0.072, gain=0.34, pan=0.10, distance=0.04, hpf_hz=70.0)

# 4.46 POWER OUTAGE: breaker trip & deep transformer wind-down synced to light fail (f6..15)
blackout = normalize_peak(slice_sfx("power_outage_blackout", 0.00, 4.15, 0.004, 0.30), 0.92)
place_sfx(blackout, 46, 6, anchor_sec=0.032, gain=0.31, pan=0.08, distance=0.28, hpf_hz=35.0)

# 4.46 Assistant running across behind desk & chair (planted step frames f26, 36, 46, 56, 66, 76, 86)
# Measured running step bursts in footsteps_run_escape.mp3: 0.166, 0.51, 0.88, 1.223, 1.578, 1.894, 2.224, 2.562
run_steps = [
    normalize_peak(slice_sfx("footsteps_run_escape", t_pk - 0.045, t_pk + 0.16, 0.004, 0.035), 0.80)
    for t_pk in (0.166, 0.510, 0.880, 1.223, 1.578, 1.894, 2.224, 2.562)
]
for idx, (loc, pan_x) in enumerate([(26, 0.58), (36, 0.42), (46, 0.22), (56, 0.02), (66, -0.18), (76, -0.32), (86, -0.42)]):
    place_sfx(run_steps[idx % len(run_steps)], 46, loc, anchor_sec=0.045, gain=0.095, pan=pan_x, distance=0.68, lpf_hz=2600.0, hpf_hz=90.0)

# 4.46–4.47 Distant muffled city emergency sirens far outside concrete lab walls
sirens = normalize_peak(slice_sfx("distant_city_sirens", 0.30, 5.85, 0.90, 1.20), 0.65)
place_sfx(sirens, 46, 36, anchor_sec=0.0, gain=0.068, pan=-0.52, distance=0.88, lpf_hz=1250.0, hpf_hz=260.0, bus=amb_bus)

# 4.47 FLIGHT THROUGH THE DOOR:
# 1) Heavy sliding lab door opens (op starts at f10, full open f31)
door_open = normalize_peak(slice_sfx("lab_door_open", 0.02, 1.35, 0.015, 0.14), 0.84)
place_sfx(door_open, 47, 10, anchor_sec=0.04, gain=0.22, pan=-0.66, distance=0.58, lpf_hz=3600.0, hpf_hz=70.0)

# 2) Hurried escaping footsteps of Vance & Assistant at exact plantedD contact frames
# Vance landings: 19, 30, 40, 51, 59, 68, 75, 82; Lewis landings: 19, 30, 40, 51, 61, 69, 76, 84
for j, (v_loc, l_loc) in enumerate([(19, 19), (30, 30), (40, 40), (51, 51), (59, 61), (68, 69), (75, 76), (82, 84)]):
    dist_j = 0.50 + j * 0.055
    g_v = max(0.045, 0.135 - j * 0.012)
    g_l = max(0.040, 0.115 - j * 0.010)
    place_sfx(run_steps[j % len(run_steps)], 47, v_loc, anchor_sec=0.045, gain=g_v, pan=-0.42 - j * 0.045, distance=dist_j, hpf_hz=90.0)
    place_sfx(run_steps[(j + 3) % len(run_steps)], 47, l_loc, anchor_sec=0.045, gain=g_l, pan=-0.28 - j * 0.055, distance=dist_j, hpf_hz=90.0)

# 3) Heavy lab door slams shut right on exact visual close frame (closeAt = min(frames[47]-12, max(68, frames[47]-22)) = 85)
close_at = min(frames[47] - 12, max(68, frames[47] - 22))
door_slam = normalize_peak(slice_sfx("lab_door_slam", 0.34, 2.20, 0.01, 0.18), 0.92)
place_sfx(door_slam, 47, close_at, anchor_sec=0.537, gain=0.33, pan=-0.68, distance=0.55, lpf_hz=4200.0, hpf_hz=50.0)

# 4.49 Subtle wool coat rustle as V-1 crouches down to Victor's eye level (f8)
place_sfx(lapel_2, 49, 8, anchor_sec=0.14, gain=0.032, pan=0.14, distance=0.18, lpf_hz=2600.0, hpf_hz=160.0)

# 4.50 Laptop lid snaps firmly shut into total black (exact close contact at f13; peak @ 1.039s)
lid_close = normalize_peak(slice_sfx("laptop_lid_close", 0.90, 1.55, 0.005, 0.06), 0.90)
place_sfx(lid_close, 50, 13, anchor_sec=0.139, gain=0.34, pan=0.06, distance=0.05, hpf_hz=65.0)

# ==============================================================================
# 4. FINAL MIX ASSEMBLY: DIALOGUE CLEARLY IN FRONT + DUCKED AMBIENCE + SILENT 4.51
# ==============================================================================
# Duck ambience smoothly by ~4.5 dB (factor 0.58) whenever dialogue speaks
amb_ducked = amb_bus * (1.0 - 0.42 * speech_env)[:, None]
# Gently tame SFX by ~1.8 dB during overlapping speech so dialogue always stays dominant
sfx_tamed = sfx_bus * (1.0 - 0.18 * speech_env)[:, None]

mix = dlg_bus + amb_ducked + sfx_tamed

# Clean fade-out right before 4.51 title card and strict digital silence on all 96 closing frames
pre_end = at(51, 0)
tail_fade = int(0.08 * SR)
mix[pre_end - tail_fade : pre_end] *= np.linspace(1.0, 0.0, tail_fade, dtype=np.float32)[:, None]
mix[pre_end:] = 0.0

# Soft safety ceiling below -1.2 dBFS (qc_s4_audio requires peak < 0.96)
peak = float(np.max(np.abs(mix)))
if peak > 0.87:
    mix *= 0.87 / peak
    peak = 0.87

with wave.open(str(out / "scene-4-mix.wav"), "wb") as ww:
    ww.setnchannels(2)
    ww.setsampwidth(2)
    ww.setframerate(SR)
    ww.writeframes(np.int16(np.clip(mix, -1.0, 1.0) * 32767).tobytes())

print(f"{length} frames / {length / FPS:.2f} s, {len(tracks)}/34 voices, peak {peak:.3f} ({20 * math.log10(max(1e-6, peak)):.2f} dBFS).")
print("missing:", ", ".join(missing))
