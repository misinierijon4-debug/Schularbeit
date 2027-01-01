-- Einstieg auf dem Server für Nacht 3 „Roans Nachsitzen“.
-- Lädt sofort die 3D-Bauteile der Schule (Schulteile + Detailteile), wartet auf die Gruppe und startet die Runde.
local Server = script.Parent.Parent
local M = {}

function M.start(karte, stufe)
	task.spawn(require(Server.Ausstattung).laden, karte)
	-- Heimweg-Schild gut sichtbar im Klassenzimmer 1a neben der Tür
	require(Server.Heimweg).start(CFrame.new(-34.2, 7.6, 26) * CFrame.Angles(0, -math.pi / 2, 0))
	local Ankunft = require(Server.Ankunft)
	Ankunft.warte()
	local aktivStufe = stufe or Ankunft.stufe()
	require(Server.Stufenwahl).gilt(aktivStufe)
	require(Server.Nachsitzen.Start).start(karte, aktivStufe)
end

return M
