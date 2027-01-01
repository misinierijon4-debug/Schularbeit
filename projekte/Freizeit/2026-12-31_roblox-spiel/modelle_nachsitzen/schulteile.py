"""Baut die 15 großen 3D-Bauteile für „Roans Nachsitzen“ (Hingucker und Möbel).

Start: python modelle_nachsitzen/schulteile.py modelle_nachsitzen/Schulteile.glb [Teil ...]
Alle Formen und Texturen sind vollständig prozedural berechnet (keine fremden Fotos oder Modelle, CC0 / eigenständig).
"""
import sys

import bpy  # noqa: F401  muss vor mathutils geladen werden
from werkzeug3d import *  # noqa: F403



# ---------- Die 15 3D-Skulpturen ----------
def schulbaum():
    """Knorriger toter Hofbaum mit Wurzeln und krummen Ästen (Innenhof-Hingucker)."""
    teile = []
    # Hauptstamm mit leichtem Schwung
    teile.append(
        rohr([(0, 0, 0), (0.18, -0.1, 3.2), (-0.25, 0.15, 6.8), (-0.1, -0.12, 10.2), (0.35, 0.2, 13.5)], [1.65, 1.25, 0.95, 0.68, 0.32], 14)
    )
    # 5 kräftige Wurzelanläufe
    for i in range(5):
        a = i * 2 * PI / 5 + 0.3
        ca, sa = math.cos(a), math.sin(a)
        teile.append(rohr([(ca * 0.6, sa * 0.6, 1.6), (ca * 1.9, sa * 1.9, 0.55), (ca * 3.1, sa * 3.1, 0.05)], [0.65, 0.42, 0.16], 8))
    # 7 knorrige Äste + Seitenäste (an denen später Schulranzen hängen)
    rnd = random.Random(19)
    for i in range(7):
        a = i * 2 * PI / 7 + rnd.uniform(-0.2, 0.2)
        h0 = 6.2 + (i % 4) * 1.65
        l1 = rnd.uniform(3.2, 5.4)
        ca, sa = math.cos(a), math.sin(a)
        p1 = (ca * 0.4, sa * 0.4, h0)
        p2 = (ca * l1 * 0.55, sa * l1 * 0.55, h0 + rnd.uniform(1.4, 2.6))
        p3 = (ca * l1, sa * l1, h0 + rnd.uniform(2.5, 4.4))
        p4 = (ca * (l1 + 1.4), sa * (l1 + 1.4), p3[2] + rnd.uniform(0.3, 1.4))
        teile.append(rohr([p1, p2, p3, p4], [0.55, 0.38, 0.22, 0.08], 9))
        # Kleiner Zweig
        a2 = a + rnd.choice((-0.55, 0.55))
        teile.append(
            rohr(
                [p2, (p2[0] + math.cos(a2) * 1.6, p2[1] + math.sin(a2) * 1.6, p2[2] + 1.2), (p2[0] + math.cos(a2) * 2.7, p2[1] + math.sin(a2) * 2.7, p2[2] + 2.0)],
                [0.26, 0.15, 0.06],
                7,
            )
        )
    o = verschmelzen("Schulbaum", teile, 0.14, 11500, 2, 0)
    rau(o, 1.6, 0.07)
    return o


