-- Hasans Landkarte: Ist die ganze Kirmes erreichbar, und stimmen Wege und Sicht?
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V = r.Vector3.new
local welt = require("../attrappe").neu()
local karte = r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
local Netz = welt.lade("src/server/Kirmes/Netz")
local seit = os.clock()
local n = Netz.neu(karte)
print(string.format("%d Plätze in %.0f ms", n.plaetze, (os.clock() - seit) * 1000))
if require("@lune/process").args[1] == "bild" then
	print(n.bild())
end
local function marken(name)
	local liste = {}
	for _, p in karte:GetDescendants() do
		if p:IsA("BasePart") and (p:HasTag(name) or p.Name == name) then
			table.insert(liste, p.CFrame.Position)
		end
	end
	return liste
end
local start = V(0, 0, 50)
for _, name in { "MonsterWeg", "SpielerStart", "Pappfigur", "Versteck" } do
	local liste = marken(name)
	assert(#liste > 0, name)
	for _, p in liste do
		local q = n.nah(p)
		assert(
			q and ((q - p) * V(1, 0, 1)).Magnitude < (name == "Versteck" and 5.5 or 2.5),
			`{name} bei {p} unerreichbar`
		)
		local s = os.clock()
		local weg = n.weg(start, p)
		assert(weg and #weg > 0 and (weg[#weg] - q).Magnitude < 0.1, `Kein Weg nach {name} {p}`)
		assert(os.clock() - s < 0.2, "Wegsuche zu langsam")
		local von = start
		for _, w in weg do
			assert(n.gerade(von, w) or (w - von).Magnitude < 3, "Weg geht durch eine Wand")
			von = w
		end
	end
end
-- Durch die Wand der Geisterbahn sieht man nicht, über den Platz schon
assert(not n.sicht(V(-30, 4, -10), V(-60, 4, -10)))
assert(n.sicht(V(-6, 4, 40), V(6, 4, 40)))
print("Landkarte: alles erreichbar, Wege frei, Sicht stimmt")
