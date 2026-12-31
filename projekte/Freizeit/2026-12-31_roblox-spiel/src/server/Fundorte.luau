-- Die Fundmarken gehören zu den Raummodellen. Auch bei verschachtelten Modellen
-- wird nur der oberste Raumname weitergegeben, niemals ein Ziel durch die Wand.
local M = {}
function M.raum(map, marke)
	local o = marke.Parent
	while o and o ~= map and o.Parent ~= map do
		o = o.Parent
	end
	return o and o ~= map and o.Name or nil
end

function M.sicherungen(map, plaetze, kammer, ziel, solo, letzter)
	local eingang, andere = {}, {}
	for _, p in plaetze do
		table.insert(M.raum(map, p) == "Eingang" and eingang or andere, p)
	end
	local auswahl = {}
	local normal = ziel - (kammer and not solo and 1 or 0)
	local erster
	if normal > 0 and #eingang > 0 then
		local i = math.random(#eingang)
		if #eingang > 1 and eingang[i] == letzter then
			i = i % #eingang + 1
		end
		erster = table.remove(eingang, i)
		table.insert(auswahl, erster)
	end
	while #auswahl < normal do
		-- Auf kleinen Testkarten notfalls einen zweiten Eingangsplatz verwenden.
		local topf = #andere > 0 and andere or eingang
		if #topf == 0 then
			break
		end
		table.insert(auswahl, table.remove(topf, math.random(#topf)))
	end
	if kammer then
		table.insert(auswahl, kammer)
	end
	return auswahl, erster
end
return M
