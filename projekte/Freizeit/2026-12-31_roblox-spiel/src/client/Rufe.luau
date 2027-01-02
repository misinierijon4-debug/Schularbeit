-- Rufe an die Freunde: Auf die Namen oben rechts tippen (am PC T), dann einen Ruf wählen.
-- Vor der Tafel im Labor stehen dort statt der Worte die Bilder. Die Auswahl bleibt für alle vier offen,
-- und erst die ganze Reihe geht an die Freunde.
-- Wer gerufen hat, wird kurz mit einem Pfeil gezeigt, auch durch Wände und am Bildrand.
local binding = game:GetService("ContextActionService")
local tags = game:GetService("CollectionService")
local players = game:GetService("Players")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local Zeichen = require(script.Parent:WaitForChild("Zeichen"))
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local ROT = Color3.fromRGB(232, 84, 56)
local OFFEN, SICHTBAR = 6, 5 -- Sekunden für die Auswahl und für den Pfeil
local TASTEN =
	{ Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six }
local GEFAHR = { Stille = true, Kontrolle = true, Rohrbruch = true, Gehoert = true } -- Ereignisse des Regisseurs
local REIHE = 4 -- so viele Bilder hat der Code
local M = {}
-- Wohin auf dem Schirm? x nach rechts, y nach oben, tiefe nach vorn, alles von der Kamera aus.
-- Liefert die Stelle von 0 bis 1 und ob sie am Rand klebt
function M.stelle(x, y, tiefe, hoehe, seiten)
	local halb = math.tan(math.rad(hoehe) / 2)
	local vorn = math.max(math.abs(tiefe), 0.1)
	local sx, sy = x / (vorn * halb * seiten), y / (vorn * halb)
	local rand = 0.76
	local weit = math.max(math.abs(sx), math.abs(sy))
	if tiefe <= 0 then
		-- Hinter dir: immer an den linken oder rechten Rand
		sx, sy = x < 0 and -rand or rand, math.clamp(sy, -0.3, 0.3)
	elseif weit > rand then
		sx, sy = sx / weit * rand, sy / weit * rand
	else
		return 0.5 + sx / 2, 0.5 - sy / 2, false
	end
	return 0.5 + sx / 2, 0.5 - sy / 2, true
