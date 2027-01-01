-- Spielt einen der fünf Rundenfilme ab: Kunst, Kreidewelt, Sport, Gut, Schlecht.
-- Alles ist örtlich und wird am Ende, bei Abbruch und bei einem Fehler zurückgestellt.
-- o.film, o.karte (Model der Schule), o.roan (Vorlage ohne Gesicht), o.spieler 1–4,
-- o.gaeste (Figuren der Spieler in fester Reihenfolge), o.verstecken (Figuren, die nicht im Bild sein dürfen),
-- o.haut (Hautfarbe der eigenen Hand), o.sprache, o.start, o.stimme, o.fertig
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local Level = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Level")
local Film = require(Level:WaitForChild("NachsitzenRunde"))
local FR = require(Level:WaitForChild("NachsitzenFilmTexte"))
local anzeige = require(script.Parent.Anzeige)
local figur = require(script.Parent.Figur)
local Buehne = require(script.Parent.Runde)
local Haltung = require(script.Parent.HaltungRunde)
local M = {}
local V, C = Vector3.new, CFrame.new
local aktiv

local STOFF = {
	Kreide = Enum.Material.Neon,
	Licht = Enum.Material.Neon,
	Roehre = Enum.Material.Neon,
	Glas = Enum.Material.Glass,
	Stahl = Enum.Material.Metal,
	Gold = Enum.Material.Metal,
	Gast1 = Enum.Material.Fabric,
	Stoff = Enum.Material.Fabric,
	Seil = Enum.Material.Fabric,
}

local function teil(ordner)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = ordner
	return p
end

-- Teile werden je Werkstoff und Form wiederverwendet. Nichts wird während des Films gelöscht.
local function vorrat(ordner)
	local faecher = {}
	local api = {}
	function api.nimm(form, art)
		local name = form .. art
		local f = faecher[name]
		if not f then
			f = { n = 0, alt = 0 }
			faecher[name] = f
		end
		f.n += 1
		local p = f[f.n]
		if not p then
			p = teil(ordner)
			p.Name = art
			p.Material = STOFF[art] or Enum.Material.SmoothPlastic
			p.CastShadow = art ~= "Kreide" and art ~= "Licht" and art ~= "Roehre"
			if form == "Stab" then
				p.Shape = Enum.PartType.Cylinder
			elseif form == "Kugel" then
				local netz = Instance.new("SpecialMesh")
				netz.MeshType = Enum.MeshType.Sphere
				netz.Parent = p
			end
			f[f.n] = p
		end
		p.Transparency = 0
		return p
	end
	function api.fertig()
		for _, f in faecher do
			for i = f.n + 1, f.alt do
				f[i].Transparency = 1
			end
			f.alt = f.n
			f.n = 0
		end
	end
	return api
end

local function gastkopie(vorlage, ordner)
	local alt = vorlage.Archivable
	vorlage.Archivable = true
	local kopie = vorlage:Clone()
	vorlage.Archivable = alt
	if not kopie then
		return
	end
	for _, o in kopie:GetDescendants() do
		if o:IsA("BaseScript") or o:IsA("Sound") or o:IsA("Light") or o:IsA("Tool") then
			o:Destroy()
		elseif o:IsA("BasePart") then
			o.Anchored = true
			o.CanCollide = false
			o.CanTouch = false
			o.CanQuery = false
			o.LocalTransparencyModifier = 0
		elseif o:IsA("Humanoid") then
			o.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	kopie.Name = "Gast"
	kopie.Parent = ordner
	local mitte, groesse = kopie:GetBoundingBox()
	return kopie, kopie:GetPivot().Y - (mitte.Y - groesse.Y / 2)
end

function M.ende()
	if aktiv then
		aktiv()
	end
end

