-- Nacht 2, Hasans Kirmes. Wartet auf die Gruppe, lädt die 3D-Teile und startet die Runde.
local Server = script.Parent.Parent
local M = {}

function M.start(karte)
	require(Server.Fehlerbericht).start()
	-- „Zur Lobby“ hängt am Kassenhaus, gleich beim Startplatz
	require(Server.Heimweg).start(CFrame.new(-10.6, 6.5, 58) * CFrame.Angles(0, math.pi / 2, 0))
	-- Die Geheimtüren ersetzen ein Stück Wand, deshalb vor den 3D-Teilen
	local tueren = require(Server.Kirmes.Tueren).bauen(karte)
	task.spawn(function()
		require(Server.Ausstattung).laden(karte)
	end)
	require(Server.Kirmes.Buden).oeffne(karte)
	require(Server.Ankunft).warte()
	local Speicher = require(Server.Speicher)
	require(Server.Kirmes.Runde).start(karte, {
		warten = 30,
		tueren = tueren,
		geschafft = function(gut)
			for _, p in game:GetService("Players"):GetPlayers() do
				Speicher.geschafft(p, "Kirmes", gut)
			end
		end,
	})
end

return M
