-- Einstieg auf dem Server für Nacht 2 „Hasans Kirmes“.
-- Lädt sofort die 3D-Bauteile der Kirmes, wartet auf die Gruppe und startet das Kirmes-Spiel.
local Server = script.Parent.Parent
local M = {}

function M.start(karte, stufe)
	-- Alle 19 3D-Modelle der Kirmes sofort nebenher laden
	task.spawn(require(Server.Ausstattung).laden, karte)
	-- Heimweg-Schild gut sichtbar neben dem Kassenhaus-Schalter (zeigt nach Osten zum Startplatz)
	require(Server.Heimweg).start(CFrame.new(-10.5, 6.4, 62.5) * CFrame.Angles(0, math.pi / 2, 0))
	local Ankunft = require(Server.Ankunft)
	Ankunft.warte()
	local aktivStufe = stufe or Ankunft.stufe()
	require(Server.Stufenwahl).gilt(aktivStufe)
	require(Server.Kirmes.Start).start(karte, aktivStufe)
end

return M
