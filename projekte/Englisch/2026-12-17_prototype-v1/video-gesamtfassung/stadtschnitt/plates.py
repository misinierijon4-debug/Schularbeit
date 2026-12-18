"""Render the inserts on exactly the original 30 Hz picture grid."""

import os
import shutil
import subprocess as sp
import sys
from pathlib import Path

import av
from city import City, H, W

HERE = Path(__file__).resolve().parent
FPS = 30
LEAD = 216
END = 21353
# In/out are frame indices in V6, exclusive out. The prologue is added, all else replaces.
EDITS = {
    "morning": (0, 0),
    "watch": (96, 150),
    "connection": (5250, 5300),
    "clip": (5736, 5794),
    "autumn": (7893, 8493),
    "night": (12754, 12844),
    "outage": (19954, 20034),
}


def ffmpeg():
    exe = os.environ.get("FFMPEG") or shutil.which("ffmpeg")
    if not exe:
        import imageio_ffmpeg

        exe = imageio_ffmpeg.get_ffmpeg_exe()
    return exe


def source_frames(source, first, last):
    with av.open(str(source)) as src:
        video = src.streams.video[0]
        src.seek(int(first / FPS / video.time_base), stream=video)
        for f in src.decode(video):
            n = round(f.pts * f.time_base * FPS)
            if n < first:
                continue
            assert n == first
            rgb = f.reformat(format="rgb24", src_colorspace="ITU709")
            yield rgb.to_image()
            first += 1
            if first == last:
                return
    raise ValueError("Incomplete V6 source")


def encode(path, images, count):
    args = [
        ffmpeg(),
        "-y",
        "-loglevel",
        "error",
        "-f",
        "rawvideo",
        "-pix_fmt",
        "rgb24",
        "-s",
        "1920x1080",
        "-r",
        "30",
        "-i",
        "-",
        "-vf",
        "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p",
        "-c:v",
        "ffv1",
        "-level",
        "3",
        "-threads",
        "6",
        "-colorspace",
        "bt709",
        str(path),
    ]
    with sp.Popen(args, stdin=sp.PIPE) as proc:
        num = 0
        for im in images:
            assert im.mode == "RGB" and im.size == (W, H)
            proc.stdin.write(im.tobytes())
            num += 1
        proc.stdin.close()
        if proc.wait() or num != count:
            raise RuntimeError(f"{path}: {num} of {count} frames")


def cities(folder):
    for night in [False, True]:
        plate = City(night)
        for name in ["night", "outage"] if night else ["morning"]:
            a, b = EDITS[name]
            count = b - a or LEAD
            print(name, count, flush=True)
            encode(
                folder / (name + ".mkv"),
                (plate.frame(n, name == "outage") for n in range(count)),
                count,
            )


if __name__ == "__main__":
    cities(Path(sys.argv[1]))
