-- Alle Zahlen zum Prototyp von Nacht 3 (Ankunft, Kunst, Pause, Mathe). X ist Osten, Y oben, Z Süden.
return {
	Roan = {
		-- Nummer von figuren/roan/Roan_Bewegt.glb bei Roblox. 0 = noch nicht hochgeladen: Dann steht die Ersatzfigur da
		Modell = 0,
		Hoch = 7.9,
		Streife = 5.5,
		Suche = 9,
		Jagd = 13.4, -- wer geht, schafft 13: Wer sofort losläuft, entkommt. Wer zögert, nicht
		JagdHoechstens = 12,
		Verloren = 3.5, -- so lange sucht er noch, wenn er niemanden mehr sieht
		Weiss = 3, -- nach einem falschen Bild weiß er so lange genau, wo man ist
		Sicht = 28, -- die eigene Lampe reicht weiter: Man sieht ihn zuerst
		Nah = 7, -- so nah merkt er auch, wer hinter ihm steht
		Merken = 1,
		Griff = 4.5,
		Blind = 6, -- nach Jagd und Fang schaut er so lange niemanden an
		Schutz = 5, -- wer aus der Tafel kommt, ist so lange sicher
		LockWeite = 40,
	},
	Oben = 18, -- Boden des oberen Flurs
	-- Der Flur läuft im Viereck um den Hof. Innen ist die Hofwand, darauf geht Roan seine Runde
	Flur = { Innen = 20.5, Aussen = 33, WegX = 28, WegZ = 25 },
	-- Acht Rolltafeln vor der Hofwand, zwei je Seite
	Tafel = { Weit = 21.9, Seite = 6.5, Mitte = 22.9, Breite = 4.6, Hoehe = 3.7, Griff = 8 },
	Mathe = {
		-- Aufgaben je Nacht und falsche Bilder je Suche für 1, 2, 3 und 4 Spieler
		Runden = { 5, 6, 6, 6 },
		Falsch = { 1, 1, 2, 2 },
		Mindestens = 1.3, -- schneller malt niemand. Der Server misst ab „Malen“
		Gong = 2.5, -- so lange steht das richtige Bild, dann wiederholt sich der Flur
		Verlust = 60, -- höchstens so oft geht durch Erwischtwerden eine Runde verloren. Falsch gemalt kostet immer eine
		Strichmann = 12,
		Kreide = 1, -- bekommt jeder nach einer geschafften Runde
	},
	-- Einer schiebt den Wagen, der andere sieht die roten Fallen davor
	Wagen = {
		Lang = 92, -- Studs durch den Flur bis zum Ziel
		Tempo = 5,
		Hinten = 4.2, -- hier steht, wer schiebt
		Nah = 3,
		Fallen = { 24, 49, 74 },
		Vorn = 3.4, -- so weit vor der Falle bleibt er hängen
		Zurueck = 7,
		Wischen = 2,
	},
	-- Einer klopft in der Tafel, der andere hört, wo, und malt dort die Brücke
	Gang = { Klopfen = 18, Nach = 4, Hoerbar = 3.5, Tuer = 40, Laerm = 0.35, Ruhe = 25, Belagert = 16 },
	-- Einer hält dem Blick stand, der andere wirft
	Auge = {
		Hoch = 27.9,
		Wand = 20.35,
		Weit = 22, -- so nah muss der Mutige heran
		Oeffnen = 0.9,
		Bleibt = 0.6,
		Allein = { 5.5, 2.4 }, -- allein gehen sie von selbst auf: Takt, davon offen
		Wurf = 1.1, -- Pause zwischen zwei Würfen
		Reichweite = 45,
		Treffer = 1.7,
		Flug = 60,
		Laerm = 7, -- starrt man so lange, hört Roan es
	},
	Schreck = { Erster = { 25, 40 }, Danach = { 45, 70 }, Aufbau = 6, Dauer = 11, JeRunde = 3 },
	Pause = {
		Dauer = 55,
		-- Kiste auf einem Spind: Einer macht die Räuberleiter, der andere holt sie
		Kisten = { { -31.3, 18.6 }, { -31.3, -12.2 }, { -2.6, -31.3 }, { 31.3, 2.6 } },
		KisteHoch = 7.9,
		Leiter = 12,
		Ruetteln = 5,
		Nah = 3,
		Stueck = 2,
		-- Kreide auf dem Boden im Flur unten. Die Treppe ist gleich neben Klasse 1a, der Rest ist Umweg
		Orte = { { -27, 12 }, { -27, -10 }, { -27, -27 }, { 0, -27 }, { 27, -27 }, { 27, 12 }, { 8, 27 }, { -12, 27 } },
	},
	-- Wer erwischt wird, steht in der Kreidewelt: Brücke malen, hinübergehen, hinaus
	Strafe = {
		Start = 4,
		Tafel = 13,
		Loch = { 22, 32 },
		Fenster = 42,
		Wand = { -8, 48 },
		Bruecke = 20,
		Befreien = 3, -- so lange wischt ein Freund
	},
	Warnung = { Ringweite = 30, Ganznah = 6, Stockwerk = 12, Eben = 5 }, -- wie in der Fabrik, siehe shared/Naehe.luau
	Film = { Lang = 48, Kurz = 6, Kunst = 8, Kreidewelt = 6 },
	Warten = 12, -- höchstens so lange wartet der Anfang auf ein langsames Handy
}
