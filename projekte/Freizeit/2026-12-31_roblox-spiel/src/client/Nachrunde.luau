-- Fenster nach der Runde: „Nochmal“ oder „Zur Lobby“. Erst nach dem Schlussbild, jeder wählt für sich.
-- Wer nichts antippt, spielt nochmal (server/Nachrunde.luau). Haben alle schon einmal gewonnen, steht darunter
-- noch die freiwillige Herausforderung.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local t = require(shared:WaitForChild("Sprache")).t
local Naechte = require(shared:WaitForChild("Naechte"))
local BERNSTEIN, CREME = Color3.fromRGB(240, 185, 90), Color3.fromRGB(243, 227, 200)
local DUNKEL, ROT = Color3.fromRGB(20, 12, 8), Color3.fromRGB(176, 54, 34)
local players = game:GetService("Players")
local M = {}

function M.freischaltText(nachtSchluessel)
	local aktuell = Naechte.finde(nachtSchluessel or Naechte.STANDARD) :: any
	local weiter, nr = Naechte.naechste(nachtSchluessel or Naechte.STANDARD)
	if not weiter then
		return nil, aktuell and aktuell.fundstueck or nil
	end
	local meldung = weiter.offen and `Nacht {nr} freigeschaltet`
		or `Nacht {nr} kommt bald. Dein Fortschritt ist gespeichert.`
	return meldung, aktuell and aktuell.fundstueck or nil
end

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

-- schicht: die eine Zeile über diese Runde (server/Schichtzettel.luau)
local function fenster(me, schicht, gewaehlt, sieg)
	local gui = neu("ScreenGui", "Nachrunde", me:WaitForChild("PlayerGui"), {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 40,
	})
	local flaeche = neu("Frame", "Flaeche", gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 5, 3),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Active = true,
	})
	local function zeile(name, text, y, groesse, farbe)
		local l = neu("TextLabel", name, flaeche, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, y),
			Size = UDim2.new(0.9, 0, 0, groesse + 8),
			BackgroundTransparency = 1,
			Text = t(text),
			Font = Enum.Font.GothamBold,
			TextSize = groesse,
			TextColor3 = farbe,
			TextScaled = true, -- auf schmalen Handys lieber kleiner als abgeschnitten
		})
		neu("UITextSizeConstraint", "Schrift", l, { MaxTextSize = groesse, MinTextSize = 9 })
	end
	local freiText, fund = nil, nil
	if sieg then
		freiText, fund = M.freischaltText(ReplicatedStorage:GetAttribute("Nacht"))
	end
	zeile("Titel", "Noch eine Nacht?", freiText and -134 or schicht and -98 or -72, 22, CREME)
	if freiText then
		zeile("Freigeschaltet", freiText, -100, 15, BERNSTEIN)
		if fund then
			zeile("Fundstueck", `Fundstück: {fund}`, -76, 13, CREME)
		end
	end
	if schicht then
		zeile("Schicht", schicht, freiText and -52 or -62, 16, BERNSTEIN)
	end
	zeile("Unter", "Ohne Wahl geht es gleich weiter", 72, 13, BERNSTEIN)
	for i, w in { { "Nochmal", "Nochmal" }, { "Lobby", "Zur Lobby" } } do
		local k = neu("TextButton", w[1], flaeche, {
			AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0.5),
			Position = UDim2.new(0.5, i == 1 and -9 or 9, 0.5, 0),
			Size = UDim2.fromOffset(190, 74),
			BackgroundColor3 = DUNKEL,
			Text = t(w[2]),
			Font = Enum.Font.GothamBold,
			TextSize = 20,
			TextColor3 = CREME,
			Modal = true, -- gibt am PC die Maus frei
		})
		neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 18) })
		neu("UIStroke", "Rand", k, {
			Color = BERNSTEIN,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		k.Activated:Once(function()
			gewaehlt(w[1])
		end)
	end
	-- Freiwillig und schwerer: Wer sie wählt, sieht, wie viele sie schon wollen
	local schwer = neu("TextButton", "Herausforderung", flaeche, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 74),
		Size = UDim2.fromOffset(398, 54),
		BackgroundColor3 = DUNKEL,
		Text = "",
		Modal = true,
	})
	neu("UICorner", "Ecke", schwer, { CornerRadius = UDim.new(0, 16) })
	neu("UIStroke", "Rand", schwer, {
		Color = ROT,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	for i, w in { { "Wort", 17, CREME }, { "Regel", 12, BERNSTEIN } } do
		local l = neu("TextLabel", w[1], schwer, {
			Position = UDim2.fromOffset(10, i == 1 and 7 or 30),
			Size = UDim2.new(1, -20, 0, i == 1 and 22 or 17),
			BackgroundTransparency = 1,
			Text = "",
			Font = i == 1 and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextSize = w[2],
			TextColor3 = w[3],
			TextScaled = true,
		})
		neu("UITextSizeConstraint", "Schrift", l, { MaxTextSize = w[2], MinTextSize = 8 })
	end
	local function stand()
		local da = ReplicatedStorage:GetAttribute("Herausforderung") == true
		local ja = ReplicatedStorage:GetAttribute("Stimmen") or 0
		schwer.Visible = da
		local viele = #players:GetPlayers() > 1
		schwer.Regel.Text = viele and t("Keine Raumtipps, am Tor weniger Zeit. Nur wenn alle wollen.")
			or t("Keine Raumtipps.")
		schwer.Wort.Text = t("Herausforderung") .. (ja > 0 and ` • {ja}/{#players:GetPlayers()}` or "")
		flaeche.Unter.Position = UDim2.new(0.5, 0, 0.5, da and 118 or 72)
	end
	stand()
	schwer.Activated:Once(function()
		gewaehlt("Herausforderung")
	end)
	local verbindungen = {
		ReplicatedStorage:GetAttributeChangedSignal("Herausforderung"):Connect(stand),
		ReplicatedStorage:GetAttributeChangedSignal("Stimmen"):Connect(stand),
	}
	return gui, function()
		for _, v in verbindungen do
			v:Disconnect()
		end
		gui:Destroy()
	end
end

function M.neu(map, me, film)
	local offen
	local nr = 0
	local function schliessen()
		if offen then
			offen()
			offen = nil
		end
	end
	map:GetAttributeChangedSignal("Phase"):Connect(function()
		nr += 1
		local jetzt = nr
		schliessen()
		local phase = map:GetAttribute("Phase")
		if phase ~= "Sieg" and phase ~= "Verloren" then
			return
		end
		task.wait(phase == "Sieg" and 0.5 or 3.5) -- erst Schlussbild oder Fang zeigen
		while nr == jetzt and film.laeuft() do
			task.wait(0.1)
		end
		local remote = ReplicatedStorage:WaitForChild("Rundenwahl", 5)
		-- Hat die nächste Runde (samt kurzem Film) schon begonnen, kommt kein Fenster mehr
		if nr ~= jetzt or not remote then
			return
		end
		_, offen = fenster(me, map:GetAttribute("Schichtzettel"), function(wahl)
			schliessen()
			remote:FireServer(wahl)
		end, phase == "Sieg")
	end)
	-- Der kurze Vorspann beginnt, während die alte Phase noch gilt
	me:GetAttributeChangedSignal("Film"):Connect(function()
		if me:GetAttribute("Film") ~= "aus" then
			nr += 1
			schliessen()
		end
	end)
end

return M