def schulranzen():
    """Alter Leder-Schulranzen mit geschwungener Klappe, Riemen, Messingschnallen und Henkel."""
    teile = [
        quader(1.45, 0.68, 1.38, T((0, 0, 0.72)), 0.12, 0),  # Hauptkörper
        quader(1.5, 0.2, 0.74, T((0, -0.34, 1.08)) @ R(0.14, 4, "X"), 0.07, 0),  # Überwurfklappe
        quader(1.5, 0.74, 0.22, T((0, -0.02, 1.38)), 0.08, 0),  # Deckel oben
        quader(1.18, 0.22, 0.58, T((0, -0.4, 0.52)), 0.06, 0),  # Vordertasche
    ]
    # Tragegriff oben
    teile.append(rohr([(-0.26, 0, 1.46), (-0.18, 0, 1.72), (0.18, 0, 1.72), (0.26, 0, 1.46)], [0.055, 0.06, 0.06, 0.055], 8, 0))
    # Zwei Riemen vorn + Messingschnallen + zwei Schultergurte hinten
    for s in (-1, 1):
        teile.append(quader(0.16, 0.08, 1.15, T((s * 0.42, -0.46, 0.85)), 0.02, 1))
        teile.append(quader(0.22, 0.1, 0.22, T((s * 0.42, -0.5, 0.62)), 0.02, 2))
        teile.append(
            rohr([(s * 0.38, 0.34, 1.32), (s * 0.45, 0.54, 0.88), (s * 0.42, 0.46, 0.32), (s * 0.38, 0.34, 0.16)], [0.06, 0.06, 0.06, 0.06], 6, 1)
        )
    return verbinde("Schulranzen", teile)


def schultisch(name="Schultisch"):
    """Klassischer Doppelschultisch: Stahlrohrgestell, abgeschrägte Holzplatte, Ablagefach, Stiftrille."""
    teile = [
        quader(5.1, 2.25, 0.16, T((0, 0, 2.74)), 0.04, 0),  # Tischplatte
        quader(4.55, 1.75, 0.07, T((0, 0.08, 2.18)), 0.02, 1),  # Buchfach-Boden
        quader(4.55, 0.07, 0.48, T((0, 0.92, 2.42)), 0.02, 1),  # Rückwand des Fachs
        quader(4.55, 0.07, 0.12, T((0, -0.78, 2.24)), 0.02, 1),  # Vorderkante Fach
    ]
    # Seitliche Stahlgestelle als gebogene Kufen
    for sx in (-2.28, 2.28):
        teile.append(
            rohr(
                [(sx, -0.95, 0.08), (sx, 0.95, 0.08), (sx, 0.92, 2.66), (sx, -0.92, 2.66), (sx, -0.95, 0.08)],
                [0.085, 0.085, 0.085, 0.085, 0.085],
                10,
                1,
            )
        )
        # Taschenhaken an der Seite
        teile.append(rohr([(sx, 0, 2.2), (sx + math.copysign(0.22, sx), 0, 2.15), (sx + math.copysign(0.24, sx), 0, 2.3)], [0.04, 0.04, 0.035], 6, 1))
    # Querstange unten
    teile.append(zylinder(0.07, 4.56, T((0, 0.85, 0.85)) @ R(PI / 2, 4, "Y"), 10, 0, None, 1))
    # Kleines offenes Heft + Bleistift auf der Platte
    teile.append(quader(1.3, 0.95, 0.05, T((-1.15, -0.1, 2.85)) @ R(0.12, 4, "Z"), 0.01, 2))
    teile.append(zylinder(0.035, 0.72, T((-0.3, -0.2, 2.86)) @ R(PI / 2, 4, "X") @ R(0.45, 4, "Z"), 8, 0, None, 0))
    o = verbinde(name, teile)
    projiziere(o, (0, 0, 2.8), (5.1, 2.55), "oben")
    return o


def schulstuhl(name="Schulstuhl"):
    """Schulstuhl mit gewölbter Schichtholz-Sitzfläche, gebogener Lehne und Stahlrohrbeinen."""
    teile = []
    # Geformte Sitzfläche (vorn leicht abgerundet)
    teile.append(quader(1.88, 1.72, 0.14, T((0, 0, 1.84)), 0.05, 0))
    # Gebogene Rückenlehne aus 5 leicht gewölbten Segmenten
    for i in range(-2, 3):
        a = i * 0.12
        teile.append(quader(0.42, 0.11, 1.05, T((i * 0.36, 0.82 - abs(i) * 0.05, 3.05)) @ R(-a, 4, "Z"), 0.03, 0))
    # Gebogenes Stahlrohrgestell
    for sx in (-0.82, 0.82):
        teile.append(
            rohr(
                [(sx, -0.78, 0.06), (sx, -0.76, 1.75), (sx, 0.78, 1.75), (sx, 0.82, 0.06)],
                [0.075, 0.075, 0.075, 0.075],
                10,
                1,
            )
        )
        teile.append(rohr([(sx, 0.78, 1.75), (sx, 0.84, 3.28)], [0.07, 0.065], 10, 1))
    teile.append(zylinder(0.055, 1.64, T((0, 0, 0.78)) @ R(PI / 2, 4, "Y"), 8, 0, None, 1))
    o = verbinde(name, teile)
    projiziere(o, (0, 0, 1.9), (3.0, 1.9), "oben")
    return o


