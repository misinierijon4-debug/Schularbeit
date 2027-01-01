-- Macht aus dem, was der Finger gemalt hat, das kleine Paket für den Server: höchstens 64 Punkte.
-- Reine Rechnung ohne Roblox, damit der Test dieselbe Datei benutzt.
local Malen = require(script.Parent.Zahlen).Malen
local M = {}

local function laenge(s)
	local l = 0
	for i = 2, #s do
		l += math.sqrt((s[i][1] - s[i - 1][1]) ^ 2 + (s[i][2] - s[i - 1][2]) ^ 2)
	end
	return l
end
M.laenge = laenge

-- Verteilt n Punkte gleichmäßig auf einen Strich
function M.verteile(s, n)
	local gesamt = laenge(s)
	if gesamt == 0 or n < 2 then
		return { { s[1][1], s[1][2] } }
	end
	local aus, i, weg = { { s[1][1], s[1][2] } }, 2, 0
	for k = 1, n - 2 do
		local ziel = gesamt * k / (n - 1)
		while true do
			local a, b = s[i - 1], s[i]
			local l = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			if weg + l >= ziel or i == #s then
				local u = l > 0 and math.min((ziel - weg) / l, 1) or 0
				table.insert(aus, { a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u })
				break
			end
			weg += l
			i += 1
		end
	end
	table.insert(aus, { s[#s][1], s[#s][2] })
	return aus
end

-- striche: Listen von { x, y } in Bildpunkten, größe der Malfläche.
-- Liefert { { x1, y1, x2, y2, ... }, ... } in ganzen Zahlen von 0 bis 1000, das Seitenverhältnis bleibt.
function M.packe(striche, breite, hoehe)
	local liste = {}
	for _, s in striche do
		if #s > 0 then
			table.insert(liste, { s = s, l = laenge(s), nr = #liste })
		end
	end
	-- Zu viele Striche: Die kürzesten fallen weg
	table.sort(liste, function(a, b)
		return a.l == b.l and a.nr < b.nr or a.l > b.l
	end)
	while #liste > Malen.Striche do
		table.remove(liste)
	end
	local gesamt = 0
	for _, e in liste do
		gesamt += e.l
	end
	local frei, k = Malen.Punkte - 2 * #liste, Malen.Raster / math.max(breite, hoehe, 1)
	local paket = {}
	for _, e in liste do
		local flach = {}
		for _, p in M.verteile(e.s, 2 + (gesamt > 0 and math.floor(frei * e.l / gesamt) or 0)) do
			table.insert(flach, math.clamp(math.round(p[1] * k), 0, Malen.Raster))
			table.insert(flach, math.clamp(math.round(p[2] * k), 0, Malen.Raster))
		end
		table.insert(paket, flach)
	end
	return paket
end

-- Prüft ein Paket vom Handy. Liefert Striche aus { x, y } oder nil und den Grund. Alles Unerwartete prallt ab.
function M.pruefe(paket)
	if type(paket) ~= "table" then
		return nil, "Art"
	end
	local anzahl = #paket
	if anzahl < 1 or anzahl > Malen.Striche then
		return nil, "Striche"
	end
	local punkte = 0
	for i = 1, anzahl do
		local flach = paket[i]
		if type(flach) ~= "table" or #flach < 2 or #flach % 2 ~= 0 then
			return nil, "Art"
		end
		punkte += #flach / 2
		if punkte > Malen.Punkte then
			return nil, "Punkte"
		end
	end
	local striche, x1, y1, x2, y2 = {}, math.huge, math.huge, -math.huge, -math.huge
	for i = 1, anzahl do
		local flach, s = paket[i], {}
		for k = 1, #flach, 2 do
			local x, y = flach[k], flach[k + 1]
			if type(x) ~= "number" or type(y) ~= "number" then
				return nil, "Art"
			end
			-- NaN ist mit nichts vergleichbar und fällt hier mit heraus
			if not (x >= 0 and x <= Malen.Raster and y >= 0 and y <= Malen.Raster) then
				return nil, "Bereich"
			end
			x1, y1, x2, y2 = math.min(x1, x), math.min(y1, y), math.max(x2, x), math.max(y2, y)
			table.insert(s, { x, y })
		end
		striche[i] = s
	end
	if punkte < 6 or math.max(x2 - x1, y2 - y1) < Malen.Mindestgroesse then
		return nil, "Klein"
	end
	return striche
end

return M
