-- Licht und kleine Bilder in der Nacht auf Hasans Kirmes: Taschenlampen, Kartenlampen, schwarze Karte über dem Freund,
-- Chip, fliegende Bälle, Konfetti, goldener Fluchtweg und das Karussell, das sich von allein dreht.
-- Nur eine Lampe wirft Schatten: die eigene. Alle Teile entstehen einmal am Anfang oder beim ersten Gebrauch.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local J = require(Shared:WaitForChild("Kirmes"):WaitForChild("Jagd"))
local Client = script.Parent.Parent
local Hasan = require(Client:WaitForChild("Monster"):WaitForChild("Hasan"))
local M = {}
local GOLD = Color3.fromRGB(255, 184, 78)
local WARM = Color3.fromRGB(255, 192, 118)
local KALT = Color3.fromRGB(110, 150, 200)
local GLUT = Color3.fromRGB(255, 120, 34)
local SCHWARZ = Color3.fromRGB(8, 6, 9)
local AUS = Color3.fromRGB(58, 50, 42)
local V = Vector3.new

-- Diese Lampen brennen in der Nacht noch, mit diesem Anteil ihrer Helligkeit. Alle anderen sind aus
local NACHT = {
	Kassenbirne = 0.55,
	Radlampe = 0.6,
	Zeltbirne = 0.6,
	Wagenlampe = 0.3,
	Suedlampe = 0.45,
	Spiegellampe1 = 0.35,
	Bahnlampe1 = 0.35,
	Lichtquelle = 0.3, -- Scheinwerfer im Zelt, heller, solange dort jemand sitzt
}
local DREHEN = 0.055 -- Karussell, im Bogenmaß je Sekunde

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for n, w in werte or {} do
		o[n] = w
	end
	o.Parent = eltern
	return o
end
local function teil(name, groesse, farbe, form)
	local p = neu("Part", name, nil, { Size = groesse, Transparency = farbe and 0 or 1 })
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if farbe then
		p.Color, p.Material = farbe, Enum.Material.Neon
	end
	if form then
		p.Shape = form
	end
	p.CFrame = CFrame.new(0, -60, 0)
	p.Parent = workspace
	return p
end
local function punktlicht(eltern, weite, farbe)
	return neu("PointLight", "Schein", eltern, { Color = farbe, Range = weite, Brightness = 0, Shadows = false })
end
-- Weicher Lichtfleck, den man auch durch den Dunst von weitem sieht
local function fleck(eltern, studs, farbe)
	local g = neu("BillboardGui", "Fleck", eltern, {
		Size = UDim2.fromScale(studs, studs),
		LightInfluence = 0,
		AlwaysOnTop = false,
		Enabled = false,
	})
	g.Adornee = eltern
	local ringe = {}
	for i, r in { { 1, 0.95 }, { 0.66, 0.9 }, { 0.38, 0.78 }, { 0.14, 0.15 } } do
		local f = neu("Frame", "Ring", g, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(r[1], r[1]),
			BackgroundColor3 = farbe,
			BackgroundTransparency = r[2],
			BorderSizePixel = 0,
		})
		neu("UICorner", "Rund", f, { CornerRadius = UDim.new(1, 0) })
		ringe[i] = { f, 1 - r[2] }
	end
	local zuletzt = -1
	return function(staerke)
		staerke = math.clamp(staerke, 0, 1)
		if math.abs(staerke - zuletzt) < 0.02 and staerke > 0 or staerke == zuletzt then
			return
		end
		zuletzt = staerke
		g.Enabled = staerke > 0
		for _, r in ringe do
			r[1].BackgroundTransparency = 1 - r[2] * staerke
		end
	end
end

