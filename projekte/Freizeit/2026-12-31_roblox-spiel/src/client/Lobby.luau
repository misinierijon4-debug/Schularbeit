-- Die Lobby beim Spieler: Sprachfenster, freie Kamera, Anzeigen über den Aufzügen und ein bisschen Leben auf dem Hof.
-- Wer in welchem Aufzug steht, entscheidet allein der Server (server/Lobby.luau). Hier wird nur gezeigt.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local shared = ReplicatedStorage:WaitForChild("Shared")
local t = require(shared:WaitForChild("Sprache")).t
local regeln = require(shared:WaitForChild("Portalregeln"))
local GROESSE, RUECKKEHR = regeln.GROESSE, regeln.RUECKKEHR
local Naechte = require(shared:WaitForChild("Naechte"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))

local BERNSTEIN, GRUEN = Color3.fromRGB(255, 176, 74), Color3.fromRGB(96, 214, 128)
local ROT, AUS = Color3.fromRGB(236, 74, 40), Color3.fromRGB(52, 36, 20)
local CREME, MATT = Color3.fromRGB(243, 227, 200), Color3.fromRGB(150, 110, 84)
-- PLATZHALTER: Hasans Drehorgel aus einem Ton, den Roblox mitbringt. Tonhöhen einer kleinen Walzermelodie, 0 = Pause
local DREHORGEL =
	{ 0.5, 0.63, 0.75, 1, 0.75, 0.63, 0.56, 0.67, 0.84, 0.75, 0, 0, 0.5, 0.63, 0.75, 0.94, 0.75, 0.56, 0.5, 0, 0 }
local M = {}

-- Text und Farbe über einem offenen Aufzug. zahl = Spieler darin, rest = Sekunden bis zur Abfahrt,
-- wieder = Sekunden, bis er nach einer Abfahrt zurück ist
function M.tafel(zahl, rest, wieder)
	if wieder then
		return `WIEDER DA IN {wieder} s`, MATT
	elseif zahl == 0 or not rest then
		return "FREI", BERNSTEIN
	elseif zahl >= GROESSE then
		-- Kein Platz mehr: Für alle davor zählt, wann er wieder da ist
		return `VOLL · {rest + RUECKKEHR} s`, ROT
	end
	return `{zahl}/{GROESSE} · {rest} s`, rest <= 3 and ROT or GRUEN
end

-- Zeile oben im Bild, nur für den, der im Aufzug steht (oder vor der Testtür, dann tuer = true)
function M.hinweis(zahl, rest, voll, wieder, tuer)
	if voll and wieder then
		return tuer and `Die Tür geht in {wieder} s wieder auf.` or `Der Aufzug ist in {wieder} s wieder da.`
	elseif voll and rest then
		return tuer and `Die Tür ist voll. In {rest + RUECKKEHR} s geht sie wieder auf.`
			or `Der Aufzug ist voll. In {rest + RUECKKEHR} s ist er wieder da.`
	elseif voll then
		return "Der Aufzug ist voll. Gleich ist er wieder da."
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
	if Geraeusch.hat("Aufzug") then
		Geraeusch.spiele("Aufzug", nil, 0.8)
	else
		Geraeusch.spiele("Presse", nil, 0.6, 0.8)
	end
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

	local heft = require(script.Parent:WaitForChild("Heft")).neu(gui, me, modell)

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

	-- Hasans Zylinder dreht sich, wenn jemand näher kommt, und ganz leise leiert dazu eine Drehorgel
	local hut = rollen.Hut and rollen.Hut[1]
	local hutlage = hut and hut:GetPivot()
	local hutdrehung, huttempo = 0, 0
	local orgel
	if hut then
		orgel = Instance.new("Sound")
		orgel.Name = "Drehorgel"
		orgel.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		orgel.Volume = 0.1
		orgel.RollOffMode = Enum.RollOffMode.InverseTapered
		orgel.RollOffMinDistance, orgel.RollOffMaxDistance = 5, 34
		orgel.Parent = hut:IsA("Model") and hut.PrimaryPart or hut
	end
	local note, naechsteNote = 0, 0
	local function kirmes(uhr, dt)
		if not hut then
			return
		end
		local c = me.Character
		local ich = c and c.PrimaryPart
		local abstand = ich and (ich.Position - hutlage.Position).Magnitude or math.huge
		huttempo += ((abstand < 14 and 1 or 0) - huttempo) * (1 - math.exp(-1.3 * dt))
		if huttempo > 0.02 then
			hutdrehung += huttempo * 1.6 * dt
			hut:PivotTo(hutlage * CFrame.Angles(0, hutdrehung, 0))
		end
		if abstand < 34 and uhr >= naechsteNote then
			note = note % #DREHORGEL + 1
			naechsteNote = uhr + 0.34 + 0.08 * math.sin(uhr * 0.9) -- sie eiert
			if DREHORGEL[note] > 0 then
				orgel.PlaybackSpeed = DREHORGEL[note] * (1 + 0.015 * math.sin(uhr * 2.3))
				orgel:Play()
			end
		end
	end

	local gewaehltSeit
	local naechstes = 0
	local letzteReise
	local schritt = RunService.Heartbeat:Connect(function(dt)
		local uhr = os.clock()
		kirmes(uhr, dt)
		if uhr < naechstes then
			return
		end
		naechstes = uhr + 0.1
		heft.schritt()
		local jetzt = workspace:GetServerTimeNow()
		local meins, meinRest, meineZahl = me:GetAttribute("Portal"), nil, 0
		local volles, meinWieder = me:GetAttribute("PortalVoll"), nil
		for i, nacht in Naechte.LISTE do
			if not nacht.offen then
				continue -- „Bald geöffnet“ steht schon in der Karte, hier ändert sich nichts
			end
			local zahl, ende = modell:GetAttribute("Zahl" .. i) or 0, modell:GetAttribute("Ende" .. i)
			local rest = ende and math.max(0, math.ceil(ende - jetzt))
			local zurueckUm = modell:GetAttribute("Zurueck" .. i)
			local wieder = zurueckUm and zurueckUm > jetzt and math.ceil(zurueckUm - jetzt) or nil
			local wort, farbe = M.tafel(zahl, rest, wieder)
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
					-- Ist er unterwegs, bleibt es dunkel
					local hell = o:GetAttribute("Hell") or 1.5
					licht.Brightness = (flackert or wieder) and hell * 0.2 or hell
				end
			end)
			if meins == i then
				meinRest, meineZahl = rest, zahl
			elseif volles == i then
				meinRest, meinWieder = rest, wieder
			end
		end

		-- Nach der Sprachwahl sagt eine Zeile kurz, was zu tun ist. Danach bleibt der Bildschirm frei.
		if me:GetAttribute("Sprache") and not gui:FindFirstChild("SpracheFenster") then
			gewaehltSeit = gewaehltSeit or uhr
		end
		local satz = M.hinweis(meineZahl, meinRest, volles ~= nil, meinWieder, Naechte.tuer(volles or meins))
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
	heft.schluss()
	gui:Destroy()
	zurueck()
end

return M
