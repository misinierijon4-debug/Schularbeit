-- Spielt Vorspann und Schlussbild (Drehbuch: src/shared/Drehbuch.luau, Kulisse: karte/intro.luau).
-- Der Server sagt über das Spieler-Attribut "Film", was läuft: "lang", "kurz" oder "aus" (src/server/Vorspann.luau).
-- Wichtigste Regel: Kamera, Licht und Steuerung kommen immer zurück, auch bei einem Fehler.
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local Drehbuch = require(shared:WaitForChild("Drehbuch"))
local HandyStart = require(shared:WaitForChild("HandyStart"))
local Posen = require(shared:WaitForChild("MonsterPosen"))
local Toene = require(shared:WaitForChild("Toene"))
local Sprache = require(shared:WaitForChild("Sprache"))
local Zeiten = require(shared:WaitForChild("ToeneZeiten")) :: { [string]: any }
local FilmZeiten = require(shared:WaitForChild("FilmZeiten"))
local MusikZeiten = require(shared:WaitForChild("MusikZeiten"))
local Zettel = require(shared:WaitForChild("Zettel"))
local Buehne = require(script:WaitForChild("Buehne"))

local CREME, SAND, DUNKEL = Color3.fromRGB(243, 227, 200), Color3.fromRGB(196, 176, 146), Color3.fromRGB(20, 12, 8)
local URSPRUNG = CFrame.new(Drehbuch.ORT[1], Drehbuch.ORT[2], Drehbuch.ORT[3])
local SPAETESTENS = Drehbuch.GRENZE + 12 -- dann räumt der Film auf, egal was der Server sagt

local M = {}

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

