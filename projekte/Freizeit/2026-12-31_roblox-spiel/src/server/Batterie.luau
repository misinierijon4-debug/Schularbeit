-- Die Taschenlampe verbraucht Strom, solange sie leuchtet. Neue Batterien liegen in der Fabrik.
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Batterie
local Akku = require(game:GetService("ReplicatedStorage").Shared.Akku)
local players = game:GetService("Players")
local Fundstuecke = require(script.Parent.Fundstuecke)
local M = {}
local lager
local stand, an = {}, {}
-- Platzhalter aus Zylindern, bis es das 3D-Teil „Batterie“ gibt (wunschliste-teile.md)
local function baue(lage)
	local batterie = Instance.new("Part")
	batterie.Name = "Batterie"
	batterie.Shape = Enum.PartType.Cylinder
	batterie.Size = Vector3.new(0.85, 0.5, 0.5)
	batterie.CFrame = lage * CFrame.Angles(0, 0, math.pi / 2)
	batterie.Color = Color3.fromRGB(32, 31, 30)
	batterie.Material = Enum.Material.Metal
	batterie:SetAttribute("Bauteil", "Batterie")
	for _, v in { { 0.33, 0.22, 0.52, { 190, 112, 54 } }, { 0.48, 0.1, 0.18, { 200, 196, 186 } } } do
		local ring = Instance.new("Part")
		ring.Name = "Ring"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(v[2], v[3], v[3])
		ring.Color = Color3.fromRGB(table.unpack(v[4]))
		ring.Material = Enum.Material.Metal
		ring.CFrame = batterie.CFrame * CFrame.new(v[1], 0, 0)
		ring.CanCollide = false
		ring.Anchored = true
		ring.Parent = batterie
	end
	-- Ein schwacher Schein, damit man sie auch mit leerer Lampe findet
	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 170, 90)
	licht.Brightness = 0.55
	licht.Range = 7
	licht.Parent = batterie
	return batterie
end
local function setze(p, wert)
	stand[p] = wert
	local rund = math.ceil(wert)
	if p:GetAttribute("Batterie") ~= rund then
		p:SetAttribute("Batterie", rund)
	end
end
function M.start(d)
	lager = Fundstuecke.neu({
		marke = "BatteriePlatz",
		tag = "Batterie",
		name = "Batterie",
		tat = "Einlegen",
		zahlen = cfg,
		baue = baue,
		nimm = function(p)
			if not p:GetAttribute("Lampe") or (stand[p] or 100) >= cfg.Voll then
				return false
			end
			setze(p, 100)
			return true
		end,
	}, d)
end
function M.runde()
	lager.neueRunde()
end
function M.schritt(dt)
	for _, p in players:GetPlayers() do
		if
			an[p]
			and stand[p]
			and p:GetAttribute("Lampe")
			and not p:GetAttribute("Versteckt")
			and not p:GetAttribute("Statue")
			and (p:GetAttribute("DunkelBis") or 0) <= workspace:GetServerTimeNow() -- der Geist hat sie ausgemacht
		then
			setze(p, Akku.verbrauche(stand[p], dt, cfg))
		end
	end
end
function M.zurueck(p)
	setze(p, 100)
end
function M.weg(p)
	stand[p], an[p] = nil, nil
end
function M.befehl(p, name, wert)
	if name ~= "LampeAn" then
		return false
	end
	an[p] = wert == true
	return true
end
return M
