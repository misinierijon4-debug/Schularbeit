-- Zahlen zu Roans Bewegungen: Skelett, Dauer, Schrittlängen und Zeitmarken für die Töne.
-- Alles in Studs. Achsen wie in Roblox: +X ist Roans rechte Seite, +Y oben, -Z vorn.
local Bewegung = {}

Bewegung.Mass = 2.2 -- so viele Studs ist ein Meter des Modells: Roan ist 7,9 Studs hoch

-- Gelenk, Elterngelenk, Ort in der Ruhehaltung. Schreibt figuren/roan/modell/anpassen.py.
Bewegung.Skelett = {
	{ "Wurzel", "", 0, 0.0000, 0.0000 },
	{ "Huefte", "Wurzel", 0, 4.1800, 0.0440 },
	{ "Glocke", "Huefte", 0.2020, 4.3347, -0.2384 },
	{ "Oberschenkel.L", "Huefte", -0.2200, 4.0920, 0.0440 },
	{ "Oberschenkel.R", "Huefte", 0.2200, 4.0920, 0.0440 },
	{ "Schoss.L", "Huefte", -0.4400, 4.3560, 0.0440 },
	{ "Schoss.R", "Huefte", 0.4400, 4.3560, 0.0440 },
	{ "Wirbel1", "Huefte", 0, 4.5320, 0.0660 },
	{ "Unterschenkel.L", "Oberschenkel.L", -0.2596, 2.2880, -0.0440 },
	{ "Unterschenkel.R", "Oberschenkel.R", 0.2596, 2.2880, -0.0440 },
	{ "Brust", "Wirbel1", 0, 5.0600, 0.1430 },
	{ "Fuss.L", "Unterschenkel.L", -0.2750, 0.3300, 0.0770 },
	{ "Fuss.R", "Unterschenkel.R", 0.2750, 0.3300, 0.0770 },
	{ "Hals", "Brust", 0, 6.0720, -0.1320 },
	{ "Krawatte1", "Brust", 0, 5.9840, -0.3630 },
	{ "Schulter.L", "Brust", -0.1100, 6.0280, 0.0000 },
	{ "Schulter.R", "Brust", 0.1100, 6.0280, 0.0000 },
	{ "Zehen.L", "Fuss.L", -0.3190, 0.0990, -0.3740 },
	{ "Zehen.R", "Fuss.R", 0.3190, 0.0990, -0.3740 },
	{ "Kopf", "Hals", 0, 6.3910, -0.5170 },
	{ "Krawatte2", "Krawatte1", -0.0220, 5.2800, -0.3520 },
	{ "Oberarm.L", "Schulter.L", -0.6270, 5.9180, 0.0110 },
	{ "Oberarm.R", "Schulter.R", 0.6270, 5.9180, 0.0110 },
	{ "Klappe", "Kopf", -0.5404, 7.0793, -0.5781 },
	{ "Platte", "Kopf", 0, 7.0727, -0.6879 },
	{ "Unterarm.L", "Oberarm.L", -1.1077, 4.5486, 0.0547 },
	{ "Unterarm.R", "Oberarm.R", 1.1077, 4.5486, 0.0547 },
	{ "Hand.L", "Unterarm.L", -1.3934, 3.1776, -0.1738 },
	{ "Hand.R", "Unterarm.R", 1.3934, 3.1776, -0.1738 },
	{ "Buch", "Hand.L", -1.3934, 3.1776, -0.1738 },
	{ "Daumen1.L", "Hand.L", -1.3151, 3.0086, -0.2141 },
	{ "Klein1.L", "Hand.L", -1.5708, 2.8176, -0.1968 },
	{ "Mittel1.L", "Hand.L", -1.4592, 2.7477, -0.2718 },
	{ "Ring1.L", "Hand.L", -1.5216, 2.7734, -0.2391 },
	{ "Zeige1.L", "Hand.L", -1.3855, 2.7614, -0.2824 },
	{ "Daumen1.R", "Hand.R", 1.3151, 3.0086, -0.2141 },
	{ "Klein1.R", "Hand.R", 1.5708, 2.8176, -0.1968 },
	{ "Mittel1.R", "Hand.R", 1.4592, 2.7477, -0.2718 },
	{ "Ring1.R", "Hand.R", 1.5216, 2.7734, -0.2391 },
	{ "Zeige1.R", "Hand.R", 1.3855, 2.7614, -0.2824 },
	{ "Daumen2.L", "Daumen1.L", -1.1778, 2.8384, -0.2384 },
	{ "Klein2.L", "Klein1.L", -1.6592, 2.6357, -0.1895 },
	{ "Mittel2.L", "Mittel1.L", -1.5001, 2.4655, -0.2938 },
	{ "Ring2.L", "Ring1.L", -1.5945, 2.5244, -0.2462 },
	{ "Zeige2.L", "Zeige1.L", -1.3883, 2.5037, -0.3136 },
	{ "Daumen2.R", "Daumen1.R", 1.1778, 2.8384, -0.2384 },
	{ "Klein2.R", "Klein1.R", 1.6592, 2.6357, -0.1895 },
	{ "Mittel2.R", "Mittel1.R", 1.5001, 2.4655, -0.2938 },
	{ "Ring2.R", "Ring1.R", 1.5945, 2.5244, -0.2462 },
	{ "Zeige2.R", "Zeige1.R", 1.3883, 2.5037, -0.3136 },
	{ "Daumen3.L", "Daumen2.L", -1.0616, 2.6906, -0.2845 },
	{ "Klein3.L", "Klein2.L", -1.7193, 2.4880, -0.1566 },
	{ "Mittel3.L", "Mittel2.L", -1.5198, 2.2363, -0.2723 },
	{ "Ring3.L", "Ring2.L", -1.6406, 2.3204, -0.2163 },
	{ "Zeige3.L", "Zeige2.L", -1.3795, 2.2952, -0.3028 },
	{ "Daumen3.R", "Daumen2.R", 1.0616, 2.6906, -0.2845 },
	{ "Klein3.R", "Klein2.R", 1.7193, 2.4880, -0.1566 },
	{ "Mittel3.R", "Mittel2.R", 1.5198, 2.2363, -0.2723 },
	{ "Ring3.R", "Ring2.R", 1.6406, 2.3204, -0.2163 },
	{ "Zeige3.R", "Zeige2.R", 1.3795, 2.2952, -0.3028 },
}

