-- Die reale Karten-Geometrie: Die Richtung der Maltür bestimmt zulässigen Zutritt.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local karte = r.deserializeModel(fs.readFile("karte/Nachsitzen.rbxm"))[1]
local felder, tueren = {}, {}
for _, o in karte:GetDescendants() do
	if o:HasTag("Raumfeld") then
		local name = o:GetAttribute("Raum")
		felder[name] = felder[name] or {}
		table.insert(felder[name], o)
	elseif o:HasTag("Maltuer") then
		table.insert(tueren, o)
	end
end
local function imRaum(p, liste)
	for _, f in liste or {} do
		local q = f.CFrame:PointToObjectSpace(p)
		if math.abs(q.X) < f.Size.X / 2 and math.abs(q.Y) < f.Size.Y / 2 and math.abs(q.Z) < f.Size.Z / 2 then
			return true
		end
	end
	return false
end
assert(#tueren == 8, "Maltür-Anzahl hat sich geändert")
for _, t in tueren do
	local innen = t.CFrame.Position + t.CFrame.LookVector * 4
	local aussen = t.CFrame.Position - t.CFrame.LookVector * 4
	local name = t:GetAttribute("Raum")
	assert(
		imRaum(innen, felder[name]) and not imRaum(aussen, felder[name]),
		"Maltür zeigt nicht in ihren Raum: " .. tostring(name)
	)
end
print("Alle 8 Maltüren geprüft: Innen zeigt in den Raum; rückwärtige Seite liegt außerhalb.")
