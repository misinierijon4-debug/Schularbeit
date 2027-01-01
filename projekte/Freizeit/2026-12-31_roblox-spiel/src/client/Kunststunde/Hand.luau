-- Die eigene Hand mit dem Kreidestück und die Taschenlampe. Wie viel Kreide noch da ist, sieht man nur am Stück selbst.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared").Kunststunde
local Zahlen = require(Shared.Zahlen)
local M = {}

function M.neu(eltern, me)
	local api = {}
	local function teil(name, groesse, farbe, rund)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = name, groesse, farbe
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		if rund then
			local form = Instance.new("SpecialMesh")
			form.MeshType = rund
			form.Parent = p
		end
		p.Parent = eltern
		return p
	end
	local HAUT = Color3.fromRGB(200, 160, 128)
	local KUGEL, ROLLE = Enum.MeshType.Sphere, Enum.MeshType.Cylinder
	-- Lage zur Kamera: rechts unten
	local hand = {
		{ teil("Handflaeche", Vector3.new(0.3, 0.34, 0.42), HAUT, KUGEL), CFrame.new(0.06, -0.08, 0.16) },
		{
			teil("Daumen", Vector3.new(0.11, 0.26, 0.13), HAUT, KUGEL),
			CFrame.new(-0.09, 0.05, 0) * CFrame.Angles(-0.5, 0, -0.5),
		},
		{
			teil("Finger", Vector3.new(0.1, 0.3, 0.12), HAUT, KUGEL),
			CFrame.new(0.05, 0.1, -0.05) * CFrame.Angles(-0.9, 0, 0.1),
		},
		{
			teil("Finger", Vector3.new(0.1, 0.28, 0.12), HAUT, KUGEL),
			CFrame.new(0.14, 0.06, -0.02) * CFrame.Angles(-1, 0, 0.1),
		},
		{
			teil("Aermel", Vector3.new(0.34, 0.34, 0.7), Color3.fromRGB(58, 66, 84), KUGEL),
			CFrame.new(0.14, -0.22, 0.52) * CFrame.Angles(0.35, 0.2, 0),
		},
	}
	-- Sechs kleine Stücke hintereinander
	local stuecke = {}
	for i = 1, Zahlen.Kreide do
		stuecke[i] = teil("Kreide", Vector3.new(0.07, 0.085, 0.085), Color3.fromRGB(240, 238, 226), ROLLE)
	end
	local lampe = teil("Lampe", Vector3.one * 0.1, HAUT)
	lampe.Transparency = 1
	local licht = Instance.new("SpotLight")
	licht.Angle, licht.Range, licht.Brightness = 78, 46, 2.2
	licht.Color = Color3.fromRGB(255, 230, 194)
	licht.Shadows = true
	licht.Parent = lampe
	local streu = Instance.new("SpotLight")
	streu.Angle, streu.Range, streu.Brightness = 130, 22, 0.6
	streu.Color = licht.Color
	streu.Parent = lampe

	local war
	-- an: Man schaut aus den eigenen Augen oder steht an der Tafel
	function api.schritt(dt, an, tafel)
		licht.Enabled, streu.Enabled = an, an
		local kreide = me:GetAttribute("Kreide") or 0
		if war ~= kreide or api.an ~= an then
			war, api.an = kreide, an
			for _, v in hand do
				v[1].Transparency = an and 0 or 1
			end
			for i, p in stuecke do
				p.Transparency = an and i <= kreide and 0 or 1
			end
		end
		if not an then
			return
		end
		local kamera = workspace.CurrentCamera.CFrame
		local ziel = kamera * CFrame.new(0.5, -0.3, -0.3)
		lampe.CFrame = CFrame.new(ziel.Position) * lampe.CFrame.Rotation:Lerp(ziel.Rotation, 1 - math.exp(-14 * dt))
		local basis = kamera
			* CFrame.new(tafel and 1.0 or 0.82, tafel and -0.62 or -0.66, -1.35)
			* CFrame.Angles(0.25, 0.35, 0)
		for _, v in hand do
			v[1].CFrame = basis * v[2]
		end
		for i, p in stuecke do
			p.CFrame = basis
				* CFrame.new(0, 0.1, -0.02)
				* CFrame.Angles(0.45, 0, 0)
				* CFrame.new(0, 0, -0.072 * (i - 0.5))
				* CFrame.Angles(0, math.pi / 2, 0)
		end
	end
	return api
end

return M
