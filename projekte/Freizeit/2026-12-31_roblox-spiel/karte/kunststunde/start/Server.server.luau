-- Startet die Kunststunde als eigenen Ort. Dieses Skript steckt nur in kunststunde.project.json,
-- im fertigen Spiel kommt es nicht vor. Deshalb läuft dort nichts von selbst los.
local ServerScriptService = game:GetService("ServerScriptService")
require(ServerScriptService:WaitForChild("Server"):WaitForChild("Kunststunde"):WaitForChild("Stunde")).start(
	workspace:WaitForChild("Kunststunde")
)
