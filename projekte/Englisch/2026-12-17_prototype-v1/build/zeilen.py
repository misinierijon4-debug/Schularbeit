"""Liest die Sprechzeilen aus drehbuch.md und erzeugt daraus:

- zeilen.csv: alle Zeilen mit ID, Szene, Shot, Rolle, Sprecher, Wortzahl und Text
  (für die Aufnahme und später für den Remotion-Code: Audiodatei = <ID>_<ROLLE>.<endung>)
- die Rollenblätter in aufnahmeplan.md (zwischen den Markern ZEILEN-START und ZEILEN-ENDE)
- eine Zeitschätzung pro Szene (Ausgabe im Terminal und im Aufnahmeplan)

Aufruf aus dem Projektordner:  python3 build/zeilen.py
"""

import csv
import re
from pathlib import Path

ORDNER = Path(__file__).resolve().parent.parent
DREHBUCH = ORDNER / "drehbuch.md"
AUFNAHMEPLAN = ORDNER / "aufnahmeplan.md"
CSV_DATEI = ORDNER / "zeilen.csv"

SPRECHER = {
    "VICTOR": "Ben",
    "V-1": "Erijon",
    "VANCE": "Duc",
    "BYSTANDER 1": "Duc",
    "ASSISTANT": "Lewis",
    "FELIX": "Lewis",
    "BYSTANDER 2": "Daniel",
    "DE LACEY": "Daniel",
}
REIHENFOLGE = ["Erijon", "Ben", "Duc", "Daniel", "Lewis"]
WOERTER_PRO_MINUTE = 150  # Faustregel aus vorlagen/drehbuch.md
PAUSE_BEAT = 1.0  # Sekunden für jedes (beat)

KOPF = re.compile(r"^\*\*(S(\d)-(?:\d\d|X\d)) · ([A-Z0-9 \-]+)\*\*(?: \*\((.+)\)\*)?\s*$")
SHOT = re.compile(r"^#### (\d\.\d\d) · (.*)$")
DAUER = re.compile(r"≈ (\d+(?:\.\d+)?) s")


def ohne_anweisungen(text: str) -> str:
    return re.sub(r"\*?\([^)]*\)\*?", " ", text)


def woerter(text: str) -> int:
    return len([w for w in ohne_anweisungen(text).split() if re.search(r"[A-Za-z0-9]", w)])


def lesen():
    zeilen, shot_dauer = [], {}
    shot = ""
    alle = DREHBUCH.read_text(encoding="utf-8").split("\n")
    for i, zeile in enumerate(alle):
        m = SHOT.match(zeile)
        if m:
            shot = m.group(1)
            d = DAUER.search(m.group(2))
            if d:
                shot_dauer[shot] = float(d.group(1))
            continue
        m = KOPF.match(zeile)
        if not m:
            continue
        text = alle[i + 1]
        if not text.startswith("> "):
            raise SystemExit(f"Nach {m.group(1)} fehlt die Textzeile mit '> '")
        text = text[2:].strip()
        rolle = m.group(3).strip()
        zeilen.append({
            "id": m.group(1),
            "szene": int(m.group(2)),
            "shot": shot,
            "rolle": rolle,
            "sprecher": SPRECHER[rolle],
            "anweisung": m.group(4) or "",
            "woerter": 0 if "X" in m.group(1) else woerter(text),
            "beats": text.count("(beat)"),
            "text": text,
            "datei": f"{m.group(1)}_{rolle.replace(' ', '')}",
        })
    ids = [z["id"] for z in zeilen]
    doppelt = {x for x in ids if ids.count(x) > 1}
    if doppelt:
        raise SystemExit(f"Doppelte IDs: {sorted(doppelt)}")
    return zeilen, shot_dauer


def zeitschaetzung(zeilen, shot_dauer):
    ergebnis = {}
    for szene in sorted({z["szene"] for z in zeilen}):
        sz = [z for z in zeilen if z["szene"] == szene]
        w = sum(z["woerter"] for z in sz)
        sprechen = w / WOERTER_PRO_MINUTE * 60 + PAUSE_BEAT * sum(z["beats"] for z in sz)
        stumm = sum(d for s, d in shot_dauer.items() if s.startswith(f"{szene}."))
        ergebnis[szene] = (w, sprechen, stumm)
    return ergebnis


def mmss(sekunden: float) -> str:
    s = round(sekunden)
    return f"{s // 60}:{s % 60:02d}"


def stichwort(zeilen, i):
    z = zeilen[i]
    for j in range(i - 1, -1, -1):
        v = zeilen[j]
        if v["szene"] != z["szene"]:
            break
        if "X" in v["id"]:
            continue
        worte = ohne_anweisungen(v["text"]).replace('"', "").split()
        ende = " ".join(worte[-6:])
        return f"{v['rolle']}: „…{ende}“"
    return "Szenenanfang"


