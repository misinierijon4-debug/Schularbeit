-- Krakelige Testzeichnungen, wie Kinder sie mit dem Finger malen könnten. Sie sind absichtlich NICHT aus den Vorlagen
-- abgeleitet: andere Maße, andere Zahl von Strahlen, offene Ecken, Zittern, schiefe Striche, zusammenhängende Striche.
-- Echte Kinderzeichnungen ersetzen sie nicht. Die kommen erst mit dem Test auf dem Handy.
local M = {}
local pi = math.pi

local function wuerfel(samen)
	return function(von, bis)
		samen = (samen * 1103515245 + 12345) % 2147483648
		return von + (bis - von) * samen / 2147483648
	end
end
local function linie(...)
	return { ... }
end
-- Ein Kreis, der selten ganz zugeht und nie ganz rund ist
local function ei(z, x, y, r)
	local rx, ry = r * z(0.82, 1.2), r * z(0.82, 1.2)
	local ab, ganz = z(0, 2 * pi), 2 * pi * z(0.86, 1.1) * (z(0, 1) < 0.5 and -1 or 1)
	local s, aus = {}, z(-0.12, 0.12)
	for i = 0, 18 do
		local w, k = ab + ganz * i / 18, 1 + aus * i / 18
		table.insert(s, { x + rx * k * math.cos(w), y + ry * k * math.sin(w) })
	end
	return s
end

local MALT = {}
function MALT.Sonne(z)
	local r, n = z(38, 75), math.floor(z(5, 13))
	local s = { ei(z, 0, 0, r) }
	local luecke, lang, dreh = z(-4, 22), z(28, 75), z(0, 2)
	for i = 1, n do
		local w = dreh + i * 2 * pi / n + z(-0.16, 0.16)
		local a, b = r + luecke + z(-6, 6), r + luecke + lang * z(0.7, 1.3)
		local v = w + z(-0.12, 0.12)
		local p, q = { a * math.cos(w), a * math.sin(w) }, { b * math.cos(v), b * math.sin(v) }
		table.insert(s, z(0, 1) < 0.5 and linie(p, q) or linie(q, p))
	end
	if z(0, 1) < 0.2 then -- mit Gesicht
		table.insert(s, linie({ -r * 0.4, r * 0.3 }, { 0, r * 0.5 }, { r * 0.4, r * 0.3 }))
	end
	return s
end
function MALT.Tuer(z)
	local b, h = z(85, 130), z(175, 235)
	local function e(k)
		return z(-k, k)
	end
	local s
	local art = z(0, 1)
	if art < 0.45 then -- in einem Zug
		s = {
			linie({ e(6), h + e(8) }, { e(8), e(8) }, { b + e(8), e(8) }, { b + e(8), h + e(8) }, { e(10), h + e(10) }),
		}
	elseif art < 0.75 then -- vier einzelne Striche, die sich nicht genau treffen
		s = {
			linie({ e(8), e(10) }, { e(8), h + e(12) }),
			linie({ b + e(8), e(10) }, { b + e(8), h + e(12) }),
			linie({ e(12), e(8) }, { b + e(12), e(8) }),
			linie({ b + e(12), h + e(8) }, { e(12), h + e(8) }),
		}
	else -- unten offen
		s = { linie({ e(8), h + e(8) }, { e(8), e(8) }, { b + e(8), e(8) }, { b + e(8), h + e(12) }) }
	end
	if z(0, 1) < 0.7 then
		local kx = z(0, 1) < 0.5 and b * 0.8 or b * 0.2
		table.insert(s, ei(z, kx, h * z(0.45, 0.6), z(5, 11)))
	end
	return s
end
function MALT.Strichmann(z)
	local k = z(20, 42)
	local hals, huefte = 2 * k, 2 * k + z(60, 95)
	local m = z(-6, 6)
	local s = { ei(z, 0, k, k), linie({ 0, hals + z(-5, 5) }, { m, huefte }) }
	local schulter, arm = hals + z(8, 26), z(34, 58)
	if z(0, 1) < 0.4 then
		local y = z(-8, 8)
		table.insert(s, linie({ -arm, schulter + y }, { arm, schulter - y }))
	else
		local hoch = z(-32, 36)
		table.insert(s, linie({ 0, schulter }, { -arm, schulter + hoch }))
		table.insert(s, linie({ arm * z(0.8, 1.2), schulter + hoch * z(0.7, 1.3) }, { 0, schulter }))
	end
	local bein, weit = z(50, 85), z(20, 44)
	if z(0, 1) < 0.5 then
		table.insert(s, linie({ -weit, huefte + bein }, { m, huefte }, { weit, huefte + bein * z(0.85, 1.15) }))
	else
		table.insert(s, linie({ m, huefte }, { -weit, huefte + bein }))
		table.insert(s, linie({ m, huefte }, { weit, huefte + bein * z(0.85, 1.15) }))
	end
	return s
