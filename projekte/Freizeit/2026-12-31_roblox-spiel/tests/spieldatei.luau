-- Prüft die gebaute Datei. Start: lune run tests/spieldatei
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local spiel = roblox.deserializePlace(fs.readFile("spiel.rbxlx"))

local function erwarte(klasse: string, ...: string)
	local objekt: any = spiel
	for _, name in { ... } do
		objekt = objekt:FindFirstChild(name)
		assert(objekt, `{name} fehlt in der Spieldatei`)
	end
	assert(objekt.ClassName == klasse, `{objekt.Name} ist {objekt.ClassName} statt {klasse}`)
end

erwarte("Part", "Workspace", "Boden")
erwarte("SpawnLocation", "Workspace", "Start")
erwarte("Script", "ServerScriptService", "Server")
erwarte("LocalScript", "StarterPlayer", "StarterPlayerScripts", "Client")
erwarte("ModuleScript", "ReplicatedStorage", "Shared", "Config")
erwarte("ModuleScript", "ReplicatedStorage", "Shared", "Positionen")
print("Spieldatei: ok")
