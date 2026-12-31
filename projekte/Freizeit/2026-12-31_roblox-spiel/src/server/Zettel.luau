-- Legt die Zettel aus shared/Zettel.luau in die Fabrik und merkt sich, welche die Gruppe schon gelesen hat.
-- Sie bleiben liegen, damit jeder sie lesen kann. Der Stand der Gruppe gilt, bis alle den Server verlassen.
-- Was jemand selbst gelesen hat, behält außerdem Ottos Heft in der Lobby (Speicher.luau).
local Zettel = require(game:GetService("ReplicatedStorage").Shared.Zettel)
local Duo = require(script.Parent.Duo)
local Speicher = require(script.Parent.Speicher)
local M = {}
local PAPIER = Color3.fromRGB(222, 208, 172)

function M.start(d)
	local gelesen, anzahl = {}, 0
	d.map:SetAttribute("Zettel", 0)
	for nr, z in Zettel do
		local p = Instance.new("Part")
		p.Name = "Zettel"
		p.Size = Vector3.new(1.3, 0.05, 1.75)
		p.CFrame = CFrame.new(z.ort[1], z.ort[2], z.ort[3]) * CFrame.Angles(0, math.rad(z.dreh), 0)
		p.Color = PAPIER
		p.Material = Enum.Material.Fabric
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = false
		p:AddTag("Zettel")
		-- Ein schwacher Schein, sonst übersieht man ihn im Dunkeln
		local licht = Instance.new("PointLight")
		licht.Color = PAPIER
		licht.Brightness = 0.6
		licht.Range = 6
		licht.Parent = p
		p.Parent = d.map
		d.prompt(p, "Zettel", "Lesen", function(spieler)
			if not gelesen[nr] then
				gelesen[nr] = true
				anzahl += 1
				d.map:SetAttribute("Zettel", anzahl)
			end
			Speicher.zettel(spieler, nr)
			Duo.an(spieler, "Zettel", nr)
		end)
	end
end
return M