def kreidefigur():
    """Sitzende Kreidefigur eines vergessenen Schülers (Klassenzimmer 1b & Musikraum)."""
    # Sitzend: Gesäß bei Z=1.9, schaut nach -Y (Roblox +Z)
    k = [
        kapsel(0, 0.1, 2.55, 0.52, 0.36, 0.72),  # Oberkörper leicht nach vorn gebeugt
        kapsel(0, 0.16, 2.02, 0.54, 0.44, 0.34),  # Hüfte
        kapsel(0, -0.02, 3.32, 0.18, 0.18, 0.24),  # Hals
        kapsel(0, -0.08, 3.88, 0.48, 0.52, 0.56),  # Kopf (etwas zu groß, unheimlich)
    ]
    for s in (-1, 1):
        # Oberschenkel nach vorn (-Y) und Unterschenkel hinunter zum Boden
        k.append(rohr([(s * 0.28, 0.05, 1.98), (s * 0.3, -0.82, 1.92), (s * 0.3, -0.88, 0.22)], [0.22, 0.19, 0.14], 10))
        k.append(kapsel(s * 0.3, -1.04, 0.14, 0.16, 0.28, 0.12))
        # Arme ruhen brav auf den Oberschenkeln / dem Tisch
        k.append(rohr([(s * 0.52, 0.08, 3.05), (s * 0.6, -0.22, 2.48), (s * 0.42, -0.88, 2.38)], [0.16, 0.14, 0.12], 10))
    o = verschmelzen("Kreidefigur", k, 0.055, 9500, 3, 0)
    rau(o, 3.8, 0.03)
    return o


