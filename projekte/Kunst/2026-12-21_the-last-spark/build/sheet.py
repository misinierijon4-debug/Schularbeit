"""Kontaktbogen aus fertigen Bildern: python sheet.py <preset> a b step cols breite -> bench/sheet.jpg"""
import sys, cv2, numpy as np, os
p, a, b, st, c, W = sys.argv[1], *map(int, sys.argv[2:7]); D = f'/tmp/claude-0/s/476693979476/scratchpad/render/{p}/f/'; ims = []
for i in range(a, b, st):
    im = cv2.imread(D + f'{i:06d}.png'); im = np.zeros((W * 9 // 16, W, 3), np.uint8) if im is None else cv2.resize(im, (W, W * 9 // 16), interpolation=cv2.INTER_AREA); cv2.putText(im, str(i), (4, 12), 0, .4, (255, 255, 255), 1, cv2.LINE_AA); ims.append(im)
while len(ims) % c: ims.append(ims[0] * 0)
cv2.imwrite('/tmp/claude-0/s/476693979476/scratchpad/bench/' + (sys.argv[7] if len(sys.argv) > 7 else 'sheet') + '.jpg', np.vstack([np.hstack(ims[i:i + c]) for i in range(0, len(ims), c)]), [1, 88])
