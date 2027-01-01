-- Nacht 3 in der nachgebauten Roblox-Welt: echte Karte (ohne Deko), echter Server, auf Wunsch ein echtes Handy.
-- Ersetzt keinen Test in Roblox: Physik, Licht, Ton und Wegsuche der Spieler sind vereinfacht.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local handy = require("../kunststunde/handy")
local krakel = require("../kunststunde/krakel")
local Kunstwelt = require("../kunststunde/welt")
local V = r.Vector3.new
local M = { TAKT = 0.03 }
local modell
local function karte()
	modell = modell or r.deserializeModel(fs.readFile("karte/Nachsitzen.rbxm"))[1]
	return modell
end
M.karte = karte

-- Was die Attrappe für die Filme nicht kann: Modelle als Ganzes bewegen, Gelenke ausrechnen, Signale für Eigenschaften
local LICHT = { PointLight = true, SpotLight = true, SurfaceLight = true }
local function erweitere(welt, s)
	local art = getmetatable(welt.workspace)
	local lies, schreib = art.__index, art.__newindex
	local signale = setmetatable({}, { __mode = "k" })
	local EIGENE = {}
	function EIGENE.IsA(o, name)
		local k = rawget(o, "werte").ClassName
		return k == name or name == "BasePart" and k == "Part" or name == "Light" and LICHT[k] == true
	end
	function EIGENE.PivotTo(m, cf)
		local kern = m.PrimaryPart or m
		local weg = cf * kern.CFrame:Inverse()
		kern.CFrame = cf
		if m:FindFirstChild("Humanoid") or kern == m then
			return
		end
		for _, p in m:GetDescendants() do
			if p ~= kern and p:IsA("BasePart") then
				p.CFrame = weg * p.CFrame
			end
		end
	end
	function EIGENE.ScaleTo(m, mass)
		local k = mass / m:GetScale()
		m.Massstab = mass
		for _, o in m:GetDescendants() do
			if o.ClassName == "Bone" then
				o.CFrame = o.CFrame.Rotation + o.CFrame.Position * k
			end
		end
	end
	function EIGENE.ScreenPointToRay(k, x, y)
		local b = k.ViewportSize
		local tief = b.Y / 2 / math.tan(math.rad(k.FieldOfView / 2))
		return { Origin = k.CFrame.Position, Direction = (k.CFrame.Rotation * V(x - b.X / 2, b.Y / 2 - y, -tief)).Unit }
	end
	function EIGENE.GetBoundingBox(m)
		return m:GetPivot(), V(4, 5, 2)
	end
	function EIGENE.GetPropertyChangedSignal(o, name)
		signale[o] = signale[o] or {}
		signale[o][name] = signale[o][name] or handy.signal(welt)
		return signale[o][name]
	end
	art.__index = function(o, name)
		if EIGENE[name] then
			return EIGENE[name]
		elseif name == "WorldCFrame" and o.ClassName == "Bone" then
			local p = o.Parent
			return (p.ClassName == "Bone" and p.WorldCFrame or p.CFrame) * o.CFrame
		end
		return lies(o, name)
	end
	art.__newindex = function(o, name, wert)
		local alt = signale[o] and signale[o][name] and o[name]
		schreib(o, name, wert)
		if alt and alt ~= wert then
			signale[o][name].feuere()
		end
		if name == "Parent" and wert and s.map and wert:IsDescendantOf(s.map) then
			s.map.DescendantAdded.feuere(o)
			for _, k in o:GetDescendants() do
				s.map.DescendantAdded.feuere(k)
			end
		end
	end
end

