-- Schreibt Spielposen als JSON für licht.py und pruefung.py. Start: lune run posen <Ziel.json>
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Posen = require("../../../src/shared/MonsterPosen")
local Hasan = require("../../../src/shared/HasanPosen")

local TEMPO = { Streife = 7, Suche = 5, Jagd = 15, Starren = 26 }
local aus = {}
for _, zustand in Posen.ZUSTAENDE do
	local reihe = {}
	local phase, tempo = 0, TEMPO[zustand] or 0
	for bild = 1, 48 do
		local t = bild * 0.11
		phase += Posen.schrittphase(zustand, tempo * 0.11)
		local pose = Posen.berechne(zustand, t, phase, tempo)
		table.insert(reihe, Hasan.ergaenze(pose, zustand, t, phase, tempo))
	end
	aus[zustand] = reihe
end
fs.writeFile(process.args[1], serde.encode("json", aus))
