-- Gegenstück zu Server.server.luau für das Handy. Auch dieses Skript gibt es im fertigen Spiel nicht.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Client = script.Parent:WaitForChild("Client")
require(Client:WaitForChild("Kirmes"):WaitForChild("Start")).start(workspace:WaitForChild("Kirmes"))
