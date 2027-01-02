-- Was man in der Nacht auf Hasans Kirmes auf dem Bildschirm sieht und antippt. Entscheidet nichts, zeigt nur Attribute.
-- Rechts unten der Daumen (Rennen, Werfen), unten in der Mitte ein einziger Aktionsknopf, sonst bleibt alles frei.
local Players = game:GetService("Players")
local Eingabe = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Sprache = require(Shared:WaitForChild("Sprache"))
local J = require(Shared:WaitForChild("Kirmes"):WaitForChild("Jagd"))
local Worte = require(Shared:WaitForChild("Kirmes"):WaitForChild("Nachttexte"))
local Ansagen = require(Shared:WaitForChild("Kirmes"):WaitForChild("Ansagen"))
local Client = script.Parent.Parent
local Film = require(Client:WaitForChild("FilmKirmes"))
local bau = require(Client:WaitForChild("Anzeige")).bau
local Geraeusch = require(Client:WaitForChild("Geraeusch"))
local neu, rund, sanft = bau.neu, bau.rund, bau.sanft
local M = {}

local GOLD = Color3.fromRGB(255, 193, 96)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local ROT = Color3.fromRGB(214, 62, 38)
local KALT = Color3.fromRGB(120, 168, 214)
local GLUT = Color3.fromRGB(255, 122, 30)
local MITTE = Vector2.one / 2
local HALTEN = { Luft = true, Retten = true }
local NAH, WEIT = 9, 42 -- ab WEIT Studs hört man das Herz, bei NAH ist es am stärksten
local GONG = 0.9 -- so lange nach dem Gong kommt der Satz
-- Symbole aus der ersten Nacht: Blatt und Feld
local BLATT = { "rbxassetid://72876607774501", bau.symbole, "rbxassetid://89544460104468" }
local SYMBOL = {
	Rennen = { 1, 1, 0 },
	Verstecken = { 1, 2, 0 },
	Raus = { 1, 0, 1 },
	Hand = { 1, 2, 1 },
	Luft = { 2, 1, 0 },
	Auge = { 3, 1, 1 },
}

local function symbol(eltern, name, anteil, farbe)
	local s = SYMBOL[name]
	return neu("ImageLabel", "Symbol", eltern, {
		AnchorPoint = MITTE,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(anteil, anteil),
		BackgroundTransparency = 1,
		Image = BLATT[s[1]],
		ImageRectOffset = Vector2.new(s[2] * 256, s[3] * 256),
		ImageRectSize = Vector2.one * 256,
		ImageColor3 = farbe,
	})
end
local function flaeche(name, eltern, x, y, b, h, farbe, dreh)
	return neu("Frame", name, eltern, {
		AnchorPoint = MITTE,
		Position = UDim2.new(0.5, x, 0.5, y),
		Size = UDim2.fromOffset(b, h),
		BackgroundColor3 = farbe,
		BorderSizePixel = 0,
		Rotation = dreh or 0,
	})
end
local function kreis(name, eltern, x, y, d, farbe)
	local o = flaeche(name, eltern, x, y, d, d, farbe)
	rund(o)
	return o
end
local function ecke(o, r)
	neu("UICorner", "Ecke", o, { CornerRadius = UDim.new(0, r) })
end
-- Jahrmarktball: rot mit hellem Streifen und Glanzpunkt
local function ball(eltern, x, y, d)
	local o = kreis("Ball", eltern, x, y, d, ROT)
	local streif = flaeche("Streif", o, 0, 0, d * 0.95, math.max(2, d * 0.2), CREME)
	kreis("Glanz", o, -d * 0.2, -d * 0.26, math.max(2, d * 0.17), Color3.fromRGB(255, 214, 190))
	return o, streif
end
local function muenze(eltern, x, y, d)
	local o = kreis("Muenze", eltern, x, y, d, GOLD)
	local i = kreis("Rille", o, 0, 0, d * 0.68, GOLD)
	neu("UIStroke", "Rand", i, { Color = Color3.fromRGB(150, 92, 28), Thickness = 1.5 })
	return o
end
-- Umriss einer Pappfigur
local function pappe(eltern, x, farbe)
	kreis("Kopf", eltern, x, -11, 15, farbe)
	ecke(flaeche("Rumpf", eltern, x, 8, 21, 20, farbe), 6)
end
-- Kleine Holzmaske: ein Leben
local function maske(eltern, x)
	local o = flaeche("Maske", eltern, x, 0, 19, 24, CREME)
	ecke(o, 9)
	local dunkles = {}
	for i, f in { { -4, -3, 4, 6 }, { 4, -3, 4, 6 }, { 0, 6, 9, 2 } } do
		dunkles[i] = flaeche("Loch", o, f[1], f[2], f[3], f[4], DUNKEL)
		rund(dunkles[i])
	end
	local masse = neu("UIScale", "Druck", o, {})
	return { o = o, masse = masse }
end
-- Kleine schwarze Karte für den Knopf
local function kaertchen(eltern)
	local o = flaeche("Kaertchen", eltern, 0, 0, 17, 26, Color3.fromRGB(12, 9, 11), -9)
	ecke(o, 3)
	neu("UIStroke", "Rand", o, { Color = CREME, Thickness = 1.5 })
end

