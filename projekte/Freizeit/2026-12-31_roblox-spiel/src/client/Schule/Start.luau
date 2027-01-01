-- Das Handy in der Schule: bewegt Türen und Spinde und wechselt die Bilder im Kunstraum.
-- Läuft nicht von selbst los: Erst start(map) beginnt etwas.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Dreher = require(script.Parent.Dreher)
local Bilder = require(script.Parent.Bilder)
local M = {}
function M.start(map)
	local dinge = {}
	for _, ding in CollectionService:GetTagged("Ding") do
		if ding:IsDescendantOf(map) then
			local art = ding:GetAttribute("Art")
			dinge[art] = dinge[art] or {}
			table.insert(dinge[art], ding)
		end
	end
	local dreher, bilder = Dreher.neu(dinge), Bilder.neu(dinge)
	RunService.RenderStepped:Connect(function(dt)
		dreher.schritt(workspace:GetServerTimeNow())
		local kamera = workspace.CurrentCamera.CFrame
		bilder.schritt(kamera.Position, kamera.LookVector, dt)
	end)
	return { runde = bilder.runde }
end
return M
