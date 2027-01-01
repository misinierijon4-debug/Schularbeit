-- Alles, was in Hasans Kirmes auf dem Bildschirm steht. Die Aufgabe oben, der Hinweis und die Warnung sind die der Fabrik
-- (Anzeige.luau, Zusatzanzeige.luau), der Rest hat dieselben Farben, Schriften und Maße. Hier stehen keine Spielregeln.
-- Alle Texte kommen schon übersetzt herein.
local Client = script.Parent.Parent
local Anzeige = require(Client:WaitForChild("Anzeige"))
local Zusatzanzeige = require(Client:WaitForChild("Zusatzanzeige"))
local Zeichen = require(Client:WaitForChild("Zeichen"))
local Dinge = require(script.Parent:WaitForChild("Dinge"))
local Maus = game:GetService("UserInputService")
local Zahlen =
	require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Kirmes"):WaitForChild("Zahlen"))
local bau = Anzeige.bau
local neu, rund, text, sanft = bau.neu, bau.rund, bau.text, bau.sanft
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local mitte = Vector2.one / 2
local M = {}

local function gedrueckt(eingabe)
	return eingabe.UserInputType == Enum.UserInputType.Touch or eingabe.UserInputType == Enum.UserInputType.MouseButton1
end
local function rand(o, farbe, dick)
	return neu("UIStroke", "Rand", o, {
		Color = farbe,
		Thickness = dick,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end
local function passend(l, klein, gross)
	l.TextScaled = true
	neu("UITextSizeConstraint", "Schrift", l, { MinTextSize = klein, MaxTextSize = gross })
end

-- Das runde Bild eines Verdächtigen. v: id, name, nummer
local function bildnis(eltern, v, anteil)
	local nr = tonumber(string.match(v.id, "^b:(%d+)$"))
	local f = nr and Zahlen.FARBEN[nr]
	local kreis = neu("Frame", "Bildnis", eltern, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 9),
		Size = UDim2.fromScale(anteil, anteil),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundColor3 = f and Color3.fromRGB(f[1], f[2], f[3]) or Color3.fromRGB(70, 48, 34),
		BorderSizePixel = 0,
	})
	rund(kreis)
	if nr then -- Besucher: ihr Ballon mit dem Bild darauf
		Zeichen.bild(bau, kreis, nr, 0.66)
	elseif v.id == "niemand" or v.id == "hasan" then -- Hasans Holzmaske: zwei Augenlöcher und ein breites Lächeln
		kreis.BackgroundColor3 = Color3.fromRGB(196, 150, 98)
		for _, x in { 0.3, 0.7 } do
			rund(neu("Frame", "Auge", kreis, {
				AnchorPoint = mitte,
				Position = UDim2.fromScale(x, 0.4),
				Size = UDim2.fromScale(0.16, 0.2),
				BackgroundColor3 = DUNKEL,
			}))
		end
		rund(neu("Frame", "Mund", kreis, {
			AnchorPoint = mitte,
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(0.56, 0.13),
			BackgroundColor3 = Color3.fromRGB(150, 34, 28),
		}))
	else -- Spieler: Anfangsbuchstabe, darüber das Bild der Figur, sobald Roblox es geladen hat
		local b = text(kreis, "Buchstabe", 26, Enum.Font.GothamBold, CREME)
		b.Size = UDim2.fromScale(1, 1)
		b.Text = string.upper(string.sub(v.name, 1, 1))
		if (v.nummer or 0) > 0 then
			rund(neu("ImageLabel", "Foto", kreis, {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = `rbxthumb://type=AvatarHeadShot&id={v.nummer}&w=150&h=150`,
			}))
		end
	end
	return kreis
end
-- Karte mit Bild und Name. klasse: Frame oder TextButton
local function karte(eltern, klasse, v, lage)
	local k = neu(klasse, "Karte", eltern, {
		AnchorPoint = mitte,
		Position = lage.ort,
		Size = lage.groesse,
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	})
	neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 14) })
	bildnis(k, v, 0.66)
	local name = text(k, "Name", 13, Enum.Font.GothamBold, CREME)
	name.AnchorPoint = Vector2.new(0.5, 1)
	name.Position = UDim2.new(0.5, 0, 1, lage.punkte and -22 or -5)
	name.Size = UDim2.new(1, -8, 0, 16)
	name.Text = v.zeige or ""
	passend(name, 9, 13)
	return k
