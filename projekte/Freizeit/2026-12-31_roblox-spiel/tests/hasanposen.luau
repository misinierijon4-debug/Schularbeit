-- Start: lune run tests/hasanposen
-- Hasans Zusatzgelenke: keine ungültigen Zahlen, nichts überdreht, Kiefer geht nur auf, Standbein bleibt gestreckt.
local Posen = require("../src/shared/MonsterPosen")
local Hasan = require("../src/shared/HasanPosen")

local TEMPO = { Streife = 7, Suche = 5, Jagd = 15, Starren = 26 }
local GRENZE =
	{ Jaw = 40, Coat = 45, ["Left Knee"] = 60, ["Right Knee"] = 60, ["Left Ankle"] = 60, ["Right Ankle"] = 60 }

for _, zustand in Posen.ZUSTAENDE do
	local phase, dt, tempo = 0, 1 / 60, TEMPO[zustand] or 0
	local offen = 0
	for bild = 1, 60 * 30 do
		phase += Posen.schrittphase(zustand, tempo * dt)
		local pose = Posen.berechne(zustand, bild * dt, phase, tempo)
		local hals, rumpf = pose.Neck.x, pose.RootJoint.x
		assert(Hasan.ergaenze(pose, zustand, bild * dt, phase, tempo) == pose, "ergaenze muss dieselbe Pose liefern")
		assert(pose.Neck.x == hals and pose.RootJoint.x == rumpf, "Kopf und Rumpf gehören MonsterPosen")
		for name, g in pose do
			for _, achse in { "x", "y", "z", "hoch" } do
				local wert = (g :: any)[achse]
				assert(wert == wert, `{zustand}: {name}.{achse} ist keine Zahl`)
				assert(math.abs(wert) <= (GRENZE[name] or 135), `{zustand}: {name}.{achse} = {wert} ist verrenkt`)
			end
		end
		local kiefer, l, r = pose.Jaw.x, pose["Left Knee"].x, pose["Right Knee"].x
		assert(kiefer <= 0.001, `{zustand}: der Kiefer schlägt durch den Oberkiefer ({kiefer})`)
		offen = math.max(offen, -kiefer)
		assert(l <= 0 and r >= 0, `{zustand}: ein Knie knickt in die falsche Richtung`)
		assert(l == 0 or r == 0, `{zustand}: beide Füße in der Luft`)
	end
	assert(zustand ~= "Fang" or offen > 30, "beim Fang muss das Maul weit offen sein")
	assert(zustand ~= "Sockel" or offen == 0, "auf dem Sockel bleibt das Maul zu")
end
for _, name in Hasan.RUCKHAFT do
	assert(table.find(Hasan.GELENKE, name), name .. " fehlt in GELENKE")
end
print("Hasanposen: ok")
