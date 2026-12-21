"""Bewegungslabor: nur Figur, Kugel, Steg. python lab.py s3 a b step [side|front|back] cols width"""
import sys, time, math; sys.path.insert(0, '.')
import numpy as np, cv2, bpy
from spark import bl, robot, shots, mats, world, sim
from spark.kit import *
from spark.layout import *
a_ = sys.argv; name, a, b, st = a_[1], int(a_[2]), int(a_[3]), int(a_[4]); mode = a_[5] if len(a_) > 5 else 'side'; cols = int(a_[6]) if len(a_) > 6 else 8; W = int(a_[7]) if len(a_) > 7 else 240
out = '/tmp/claude-0/s/476693979476/scratchpad/bench/'; sh = getattr(shots, name)(); s = bl.reset(); L = mats.library()
P = robot.build(); me = {k: m.to_mesh(k, L) for k, m in P.items()}; W0 = robot.solve(sh.robot[0]); ob = {k: bl.obj(k, me[robot.mesh_of(k)]) for k in W0}
G_ = {}; g = Mesh()
for x0, x1 in ((X0, GAP[0]), (GAP[1], X1)): box(g, x1 - x0, 1.6, .05, 'mossbase', T((x0 + x1) / 2, 0, FLOOR - .025))
bl.obj('f', g.to_mesh('f', L))
if 'heart' in a_: OUT = {}; world.heart(OUT); bl.obj('h', OUT['heart_static'][0].to_mesh('h', L))
if name == 's2': bl.obj('n', world.nest().to_mesh('n', L))
o = Mesh(); sphere(o, ORB_R, 'brass'); orb = bl.obj('orb', o.to_mesh('orb', L, 180)); ex = {}
OUT = {}; world.mechanism(OUT); l = Mesh(); chainlink(l, .115, .075, .0135, 'steel', None, 4, 6); lm = l.to_mesh('l', L)
for k in sh.tr:
    if k in ('pendulum', 'post'): ex[k] = bl.obj(k, OUT[k][0].to_mesh(k, L))
    elif k.startswith('sl'): ex[k] = bl.obj(k, lm)
    elif k.startswith('plate'): ex[k] = bl.obj(k, OUT['plate'][0].to_mesh(k, L))
s.world = bpy.data.worlds.new('w'); s.world.node_tree.nodes['Background'].inputs[0].default_value = (.55, .6, .65, 1); bl.light('k', 'SUN', 3, (1, 1, 1), bl.look((3, 6, 8), (0, 0, 0)), .1)
c = bl.camera(); s.camera = c; bl.render_setup(s, W, int(W * (.5625 if mode == 'cam' else .75)), 4, denoise=True, mblur=False); s.cycles.max_bounces = 1; s.cycles.denoising_prefilter = 'FAST'; s.view_settings.look = 'AgX - Base Contrast'
ims = []
for i in range(a, b, st):
    j = i + 1; Wm = robot.solve(sh.robot[j])
    for k, M in Wm.items(): bl.set_m(ob[k], M)
    for k in ex: bl.set_m(ex[k], sh.tr[k][j])
    if sh.orb is not None: bl.set_m(orb, T(*sh.orb[j]))
    p = np.array(sh.robot[j]['pos']); q = np.array([p[0], p[1], max(p[2], FLOOR + .2) + .22]); d = {'side': (0, 5, .4), 'front': (4.2, 2.4, .6), 'back': (-4, 2.5, 1.2), 'top': (.01, .5, 5), 'cam': (1, 1, 1), 'low': (3.4, 3.4, -1.0), 'high': (3.0, 3.4, 2.6)}[mode]
    bl.set_m(c, sh.cam[j] if mode == 'cam' else bl.look(q + np.array(d), q)); c.data.lens = sh.lens[j] if mode == 'cam' else 108; bl.shot(s, out + f'lab_tmp_{name}.jpg'); im = cv2.imread(out + f'lab_tmp_{name}.jpg'); cv2.putText(im, f"{i} {sh.tsim[j]:.2f}" if hasattr(sh, 'tsim') else str(i), (4, 12), 0, .4, (0, 0, 0), 1, cv2.LINE_AA); ims.append(im)
while len(ims) % cols: ims.append(np.zeros_like(ims[0]) + 90)
cv2.imwrite(out + f'lab_{name}_{mode}.jpg', np.vstack([np.hstack(ims[i:i + cols]) for i in range(0, len(ims), cols)]), [1, 88])
