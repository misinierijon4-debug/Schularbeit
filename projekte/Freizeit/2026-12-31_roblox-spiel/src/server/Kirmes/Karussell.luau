local K = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Karussell)
local M = {}
local V = Vector3.new
local gold, holz = Color3.fromRGB(255, 177, 64), Color3.fromRGB(72, 31, 29)

-- Alle neuen Teile stehen außerhalb der importierten Gruppen. Ausstattung kann jederzeit nachladen.
function M.bauen(karte)
	local karussell = karte:WaitForChild("Karussell")
	local scheibe = karussell:WaitForChild("KarussellScheibe")
	local basis = Instance.new("Model")
	basis.Name = "Kurbelwerk"
	local function teil(name, cf, size, farbe, fest)
		local p = Instance.new("Part")
		p.Anchored, p.CanTouch, p.CanCollide, p.CanQuery = true, false, fest == true, fest == true
		p.Name, p.CFrame, p.Size, p.Color = name, cf, size, farbe
		p.Material = farbe == holz and Enum.Material.Wood or Enum.Material.Metal
		p.Parent = basis
		return p
	end
	-- Eine niedrige Messingschranke hält Spieler von den bewegten Stangen fern.
	-- Die Säule bleibt ein echtes Hindernis. Drehteile werden nur lokal animiert.
	for _, p in scheibe:GetDescendants() do
		if p:IsA("BasePart") and (string.match(p.Name, "^Pferdestange_") or p.Name == "Gondelkoerper") then
			p.CanCollide, p.CanQuery = false, false
		end
	end
	for i = 1, 20 do
		local cf = CFrame.Angles(0, i * math.pi / 10, 0) * CFrame.new(0, 2.5, 12.25)
		teil("Reling", cf, V(3.97, 0.21, 0.22), gold, true)
		teil("Pfosten", cf * CFrame.new(0, -0.87, 0), V(0.22, 1.74, 0.22), holz, true)
	end
	local pult = CFrame.new(K.pult)
	teil("Pult", pult * CFrame.new(0, -1, 0), V(3.6, 3.4, 1.2), holz, true)
	for _, y in { -2.45, 0.6 } do
		teil("Beschlag", pult * CFrame.new(0, y, 0), V(3.8, 0.16, 1.34), gold)
	end
	for i = 1, 4 do
		local lampe = teil("Viertel" .. i, pult * CFrame.new((i - 2.5) * 0.77, 0.92, 0), V(0.48, 0.48, 0.48), gold)
		lampe.Shape = Enum.PartType.Ball
	end
	teil("Kurbel", pult * CFrame.new(0, -0.4, 0.78), V(0.26, 1.5, 0.26), gold)
	teil("Griff", pult * CFrame.new(0, 0.32, 1.05), V(0.34, 0.34, 0.85), gold).Material = Enum.Material.Neon
	for i, ort in K.strahler do
		teil("Stativ" .. i, CFrame.new(ort - V(0, 1.5, 0)), V(0.25, 3, 0.25), holz)
		local kopf = teil("Strahler" .. i, CFrame.new(ort), V(1, 1, 1.3), gold)
		local licht = Instance.new("SpotLight")
		licht.Range, licht.Brightness, licht.Angle, licht.Enabled = 48, 6, 42, false
		licht.Parent = kopf
	end
	for i = 1, 6 do
		local z = 51 - (i - 1) * 6
		for _, seite in { -1, 1 } do
			local p = teil(
				"Weg" .. i,
				CFrame.new(seite * 3.6, 0.16, z) * CFrame.Angles(0, -seite * 0.5, 0),
				V(0.25, 0.1, 1.5),
				gold
			)
			p.Material = Enum.Material.Neon
		end
	end
	teil("Wegmast", CFrame.new(8, 3.3, 40), V(0.2, 6.6, 0.2), holz, true)
	local birne = teil("Birne", CFrame.new(8, 7, 40), V(0.84, 0.84, 0.84), gold)
	birne.Shape = Enum.PartType.Ball
	birne.Material = Enum.Material.Neon
	-- Meshes haben CanQuery=false. Nur die bemessenen Rümpfe und Hälse schneiden die Blickstrahlen.
	local deckung = {}
	for i = 1, 8 do
		local function schatten(groesse)
			local p = teil("Sicht", CFrame.new(), groesse, holz)
			p.Transparency, p.CanQuery, p.CastShadow = 1, true, false
			return p
		end
		deckung[i] = { schatten(V(1.55, 1.85, 4.2)), schatten(V(1.12, 2.6, 1.42)) }
	end
	basis.Parent = karussell
	return function(winkel)
		for i, p in deckung do
			local cf = K.pferd(i, winkel)
			p[1].CFrame = cf * CFrame.new(0, 0.24, 0)
			p[2].CFrame = cf * CFrame.new(0, 1.48, 2.25) * CFrame.Angles(-0.37, 0, 0)
		end
	end
end

function M.neu()
	return { stand = 0, viertel = 0, winkel = 0, verbraucht = {}, strahlBis = 0, ausBis = 0 }
end
function M.drehe(k, dt, t, kurbel, sitz, zahl)
	local vorher = k.viertel
	local aktiv = kurbel and t >= k.ausBis
	if aktiv then
		-- Wer früh ankommt, darf die ersten Lampen schon in der Schonzeit entzünden.
		local dauer = t < 60 and 84 or (zahl > 2 and 36 or 28)
		k.stand = math.min(1, k.stand + dt / dauer)
		k.viertel = math.floor(k.stand * 4)
	elseif not kurbel then
		k.stand = math.max(k.viertel / 4, k.stand - dt * 0.012)
	end
	if aktiv or sitz then
		k.winkel += dt * (aktiv and 0.48 or 0.18)
	end
	if vorher < 3 and k.viertel == 3 then
		k.ausBis = t + 1.15
	end
	return vorher ~= k.viertel
end
return M
