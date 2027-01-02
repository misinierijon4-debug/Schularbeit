-- Die fünf Rundenfilme der Schule: Zeitplan, Texte und ein kompletter Durchlauf mit nachgebautem Handy.
-- Geprüft wird auch, ob Roans Gelenke im Spiel dort landen, wo Blender sie berechnet hat.
-- Start: lune run tests/schulfilm
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local r = require("@lune/roblox")
local Film = require("../src/shared/Level/NachsitzenRunde") :: any
local FR = require("../src/shared/Level/NachsitzenFilmTexte") :: any
local V, C = r.Vector3.new, r.CFrame.new

------------------------------------------------------------------ Zeitplan
local LAENGE = { Kunst = 8, Kreidewelt = 6, Sport = 8, Gut = 22, Schlecht = 15 }
assert(#Film.reihenfolge == 5)
for _, name in Film.reihenfolge do
	local f = Film.filme[name]
	assert(f.dauer == LAENGE[name], name .. ": falsche Länge")
	local ende = 0
	for _, e in f.einstellungen do
		assert(e.von == ende and e.bis > e.von, name .. ": Lücke")
		assert(e.kamera[1][1] == e.von)
		for i = 2, #e.kamera do
			assert(e.kamera[i][1] > e.kamera[i - 1][1] and e.kamera[i][1] <= e.bis)
		end
		ende = e.bis
	end
	assert(ende == f.dauer, name .. ": endet zu früh")
	ende = 0
	for _, t in f.texte do
		assert(t[1] >= ende and t[2] <= f.dauer and t[2] - t[1] >= 2.4, name .. ": Text zu kurz")
		for i = 3, #t do
			assert(FR[t[i]], "Französisch fehlt: " .. t[i])
			assert(math.max(utf8.len(t[i]), utf8.len(FR[t[i]])) / (t[2] - t[1]) <= 18, "zu schnell weg: " .. t[i])
		end
		ende = t[2]
	end
	for _, t in f.toene do
		assert(t[1] >= 0 and t[1] < f.dauer)
	end
	assert(Film.bild(name, f.dauer, 2).sicht < 0.01, name .. ": endet nicht schwarz")
end

------------------------------------------------------------------ Nachgebaute Teile von Roblox
local function speicher(klasse, name, start)
	r.implementProperty(klasse, name, function(o)
		local w = o:GetAttribute("X" .. name)
		if w == nil then
			return start
		end
		return w
	end, function(o, w)
		o:SetAttribute("X" .. name, w)
	end)
end
speicher("Bone", "TestTransform", C())
speicher("BasePart", "TestLocalTransparencyModifier", 0)
speicher("Decal", "TestLocalTransparencyModifier", 0)
speicher("Model", "Lage", C())
r.implementMethod("Model", "GetPivot", function(o)
	return o.Lage
end)
r.implementMethod("Model", "GetScale", function()
	return 1
end)
r.implementMethod("Model", "ScaleTo", function(_, k)
	assert(math.abs(k - 1) < 0.01, "falsche Größe")
end)
r.implementMethod("Model", "PivotTo", function(o, cf)
	o.Lage = cf
end)
r.implementMethod("Model", "GetBoundingBox", function(o)
	return o.Lage, V(4, 5, 2)
end)
local function bewegt(o, mit)
	if not o:IsA("Bone") then
		while not o:IsA("Model") do
			o = o.Parent
		end
		return o.Lage
	end
	return bewegt(o.Parent, mit) * o.CFrame * (mit and o.TestTransform or C())
end
r.implementProperty("Bone", "TestWorldCFrame", function(o)
	return bewegt(o, false)
end)
r.implementProperty("TextButton", "TestActivated", function()
	return { Connect = function() end }
end)

-- Roan als nacktes Skelett. Die Gelenke sind absichtlich verdreht, wie es beim Import vorkommt.
local daten = serde.decode("json", fs.readFile("tests/filmnachsitzen/figur.json"))
local function skelett()
	local m = r.Instance.new("Model")
	local haut = r.Instance.new("MeshPart")
	haut.Parent = m
	local knochen, welt = {}, {}
	for i, k in daten.knochen do
		local b = r.Instance.new("Bone")
		b.Name = k[1]
		welt[k[1]] = C(k[3], k[4], k[5]) * r.CFrame.Angles(i * 0.7, i * 1.3, i * 0.4)
		b.CFrame = k[2] == "" and welt[k[1]] or welt[k[2]]:Inverse() * welt[k[1]]
		b.Parent = k[2] == "" and haut or knochen[k[2]]
		knochen[k[1]] = b
	end
	return m
end

local geladen = {}
local function lade(name, umgebung)
	if not geladen[name] then
		local quelle = fs.readFile("src/client/FilmNachsitzen/" .. name .. ".luau")
		-- Lune kennt diese Eigenschaften, rechnet sie aber nicht aus. Deshalb gibt es sie hier als eigene.
		for _, e in { "WorldCFrame", "Transform", "LocalTransparencyModifier", "Activated", "ViewportSize" } do
			quelle = quelle:gsub("%." .. e .. "%f[%W]", ".Test" .. e):gsub(`"{e}"`, `"Test{e}"`)
		end
		geladen[name] =
			luau.load(luau.compile(quelle), { debugName = name, environment = umgebung, injectGlobals = false })()
	end
	return geladen[name]
end
local uhr, warnungen, faellig, bildschritt = 0, {}, {}, nil
local workspace = r.Instance.new("Workspace")
local kamera = r.Instance.new("Camera")
kamera.Parent = workspace
workspace.CurrentCamera = kamera
r.implementProperty("Camera", "TestViewportSize", function()
	return r.Vector2.new(800, 360)
end)
r.implementMethod("Workspace", "GetServerTimeNow", function()
	return uhr
end)
local playerGui = r.Instance.new("PlayerGui")
local module = { NachsitzenRunde = Film, NachsitzenFilmTexte = FR }
local ordner = {}
function ordner.WaitForChild(_, name)
	return module[name] or ordner
end
local dienste = {
	RunService = {
		RenderStepped = {
			Connect = function(_, f)
				bildschritt = f
				return {
					Disconnect = function()
						bildschritt = nil
					end,
				}
			end,
		},
	},
	Players = { LocalPlayer = {
		FindFirstChildOfClass = function()
			return playerGui
		end,
	} },
	ReplicatedStorage = ordner,
}
local umgebung = {
	game = {
		GetService = function(_, name)
			return dienste[name]
		end,
	},
	workspace = workspace,
	warn = function(...)
		local _, name, fehler = ...
		table.insert(warnungen, `{name}: {fehler}`)
	end,
	task = {
		defer = function(f)
			table.insert(faellig, f)
		end,
	},
	Instance = {
		new = function(art)
			return r.Instance.new(art)
		end,
	},
	script = { Parent = setmetatable({}, {
		__index = function(_, name)
			return { datei = name }
		end,
	}) },
}
for name, wert in { math = math, table = table, string = string, ipairs = ipairs, pairs = pairs, assert = assert } do
	umgebung[name] = wert
end
umgebung.xpcall, umgebung.tostring, umgebung.type = xpcall, tostring, type
for _, name in { "Vector3", "Vector2", "CFrame", "Color3", "UDim2", "Enum" } do
	umgebung[name] = (r :: any)[name]
end
umgebung.require = function(x)
	return x.datei and lade(x.datei, umgebung) or x
end

------------------------------------------------------------------ Gelenke: Spiel gegen Blender
local tracks = lade("HaltungRunde", umgebung)
local _, kopie, stelle = lade("Figur", umgebung)(skelett(), r.Instance.new("Folder"))
local schlimmster = 0
for _, s in daten.soll do
	local name, t = s[1], s[2] / 24
	local z = Film.bild(name, t, 2)
	local posen = tracks[name == "Kunst" and "Kunst2" or name][z.nr]
	local gesicht = stelle(lade("Runde", umgebung).stand(z), posen, t)
	local finger = bewegt(kopie:FindFirstChild("Zeige3.R", true), true).Position
	local rand = (gesicht * C(0.164 * (0.875 + 0.125 * 0.3 / 0.69) * 2.14, -0.04 * 2.14, 0)).Position
	for i, ist in { gesicht.Position, rand, finger } do
		local soll = s[2 + i]
		local weg = (ist - V(soll[1], soll[2], soll[3])).Magnitude
		schlimmster = math.max(schlimmster, weg)
		assert(weg < 0.06, `{name} {t}s, Punkt {i}: {weg} Studs daneben`)
	end
end

------------------------------------------------------------------ Jeder Film läuft durch und räumt auf
local Spiel = lade("RundeSpiel", umgebung)
local function neu(art, name, eltern, werte)
	local o = r.Instance.new(art)
	o.Name = name
	for k, v in werte or {} do
		o[k] = v
	end
	o.Parent = eltern
	return o
end
local hoechstens, laeufe = 0, 0
local function pruefe(name, spieler, sprache, art)
	laeufe += 1
	local karte = r.Instance.new("Model")
	local tafel = neu("Part", "Tafel", karte, { Size = V(12, 5, 0.2), CFrame = C(-48, 6.2, 0.8) })
	local schild = neu("SurfaceGui", "Schrift", tafel)
	local lampe = neu("PointLight", "Licht", tafel)
	local aus = neu("PointLight", "Aus", tafel, { Enabled = false })
	local pult = neu("Part", "Pult", karte, { CFrame = C(-48, 2, 7), Transparency = 0.25 })
	local seil = neu("Part", "Seil", karte, { CFrame = C(8, 13, -78) })
	local seil2 = neu("Part", "Seil", karte, { CFrame = C(-8, 13, -78) })
	local gaeste = {}
	for i = 1, spieler do
		local g = neu("Model", "Figur", workspace)
		neu("Part", "Head", g)
		gaeste[i] = g
	end
	local vorher = #workspace:GetChildren()
	local zuende = 0
	uhr = 100
	kamera.CFrame, kamera.CameraType = C(1, 2, 3), r.Enum.CameraType.Custom
	local ende = Spiel.spiele({
		film = name,
		karte = karte,
		roan = art == "kaputt" and r.Instance.new("Model") or skelett(),
		spieler = spieler,
		gaeste = gaeste,
		verstecken = gaeste,
		sprache = sprache,
		start = 100,
		fertig = function()
			zuende += 1
		end,
	})
	if art ~= "kaputt" then
		assert(bildschritt and #warnungen == 0, warnungen[1])
		assert(not lampe.Enabled and not aus.Enabled)
		local klasse = Film.filme[name].ort == "Klasse"
		assert(schild.Enabled ~= klasse and (pult.Transparency == 1) == klasse)
		assert((seil.Transparency == 1) == (name == "Sport") and seil2.Transparency == 0)
		assert(gaeste[1].Head.TestLocalTransparencyModifier == 1)
		local film = workspace:FindFirstChild("NachsitzenFilm")
		local text = playerGui.NachsitzenFilm
		local gesehen = {}
		while bildschritt and not (art == "abbruch" and uhr > 102) do
			uhr += art == "schnell" and 0.5 or 1 / 12
			bildschritt()
			assert(#warnungen == 0, warnungen[1])
			if bildschritt then
				hoechstens = math.max(hoechstens, #film:GetChildren())
				for _, o in text:GetChildren() do
					if o.ClassName == "TextLabel" and o.Text ~= "" then
						gesehen[o.Text] = true
					end
				end
				if name == "Kunst" and uhr > 106.5 then
					local da = 0
					for _, o in film:GetChildren() do
						da += o.Name == "Gast" and 1 or 0
					end
					assert(da == spieler, "Spieler fehlen hinter euch")
				end
			end
		end
		if art ~= "abbruch" then
			for _, t in Film.filme[name].texte do
				local s = spieler == 1 and t[4] or t[3]
				assert(gesehen[sprache == "fr" and FR[s] or s], "Text nicht gezeigt: " .. s)
			end
		end
		ende()
		ende()
	else
		assert(#warnungen == 1, "Fehler nicht gemeldet")
		table.clear(warnungen)
	end
	for _, f in faellig do
		f()
	end
	table.clear(faellig)
	assert(zuende == 1, "fertig kommt genau einmal")
	assert(
		bildschritt == nil and kamera.CameraType == r.Enum.CameraType.Custom and kamera.CFrame == C(1, 2, 3),
		"Kamera"
	)
	assert(#workspace:GetChildren() == vorher and #playerGui:GetChildren() == 0, "etwas bleibt liegen")
	assert(lampe.Enabled and schild.Enabled and not aus.Enabled, "Licht")
	assert(pult.Transparency == 0.25 and seil.Transparency == 0 and gaeste[1].Head.TestLocalTransparencyModifier == 0)
	for _, g in gaeste do
		g:Destroy()
	end
end
for _, name in Film.reihenfolge do
	pruefe(name, 2, "de")
	pruefe(name, 1, "fr", "schnell")
	pruefe(name, 3, "fr", "schnell")
	pruefe(name, 4, "de", "schnell")
	pruefe(name, 2, "fr", "abbruch")
	pruefe(name, 2, "de", "kaputt")
end
assert(hoechstens <= 500, "zu viele Teile: " .. hoechstens)
print(
	`Schulfilme: 5 Filme, {laeufe} Durchläufe, höchstens {hoechstens} Teile, Gelenke höchstens {schlimmster} Studs daneben`
)