def schulskelett():
    """Anatomisches Lehrskelett auf Rollständer mit schiefer Krawatte (Naturwissenschaften-Hingucker)."""
    kn = []
    # Wirbelsäule + Schädel + Kiefer
    kn.append(rohr([(0, 0.08, 2.9), (0, 0.14, 3.7), (0, 0.08, 4.55), (0, 0.02, 5.05)], [0.11, 0.1, 0.09, 0.08], 10, 0))
    kn.append(kapsel(0, -0.02, 5.55, 0.46, 0.52, 0.54, 14, 0))  # Schädel
    kn.append(quader(0.46, 0.34, 0.32, T((0, -0.28, 5.14)), 0.08, 0))  # Kiefer
    # Brustkorb: 6 geschwungene Rippenpaare + Brustbein
    kn.append(quader(0.18, 0.12, 1.15, T((0, -0.34, 4.18)), 0.04, 0))
    for i in range(6):
        z = 4.62 - i * 0.21
        br = 0.56 - abs(i - 2.2) * 0.06
        for s in (-1, 1):
            kn.append(
                rohr(
                    [(s * 0.08, 0.12, z), (s * br, -0.05, z - 0.03), (s * (br * 0.72), -0.34, z - 0.08), (s * 0.08, -0.34, z - 0.08)],
                    [0.055, 0.055, 0.05, 0.045],
                    7,
                    0,
                )
            )
    # Becken & Schultern
    kn.append(kapsel(0, 0.05, 2.95, 0.58, 0.3, 0.34, 12, 0))
    kn.append(rohr([(-0.68, 0.04, 4.78), (0, -0.1, 4.82), (0.68, 0.04, 4.78)], [0.075, 0.075, 0.075], 8, 0))
    # Beine + Arme
    for s in (-1, 1):
        kn.append(rohr([(s * 0.38, 0.02, 2.85), (s * 0.32, -0.06, 1.72), (s * 0.3, 0.02, 0.55)], [0.11, 0.09, 0.08], 9, 0))
        kn.append(kapsel(s * 0.32, -0.06, 1.72, 0.13, 0.13, 0.13, 8, 0))
        kn.append(quader(0.24, 0.54, 0.14, T((s * 0.3, -0.16, 0.45)), 0.04, 0))
        kn.append(rohr([(s * 0.72, 0.04, 4.72), (s * 0.82, -0.06, 3.65), (s * 0.76, -0.22, 2.68)], [0.09, 0.075, 0.065], 8, 0))
    skelett = verschmelzen("SkelettKnochen", kn, 0.045, 11000, 1, 0)
    # Ständer aus Metall (Mat 1) + schiefe rote Krawatte (Mat 2)
    extra = [
        zylinder(0.06, 4.8, T((0, 0.36, 2.5)), 12, 0, None, 1),
        quader(0.1, 0.42, 0.1, T((0, 0.2, 4.88)), 0.02, 1),
    ]
    for i in range(4):
        a = i * PI / 2 + PI / 4
        extra.append(rohr([(0, 0.36, 0.28), (math.cos(a) * 0.95, 0.36 + math.sin(a) * 0.95, 0.12)], [0.06, 0.05], 8, 1))
        extra.append(zylinder(0.09, 0.08, T((math.cos(a) * 0.95, 0.36 + math.sin(a) * 0.95, 0.06)) @ R(PI / 2, 4, "X"), 10, 0, None, 1))
    # Schiefe Krawatte um den Hals!
    extra.append(ring(0.22, 0.055, T((0, 0.0, 4.92)) @ R(0.25, 4, "X"), 18, 6, 2))
    extra.append(quader(0.24, 0.1, 0.22, T((0, -0.25, 4.84)), 0.03, 2))
    extra.append(quader(0.32, 0.07, 1.35, T((0.08, -0.44, 4.12)) @ R(0.12, 4, "Y") @ R(-0.08, 4, "X"), 0.02, 2))
    return verbinde("Schulskelett", [skelett] + extra)


def laborglas():
    """Gruppe aus Kolben, Erlenmeyerkolben, Stativ und gewundenen Glasrohren."""
    teile = [
        quader(2.2, 1.3, 0.12, T((0, 0, 0.06)), 0.03, 1),  # Stativplatte
        zylinder(0.06, 2.5, T((-0.72, 0.25, 1.3)), 12, 0, None, 1),  # Stativstange
        quader(0.85, 0.14, 0.14, T((-0.34, 0.25, 1.75)), 0.02, 1),  # Klemme
        # Rundkolben
        kugel(0.48, T((0.1, 0.15, 0.72)), 18, 0),
        zylinder(0.14, 0.85, T((0.1, 0.15, 1.48)), 16, 0.02, None, 0),
        ring(0.16, 0.03, T((0.1, 0.15, 1.9)), 16, 6, 0),
        # Erlenmeyerkolben
        zylinder(0.46, 0.82, T((0.72, -0.18, 0.52)), 18, 0.03, 0.14, 0),
        zylinder(0.14, 0.45, T((0.72, -0.18, 1.12)), 14, 0.02, None, 0),
        # Kleiner Messzylinder
        zylinder(0.16, 0.92, T((-0.45, -0.25, 0.56)), 14, 0.02, None, 0),
        # Gebogenes Verbindungsglasrohr
        rohr([(0.1, 0.15, 1.88), (0.1, 0.15, 2.24), (0.45, 0, 2.3), (0.72, -0.18, 1.92), (0.72, -0.18, 1.25)], [0.045] * 5, 8, 0),
    ]
    return verbinde("Laborglas", teile)