------------------------------------------------------------------ Bildschirm: Blende, Balken, Texte, Knopf
local function leinwand(gui, breit, ueberspringen)
	local schwarz = neu("Frame", "Schwarz", breit, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BorderSizePixel = 0,
	})
	for i, y in { 0, 1 } do
		neu("Frame", "Balken" .. i, breit, {
			AnchorPoint = Vector2.new(0, y),
			Position = UDim2.fromScale(0, y),
			Size = UDim2.fromScale(1, 0.085),
			BackgroundColor3 = Color3.new(),
			BorderSizePixel = 0,
			ZIndex = 2,
		})
	end
	local function zeile(name, y, hoehe, gross, schrift, farbe)
		local l = neu("TextLabel", name, gui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, y),
			Size = UDim2.fromScale(0.72, hoehe),
			BackgroundTransparency = 1,
			Font = schrift,
			Text = "",
			TextColor3 = farbe,
			TextScaled = true,
			TextTransparency = 1,
			TextStrokeColor3 = Color3.new(),
			TextStrokeTransparency = 1,
			ZIndex = 3,
		})
		neu("UITextSizeConstraint", "Schrift", l, { MaxTextSize = gross, MinTextSize = 8 })
		return l
	end
	local titel, unter =
		zeile("Titel", 0.44, 0.15, 54, Enum.Font.Oswald, CREME),
		zeile("Untertitel", 0.56, 0.06, 20, Enum.Font.GothamMedium, SAND)
	local satz = zeile("Text", 0.82, 0.085, 28, Enum.Font.GothamBold, CREME)

	-- Klein und unauffällig, aber noch gut mit dem Daumen zu treffen. Modal gibt am PC die Maus frei.
	local knopf = neu("TextButton", "Ueberspringen", gui, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -10),
		Size = UDim2.fromOffset(124, 40),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.6,
		AutoButtonColor = false,
		Modal = true,
		Text = Sprache.t("Überspringen  »"),
		TextSize = 13,
		TextTransparency = 0.25,
		Font = Enum.Font.GothamMedium,
		TextColor3 = CREME,
		ZIndex = 5,
	})
	neu("UICorner", "Rund", knopf, { CornerRadius = UDim.new(1, 0) })
	neu("UIStroke", "Rand", knopf, {
		Color = CREME,
		Transparency = 0.8,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	knopf.Activated:Connect(ueberspringen)

	local L = { schwarz = schwarz, knopf = knopf }
	function L.text(text, sicht)
		local gross = text and text.titel
		for l, inhalt in
			{
				[titel] = gross and text.text or "",
				[unter] = gross and text.unter or "",
				[satz] = text and not gross and text.text or "",
			}
		do
			inhalt = Sprache.t(inhalt)
			if l.Text ~= inhalt then
				l.Text = inhalt
			end
			l.TextTransparency = 1 - sicht
			l.TextStrokeTransparency = 1 - 0.7 * sicht
		end
	end
	return L
end

------------------------------------------------------------------ Choco-Alan im Film
local function darsteller(vorlage)
	local modell = vorlage:Clone()
	modell.Name = "Filmfigur"
	local wurzel = modell.PrimaryPart
	local gelenke, haeute, augen = {}, {}, {}
	for _, o in modell:GetDescendants() do
		if o:IsA("Motor6D") then
			gelenke[o.Name] = o
		elseif o:IsA("BasePart") and o ~= wurzel then
			o.CastShadow = true
			-- Die echte Figur nennt sie „Glut“, der Platzhalter „Auge“
			if string.find(o.Name, "Glut") or string.match(o.Name, "^Auge%-?%d") then
				table.insert(augen, { teil = o, farbe = o.Color, licht = o:FindFirstChildOfClass("PointLight") })
			elseif o.Transparency < 1 then
				local haut = o:FindFirstChildOfClass("SurfaceAppearance")
				table.insert(haeute, {
					teil = o,
					farbe = o.Color,
					stoff = o.Material,
					spiegel = o.Reflectance,
					haut = haut,
					hautfarbe = haut and haut.Color,
					bild = o:IsA("MeshPart") and o.TextureID or nil,
				})
			end
		end
	end
	local api = { modell = modell }
	local letzteFarbe, letzteGlatt
	function api.faerbe(farbe, glatt)
		if farbe == letzteFarbe and glatt == letzteGlatt then
			return
		end
		letzteFarbe, letzteGlatt = farbe, glatt
		for _, h in haeute do
			local p = h.teil
			if h.haut then
				-- Ohne Haut bleibt nur die Form: eine glatte Figur aus Schokolade
				h.haut.Parent = if glatt then nil else p
				h.haut.Color = farbe or h.hautfarbe
			end
			if h.bild then
				p.TextureID = glatt and "" or h.bild
			end
			p.Color = glatt and farbe or h.farbe
			p.Material = glatt and Enum.Material.SmoothPlastic or h.stoff
			p.Reflectance = glatt and 0.05 or h.spiegel
		end
	end
	function api.stelle(a, glut, ort, dreh)
		wurzel.Anchored = true
		wurzel.CFrame = CFrame.new(ort) * CFrame.Angles(0, dreh, 0)
		local pose = Posen.berechne(a.zustand, a.t, Posen.schrittphase(a.zustand, a.weg), a.tempo)
		for name, g in pose do
			local motor = gelenke[name]
			if motor then
				motor.Transform = CFrame.new(0, g.hoch, 0) * CFrame.Angles(math.rad(g.x), math.rad(g.y), math.rad(g.z))
			end
		end
		for _, e in augen do
			e.teil.Material = glut > 0.02 and Enum.Material.Neon or Enum.Material.SmoothPlastic
			e.teil.Color = glut > 0.02 and Color3.new():Lerp(e.farbe, math.min(1, 0.25 + glut))
				or Color3.fromRGB(12, 6, 4)
			if e.licht then
				e.licht.Enabled = glut > 0.02
				e.licht.Brightness = 1.6 * glut
				e.licht.Range = 7
			end
		end
		if modell.Parent ~= workspace then
			modell.Parent = workspace
		end
	end
	function api.weg()
		if modell.Parent then
			modell.Parent = nil
		end
	end
	return api
end

------------------------------------------------------------------ Ton
-- Am besten die fertige Tonspur. Fehlt sie noch oder lädt sie nicht, einzelne Geräusche aus Alans Datei.
local MUSIK = { lang = "Filmlang", kurz = "Filmkurz", schluss = "Filmschluss" }
-- Hält einen Ton im Takt mit dem Bild, auch wenn das Handy einmal hakt
local function mitlauf(s, start, dauer)
	local naechster = 0
	return function(t)
		if t >= dauer then
			s:Stop()
		elseif not s.IsPlaying then
			if t < dauer - 0.2 then
				s.TimePosition = start + t
				s:Play()
				naechster = t + 0.6
			end
		elseif t > naechster then
			naechster = t + 0.6
			if math.abs(s.TimePosition - start - t) > 0.12 then
				s.TimePosition = start + t
			end
		end
	end
end
local function tonspur(art, ordner, wartezeit, aktiv)
	local film = Drehbuch.Filme[art]
	local gruppe = neu("SoundGroup", "Film", ordner, {})
	local api = {}
	local stuecke = {}
	-- Die Filmmusik liegt in einer eigenen Datei. Solange sie fehlt, läuft der Film ohne sie.
	local musik, musikschritt
	if Toene.Musik ~= 0 then
		musik = neu("Sound", "Filmmusik", ordner, {
			SoundId = "rbxassetid://" .. Toene.Musik,
			Volume = Toene.Musiklaut.Film,
			SoundGroup = gruppe,
		})
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, { musik })
		end)
		musikschritt = mitlauf(musik, MusikZeiten[MUSIK[art]].von, film.dauer)
	end
	local function begleite(t)
		if musik and musik.IsLoaded then
			musikschritt(t)
		end
	end
	if Toene.Film ~= 0 then
		local s = neu("Sound", "Tonspur", ordner, {
			SoundId = "rbxassetid://" .. Toene.Film,
			Volume = 1,
			SoundGroup = gruppe,
		})
		local start = FilmZeiten[art]
		local bis = os.clock() + wartezeit
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, { s })
		end)
		while not s.IsLoaded and os.clock() < bis and aktiv() do
			task.wait(0.05)
		end
		if not aktiv() then
			return nil -- Abbruch, bevor nachträglich weitere Töne angelegt werden
		end
		if s.IsLoaded then
			local schritt = mitlauf(s, start, film.dauer)
			function api.schritt(t)
				schritt(t)
				begleite(t)
			end
			function api.leiser(sekunden)
				TweenService:Create(gruppe, TweenInfo.new(sekunden), { Volume = 0 }):Play()
			end
			return api
		end
		s:Destroy()
	end
	if Toene.Nummer ~= 0 then
		for _, e in film.toene do
			local zeit = Zeiten[e.name]
			local laut = (Toene.Laut :: any)[(string.gsub(e.name, "%d", ""))] or 0.6
			table.insert(stuecke, {
				von = e.von,
				bis = e.bis,
				ton = neu("Sound", e.name, ordner, {
					SoundId = "rbxassetid://" .. Toene.Nummer,
					PlaybackRegionsEnabled = true,
					PlaybackRegion = NumberRange.new(zeit.von, zeit.bis),
					LoopRegion = NumberRange.new(zeit.von, zeit.bis),
					Looped = zeit.schleife,
					Volume = laut * (e.laut or 1),
					SoundGroup = gruppe,
				}),
			})
		end
	end
	function api.schritt(t)
		begleite(t)
		for _, s in stuecke do
			if not s.lief and t >= s.von then
				s.lief = true
				s.ton:Play()
			elseif s.bis and s.lief and t >= s.bis and s.ton.IsPlaying then
				s.ton:Stop()
			end
		end
	end
	function api.leiser(sekunden)
		TweenService:Create(gruppe, TweenInfo.new(sekunden), { Volume = 0 }):Play()
	end
	return api
