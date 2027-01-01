-- Ruhiges schwarzes Bild beim Wechsel zwischen Lobby und Spiel, gesteuert vom Spieler-Attribut „Reise“ (server/Reise.luau).
-- Es verschwindet immer wieder von selbst, auch wenn der Server schweigt.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local Sprache = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprache"))
local t = Sprache.t

local CREME, BERNSTEIN = Color3.fromRGB(243, 227, 200), Color3.fromRGB(240, 185, 90)
-- Längste Zeit je Zustand in Sekunden, danach wird das Bild wieder frei
local GRENZE = { los = 55, lobby = 55, nochmal = 50, wartet = 40 }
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

local function zeile(eltern, name, y, groesse, farbe, schrift)
	return neu("TextLabel", name, eltern, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, y),
		Size = UDim2.new(0.86, 0, 0, groesse * 2.4),
		BackgroundTransparency = 1,
		Text = "",
		TextWrapped = true,
		TextSize = groesse,
		Font = schrift,
		TextColor3 = farbe,
	})
end

function M.start(me)
	local spielerGui = me:WaitForChild("PlayerGui")
	-- Das Bild von der Abreise bleibt stehen, bis hier alles bereit ist
	local ok, mitgebracht = pcall(function()
		return TeleportService:GetArrivingTeleportGui()
	end)
	if not ok or not mitgebracht or not mitgebracht:IsA("ScreenGui") then
		mitgebracht = nil
	end
	local function entferneMitgebracht()
		if mitgebracht then
			local alt = mitgebracht
			mitgebracht = nil
			alt:Destroy()
		end
	end
	if mitgebracht then
		-- Nicht mit der neuen GUI verwechseln. Falls ein lokales Wartebild schon bereit
		-- ist, übernimmt es auch vor dem separat replizierten Angekommen-Attribut.
		mitgebracht.Name = "Ankunftsbild"
		mitgebracht.Parent = spielerGui
		task.spawn(function()
			local seit = os.clock()
			while mitgebracht and not me:GetAttribute("Angekommen") and os.clock() - seit < 8 do
				task.wait(0.1)
			end
			task.wait(0.4)
			entferneMitgebracht()
		end)
	end

	local gui = neu("ScreenGui", "Reisebild", spielerGui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 90,
		Enabled = false,
	})
	local schwarz = neu("Frame", "Schwarz", gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true, -- Fingertipps gehen nicht hindurch
	})
	local titel = zeile(schwarz, "Titel", -10, 22, CREME, Enum.Font.GothamBold)
	local unter = zeile(schwarz, "Unter", 30, 14, BERNSTEIN, Enum.Font.GothamMedium)
	-- Kurze Meldung nach einem gescheiterten Wechsel, ohne das Bild zu verdecken
	local meldung = neu("TextLabel", "Meldung", gui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 64),
		Size = UDim2.new(0.6, 0, 0, 44),
		BackgroundColor3 = Color3.fromRGB(20, 12, 8),
		BackgroundTransparency = 0.25,
		TextColor3 = CREME,
		TextSize = 15,
		TextWrapped = true,
		Font = Enum.Font.GothamMedium,
		Text = "",
		Visible = false,
	})
	neu("UICorner", "Ecke", meldung, { CornerRadius = UDim.new(0, 12) })

	local nr, zu = 0, false
	local function sanft(sekunden, wert)
		TweenService:Create(schwarz, TweenInfo.new(sekunden), { BackgroundTransparency = wert }):Play()
		for _, l in { titel, unter } do
			TweenService:Create(l, TweenInfo.new(sekunden), { TextTransparency = wert }):Play()
		end
	end
	local function gruppe()
		local da, soll = ReplicatedStorage:GetAttribute("GruppeDa"), ReplicatedStorage:GetAttribute("GruppeSoll")
		if type(da) ~= "number" or da < 0 or da % 1 ~= 0 then
			da = 1
		end
		if type(soll) ~= "number" or soll < 1 or soll % 1 ~= 0 then
			soll = 1
		end
		unter.Text = soll > 1 and da < soll and t(`Warte auf deine Freunde {da}/{soll}`) or ""
	end
	local function beschrifte(zustand)
		local sprache = me:GetAttribute("Sprache")
		if sprache == "de" or sprache == "fr" then
			Sprache.aktuell = sprache
		end
		meldung.Visible = zustand == "fehler"
		meldung.Text = t("Das hat nicht geklappt. Versuch es gleich noch einmal.")
		if not GRENZE[zustand] then
			return
		end
		unter.Text = ""
		if zustand == "los" then
			titel.Text = t("Der Aufzug fährt los …")
		elseif zustand == "lobby" then
			titel.Text = t("Zurück zur Lobby …")
		elseif zustand == "nochmal" then
			titel.Text = t("Einen Moment noch …")
			unter.Text = t("Der Wechsel klappt noch nicht. Neuer Versuch.")
		else
			titel.Text = t("Gleich geht es los …")
			gruppe()
		end
	end
	local function zeige()
		nr += 1
		local jetzt = nr
		local zustand = me:GetAttribute("Reise")
		beschrifte(zustand)
		if not GRENZE[zustand] then
			local warZu = zu
			if zu then
				zu = false
				sanft(0.6, 1)
			end
			gui.Enabled = zustand == "fehler" or warZu
			schwarz.Active = false
			task.delay(0.7, function()
				if nr == jetzt and zustand ~= "fehler" then
					gui.Enabled = false
				end
			end)
			return
		end
		gui.Enabled = true
		schwarz.Active = true
		local einblenden = (zu or zustand == "wartet") and 0.05 or 0.7
		sanft(einblenden, 0)
		zu = true
		if mitgebracht then
			task.delay(einblenden + 0.05, entferneMitgebracht)
		end
		if zustand ~= "wartet" then
			-- Ein Fehler im optionalen Roblox-Ladebild darf den lokalen Wechsel nie unterbrechen.
			local kopie = gui:Clone()
			kopie.Schwarz.BackgroundTransparency = 0
			kopie.Schwarz.Titel.TextTransparency = 0
			kopie.Schwarz.Unter.TextTransparency = 0
			kopie.Meldung.Visible = false
			local gesetzt = pcall(function()
				TeleportService:SetTeleportGui(kopie)
			end)
			if not gesetzt then
				kopie:Destroy()
			end
		end
		task.delay(GRENZE[zustand], function()
			if nr == jetzt then
				zu = false
				schwarz.Active = false
				sanft(0.6, 1)
				task.delay(0.7, function()
					if nr == jetzt then
						gui.Enabled = false
					end
				end)
			end
		end)
	end
	me:GetAttributeChangedSignal("Reise"):Connect(zeige)
	-- Die Sprache kann später als Reise replizieren; nur den Text ändern, nie die Zeitgrenze verlängern.
	me:GetAttributeChangedSignal("Sprache"):Connect(function()
		beschrifte(me:GetAttribute("Reise"))
	end)
	for _, name in { "GruppeDa", "GruppeSoll" } do
		ReplicatedStorage:GetAttributeChangedSignal(name):Connect(function()
			if me:GetAttribute("Reise") == "wartet" then
				gruppe()
			end
		end)
	end
	if me:GetAttribute("Reise") then
		zeige()
	end
end

return M
