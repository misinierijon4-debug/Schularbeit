-- Die Spieluhr am Kessel: erst nach dem Guss, einmal pro Runde, klappert nach fünf Sekunden und lockt nur einen freien Alan.
-- Mit dem echten Runde.luau, dem echten Alan und dem echten Bildschirm-Code.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local neuesSpiel = require("./spielrunde")
local V = r.Vector3.new
local uhr = cfg.Spieluhr
assert(uhr.Zeit == 5)

local function spiel(anzahl)
	local s = neuesSpiel(anzahl, function(welt)
		local karten = welt.lade("src/server/Besonderheit")
		karten.ziehe = function() end
		karten.ist = function()
			return false
		end
	end)
	s.kessel = s.karte.Kessel
	s.griff = s.kessel.ProximityPrompt
	s.echos = {}
	local monster = s.welt.lade("src/server/Monster")
	local echo = monster.echo
	monster.echo = function(ort)
		table.insert(s.echos, { ort = ort, zeit = s.welt.zeit })
		echo(ort)
	end
	function s.post(name)
		local zahl = 0
		for _, g in s.welt.gesendet do
			zahl += g.name == name and 1 or 0
		end
		return zahl
	end
	function s.auf(hoehe)
		s.benutze(s.kessel, 0, hoehe or 17)
	end
	-- Bis zum vollen Kessel
	function s.guss()
		while s.phase() ~= "Rezept" do
			local fund = s.funde("Sicherung")[1]
			if fund then
				s.benutze(fund)
			end
			s.benutze(s.karte.Sicherungskasten, -3)
			s.laufe(0.1)
		end
		assert(s.griff.ActionText == "Zutaten einfüllen" and not s.kessel:GetAttribute("Spieluhr"))
		local vorher = s.post("Spieluhr")
		-- Zu zweit und mehr liegt eine Zutat im Tresor, deshalb hier nur allein
		for _, name in cfg.Zutaten do
			s.auf() -- zu früh: Es fehlt noch etwas, also auch keine Spieluhr
			s.benutze(s.funde(name)[1])
		end
		assert(s.post("Spieluhr") == vorher)
		s.auf()
		assert(s.phase() == "Kuehlen")
	end
	function s.verliere()
		for i, p in s.leute do
			p:SetAttribute("Leben", 1)
			p.Character.PrimaryPart.CFrame = r.CFrame.new(60 * i, 3, -120)
			s.fange(p, "Welle")
		end
		assert(s.phase() == "Verloren")
	end
	return s
end

