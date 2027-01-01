-- Alles, was auf dem Bildschirm steht: Aufgabe, Leben, Kraft, Hinweise und Knöpfe.
-- Zeigt nur, was man gerade braucht. Aussehen und Maße stehen hier, die Spielregeln nicht.
local binding = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local t = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Sprache")).t

local SYMBOLE = "rbxassetid://72876607774501" -- symbole/symbole.png, 3 x 2 Felder mit je 256 Pixeln
local SYMBOLE2 = "rbxassetid://84756142948440" -- symbole/symbole2.png, 2 x 1 Felder. Leer: Auf den Knöpfen steht ein Wort
local FELD = {
	Lampe = Vector2.new(0, 0),
	Rennen = Vector2.new(256, 0),
	Schleichen = Vector2.new(512, 0),
	Raus = Vector2.new(0, 256),
	Tropfen = Vector2.new(256, 256),
	Hand = Vector2.new(512, 256),
}
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local ROT = Color3.fromRGB(214, 62, 38)
local KAKAO = Color3.fromRGB(181, 83, 42)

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

local function rund(o)
	neu("UICorner", "Rund", o, { CornerRadius = UDim.new(1, 0) })
end

local function symbol(eltern, name, groesse, farbe)
	return neu("ImageLabel", "Symbol", eltern, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = groesse,
		BackgroundTransparency = 1,
		Image = SYMBOLE,
		ImageRectOffset = FELD[name],
		ImageRectSize = Vector2.one * 256,
		ImageColor3 = farbe,
	})
end

local function text(eltern, name, groesse, schrift, farbe)
	return neu("TextLabel", name, eltern, {
		BackgroundTransparency = 1,
		Text = "",
		TextSize = groesse,
		Font = schrift,
		TextColor3 = farbe,
	})
end

local function sanft(o, zeit, ziel)
	TweenService:Create(o, TweenInfo.new(zeit), ziel):Play()
end

-- Auch für Zusatzanzeige.luau
M.bau = { symbole = SYMBOLE2, neu = neu, rund = rund, text = text, sanft = sanft }

