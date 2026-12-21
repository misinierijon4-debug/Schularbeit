"""Look-Test: Beauty + Volumenpass + Compositing fuer Standpositionen."""
import sys, time, math; sys.path.insert(0, '.')
import numpy as np, cv2
from spark import bl, robot, world, post
from spark.kit import *
from spark.layout import *
from spark.scene import Scene
from test_views import V
S = Scene(); s = S.s; out = '/tmp/claude-0/s/476693979476/scratchpad/bench/'; keys = sys.argv[1].split(','); W, Hh = 960, 540
bl.render_setup(s, W, Hh, 16, mblur=False); bl.exr_output(s)
def setup(k):
    e, t, l, op, rp = V[k]; S.orb_at(op); S.rob_pose(dict(pos=(rp[0], rp[1], FLOOR + .33), yaw=math.pi / 2 if k != 'nest' else math.pi * .8)); bl.set_m(S.cam, bl.look(e, t)); S.cam.data.lens = l
t0 = time.time()
for k in keys: setup(k); bl.render_exr(s, out + f'b_{k}.exr')
print('beauty', time.time() - t0); t0 = time.time(); bl.volume_mode(s, spp=16)
for k in keys: setup(k); bl.render_exr(s, out + f'v_{k}.exr')
print('volume', time.time() - t0)
for k in keys:
    b, d = post.read(out + f'b_{k}.exr'); v, dv = post.read(out + f'v_{k}.exr'); d, dv = d * 90, dv * 90
    vu = post.upsample(v, dv, d); print(k, 'vol', vu.mean(), 'beauty', b.mean())
    img = b * np.exp(-.012 * d)[..., None] + vu
    cv2.imwrite(out + f'l_{k}.jpg', (post.finish(img)[..., ::-1] * 255).astype(np.uint8))
