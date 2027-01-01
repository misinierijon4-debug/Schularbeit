#!/usr/bin/env python3
"""Zeichnet die Karten und den Diagramm-Hintergrund für die Präsentation.

Kartengrundlage: Natural Earth (gemeinfrei), naturalearthdata.com
Daten als GeoJSON aus github.com/nvkelso/natural-earth-vector.

    python karten.py <ordner-mit-naturalearth-geojson>

Ergebnis (im Ordner build/):
    karte_de.png      8000 x 4500 px, Deutschland und Nachbarn, ETRS89-LAEA (EPSG:3035)
    karte_detail.png  6400 x 3600 px, Mitte/Westen Deutschlands (Halle bis Rhein-Main), LAEA
    karte_welt.png    6400 x 3600 px, Welt, Robinson
    diagramm_m4.png  Hintergrund für das Diagramm nach Grabow u. a. 1995 (Buch S. 63 M4)
    verlauf_oben.png dunkler Verlauf hinter den Titeln der Kartenfolien
    orte.json        Lage der Orte als Anteil der Bildbreite/-höhe (fx, fy)
"""

import json
import sys
from pathlib import Path

import geopandas as gpd
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image, ImageDraw
from pyproj import Transformer
from shapely.geometry import Point, box
from shapely.ops import nearest_points

NE = Path(sys.argv[1])
OUT = Path(__file__).resolve().parent

# Farben (passen zum Theme der Präsentation)
MEER = "#0E2A3B"
LAND = "#1B3A4E"
DE_LAND = "#2C5A78"
GRENZE = "#4E7896"
DE_GRENZE = "#A9CDE6"
LAENDER_GRENZE = "#4A7593"
FLUSS = "#3F78A0"
STRASSE = "#93ABBD"
STRASSE2 = "#5F7F96"

# Orte (Länge, Breite) – Quellen: Wikipedia (Halle, Eschborn, Flughafen Leipzig/Halle,
# Star Park 51°29'15" N, 12°4'42" E), Natural Earth (Leipzig, Frankfurt).
ORTE = {
    "halle": (11.97, 51.4828),
    "starpark": (12.0783, 51.4875),
    "flughafen_lej": (12.2364, 51.4240),
    "leipzig": (12.4100, 51.3354),
    "eschborn": (8.5690, 50.1438),
    "frankfurt": (8.6750, 50.1000),
    "flughafen_fra": (8.5706, 50.0336),
}

# Ansichten der Detailkarte: Ort an diese Bildschirmstelle (Anteil von Folienbreite/-höhe),
# sichtbar sind SICHT_KM Kilometer in der Breite. Die Detailkarte muss beide Ansichten abdecken.
ANSICHTEN = {
    "halle": {"ort": "halle", "sx": 2.6 / 13.333, "sy": 3.95 / 7.5},
    "eschborn": {"ort": "eschborn", "sx": 3.55 / 13.333, "sy": 4.0 / 7.5},
}
SICHT_KM = 175
URBAN = "#3A6C8C"


def verkleinern(pfad):
    """RGB mit 256 Farben speichern: Flächenkarten bleiben scharf, die Datei wird viel kleiner."""
    Image.MAX_IMAGE_PIXELS = None
    bild = Image.open(pfad).convert("RGB")
    bild.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(pfad, optimize=True)


def lies(name, bbox=None):
    return gpd.read_file(NE / f"{name}.geojson", bbox=bbox)


