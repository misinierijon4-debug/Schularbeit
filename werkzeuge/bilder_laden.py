#!/usr/bin/env python3
"""Sucht und lädt die Bilder für die Präsentation von Wikimedia Commons.

Ablauf:
  1. python3 werkzeuge/bilder_laden.py suchen
     Fragt für jedes Motiv die Commons-API ab und schreibt alle frei
     lizenzierten Treffer (PD, CC0, CC BY, CC BY-SA) nach bilder/kandidaten.json.
  2. Gewünschte Datei je Motiv in bilder/auswahl.json eintragen
     (z. B. {"sadat": "File:Anwar Sadat cropped.jpg"}). Fehlt ein Eintrag,
     wird der erste passende Kandidat genommen.
  3. python3 werkzeuge/bilder_laden.py laden
     Lädt die Originaldateien nach bilder/<motiv>.<endung> und schreibt Titel,
     Urheber, Lizenz und Commons-Link nach bilder/bildnachweise.json.

  Zum Prüfen vor der Auswahl:
     python3 werkzeuge/bilder_laden.py pruefen <ordner> "File:A.jpg" "File:B.jpg" ...

Wikimedia blockiert Anfragen ohne eigenen User-Agent, deshalb setzt das Skript
einen User-Agent mit Kontaktangabe. Bei Drosselung (HTTP 429) wartet es die
vom Server genannte Zeit ab.
"""

import html
import json
import re
import sys
import time
from pathlib import Path

import requests

API = "https://commons.wikimedia.org/w/api.php"
USER_AGENT = "JomKippurReferat/1.0 (educational use; contact: https://github.com/misinierijon4-debug/Schularbeit)"
BILDER = Path(__file__).resolve().parent.parent / "bilder"

session = requests.Session()
session.headers["User-Agent"] = USER_AGENT

# Motiv -> Suchbegriffe (in dieser Reihenfolge abgefragt)
MOTIVE = {
    "sadat": ["Anwar Sadat portrait", "Anwar Sadat cropped"],
    "assad": ["Hafez al-Assad portrait", "Hafez al-Assad"],
    "meir": ["Golda Meir portrait", "Golda Meir 1973"],
    "dajan": ["Moshe Dayan", "Dayan Bestanddeelnr"],
    "suezkanal": ["Egyptian army crossing Suez Canal 1973", "Operation Badr 1973 crossing"],
    "golan_panzer": ["Israeli tanks Golan Heights 1973", "Yom Kippur War Golan Heights tanks"],
    "nickel_grass": ["Operation Nickel Grass", "C-5 Galaxy Israel 1973 airlift"],
    "autofrei": ["Sonntagsfahrverbot 1973", "Bundesweites Sonntagsfahrverbot wegen der Ölkrise"],
    "camp_david": ["Camp David Accords 1978 Begin Carter Sadat", "Camp David Begin Sadat 1978"],
}

FREI = re.compile(r"^(public domain|pd\b|pd-|cc0|cc[ -]by(-sa)?[ -]?\d)", re.I)
UNFREI = re.compile(r"\b(nc|nd)\b|fair use|non-free", re.I)


def holen(url, params=None, versuche=8):
    """GET mit Wiederholung bei Drosselung (429) oder Serverfehlern."""
    for versuch in range(versuche):
        antwort = session.get(url, params=params, timeout=90)
        if antwort.status_code not in (429, 500, 502, 503, 504) or versuch == versuche - 1:
            antwort.raise_for_status()
            return antwort
        warten = int(antwort.headers.get("Retry-After") or 0) or 5 * 2 ** versuch
        print(f"   HTTP {antwort.status_code} – warte {warten} s", flush=True)
        time.sleep(warten + 1)


def api(**params):
    params.update(format="json", formatversion="2")
    return holen(API, params).json()


def ohne_html(text):
    text = re.sub(r"<[^>]+>", "", text or "")
    return re.sub(r"\s+", " ", html.unescape(text)).strip()


def metadaten(seite):
    info = (seite.get("imageinfo") or [{}])[0]
    meta = info.get("extmetadata", {})
    wert = lambda key: ohne_html(meta.get(key, {}).get("value", ""))
    return {
        "titel": seite["title"],
        "lizenz": wert("LicenseShortName"),
        "lizenz_url": wert("LicenseUrl"),
        "urheber": wert("Artist") or wert("Credit"),
        "beschreibung": wert("ImageDescription")[:300],
        "datum": wert("DateTimeOriginal"),
        "breite": info.get("width"),
        "hoehe": info.get("height"),
        "groesse": info.get("size"),
        "seite": info.get("descriptionurl"),
        "url": info.get("url"),
        "kurzlink": f"https://commons.wikimedia.org/w/index.php?curid={seite.get('pageid')}",
    }


