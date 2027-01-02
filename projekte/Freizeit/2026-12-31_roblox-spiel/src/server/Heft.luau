-- Ottos Heft in der Lobby: Am Aushang zwischen den Aufzügen kann jeder seine eigenen Zettel nachlesen.
-- Der Griff hängt am vorhandenen Teil „Zettel“, die Karte bleibt, wie sie ist. Das Bild macht client/Heft.luau.
local Speicher = require(script.Parent.Speicher)
local M = {}
function M.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Heft"
	remote.Parent = game:GetService("ReplicatedStorage")
	local liest = {}
	for _, o in workspace:WaitForChild("Lobby"):GetDescendants() do
		if o.Name == "Zettel" then
			local griff = Instance.new("ProximityPrompt")
			griff.Name = "Heftgriff"
			griff.ObjectText = "Ottos Heft"
			griff.ActionText = "Lesen"
			griff.MaxActivationDistance = 9
			griff.RequiresLineOfSight = false
			griff.HoldDuration = 0
			griff.Parent = o
			griff.Triggered:Connect(function(p)
				if liest[p] then
					return
				end
				liest[p] = true
				local stand = Speicher.heft(p)
				liest[p] = nil
				if p.Parent then
					remote:FireClient(p, "Heft", stand)
				end
			end)
		end
	end
end
return M
