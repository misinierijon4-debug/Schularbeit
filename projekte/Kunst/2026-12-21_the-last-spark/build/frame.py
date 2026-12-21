"""Einzelbilder im Endlook: python frame.py s3 0,60,120 [breite] [spp] -> bench/f_s3_0060.jpg + Kontaktbogen."""
import sys, time; sys.path.insert(0, '.')
import numpy as np, cv2, os
from spark import final, shots
name = sys.argv[1]; fr = [int(x) for x in sys.argv[2].split(',')]; W = int(sys.argv[3]) if len(sys.argv) > 3 else 960; spp = int(sys.argv[4]) if len(sys.argv) > 4 else 12
out = os.environ.get('BENCH', '/tmp/claude-0/s/476693979476/scratchpad/bench/'); t0 = time.time()
R_ = final.Renderer(name, 'beauty', (W, W * 9 // 16), spp)
for i in fr: t1 = time.time(); R_.render(i, out + f'b_{name}_{i:04d}.exr'); print(i, round(time.time() - t1, 1), 's', flush=True)
sh = R_.sh; R_ = final.Renderer(name, 'vol', vres=(W // 3, W * 9 // 48), vspp=16)
for i in fr: R_.render(i, out + f'v_{name}_{i:04d}.exr')
ims = []
for i in fr:
    im = (final.comp(sh, i, out + f'b_{name}_{i:04d}.exr', out + f'v_{name}_{i:04d}.exr')[..., ::-1] * 255).astype(np.uint8); cv2.imwrite(out + f'f_{name}_{i:04d}.jpg', im, [1, 93]); ims.append(im)
c = 2 if len(ims) > 1 else 1
while len(ims) % c: ims.append(ims[0] * 0)
cv2.imwrite(out + f'f_{name}.jpg', np.vstack([np.hstack(ims[k:k + c]) for k in range(0, len(ims), c)]), [1, 90]); print('fertig', round(time.time() - t0, 1))