def schulklavier():
    """Altes schwarzes Schulklavier / Stutzflügel mit geöffnetem Deckel, Tastatur und Messingpedalen."""
    teile = [
        # Korpus (Klavierkasten, Tasten zeigen nach -Y = Roblox +Z)
        quader(6.2, 2.3, 4.3, T((0, 0.55, 2.35)), 0.09, 0),
        # Tastaturtisch ragt nach vorn (-Y)
        quader(6.1, 1.35, 0.48, T((0, -0.78, 2.55)), 0.06, 0),
        # Wangen links/rechts an der Tastatur
        quader(0.32, 1.4, 0.92, T((-2.92, -0.72, 2.86)), 0.05, 0),
        quader(0.32, 1.4, 0.92, T((2.92, -0.72, 2.86)), 0.05, 0),
        # Notenpult
        quader(3.2, 0.1, 1.15, T((0, -0.42, 3.62)) @ R(-0.26, 4, "X"), 0.03, 0),
        # Leicht aufgeklappter Oberdeckel
        quader(6.35, 2.4, 0.18, T((0, 0.62, 4.82)) @ R(0.24, 4, "X"), 0.05, 0),
        # Deckelstütze
        zylinder(0.05, 1.05, T((2.65, -0.35, 4.65)) @ R(-0.25, 4, "X"), 10, 0, None, 2),
        # Geschwungene Vorderbeine unter dem Tastaturtisch
        zylinder(0.16, 2.3, T((-2.72, -1.12, 1.18)), 14, 0.03, 0.11, 0),
        zylinder(0.16, 2.3, T((2.72, -1.12, 1.18)), 14, 0.03, 0.11, 0),
        # Fußsockel hinten
        quader(6.1, 1.8, 0.35, T((0, 0.6, 0.18)), 0.05, 0),
    ]
    # Weiße Tasten (Mat 1) + schwarze Obertasten (Mat 0)
    teile.append(quader(5.35, 0.92, 0.16, T((0, -0.92, 2.84)), 0.02, 1))
    for i in range(18):
        if i % 7 in (2, 6):
            continue
        x = -2.42 + i * 0.285
        teile.append(quader(0.14, 0.52, 0.14, T((x, -0.78, 2.96)), 0.015, 0))
    # Drei Messingpedale unten (Mat 2)
    for px in (-0.42, 0.0, 0.42):
        teile.append(quader(0.16, 0.52, 0.08, T((px, -0.45, 0.32)) @ R(0.14, 4, "X"), 0.02, 2))
    return verbinde("Schulklavier", teile)


def staffelei():
    """Dreibeinige Holz-Staffelei mit Ablage, bespannter Leinwand und Holzrahmen (Kunstraum)."""
    teile = [
        # Zwei Vorderbeine leicht gespreizt
        rohr([(-1.05, -0.45, 0.05), (-0.45, -0.1, 3.2), (-0.18, 0.12, 6.2)], [0.1, 0.095, 0.09], 8, 0),
        rohr([(1.05, -0.45, 0.05), (0.45, -0.1, 3.2), (0.18, 0.12, 6.2)], [0.1, 0.095, 0.09], 8, 0),
        # Hinteres Stützbein
        rohr([(0, 1.85, 0.05), (0, 0.92, 3.4), (0, 0.16, 6.1)], [0.1, 0.095, 0.09], 8, 0),
        # Querstrebe & Bildablage
        quader(2.55, 0.42, 0.14, T((0, -0.35, 2.62)), 0.03, 0),
        quader(1.85, 0.12, 0.14, T((0, -0.18, 1.35)), 0.02, 0),
        quader(0.55, 0.2, 0.18, T((0, 0.12, 6.08)), 0.03, 0),
        # Leinwand auf der Staffelei (Mat 1) mit dunklem Keilrahmen (Mat 0)
        quader(2.35, 0.14, 3.05, T((0, -0.22, 4.22)) @ R(-0.1, 4, "X"), 0.03, 1),
        quader(2.52, 0.18, 0.14, T((0, -0.38, 2.74)) @ R(-0.1, 4, "X"), 0.02, 0),
        quader(2.52, 0.18, 0.14, T((0, -0.06, 5.72)) @ R(-0.1, 4, "X"), 0.02, 0),
    ]
    # Eingetrocknete Farbe auf der Ablage und am Bein
    for x, r, i in ((-0.7, 0.16, 2), (-0.35, 0.1, 3), (0.8, 0.13, 2), (0.5, 0.09, 3)):
        teile.append(kapsel(x, -0.48, 2.69, r, 0.09, 0.04, 8, i))
        teile.append(kapsel(x, -0.565, 2.58, r * 0.3, 0.02, 0.14, 6, i))
    return verbinde("Staffelei", teile)


