#!/usr/bin/env python3
"""Validate the 14-shot Scene 2 delivery, build its labeled contact sheet, exit 1 on failure."""
import argparse
import json
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
FPS = 24


def run(args):
    return subprocess.run(args, capture_output=True, check=True).stdout


def grouped(indices):
    out = []
    for n in indices:
        if out and out[-1][1] == n - 1:
            out[-1][1] = n
        else:
            out.append([n, n])
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('video', type=Path)
    ap.add_argument('--cues', type=Path, default=ROOT/'src/scene2-cues.json')
    ap.add_argument('--sheet', type=Path)
    ap.add_argument('--report', type=Path)
    args = ap.parse_args()
    sheet = args.sheet or args.video.with_suffix('.contact.jpg')
    cues = json.loads(args.cues.read_text())
    starts, durations, length = (cues[k] for k in ('starts', 'durations', 'length'))
    if not (cues['fps'] == FPS and len(starts) == len(durations) == 14 and starts[0] == 0
            and all(isinstance(d, int) and d > 0 for d in durations)
            and [a+b for a,b in zip(starts,durations)] == starts[1:]+[length]):
        ap.error('cue sheet must describe fourteen contiguous shots at 24 fps')
    probe = json.loads(run(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(args.video)]))
    vs = next((s for s in probe['streams'] if s['codec_type'] == 'video'), {})
    aus = next((s for s in probe['streams'] if s['codec_type'] == 'audio'), {})
    issues = []
    if not vs or not aus:
        issues.append('missing video or audio stream')
    for label, stream in [('container',probe.get('format',{})),('video',vs),('audio',aus)]:
        if abs(float(stream.get('duration',-1))-length/FPS) > 1/FPS+.001:
            issues.append(f'{label} duration differs by more than one frame')
    if any(vs.get(k,'0/1') in ('0/0', None) or Fraction(vs.get(k,'0/1')) != FPS
           for k in ('avg_frame_rate','r_frame_rate')):
        issues.append('video rate is not 24 fps')

    mids = [s+d//2 for s,d in zip(starts,durations)]
    # Threshold: 99% of the downsampled image at or below 12/255. Scans *every* frame.
    # The only authored full-frame fade is the last 49 frames of 2.14.
    base = ['ffmpeg','-nostdin','-v','error','-threads','2','-i',str(args.video),
            '-map','0:v:0','-filter_threads','1']
    raw = run(base+['-vf','scale=64:36:flags=area,format=gray','-fps_mode','passthrough','-f','rawvideo','-threads','1','-']) if vs else b''
    step = 64*36
    actual_frames = len(raw)//step
    if actual_frames != length or len(raw)%step:
        issues.append(f'decoded {actual_frames} frames, expected {length}')
    lut = bytes(0 if i<=12 else 1 for i in range(256))
    black = [i for i in range(actual_frames)
             if raw[i*step:(i+1)*step].translate(lut).count(1) <= step//100]
    early = [f for f in black if f < max(starts[-1],length-49)]
    if early:
        issues.append(f'unexpected near-black frame ranges (inclusive): {grouped(early)}')
    # A single sequential select pass, no approximate seeking between keyframes.
    select = '+'.join(f'eq(n\\,{f})' for f in mids)
    w,h = 320,180
    pixels = run(base+['-vf',f'select={select},scale={w}:{h}:flags=area,format=rgb24',
                       '-fps_mode','passthrough','-f','rawvideo','-threads','1','-']) if vs else b''
    stride = w*h*3
    if len(pixels) != stride*sum(f < actual_frames for f in mids):
        issues.append('FFmpeg did not return the expected midpoint thumbnails')
    sheet_im = Image.new('RGB',((w+8)*4+8,(h+32)*4+8),(20,23,28))
    draw = ImageDraw.Draw(sheet_im)
    pos = 0
    for i,f in enumerate(mids):
        x,y = 8+(i%4)*(w+8),8+(i//4)*(h+32)
        if f < actual_frames and pos+stride<=len(pixels):
            sheet_im.paste(Image.frombytes('RGB',(w,h),pixels[pos:pos+stride]),(x,y))
            pos+=stride
        else:
            draw.text((x+12,y+h//2),'MISSING',fill='red')
            issues.append(f'2.{i+1:02} missing midpoint f{f}')
        if f in black:
            issues.append(f'2.{i+1:02} near-black midpoint f{f}')
        draw.text((x+2,y+h+5),f'2.{i+1:02}    frame {f}   |   {f/FPS:05.2f} s',fill='white')
    sheet.parent.mkdir(parents=True,exist_ok=True)
    sheet_im.save(sheet,quality=92)
    result = dict(passed=not issues, video=str(args.video), expected_frames=length,
                  decoded_frames=actual_frames, expected_seconds=length/FPS,
                  audio_codec=aus.get('codec_name'), video_codec=vs.get('codec_name'),
                  midpoint_frames=mids, near_black_ranges=grouped(black),
                  sheet=str(sheet), issues=issues)
    report = json.dumps(result,indent=2)
    if args.report:
        args.report.parent.mkdir(parents=True,exist_ok=True)
        args.report.write_text(report+'\n')
    print(report)
    return bool(issues)


if __name__ == '__main__':
    try:
        sys.exit(main())
    except subprocess.CalledProcessError as err:
        sys.exit(err.stderr.decode(errors='replace').strip() or str(err))
