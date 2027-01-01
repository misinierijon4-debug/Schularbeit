-- Alle Nächte an einer Stelle. Lobby, Reise, Start und Kartenbau lesen nur von hier.
-- Eine Nacht öffnen oder schließen: „offen“ ändern, danach ./pruefen.sh laufen lassen (es baut das Gitter neu).
-- Die Reihenfolge ist die Nummer des Aufzugs im Hof. Nummer 5 ist die kleine Testtür.
-- karte = Modell in ServerStorage.Karten (die Fabrik liegt von Anfang an in Workspace)
-- start = gleichnamiges Modul in src/server/Nacht und src/client/Nacht
local M = {
	STANDARD = "Fabrik", -- gilt immer, wenn etwas nicht stimmt
	LISTE = {
		{ schluessel = "Fabrik", name = "DIE FABRIK", offen = true, karte = "Fabrik", start = "Fabrik" },
		{ schluessel = "Kirmes", name = "HASANS KIRMES", offen = false, karte = "Kirmes", start = "Kirmes" },
		{
			schluessel = "Nachsitzen",
			name = "ROANS NACHSITZEN",
			offen = false,
			karte = "Nachsitzen",
			start = "Nachsitzen",
		},
		{
			schluessel = "Puppenhaus",
			name = "RITAS PUPPENHAUS",
			offen = false,
			karte = "Puppenhaus",
			start = "Puppenhaus",
		},
		{
			schluessel = "Kunststunde",
			name = "TEST: KUNSTSTUNDE",
			offen = true,
			karte = "Kunststunde",
			start = "Kunststunde",
			tuer = true, -- eine Tür im Hof statt eines Aufzugs
		},
	},
}

-- Der Eintrag zu einem Schlüssel oder nil. wert darf alles sein, auch etwas Gefälschtes
function M.finde(wert)
	for nr, nacht in M.LISTE do
		if nacht.schluessel == wert then
			return nacht, nr
		end
	end
	return nil
end

-- Nur bekannte und offene Nächte, sonst die Fabrik
function M.pruefe(wert)
	local nacht = type(wert) == "string" and M.finde(wert) or nil
	return nacht and nacht.offen == true and nacht or assert(M.finde(M.STANDARD))
end

function M.offen(nr)
	local nacht = M.LISTE[nr]
	return nacht ~= nil and nacht.offen == true
end

function M.tuer(nr)
	local nacht = M.LISTE[nr] :: any
	return nacht ~= nil and nacht.tuer == true
end

return M
