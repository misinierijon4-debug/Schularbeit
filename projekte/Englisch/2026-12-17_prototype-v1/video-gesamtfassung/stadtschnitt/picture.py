"""One picture encode. Each source decoder is bounded to a single edit."""

import hashlib
import subprocess as sp
import sys
from pathlib import Path

import av
from plates import EDITS, END, LEAD, ffmpeg

SHA = "81c3443a003420c808588fa8fc841ced731281fe415681261369e95dc43b6a01"


def check_source(path):
    with open(path, "rb") as src:
        if hashlib.file_digest(src, "sha256").hexdigest() != SHA:
            raise ValueError("Expected the verified V6 export")


def render(source, folder):
    check_source(source)
    parts = []
    last = 0
    for name, (a, b) in EDITS.items():
        if a > last:
            parts.append((source, last, a - last))
        parts.append((folder / (name + ".mkv"), 0, b - a or LEAD))
        last = b
    parts.append((source, last, END - last))
    assert sum(count for _, _, count in parts) == END + LEAD

    cmd = [
        ffmpeg(),
        "-y",
        "-loglevel",
        "warning",
        "-stats_period",
        "15",
        "-stats",
        "-filter_complex_threads",
        "4",
    ]
    chains = []
    for i, (path, start, count) in enumerate(parts):
        if path != source:
            with av.open(str(path)) as clip:
                assert sum(1 for packet in clip.demux(video=0) if packet.size) == count
        cmd += [
            "-threads",
            "2",
            "-ss",
            f"{start / 30:.8f}",
            "-t",
            f"{(count + 1) / 30:.8f}",
            "-i",
            str(path),
        ]
        chains.append(f"[{i}:v]trim=end_frame={count},settb=1/30,setpts=N,setsar=1[v{i}]")

    # Raise low-mid luma by at most 14 digital levels. Preserve true black, the
    # actual city outage, and the original black card after the laptop closes.
    grade = "lutyuv=y='val+max(0,min((val-16)*0.32,min(14,(235-val)*0.17)))'"
    enable = f"between(n,{19934 + LEAD},{19953 + LEAD})+between(n,{20034 + LEAD},{20602 + LEAD})"
    chains.append(
        "".join(f"[v{i}]" for i in range(len(parts)))
        + f"concat=n={len(parts)}:v=1:a=0,settb=1/30,setpts=N,{grade}:enable='{enable}'[v]"
    )
    out = folder / "picture.mp4"
    cmd += [
        "-filter_complex",
        ";".join(chains),
        "-map",
        "[v]",
        "-map_chapters",
        "-1",
        "-an",
        "-c:v",
        "libx264",
        "-preset",
        "veryfast",
        "-crf",
        "13",
        "-pix_fmt",
        "yuv420p",
        "-colorspace",
        "bt709",
        "-color_primaries",
        "bt709",
        "-color_trc",
        "bt709",
        "-g",
        "150",
        "-force_key_frames",
        ",".join(str((n + LEAD) / 30) for n in (0, 4659, 6979, 12754, 20753)),
        "-r",
        "30",
        "-fps_mode",
        "cfr",
        str(out),
    ]
    sp.run(cmd, check=True)
    with av.open(str(out)) as result:
        assert result.streams.video[0].frames == END + LEAD


if __name__ == "__main__":
    render(Path(sys.argv[1]), Path(sys.argv[2]))
