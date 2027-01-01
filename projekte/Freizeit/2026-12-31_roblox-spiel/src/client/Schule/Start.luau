-- Das Handy in der Schule: bewegt Türen und Spinde und wechselt die Bilder im Kunstraum.
-- Läuft nicht von selbst los: Erst start(map) beginnt etwas.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Dreher = require(script.Parent.Dreher)
local Bilder = require(script.Parent.Bilder)
local Kreideblick = require(script.Parent.Kreideblick)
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
	local dreher, bilder, kreide = Dreher.neu(dinge), Bilder.neu(dinge), Kreideblick.neu(dinge)
	RunService.RenderStepped:Connect(function(dt)
		dreher.schritt(workspace:GetServerTimeNow())
		local kamera = workspace.CurrentCamera.CFrame
		bilder.schritt(kamera.Position, kamera.LookVector, dt)
		kreide.schritt(kamera.Position, kamera.LookVector, dt)
	end)
	return {
		runde = function()
			bilder.runde()
			kreide.runde()
		end,
	}
end
return M
