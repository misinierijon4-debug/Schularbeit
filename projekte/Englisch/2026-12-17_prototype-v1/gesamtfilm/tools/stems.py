#!/usr/bin/env python3
"""Getrennte Spuren (Stimmen / Rest) aus den Original-Mischskripten der Szenen.

Die Mischskripte der Szenen 1, 2 und 4 werden unverändert nach build/stems/arbeit/ kopiert,
nur um ein paar Zeilen ergänzt, die die Busse vor dem Summieren speichern, und dort ausgeführt.
Nichts im Repo wird überschrieben (die Skripte schreiben ihre Cue-JSONs in die Kopie).
Danach wird jede Rekonstruktion gegen den freigegebenen Szenen-Master geprüft (gegen AAC-Ton
bleibt nur Codec-Rauschen um -33 dB relativ; Grenze -28 dB).

Ergebnis in build/stems/:
  s1_stimme.npy (mono, trocken)  s1_rest.npy   (Labor-Foley, Raumton)
  s2_stimme.npy (stereo)         s2_rest.npy   (Gasse: Foley, Luft)
  s3_stimme.npy (mono)           – Rest kommt aus mix_szene3.py
  s4_stimme.npy (stereo)         s4_atmo.npy, s4_sfx.npy (vor dem Ducking)
  zeilen.json   Start/Ende jeder Sprechzeile, Rolle und Sprecher
"""
import csv
import io
import json
import shutil
import subprocess as sp
import sys
import zipfile

import numpy as np

from audio import G, ROOT, SR, load

OUT = G / "build/stems"
WORK = OUT / "arbeit"


def patch(path, edits):
    text = path.read_text()
    for old, new in edits:
        assert text.count(old) == 1, (path.name, old)
        text = text.replace(old, new)
    path.write_text(text)


def run(cwd, script, *args):
    sp.run([sys.executable, "-I", str(cwd / "tools" / script), *args], cwd=cwd, check=True,
           stdout=sp.DEVNULL)


def rms_db(x):
    return float(20 * np.log10(np.sqrt(np.mean(np.square(x))) + 1e-12))


def check(name, rebuilt, master, limit_db):
    n = min(len(rebuilt), len(master))
    err = rms_db(rebuilt[:n] - master[:n]) - rms_db(rebuilt[:n])
    print(f"{name}: Abweichung zum Master {err:.1f} dB (Grenze {limit_db})")
    assert err < limit_db, name
    return round(err, 1)


def unzip(zpath, prefix, dest):
    with zipfile.ZipFile(zpath) as z:
        for m in z.namelist():
            if m.startswith(prefix) and not m.endswith("/"):
                target = dest / m[len(prefix):]
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(z.read(m))


def szene1():
    src = ROOT / "video-szene1-revision"
    w = WORK / "s1"
    (w / "tools").mkdir(parents=True, exist_ok=True)
    for d in ("src", "public"):
        if not (w / d).exists():
            (w / d).symlink_to(src / d)
    shutil.copy(src / "zeiten.json", w)
    shutil.copy(src / "tools/mix_scene1_revision.py", w / "tools")
    patch(w / "tools/mix_scene1_revision.py", [
        ("breath('S1-X1_V-1',20,43,2.24,2.94,950,-.025,'strained breath')\n",
         "breath('S1-X1_V-1',20,43,2.24,2.94,950,-.025,'strained breath')\nVOICE_WET=wet.copy()\n"),
        ("p=PRIVATE/'premaster.wav'\n", "p=PRIVATE/'premaster.wav'\nWET_PRE=wet.copy()\n"),
        ("wet*=gain(trim)\n", "wet*=gain(trim)\n"
         "_k=float(np.dot(wet[:,0],WET_PRE[:,0])/np.dot(WET_PRE[:,0],WET_PRE[:,0]))\n"
         "np.save(OUT/'stem_dry.npy',dry*_k); np.save(OUT/'stem_rest.npy',wet-VOICE_WET*_k)\n"),
    ])
    run(w, "mix_scene1_revision.py", "--original", str(ROOT / "Szene-1-ElevenLabs-Deutscher-Akzent.mp4"),
        "--takes", str(src / "public/stimmen"))
    # Bitgenaue Referenz ist der freigegebene Stereo-Mix (tools/assemble_media.py packt ihn aus);
    # gegen den AAC-Ton des MP4 bleiben nur Codec-Unterschiede um -34 dB.
    ref = src / "public/ton/Szene1.wav"
    if not ref.exists():
        sp.run([sys.executable, str(src / "tools/assemble_media.py")], check=True, stdout=sp.DEVNULL)
    err = check("Szene 1", load(w / "out/Szene-1-Revision-Ton.wav"), load(ref), -90)
    np.save(OUT / "s1_stimme.npy", np.load(w / "out/stem_dry.npy"))
    np.save(OUT / "s1_rest.npy", np.load(w / "out/stem_rest.npy"))
    qc = json.loads((w / "out/S1-Audio-QC.json").read_text())
    return err, qc["voices"]


