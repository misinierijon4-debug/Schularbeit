-- Lädt die gemeinsamen Dateien der Kunststunde ohne Roblox
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local M = {}
local geladen = {}
local function lade(name)
	if not geladen[name] then
		local pfad = `src/shared/Kunststunde/{name}.luau`
		local eltern = setmetatable({}, {
			__index = function(_, kind)
				return kind
			end,
		})
		geladen[name] = luau.load(luau.compile(fs.readFile(pfad), { optimizationLevel = 2 }), {
			debugName = pfad,
			environment = {
				script = { Parent = eltern },
				require = lade,
				Vector3 = r.Vector3,
				CFrame = r.CFrame,
				Color3 = r.Color3,
			},
		})()
	end
	return geladen[name]
end
M.lade = lade
return M
