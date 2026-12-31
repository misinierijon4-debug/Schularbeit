-- Kurbeln am Haupttor: zu zweit doppelt so schnell, allein schaffbar, und es bleibt nie hängen.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local alles = require("../src/shared/Level/Fabrik")
local cfg = alles.Duo.Kurbel
local V = r.Vector3.new
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local kurbeln, raeder, start, tor = {}, {}, nil, nil
for _, p in map:GetDescendants() do
	if p:HasTag("Kurbel") then
		table.insert(kurbeln, p)
	elseif p:HasTag("Kurbelrad") then
		table.insert(raeder, p)
	elseif p:HasTag("SpielerStart") then
		start = p.CFrame.Position
	elseif p:HasTag("Ausgang") then
		tor = p
	end
end
assert(#kurbeln == 2 and tor)
local wege = g.laufen(g.spalten(g.teile(map, {}), 1.49), V(start.X, 0, start.Z), 5.5)
for _, k in kurbeln do
	local ort = k.CFrame.Position
	assert(wege.bei(ort.X, ort.Z - 2.4, 0), "Vor der Kurbel kann niemand stehen")
	assert(math.abs(ort.X - tor.CFrame.X) - 1.2 > tor.Size.X / 2, "Die Kurbel hängt in der Toröffnung")
	local teile = 0
	for _, p in raeder do
		teile += (p.CFrame.Position - ort).Magnitude < 3 and 1 or 0
	end
	assert(teile == #raeder / 2, "Zum Drehen gehören genau die eigenen Radteile")
end
assert(cfg.Hub < 5, "Beim Kurbeln darf noch niemand durchschlüpfen")

local function neueWelt(anzahl)
	local welt = require("./attrappe").neu()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	local s = { welt = welt, karte = karte, leute = {}, hoch = 0, offen = 0, betaeubt = 0, kurbeln = {} }
	for i, k in kurbeln do
		s.kurbeln[i] = welt.neu("Part", { Name = "K" .. i, CFrame = k.CFrame, Size = k.Size }, { "Kurbel" })
		s.kurbeln[i].Parent = karte
	end
	local halten, server = welt.lade("src/server/Halten"), welt.lade("src/server/Kurbeln")
	welt.lade("src/server/Monster").betaeube = function(bis)
		s.betaeubt = bis - welt.zeit
	end
	s.halten, s.server, s.knopf = halten, server, {}
	server.start({
		map = karte,
		prompt = function(teil, _, _, fn)
			s.knopf[teil] = fn
		end,
	})
	server.runde()
	for i = 1, anzahl do
		s.leute[i] = welt.spieler("S" .. i, i * 3, 20)
	end
	welt.task.spawn(function()
		while true do
			local dt = welt.task.wait(0.15)
			halten.schritt(dt)
			server.schritt(dt)
		end
	end)
	function s.beginne()
		return server.beginne(function(anteil)
			assert(anteil >= s.hoch, "Das Tor darf nicht zurückrutschen")
			s.hoch = anteil
		end, function()
			s.offen += 1
		end)
	end
	function s.kurble(i, j)
		s.knopf[s.kurbeln[j or i]](s.leute[i])
	end
	function s.bisOffen()
		local seit = welt.zeit
		assert(
			welt.laufe(60, function()
				return s.offen > 0
			end),
			"Das Tor geht nie auf"
		)
		return welt.zeit - seit
	end
	return s
end
local zeiten = {}
for anzahl = 1, 4 do
	local s = neueWelt(anzahl)
	s.kurble(1)
	assert(not s.leute[1]:GetAttribute("Haelt"), "Vor dem Aufschließen dreht sich nichts")
	assert(s.beginne() and s.karte:GetAttribute("TorStand") == 0 and s.betaeubt == cfg.Betaeubung[anzahl])
	s.kurble(1)
	assert(s.leute[1]:GetAttribute("Haelt") == "Kurbel")
	local allein = s.bisOffen()
	assert(math.abs(allein - cfg.Zeit[anzahl]) < 0.4 and s.offen == 1)
	assert(not s.leute[1]:GetAttribute("Haelt") and not s.leute[1].Character.PrimaryPart.Anchored)
	s.welt.laufe(5)
	assert(s.offen == 1)
	zeiten[anzahl] = math.floor(allein * 10) / 10
	if anzahl > 1 then
		s = neueWelt(anzahl)
		s.beginne()
		s.kurble(1)
		s.kurble(2, 1)
		assert(not s.leute[2]:GetAttribute("Haelt"), "Eine Kurbel hat nur einen Griff")
		s.kurble(2)
		assert(math.abs(s.bisOffen() - cfg.Zeit[anzahl] / 2) < 0.4, "Zu zweit ist es doppelt so schnell")
	end
end
-- Allein: Aufschließen, zur Kurbel laufen und drehen passt in die Zeit, in der Alan sich die Ohren zuhält
local weg = 0
for _, k in kurbeln do
	weg = math.max(weg, math.abs(k.CFrame.X - tor.CFrame.X))
end
assert(weg / alles.Schritt + cfg.Zeit[1] < cfg.Betaeubung[1], "Allein reicht die Zeit nicht")
-- Mittendrin loslassen, rennen, gefangen werden, gehen: Der Stand bleibt, der andere macht fertig
for name, los in
	{
		loslassen = function(s)
			s.kurble(1)
		end,
		rennen = function(s)
			s.halten.befehl(s.leute[1], "Rennen")
		end,
		gefangen = function(s)
			s.halten.gefangen(s.leute[1])
		end,
		verlassen = function(s)
			s.halten.weg(s.leute[1])
			s.leute[1].Character = nil
		end,
	}
do
	local s = neueWelt(2)
	s.beginne()
	s.kurble(1)
	s.welt.laufe(3)
	local stand = s.karte:GetAttribute("TorStand")
	assert(stand > 0.3)
	los(s)
	s.welt.laufe(3)
	assert(s.karte:GetAttribute("TorStand") - stand < 0.05 and s.offen == 0, name)
	s.kurble(2, 1)
	assert(s.bisOffen() < cfg.Zeit[2] * 0.7, name .. ": Der Anfang war umsonst")
end
-- Einziger freier Spieler, auch während eines begonnenen Hubs. Wer im
-- Spind steckt, zählt dagegen weiterhin zum freien Team.
for n, pause in { 4.5, 5.5, 6.5, 7 } do
	local t = neueWelt(n)
	assert(t.beginne() and t.betaeubt == pause)
	t.betaeubt = 0
	t.beginne()
	assert(t.betaeubt == 0)
	t.kurble(1)
	for i = 2, n do
		t.leute[i]:SetAttribute("Versteckt", true)
	end
	t.welt.laufe(1)
	local anteil = t.karte:GetAttribute("TorStand")
	assert(math.abs(anteil - 1 / cfg.Zeit[n]) < 0.07)
	for i = 2, n do
		t.leute[i]:SetAttribute("Versteckt", false)
		t.leute[i]:SetAttribute("Statue", true)
	end
	assert(math.abs(t.bisOffen() - (1 - anteil) * 3.2) < 0.3)
	t.beginne()
	t.kurble(1)
	t.welt.laufe(4)
	assert(t.offen == 1 and t.betaeubt == 0)
end
-- Neue Runde: alles auf Anfang
local s = neueWelt(1)
s.beginne()
s.kurble(1)
s.welt.laufe(1)
s.halten.schluss()
s.server.schluss()
s.server.runde()
assert(s.karte:GetAttribute("TorStand") == nil)
s.welt.laufe(5)
assert(s.offen == 0)
print(`Kurbeln: allein {table.concat(zeiten, ", ")} s bei 1 bis 4 Spielern, zwei zugleich halb so lange.`)
