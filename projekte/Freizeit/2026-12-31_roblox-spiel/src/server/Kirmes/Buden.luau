-- Solange das 3D-Teil „Bude“ fehlt, ist jede Bude in der Karte ein geschlossener Kasten, und die Masken darin sieht niemand.
-- Hier bekommt der Kasten eine offene Front. ERSATZ: Kommt das 3D-Teil, räumt Ausstattung.luau diese Bretter weg.
-- Der Kasten selbst bleibt unsichtbar als Hindernis stehen. Die Körbe für die Bälle sind ebenfalls noch einfache Teile.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local M = {}

local function brett(eltern, name, cf, groesse, farbe, stoff)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff or Enum.Material.WoodPlanks
	p.Parent = eltern
	return p
end

function M.oeffne(karte)
	for _, bude in karte:WaitForChild("Budengasse"):GetChildren() do
		local kasten = bude:GetAttribute("Bauteil") == "Bude" and bude:FindFirstChild("Budenkasten")
		if kasten and kasten.Transparency < 1 then
			local farbe, mitte, v3 = kasten.Color, kasten.CFrame, Vector3.new
			kasten.Transparency = 1
			kasten.CastShadow = false
			-- Die Front zeigt zur Gasse
			local vorn = mitte.Position.Z < 40 and 1 or -1
			local dunkel = Color3.fromRGB(40, 28, 24)
			for _, b in
				{
					{ "Rueckwand", v3(0, 0, -3.85 * vorn), v3(10, 9.2, 0.3), dunkel },
					{ "Seite", v3(-4.85, 0, 0), v3(0.3, 9.2, 8), farbe },
					{ "Seite", v3(4.85, 0, 0), v3(0.3, 9.2, 8), farbe },
					{ "Tresen", v3(0, -2.95, 3.5 * vorn), v3(10, 3.3, 1), farbe },
					{ "Dach", v3(0, 4.75, 0.3 * vorn), v3(10.6, 0.3, 9), farbe },
				}
			do
				brett(bude, b[1], mitte * CFrame.new(b[2]), b[3], b[4])
			end
		end
	end
	for _, ort in Zahlen.KORB.orte do
		local korb = Instance.new("Model")
		korb.Name = "Ballkorb"
		local x, z = ort[1], ort[2] - 1.5
		local fass = brett(
			korb,
			"Fass",
			CFrame.new(x, 1.3, z) * CFrame.Angles(0, 0, math.pi / 2),
			Vector3.new(2.6, 2.4, 2.4),
			Color3.fromRGB(96, 62, 40)
		)
		fass.Shape = Enum.PartType.Cylinder
		for i = 0, 6 do
			local a = i * 2.4
			local r = i == 0 and 0 or 0.72
			local ball = brett(
				korb,
				"Ball",
				CFrame.new(x + r * math.cos(a), i == 0 and 3.05 or 2.75, z + r * math.sin(a)),
				Vector3.one * 0.7,
				i % 2 == 0 and Color3.fromRGB(205, 60, 48) or Color3.fromRGB(233, 226, 208),
				Enum.Material.Fabric
			)
			ball.Shape = Enum.PartType.Ball
		end
		korb.Parent = karte.Budengasse
	end
end

return M
