local players = game:GetService("Players")
local tags = game:GetService("CollectionService")
local input = game:GetService("UserInputService")
local shared = game:GetService("ReplicatedStorage")
local binding = game:GetService("ContextActionService")
-- Zeigt die Lobby und kehrt erst zurück, wenn auf diesem Server eine Nacht läuft
local andere = require(script:WaitForChild("Betriebsart")).start()
if andere then
	-- Nicht die Fabrik: Taschenlampe, Anzeigen und Aufgaben von hier unten gibt es dort nicht
	require(script:WaitForChild("Nacht"):WaitForChild(andere)).start()
	return
end
local cfg = require(shared:WaitForChild("Shared"):WaitForChild("Config"))
local t = require(shared.Shared:WaitForChild("Sprache")).t
-- Der Server sagt kurz vor der ersten Runde, welche Schwierigkeit gilt
local stufen = require(shared.Shared:WaitForChild("Schwierigkeit"))
local function stufe()
	stufen.anwenden(cfg, shared:GetAttribute("Schwierigkeit"))
end
shared:GetAttributeChangedSignal("Schwierigkeit"):Connect(stufe)
stufe()
local Lauf = require(shared.Shared:WaitForChild("Lauf"))
local remote = shared:WaitForChild("Steuerung")
local map = workspace:WaitForChild(cfg.Karte)
local me = players.LocalPlayer
local screen = Instance.new("ScreenGui")
screen.Name = "Nachtschicht"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- neben der Roblox-Leiste, aber nicht unter der Kamerakerbe
screen.Parent = me:WaitForChild("PlayerGui")
task.spawn(function()
	require(script:WaitForChild("Sprachwahl")).neu(screen, me, map)
end)
-- Vollflächige Bilder hinter der Anzeige, auch unter Kamerakerbe und Roblox-Leiste
local flaeche = Instance.new("ScreenGui")
flaeche.Name = "Bild"
flaeche.ResetOnSpawn = false
flaeche.DisplayOrder = -1
flaeche.IgnoreGuiInset = true
flaeche.ScreenInsets = Enum.ScreenInsets.None
flaeche.Parent = me.PlayerGui
local shade = Instance.new("Frame")
shade.Name = "Schokolade"
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(70, 32, 16)
shade.BackgroundTransparency = 0.28
shade.BorderSizePixel = 0
shade.Visible = false
shade.Parent = flaeche
local film = require(script:WaitForChild("Film")).neu(map, me, remote, { screen, flaeche })
require(script:WaitForChild("Nachrunde")).neu(map, me, film)
local target = Instance.new("Part")
target.Name = "Lichtkegel"
target.Size = Vector3.one * 0.1
target.Anchored = true
target.CanCollide = false
target.CanTouch = false
target.CanQuery = false
target.Transparency = 1
target.Parent = workspace
local lampe = cfg.Taschenlampe
local function strahl(werte, schatten)
	local s = Instance.new("SpotLight")
	s.Angle = werte.Winkel
	s.Range = werte.Weite
	s.Brightness = werte.Hell
	s.Color = Color3.fromRGB(255, 230, 194)
	s.Shadows = schatten
	s.Enabled = false
	s.Parent = target
	return s
end
local beam = strahl(lampe.Kegel, true)
-- Der weiche Rand: Er macht alles mit, was der Kegel macht (Batterie, Flackern, Ausfall)
local streu = strahl(lampe.Streulicht, false)
streu.Name = "Streulicht"
local mood = require(script:WaitForChild("Stimmung")).neu(map, me, cfg.Stimmung)
local bild = require(script:WaitForChild("Gefahrenbild")).neu(map, me, cfg.Gefahren, remote)
local on = true

-- Im Spind sieht man nur durch die Lüftungsschlitze der Tür
local schlitze = Instance.new("Frame")
schlitze.Name = "Schlitze"
schlitze.Size = UDim2.fromScale(1, 1)
schlitze.BackgroundTransparency = 1
schlitze.ZIndex = 0
schlitze.Visible = false
schlitze.Parent = flaeche
for i = 0, 5 do
	local blech = Instance.new("Frame")
	blech.BorderSizePixel = 0
	blech.BackgroundColor3 = Color3.fromRGB(6, 7, 6)
	blech.Position = UDim2.fromScale(0, i == 0 and -0.3 or i * 0.18 - 0.06)
	blech.Size = UDim2.fromScale(1, i == 0 and 0.36 or i == 5 and 0.6 or 0.11)
	blech.ZIndex = 0
	blech.Parent = schlitze
