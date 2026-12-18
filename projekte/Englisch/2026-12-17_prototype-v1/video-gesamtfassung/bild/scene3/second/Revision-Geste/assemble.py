#!/usr/bin/env python3
"""Materialize the isolated 3.20 picture revision without re-encoding the master."""
import argparse, hashlib, json, shutil, subprocess, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
FRAMES = [3902, 68, 1805]

def sha256(path):
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(chunk)
    return digest.hexdigest()

def run(*args, cwd=None):
    return subprocess.check_output(list(map(str, args)), cwd=cwd)

def count(path):
    raw = run('ffprobe', '-v', 'error', '-select_streams', 'v:0',
              '-show_entries', 'stream=nb_frames', '-of', 'csv=p=0', path)
    return int(raw.decode().strip().rstrip(','))

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('original', type=Path, help='Existing verified Prototype-V1-Szene-3-Buchschluss.mp4')
    parser.add_argument('output', type=Path, help='A new, nonexistent output .mp4')
    args = parser.parse_args()
    original = args.original.resolve()
    out = args.output.resolve()
    patch = HERE / 'scene3-shot20.mp4'
    proof = json.loads((HERE / 'QC.json').read_text(encoding='utf-8'))
    if out.exists() or out.suffix.lower() != '.mp4':
        parser.error('Choose an unused .mp4 file name; existing material is never overwritten.')
    if sha256(original) != proof['original_sha256'] or sha256(patch) != proof['shot20_sha256']:
        parser.error('Master/patch is not the verified revision. No output written.')
    out.parent.mkdir(parents=True, exist_ok=True)
    ff = ('ffmpeg', '-hide_banner', '-nostdin', '-loglevel', 'error', '-y')
    with tempfile.TemporaryDirectory(prefix='szene3-', dir=out.parent) as tmp:
        tmp = Path(tmp)
        run(*ff, '-i', original, '-map', '0:v:0', '-an', '-c', 'copy', '-f', 'segment',
            '-segment_format', 'mp4', '-segment_times', '130.066667,132.333333',
            '-segment_time_delta', '0.01667', '-reset_timestamps', '1',
            '-segment_format_options', 'video_track_timescale=15360', 'old%02d.mp4', cwd=tmp)
        shutil.copyfile(patch, tmp / 'shot20.mp4')
        names = ['old00.mp4', 'shot20.mp4', 'old02.mp4']
        if [count(tmp / n) for n in names] != FRAMES:
            raise RuntimeError('Unexpected cut boundaries; do not use this export.')
        rows = [f"file '{n}'\nduration {c/30:.12f}\n" for n,c in zip(names,FRAMES)]
        (tmp / 'splice.txt').write_text('ffconcat version 1.0\n'+''.join(rows), encoding='ascii')
        run(*ff, '-f', 'concat', '-safe', '0', '-i', 'splice.txt', '-i', original,
            '-map', '0:v:0', '-map', '1:a:0', '-c', 'copy', '-video_track_timescale', '15360',
            '-movflags', '+faststart', 'candidate.mp4', cwd=tmp)
        made=tmp/'candidate.mp4'
        if count(made) != sum(FRAMES):
            raise RuntimeError('Wrong total frame count. No output written.')
        actual=sha256(made)
        # Exact byte check on the reference FFmpeg revision. Cross-version muxers can
        # write other headers; refuse them rather than claim this exact deliverable.
        if actual != proof['export_sha256']:
            raise RuntimeError(f'MP4 hash differs: {actual}. Use the verified FFmpeg build named in QC.json.')
        with made.open('rb') as src, out.open('xb') as dst:
            shutil.copyfileobj(src,dst)
    print(f'{actual}  {out}')
if __name__ == '__main__':
    main()