end

------------------------------------------------------------------ Alles, was der Film verstellt, und der Weg zurück
local lautstaerke = {}
local function merken(guis)
	local zurueck = {}
	local function setze(o, werte)
		if not o then
			return
		end
		for k, v in werte do
			local alt = o[k]
			table.insert(zurueck, function()
				o[k] = alt
			end)
			o[k] = v
		end
	end
	for _, g in guis do
		setze(g, { Enabled = false })
	end
	setze(ProximityPromptService, { Enabled = false })
	setze(Lighting, { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient })
	local dunst = Lighting:FindFirstChild("Dunst")
	if dunst and dunst:IsA("Atmosphere") then
		setze(dunst, { Density = 0.3, Haze = 1 })
	end
	local farbton = Lighting:FindFirstChild("Nachtlicht")
	if farbton and farbton:IsA("ColorCorrectionEffect") then
		setze(farbton, { TintColor = Color3.new(1, 1, 1), Contrast = 0.1, Brightness = 0 })
	end
	-- Spielgeräusche schweigen, nur der Film hat Ton
	for _, name in { "ChocoAlan", "Nachtschicht", "Musik" } do
		local g = SoundService:FindFirstChild(name)
		if g and g:IsA("SoundGroup") then
			lautstaerke[g] = lautstaerke[g] or g.Volume -- einmal merken, sonst bliebe es nach zwei Filmen stumm
			local alt = lautstaerke[g]
			g.Volume = 0
			table.insert(zurueck, function()
				TweenService:Create(g, TweenInfo.new(1.5), { Volume = alt }):Play()
			end)
		end
	end
	-- Joystick und Tasten aus. Die Steuerung gehört Roblox, deshalb nur mit Netz und doppeltem Boden.
	pcall(function()
		local modul = require(Players.LocalPlayer.PlayerScripts:FindFirstChild("PlayerModule")) :: any
		local steuerung = modul:GetControls()
		steuerung:Disable()
		table.insert(zurueck, function()
			steuerung:Enable()
		end)
	end)
	local kamera = workspace.CurrentCamera
	local winkel = kamera and kamera.FieldOfView or 70
	table.insert(zurueck, function()
		local k = workspace.CurrentCamera
		if k then
			k.FieldOfView = winkel
			k.CameraType = Enum.CameraType.Custom
			local c = Players.LocalPlayer.Character
			local mensch = c and c:FindFirstChildOfClass("Humanoid")
			if mensch then
				k.CameraSubject = mensch
			end
		end
	end)
	return function()
		for i = #zurueck, 1, -1 do
			pcall(zurueck[i])
		end
		table.clear(zurueck)
	end, dunst
