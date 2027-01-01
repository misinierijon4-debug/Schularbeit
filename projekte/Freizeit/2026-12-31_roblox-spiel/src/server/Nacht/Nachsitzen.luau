-- Einstieg auf dem Server für Nacht 3 „Roans Nachsitzen“.
local Server = script.Parent.Parent
local M = {}

function M.start(karte, stufe)
	-- Heimweg-Schild im Foyer, damit jeder für sich zurück in die Lobby kann
	require(Server.Heimweg).start(CFrame.new(0, 7.2, 58))
	local Ankunft = require(Server.Ankunft)
	Ankunft.warte()
	local aktivStufe = stufe or Ankunft.stufe()
	require(Server.Stufenwahl).gilt(aktivStufe)
	require(Server.Nachsitzen.Start).start(karte, aktivStufe)
end

return M
