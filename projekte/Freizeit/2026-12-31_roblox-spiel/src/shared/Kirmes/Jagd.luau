-- Alle Zahlen zur Jagd auf Hasans Kirmes (plan-hasan-show.md, Schritt 1). Studs, Sekunden, Studs je Sekunde.
-- Listen mit vier Werten gelten für 1 bis 4 Spieler. Orte sind { x, z } in der Karte.
return {
	SCHRITT = 13,
	RENNEN = 24,
	AUSDAUER = 11, -- Sekunden Rennen am Stück
	ERHOLUNG = 1.5, -- so viele Sekunden Kraft kommen je Sekunde zurück
	WEITER = 0.25, -- außer Atem: Ab diesem Anteil kann man wieder rennen

	-- Bälle liegen auf der ganzen Kirmes. Genug davon in den Korb, dann geht die Wurfbude auf. Oder man wirft sie auf Hasan
	BALL = {
		ziel = { 5, 7, 9, 10 },
		tragen = 2,
		mehr = 3, -- so viele liegen mehr da, als der Korb noch braucht
		nah = 6.5,
		tempo = 62,
		bogen = 9,
		schwere = 60,
		treffer = 3.6, -- so nah an seiner Mitte vorbei zählt als Treffer
		pause = 0.45,
		hoerweite = 70, -- so weit weg hört Hasan einen Ball aufschlagen
	},
	KORB = { ort = { 58, 31.6 }, nah = 7 },

	KARTE = {
		erste = { 34, 44 }, -- Sekunden nach dem Film
		pause = { 20, 30 }, -- zwischen zwei Karten
		pauseAllein = 1.5, -- so viel länger, wenn man allein ist
		dauer = 40,
		sperre = 6, -- so lange kann der Beschenkte sie nicht zurückgeben
		nah = 8, -- so nah muss man zum Weitergeben heran
		vorsprung = { 34, 50 }, -- so weit weg taucht Hasan auf
	},
	HASAN = {
		streife = { 8, 8, 8.2, 8.4 },
		jagd = { 14.4, 15.1, 15.8, 16 },
		flucht = { 14.8, 16.5, 16.8, 17 },
		sicht = 40,
		spueren = 7,
		hoeren = 30, -- wer rennt
		hoerenGehen = 8,
		greifen = 4.3,
		schreck = 2.2, -- so lange steht er nach dem Entdecken und kann nicht greifen
		gedaechtnis = 4, -- so lange sucht er am letzten Ort weiter
		jagdEnde = { 17, 25, 25, 25 }, -- länger dauert keine Jagd
		ruhe = { 9, 14 }, -- danach
		pausen = { 1.4, 1.3, 1, 1 }, -- so viel länger bei kleinen Gruppen
		benommen = 4,
		zaeh = 3,
		gesehen = 0.7, -- wer sich so kurz nach seinem letzten Blick versteckt, wird herausgezogen
		abschneiden = 7, -- nach so vielen Sekunden Jagd kommt er von vorn statt von hinten
		kreis = 9, -- so nah an der eigenen alten Spur vorbei zählt als Kreis
		stille = 17, -- passiert so lange nichts, tut er etwas
	},
	VERSTECK = { nah = 6, ende = 20, warnung = 15, sperre = 15 },
	FANG = {
		retten = 3, -- so lange hält der Freund den Knopf
		nah = 8,
		selbst = 20, -- dann kommt man von allein frei
		allein = 4, -- sind alle gefangen, geht es schon so bald weiter
		leben = 3, -- für die ganze Gruppe: Eins ist weg, wenn alle zugleich gefangen sind
		schutz = 5,
		klappern = 3, -- Pause zwischen zwei Klapperern
		buehne = { 58, -62 },
	},
	FLUCHT = {
		automat = { 0, -43 }, -- Kassenautomat am Riesenrad: Hier kommt der Chip hinein, am anderen Ende der Kirmes
		nah = 8,
		tor = { 0, 72 },
		oeffnen = 12, -- so lange braucht das Tor, sobald der Chip drin ist
		draussen = 75, -- ab diesem Z ist man gerettet
		warten = 50, -- so lange bleibt es offen
	},
}
