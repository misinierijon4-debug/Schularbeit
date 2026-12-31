-- Mehr Spieler, mehr Aufgaben: rechnet aus, was sich bei 1 bis 4 Spielern ändert.
-- Nur Rechnung, damit es ohne Studio testbar ist. Die Zahlen stehen in Level/Fabrik.luau unter Gruppe.
local M = {}
function M.fuer(cfg, anzahl)
	local g = cfg.Gruppe
	local i = math.clamp(anzahl, 1, #g.Sicherungen)
	local tempo = {}
	for phase, v in cfg.Tempo do
		-- Rennend bleibt man immer schneller als Alan
		local grenze = math.max(v[2], cfg.Rennen - g.Vorsprung)
		tempo[phase] = { math.min(v[1] * g.Tempo[i], grenze), math.min(v[2] * g.Tempo[i], grenze) }
	end
	return {
		Ziel = g.Sicherungen[i],
		Tempo = tempo,
		Gedaechtnis = cfg.Gedaechtnis * g.Suche[i],
		Spinde = g.Spinde[i],
		Rohrpause = cfg.Rohrpause * g.Rohrpause[i],
	}
end
-- Jemand ist gegangen: So viele Sicherungen braucht der Rest noch. Nie mehr als vorher, und immer erfüllbar:
-- Was schon gefunden wurde, zählt, und der letzte Handgriff am Kasten bleibt übrig.
function M.weniger(cfg, anzahl, alt, gefunden, eingesetzt)
	return math.min(alt, math.max(M.fuer(cfg, anzahl).Ziel, gefunden, eingesetzt + 1))
end
return M
