return {
	Gefahren = {
		SpindWarnung = 15,
		SpindEnde = 20,
		SpindSperre = 10,
		ErsteWelle = 45,
		WellenPause = { 150, 240 },
		WellenWarnung = { 12, 8 },
		WellenTempo = 27,
		Nord = -140,
		Sued = 30,
		Breite = 6,
		Steghoehe = 15,
		ErsteGeistzeit = 60,
		Geistpause = 130,
		Geistdauer = 6,
		ErsterGeist = 8,
		Leuchten = 1,
		Ausfall = 8,
		Abstand = 9,
		Kegel = 32, -- so genau muss man auf ihn leuchten, Grad neben der Mitte
		Lichtweite = 52,
		AbstandEreignisse = 25, -- so viele Sekunden Ruhe nach jeder Gefahr, gilt auch für den Regisseur
		Tippdauer = 7,
		Tuerzahl = 2,
		Warnzeit = 1.8,
		Tueren = {
			{ 0, -20, false },
			{ 30, 5, true },
			{ 55, -20, false },
			{ 30, -45, true },
			{ 0, -70, false },
			{ 55, -70, false },
			{ -30, -45, true },
			{ -30, -105, true },
			{ 30, -105, true },
			{ -55, -70, false },
		},
		Fluchtweg = {
			{ -68, -45 },
			{ -57, -45 },
			{ -45, -45 },
			{ -34, -45 },
			{ -23, -45 },
			{ -22, -37 },
			{ -22, -28 },
			{ -12, -27 },
			{ 0, -26 },
			{ 0, -16 },
			{ 4, -7 },
			{ 5, 4 },
			{ 4, 13 },
			{ 0, 24 },
			{ 0, 31 },
		},
	},
	Karte = "Fabrik",
	Monster = "ChocoAlan",
	Ziel = 3, -- Sicherungen für einen Spieler, für mehr siehe Gruppe
	-- Mehr Spieler, mehr Aufgaben: die Zahlen gelten für 1, 2, 3 und 4 Spieler
	Gruppe = {
		Sicherungen = { 3, 4, 5, 6 }, -- höchstens 6, so viele Plätze hat der Kasten
		Tempo = { 1, 1, 1.02, 1.04 }, -- so viel schneller ist Alan, zu zweit genau wie allein
		Vorsprung = 9, -- so viel schneller rennt man mindestens als er, in jeder Phase und mit jeder Gruppe
		Suche = { 1, 1, 1.15, 1.3 }, -- so viel länger sucht er weiter
		Spinde = { 2, 2, 2, 3 }, -- an so vielen Spinden lauscht er dabei
		Rohrpause = { 1, 1, 0.9, 0.8 }, -- so viel kürzer ist die Pause zwischen zwei Sprüngen
	},
	Ruhe = 75, -- spätestens dann wacht das Monster auf
	Weckfund = 2, -- alternativ beim ersten Einsetzen oder nach Ruhe
	Klopfen = 1, -- gesicherte Rettungssekunden beim ersten Klopfen, weniger als die Hälfte von Rettung
	-- Ab der zweiten Runde gilt in jeder Nacht eine Karte (server/Besonderheit.luau)
	Besonderheit = {
		Karten = { "Echo", "Guss", "Lieferung" },
		-- kopf und ziel stehen so in der Aufgabenzeile
		Texte = {
			Echo = { kopf = "Heute Nacht · Echo im Blech", ziel = "Dosen klingen zweimal." },
			Guss = { kopf = "Heute Nacht · Expressguss", ziel = "Schlüssel nach 12 s" },
			Lieferung = { kopf = "Heute Nacht · Offene Lieferung", ziel = "Alle Zutaten auch außerhalb des Tresors" },
		},
		Ansage = 8, -- so viele ruhige Sekunden steht sie dort, genauso lange der Lieferschein
		Echopause = 3, -- so lange nach dem Aufprall klingt die Dose noch einmal
		Kuehlzeit = 12, -- beim Expressguss, sonst gilt Kuehlzeit weiter unten
	},
	Schichtzettel = { Dosen = 3 }, -- ab so vielen Würfen erwähnt er die Dosen
	Raumtipp = { Warten = 35, Dauer = 5 },
	-- Freiwillig nach einem Sieg, nur einstimmig (server/Nachrunde.luau): keine Raumtipps und
	-- am Tor nur so lange Ruhe vor Alan (1 bis 4 Spieler), sonst gilt Duo.Kurbel.Betaeubung
	Herausforderung = { Kurbelpause = { 4.5, 3, 3, 3 }, Ansage = 6 },
	Laermtipp = 4,
	Ausdauer = 12, -- Sekunden Rennen am Stück, auf der Flucht doppelt so lange
	Erholung = 1.2, -- so viele Sekunden Kraft kommen je Sekunde zurück
	Weiterrennen = 0.3, -- außer Atem: Ab diesem Anteil rennt man von selbst weiter
	Doppeltipp = 0.8, -- so lange nach dem Losrennen schaltet ein zweiter Druck es nicht wieder aus
	-- Kamera beim Rennen, Längen in Studs
	Wippen = {
		Hoch = 0.15,
		Seite = 0.11,
		Kippen = 1, -- Grad
		Sichtfeld = 8, -- so viele Grad geht der Blick auf
		Schrittlaenge = 8.5,
	},
	Lampen = 0.35, -- Anteil, der nach dem Strom noch leuchtet
	Stimmung = {
		Abstand = 60,
		Lampe = 0.7, -- Helligkeit einer Deckenlampe
		Licht = {
			Normal = { Farbe = { 237, 233, 224 }, Dunst = 0.27, Kontrast = 0.12 },
			Band = { Farbe = { 241, 222, 198 }, Dunst = 0.31, Kontrast = 0.14 },
			Warm = { Farbe = { 255, 216, 179 }, Dunst = 0.34, Kontrast = 0.13 },
			Kalt = { Farbe = { 182, 221, 255 }, Dunst = 0.46, Kontrast = 0.08 },
			Museum = { Farbe = { 246, 220, 206 }, Dunst = 0.31, Kontrast = 0.14 },
			Labor = { Farbe = { 214, 236, 214 }, Dunst = 0.33, Kontrast = 0.12 },
			Keller = { Farbe = { 236, 208, 176 }, Dunst = 0.42, Kontrast = 0.16 },
		},
	},
	Pause = 22, -- so lange kann man nach der Runde „Nochmal“ oder „Zur Lobby“ wählen
	Schritt = 13,
	Rennen = 26,
	Schleichen = 7,
	Reichweite = 36, -- so weit sieht er
	Spueren = 7, -- so nah bemerkt er euch auch hinter seinem Rücken
	Hoeren = 26, -- Rennen
	HoerenGehen = 8, -- normales Gehen, Schleichen ist lautlos
	Gedaechtnis = 3.5, -- so lange sucht es weiter
	Greifen = 4.5,
	Starren = 0.7, -- wie oft er erst starrt, statt gleich zu jagen
	Schrecksekunde = 2.6, -- so lange steht er da, nachdem er jemanden entdeckt hat, und kann nicht fangen
	SchreckAlarm = 1.3, -- auf der Flucht läuft er sofort weiter, kann aber so lange nicht fangen
	Gesehen = 0.6, -- wer sich so viele Sekunden nach dem letzten Blick versteckt, wird herausgezogen
	Naehe = 0.35, -- wie oft er dort streift, wo die Spieler sind (1 = immer)
	Anschleichen = 9, -- Tempo beim Starren, sobald man wegsieht
	Rohrpause = 80, -- Sekunden zwischen zwei Sprüngen durch die Rohre
	Leben = 3,
	Selbstfrei = 18, -- nach so vielen Sekunden wird eine Statue von selbst frei, das kostet ein Leben
	AlleStatuen = 4, -- sind alle Statuen, geht es schon so bald weiter
	Freischutz = 6, -- so lange kann Alan einen nach dem Befreien nicht sehen
	Abzug = 10, -- so lange geht Alan nach einem Fang weg und beachtet niemanden
	Anlauf = 12, -- dasselbe gleich nach dem Aufwachen
	Abstand = 45, -- so weit geht er dabei mindestens weg
	-- Taschenlampe: ein heller Kegel mit Schatten, dazu breites schwaches Streulicht ohne Schatten.
	-- Roblox-Lichter reichen höchstens 60 Studs
	Taschenlampe = {
		Kegel = { Winkel = 84, Weite = 60, Hell = 4.4 },
		Streulicht = { Winkel = 135, Weite = 30, Hell = 1.4 },
	},
	-- Batterie der Taschenlampe
	Batterie = {
		Haltbar = 180, -- Sekunden Licht mit einer Batterie
		Schwach = 25, -- ab so viel Prozent wird sie schwächer und die Anzeige erscheint
		Rest = 0.4, -- so hell bleibt sie, wenn sie leer ist (1 = voll)
		Voll = 90, -- darüber kann man keine neue einlegen
		Anzahl = 8, -- so viele liegen gleichzeitig herum
		Nachschub = 50, -- Sekunden, bis eine neue auftaucht
	},
	-- Blechdosen zum Ablenken
	Dosen = {
		Anzahl = 14, -- so viele liegen gleichzeitig herum
		Nachschub = 45, -- Sekunden, bis eine neue auftaucht
		Wurf = 62, -- Tempo beim Werfen
		Bogen = 13, -- wie steil sie nach oben fliegt
		Schwere = 60, -- je kleiner, desto weiter (Roblox normal: 196)
		Hoerweite = 110, -- so weit weg hört Alan den Aufprall
		Treffer = 3.4, -- so nah an ihm vorbei zählt als Treffer
		Betaeubung = 4, -- so lange ist er dann benommen
	},
	-- Nach dem Guss einmal pro Runde am Kessel aufziehen (server/Spieluhr.luau)
	Spieluhr = {
		Nach = 1.5, -- so lange nach dem Guss bleibt der Griff weg
		Zeit = 5, -- Sekunden, bis sie klappert
		Hoerweite = 150, -- so weit weg hört Alan sie, etwas weiter als eine Dose
	},
	-- Alan entkommen (server/Flucht.luau), alle Zeiten in Sekunden, alle Weiten in Studs
	Flucht = {
		Gitter = {
			Unten = 7, -- so lange hält es ihn auf
			Pause = 20, -- danach klemmt der Hebel so lange
			Luecke = 6.4, -- so hoch bleibt es offen: Spieler passen durch, Alan nicht
			Weite = 16, -- so nah muss man am Hebel sein
			Kopf = 3, -- steht Alan so nah darunter, kracht es ihm auf den Kopf
			Betaeubung = 4.5,
		},
		Dampf = {
			Dauer = 7,
			Pause = 25,
			Radius = 11,
			Weite = 12,
			Betaeubung = 4,
		},
		Griff = {
			Zeit = 3, -- so lange kann man sich losreißen, einmal in jedem Leben
			Kulanz = 0.4, -- für langsames Internet
			Betaeubung = 5,
			Schutz = 2.5, -- so lange kann er einen danach nicht sehen
		},
		Zaeh = 3, -- so lange nach dem Aufwachen haut ihn nichts wieder um
		Zeigen = 60, -- die Hebel haben nur einen Knopf, wenn Alan so nah ist
	},
	-- Herzklopfen und roter Pfeil, wenn Alan nah ist, alle Weiten in Studs
	Warnung = {
		Herzweite = 62, -- ab hier klopft das Herz
		Ringweite = 36, -- ab hier zeigt der Pfeil, woher er kommt
		Ganznah = 7,
		Eben = 5, -- so viel Höhe zählt noch als dieselbe Ebene
		Stockwerk = 9, -- ab hier ist er in einem anderen Stockwerk und der Ring bleibt weg
		Decke = 0.35, -- so stark klopft das Herz noch, wenn er im anderen Stockwerk ist
		Pause = { 1.15, 0.42 }, -- Sekunden zwischen zwei Schlägen, weit weg und ganz nah
		Laut = { 0.7, 1.6 },
		Verzerrt = 0.9, -- macht den Schlag am Handylautsprecher hörbar
		Rand = 0.55, -- so kräftig leuchtet der Bildrand höchstens
	},
	-- Luft anhalten im Spind, alle Zeiten in Sekunden
	Luft = {
		Vorrat = 4, -- so lange reicht die Luft
		Reaktion = 1.3, -- so viel Zeit bleibt, den Knopf zu drücken
		Lauschen = { 2.4, 3.8 }, -- so lange steht er vor dem Spind, immer kürzer als der Vorrat
	},
	-- Der Regisseur, alle Zeiten in Sekunden
	Regie = {
		Ruhe = { 45, 70 }, -- Pause nach einem Höhepunkt
		Aufbau = { 25, 40 }, -- Pause zwischen Vorbote und Höhepunkt
		NachJagd = { 30, 45 }, -- Pause nach einer Jagd
		Vorlauf = { Stille = 2.5, Kontrolle = 8, Rohrbruch = 4 }, -- Vorwarnung
		ErstesMal = 1.6, -- beim ersten Mal in der Runde ist die Vorwarnung so viel länger
		Stille = 5, -- so lange lauscht er
		ZuSchnell = 7.5, -- ab diesem Tempo hört er euch in der Stille (Gehen ist 13)
		-- Alan antwortet falsch: Ein schon gezeigter Satz kommt abgebrochen aus einem Rohr zurück
		Rohrruf = {
			Ruf = 1, -- nur dieser Ruf aus Duo.Rufe, nie Hilfe oder eine Warnung
			Solo = "Eine Nacht. Gutes Geld.", -- allein, sobald man die Stellenanzeige im Vorspann gelesen hat
			Pause = 8, -- so lange nach dem echten Ruf kommt frühestens der falsche
			Dauer = 6,
			Sichtbar = 4, -- so lange steht der Untertitel da
			Anteil = 0.7, -- so viel vom Satz ist zu lesen, dann bricht er ab
			Weite = 14, -- so weit neben euch steckt das Rohr in der Decke
		},
	},
	-- Zusammenspielen, alle Zeiten in Sekunden, alle Weiten in Studs
	Duo = {
		Rufe = {
			{ text = "Komm her!", laut = true }, -- laut: Alan hört es auch
			{ text = "Alan ist hier!", laut = false },
			{ text = "Hilfe!", laut = true },
			{ text = "Hab was gefunden!", laut = false },
		},
		RufVorrat = 4, -- so viele Rufe gehen schnell hintereinander
		RufPause = 2.5, -- so lange dauert es, bis ein Ruf nachwächst
		RufHoerweite = 60, -- so weit weg hört Alan laute Rufe
		LaermPause = 10, -- so lange lockt derselbe Spieler ihn nicht noch einmal an
		Zeichen = { "Hase", "Ei", "Mond", "Schluessel", "Auge", "Herz" }, -- Bilder für den Tresor
		Reihe = {
			Pause = 2, -- so lange nach einer Bildreihe nimmt der Server keine neue von derselben Person an
			Merken = 45, -- so lange stehen die vier Bilder am Tresor
		},
		-- Das schwere Rolltor im Treppenhaus
		Tor = {
			Hoehe = 7, -- so hoch hält man es: Spieler passen durch, Alan nicht
			Einrasten = 9, -- so lange muss man allein halten, dann bleibt es kurz oben
			Offenzeit = 12, -- so lange bleibt es dann oben
			Quietschen = 2.5, -- danach hört Alan die Kette
			Hoerweite = 90,
			Zuflucht = 20, -- so lange ist man hinter dem geschlossenen Tor sicher, dann springt es auf
		},
		-- Tresor im Büro, die Bilder dazu stehen auf der Tafel im Labor
		Tresor = {
			Sperre = 5, -- so lange geht nach einem falschen Code nichts
			Hoerweite = 120, -- so weit weg hört Alan das Schrillen
			Breite = 5, -- Maße aus karte/duo.luau: Tür und Tiefe des Fachs
			Fach = 2,
		},
		-- Kurbeln am Haupttor, die Zahlen gelten für 1, 2, 3 und 4 Spieler
		Kurbel = {
			Zeit = { 3.2, 7, 9, 10 }, -- so lange braucht einer allein, zwei zugleich halb so lange
			Betaeubung = { 4.5, 5.5, 6.5, 7 }, -- so lange hält Alan sich nach dem Aufschließen die Ohren zu
			Randdauer = 4,
			Hub = 4, -- so weit hebt sich das Tor beim Kurbeln, durch kommt man erst am Ende
		},
		TafelWeite = 24, -- so nah muss man an der Tafel stehen, um die Bilder zu sehen
	},
	Rettung = 3,
	Start = "Nimm eine Taschenlampe am Empfang",
	Suche = "Sicherungen finden",
	Kammer = "Die letzte liegt hinter dem Rolltor im Treppenhaus",
	Auftrag = "Zum Kasten an der Ostwand im Stromraum",
	Ende = "Geschafft! Ihr seid aus der Fabrik entkommen.",
	Zutaten = { "Kakao", "Milch", "Zucker" },
	Orte = { Kakao = "Lager / Packhalle", Milch = "Kühlraum / Keller", Zucker = "Formenraum / Labor" },
	Tresorort = "Tresor im Büro",
	Farben = { Kakao = { 150, 80, 40 }, Milch = { 174, 222, 255 }, Zucker = { 255, 238, 170 } },
	Kuehlzeit = 25,
	Kurbeltext = "ALARM • An die Kurbeln neben dem Tor!",
	Ziele = {
		Kuehlen = "Guss kühlt ab • Zur Presse im Formenraum",
		Schluessel = "Goldenen Schlüssel an der Presse nehmen",
		Flucht = "ALARM • Mit dem Schlüssel zum Haupttor im Empfang!",
		Tor = "Durchs offene Tor auf den Vorplatz!",
	},
	Tempo = {
		-- Streife und Jagd. Gehen ist 13, Rennen 26
		Strom = { 8, 12 },
		Rezept = { 8.5, 12.5 },
		Kuehlen = { 9, 13 },
		Schluessel = { 9, 13 },
		Flucht = { 11, 14.5 },
		Tor = { 11, 14.5 },
	},
	Verloren = "Alle sind zu Schokolade geworden.",
}
