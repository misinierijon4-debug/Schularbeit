-- Rechnet mit der Batterie der Taschenlampe. Stand: 0 bis 100. Server und Bildschirm nutzen dieselben Regeln.
local M = {}
function M.verbrauche(stand, dt, cfg)
	return math.max(0, stand - 100 * dt / cfg.Haltbar)
end
-- Wie hell die Lampe noch ist, 1 = voll. Nie ganz dunkel.
function M.staerke(stand, cfg)
	return cfg.Rest + (1 - cfg.Rest) * math.clamp(stand / cfg.Schwach, 0, 1)
end
return M