function M.spiele(o)
	M.ende()
	local film = assert(Film.filme[o.film], "Film unbekannt")
	local anzahl = math.clamp(o.spieler or 1, 1, 4)
	local start = o.start or workspace:GetServerTimeNow()
	local kamera = workspace.CurrentCamera
	local alt = { kamera.CameraType, kamera.CFrame, kamera.FieldOfView, kamera.Focus, kamera.FieldOfViewMode }
	local gui, ordner, modell, verbindung
	local zurueck = {} -- { Instanz, Eigenschaft, alter Wert }
	local fertig = false
	local function ende()
		if fertig then
			return
		end
		fertig = true
		aktiv = nil
		if verbindung then
			verbindung:Disconnect()
		end
		kamera.CameraType = alt[1]
		kamera.CFrame = alt[2]
		kamera.FieldOfViewMode = alt[5]
		kamera.FieldOfView = alt[3]
		kamera.Focus = alt[4]
		for i = #zurueck, 1, -1 do
			local z = zurueck[i]
			z[1][z[2]] = z[3]
		end
		for _, weg in { gui, modell, ordner } do
			weg:Destroy()
		end
		if o.fertig then
			task.defer(o.fertig)
		end
	end
	aktiv = ende
	local function fehler(err)
		ende()
		warn("FilmNachsitzen", o.film, err)
	end
	local function setze(obj, name, wert)
		table.insert(zurueck, { obj, name, obj[name] })
		obj[name] = wert
	end

	local function karteFreimachen()
		for _, obj in o.karte:GetDescendants() do
			local schrift = obj:IsA("SurfaceGui") and film.ort == "Klasse" and obj.Parent.Name:find("Tafel")
			if (obj:IsA("Light") or schrift) and obj.Enabled then
				setze(obj, "Enabled", false)
			elseif obj:IsA("BasePart") and obj.Transparency < 1 then
				local q = obj.CFrame.Position
				for _, k in Film.frei[film.ort] do
					local a, b = k[1], k[2]
					if q.X > a[1] and q.X < b[1] and q.Y > a[2] and q.Y < b[2] and q.Z > a[3] and q.Z < b[3] then
						setze(obj, "Transparency", 1)
						break
					end
				end
			end
		end
	end

	local function aufbau()
		local function tr(s)
			return o.sprache == "fr" and assert(FR[s], "Französisch fehlt: " .. s) or s
		end
		ordner = Instance.new("Folder")
		ordner.Name = "NachsitzenFilm"
		ordner.Parent = workspace
		gui = Instance.new("ScreenGui")
		gui.Name = "NachsitzenFilm"
		gui.DisplayOrder = 210
		gui.ScreenInsets = Enum.ScreenInsets.None -- auch neben der Kamerakerbe schwarz
		gui.ResetOnSpawn = false
		gui.Parent = assert(Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"), "PlayerGui fehlt")
		local zeige = anzeige(gui, function()
			if o.stimme then
				o.stimme()
			elseif anzahl == 1 then
				ende()
			end
		end, tr)
		-- Erst kopieren, dann verstecken: sonst wären die Kopien auch unsichtbar
		local gaeste = {}
		if o.film == "Kunst" then
			for i = 1, anzahl do
				if o.gaeste and o.gaeste[i] then
					local kopie, hoehe = gastkopie(o.gaeste[i], ordner)
					gaeste[i] = kopie and { kopie, hoehe }
				end
			end
		end
		local stelle
		_, modell, stelle = figur(o.roan, ordner)
		karteFreimachen()
		local versteckt = {}
		for _, m in o.verstecken or {} do
			for _, obj in m:GetDescendants() do
				if obj:IsA("BasePart") or obj:IsA("Decal") then
					setze(obj, "LocalTransparencyModifier", 1)
					table.insert(versteckt, obj)
				end
			end
		end
		if film.ort == "Klasse" then
			-- Saubere Auflage über allem, was auf der Tafel steht
			local schiefer = teil(ordner)
			schiefer.CFrame = C(-48, 6.2, 0.899)
			schiefer.Size = V(11.4, 5, 0.014)
			schiefer.Color = Color3.fromRGB(28, 48, 38)
			schiefer.Material = Enum.Material.Slate
		end
		local teile = vorrat(ordner)
		local lampen = {}
		local gesicht -- Lage der Kopftafel in diesem Bild
		local benutzt, imBild
		local p = {}
		local function linie(art, farbe, a, b, d)
			local r = b - a
			local n = r.Magnitude
			if n < 1e-4 then
				return
			end
			local hoch = math.abs(r.Y) < 0.9 * n and Vector3.yAxis or Vector3.xAxis
			local flach = art == "Kreide"
			local q = teile.nimm(flach and "Block" or "Stab", art)
			-- Stäbe liegen entlang X, Kreidestriche ebenso
			q.Size = V(n + d * 0.3, d, flach and math.min(d, 0.02) or d)
			q.CFrame = CFrame.lookAt((a + b) / 2, b, hoch) * CFrame.Angles(0, math.pi / 2, 0)
			q.Color = art == "Haut1" and o.haut or farbe
		end
		function p.strich(art, c, a, b, d)
			linie(art, Color3.new(c[1], c[2], c[3]), V(a[1], a[2], a[3]), V(b[1], b[2], b[3]), d)
		end
		function p.teil(form, art, c, ort, w, r)
			local q = teile.nimm(form, art)
			q.Size = V(w[1], w[2], w[3])
			q.CFrame = C(ort[1], ort[2], ort[3]) * CFrame.Angles(r[1], r[2], r[3])
			q.Color = art == "Haut1" and o.haut or Color3.new(c[1], c[2], c[3])
		end
		function p.gast(i, ort, dreh)
			local g = gaeste[i]
			if g then
				-- Roblox-Figuren schauen bei Drehung 0 nach -Z, also zur Tafel
				g[1]:PivotTo(C(ort[1], ort[2] + g[2], ort[3]) * CFrame.Angles(0, dreh - math.pi, 0))
				imBild[i] = true
			end
		end
		function p.lampe(i, ort, ziel, farbe, watt, _, weite)
			local l = lampen[i]
			if not l then
				local halter = teil(ordner)
				halter.Size = V(0.1, 0.1, 0.1)
				halter.Transparency = 1
				halter.CastShadow = false
				local licht = Instance.new("SpotLight")
				licht.Face = Enum.NormalId.Front
				licht.Angle = 140
				licht.Shadows = i == 1
				licht.Parent = halter
				l = { halter, licht }
				lampen[i] = l
			end
			benutzt[i] = true
			l[1].CFrame = CFrame.lookAt(V(ort[1], ort[2], ort[3]), V(ziel[1], ziel[2], ziel[3]))
			l[2].Color = Color3.new(farbe[1], farbe[2], farbe[3])
			-- Blender rechnet in Watt, Roblox in Helligkeit. Die Wurzel hält schwache und starke Lampen nah beieinander.
			l[2].Brightness = math.min(6, 0.078 * math.sqrt(math.max(0, watt)))
			l[2].Range = weite
		end
		function p.gesicht(a, b, d)
			if gesicht then
				local function q(x)
					return (gesicht * C(x[1] * (0.875 + 0.125 * x[2] / 0.69) * 2.14, (x[2] - 0.34) * 2.14, 0)).Position
				end
				linie("Kreide", Color3.new(1, 0.97, 0.89), q(a), q(b), d)
			end
		end

		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
		local posen = Haltung[o.film == "Kunst" and "Kunst" .. anzahl or o.film]
		local letzter
		local function schritt()
			local zeit = math.max(0, workspace:GetServerTimeNow() - start)
			if zeit >= film.dauer or workspace.CurrentCamera ~= kamera then
				ende()
				return
			end
			local z = Film.bild(o.film, zeit, anzahl)
			z.fr = o.sprache == "fr"
			local ratio = kamera.ViewportSize.X / math.max(1, kamera.ViewportSize.Y)
			local k = z.kamera
			kamera.CFrame = CFrame.lookAt(V(table.unpack(k.ort)), V(table.unpack(k.blick)))
			kamera.Focus = C(table.unpack(k.blick))
			kamera.FieldOfView =
				math.min(118, math.deg(2 * math.atan(math.tan(math.rad(k.winkel / 2)) * math.max(1, 16 / 9 / ratio))))
			zeige(z, ratio)
			local tick = math.floor(zeit * 24)
			if letzter == tick then
				return
			end
			letzter = tick
			for _, obj in versteckt do
				obj.LocalTransparencyModifier = 1 -- die Ich-Ansicht stellt das sonst jedes Bild zurück
			end
			benutzt, imBild = {}, {}
			gesicht = stelle(Buehne.stand(z), posen and posen[z.nr] or {}, zeit)
			Buehne.baue(z, p)
			teile.fertig()
			for i, g in gaeste do
				g[1].Parent = imBild[i] and ordner or nil
			end
			for i, l in lampen do
				l[2].Enabled = benutzt[i] == true
			end
		end
		verbindung = Run.RenderStepped:Connect(function()
			xpcall(schritt, fehler)
		end)
		schritt()
	end
	xpcall(aufbau, fehler)
	return ende
end
return M
