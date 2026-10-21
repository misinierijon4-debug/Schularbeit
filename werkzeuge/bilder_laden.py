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
     Lädt die Bilder nach bilder/<motiv>.jpg und schreibt Titel, Urheber,
     Lizenz und Commons-Link nach bilder/bildnachweise.json.

Wikimedia blockiert Anfragen ohne eigenen User-Agent, deshalb setzt das Skript
einen aussagekräftigen User-Agent-Header.
"""

import html
import json
import re
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://commons.wikimedia.org/w/api.php"
USER_AGENT = "JomKippurReferat/1.0 (Schulreferat Geschichte; python-urllib)"
BILDER = Path(__file__).resolve().parent.parent / "bilder"

# Motiv -> Suchbegriffe (in dieser Reihenfolge abgefragt)
MOTIVE = {
    "sadat": ["Anwar Sadat portrait", "Anwar Sadat cropped"],
    "assad": ["Hafez al-Assad portrait", "Hafez al-Assad"],
    "meir": ["Golda Meir portrait", "Golda Meir 1973"],
    "dajan": ["Moshe Dayan portrait", "Moshe Dayan"],
    "suezkanal": ["Egyptian army crossing Suez Canal 1973", "Operation Badr 1973 crossing"],
    "golan_panzer": ["Israeli tanks Golan Heights 1973", "Yom Kippur War Golan Heights tanks"],
    "nickel_grass": ["Operation Nickel Grass C-5", "C-5 Galaxy Israel 1973 airlift"],
    "autofrei": ["Autofreier Sonntag 1973", "Bundesarchiv autofreier Sonntag"],
    "camp_david": ["Camp David Accords 1978 Begin Carter Sadat", "Camp David Begin Sadat 1978"],
}

FREI = re.compile(r"^(public domain|pd\b|pd-|cc0|cc[ -]by(-sa)?[ -]?\d)", re.I)
UNFREI = re.compile(r"\b(nc|nd)\b|fair use|non-free", re.I)


def api(**params):
    params.update(format="json", formatversion="2")
    url = API + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


def ohne_html(text):
    text = re.sub(r"<[^>]+>", "", text or "")
    return re.sub(r"\s+", " ", html.unescape(text)).strip()


def metadaten(info):
    meta = info.get("extmetadata", {})
    wert = lambda key: ohne_html(meta.get(key, {}).get("value", ""))
    return {
        "lizenz": wert("LicenseShortName"),
        "lizenz_url": wert("LicenseUrl"),
        "urheber": wert("Artist") or wert("Credit"),
        "beschreibung": wert("ImageDescription")[:200],
        "datum": wert("DateTimeOriginal"),
        "breite": info.get("width"),
        "hoehe": info.get("height"),
        "seite": info.get("descriptionurl"),
        "url": info.get("thumburl") or info.get("url"),
    }


def ist_frei(lizenz):
    return bool(FREI.search(lizenz)) and not UNFREI.search(lizenz)


def suchen():
    kandidaten = {}
    for motiv, begriffe in MOTIVE.items():
        treffer = []
        for begriff in begriffe:
            daten = api(action="query", generator="search", gsrsearch=begriff,
                        gsrnamespace=6, gsrlimit=15, prop="imageinfo",
                        iiprop="url|size|extmetadata", iiurlwidth=1600)
            for seite in daten.get("query", {}).get("pages", []):
                info = (seite.get("imageinfo") or [{}])[0]
                m = metadaten(info)
                if ist_frei(m["lizenz"]) and seite["title"] not in [t["titel"] for t in treffer]:
                    treffer.append({"titel": seite["title"], **m})
            time.sleep(0.5)
        kandidaten[motiv] = treffer
        print(f"{motiv}: {len(treffer)} frei lizenzierte Treffer")
        for t in treffer[:6]:
            print(f"   {t['titel']}  [{t['lizenz']}, {t['breite']}x{t['hoehe']}]")
    BILDER.mkdir(exist_ok=True)
    (BILDER / "kandidaten.json").write_text(json.dumps(kandidaten, ensure_ascii=False, indent=2))


def laden():
    kandidaten = json.loads((BILDER / "kandidaten.json").read_text())
    auswahl_datei = BILDER / "auswahl.json"
    auswahl = json.loads(auswahl_datei.read_text()) if auswahl_datei.exists() else {}
    nachweise = {}
    for motiv in MOTIVE:
        titel = auswahl.get(motiv) or (kandidaten.get(motiv) or [{}])[0].get("titel")
        if not titel:
            print(f"{motiv}: kein Kandidat – bitte anderes Motiv suchen")
            continue
        daten = api(action="query", titles=titel, prop="imageinfo",
                    iiprop="url|size|extmetadata", iiurlwidth=1600)
        info = (daten["query"]["pages"][0].get("imageinfo") or [{}])[0]
        m = metadaten(info)
        if not ist_frei(m["lizenz"]):
            print(f"{motiv}: {titel} ist nicht frei lizenziert ({m['lizenz']}) – übersprungen")
            continue
        req = urllib.request.Request(m["url"], headers={"User-Agent": USER_AGENT})
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                (BILDER / f"{motiv}.jpg").write_bytes(resp.read())
        except OSError as fehler:
            print(f"{motiv}: Download fehlgeschlagen ({fehler}) – anderes Bild wählen")
            continue
        pageid = daten["query"]["pages"][0].get("pageid")
        nachweise[motiv] = {"titel": titel.removeprefix("File:"), **m,
                            "kurzlink": f"https://commons.wikimedia.org/w/index.php?curid={pageid}"}
        print(f"{motiv}: {titel} geladen")
        time.sleep(0.5)
    (BILDER / "bildnachweise.json").write_text(json.dumps(nachweise, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    {"suchen": suchen, "laden": laden}[sys.argv[1] if len(sys.argv) > 1 else "suchen"]()