def karte_de():
    crs = "EPSG:3035"
    bbox_ll = (-6, 42, 26, 60)
    laender = lies("ne_10m_admin_0_countries", bbox_ll).to_crs(crs)
    de = laender[laender["ADM0_A3"] == "DEU"]
    gx0, gy0, gx1, gy1 = de.total_bounds
    hoehe = (gy1 - gy0) * 1.13
    breite = hoehe * 16 / 9
    cx, cy = (gx0 + gx1) / 2, (gy0 + gy1) / 2
    x0 = cx - 0.66 * breite  # Deutschland rechts der Mitte (Platz für Text links)
    x1 = x0 + breite
    y0, y1 = cy - hoehe / 2, cy + hoehe / 2
    rahmen = box(x0, y0, x1, y1)

    tr = Transformer.from_crs("EPSG:4326", crs, always_xy=True)
    ll = Transformer.from_crs(crs, "EPSG:4326", always_xy=True)
    lon0, lat0 = ll.transform(x0, y0)
    lon1, lat1 = ll.transform(x1, y1)
    bb = (min(lon0, lon1) - 3, min(lat0, lat1) - 2, max(lon0, lon1) + 3, max(lat0, lat1) + 2)

    seen = lies("ne_10m_lakes", bb).to_crs(crs)
    seen_eu = lies("ne_10m_lakes_europe", bb).to_crs(crs)
    fluesse = lies("ne_10m_rivers_lake_centerlines", bb).to_crs(crs)
    fluesse_eu = lies("ne_10m_rivers_europe", bb).to_crs(crs)
    strassen = lies("ne_10m_roads", bb).to_crs(crs)
    bl_linien = lies("ne_10m_admin_1_states_provinces_lines", bb)
    bl_linien = bl_linien[bl_linien["ADM0_A3"] == "DEU"].to_crs(crs)

    fig = plt.figure(figsize=(12.8, 7.2), dpi=625)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_facecolor(MEER)
    fig.patch.set_facecolor(MEER)
    pt = 72 / 1000  # Linien in Punkt; bei 625 dpi wirken sie wie zuvor bei 12800 px
    laender.plot(ax=ax, color=LAND, edgecolor=GRENZE, linewidth=7 * pt)
    de.plot(ax=ax, color=DE_LAND, edgecolor="none")
    for df in (seen, seen_eu):
        df.plot(ax=ax, color=MEER, edgecolor="none")
    for df in (fluesse, fluesse_eu):
        df.plot(ax=ax, color=FLUSS, linewidth=6 * pt)
    bl_linien.plot(ax=ax, color=LAENDER_GRENZE, linewidth=5 * pt, linestyle=(0, (6, 4)))
    # Straßen nur in Deutschland, damit die Nachbarländer ruhig bleiben
    strassen_de = gpd.clip(strassen, de)
    neben = strassen_de[strassen_de["type"].isin(["Secondary Highway"])]
    haupt = strassen_de[strassen_de["type"].isin(["Major Highway"])]
    neben.plot(ax=ax, color=STRASSE2, linewidth=3 * pt)
    haupt.plot(ax=ax, color=STRASSE, linewidth=6 * pt)
    de.boundary.plot(ax=ax, color=DE_GRENZE, linewidth=12 * pt)
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    ax.axis("off")
    fig.savefig(OUT / "karte_de.png", facecolor=MEER)
    plt.close(fig)
    verkleinern(OUT / "karte_de.png")

    # Schild „A14“: Punkt auf der Autobahn nördlich vom Star Park
    autobahn = strassen[strassen["type"] == "Major Highway"]
    sp = Point(*tr.transform(*ORTE["starpark"]))
    nahe = autobahn[autobahn.distance(sp) < 6000]
    a14 = nearest_points(nahe.union_all(), sp)[0]

    def anteil(x, y):
        return {"fx": round((x - x0) / breite, 5), "fy": round((y1 - y) / hoehe, 5)}

    orte = {k: anteil(*tr.transform(*v)) for k, v in ORTE.items()}
    orte["deutschland_mitte"] = anteil(cx, cy)
    orte["a14"] = anteil(a14.x, a14.y)
    orte["deutschland_fw"] = round((gx1 - gx0) / breite, 5)
    orte["_rahmen_km"] = {"breite": round(breite / 1000), "hoehe": round(hoehe / 1000)}
    return orte, (x0, y1, breite, hoehe)


