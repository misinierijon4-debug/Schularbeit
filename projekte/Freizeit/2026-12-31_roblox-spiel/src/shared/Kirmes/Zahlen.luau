-- Alle Zahlen zum Prototyp von Hasans Kirmes (drei Akte, jeder mit Tausch, zwei Tricks und Anklage). Erste Testwerte.
-- Strecken in Studs, Zeiten in Sekunden. Orte sind { x, z } in der Karte.
return {
	TEMPO = 13,
	-- Die Show. tor: dahin zeigt der Wegweiser, start: dort steht, wer zu spät kommt, tausch: Sekunde im Akt
	AKTE = {
		reihe = { "Budengasse", "Geisterbahn", "Spiegelkabinett" },
		Budengasse = {
			tor = Vector3.new(34, 5, 40),
			start = Vector3.new(36, 3.1, 40),
			tausch = { 60, 78 },
			hoechstens = 290,
		},
		Geisterbahn = {
			tor = Vector3.new(-45, 5, 2),
			start = Vector3.new(-50, 3.1, 1),
			tausch = { 38, 52 },
			hoechstens = 340,
		},
		Spiegelkabinett = {
			tor = Vector3.new(45, 5, -4),
			start = Vector3.new(50, 3.1, -8),
			tausch = { 30, 42 },
			hoechstens = 340,
		},
	},
	GEIST = {
		-- verteilt, damit nicht jeder bei jeder Spur am Hebel stand
		innen = {
			{ -63, -7 },
			{ -48, -5 },
			{ -60, -28 },
			{ -64, 3 },
			{ -50, -16 },
			{ -49, 4 },
			{ -63, -24 },
			{ -62, -12 },
			{ -55, 9 },
		},
		aussen = { { -62, 4 }, { -52, 2 }, { -48, -4 } },
		x = -58,
		start = 1,
		ende = -21,
		fahrten = 3,
		sperren = { { 5, 14 }, { 4, 14 }, { 4 } },
		merken = { 2, 3 },
		blitz = 1.15,
		jagd = { 7, 13, 20 },
		blenden = 4.2,
		tempo = 2.4,
		senden = 2.4,
		halten = 1.2,
		stopp = 4,
		hebel = Vector3.new(-54.6, 0, -22),
		felder = { Vector3.new(-49, 0, -26), Vector3.new(-49, 0, -22), Vector3.new(-49, 0, -18) },
		lichter = { Vector3.new(-66, 5, -20), Vector3.new(-66, 5, -3) },
	},

	-- Wie lange jeder Abschnitt höchstens dauert
	EINLASS = { mindestens = 4, hoechstens = 50, hasan = { 12, 47 }, gruss = 6 }, -- Weg zum nächsten Akt. Danach stehen alle dort
	FAHRT = { nachklang = 4 }, -- endet früher, wenn Masken und Spuren geschafft sind
	WEG_ZUM_ZELT = 40, -- danach stehen alle im Zelt, auch wer sich verlaufen hat
	ANKLAGE = { mindestens = 5, hoechstens = 45, stichwahl = 20, kurz = 28, kurzstich = 14 }, -- kurz: ab dem zweiten Akt
	URTEIL = 5,

	GASSE = { x1 = 31, x2 = 77, z1 = 31, z2 = 49 },
	ZELT = { mitte = { 58, -62 }, radius = 17 },

	-- Bälle
	KORB = { orte = { { 50, 31.5 }, { 66, 31.5 } }, nah = 4.5, dauer = 0.8, baelle = 3 },
	WURF = { tempo = 62, schwerkraft = 52, pause = 0.8, kopf = 1.5, dauer = 1.4, radius = 1.05 },

	-- Masken, die umfallen müssen, und wie viele zugleich blinzeln (je nach Spielerzahl)
	ZIEL = { 8, 6, 7, 8 },
	ENTE = { orte = { { 53.4, 23.9 }, { 62.6, 23.9 } }, hoehe = 4.6, bringt = 2 }, -- goldene Ente auf der Schießbude
	BLINZELN = {
		zugleich = { 1, 2, 2, 2 },
		dauer = { 10, 14 },
		liegt = 14,
		takt = 1.6,
		-- zu mehreren: So lange glüht eine angeleuchtete Maske nach, so weit und genau muss man leuchten
		nach = 1.2,
		leuchtweite = 26,
		kegel = 0.985,
		laenger = 1.6,
	},

	-- Glücksrad. Winkel in Grad, sechs Bilder zu je 60. Nach dem Loslassen rollt es aus
	RAD = {
		ort = { 44.3, 51.2 },
		nah = 6.5,
		bilder = 4,
		tempo = 110,
		anlauf = 160,
		bremse = 100,
		lesen = 7, -- so nah muss man an einer Bildtafel sein
		tafeln = { { 36, 32.6 }, { 58, 47.4 }, { 75, 47.4 }, { 42, 32.6 }, { 74.5, 33 }, { 59, 32.6 } },
	},
	-- Zuckermaschine
	ZUCKER = {
		ort = { 72.5, 29.1 },
		nah = 6.5,
		saecke = { 3, 3, 4, 4 }, -- zu mehreren liegt ein erster Sack schon in der Maschine,
		greifen = 3.6,
		dauer = 0.6,
		ruehren = 9, -- Sekunden je Sack
		toleranz = 35, -- Grad neben dem Licht
		anbrennen = 0.35,
		verlust = 15, -- Prozent je Rückschlag
		verstecke = {
			{ 33, 33 },
			{ 33, 47.5 },
			{ 51.5, 47.5 },
			{ 65.5, 47.8 },
			{ 48, 32.5 },
			{ 58, 40 },
			{ 76, 46 },
			{ 40, 47 },
			{ 76, 40 },
		},
	},
	-- Nebenbei zu entdecken
	FUNDE = {
		nah = 5,
		dauer = 1.4,
		zettel = 3,
		orte = { { 50.5, 48 }, { 32.5, 43 }, { 64, 32.5 }, { 36.5, 47.8 }, { 68, 48 } },
	},
	-- Grusel in drei Stufen
	GRUSEL = {
		beginn = { 14, 22 },
		dann = { 6, 11 },
		ruhe = { 22, 34 },
		hoechstens = 3,
		vorboten = { "Koepfe", "Lampen", "Kichern", "Schritte" },
		schrecken = { "Bude", "Ring", "Masken", "Gesicht" },
	},

	-- Hasan selbst
	HASAN = {
		pause = { 12, 18 }, -- so lange ist er weg
		tempo = 6.5,
		nah = 5, -- so nah kommt er, dann greift er zu
		blickweite = 27,
		blick = 0.9, -- Kosinus: So genau muss man ihn anschauen
		blickdauer = 1.1,
		geduld = 16, -- kommt er so lange nicht an, geht er wieder
		mutig = 0.5, -- nach einem geglückten Griff ist die Pause so viel kürzer
		klaut = 4, -- so viele Masken stehen wieder auf
	},

	-- Der Tausch
	-- mensch: zu zweit wird so oft ein Spieler gefragt, sonst ist es ein Besucher
	TAUSCH = { niemand = 0.25, antwort = 5.6, mensch = 0.6 },
	-- Zu zweit: So lange hält Hasan einen fest. So nah und so lange muss der andere ihn anleuchten
	FANG = { frist = 14, nah = 7, blick = 0.8, dauer = 1 },
	-- Geheime Bildaufträge zu zweit
	AUFTRAG = {
		wann = { 34, 125 },
		frist = 40,
		nah = 3,
		abstand = 8,
		dauer = 2.5,
		orte = { { 33.5, 36 }, { 76, 44 }, { 51, 46 }, { 65, 34.5 }, { 38, 45.5 } },
	},

	-- Die zwei Tricks und ihre Spuren
	TRICK = {
		anzahl = 2,
		nah = 9, -- so nah muss man am Licht oder an der Pappfigur sein
		pause = 40, -- zwischen zwei Tricks eines Spielers
		zuerst = 10, -- und so lange nach dem Tausch
		dunkel = 5,
		dunkelweite = 18,
		erster = { 12, 40 }, -- nach dem Tausch. Länger wartet Hasan nicht, dann zieht er selbst am Faden
		zweiter = { 40, 70 }, -- nach dem ersten
		geduld = 14, -- so lange sucht der Computer einen Augenblick, in dem die Spur eindeutig wird
	},
	LICHTER = { { 46, 40 }, { 58, 40 }, { 70, 40 } },
	PAPPPLAETZE = { { 34, 40 }, { 52, 46.5 }, { 68, 33.5 }, { 43, 33.5 }, { 62, 46.5 }, { 75, 40 } },
	SPUR = { nah = 8, blick = 0.55, dauer = 2, bleibt = 50, zeugen = 9.5 },

	-- Besucher im Einzelspiel. Nummer = Bild auf dem Ballon (Zeichen.luau): Hase, Ei, Mond, Schlüssel, Auge, Herz
	BESUCHER = {
		anzahl = 6,
		paar = 3,
		tempo = 5,
		pause = { 2, 6 },
		innen = {
			{ 36, 36 },
			{ 40, 45 },
			{ 47, 36 },
			{ 50, 43 },
			{ 56, 36 },
			{ 60, 44 },
			{ 66, 38 },
			{ 73, 44 },
			{ 73, 35 },
		},
		aussen = { { 15, 34 }, { 16, 44 }, { 13, 39 } },
	},
	FARBEN = {
		{ 205, 60, 48 },
		{ 232, 190, 70 },
		{ 86, 140, 214 },
		{ 92, 170, 96 },
		{ 170, 104, 200 },
		{ 232, 130, 60 },
	},

	CHIPS_GUT = 2, -- so viele Fahrchips aus drei Akten braucht das gute Ende
}
