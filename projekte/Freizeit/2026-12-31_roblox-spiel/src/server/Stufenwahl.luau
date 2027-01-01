-- Im Aufzug stimmt jeder über die Schwierigkeit ab (Attribut „Stufe“ am Spieler). Es gilt die Mehrheit
-- der Gruppe, bei Gleichstand die leichtere Stufe. Die Knöpfe zeichnet client/Stufenwahl.luau.
local lager = game:GetService("ReplicatedStorage")
local stufen = require(lager:WaitForChild("Shared"):WaitForChild("Schwierigkeit"))
local M = {}

function M.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Stufenwahl"
	remote.Parent = lager
	remote.OnServerEvent:Connect(function(p, wert)
		local stufe = stufen.pruefe(wert)
		if stufe and p:GetAttribute("Portal") then
			p:SetAttribute("Stufe", stufe)
		end
	end)
end

function M.fuer(gruppe)
	local stimmen = {}
	for _, p in gruppe do
		table.insert(stimmen, p:GetAttribute("Stufe"))
	end
	return stufen.mehrheit(stimmen)
end

-- Gilt ab jetzt auf diesem Server. Der Client liest das Attribut und stellt seine Zahlen genauso ein
function M.gilt(stufe)
	stufe = stufen.pruefe(stufe) or stufen.STANDARD
	stufen.anwenden(require(lager.Shared.Config), stufe)
	lager:SetAttribute("Schwierigkeit", stufe)
end

return M