end
function M.neu(k)
	local api = {}
	local me, rufe = k.me, k.cfg.Duo.Rufe
	local neu = k.bau.neu
	local bis, bilder, erklaert = nil, false, false
	local getippt, felder = {}, {} -- die schon getippten Bilder und ihre Plätze

	-- Die Tippfläche liegt unsichtbar über den Namen, es kommt kein Knopf dazu
	local flaeche = neu("TextButton", "Rufen", k.gui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 4),
		Size = UDim2.fromOffset(200, 48),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 5,
	})
	local auswahl = neu("Frame", "Rufauswahl", k.gui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 78),
		Size = UDim2.fromOffset(330, 102),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
	})
	-- Halb getippte Reihen verfallen, es geht nichts davon hinaus
	local function schliesse()
		bis = nil
		auswahl.Visible = false
		table.clear(getippt)
	end
	local function rufe_(nr)
		schliesse()
		k.remote:FireServer("Ruf", nr)
		Geraeusch.spiele("Schalter", nil, 0.35, 2.1)
	end
	local function knopf(name, lage, groesse, druck, farbe)
		local b = neu("TextButton", name, auswahl, {
			Position = lage,
			Size = groesse,
			BackgroundColor3 = DUNKEL,
			BackgroundTransparency = 0.2,
			AutoButtonColor = false,
			Text = "",
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = CREME,
			TextWrapped = true,
			ZIndex = 6,
		})
		neu("UICorner", "Rund", b, { CornerRadius = UDim.new(0, 14) })
		neu("UIStroke", "Rand", b, {
			Color = farbe or BERNSTEIN,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		b.InputBegan:Connect(function(eingabe)
			if
				eingabe.UserInputType == Enum.UserInputType.Touch
				or eingabe.UserInputType == Enum.UserInputType.MouseButton1
			then
				druck()
			end
		end)
		return b
	end
	local worte, zeichen = {}, {}
	for i = 1, #rufe do
		worte[i] = knopf(
			"Ruf" .. i,
			UDim2.fromOffset((i - 1) % 2 * 168, math.floor((i - 1) / 2) * 52),
			UDim2.fromOffset(162, 46),
			function()
				rufe_(i)
			end,
			rufe[i].laut and ROT or nil
		)
	end
	local function zeigeReihe()
		for i, feld in felder do
			feld.knopf.Visible = bilder
			feld.bild.Visible = getippt[i] ~= nil
			if getippt[i] then
				Zeichen.wechsle(feld.bild, getippt[i])
			end
		end
		for i, b in zeichen do
			b.Visible = bilder
			b.BackgroundTransparency = table.find(getippt, i) and 0.75 or 0.2
		end
	end
	local function tippe(nr)
		-- Auf der Tafel kommt kein Bild doppelt vor. Das fängt auch zittrige Daumen ab
		if table.find(getippt, nr) then
			return
		end
		table.insert(getippt, nr)
		Geraeusch.spiele("Schalter", nil, 0.35, 2.1)
		if #getippt < REIHE then
			zeigeReihe()
			return
		end
		k.remote:FireServer("Reihe", { runde = k.map:GetAttribute("Runde"), bilder = table.clone(getippt) })
		schliesse()
	end
	for i = 1, #k.cfg.Duo.Zeichen do
		zeichen[i] = knopf("Bild" .. i, UDim2.fromOffset((i - 1) * 55, 0), UDim2.fromOffset(50, 50), function()
			tippe(i)
		end)
		Zeichen.bild(k.bau, zeichen[i], i, 0.74).ZIndex = 7
	end
	-- Darunter die Reihe selbst. Antippen nimmt das letzte Bild wieder weg
	for i = 1, REIHE do
		local b = knopf("Platz" .. i, UDim2.fromOffset(55 + (i - 1) * 55, 57), UDim2.fromOffset(50, 44), function()
			table.remove(getippt)
			zeigeReihe()
		end, CREME)
		local bild = Zeichen.bild(k.bau, b, 1, 0.74)
		bild.ZIndex = 7
		felder[i] = { knopf = b, bild = bild }
	end
	-- Sieht man gerade die Bilder auf der Tafel? Das entscheidet der Server (server/Tresor.luau)
	local function anDerTafel()
		local tafel = tags:GetTagged("Zeichentafel")[1]
		local tresor = tags:GetTagged("Tresor")[1]
		return tafel ~= nil and tafel:FindFirstChild("Kreide") ~= nil and not (tresor and tresor:GetAttribute("Offen"))
	end
	-- Dann braucht man freie Sicht und Daumen
	local function gefahr()
		if
			me:GetAttribute("Statue")
			or me:GetAttribute("Versteckt")
			or me:GetAttribute("Griff")
			or me:GetAttribute("GeistOrt")
			or k.map:GetAttribute("Welle")
			or k.map:GetAttribute("Warnung")
		then
			return true
		end
		local alan = workspace:FindFirstChild(k.cfg.Monster)
		local da, ich = alan and alan.PrimaryPart, me.Character and me.Character.PrimaryPart
		if not da or not ich then
			return false
		end
		local art = alan:GetAttribute("Zustand")
		local weite = (art == "Jagd" or art == "Starren") and k.cfg.Warnung.Herzweite or k.cfg.Warnung.Ringweite
		return math.abs(da.Position.Y - ich.Position.Y) < k.cfg.Warnung.Stockwerk
			and (da.Position - ich.Position).Magnitude < weite
	end
	k.map:GetAttributeChangedSignal("Runde"):Connect(schliesse)
	k.ereignis.OnClientEvent:Connect(function(name)
		if bis and bilder and GEFAHR[name] then
			schliesse()
		end
	end)
	local function mehrere()
		return #players:GetPlayers() > 1
	end
	local function oeffne()
		if bis then
			schliesse()
			return
		elseif not mehrere() then
			return
		end
		table.clear(getippt)
		bilder = anDerTafel() and not gefahr()
		for i, b in worte do
			b.Visible = not bilder
			b.Text = (k.touch and "" or i .. "  ") .. k.t(rufe[i].text)
		end
		zeigeReihe()
		auswahl.Visible = true
		bis = bilder and math.huge or os.clock() + OFFEN
	end
	flaeche.InputBegan:Connect(function(eingabe)
		if
			eingabe.UserInputType == Enum.UserInputType.Touch
			or eingabe.UserInputType == Enum.UserInputType.MouseButton1
		then
			oeffne()
		end
	end)
	binding:BindAction("Rufen", function(_, zustand)
		if zustand == Enum.UserInputState.Begin then
			oeffne()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.T)
	binding:BindAction("Rufwahl", function(_, zustand, eingabe)
		local i = eingabe and table.find(TASTEN, eingabe.KeyCode)
		if bis and i and zustand == Enum.UserInputState.Begin and (bilder and zeichen or worte)[i] then
			if bilder then
				tippe(i)
			else
				rufe_(i)
			end
		end
		return Enum.ContextActionResult.Pass
	end, false, table.unpack(TASTEN))

	-- Ein Pfeil je Freund
	local pfeile = {}
	local function pfeil(von)
		if pfeile[von] then
			return pfeile[von]
		end
		local rahmen = neu("Frame", "Rufpfeil", k.flaeche, {
			AnchorPoint = Vector2.one / 2,
			Size = UDim2.fromOffset(220, 64),
			BackgroundTransparency = 1,
			ZIndex = 4,
		})
		local function zeile(name, y, groesse, farbe)
			local l = k.bau.text(rahmen, name, groesse, Enum.Font.GothamBold, farbe)
			l.Position = UDim2.fromOffset(0, y)
			l.Size = UDim2.new(1, 0, 0, groesse + 4)
			l.TextStrokeTransparency = 0.4
			l.ZIndex = 4
			return l
		end
		local e = {
			rahmen = rahmen,
			name = zeile("Name", 0, 12, CREME),
			wort = zeile("Wort", 16, 18, BERNSTEIN),
			spitze = zeile("Spitze", 42, 18, BERNSTEIN),
			bilder = {},
		}
		-- Die ganze Bildreihe nebeneinander
		for i = 1, REIHE do
			local platz = neu("Frame", "Bild" .. i, rahmen, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, (i - 2.5) * 40, 0, 42),
				Size = UDim2.fromOffset(36, 36),
				BackgroundColor3 = DUNKEL,
				BackgroundTransparency = 0.3,
				Visible = false,
				ZIndex = 4,
			})
			neu("UICorner", "Rund", platz, { CornerRadius = UDim.new(0, 12) })
			local bild = Zeichen.bild(k.bau, platz, 1, 0.8)
			bild.ZIndex = 5
			e.bilder[i] = { platz = platz, bild = bild }
		end
		pfeile[von] = e
		return e
	end
	k.duo.OnClientEvent:Connect(function(name, d)
		if name == "ReiheDa" then
			k.anzeige.warne(
				k.t(d and "Bilder sind unterwegs!" or "Nicht angekommen. Tipp die Bilder noch einmal."),
				2.5
			)
			return
		elseif name ~= "Ruf" and name ~= "Reihe" then
			return
		end
		local e = pfeil(d.von)
		local ruf = d.nr and rufe[d.nr]
		e.bis = os.clock() + SICHTBAR
		e.ort = d.ort
		e.name.Text = d.von.Name
		e.wort.Text = ruf and k.t(ruf.text) or ""
		e.wort.TextColor3 = ruf and ruf.laut and ROT or BERNSTEIN
		e.name.Visible = ruf ~= nil
		for i, b in e.bilder do
			b.platz.Visible = d.bilder ~= nil
			if d.bilder then
				Zeichen.wechsle(b.bild, d.bilder[i])
			end
		end
		e.rahmen.Visible = true
		Geraeusch.spiele("Schalter", nil, 0.5, ruf and 1.5 or 2.4)
	end)
	function api.schritt(_, kamera)
		local jetzt = os.clock()
		local da = mehrere()
		flaeche.Visible = da and k.map:GetAttribute("Solo") ~= true
		if bis and (jetzt > bis or not da or bilder and (not anDerTafel() or gefahr())) then
			schliesse()
		end
		if da and not erklaert and me:GetAttribute("Lampe") then
			erklaert = true
			k.anzeige.warne(
				k.t(k.touch and "Tipp oben rechts auf die Namen, um zu rufen." or "T: deinen Freunden etwas zurufen."),
				5
			)
		end
		for von, e in pfeile do
			if jetzt > (e.bis or 0) or not von.Parent then
				e.rahmen.Visible = false
				if not von.Parent then
					e.rahmen:Destroy()
					pfeile[von] = nil
				end
				continue
			end
			local wurzel = von.Character and von.Character.PrimaryPart
			local ort = (wurzel and wurzel.Position or e.ort) + Vector3.new(0, 3.4, 0)
			local lage = kamera.CFrame:PointToObjectSpace(ort)
			local schirm = kamera.ViewportSize
			local seiten = schirm and schirm.Y > 0 and schirm.X / schirm.Y or 1.8
			local x, y, rand = M.stelle(lage.X, lage.Y, -lage.Z, kamera.FieldOfView, seiten)
			e.rahmen.Position = UDim2.fromScale(x, y)
			-- Am Rand zeigt der Pfeil nach außen, sonst nach unten auf den Freund
			local hoch = lage.Y > 9 and " ↑" or lage.Y < -9 and " ↓" or ""
			local spitze = not rand and "▼" or x < 0.3 and "◀" or x > 0.7 and "▶" or y < 0.5 and "▲" or "▼"
			e.spitze.Text = `{spitze} {math.ceil(lage.Magnitude / 3)} m{hoch}`
		end
	end
	return api
end
return M
