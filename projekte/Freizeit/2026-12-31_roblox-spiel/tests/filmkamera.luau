-- Spielt src/client/Film auf einem nachgebauten Handy durch. Geprüft wird: Danach sind Kamera, Steuerung,
-- Licht, Anzeige und Ton immer wieder da, auch nach Überspringen, Fehler oder wenn der Server schweigt.
-- Start: lune run tests/filmkamera
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
-- Gibt es die Eigenschaft in Roblox, und darf ein Skript sie ändern?
local datenbank = r.getReflectionDatabase()
local function erlaubt(klasse, name)
	local k = datenbank:GetClass(klasse)
	while k do
		local e = k.Properties[name]
		if e then
			return e.Scriptability == "ReadWrite" or e.Scriptability == "Write"
		end
		k = k.Superclass and datenbank:GetClass(k.Superclass)
	end
	return false
end
local module = {}
for _, name in
	{
		"Drehbuch",
		"HandyStart",
		"MonsterPosen",
		"Toene",
		"ToeneZeiten",
		"FilmZeiten",
		"MusikZeiten",
		"Zettel",
		"Sprache",
	}
do
	module[name] = require("../src/shared/" .. name)
end

local function handy(o)
	local uhr, faeden, spaeter = 0, {}, {}
	local welt = { gesendet = {}, bereit = 0, warnungen = {} }
	local function signal()
		local s = { f = {} }
		function s:Connect(f)
			self.f[f] = true
			return {
				Disconnect = function()
					self.f[f] = nil
				end,
			}
		end
		function s:Feuer(...)
			for f in table.clone(self.f) do
				f(...)
			end
		end
		return s
	end
	local function laufe(f, ...)
		local faden = type(f) == "thread" and f or coroutine.create(f)
		local ok, was, wert = coroutine.resume(faden, ...)
		assert(ok, tostring(was) .. "\n" .. debug.traceback(faden))
		if coroutine.status(faden) ~= "dead" then
			table.insert(faeden, { faden, was, wert })
		end
	end
	local ART = { BasePart = { Part = true, MeshPart = true }, GuiObject = {} }
	local aufbau = true -- solange das Handy selbst entsteht, wird nicht geprüft
	local neu
	local methoden = {}
	function methoden:IsA(art)
		return self.ClassName == art or (ART[art] and ART[art][self.ClassName]) or false
	end
	function methoden:GetChildren()
		return table.clone(rawget(self, "_kinder"))
	end
	function methoden:GetDescendants()
		local aus = {}
		local function geh(x)
			for _, k in rawget(x, "_kinder") do
				table.insert(aus, k)
				geh(k)
			end
		end
		geh(self)
		return aus
	end
	function methoden:FindFirstChild(name)
		for _, k in rawget(self, "_kinder") do
			if k.Name == name then
				return k
			end
		end
		return nil
	end
	function methoden:WaitForChild(name, timeout)
		local gefunden = self:FindFirstChild(name)
		if gefunden or not timeout then
			return gefunden
		end
		local bis = uhr + timeout
		repeat
			coroutine.yield("warte", math.min(uhr + 0.1, bis))
			gefunden = self:FindFirstChild(name)
		until gefunden or uhr >= bis
		return gefunden
	end
	function methoden:FindFirstChildOfClass(art)
		for _, k in rawget(self, "_kinder") do
			if k.ClassName == art then
				return k
			end
		end
		return nil
	end
	function methoden:Clone()
		local k = neu(self.ClassName, self.Name)
		for name, wert in rawget(self, "_werte") do
			if name ~= "Parent" and name ~= "ClassName" then
				k[name] = wert
			end
		end
		for _, kind in rawget(self, "_kinder") do
			local kk = kind:Clone()
			kk.Parent = k
			if rawget(self, "_werte").PrimaryPart == kind then
				k.PrimaryPart = kk
			end
		end
		return k
	end
	function methoden:Destroy()
		self.Parent = nil
		rawset(self, "_weg", true)
	end
	function methoden:GetAttribute(name)
		return rawget(self, "_attribute")[name]
	end
	function methoden:GetAttributeChangedSignal(name)
		local s = rawget(self, "_signale")
		s[name] = s[name] or signal()
		return s[name]
	end
	function methoden:SetAttribute(name, wert)
		local a = rawget(self, "_attribute")
		if a[name] ~= wert then
			a[name] = wert
			self:GetAttributeChangedSignal(name):Feuer()
		end
	end
	function methoden:Play()
		self.IsPlaying = true
		welt.toene = (welt.toene or 0) + 1
	end
	function methoden:Stop()
		self.IsPlaying = false
	end
	local EREIGNIS = { ChildRemoved = true, Activated = true, InputBegan = true, RenderStepped = true }
	function neu(art, name, eltern, werte)
		local x = setmetatable({ _kinder = {}, _werte = {}, _attribute = {}, _signale = {} }, {
			__index = function(self, k)
				if methoden[k] then
					return methoden[k]
				elseif EREIGNIS[k] then
					return self:GetAttributeChangedSignal("!" .. k)
				end
				local w = rawget(self, "_werte")[k]
				if w == nil and k ~= "Parent" and k ~= "PrimaryPart" and k ~= "Character" then
					w = self:FindFirstChild(k)
				end
				return w
			end,
			__newindex = function(self, k, v)
				if rawget(self, "_fertig") and k ~= "IsLoaded" and k ~= "IsPlaying" then
					assert(erlaubt(self.ClassName, k), `{self.ClassName}.{k} gibt es nicht oder ist gesperrt`)
				end
				if k == "Parent" then
					local alt = rawget(self, "_werte").Parent
					if alt and alt ~= v then
						table.remove(rawget(alt, "_kinder"), table.find(rawget(alt, "_kinder"), self))
						alt.ChildRemoved:Feuer(self)
					end
					if v and v ~= alt then
						assert(not rawget(self, "_weg"), "zerstörtes Teil wieder eingehängt")
						table.insert(rawget(v, "_kinder"), self)
					end
				end
				rawget(self, "_werte")[k] = v
			end,
		})
		x.ClassName, x.Name = art, name or art
		rawset(x, "_fertig", not aufbau)
		for k, v in werte or {} do
			x[k] = v
		end
		if eltern then
			x.Parent = eltern
		end
		return x
	end
	welt.neu = neu

	local Enum = setmetatable({}, {
		__index = function(_, a)
			return setmetatable({}, {
				__index = function(_, b)
					return a .. "." .. b
				end,
			})
		end,
	})
	local dienste = {}
	for _, name in
		{
			"ContentProvider",
			"Lighting",
			"Players",
			"ProximityPromptService",
			"ReplicatedStorage",
			"RunService",
			"SoundService",
			"CollectionService",
			"TweenService",
			"UserInputService",
		}
	do
		dienste[name] = neu(name)
	end
	welt.dienste = dienste
	rawset(dienste.ContentProvider, "PreloadAsync", function(_, dinge)
		for _, d in dinge do
			-- Die Roblox-Methode wartet auf alle HTTP-Assets. Auf dem Handy kann
			-- ein Mesh lange fehlen, ohne dass die Methode sofort einen Fehler wirft.
			if d.ClassName == "Model" and o.ladeFigur then
				coroutine.yield("warte", uhr + o.ladeFigur)
			elseif d.Name == "Tonspur" and o.ladeTon then
				coroutine.yield("warte", uhr + o.ladeTon)
			end
			d.IsLoaded, d.TimePosition = true, 0
		end
	end)
	rawset(dienste.CollectionService, "GetTagged", function(_, marke)
		return o.marken and o.marken[marke] or {}
	end)
	rawset(dienste.TweenService, "Create", function(_, ding, info, ziel)
		return {
			Play = function()
				table.insert(spaeter, {
					uhr + info,
					function()
						for k, v in ziel do
							ding[k] = v
						end
					end,
				})
			end,
		}
	end)
	rawset(dienste.RunService, "RenderStepped", {
		Wait = function()
			coroutine.yield("bild")
		end,
	})
	dienste.ProximityPromptService.Enabled = true
	local licht = dienste.Lighting
	licht.Ambient, licht.OutdoorAmbient = r.Color3.new(0.1, 0, 0), r.Color3.new(0, 0.1, 0)
	neu("Atmosphere", "Dunst", licht, { Density = 0.42, Haze = 1.2 })
	for _, name in { "ChocoAlan", "Nachtschicht" } do
		neu("SoundGroup", name, dienste.SoundService, { Volume = 0.8 })
	end
	local workspace = neu("Workspace")
	local kamera = neu("Camera", "Camera", workspace, { CameraType = "Enum.Custom", FieldOfView = 70 })
	if not o.keineKamera then
		workspace.CurrentCamera = kamera
	end

	local shared = neu("Folder", "Shared", dienste.ReplicatedStorage)
	local echt = {}
	for name, m in module do
		echt[neu("ModuleScript", name, shared)] = m
	end
	if o.film then
		local toene = table.clone(module.Toene) :: any
		toene.Film, toene.Musik = 1, 2
		echt[shared.Toene] = toene
	end
	local kulisse = neu("Model", "Kulisse", dienste.ReplicatedStorage)
	neu("TextLabel", "Schild", kulisse, { Text = "WERK 13" })
	if o.kulisseAb then
		kulisse.Parent = nil
		table.insert(spaeter, {
			o.kulisseAb,
			function()
				kulisse.Parent = dienste.ReplicatedStorage
			end,
		})
	end
	local figur = neu("Model", "Erscheinung", dienste.ReplicatedStorage)
	figur.PrimaryPart = neu("Part", "HumanoidRootPart", figur, { Transparency = 1 })
	neu("Motor6D", "Neck", figur.PrimaryPart)
	local rumpf = neu("MeshPart", "Rumpf", figur, { Transparency = 0, Color = r.Color3.new(1, 1, 1), TextureID = "x" })
	neu("SurfaceAppearance", "Haut", rumpf, { Color = r.Color3.new(1, 1, 1) })
	neu("PointLight", "Licht", neu("Part", "GlutLinks", figur, { Transparency = 0, Color = r.Color3.new(1, 0, 0) }))

	local me = neu("Player", "Ich", dienste.Players)
	dienste.Players.LocalPlayer = me
	neu("PlayerGui", "PlayerGui", me)
	local steuerung = { an = true }
	function steuerung:Enable()
		self.an = true
	end
	function steuerung:Disable()
		self.an = false
	end
	local modul = neu("ModuleScript", "PlayerModule", neu("Folder", "PlayerScripts", me))
	echt[modul] = {
		GetControls = function()
			return steuerung
		end,
	}
	if o.figur ~= false then
		local c = neu("Model", "Ich", workspace)
		c.PrimaryPart = neu(
			"Part",
			"HumanoidRootPart",
			c,
			{ CFrame = r.CFrame.new(-2.5, 3, 21), Position = r.Vector3.new(-2.5, 3, 21) }
		)
		neu("Humanoid", "Humanoid", c)
		me.Character = c
	end
	local map = neu("Model", "Fabrik", workspace)
	local remote = {
		FireServer = function(_, befehl)
			if befehl == "FilmBereit" then
				welt.bereit += 1
				return
			end
			table.insert(welt.gesendet, { befehl, uhr })
			if o.server ~= false then
				table.insert(spaeter, {
					uhr + (o.server or 0.1),
					function()
						me:SetAttribute("Film", "aus")
					end,
				})
			end
		end,
	}
	local screen, flaeche =
		neu("ScreenGui", "Nachtschicht", me.PlayerGui, { Enabled = true }),
		neu("ScreenGui", "Bild", me.PlayerGui, { Enabled = true })
	neu("Frame", "SpracheFenster", screen)

	local skript = neu("ModuleScript", "Film")
	local umgebung = {
		game = {
			GetService = function(_, name)
				return dienste[name]
			end,
		},
		workspace = workspace,
		script = skript,
		Enum = Enum,
		Instance = { new = neu },
		TweenInfo = {
			new = function(s)
				return s
			end,
		},
		os = {
			clock = function()
				return uhr
			end,
		},
		task = {
			wait = function(s)
				coroutine.yield("warte", uhr + (s or 0))
			end,
			spawn = laufe,
			delay = function(s, f)
				table.insert(spaeter, { uhr + s, f })
			end,
		},
		warn = function(t)
			table.insert(welt.warnungen, t)
		end,
		require = function(m)
			return assert(echt[m], "unbekanntes Modul")
		end,
		NumberRange = {
			new = function(a, b)
				return { a, b }
			end,
		},
	}
	for _, name in { "CFrame", "Vector3", "Vector2", "Color3", "UDim", "UDim2" } do
		umgebung[name] = (r :: any)[name]
	end
	local buehne = neu("ModuleScript", "Buehne", skript)
	local echteBuehne = luau.load(fs.readFile("src/client/Film/Buehne.luau"), { environment = umgebung })()
	echt[buehne] = {
		neu = function()
			return {
				stelle = function(z)
					welt.t = z.t
					if o.kaputt and z.t > o.kaputt then
						error("Bühne kaputt")
					end
				end,
				figurfarbe = function(z)
					return z.guss < 0.5 and r.Color3.new(0.5, 0.3, 0.2) or nil, z.guss < 0.5
				end,
			}
		end,
		kamera = echteBuehne.kamera,
	}
	aufbau = false
	local film = luau.load(fs.readFile("src/client/Film/init.luau"), { debugName = "Film", environment = umgebung })()
	welt.film = film.neu(map, me, remote, { screen, flaeche })
	welt.me, welt.map, welt.kamera, welt.screen = me, map, kamera, screen
	welt.workspace = workspace

	function welt.vor(sekunden)
		local ende = uhr + sekunden
		while uhr < ende do
			uhr += 1 / 20
			local faellig = {}
			for i = #spaeter, 1, -1 do
				if spaeter[i][1] <= uhr then
					table.insert(faellig, 1, table.remove(spaeter, i))
				end
			end
			for _, e in faellig do
				laufe(e[2])
			end
			local alt = faeden
			faeden = {}
			for _, e in alt do
				if e[2] == "bild" or e[3] <= uhr then
					laufe(e[1])
				else
					table.insert(faeden, e)
				end
			end
		end
	end
	function welt.frei(wann)
		local function pruefe(ok, was)
			assert(ok, `{wann}: {was}`)
		end
		pruefe(not welt.film.laeuft(), "Film läuft noch")
		pruefe(kamera.CameraType == "CameraType.Custom" and kamera.FieldOfView == 70, "Kamera nicht frei")
		pruefe(not me.Character or kamera.CameraSubject == me.Character.Humanoid, "Kamera folgt nicht der Figur")
		pruefe(steuerung.an, "Steuerung aus")
		pruefe(screen.Enabled and flaeche.Enabled and dienste.ProximityPromptService.Enabled, "Anzeige aus")
		pruefe(
			licht.Ambient == r.Color3.new(0.1, 0, 0) and licht.OutdoorAmbient == r.Color3.new(0, 0.1, 0),
			"Licht verstellt"
		)
		pruefe(licht.Dunst.Density == 0.42 and licht.Dunst.Haze == 1.2, "Dunst verstellt")
		for _, g in dienste.SoundService:GetChildren() do
			pruefe(g.Volume == 0.8, g.Name .. " bleibt stumm")
		end
		pruefe(
			not workspace:FindFirstChild("Film") and not workspace:FindFirstChild("Filmfigur"),
			"Kulisse nicht abgebaut"
		)
		pruefe(
			not me.PlayerGui:FindFirstChild("Filmtext") and not me.PlayerGui:FindFirstChild("Filmbild"),
			"Filmbild bleibt"
		)
		pruefe(not me.PlayerGui.FilmBlende.Enabled, "Bild bleibt schwarz")
		for _, teil in me.Character and me.Character:GetChildren() or {} do
			pruefe((teil.LocalTransparencyModifier or 0) == 0, "Figur unsichtbar")
		end
	end
	function welt.waehle()
		screen.SpracheFenster:Destroy()
	end
	function welt.knopf()
		me.PlayerGui.Filmtext.Ueberspringen.Activated:Feuer()
	end
	return welt