end
local offeneTuer
local function spindblick(drin)
	if offeneTuer then
		for _, teil in offeneTuer:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.LocalTransparencyModifier = 0
			elseif teil:IsA("SurfaceGui") then
				teil.Enabled = true
			end
		end
		offeneTuer = nil
	end
	schlitze.Visible = drin
	local c = me.Character
	if not drin or not c or not c.PrimaryPart then
		return
	end
	local naechster, abstand = nil, math.huge
	for _, spind in tags:GetTagged("Versteck") do
		-- Die Figur wird erst kurz nach dem Attribut versetzt, steht aber schon direkt davor
		local d = (spind.Position - c.PrimaryPart.Position).Magnitude
		if d < abstand then
			naechster, abstand = spind, d
		end
	end
	if naechster then
		offeneTuer = naechster
		for _, teil in naechster:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.LocalTransparencyModifier = 1
			elseif teil:IsA("SurfaceGui") then
				teil.Enabled = false
			end
		end
		local kamera = workspace.CurrentCamera
		kamera.CFrame = CFrame.lookAt(kamera.CFrame.Position, kamera.CFrame.Position + Vector3.zAxis)
	end
end
local renntSeit = 0
me:GetAttributeChangedSignal("Tempo"):Connect(function()
	renntSeit = os.clock()
end)
local function action(key, state)
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if key == "Lampe" then
		if me:GetAttribute("Versteckt") then
			remote:FireServer("Raus")
		else
			if me:GetAttribute("Lampe") then
				mood.klick()
				on = not on
			end
		end
	elseif key == "Rennen" then
		remote:FireServer(Lauf.druck(cfg, me:GetAttribute("Tempo"), os.clock() - renntSeit))
	else
		remote:FireServer(me:GetAttribute("Tempo") == key and "Schritt" or key)
	end
	return Enum.ContextActionResult.Sink
end
for _, v in { { "Lampe", Enum.KeyCode.F }, { "Rennen", Enum.KeyCode.LeftShift }, { "Schleichen", Enum.KeyCode.C } } do
	binding:BindAction(v[1], action, false, v[2])
end
-- Ein gekoppeltes Trackpad nimmt dem Tablet die Touch-Steuerung nicht weg.
local touch = input.TouchEnabled
local anzeige = require(script:WaitForChild("Anzeige")).neu(screen, touch, function(name, id)
	if name == "Klopfen" then
		remote:FireServer("Klopfen", id)
		return
	end
	action(name, Enum.UserInputState.Begin)
end, cfg.Leben)
local zusatz = require(script:WaitForChild("Zusatz")).neu({
	map = map,
	me = me,
	cfg = cfg,
	t = t,
	remote = remote,
	touch = touch,
	gui = screen,
	flaeche = flaeche,
	strahl = beam,
	bau = require(script.Anzeige).bau,
})
me:GetAttributeChangedSignal("Lampe"):Connect(function()
	on = true
end)
me:GetAttributeChangedSignal("Versteckt"):Connect(function()
	spindblick(me:GetAttribute("Versteckt") == true)
end)
local bars = {}
local drops = {}
for _, v in tags:GetTagged("Tafel") do
	bars[v] = v.CFrame
end
for _, v in tags:GetTagged("Tropfen") do
	drops[v] = v.CFrame