-- Eine ganze Runde: nicht aus Versehen, nicht von unten, einmal, nach fünf Sekunden
do
	local s = spiel(1)
	s.guss()
	s.auf() -- wer nach dem Guss gleich weiterdrückt, zieht sie nicht auf
	assert(s.post("Spieluhr") == 0 and not s.kessel:GetAttribute("Spieluhr"))
	s.laufe(uhr.Nach + 0.1)
	assert(s.kessel:GetAttribute("Spieluhr") and s.griff.ActionText == "Spieluhr aufziehen")
	s.auf(3)
	assert(s.post("Spieluhr") == 0, "Von unten geht es nicht")
	s.auf()
	local seit, krach = s.welt.zeit, s.krach
	assert(s.post("Spieluhr") == 1 and not s.kessel:GetAttribute("Spieluhr"))
	s.laufe(uhr.Zeit - 0.2)
	assert(#s.echos == 0 and s.post("Spieluhrwerk") == 0, "Sie klappert zu früh")
	s.laufe(0.4)
	assert(#s.echos == 1 and s.post("Spieluhrwerk") == 1)
	assert(s.echos[1].ort == s.kessel.Position and math.abs(s.echos[1].zeit - seit - uhr.Zeit) < 0.1)
	assert(s.krach == krach, "Die Spieluhr darf kein gemerkter Lärm sein")
	for _ = 1, 5 do
		s.auf()
		s.laufe(uhr.Zeit + 1)
	end
	assert(#s.echos == 1 and s.post("Spieluhr") == 1, "Zweimal in einer Runde")
	-- Neustart: Der Griff ist wieder zum Einfüllen da, und die Uhr geht wieder einmal
	s.verliere()
	s.laufe(cfg.Pause + 1)
	assert(s.phase() == "Ankommen")
	s.guss()
	s.laufe(uhr.Nach + 0.1)
	s.auf()
	s.laufe(uhr.Zeit + 0.2)
	assert(#s.echos == 2)
end
-- Ende der Runde, solange sie tickt oder gleich nach dem Guss: Nichts klingt nach, auch nicht in der neuen Runde
for _, aufgezogen in { true, false } do
	local s = spiel(1)
	s.guss()
	if aufgezogen then
		s.laufe(uhr.Nach + 0.1)
		s.auf()
		s.laufe(2)
	end
	s.verliere()
	s.laufe(cfg.Pause + 8)
	assert(#s.echos == 0 and s.post("Spieluhrwerk") == 0, "Eine alte Spieluhr klappert")
	assert(not s.kessel:GetAttribute("Spieluhr") and s.griff.ActionText == "Zutaten einfüllen")
end
-- Alan ist zu weit weg: Sie klappert, aber er hört nichts
do
	local s = spiel(1)
	s.guss()
	s.laufe(uhr.Nach + 0.1)
	s.auf()
	s.laufe(uhr.Zeit - 0.1)
	local alan = s.welt.workspace.ChocoAlan
	alan.PrimaryPart.CFrame = r.CFrame.new(uhr.Hoerweite + 60, 3, -100)
	s.laufe(0.3)
	assert(#s.echos == 0 and s.post("Spieluhrwerk") == 1)
end

------------------------------------------------------------------ Der echte Alan
-- Liefert, wie nah er der Spieluhr kommt. vorbereiten bekommt eine Funktion, die sie aufzieht
local function alan(vorbereiten, dauer)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
	local monster, spieluhr = welt.lade("src/server/Monster"), welt.lade("src/server/Spieluhr")
	local ereignisse = welt.lade("src/server/Ereignisse")
	ereignisse.sende = function() end
	monster.anpassen(1)
	local kessel = welt.neu("Part", { CFrame = r.CFrame.new(60, 3, 60) })
	spieluhr.start({ kessel = kessel })
	spieluhr.runde()
	spieluhr.gegossen()
	local p = welt.spieler("A", 0, -30)
	p:SetAttribute("Schutz", 1e9)
	local modell = monster.start(start, { start }, function()
		return true
	end, function() end, function() end, function()
		return "Kuehlen"
	end, V(500, 0, 0))
	spieluhr.schritt(0, modell)
	welt.laufe(2)
	vorbereiten(welt, monster, p, modell, function()
		assert(kessel:GetAttribute("Spieluhr"))
		spieluhr.ziehe(p, "Kuehlen")
		assert(not kessel:GetAttribute("Spieluhr"))
	end)
	local nahe = math.huge
	welt.laufe(dauer, function()
		nahe = math.min(nahe, ((modell.PrimaryPart.Position - kessel.Position) * V(1, 0, 1)).Magnitude)
		return false
	end)
	return nahe
end
local function jage(welt, p, modell, dauer, bisJagd)
	welt.laufe(dauer, function()
		p.Character.PrimaryPart.CFrame = r.CFrame.new(modell.PrimaryPart.Position + V(0, 0, -16))
		return bisJagd and modell:GetAttribute("Zustand") == "Jagd"
	end)
	assert(modell:GetAttribute("Zustand") == "Jagd", "Er jagt nicht")
end
assert(alan(function(_, _, _, _, zieh)
	zieh()
end, 22) < 5, "Ein freier Alan geht nicht zur Spieluhr")
-- Während einer Jagd aufgezogen: Er bleibt dran, und danach holt er es nicht nach
assert(alan(function(welt, _, p, modell, zieh)
	p:SetAttribute("Schutz", 0)
	jage(welt, p, modell, cfg.Schrecksekunde + 12, true)
	zieh()
	jage(welt, p, modell, uhr.Zeit + 1)
	p:SetAttribute("Schutz", 1e9)
	p.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -300)
end, 40) > 40, "Die Spieluhr lenkt eine Jagd um oder wird nachgeholt")
-- Benommen oder auf dem Rückzug nach einem Fang: verpufft ebenfalls
assert(alan(function(welt, monster, _, _, zieh)
	zieh()
	welt.laufe(uhr.Zeit - 1)
	monster.betaeube(welt.zeit + 3)
end, 25) > 40, "Er holt die Spieluhr nach dem Aufwachen nach")
assert(alan(function(welt, monster, _, _, zieh)
	zieh()
	welt.laufe(uhr.Zeit - 1)
	monster.geh(V(70, 3, 70), 3)
end, 25) > 40, "Er holt die Spieluhr nach dem Abzug nach")
print("Spieluhr: einmal nach dem Guss, klappert nach 5 Sekunden, stört keine Jagd und wird nie nachgeholt.")
