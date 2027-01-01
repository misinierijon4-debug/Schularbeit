-- Einstieg auf dem Server für Nacht 2 „Hasans Kirmes“.
local Server = script.Parent.Parent
local M = {}

function M.start(karte, stufe)
	-- Heimweg-Schild am Kassenhaus, damit jeder für sich zurück in die Lobby kann
	require(Server.Heimweg).start(CFrame.new(-16, 7.2, 63.2))
	local Ankunft = require(Server.Ankunft)
	Ankunft.warte()
	local aktivStufe = stufe or Ankunft.stufe()
	require(Server.Stufenwahl).gilt(aktivStufe)
	require(Server.Kirmes.Start).start(karte, aktivStufe)
end

return M
