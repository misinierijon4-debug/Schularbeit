"""Rendert Durchgaenge eines Shots, wiederaufnehmbar (vorhandene Bilder werden uebersprungen).
python render.py <shot> <beauty|vol|comp> [--p preview|final] [--a 0] [--b N] [--step 1] [--rev]
Ausgabe: $OUT/<preset>/{b,v}/<shot>_####.exr und $OUT/<preset>/f/######.png (globale Bildnummer)"""
import sys, os, time, argparse; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
ap = argparse.ArgumentParser(); ap.add_argument('shot'); ap.add_argument('mode'); ap.add_argument('--p', default='preview'); ap.add_argument('--a', type=int, default=0); ap.add_argument('--b', type=int, default=9999); ap.add_argument('--step', type=int, default=1); ap.add_argument('--rev', action='store_true'); ap.add_argument('--force', action='store_true'); ap.add_argument('--limit', type=float, default=1e9)
A = ap.parse_args()
PRE = dict(preview=dict(res=(480, 270), spp=6, vres=(240, 135), vspp=8), check=dict(res=(960, 540), spp=8, vres=(320, 180), vspp=12), final=dict(res=(1920, 1080), spp=dict(s1=14, s2=10, s4=10).get(A.shot, 8), vres=(480, 270), vspp=14))[A.p]
OUT = os.path.join(os.environ.get('OUT', '/tmp/claude-0/s/476693979476/scratchpad/render'), A.p)
for d in 'bvf': os.makedirs(os.path.join(OUT, d), exist_ok=True)
from spark import shots
n = dict(shots.SHOTS)[A.shot]; fr = list(range(A.a, min(A.b, n), A.step)); fr = fr[::-1] if A.rev else fr
P = lambda k, i: os.path.join(OUT, k, f'{A.shot}_{i:04d}.exr'); F = lambda i: os.path.join(OUT, 'f', f'{shots.START[A.shot] + i:06d}.png')
from spark import final
t0 = time.time(); done = 0
if A.mode == 'comp':
    import cv2; sh = getattr(shots, A.shot)()
    for i in fr:
        if (os.path.exists(F(i)) and not A.force) or not (os.path.exists(P('b', i)) and os.path.exists(P('v', i))): continue
        im = (final.comp(sh, i, P('b', i), P('v', i))[..., ::-1] * 255 + .5).astype(np.uint8); cv2.imwrite(F(i), im, [16, 2]); done += 1
else:
    k = 'b' if A.mode == 'beauty' else 'v'; todo = [i for i in fr if A.force or not os.path.exists(P(k, i))]
    if todo:
        R_ = final.Renderer(A.shot, A.mode, PRE['res'], PRE['spp'], PRE['vres'], PRE['vspp'])
        for i in todo:
            if A.mode == 'beauty' and A.p == 'final': R_.S.s.cycles.samples = final.rays(A.shot, i, PRE['spp'])
            R_.render(i, P(k, i) + '.tmp.exr'); os.replace(P(k, i) + '.tmp.exr', P(k, i)); done += 1
            if time.time() - t0 > A.limit: break
print(A.shot, A.mode, done, 'Bilder', round(time.time() - t0, 1), 's', flush=True)