end
function MALT.Bruecke(z)
	local b, h = z(200, 270), z(55, 105)
	local y = z(-10, 10)
	local s = { linie({ 0, y }, { b / 2, z(-6, 6) }, { b, -y }) }
	local innen, tief, bogen = z(8, 34), z(6, 20), {}
	for i = 0, 14 do
		local w = -pi + pi * i / 14
		table.insert(bogen, { b / 2 + (b / 2 - innen) * math.cos(w), h + (h - tief) * math.sin(w) })
	end
	table.insert(s, bogen)
	local art = z(0, 1)
	if art < 0.55 then
		table.insert(s, linie({ z(-4, 6), y }, { z(-6, 6), h + z(-8, 8) }))
		table.insert(s, linie({ b + z(-6, 4), h + z(-8, 8) }, { b + z(-4, 4), -y }))
	elseif art < 0.75 then
		for _, x in { 0.14, 0.86 } do
			table.insert(s, linie({ b * x, 0 }, { b * x + z(-4, 4), h * z(0.4, 0.65) }))
		end
	end
	return s
end

-- Zittern, Schieflage und Größe für alle. Liefert Bildpunkte auf einer Malfläche von 800 x 400
function M.male(art, samen)
	local z = wuerfel(samen * 7919 + #art * 104729)
	for _ = 1, 5 do
		z(0, 1)
	end
	local striche = MALT[art](z)
	local schief, zittern = z(-0.17, 0.17), z(0.5, 4)
	local k, kx = z(0.55, 1.35), z(0.9, 1.1)
	local c, n = math.cos(schief), math.sin(schief)
	local aus, x1, y1 = {}, math.huge, math.huge
	for _, s in striche do
		local neu, f, g, p1, p2 = {}, z(0.02, 0.06), z(0.02, 0.06), z(0, 6), z(0, 6)
		local weg = 0
		for i = 1, #s do
			local a, b = s[i], s[math.min(i + 1, #s)]
			local l = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			for u = 0, math.max(l - 1, 0), 7 do
				local x, y = a[1] + (b[1] - a[1]) * u / math.max(l, 1), a[2] + (b[2] - a[2]) * u / math.max(l, 1)
				x += zittern * math.sin((weg + u) * f + p1) + z(-0.8, 0.8)
				y += zittern * math.sin((weg + u) * g + p2) + z(-0.8, 0.8)
				table.insert(neu, { k * kx * (x * c - y * n), k * (x * n + y * c) })
			end
			weg += l
		end
		for _, p in neu do
			x1, y1 = math.min(x1, p[1]), math.min(y1, p[2])
		end
		table.insert(aus, neu)
	end
	local ox, oy = z(5, 300), z(5, 40)
	for _, s in aus do
		for _, p in s do
			p[1] = math.clamp(p[1] - x1 + ox, 0, 800)
			p[2] = math.clamp(p[2] - y1 + oy, 0, 400)
		end
	end
	-- Reihenfolge der Striche mischen
	for i = #aus, 2, -1 do
		local j = math.floor(z(1, i + 0.999))
		aus[i], aus[j] = aus[j], aus[i]
	end
	return aus
end

-- Dinge, die keine der Formen sind
function M.unfug(samen)
	local z = wuerfel(samen * 6007 + 17)
	z(0, 1)
	local art, s = samen % 8, {}
	if art == 0 then -- nur ein Kreis
		s = { ei(z, 200, 200, 90) }
	elseif art == 1 then -- ein Strich
		s = { linie({ 50, 60 }, { 400, z(50, 300) }) }
	elseif art == 2 then -- Gekritzel
		s = { {} }
		for _ = 1, 30 do
			table.insert(s[1], { z(50, 500), z(20, 380) })
		end
	elseif art == 3 then -- ein Kreuz
		s = { linie({ 100, 100 }, { 300, 300 }), linie({ 300, 100 }, { 100, 300 }) }
	elseif art == 4 then -- Zickzack
		s = { {} }
		for i = 0, 8 do
			table.insert(s[1], { 50 + i * 45, i % 2 == 0 and 100 or 260 + z(-20, 20) })
		end
	elseif art == 5 then -- Dreieck
		s = { linie({ 100, 300 }, { 250, 60 }, { 400, 300 }, { 100, 300 }) }
	elseif art == 6 then -- Herz
		s = { linie({ 250, 320 }, { 110, 170 }, { 140, 80 }, { 250, 130 }, { 360, 80 }, { 390, 170 }, { 250, 320 }) }
	else -- Buchstaben
		s = {
			linie({ 50, 300 }, { 50, 100 }, { 130, 200 }, { 210, 100 }, { 210, 300 }),
			linie({ 260, 300 }, { 330, 100 }, { 400, 300 }),
			linie({ 290, 220 }, { 370, 220 }),
		}
	end
	return s
end
return M
