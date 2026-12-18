"""Compose the opening, shift the V6 chapters and optional English cues, then mux."""

import re
import subprocess as sp
import sys
from pathlib import Path

import av
import numpy as np
from picture import check_source
from plates import END, HERE, LEAD, ffmpeg

RATE = 48000
NAME = "Prototype-V1-Stadtschnitt"
SHIFT = round(LEAD * 1000 / 30)
TAU = 2 * np.pi


def opening():
    rng = np.random.default_rng(22092030)
    mix = np.zeros((RATE * 13, 2))

    def time(seconds):
        return np.arange(round(seconds * RATE)) / RATE

    def add(when, samples, pan=0):
        i = round(when * RATE)
        mix[i : i + len(samples)] += samples[:, None] * np.column_stack(
            (np.sqrt(1 - pan), np.sqrt(1 + pan))
        )

    # Distant air, with a stereo railway pass that dies away before entering the lab.
    t = time(8.15)
    for pan in [-0.8, 0.8]:
        air = np.interp(t * 2800, np.arange(23001), rng.normal(size=23001))
        low = np.interp(t * 240, np.arange(2001), rng.normal(size=2001))
        add(0, (0.0032 * air + 0.009 * low) * np.sin(np.pi * t / 8.15) ** 1.4, pan)
    t = time(7.5)
    sweep = np.tanh((t - 3.5) * 0.8)
    noise = np.interp(t * 1200, np.arange(9002), rng.normal(size=9002))
    phase = TAU * (134 * t - 3.2 * np.log(np.cosh((t - 3.5) * 0.8)))
    motor = 0.016 * np.sin(phase) + 0.006 * np.sin(2.03 * phase) + 0.003 * np.sin(4 * phase)
    add(0, (motor + 0.01 * noise) * np.sin(np.pi * t / 7.5) ** 2, 0.66 * sweep)

    # Glassy partials foreshadow the D-E-A motif of the park score.
    for when, hz, gain, pan in [
        (0.42, 146.83, 0.039, -0.1),
        (1.91, 329.63, 0.023, 0.24),
        (3.53, 220, 0.034, -0.22),
        (5.09, 440, 0.017, 0.19),
    ]:
        t = time(5.2)
        env = (1 - np.exp(-t * 14)) * np.exp(-0.72 * t) * np.minimum(1, (5.2 - t) * 2)
        x = sum(
            vol * np.sin(TAU * hz * ratio * t) * np.exp(-decay * t)
            for ratio, vol, decay in [
                (1, 1, 0),
                (1.003, 0.39, 0.2),
                (2.005, 0.31, 0.3),
                (3.01, 0.12, 1.3),
                (5.08, 0.06, 2.1),
            ]
        )
        add(when, x * env * gain, pan)

    # Key contacts, then a tick centred exactly at the two second-hand movements.
    for i in range(10):
        t = time(0.064)
        click = rng.normal(size=len(t)) * 0.44 + np.sin(TAU * (880 + 47 * (i % 3)) * t)
        add((21 + i * 4) / 30, click * np.exp(-t * 141) * 0.034, -0.32)
    for i in range(12):
        t = time(0.18)
        tick = 0.64 * rng.normal(size=len(t)) * np.exp(-t * 335)
        tick += np.sin(TAU * (2370 if i % 2 else 2720) * t) * np.exp(-222 * t) * 0.31
        tick += 0.22 * np.sin(TAU * 960 * t) * np.exp(-t * 135)
        tick += np.roll(tick, 820) * 0.46
        add(0.6 + i, tick * (0.042 if i < 7 else 0.064 if i < 10 else 0.117), -0.16)
    mix *= 1.54
    assert np.abs(mix).max() < 0.6
    return mix.astype("<f4")


def subtitles(folder):
    def offset(match):
        h, m, s, ms = map(int, match.groups())
        total = ((h * 60 + m) * 60 + s) * 1000 + ms + SHIFT
        s, ms = divmod(total, 1000)
        m, s = divmod(s, 60)
        h, m = divmod(m, 60)
        return f"{h:02}:{m:02}:{s:02},{ms:03}"

    srt = (HERE.parent / "untertitel" / "Prototype-V1.en.srt").read_text(encoding="utf-8-sig")
    srt, n = re.subn(r"(\d\d):(\d\d):(\d\d),(\d{3})", offset, srt)
    assert n == 306
    path = folder / (NAME + ".en.srt")
    path.write_text(srt, encoding="utf-8")
    return path


def chapters(src, folder):
    lines = [";FFMETADATA1", "title=Prototype V-1"]
    with av.open(str(src)) as c:
        chapters = c.chapters()
    for i, ch in enumerate(chapters):
        start = ch["start"] + SHIFT if i else 0
        lines += [
            "[CHAPTER]",
            "TIMEBASE=1/1000",
            "START=" + str(start),
            "END=" + str(ch["end"] + SHIFT),
            "title=" + ch["metadata"]["title"],
        ]
    file = folder / "chapters.txt"
    file.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return file


def finish(source, folder, output):
    check_source(source)
    intro = folder / "intro.f32"
    opening().tofile(intro)
    subs = subtitles(output)
    meta = chapters(source, folder)
    dest = output / (NAME + ".mp4")
    graph = (
        f"[1:a]adelay={LEAD * 1600}S:all=1[base];"
        f"[base][2:a]amix=inputs=2:duration=first:normalize=0,atrim=end_sample={(LEAD + END) * 1600}[mix]"
    )
    sp.run(
        [
            ffmpeg(),
            "-n",
            "-loglevel",
            "error",
            "-i",
            str(folder / "picture.mp4"),
            "-i",
            str(source),
            "-f",
            "f32le",
            "-ar",
            "48000",
            "-ac",
            "2",
            "-i",
            str(intro),
            "-i",
            str(subs),
            "-f",
            "ffmetadata",
            "-i",
            str(meta),
            "-filter_complex",
            graph,
            "-map",
            "0:v",
            "-map",
            "[mix]",
            "-map",
            "3:s",
            "-map_metadata",
            "4",
            "-map_chapters",
            "4",
            "-c:v",
            "copy",
            "-c:a",
            "aac",
            "-b:a",
            "320k",
            "-c:s",
            "mov_text",
            "-disposition:s:0",
            "0",
            "-metadata:s:s:0",
            "language=eng",
            "-metadata:s:a:0",
            "language=eng",
            "-movie_timescale",
            "3000",
            "-video_track_timescale",
            "30000",
            "-movflags",
            "+faststart",
            str(dest),
        ],
        check=True,
    )
    return dest


if __name__ == "__main__":
    finish(*map(Path, sys.argv[1:]))
