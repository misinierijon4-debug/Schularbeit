-- Die ganze Kunststunde in der nachgebauten Roblox-Welt: echte Karte, echter Server, auf Wunsch ein echtes Handy.
-- Ersetzt keinen Test in Roblox: Physik, Wände und Licht sind vereinfacht.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local r = require("@lune/roblox")
local handy = require("./handy")
local krakel = require("./krakel")
local V = r.Vector3.new
local M = {}
local modell
local EIGEN = {
	Part = {
		"CFrame",
		"Size",
		"Color",
		"Material",
		"Transparency",
		"CanCollide",
		"CanTouch",
		"CanQuery",
		"CastShadow",
		"Shape",
		"Reflectance",
		"Anchored",
	},
	Light = { "Brightness", "Range", "Color", "Enabled", "Shadows" },
}

-- namen: Liste der Spieler. o.handy: der erste bekommt ein Handy, o.sprache
function M.neu(namen, o)
	o = o or {}
	local h = handy.neu(o.sprache or "de")
	local welt = h.welt
	local s = { welt = welt, h = h, leute = {} }
	local dienste = welt.dienste
	dienste.CollectionService.HasTag = function(_, ding, tag)
		return ding:HasTag(tag)
	end
	dienste.Players.FindFirstChild = function(_, name)
		for _, p in dienste.Players:GetPlayers() do
			if p.Name == name then
				return p
			end
		end
		return nil
	end

	modell = modell or r.deserializeModel(fs.readFile("karte/kunststunde/Kunststunde.rbxm"))[1]
	local karte = {} -- echtes Objekt -> nachgebautes
	local function baue(echt, eltern)
		local art = echt.ClassName
		local werte = { Name = echt.Name }
		local function nimm(liste)
			for _, n in liste do
				werte[n] = echt[n]
			end
		end
		if echt:IsA("BasePart") then
			nimm(EIGEN.Part)
		elseif echt:IsA("Light") then
			nimm(EIGEN.Light)
			if art == "SpotLight" then
				werte.Angle, werte.Face = echt.Angle, echt.Face
			end
		elseif art == "TextLabel" then
			werte.Text, werte.TextColor3 = echt.Text, echt.TextColor3
		elseif art == "SurfaceGui" then
			werte.Face, werte.LightInfluence = echt.Face, echt.LightInfluence
		end
		local neu = welt.neu(art == "SpawnLocation" and "Part" or art, werte, echt:GetTags())
		for name, wert in echt:GetAttributes() do
			neu:SetAttribute(name, wert)
		end
		karte[echt] = neu
		for _, kind in echt:GetChildren() do
			baue(kind, neu)
		end
		if art == "Model" and echt.PrimaryPart then
			neu.PrimaryPart = karte[echt.PrimaryPart]
		end
		neu.Parent = eltern
		return neu
	end
	-- Modelle als Ganzes bewegen, die Attrappe verschiebt sonst nur das Hauptteil
	local art = getmetatable(welt.workspace)
	local alt = art.__index
	art.__index = function(ding, name)
		if name == "PivotTo" and ding.ClassName == "Model" and not ding:FindFirstChild("Humanoid") then
			return function(m, cf)
				local weg = cf * m.PrimaryPart.CFrame:Inverse()
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						p.CFrame = weg * p.CFrame
					end
				end
			end
		end
		return alt(ding, name)
	end
	s.map = baue(modell, welt.workspace)
	s.map.DescendantAdded = handy.signal(welt)

	for i, name in namen do
		local p = welt.spieler(name, -50 + i * 3, 9)
		table.insert(s.leute, p)
	end
	s.stunde = welt.lade("src/server/Kunststunde/Stunde").start(s.map)
	local remote = welt.shared.Kunststunde
	s.fehler = {}
	if o.handy then
		local me = s.leute[1]
		dienste.Players.LocalPlayer = me
		h.gui.Parent = me
		me.LocaleId = o.sprache == "fr" and "fr-fr" or "de-de"
		if o.gewaehlt ~= false then
			me:SetAttribute("Sprache", o.sprache or "de")
		end
		welt.lade("src/client/Kunststunde/Start").start(s.map)
		h.groesse(844, 390)
	end

	-- Post zwischen Handy und Server
	local gelesen, geliefert = 0, 0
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
			if o.handy then
				dienste.RunService.RenderStepped.feuere(0.03)
			end
			return jeder and jeder()
		end)
	end

	function s.ort(p)
		return p.Character.PrimaryPart.Position
	end
	local function setze(p, ort, blick)
		p.Character.PrimaryPart.CFrame = r.CFrame.lookAt(ort, ort + blick)
	end
	s.setze = setze
	-- Geht die Punkte { x, z } mit 13 Studs pro Sekunde ab. Bricht ab, sobald bis() wahr ist
	function s.gehe(p, punkte, bis)
		for _, q in punkte do
			while true do
				local ort = s.ort(p)
				local weg = V(q[1], ort.Y, q[2]) - ort
				if weg.Magnitude < 0.3 then
					break
				end
				if p.Character.PrimaryPart.Anchored ~= true then
					local neu = ort + weg.Unit * math.min(weg.Magnitude, 13 * 0.03)
					-- Die Kanten am Loch sind feste Wände
					local k = s.map.Kreidewelt.Kante
					if p:GetAttribute("Welt") == "Kreide" and k.CanCollide and ort.X <= -58.6 and neu.X > -58.65 then
						return false -- steht an der Kante
					end
					setze(p, neu, weg.Unit)
				end
				if s.laufe(0.03) or (bis and bis()) then
					return bis and bis() or false
				end
				if welt.zeit > 3000 then
					error(
						`Kommt nicht an: {p.Name} {ort} nach {q[1]}, {q[2]}, Welt {p:GetAttribute("Welt")}, Phase {s.map:GetAttribute(
							"Phase"
						)}, fest {p.Character.PrimaryPart.Anchored}`
					)
				end
			end
		end
		return true
	end
	-- Malt wie ein Kind, über denselben Weg wie das Handy. Liefert die Antwort des Servers
	local nr = 0
	function s.male(p, form)
		nr += 1
		local Stift = welt.lade("src/shared/Kunststunde/Stift")
		local vor = #welt.gesendet
		s.laufe(1.1)
		remote.OnServerEvent.feuere(p, "Malen", Stift.packe(krakel.male(form, nr % 20 + 1), 800, 400))
		for i = #welt.gesendet, vor + 1, -1 do
			local g = welt.gesendet[i]
			if g.name == "Ergebnis" and g.p == p then
				return g.daten
			end
		end
		return nil
	end
	function s.druecke(knopf, p)
		if knopf.Enabled then
			knopf.Triggered.feuere(p)
		end
		s.laufe(0.15)
	end
	function s.attribut(name)
		return s.map:GetAttribute(name)
	end

	-- Alle Teile für karte/ansicht.py, so wie das Handy sie gerade zeigt
	function s.ausgeben(datei)
		local function rgb(c)
			return { c.R, c.G, c.B }
		end
		local aus = {}
		for _, p in welt.workspace:GetDescendants() do
			if p:IsA("BasePart") or p.ClassName == "SpawnLocation" then
				local sicht = math.max(p.Transparency or 0, p.LocalTransparencyModifier or 0)
				local v = {
					name = p.Name,
					raum = "",
					klasse = "Part",
					form = "Block",
					material = (p.Material or r.Enum.Material.SmoothPlastic).Name,
					farbe = rgb(p.Color or r.Color3.new(0.6, 0.6, 0.6)),
					durch = sicht,
					wirft = p.CastShadow ~= false,
					spiegel = 0,
					groesse = { p.Size.X, p.Size.Y, p.Size.Z },
					lage = { p.CFrame:GetComponents() },
					lichter = {},
					schilder = {},
					flecken = {},
				}
				local form = p.Shape and p.Shape.Name
				if form then
					v.form = form
				end
				for _, c in p:GetChildren() do
					if c.ClassName == "SpecialMesh" then
						v.form = c.MeshType and c.MeshType.Name == "Cylinder" and "Cylinder" or "Ei"
					elseif c.ClassName == "PointLight" or c.ClassName == "SpotLight" then
						if c.Enabled ~= false then
							table.insert(v.lichter, {
								art = c.ClassName,
								name = c.Name .. "x",
								an = true,
								farbe = rgb(c.Color),
								weite = c.Range,
								hell = c.Brightness,
								schatten = c.Shadows == true,
								winkel = c.ClassName == "SpotLight" and c.Angle or nil,
								seite = c.ClassName == "SpotLight" and (c.Face and c.Face.Name or "Front") or nil,
							})
						end
					elseif c.ClassName == "SurfaceGui" then
						table.insert(
							v.schilder,
							{ seite = c.Face.Name, text = c.Text.Text, farbe = rgb(c.Text.TextColor3), einfluss = 1 }
						)
					end
				end
				if p.Name ~= "HumanoidRootPart" then
					table.insert(aus, v)
				end
			end
		end
		-- Spieler als einfache Figuren, nur für die Bilder
		for i, p in s.leute do
			local w = p.Character.PrimaryPart
			local kreide = p:GetAttribute("Welt") == "Kreide"
			local sicht = w.LocalTransparencyModifier or 0
			local cam = welt.workspace.CurrentCamera
			if sicht >= 1 or cam.CameraType ~= r.Enum.CameraType.Scriptable and p == s.leute[1] then
				continue
			end
			local hemd = kreide and { 0.05, 0.06, 0.06 } or i == 1 and { 0.5, 0.16, 0.13 } or { 0.16, 0.28, 0.46 }
			local hose = kreide and hemd or { 0.1, 0.11, 0.16 }
			local haut = kreide and hemd or { 0.78, 0.6, 0.48 }
			for _, t in
				{
					{ 0, 0.1, 2, 2, 1, hemd },
					{ -1.5, 0.1, 1, 2, 1, hemd },
					{ 1.5, 0.1, 1, 2, 1, hemd },
					{ -0.5, -1.9, 1, 2, 1, hose },
					{ 0.5, -1.9, 1, 2, 1, hose },
					{ 0, 1.7, 1.2, 1.2, 1.2, haut },
				}
			do
				for schicht = 1, kreide and 2 or 1 do
					local dick, k = 0, 1
					local cf = w.CFrame * r.CFrame.new(t[1], t[2], 0)
					if schicht == 2 then
						-- Umriss wie das Highlight: weiß, von der Kamera aus dahinter
						dick, k = 0.28, 1.12
						local auge = cam.CFrame.Position
						cf = cf.Rotation + (auge + (cf.Position - auge) * k)
					end
					table.insert(aus, {
						name = "Figur",
						raum = "",
						klasse = "Part",
						form = "Block",
						material = schicht == 2 and "Neon" or "SmoothPlastic",
						farbe = schicht == 2 and { 0.9, 0.9, 0.86 } or t[6],
						durch = 0,
						wirft = true,
						spiegel = 0,
						groesse = { t[3] * k + dick, t[4] * k + dick, t[5] * k + dick },
						lage = { cf:GetComponents() },
						lichter = {},
						schilder = {},
						flecken = {},
					})
				end
			end
		end
		fs.writeFile(datei, serde.encode("json", aus))
		local cam = welt.workspace.CurrentCamera
		local a, z = cam.CFrame.Position, cam.CFrame.Position + cam.CFrame.LookVector * 10
		fs.writeFile(
			(string.gsub(datei, "json$", "auge")),
			`{a.X},{a.Y},{a.Z} {z.X},{z.Y},{z.Z} winkel={cam.FieldOfView}`
		)
	end
	return s
end
return M
