-- Der endlose Flur als reine Rechnung: Wege um den Hof, freie Sicht, Plätze der Tafeln.
-- Server und Handy rechnen mit derselben Datei.
local Z = require(script.Parent.Zahlen)
local M = {}
local F, T = Z.Flur, Z.Tafel
local FLACH = Vector3.new(1, 0, 1)

-- Schneidet die Strecke a–b das Viereck von -r bis r?
local function schneidet(a, b, r)
	local von, bis = 0, 1
	for _, q in { { a.X, b.X - a.X }, { a.Z, b.Z - a.Z } } do
		if math.abs(q[2]) < 1e-6 then
			if math.abs(q[1]) >= r then
				return false
			end
		else
			local u, v = (-r - q[1]) / q[2], (r - q[1]) / q[2]
			von, bis = math.max(von, math.min(u, v)), math.min(bis, math.max(u, v))
		end
	end
	return von < bis
end
-- Freie Sicht im Flur: Nur die Hofwand steht im Weg
function M.sicht(a, b)
	return not schneidet(a, b, F.Innen)
end

-- Ecken von Roans Runde im Uhrzeigersinn (von oben gesehen), Füße auf dem Boden
M.ECKEN = {
	Vector3.new(-F.WegX, Z.Oben, -F.WegZ),
	Vector3.new(F.WegX, Z.Oben, -F.WegZ),
	Vector3.new(F.WegX, Z.Oben, F.WegZ),
	Vector3.new(-F.WegX, Z.Oben, F.WegZ),
}
-- Auf den Boden und weg von Wänden und Spinden, damit Roan nirgends hineinragt
function M.boden(p)
	local x, z = math.clamp(p.X, -29, 29), math.clamp(p.Z, -26, 26)
	if math.abs(x) < 24 and math.abs(z) < 24 then
		if math.abs(x) > math.abs(z) then
			x = x < 0 and -24 or 24
		else
			z = z < 0 and -24 or 24
		end
	end
	return Vector3.new(x, Z.Oben, z)
end
local function laenge(a, punkte)
	local l = 0
	for _, b in punkte do
		l += ((b - a) * FLACH).Magnitude
		a = b
	end
	return l
end
M.laenge = laenge
-- Kürzester Weg von a nach b um den Hof herum. Liste von Punkten, der letzte ist b
function M.nach(a, b)
	if not schneidet(a, b, 21.5) then
		return { b }
	end
	local bester, kurz
	for _, dreh in { 1, -1 } do
		for anfang = 1, 4 do
			if not schneidet(a, M.ECKEN[anfang], 21.5) then
				local liste, i = {}, anfang
				for _ = 1, 4 do
					table.insert(liste, M.ECKEN[i])
					if not schneidet(M.ECKEN[i], b, 21.5) then
						break
					end
					i = (i - 1 + dreh) % 4 + 1
				end
				table.insert(liste, b)
				local l = laenge(a, liste)
				if not kurz or l < kurz then
					bester, kurz = liste, l
				end
			end
		end
	end
	return bester or { b }
end

-- Ort und Blick auf einer Strecke nach t Sekunden, dazu: angekommen?
function M.ort(von, nach, tempo, t)
	local d = (nach - von) * FLACH
	local l = d.Magnitude
	if l < 0.01 then
		return nach, nil, true
	end
	local u = math.clamp(t * tempo / l, 0, 1)
	return von:Lerp(nach, u), d.Unit, u >= 1
end

-- Rund um den Hof nach Länge: s Studs hinter Ecke 1 im Uhrzeigersinn. Liefert Ort und Laufrichtung
M.RUNDE = 4 * (F.WegX + F.WegZ)
function M.ring(s)
	s %= M.RUNDE
	for i, a in M.ECKEN do
		local b = M.ECKEN[i % 4 + 1]
		local l = (b - a).Magnitude
		if s <= l then
			return a + (b - a).Unit * s, (b - a).Unit
		end
		s -= l
	end
	return M.ECKEN[1], Vector3.xAxis
end
-- Umgekehrt: Welche Stelle des Rings ist am nächsten?
function M.ringstelle(p)
	local beste, nah, vorher = 0, math.huge, 0
	for i, a in M.ECKEN do
		local b = M.ECKEN[i % 4 + 1]
		local l, u = (b - a).Magnitude, (b - a).Unit
		local t = math.clamp(((p - a) * FLACH):Dot(u), 0, l)
		local d = ((p - (a + u * t)) * FLACH).Magnitude
		if d < nah then
			beste, nah = vorher + t, d
		end
		vorher += l
	end
	return beste, nah
end
-- Vier Augen hoch an der Hofwand, eins je Seite. Z zeigt in den Flur
M.AUGEN = {}
for seite = 0, 3 do
	M.AUGEN[seite + 1] = CFrame.Angles(0, math.pi - seite * math.pi / 2, 0)
		* CFrame.new(0, Z.Auge.Hoch, Z.Auge.Wand + 0.5)
end

-- Die acht Rolltafeln: Ebene, X nach rechts, Z zum Betrachter im Flur
M.TAFELN = {}
for _, seite in { 0, 1, 2, 3 } do
	local dreh = CFrame.Angles(0, math.pi - seite * math.pi / 2, 0) -- Nord, Ost, Süd, West
	for _, s in { 1, -1 } do
		table.insert(M.TAFELN, dreh * CFrame.new(s * T.Seite, T.Mitte, T.Weit))
	end
end
-- Die Tafel in der Kreidewelt, an der Gefangene ihre Brücke malen
M.STRAFTAFEL = CFrame.new(Z.Strafe.Tafel, -114.4, -3.3)
-- Platz davor, Füße auf dem Boden
function M.davor(nr)
	local p = (M.TAFELN[nr] * CFrame.new(0, 0, 3.6)).Position
	return Vector3.new(p.X, Z.Oben, p.Z)
end
function M.naechste(ort, weit)
	local beste, abstand
	for nr, cf in M.TAFELN do
		local d = (cf.Position - ort).Magnitude
		if d <= (weit or math.huge) and (not abstand or d < abstand) then
			beste, abstand = nr, d
		end
	end
	return beste, abstand
end

return M
