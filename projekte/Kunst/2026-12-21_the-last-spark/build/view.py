"""Freie Kamera in einem Shotzustand (nur Beauty): python view.py s3 175 "ex,ey,ez" "tx,ty,tz" lens out [b]"""
import sys, os; sys.path.insert(0, '.')
import numpy as np
from spark import final, bl, post
name, i = sys.argv[1], int(sys.argv[2]); e, t = (tuple(float(x) for x in a.split(',')) for a in sys.argv[3:5]); f = f'/tmp/claude-0/s/476693979476/scratchpad/bench/{sys.argv[6]}'
r = final.Renderer(name, 'beauty', (960, 540), 10); r.set(i); c = r.S.cam; c.animation_data_clear(); c.data.animation_data_clear(); bl.set_m(c, bl.look(e, t)); c.data.lens = float(sys.argv[5]); c.data.dof.use_dof = False
bl.render_exr(r.S.s, f + '.exr'); b, d = post.read(f + '.exr')
import cv2; cv2.imwrite(f + '.jpg', (post.finish(b, exposure=float(sys.argv[7]) if len(sys.argv) > 7 else 1.0)[..., ::-1] * 255).astype(np.uint8))
