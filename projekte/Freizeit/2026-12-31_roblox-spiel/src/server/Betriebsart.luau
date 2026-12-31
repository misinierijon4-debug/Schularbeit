-- Ein Ort, zwei Betriebsarten: Der öffentliche Server ist die Lobby, jede Gruppe spielt auf einem eigenen Server.
-- Der Client liest das Attribut „Betriebsart“ in ReplicatedStorage („Lobby“ oder „Spiel“).
local M = {
	-- Schalter für Studio. „Lobby“: Lobby testen, der Aufzug startet die Runde auf demselben Server.
	-- „Spiel“: ohne Lobby sofort in die Fabrik.
	STUDIO = "Lobby",
}

function M.bestimme(studio, privatId, besitzer, schalter)
	if studio then
		return schalter == "Spiel" and "Spiel" or "Lobby"
	end
	-- Ein privater Server ohne Besitzer ist einer, den die Lobby für eine Gruppe geöffnet hat.
	-- Gekaufte private Server haben einen Besitzer und beginnen auch in der Lobby.
	return privatId ~= "" and besitzer == 0 and "Spiel" or "Lobby"
end

function M.jetzt()
	return M.bestimme(
		game:GetService("RunService"):IsStudio(),
		game.PrivateServerId,
		game.PrivateServerOwnerId,
		M.STUDIO
	)
end

function M.setze(art)
	game:GetService("ReplicatedStorage"):SetAttribute("Betriebsart", art)
end

return M