-- Ende des letzten Gliedes, also die Kreidespitze
Bewegung.Spitzen = {
	["Zeige3.L"] = { -1.3349, 1.8361, -0.1980 },
	["Mittel3.L"] = { -1.5335, 1.7055, -0.1291 },
	["Ring3.L"] = { -1.7144, 1.8549, -0.0652 },
	["Klein3.L"] = { -1.8307, 2.1469, -0.0171 },
	["Daumen3.L"] = { -0.8666, 2.4332, -0.4247 },
	["Zeige3.R"] = { 1.3349, 1.8361, -0.1980 },
	["Mittel3.R"] = { 1.5335, 1.7055, -0.1291 },
	["Ring3.R"] = { 1.7144, 1.8549, -0.0652 },
	["Klein3.R"] = { 1.8307, 2.1469, -0.0171 },
	["Daumen3.R"] = { 0.8666, 2.4332, -0.4247 },
}

-- Dauer in Sekunden. Fehlt ein Zustand hier, läuft er in Schleife.
Bewegung.Dauer = {
	Fehler = 1.2,
	Wende = 0.9,
	Horchen = 2.5,
	Durchsage = 4.0,
	Benommen = 4.0,
	Beruhigen = 1.5,
	Fang = 2.4,
	Finale = 3.0,
	Wegwischen = 2.0,
	Rotstift = 1.5,
	Seitenwechsel = 1.2,
	Seile = 5.0,
	Feierabend = 7.0,
}
Bewegung.Uebergang = {
	Ruhe = 0.2,
	Streife = 0.2,
	Wandstrich = 0.25,
	Horchen = 0.15,
	Suche = 0.25,
	Durchsage = 0.15,
	Fehler = 0.1,
	Wende = 0.1,
	Jagd = 0.1,
	Benommen = 0.2,
	Beruhigen = 0.2,
	Fang = 0.15,
	Finale = 0.2,
	Malen = 0.2,
	Wegwischen = 0.15,
	Rotstift = 0.15,
	Seitenwechsel = 0.2,
	Seile = 0.25,
	OhneGesicht = 0.25,
	Feierabend = 0.25,
}

Bewegung.Schritt = {
	Streife = { laenge = 3.3, pause = 0.24, hoch = 0.16, bogen = 0.5, spur = 0.2 },
	Jagd = { laenge = 6.6, stand = 3.5, tief = 0.32, spur = 0.24 },
}
Bewegung.TempoVorschlag = { Streife = 6, Jagd = 14 } -- nur so gezeigt, das Tempo bestimmt der Server

Bewegung.Wand = { nah = 2.2, weit = 3.8, hoehe = 4.5, stuecke = 12, bleibt = 30 }
Bewegung.Griffweite = 15 -- ab hier schießen in der Jagd die Arme nach vorn
Bewegung.Griffzeit = 0.16

-- Gesicht: 12 Bilder in der Sekunde, zwei zum Wischen, vier zum Malen
Bewegung.Gesicht = { bilder = 12, dauer = 0.5 }

-- Wann welcher Ton kommt (Sekunden nach Beginn). Schritte und Kreide richten sich nach der Strecke.
Bewegung.Toene = {
	Horchen = { { 0.2, "Fingerklack" } },
	Suche = { { 1.4, "Buch" }, { 3.4, "Buch" }, { 5.4, "Buch" } },
	Durchsage = { { 0, "Wischen" }, { 0.2, "Kreide" }, { 0.65, "Glocke" } },
	Fehler = { { 0, "Wischen" }, { 0.17, "Kreide" }, { 0.78, "Kreide" } },
	Wende = { { 0.3, "Tafel" }, { 0.52, "Tafel" } },
	Benommen = { { 0.4, "Wischen" }, { 2.2, "Kreide" } },
	Beruhigen = { { 0.55, "Tafel" }, { 1.0, "Buch" } },
	Fang = { { 0.6, "Kreide" }, { 1.2, "Kreide" }, { 2.1, "Kreide" } },
	Finale = { { 0.3, "Buch" }, { 0.9, "Tafel" }, { 1.3, "Tafel" }, { 1.7, "Tafel" }, { 2.2, "Fingerklack" } },
	Malen = { solange = "Kreide" },
	Wegwischen = { { 0.85, "Wischen" } },
	Rotstift = { { 0.35, "Kreide" }, { 0.75, "Kreide" }, { 1.15, "Fingerklack" } },
	Seitenwechsel = { { 0.4, "Tafel" } },
	Seile = { { 4.2, "Schritt" } },
	Feierabend = { { 2.4, "Buch" }, { 4.8, "Fingerklack" } },
	Streife = { jeSchritt = "Schritt" },
	Wandstrich = { jeSchritt = "Schritt", solange = "Kreide" },
	Jagd = { jeSchritt = "Schritt" },
}

return Bewegung
