-- Nur der Winkel wird verschickt. Die vielen Bretter und importierten Pferde drehen sich auf dem Handy.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local K = require(Shared:WaitForChild("Kirmes"):WaitForChild("Karussell"))
local Ton = require(script.Parent.Parent:WaitForChild("Geraeusch"))
local M = {}
local gold = Color3.fromRGB(255, 184, 78)
local aus = Color3.fromRGB(65, 43, 31)
local V = Vector3.new
local function licht(p, weite, farbe)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = farbe or gold, weite, 0, p
	return l
end
local function lampe()
	local p = Instance.new("Part")
	p.Name = "Handlicht"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Parent = workspace
	local l = Instance.new("SpotLight")
	l.Range, l.Angle, l.Brightness, l.Shadows, l.Color = 45, 94, 4.4, true, Color3.fromRGB(255, 228, 194)
	l.Parent = p
	return p, l
end
function M.neu(karte, figur)
	local me = Players.LocalPlayer
	local modell = karte:WaitForChild("Karussell")
	local scheibe = modell:WaitForChild("KarussellScheibe")
	local achse = scheibe:WaitForChild("Drehpunkt")
	local werk = modell:WaitForChild("Kurbelwerk")
	local kurbel, griff = werk:WaitForChild("Kurbel"), werk:WaitForChild("Griff")
	local birne = werk:WaitForChild("Birne")
	local w, winkel, griffwinkel = 0, 0, 0
	local spur
	local startwinkel = achse.CFrame
	local kreise, weg, strahler = {}, {}, {}
	-- Glühbirnen an der festen Traufe: vier Bögen à acht Birnen, ohne zusätzliche Lichtquellen.
	local kranz = {}
	for i = 1, 32 do
		local p = Instance.new("Part")
		p.Name = "Kranz"
		p.Anchored, p.CanTouch, p.CanCollide, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Shape = Enum.PartType.Ball
		p.Size = V(0.32, 0.4, 0.32)
		p.CFrame = CFrame.Angles(0, (i - 4.5) * math.pi / 16, 0) * CFrame.new(0, 11.28, 15)
		p.Parent = werk
		kranz[i] = p
	end
	for i = 1, 4 do
		kreise[i] = werk:WaitForChild("Viertel" .. i)
	end
	for i = 1, 2 do
		local p = werk:WaitForChild("Strahler" .. i)
		strahler[i] = { p, p:WaitForChild("SpotLight"), werk:WaitForChild("Stativ" .. i) }
	end
	local lampen = {}
	local function sammle(o)
		if o.ClassName == "PointLight" or o.ClassName == "SpotLight" then
			if o:IsDescendantOf(werk) or not o.Parent:IsA("BasePart") then
				return
			end
			local p = o.Parent.Position
			local nr = o:IsDescendantOf(modell) and 1 or (p.X < 0 and 2 or (p.Z < 0 and 3 or 4))
			lampen[o] = { nr = nr, hell = o.Brightness, sued = o.Parent.Name == "Suedlampe" }
		elseif o:IsA("BasePart") and o.Parent == werk and string.match(o.Name, "^Weg%d$") then
			weg[o] = tonumber(o.Name:sub(4))
		elseif o:IsA("MeshPart") and o:IsDescendantOf(scheibe) and o:GetAttribute("BauteilRuhe") then
			o.CFrame = CFrame.Angles(0, winkel, 0) * o:GetAttribute("BauteilRuhe")
		end
	end
	karte.DescendantAdded:Connect(sammle)
	for _, o in karte:GetDescendants() do
		sammle(o)
	end
	local heim = licht(werk:WaitForChild("Pult"), 16)
	local puls, platz = licht(griff, 17), licht(birne, 23)
	local glut = figur:WaitForChild("Glut")
	local glanz = glut:WaitForChild("PointLight")
	glanz.Range = 6
	local orgel = Ton.fest("Lobby", griff)
	orgel.Looped, orgel.Volume, orgel.PlaybackSpeed = true, 0, 0.8
	orgel.RollOffMinDistance, orgel.RollOffMaxDistance = 15, 72
	orgel.RollOffMode = Enum.RollOffMode.Linear
	local taschen = {}
	local blitz, klack = 0, 0
	local bimmel = Instance.new("Part")
	bimmel.Name = "Glockenlicht"
	bimmel.Anchored, bimmel.CanCollide, bimmel.CanQuery, bimmel.CanTouch, bimmel.Transparency =
		true, false, false, false, 1
	bimmel.Parent = workspace
	local ruflicht = licht(bimmel, 12)
	local laeutet
	local function leuchte(an)
		for _, p in Players:GetPlayers() do
			local root = p.Character and p.Character.PrimaryPart
			if not taschen[p] then
				taschen[p] = { lampe() }
			end
			local l = taschen[p]
			l[2].Brightness = p:GetAttribute("Flackert") and 0.18 or 4.4
			l[2].Enabled = an and root ~= nil and p:GetAttribute("Lampe") == true
			if root then
				l[1].CFrame = if p == me
					then workspace.CurrentCamera.CFrame * CFrame.new(0.28, -0.28, -0.1)
					else root.CFrame * CFrame.new(0, 1.4, -0.7)
			end
		end
		for p, l in taschen do
			if not p.Parent then
				l[1]:Destroy()
				taschen[p] = nil
			end
		end
	end

	local function klang(d)
		local name, ort = d.name, d.ort
		if name == "Warnung" then
			Ton.spiele("Schalter", nil, 0.68, 1.25)
		elseif name == "Holz" then
			Ton.spiele("Knopf", ort, 0.76, 0.64, 66)
		elseif name == "Kichern2" then
			Ton.spiele(name, ort, 0.29, 0.88, 80, 2.6)
		elseif name == "Platzen" then
			Ton.spiele("Schalter", ort, 0.95, 1.5)
			Ton.spiele("Statue", ort, 0.45, 1.65)
		elseif name == "Schritt" then
			Ton.spiele("Schritt" .. math.random(1, 4), ort, 0.85, 0.92, 60)
		elseif name == "Klack" then
			if os.clock() < klack + 0.6 then
				return
			end
			klack = os.clock() + 0.65
			Ton.spiele("Knopf", ort, 0.65, 0.7)
		elseif name == "Glocke" then
			blitz = os.clock() + 1.1
			laeutet = nil
			local nah = math.huge
			for _, p in Players:GetPlayers() do
				local root = p.Character and p.Character.PrimaryPart
				if root and p:GetAttribute("Gefangen") and (root.Position - ort).Magnitude < nah then
					laeutet = p
					nah = (root.Position - ort).Magnitude
				end
			end
			Ton.spiele("Geschafft", ort, 0.85, 1.35, 100, 1.6)
		elseif name == "Fang" then
			Ton.spiele("Statue", ort, 0.6, 0.7)
		elseif name == "Aus" then
			Ton.spiele("Schalter", nil, 0.6, 0.7)
		elseif name == "Raste" then
			Ton.spiele("Befreit", ort, 0.55, 1.2)
		else
			Ton.spiele(name, ort, 0.46, 0.92, 72, 2.3)
		end
	end
	local function bild(dt, phase, t, dunkel)
		local fahrt = phase == "Fahrt"
		local ende = phase == "Ende" and karte:GetAttribute("Gut")
		local n = karte:GetAttribute("Viertel") or 0
		local aktiv = karte:GetAttribute("Kurbelt")
		local pause = fahrt and karte:GetAttribute("Pause")
		local nacht = fahrt and n == 3 and not pause
		local fund = fahrt and K.fundorte[karte:GetAttribute("Fund") or 0]
		local name = karte:GetAttribute("Traeger") or ""
		local traeger = fund and name ~= "" and Players:FindFirstChild(name)
		local hand = traeger and traeger.Character and traeger.Character.PrimaryPart
		local ziel = karte:GetAttribute("Winkel") or 0
		if ziel == 0 or math.abs(ziel - w) > 0.2 then
			w = ziel
		else
			w += (ziel - w) * math.min(1, dt * 18)
		end
		if math.abs(w - winkel) > 0.0001 then
			winkel = w
			scheibe:PivotTo(CFrame.Angles(0, w, 0) * startwinkel)
		end
		if not fahrt then
			griffwinkel = 0
		elseif aktiv then
			griffwinkel += dt * 4.1
		end
		local cf = CFrame.new(K.pult) * CFrame.new(0, -0.4, 0.78) * CFrame.Angles(0, 0, -griffwinkel)
		if hand then
			cf = hand.CFrame * CFrame.new(1.5, 0, -0.85) * CFrame.Angles(0, 0, -0.48)
		elseif fund then
			cf = CFrame.new(fund + V(0, 0.12 * math.sin(t * 2.6), 0))
				* CFrame.Angles(0, t * 1.3, 0)
				* CFrame.Angles(0, 0, 0.9)
		end
		kurbel.Material = fund and Enum.Material.Neon or Enum.Material.Metal
		kurbel.CFrame = cf
		griff.CFrame = cf * CFrame.new(0, 0.72, 0.27)
		leuchte(fahrt and not dunkel)
		local ruf = math.max(0, blitz - os.clock())
		local reiter = laeutet and laeutet.Character and laeutet.Character.PrimaryPart
		if reiter and ruf > 0 then
			bimmel.CFrame = reiter.CFrame
			ruflicht.Brightness = 6 * ruf
		else
			ruflicht.Brightness = 0
		end
		local nachleuchten = math.clamp((klack - os.clock()) / 0.65, 0, 1)
		glanz.Brightness = if not fahrt or dunkel then 0 else 0.68 + math.sin(nachleuchten * math.pi) * 1.7
		for l, d in lampen do
			if not l.Parent then
				lampen[l] = nil
				continue
			end
			l.Enabled = not dunkel and not nacht and (pause or ende or (fahrt and (n >= d.nr or (d.sued and t >= 9))))
			l.Color = gold
			l.Brightness = d.hell * (ende and 2.6 or (pause and 1.7 or 1)) + ruf * 2
		end
		local an = fahrt and t >= 9 and not dunkel
		local fortschritt = (karte:GetAttribute("Stand") or 0) * 32
		for i, p in kranz do
			local hell = ende
				or (
					an
					and not nacht
					and (i <= fortschritt or (n == 0 and not aktiv and math.abs((i - 4.5)) < 1.5 + math.cos(4 * t)))
				)
			p.Material = hell and Enum.Material.Neon or Enum.Material.Glass
			p.Color = hell and gold or aus
		end
		if an and not orgel.IsPlaying then
			orgel:Play()
		end
		if not fahrt and orgel.IsPlaying then
			orgel:Stop()
		end
		orgel.Volume = if pause then 0.22 elseif an then (aktiv and 0.64 or 0.44) else 0
		orgel.PlaybackSpeed = if pause then 0.75 elseif aktiv then ({ 0.92, 1.13, 0.96, 1.19 })[n + 1] or 1 else 0.8
		heim.Brightness = if pause or hand then 3.5 + math.sin(t * 3) else 0
		puls.Brightness = if fund
			then (hand and 0.7 or 5 + math.sin(t * 3) * 1.5)
			elseif nacht then 0.24
			else ende and 3 or (an and (1.8 + math.sin(t * 4) * 0.65 + ruf * 4) or 0)
		platz.Brightness = fahrt and (t < 4.7 and 0.6 or (t < 5.05 and 6 or 0)) or 0
		birne.Color = t < 5.05 and gold or aus
		birne.Transparency = if fahrt and t >= 5.05 then 1 else 0
		for i, p in kreise do
			local hell = n >= i or (an and i == n + 1 and math.sin(t * 4) > 0.45)
			p.Material = hell and Enum.Material.Neon or Enum.Material.Metal
			p.Color = hell and gold or aus
		end
		-- Bis zur Kurbel und auf dem Rückweg dieselbe Spur. Die Knickstelle
		-- führt um die Reling herum, die Lampen wechseln nur die Laufrichtung.
		if fund ~= spur then
			spur = fund
			for p, i in weg do
				local seite = p:GetAttribute("Seite") or math.sign(p.Position.X)
				p:SetAttribute("Seite", seite)
				if fund then
					local von, zum, anteil = V(0, 0.16, 19), V(fund.X, 0.16, fund.Z), i / 7
					if fund.Z < 0 then
						local ecke = V(math.sign(fund.X) * 20, 0.16, 18)
						if i <= 3 then
							zum, anteil = ecke, i / 3
						else
							von, anteil = ecke, (i - 3) / 4
						end
					end
					p.CFrame = CFrame.lookAt(von, zum) * CFrame.new(seite * 0.55, 0, -anteil * (zum - von).Magnitude)
				else
					p.CFrame = CFrame.new(seite * 3.6, 0.16, 51 - (i - 1) * 6) * CFrame.Angles(0, -seite * 0.5, 0)
				end
			end
		end
		for p, i in weg do
			local lauf = if fund and hand then 7 - i else i
			p.Color = (ende or (an and not nacht and (t * 2.8 - lauf) % 6 < 1.7)) and gold or aus
		end
		for i, p in strahler do
			local aktivHier = karte:GetAttribute("Strahler") == i
			local sichtbar = fahrt
				and (t >= 45 or n > 0)
				and karte:GetAttribute("Allein")
				and (aktivHier or karte:GetAttribute("Licht" .. i))
			p[1].Transparency = sichtbar and 0 or 1
			p[3].Transparency = p[1].Transparency
			p[1].Material = Enum.Material.Neon
			p[2].Enabled = aktivHier and not dunkel and fahrt
			if figur.PrimaryPart and sichtbar then
				p[1].CFrame = CFrame.lookAt(K.strahler[i], figur.PrimaryPart.Position + V(0, 1.9, 0))
			end
		end
	end
	return { bild = bild, klang = klang }
end
return M
