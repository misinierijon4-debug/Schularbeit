-- Tafel im Labor und Tresor im Büro. Die Bilder kommen vom Server und nur, solange man vor der Tafel steht.
-- Am Tresor: ein Feld mit vier Rädern. Antippen dreht weiter, darunter der Hebel.
-- Schickt ein Freund die vier Bilder, stehen sie klein über den Rädern. Allein steht dort die selbst gesehene Reihe.
local tags = game:GetService("CollectionService")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local Zeichen = require(script.Parent:WaitForChild("Zeichen"))
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local ROT = Color3.fromRGB(232, 84, 56)
local M = {}
function M.neu(k)
	local api = {}
	local me, zahlen = k.me, k.cfg.Duo
	local neu, text = k.bau.neu, k.bau.text
	local raeder = { 1, 1, 1, 1 }
	local reihe, bis -- die Bilder über den Rädern und wie lange sie noch dort stehen
	local gesehen -- was man selbst zuletzt auf der Tafel gesehen hat
	local tresor

	local feld = neu("Frame", "Tresorfeld", k.gui, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(312, 204),
		BackgroundColor3 = Color3.fromRGB(34, 32, 30),
		BackgroundTransparency = 0.08,
		Active = true,
		Visible = false,
		ZIndex = 2,
	})
	neu("UICorner", "Rund", feld, { CornerRadius = UDim.new(0, 16) })
	local rand = neu("UIStroke", "Rand", feld, { Color = BERNSTEIN, Thickness = 1.5 })
	local tipp = text(feld, "Tipp", 12, Enum.Font.GothamMedium, CREME)
	tipp.Position = UDim2.fromOffset(14, 8)
	tipp.Size = UDim2.new(1, -62, 0, 26)
	tipp.TextXAlignment = Enum.TextXAlignment.Left
	tipp.TextWrapped = true
	tipp.ZIndex = 3
	local function taste(name, lage, groesse, farbe, druck)
		local b = neu("TextButton", name, feld, {
			Position = lage,
			Size = groesse,
			BackgroundColor3 = farbe,
			AutoButtonColor = false,
			Text = "",
			Font = Enum.Font.GothamBold,
			TextSize = 17,
			TextColor3 = farbe == BERNSTEIN and DUNKEL or CREME,
			ZIndex = 3,
		})
		neu("UICorner", "Rund", b, { CornerRadius = UDim.new(0, 12) })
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
	local function schliesse()
		feld.Visible = false
	end
	local zu = taste("Zu", UDim2.new(1, -44, 0, 6), UDim2.fromOffset(38, 34), DUNKEL, schliesse)
	zu.Text = "✕"
	zu.Modal = not k.touch -- gibt am PC die Maus frei, solange das Feld offen ist
	local zettel, bilder = {}, {}
	for i = 1, #raeder do
		local x = 14 + (i - 1) * 72
		zettel[i] = neu("Frame", "Zuruf" .. i, feld, {
			Position = UDim2.fromOffset(x + 19, 40),
			Size = UDim2.fromOffset(30, 30),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 3,
		})
		zettel[i]:SetAttribute("Platz", i)
		local b = taste("Rad" .. i, UDim2.fromOffset(x, 74), UDim2.fromOffset(68, 68), DUNKEL, function()
			raeder[i] = raeder[i] % #zahlen.Zeichen + 1
			Zeichen.wechsle(bilder[i], raeder[i])
			Geraeusch.spiele("Schalter", nil, 0.4, 1.7)
		end)
		bilder[i] = Zeichen.bild(k.bau, b, 1, 0.76)
		bilder[i].ZIndex = 4
	end
	local zurufe = {}
	for i = 1, #raeder do
		zurufe[i] = Zeichen.bild(k.bau, zettel[i], 1, 1)
		zurufe[i].ZIndex = 3
	end
	local hebel = taste("Hebel", UDim2.fromOffset(14, 152), UDim2.new(1, -28, 0, 42), BERNSTEIN, function()
		k.remote:FireServer("Tresor", table.clone(raeder))
	end)
	-- Immer die ganze Reihe auf einmal, nie einzelne Bilder: So vermischt sich nichts
	local function merke(neue)
		reihe, bis = neue, neue and os.clock() + zahlen.Reihe.Merken
		for i, platz in zettel do
			platz.Visible = neue ~= nil
			if neue then
				Zeichen.wechsle(zurufe[i], neue[i])
			end
		end
	end

	-- Kreide auf der Tafel, nur auf diesem Bildschirm
	local kreide
	-- Ist der Tresor schon auf, steht dort statt der Bilder ein offenes Schloss
	local function schloss()
		kreide:ClearAllChildren()
		local l = text(kreide, "Schloss", 100, Enum.Font.GothamBold, CREME)
		l.Size = UDim2.fromScale(1, 1)
		l.TextScaled = true
		l.Text = "🔓"
	end
	local function tafel(code)
		if kreide then
			kreide:Destroy()
			kreide = nil
		end
		local brett = tags:GetTagged("Zeichentafel")[1]
		if not code or not brett then
			return
		end
		kreide = neu("SurfaceGui", "Kreide", brett, {
			Face = Enum.NormalId.Front,
			CanvasSize = Vector2.new(1080, 480),
			LightInfluence = 0.7,
		})
		if tresor and tresor:GetAttribute("Offen") then
			schloss()
			return
		end
		for i, nr in code do
			local platz = neu("Frame", "Bild" .. i, kreide, {
				Position = UDim2.fromOffset(40 + (i - 1) * 255, 120),
				Size = UDim2.fromOffset(235, 235),
				BackgroundTransparency = 1,
			})
			neu("UIStroke", "Rand", platz, { Color = CREME, Transparency = 0.5, Thickness = 5 })
			Zeichen.bild(k.bau, platz, nr, 0.8)
		end
	end
	k.duo.OnClientEvent:Connect(function(name, d)
		if name == "Tafel" then
			tafel(d)
			gesehen = d or gesehen
		elseif name == "Tresor" then
			tipp.Text = k.t("Die Bilder stehen auf der Tafel im Labor.")
			hebel.Text = k.t("Hebel ziehen")
			feld.Visible = true
		elseif name == "Reihe" then
			merke(d.bilder)
		end
	end)
	-- Neue Runde, neuer Code: Alte Bilder wären jetzt falsch
	k.map:GetAttributeChangedSignal("Runde"):Connect(function()
		gesehen = nil
		merke(nil)
		schliesse()
	end)
	k.benutzen.Tresor = function(ding, _, phase)
		return phase == "Rezept" and not ding:GetAttribute("Offen") and not feld.Visible, "Code eingeben"
	end

	local function gesperrt()
		return (tresor:GetAttribute("GesperrtBis") or 0) > workspace:GetServerTimeNow()
	end
	local function suche()
		tresor = tags:GetTagged("Tresor")[1]
		if not tresor then
			return
		end
		tresor:GetAttributeChangedSignal("GesperrtBis"):Connect(function()
			if tresor:GetAttribute("GesperrtBis") then
				Geraeusch.spiele("Hall", tresor.Position, 0.5, 1.8, 90, 2)
				Geraeusch.spiele("Schalter", tresor.Position, 1, 3, 90, 2)
				if feld.Visible then
					k.anzeige.warne(k.t("Falsch! Das hat Alan gehört!"), 3, true)
				end
			end
		end)
		tresor:GetAttributeChangedSignal("Offen"):Connect(function()
			if tresor:GetAttribute("Offen") then
				Geraeusch.spiele("Aufprall", tresor.Position, 1, 0.5, 90)
				Geraeusch.spiele("Schalter", tresor.Position, 0.9, 0.7, 90)
				if kreide then
					schloss()
				end
			end
		end)
	end
	function api.schritt()
		if not tresor then
			suche()
			return
		end
		if reihe and os.clock() > bis then
			merke(nil)
		end
		if not feld.Visible then
			return
		end
		local wurzel = me.Character and me.Character.PrimaryPart
		if
			not wurzel
			or tresor:GetAttribute("Offen")
			or me:GetAttribute("Statue")
			or k.map:GetAttribute("Phase") ~= "Rezept"
			or (wurzel.Position - tresor.Position).Magnitude > 10
		then
			schliesse()
			return
		end
		-- Allein: Die Zeit läuft erst, wenn man am Tresor steht
		if gesehen and not reihe and k.map:GetAttribute("Solo") then
			merke(gesehen)
			gesehen = nil
		end
		local rot = gesperrt()
		rand.Color = rot and ROT or BERNSTEIN
		hebel.BackgroundTransparency = rot and 0.6 or 0
	end
	return api
end
return M
