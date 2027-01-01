"""Baut Hasan komplett: Skulptur, Texturen, glTF und Montageskript.

    python bauen.py            volle Qualität
    python bauen.py 512        Entwurf mit kleinen Texturen
"""
import sys
import time
from pathlib import Path

import backen
import glieder
import kopf
import rumpf
import stoffe
from gelenke import KERNE, TEILE
from netz import STUECKE

ziel = Path(__file__).resolve().parent.parent / "Studio"
n = int(sys.argv[1]) if len(sys.argv) > 1 else 2048
start = time.time()
backen.leeren()
stoffe.bauen(*kopf.texturen())
kopf.kopf()
rumpf.rumpf()
rumpf.schoesse()
rumpf.trophaeen()
glieder.arme()
glieder.beine()
print(f"{len(STUECKE)} Stücke, Skulptur {sum(len(s['hi'][1]) for s in STUECKE)} Dreiecke, {time.time() - start:.0f} s", flush=True)
masse = backen.backen(STUECKE, ziel, dict(Kopf=n, Koerper=n), 4 if n < 1000 else 8)
assert set(masse) == set(TEILE), set(masse) ^ set(TEILE)


def zahl(*a):
    return ", ".join(f"{x:.5f}" for x in a)


teile = "\n".join(f'        {name} = {{ {zahl(*m, *d)}, "{TEILE[name]}" }},' for name, (m, d, _) in masse.items())
zeilen = []
for kern, gelenk, eltern, punkt, mitte, groesse in KERNE:
    zeilen.append(f'        {{ "{kern}", "{gelenk}", "{eltern}", V({zahl(*punkt)}), V({zahl(*(punkt if mitte is None else mitte))}), V({zahl(*(groesse or (0.3, 0.3, 0.3)))}), {"true" if groesse else "false"} }},')
vorlage = Path(__file__).with_name("Montage.template").read_text()
(ziel / "Montage.luau").write_text(vorlage.replace("TEILELISTE", teile).replace("KERNLISTE", "\n".join(zeilen)))
print("Dreiecke gesamt:", sum(x[2] for x in masse.values()), {k: v[2] for k, v in masse.items()})
print(f"fertig nach {time.time() - start:.0f} s")
