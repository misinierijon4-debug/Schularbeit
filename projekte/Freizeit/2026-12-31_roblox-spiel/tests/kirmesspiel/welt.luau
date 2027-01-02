-- Hasans Kirmes in der nachgebauten Roblox-Welt: echte Karte, echter Server, auf Wunsch ein echtes Handy (o.handy).
-- Ersetzt keinen Test in Roblox: Wände, Physik, Licht und Ton sind vereinfacht. Hasan ist hier die Ersatzfigur.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local handy = require("../kunststunde/handy")
local V = r.Vector3.new
local M = {}
local modell
local TEIL = { "CFrame", "Size", "Color", "Material", "Transparency", "CanCollide", "CanQuery", "CastShadow", "Shape" }

-- Kleiner Zufall mit Startzahl, damit jeder Lauf wiederholbar ist
function M.zufall(saat)
	local x = (saat * 7919 + 104729) % 2147483647
	return function()
		x = (x * 48271) % 2147483647
		return x / 2147483647
	end
end

function M.neu(namen, o)
	o = o or {}
	local h = handy.neu(o.sprache or "de")
	local welt = h.welt
	local s = { welt = welt, h = h, leute = {}, geschafft = {} }
	local dienste = welt.dienste
	local Spieler = dienste.Players
	Spieler.PlayerAdded, Spieler.PlayerRemoving = welt.signal(), welt.signal()
	dienste.RunService.PreSimulation = welt.signal()
	welt.task.defer = function(f, ...) -- die Attrappe vergisst sonst die Werte
		welt.task.delay(0, f, ...)
	end
	dienste.InsertService = welt.neu("InsertService")
	for _, name in { "InputBegan", "InputChanged", "InputEnded" } do
		dienste.UserInputService[name] = welt.signal()
	end
	Spieler.FindFirstChild = function(_, name)
		for _, p in Spieler.GetPlayers() do
			if p.Name == name then
				return p
			end
		end
		return nil
	end
	welt.neu("Terrain", { Name = "Terrain" }).Parent = welt.workspace

	-- Was die Attrappe anders macht als Roblox: Modelle bewegen, Attribute mitkopieren, tief suchen
	local art = getmetatable(welt.workspace)
	local alt = art.__index
	local function ruhe(m)
		if m.ClassName ~= "Model" then
			return m
		end
		local haupt = rawget(m, "werte").PrimaryPart
		if haupt then
			return haupt
		end
		for _, teil in m:GetDescendants() do
			if teil:IsA("BasePart") then
				return teil
			end
		end
		return nil
	end
	local neu = {}
	function neu.GetPivot(m)
		return ruhe(m).CFrame
	end
	function neu.PivotTo(m, cf)
		if m.ClassName ~= "Model" then
			m.CFrame = cf
			return
		end
		local weg = cf * ruhe(m).CFrame:Inverse()
		for _, teil in m:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.CFrame = weg * teil.CFrame
			end
		end
	end
	function neu.Clone(x)
		local k = welt.neu(x.ClassName, table.clone(rawget(x, "werte")), x:GetTags())
		for name, wert in rawget(x, "attribute") do
			k:SetAttribute(name, wert)
		end
		for _, kind in x:GetChildren() do
			local c = kind:Clone()
			c.Parent = k
			if rawget(x, "werte").PrimaryPart == kind then
				k.PrimaryPart = c
			end
		end
		return k
	end
	function neu.FindFirstChild(x, name, tief)
		for _, kind in tief and x:GetDescendants() or x:GetChildren() do
			if kind.Name == name then
				return kind
			end
		end
		return nil
	end
	function neu.GetBoundingBox(m)
		return ruhe(m).CFrame, V(4, 5, 2)
	end
	art.__index = function(ding, name)
		return neu[name] or alt(ding, name)
	end

	modell = modell or r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
	local function baue(echt, eltern)
		local klasse = echt.ClassName
		local werte = { Name = echt.Name }
		if echt:IsA("BasePart") then
			for _, n in TEIL do
				pcall(function()
					werte[n] = echt[n]
				end)
			end
			klasse = "Part"
		elseif echt:IsA("Light") then
			werte.Brightness, werte.Range, werte.Color, werte.Enabled =
				echt.Brightness, echt.Range, echt.Color, echt.Enabled
		elseif klasse == "TextLabel" then
			werte.Text, werte.TextColor3 = echt.Text, echt.TextColor3
		elseif klasse == "SurfaceGui" then
			werte.Face, werte.Enabled = echt.Face, true
		end
		local x = welt.neu(klasse, werte, echt:GetTags())
		for name, wert in echt:GetAttributes() do
			x:SetAttribute(name, wert)
		end
		for _, kind in echt:GetChildren() do
			local kindKopie = baue(kind, x)
			if echt:IsA("Model") and echt.PrimaryPart == kind then
				x.PrimaryPart = kindKopie
			end
		end
		x.Parent = eltern
		return x
	end
	s.karte = baue(modell, welt.workspace)
	s.karte.DescendantAdded = welt.signal()
	welt.lade("src/server/Kirmes/Figur").MODELL = 0 -- das 3D-Modell gibt es nur bei Roblox
	if not o.nacht then
		welt.lade("src/server/Kirmes/Buden").oeffne(s.karte)
	end

	function s.kommt(name)
		local p = welt.spieler(name, 0, 62 + #s.leute * 2)
		p.CharacterAdded = welt.signal()
		welt.neu("Part", { Name = "Head", Size = V(1.2, 1.2, 1.2), CFrame = r.CFrame.new(0, 4.5, 62) }).Parent =
			p.Character
		table.insert(s.leute, p)
		return p
	end
	for _, name in namen do
		s.kommt(name)
	end
	function s.geht(p)
		Spieler.PlayerRemoving.feuere(p)
		welt.geht(p)
		table.remove(s.leute, table.find(s.leute, p))
	end

	for _, name in { "Scooter", "Geist", "Rad", "Stopptanz" } do
		if not require("@lune/fs").isFile(`src/server/Kirmes/{name}.luau`) then
			welt.ersetze(`src/server/Kirmes/{name}`, {}) -- noch im Bau
		end
	end
	if o.nacht then -- wie im fertigen Spiel über src/server/Nacht/Kirmes.luau
		o.nacht(s)
		s.runde = {}
	else
		s.runde = welt.lade("src/server/Kirmes/Runde").start(s.karte, {
			Fahrten = o.ersatz and require("./spieler").fahrten(s) or nil,
			Stopptanz = o.ersatz and require("./spieler").tanz() or nil,
			fehlt = o.fehlt,
			geschafft = function(gut)
				table.insert(s.geschafft, gut)
			end,
		})
	end
	local remote = welt.shared.Kirmes
	s.remote = remote
	function s.sage(p, name, wert)
		remote.OnServerEvent.feuere(p, name, wert)
	end
	if o.handy then
		local me = s.leute[1]
		Spieler.LocalPlayer = me
		h.gui.Parent = me
		me:SetAttribute("Sprache", o.sprache or "de")
		welt.shared.Sprachwahl = welt.neu("RemoteEvent", { Name = "Sprachwahl" })
		welt.shared.Sprachwahl.Parent = welt.shared
		welt.workspace.CurrentCamera.Parent = welt.workspace
		welt.workspace.CurrentCamera.CameraType = r.Enum.CameraType.Custom -- merkt sich der Film
		local film = "src/client/FilmKirmes"
		for _, name in { "Buehne", "Runde" } do
			welt.ersetze(`{film}/init/{name}`, welt.lade(`{film}/{name}`))
		end
		welt.ersetze(film, welt.lade(film .. "/init"))
		if o.nacht then
			require("../attrappe").vorlesen("src")
			-- Sie wartet, bis die Karte vollständig ist
			welt.task.spawn(function()
				welt.lade("src/client/Nacht/Kirmes").start()
			end)
			welt.laufe(1)
		else
			welt.lade("src/client/Kirmes/Start").start(s.karte)
		end
		h.groesse(844, 390)
	end

	local gelesen, geliefert = 0, 0
	s.post = {} -- alles, was ein Spieler empfangen hat: { zeit, p, name, daten }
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
				table.insert(s.post, g)
				if o.handy and g.p == s.leute[1] then
					remote.OnClientEvent.feuere(g.name, g.daten)
				end
				if s.empfang then
					s.empfang(g.p, g.name, g.daten)
				end
			end
			if o.handy then
				dienste.RunService.PreSimulation.feuere(0.03)
				dienste.RunService.RenderStepped.feuere(0.03)
			end
			return jeder and jeder()
		end)
	end
	function s.a(name)
		return s.karte:GetAttribute(name)
	end
	function s.ort(p)
		return p.Character.PrimaryPart.Position
	end
	function s.setze(p, ort, blick)
		local vorne = blick.Unit
		local rechts = vorne:Cross(V(0, 1, 0)).Unit
		p.Character.PrimaryPart.CFrame = r.CFrame.fromMatrix(ort, rechts, rechts:Cross(vorne), -vorne)
	end
	function s.hin(p, ziel)
		local pos = s.ort(p)
		local hin = ziel - pos - V(0, 1.5, 0)
		s.setze(p, pos, hin * V(1, 0, 1))
		s.sage(p, "Blick", hin.Unit)
	end
	function s.start()
		for _, p in s.leute do
			s.sage(p, "Weiter")
		end
		assert(
			s.laufe(2, function()
				return s.a("Phase") == "Nacht"
			end),
			"Intro hängt"
		)
	end
	function s.hasan()
		return s.welt.workspace.Hasan.PrimaryPart.Position
	end
	return s
end
return M
