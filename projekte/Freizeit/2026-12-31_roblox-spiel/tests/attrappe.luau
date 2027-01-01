-- Eine kleine nachgebaute Roblox-Welt mit eigener Uhr. Damit laufen die echten Server-Dateien im Test,
-- viel schneller als in Wirklichkeit. Sie ersetzt keinen Test in Roblox: Physik, Wände und Wegsuche sind vereinfacht.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local M = {}
-- Dateien lesen hält die künstliche Uhr an. Wer das nicht brauchen kann, liest vorher mit M.vorlesen
local quelltext = {}
local function lies(datei)
	quelltext[datei] = quelltext[datei] or fs.readFile(datei)
	return quelltext[datei]
end
function M.vorlesen(ordner)
	for _, name in fs.readDir(ordner) do
		local pfad = ordner .. "/" .. name
		if fs.isDir(pfad) then
			M.vorlesen(pfad)
		elseif string.match(name, "%.luau$") then
			lies(pfad)
		end
	end
end
function M.neu()
	local welt = { zeit = 0, blockiert = nil, gesendet = {}, befehle = {}, toene = {}, bildschritte = {} }
	local warteliste = {}
	local function starte(faden, ...)
		local ok, fehler = coroutine.resume(faden, ...)
		if not ok then
			error(tostring(fehler) .. "\n" .. debug.traceback(faden), 0)
		end
	end
	local task = {}
	function task.wait(dauer)
		local seit = welt.zeit
		table.insert(warteliste, { welt.zeit + math.max(dauer or 0, 0.03), coroutine.running() })
		coroutine.yield()
		return welt.zeit - seit
	end
	function task.spawn(f, ...)
		starte(coroutine.create(f), ...)
	end
	function task.delay(dauer, f, ...)
		local werte = table.pack(...)
		task.spawn(function()
			task.wait(dauer)
			f(table.unpack(werte, 1, werte.n))
		end)
	end
	task.defer = function(f)
		task.delay(0, f)
	end

	-- Nachgebaute Objekte
	local alle = {}
	local function signal()
		local s = { hoerer = {} }
		function s.Connect(_, f)
			table.insert(s.hoerer, f)
			return {
				Disconnect = function()
					table.remove(s.hoerer, table.find(s.hoerer, f))
				end,
			}
		end
		s.Once = s.Connect
		function s.feuere(...)
			for _, f in table.clone(s.hoerer) do
				task.spawn(f, ...)
			end
		end
		return s
	end
	welt.signal = signal
	local METHODEN = {}
	local klasse = {}
	klasse.__index = function(o, name)
		if METHODEN[name] then
			return METHODEN[name]
		end
		local werte = rawget(o, "werte")
		if name == "Position" and werte.CFrame then
			return werte.CFrame.Position
		elseif name == "Parent" then
			return rawget(o, "eltern")
		elseif werte[name] ~= nil then
			return werte[name]
		end
		for _, kind in rawget(o, "kinder") do
			if kind.Name == name then
				return kind
			end
		end
		-- Nie gesetzt: der Startwert, den Roblox vorgibt
		local echt = rawget(o, "echt")
		if echt and name ~= "PrimaryPart" then
			local ok, wert = pcall(function()
				return echt[name]
			end)
			return ok and wert or nil
		end
		return nil
	end
	-- Von Skripten erzeugte Objekte prüfen ihre Eigenschaften an einem echten Roblox-Objekt:
	-- Tippfehler und falsche Werte fallen so auf. Diese hier kennt die Prüfung nicht:
	local UNGEPRUEFT = {
		Parent = true,
		CFrame = true,
		WorldPosition = true,
		AssemblyLinearVelocity = true,
		AssemblyAngularVelocity = true,
		PrimaryPart = true,
		LocalTransparencyModifier = true,
		Transform = true,
	}
	klasse.__newindex = function(o, name, wert)
		local echt = rawget(o, "echt")
		if echt and not UNGEPRUEFT[name] and type(wert) ~= "table" then
			local ok, fehler = pcall(function()
				echt[name] = wert
			end)
			assert(ok, `{o.ClassName}.{name} = {wert}: {fehler}`)
		end
		if name == "Parent" then
			local alt = rawget(o, "eltern")
			if alt then
				table.remove(alt.kinder, table.find(alt.kinder, o))
			end
			rawset(o, "eltern", wert)
			if wert then
				table.insert(wert.kinder, o)
			end
		elseif name == "Position" and typeof(wert) == "Vector3" then
			o.werte.CFrame = r.CFrame.new(wert)
		else
			o.werte[name] = wert
		end
	end
	function welt.neu(art, werte, tags)
		local o = setmetatable(
			{ werte = { ClassName = art, Name = art }, attribute = {}, tags = {}, kinder = {}, signale = {} },
			klasse
		)
		for k, v in werte or {} do
			o[k] = v
		end
		for _, tag in tags or {} do
			o.tags[tag] = true
		end
		if art == "Part" and o.werte.Transparency == nil then
			o.werte.Transparency, o.werte.Anchored = 0, false
		end
		if art == "Part" then
			o.werte.CFrame = o.werte.CFrame or r.CFrame.new()
			o.werte.Size = o.werte.Size or r.Vector3.one
		end
		if art == "RemoteEvent" then
			o.OnServerEvent = signal()
			o.OnClientEvent = signal()
		elseif art == "ProximityPrompt" then
			o.Triggered = signal()
			o.PromptButtonHoldBegan, o.PromptButtonHoldEnded = signal(), signal()
			o.Enabled = true
		end
		alle[o] = true
		return o
	end
	local function erzeuge(art)
		local o = welt.neu(art)
		rawset(o, "echt", r.Instance.new(art))
		if art == "Part" then
			o.CFrame = r.CFrame.identity or r.CFrame.new()
		end
		if art == "TextButton" then
			o.werte.InputBegan = signal()
			o.werte.Activated = signal()
		end
		return o
	end
	function METHODEN.GetAttribute(o, name)
		return o.attribute[name]
	end
	function METHODEN.SetAttribute(o, name, wert)
		local alt = o.attribute[name]
		o.attribute[name] = wert
		if alt ~= wert and o.signale[name] then
			o.signale[name].feuere()
		end
	end
	function METHODEN.AddTag(o, tag)
		o.tags[tag] = true
	end
	function METHODEN.HasTag(o, tag)
		return o.tags[tag] == true
	end
	function METHODEN.ClearAllChildren(o)
		for _, kind in table.clone(o.kinder) do
			kind:Destroy()
		end
	end
	function METHODEN.GetScale(o)
		return o.werte.Massstab or 1
	end
	function METHODEN.ScaleTo(o, wert)
		o.werte.Massstab = wert
	end
	function METHODEN.IsA(o, art)
		return o.ClassName == art or art == "BasePart" and o.ClassName == "Part"
	end
	function METHODEN.GetChildren(o)
		return table.clone(o.kinder)
	end
	function METHODEN.GetDescendants(o)
		local liste = {}
		local function tief(x)
			for _, kind in x.kinder do
				table.insert(liste, kind)
				tief(kind)
			end
		end
		tief(o)
		return liste
	end
	function METHODEN.FindFirstChild(o, name)
		for _, kind in o.kinder do
			if kind.Name == name then
				return kind
			end
		end
		return nil
	end
	function METHODEN.FindFirstChildOfClass(o, art)
		for _, kind in o.kinder do
			if kind.ClassName == art then
				return kind
			end
		end
		return nil
	end
	function METHODEN.WaitForChild(o, name)
		return o[name] or error(`{o.Name} hat kein {name}`)
	end
	function METHODEN.GetAttributeChangedSignal(o, name)
		o.signale[name] = o.signale[name] or signal()
		return o.signale[name]
	end
	function METHODEN.GetTags(o)
		local liste = {}
		for tag in o.tags do
			table.insert(liste, tag)
		end
		return liste
	end
	function METHODEN.GetPivot(o)
		return (o.PrimaryPart or o).CFrame
	end
	function METHODEN.IsDescendantOf(o, ahne)
		while o do
			if o == ahne then
				return true
			end
			o = o.Parent
		end
		return false
	end
	function METHODEN.Emit() end
	function METHODEN.SetTeleportData(o, daten)
		o.werte.Daten = daten
	end
	function METHODEN.Play(o)
		o.werte.IsPlaying = true
		table.insert(welt.toene, o.SoundId)
	end
	function METHODEN.Stop(o)
		o.werte.IsPlaying = false
	end
	function METHODEN.WorldToViewportPoint()
		return r.Vector3.zero, false
	end
	function METHODEN.FireServer(_, name, wert)
		table.insert(welt.befehle, { zeit = welt.zeit, name = name, wert = wert })
	end
	function METHODEN.Destroy(o)
		for _, kind in table.clone(o.kinder) do
			kind:Destroy()
		end
		o.Parent = nil
		alle[o] = nil
	end
	function METHODEN.PivotTo(o, cf)
		(o.PrimaryPart or o).CFrame = cf
	end
	function METHODEN.Clone(o)
		local neu = welt.neu(o.ClassName, table.clone(o.werte), o:GetTags())
		for name, wert in o.attribute do
			neu.attribute[name] = wert
		end
		for _, kind in o.kinder do
			local k: any = kind:Clone()
			k.Parent = neu
			if o.werte.PrimaryPart == kind then
				neu.PrimaryPart = k
			end
		end
		return neu
	end
	function METHODEN.SetNetworkOwner() end
	function METHODEN.ApplyImpulse() end
	function METHODEN.GetMass()
		return 1
	end
	function METHODEN.MoveTo(o, ziel)
		o.werte.Laufziel = ziel
	end
	function METHODEN.FireAllClients(_, name, daten)
		table.insert(welt.gesendet, { zeit = welt.zeit, name = name, daten = daten })
	end
	function METHODEN.FireClient(_, p, name, daten)
		table.insert(welt.gesendet, { zeit = welt.zeit, name = name, daten = daten, p = p })
	end

	local spieler = {}
	local shared = welt.neu("ReplicatedStorage")
	local dienste = {
		Players = {
			GetPlayers = function()
				return table.clone(spieler)
			end,
		},
		ReplicatedStorage = shared,
		ServerStorage = welt.neu("ServerStorage"),
		CollectionService = {
			GetTagged = function(_, tag)
				local liste = {}
				for o in alle do
					if o.tags[tag] and o.eltern then
						table.insert(liste, o)
					end
				end
				return liste
			end,
		},
		Debris = {
			AddItem = function(_, ding, dauer)
				task.delay(dauer, function()
					ding:Destroy()
				end)
			end,
		},
		SoundService = welt.neu("SoundService"),
		Lighting = welt.neu("Lighting"),
		TweenService = {
			Create = function(_, ding, _, ziel)
				return {
					Play = function()
						for name, wert in ziel do
							ding[name] = wert
						end
					end,
				}
			end,
		},
		UserInputService = { TouchEnabled = true, MouseEnabled = false, InputEnded = signal() },
		ProximityPromptService = { PromptShown = signal(), PromptHidden = signal() },
		ContextActionService = {
			BindAction = function(_, name, f)
				welt.tasten[name] = f
			end,
			UnbindAction = function(_, name)
				welt.tasten[name] = nil
			end,
		},
		RunService = {
			RenderStepped = signal(),
			Heartbeat = signal(),
			BindToRenderStep = function(_, name, _, f)
				welt.bildschritte[name] = f
			end,
		},
		TeleportService = {
			GetArrivingTeleportGui = function()
				return nil
			end,
			SetTeleportGui = function(_, gui)
				welt.reisebild = gui
			end,
		},
		PathfindingService = {
			CreatePath = function()
				local weg = { Status = "ok" }
				function weg.ComputeAsync(_, von, nach)
					weg.punkte = { { Position = von }, { Position = nach } }
				end
				function weg.GetWaypoints()
					return weg.punkte
				end
				return weg
			end,
		},
	}
	welt.dienste, welt.tasten = dienste, {}
	local workspace = welt.neu("Workspace")
	workspace.werte.Raycast = nil
	METHODEN.Raycast = function(_, von, richtung)
		if richtung.X == 0 and richtung.Z == 0 and richtung.Y < 0 then
			-- überall ist Boden
			return von.Y + richtung.Y <= 0 and { Position = r.Vector3.new(von.X, 0, von.Z) } or nil
		end
		return welt.blockiert and welt.blockiert(von, richtung) or nil
	end
	METHODEN.Spherecast = function(_, von, _, richtung)
		return welt.blockiert and welt.blockiert(von, richtung) or nil
	end
	workspace.Gravity = 196.2
	METHODEN.GetServerTimeNow = function()
		return welt.zeit
	end
	welt.workspace, welt.shared, welt.lager = workspace, shared, dienste.ServerStorage

	-- Module laden: script.Parent.X und Shared.X werden zu Dateien
	local geladen = {}
	welt.objekte = {} -- Pfad -> nachgebautes Objekt, wo ein Skript selbst gebraucht wird und nicht sein Inhalt
	local function pfad(ort)
		if welt.objekte[ort] then
			return welt.objekte[ort]
		end
		return setmetatable({}, {
			__index = function(_, name)
				if name == "WaitForChild" then
					return function(_, kind)
						return pfad(ort .. "/" .. kind)
					end
				elseif name == "Parent" then
					return pfad(string.match(ort, "^(.*)/[^/]+$"))
				end
				return pfad(ort .. "/" .. name)
			end,
			__call = function()
				return ort
			end,
		})
	end
	shared.werte.Shared = pfad("src/shared")
	local umgebung = {}
	local function lade(ort)
		if ort == "src/shared/Config" then
			ort = "src/shared/Level/Fabrik"
		end
		if geladen[ort] == nil then
			local env = table.clone(umgebung)
			env.script = pfad((string.gsub(ort, "/init%.%a+$", "")))
			geladen[ort] = luau.load(lies(ort .. ".luau"), { debugName = ort, environment = env })()
		end
		return geladen[ort]
	end
	umgebung = {
		game = setmetatable({
			GetService = function(_, name)
				return assert(dienste[name], name)
			end,
		}, { __index = dienste }),
		workspace = workspace,
		task = task,
		os = {
			clock = function()
				return welt.zeit
			end,
		},
		require = function(ort)
			return lade(ort())
		end,
		Instance = { new = erzeuge },
		Vector3 = r.Vector3,
		Vector2 = r.Vector2,
		CFrame = r.CFrame,
		Color3 = r.Color3,
		UDim = r.UDim,
		UDim2 = r.UDim2,
		ColorSequence = r.ColorSequence,
		NumberSequence = r.NumberSequence,
		NumberSequenceKeypoint = r.NumberSequenceKeypoint,
		NumberRange = r.NumberRange,
		TweenInfo = { new = function() end },
		PhysicalProperties = r.PhysicalProperties,
		RaycastParams = {
			new = function()
				return {}
			end,
		},
		Enum = setmetatable({}, {
			__index = function(_, art)
				if art == "PathStatus" then
					return { Success = "ok" }
				end
				return (r.Enum :: any)[art]
			end,
		}),
		typeof = function(x)
			return typeof(x)
		end,
	}
	welt.lade = lade
	-- Setzt für eine Datei einen einfachen Ersatz ein, den der Test selbst schreibt
	function welt.ersetze(ort, modul)
		geladen[ort] = modul
	end
	welt.task = task

	-- Spieler und Alan
	function welt.spieler(name, x, z)
		local figur = welt.neu("Model", { Name = name })
		local wurzel = welt.neu("Part", {
			Name = "HumanoidRootPart",
			CFrame = r.CFrame.new(x, 3, z),
			AssemblyLinearVelocity = r.Vector3.zero,
		})
		wurzel.Parent = figur
		welt.neu("Humanoid", { Health = 100 }).Parent = figur
		figur.PrimaryPart = wurzel
		figur.Parent = workspace
		local p = welt.neu("Player", { Name = name, Character = figur })
		p.Parent = dienste.ServerStorage
		p.attribute.Tempo = "Schritt"
		table.insert(spieler, p)
		return p
	end
	-- Verlässt das Spiel
	function welt.geht(p)
		table.remove(spieler, table.find(spieler, p))
		p.Character:Destroy()
		p.Parent = nil
	end
	function welt.alanVorlage()
		local ordner = welt.neu("Folder", { Name = "Monster" })
		local alan = welt.neu("Model", { Name = "ChocoAlan" })
		local wurzel = welt.neu("Part", {
			Name = "HumanoidRootPart",
			CFrame = r.CFrame.new(0, 3, 0),
			AssemblyLinearVelocity = r.Vector3.zero,
		})
		wurzel.Parent = alan
		welt.neu("Humanoid", { WalkSpeed = 0 }).Parent = alan
		alan.PrimaryPart = wurzel
		alan.Parent = ordner
		ordner.Parent = dienste.ServerStorage
	end
	-- Läuft die Uhr weiter. jeder: Funktion für jeden Schritt, true bricht ab
	function welt.laufe(dauer, jeder)
		local ende = welt.zeit + dauer
		while welt.zeit < ende do
			welt.zeit += 0.03
			for _, o in workspace.kinder do
				local hum = o.Humanoid
				local ziel = hum and hum.werte.Laufziel
				if ziel then
					local wurzel = o.PrimaryPart
					local weg = (ziel - wurzel.Position) * r.Vector3.new(1, 0, 1)
					local schritt = math.min(weg.Magnitude, hum.WalkSpeed * 0.03)
					if schritt > 0.001 then
						local neu = wurzel.Position + weg.Unit * schritt
						wurzel.CFrame = r.CFrame.new(neu, neu + weg.Unit)
					end
				end
			end
			local faellig = {}
			for i = #warteliste, 1, -1 do
				if warteliste[i][1] <= welt.zeit then
					table.insert(faellig, table.remove(warteliste, i))
				end
			end
			for _, w in faellig do
				starte(w[2])
			end
			if jeder and jeder() then
				return true
			end
		end
		return false
	end
	return welt
end
return M
