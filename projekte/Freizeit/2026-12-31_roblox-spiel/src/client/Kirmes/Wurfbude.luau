-- Die Wurfbude auf dem Handy: bewegt Ziele, Rollladen, Lampen und die lange Hand, lässt Bälle fliegen und Maskensplitter springen.
-- Entscheidet nichts. Orte und Helligkeit rechnet es mit denselben Formeln wie der Server (shared/Kirmes/Wurf.luau).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local W = require(Shared:WaitForChild("Kirmes"):WaitForChild("Wurf"))
local Anzeige = require(script.Parent.Parent:WaitForChild("Anzeige"))
local neu, rund = Anzeige.bau.neu, Anzeige.bau.rund
local v3, rgb = Vector3.new, Color3.fromRGB
local AUS, WARM = rgb(70, 48, 30), rgb(255, 190, 96)
local ROT, ELFENBEIN, HOLZ = rgb(150, 36, 32), rgb(232, 216, 184), rgb(150, 112, 70)
local GLATT, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local M = {}

-- Ein Gesicht auf der Tafel: das Roblox-Bild des Spielers oder ein einfaches gemaltes
local function gesicht(tafel, p)
	local alt = tafel:FindFirstChild("Gesicht")
	if alt then
		alt:Destroy()
	end
	local f = neu("SurfaceGui", "Gesicht", tafel, {
		Face = Enum.NormalId.Back, -- zu den Spielern
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(200, 200),
		LightInfluence = 0.4,
	})
	if p and p.UserId and p.UserId > 0 then
		rund(neu("ImageLabel", "Bild", f, {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = `rbxthumb://type=AvatarHeadShot&id={p.UserId}&w=150&h=150`,
		}))
		return
	end
	local function fleck(x, y, b, h, farbe)
		rund(neu("Frame", "Fleck", f, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(b, h),
			BackgroundColor3 = farbe,
			BorderSizePixel = 0,
		}))
	end
	local hell, dunkel = rgb(240, 196, 120), rgb(50, 32, 24)
	fleck(0.5, 0.5, 0.86, 0.86, hell)
	fleck(0.34, 0.42, 0.12, 0.17, dunkel)
	fleck(0.66, 0.42, 0.12, 0.17, dunkel)
	fleck(0.5, 0.66, 0.42, 0.2, dunkel)
	fleck(0.5, 0.6, 0.46, 0.16, hell) -- aus dem Oval wird ein Lächeln
end

