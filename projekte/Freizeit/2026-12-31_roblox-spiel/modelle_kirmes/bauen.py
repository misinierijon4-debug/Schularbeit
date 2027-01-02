"""Baut die 3D-Teile der Kirmes.

Start: python bauen.py <Zwischenordner> [Teil ...]
Jedes Teil entsteht in einem eigenen Prozess, drei zugleich. Fertige Teile im Zwischenordner bleiben erhalten;
wird ein Teil beim Namen genannt, entsteht es neu. Danach: python bauen.py <Zwischenordner> packen
"""
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HIER = os.path.dirname(os.path.abspath(__file__))


def eins(ordner, name):
    from lack import fertigen
    from teile import TEILE

    t = TEILE[name]
    m = fertigen(name, t["bau"](), t["palette"], t["dreiecke"], t["px"], f"{ordner}/{name}.glb", **t["wie"])
    json.dump(m, open(f"{ordner}/{name}.json", "w"))


def packen(ordner):
    from lack import bpy, leeren
    from teile import TEILE

    masse, gesamt = {}, {}
    for datei in dict.fromkeys(t["datei"] for t in TEILE.values()):
        leeren()
        bpy.data.orphans_purge(do_recursive=True)
        platz = 0
        for name in (n for n, t in TEILE.items() if t["datei"] == datei):
            bpy.ops.import_scene.gltf(filepath=f"{ordner}/{name}.glb")
            o = next(a for a in bpy.context.selected_objects if a.type == "MESH")
            o.name = o.data.name = name
            o.location.x = platz + o.dimensions.x / 2
            platz += o.dimensions.x + 1
            masse[name] = json.load(open(f"{ordner}/{name}.json"))
            masse[name]["datei"] = datei
        ziel = f"{HIER}/{datei}.glb"
        bpy.ops.export_scene.gltf(filepath=ziel, export_format="GLB", export_image_format="AUTO")
        gesamt[datei] = os.path.getsize(ziel) / 1e6
        print(f"DATEI {datei}.glb: {gesamt[datei]:.1f} MB")
        assert gesamt[datei] < 20, f"{datei}.glb ist zu groß"
    masse_schreiben(masse)


def masse_schreiben(masse):
    zeilen = ["-- Maße der 3D-Teile aus modelle_kirmes/, geschrieben von modelle_kirmes/bauen.py. Nicht von Hand ändern.", "return {"]
    for n, m in masse.items():
        g, o = (", ".join(f"{a:.3f}" for a in m[w]) for w in ("groesse", "mitte"))
        zeilen.append(f"\t{n} = {{ groesse = {{ {g} }}, mitte = {{ {o} }}, dreiecke = {m['dreiecke']} }},")
    import numpy as np
    from teile import MASKENGROESSE, maskenlage

    # Lage der Masken an den Pferden, gleich in Roblox-Achsen (x, hoch, -y)
    zeilen.append(f"\tMaskengroesse = {MASKENGROESSE},\n\tMaskenlage = {{")
    u = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)
    for n in ("PferdA", "PferdB", "PferdC"):
        ort, m = maskenlage(n)
        werte = np.r_[u @ ort, (u @ m @ u.T).ravel()]
        zeilen.append(f"\t\t{n} = {{ {', '.join(f'{a:.4f}' for a in werte)} }},")
    zeilen.append("\t},")
    open(f"{HIER}/../karte/kirmes/masse.luau", "w").write("\n".join(zeilen + ["}"]) + "\n")


if __name__ == "__main__":
    ordner, namen = os.path.abspath(sys.argv[1]), sys.argv[2:]
    os.makedirs(ordner, exist_ok=True)
    if namen[:1] == ["eins"]:
        eins(ordner, namen[1])
    elif namen == ["packen"]:
        packen(ordner)
    else:
        from teile import TEILE

        namen = namen or [n for n in TEILE if not os.path.exists(f"{ordner}/{n}.json")]

        def los(n):
            a = subprocess.run([sys.executable, __file__, ordner, "eins", n], capture_output=True, text=True, check=False)
            print(*([z for z in a.stdout.splitlines() if z.startswith("TEIL")] or [n, a.stdout[-800:], a.stderr[-2500:]]), flush=True)

        with ThreadPoolExecutor(int(os.environ.get("ZUGLEICH", 3))) as h:
            list(h.map(los, namen))
