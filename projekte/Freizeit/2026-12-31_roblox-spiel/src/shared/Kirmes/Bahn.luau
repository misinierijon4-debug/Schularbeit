-- Reine Rechnungen, die Server und Handy gleich machen: Flug eines Balls und Weg eines Besuchers.
local Zahlen = require(script.Parent.Zahlen)
local W = Zahlen.WURF
local M = {}

-- Ort des Balls nach t Sekunden
function M.ball(von, richtung, t)
	return von + richtung * (W.tempo * t) - Vector3.new(0, W.schwerkraft * t * t / 2, 0)
end

-- Richtung, mit der ein Ball von „von“ genau in „ziel“ ankommt
function M.zielen(von, ziel)
	local soll = ziel
	for _ = 1, 12 do
		local t = (soll - von).Magnitude / W.tempo
		soll = ziel + Vector3.new(0, W.schwerkraft * t * t / 2, 0)
	end
	return (soll - von).Unit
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

-- Welches Bild (1 bis 6) oben unter dem Zeiger steht. Das Rad dreht im Uhrzeigersinn
function M.radbild(winkel)
	return math.floor((-winkel + 30) % 360 / 60) + 1
end

-- Wo das Licht im Kessel t Sekunden nach dem Beginn steht, in Grad. Es wird mal schneller, mal langsamer und kehrt um
function M.licht(t)
	return (150 * math.sin(t * 0.55) + 75 * math.sin(t * 0.23 + 1)) % 360
end

-- Kleinster Abstand zweier Winkel in Grad
function M.abstand(a, b)
	return math.abs((a - b + 180) % 360 - 180)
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
