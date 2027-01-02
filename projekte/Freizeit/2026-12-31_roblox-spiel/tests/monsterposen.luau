-- Start: lune run tests/monsterposen
local Posen = require("../src/shared/MonsterPosen")

local TEMPO = {
	Ruhe = 0,
	Streife = 7,
	Horchen = 0,
	Suche = 5,
	Jagd = 15,
	Fang = 0,
	Starren = 26,
	Sockel = 0,
	Erwachen = 0,
	Benommen = 0,
}
local GRENZE = { RootJoint = 45, Neck = 85, ["Left Hip"] = 80, ["Right Hip"] = 80 }

for _, zustand in Posen.ZUSTAENDE do
	local phase, dt = 0, 1 / 60
	for bild = 1, 60 * 60 do
		phase += Posen.schrittphase(zustand, TEMPO[zustand] * dt)
		local pose = Posen.berechne(zustand, bild * dt, phase, TEMPO[zustand])
		for _, name in Posen.GELENKE do
			local g = pose[name]
			for _, achse in { "x", "y", "z", "hoch" } do
				local wert = (g :: any)[achse]
				assert(wert == wert, `{zustand}: {name}.{achse} ist keine Zahl`)
				assert(math.abs(wert) <= (GRENZE[name] or 135), `{zustand}: {name}.{achse} = {wert} ist verrenkt`)
			end
		end
		-- Kopf darf sich nicht um den Hals herumdrehen
		assert(math.abs(pose.Neck.y) + math.abs(pose.Neck.z) < 95, `{zustand}: Kopf überdreht`)
	end
end

-- Füße rutschen nicht: Weg eines ganzen Schrittzyklus passt zur Beinbewegung
local zyklus = 2 * math.pi / Posen.schrittphase("Jagd", 1)
assert(math.abs(zyklus - 4 * 3.6 * math.sin(math.rad(38))) < 1e-6, "Schrittlänge passt nicht")

local a, b = Posen.berechne("Ruhe", 0, 0, 0), Posen.berechne("Jagd", 0, 1, 15)
assert(Posen.mische(a, b, 0).Neck.x == a.Neck.x and Posen.mische(a, b, 1).Neck.x == b.Neck.x, "Übergang falsch")
print("Monsterposen: ok")