def ist_frei(lizenz):
    return bool(FREI.search(lizenz)) and not UNFREI.search(lizenz)


def dateiinfos(titel):
    """Metadaten für bis zu 50 Dateien mit einer einzigen API-Abfrage."""
    daten = api(action="query", titles="|".join(titel), prop="imageinfo", iiprop="url|size|extmetadata")
    normal = {n["from"]: n["to"] for n in daten["query"].get("normalized", [])}
    seiten = {s["title"]: s for s in daten["query"]["pages"]}
    return {t: metadaten(seiten[normal.get(t, t)]) for t in titel}


def herunterladen(m, ziel_ohne_endung):
    ziel = ziel_ohne_endung.with_suffix(Path(m["url"]).suffix.lower())
    if not ziel.exists():
        ziel.write_bytes(holen(m["url"]).content)
        time.sleep(1)
    return ziel


def suchen():
    kandidaten = {}
    for motiv, begriffe in MOTIVE.items():
        treffer = []
        for begriff in begriffe:
            daten = api(action="query", generator="search", gsrsearch=begriff, gsrnamespace=6, gsrlimit=12,
                        prop="imageinfo", iiprop="url|size|extmetadata")
            for seite in daten.get("query", {}).get("pages", []):
                m = metadaten(seite)
                if ist_frei(m["lizenz"]) and m["titel"] not in [t["titel"] for t in treffer]:
                    treffer.append(m)
            time.sleep(2)
        kandidaten[motiv] = treffer
        print(f"{motiv}: {len(treffer)} frei lizenzierte Treffer")
        for t in treffer[:6]:
            print(f"   {t['titel']}  [{t['lizenz']}, {t['breite']}x{t['hoehe']}]")
    BILDER.mkdir(exist_ok=True)
    (BILDER / "kandidaten.json").write_text(json.dumps(kandidaten, ensure_ascii=False, indent=2))


def pruefen(ordner, titel):
    ordner = Path(ordner)
    ordner.mkdir(parents=True, exist_ok=True)
    infos = dateiinfos(titel)
    for i, t in enumerate(titel):
        m = infos[t]
        m["datei"] = str(herunterladen(m, ordner / f"k{i:02d}"))
        print(f"[{i}] {t}\n     {m['lizenz']} | {m['breite']}x{m['hoehe']} | {m['urheber'][:80]}\n"
              f"     Commons-Seite: {m['seite']}", flush=True)
    (ordner / "infos.json").write_text(json.dumps(infos, ensure_ascii=False, indent=2))


def laden():
    kandidaten_datei = BILDER / "kandidaten.json"
    kandidaten = json.loads(kandidaten_datei.read_text()) if kandidaten_datei.exists() else {}
    auswahl_datei = BILDER / "auswahl.json"
    auswahl = json.loads(auswahl_datei.read_text()) if auswahl_datei.exists() else {}
    wahl = {m: auswahl.get(m) or (kandidaten.get(m) or [{}])[0].get("titel") for m in MOTIVE}
    infos = dateiinfos([t for t in wahl.values() if t])
    nachweise = {}
    for motiv, titel in wahl.items():
        if not titel:
            print(f"{motiv}: kein Kandidat – bitte anderes Motiv suchen")
            continue
        m = infos[titel]
        if not ist_frei(m["lizenz"]):
            print(f"{motiv}: {titel} ist nicht frei lizenziert ({m['lizenz']}) – übersprungen")
            continue
        try:
            datei = herunterladen(m, BILDER / motiv)
        except requests.RequestException as fehler:
            print(f"{motiv}: Download fehlgeschlagen ({fehler}) – anderes Bild wählen")
            continue
        nachweise[motiv] = {**m, "titel": titel.removeprefix("File:"), "datei": datei.name}
        print(f"{motiv}: {titel} geladen ({m['lizenz']})", flush=True)
    (BILDER / "bildnachweise.json").write_text(json.dumps(nachweise, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    befehl = sys.argv[1] if len(sys.argv) > 1 else "suchen"
    if befehl == "pruefen":
        pruefen(sys.argv[2], sys.argv[3:])
    else:
        {"suchen": suchen, "laden": laden}[befehl]()