def zelle(text: str) -> str:
    return text.replace("|", "\\|")


def rollenblaetter(zeilen, schaetzung):
    teile = []
    gesamt_w = sum(z["woerter"] for z in zeilen)
    teile.append("### Überblick\n")
    teile.append("| Person | Rollen | Zeilen | Wörter | Geräusche |")
    teile.append("|---|---|---|---|---|")
    for person in REIHENFOLGE:
        eigene = [z for z in zeilen if z["sprecher"] == person]
        rollen = list(dict.fromkeys(z["rolle"] for z in eigene))
        sprech = [z for z in eigene if "X" not in z["id"]]
        teile.append(
            f"| {person} | {', '.join(rollen)} | {len(sprech)} | "
            f"{sum(z['woerter'] for z in sprech)} | {len(eigene) - len(sprech)} |"
        )
    teile.append(f"| **Alle** | | {len([z for z in zeilen if 'X' not in z['id']])} | {gesamt_w} | |")
    teile.append("")
    teile.append("### Zeitschätzung\n")
    teile.append(
        f"Gerechnet mit {WOERTER_PRO_MINUTE} Wörtern pro Minute, je 1 Sekunde pro *(beat)* und den "
        "Sekundenangaben der Shots ohne Dialog. Die echte Länge ergibt sich erst aus euren Aufnahmen.\n"
    )
    teile.append("| Szene | Wörter | Sprechen | Shots ohne Dialog | Summe |")
    teile.append("|---|---|---|---|---|")
    summe = 0.0
    for szene, (w, sprechen, stumm) in schaetzung.items():
        summe += sprechen + stumm
        teile.append(f"| {szene} | {w} | {mmss(sprechen)} | {mmss(stumm)} | {mmss(sprechen + stumm)} |")
    teile.append(f"| **Film** | {gesamt_w} | | | **{mmss(summe)}** (plus ca. 0:20 Abspann) |")
    teile.append("")
    for person in REIHENFOLGE:
        eigene = [(i, z) for i, z in enumerate(zeilen) if z["sprecher"] == person]
        rollen = list(dict.fromkeys(z["rolle"] for _, z in eigene))
        teile.append(f"### {person} ({' / '.join(rollen)})\n")
        teile.append("| Datei | Stichwort davor | Dein Text |")
        teile.append("|---|---|---|")
        for i, z in eigene:
            text = z["text"]
            if z["anweisung"]:
                text = f"*({z['anweisung']})* {text}"
            teile.append(f"| `{z['datei']}` | {zelle(stichwort(zeilen, i))} | {zelle(text)} |")
        teile.append("")
    return "\n".join(teile)


def main():
    zeilen, shot_dauer = lesen()
    schaetzung = zeitschaetzung(zeilen, shot_dauer)

    with CSV_DATEI.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["id", "szene", "shot", "rolle", "sprecher", "datei", "woerter", "anweisung", "text"])
        for z in zeilen:
            w.writerow([z["id"], z["szene"], z["shot"], z["rolle"], z["sprecher"], z["datei"],
                        z["woerter"], z["anweisung"], z["text"].replace("*", "")])

    plan = AUFNAHMEPLAN.read_text(encoding="utf-8")
    start, ende = "<!-- ZEILEN-START -->", "<!-- ZEILEN-ENDE -->"
    if start not in plan or ende not in plan:
        raise SystemExit("Marker in aufnahmeplan.md fehlen")
    vorne, rest = plan.split(start, 1)
    _, hinten = rest.split(ende, 1)
    neu = f"{vorne}{start}\n<!-- automatisch erzeugt von build/zeilen.py, nicht von Hand ändern -->\n\n"
    neu += rollenblaetter(zeilen, schaetzung) + f"\n{ende}{hinten}"
    AUFNAHMEPLAN.write_text(neu, encoding="utf-8")

    print(f"{len(zeilen)} Einträge ({len([z for z in zeilen if 'X' not in z['id']])} Sprechzeilen)")
    for person in REIHENFOLGE:
        sprech = [z for z in zeilen if z["sprecher"] == person and "X" not in z["id"]]
        print(f"  {person:7} {len(sprech):3} Zeilen {sum(z['woerter'] for z in sprech):4} Wörter")
    for szene, (w, sprechen, stumm) in schaetzung.items():
        print(f"  Szene {szene}: {w} Wörter, Sprechen {mmss(sprechen)}, ohne Dialog {mmss(stumm)}, "
              f"zusammen {mmss(sprechen + stumm)}")


if __name__ == "__main__":
    main()
