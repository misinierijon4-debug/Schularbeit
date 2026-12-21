import sys, time, math; sys.path.insert(0, '.')
import numpy as np
from spark import bl, robot, world
from spark.kit import *
from spark.layout import *
from spark.scene import Scene
S = Scene(); s = S.s; out = '/tmp/claude-0/s/476693979476/scratchpad/bench/'
V = {'nest': ((-21.3, 2.7, .55), (-23.7, .3, -.1), 32, (-23.86, .62, FLOOR + .66), (-23.5, .1)),
     'mid': ((-13.5, 6.2, .9), (-14.6, -2, .4), 24, (-14.0, RAIL_Y, orb_z(-14.0)), (-15.2, 0.1)),
     'gap': ((-4.5, 5.2, 1.4), (-7.5, -1, .0), 24, (-7.3, RAIL_Y, orb_z(-7.3)), (-9.95, 0.1)),
     'heart': ((2.6, 3.4, .9), (-.5, -1, -.1), 24, (-3.0, RAIL_Y, orb_z(-3.0)), (-1.2, 0)),
     'front': ((-.4, -9, .6), (-.4, 0, -.1), 22, (0, 0, 0), (-.75, 0)),
     'eye': ((-24.05, -.9, .15), (-24.0, 0.05, .02), 50, (-23.86, .62, FLOOR + .66), (-23.5, .1))}
bl.render_setup(s, 960, 540, 20, mblur=False)
for k in sys.argv[1].split(','):
    e, t, l, op, rp = V[k]; t0 = time.time()
    S.orb_at(op); S.rob_pose(dict(pos=(rp[0], rp[1], FLOOR + .33), yaw=math.pi / 2 if k != 'nest' else math.pi * .8, footL=None))
    bl.set_m(S.cam, bl.look(e, t)); S.cam.data.lens = l; bl.shot(s, out + f'w_{k}.png'); print(k, round(time.time() - t0, 1))
