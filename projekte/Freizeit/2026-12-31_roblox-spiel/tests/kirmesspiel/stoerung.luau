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
		reihe = { "Masken", "Rad", "Zucker" },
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
		s.setze(s.leute[1], V(58, 3, 40), V(0, 0, -1))
		s.setze(zwei, V(50, 3, 33), V(0, 0, -1))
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

-- Glücksrad und Zuckermaschine: von fern, mit dem Rücken dazu, ohne Zucker oder ohne Hinterherrühren passiert nichts
do
	local Zahlen = Welt.neu({ "Eins" }).welt.lade("src/shared/Kirmes/Zahlen")
	local function beginne(reihe)
		local s = Welt.neu({ "Eins" }, { saat = 8, reihe = reihe })
		s.laufe(200, function()
			s.sage(s.leute[1], "Weiter")
			s.setze(s.leute[1], V(54, 3, 40), V(0, 0, -1))
			return s.a("Phase") == "Fahrt"
		end)
		return s, s.leute[1], s.welt.lade("src/shared/Kirmes/Bahn")
	end
	local s, p = beginne({ "Rad", "Masken", "Zucker" })
	local am = V(Zahlen.RAD.ort[1], 3, Zahlen.RAD.ort[2] - 4)
	local function dreht(ort, blick)
		s.setze(p, ort, blick)
		s.sage(p, "Drehen", true)
		s.laufe(0.5)
		return s.a("RadDreht")
	end
	assert(not dreht(V(66, 3, 40), V(0, 0, 1)), "Das Rad dreht sich von fern")
	assert(not dreht(am, V(0, 0, -1)), "Das Rad dreht sich hinter dem Rücken")
	assert(dreht(am, V(0, 0, 1)), "Das Rad dreht sich nicht")
	s.setze(p, V(66, 3, 40), V(0, 0, 1))
	s.laufe(3)
	assert(not s.a("RadDreht"), "Wer weggeht, lässt los")

	local bahn
	s, p, bahn = beginne({ "Zucker", "Masken", "Rad" })
	local K = Zahlen.ZUCKER
	am = V(K.ort[1], 3, K.ort[2] + 4)
	local function ruehre(ort, blick, daneben)
		s.setze(p, ort, blick)
		s.laufe(3, function()
			s.sage(p, "Ruehren", bahn.licht(s.welt.zeit - s.a("LichtSeit")) + daneben)
		end)
		return s.a("Treffer")
	end
	assert(ruehre(am, V(0, 0, -1), 0) == 0, "Ohne Zucker kocht nichts")
	s.laufe(20, function() -- einen Sack holen und bringen
		if s.a("Saecke") >= 1 then
			return true
		end
		for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
			if x:GetAttribute("Sack") and not p:GetAttribute("Sack") then
				s.setze(p, x:GetAttribute("Ort") + V(0, 3, 2), V(0, 0, -1))
				return false
			end
		end
		s.setze(p, am, V(0, 0, -1))
		return false
	end)
	assert(s.a("Saecke") == 1 and not p:GetAttribute("Sack"), "Der Sack kommt an")
	assert(ruehre(V(50, 3, 40), V(0, 0, -1), 0) == 0, "Von fern rührt niemand")
	assert(ruehre(am, V(0, 0, -1), 180) == 0, "Danebengerührt zählt nicht")
	assert(ruehre(am, V(0, 0, -1), 0) > 5, "Richtig gerührt zählt")
	for _ = 1, 5 do
		ruehre(am, V(0, 0, -1), 0)
		assert(
			s.a("Station") == "Zucker" and s.a("Treffer") <= 50,
			`Mit halbem Zucker wird es nicht fertig: {s.a("Phase")} {s.a("Station")} {s.a("Treffer")} {s.a("Saecke")}/{s.a(
				"SaeckeZiel"
			)}`
		)
	end
end

