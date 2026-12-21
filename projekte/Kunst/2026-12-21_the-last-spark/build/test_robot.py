import sys, time, math; sys.path.insert(0, '.')
import numpy as np, bpy
from spark import kit, bl, mats, robot
from spark.kit import *
t0 = time.time(); s = bl.reset(); L = mats.library()
P = robot.build(); ME = {k: m.to_mesh(k, L) for k, m in P.items()}
print('polys', sum(len(m.polygons) for m in ME.values()), 'build', time.time() - t0)
def put(pose, tag=''):
    for k, M in robot.solve(pose).items():
        bl.obj(tag + k, ME[robot.mesh_of(k)], M)
put({}, 'a')
put(dict(pos=(1.0, 0, .33), yaw=-1.0, bloom=1, iris=.9, lidU=.35, armL=(1.3, .1, .5, 0), curlL=.1, sp_pitch=.15, hd_pitch=-.1, earL=(.9, 1.2), earR=(.1, .2), footL=T(1.10, -.12, robot.ANK) @ R('z', -1.0)), 'b')
put(dict(pos=(-1.0, 0, .33), yaw=math.pi - .6, iris=.2, lidU=.6), 'c')
fl = Mesh(); box(fl, 8, 8, .1, 'plate', T(0, 0, -.05), .01); bl.obj('floor', fl.to_mesh('floor', L))
bl.light('k', 'AREA', 60, (1, .72, .45), bl.look((1.8, -2.5, 1.6), (0, 0, .5)), 1.0)
bl.light('r', 'AREA', 90, (.45, .75, 1), bl.look((-2.5, 2.5, 2.2), (0, 0, .5)), 1.5)
s.world = bpy.data.worlds.new('w'); s.world.node_tree.nodes['Background'].inputs[0].default_value = (.03, .045, .055, 1)
c = bl.camera(); s.camera = c; W = sys.argv[1] if len(sys.argv) > 1 else 'all'
V = {'all': ((.0, -4.2, 1.0), (0, 0, .55), 50), 'face': ((.35, -1.1, .95), (0, 0, .82), 50), 'b': ((.9, -1.6, .8), (1.0, 0, .55), 45)}
bl.render_setup(s, 1100, 620, 24)
for k in W.split(','):
    e, t, l = V[k]; bl.set_m(c, bl.look(e, t)); c.data.lens = l; bl.shot(s, f'/tmp/claude-0/s/476693979476/scratchpad/bench/rob_{k}.png'); print(k, time.time() - t0)
