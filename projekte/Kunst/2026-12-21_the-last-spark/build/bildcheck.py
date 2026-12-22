"""Prueft die fertigen Einzelbilder: Vollstaendigkeit, Groesse, Ausreisser, Flackern, Ausbrennen.
python bildcheck.py <ordner_f> <ziel.json> [schrittweite]
Flackern: Restabweichung eines Bildes vom Mittel seiner Nachbarn NACH Bewegungsausgleich (optischer Fluss), nur in ruhigen Bereichen."""
import sys, os, json, glob; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2
from concurrent.futures import ThreadPoolExecutor
from spark import shots
D, OUT = sys.argv[1], sys.argv[2]; N = sum(n for _, n in shots.SHOTS); cuts = sorted(shots.START.values()); cv2.setNumThreads(1)
names = [os.path.join(D, f"{i:06d}.png") for i in range(N)]; miss = [i for i, p in enumerate(names) if not os.path.exists(p)]
def load(i):
    if i in ms: return None
    im = cv2.imread(names[i]); s = im.shape[:2]; return cv2.resize(im, (640, 360), interpolation=cv2.INTER_AREA), s, float((im.min(2) >= 250).mean()), float((im.max(2) <= 4).mean())
ms = set(miss)
with ThreadPoolExecutor(3) as ex: Q = list(ex.map(load, range(N)))
shot = lambda i: [n for n, s in shots.START.items() if i >= s][-1]
def flick(i):
    if i == 0 or i >= N - 1 or shot(i - 1) != shot(i + 1) or any(Q[k] is None for k in (i - 1, i, i + 1)): return None
    a, b, c = (Q[k][0] for k in (i - 1, i, i + 1)); g = [cv2.cvtColor(x, cv2.COLOR_BGR2GRAY) for x in (a, b, c)]; Y, X = np.mgrid[0:360, 0:640].astype(np.float32); W = []; mag = 0
    for k, im in ((0, a), (2, c)):
        f = cv2.calcOpticalFlowFarneback(g[1], g[k], None, .5, 4, 21, 3, 7, 1.5, 0); mag = np.maximum(mag, np.hypot(f[..., 0], f[..., 1])); W.append(cv2.remap(im, X + f[..., 0], Y + f[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).astype(np.float32))
    d = np.abs(b.astype(np.float32) - (W[0] + W[1]) / 2).mean(2); calm = mag < 1.5; L = [x.mean() for x in (a, b, c)]
    return dict(flackern=float(d[calm].mean()) if calm.mean() > .1 else None, rest=float(d.mean()), licht=float(L[1] - (L[0] + L[2]) / 2))
with ThreadPoolExecutor(3) as ex: R = list(ex.map(flick, range(N)))
res = dict(bilder=N, fehlend=miss, groessen=sorted({q[1] for q in Q if q}), schnitte=cuts, einstellungen={})
for n, ln in shots.SHOTS:
    r = range(shots.START[n], shots.START[n] + ln); v = [(i, R[i]) for i in r if R[i]]; q = [Q[i] for i in r if Q[i]]
    if not v: continue
    fl = np.array([x["flackern"] for _, x in v if x["flackern"] is not None]); re = np.array([x["rest"] for _, x in v]); li = np.array([x["licht"] for _, x in v]); med = np.median(re); z = [(i, round(x["rest"], 2)) for (i, x) in v if x["rest"] > 2.5 * med + 1.0]
    res["einstellungen"][n] = dict(flackern_ruhige_flaechen_mittel=round(float(fl.mean()), 3) if len(fl) else None, flackern_max=round(float(fl.max()), 3) if len(fl) else None, rest_median=round(float(med), 3), ausreisser=z, lichtsprung_max=round(float(np.abs(li).max()), 3), lichtsprung_bild=int(v[int(np.abs(li).argmax())][0]), weiss_max=round(max(x[2] for x in q), 4), schwarz_max=round(max(x[3] for x in q), 4), mittlere_helligkeit=[round(float(min(x[0].mean() for x in q)), 1), round(float(max(x[0].mean() for x in q)), 1)])
json.dump(res, open(OUT, "w"), indent=1, ensure_ascii=False); print(json.dumps(res, indent=1, ensure_ascii=False)[:6000])
