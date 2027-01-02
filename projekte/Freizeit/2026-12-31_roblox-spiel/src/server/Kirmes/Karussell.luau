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
	-- Neben jedem Pferd hängt ein Samtwimpel an einem Messingarm.
	-- Sichtkörper und sichtbarer Stoff haben exakt dieselbe Größe und Lage.
	local stoff = V(0.14, 4.6, 3.8)
	local function wimpel(cf)
		return cf * CFrame.new(-0.96, 6.45 - cf.Position.Y, 0)
	end
	local deckung, vorhang = {}, {}
	for i = 1, 8 do
		local function schatten(groesse)
			local p = teil("Sicht", CFrame.new(), groesse, holz)
			p.Transparency, p.CanQuery, p.CastShadow = 1, true, false
			return p
		end
		deckung[i] = {
			schatten(V(1.55, 1.85, 4.2)),
			schatten(V(1.12, 2.6, 1.42)),
			schatten(stoff),
			schatten(stoff),
			schatten(V(2.04, 4.6, 0.14)),
		}
		local cf = wimpel(K.pferd(i, 0))
		vorhang[i] = {}
		local function zier(name, ort, size, farbe)
			local p = teil(name, cf * ort, size, farbe)
			p.Parent = scheibe
			table.insert(vorhang[i], p)
			return p
		end
		zier("Ausleger", CFrame.new(0.48, 2.35, 0), V(1.98, 0.14, 0.14), gold)
		zier("Saum", CFrame.new(0, 2.3, 0), V(0.18, 0.17, 4.08), gold)
		zier("Samt", CFrame.new(), stoff, Color3.fromRGB(94, 18, 27)).Material = Enum.Material.Fabric
		zier("Samt", CFrame.new(1.92, 0, 0), stoff, Color3.fromRGB(75, 15, 23)).Material = Enum.Material.Fabric
		zier("Falte", CFrame.new(0.96, 0, -1.84), V(2.04, 4.6, 0.14), Color3.fromRGB(91, 17, 26)).Material =
			Enum.Material.Fabric
		for _, seite in { -1, 1 } do
			zier("Borte", CFrame.new(0, 0, 1.79 * seite), V(0.16, 4.59, 0.06), gold)
		end
		zier("Raute", CFrame.new(0, 0.42, 0) * CFrame.Angles(math.pi / 4, 0, 0), V(0.17, 0.87, 0.87), gold)
		zier("Raute", CFrame.new(0, 0.42, 0) * CFrame.Angles(math.pi / 4, 0, 0), V(0.18, 0.6, 0.6), holz)
	end
	basis.Parent = karussell
	return function(winkel, besetzt, mitSamt)
		-- Vor einem besetzten Sattel ist der Vorhang offen, auch für die Sichtstrahlen.
		for i, p in deckung do
			local frei = mitSamt == true and not (besetzt and besetzt[i])
			if p[3].CanQuery ~= frei then
				for j = 3, 5 do
					p[j].CanQuery = frei
				end
				for _, teilchen in vorhang[i] do
					teilchen.Transparency = frei and 0 or 1
				end
			end
			local cf = K.pferd(i, winkel)
			p[3].CFrame = wimpel(cf)
			p[4].CFrame = p[3].CFrame * CFrame.new(1.92, 0, 0)
			p[5].CFrame = p[3].CFrame * CFrame.new(0.96, 0, -1.84)
			p[1].CFrame = cf * CFrame.new(0, 0.24, 0)
			p[2].CFrame = cf * CFrame.new(0, 1.48, 2.25) * CFrame.Angles(-0.37, 0, 0)
		end
	end
end

-- Die Raste hält auch beim Blick über die Schulter. Eine zweite Hand verdoppelt das Tempo nicht.
local dauer = { 31, 56, 51, 59 }
local tempo = { 0.42, 0.88, 0.58, 0.74 }

function M.neu()
	return { stand = 0, viertel = 0, winkel = 0, verbraucht = {}, strahlBis = 0, ausBis = 0, pause = 0 }
end

function M.drehe(k, dt, t, kurbel, sitz, zahl)
	local v = k.viertel
	if v == 4 or t < k.pause or t < k.ausBis then
		return false
	end
	if kurbel and not k.fund then
		local sekunden = dauer[v + 1]
		-- Ein einzelner Spieler muss immer wieder loslassen. Nach der Hälfte
		-- hat zu zweit die frische Hand am neuen Griff einen Vorteil.
		if zahl == 1 and v > 0 then
			sekunden *= 0.81
		end
		if zahl > 1 and v == 2 and kurbel == k.ersteHand then
			sekunden *= 1.22
		end
		k.stand = math.min((v + 1) / 4, k.stand + dt / (4 * sekunden))
		k.begonnen = true
	end
	if kurbel or sitz or v == 3 or (v == 1 and k.begonnen) then
		local speed = if v == 3 or kurbel then tempo[v + 1] elseif sitz then 0.18 else 0.32
		k.winkel += dt * speed
	end
	if k.stand < (v + 1) / 4 then
		return false
	end
	k.viertel = v + 1
	k.pause = t + 10
	if v == 1 then
		k.ersteHand = kurbel
	end
	if v == 2 then
		k.ausBis = k.pause + 1.35
	end
	return true
end
return M