def heftberg():
    """Riesiger chaotischer Berg aus gestapelten Schulheften unter Roans Lehrerpult."""
    rnd = random.Random(313)
    teile = []
    # Mehrere unordentliche Stapel in Pyramidenform
    for schicht in range(5):
        z = 0.12 + schicht * 0.42
        rad = 3.6 - schicht * 0.58
        n = 14 - schicht * 2
        for i in range(n):
            a = 2 * PI * i / n + rnd.uniform(-0.35, 0.35)
            d = rnd.uniform(0.15, rad)
            x, y = math.cos(a) * d, math.sin(a) * d * 0.78
            idx = 1 if (i + schicht) % 3 == 0 else 0
            teile.append(
                quader(
                    rnd.uniform(1.05, 1.45),
                    rnd.uniform(1.45, 1.85),
                    rnd.uniform(0.14, 0.24),
                    T((x, y, z + rnd.uniform(-0.04, 0.08))) @ R(rnd.uniform(0, 6), 4, "Z") @ R(rnd.uniform(-0.14, 0.14), 4, "X"),
                    0.02,
                    idx,
                )
            )
    return verbinde("Heftberg", teile)


def schulmikrofon():
    """Altes 50er-Jahre-Durchsagemikrofon aus Chrom und Gusseisen (Direktorat-Hingucker)."""
    teile = [
        # Schwerer runder Gusseisenfuß (Mat 1)
        zylinder(0.58, 0.18, T((0, 0, 0.09)), 24, 0.05, 0.48, 1),
        zylinder(0.42, 0.16, T((0, 0, 0.24)), 24, 0.04, 0.26, 1),
        # Chromstange + Bügel (Mat 0)
        zylinder(0.065, 1.05, T((0, 0, 0.82)), 16, 0, None, 0),
        rohr([(-0.36, 0, 1.72), (-0.36, 0, 1.32), (0, 0, 1.24), (0.36, 0, 1.32), (0.36, 0, 1.72)], [0.045] * 5, 10, 0),
        # Klassischer ovaler Mikrofonkopf mit Rippen
        kapsel(0, 0, 1.78, 0.26, 0.24, 0.38, 16, 0),
    ]
    for k in range(-3, 4):
        teile.append(ring(0.27 - abs(k) * 0.015, 0.022, T((0, 0, 1.78 + k * 0.075)), 20, 6, 1))
    # Spiralkabel hinten heraus
    kabel = [(0, 0.48, 0.12)]
    for i in range(1, 14):
        t = i / 13
        kabel.append((math.sin(i * 1.4) * 0.12, 0.48 + t * 1.1, 0.1 + abs(math.cos(i * 1.4)) * 0.07))
    teile.append(rohr(kabel, [0.03] * len(kabel), 6, 1))
    return verbinde("Schulmikrofon", teile)


