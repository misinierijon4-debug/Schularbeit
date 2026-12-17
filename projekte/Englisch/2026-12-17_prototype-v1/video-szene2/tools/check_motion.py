"""Prüft Bewegungsfolgen und Tonversatz von Szene 2 gegen den Akzent-Mix."""
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parents[1]
movie = Path(sys.argv[1])
reference = Path(sys.argv[2]) if len(sys.argv)>2 else root/'public/audio-accent/scene-2-accent-mix.m4a'
out = root/'out'/movie.stem
out.mkdir(exist_ok=True, parents=True)
cues = json.loads((root/'src/scene2-accent-cues.json').read_text())
fps = cues['fps']


def decode(path, *args):
    return subprocess.check_output(['ffmpeg','-v','error','-i',str(path),*args,'-'])


def audio(path):
    return np.frombuffer(decode(path,'-vn','-ar','12000','-ac','1','-f','f32le'),'<f4')


def compare(a,b):
    # Kreuzkorrelation im Bereich +/- 2 Bilder. Nur gleiche Zeitfenster vergleichen.
    n = min(len(a),len(b))
    m = 2*12000//fps
    ref = a[m:n-m]
    test = b[:n]
    corr = np.correlate(test,ref,'valid')
    lag = int(corr.argmax())-m
    score = corr[m]/(np.linalg.norm(ref)*np.linalg.norm(test[m:n-m])+1e-12)
    return lag,round(float(score),4)


a,b = audio(reference),audio(movie)
w,h = 256,144
raw = decode(movie,'-an','-vf',f'scale={w}:{h}:flags=area','-pix_fmt','rgb24','-fps_mode','passthrough','-f','rawvideo')
frames = np.frombuffer(raw,np.uint8).reshape((-1,h,w,3))
assert len(frames)==cues['length']
report=[]
for shot,(start,duration) in enumerate(zip(cues['starts'],cues['durations']),1):
    end=start+duration
    # Innerhalb jeder Einstellung tatsächlich alle aufeinanderfolgenden Paare prüfen.
    change=np.abs(np.diff(frames[start:end].astype(np.int16),axis=0)).mean(axis=(1,2,3))
    peaks=np.argsort(change)[::-1][:3]+start+1
    span=slice(start*12000//fps,end*12000//fps)
    lag,score=compare(a[span],b[span])
    report.append(dict(shot=shot,peaks=peaks.tolist(),max_change=round(float(change.max()),2),
                       lag_samples=lag,correlation=score))
    print(shot,peaks,round(float(change.max()),2),lag,score)
    # Der zweite Streifen umfasst den stärksten Bewegungsmoment bildgenau.
    focus = max(start, min(end-12, int(peaks[0])-6))
    picks = list(np.linspace(start,end-1,12,dtype=int)) + list(range(focus,focus+12))
    sheet=Image.new('RGB',(6*w,4*(h+18)),'#101722')
    draw=ImageDraw.Draw(sheet)
    for j,k in enumerate(picks):
        x,y=j%6*w,j//6*(h+18)
        sheet.paste(Image.fromarray(frames[k]),(x,y))
        draw.text((x+3,y+h),str(k),fill='white')
    sheet.save(out/f'{shot:02}.jpg',quality=93)
(out/'motion.json').write_text(json.dumps(report,indent=2))
if any(abs(r['lag_samples'])>12000//fps or r['correlation']<.90 for r in report):
    sys.exit('Tonabgleich prüfen')
