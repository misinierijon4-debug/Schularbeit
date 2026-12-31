-- Anzeigen und Knöpfe, die nur in besonderen Momenten erscheinen. Gleiches Aussehen wie Anzeige.luau.
local M = {}
local t = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Sprache")).t
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local CREME = Color3.fromRGB(243, 227, 200)
local ROT = Color3.fromRGB(232, 84, 56)
-- bau: Werkzeuge aus Anzeige.luau. gui: über dem Bild, flaeche: bildfüllend dahinter
function M.neu(bau, gui, flaeche)
	local api = {}
	local neu, text, sanft = bau.neu, bau.text, bau.sanft

	-- Kurze Warnung in der oberen Bildmitte, groß genug fürs Handy
	local warnung = text(gui, "Warnung", 24, Enum.Font.GothamBold, CREME)
	warnung.AnchorPoint = Vector2.new(0.5, 0.5)
	warnung.Position = UDim2.fromScale(0.5, 0.28)
	warnung.Size = UDim2.new(0.8, 0, 0, 34)
	warnung.TextScaled = true
	warnung.TextTransparency = 1
	warnung.TextStrokeTransparency = 1
	neu("UITextSizeConstraint", "Schrift", warnung, { MaxTextSize = 24, MinTextSize = 13 })
	local bis
	-- worte: schon übersetzt. dauer in Sekunden
	function api.warne(worte, dauer, gefahr)
		warnung.Text = worte
		warnung.TextColor3 = gefahr and ROT or CREME
		sanft(warnung, 0.2, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
		bis = os.clock() + dauer
	end
	function api.still()
		if bis then
			bis = nil
			sanft(warnung, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end

	-- Symbol aus symbole/symbole2.png oder, solange es fehlt, ein kurzes Wort
	local function zeichen(eltern, feld, wort)
		if bau.symbole ~= "" then
			return neu("ImageLabel", "Symbol", eltern, {
				AnchorPoint = Vector2.one / 2,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.56, 0.56),
				BackgroundTransparency = 1,
				Image = bau.symbole,
				ImageRectOffset = Vector2.new(256 * feld, 0),
				ImageRectSize = Vector2.one * 256,
				ImageColor3 = CREME,
				ZIndex = 3,
			})
		end
		local l = text(eltern, "Wort", 15, Enum.Font.GothamBold, CREME)
		l.Size = UDim2.fromScale(1, 1)
		l.ZIndex = 3
		l:SetAttribute("Wort", wort)
		return l
	end
	-- Runder Knopf, gerechnet von der rechten unteren Ecke
	local function knopf(name, feld, wort, groesse, rechts, unten)
		local b = neu("TextButton", name, gui, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.new(1, -rechts - groesse / 2, 1, -unten - groesse / 2),
			Size = UDim2.fromOffset(groesse, groesse),
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.35,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
		})
		bau.rund(b)
		local kante = neu("UIStroke", "Rand", b, {
			Color = BERNSTEIN,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		local bild = zeichen(b, feld, wort)
		local masse = neu("UIScale", "Druck", b, {})
		local function sichtbar(an)
			if an and not b.Visible and bild:IsA("TextLabel") then
				bild.Text = t(wort)
			end
			b.Visible = an
		end
		return b, kante, masse, sichtbar
	end

	-- Luft anhalten: Der Knopf ist die Lunge, die Füllung schrumpft mit der Luft
	local lunge, lungenrand, lungendruck, lungeZeigen = knopf("Luft", 1, "Luft", 104, 18, 108)
	local fuellung = neu("Frame", "Fuellung", lunge, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BERNSTEIN,
		BackgroundTransparency = 0.45,
		ZIndex = 2,
	})
	bau.rund(fuellung)
	-- druecke(eingabe): Der Daumen liegt auf dem Knopf. Das Loslassen merkt sich client/Luft.luau
	function api.luftknopf(druecke)
		lunge.InputBegan:Connect(function(eingabe)
			if
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			then
				druecke(eingabe)
			end
		end)
	end
	-- anteil: Luft von 0 bis 1
	function api.luft(sichtbar, anteil, haelt)
		if not sichtbar then
			if lunge.Visible then
				lungeZeigen(false)
			end
			return
		end
		lungeZeigen(true)
		local knapp = anteil < 0.35
		fuellung.Size = UDim2.fromScale(anteil, anteil)
		fuellung.BackgroundColor3 = knapp and ROT or BERNSTEIN
		lungenrand.Color = haelt and CREME or ROT
		-- Noch nicht gedrückt: Der Knopf pulsiert. Wird die Luft knapp, zittert er
		local zeit = os.clock()
		lungendruck.Scale = not haelt and 1 + 0.08 * math.sin(zeit * 14)
			or knapp and 0.94 + 0.03 * math.sin(zeit * 45)
			or 0.94
	end

	-- Werfen: nur da, solange man eine Dose trägt
	local wurf, _, wurfdruck, wurfZeigen = knopf("Werfen", 0, "Werfen", 62, 98, 92)
	function api.wurfknopf(druecke)
		wurf.InputBegan:Connect(function(eingabe)
			if
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			then
				wurfdruck.Scale = 0.88
				sanft(wurfdruck, 0.2, { Scale = 1 })
				druecke()
			end
		end)
	end
	function api.wurf(sichtbar)
		if sichtbar ~= wurf.Visible then
			wurfZeigen(sichtbar)
		end
	end

	-- Batterie: kleines Bild über dem Lampenknopf, nur wenn sie schwach ist oder gerade gewechselt wurde
	local batterie = neu("CanvasGroup", "Batterie", gui, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -33, 1, -178),
		Size = UDim2.fromOffset(48, 22),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
	})
	local gehaeuse = neu("Frame", "Gehaeuse", batterie, {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(38, 18),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.4,
	})
	neu("UICorner", "Rund", gehaeuse, { CornerRadius = UDim.new(0, 4) })
	local gehaeuserand = neu("UIStroke", "Rand", gehaeuse, { Color = CREME, Thickness = 2 })
	local pol = neu("Frame", "Pol", batterie, {
		Position = UDim2.fromOffset(43, 7),
		Size = UDim2.fromOffset(4, 8),
		BackgroundColor3 = CREME,
		BorderSizePixel = 0,
	})
	local ladung = neu("Frame", "Ladung", gehaeuse, {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(32, 12),
		BackgroundColor3 = BERNSTEIN,
		BorderSizePixel = 0,
	})
	neu("UICorner", "Rund", ladung, { CornerRadius = UDim.new(0, 2) })
	local batterieDa = false
	function api.batterie(sichtbar, stand, schwach)
		if sichtbar ~= batterieDa then
			batterieDa = sichtbar
			sanft(batterie, 0.3, { GroupTransparency = sichtbar and 0 or 1 })
		end
		if not sichtbar then
			return
		end
		ladung.Size = UDim2.fromOffset(math.max(2, 32 * stand / 100), 12)
		ladung.BackgroundColor3 = schwach and ROT or BERNSTEIN
		local farbe = stand == 0 and math.floor(os.clock() * 2) % 2 == 0 and ROT or CREME
		gehaeuserand.Color = farbe
		pol.BackgroundColor3 = farbe
	end

	-- Zwei Verläufe übereinander färben den Bildrand und lassen die Mitte frei
	local function rahmen(name, farbe, breite)
		local halter = neu("Frame", name, flaeche, {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
		})
		local seiten = {}
		for i, drehung in { 0, 90 } do
			local f = neu("Frame", "Seite", halter, {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = farbe,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
			})
			neu("UIGradient", "Verlauf", f, {
				Rotation = drehung,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(breite, 1),
					NumberSequenceKeypoint.new(1 - breite, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			})
			seiten[i] = f
		end
		return function(staerke)
			for _, f in seiten do
				f.BackgroundTransparency = 1 - staerke
				f.Visible = staerke > 0.01
			end
		end
	end
	-- Dunkler Rand: zieht sich zu, wenn es ernst wird
	local faerbe = rahmen("Rand", Color3.new(0, 0, 0), 0.3)
	-- Roter Schein im Takt des Herzens (client/Herz.luau), 0 bis 1
	api.puls = rahmen("Puls", Color3.fromRGB(150, 14, 8), 0.2)
	local wuensche, dunkel = {}, 0
	-- Jede Regel darf sich einen Rand wünschen (0 bis 1), der stärkste gewinnt
	function api.rand(wer, staerke)
		wuensche[wer] = staerke
	end
	function api.schritt(dt)
		if bis and os.clock() > bis then
			api.still()
		end
		local ziel = 0
		for _, w in wuensche do
			ziel = math.max(ziel, w)
		end
		dunkel += (ziel - dunkel) * (1 - math.exp(-4 * dt))
		faerbe(dunkel)
	end
	return api
end
return M
