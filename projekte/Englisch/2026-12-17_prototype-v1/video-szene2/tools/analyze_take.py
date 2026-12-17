#!/usr/bin/env python3
"""Measure a short, isolated local voice take on Remotion's frame grid. No network.

    python3 tools/analyze_take.py public/audio/S2-01.mp3 > src/s2-01-timing.json

Optional --words FILE: an array of {"text": "End", "start": 0.1, "end": 0.3}
with independently aligned start and end *seconds relative to this audio file*.
An object with a "words" array is also accepted. Word times are not inferred.
The mouthOpen envelope measures loudness; it cannot detect phonemes or visemes.
F/V contact and M/B/P closures need listening and manual/phonetic alignment.
"""

import argparse
import array
import hashlib
import json
import math
from pathlib import Path
import statistics
import subprocess
import sys

RATE = 16000


def decode(raw, path=None):
    # A seekable input lets FFmpeg honor MP3 encoder delay/end padding.
    source = "pipe:0" if path is None else str(Path(path).resolve())
    protocols = "pipe" if path is None else "file,pipe"
    result = subprocess.run(
        ["ffmpeg", "-hide_banner", "-loglevel", "error", "-protocol_whitelist",
         protocols, "-i", source, "-map", "0:a:0", "-vn", "-ac", "1",
         "-ar", str(RATE), "-f", "s16le", "pipe:1"],
        input=raw if path is None else None, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
    )
    if result.returncode:
        raise ValueError("audio decode failed: " +
                         result.stderr.decode(errors="replace").strip())
    samples = array.array("h")
    samples.frombytes(result.stdout)
    if sys.byteorder != "little":
        samples.byteswap()
    if not samples:
        raise ValueError("empty decoded take")
    return samples


def analyze(samples, fps):
    n = len(samples)
    frame_count = (n * fps + RATE - 1) // RATE
    rms = []
    for frame in range(frame_count):
        # The same integer boundaries are used for each adjacent pair of frames.
        window = samples[frame * RATE // fps:(frame + 1) * RATE // fps]
        rms.append(math.sqrt(statistics.fmean(s * s for s in window)) / 32768)
    db = [20 * math.log10(max(v, 1e-6)) for v in rms]
    # Robust speech-peak reference. Exclude silence when long pauses dominate.
    audible = sorted(v for v in db if v >= -60)
    ref = audible[round(0.94 * (len(audible) - 1))] if audible else -60
    # A range below the strongest speech excludes low-level room noise/breath;
    # always close in a measured quiet frame, without a delayed release tail.
    gate = max(-56, ref - 34)
    mouth = []
    for value in db:
        target = min(1., max(0., (value - gate) / max(1., ref - gate))) ** 1.35
        last = mouth[-1] if mouth else 0.
        mouth.append(0. if target == 0 else round(0.80 * target + 0.20 * last, 4))
    return {
        "fps": fps, "analysisSampleRate": RATE,
        "durationSeconds": round(n / RATE, 6), "durationInFrames": frame_count,
        "method": "frame RMS envelope of isolated speech; not phoneme alignment",
        "gateDbFS": round(gate, 2), "referenceDbFS": round(ref, 2),
        "mouthOpen": mouth,
    }


def read_words(path, duration, fps):
    data = json.loads(path.read_text(encoding="utf-8"))
    data = data.get("words") if isinstance(data, dict) else data
    if not isinstance(data, list):
        raise ValueError("--words must be an array or an object containing a words array")
    words = []
    last = -1.
    for i, d in enumerate(data):
        if not isinstance(d, dict):
            raise ValueError(f"invalid word at index {i}")
        text = d.get("text", d.get("word"))
        a, b = d.get("start"), d.get("end")
        if (not isinstance(text, str) or not text.strip()
            or any(type(v) not in (int, float) or not math.isfinite(v) for v in (a, b))
            or not (0 <= a < b <= duration + 0.001) or a < last):
            raise ValueError(f"invalid text or out-of-range/unordered seconds at word {i}")
        last = a
        words.append({"text": text, "start": a, "end": b,
                      "firstFrame": math.floor(a*fps),
                      "endFrameExclusive": min(math.ceil(b*fps), math.ceil(duration*fps))})
    return words


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("take", help="local audio file, or '-' for stdin")
    parser.add_argument("--fps", type=int, default=24)
    parser.add_argument("--words", type=Path)
    args = parser.parse_args()
    if not 1 <= args.fps <= 240:
        parser.error("--fps must be 1..240")
    try:
        raw = sys.stdin.buffer.read() if args.take == "-" else Path(args.take).read_bytes()
        result = analyze(decode(raw, None if args.take == "-" else args.take), args.fps)
        result["audioFile"] = None if args.take == "-" else Path(args.take).name
        result["audioSHA256"] = hashlib.sha256(raw).hexdigest()
        if args.words:
            result["words"] = read_words(args.words, result["durationSeconds"], args.fps)
            result["wordTimingSource"] = args.words.name
    except (OSError, ValueError) as err:
        parser.exit(2, f"{parser.prog}: {err}\n")
    print(json.dumps(result, ensure_ascii=False, separators=(",", ":"), allow_nan=False))


if __name__ == "__main__":
    main()