def karte_detail(de_rahmen, welt_rahmen):
    """Detailkarte für die Fallbeispiele: deckt die Ansicht Halle und die Ansicht Rhein-Main ab."""
    crs = "EPSG:3035"
    tr = Transformer.from_crs("EPSG:4326", crs, always_xy=True)
    ll = Transformer.from_crs(crs, "EPSG:4326", always_xy=True)
    sb, sh = SICHT_KM * 1000, SICHT_KM * 1000 * 9 / 16
    boxen = []
    for a in ANSICHTEN.values():
        x, y = tr.transform(*ORTE[a["ort"]])
        links, oben = x - a["sx"] * sb, y + a["sy"] * sh
        boxen.append((links, oben - sh, links + sb, oben))
    rand = 20000
    x0 = min(b[0] for b in boxen) - rand
    y0 = min(b[1] for b in boxen) - rand
    x1 = max(b[2] for b in boxen) + rand
    y1 = max(b[3] for b in boxen) + rand
    cx, cy, w, h = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0
    if w / h > 16 / 9:
        h = w * 9 / 16
    else:
        w = h * 16 / 9
    x0, x1, y0, y1 = cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2

    lon0, lat0 = ll.transform(x0, y0)
    lon1, lat1 = ll.transform(x1, y1)
    bb = (min(lon0, lon1) - 1.5, min(lat0, lat1) - 1, max(lon0, lon1) + 1.5, max(lat0, lat1) + 1)
    laender = lies("ne_10m_admin_0_countries", bb).to_crs(crs)
    de = laender[laender["ADM0_A3"] == "DEU"]
    urban = lies("ne_10m_urban_areas", bb).to_crs(crs)
    seen = [lies(n, bb).to_crs(crs) for n in ("ne_10m_lakes", "ne_10m_lakes_europe")]
    fluesse = [lies(n, bb).to_crs(crs) for n in ("ne_10m_rivers_lake_centerlines", "ne_10m_rivers_europe")]
    strassen = gpd.clip(lies("ne_10m_roads", bb).to_crs(crs), de)
    bl = lies("ne_10m_admin_1_states_provinces_lines", bb)
    bl = bl[bl["ADM0_A3"] == "DEU"].to_crs(crs)

    fig = plt.figure(figsize=(6.4, 3.6), dpi=1000)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_facecolor(MEER)
    fig.patch.set_facecolor(MEER)
    pt = 72 / 1000
    laender.plot(ax=ax, color=LAND, edgecolor=GRENZE, linewidth=4 * pt)
    de.plot(ax=ax, color=DE_LAND, edgecolor="none")
    urban.plot(ax=ax, color=URBAN, edgecolor="none")
    for df in seen:
        df.plot(ax=ax, color=MEER, edgecolor="none")
    for df in fluesse:
        df.plot(ax=ax, color=FLUSS, linewidth=5 * pt)
    bl.plot(ax=ax, color=LAENDER_GRENZE, linewidth=4 * pt, linestyle=(0, (5, 3)))
    strassen[strassen["type"] == "Secondary Highway"].plot(ax=ax, color=STRASSE2, linewidth=3.5 * pt)
    strassen[strassen["type"] == "Major Highway"].plot(ax=ax, color=STRASSE, linewidth=6 * pt)
    de.boundary.plot(ax=ax, color=DE_GRENZE, linewidth=8 * pt)
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    ax.axis("off")
    fig.savefig(OUT / "karte_detail.png", facecolor=MEER)
    plt.close(fig)
    verkleinern(OUT / "karte_detail.png")

    def anteil(x, y):
        return {"fx": round((x - x0) / w, 5), "fy": round((y1 - y) / h, 5)}

    orte = {k: anteil(*tr.transform(*v)) for k, v in ORTE.items()}
    orte["sicht_k"] = round(w / sb, 4)
    # Lage der Detailkarte in der Deutschlandkarte (für den Rück-Zoom auf Folie 13)
    dx0, dy1, dbreite, dhoehe = de_rahmen
    orte["in_de"] = {"fx": round((x0 - dx0) / dbreite, 5), "fy": round((dy1 - y1) / dhoehe, 5),
                     "fw": round(w / dbreite, 5), "fh": round(h / dhoehe, 5)}
    # Lage in der Weltkarte (für den Zoom auf Folie 11)
    rob = Transformer.from_crs("EPSG:4326", "ESRI:54030", always_xy=True)
    wx0, wy1, wbreite, whoehe = welt_rahmen
    ecken = [rob.transform(*ll.transform(a, b)) for a, b in ((x0, y0), (x0, y1), (x1, y0), (x1, y1))]
    ex0, ex1 = min(e[0] for e in ecken), max(e[0] for e in ecken)
    ey0, ey1 = min(e[1] for e in ecken), max(e[1] for e in ecken)
    orte["in_welt"] = {"fx": round((ex0 - wx0) / wbreite, 5), "fy": round((wy1 - ey1) / whoehe, 5),
                       "fw": round((ex1 - ex0) / wbreite, 5), "fh": round((ey1 - ey0) / whoehe, 5)}
    hx, hy = rob.transform(*ORTE["halle"])
    orte["halle_in_welt"] = {"fx": round((hx - wx0) / wbreite, 5), "fy": round((wy1 - hy) / whoehe, 5)}
    orte["_rahmen_km"] = {"breite": round(w / 1000), "hoehe": round(h / 1000)}
    return orte