end

-- Wirklich verbunden sein: Mit noch fehlender Kamera darf das HUD nicht
-- vorgeben, bereit zu sein. Nach dem falschen verlorenen Startpaket wird es wiederholt.
do
	local w = handy({ keineKamera = true })
	w.vor(5)
	assert(w.bereit == 0, "Ohne Kamera wurde die Bereitschaft gemeldet")
	w.workspace.CurrentCamera = w.kamera
	w.vor(1.25)
	assert(w.bereit >= 2, "Fehlender Retry eines frühen RemoteEvents")
	w.me:SetAttribute("FilmBereit", true)
	local vorher = w.bereit
	w.vor(2)
	assert(w.bereit == vorher, "Nach der Bestätigung weiter gemeldet")
	w.me:SetAttribute("Film", "lang")
	w.vor(9)
	assert(w.kamera.CameraType == "CameraType.Scriptable")
	w.knopf()
	w.vor(4)
	w.frei("bereit nach Replikation")
end

-- Nach Ablauf der serverseitigen Startbarriere fehlen auf diesem Gerät noch
-- replizierte Bühnenteile. Erst nach 12 Sekunden ist die Bühne vorhanden.
-- Der lange Intro passt trotzdem in die 75s Gesamtfrist.
do
	local w = handy({ kulisseAb = 12.5, film = true })
	w.waehle()
	w.me:SetAttribute("Film", "lang")
	w.vor(14)
	assert(
		w.film.laeuft() and w.kamera.CameraType == "CameraType.Scriptable",
		"Intro trotz noch verbleibender Zeit übersprungen"
	)
	assert(w.kamera.CFrame.Position.Z > 2900)
	w.vor(60)
	assert(#w.gesendet == 1 and w.gesendet[1][2] <= 75 and #w.warnungen == 0)
	w.frei("spät replizierte Kulisse")
end

-- Kommt die Bühne erst kurz vor dem letzten Ladefenster, wartet die
-- optionale Dialogtonspur nicht mehr die vollen fünf Sekunden.
do
	local w = handy({ kulisseAb = 15, ladeTon = 30, film = true })
	w.me:SetAttribute("Film", "lang")
	w.vor(18)
	assert(w.film.laeuft() and w.kamera.CameraType == "CameraType.Scriptable")
	w.vor(57)
	assert(#w.gesendet == 1 and w.gesendet[1][2] <= 75 and #w.warnungen == 0)
	w.vor(3)
	w.frei("Tonspur überschreitet Ladebudget")
end

-- Bei fehlender Bühne ist Skip sofort nutzbar und ein Serverwechsel lässt
-- weder einen alten Wartefaden noch später angelegte Filmteile zurück.
for _, skip in { true, false } do
	local w = handy({ kulisseAb = 40 })
	w.me:SetAttribute("Film", "lang")
	w.vor(1)
	if skip then
		w.knopf()
	else
		w.me:SetAttribute("Film", "aus")
	end
	w.vor(3)
	if skip then
		assert(#w.gesendet == 1, "Skip wartet auf Replikation")
	end
	w.frei("Abbruch vor Ankunft der Kulisse")
	w.vor(45)
	w.frei("Späte Kulisse nach Abbruch")
	assert(#w.warnungen == 0)
end

-- Ganzer Film, mit und ohne Tonspur
for _, mitTon in { false, true } do
	local w = handy({ film = mitTon })
	w.waehle()
	w.vor(0.5)
	assert(w.me.PlayerGui.FilmBlende.Enabled, "Nach der Sprachwahl darf man die Fabrik nicht sehen")
	w.me:SetAttribute("Film", "lang")
	w.vor(20)
	assert(#w.warnungen == 0, w.warnungen[1])
	assert(w.film.laeuft() and w.kamera.CameraType == "CameraType.Scriptable" and not w.screen.Enabled)
	assert(w.kamera.CFrame.Position.Z > 2900, "Die Kamera ist nicht in der Kulisse")
	w.vor(35)
	assert(
		(w.kamera.CFrame.Position - r.Vector3.new(-2.5, 4.5, 21)).Magnitude < 4,
		"Am Ende muss man aus den eigenen Augen sehen"
	)
	w.vor(12)
	assert(#w.gesendet == 1 and w.gesendet[1][1] == "FilmFertig" and #w.warnungen == 0, w.warnungen[1])
	assert((w.toene or 0) >= (mitTon and 2 or 1), "Ton oder Filmmusik fehlt")
	w.frei("ganzer Film")
end
-- Externer Modellimport hängt länger als selbst die Serverfrist: Das darf
-- weder den Introfilm noch den Skip blockieren, und nachher bleibt nichts hängen.
for _, skip in { false, true } do
	local w = handy({ ladeFigur = 120, film = true })
	w.waehle()
	w.me:SetAttribute("Film", "lang")
	w.vor(9)
	assert(
		w.film.laeuft() and w.kamera.CameraType == "CameraType.Scriptable",
		"Ein einziges Modell blockiert das ganze Intro"
	)
	assert(w.kamera.CFrame.Position.Z > 2900, "Erstes Bild fehlt bei langsamem Modellimport")
	if skip then
		w.knopf()
		w.vor(4)
	else
		w.vor(60)
	end
	assert(#w.gesendet == 1 and #w.warnungen == 0, "FilmFertig fehlt, weil das Modell noch lädt")
	w.frei("langsamer Modellimport")
	w.vor(125)
	assert(#w.gesendet == 1)
	w.frei("verspätet geladenes Modell")
end
-- Überspringen, und danach kommt ein Film nach dem anderen
do
	local w = handy({})
	w.waehle()
	w.me:SetAttribute("Film", "lang")
	w.vor(3)
	w.knopf()
	w.vor(4)
	assert(#w.gesendet == 1)
	w.frei("übersprungen")
	w.map:SetAttribute("Phase", "Sieg")
	w.vor(5)
	assert(w.film.laeuft(), "Kein Schlussbild")
	w.vor(8)
	w.frei("Schlussbild")
	w.map:SetAttribute("Phase", "Ankommen")
	w.map:SetAttribute("Phase", "Sieg")
	w.vor(3)
	w.me:SetAttribute("Film", "kurz") -- mitten ins Schlussbild
	w.vor(1)
	assert(w.film.laeuft())
	w.vor(12)
	assert(#w.gesendet == 2)
	w.frei("kurz nach Schlussbild")
end
-- Der Server gibt mitten im Film frei
do
	local w = handy({})
	w.waehle()
	w.me:SetAttribute("Film", "lang")
	w.vor(10)
	w.me:SetAttribute("Film", "aus")
	w.vor(4)
	w.frei("Server bricht ab")
end
-- Fehler im Film, keine Spielfigur, Server schweigt
for wann, o in
	{ Fehler = { kaputt = 12 }, ["ohne Figur"] = { figur = false }, ["Server schweigt"] = { server = false } } :: any
do
	local w = handy(o)
	w.waehle()
	w.me:SetAttribute("Film", "lang")
	w.vor(95)
	assert(#w.gesendet == 1, wann)
	assert((#w.warnungen > 0) == (wann == "Fehler"), wann .. " " .. tostring(w.warnungen[1]))
	w.frei(wann)
end
-- Spät dazu gekommen oder keine Antwort vom Server: kein Film, nach kurzer Zeit freie Sicht
do
	local w = handy({})
	w.waehle()
	w.vor(10)
	w.kamera.CameraType, w.kamera.CameraSubject = "CameraType.Custom", w.me.Character.Humanoid
	w.frei("keine Antwort")
	w = handy({})
	w.me:SetAttribute("Film", "aus")
	w.waehle()
	w.vor(1)
	w.kamera.CameraType, w.kamera.CameraSubject = "CameraType.Custom", w.me.Character.Humanoid
	w.frei("Nachzügler")
end
print("Filmkamera: nach jedem Ausgang wieder frei (ganz, übersprungen, Abbruch, Fehler, ohne Figur, ohne Server).")