end
local powered = false
local beltTime = 0
local aufgabe = require(script:WaitForChild("Aufgaben")).neu(map, me)
local function update()
	local hidden = me:GetAttribute("Versteckt")
	local caught = me:GetAttribute("Statue")
	powered = map:GetAttribute("Strom") == true
	local phase = map:GetAttribute("Phase")
	local playing = phase ~= "Sieg" and phase ~= "Verloren"
	local alarm = phase == "Tor" or phase == "Flucht"
	shade.Visible = caught == true
	local info, gefangene, frei, halb = {}, false, false, false
	for _, p in players:GetPlayers() do
		if p ~= me then
			local zustand, farbe = t("frei"), "f3e3c8"
			if p:GetAttribute("Statue") then
				halb = halb or (p:GetAttribute("Rettung") or 0) >= cfg.Rettung / 2
				local fortschritt = math.floor(100 * (p:GetAttribute("Rettung") or 0) / cfg.Rettung)
				zustand = fortschritt > 0 and t("wird befreit " .. fortschritt .. "%") or t("braucht Hilfe")
				farbe = "e8603c"
				gefangene = true
			elseif p:GetAttribute("Versteckt") then
				zustand = t("versteckt")
				farbe = "a89a88"
			elseif p:GetAttribute("Haelt") then
				zustand = t("hält fest")
				farbe = "f0b95a"
			end
			frei = frei or not p:GetAttribute("Statue")
			table.insert(info, `{p.Name}  <font color="#{farbe}">{zustand}</font>`)
		end
	end
	local hinweis = ""
	if not playing then
		hinweis = t("Neue Runde in Kürze")
	elseif caught then
		-- Leben zählt das jetzige mit: Beim letzten kommt man nicht mehr von selbst frei
		local freiUm = me:GetAttribute("FreiUm")
		local warten = freiUm and math.max(1, math.ceil(freiUm - workspace:GetServerTimeNow()))
		if map:GetAttribute("Solo") then
			hinweis = t("Zu Schokolade geworden")
		elseif warten then
			hinweis = t(`Ein Freund kann dich retten. Sonst kostet es in {warten} s ein Leben.`)
		else
			hinweis = t("Zu Schokolade geworden. Ein Freund kann dich retten.")
		end
	elseif hidden then
		hinweis = touch and t("Im Spind. Bleib still.") or t("Im Spind. F zum Verlassen.")
	elseif gefangene then
		hinweis = halb and t("Schon halb frei!") or t("Bleib bei der Statue.")
	elseif not touch and phase == "Ankommen" then
		hinweis = t("F Licht    Shift Rennen    C Schleichen    E Benutzen")
	end
	local alan = workspace:FindFirstChild(cfg.Monster)
	local art = alan and alan:GetAttribute("Zustand")
	local raetsel = screen.Tresorfeld.Visible or screen.Zettelblatt.Visible or screen.Rufauswahl.Visible
	local blockiert = raetsel
		or caught
		or hidden
		or gefangene
		or me:GetAttribute("Haelt")
		or me:GetAttribute("GeistOrt")
		or map:GetAttribute("Welle")
		or map:GetAttribute("Warnung")
		or (me:GetAttribute("DunkelBis") or 0) > workspace:GetServerTimeNow()
		or screen.Warnung.TextTransparency < 1
		or art == "Jagd"
		or art == "Starren"
	local objective, kopf = aufgabe(phase, blockiert)
	if phase == "Kuehlen" then
		objective ..= "  " .. math.max(0, math.ceil((map:GetAttribute("GussBis") or 0) - workspace:GetServerTimeNow())) .. " s"
	end
	local torstand = map:GetAttribute("TorStand")
	if phase == "Flucht" and torstand then
		if not me:GetAttribute("Haelt") then
			for _, rad in tags:GetTagged("Kurbel") do
				if not rad:GetAttribute("Halter") then
					objective = t("Nimm das freie Rad!")
					break
				end
			end
		end
		objective ..= "  " .. math.floor(torstand * 100 + 0.5) .. "%"
	end
	anzeige.zeige({
		kopf = kopf,
		fangGui = bild.fangGui,
		ausblenden = raetsel or caught or hidden,
		klopfen = playing
			and caught
			and frei
			and not map:GetAttribute("Solo")
			and not me:GetAttribute("Geklopft")
			and me:GetAttribute("FangId"),
		aufgabe = objective,
		alarm = alarm,
		solo = map:GetAttribute("Solo") == true,
		leben = me:GetAttribute("Leben") or cfg.Leben,
		maxLeben = cfg.Leben,
		team = table.concat(info, "\n"),
		kraft = me:GetAttribute("Kraft") or 100,
		hinweis = bild.hinweis(hinweis),
		versteckt = hidden == true,
		gefangen = caught == true,
		tempo = me:GetAttribute("Rennwunsch") and "Rennen" or me:GetAttribute("Tempo"),
		hatLampe = me:GetAttribute("Lampe") == true,
		lampeAn = on and (me:GetAttribute("DunkelBis") or 0) <= workspace:GetServerTimeNow(),
		lauscht = me:GetAttribute("Lauscht") == true,
	})
	for _, tag in
		{
			"Versteck",
			"Taschenlampe",
			"Fund",
			"Dose",
			"Batterie",
			"Sicherungskasten",
			"Schluessel",
			"Kessel",
			"Ausgang",
		}
	do
		for _, v in tags:GetTagged(tag) do
			local use = v:FindFirstChildOfClass("ProximityPrompt")
			if not use then
				continue
			end
			local allowed = playing and not hidden and not caught and zusatz.erlaubt(tag)
			if tag == "Schluessel" then
				allowed = allowed and phase == "Schluessel"
			elseif tag == "Kessel" then
				-- Erst einfüllen, danach einmal die Spieluhr aufziehen (server/Spieluhr.luau)
				allowed = allowed
					and (phase == "Rezept" and v:GetAttribute("Bereit") or v:GetAttribute("Spieluhr"))
					and phase ~= "Flucht"
					and phase ~= "Tor"
			elseif tag == "Ausgang" then
				allowed = allowed and phase == "Flucht" and torstand == nil
			elseif tag == "Sicherungskasten" then
				allowed = allowed and phase == "Strom" and map:GetAttribute("Einsetzbar")
			elseif tag == "Versteck" then
				local c = me.Character
				allowed = allowed
					and not v:GetAttribute("Besetzt")
					and (v:GetAttribute("GesperrtBis") or 0) <= workspace:GetServerTimeNow()
					and c
					and c.PrimaryPart
					and c.PrimaryPart.Position.Z > v.Position.Z + 1.8
			elseif tag == "Taschenlampe" then
				allowed = allowed and not me:GetAttribute("Lampe") and v.Transparency == 0
			end
			use.Enabled = allowed == true
		end
	end
