-- Leitung zu den Bildschirmen für alles, was man zusammen macht (Rufe, Rolltor, Tresor, Kurbeln).
local shared = game:GetService("ReplicatedStorage")
local M = {}
local leitung
function M.start()
	leitung = Instance.new("RemoteEvent")
	leitung.Name = "Duo"
	leitung.Parent = shared
end
-- Nur an einen Spieler. Was andere nicht wissen sollen, geht nie an alle
function M.an(p, name, daten)
	leitung:FireClient(p, name, daten)
end
return M