end

function M.neu(map, me, remote, guis)
	local api = {}
	local lauf -- der laufende Film
	local spielerGui = me:WaitForChild("PlayerGui")

	-- Schwarze Blende, damit man beim Betreten nicht kurz die Fabrik sieht
	local decke = neu("ScreenGui", "FilmBlende", spielerGui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 58,
		Enabled = false,
	})
	local deckblatt = neu("Frame", "Schwarz", decke, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BorderSizePixel = 0,
	})
	local blendenNr = 0
	local function zudecken()
		blendenNr += 1
		deckblatt.BackgroundTransparency = 0
		decke.Enabled = true
	end
	local function aufdecken(sekunden)
		if not decke.Enabled then
			return
		end
		blendenNr += 1
		local nr = blendenNr
		TweenService:Create(deckblatt, TweenInfo.new(sekunden), { BackgroundTransparency = 1 }):Play()
		task.delay(sekunden + 0.1, function()
			if nr == blendenNr then
				decke.Enabled = false
			end
		end)
	end

	function api.laeuft()
		return lauf ~= nil
	end

	-- Augen des Spielers am Startpunkt, Blick geradeaus
	local function auge()
		local c = me.Character
		local wurzel = c and c.PrimaryPart
		if wurzel then
			local _, y = wurzel.CFrame:ToOrientation()
			return CFrame.new(wurzel.Position + Vector3.new(0, Drehbuch.AUGENHOEHE, 0)) * CFrame.Angles(0, y, 0)
		end
		local start = CollectionService:GetTagged("SpielerStart")[1]
		return start and start.CFrame + Vector3.new(0, Drehbuch.AUGENHOEHE, 0) or nil
	end
	-- Freie Stelle in Blickrichtung, an der im Spiel auch der Schatten erscheint
	local function ferne(von)
		local bester, abstand = nil, math.huge
		for _, p in CollectionService:GetTagged("Schatten") do
			local weg = (p.Position - von.Position) * Vector3.new(1, 0, 1)
			if weg.Magnitude < abstand and weg.Magnitude > 15 and von.LookVector:Dot(weg.Unit) > 0.85 then
				bester, abstand = p, weg.Magnitude
			end
		end
		if not bester then
			return nil
		end
		local richtung = (bester.Position - von.Position) * Vector3.new(1, 0, 1)
		return von.Position
			+ richtung.Unit * math.min(Drehbuch.FERNE, richtung.Magnitude)
			- Vector3.new(0, von.Position.Y, 0)
	end

	local function spielen(l)
		local art = l.art
		local film = Drehbuch.Filme[art]
		local function aktiv()
			return lauf == l and not l.sprung and not l.frei()
		end
		-- Der Server hat eine feste Filmfrist. Was für replizierte Teile gebraucht
		-- wird, darf nicht noch ein zweites Mal von der Tonspur verbraucht werden.
		local ladezeit = art == "lang" and (Drehbuch.GRENZE - film.dauer - 1) or 10
		local budgetBis = l.beginn + ladezeit
		local function vorlage(name, laengstens)
			local bis = math.min(budgetBis, os.clock() + laengstens)
			local ding = ReplicatedStorage:FindFirstChild(name)
			while aktiv() and not ding and os.clock() < bis do
				task.wait(0.05)
				ding = ReplicatedStorage:FindFirstChild(name)
			end
			return aktiv() and ding or nil
		end

		-- Bei langsamer Replikation bleibt die Bühne zunächst schwarz, Skip wirkt
		-- aber sofort. Erst danach anlegen: So kann kein verspäteter Wartefaden
		-- Filmteile in einen schon zerstörten Ordner hängen.
		local kulissenVorlage = vorlage("Kulisse", art == "lang" and Drehbuch.NACHZUEGLER or 10)
		if not kulissenVorlage then
			return false
		end
		local figurVorlage = #film.alan > 0 and vorlage("Erscheinung", 5) or nil
		if not aktiv() then
			return false
		end

		local ordner = neu("Folder", "Film", workspace, {})
		table.insert(l.muell, ordner)
		local figur = figurVorlage and darsteller(figurVorlage)
		if figur then
			table.insert(l.muell, figur.modell)
		end
		local kulisse = kulissenVorlage:Clone()
		table.insert(l.muell, kulisse)
		for _, o in kulisse:GetDescendants() do
			if o:IsA("TextLabel") then
				o.Text = Sprache.t(o.Text)
			end
		end
		local buehne = Buehne.neu(kulisse, URSPRUNG)
		kulisse.Parent = ordner
		if figur then
			-- PreloadAsync wartet auf alle Modell-Assets. Ein langsamer Import darf
			-- niemals das erste Bild, den Skip oder die Serverfrist blockieren.
			task.spawn(function()
				pcall(ContentProvider.PreloadAsync, ContentProvider, { figur.modell })
			end)
		end
		local spur = tonspur(art, ordner, math.clamp(budgetBis - os.clock(), 0, 5), aktiv)
		if not spur or not aktiv() then
			return false
		end
		l.spur = spur

		local beginn = os.clock()
		local letztes
		while lauf == l and not l.sprung and not l.frei() do
			local t = os.clock() - beginn
			if t >= film.dauer then
				break
			end
			local z = Drehbuch.bild(art, t)
			local basis = z.kamera.ich and auge() or nil
			if z.kamera.ich and not basis then
				break -- keine Spielfigur da, dann lieber gleich ins Spiel
			end
			local bild, winkel = Buehne.kamera(z, URSPRUNG, basis)
			local kamera = workspace.CurrentCamera
			if kamera then
				if kamera.CameraType ~= Enum.CameraType.Scriptable then
					kamera.CameraType = Enum.CameraType.Scriptable
				end
				kamera.CFrame = bild
				kamera.FieldOfView = winkel
			end
			buehne.stelle(z, bild)
			Lighting.Ambient = Color3.new(z.grund[1], z.grund[2], z.grund[3])
			Lighting.OutdoorAmbient = Lighting.Ambient
			if l.dunst then
				l.dunst.Density = z.dunst
			end
			if z.kamera.ich and me.Character then
				for _, teil in me.Character:GetDescendants() do
					if teil:IsA("BasePart") then
						teil.LocalTransparencyModifier = 1
					end
				end
			end
			if figur then
				local a = z.alan
				if a and a.fern then
					l.fern = l.fern or ferne(basis)
					if l.fern then
						local weg = basis.Position - l.fern
						figur.faerbe(nil, false)
						figur.stelle(a, z.augen, l.fern + Vector3.new(0, 2.6, 0), math.atan2(-weg.X, -weg.Z))
					end
				elseif a then
					local ort = URSPRUNG * Vector3.new(a.ort[1], a.ort[2] + 2.6, a.ort[3])
					figur.faerbe(buehne.figurfarbe(z))
					figur.stelle(a, z.augen, ort, math.rad(a.dreh))
				else
					figur.weg()
				end
			end
			l.bild.schwarz.BackgroundTransparency = 1 - math.clamp(z.schwarz, 0, 1)
			local worte = z.text
			if worte and worte.wahrheit and map:GetAttribute("Zettel") == #Zettel then
				worte = { text = worte.wahrheit }
			end
			l.bild.text(worte, z.textSicht or 0)
			spur.schritt(t)
			if not letztes then
				letztes = true
				aufdecken(0.1) -- ab jetzt übernimmt die Blende des Films
			end
			RunService.RenderStepped:Wait()
		end
		return os.clock() - beginn >= film.dauer
	end

	local function aufraeumen(l)
		if l.fertig then
			return
		end
		l.fertig = true
		local war = lauf == l
		if war then
			lauf = nil
		end
		l.zurueck()
		if me.Character then
			for _, teil in me.Character:GetDescendants() do
				if teil:IsA("BasePart") then
					teil.LocalTransparencyModifier = 0
				end
			end
		end
		l.taste:Disconnect()
		if l.spur then
			l.spur.leiser(0.8)
		end
		for _, g in l.guis do
			g:Destroy()
		end
		task.delay(l.spur and 0.9 or 0, function()
			for _, o in l.muell do
				o:Destroy()
			end
		end)
	end

	local function starte(art)
		if lauf then
			aufraeumen(lauf)
		end
		zudecken()
		local film = Drehbuch.Filme[art]
		local l = { art = art, muell = {}, guis = {}, beginn = os.clock() }
		lauf = l
		-- Der Server gibt frei. Das Schlussbild hängt nicht am Server und endet von selbst.
		function l.frei()
			return art ~= "schluss" and me:GetAttribute("Film") ~= art
		end
		local function ueberspringen()
			if os.clock() - l.beginn > 0.4 then
				l.sprung = true
			end
		end
		l.taste = UserInputService.InputBegan:Connect(function(eingabe)
			if eingabe.KeyCode == Enum.KeyCode.Space or eingabe.KeyCode == Enum.KeyCode.ButtonA then
				ueberspringen()
			end
		end)
		local function gui(name, ordnung, rand)
			local g = neu("ScreenGui", name, spielerGui, {
				ResetOnSpawn = false,
				IgnoreGuiInset = true,
				ScreenInsets = rand,
				DisplayOrder = ordnung,
			})
			table.insert(l.guis, g)
			return g
		end
		l.zurueck, l.dunst = merken(guis)
		l.bild = leinwand(
			gui("Filmtext", 62, Enum.ScreenInsets.DeviceSafeInsets),
			gui("Filmbild", 60, Enum.ScreenInsets.None),
			ueberspringen
		)

		-- Notbremse: läuft getrennt vom Film und greift auch, wenn dieser irgendwo hängt
		task.spawn(function()
			local frei = 0
			while lauf == l do
				task.wait(0.25)
				frei = l.frei() and frei + 0.25 or 0
				local alter = os.clock() - l.beginn
				if frei >= 2 or alter > (film.wartet and SPAETESTENS or film.dauer + 20) then
					aufraeumen(l)
					aufdecken(0.8)
				end
			end
		end)

		task.spawn(function()
			local ok, ganz = pcall(spielen, l)
			if not ok then
				warn("Film abgebrochen: " .. tostring(ganz))
			end
			if lauf ~= l then
				return
			end
			if art ~= "schluss" then
				remote:FireServer("FilmFertig")
			end
			-- Der lange Film endet im Blick des Spielers und bleibt so stehen. Sonst wird es schwarz.
			local steht = ok and ganz and film.wartet
			if not steht then
				zudecken()
			end
			l.bild.knopf.Visible = false
			l.bild.text(nil, 0)
			if l.spur then
				l.spur.leiser(steht and 1.5 or 0.5)
			end
			local seit = os.clock()
			while lauf == l and not l.frei() and art ~= "schluss" do
				if os.clock() - seit > 0.8 then
					l.bild.text({ text = Sprache.t("Gleich geht es los …") }, 1)
				end
				task.wait(0.05)
			end
			if lauf ~= l then
				return
			end
			if not steht then
				task.wait(0.25) -- bis die Figur am Startpunkt steht
			end
			aufraeumen(l)
			aufdecken(0.9)
		end)
	end

	-- Kurze Sätze zur Geschichte, sobald eine neue Aufgabe beginnt
	local satz = neu("TextLabel", "Geschichte", guis[1], {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 62),
		Size = UDim2.new(0.6, 0, 0, 40),
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextSize = 15,
		Font = Enum.Font.GothamMedium,
		TextColor3 = CREME,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	local satzNr = 0
	local function erzaehle(phase)
		satzNr += 1
		local nr = satzNr
		local s = Drehbuch.Saetze[phase]
		if not s then
			satz.TextTransparency, satz.TextStrokeTransparency = 1, 1
			return
		end
		satz.Text = Sprache.t(s)
		TweenService:Create(satz, TweenInfo.new(0.6), { TextTransparency = 0, TextStrokeTransparency = 0.6 }):Play()
		task.delay(6.5, function()
			if nr == satzNr then
				TweenService:Create(satz, TweenInfo.new(1), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end)
	end

	local letztePhase = map:GetAttribute("Phase")
	map:GetAttributeChangedSignal("Phase"):Connect(function()
		local phase = map:GetAttribute("Phase")
		if phase == letztePhase then
			return
		end
		letztePhase = phase
		erzaehle(phase)
		if phase == "Sieg" then
			starte("schluss")
		end
	end)
	local function pruefe()
		local art = me:GetAttribute("Film")
		if art == "lang" or art == "kurz" then
			starte(art)
		elseif not lauf then
			aufdecken(0.5)
		end
	end
	me:GetAttributeChangedSignal("Film"):Connect(pruefe)

	-- Nach der Sprachwahl: schwarz, bis der Server sagt, ob es einen Film gibt. Höchstens 8 Sekunden.
	guis[1].ChildRemoved:Connect(function(o)
		if o.Name == "SpracheFenster" and me:GetAttribute("Film") == nil then
			zudecken()
			task.delay(8, function()
				if not lauf then
					aufdecken(0.5)
				end
			end)
		end
	end)
	pruefe()
	-- Die Sprache allein sagt dem Server nichts über Replikation, Kamera oder
	-- die eben verbundenen Film-Signale. Ein frühes verlorenes Ereignis wiederholen.
	task.spawn(function()
		local ende = os.clock() + Drehbuch.SPRACHWAHL + HandyStart.WARTEZEIT + 5
		while
			spielerGui.Parent
			and me:GetAttribute("Film") == nil
			and not me:GetAttribute("FilmBereit")
			and os.clock() < ende
		do
			local c = me.Character
			if
				workspace.CurrentCamera
				and c
				and c:FindFirstChild("HumanoidRootPart")
				and ReplicatedStorage:FindFirstChild("Kulisse")
			then
				remote:FireServer("FilmBereit")
			end
			task.wait(0.35)
		end
	end)
	return api
end

return M
