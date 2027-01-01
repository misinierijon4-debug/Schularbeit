-- Prüft zwei gebaute Spieldateien: Im fertigen Spiel läuft von der Kunststunde nichts los, in ihrem eigenen Ort genau zwei Skripte.
-- Start: lune run tests/kunststunde/autostart <fertiges Spiel.rbxl> <kunststunde.rbxl>
local fs = require("@lune/fs")
local process = require("@lune/process")
local r = require("@lune/roblox")
local function skripte(datei)
	local liste, module = {}, 0
	for _, o in r.deserializePlace(fs.readFile(datei)):GetDescendants() do
		local hier = string.find(o:GetFullName(), "Kunststunde") ~= nil
		if hier and (o.ClassName == "Script" or o.ClassName == "LocalScript") then
			table.insert(liste, o:GetFullName())
		elseif hier and o.ClassName == "ModuleScript" then
			module += 1
		end
	end
	return liste, module
end
local im_spiel, module = skripte(process.args[1])
assert(module > 10, "Falsche Datei?")
assert(#im_spiel == 0, "Läuft im fertigen Spiel von selbst los: " .. table.concat(im_spiel, ", "))
local eigen = skripte(process.args[2])
assert(#eigen == 2, "Im eigenen Ort starten Server und Handy")
print("Im fertigen Spiel startet nichts von selbst, im eigenen Ort genau zwei Skripte.")