end
-- Karten nebeneinander in der Mitte. Passt auch sieben auf ein kleines Handy
local function reihe(anzahl, nr, y, hoch, punkte)
	local breit = math.min(0.125, 0.96 / anzahl)
	return {
		ort = UDim2.fromScale(0.5 + (nr - (anzahl + 1) / 2) * breit, y),
		groesse = UDim2.new(breit, -8, 0, hoch),
		punkte = punkte,
	}
end

-- melde(was, wert): Wurf, Drehen, Ruehren, Ruf, Hilfe, Trick, Maske, Stimme, Nochmal
function M.neu(gui, touch, melde)
	local api = {}
	local schirm = neu("ScreenGui", "Kirmes", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 5,
	})
	local fabrik = Anzeige.neu(schirm, touch, function() end, 0)
	-- Der dunkle Rand geht bis unter die Kamerakerbe
	local flaeche =
		neu("ScreenGui", "KirmesRand", gui, { ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 4 })
	flaeche.ScreenInsets = Enum.ScreenInsets.None
	local zusatz = Zusatzanzeige.neu(bau, schirm, flaeche)

	------------------------------------------------------------------ Fadenkreuz, Werfen und Bälle
	local kreuz = neu("Frame", "Fadenkreuz", schirm, {
		AnchorPoint = mitte,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = CREME,
		BackgroundTransparency = 0.25,
		Visible = false,
	})
	rund(kreuz)
	local werfen = neu("TextButton", "Wurf", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(78, 78),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.35,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextColor3 = CREME,
		TextSize = 15,
		Text = "",
		Visible = false,
	})
	rund(werfen)
	rand(werfen, BERNSTEIN, 2)
	local druck = neu("UIScale", "Druck", werfen, {})
	werfen.InputBegan:Connect(function(eingabe)
		if gedrueckt(eingabe) then
			druck.Scale = 0.88
			sanft(druck, 0.2, { Scale = 1 })
			melde("Wurf")
		end
	end)
	local vorrat = neu("Frame", "Baelle", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -24, 1, touch and -106 or -24),
		Size = UDim2.fromOffset(66, 18),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local punkte = {}
	for i = 1, Zahlen.KORB.baelle do
		punkte[i] = neu("Frame", "Ball", vorrat, {
			Position = UDim2.fromOffset((i - 1) * 24, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = Color3.fromRGB(205, 60, 48),
		})
		rund(punkte[i])
	end
	-- anzahl: Bälle in der Hand. an: Hier darf geworfen werden
	function api.baelle(anzahl, an, wort)
		werfen.Text = wort
		werfen.Visible = touch and an and anzahl > 0
		kreuz.Visible = an and anzahl > 0
		vorrat.Visible = an and anzahl > 0
		for i, p in punkte do
			p.BackgroundTransparency = i <= anzahl and 0 or 0.8
		end
	end

	------------------------------------------------------------------ Glücksrad: So lange der Daumen drauf ist, dreht es sich
	local drehen = neu("TextButton", "Drehen", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(96, 96),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.25,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextColor3 = CREME,
		TextSize = 16,
		Text = "",
		Modal = true,
		Visible = false,
	})
	rund(drehen)
	rand(drehen, BERNSTEIN, 2)
	-- finger[knopf] ist die Berührung, die gerade auf dem Knopf liegt
	local finger = {}
	local function lasse(knopf)
		if finger[knopf] then
			finger[knopf] = nil
			if knopf == drehen then
				drehen.BackgroundColor3, drehen.TextColor3 = DUNKEL, CREME
				melde("Drehen", false)
			end
		end
	end
	drehen.InputBegan:Connect(function(eingabe)
		if gedrueckt(eingabe) and not finger[drehen] then
			finger[drehen] = eingabe
			drehen.BackgroundColor3, drehen.TextColor3 = BERNSTEIN, DUNKEL
			melde("Drehen", true)
		end
	end)
	function api.drehen(an, wort)
		drehen.Visible = an
		drehen.Text = wort
		if not an then
			lasse(drehen)
		end
	end

	------------------------------------------------------------------ Zuckerkessel: Der Daumen rührt im Kreis dem Licht nach. Oben ist 0 Grad
	local kessel = neu("TextButton", "Kessel", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(164, 164),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.25,
		AutoButtonColor = false,
		Text = "",
		Modal = true,
		Visible = false,
	})
	rund(kessel)
	local kesselrand = rand(kessel, BERNSTEIN, 3)
	local function punkt(name, groesse, farbe)
		local p = neu("Frame", name, kessel, {
			AnchorPoint = mitte,
			Size = UDim2.fromOffset(groesse, groesse),
			BackgroundColor3 = farbe,
			BorderSizePixel = 0,
		})
		rund(p)
		return p
	end
	local function lege(p, winkel, weit)
		local w = math.rad(winkel)
		p.Position = UDim2.fromScale(0.5 + weit * math.sin(w), 0.5 - weit * math.cos(w))
	end
	local licht = punkt("Licht", 40, Color3.fromRGB(255, 140, 180))
	local loeffel = punkt("Loeffel", 22, CREME)
	local hand, gemeldet = nil, 0
	local function ruehre(eingabe)
		local hin = Vector2.new(eingabe.Position.X, eingabe.Position.Y)
			- kessel.AbsolutePosition
			- kessel.AbsoluteSize / 2
		if hin.Magnitude > 8 then
			hand = math.deg(math.atan2(hin.X, -hin.Y)) % 360
		end
	end
	kessel.InputBegan:Connect(function(eingabe)
		if gedrueckt(eingabe) and not finger[kessel] then
			finger[kessel] = eingabe
			ruehre(eingabe)
		end
	end)
	Maus.InputChanged:Connect(function(eingabe)
		local f = finger[kessel]
		if
			f
			and (
				eingabe == f
				or f.UserInputType == Enum.UserInputType.MouseButton1
					and eingabe.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			ruehre(eingabe)
		end
	end)
	Maus.InputEnded:Connect(function(eingabe)
		for _, knopf in { drehen, kessel } do
			if eingabe == finger[knopf] then
				lasse(knopf)
			end
		end
	end)
	-- winkel: wo das Licht steht. gut: Der Server sieht, dass richtig gerührt wird
	function api.kessel(an, winkel, gut)
		kessel.Visible = an
		if not an then
			lasse(kessel)
			hand = nil
			return
		end
		lege(licht, winkel, 0.37)
		loeffel.Visible = hand ~= nil
		kesselrand.Color = gut and Color3.fromRGB(120, 200, 110) or BERNSTEIN
		if hand then
			lege(loeffel, hand, 0.37)
			if finger[kessel] and os.clock() - gemeldet >= 0.1 then
				gemeldet = os.clock()
				melde("Ruehren", hand)
			end
		end
	end

	------------------------------------------------------------------ Vor der Bildtafel: eins von sechs Bildern zurufen. Welches, entscheidet man selbst
	local rufen = neu("Frame", "Rufen", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(172, 114),
		BackgroundTransparency = 1,
		Visible = false,
	})
	for nr = 1, 6 do
		local k = neu("TextButton", "Ruf", rufen, {
			Position = UDim2.fromOffset((nr - 1) % 3 * 58, (nr - 1) // 3 * 58),
			Size = UDim2.fromOffset(54, 54),
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.25,
			AutoButtonColor = false,
			Text = "",
			Modal = true,
			Visible = false,
		})
		rund(k)
		k:SetAttribute("Bild", nr)
		local kante = rand(k, BERNSTEIN, 2)
		Dinge.kreis(k, nr, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.86))
		k.Activated:Connect(function()
			kante.Color = CREME
			sanft(kante, 0.6, { Color = BERNSTEIN })
			melde("Ruf", nr)
		end)
	end
	function api.rufen(an)
		rufen.Visible = an
		for _, k in rufen:GetChildren() do
			k.Visible = an
		end
	end

	------------------------------------------------------------------ Glücksmünze, Bilder einer Tafel und der gefundene Zettel
	local muenze = neu("Frame", "Muenze", schirm, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 74),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = BERNSTEIN,
		Visible = false,
	})
	rund(muenze)
	rand(muenze, Color3.fromRGB(150, 100, 40), 2)
	Zeichen.bild(bau, muenze, 6, 0.7).ImageColor3 = Color3.fromRGB(110, 66, 24)
	function api.muenze(an)
		muenze.Visible = an
	end
	local zettel
	local streifen = neu("Frame", "Bilder", schirm, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 146),
		Size = UDim2.fromOffset(300, 70),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local gezeigt
	-- worte: „1:4,2:6“ oder nil
	function api.bilder(worte)
		streifen.Visible = worte ~= nil and not zettel.Visible
		if worte and worte ~= gezeigt then
			gezeigt = worte
			for _, x in streifen:GetChildren() do
				x:Destroy()
			end
			local liste = Dinge.lies(worte)
			for i, x in liste do
				local wo = (i - (#liste + 1) / 2) * 64
				local zahl = text(streifen, "Nummer", 15, Enum.Font.GothamBold, CREME)
				zahl.AnchorPoint = Vector2.new(0.5, 0)
				zahl.Position = UDim2.new(0.5, wo, 0, 0)
				zahl.Size = UDim2.fromOffset(40, 18)
				zahl.TextStrokeTransparency = 0.4
				zahl.Text = #liste > 1 and tostring(x.nr) or ""
				Dinge.kreis(streifen, x.bild, UDim2.new(0.5, wo, 0, 44), UDim2.fromOffset(46, 46))
			end
		end
	end
	-- Das zugerufene Bild steht über dem Drehknopf, damit das Rad frei bleibt
	local gerufen = neu("Frame", "Gerufen", schirm, {
		AnchorPoint = Vector2.one,
		Position = UDim2.new(1, -30, 1, -126),
		Size = UDim2.fromOffset(72, 72),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local rief
	function api.gerufen(nr)
		gerufen.Visible = nr ~= nil
		if nr and nr ~= rief then
			rief = nr
			for _, x in gerufen:GetChildren() do
				x:Destroy()
			end
			Dinge.kreis(gerufen, nr, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1))
		end
	end
	zettel = neu("Frame", "Zettel", schirm, {
		AnchorPoint = mitte,
		Position = UDim2.fromScale(0.5, 0.58),
		Size = UDim2.fromOffset(330, 130),
		BackgroundColor3 = Color3.fromRGB(226, 208, 168),
		BorderSizePixel = 0,
		Rotation = -2,
		Visible = false,
	})
	neu("UICorner", "Ecke", zettel, { CornerRadius = UDim.new(0, 4) })
	local schrift = text(zettel, "Schrift", 18, Enum.Font.GothamMedium, Color3.fromRGB(58, 38, 24))
	schrift.AnchorPoint = mitte
	schrift.Position = UDim2.fromScale(0.5, 0.5)
	schrift.Size = UDim2.new(1, -36, 1, -24)
	schrift.TextWrapped = true
	passend(schrift, 14, 19)
	function api.zettel(satz)
		zettel.Visible = satz ~= nil
		schrift.Text = satz or ""
	end

	------------------------------------------------------------------ Der Knopf, den nur einer sieht, und der Balken beim Untersuchen
	local function breiterKnopf(eltern, name, melden, hoch)
		local k = neu("TextButton", name, eltern, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -58),
			Size = UDim2.fromOffset(230, hoch),
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.1,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			TextColor3 = CREME,
			TextSize = 19,
			Text = "",
			Visible = false,
		})
		neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 18) })
		rand(k, BERNSTEIN, 2)
		k.Activated:Connect(function()
			melde(melden)
		end)
		return k
	end
	local trick = breiterKnopf(schirm, "Trick", "Trick", 50)
	trick.Position = UDim2.new(0.5, -18, 1, -80) -- darunter steht der Hinweis
	function api.trick(wort)
		trick.Visible = wort ~= nil
		trick.Text = wort or ""
	end
	local hilfe = breiterKnopf(schirm, "Hilfe", "Hilfe", 58)
	hilfe.Modal = true
	function api.hilfe(wort)
		hilfe.Visible = wort ~= nil
		hilfe.Text = wort or ""
	end
	local tafelbild = neu("Frame", "Fahrkarte", schirm, {
		AnchorPoint = mitte,
		Position = UDim2.fromScale(0.83, 0.28),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = DUNKEL,
		Visible = false,
	})
	rund(tafelbild)
	rand(tafelbild, BERNSTEIN, 2)
	local motiv = Zeichen.bild(bau, tafelbild, 1, 0.78)
	function api.fahrkarte(nr)
		tafelbild.Visible = nr ~= nil and nr > 0
		if tafelbild.Visible then
			Zeichen.wechsle(motiv, nr)
		end
	end
	local balken = neu("Frame", "Untersuchen", schirm, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(180, 6),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	rund(balken)
	local fuellung = neu("Frame", "Fuellung", balken, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = BERNSTEIN })
	rund(fuellung)
	function api.untersuchen(anteil)
		balken.Visible = anteil ~= nil and anteil > 0
		fuellung.Size = UDim2.fromScale(anteil or 0, 1)
	end

	------------------------------------------------------------------ Beweis: Wer war bei der Spur?
	local function tafel(name, y)
		local f =
			neu("Frame", name, schirm, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
		local titel = text(f, "Titel", 18, Enum.Font.GothamBold, CREME)
		titel.AnchorPoint = mitte
		titel.Position = UDim2.fromScale(0.5, y)
		titel.Size = UDim2.new(0.86, 0, 0, 28)
		titel.TextStrokeTransparency = 0.4
		passend(titel, 12, 20)
		return f, titel
	end
	local function leere(f)
		for _, o in f:GetChildren() do
			if o.Name == "Karte" then
				o:Destroy()
			end
		end
	end
	local beweis, beweistitel = tafel("Beweis", 0.25)
	function api.verdeckeBeweis(an)
		beweis.Visible = not an and beweistitel.Text ~= ""
	end
	function api.beweis(titel, liste)
		leere(beweis)
		if titel then
			zusatz.still()
		end
		beweis.Visible = titel ~= nil
		beweistitel.Text = titel or ""
		for nr, v in liste or {} do
			karte(beweis, "Frame", v, reihe(#liste, nr, 0.5, 96))
		end
	end

	------------------------------------------------------------------ Anklage: Karten zum Antippen. Ein Punkt je Spur, bei der jemand stand
	local anklage, stand = tafel("Anklage", 0.79)
	stand.TextSize = 15
	local karten = {}
	function api.anklage(liste, spuren)
		leere(anklage)
		karten = {}
		anklage.Visible = liste ~= nil
		for nr, v in liste or {} do
			local k = karte(anklage, "TextButton", v, reihe(#liste, nr, 0.5, 118, true))
			k.Text = ""
			k.AutoButtonColor = false
			k:SetAttribute("Wer", v.id)
			k.Modal = true -- am Computer wird so die Maus frei
			local kante = rand(k, BERNSTEIN, 3)
			kante.Enabled = false
			for i = 1, spuren do
				rund(neu("Frame", "Punkt", k, {
					AnchorPoint = mitte,
					Position = UDim2.new(0.5, (i - (spuren + 1) / 2) * 16, 1, -12),
					Size = UDim2.fromOffset(10, 10),
					BackgroundColor3 = BERNSTEIN,
					BackgroundTransparency = i <= v.punkte and 0 or 0.8,
				}))
			end
			k.Activated:Connect(function()
				melde("Stimme", v.id)
			end)
			karten[v.id] = { k = k, rand = kante }
		end
	end
	function api.gewaehlt(id)
		for wer, k in karten do
			k.rand.Enabled = wer == id
			k.k.BackgroundTransparency = wer == id and 0 or 0.25
		end
	end
	-- sichtbar: Nur im Zelt wird gewählt
	function api.stimmen(sichtbar, worte)
		anklage.Visible = sichtbar
		stand.Text = worte
	end

	------------------------------------------------------------------ Ende: Wer war es, wie viele Chips, noch einmal
	local ende, endetitel = tafel("Ende", 0.13)
	local chips = neu("Frame", "Chips", ende, {
		AnchorPoint = mitte,
		Position = UDim2.new(0.5, 0, 0.5, 2),
		Size = UDim2.fromOffset(Zahlen.CHIPS_GUT * 34 - 8, 26),
		BackgroundTransparency = 1,
	})
	local chip = {}
	for i = 1, Zahlen.CHIPS_GUT do
		chip[i] = neu("Frame", "Chip", chips, {
			Position = UDim2.fromOffset((i - 1) * 34, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = BERNSTEIN,
		})
		rund(chip[i])
		rand(chip[i], BERNSTEIN, 2)
	end
	local zahl = text(ende, "Zahl", 14, Enum.Font.GothamMedium, CREME)
	zahl.AnchorPoint = mitte
	zahl.Position = UDim2.new(0.5, 0, 0.5, 28)
	zahl.Size = UDim2.new(0.5, 0, 0, 18)
	zahl.TextStrokeTransparency = 0.4
	local nochmal = breiterKnopf(schirm, "Nochmal", "Nochmal", 58)
	nochmal.Position = UDim2.new(0.5, 0, 1, -26) -- darüber liegt „Zur Lobby“ (Nacht/Heimweg.luau)
	nochmal.Modal = true
	-- d: titel, wer, chips, zahl (der Satz dazu), knopf
	function api.ende(d)
		leere(ende)
		ende.Visible = d ~= nil
		nochmal.Visible = d ~= nil
		if not d then
			return
		end
		endetitel.Text = d.titel
		nochmal.Text = d.knopf
		zahl.Text = d.zahl
		for i, c in chip do
			c.BackgroundTransparency = i <= d.chips and 0 or 1
		end
		karte(ende, "Frame", d.wer, { ort = UDim2.fromScale(0.5, 0.31), groesse = UDim2.fromOffset(104, 108) })
	end

	------------------------------------------------------------------ Filme: eigene Anzeige weg. Beim Tausch hat jeder einen Knopf am selben Platz
	local vorn = neu("ScreenGui", "KirmesVorn", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 950, -- über dem Film
	})
	local maske = breiterKnopf(vorn, "Maske", "Maske", 58)
	maske.Position = UDim2.new(0.5, 0, 0.82, -12)
	maske.Modal = true
	maske.Activated:Connect(function()
		maske.BackgroundColor3 = BERNSTEIN
		maske.TextColor3 = DUNKEL
	end)
	-- Unsichtbar: gibt am Computer die Maus frei, damit man den Film überspringen kann
	local ecke = neu("Frame", "Ecke", vorn, { Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1 })
	local maus = neu("TextButton", "Maus", ecke, {
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Modal = true,
		Visible = false,
	})
	-- Beim Tausch ist es für alle anderen ganz dunkel, auch neben der Kamerakerbe
	local nacht = neu("ScreenGui", "KirmesDunkel", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 890, -- hinter dem Film
		Enabled = false,
	})
	nacht.ScreenInsets = Enum.ScreenInsets.None
	neu("Frame", "Schwarz", nacht, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
	})
	function api.film(an, knopf, dunkel)
		nacht.Enabled = dunkel == true
		zusatz.still()
		schirm.Enabled = not an
		lasse(drehen)
		lasse(kessel)
		flaeche.Enabled = not an
		maus.Visible = an and not touch
		maske.Visible = knopf ~= nil
		maske.Text = knopf or ""
		maske.BackgroundColor3, maske.TextColor3 = DUNKEL, CREME
	end

	------------------------------------------------------------------ Aufgabe, Hinweis und Warnung wie in der Fabrik
	function api.zeige(d)
		fabrik.zeige({
			aufgabe = d.aufgabe or "",
			kopf = d.kopf,
			ausblenden = d.aufgabe == nil,
			hinweis = d.hinweis or "",
			solo = true,
			team = "",
			leben = 0,
			kraft = 100,
			versteckt = true, -- die Knöpfe der Fabrik (Rennen, Schleichen, Lampe) gibt es hier nicht
			lauscht = true,
		})
		-- Der Zettel macht Platz, sobald die Hände etwas zu tun haben
		zettel.Visible = schrift.Text ~= ""
			and not drehen.Visible
			and not kessel.Visible
			and not rufen.Visible
			and not hilfe.Visible
		-- Je näher Hasan von hinten kommt, desto dunkler der Rand
		zusatz.rand("Hasan", d.gefahr or 0)
		zusatz.schritt(d.dt or 0)
	end
	api.warne, api.still = zusatz.warne, zusatz.still
	api.schirm, api.vorn = schirm, vorn
	return api
end

return M
