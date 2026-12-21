"""Schnelle Vorschau: python preview.py s3 0 257 6 [cam|side] -> Kontaktbogen."""
import sys, time, math; sys.path.insert(0, '.')
import numpy as np, cv2, bpy
from spark import bl, robot, shots, apply
from spark.kit import *
name, a, b, st = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]); mode = sys.argv[5] if len(sys.argv) > 5 else 'cam'; cols = int(sys.argv[6]) if len(sys.argv) > 6 else 5; W = int(sys.argv[7]) if len(sys.argv) > 7 else 384
out = '/tmp/claude-0/s/476693979476/scratchpad/bench/'; t0 = time.time()
sh = getattr(shots, name)(); print('shot', round(time.time() - t0, 1), getattr(sh, 'info', ''))
AP = apply.Applier(clay=True); s = AP.S.s; AP.load(sh); bl.render_setup(s, W, W * 9 // 16, 5, denoise=True, mblur=False); s.cycles.max_bounces = 2; s.cycles.denoising_prefilter = "FAST"
ims = []; print('load', round(time.time() - t0, 1))
for i in range(a, b, st):
    AP.set(i)
    if mode == 'side':
        p = np.array(sh.robot[i + 1]['pos']); y = p[1]; bl.set_m(AP.S.cam, bl.look((p[0] + .3, y + 4.2, p[2] + .35), (p[0] + .3, y, p[2] + .05))); AP.S.cam.data.lens = 60; AP.S.cam.data.dof.use_dof = False
    if mode == 'front':
        p = np.array(sh.robot[i + 1]['pos']); bl.set_m(AP.S.cam, bl.look((p[0] + 2.4, p[1] + 2.0, p[2] + .5), (p[0], p[1], p[2] + .1))); AP.S.cam.data.lens = 50; AP.S.cam.data.dof.use_dof = False
    f = out + 'pv.jpg'; bl.shot(s, f); im = cv2.imread(f); cv2.putText(im, f"{i} t{sh.tsim[i + 1]:.2f}" if hasattr(sh, 'tsim') else str(i), (5, 14), 0, .42, (255, 255, 255), 1, cv2.LINE_AA); ims.append(im)
while len(ims) % cols: ims.append(np.zeros_like(ims[0]))
g = np.vstack([np.hstack(ims[i:i + cols]) for i in range(0, len(ims), cols)]); cv2.imwrite(out + f'sheet_{name}_{mode}.jpg', g, [1, 88]); print('fertig', round(time.time() - t0, 1), g.shape)
