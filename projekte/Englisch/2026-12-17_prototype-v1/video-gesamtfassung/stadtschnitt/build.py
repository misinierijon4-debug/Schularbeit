"""Rebuild from the checked-in V6 parts, without downloading or cloning voices."""

import subprocess as sp
import sys
import tempfile
from pathlib import Path

from detail import details
from finish import NAME, finish
from picture import render
from plates import HERE, cities, encode
from verify import verify
from watch import face


def main():
    if not __debug__:
        raise RuntimeError("Run without -O so validation is enabled")
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "out"
    output.mkdir(exist_ok=True, parents=True)
    for ext in (".mp4", ".en.srt"):
        if (output / (NAME + ext)).exists():
            raise FileExistsError("Use a new output directory")
    with tempfile.TemporaryDirectory(dir=output) as temp:
        folder = Path(temp)
        source = folder / "v6.mp4"
        sp.run(
            [sys.executable, str(HERE.parent / "assemble_export.py"), "--output", str(source)],
            check=True,
        )
        cities(folder)
        encode(folder / "watch.mkv", (face(n) for n in range(54)), 54)
        details(source, folder)
        render(source, folder)
        finish(source, folder, output)
        verify(source, output)


if __name__ == "__main__":
    main()