def karte_welt():
    crs = "ESRI:54030"  # Robinson
    welt = lies("ne_50m_admin_0_countries").to_crs(crs)
    welt = welt[welt["ADM0_A3"] != "ATA"]
    x0, x1 = -17005833, 17005833
    breite = x1 - x0
    hoehe = breite * 9 / 16
    ymin, ymax = -6600000, 8625155  # Antarktis abgeschnitten
    cy = (ymin + ymax) / 2 + 900000
    y0, y1 = cy - hoehe / 2, cy + hoehe / 2
    fig = plt.figure(figsize=(6.4, 3.6), dpi=1000)
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_facecolor(MEER)
    fig.patch.set_facecolor(MEER)
    pt = 72 / 1000
    welt.plot(ax=ax, color=LAND, edgecolor=GRENZE, linewidth=3 * pt)
    # Länder aus dem Diagramm (USA liegt auf der Folie unter dem Diagramm)
    markiert = {"CHN": "#2F6E9B", "TUR": "#2F6E9B", "BGD": "#2F6E9B", "ETH": "#2F6E9B",
                "HUN": "#2F6E9B"}
    for a3, farbe in markiert.items():
        welt[welt["ADM0_A3"] == a3].plot(ax=ax, color=farbe, edgecolor=GRENZE, linewidth=3 * pt)
    de = welt[welt["ADM0_A3"] == "DEU"]
    de.plot(ax=ax, color=DE_LAND, edgecolor=DE_GRENZE, linewidth=5 * pt)
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    ax.axis("off")
    fig.savefig(OUT / "karte_welt.png", facecolor=MEER)
    plt.close(fig)
    verkleinern(OUT / "karte_welt.png")

    gx0, gy0, gx1, gy1 = de.total_bounds
    return {
        "deutschland": {
            "fx": round(((gx0 + gx1) / 2 - x0) / breite, 5),
            "fy": round((y1 - (gy0 + gy1) / 2) / hoehe, 5),
            "fw": round((gx1 - gx0) / breite, 5),
        }
    }, (x0, y1, breite, hoehe)


def diagramm_m4():
    """Verlauf gelb (weich) → blau (hart) mit Trennkurve und Achsen, nach Buch S. 63 M4."""
    w, h = 2810, 1000  # Seitenverhältnis wie die Diagrammfläche auf der Folie
    links, rechts = (251, 227, 191), (199, 222, 240)
    bild = Image.new("RGB", (w, h))
    px = bild.load()
    for x in range(w):
        t = x / (w - 1)
        farbe = tuple(round(links[i] + (rechts[i] - links[i]) * t) for i in range(3))
        for y in range(h):
            px[x, y] = farbe
    d = ImageDraw.Draw(bild)

    def p(fx, fy):  # Diagramm-Koordinaten (0–1, y nach oben) → Pixel
        return (fx * w, (1 - fy) * h)

    # kubische Bézierkurve wie in M4: flach oben links, steil nach unten rechts
    p0, p1, p2, p3 = (0.03, 0.83), (0.45, 0.76), (0.75, 0.45), (0.87, 0.05)
    punkte = []
    for i in range(201):
        t = i / 200
        x = (1 - t) ** 3 * p0[0] + 3 * (1 - t) ** 2 * t * p1[0] + 3 * (1 - t) * t**2 * p2[0] + t**3 * p3[0]
        y = (1 - t) ** 3 * p0[1] + 3 * (1 - t) ** 2 * t * p1[1] + 3 * (1 - t) * t**2 * p2[1] + t**3 * p3[1]
        punkte.append(p(x, y))
    d.line(punkte, fill=(27, 39, 51), width=7, joint="curve")
    # Achsen
    achse = (27, 39, 51)
    d.line([(6, h - 6), (w - 30, h - 6)], fill=achse, width=8)
    d.polygon([(w - 2, h - 6), (w - 40, h - 26), (w - 40, h + 14)], fill=achse)
    d.line([(6, h - 6), (6, 30)], fill=achse, width=8)
    d.polygon([(6, 2), (-14, 40), (26, 40)], fill=achse)
    bild.save(OUT / "diagramm_m4.png")
    return {"kurve": [p0, p1, p2, p3]}


def verlauf_oben():
    """Senkrechter Verlauf: oben fast deckend dunkel, unten durchsichtig."""
    w, h = 16, 512
    bild = Image.new("RGBA", (w, h))
    px = bild.load()
    r, g, b = (14, 42, 59)
    for y in range(h):
        t = y / (h - 1)
        a = round(225 * (1 - t) ** 1.6)
        for x in range(w):
            px[x, y] = (r, g, b, a)
    bild.save(OUT / "verlauf_oben.png")


if __name__ == "__main__":
    verlauf_oben()
    de, de_rahmen = karte_de()
    welt, welt_rahmen = karte_welt()
    orte = {"de": de, "welt": welt, "detail": karte_detail(de_rahmen, welt_rahmen), "m4": diagramm_m4()}
    (OUT / "orte.json").write_text(json.dumps(orte, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(orte, indent=2, ensure_ascii=False))
