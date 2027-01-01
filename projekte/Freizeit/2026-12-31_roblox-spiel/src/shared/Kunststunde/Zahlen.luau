-- Alle Zahlen der Kunststunde (Prototyp zu Roans Nachsitzen, plan-nachsitzen.md).
-- X ist Osten, Y oben, Z Süden. Die Maße des Zimmers sind die von Klassenzimmer 1a.
return {
	Karte = "Kunststunde",
	Schritt = 13,

	-- Malen: Das Handy schickt höchstens 64 Punkte, der Server prüft alles noch einmal
	Malen = {
		Punkte = 64,
		Striche = 16,
		Raster = 1000, -- Koordinaten sind ganze Zahlen von 0 bis 1000
		Mindestgroesse = 90, -- kleiner ist nur ein Tupfer
		Abstand = 12, -- so nah muss man an der Tafel stehen
		Pause = 1, -- höchstens eine Zeichnung pro Sekunde
		Warten = 0.9, -- so lange nach dem Loslassen wird erkannt
		HilfeNach = 2, -- nach so vielen Fehlversuchen erscheint die Form zum Nachfahren
	},
	-- Jeder hat ein Stück mit 6 Teilen
	Kreide = 6,
	Kosten = { Sonne = 1, Tuer = 3, Strichmann = 2, Bruecke = 2 },
	Reihenfolge = { "Sonne", "Tuer", "Bruecke", "Strichmann" },

	Dauer = {
		Sonne = 30,
		Tuer = 40, -- allein bleibt sie offen, bis der Türgriff draußen ist
		Strichmann = 24,
		TuerAuf = 1.6, -- so lange malt sie sich an die Wand
	},

	-- Tafel an der Nordwand, Blick nach Süden
	Tafel = { X = -48, Y = 6.2, Z = 1, Breite = 11.4, Hoehe = 5 },
	-- Platz der sauberen Zeichnung auf der Tafel: Mitte und Höhe. Den Platz bestimmt immer das Spiel
	Platz = {
		Sonne = { -51.6, 6.9, 2.5 },
		Tuer = { -47.4, 6.7, 2.9 },
		Strichmann = { -44.2, 6.7, 2.6 },
		Bruecke = { -48, 4.22, 0.62 },
	},
	-- Unten auf der Tafel sieht man die Kreidewelt klein als Streifen
	Streifen = { X1 = -53, X2 = -43, Y = 4.5 },

	Maltuer = { X = -34.55, Z = 17, Breite = 6, Hoehe = 9.5 },
	Ausgang = { X = -34.6, Z = 27, Weite = 9, RoanWeite = 12 },
	Zurueck = 7.2, -- hier (Z) steht, wer aus der Tafel kommt
	Griffplatz = { -51, 0.9, 3.9 },
	Start = { { -50.6, 9.2 }, { -47, 9.2 }, { -54, 9.2 }, { -43.6, 9.2 } },

	-- Kreidewelt: zwei Abschnitte von je 25 Studs. Boden ist Y
	Kreidewelt = {
		Y = -120,
		X1 = -80,
		X2 = -30,
		Loch = { -58, -48 },
		Ankunft = -70,
		Fenster = -75.5, -- links davon geht es zurück ins Zimmer
		Sanft = -62, -- hier landet, wer auf der Brücke stand
		Griff = -35,
		GriffWeite = 2.6,
		Kamera = { Abstand = 38, Hoehe = 4.2, Winkel = 32, Links = -62, Rechts = -48 },
	},

	Roan = {
		Tempo = 6,
		Sitz = { -55.2, 30.4 },
		Tafel = { -40.4, 4.4 },
		Tuer = { -38.4, 27 },
		Ecke = { -55.4, 8.2 },
		Warnung = 2, -- so lange sieht und hört man den Schwamm vorher
		Wischen = 0.8,
		Zurueck = 3, -- so lange schaut er noch, wenn das Strichmännchen verschwunden ist
	},
	Film = { Lang = 8, Kurz = 3, Grenze = 10, Ruhe = 4 },
	Ende = 25, -- danach beginnt die Stunde von vorn
}
