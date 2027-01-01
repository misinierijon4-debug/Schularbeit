-- Welche Musik passt gerade? Reine Regeln ohne Roblox-Aufrufe (tests/musik.luau prüft sie).
local M = {
	STUECKE = { "Lobby", "Suche", "Spannung", "Jagd", "Flucht" },
	NAH = 42, -- ab hier (Studs) mischt sich die Spannung dazu
	JAGD = 75, -- so weit weg hört man die Jagdmusik noch
	NACHLAUF = 2.5, -- so viele Sekunden läuft sie weiter, damit sie nicht flackert
}

-- z: art, still (Film oder Reise), aktiv (Runde läuft), phase, gefangen, abstand, jagd (Abstand eines jagenden Alan),
-- jagdBis und jetzt. Ergebnis: Lautstärke von 0 bis 1 je Stück und das neue jagdBis
function M.wahl(z)
	local laut = {}
	for _, name in M.STUECKE do
		laut[name] = 0
	end
	local bis = z.jagdBis or 0
	if z.still then
		return laut, 0
	elseif z.art == "Lobby" then
		laut.Lobby = 1
		return laut, 0
	elseif z.art ~= "Spiel" or not z.aktiv then
		return laut, 0
	end
	if z.gefangen then
		laut.Suche = 0.5
		return laut, 0
	end
	if z.jagd < M.JAGD then
		bis = z.jetzt + M.NACHLAUF
	end
	if z.phase == "Flucht" or z.phase == "Tor" then
		laut.Flucht = 1
	elseif z.jetzt < bis then
		laut.Jagd = 1
	else
		local nah = math.clamp((M.NAH - z.abstand) / (M.NAH - 14), 0, 1)
		laut.Spannung = nah
		laut.Suche = 1 - 0.7 * nah
	end
	return laut, bis
end
return M
