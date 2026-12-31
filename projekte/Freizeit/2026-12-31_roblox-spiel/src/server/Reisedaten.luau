-- Was beim Wechsel zwischen Lobby und Spiel mitreist: die Sprache jedes Spielers und die Größe der Gruppe.
-- Die Daten laufen über das Gerät des Spielers und sind fälschbar. Deshalb wird hier alles geprüft
-- und nichts anderes übernommen.
local M = { GRUPPE = 4, WARTEZEIT = 25 }

local function sprache(wert)
	return (wert == "de" or wert == "fr") and wert or nil
end

function M.packen(spieler)
	local sprachen = {}
	for _, p in spieler do
		sprachen[tostring(p.UserId)] = sprache(p:GetAttribute("Sprache"))
	end
	return { Sprachen = sprachen, Anzahl = math.clamp(#spieler, 1, M.GRUPPE) }
end

-- Ergebnis: Sprache (oder nil) und Gruppengröße (1 bis 4, im Zweifel 1)
function M.lesen(daten, nummer)
	if type(daten) ~= "table" then
		return nil, 1
	end
	local sprachen, anzahl = daten.Sprachen, daten.Anzahl
	local gewaehlt = type(sprachen) == "table" and sprache(sprachen[tostring(nummer)]) or nil
	if type(anzahl) ~= "number" or anzahl % 1 ~= 0 or anzahl < 1 or anzahl > M.GRUPPE then
		anzahl = 1
	end
	return gewaehlt, anzahl
end

-- Sind alle da, oder wurde lange genug gewartet? seit = Ankunft des Ersten (nil: noch niemand)
function M.bereit(seit, jetzt, da, soll)
	return seit ~= nil and da > 0 and (da >= soll or jetzt - seit >= M.WARTEZEIT)
end

return M