-- k: { karte, figur, me, gui, remote }
function M.neu(k)
	local api = {}
	local bude, gesucht
	local ruhe = {} -- Teil -> Lage, bezogen auf die Ruhelage seines Modells
	local baelle, splitter = {}, {}
	local meiner -- der eigene Ball, der schon fliegt, bevor der Server antwortet
	local gemalt = {} -- Tafel -> Spieler

	local function setze(modell, lage, sichtbar)
		local null = modell:GetAttribute("Ruhe")
		for _, p in modell:GetChildren() do
			if p:IsA("BasePart") then
				ruhe[p] = ruhe[p] or null:ToObjectSpace(p.CFrame)
				p.LocalTransparencyModifier = sichtbar and 0 or 1
				if sichtbar then
					p.CFrame = lage * ruhe[p]
				end
				for _, g in p:GetChildren() do
					if g:IsA("SurfaceGui") then
						g.Enabled = sichtbar
					end
				end
			end
		end
	end
	local function leuchte(p, hell)
		p.Color = AUS:Lerp(WARM, hell)
		p.Material = hell > 0.3 and NEON or GLATT
	end

	------------------------------------------------------------------ Ziele
	local function lies(m)
		return {
			Art = m:GetAttribute("Art"),
			Reihe = m:GetAttribute("Reihe"),
			X = m:GetAttribute("X"),
			Weite = m:GetAttribute("Weite"),
			Takt = m:GetAttribute("Takt"),
			Seit = m:GetAttribute("Seit"),
			Auf = m:GetAttribute("Auf"),
			Ab = m:GetAttribute("Ab"),
			Wucht = m:GetAttribute("Wucht"),
		}
	end
	-- Zu mehreren sieht jeder das Gesicht eines Freundes, allein das eigene
	local function male(m)
		local tafel = m:FindFirstChild("Tafel")
		if not tafel then
			return
		end
		local freunde = {}
		for _, p in Players:GetPlayers() do
			if p ~= k.me then
				table.insert(freunde, p)
			end
		end
		local p = #freunde > 0 and freunde[(m:GetAttribute("Nr") - 1) % #freunde + 1] or k.me
		if gemalt[tafel] ~= p then
			gemalt[tafel] = p
			gesicht(tafel, p)
		end
	end
	local function zielschritt(m, akt, s, t)
		local z = lies(m)
		if not z.Art or not z.Auf or not z.Ab or z.Wucht == nil then
			return -- noch nicht vollständig angekommen
		end
		local da = t >= z.Auf and t < z.Ab + (z.Wucht and W.UM or W.AB)
		if z.Art == "Gesicht" then
			male(m)
		end
		local lage = da and W.lage(z, t) or CFrame.new()
		if z.Art == "Letzte" then
			-- Die Hand nimmt sie mit: erst ein Zittern, dann nach hinten durch das Loch
			local weg = W.geholt(akt, s)
			da = da and weg < 1 and (akt == "Letzte" or akt == "Hand")
			local zittern = akt == "Hand" and s > 0.6 and s < 1 and 0.05 * math.sin(s * 40) or 0
			lage = CFrame.new(0, 0.1 * weg, -3 * weg) * lage * CFrame.Angles(-0.5 * weg, 0, zittern)
		end
		setze(m, lage, da)
	end

	------------------------------------------------------------------ Rollladen, Lampen, Licht, Hand, Deckel
	local function buehne(akt, s, t)
		local offen = W.rollladen(akt, s)
		for _, p in bude.Rollladen:GetChildren() do
			local r = p:GetAttribute("Ruhe")
			if p.Name == "Schein" then
				p.LocalTransparencyModifier = offen > 0.55 and 1 or offen / 0.55
				local glut = 0.85 + 0.15 * math.sin(t * 1.3)
				p.Color = rgb(150 * glut, 82 * glut, 28 * glut)
			elseif r then
				local y = r.Position.Y + offen * 5.8
				p.LocalTransparencyModifier = y > 9 and 1 or 0
				p.CFrame = r + v3(0, math.min(y, 9) - r.Position.Y, 0)
			end
		end
		local innen, strahl, vorn = W.licht(akt, s, t)
		for name, hell in { Innenlicht = innen, Strahler = strahl, Vorlicht = vorn } do
			local teil = bude:FindFirstChild(name)
			local l = teil and teil:FindFirstChild("Licht")
			if l then
				l.Brightness = hell * l:GetAttribute("Hell")
			end
		end
		-- Birnen an der Markise: vorher glimmen ein paar, offen läuft ein ruhiges Lauflicht, im Dunkeln sind sie aus
		for _, p in bude.Kette:GetChildren() do
			local nr = p:GetAttribute("Nr")
			local hell = 0
			if akt == "Zu" then
				hell = nr % 3 == 0 and 0.5 + 0.2 * math.sin(t * 1.9 + nr * 2) or 0
			elseif akt == "Fertig" then
				hell = 1
			elseif innen > 0.5 then
				hell = 0.55 + 0.45 * math.sin(t * (akt == "Pause" and 7 or 3) - nr * 1.4)
			end
			leuchte(p, hell)
		end
		local lampen = bude:FindFirstChild("Lampen")
		local stand = (k.karte:GetAttribute("BudeStand") or 0) * W.LAMPEN
		for _, p in lampen and lampen:GetChildren() or {} do
			-- Die nächste Lampe wird langsam heller, so zählt jeder Treffer sichtbar
			local hell = math.clamp(stand + 0.001 - p:GetAttribute("Nr") + 1, 0, 1)
			hell = hell >= 1 and 1 or hell * 0.5
			if akt == "Pause" then
				hell *= 0.7 + 0.3 * math.cos(s * 9)
			elseif akt ~= "Zu" and innen < 0.5 then
				hell *= 0.25 + 0.75 * innen -- im Dunkeln glimmen sie nur
			end
			leuchte(p, hell)
		end
		local deckel = bude:FindFirstChild("Deckel")
		if deckel then
			local auf = W.deckel(akt, s)
			setze(deckel, deckel:GetAttribute("Ruhe") * CFrame.new(0, -2.7 * auf, 0), auf < 1)
		end
		local hand = bude:FindFirstChild("Hand")
		if hand then
			local weit = W.hand(akt, s)
			setze(hand, CFrame.new(0, -0.15 * (1 - weit), -3.2 * (1 - weit)) * hand:GetAttribute("Ruhe"), weit > 0.02)
		end
	end

	------------------------------------------------------------------ Bälle und Splitter, nur auf diesem Handy
	local function stueck(name, groesse, farbe, stoff)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size, p.Color, p.Material = groesse, farbe, stoff
		p.Parent = bude
		return p
	end
	local wechsel = 0
	local function ball(von, nach, ab, an, was)
		wechsel += 1
		local farbe = wechsel % 2 == 0 and ROT or ELFENBEIN
		local p = stueck("Wurfball", v3(0.5, 0.5, 0.5), farbe, Enum.Material.Fabric)
		p.Shape = Enum.PartType.Ball
		local b = { teil = p, von = von, nach = nach, ab = ab, an = math.max(an, ab + 0.08), was = was }
		p.CFrame = CFrame.new(von)
		table.insert(baelle, b)
		return b
	end
	local function zerspringe(ort, t)
		for i = 1, 6 do
			local a = i * math.pi / 3 + 0.4
			local gross = 0.16 + 0.05 * (i % 3)
			local p = stueck(
				"Splitter",
				v3(gross * 1.6, gross, 0.08),
				i % 3 == 0 and ROT or i % 3 == 1 and HOLZ or ELFENBEIN,
				Enum.Material.Wood
			)
			p.CFrame = CFrame.new(ort)
			table.insert(splitter, {
				teil = p,
				ort = ort + v3(0, 0, 0.3),
				seit = t,
				tempo = v3(math.cos(a) * 3.4, 2.4 + math.sin(a) * 2.6, 2.2 + i % 3),
				dreh = 5 + i,
			})
		end
	end
	local function fliegen(t)
		for i = #baelle, 1, -1 do
			local b = baelle[i]
			local x = (t - b.ab) / (b.an - b.ab)
			if x < 1 then
				b.teil.CFrame = CFrame.new(W.ball(b.von, b.nach, math.max(0, x)))
			elseif b.was == nil and t - b.ab < 0.8 then
				-- Ein eigener Ball ohne Antwort wartet kurz auf den Server
				b.teil.CFrame = CFrame.new(b.nach)
			else
				if b.was == "Maske" or b.was == "Gesicht" then
					zerspringe(b.nach, t)
				end
				b.teil:Destroy()
				table.remove(baelle, i)
			end
		end
		for i = #splitter, 1, -1 do
			local p = splitter[i]
			local s = t - p.seit
			if s > 0.8 then
				p.teil:Destroy()
				table.remove(splitter, i)
			else
				local ort = p.ort + p.tempo * s - v3(0, 11 * s * s, 0)
				p.teil.CFrame = CFrame.new(ort) * CFrame.Angles(p.dreh * s, p.dreh * 0.7 * s, 0)
				p.teil.Transparency = math.max(0, s - 0.5) / 0.3
			end
		end
	end
	local function handort()
		return workspace.CurrentCamera.CFrame * v3(0.55, -0.6, -1.2)
	end

	-- Auf Wunsch sofort beim Druck auf „Werfen“: Der eigene Ball fliegt los, ohne auf den Server zu warten
	function api.wurf(richtung)
		local r = k.me.Character and k.me.Character.PrimaryPart
		local t = workspace:GetServerTimeNow()
		if not bude or not r or not k.me:GetAttribute("AmStand") or (meiner and t - meiner.ab < W.PAUSE) then
			return
		end
		local augen = r.Position + v3(0, W.KOPF, 0)
		local nach = W.vorbei(augen, richtung)
		meiner = ball(handort(), nach, t, t + W.flugdauer(augen, nach), nil)
	end
	function api.post(name, d)
		if name ~= "Bude" or not bude or d.art ~= "Wurf" then
			return
		end
		local t = workspace:GetServerTimeNow()
		if d.wer ~= k.me.Name then
			ball(d.von, d.nach, t, d.an, d.was)
		elseif meiner and meiner.teil.Parent and t - meiner.ab < 0.8 then
			meiner.nach, meiner.was = d.nach, d.was
			meiner.an = math.max(d.an, t + 0.04)
			meiner = nil
		else
			ball(handort(), d.nach, t, d.an, d.was)
		end
	end
	function api.bild(_, _, _)
		local t = workspace:GetServerTimeNow()
		if bude and not bude.Parent then
			bude = nil
			for _, liste in { ruhe, baelle, splitter, gemalt } do
				table.clear(liste)
			end
			meiner = nil
		end
		if not bude then
			if gesucht and t - gesucht < 0.5 then
				return
			end
			gesucht = t
			for _, m in CollectionService:GetTagged("Wurfbude") do
				-- Rollladen und Kette kommen vielleicht einen Augenblick später an
				if m:FindFirstChild("Rollladen") and m:FindFirstChild("Kette") and m:GetAttribute("Akt") then
					bude = m
				end
			end
			if not bude then
				return
			end
		end
		local akt, s = bude:GetAttribute("Akt"), math.max(0, t - bude:GetAttribute("AktSeit"))
		buehne(akt, s, t)
		for _, m in bude:GetChildren() do
			if m.Name == "Ziel" then
				zielschritt(m, akt, s, t)
			end
		end
		fliegen(t)
	end
	return api
end

return M