-- Weicher Schatten an allen vier Bildrändern. Gibt eine Funktion für die Stärke zurück
local function rand(eltern, name, farbe, breit)
	local teile = {}
	for i, r in
		{
			{ UDim2.fromScale(0, 0), UDim2.fromScale(breit, 1), 0 },
			{ UDim2.fromScale(1 - breit, 0), UDim2.fromScale(breit, 1), 180 },
			{ UDim2.fromScale(0, 0), UDim2.fromScale(1, breit * 1.2), 90 },
			{ UDim2.fromScale(0, 1 - breit * 1.2), UDim2.fromScale(1, breit * 1.2), 270 },
		}
	do
		local f = neu("Frame", name .. i, eltern, {
			Position = r[1],
			Size = r[2],
			BackgroundColor3 = farbe,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
		})
		neu("UIGradient", "Verlauf", f, { Rotation = r[3], Transparency = NumberSequence.new(0, 1) })
		teile[i] = f
	end
	local zuletzt = 0
	return function(staerke)
		staerke = math.clamp(staerke, 0, 1)
		if math.abs(staerke - zuletzt) < 0.008 and (staerke > 0 or zuletzt == 0) then
			return
		end
		zuletzt = staerke
		for _, f in teile do
			f.Visible = staerke > 0
			f.BackgroundTransparency = 1 - staerke
		end
	end
end

local function setze(o, name, wert)
	if o[name] ~= wert then
		o[name] = wert
	end
end

-- Wie weit das Ziel seitlich aus dem Bild liegt: nil = im Blick, sonst -1 (links) oder 1 (rechts)
function M.seite(kamera, ziel, breit)
	local p = kamera.CFrame:PointToObjectSpace(Vector3.new(ziel.X, kamera.CFrame.Position.Y, ziel.Z))
	local halb = math.tan(math.rad(kamera.FieldOfView) / 2) * breit
	if p.Z < 0 and math.abs(p.X) < -p.Z * halb * 0.9 then
		return nil
	end
	return p.X < 0 and -1 or 1
end