def szene2():
    src = ROOT / "video-szene2"
    w = WORK / "s2"
    (w / "tools").mkdir(parents=True, exist_ok=True)
    unzip(ROOT / "Prototype-V1-Szene-2-V3-Projekt.zip", "video-szene2/public/audio-accent/", w / "public/audio-accent")
    unzip(ROOT / "Prototype-V1-Szene-2-V3-Projekt.zip", "video-szene2/public/audio/", w / "public/audio")
    shutil.copytree(src / "public/foley-v5", w / "public/foley-v5", dirs_exist_ok=True)
    shutil.copytree(src / "src", w / "src", dirs_exist_ok=True)
    shutil.copy(src / "tools/mix_scene2.py", w / "tools")
    patch(w / "tools/mix_scene2.py", [
        ("def strike(fr,seconds", "VOICE=mix.copy()\ndef strike(fr,seconds"),
        ("mix[last*UNIT:]*=np.linspace(1,0,n-last*UNIT)[:,None]\n",
         "mix[last*UNIT:]*=np.linspace(1,0,n-last*UNIT)[:,None]\n"
         "VOICE[last*UNIT:]*=np.linspace(1,0,n-last*UNIT)[:,None]\n"),
        ("if peak>.93:mix*=.93/peak\n", "if peak>.93:mix*=.93/peak\n"
         "VOICE*=(.93/peak if peak>.93 else 1)\n(ROOT/'out').mkdir(exist_ok=True)\n"
         "np.save(ROOT/'out'/'stem_voice.npy',VOICE); np.save(ROOT/'out'/'stem_rest.npy',mix-VOICE)\n"),
    ])
    run(w, "mix_scene2.py", "--v5")
    assert (w / "src/scene2-v5-cues.json").read_text() == (src / "src/scene2-v5-cues.json").read_text()
    err = check("Szene 2", load(w / "out/scene-2-v5.wav"), load(ROOT / "Prototype-V1-Szene-2-V5.mp4"), -28)
    np.save(OUT / "s2_stimme.npy", np.load(w / "out/stem_voice.npy"))
    np.save(OUT / "s2_rest.npy", np.load(w / "out/stem_rest.npy"))
    return err, json.loads((w / "src/scene2-v5-cues.json").read_text())


def szene3():
    w = WORK / "s3"
    unzip(ROOT / "Prototype-V1-Szene-3-Projekt.zip", "video-szene3/public/dialog.wav", w / "dialog.wav")
    dialog = load(w / "dialog.wav")  # verlustfreie Dialogspur der Szene
    err = check("Szene 3", dialog, load(ROOT / "Prototype-V1-Szene-3.mp4"), -28)
    np.save(OUT / "s3_stimme.npy", dialog.mean(1))
    return err, json.loads((ROOT / "video-szene3/src/cues.json").read_text())