function M.neu(gui, touch, druecke, maxLeben)
	local M_ = {}

	-- Aufgabe oben in der Mitte: weicher Schatten statt Balken
	local aufgabe = neu("CanvasGroup", "Aufgabe", gui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0.46, 0, 0, 48),
		BackgroundColor3 = Color3.fromRGB(12, 7, 5),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
	})
	neu("UISizeConstraint", "Grenze", aufgabe, { MinSize = Vector2.new(300, 48), MaxSize = Vector2.new(560, 48) })
	neu("UIGradient", "Verlauf", aufgabe, {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.13, 0),
			NumberSequenceKeypoint.new(0.87, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	local kopf = text(aufgabe, "Kopf", 10, Enum.Font.GothamBold, BERNSTEIN)
	kopf.Position = UDim2.fromOffset(0, 6)
	kopf.Size = UDim2.new(1, 0, 0, 10)
	local ziel = text(aufgabe, "Ziel", 16, Enum.Font.GothamBold, CREME)
	ziel.AnchorPoint = Vector2.new(0.5, 0)
	ziel.Position = UDim2.new(0.5, 0, 0, 19)
	ziel.Size = UDim2.new(0.72, 0, 0, 22)
	ziel.TextScaled = true
	neu("UITextSizeConstraint", "Schrift", ziel, { MaxTextSize = 16, MinTextSize = 9 })

	-- Leben oben rechts, eins ist ein Tropfen Schokolade
	local leben = neu("Frame", "Leben", gui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(120, 24),
		BackgroundTransparency = 1,
	})
	neu("UIListLayout", "Reihe", leben, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local tropfen = {}
	for i = 1, maxLeben do
		tropfen[i] = symbol(leben, "Tropfen", UDim2.fromOffset(24, 24), KAKAO)
		tropfen[i].LayoutOrder = i
	end
	-- Mit Freunden stehen dort die Mitspieler
	local team = text(gui, "Team", 13, Enum.Font.GothamMedium, CREME)
	team.AnchorPoint = Vector2.new(1, 0)
	team.Position = UDim2.new(1, -14, 0, 10)
	team.Size = UDim2.fromOffset(190, 70)
	team.TextXAlignment = Enum.TextXAlignment.Right
	team.TextYAlignment = Enum.TextYAlignment.Top
	team.TextStrokeTransparency = 0.6
	team.RichText = true

	-- Kraft: nur sichtbar, solange sie nicht voll ist
	local kraft = neu("CanvasGroup", "Kraft", gui, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(180, 5),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.35,
		GroupTransparency = 1,
	})
	rund(kraft)
	local fuellung = neu("Frame", "Fuellung", kraft, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BERNSTEIN,
		BorderSizePixel = 0,
	})
	rund(fuellung)

	local hinweis = text(gui, "Hinweis", 14, Enum.Font.GothamMedium, CREME)
	hinweis.AnchorPoint = Vector2.new(0.5, 1)
	hinweis.Position = UDim2.new(0.5, 0, 1, -32)
	hinweis.Size = UDim2.new(0.56, 0, 0, 40)
	hinweis.TextWrapped = true
	hinweis.TextScaled = true
	neu("UITextSizeConstraint", "Lesbarkeit", hinweis, { MaxTextSize = 14 })
	hinweis.TextStrokeTransparency = 0.5

	-- Runde Knöpfe für den rechten Daumen
	local knoepfe = {}
	local function knopf(name, groesse, rechts, unten)
		local k = neu("TextButton", name, gui, {
			AnchorPoint = Vector2.one,
			Position = UDim2.new(1, -rechts, 1, -unten),
			Size = UDim2.fromOffset(groesse, groesse),
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.45,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
		})
		rund(k)
		local rand = neu("UIStroke", "Rand", k, {
			Color = CREME,
			Transparency = 0.55,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		local bild = symbol(k, name, UDim2.fromScale(0.54, 0.54), CREME)
		local masse = neu("UIScale", "Druck", k, {})
		k.InputBegan:Connect(function(eingabe)
			if
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			then
				masse.Scale = 0.9
				sanft(masse, 0.2, { Scale = 1 })
				druecke(name == "Raus" and "Lampe" or name)
			end
		end)
		knoepfe[name] = { k = k, rand = rand, bild = bild }
	end
	knopf("Rennen", 78, 18, 18)
	knopf("Raus", 78, 18, 18)
	knopf("Schleichen", 58, 110, 22)
	knopf("Lampe", 58, 28, 110)
	local function schalte(name, sichtbar, an)
		local e = knoepfe[name]
		e.k.Visible = touch and sichtbar or false
		if e.an ~= an then
			e.an = an
			e.k.BackgroundColor3 = an and BERNSTEIN or DUNKEL
			e.k.BackgroundTransparency = an and 0.1 or 0.45
			e.rand.Transparency = an and 1 or 0.55
			e.bild.ImageColor3 = an and DUNKEL or CREME
		end
	end

	-- Benutzen: ein großer Knopf unten in der Mitte statt der grauen Roblox-Tafel
	local benutzen = neu("TextButton", "Benutzen", gui, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -58),
		Size = UDim2.fromOffset(0, 50),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.2,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
	})
	rund(benutzen)
	neu("UIStroke", "Rand", benutzen, {
		Color = BERNSTEIN,
		Thickness = 1.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	neu("UIPadding", "Abstand", benutzen, { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 22) })
	neu("UIListLayout", "Reihe", benutzen, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local kreis = neu("Frame", "Kreis", benutzen, {
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = BERNSTEIN,
		LayoutOrder = 1,
	})
	rund(kreis)
	if touch then
		symbol(kreis, "Hand", UDim2.fromScale(0.62, 0.62), DUNKEL)
	else
		local taste = text(kreis, "Taste", 17, Enum.Font.GothamBold, DUNKEL)
		taste.Text = "E"
		taste.Size = UDim2.fromScale(1, 1)
	end
	local worte = neu("Frame", "Worte", benutzen, {
		Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	})
	local function zeile(name, groesse, schrift, y)
		local l = text(worte, name, groesse, schrift, CREME)
		l.Position = UDim2.fromOffset(0, y)
		l.Size = UDim2.fromOffset(0, 18)
		l.AutomaticSize = Enum.AutomaticSize.X
		l.TextXAlignment = Enum.TextXAlignment.Left
		return l
	end
	local tat, ding = zeile("Tat", 15, Enum.Font.GothamBold, 1), zeile("Ding", 11, Enum.Font.GothamMedium, 18)
	ding.TextTransparency = 0.3

	local aktiv, druck, fang, gesendet
	local function loslassen()
		local bisher = druck
		druck = nil -- InputHoldEnd kann synchron ein weiteres Prompt-Ereignis auslösen.
		if bisher then
			bisher.prompt:InputHoldEnd()
		end
	end
	-- Dieselbe Fläche gehört während des Fangs der Statue, auch am Tresor.
	local function klopfen()
		if fang and fang ~= gesendet then
			gesendet = fang
			benutzen.Visible = false
			druecke("Klopfen", fang)
		end
	end
	benutzen.InputBegan:Connect(function(eingabe)
		if fang then
			if
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			then
				klopfen()
			end
			return
		end
		if
			aktiv
			and not druck
			and (
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			local dieser = { prompt = aktiv }
			local dauer = aktiv.HoldDuration
			druck = dieser
			aktiv:InputHoldBegin()
			-- Antippen genügt. Nur genau diesen Druck beenden, auch beim Wiederöffnen desselben Prompts.
			task.delay(dauer + 0.05, function()
				if druck == dieser then
					loslassen()
				end
			end)
		end
	end)
	M_.verbindungen = {
		ProximityPromptService.PromptShown:Connect(function(prompt)
			if fang or prompt.Style ~= Enum.ProximityPromptStyle.Custom then
				return
			end
			loslassen()
			aktiv = prompt
			tat.Text = t(prompt.ActionText)
			ding.Text = t(prompt.ObjectText)
			benutzen.Visible = true
		end),
		ProximityPromptService.PromptHidden:Connect(function(prompt)
			if prompt == aktiv then
				loslassen()
				aktiv = nil
				benutzen.Visible = false
			end
		end),
	}

	local letzteAufgabe, sichtbarBis, kraftSichtbar = nil, 0, false
	-- d: aufgabe, alarm, solo, leben, team, kraft, hinweis, versteckt, gefangen, tempo, hatLampe, lampeAn, lauscht
	function M_.zeige(d)
		local jetzt = os.clock()
		local id = d.klopfen or nil
		if fang ~= id then
			loslassen()
			aktiv, fang = nil, id
			benutzen.Parent = fang and d.fangGui or gui
			benutzen.Visible = fang ~= nil and fang ~= gesendet
			if fang then
				tat.Text = t("Klopfen")
				ding.Text = t("Klopf von innen!")
				binding:BindAction("Klopfen", function(_, state)
					if state == Enum.UserInputState.Begin then
						klopfen()
					end
					return Enum.ContextActionResult.Sink
				end, false, Enum.KeyCode.E)
			else
				binding:UnbindAction("Klopfen")
			end
		end
		aufgabe.Visible = not d.ausblenden
		if d.aufgabe ~= letzteAufgabe then
			-- Nur bei einer wirklich neuen Aufgabe aufleuchten, nicht bei jeder Sekunde im Countdown
			local alt, neuer = string.gsub(letzteAufgabe or "", "%d", ""), string.gsub(d.aufgabe, "%d", "")
			if alt ~= neuer then
				aufgabe.GroupTransparency = 0
				ziel.TextColor3 = BERNSTEIN
				sanft(ziel, 1.5, { TextColor3 = CREME })
				sichtbarBis = jetzt + 8
			end
			letzteAufgabe = d.aufgabe
			ziel.Text = d.aufgabe
		end
		if sichtbarBis and jetzt > sichtbarBis then
			sichtbarBis = nil
			sanft(aufgabe, 1.2, { GroupTransparency = 0.4 })
		end
		kopf.Text = d.kopf or (d.alarm and t("ALARM") or t("AUFGABE"))
		kopf.TextColor3 = d.alarm and ROT or BERNSTEIN
		aufgabe.BackgroundColor3 = d.alarm and Color3.fromRGB(70, 12, 6) or Color3.fromRGB(12, 7, 5)

		-- Mit Freunden stehen die eigenen Leben unter den Namen
		leben.Position = UDim2.new(1, -14, 0, d.solo and 14 or 16 + 16 * #string.split(d.team, "\n"))
		for i, bild in tropfen do
			bild.Visible = i <= (d.maxLeben or maxLeben)
			bild.ImageColor3 = i <= d.leben and KAKAO or Color3.fromRGB(120, 100, 90)
			bild.ImageTransparency = i <= d.leben and 0 or 0.65
		end
		team.Visible = not d.solo
		team.Text = d.team

		fuellung.Size = UDim2.fromScale(math.clamp(d.kraft / 100, 0, 1), 1)
		fuellung.BackgroundColor3 = d.kraft < 30 and ROT or BERNSTEIN
		local zeigen = d.kraft < 99 and not d.versteckt and not d.gefangen
		if zeigen ~= kraftSichtbar then
			kraftSichtbar = zeigen
			sanft(kraft, 0.3, { GroupTransparency = zeigen and 0 or 1 })
		end
		hinweis.Text = d.hinweis

		local frei = not d.versteckt and not d.gefangen
		schalte("Rennen", frei, d.tempo == "Rennen")
		schalte("Schleichen", frei, d.tempo == "Schleichen")
		schalte("Lampe", frei and d.hatLampe, d.lampeAn)
		schalte("Raus", d.versteckt and not d.gefangen and not d.lauscht, false)
	end
	return M_
end

return M