function M.neu(k)
	local karte, figur, me, gui, remote = k.karte, k.figur, k.me, k.gui, k.remote
	local touch = Eingabe.TouchEnabled
	local sag = Worte.sag
	local hinter = neu("ScreenGui", "Nachtblick", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 3,
		ScreenInsets = Enum.ScreenInsets.None,
	})
	local dunkel = rand(hinter, "Dunkel", Color3.fromRGB(4, 2, 4), 0.34)
	local kaelte = rand(hinter, "Kaelte", KALT, 0.2)
	local schreck = rand(hinter, "Schreck", Color3.fromRGB(120, 10, 6), 0.26)
	-- Blick durch den Spalt im Versteck
	local spalt = {}
	for i = 0, 1 do
		local f = neu("Frame", "Spalt" .. i, hinter, {
			AnchorPoint = Vector2.new(i, 0),
			Position = UDim2.fromScale(i, 0),
			Size = UDim2.fromScale(0.36, 1),
			BackgroundColor3 = Color3.fromRGB(5, 3, 3),
			BorderSizePixel = 0,
			Visible = false,
		})
		local saum = neu("Frame", "Saum", f, {
			AnchorPoint = Vector2.new(i, 0),
			Position = UDim2.fromScale(1 - i, 0),
			Size = UDim2.fromScale(0.28, 1),
			BackgroundColor3 = Color3.fromRGB(5, 3, 3),
			BorderSizePixel = 0,
		})
		neu("UIGradient", "Verlauf", saum, { Rotation = i * 180, Transparency = NumberSequence.new(0, 1) })
		spalt[i] = f
	end
	local augen = Film.auge(hinter)
	local schwarz = neu("Frame", "Schwarz", hinter, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Visible = false,
	})
	local punkt = neu("Frame", "Zielpunkt", hinter, {
		AnchorPoint = MITTE,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = CREME,
		BackgroundTransparency = 0.15,
		Visible = false,
	})
	rund(punkt)
	neu("UIStroke", "Rand", punkt, { Color = DUNKEL, Transparency = 0.4, Thickness = 1.5 })

	local vorn = neu("ScreenGui", "Nacht", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	})
	local function label(name, eltern, groesse, farbe)
		local l = neu("TextLabel", name, eltern, {
			BackgroundTransparency = 1,
			Text = "",
			Font = Enum.Font.GothamBold,
			TextColor3 = farbe or CREME,
			TextScaled = true,
		})
		neu("UITextSizeConstraint", "Schrift", l, { MinTextSize = 9, MaxTextSize = groesse })
		return l
	end

	------------------------------------------------------------------ Knöpfe für den rechten Daumen
	local function runder(name, groesse, rechts, unten)
		local o = neu("TextButton", name, vorn, {
			AnchorPoint = Vector2.one,
			Position = UDim2.new(1, -rechts, 1, -unten),
			Size = UDim2.fromOffset(groesse, groesse),
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.45,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
		})
		rund(o)
		local r = neu("UIStroke", "Rand", o, {
			Color = CREME,
			Transparency = 0.55,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		return o, r, neu("UIScale", "Druck", o, {})
	end
	local function getippt(e)
		return e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1
	end
	local function feder(masse)
		masse.Scale = 0.9
		sanft(masse, 0.2, { Scale = 1 })
	end

	local rennen, rennrand, renndruck = runder("Rennen", 78, 24, 24)
	local laeufer = symbol(rennen, "Rennen", 0.54, CREME)
	if not touch then
		local l = label("Taste", rennen, 11)
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -6), UDim2.fromOffset(40, 11)
		l.Text = sag("Shift")
	end
	-- Die Kraft liegt als Ring aus Strichen um den Knopf und brennt im Uhrzeigersinn herunter
	local STRICHE = 24
	local striche, kraftVorher = {}, nil
	for i = 1, STRICHE do
		local a = (i - 0.5) / STRICHE * 2 * math.pi
		local s = flaeche("Kraft", rennen, math.sin(a) * 46, -math.cos(a) * 46, 9, 3.5, GOLD, math.deg(a))
		rund(s)
		striche[i] = s
	end
	local function kraftring(kraft)
		local n = math.ceil(math.clamp(kraft, 0, 1) * STRICHE)
		if n == kraftVorher then
			return
		end
		kraftVorher = n
		for i, s in striche do
			s.BackgroundTransparency = i <= n and (n == STRICHE and 0.55 or 0) or 0.86
			s.BackgroundColor3 = n <= STRICHE * J.WEITER and ROT or GOLD
		end
	end
	local function renne(an)
		remote:FireServer("Rennen", an)
	end
	rennen.InputBegan:Connect(function(e)
		if getippt(e) then
			feder(renndruck)
			renne(not me:GetAttribute("Rennwunsch"))
		end
	end)

	local werfen, _, wurfdruck = runder("Werfen", 66, 30, 126)
	local zweiter = ball(werfen, 11, -7, 24)
	local erster = ball(werfen, -5, 5, 30)
	local wurfAb = 0
	local function wirf()
		if werfen.Visible and os.clock() >= wurfAb then
			wurfAb = os.clock() + J.BALL.pause
			feder(wurfdruck)
			local richtung = workspace.CurrentCamera.CFrame.LookVector
			if k.wurf then
				k.wurf(richtung) -- an der Bude fliegt der eigene Ball sofort los
			end
			remote:FireServer("Werfen", richtung)
		end
	end
	werfen.InputBegan:Connect(function(e)
		if getippt(e) then
			wirf()
		end
	end)

	-- Gefangen: durch die Augen der nächsten Pappfigur schauen
	local wechsel, _, wechseldruck = runder("Figur", 66, 30, 28)
	pappe(wechsel, -7, CREME)
	local pfeilchen = label("Pfeil", wechsel, 24, GOLD)
	pfeilchen.AnchorPoint, pfeilchen.Position, pfeilchen.Size =
		MITTE, UDim2.new(0.5, 17, 0.5, 0), UDim2.fromOffset(18, 26)
	pfeilchen.Text = "›"
	wechsel.Activated:Connect(function()
		feder(wechseldruck)
		remote:FireServer("Figur", 1)
	end)

	------------------------------------------------------------------ Der eine Aktionsknopf
	local aktion = neu("TextButton", "Aktion", vorn, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(194, 60),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.2,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
	})
	rund(aktion)
	local aktionsrand = neu("UIStroke", "Rand", aktion, {
		Color = GOLD,
		Thickness = 1.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	local aktionsdruck = neu("UIScale", "Druck", aktion, {})
	local scheibe = neu("Frame", "Kreis", aktion, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = GOLD,
	})
	rund(scheibe)
	local bilder = {}
	local function form(name, baue)
		local f =
			neu("Frame", name, scheibe, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
		baue(f)
		return f
	end
	local function zeichen(name)
		return function(f)
			symbol(f, name, 0.66, DUNKEL)
		end
	end
	bilder.Ball = form("Ball", function(f)
		ball(f, 0, 0, 26)
	end)
	bilder.Korb, bilder.Verstecken = bilder.Ball, form("Verstecken", zeichen("Verstecken"))
	bilder.Raus, bilder.Luft = form("Raus", zeichen("Raus")), form("Luft", zeichen("Luft"))
	bilder.Retten = form("Retten", zeichen("Hand"))
	bilder.Karte = form("Karte", kaertchen)
	bilder.Chip = form("Chip", function(f)
		local m = muenze(f, 0, 0, 27)
		neu("UIStroke", "Rand", m, { Color = DUNKEL, Thickness = 2 })
	end)
	bilder.Tor = bilder.Chip
	bilder.Klappern = form("Klappern", function(f)
		pappe(f, 0, DUNKEL)
	end)
	bilder.TanzLicht = form("TanzLicht", function(f)
		kreis("Birne", f, 0, -3, 22, DUNKEL)
		ecke(flaeche("Sockel", f, 0, 12, 10, 8, DUNKEL), 2)
	end)
	bilder.TanzSchluessel = form("TanzSchluessel", function(f)
		local r = kreis("Ring", f, -9, 0, 11, DUNKEL)
		r.BackgroundTransparency = 1
		neu("UIStroke", "Rand", r, { Color = DUNKEL, Thickness = 4 })
		flaeche("Schaft", f, 6, 0, 20, 4, DUNKEL)
		flaeche("Bart", f, 8, 4, 3, 7, DUNKEL)
		flaeche("Bart", f, 14, 4, 4, 9, DUNKEL)
	end)
	bilder.ScooterRein = form("Wagen", function(f)
		ecke(flaeche("Wanne", f, 0, 3, 28, 11, DUNKEL), 5)
		flaeche("Stange", f, 9, -7, 2, 14, DUNKEL)
		kreis("Kopf", f, -2, -6, 8, DUNKEL)
	end)
	bilder.ScooterRaus = bilder.Raus
	local taste = label("Taste", scheibe, 19, DUNKEL)
	taste.Size, taste.Text, taste.Visible = UDim2.fromScale(1, 1), "E", not touch
	local tat = label("Tat", aktion, 18)
	tat.TextXAlignment = Enum.TextXAlignment.Left
	local wie = label("Wie", aktion, 11)
	wie.TextXAlignment, wie.TextTransparency = Enum.TextXAlignment.Left, 0.25
	local balken = neu("Frame", "Fortschritt", aktion, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Visible = false,
	})
	rund(balken)
	local fuellung = neu("Frame", "Gold", balken, { BackgroundColor3 = GOLD, BorderSizePixel = 0 })
	rund(fuellung)

	local was, finger = "", nil
	local atem = {}
	local function luftton(name)
		atem[name] = atem[name] or Geraeusch.fest(name, SoundService)
		atem[name].Volume = 0.8
		atem[name]:Play()
	end
	local function farbeAktion(an)
		aktion.BackgroundColor3 = an and Color3.fromRGB(112, 66, 22) or DUNKEL
		aktion.BackgroundTransparency = an and 0.05 or 0.2
		aktionsrand.Thickness = an and 3 or 1.5
	end
	local function los()
		if not finger then
			return
		end
		finger = nil
		farbeAktion(false)
		remote:FireServer("Halten", false)
		if was == "Luft" then
			luftton("LuftAus")
		end
	end
	local function druecke(e)
		if finger or not aktion.Visible then
			return
		end
		if HALTEN[was] then
			finger = e
			farbeAktion(true)
			remote:FireServer("Halten", true)
			if was == "Luft" then
				luftton("LuftEin")
			end
		else
			feder(aktionsdruck)
			remote:FireServer("Druck", was)
		end
	end
	aktion.InputBegan:Connect(function(e)
		if getippt(e) then
			druecke(e)
		end
	end)
	Eingabe.InputBegan:Connect(function(e, benutzt)
		if benutzt or not vorn.Parent then
			return
		end
		if e.KeyCode == Enum.KeyCode.E then
			druecke(e)
		elseif e.KeyCode == Enum.KeyCode.LeftShift and rennen.Visible then
			renne(true)
		elseif e.KeyCode == Enum.KeyCode.Q or (not touch and e.UserInputType == Enum.UserInputType.MouseButton1) then
			wirf()
		end
	end)
	-- Loslassen zählt überall, auch wenn der Daumen verrutscht ist
	Eingabe.InputEnded:Connect(function(e)
		if e.KeyCode == Enum.KeyCode.LeftShift then
			renne(false)
		end
		if
			finger
			and (
				e == finger
				or (
					finger.UserInputType ~= Enum.UserInputType.Touch
					and e.UserInputType == finger.UserInputType
					and e.KeyCode == finger.KeyCode
				)
			)
		then
			los()
		end
	end)
	if Eingabe.WindowFocusReleased then
		Eingabe.WindowFocusReleased:Connect(function()
			los()
			if not touch and me:GetAttribute("Rennwunsch") then
				renne(false)
			end
		end)
	end
	local function zeigeAktion(neueAktion)
		if neueAktion ~= was then
			los()
			was = neueAktion
			for _, f in bilder do
				f.Visible = false
			end
			local gross = was == "Luft"
			local halten = HALTEN[was] == true
			aktion.Size = gross and UDim2.fromOffset(270, 74) or UDim2.fromOffset(194, 60)
			scheibe.Size = gross and UDim2.fromOffset(56, 56) or UDim2.fromOffset(44, 44)
			local links = gross and 76 or 62
			tat.Position = UDim2.new(0, links, 0.5, halten and -19 or -12)
			tat.Size = UDim2.new(1, -links - 16, 0, 24)
			wie.Position = UDim2.new(0, links, 0.5, 6)
			wie.Size = UDim2.new(1, -links - 16, 0, 13)
			wie.Visible = halten
			if bilder[was] then
				bilder[was].Visible = touch
				feder(aktionsdruck)
			end
		end
		local sichtbar = Worte.WORT[was] ~= nil
		setze(aktion, "Visible", sichtbar)
		if sichtbar then
			setze(tat, "Text", sag(Worte.WORT[was]))
			setze(wie, "Text", sag("gedrückt halten"))
			setze(balken, "Visible", was == "Retten")
			fuellung.Size = UDim2.fromScale(math.clamp(me:GetAttribute("Hilfe") or 0, 0, 1), 1)
		end
	end

	------------------------------------------------------------------ Die schwarze Karte in der Hand
	local KB, KH = 62, 96
	local hand = neu("Frame", "Karte", vorn, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, -148, 1, 130),
		Size = UDim2.fromOffset(KB, KH),
		BackgroundTransparency = 1,
		Rotation = -7,
		Visible = false,
	})
	-- Der verbrannte Teil wird oben abgeschnitten: Die Gruppe wird kürzer, der Inhalt hängt an ihrer Unterkante
	local rest = neu("CanvasGroup", "Rest", hand, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	local papier = neu("Frame", "Papier", rest, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromOffset(KB, KH),
		BackgroundColor3 = GOLD,
		BorderSizePixel = 0,
	})
	ecke(papier, 7)
	ecke(flaeche("Schwarz", papier, 0, 0, KB - 4, KH - 4, Color3.fromRGB(9, 7, 10)), 5)
	local linie = flaeche("Linie", papier, 0, 0, KB - 14, KH - 14, Color3.fromRGB(9, 7, 10))
	local linienrand = neu("UIStroke", "Rand", linie, { Color = GOLD, Thickness = 1, Transparency = 0.45 })
	local auge = symbol(papier, "Auge", 0.56, GOLD)
	auge.Size = UDim2.fromOffset(34, 34)
	for _, y in { -30, 30 } do
		flaeche("Strich", papier, 0, y, 26, 2, GOLD)
	end
	-- Schloss, solange man sie noch nicht weitergeben kann
	local schloss = neu("Frame", "Schloss", hand, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -32),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	local buegel = flaeche("Buegel", schloss, 0, -6, 12, 14, DUNKEL)
	buegel.BackgroundTransparency = 1
	rund(buegel)
	neu("UIStroke", "Rand", buegel, { Color = KALT, Thickness = 3 })
	ecke(flaeche("Kasten", schloss, 0, 5, 22, 16, KALT), 4)
	-- Glühende Kante aus kleinen Zungen
	local zungen = {}
	for i = 1, 9 do
		local z = neu("Frame", "Glut", hand, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(9, 5),
			BackgroundColor3 = GLUT,
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		rund(z)
		zungen[i] = z
	end
	local karteDa, karteHoch, karteKurz, kalt = false, 0, 0, 0
	local function zeigeKarte(dt, jetzt, da)
		if da and not karteDa then
			kalt = 1
		end
		karteDa = da
		-- Schiebt sich mit einem Ruck von unten ins Bild und federt kurz nach
		karteHoch = math.clamp(karteHoch + (da and dt / 0.45 or -dt / 0.25), 0, 1)
		hand.Visible = karteHoch > 0
		if karteHoch == 0 then
			return
		end
		local u = karteHoch - 1
		local lage = 1 + 2.7 * u * u * u + 1.7 * u * u
		hand.Position = UDim2.new(0.5, -148, 1, 130 - 124 * lage - 30 * karteKurz)
		if not da then
			return
		end
		local seit = jetzt - (karte:GetAttribute("KarteSeit") or jetzt)
		local anteil = math.clamp(1 - seit / J.KARTE.dauer, 0, 1)
		karteKurz = 1 - anteil -- der Rest rückt nach oben, damit man ihn bis zuletzt sieht
		local hoch = math.floor(12 + (KH - 12) * anteil + 0.5)
		rest.Size = UDim2.fromOffset(KB, hoch)
		for i, z in zungen do
			local welle = math.sin(jetzt * 2.1 + i * 2.4) + math.sin(jetzt * 1.3 + i * 4.1)
			z.Position = UDim2.fromOffset((i - 0.5) * KB / 9, KH - hoch + 1 + welle)
			z.Size = UDim2.fromOffset(9, 5 + 1.5 * welle)
			z.BackgroundColor3 = GLUT:Lerp(GOLD, 0.35 + 0.17 * welle)
		end
		local zu = (me:GetAttribute("KarteSperre") or 0) > jetzt
		schloss.Visible = zu
		auge.Visible = hoch > 66 and not zu
		auge.ImageColor3 = zu and KALT or GOLD
		papier.BackgroundColor3 = zu and KALT or GOLD
		linienrand.Color = zu and KALT or GOLD
	end

	------------------------------------------------------------------ Oben: Ballreihe, Chip, Torbalken und ein kurzer Satz
	local oben = neu("Frame", "Ziel", vorn, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 44),
		Size = UDim2.fromOffset(200, 22),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local reihe, korbVorher, zielVorher = {}, nil, nil
	local zahl = label("Zahl", oben, 14)
	zahl.TextXAlignment, zahl.TextStrokeTransparency = Enum.TextXAlignment.Left, 0.5
	local function ballreihe(korb, ziel)
		if korb == korbVorher and ziel == zielVorher then
			return
		end
		local mehr = korbVorher and korb > korbVorher
		korbVorher, zielVorher = korb, ziel
		for i = 1, math.max(ziel, #reihe) do
			local r = reihe[i]
			if not r then
				local leer = kreis("Platz", oben, 0, 0, 16, DUNKEL)
				leer.BackgroundTransparency = 0.5
				neu("UIStroke", "Rand", leer, { Color = CREME, Transparency = 0.45, Thickness = 1.2 })
				r = { leer = leer, voll = ball(leer, 0, 0, 16), masse = neu("UIScale", "Druck", leer, {}) }
				reihe[i] = r
			end
			r.leer.Visible = i <= ziel
			r.leer.Position = UDim2.new(0.5, (i - (ziel + 1) / 2) * 23 - 16, 0.5, 0)
			r.voll.Visible = i <= korb
			if mehr and i == korb then
				r.masse.Scale = 1.7
				sanft(r.masse, 0.45, { Scale = 1 })
			end
		end
		zahl.Position = UDim2.new(0.5, (ziel - 1) / 2 * 23 - 1, 0, 2)
		zahl.Size = UDim2.fromOffset(44, 18)
		zahl.Text = korb .. "/" .. ziel
	end
	-- Drei Plätze für die goldenen Chips
	local chips = neu("Frame", "Chips", vorn, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(110, 28),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local plaetze, chipsVorher = {}, nil
	for i = 1, J.CHIPS.ziel do
		local leer = kreis("Platz", chips, (i - (J.CHIPS.ziel + 1) / 2) * 34, 0, 24, DUNKEL)
		leer.BackgroundTransparency = 0.5
		neu("UIStroke", "Rand", leer, { Color = GOLD, Transparency = 0.45, Thickness = 1.4 })
		plaetze[i] = { voll = muenze(leer, 0, 0, 24), masse = neu("UIScale", "Druck", leer, {}) }
	end
	local function zeigeChips(n)
		if n == chipsVorher then
			return
		end
		for i, x in plaetze do
			x.voll.Visible = i <= n
			if chipsVorher and i <= n and i > chipsVorher then
				x.masse.Scale = 2
				sanft(x.masse, 0.6, { Scale = 1 })
			end
		end
		chipsVorher = n
	end
	local tor = neu("Frame", "Torbalken", vorn, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 20),
		Size = UDim2.fromOffset(180, 8),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	rund(tor)
	neu("UIStroke", "Rand", tor, { Color = GOLD, Transparency = 0.4, Thickness = 1 })
	local torgold = neu("Frame", "Gold", tor, { BackgroundColor3 = GOLD, BorderSizePixel = 0 })
	rund(torgold)

	local satz = label("Satz", vorn, 23)
	satz.AnchorPoint, satz.Position, satz.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 70), UDim2.new(0.7, 0, 0, 30)
	satz.TextStrokeTransparency = 0.25
	local satzBis, satzWas = 0, nil
	local function sprich(text, dauer)
		satzWas, satzBis = text, os.clock() + (dauer or 3.6)
	end

	-- Dezenter Pfeil am linken oder rechten Bildrand
	local pfeil = label("Pfeil", vorn, 60, GOLD)
	pfeil.Size, pfeil.TextTransparency, pfeil.TextStrokeTransparency = UDim2.fromOffset(34, 62), 1, 1
	local pfeilKraft, pfeilSeite = 0, 1
	local function zeigePfeil(dt, jetzt, ziel)
		local kamera = workspace.CurrentCamera
		local seite
		if ziel and kamera and (ziel - kamera.CFrame.Position).Magnitude > 10 then
			local feld = vorn.AbsoluteSize
			seite = M.seite(kamera, ziel, feld and feld.Y > 0 and feld.X / feld.Y or 2)
		end
		if seite and (pfeilKraft < 0.05 or seite == pfeilSeite) then
			pfeilSeite = seite
			pfeilKraft = math.min(1, pfeilKraft + dt * 2.5)
		else
			pfeilKraft = math.max(0, pfeilKraft - dt * 5)
		end
		pfeil.Visible = pfeilKraft > 0
		if pfeilKraft > 0 then
			local schub = 3 * math.sin(jetzt * 3)
			pfeil.Text = pfeilSeite < 0 and "‹" or "›"
			pfeil.AnchorPoint = Vector2.new(pfeilSeite < 0 and 0 or 1, 0.5)
			pfeil.Position = UDim2.new(pfeilSeite < 0 and 0 or 1, pfeilSeite * (schub - 6), 0.4, 0)
			pfeil.TextTransparency = 1 - 0.75 * pfeilKraft
			pfeil.TextStrokeTransparency = 1 - 0.45 * pfeilKraft
		end
	end

	------------------------------------------------------------------ Gefangen: Zeit und die Leben der Gruppe
	local frei = label("Frei", vorn, 17)
	frei.AnchorPoint, frei.Position, frei.Size, frei.TextStrokeTransparency =
		Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 12), UDim2.fromOffset(200, 22), 0.4
	local leben = neu("Frame", "Leben", vorn, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.fromOffset(26 * J.FANG.leben, 28),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local masken = {}
	for i = 1, J.FANG.leben do
		masken[i] = maske(leben, 26 * (i - (J.FANG.leben + 1) / 2))
	end
	-- Ein Leben gehört der ganzen Gruppe. Geht eins verloren, sieht man das kurz, auch wenn man frei ist
	local lebenVorher, lebenBis = nil, 0
	local uhr = label("Uhr", vorn, 46) -- die letzten Sekunden im Versteck
	uhr.AnchorPoint, uhr.Position, uhr.Size, uhr.TextStrokeTransparency =
		Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14), UDim2.fromOffset(80, 48), 0.3

	------------------------------------------------------------------ Hasans Durchsage
	local ansage = neu("CanvasGroup", "Ansage", vorn, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -112),
		Size = UDim2.new(0.6, 0, 0, 44),
		BackgroundColor3 = Color3.fromRGB(12, 7, 5),
		BackgroundTransparency = 0.25,
		GroupTransparency = 1,
		Visible = false,
	})
	neu("UISizeConstraint", "Grenze", ansage, { MaxSize = Vector2.new(460, 44) })
	ecke(ansage, 12)
	local lautsprecher = neu("Frame", "Lautsprecher", ansage, {
		Size = UDim2.new(0, 46, 1, 0),
		BackgroundTransparency = 1,
	})
	ecke(flaeche("Kasten", lautsprecher, -9, 0, 9, 11, GOLD), 2)
	flaeche("Trichter", lautsprecher, -3, 0, 12, 12, GOLD, 45)
	for i = 1, 2 do
		rund(flaeche("Welle", lautsprecher, 4 + i * 5, 0, 2.5, 5 + i * 6, GOLD))
	end
	local worte = label("Worte", ansage, 17)
	worte.Font, worte.TextWrapped, worte.TextXAlignment = Enum.Font.GothamMedium, true, Enum.TextXAlignment.Left
	worte.Position, worte.Size = UDim2.fromOffset(46, 4), UDim2.new(1, -58, 1, -8)
	local durchsage, durchsageAb = nil, 0

	------------------------------------------------------------------ Ende
	local nochmal = neu("TextButton", "Nochmal", vorn, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24), -- „Zur Lobby“ aus Nacht/Heimweg liegt direkt darüber
		Size = UDim2.fromOffset(230, 58),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.1,
		TextColor3 = CREME,
		TextSize = 19,
		Font = Enum.Font.GothamBold,
		Text = "",
		Modal = true,
		Visible = false,
	})
	ecke(nochmal, 18)
	neu("UIStroke", "Rand", nochmal, { Color = GOLD, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	nochmal.Activated:Connect(function()
		remote:FireServer("Nochmal")
	end)
	local schluss = label("Schluss", vorn, 32)
	schluss.AnchorPoint, schluss.Position, schluss.Size, schluss.TextStrokeTransparency =
		MITTE, UDim2.fromScale(0.5, 0.3), UDim2.new(0.86, 0, 0, 44), 0.2

	------------------------------------------------------------------ Herzklopfen
	local herz = Geraeusch.fest("Herzschlag", SoundService)
	-- Der Ton liegt sehr tief. Leicht verzerrt bekommt er Obertöne, die auch ein Handy wiedergibt (wie in Herz.luau)
	neu("DistortionSoundEffect", "Verzerrt", herz, { Level = 0.35, Priority = 2 })
	neu("EqualizerSoundEffect", "Klang", herz, { LowGain = 0, MidGain = 4, HighGain = -12, Priority = 1 })
	local schlagAb, schlagSeit = 0, -10

	local entdeckt, fang = -10, -10
	me:GetAttributeChangedSignal("Entdeckt"):Connect(function()
		local seit = me:GetAttribute("Entdeckt")
		if seit and math.abs(workspace:GetServerTimeNow() - seit) < 2 then
			entdeckt = os.clock()
		end
	end)

	------------------------------------------------------------------ Was ist gerade das Ziel?
	local function punktVon(p, y)
		return Vector3.new(p[1], y or 4, p[2])
	end
	-- Ergebnis: Schlüssel, Satz, Ort (oder nil)
	local function aufgabe(phase, gefangen)
		local S = Worte.SATZ
		local allein = karte:GetAttribute("Allein") == true
		if me:GetAttribute("Draussen") then
			return "Draussen", S.Draussen, nil
		elseif gefangen then
			return "Gefangen", S.Gefangen, nil
		end
		for _, p in Players:GetPlayers() do
			if p ~= me and p:GetAttribute("Gefangen") then
				return "Freund", S.Freund, punktVon(J.FANG.buehne)
			end
		end
		if (me:GetAttribute("Fahrt") or "") ~= "" then
			return "Fahrt", nil, nil -- das Fahrgeschäft sagt selbst, was zu tun ist
		elseif me:GetAttribute("Karte") then
			return "Karte", allein and S.KarteAllein or S.Karte, nil
		elseif phase == "Flucht" then
			return "Tor", S.Tor, punktVon(J.FLUCHT.tor)
		elseif phase == "Finale" then
			return "Finale", S.Finale, punktVon({ 0, 0 })
		elseif karte:GetAttribute("Chip") == "Liegt" then
			return "Chip", S.Chip, karte:GetAttribute("ChipOrt")
		end
		local bude, baelle = karte:GetAttribute("Bude"), me:GetAttribute("Baelle") or 0
		if bude == "Zu" and baelle >= J.BALL.tragen then
			return "Voll", S.Voll, punktVon(J.KORB.ort)
		end
		-- Sonst zeigt der Pfeil zum nächsten offenen Fahrgeschäft
		local ich = me.Character and me.Character.PrimaryPart
		local ort, weit
		for name, f in J.FAHRTEN do
			local zustand = karte:GetAttribute(name)
			if ich and (zustand == "Offen" or zustand == "Laeuft") then
				local p = punktVon(f.ort)
				local d = (p - ich.Position).Magnitude
				if not weit or d < weit then
					ort, weit = p, d
				end
			end
		end
		if ort then
			return "Chips", allein and S.ChipsAllein or S.Chips, ort
		elseif bude == "Zu" then
			return "Sammeln", allein and S.SammelnAllein or S.Sammeln, baelle > 0 and punktVon(J.KORB.ort) or nil
		end
		return "Nichts", nil, nil
	end

	local gesagt, runde, zuletzt, zuletztAb = {}, nil, nil, 0
	local api = { vorn = vorn }

	function api.post(name, d)
		if name == "Ansage" and d then
			durchsage = d.satz
			durchsageAb = os.clock() + GONG
		elseif name == "Fang" then
			fang = os.clock()
		elseif name == "Karte" and d and d.art == "verbrannt" and d.wer == me.Name then
			kalt = 0
		end
	end

	function api.bild(dt, phase)
		local uhrzeit, jetzt = os.clock(), workspace:GetServerTimeNow()
		if karte:GetAttribute("Runde") ~= runde then
			runde = karte:GetAttribute("Runde")
			gesagt, zuletzt, satzBis, fang, kalt = {}, nil, 0, -10, 0
		end
		local spielt = phase == "Nacht" or phase == "Finale" or phase == "Flucht"
		local ende = phase == "Ende"
		local draussen = me:GetAttribute("Draussen") == true
		local gefangen = spielt and me:GetAttribute("Gefangen") == true
		local versteckt = spielt and not gefangen and me:GetAttribute("Versteckt") == true
		local faehrt = spielt and (me:GetAttribute("Fahrt") or "") ~= ""
		local aktiv = spielt and not gefangen and not versteckt and not draussen and not faehrt

		-- Fang: erst der Schreck, dann kurz schwarz, dann der Blick durch die Pappfigur
		local f = uhrzeit - fang
		local decke = spielt and math.clamp((f - 0.95) / 0.2, 0, 1) * math.clamp((2.1 - f) / 0.55, 0, 1) or 0
		schwarz.Visible = decke > 0
		schwarz.BackgroundTransparency = 1 - decke
		local imFang = spielt and f < 1.15
		augen(gefangen and not imFang and 0.95 or 0)

		-- Knöpfe
		rennen.Visible = aktiv
		if aktiv then
			kraftring(me:GetAttribute("Kraft") or 1)
			local an = me:GetAttribute("Tempo") == "Rennen"
			setze(rennen, "BackgroundColor3", an and GOLD or DUNKEL)
			setze(rennen, "BackgroundTransparency", an and 0.1 or 0.45)
			setze(rennrand, "Transparency", an and 1 or 0.55)
			setze(laeufer, "ImageColor3", an and DUNKEL or CREME)
		end
		local baelle = me:GetAttribute("Baelle") or 0
		local kann = aktiv and (baelle > 0 or me:GetAttribute("AmStand") == true)
		werfen.Visible, punkt.Visible = kann, kann
		zweiter.Visible = baelle > 1 or me:GetAttribute("AmStand") == true
		erster.Position = UDim2.new(0.5, zweiter.Visible and -5 or 0, 0.5, zweiter.Visible and 5 or 0)
		zeigeAktion(spielt and not draussen and not imFang and me:GetAttribute("Aktion") or "")
		wechsel.Visible = gefangen and not imFang

		-- Karte in der Hand
		zeigeKarte(dt, jetzt, (aktiv or versteckt) and me:GetAttribute("Karte") == true)
		kalt = math.max(0, kalt - dt / 2.4)

		-- Oben
		local bude = karte:GetAttribute("Bude")
		local seitTor = karte:GetAttribute("TorSeit") and jetzt - karte:GetAttribute("TorSeit") or -1
		oben.Visible = aktiv and bude == "Zu" and phase == "Nacht" and baelle > 0
		if oben.Visible then
			ballreihe(karte:GetAttribute("Korb") or 0, karte:GetAttribute("KorbZiel") or J.BALL.ziel[1])
		end
		chips.Visible = aktiv and phase == "Nacht"
		zeigeChips(karte:GetAttribute("Chips") or 0)
		tor.Visible = aktiv and phase == "Flucht" and seitTor >= 0 and seitTor < J.FLUCHT.oeffnen
		torgold.Size = UDim2.fromScale(math.clamp(seitTor / J.FLUCHT.oeffnen, 0, 1), 1)

		-- Ziel: ein Satz nur beim Wechsel, danach höchstens noch der Pfeil
		local ort
		if spielt and not versteckt then
			local schluessel, text, ziel = aufgabe(phase, gefangen)
			ort = ziel
			if schluessel ~= zuletzt then
				zuletzt, zuletztAb = schluessel, uhrzeit + (gefangen and 2.1 or 0.25)
			end
			if zuletztAb and uhrzeit >= zuletztAb then
				zuletztAb = nil
				if text and (schluessel == "Freund" or not gesagt[schluessel]) then
					gesagt[schluessel] = true
					sprich(text)
				end
			end
		end
		zeigePfeil(dt, jetzt, typeof(ort) == "Vector3" and ort or nil)
		satz.Visible = spielt and not versteckt and not imFang and uhrzeit < satzBis and decke < 0.5
		if satz.Visible then
			setze(satz, "Text", sag(satzWas))
			satz.TextTransparency = math.clamp(1 - (satzBis - uhrzeit) / 0.5, 0, 1)
			satz.TextStrokeTransparency = 0.25 + 0.75 * satz.TextTransparency
		end

		-- Versteck
		local uebrig = (me:GetAttribute("VersteckEnde") or math.huge) - jetzt
		uhr.Visible = versteckt and uebrig <= 5 and uebrig > 0
		if uhr.Visible then
			setze(uhr, "Text", tostring(math.ceil(uebrig)))
		end
		for _, s in spalt do
			s.Visible = versteckt
		end

		-- Gefangen
		local freiIn = (me:GetAttribute("FreiAb") or 0) - jetzt
		frei.Visible = gefangen and not imFang and decke < 0.5 and freiIn > 0
		if frei.Visible then
			setze(frei, "Text", sag("Frei in " .. math.ceil(freiIn) .. " s"))
		end
		local uebrigeLeben = me:GetAttribute("Leben")
		if uebrigeLeben ~= lebenVorher then
			local verloren = lebenVorher and uebrigeLeben and uebrigeLeben < lebenVorher
			for i, m in masken do
				local da = i <= (uebrigeLeben or J.FANG.leben)
				m.o.BackgroundTransparency = da and 0 or 0.72
				if verloren and i == uebrigeLeben + 1 then
					m.masse.Scale = 1.6
					sanft(m.masse, 0.7, { Scale = 1 })
				end
			end
			lebenBis = verloren and uhrzeit + 3.5 or 0
			lebenVorher = uebrigeLeben
		end
		leben.Visible = spielt and not imFang and decke < 0.5 and (gefangen or uhrzeit < lebenBis)

		-- Hasans Nähe: Das Herz klopft, der Rand wird dunkler. Die Richtung verrät nichts davon
		local naehe = 0
		local wurzel = figur and (figur.PrimaryPart or figur:FindFirstChild("HumanoidRootPart"))
		local ich = me.Character and me.Character.PrimaryPart
		if wurzel and ich and spielt and not gefangen and not draussen and figur:GetAttribute("Da") ~= false then
			naehe = math.clamp((WEIT - (wurzel.Position - ich.Position).Magnitude) / (WEIT - NAH), 0, 1)
		end
		local haelt = finger ~= nil and was == "Luft"
		local puls = math.max(naehe, haelt and 0.9 or 0)
		if puls > 0.04 and uhrzeit >= schlagAb then
			schlagAb, schlagSeit = uhrzeit + 1.15 - 0.7 * puls, uhrzeit
			herz.Volume, herz.PlaybackSpeed = 0.25 + 0.75 * puls, 1 + 0.4 * puls
			herz:Play()
		end
		local seit = uhrzeit - schlagSeit
		local welle = seit < 0.08 and seit / 0.08 or math.exp(-(seit - 0.08) * 5)
		dunkel(
			if ende
				then 0.55
				elseif not spielt then 0
				else math.max(naehe * 0.8 + 0.14 * puls * welle, versteckt and 0.5 or 0, haelt and 0.95 or 0)
		)
		local s = uhrzeit - entdeckt
		local stoss = s < 0.12 and s / 0.12 or math.exp(-(s - 0.12) * 2.2)
		local griff = f < 1.15 and math.clamp(f / 0.15, 0, 1) or 0
		schreck(spielt and math.max(s < 3 and not gefangen and 0.75 * stoss or 0, 0.62 * griff) or 0)
		kaelte(aktiv and math.max(0.6 * kalt, karteDa and 0.08 + 0.02 * math.sin(jetzt * 1.7) or 0) or 0)

		-- Durchsage
		local a = uhrzeit - durchsageAb
		local text = durchsage
			and a >= 0
			and a < 3.8
			and (spielt or ende)
			and decke < 0.5
			and Ansagen.satz(durchsage, runde, Sprache.aktuell)
		ansage.Visible = text and true or false
		if text then
			setze(worte, "Text", text)
			setze(ansage, "Position", UDim2.new(0.5, 0, 1, ende and -160 or -112))
			ansage.GroupTransparency = 1 - math.min(1, a / 0.25, (3.8 - a) / 0.4)
		end

		-- Ende
		local seitEnde = ende and jetzt - (karte:GetAttribute("Schluss") or jetzt) or 0
		nochmal.Visible = ende
			and seitEnde >= 3
			and (not me:GetAttribute("Reise") or me:GetAttribute("Reise") == "fehler")
		setze(nochmal, "Text", sag("Noch einmal"))
		schluss.Visible = ende and seitEnde >= 1
		if schluss.Visible then
			local alle, raus = Players:GetPlayers(), 0
			for _, p in alle do
				raus += p:GetAttribute("Draussen") and 1 or 0
			end
			local S = Worte.SATZ
			setze(
				schluss,
				"Text",
				sag(
					if raus > 0 and raus < #alle
						then S.Einer
						elseif raus > 0 or karte:GetAttribute("Gut") then (
							#alle == 1 and S.GewonnenAllein or S.Gewonnen
						)
						else S.Verloren
				)
			)
			schluss.TextTransparency = math.clamp(1 - (seitEnde - 1) / 0.8, 0, 1)
			schluss.TextStrokeTransparency = 0.2 + 0.8 * schluss.TextTransparency
		end
	end
	return api
end
return M