def szene4():
    src = ROOT / "video-szene4"
    w = WORK / "s4"
    (w / "tools").mkdir(parents=True, exist_ok=True)
    (w / "src").mkdir(exist_ok=True)
    if not (w / "public").exists():
        (w / "public").symlink_to(src / "public")
    for f in ("shots-source.json", "lines-source.json"):
        shutil.copy(src / f, w)
    shutil.copy(src / "tools/mix_s4.py", w / "tools")
    patch(w / "tools/mix_s4.py", [
        ("mix[pre_end:] = 0.0\n", "mix[pre_end:] = 0.0\n"
         "_g=np.ones(len(mix),np.float32); _g[pre_end - tail_fade : pre_end]=np.linspace(1.0, 0.0, tail_fade, dtype=np.float32); _g[pre_end:]=0\n"
         "_pk=float(np.max(np.abs(mix))); _s=0.87/_pk if _pk>0.87 else 1.0\n"
         "np.save(out/'stem_voice.npy',dlg_bus*_g[:,None]*_s); np.save(out/'stem_amb.npy',amb_bus*_g[:,None]*_s)\n"
         "np.save(out/'stem_sfx.npy',sfx_bus*_g[:,None]*_s)\n"),
    ])
    run(w, "mix_s4.py")
    assert (w / "src/s4-cues.json").read_text() == (src / "src/s4-cues.json").read_text()
    err = check("Szene 4", load(w / "out/scene-4-mix.wav"), load(src / "out/Prototype-V1-Szene-4.mp4"), -28)
    for a, b in (("voice", "stimme"), ("amb", "atmo"), ("sfx", "sfx")):
        np.save(OUT / f"s4_{b}.npy", np.load(w / f"out/stem_{a}.npy"))
    return err, json.loads((w / "src/s4-cues.json").read_text())


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(ROOT / "Prototype-V1-Szene-3-Projekt.zip") as z:
        rows = {r["id"]: r for r in csv.DictReader(io.StringIO(z.read("zeilen.csv").decode("utf-8-sig")), delimiter=";")}
    e1, v1 = szene1()
    e2, c2 = szene2()
    e3, c3 = szene3()
    e4, c4 = szene4()
    actor = {"VICTOR": "Ben", "VANCE": "Duc", "ASSISTANT": "Lewis", "V-1": "Erijon"}
    zeilen = []
    for v in v1:
        lid, role = v["id"].split("_", 1)
        a = v["take_start_sample"] / SR
        if "first_word_sec" in v:
            a, b = v["first_word_sec"], v["last_word_sec"]
        else:
            x, y = v["source_slice_sec"]
            b = a + (y - x)
        zeilen.append(dict(szene="s1", id=lid, rolle=role, sprecher=actor[role], start=a, ende=b,
                           atem=lid.startswith("S1-X")))
    for k, l in c2["lines"].items():
        zeilen.append(dict(szene="s2", id=k, rolle=rows[k]["rolle"], sprecher=rows[k]["sprecher"],
                           start=l["start"] / 24, ende=(l["start"] + l["length"]) / 24, atem=False))
    for shot in c3:
        for cue in shot["cues"]:
            k = f"S3-{cue['n']:02}"
            a = (shot["start"] + cue["at"]) / 30
            zeilen.append(dict(szene="s3", id=k, rolle=rows[k]["rolle"], sprecher=rows[k]["sprecher"],
                               start=a, ende=a + len(cue["mouth"]) / 30, atem=False))
    for k, l in c4["lines"].items():
        zeilen.append(dict(szene="s4", id=k, rolle=l["role"], sprecher=actor[l["role"]],
                           start=l["start"] / 24, ende=(l["start"] + l["length"]) / 24, atem=False))
    for z in zeilen:
        z["start"], z["ende"] = round(z["start"], 4), round(z["ende"], 4)
    (OUT / "zeilen.json").write_text(json.dumps(zeilen, indent=1, ensure_ascii=False))
    (OUT / "stems.json").write_text(json.dumps({"abweichung_db": {"s1": e1, "s2": e2, "s3": e3, "s4": e4},
                                                "zeilen": len(zeilen)}, indent=1))
    print(len(zeilen), "Zeilen")


if __name__ == "__main__":
    main()