function M.neu(k)
	local karte, figur, me = k.karte, k.figur, k.me

	------------------------------------------------------------------ Was in der Karte steht, auch wenn es spät ankommt
	local lampen, pfeile, pappfiguren = {}, {}, {}
	local scheibe, achse, startwinkel
	local winkel, seitDrehung = 0, 0
	local function sammle(o)
		if o.ClassName == "PointLight" or o.ClassName == "SpotLight" then
			local p = o.Parent
			if not p or not p:IsA("BasePart") then
				return
			end
			local name = p.Name
			local anteil = NACHT[name] or 0
			-- Mitten über der Budengasse und an einem der Platzmasten brennt noch je eine Birne
			if name == "Birne" and (p.Position - V(58, 7.6, 40)).Magnitude < 4 then
				anteil = 0.6
			elseif name == "Birne" and p.Position.X < -15 and p.Position.Z < 0 then
				anteil = 0.5
			end
			o.Shadows = false
			lampen[o] = {
				hell = o.Brightness,
				farbe = o.Color,
				anteil = anteil,
				teil = p,
				neon = p.Material == Enum.Material.Neon,
				teilfarbe = p.Color,
				versatz = (p.Position.X * 7 + p.Position.Z * 3) % 6,
				wert = -1,
			}
		elseif o:IsA("BasePart") and (o.Name == "Fluchtpfeil" or o.Name == "Pfeilspitze") then
			-- Aus Balken und Querbalken wird ein Pfeil: schmaler Schaft, Spitze als Raute
			if not o:GetAttribute("Geformt") then
				o:SetAttribute("Geformt", true)
				if o.Name == "Pfeilspitze" then
					o.Size = V(1.5, 0.06, 1.5)
					o.CFrame *= CFrame.Angles(0, math.pi / 4, 0)
				else
					o.Size = V(0.75, 0.05, 2.2)
				end
			end
			pfeile[o] = (o.Position - V(J.FLUCHT.tor[1], 0, J.FLUCHT.tor[2])).Magnitude
		elseif o.ClassName == "Model" and string.match(o.Name, "^Pappfigur_%d+$") then
			pappfiguren[tonumber(string.sub(o.Name, 11))] = o
		elseif
			scheibe
			and startwinkel
			and o.ClassName == "MeshPart"
			and o:GetAttribute("BauteilRuhe")
			and o:IsDescendantOf(scheibe)
		then
			-- Ein Teil, das erst jetzt ankommt, steht noch in der Ausgangslage
			o.CFrame = CFrame.Angles(0, winkel, 0) * o:GetAttribute("BauteilRuhe")
		end
	end
	local function findeScheibe()
		local modell = karte:FindFirstChild("Karussell")
		scheibe = modell and modell:FindFirstChild("KarussellScheibe")
		achse = scheibe and scheibe:FindFirstChild("Drehpunkt")
		startwinkel = achse and achse.CFrame
	end
	findeScheibe()
	karte.DescendantAdded:Connect(sammle)
	for _, o in karte:GetDescendants() do
		sammle(o)
	end

	------------------------------------------------------------------ Taschenlampen
	local taschen = {}
	local halt
	local function lampe(eigene)
		local p = teil("Handlicht", Vector3.one * 0.2)
		local l = neu("SpotLight", "SpotLight", p, {
			Range = eigene and 48 or 40,
			Angle = eigene and 84 or 76,
			Brightness = eigene and 4.6 or 3.4,
			Shadows = eigene,
			Color = Color3.fromRGB(255, 228, 194),
			Enabled = false,
		})
		return { p = p, l = l, hell = l.Brightness }
	end
	taschen[me] = lampe(true)
	-- Gefangen sieht man durch eine Pappfigur: nur ein schwacher blauer Schein, keine Lampe
	local pappblick = punktlicht(teil("Pappblick", Vector3.one * 0.2), 34, KALT)

	------------------------------------------------------------------ Schwarze Karte über dem Träger
	local zeichen = teil("Kartenzeichen", Vector3.one * 0.2)
	local zeichenlicht = punktlicht(zeichen, 11, KALT)
	local schild = neu("BillboardGui", "Karte", zeichen, {
		Size = UDim2.fromOffset(25, 38), -- bleibt auch in der Ferne gleich groß
		AlwaysOnTop = true,
		LightInfluence = 0,
		Enabled = false,
	})
	schild.Adornee = zeichen
	local papier = neu("Frame", "Papier", schild, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(0.86, 0.94),
		BackgroundColor3 = SCHWARZ,
		BorderSizePixel = 0,
	})
	neu("UICorner", "Ecke", papier, { CornerRadius = UDim.new(0, 4) })
	neu("UIStroke", "Rand", papier, { Color = GOLD, Thickness = 1.5 })
	local glut = neu("Frame", "Glut", papier, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(1, 3, 0, 4),
		BackgroundColor3 = GLUT,
		BorderSizePixel = 0,
	})
	neu("UICorner", "Rund", glut, { CornerRadius = UDim.new(1, 0) })

	------------------------------------------------------------------ Chip, Leuchtpunkt am Ziel, klappernde Pappfigur
	local chip = teil("Goldchip", V(0.22, 1.5, 1.5), GOLD, Enum.PartType.Cylinder)
	chip.Material = Enum.Material.Metal
	local kern = teil("Chipkern", V(0.26, 0.95, 0.95), GOLD, Enum.PartType.Cylinder)
	local chiplicht = punktlicht(chip, 15, GOLD)
	local chipfleck = fleck(chip, 5, GOLD)
	local ziel = teil("Zielschein", Vector3.one * 0.2)
	local ziellicht = punktlicht(ziel, 30, GOLD)
	local zielfleck = fleck(ziel, 11, GOLD)
	local zielstaerke = 0
	-- Jedes offene Fahrgeschäft leuchtet in seiner eigenen Farbe in die Ferne
	local leuchten = {}
	for name, f in J.FAHRTEN do
		local farbe = Color3.fromRGB(f.farbe[1], f.farbe[2], f.farbe[3])
		local p = teil("Fahrtschein", Vector3.one * 0.2)
		p.CFrame = CFrame.new(f.ort[1], 10, f.ort[2])
		leuchten[name] = { licht = punktlicht(p, 34, farbe), fleck = fleck(p, 13, farbe), wert = 0, ort = p.Position }
	end
	local strom = 1
	local stille, schwung = 0, 1 -- Stopptanz: wie dunkel es ist und wie schnell das Karussell fährt
	local klapper = teil("Klapperschein", Vector3.one * 0.2)
	local klapperlicht = punktlicht(klapper, 20, WARM)
	local klapperfleck = fleck(klapper, 8, WARM)
	local umriss = neu("Highlight", "Umriss", klapper, {
		FillColor = GOLD,
		OutlineColor = GOLD,
		FillTransparency = 1,
		OutlineTransparency = 1,
		Enabled = false,
	})
	local klapperSeit = -10

	------------------------------------------------------------------ Bälle in der Luft
	local fluege, naechster = {}, 0
	local function fliege(d)
		if typeof(d.von) ~= "Vector3" or typeof(d.tempo) ~= "Vector3" then
			return
		end
		naechster = naechster % 6 + 1
		local f = fluege[naechster]
		if not f then
			f = { p = teil("Flugball", Vector3.one * 0.95, Color3.fromRGB(255, 84, 52), Enum.PartType.Ball) }
			fluege[naechster] = f
		end
		f.von, f.v, f.g, f.dauer, f.seit =
			d.von, d.tempo, tonumber(d.schwere) or J.BALL.schwere, math.min(tonumber(d.dauer) or 1.5, 6), os.clock()
	end

	local api = {}
	function api.post(name, d)
		d = d or {}
		if name == "Flug" then
			fliege(d)
		elseif (name == "Vorhang" or name == "Getroffen") and typeof(d.ort) == "Vector3" then
			Hasan.wolke(CFrame.new(d.ort + V(0, name == "Vorhang" and 1 or 2, 0)), workspace)
		elseif name == "Klappern" then
			local m = pappfiguren[d.figur]
			local ort = typeof(d.ort) == "Vector3" and d.ort or (m and m:GetPivot().Position)
			if ort then
				klapper.CFrame = CFrame.new(ort + V(0, 3.5, 0))
				klapperSeit = os.clock()
				umriss.Adornee = m
			end
		end
	end

	local function wurzel(p)
		return p and p.Character and p.Character.PrimaryPart
	end
	local gold, flackerBis, flackerAb, takt = 0, 0, 0, 0

	local function taschenlampen(dt, spielt, kamera, matt)
		for _, p in Players:GetPlayers() do
			local w = wurzel(p)
			local e = taschen[p]
			if not e then
				e = lampe(false)
				taschen[p] = e
			end
			local an = spielt
				and w ~= nil
				and not p:GetAttribute("Versteckt")
				and not p:GetAttribute("Gefangen")
				and not p:GetAttribute("Draussen")
			if e.l.Enabled ~= an then
				e.l.Enabled = an
			end
			if an and p == me then
				-- Die Hand folgt dem Blick mit einem Hauch Verspätung
				local cf = kamera.CFrame
				halt = halt and halt:Lerp(cf.Rotation, 1 - math.exp(-13 * dt)) or cf.Rotation
				e.p.CFrame = CFrame.new(cf.Position) * halt * CFrame.new(0.32, -0.3, -0.1)
				e.l.Brightness = e.hell * matt
			elseif an then
				e.p.CFrame = w.CFrame * CFrame.new(0.4, 1.3, -0.8)
			end
		end
		for p, e in taschen do
			if not p.Parent then
				e.p:Destroy()
				taschen[p] = nil
			end
		end
	end

	local function kartenlampen(t, spielt, schluss, matt, besetzt)
		for l, d in lampen do
			if not l.Parent then
				lampen[l] = nil
				continue
			end
			local wert = spielt and d.anteil * (d.teil.Name == "Lichtquelle" and besetzt and 3 or 1) or 0
			-- Alte Birnen: sehr langsames Atmen, nie ein Blitz
			wert *= (0.9 + 0.1 * math.sin(t * 0.9 + d.versatz)) * matt
			wert *= strom
			wert = math.max(wert, gold * 1.5, schluss and d.anteil * 0.5 or 0)
			wert *= 1 - 0.94 * stille
			if math.abs(wert - d.wert) > 0.01 then
				local an = wert > 0.01
				if an ~= d.an then
					d.an = an
					l.Enabled = an
					if d.neon then
						d.teil.Material = an and Enum.Material.Neon or Enum.Material.Glass
						d.teil.Color = an and d.teilfarbe or AUS
					end
				end
				d.wert = wert
				l.Brightness = d.hell * wert
				l.Color = d.farbe:Lerp(GOLD, gold)
			end
		end
	end

	function api.bild(dt, phase, t)
		local kamera = workspace.CurrentCamera
		if not kamera then
			return
		end
		local uhr, jetzt = os.clock(), workspace:GetServerTimeNow()
		local spielt = phase == "Nacht" or phase == "Finale" or phase == "Flucht"
		local ende = phase == "Ende"
		local hier = kamera.CFrame.Position
		local wo = karte:GetAttribute("Chip") or ""
		local frei = phase == "Flucht" or phase == "Finale" or (ende and karte:GetAttribute("Gut") == true)
		gold = math.clamp(gold + (frei and dt / 3 or -dt / 1.5), 0, 1)
		-- Finale: Hört die Orgel auf, geht das Licht aus und das Karussell bleibt stehen
		local tanz = phase == "Finale" and karte:GetAttribute("Tanz") or nil
		local finster = tanz == "Stottern" and 0.5 or (tanz == "Stille" or tanz == "") and 1 or 0
		stille += math.clamp(finster - stille, -dt / 0.6, dt / 0.35)
		local schub = tanz == nil and 1 or finster > 0.9 and 0 or 2
		schwung += math.clamp(schub - schwung, -dt * 7, dt * 2)

		-- Hasan ganz nah: Das Licht sackt zweimal langsam ab und erholt sich. Danach lange nicht mehr
		local h = figur and (figur.PrimaryPart or figur:FindFirstChild("HumanoidRootPart"))
		if spielt and h and figur:GetAttribute("Da") ~= false and uhr > flackerAb then
			if (h.Position - hier).Magnitude < 24 then
				flackerBis, flackerAb = uhr + 2.2, uhr + 16
			end
		end
		local matt = 1
		if uhr < flackerBis then
			local s = math.sin((flackerBis - uhr) / 2.2 * 2 * math.pi)
			matt = 1 - 0.72 * s * s
		end
		taschenlampen(dt, spielt, kamera, matt)

		local besetzt = false
		for _, p in Players:GetPlayers() do
			besetzt = besetzt or p:GetAttribute("Gefangen") == true
		end
		kartenlampen(t, spielt, ende, matt, besetzt)
		local pappe = spielt and me:GetAttribute("Gefangen") == true
		pappblick.Brightness = pappe and 0.9 or 0
		if pappe then
			pappblick.Parent.CFrame = kamera.CFrame
		end

		-- Karussell: dreht sich langsam von allein. Nur wenn jemand in der Nähe ist und höchstens 30-mal je Sekunde
		if not startwinkel or not scheibe.Parent then
			if uhr % 1 < dt then
				findeScheibe()
			end
		elseif spielt or ende then
			winkel = (winkel + dt * DREHEN * (1 + 0.35 * math.sin(t * 0.37)) * (1 + 2 * gold) * schwung) % (2 * math.pi)
			seitDrehung += dt
			if seitDrehung > 1 / 31 and hier.Magnitude < 95 then
				seitDrehung = 0
				scheibe:PivotTo(CFrame.Angles(0, winkel, 0) * startwinkel)
			end
		end

		-- Schwarze Karte über dem Träger. Der Träger selbst hat sie in der Hand
		local name = karte:GetAttribute("KarteBei") or ""
		local traeger = spielt and name ~= "" and Players:FindFirstChild(name)
		local w = traeger and wurzel(traeger)
		schild.Enabled = w ~= nil and w ~= false and traeger ~= me
		zeichenlicht.Brightness = w and (traeger == me and 0.35 or 0.9) + 0.15 * math.sin(t * 2) or 0
		if w then
			zeichen.CFrame = CFrame.new(w.Position + V(0, 4.1 + 0.12 * math.sin(t * 1.8), 0))
			local rest = math.clamp(1 - (jetzt - (karte:GetAttribute("KarteSeit") or jetzt)) / J.KARTE.dauer, 0, 1)
			papier.Size = UDim2.fromScale(0.86, 0.16 + 0.78 * rest)
			glut.BackgroundColor3 = GLUT:Lerp(GOLD, 0.5 + 0.4 * math.sin(t * 2.3))
		end

		-- Goldener Chip: auf dem Tresen oder über dem, der ihn trägt
		local chipOrt
		if spielt and wo == "Liegt" then
			chipOrt = karte:GetAttribute("ChipOrt")
			chipOrt = typeof(chipOrt) == "Vector3" and chipOrt + V(0, 0.9 + 0.15 * math.sin(t * 2), 0) or nil
		end
		if chipOrt then
			chip.CFrame = CFrame.new(chipOrt) * CFrame.Angles(0, t * 1.8, 0)
		elseif chip.Position.Y > -50 then
			chip.CFrame = CFrame.new(0, -60, 0)
		end
		kern.CFrame = chip.CFrame
		chiplicht.Brightness = chipOrt and 2.4 + 0.5 * math.sin(t * 2.6) or 0
		chipfleck(chipOrt and (chipOrt - hier).Magnitude > 9 and 0.8 or 0)

		-- Offene Fahrgeschäfte. Beim Stromausfall sind sie das einzige Licht auf dem Platz
		local aus = (karte:GetAttribute("Strom") or 0) > jetzt and spielt
		strom = math.clamp(strom + (aus and -dt / 0.5 or dt / 2.5), 0, 1)
		local zu = (karte:GetAttribute("ZuBis") or 0) > jetzt
		for fahrt, l in leuchten do
			local wie = karte:GetAttribute(fahrt)
			local soll = phase == "Nacht" and not zu and (wie == "Zu" or wie == "Offen" or wie == "Laeuft") and 1 or 0
			l.wert = math.clamp(l.wert + (soll - l.wert > 0 and dt / 1.5 or -dt / 1.5), 0, 1)
			if soll == 1 and l.wert > 0.98 then
				l.wert = 1
			end
			l.licht.Brightness = l.wert * (1.9 + (1 - strom) * 1.2 + 0.35 * math.sin(t * 1.2 + l.ort.X))
			l.fleck(l.wert * math.clamp(((l.ort - hier).Magnitude - 16) / 30, 0, 0.85))
		end
		-- Auf der Flucht zeigt ein einziger Leuchtpunkt zum Tor
		local hin
		if phase == "Flucht" then
			hin = V(J.FLUCHT.tor[1], 9, J.FLUCHT.tor[2] - 1)
		end
		if hin and (ziel.Position - hin).Magnitude > 0.5 then
			zielstaerke = math.max(0, zielstaerke - dt * 3)
			if zielstaerke == 0 then
				ziel.CFrame = CFrame.new(hin)
			end
		else
			zielstaerke = math.clamp(zielstaerke + (hin and dt / 2 or -dt), 0, 1)
		end
		ziellicht.Brightness = zielstaerke * (1.7 + 1.6 * gold + 0.3 * math.sin(t * 1.3))
		zielfleck(zielstaerke * math.clamp(((ziel.Position - hier).Magnitude - 14) / 18, 0, 1))

		-- Klappernde Pappfigur: leuchtet weich auf, auch durch Wände zu ahnen
		local kl = (uhr - klapperSeit) / 1.9
		local schein = spielt and kl < 1 and math.sin(kl * math.pi) or 0
		klapperlicht.Brightness = 3.2 * schein
		klapperfleck(0.9 * schein)
		umriss.Enabled = schein > 0 and umriss.Adornee ~= nil
		if schein > 0 then
			umriss.FillTransparency, umriss.OutlineTransparency = 1 - 0.3 * schein, 1 - 0.8 * schein
		end

		-- Bälle
		for _, f in fluege do
			if f.seit then
				local s = uhr - f.seit
				if s > f.dauer then
					f.seit = nil
					f.p.CFrame = CFrame.new(0, -60, 0)
				else
					f.p.CFrame = CFrame.new(f.von + f.v * s - V(0, f.g * s * s / 2, 0))
				end
			end
		end

		-- Der Weg zum Tor: goldene Pfeile, über die eine langsame Welle zum Ausgang läuft
		takt += dt
		if takt > 0.1 then
			takt = 0
			for p, weit in pfeile do
				if not p.Parent then
					pfeile[p] = nil
				elseif gold > 0 and not tanz then
					local welle = 0.5 + 0.5 * math.sin(t * 3 + weit * 0.16)
					p.Material = Enum.Material.Neon
					p.Transparency = 1 - gold * (0.45 + 0.5 * welle)
					p.Color = AUS:Lerp(GOLD, 0.45 + 0.55 * welle)
				elseif p.Transparency < 1 then
					p.Transparency = 1
				end
			end
		end
	end
	return api
end
return M