-- Zu zweit: Wer gerade gedreht hat, darf nicht gleich noch einmal. Rufen geht nur vor der Tafel, und wer festgehalten wird, kann nur rufen
do
	local s = Welt.neu({ "Eins", "Zwei" }, { saat = 12, reihe = { "Rad", "Zucker", "Masken" } })
	local eins, zwei = s.leute[1], s.leute[2]
	local R = s.welt.lade("src/shared/Kirmes/Zahlen").RAD
	local Bahn = s.welt.lade("src/shared/Kirmes/Bahn")
	local am = V(R.ort[1], 3, R.ort[2] - 4)
	s.laufe(200, function()
		for _, p in s.leute do
			s.sage(p, "Weiter")
			s.setze(p, V(54, 3, 40), V(0, 0, -1))
		end
		return s.a("Phase") == "Fahrt"
	end)
	local function rufe()
		local n = 0
		for _, g in s.post do
			n += g.name == "Ruf" and g.p == eins and 1 or 0
		end
		return n
	end
	local function tafel()
		for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
			if x:GetAttribute("Bildtafel") then
				return x
			end
		end
		return nil
	end
	for _, wert in { 3, 0, 7, 1.5, 0 / 0, "3", {} } do
		s.sage(zwei, "Ruf", wert)
	end
	s.laufe(0.2)
	assert(rufe() == 0, "Von fern ruft niemand")
	assert(tafel():GetAttribute("Bilder") == "", "Das Bild ist von fern zu sehen")
	s.setze(eins, am, V(0, 0, 1))
	s.setze(zwei, tafel():GetAttribute("Ort") + V(3, 3, 0), V(-1, 0, 0))
	s.laufe(0.3)
	local soll = tonumber(string.match(tafel():GetAttribute("Bilder"), "1:(%d)"))
	for _, wert in { 0, 7, 1.5, 0 / 0, "3", {} } do
		s.sage(zwei, "Ruf", wert)
	end
	s.laufe(0.2)
	assert(soll and rufe() == 0, "Unfug wird gerufen")
	s.sage(zwei, "Ruf", soll)
	s.laufe(0.2)
	assert(rufe() == 1, `Der Ruf kommt nicht an: {rufe()} {soll} {s.a("Phase")}`)
	-- Eins dreht, bis das Bild stimmt
	local ab = s.welt.zeit
	s.sage(eins, "Drehen", true)
	s.laufe(20, function()
		s.setze(eins, am, V(0, 0, 1))
		local w = s.a("RadWinkel") + R.tempo ^ 2 / (2 * R.bremse)
		if s.welt.zeit > ab + 1.5 and Bahn.abstand(w % 360, -(soll - 1) * 60) < 8 then
			s.sage(eins, "Drehen", false)
		end
		return s.a("Treffer") == 1
	end)
	assert(s.a("Treffer") == 1 and s.a("Pause") == "Eins", `Kein Rollentausch: {s.a("Treffer")} {s.a("Pause")}`)
	s.sage(eins, "Drehen", true)
	s.laufe(0.5)
	assert(not s.a("RadDreht"), "Eins dreht zweimal hintereinander")
	s.setze(zwei, am, V(0, 0, 1))
	s.sage(zwei, "Drehen", true)
	s.laufe(0.5)
	assert(s.a("RadDreht"), "Zwei darf jetzt drehen")
	-- Beide schauen weg: Hasan hält einen fest, der andere befreit ihn nicht
	s.setze(eins, V(36, 3, 36), V(-1, 0, 0))
	s.setze(zwei, V(74, 3, 45), V(1, 0, 0))
	local wer
	s.laufe(60, function()
		wer = eins:GetAttribute("Gefangen") and eins or zwei:GetAttribute("Gefangen") and zwei
		return wer ~= nil and wer ~= false
	end)
	assert(wer and wer.Character.PrimaryPart.Anchored, "Hasan hält niemanden fest")
	s.sage(wer, "Hilfe")
	assert(wer:GetAttribute("Ruft"), "Der Hilferuf kommt nicht an")
	s.laufe(16, function()
		return not wer:GetAttribute("Gefangen")
	end)
	assert(not wer:GetAttribute("Gefangen") and not wer.Character.PrimaryPart.Anchored, "Er hält für immer fest")
	-- Und wenn der andere geht, ist der Gefangene sofort frei und die Tafel zeigt alles
	s.laufe(60, function()
		wer = eins:GetAttribute("Gefangen") and eins or zwei:GetAttribute("Gefangen") and zwei
		return wer ~= nil and wer ~= false
	end)
	assert(wer, "Kein zweiter Griff")
	s.geht(wer == eins and zwei or eins)
	s.laufe(0.5)
	assert(not wer:GetAttribute("Gefangen"), "Allein festgehalten")
	assert(#string.split(tafel():GetAttribute("Bilder"), ",") == 4, "Allein muss die Tafel alle Bilder zeigen")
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
