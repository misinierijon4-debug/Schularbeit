-- Kein eigener Test: baut eine kleine Fabrik mit dem echten Runde.luau auf, für gruppe, besonderheit und schichtzettel.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local V = r.Vector3.new
-- vorher(welt, karte): ergänzt die Karte, bevor die Runde startet
local function neuesSpiel(anzahl, vorher)
	local welt = require("./attrappe").neu()
	local neu = welt.neu
	local karte = neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	local function teil(tag, x, y, z)
		local p = neu("Part", { Name = tag, CFrame = r.CFrame.new(x, y, z), Size = r.Vector3.one }, { tag })
		p.Parent = karte
		return p
	end
	for i = 1, 4 do
		teil("SpielerStart", i * 5, 3, 20)
	end
	for i = 1, 8 do
		teil("SicherungPlatz", i * 12, 1, -30)
		teil("MonsterWeg", i * 12, 3, -60)
	end
	for i = 1, 6 do
		neu("Part", { Name = "Sockel" .. i }).Parent = karte
	end
	teil("Kammerplatz", -112, 1, -9)
	teil("Taschenlampe", 5, 4, 10)
	teil("Sicherungskasten", 92, 3, -2)
	for i, name in cfg.Zutaten do
		teil("ZutatPlatz", i * 40 + 12, 3, -80):SetAttribute("Zutat", name)
	end
	teil("Kessel", 0, 17, -100)
	teil("Schluessel", 200, 4, -45)
	teil("Ausgang", 0, 5, 30)
	teil("Kurbel", -8.85, 4, 28.5)
	teil("Kurbel", 8.85, 4, 28.5)
	teil("Flucht", 0, 3, 36)
	teil("MonsterStart", 100, 3, -80)
	welt.alanVorlage()
	local gegangen = {}
	welt.dienste.Players.PlayerAdded = { Connect = function() end }
	welt.dienste.Players.PlayerRemoving = {
		Connect = function(_, f)
			table.insert(gegangen, f)
		end,
	}
	welt.blockiert = function(von, weg)
		return von.Y < 12 and von.Y + weg.Y > 12 and { Position = V(von.X, 12, von.Z), Instance = karte } or nil
	end
	local s = { welt = welt, karte = karte, leute = {} }
	for i = 1, anzahl do
		local p = welt.spieler("S" .. i, i * 5, 20)
		p.CharacterAdded = { Connect = function() end }
		s.leute[i] = p
	end
	-- Ohne Welle und Geist, dafür kann der Test selbst jemanden fangen lassen
	welt.ersetze("src/server/Vorspann", { zeigen = function() end })
	welt.ersetze("src/server/Regie", {
		neu = function()
			local nichts = function() end
			return {
				begin = nichts,
				stop = nichts,
				flucht = nichts,
				ziel = nichts,
				tick = function(_, _, _, catch)
					s.fange = catch
				end,
			}
		end,
	})
	if vorher then
		vorher(welt, karte)
	end
	local alan = welt.lade("src/server/Monster")
	local start, laerm = alan.start, alan.laerm
	s.starts, s.krach = 0, 0
	alan.start = function(...)
		s.starts += 1
		return start(...)
	end
	alan.laerm = function(ort)
		s.krach += 1
		return laerm(ort)
	end
	local runde = welt.lade("src/server/Runde")
	welt.task.spawn(runde.start)
	function s.laufe(dauer)
		welt.laufe(dauer, function()
			for _, p in s.leute do
				p:SetAttribute("Schutz", 1e9) -- Alan sieht niemanden
			end
			return false
		end)
	end
	function s.phase()
		return karte:GetAttribute("Phase")
	end
	-- Der erste, der kann, geht hin und drückt den Knopf
	function s.benutze(ding, dx, dy, dz)
		for _, p in s.leute do
			if not p:GetAttribute("Statue") then
				local ort = ding.Position
				p.Character.PrimaryPart.CFrame = r.CFrame.new(ort.X + (dx or 0), dy or 3, ort.Z + (dz or 2))
				ding.ProximityPrompt.Triggered.feuere(p)
				return p
			end
		end
		error("Niemand kann mehr etwas tun")
	end
	function s.funde(name)
		local liste = {}
		for _, o in karte:GetChildren() do
			if o.tags.Fund and (not name or o.Name == name) then
				table.insert(liste, o)
			end
		end
		return liste
	end
	function s.sichtbar()
		local zahl = 0
		for i = 1, 6 do
			zahl += karte["Sockel" .. i].Transparency == 0 and 1 or 0
		end
		return zahl
	end
	function s.gehe(p)
		for _, f in gegangen do
			f(p)
		end
		table.remove(s.leute, table.find(s.leute, p))
		welt.geht(p)
		s.laufe(0.5)
	end
	s.laufe(1)
	return s
end
return neuesSpiel
