"""Verify every video timestamp and compare audio against the V6 dialogue timeline."""

import hashlib
import json
import re
import subprocess as sp
import sys
from pathlib import Path

import av
import numpy as np
from finish import NAME, SHIFT
from picture import check_source
from plates import END, HERE, LEAD, ffmpeg


def pcm(path):
    data = sp.check_output(
        [
            ffmpeg(),
            "-xerror",
            "-v",
            "error",
            "-i",
            str(path),
            "-map",
            "0:a:0",
            "-ac",
            "1",
            "-ar",
            "12000",
            "-f",
            "f32le",
            "-",
        ]
    )
    return np.frombuffer(data, dtype="<f4")


def verify(src, folder):
    check_source(src)
    film = folder / (NAME + ".mp4")
    report = {}
    with film.open("rb") as f:
        report["sha256"] = hashlib.file_digest(f, "sha256").hexdigest()
    with av.open(str(film)) as c:
        v = c.streams.video[0]
        assert (v.codec_context.width, v.codec_context.height, v.average_rate) == (1920, 1080, 30)
        assert c.streams.audio[0].codec_context.sample_rate == 48000
        assert len(c.streams.subtitles) == 1
        starts = [round(ch["start"] * ch["time_base"] * 1000) for ch in c.chapters()]
        assert starts == [0, 162500, 239833, 432333, 698967]
        report["chapter_ms"] = starts
        v.codec_context.thread_type = "AUTO"
        for i, frame in enumerate(c.decode(video=0)):
            assert frame.pts * frame.time_base * 30 == i and not frame.is_corrupt, i
        assert i + 1 == END + LEAD
        report["frames"] = i + 1
        print("Video OK", flush=True)

    def cues(text):
        return [s.strip().splitlines()[1:] for s in re.split(r"\n\s*\n", text.strip())]

    ext = cues((folder / (NAME + ".en.srt")).read_text(encoding="utf-8-sig"))
    sub = sp.check_output(
        [ffmpeg(), "-v", "error", "-i", str(film), "-map", "0:s:0", "-f", "srt", "-"]
    )
    assert cues(sub.decode("utf-8-sig").replace("\r", "")) == ext
    old = cues((HERE.parent / "untertitel" / "Prototype-V1.en.srt").read_text(encoding="utf-8-sig"))
    assert len(ext) == len(old) == 153

    def times(s):
        return [
            ((int(h) * 60 + int(m)) * 60 + int(sec)) * 1000 + int(ms)
            for h, m, sec, ms in re.findall(r"(\d\d):(\d\d):(\d\d),(\d{3})", s)
        ]

    a, b = pcm(src), pcm(film)
    scores = []
    last = 0
    for original, new in zip(old, ext):
        start, end = times(original[0])
        assert times(new[0]) == [start + SHIFT, end + SHIFT]
        assert start >= last and end > start and original[1:] == new[1:]
        last = end
        x = a[start * 12 : end * 12]
        y = b[(start + SHIFT) * 12 : (end + SHIFT) * 12]
        scores.append(float(np.dot(x, y) / (np.linalg.norm(x) * np.linalg.norm(y))))
    report["min_dialogue_correlation"] = min(scores)
    report["cues"] = len(ext)
    assert min(scores) > 0.99, min(scores)
    assert abs(b[round((20633 + LEAD) * 400) + 1500 :]).max() < 0.0001
    report["silent_end"] = True
    print(json.dumps(report, indent=2))
    (folder / "qc-stadtschnitt.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
