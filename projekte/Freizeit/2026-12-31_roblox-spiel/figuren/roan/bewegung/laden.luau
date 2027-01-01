-- Lädt Roans Dateien außerhalb von Roblox (Tests und Vorschau).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")

local function datei(pfad: string, holen: any): any
	return luau.load(fs.readFile(pfad), {
		debugName = pfad,
		environment = {
			Vector3 = r.Vector3,
			CFrame = r.CFrame,
			Color3 = r.Color3,
			script = {
				Parent = {
					WaitForChild = function(s, _)
						return s
					end,
				},
			},
			require = holen,
		},
	})()
end

local Bewegung = datei("src/shared/Level/RoanBewegung.luau", nil)
local Posen = datei("src/shared/RoanPosen.luau", function()
	return Bewegung
end)
return { Posen = Posen, Bewegung = Bewegung }
