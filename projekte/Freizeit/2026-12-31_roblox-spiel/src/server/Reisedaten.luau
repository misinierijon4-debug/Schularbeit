-- Was beim Wechsel zwischen Lobby und Spiel mitreist: die Sprache jedes Spielers, die Größe der Gruppe,
-- die Nacht und die Schwierigkeit.
-- Die Daten laufen über das Gerät des Spielers und sind fälschbar. Deshalb wird hier alles geprüft
-- und nichts anderes übernommen.
local Naechte = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Naechte"))
local M = { GRUPPE = 4, WARTEZEIT = 25 }

local function sprache(wert)
	return (wert == "de" or wert == "fr") and wert or nil
end

-- nacht: Schlüssel aus Naechte.luau, auf dem Weg in die Lobby nil. stufe: Schwierigkeit, nur für „Spiel“
function M.packen(spieler, nacht, stufe)
	local sprachen = {}
	for _, p in spieler do
		sprachen[tostring(p.UserId)] = sprache(p:GetAttribute("Sprache"))
	end
	return { Sprachen = sprachen, Anzahl = math.clamp(#spieler, 1, M.GRUPPE), Nacht = nacht, Stufe = stufe }
end

-- Ergebnis: Sprache (oder nil), Gruppengröße (1 bis 4, im Zweifel 1), Nacht (bekannt und offen, sonst Fabrik)
-- und Schwierigkeit, wie sie ankam (Ob es die Stufe gibt, prüft shared/Schwierigkeit.luau in Ankunft.luau)
function M.lesen(daten, nummer)
	if type(daten) ~= "table" then
		return nil, 1, Naechte.STANDARD, nil
	end
	local sprachen, anzahl = daten.Sprachen, daten.Anzahl
	local gewaehlt = type(sprachen) == "table" and sprache(sprachen[tostring(nummer)]) or nil
	if type(anzahl) ~= "number" or anzahl % 1 ~= 0 or anzahl < 1 or anzahl > M.GRUPPE then
		anzahl = 1
	end
	return gewaehlt, anzahl, Naechte.pruefe(daten.Nacht).schluessel, daten.Stufe
end

-- Sind alle da, oder wurde lange genug gewartet? seit = Ankunft des Ersten (nil: noch niemand)
function M.bereit(seit, jetzt, da, soll)
	return seit ~= nil and da > 0 and (da >= soll or jetzt - seit >= M.WARTEZEIT)
end

return M
