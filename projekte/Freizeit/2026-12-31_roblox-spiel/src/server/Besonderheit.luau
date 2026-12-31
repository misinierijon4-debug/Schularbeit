-- Eine Besonderheit pro Nacht. Die erste Runde auf einem Server ist normal, danach gilt genau eine Karte.
-- Hier steht nur, welche gerade gilt. Was sie ändert, steht dort, wo es passiert:
-- Echo in Dosen.luau und Monster.luau, Guss und Lieferung in Runde.luau.
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Besonderheit
local M = {}
local topf, runden, aktuell, letzte = {}, 0, nil, nil

-- Aus einem Topf ziehen: So kommen alle drei Karten dran, bevor sich eine wiederholt
function M.ziehe()
	runden += 1
	aktuell = nil
	if runden == 1 then
		return nil
	end
	if #topf == 0 then
		topf = table.clone(cfg.Karten)
	end
	local i = math.random(#topf)
	if topf[i] == letzte then
		i = i % #topf + 1 -- nur gleich nach dem Auffüllen möglich
	end
	aktuell = table.remove(topf, i)
	letzte = aktuell
	return aktuell
end
function M.ist(name)
	return aktuell == name
end
return M
