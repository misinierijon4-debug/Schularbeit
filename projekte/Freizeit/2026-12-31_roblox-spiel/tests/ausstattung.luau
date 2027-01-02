-- Prüft den Tausch der Ersatzteile. Start: lune run tests/ausstattung
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local tausch = require("@lune/luau").load(fs.readFile("src/server/Ausstattung.luau"), {
	debugName = "Ausstattung",
	environment = setmetatable({ CFrame = r.CFrame }, { __index = getfenv() }),
})()
local DATEIEN = {
	Fabrikteile = {
		"Bodenplatte",
		"Kesselplatte",
		"Kesselguss",
		"Guss",
		"Pfuetze",
		"Ventilrad",
		"Flansch",
		"Kette",
		"Fass",
		"Schutt",
	},
	Raumteile = {
		"Statuenkopf",
		"Statueangst",
		"Statuegreift",
		"Gesicht",
		"Tafel",
		"Haende",
		"Sack",
		"Haengesack",
		"Kiste",
		"Stuhl",
		"Spindblatt",
		"Generator",
		"Greifer",
		"Kinderform",
		"Formblech",
		"Fliesenwand",
		"Eiszapfen",
	},
	Museumsteile = {
		"Riesenei",
		"Eischale",
		"Schokohase",
		"Schulkind",
		"Riesenspur",
		"Kordelpfosten",
		"Kordel",
	},
}
local karte = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local bekannt = {}
for datei, namen in DATEIEN do
	local glb = fs.readFile(`modelle_fabrik/{datei}.glb`)
	assert(#glb < 20 * 1024 * 1024, datei .. " ist zu groß zum Hochladen")
	for _, name in namen do
		assert(not bekannt[name], name .. " gibt es doppelt")
		assert(string.match(name, "^%a+$") == name)
		assert(string.find(glb, `"name":"{name}"`, 1, true), name .. " fehlt in der GLB-Datei")
		bekannt[name] = true
	end
end
local gruppen, einzeln, fest, benutzt, tags = {}, {}, 0, {}, 0
for _, v in karte:GetDescendants() do
	local name = v:GetAttribute("Bauteil")
	tags += #v:GetTags()
	if v:IsA("BasePart") and v.CanCollide then
		fest += 1
	end
	if not name then
		continue
	end
	assert(bekannt[name], "Unbekanntes Bauteil " .. name)
	benutzt[name] = true
	if v:IsA("Model") then
		assert(v:FindFirstChild("Platz") and #v:GetChildren() > 1, name .. " ohne Ersatzteil")
		assert(#v:GetTags() == 0)
		for _, p in v:GetChildren() do
			assert(#p:GetTags() == 0, "Spielpunkt in austauschbarem Teil")
		end
		table.insert(gruppen, { v, v.Platz.CFrame, v.Platz.Size })
	else
		local bleibt = v.CanCollide or #v:GetTags() > 0 or v.Parent.ClassName == "Model" and v.Parent.PrimaryPart == v
		table.insert(einzeln, { v, v.CFrame, v.Size, bleibt, v.Parent })
	end
end
for name in bekannt do
	assert(benutzt[name], name .. " wird nicht benutzt")
end
local vorher = #karte:GetDescendants()
assert(tausch.einrichten(karte, nil) == 0 and #karte:GetDescendants() == vorher, "Ohne Import darf sich nichts ändern")

local spinde = {}
for _, v in karte:GetDescendants() do
	if v:HasTag("Spindtuer") then
		spinde[v] = v.PrimaryPart
	end
end
-- Beide Dateien nacheinander, wie beim Spielstart
local anzahl = 0
for _, namen in DATEIEN do
	local vorlagen = r.Instance.new("Model")
	for i, name in namen do
		local m = r.Instance.new("MeshPart")
		m.Name = i % 2 == 0 and name or name .. "_1"
		-- Nur eine synthetische URI für den lokalen Test: es wird keine Roblox-Datei geladen.
		m.MeshId = "rbxassetid://1"
		m.CanCollide = true
		m.Parent = vorlagen
	end
	anzahl += tausch.einrichten(karte, vorlagen)
end
assert(anzahl == #gruppen + #einzeln)
local fest2, tags2 = 0, 0
for _, v in karte:GetDescendants() do
	tags2 += #v:GetTags()
	if v:IsA("BasePart") and v.CanCollide then
		fest2 += 1
	end
end
assert(fest == fest2, "Hindernisse müssen beim Tausch gleich bleiben")
assert(tags == tags2, "Spielpunkte müssen beim Tausch gleich bleiben")
local function pruefe(neu, v)
	-- Roblox dreht die Geometrie beim Hochladen um 180 Grad, das Teil muss zurückgedreht stehen
	local soll = v[2] * r.CFrame.Angles(0, math.pi, 0)
	assert(
		neu
			and not neu.CanCollide
			and (neu.CFrame.Position - soll.Position).Magnitude < 1e-3
			and neu.CFrame.LookVector:Dot(soll.LookVector) > 0.999
			and neu.Size == v[3]
	)
	assert(
		neu:GetAttribute("BauteilRuhe") == neu.CFrame,
		"Spät geladenes Teil braucht seine unveränderte Ruheposition"
	)
end
for _, v in gruppen do
	local neu = v[1]:FindFirstChildOfClass("MeshPart")
	pruefe(neu, v)
	assert(neu.Anchored)
	local platz = v[1]:FindFirstChild("Platz")
	assert(
		platz and platz.Transparency == 1 and platz.CFrame == v[2],
		"Masken und Anzeigen brauchen „Platz“ auch nach dem Tausch"
	)
end
for _, v in einzeln do
	if v[4] then
		local neu = v[1]:FindFirstChildOfClass("MeshPart")
		pruefe(neu, v)
		assert(v[1].Transparency == 1 and v[1].CFrame == v[2])
		-- Nur die wandernden Tafeln hängen lose an ihrem Teil
		assert(neu.Anchored ~= v[1]:HasTag("Tafel"))
		if v[1]:HasTag("Tafel") then
			assert(v[1].Naht.Part0 == v[1] and v[1].Naht.Part1 == neu)
		end
	else
		assert(v[1].Parent == nil, "Ersatzteil steht noch da")
	end
end
for tuer, blatt in spinde do
	assert(tuer.PrimaryPart == blatt, "Spindtür ohne Drehpunkt")
end
print(#gruppen + #einzeln, "austauschbare Bauteile geprüft.")

-- Revision24 lädt auch die beschrifteten 3D-Schilder der Kirmes. Eine leere
-- MeshPart-Instanz mit richtigem Namen ist KEIN erfolgreicher Import.
do
	local kirmes = r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
	local gruppe = assert(kirmes:FindFirstChild("TafelTorDeutsch", true))
	local schild = assert(gruppe:FindFirstChild("Schild"))
	local zeile = schild.Aufschrift.Text
	assert(zeile.Text == "HASANS KIRMES")
	local vorlage = r.Instance.new("Model")
	local ungueltig = r.Instance.new("MeshPart")
	ungueltig.Name, ungueltig.Parent = "TafelTorDeutsch", vorlage
	assert(ungueltig.MeshId == "")
	assert(tausch.einrichten(kirmes, vorlage) == 0, "Kein Mesh-Inhalt, kein Tausch")
	assert(schild:IsDescendantOf(kirmes) and schild.Transparency < 1 and zeile.Text == "HASANS KIRMES")
	-- Ein gültig referenziertes (im Test nicht heruntergeladenes) Mesh ersetzt
	-- weiterhin das Schild, weil seine Buchstaben bereits Teil des Modells sind.
	ungueltig.MeshId = "rbxassetid://1"
	assert(tausch.einrichten(kirmes, vorlage) == 1)
	assert(not gruppe:FindFirstChild("Schild") and gruppe:FindFirstChildOfClass("MeshPart"))
	print("Kirmes-Schild: Bei leerer Mesh-ID bleibt das Original, bei Mesh-URI kein doppelter Schriftzug.")
end
