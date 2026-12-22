"""Laedt die verwendeten CC0-Texturen (Poly Haven) nach assets/tex und prueft die MD5-Summen."""
import json, os, hashlib, urllib.request
from concurrent.futures import ThreadPoolExecutor
here = os.path.dirname(os.path.abspath(__file__)); out = os.path.join(here, "tex"); os.makedirs(out, exist_ok=True)
want = json.load(open(os.path.join(here, "textures.json")))
UA = {"User-Agent": "texture-fetch/1.0"}
def get(u): return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=60).read()
def job(item):
    name, res = item; d = json.loads(get(f"https://api.polyhaven.com/files/{name}")); r = []
    for key, tag in (("Diffuse", "diff"), ("arm", "arm"), ("Displacement", "disp")):
        f = d[key][res]["jpg"]; p = os.path.join(out, f"{name}_{tag}.jpg")
        if not (os.path.exists(p) and hashlib.md5(open(p, "rb").read()).hexdigest() == f["md5"]):
            b = get(f["url"]); assert hashlib.md5(b).hexdigest() == f["md5"], name; open(p, "wb").write(b)
        r.append(p)
    return r
with ThreadPoolExecutor(8) as ex:
    for r in ex.map(job, want.items()): print(*[os.path.basename(x) for x in r])
