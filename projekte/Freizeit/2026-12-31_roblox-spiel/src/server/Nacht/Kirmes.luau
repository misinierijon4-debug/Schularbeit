-- Nacht 2, Hasans Kirmes (Prototyp: ein Akt). Wartet auf die Gruppe, lädt die 3D-Teile und startet die Runde.
-- In Naechte.luau ist die Nacht noch geschlossen.
local Server = script.Parent.Parent
local M = {}

function M.start(karte)
	-- „Zur Lobby“ hängt am Kassenhaus, gleich beim Startplatz
	require(Server.Heimweg).start(CFrame.new(-10.6, 6.5, 58) * CFrame.Angles(0, math.pi / 2, 0))
	task.spawn(function()
		require(Server.Ausstattung).laden(karte)
	end)
	require(Server.Kirmes.Buden).oeffne(karte)
	require(Server.Ankunft).warte()
	local Speicher = require(Server.Speicher)
	require(Server.Kirmes.Runde).start(karte, {
		geschafft = function(gut)
			for _, p in game:GetService("Players"):GetPlayers() do
				Speicher.geschafft(p, "Kirmes", gut)
			end
		end,
	})
end

return M
