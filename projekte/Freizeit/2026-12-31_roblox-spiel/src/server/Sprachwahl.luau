-- Nimmt die gewählte Sprache jedes Spielers an (Attribut "Sprache": "de" oder "fr").
-- Das Fenster dazu kommt bei jedem Spielstart (client/Sprachwahl.luau).
local M = {}

function M.start()
	local wahl = Instance.new("RemoteEvent")
	wahl.Name = "Sprachwahl"
	wahl.Parent = game:GetService("ReplicatedStorage")
	wahl.OnServerEvent:Connect(function(p, sprache)
		if sprache == "de" or sprache == "fr" then
			p:SetAttribute("Sprache", sprache)
		end
	end)
end

return M