end

local elapsed = 0
game:GetService("RunService").RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local c = me.Character
	if film.laeuft() then
		beam.Enabled, streu.Enabled = false, false
		return
	end
	if not camera or not c or not c.PrimaryPart then
		return
	end
	local zeit = os.clock()
	elapsed += dt
	if elapsed > 0.15 then
		update()
		elapsed = 0
	end
	-- Erste Person: Das Licht kommt aus der rechten Hand und folgt dem Blick leicht verzögert
	local pos = c.PrimaryPart.Position
	local ziel = camera.CFrame * CFrame.new(0.7, -0.5, -0.4)
	target.CFrame = CFrame.new(ziel.Position) * target.CFrame.Rotation:Lerp(ziel.Rotation, 1 - math.exp(-14 * dt))
	beam.Enabled = on
		and (me:GetAttribute("DunkelBis") or 0) <= workspace:GetServerTimeNow()
		and me:GetAttribute("Lampe") == true
		and not me:GetAttribute("Versteckt")
		and not me:GetAttribute("Statue")
	local monster = workspace:FindFirstChild(cfg.Monster)
	-- Der Boden bebt, wenn der Riese in der Nähe läuft
	local mensch = c:FindFirstChildOfClass("Humanoid")
	local alan = monster and monster.PrimaryPart
	if mensch then
		local beben = 0
		if alan and alan.AssemblyLinearVelocity.Magnitude > 2 and not me:GetAttribute("Statue") then
			beben = 0.16 * math.clamp(1 - (alan.Position - pos).Magnitude / 32, 0, 1) ^ 2
		end
		beben = math.max(beben, zusatz.beben())
		local x, y = zusatz.versatz()
		mensch.CameraOffset =
			Vector3.new(x + math.noise(zeit * 14, 1) * beben * 2, y + math.noise(zeit * 14, 9) * beben * 2, 0)
	end
	local hell = mood.step(zeit, dt, camera, c, monster, powered) * zusatz.schritt(dt, camera, on)
	beam.Brightness = lampe.Kegel.Hell * math.max(0.1, hell) -- nie ganz blind
	bild.step(camera, beam, target, dt)
	streu.Enabled = beam.Enabled
	streu.Brightness = lampe.Streulicht.Hell * beam.Brightness / lampe.Kegel.Hell
	streu.Range = lampe.Streulicht.Weite * beam.Range / lampe.Kegel.Weite
	for v, cf in drops do
		v.CFrame = cf - Vector3.new(0, 6.7 * (zeit % 1) ^ 2, 0)
	end
	beltTime = powered and beltTime + dt or 0
	for v, cf in bars do
		v.CFrame = powered and cf + Vector3.new((cf.X + 17 + beltTime * 6) % 34 - 17 - cf.X, 0, 0) or cf
	end
end)