def fluruhr():
    """Verzierte doppelseitige Bahnhofsuhr aus dunklem Eisen und Messing mit Wandausleger."""
    # Zifferblatt schaut nach -Y und +Y (in Roblox +Z und -Z entlang des Flurs)
    teile = [
        # Ausleger und geschwungene Zierstrebe (Mat 0 = Eisen)
        quader(0.18, 0.9, 1.5, T((2.15, 0, 0)), 0.03, 0),
        quader(2.15, 0.2, 0.2, T((1.1, 0, 0)), 0.03, 0),
        rohr([(2.1, 0, 1.05), (1.45, 0, 0.65), (0.85, 0, 0.12)], [0.07, 0.06, 0.06], 8, 0),
        rohr([(2.1, 0, -0.95), (1.45, 0, -0.55), (0.95, 0, -0.1)], [0.06, 0.055, 0.055], 8, 0),
        # Schweres Uhrgehäuse + Messing-Zierringe (Mat 1 = Messing)
        zylinder(1.56, 0.78, R(PI / 2, 4, "X"), 32, 0.06, None, 0),
        ring(1.54, 0.11, T((0, -0.38, 0)) @ R(PI / 2, 4, "X"), 32, 10, 1),
        ring(1.54, 0.11, T((0, 0.38, 0)) @ R(PI / 2, 4, "X"), 32, 10, 1),
        # Zifferblätter (Mat 2 = vergilbtes Papier/Emaille)
        zylinder(1.42, 0.84, R(PI / 2, 4, "X"), 32, 0.0, None, 2),
    ]
    # 12 Stundenmarkierungen auf beiden Seiten
    for s in (-1, 1):
        for i in range(12):
            a = i * PI / 6
            lang = 0.28 if i % 3 == 0 else 0.15
            dick = 0.09 if i % 3 == 0 else 0.055
            teile.append(quader(dick, 0.04, lang, T((0, s * 0.44, 0)) @ R(a, 4, "Y") @ T((0, 0, 1.16)), 0.01, 0))
    return verbinde("Fluruhr", teile)


def schulspind(name="Schulspind"):
    """Detailliertes metallenes Schulspind-Türblatt mit Lüftungslamellen, Griffmulde und Rahmen."""
    # Vorderseite zeigt nach -Y (Roblox +Z)
    teile = [
        quader(1.96, 0.14, 6.45, T((0, 0, 0)), 0.025, 0),  # Türblatt
        # Eingelassener Rahmenrand
        quader(2.04, 0.18, 0.16, T((0, -0.02, 3.16)), 0.02, 0),
        quader(2.04, 0.18, 0.16, T((0, -0.02, -3.16)), 0.02, 0),
        # 5 schräge Lüftungslamellen oben und 3 unten
    ]
    for z in (2.55, 2.32, 2.09, 1.86, 1.63, -2.15, -2.38, -2.61):
        teile.append(quader(1.22, 0.12, 0.11, T((0, -0.09, z)) @ R(0.42, 4, "X"), 0.015, 0))
    # Griffmulde, Messinggriff und Namensschildchen (Mat 1 = Messing)
    teile.append(quader(0.32, 0.1, 0.92, T((0.66, -0.08, 0.0)), 0.02, 1))
    teile.append(rohr([(0.66, -0.1, 0.34), (0.66, -0.24, 0.24), (0.66, -0.24, -0.24), (0.66, -0.1, -0.34)], [0.04] * 4, 8, 1))
    teile.append(quader(0.68, 0.07, 0.34, T((0, -0.09, 1.12)), 0.015, 1))
    return verbinde(name, teile)


