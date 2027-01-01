-- Nacht 3, „Roans Nachsitzen“: wartet auf die Gruppe und startet den Prototyp (server/Nachsitzen/Spiel.luau).
local Server = script.Parent.Parent
local M = {}

function M.start(karte)
	-- Der Heimweg hängt über der vorderen Tür von Klasse 1a, innen an der Ostwand
	require(Server.Heimweg).start(CFrame.new(-34.9, 11.4, 7) * CFrame.Angles(0, -math.pi / 2, 0))
	workspace.Heimweg.Griff.ProximityPrompt.Style = Enum.ProximityPromptStyle.Custom -- gezeichnet von client/Anzeige.luau
	require(Server.Ankunft).warte()
	require(Server.Nachsitzen.Spiel).start(karte)
end

return M
