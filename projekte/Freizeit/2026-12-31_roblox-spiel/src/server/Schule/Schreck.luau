-- Gemeinsame Uhr für alle Schrecke: höchstens einer in 90 Sekunden.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local M = {}
local letzter = nil
function M.darf()
	local jetzt = workspace:GetServerTimeNow()
	if not Regeln.darfSchreck(jetzt, letzter) then
		return false
	end
	letzter = jetzt
	return true
end
function M.runde()
	letzter = nil
end
return M
