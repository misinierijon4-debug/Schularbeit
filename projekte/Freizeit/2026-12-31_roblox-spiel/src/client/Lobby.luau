-- Die Lobby beim Spieler: Sprachfenster, freie Kamera, Anzeigen über den Aufzügen und ein bisschen Leben auf dem Hof.
-- Wer in welchem Aufzug steht, entscheidet allein der Server (server/Lobby.luau). Hier wird nur gezeigt.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local shared = ReplicatedStorage:WaitForChild("Shared")
local t = require(shared:WaitForChild("Sprache")).t
local GROESSE = require(shared:WaitForChild("Portalregeln")).GROESSE
local Toene = require(shared:WaitForChild("Toene"))
local Zeiten = require(shared:WaitForChild("ToeneZeiten"))

local BERNSTEIN, GRUEN = Color3.fromRGB(255, 176, 74), Color3.fromRGB(96, 214, 128)
local ROT, AUS = Color3.fromRGB(236, 74, 40), Color3.fromRGB(52, 36, 20)
local CREME = Color3.fromRGB(243, 227, 200)
local M = {}

-- Text und Farbe über einem Aufzug. zahl = Spieler darin, rest = Sekunden bis zur Abfahrt
function M.tafel(zahl, rest)
	if zahl == 0 or not rest then
		return "FREI", BERNSTEIN
	end
	return `{zahl}/{GROESSE} · {rest} s`, rest <= 3 and ROT or GRUEN
end

-- Zeile oben im Bild, nur für den, der im Aufzug steht
function M.hinweis(zahl, rest, voll)
	if voll then
		return "Dieser Aufzug ist voll. Nimm einen anderen."
	elseif not rest then
		return nil
	elseif zahl == 1 then
		return `Start in {rest} s • Warte hier auf deine Freunde`
	end
	return `Start in {rest} s • Ihr seid {zahl}`
end

-- Heller als das Spiel und Kamera hinter der Figur. Ergebnis: Funktion, die alles zurückstellt.
local function einrichten(me)
	local dunst = Lighting:WaitForChild("Dunst", 5)
	local alt = {}
	local function setze(o, werte)
		for k, v in werte do
			table.insert(alt, { o, k, o[k] })
			o[k] = v
		end
	end
	setze(Lighting, { Ambient = Color3.fromRGB(62, 64, 76), OutdoorAmbient = Color3.fromRGB(66, 72, 92) })
	if dunst then
		setze(dunst, { Density = 0.3, Color = Color3.fromRGB(26, 28, 36), Decay = Color3.fromRGB(16, 17, 24) })
	end
	me.CameraMode = Enum.CameraMode.Classic
	me.CameraMaxZoomDistance = 18
	me.CameraMinZoomDistance = 11 -- erst weit genug weg, damit man sich und die Freunde sieht
	task.delay(1, function()
		if me.CameraMode == Enum.CameraMode.Classic then
			me.CameraMinZoomDistance = 5
		end
	end)
	return function()
		for i = #alt, 1, -1 do
			local a = alt[i]
			a[1][a[2]] = a[3]
		end
		me.CameraMinZoomDistance = 0.5
		me.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end

local function aufzugton()
	if Toene.Nummer == 0 then
		return
	end
	local s = Instance.new("Sound")
	s.Name = "Aufzug"
	s.SoundId = "rbxassetid://" .. Toene.Nummer
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(Zeiten.Presse.von, Zeiten.Presse.bis)
	s.PlaybackSpeed = 0.8
	s.Volume = 0.6
	s.Parent = game:GetService("SoundService")
	s:Play()
	task.delay(8, function()
		s:Destroy()
	end)
end

