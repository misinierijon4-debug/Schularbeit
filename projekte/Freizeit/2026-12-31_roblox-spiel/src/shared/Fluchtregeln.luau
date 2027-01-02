-- Rechnung zu Fallgitter, Dampf und Dosenwurf. Ohne Roblox-Dienste, damit es ohne Studio testbar ist.
local M = {}
-- Ein Gitter: { lage = Mitte der Öffnung am Boden, Blick quer zur Wand, breite = Öffnung, unten = true }
-- Liegt ein Ort auf Höhe dieser Tür? Andere Stockwerke zählen nicht
local function hoehe(o)
	return o.Y > -2 and o.Y < 9
end
-- Steht er genau darunter?
function M.darunter(tor, ort, tiefe)
	local o = tor.lage:PointToObjectSpace(ort)
	return hoehe(o) and math.abs(o.Z) < tiefe and math.abs(o.X) < tor.breite / 2 + 1
end
-- Versperrt ein Gitter den geraden Weg? Dann der Punkt davor, an dem er stehen bleibt, sonst nil
local ABSTAND = 2.4
function M.halt(tore, von, nach)
	local bester, wo
	for _, tor in tore do
		if tor.unten then
			local a, b = tor.lage:PointToObjectSpace(von), tor.lage:PointToObjectSpace(nach)
			-- Auch wer nur an das Gitter heran will, bleibt mit etwas Abstand stehen
			local seite = a.Z >= 0 and 1 or -1
			if hoehe(a) and hoehe(b) and b.Z * seite < ABSTAND and math.abs(a.Z - b.Z) > 0.01 then
				local t = math.clamp(a.Z / (a.Z - b.Z), 0, 1)
				local x = a.X + (b.X - a.X) * t
				if math.abs(x) < tor.breite / 2 + 1 and (not bester or t < bester) then
					bester = t
					wo = tor.lage
						* Vector3.new(math.clamp(x, -tor.breite / 2 + 2, tor.breite / 2 - 2), a.Y, seite * ABSTAND)
				end
			end
		end
	end
	return wo
end
-- Ist ein Gitter zwischen zwei Leuten? Dann kann er nicht hindurchgreifen
function M.getrennt(tore, a, b)
	for _, tor in tore do
		if tor.unten then
			local p, q = tor.lage:PointToObjectSpace(a), tor.lage:PointToObjectSpace(b)
			if hoehe(p) and hoehe(q) and p.Z * q.Z <= 0 then
				local x = p.Z == q.Z and p.X or p.X + (q.X - p.X) * p.Z / (p.Z - q.Z)
				if math.abs(x) < tor.breite / 2 + 1 then
					return true
				end
			end
		end
	end
	return false
end
-- Steht er im Dampf? Das Ventil schaut in den Raum, durch die Wand dringt nichts
function M.imDampf(ventil, ort, radius)
	local o = ventil:PointToObjectSpace(ort)
	return o.Z < 0 and math.abs(o.Y) < 7 and Vector3.new(o.X, 0, o.Z).Magnitude < radius
end
-- Wo ist die Dose nach so vielen Sekunden?
function M.flug(von, tempo, schwere, zeit)
	return von + tempo * zeit - Vector3.new(0, schwere / 2 * zeit * zeit, 0)
end
-- Trifft sie ihn? wurzel: seine Mitte, etwa 3 Studs über dem Boden. Er ist 8,5 hoch
function M.trifft(dose, wurzel, radius)
	local d = dose - wurzel
	return d.Y > -3.6 and d.Y < 6.5 and Vector3.new(d.X, 0, d.Z).Magnitude < radius
end
return M
