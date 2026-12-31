-- Wie nah ist Alan, und wo? Rechnung für Herzklopfen und Warnring, ohne Roblox-Dienste (tests/naehe.luau).
local M = {}
local FLACH = Vector3.new(1, 0, 1)
-- 1 = dieselbe Ebene, 0 = ein anderes Stockwerk. Auf Treppe und Rampe geht es fließend über
function M.ebene(cfg, hoehe)
	return math.clamp((cfg.Stockwerk - math.abs(hoehe)) / (cfg.Stockwerk - cfg.Eben), 0, 1)
end
-- 0 = weit weg, 1 = direkt da
local function naeher(abstand, weit, nah)
	return math.clamp((weit - abstand) / (weit - nah), 0, 1)
end
function M.herz(cfg, ich, er)
	local d = er - ich
	-- Durch die Decke hört man es nur schwach
	return naeher(d.Magnitude, cfg.Herzweite, cfg.Ganznah) * (cfg.Decke + (1 - cfg.Decke) * M.ebene(cfg, d.Y))
end
-- Sekunden bis zum nächsten Schlag, Lautstärke und Tempo des Tons
function M.schlag(cfg, naehe)
	return cfg.Pause[1] + (cfg.Pause[2] - cfg.Pause[1]) * naehe,
		cfg.Laut[1] + (cfg.Laut[2] - cfg.Laut[1]) * naehe,
		1 + 0.45 * naehe
end
function M.ring(cfg, ich, er)
	local d = er - ich
	return naeher((d * FLACH).Magnitude, cfg.Ringweite, cfg.Ganznah) * M.ebene(cfg, d.Y)
end
-- Drehung des Pfeils in Grad: 0 = vorn (oben), 90 = rechts, 180 = hinten (unten), -90 = links.
-- rechts: die rechte Seite der Kamera. Die stimmt auch, wenn man nach oben oder unten schaut
function M.winkel(rechts, ich, er)
	local d = er - ich
	local seite = Vector3.new(rechts.X, 0, rechts.Z)
	if seite.Magnitude < 0.01 or (d * FLACH).Magnitude < 0.01 then
		return 0
	end
	seite = seite.Unit
	local vorn = Vector3.new(seite.Z, 0, -seite.X)
	return math.deg(math.atan2(d:Dot(seite), d:Dot(vorn)))
end
return M