-- Zeigt die Lobby, bis warten() zurückkehrt (nur in Studio, sonst wechselt der Server)
function M.zeigen(me, warten)
	local modell = workspace:WaitForChild("Lobby")
	local zurueck = einrichten(me)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Lobby"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.Parent = me:WaitForChild("PlayerGui")
	local zeile = Instance.new("TextLabel")
	zeile.Name = "Hinweis"
	zeile.AnchorPoint = Vector2.new(0.5, 0)
	zeile.Position = UDim2.new(0.5, 0, 0, 14)
	zeile.Size = UDim2.new(0.56, 0, 0, 26)
	zeile.BackgroundTransparency = 1
	zeile.TextScaled = true
	zeile.Font = Enum.Font.GothamBold
	zeile.TextColor3 = CREME
	zeile.TextStrokeTransparency = 0.4
	zeile.Text = ""
	zeile.Parent = gui
	local grenze = Instance.new("UITextSizeConstraint")
	grenze.MaxTextSize = 20
	grenze.MinTextSize = 11
	grenze.Parent = zeile
	require(script.Parent:WaitForChild("Sprachwahl")).neu(gui, me, modell)

	local rollen = {}
	local function sammeln()
		table.clear(rollen)
		for _, o in modell:GetDescendants() do
			local name = o:GetAttribute("Rolle")
			if name then
				local schluessel = name .. (o:GetAttribute("Nr") or "")
				rollen[schluessel] = rollen[schluessel] or {}
				table.insert(rollen[schluessel], o)
			end
		end
	end
	sammeln()
	local function je(name, f)
		for _, o in rollen[name] or {} do
			f(o)
		end
	end
	local function faerbe(name, farbe)
		je(name, function(o)
			o.Color = farbe
		end)
	end

	local gewaehltSeit
	local naechstes = 0
	local letzteReise
	local schritt = RunService.Heartbeat:Connect(function()
		local uhr = os.clock()
		if uhr < naechstes then
			return
		end
		naechstes = uhr + 0.1
		local jetzt = workspace:GetServerTimeNow()
		local meins, meinRest, meineZahl = me:GetAttribute("Portal"), nil, 0
		for i = 1, 4 do
			local zahl, ende = modell:GetAttribute("Zahl" .. i) or 0, modell:GetAttribute("Ende" .. i)
			local rest = ende and math.max(0, math.ceil(ende - jetzt))
			local wort, farbe = M.tafel(zahl, rest)
			je("Anzeige" .. i, function(o)
				local text = o:FindFirstChild("Aufschrift") and o.Aufschrift:FindFirstChild("Text")
				if text then
					text.Text = t(wort)
					text.TextColor3 = farbe
				end
			end)
			faerbe("Rand" .. i, farbe)
			faerbe("Feld" .. i, farbe)
			for k = 1, 4 do
				faerbe("Platz" .. k .. i, k <= zahl and farbe or AUS)
			end
			-- Kurz vor der Abfahrt flackert die Kabine
			local flackert = rest and rest <= 3 and math.random() < 0.35
			je("Kabine" .. i, function(o)
				local licht = o:FindFirstChild("Hoflicht")
				if licht then
					licht.Brightness = flackert and 0.3 or 1.5
				end
			end)
			if meins == i then
				meinRest, meineZahl = rest, zahl
			end
		end

		-- Nach der Sprachwahl sagt eine Zeile kurz, was zu tun ist. Danach bleibt der Bildschirm frei.
		if me:GetAttribute("Sprache") and not gui:FindFirstChild("SpracheFenster") then
			gewaehltSeit = gewaehltSeit or uhr
		end
		local satz = M.hinweis(meineZahl, meinRest, me:GetAttribute("PortalVoll") ~= nil)
		if not satz and gewaehltSeit and uhr - gewaehltSeit < 10 then
			satz = "Geht zusammen in einen Aufzug"
		end
		zeile.Text = satz and t(satz) or ""

		local reise = me:GetAttribute("Reise")
		if reise == "los" and letzteReise ~= "los" then
			aufzugton()
		end
		letzteReise = reise

		-- Der Schatten am Fenster: Seine Augen glimmen auf, dann ist das Fenster eine Weile leer
		local takt = uhr % 38
		faerbe("Auge", takt > 24 and takt < 26.5 and Color3.fromRGB(255, 40, 16) or Color3.fromRGB(20, 8, 6))
		local fort = takt >= 27 and takt < 36
		for _, name in { "Schatten", "Auge" } do
			je(name, function(o)
				o.LocalTransparencyModifier = fort and 1 or 0
			end)
		end
		faerbe("Fenster", takt >= 26.6 and takt < 27.1 and Color3.fromRGB(20, 12, 8) or Color3.fromRGB(150, 74, 30))
		faerbe("Warnlicht", uhr % 2.4 < 1.2 and Color3.fromRGB(255, 50, 30) or Color3.fromRGB(60, 14, 10))
		-- Eine Laterne hat einen Wackelkontakt
		local dunkel = uhr % 13 < 0.7 and math.random() < 0.5
		je("Laterne2", function(o)
			local licht = o:FindFirstChild("Hoflicht")
			if licht then
				licht.Brightness = dunkel and 0.2 or 2.4
			end
		end)
	end)

	warten()
	schritt:Disconnect()
	gui:Destroy()
	zurueck()
end

return M
