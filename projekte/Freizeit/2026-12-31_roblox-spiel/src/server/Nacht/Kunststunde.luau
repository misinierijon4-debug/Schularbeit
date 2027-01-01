-- Die Testtür „Kunststunde“: wartet auf die Gruppe und startet die Stunde unverändert.
local Server = script.Parent.Parent
local M = {}

function M.start(karte)
	-- Der Heimweg hängt über der vernagelten vorderen Tür, also an der Ostwand (x -34, z 7)
	require(Server.Heimweg).start(CFrame.new(-34.2, 11.2, 7) * CFrame.Angles(0, -math.pi / 2, 0))
	require(Server.Ankunft).warte()
	require(Server.Kunststunde.Stunde).start(karte)
end

return M
