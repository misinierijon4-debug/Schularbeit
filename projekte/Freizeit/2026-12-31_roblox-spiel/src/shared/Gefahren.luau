-- Zeit und Raum werden auf Server und Gerät aus derselben Uhr abgeleitet.
local M = {}
function M.front(c, now, start)
	return c.Nord + (now - start) * c.WellenTempo
end
function M.sicher(c, x, y, z)
	return (x >= -30 and x <= 30 and z >= -20) or (y >= c.Steghoehe and math.abs(x) <= 24 and z >= -116 and z <= -100)
end
-- Museum, Keller und die anderen Räume im Westen. Dorthin kommt die Welle nicht.
function M.imAnbau(x, z)
	return x < -80 or (x < -30 and z > -20)
end
function M.wellenfrei(c, x, y, z)
	return M.imAnbau(x, z) or M.sicher(c, x, y, z)
end
function M.treffer(c, vorher, jetzt)
	-- Relativbewegung zur Wellenfront. Auch ein langsamer Server überspringt keinen Treffer.
	return math.min(vorher, jetzt) <= 0 and math.max(vorher, jetzt) >= -c.Breite
end
function M.spind(c, alter, dt, pause)
	local neu = alter + (pause and 0 or dt)
	return neu, neu >= c.SpindWarnung, neu >= c.SpindEnde
end
function M.licht(c, zeit, dt, sichtbar)
	if not sichtbar then
		return 0, false
	end
	local neu = zeit + math.clamp(dt, 0, 0.22)
	return neu, neu >= c.Leuchten
end
function M.startbar(zustand, phase)
	return (phase == "Strom" or phase == "Rezept" or phase == "Kuehlen" or phase == "Schluessel")
		and (zustand == "Streife" or zustand == "Suche" or zustand == "Horchen")
end
return M
