-- Reine Rechnungen, die Server und Handy gleich machen: Flug eines Balls und Weg eines Besuchers.
local Zahlen = require(script.Parent.Zahlen)
local W = Zahlen.WURF
local M = {}

-- Ort des Balls nach t Sekunden
function M.ball(von, richtung, t)
	return von + richtung * (W.tempo * t) - Vector3.new(0, W.schwerkraft * t * t / 2, 0)
end

-- Welches Ziel der Ball zuerst trifft. ziele: Liste von Orten (oder nil-Lücken als false). Ergebnis: Nummer, Zeit
function M.treffer(von, richtung, ziele)
	local schritt = 1 / 120
	for i = 1, math.floor(W.dauer / schritt) do
		local t = i * schritt
		local ort = M.ball(von, richtung, t)
		if ort.Y < 0 then
			return nil, t
		end
		for nr, ziel in ziele do
			if ziel and (ziel - ort).Magnitude <= W.radius then
				return nr, t
			end
		end
	end
	return nil, W.dauer
end

-- weg: { von, nach, seit, tempo }. Ergebnis: Ort am Boden und ob er gerade geht
function M.gang(weg, jetzt)
	local strecke = weg.nach - weg.von
	local weit = strecke.Magnitude
	if weit < 0.01 then
		return weg.nach, false
	end
	local anteil = math.clamp((jetzt - weg.seit) * weg.tempo / weit, 0, 1)
	return weg.von + strecke * anteil, anteil > 0 and anteil < 1
end

return M
