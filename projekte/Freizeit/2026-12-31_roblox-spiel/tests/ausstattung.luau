-- Prüft den Tausch der Ersatzteile. Start: lune run tests/ausstattung
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local tausch = require("../src/server/Ausstattung")
local NAMEN = {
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
	"Riesenei",
	"Eischale",
	"Schokohase",
	"Schulkind",
	"Riesenspur",
	"Kordelpfosten",
	"Kordel",
}
local glb = fs.readFile("modelle_fabrik/Fabrikteile.glb") .. fs.readFile("modelle_fabrik/Museumsteile.glb")
local karte = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local function zaehle(ordner)
	local plaetze, fest, namen = {}, 0, {}
	for _, v in ordner:GetDescendants() do
		if v:IsA("Model") and v:GetAttribute("Bauteil") then
			local name = v:GetAttribute("Bauteil")
			assert(table.find(NAMEN, name), "Unbekanntes Bauteil " .. name)
			assert(v:FindFirstChild("Platz") and #v:GetChildren() > 1, name .. " ohne Ersatzteil")
			assert(#v:GetTags() == 0)
			for _, p in v:GetChildren() do
				assert(#p:GetTags() == 0, "Spielpunkt in austauschbarem Teil")
			end
			namen[name] = true
			table.insert(plaetze, { v, v.Platz.CFrame, v.Platz.Size })
		elseif v:IsA("BasePart") and v.CanCollide then
			fest += 1
		end
	end
	return plaetze, fest, namen
end
local plaetze, fest, namen = zaehle(karte)
for _, name in NAMEN do
	assert(namen[name], name .. " wird nicht benutzt")
	assert(string.find(glb, `"name":"{name}"`, 1, true), name .. " fehlt in der GLB-Datei")
end
local vorher = #karte:GetDescendants()
assert(tausch.einrichten(karte, nil) == 0 and #karte:GetDescendants() == vorher, "Ohne Import darf sich nichts ändern")

local vorlagen = r.Instance.new("Model")
for i, name in NAMEN do
	local m = r.Instance.new("MeshPart")
	m.Name = i % 2 == 0 and name or name .. "_1"
	m.CanCollide = true
	m.Parent = vorlagen
end
assert(tausch.einrichten(karte, vorlagen) == #plaetze)
local fest2 = 0
for _, v in karte:GetDescendants() do
	if v:IsA("BasePart") and v.CanCollide then
		fest2 += 1
	end
end
assert(fest == fest2, "Hindernisse müssen beim Tausch gleich bleiben")
for _, v in plaetze do
	local neu = v[1]:FindFirstChildOfClass("MeshPart")
	assert(neu and neu.Anchored and not neu.CanCollide and neu.CFrame == v[2] and neu.Size == v[3])
	assert(not v[1]:FindFirstChild("Platz"))
end
print(#plaetze, "austauschbare Bauteile geprüft.")
