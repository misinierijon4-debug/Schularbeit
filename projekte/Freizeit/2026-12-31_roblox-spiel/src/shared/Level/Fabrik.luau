return {
	Karte = "Fabrik",
	Monster = "ChocoAlan",
	Ziel = 3,
	Ruhe = 45, -- spätestens dann wacht das Monster auf
	Weckzeit = 6, -- Sekunden nach der ersten Taschenlampe
	Ausdauer = 4,
	Erholung = 0.4,
	Lampen = 0.35, -- Anteil, der nach dem Strom noch leuchtet
	Stimmung = {
		Abstand = 60,
		Lampe = 0.7, -- Helligkeit einer Deckenlampe
		Licht = {
			Normal = { Farbe = { 237, 233, 224 }, Dunst = 0.37, Kontrast = 0.12 },
			Band = { Farbe = { 241, 222, 198 }, Dunst = 0.43, Kontrast = 0.14 },
			Warm = { Farbe = { 255, 216, 179 }, Dunst = 0.46, Kontrast = 0.13 },
			Kalt = { Farbe = { 182, 221, 255 }, Dunst = 0.59, Kontrast = 0.08 },
			Museum = { Farbe = { 246, 220, 206 }, Dunst = 0.42, Kontrast = 0.14 },
			Labor = { Farbe = { 214, 236, 214 }, Dunst = 0.45, Kontrast = 0.12 },
			Keller = { Farbe = { 236, 208, 176 }, Dunst = 0.56, Kontrast = 0.16 },
		},
	},
	Pause = 16,
	Schritt = 12,
	Rennen = 21,
	Schleichen = 7,
	Reichweite = 60,
	Hoeren = 45, -- Rennen
	HoerenGehen = 16, -- normales Gehen, Schleichen ist lautlos
	Gedaechtnis = 8, -- so lange sucht es weiter
	Greifen = 5,
	Starren = 0.7, -- wie oft er erst starrt, statt gleich zu jagen
	Anschleichen = 26, -- Tempo beim Starren, sobald man wegsieht
	Spindgriff = 0.4, -- wie oft er beim Suchen in den richtigen Spind greift
	Rohrpause = 30, -- Sekunden zwischen zwei Sprüngen durch die Rohre
	Leben = 2,
	Rettung = 6,
	Start = "Nimm eine Taschenlampe am Empfang",
	Suche = "Sicherungen finden",
	Auftrag = "Zum Kasten an der Ostwand im Stromraum",
	Ende = "Geschafft! Ihr seid aus der Fabrik entkommen.",
	Zutaten = { "Kakao", "Milch", "Zucker" },
	Orte = { Kakao = "Lager / Packhalle", Milch = "Kühlraum / Keller", Zucker = "Formenraum / Labor" },
	Farben = { Kakao = { 150, 80, 40 }, Milch = { 174, 222, 255 }, Zucker = { 255, 238, 170 } },
	Kuehlzeit = 25,
	Ziele = {
		Kuehlen = "Guss kühlt ab • Zur Presse im Formenraum",
		Schluessel = "Goldenen Schlüssel an der Presse nehmen",
		Flucht = "ALARM • Mit dem Schlüssel zum Haupttor im Empfang!",
		Tor = "Durchs offene Tor auf den Vorplatz!",
	},
	Tempo = {
		Strom = { 10, 17 },
		Rezept = { 12, 18.5 },
		Kuehlen = { 13, 19 },
		Schluessel = { 13, 19.5 },
		Flucht = { 16, 20 },
		Tor = {
			16,
			20.5,
		},
	},
	Verloren = "Alle sind zu Schokolade geworden.",
}