-- o.handy: Der erste Spieler bekommt ein Handy. o.sprache, o.saat, o.film = false: Film sofort überspringen
function M.neu(namen, o)
	o = o or {}
	local h = handy.neu(o.sprache or "de")
	local welt = h.welt
	local s = { welt = welt, h = h, leute = {}, verlauf = {} }
	local dienste = welt.dienste
	dienste.UserInputService.TouchTap = handy.signal(welt)
	dienste.UserInputService.InputBegan = dienste.UserInputService.InputBegan or handy.signal(welt)
	dienste.CollectionService.HasTag = function(_, ding, tag)
		return ding:HasTag(tag)
	end
	dienste.CollectionService.AddTag = function(_, ding, tag)
		ding:AddTag(tag)
	end
	dienste.CollectionService.RemoveTag = function(_, ding, tag)
		ding.tags[tag] = nil
	end
	dienste.Players.FindFirstChild = function(_, name)
		for _, p in dienste.Players:GetPlayers() do
			if p.Name == name then
				return p
			end
		end
		return nil
	end
	local terrain = welt.neu("Terrain", { Name = "Terrain" })
	terrain.Parent = welt.workspace

	erweitere(welt, s)

	-- Nur was benutzt wird: Dinge der Schule, die große Tafel, die Kreidewelt
	local neu = {}
	local function kopiere(echt, eltern)
		local werte = { Name = echt.Name }
		if echt:IsA("BasePart") then
			for _, n in { "CFrame", "Size", "Color", "Material", "Transparency", "CanCollide", "CastShadow" } do
				werte[n] = echt[n]
			end
		elseif echt:IsA("Light") then
			werte.Enabled = echt.Enabled
			if o.voll then
				werte.Brightness, werte.Range, werte.Color = echt.Brightness, echt.Range, echt.Color
				if echt.ClassName == "SpotLight" then
					werte.Angle, werte.Face = echt.Angle, echt.Face
				end
			end
		end
		if echt.ClassName == "Part" then
			werte.Shape = echt.Shape
		elseif echt.ClassName == "SurfaceGui" then
			werte.Face, werte.Enabled = echt.Face, echt.Enabled
		elseif echt.ClassName == "TextLabel" then
			werte.Text, werte.TextColor3 = echt.Text, echt.TextColor3
		end
		local n = welt.neu(echt:IsA("BasePart") and "Part" or echt.ClassName, werte, echt:GetTags())
		for name, wert in echt:GetAttributes() do
			n:SetAttribute(name, wert)
		end
		n.Parent = eltern
		neu[echt] = n
		return n
	end
	local function ganz(echt, eltern)
		local n = kopiere(echt, eltern)
		for _, k in echt:GetChildren() do
			ganz(k, n)
		end
		if echt:IsA("Model") and echt.PrimaryPart then
			n.PrimaryPart = neu[echt.PrimaryPart]
		end
		return n
	end
	local wurzel = welt.neu("Model", { Name = "Nachsitzen" })
	wurzel.DescendantAdded = handy.signal(welt)
	wurzel.Parent = welt.workspace
	s.map = wurzel
	for _, raum in karte():GetChildren() do
		local n = kopiere(raum, s.map)
		if raum.Name == "Kreidewelt" or o.voll then
			for _, k in raum:GetChildren() do
				ganz(k, n)
			end
			continue
		end
		local fertig = {}
		for _, ding in raum:GetDescendants() do
			if (ding:HasTag("Ding") or ding:HasTag("Lampe")) and not fertig[ding.Parent] then
				fertig[ding.Parent] = true
				if ding.Parent == raum then
					ganz(ding, n)
				else
					ganz(ding.Parent, n)
				end
			elseif ding.Name == "Tafel" and ding.Parent == raum then
				ganz(ding, n)
			end
		end
	end
	for i, name in namen do
		local p = welt.spieler(name, -57.5 + i * 4, 27.5)
		p:SetAttribute("Sprache", o.sprache or "de")
		table.insert(s.leute, p)
	end
	local saat = o.saat or 7
	s.spiel = welt.lade("src/server/Nachsitzen/Spiel").start(s.map, function(n)
		saat = (saat * 1103515245 + 12345) % 2147483648
		return math.floor(saat / 65536) % n + 1
	end)
	s.Zahlen = welt.lade("src/shared/Nachsitzen/Zahlen")
	s.Weg = welt.lade("src/shared/Nachsitzen/Weg")
	s.Kunst = welt.lade("src/shared/Kunststunde/Zahlen")
	local remote = welt.shared.Nachsitzen
	s.remote = remote
	for i, p in s.leute do
		if not (o.handy and i == 1) then
			remote.OnServerEvent.feuere(p, "Da")
		end
	end

	-- Startet das Handy des ersten Spielers mit den echten Dateien
	function s.client()
		local me = s.leute[1]
		dienste.Players.LocalPlayer = me
		h.gui.Parent = me
		me.LocaleId = o.sprache == "fr" and "fr-fr" or "de-de"
		me.CameraMode = r.Enum.CameraMode.LockFirstPerson
		local kamera = welt.workspace.CurrentCamera
		kamera.CameraType, kamera.ViewportSize = r.Enum.CameraType.Custom, r.Vector2.new(844, 390)
		kamera.Focus = r.CFrame.new()
		-- FilmNachsitzen/init.luau ist ein Ordner mit Skript, das kennt die Attrappe nicht
		local film = "src/client/FilmNachsitzen"
		for _, name in { "Tafel", "Figur", "Spuren", "Anzeige", "RundeSpiel" } do
			welt.objekte[`{film}/init/{name}`] = function()
				return `{film}/{name}`
			end
		end
		welt.ersetze(film, welt.lade(film .. "/init"))
		s.handy = welt.lade("src/client/Nachsitzen/Spiel").start(s.map)
		h.groesse(844, 390)
	end
	function s.ausgeben(datei)
		Kunstwelt.ausgeben(s, datei)
	end

	local gelesen, geliefert, takte = 0, 0, 0
	function s.laufe(dauer, jeder)
		return welt.laufe(dauer, function()
			while gelesen < #welt.befehle do
				gelesen += 1
				local b = welt.befehle[gelesen]
				remote.OnServerEvent.feuere(s.leute[1], b.name, b.wert)
			end
			while geliefert < #welt.gesendet do
				geliefert += 1
				local g = welt.gesendet[geliefert]
				if o.handy and (g.p == nil or g.p == s.leute[1]) then
					remote.OnClientEvent.feuere(g.name, g.daten)
				end
			end
			-- Das Handy zeigt jeden zweiten Takt ein Bild, also etwa 17 in der Sekunde. Das spart Rechenzeit
			takte += 1
			if o.handy and takte % 2 == 0 then
				dienste.RunService.RenderStepped.feuere(2 * M.TAKT)
			end
			return jeder and jeder()
		end)
	end
	local waende = {}
	for _, k in s.map.Kreidewelt:GetChildren() do
		if k.Name == "Kante" or k.Name == "Strafkante" or k.Name == "Ende" then
			table.insert(waende, k)
		end
	end
	function s.a(name)
		return s.map:GetAttribute(name)
	end
	function s.ort(p)
		return p.Character.PrimaryPart.Position
	end
	function s.setze(p, ort, blick)
		p.Character.PrimaryPart.CFrame = r.CFrame.lookAt(ort, ort + blick)
	end
	function s.fest(p)
		return p.Character.PrimaryPart.Anchored == true
	end
	-- Ein Schritt mit 13 Studs pro Sekunde zu x, z (y: Ziel­höhe der Füße). Liefert true, wenn er da ist
	function s.schritt(p, x, z, y)
		local ort = s.ort(p)
		local weg = V(x - ort.X, 0, z - ort.Z)
		if s.fest(p) then
			return false
		end
		if weg.Magnitude < 0.3 then
			return true
		end
		local neuer = ort + weg.Unit * math.min(weg.Magnitude, 13 * M.TAKT)
		if y then -- Treppe: Die Höhe steigt mit
			local u = math.min(1, 13 * M.TAKT / weg.Magnitude)
			neuer = V(neuer.X, ort.Y + (y + 3 - ort.Y) * u, neuer.Z)
		end
		-- Feste Wände in der Kreidewelt
		for _, k in ort.Y < -50 and waende or {} do
			if k.CanCollide then
				local q = k.Position
				if
					math.abs(ort.Y - q.Y) < 12
					and math.abs(neuer.X - q.X) < k.Size.X / 2 + 0.7
					and math.abs(neuer.X - q.X) < math.abs(ort.X - q.X)
				then
					return true -- steht davor
				end
			end
		end
		s.setze(p, neuer, weg.Unit)
		p.Character.PrimaryPart.AssemblyLinearVelocity = weg.Unit * 13
		return false
	end
	function s.gehe(p, punkte, bis)
		for _, q in punkte do
			local seit = welt.zeit
			while not s.schritt(p, q[1], q[2], q[3]) do
				if s.laufe(M.TAKT) or bis and bis() then
					return false
				end
				if welt.zeit - seit > 90 then
					error(`{p.Name} kommt nicht nach {q[1]}, {q[2]}: {s.ort(p)}, {s.a("Phase")}`)
				end
			end
		end
		return true
	end
	function s.druecke(knopf, p)
		if knopf.Enabled then
			knopf.Triggered.feuere(p)
		end
	end
	local nr = 0
	local Stift = welt.lade("src/shared/Kunststunde/Stift")
	-- Schickt eine krakelige Zeichnung wie das Handy. Liefert sofort die Antwort des Servers
	function s.sende(p, form)
		nr += 1
		local vor = #welt.gesendet
		remote.OnServerEvent.feuere(p, "Malen", Stift.packe(krakel.male(form, nr % 20 + 1), 800, 400))
		for i = #welt.gesendet, vor + 1, -1 do
			local g = welt.gesendet[i]
			if g.name == "Ergebnis" and g.p == p then
				return g.daten
			end
		end
		return nil
	end
	function s.male(p, form)
		s.laufe(1.5)
		return s.sende(p, form)
	end
	function s.tafel(k)
		return k == nil and s.map["Klassenzimmer 1a"].Tafel
			or k == 0 and s.map.Kreidewelt.Straftafel
			or s.map.Rolltafeln[tostring(k)].Platte
	end
	function s.warteAuf(phase, hoechstens)
		s.laufe(hoechstens or 60, function()
			return s.a("Phase") == phase
		end)
		assert(s.a("Phase") == phase, `Phase {s.a("Phase")} statt {phase}`)
	end
	-- Wie ein Mensch sieht: Ist das Bild an der Tafel vollständig?
	local Bilder = welt.lade("src/shared/Nachsitzen/Bilder")
	function s.bildfalsch(k)
		local m = s.map.Mathebilder[tostring(k)]
		local art = m:GetAttribute("Art")
		local summe, soll = 0, 0
		for _, t in m:GetChildren() do
			if tonumber(t.Name) then
				summe += t.Size.X - 0.11 * 0.8
			end
		end
		for _, l in Bilder.linien(art, 2.9, 3.8) do
			for i = 2, #l do
				soll += math.sqrt((l[i][1] - l[i - 1][1]) ^ 2 + (l[i][2] - l[i - 1][2]) ^ 2)
			end
		end
		return summe < soll * 0.95, art
	end
	s.Ablauf = welt.lade("src/shared/Kunststunde/Ablauf")
	return s
end
return M
