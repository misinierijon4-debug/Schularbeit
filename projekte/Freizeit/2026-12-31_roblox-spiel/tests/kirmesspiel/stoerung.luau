-- Gefälschte Nachrichten, Aussteiger in jedem Abschnitt, Nachzügler, leerer Server und noch eine Runde.
-- Start: lune run tests/kirmesspiel/stoerung
local r = require("@lune/roblox")
local Welt = require("./welt")
local Spieler = require("./spieler")
local V = r.Vector3.new

-- 1. Unfug in jedem Abschnitt: kein Fehler, keine Wirkung
do
	local s = Welt.neu({ "Eins", "Zwei" }, {
		saat = 3,
		tausch = function()
			return false, 0.1 -- Eins wird gefragt und lehnt ab
		end,
	})
	local WERTE = {
		"niemand",
		"s:Zwei",
		"s:Eins",
		"b:1",
		0 / 0,
		math.huge,
		-1,
		{},
		{ id = "niemand" },
		V(0, 0, -1),
		V(0 / 0, 0, 0),
		V(0, 900, 0),
		V(0, 0, 0),
		true,
	}
	local phasen, erster = {}, nil
	local zwei = s.leute[2]
	s.laufe(600, function()
		local phase = s.a("Phase")
		phasen[phase or "?"] = true
		for _, name in { "Wurf", "Trick", "Stimme", "Nochmal", "Maske", "Gibtsnicht" } do
			s.sage(zwei, name, nil)
			for _, wert in WERTE do
				s.sage(zwei, name, wert)
			end
		end
		if phase == "Fahrt" then
			assert(s.a("Treffer") == 0 and (zwei:GetAttribute("Baelle") or 0) == 0, "Treffer ohne Ball")
		end
		erster = erster or s.runde.geheim()
		return phase == "Ende"
	end)
	assert(erster == "niemand", "Zwei hat sich die Maske genommen")
	assert(phasen.Ende and phasen.Anklage and not s.a("Gut"))
	for _, g in s.post do
		if g.name == "Rolle" then
			assert(g.daten.tricks == 0)
		end
	end
	-- Würfe von außerhalb, nach hinten und im Dauerfeuer
	s.laufe(4)
	s.sage(zwei, "Nochmal")
	s.laufe(600, function()
		s.sage(s.leute[1], "Weiter")
		s.sage(zwei, "Weiter")
		for _, p in s.leute do
			s.setze(p, V(50, 3, 33), V(0, 0, -1))
		end
		return (zwei:GetAttribute("Baelle") or 0) == 3
	end)
	assert(s.a("Runde") == 2 and s.a("Phase") == "Fahrt", "Die zweite Runde läuft")
	s.setze(zwei, V(50, 3, 70), V(0, 0, -1))
	s.sage(zwei, "Wurf", V(0, 0, -1))
	assert(zwei:GetAttribute("Baelle") == 3, "Von außerhalb darf niemand werfen")
	s.setze(zwei, V(50, 3, 33), V(0, 0, 1))
	s.sage(zwei, "Wurf", V(0, 0, -1))
	assert(zwei:GetAttribute("Baelle") == 3, "Nach hinten wirft niemand")
	s.setze(zwei, V(50, 3, 33), V(0, 0, -1))
	for _ = 1, 20 do
		s.sage(zwei, "Wurf", V(0, 0, -1))
	end
	assert(zwei:GetAttribute("Baelle") == 2, "Ein Wurf nach dem anderen")
end

-- 2. Jemand geht, in jedem Abschnitt einmal. Auch der Getauschte
local function neue(anzahl, saat, tausch)
	local s = Welt.neu(
		{ table.unpack({ "Eins", "Zwei", "Drei", "Vier" }, 1, anzahl) },
		{ saat = saat, tausch = tausch }
	)
	local bots = {}
	for nr, p in s.leute do
		bots[nr] = Spieler.neu(s, p, { nr = nr, zufall = Welt.zufall(saat + nr), ueberspringt = true, stoert = false })
	end
	return s, bots
end
for _, wann in { "Ankunft", "Einlass", "Fahrt", "Tausch", "Zelt", "Anklage", "Urteil" } do
	local s, bots = neue(3, 11, function()
		return false, 0.1
	end)
	local weg = false
	Spieler.spiele(s, bots, 900, function(phase)
		local jetzt = wann == "Tausch" and s.runde.geheim() == "s:Eins" or phase == wann
		if jetzt and not weg then
			weg = true
			s.geht(s.leute[1])
		end
	end)
	assert(weg and #s.leute == 2, wann)
	if wann == "Tausch" then
		-- Sein Bild steht weiter zur Wahl, sonst wäre die richtige Antwort verschwunden
		local da = false
		for _, g in s.post do
			if g.name == "Anklage" then
				for _, v in g.daten.liste do
					da = da or v.id == "s:Eins"
				end
			end
		end
		assert(da, "Der gegangene Hasan fehlt auf den Bildern")
	end
end
-- 3. Nachzügler mitten in der Fahrt, danach gehen alle, dann kommt jemand Neues
do
	local s, bots = neue(1, 23)
	local dazu
	Spieler.spiele(s, bots, 900, function(phase)
		if phase == "Fahrt" and not dazu then
			dazu = s.kommt("Spaet")
			s.welt.dienste.Players.PlayerAdded.feuere(dazu)
		end
	end)
	assert(s.a("Phase") == "Ende")
	s.geht(s.leute[2])
	s.geht(s.leute[1])
	s.laufe(3)
	s.kommt("Neu")
	s.laufe(2)
	assert(s.a("Runde") == 2 and s.a("Phase") == "Ankunft", "Ein leerer Server beginnt neu")
end
print("Unfug, Aussteiger in 7 Abschnitten, Nachzügler und leerer Server: Die Runde läuft immer weiter.")