def schulvitrine():
    """Antike Holz-Glasvitrine mit Profilkranz, Samtböden und Pokalen (Foyer-Hingucker)."""
    teile = [
        # Unterbau-Sockel (Mat 0 = dunkles Holz)
        quader(7.8, 2.9, 2.3, T((0, 0, 1.15)), 0.08, 0),
        quader(8.15, 3.25, 0.28, T((0, 0, 0.14)), 0.05, 0),
        quader(8.1, 3.15, 0.22, T((0, 0, 2.32)), 0.05, 0),
        # Gesims / Kranz oben
        quader(8.2, 3.25, 0.45, T((0, 0, 7.15)), 0.08, 0),
        quader(7.7, 2.8, 0.22, T((0, 0, 6.82)), 0.04, 0),
        # Samtboden + Mittelbrett (Mat 2 = roter Samt)
        quader(7.4, 2.55, 0.12, T((0, 0, 2.48)), 0.02, 2),
        quader(7.4, 2.35, 0.14, T((0, 0, 4.65)), 0.02, 2),
    ]
    # 4 geschnitzte Eckpfosten
    for sx in (-3.72, 3.72):
        for sy in (-1.28, 1.28):
            teile.append(quader(0.28, 0.28, 4.55, T((sx, sy, 4.62)), 0.04, 0))
    # Drei alte Messingpokale im unteren Fach (Mat 1 = Messing)
    for i, px in enumerate((-2.3, 0.0, 2.3)):
        h = 1.25 if i == 1 else 0.95
        teile.append(zylinder(0.28, 0.18, T((px, 0, 2.62)), 16, 0.03, 0.2, 1))
        teile.append(zylinder(0.08, h * 0.42, T((px, 0, 2.68 + h * 0.22)), 12, 0, None, 1))
        teile.append(zylinder(0.32, h * 0.55, T((px, 0, 2.72 + h * 0.65)), 18, 0.03, 0.16, 1))
    # Gerahmte Klassenfotos ohne Gesichter im oberen Fach
    for px in (-2.4, 0.0, 2.4):
        teile.append(quader(1.65, 0.12, 1.35, T((px, 0.35, 5.42)) @ R(-0.14, 4, "X"), 0.03, 0))
    return verbinde("Schulvitrine", teile)


def kletterseil():
    """Dickes geflochtenes Turnhallen-Kletterseil mit Knoten und Deckenhaken."""
    bm = bmesh.new()
    n, seg = 72, 10
    ringe = []
    for i in range(n + 1):
        t = i / n
        z = t * 22.0
        # Leichter natürlicher Schwung
        cx = math.sin(t * PI * 1.4) * 0.18
        cy = math.cos(t * PI * 0.9) * 0.12
        # Knoten alle 4.5 Studs
        knoten = 0.0
        for kz in (2.2, 6.8, 11.4, 16.0):
            knoten += 0.14 * math.exp(-(((z - kz) / 0.32) ** 2))
        kreis = []
        for j in range(seg):
            b = 2 * PI * j / seg
            r = (0.16 + knoten) * (0.9 + 0.14 * abs(math.sin(1.5 * b + z * 4.5)))
            kreis.append(bm.verts.new((cx + math.cos(b) * r, cy + math.sin(b) * r, z)))
        ringe.append(kreis)
    for a, b in zip(ringe, ringe[1:]):
        for j in range(seg):
            m = (j + 1) % seg
            bm.faces.new((a[j], a[m], b[m], b[j]))
    bm.faces.new(list(reversed(ringe[0])))
    bm.faces.new(ringe[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    seil = mat_idx(objekt("Seil", bm), 0)
    haken = ring(0.28, 0.06, T((0, 0, 22.15)) @ R(PI / 2, 4, "X"), 18, 6, 1)
    return verbinde("Kletterseil", [seil, haken])


# ---------- Alle 15 Teile bauen & als Schulteile.glb speichern ----------
LISTE = [
    (schulbaum, "rinde", 512),
    (schulranzen, ("leder_braun", "leder_rot", "messing"), 512),
    (schultisch, ("altholz1", "stahl", "papier"), 512),
    (schulstuhl, ("altholz2", "stahl"), 512),
    (kreidefigur, "kreide", 512),
    (schulskelett, ("knochen", "stahl", "krawatte"), 512),
    (laborglas, ("glas_labor", "stahl"), 512),
    (schulklavier, ("holz_lack", "tasten_weiss", "messing"), 512),
    (staffelei, ("altholz", "leinwand", "farbe:0.3,0.04,0.03,0.4", "farbe:0.03,0.08,0.2,0.4"), 512),
    (heftberg, ("papier", "heft_bunt"), 512),
    (schulmikrofon, ("chrom", "stahl"), 512),
    (fluruhr, ("stahl", "messing", "papier"), 512),
    (schulspind, ("spind_blech", "messing"), 512),
    (schulvitrine, ("holz_dunkel", "messing", "samt"), 512),
    (kletterseil, ("seil", "stahl"), 512),
]

if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    speichere(args[0] if args else "modelle_nachsitzen/Schulteile.glb", LISTE, set(args[1:]))
