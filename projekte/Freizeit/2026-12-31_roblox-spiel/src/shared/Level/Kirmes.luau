-- Zahlen und Maße für Level 2: Hasans Kirmes (Etappe 1: nur Karte, noch keine Spielregeln).
return {
	Karte = "Kirmes",
	Monster = "Hasan",
	Grenzen = {
		West = -90,
		Ost = 90,
		Nord = -80,
		Sued = 80,
		RingBreite = 14,
	},
	-- Grenzen für Handy-Performance (aus level-regeln.md)
	Limits = {
		TeileZiel = 6000,
		TeileMax = 9000,
		LichterMax = 40,
		SchattenLichterMax = 12,
	},
	-- Tempo-Annahmen für Wegprüfungen (Studs pro Sekunde)
	Tempo = {
		Gehen = 13,
		Rennen = 26,
		Schleichen = 7,
		MaxDurchquerungSek = 15,
	},
	-- Zielwerte für Spieler-Gruppen (1 bis 4 Spieler), erste Testwerte aus plan-kirmes.md
	ChipsZiel = { 3, 3, 4, 5 },
	Attraktionen = {
		"Geisterbahn",
		"Spiegelkabinett",
		"Autoscooter",
		"Budengasse",
		"Zirkuszelt",
	},
	-- Erwartete Marken für Etappe 1
	Marken = {
		SpielerStart = 4,
		MonsterStart = 2,
		MonsterWegMin = 24,
		Versteck = 12,
		Chipplatz = 5,
		Umziehplatz = 8,
		Pappfigur = 16,
		Maskenplatz = 4,
		Lampenplatz = 4,
		Zettelplatz = 6,
		FluchtpfeilMin = 20,
		Anklageplatz = 4,
		Logenplatz = 20,
		Besucherweg = 16,
		Szene = 9,
	},
	-- Alle Räume direkt unter dem Model Kirmes (Planmaße)
	Raeume = {
		Karussell = { x1 = -16, x2 = 16, z1 = -16, z2 = 16, h = 18 },
		Haupttor = { x1 = -14, x2 = 14, z1 = 68, z2 = 80, h = 20 },
		Kassenhaus = { x1 = -21, x2 = -11, z1 = 53, z2 = 63, h = 11 },
		Riesenrad = { x1 = -22, x2 = 22, z1 = -66, z2 = -46, h = 60 },
		Geisterbahn = { x1 = -84, x2 = -44, z1 = -34, z2 = 14, h = 14 },
		Spiegelkabinett = { x1 = 44, x2 = 84, z1 = -34, z2 = 6, h = 12 },
		Autoscooter = { x1 = -84, x2 = -30, z1 = 26, z2 = 66, h = 13 },
		Budengasse = { x1 = 30, x2 = 84, z1 = 18, z2 = 62, h = 11 },
		Zirkuszelt = { x1 = 42, x2 = 74, z1 = -78, z2 = -46, h = 26 },
		Wagenburg = { x1 = -84, x2 = -40, z1 = -76, z2 = -46, h = 12 },
	},
	-- Bewegliche Modelle (Attribut Dreht = true)
	Drehteile = {
		"KarussellScheibe",
		"RiesenradRad",
		"TorfluegelLinks",
		"TorfluegelRechts",
		"Geisterbahnwagen",
		"Weiche",
		"Scheinwerfer",
	},
	Taschenlampe = {
		Kegel = { Winkel = 84, Weite = 60, Hell = 4.4 },
		Streulicht = { Winkel = 135, Weite = 30, Hell = 1.4 },
	},
}
