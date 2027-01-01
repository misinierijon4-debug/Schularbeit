-- Was man in der Gasse nebenbei entdecken kann: der Wahrsage-Automat (schenkt eine Glücksmünze, sie fängt einen Rückschlag ab)
-- und ein Zettel aus Hasans Leben. Beides liegt jede Runde woanders. Die goldene Ente auf der Schießbude steht in Runde.luau.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local Stationen = require(script.Parent.Stationen)
local F = Zahlen.FUNDE
local flach = Vector3.new(1, 0, 1)
local M = {}

local function teil(eltern, name, cf, groesse, farbe, stoff)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff or Enum.Material.SmoothPlastic
	p.Parent = eltern
	return p
end

-- o: eltern, zufall(a, b), sende(name, daten), gefunden(art)
function M.neu(o)
	local api = {}
	local liste = {}
	local orte = Stationen.mische(F.orte, o.zufall)
	for i, art in { "Automat", "Zettel" } do
		local ort = Vector3.new(orte[i][1], 0, orte[i][2])
		local m = Instance.new("Model")
		m.Name = art
		local blick = CFrame.lookAt(ort, ort + Vector3.new(0, 0, ort.Z < 40 and 1 or -1))
		if art == "Automat" then
			local rot, gold = Color3.fromRGB(120, 26, 30), Color3.fromRGB(190, 140, 66)
			teil(m, "Kasten", blick + Vector3.new(0, 1.4, 0), Vector3.new(2, 2.8, 1.6), rot, Enum.Material.WoodPlanks)
			local glas = teil(
				m,
				"Glas",
				blick + Vector3.new(0, 3.7, 0),
				Vector3.new(1.9, 1.8, 1.5),
				Color3.fromRGB(200, 220, 230)
			)
			glas.Transparency = 0.75
			teil(m, "Dach", blick + Vector3.new(0, 4.75, 0), Vector3.new(2.2, 0.3, 1.8), gold, Enum.Material.Metal)
			local kopf = teil(
				m,
				"Kopf",
				blick + Vector3.new(0, 3.6, 0),
				Vector3.new(0.9, 1.1, 0.7),
				Color3.fromRGB(196, 150, 98)
			)
			for _, x in { -0.2, 0.2 } do
				local auge = teil(
					m,
					"Auge",
					blick * CFrame.new(x, 3.75, -0.36),
					Vector3.one * 0.16,
					Color3.fromRGB(240, 185, 90),
					Enum.Material.Neon
				)
				auge.Shape = Enum.PartType.Ball
			end
			m.PrimaryPart = kopf
		else
			teil(
				m,
				"Papier",
				blick * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, o.zufall(-0.6, 0.6), 0),
				Vector3.new(0.9, 0.04, 1.2),
				Color3.fromRGB(226, 208, 168)
			)
		end
		m:SetAttribute("Fund", art)
		m:SetAttribute("Ort", ort)
		m:SetAttribute("Anteil", 0)
		m.Parent = o.eltern
		liste[i] = { art = art, modell = m, ort = ort, zeit = {}, nr = math.floor(o.zufall(1, F.zettel + 0.999)) }
	end
	-- Hinstellen, hinschauen, kurz warten
	function api.schritt(dt, spieler)
		for _, f in liste do
			if f.da then
				continue
			end
			local meiste = 0
			for _, s in spieler do
				local hin = (f.ort - s.ort) * flach
				local nah = hin.Magnitude <= F.nah
					and s.tempo < 3
					and (hin.Magnitude < 1 or (s.blick * flach).Unit:Dot(hin.Unit) > 0.6)
				f.zeit[s.p] = nah and (f.zeit[s.p] or 0) + dt or 0
				meiste = math.max(meiste, f.zeit[s.p])
			end
			f.modell:SetAttribute("Anteil", math.min(1, meiste / F.dauer))
			if meiste >= F.dauer then
				f.da = true
				o.sende("Fund", { art = f.art, ort = f.ort, nr = f.nr })
				o.gefunden(f.art)
			end
		end
	end
	function api.ende()
		for _, f in liste do
			f.modell:Destroy()
		end
	end
	return api
end

return M
