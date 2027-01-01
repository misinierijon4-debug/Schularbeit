-- Bühne der fünf Rundenfilme. Setzt alles, was sich bewegt oder gemalt wird, als reine Funktion des Filmbilds.
-- Spiel (RundeSpiel.luau) und Vorschau (karte/filmnachsitzen/runde_film.py) benutzen dieselbe Bühne.
-- p liefert: strich, teil, gast, lampe, gesicht. Kein Roblox-Aufruf, läuft auch mit Lua 5.3.
local sin, cos, pi, max, min, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.sqrt
local X0 = -48
local KREIDE, ROT = { 1, 0.97, 0.89 }, { 0.86, 0.09, 0.06 }
local WARM = { 1, 0.62, 0.3 }

local function weich(t, a, b)
	local k = max(0, min(1, (t - a) / (b - a)))
	return k * k * (3 - 2 * k)
end
local function misch(a, b, k)
	return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k }
end
-- Feste „Zufallszahl“ zwischen 0 und 1
local function wuerfel(i, j)
	local v = sin(i * 12.9898 + j * 78.233) * 43758.5453
	return v - floor(v)
end
local function bogen(x, y, a, b, von, bis, n)
	local l = {}
	for i = 0, n do
		local w = von + (bis - von) * i / n
		l[#l + 1] = { x + a * cos(w), y + b * sin(w) }
	end
	return l
end
local function laenge(l)
	local s = 0
	for i = 2, #l do
		s = s + sqrt((l[i][1] - l[i - 1][1]) ^ 2 + (l[i][2] - l[i - 1][2]) ^ 2)
	end
	return s
end

-- Linienzüge auf der Tafel (Mitte 0/0). anteil = wie viel davon schon gemalt ist.
-- Ergebnis: Ort der Kreidespitze. Jeder Strich ist leicht krumm und verschieden dick.
local function male(p, zuege, farbe, dicke, anteil, z)
	local ganz = 0
	for _, l in ipairs(zuege) do
		ganz = ganz + laenge(l)
	end
	local rest = ganz * (anteil or 1)
	local spitze = zuege[1] and zuege[1][1]
	local nr = 0
	for _, l in ipairs(zuege) do
		for i = 2, #l do
			nr = nr + 1
			if rest <= 0 then
				return spitze
			end
			local a, b = l[i - 1], l[i]
			local s = sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			local k = min(1, rest / max(s, 0.0001))
			rest = rest - s
			spitze = { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k }
			local w = 0.004 * sin(nr * 7.1)
			p.strich(
				"Kreide",
				farbe,
				{ X0 + a[1] + w, 6.2 + a[2] - w, z or 0.93 },
				{ X0 + spitze[1] - w, 6.2 + spitze[2] + w, z or 0.93 },
				dicke * (1 + 0.16 * sin(nr * 19.4))
			)
		end
	end
	return spitze
end

-- Umriss von hinten und der Lehrer: dieselben Formen wie im Prototyp (shared/Kunststunde/Szene.luau)
local function mensch(x, y, h, art)
	local b = h * 0.17
	local function q(a, c)
		return { x + a * b, y + c * h }
	end
	local l = {
		bogen(x, y + h * 0.9, h * 0.095, h * 0.1, -pi / 2, 1.5 * pi, 10),
		{
			q(-0.45, 0.02),
			q(-0.5, 0.42),
			q(-0.8, 0.42),
			q(-1.25, 0.46),
			q(-1.05, 0.76),
			q(-0.4, 0.8),
			q(0.4, 0.8),
			q(1.05, 0.76),
			q(1.25, 0.46),
			q(0.8, 0.42),
			q(0.5, 0.42),
			q(0.45, 0.02),
		},
		{ q(-0.45, 0.02), q(-0.06, 0.02), q(0, 0.38), q(0.06, 0.02), q(0.45, 0.02) },
	}
	if art % 2 == 1 then -- Mütze
		l[#l + 1] = { { x - h * 0.1, y + h * 0.93 }, { x + h * 0.1, y + h * 0.93 } }
		l[#l + 1] = bogen(x, y + h * 1.035, h * 0.034, h * 0.034, 0, 2 * pi, 7)
	else -- Locken
		for s = -1, 1, 2 do
			l[#l + 1] = {
				{ x + s * h * 0.075, y + h * 0.985 },
				{ x + s * h * 0.113, y + h * 0.935 },
				{ x + s * h * 0.096, y + h * 0.885 },
				{ x + s * h * 0.117, y + h * 0.84 },
			}
		end
	end
	return l
end
local function lehrer(x, y, h, nett, lauf)
	local b = h * 0.12
	local function q(a, c)
		return { x + a * b, y + c * h }
	end
	local l = {
		{ q(-0.95, 0.84), q(-0.95, 1), q(0.95, 1), q(0.95, 0.84), q(-0.95, 0.84) },
		{ q(-0.5, 0.95), q(-0.42, 0.93) },
		{ q(0.42, 0.93), q(0.5, 0.95) },
		{ q(-0.6, 0.895), q(-0.3, 0.872), q(0.3, 0.872), q(0.6, 0.895) },
		{ q(-0.5, 1), q(-0.3, 1.05), q(0.1, 1), q(0.4, 1.04), q(0.7, 1) },
	}
	if nett then
		local s = 0.55 * sin(lauf)
		l[#l + 1] =
			{ q(-0.5, 0.42), q(-0.75, 0.78), q(-0.3, 0.82), q(0.3, 0.82), q(0.75, 0.78), q(0.5, 0.42), q(-0.5, 0.42) }
		l[#l + 1] = { q(-0.35, 0.42), q(-0.35 + s, 0.2), q(-0.35 + 1.5 * s, 0), q(0.05 + 1.5 * s, 0) }
		l[#l + 1] = { q(0.35, 0.42), q(0.35 - s, 0.2), q(0.35 - 1.5 * s, 0), q(0.75 - 1.5 * s, 0) }
		l[#l + 1] = { q(-0.75, 0.77), q(-1.25 - 0.4 * s, 0.6), q(-1.1 - 0.8 * s, 0.44) }
		local w = 0.05 * sin(lauf * 1.5) -- er winkt
		l[#l + 1] = { q(0.75, 0.77), q(1.45, 0.72), q(1.6 + 4 * w, 0.92) }
		-- Aktentasche
		local tx = -1.1 - 0.8 * s
		l[#l + 1] = { q(tx - 0.7, 0.42), q(tx + 0.7, 0.42), q(tx + 0.7, 0.28), q(tx - 0.7, 0.28), q(tx - 0.7, 0.42) }
	else
		table.insert(l, 2, {
			q(-0.5, 0),
			q(-0.7, 0.4),
			q(-1.3, 0.74),
			q(-0.3, 0.8),
			q(0.3, 0.8),
			q(1.3, 0.74),
			q(0.7, 0.4),
			q(0.5, 0),
		})
		table.insert(l, 3, { q(-1.3, 0.74), q(-2.3, 0.56), q(-1.6, 0.4), q(-1.3, 0.34) })
		table.insert(l, 4, { q(1.3, 0.74), q(2.3, 0.56), q(1.6, 0.4), q(1.3, 0.34) })
	end
	return l
end

-- Einfache Schreibschrift aus geraden Strichen, Kasten 1 breit und 1 hoch. Nur die Buchstaben der beiden Sätze.
local A = {
	B = { { 0.1, 0, 0.1, 1, 0.5, 1, 0.62, 0.78, 0.45, 0.54, 0.1, 0.52 }, { 0.45, 0.54, 0.68, 0.3, 0.5, 0, 0.1, 0 } },
	J = { { 0.2, 1, 0.65, 1 }, { 0.47, 1, 0.47, 0.18, 0.28, 0, 0.05, 0.16 } },
	i = { { 0.25, 0.55, 0.25, 0 }, { 0.25, 0.74, 0.26, 0.79 } },
	n = { { 0.1, 0.55, 0.1, 0 }, { 0.1, 0.38, 0.3, 0.56, 0.5, 0.4, 0.5, 0 } },
	g = {
		{ 0.52, 0.5, 0.25, 0.56, 0.08, 0.28, 0.25, 0.02, 0.52, 0.16 },
		{ 0.53, 0.56, 0.52, -0.2, 0.3, -0.36, 0.1, -0.24 },
	},
	l = { { 0.2, 1, 0.2, 0.08, 0.34, 0 } },
	e = { { 0.1, 0.3, 0.5, 0.32, 0.42, 0.52, 0.2, 0.54, 0.08, 0.28, 0.22, 0.02, 0.5, 0.08 } },
	c = { { 0.5, 0.48, 0.25, 0.55, 0.08, 0.28, 0.25, 0.02, 0.5, 0.1 } },
	h = { { 0.1, 1, 0.1, 0 }, { 0.1, 0.38, 0.3, 0.56, 0.5, 0.4, 0.5, 0 } },
	w = { { 0.02, 0.55, 0.16, 0, 0.32, 0.42, 0.48, 0, 0.62, 0.55 } },
	d = { { 0.5, 0.46, 0.25, 0.55, 0.08, 0.28, 0.25, 0.02, 0.5, 0.14 }, { 0.51, 1, 0.5, 0 } },
	r = { { 0.1, 0.55, 0.1, 0 }, { 0.1, 0.36, 0.26, 0.55, 0.44, 0.5 } },
	a = { { 0.5, 0.46, 0.25, 0.55, 0.08, 0.28, 0.25, 0.02, 0.5, 0.14 }, { 0.51, 0.55, 0.5, 0 } },
	v = { { 0.04, 0.55, 0.27, 0, 0.5, 0.55 } },
	s = { { 0.48, 0.48, 0.25, 0.56, 0.12, 0.42, 0.45, 0.2, 0.36, 0.02, 0.1, 0.06 } },
	t = { { 0.24, 0.85, 0.24, 0.1, 0.42, 0 }, { 0.06, 0.56, 0.44, 0.57 } },
	o = { { 0.27, 0.56, 0.08, 0.3, 0.26, 0.01, 0.48, 0.26, 0.27, 0.56 } },
	u = { { 0.1, 0.55, 0.12, 0.12, 0.28, 0, 0.5, 0.18 }, { 0.5, 0.55, 0.51, 0 } },
}
local function schrift(text, x, y, h)
	local l = {}
	for i = 1, #text do
		local c = text:sub(i, i)
		local b = h * 0.62
		for _, s in ipairs(A[c] or {}) do
			local zug = {}
			for j = 1, #s, 2 do
				local dy = 0.05 * sin(i * 1.9) -- tanzt ein wenig auf der Zeile
				zug[#zug + 1] = { x + s[j] * b * 1.25, y + (s[j + 1] + dy) * h }
			end
			l[#l + 1] = zug
		end
		x = x + b * ((c == "i" or c == "l") and 0.72 or c == " " and 0.6 or c == "w" and 1.2 or 1)
	end
	return l, x
end

-- Schwebender Staub im Licht
local function staub(p, t, mitte, weite, zahl, farbe)
	for i = 1, zahl do
		local function o(j, v)
			return mitte[j] + (((wuerfel(i, j) + t * v) % 1) * 2 - 1) * weite[j]
		end
		local d = 0.012 + 0.016 * wuerfel(i, 7)
		p.teil(
			"Block",
			"Kreide",
			farbe or KREIDE,
			{ o(1, 0.011) + 0.1 * sin(t + i), o(2, -0.016), o(3, 0.007) },
			{ d, d, d },
			{ i, t * 0.6 + i, 0 }
		)
	end
end

------------------------------------------------------------------ Gesicht auf dem Tafelkopf
local function gesicht(p, art, mund, blinzeln, dicke)
	dicke = dicke or 1
	local function zug(l, d, anteil)
		local n = #l - 1
		for i = 1, n do
			local k = min(1, (anteil or 1) * n - i + 1)
			if k > 0 then
				local a, b = l[i], l[i + 1]
				p.gesicht({ a[1], a[2] }, { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k }, d * dicke)
			end
		end
	end
	for s = -1, 1, 2 do
		if art == "froh" then
			zug(bogen(0.096 * s, 0.427, 0.041, 0.028, 0.15, 3, 8), 0.022)
		elseif blinzeln and blinzeln > 0.5 then
			zug({ { 0.1 * s - 0.05, 0.43 }, { 0.1 * s + 0.05, 0.43 } }, 0.02)
		else
			zug(bogen(0.1 * s, 0.43, 0.056, 0.072, 0, 2 * pi, 12), 0.018)
			zug({ { 0.1 * s, 0.46 }, { 0.1 * s, 0.422 } }, 0.03)
		end
	end
	zug(bogen(0, 0.315, 0.164, 0.116, 3.36, 6.05, 14), 0.032, mund)
	if art ~= "froh" then
		for i = -5, 5 do
			local a = i * 0.026
			local d = 0.315 - 0.116 * sqrt(1 - (a / 0.164) ^ 2)
			zug({ { a, d - 0.019 }, { a + 0.006, d + 0.033 } }, 0.012)
		end
	end
end

------------------------------------------------------------------ Kunst: Er malt euch
local PLAETZE = {
	{ { -2.2, 2.62 } },
	{ { -2.23, 2.62 }, { 0.28, 2.39 } },
	{ { -2.75, 2.55 }, { 0.5, 2.39 }, { -0.97, 1.75 } },
	{ { -3.05, 2.5 }, { 0.95, 2.4 }, { -1.6, 1.85 }, { -0.35, 1.7 } },
}
local M = {}
-- Was wann gemalt ist. Ergebnis: Spitze der Kreide, Anteil von euch, Anteil von ihm
local function kunststriche(p, t, n)
	local spitze
	local von, bis = 0.5, 3.55
	for i, v in ipairs(PLAETZE[n]) do
		local a = von + (bis - von) * (i - 1) / n
		local k = max(0, min(1, (t - a) / ((bis - von) / n - 0.16)))
		if k > 0 or i == 1 then
			spitze = male(p, mensch(v[1], -1.93, v[2], i), ROT, 0.05, k) or spitze
		end
	end
	local k = max(0, min(1, (t - 3.9) / 2))
	if k > 0 then
		spitze = male(p, lehrer(-0.97, -2, 4.1), ROT, 0.05, k) or spitze
	end
	return spitze
end
local STUMM = {}
for _, k in ipairs({ "strich", "teil", "gast", "lampe", "gesicht" }) do
	STUMM[k] = function() end
end
-- Wo die Fingerspitze sein soll (Weltkoordinaten). Weich, damit die Hand zwischen zwei Strichen nicht springt.
function M.spitze(z)
	if z.film == "Kunst" and z.nr == 1 then
		local x, y = 0, 0
		for i = -3, 3 do
			local s = kunststriche(STUMM, max(0.5, z.t + i * 0.035), z.spieler)
			x, y = x + s[1] / 7, y + s[2] / 7
		end
		local ab = weich(z.t, 5.9, 6.25)
		local auf = 1 - weich(z.t, 0.1, 0.5)
		return { X0 + x + 1.3 * ab, 6.2 + y + 0.5 * ab - 0.7 * auf, 1 + 0.9 * ab + 0.9 * auf }
	elseif z.film == "Gut" and z.nr == 2 then
		local t = z.t
		if t < 6.1 then -- wischt
			local x = -3.95 + 7.2 * weich(t, 4.2, 5.9)
			return { X0 + x, 6.35 + 0.42 * sin(t * 9) * weich(t, 4.1, 4.4), 1.25 }
		end
		local h = M.haken(STUMM, t) or { -4.5, 1.1 }
		local weg = weich(t, 7.2, 7.5) + 1 - weich(t, 5.95, 6.3)
		return { X0 + h[1] - 0.5 * weg, 6.2 + h[2] - 1.2 * weg, 1.05 + weg }
	end
end
-- Wo er steht, während er malt: ein Stück rechts neben der Hand
function M.stand(z)
	if z.film == "Kunst" and z.nr == 1 then
		local x = 0
		for i = -12, 12 do
			local s = kunststriche(STUMM, max(0.5, z.t + i * 0.05), z.spieler)
			x = x + s[1] / 25
		end
		local ab = weich(z.t, 5.5, 6.05)
		x = max(0.5, min(2.7, x + 2.75))
		return { X0 + x + (3.24 - x) * ab, 0.23, 3.11, pi }
	end
	return z.roan
end
function M.haken(p, t)
	local k = (t - 6.3) / 0.75
	if k > 0 then
		return male(p, { { { -4.48, 1.16 }, { -3.99, 0.62 }, { -3.06, 1.85 } } }, KREIDE, 0.1, k)
	end
end

-- Das Stück Kreide zwischen seinen Fingern
function M.stift(z, p, farbe)
	local s = M.spitze(z)
	p.strich("Stift", farbe, s, { s[1] + 0.16, s[2] - 0.1, s[3] + 0.34 }, 0.11)
end

local function kunst(z, p)
	local t, n = z.t, z.spieler
	kunststriche(p, t, n)
	if z.nr == 1 then
		M.stift(z, p, { 0.8, 0.1, 0.06 })
		staub(p, t, { X0 + 1, 6.2, 2.4 }, { 3.5, 2.2, 1.2 }, 30)
		p.lampe(1, { X0 + 1, 7.7, 5.5 }, { X0, 6, 1 }, { 0.73, 0.85, 1 }, 285 * z.licht, 4, 14)
		p.lampe(2, { X0 + 5, 9, 2 }, { X0 + 2, 6, 3 }, WARM, 430 * z.licht, 2, 12)
		p.lampe(3, { X0 - 8, 8, 4 }, { X0, 5, 1 }, { 0.33, 0.62, 0.96 }, 640 * z.licht, 3, 18)
		return
	end
	for i = 1, n do
		local x = (i - (n + 1) / 2) * (n > 2 and 2.5 or 3.46)
		local wank = 0.02 * sin(t * 2 + i)
		p.gast(i, { X0 + x, 0, 16 - 0.5 * (i % 2) * (n > 2 and 1 or 0) }, pi + wank)
	end
	gesicht(p, "starr", 1, 0, 1.15)
	staub(p, t, { X0, 6, 15 }, { 6, 3, 3 }, 40)
	local an = weich(t, 6.7, 7.5)
	p.lampe(1, { X0 - 5, 9, 16 }, { X0, 5, 19 }, { 0.27, 0.63, 1 }, 530, 3, 16)
	p.lampe(2, { X0 + 3, 7, 22 }, { X0, 5, 17 }, { 1, 0.38, 0.12 }, 250 + 680 * an, 3, 15)
	p.lampe(3, { X0, 4, 11 }, { X0, 5, 17 }, { 0.44, 0.71, 0.92 }, 190, 4, 12)
	p.lampe(4, { X0 + 0.5, 7.6, 16.6 }, { X0, 6.3, 19.5 }, { 0.8, 0.93, 1 }, 60 * an, 1, 7)
end

------------------------------------------------------------------ Kreidewelt: Die Hand wird flach
local HAND = {
	{ 0.60, -0.68 },
	{ 0.32, -0.64 },
	{ -0.09, -0.55 },
	{ -0.59, -0.24 },
	{ -0.97, -0.10 },
	{ -1.01, 0.01 },
	{ -0.92, 0.08 },
	{ -0.48, 0.01 },
	{ -0.31, 0.045 },
	{ -0.76, 0.79 },
	{ -0.71, 0.88 },
	{ -0.62, 0.87 },
	{ -0.10, 0.25 },
	{ -0.30, 1.12 },
	{ -0.22, 1.19 },
	{ -0.13, 1.16 },
	{ 0.13, 0.30 },
	{ 0.22, 1.07 },
	{ 0.31, 1.12 },
	{ 0.39, 1.04 },
	{ 0.36, 0.20 },
	{ 0.67, 0.77 },
	{ 0.76, 0.79 },
	{ 0.82, 0.69 },
	{ 0.62, -0.01 },
	{ 0.63, -0.29 },
	{ 0.86, -0.46 },
}
local function kreidewelt(z, p)
	local t = z.t
	-- Die gemalte Tür ist schon da
	male(
		p,
		{ { { -1.4, -2.24 }, { -1.4, 0 }, { -1.4, 2.24 }, { 1.4, 2.24 }, { 1.4, 0 }, { 1.4, -2.24 } } },
		KREIDE,
		0.065,
		1,
		0.975
	)
	male(p, { bogen(1.13, -0.08, 0.094, 0.094, 0, 2 * pi, 10) }, KREIDE, 0.035, 1, 0.975)
	-- Der Arm kommt von rechts unten. fern > 0: noch vor der Tafel, < 0: schon darin
	local fern = 2.6 * (1 - weich(t, 0.1, 1.15)) + 1.02 - 1.02 * weich(t, 1.25, 2.9) - 1.3 * weich(t, 3.75, 5)
	local d = { 0.506, -0.366, 0.781 }
	local o = { X0 + 0.53, 5.48, 1.0 }
	local function q(k, r, s) -- k entlang des Arms, r quer, s hoch
		return {
			o[1] + d[1] * k + 0.82 * r + 0.27 * s,
			o[2] + d[2] * k + 0.46 * r + 0.81 * s,
			o[3] + d[3] * k - 0.33 * r + 0.52 * s,
		}
	end
	-- Ärmel: vorne ein heller Bund. Was in der Tafel steckt, verdeckt die Tafel selbst.
	p.strich("Gast1", { 0.18, 0.38, 0.54 }, q(fern + 0.3, 0, 0), q(fern + 4.2, 0.1, -0.1), 0.52)
	p.strich("Gast1", { 0.18, 0.38, 0.54 }, q(fern + 0.1, 0, 0), q(fern + 0.34, 0, 0), 0.57)
	p.strich("Stoff", { 0.85, 0.72, 0.47 }, q(fern + 0.17, 0, 0), q(fern + 0.25, 0, 0), 0.585)
	-- Echte Hand, solange sie noch draußen ist
	if fern > 0.02 then
		p.strich("Haut1", { 0.66, 0.41, 0.28 }, q(fern + 0.2, 0, 0), q(fern - 0.12, 0, 0), 0.34)
		p.teil("Kugel", "Haut1", { 0.66, 0.41, 0.28 }, q(fern - 0.3, 0, 0), { 0.6, 0.62, 0.5 }, { 0, 0, 0 })
		for i = 0, 3 do
			local r = (i - 1.5) * 0.15
			local l = 0.5 - 0.06 * math.abs(i - 1.3)
			local krumm = 0.05 * sin(t * 3 + i)
			local a, m = q(fern - 0.42, r, 0.05), q(fern - 0.42 - l * 0.55, r * 1.3, 0.1 + krumm)
			p.strich("Haut1", { 0.66, 0.41, 0.28 }, a, m, 0.135)
			p.strich("Haut1", { 0.66, 0.41, 0.28 }, m, q(fern - 0.42 - l, r * 1.45, 0.04 + krumm), 0.12)
		end
		p.strich("Haut1", { 0.66, 0.41, 0.28 }, q(fern - 0.2, -0.22, 0), q(fern - 0.52, -0.46, 0.06), 0.14)
	end
	-- In der Tafel entsteht sie als Zeichnung: erst die Finger, zuletzt der Arm
	local k = weich(t, 1.2, 3.2)
	if k > 0 then
		local zug = weich(t, 3.75, 5)
		local winken = 0.07 * sin(t * 7) * weich(t, 3, 3.5)
		local function lage(x, y)
			local cs, sn = cos(winken - 0.05 * zug), sin(winken - 0.05 * zug)
			x, y = x - 0.63, y + 0.5
			return { -0.32 + 0.63 + x * cs - y * sn - 0.12 * zug, -0.06 - 0.5 + x * sn + y * cs + 0.25 * zug }
		end
		local linien = {}
		for i = 2, #HAND do
			local a, b = HAND[i - 1], HAND[i]
			-- Strich für Strich von den Fingerspitzen zum Handgelenk
			local hoehe = max(a[2], b[2])
			if k > (1.19 - hoehe) / 1.9 then
				linien[#linien + 1] = { lage(a[1], a[2]), lage(b[1], b[2]) }
			end
		end
		if k > 0.9 then
			linien[#linien + 1] = { lage(-0.63, -0.2), lage(-0.29, -0.11), lage(-0.1, -0.21), lage(-0.02, -0.41) }
			for j = 1, 9 do
				local a = -0.22 + 0.6 * wuerfel(j, 1)
				local b = -0.3 + 0.34 * wuerfel(j, 2)
				linien[#linien + 1] = { lage(a, b), lage(a + 0.13, b + 0.05) }
			end
		end
		if zug > 0.02 then -- der Arm wächst mit hinein
			local a, b = lage(0.6, -0.68), lage(0.86, -0.46)
			linien[#linien + 1] = { a, { 0.36, -0.92 } }
			linien[#linien + 1] = { b, { 0.66, -0.55 } }
			linien[#linien + 1] = { { a[1] + 0.02, a[2] - 0.02 }, { b[1] - 0.02, b[2] + 0.02 } }
		end
		male(p, linien, KREIDE, 0.045, 1, 0.985)
	end
	-- Die Farben rutschen wie Staub zu Boden
	for i = 1, 90 do
		local los = 1.3 + 3.2 * wuerfel(i, 3)
		local u = t - los
		if u > 0 and u < 1.6 then
			local f = i % 3 == 0 and { 0.05, 0.3, 1 } or i % 3 == 1 and { 1, 0.55, 0.2 } or { 1, 0.95, 0.85 }
			local w = 0.016 + 0.03 * wuerfel(i, 4)
			w = w * (1 - weich(u, 1.1, 1.6))
			p.teil("Block", "Kreide", f, {
				X0 + 0.15 + 0.75 * wuerfel(i, 5) + 0.1 * sin(u * 3 + i),
				5.95 - 0.7 * wuerfel(i, 6) - 0.55 * u - 0.75 * u * u,
				1.02 + 0.35 * wuerfel(i, 8),
			}, { w, w, w }, { i, u * 4, 0 })
		end
	end
	local sog = weich(t, 4.7, 5.6)
	p.lampe(1, { X0 + 2, 7, 4 }, { X0, 6, 1 }, { 0.57, 0.72, 1 }, 160 + 120 * sog, 3, 13)
	p.lampe(2, { X0 + 1.6, 6.4, 4.2 }, { X0 + 0.7, 5.2, 1 }, { 1, 0.72, 0.5 }, 60, 1, 9)
end

------------------------------------------------------------------ Sport: Die Lichter gehen aus
local REIHEN = { -43, -53, -63, -73 }
local function sport(z, p)
	local t = z.t
	for i, d in ipairs(REIHEN) do
		local an = z.reihen[i]
		for _, x in ipairs({ -18, 0, 18 }) do
			if i < 4 or x ~= 0 then
				p.teil("Block", "Stahl", { 0.21, 0.24, 0.24 }, { x, 23.7, d }, { 8, 0.4, 1.4 }, { 0, 0, 0 })
				for s = -1, 1, 2 do
					p.strich(
						an > 0.5 and "Roehre" or "Glas",
						misch({ 0.1, 0.12, 0.13 }, { 0.75, 0.97, 1 }, an),
						{ x - 3.8, 23.42, d + 0.45 * s },
						{
							x + 3.8,
							23.42,
							d + 0.45 * s,
						},
						0.2
					)
				end
			end
		end
		if z.nr == 1 then
			p.lampe(i, { 0, 22.5, d }, { 0, 0, d - 3 }, { 0.68, 0.92, 1 }, 5200 * an, 14, 40)
		end
	end
	local an = z.reihen[4]
	if z.nr == 1 then
		return
	end
	-- Die zwei Seile, an denen er hängt, biegen sich zu ihm hin
	local r = z.roan
	for s = -1, 1, 2 do
		local x, d = 13 + 5 * s, s < 0 and -78 or -74
		local function q(y)
			local k = math.exp(-((y - (r[2] - 6.9)) / 5.2) ^ 4)
			return { x + (r[1] - x) * 0.49 * k + z.schwung * 0.25 * (1 - y / 24), y, d + (r[3] - d) * k }
		end
		for i = 0, 39 do
			local y = 3.2 + i * 0.52
			p.strich("Seil", { 0.52, 0.38, 0.24 }, q(y), q(y + 0.56), i % 10 == 5 and 0.56 or 0.38)
		end
	end
	-- Erst nur der leere Kopf, beim Ruck das Gesicht
	if t > 6.86 or z.nr == 2 then
		gesicht(p, "starr", 1, z.nr == 2 and 0 or (t > 7.36 and t < 7.46) and 1 or 0)
	end
	staub(p, t, { 13, 18, -73 }, { 6, 5, 4 }, 50)
	p.lampe(1, { 16, 23, -72 }, { 13, 18, -76 }, { 0.61, 0.91, 1 }, 3300 * an, 5, 20)
	p.lampe(2, { 12, 15, -77 }, { 13, 19, -76 }, { 1, 0.43, 0.18 }, 1350 * an, 2.8, 14)
	p.lampe(3, { 4, 14, -63 }, { 8, 20, -75 }, { 0.32, 0.54, 0.81 }, 700 + 1000 * an, 9, 26)
end

------------------------------------------------------------------ Gutes Ende
-- Ein Kreidekind mit Ranzen läuft nach rechts. Je näher an der Tür, desto bunter.
local BUNT = { { 0.1, 0.92, 0.85 }, { 1, 0.72, 0.12 }, { 0.3, 0.62, 1 }, { 1, 0.42, 0.62 }, { 0.5, 0.95, 0.35 } }
local function kind(p, i, x, y, s, t)
	local farbe = misch(KREIDE, BUNT[i], weich(x, -1.6, 0.9))
	local ranzen = misch(KREIDE, { 1, 0.14, 0.05 }, weich(x, -2, 0.3))
	local lauf = t * 8.5 + i * 1.7
	y = y + 0.13 * math.abs(sin(lauf))
	local function draw(l, d, f)
		local q = {}
		for j, v in ipairs(l) do
			q[j] = { x + v[1] * s, y + v[2] * s }
		end
		male(p, { q }, f or farbe, d or 0.062, 1, 0.985 + i * 0.006)
	end
	draw(bogen(0, 2.19, 0.421, 0.44, 0, 2 * pi, 12))
	draw(bogen(0.06, 2.14, 0.19, 0.17, 3.35, 6.18, 5), 0.05)
	draw({ { -0.1, 2.29 }, { -0.1, 2.21 } }, 0.07)
	draw({ { 0.18, 2.29 }, { 0.18, 2.21 } }, 0.07)
	if i % 3 == 1 then
		draw({ { -0.4, 2.34 }, { 0.4, 2.34 } })
		draw(bogen(0, 2.74, 0.094, 0.1, 0, 2 * pi, 6))
	elseif i % 3 == 2 then
		draw({
			{ -0.41, 2.34 },
			{ -0.39, 2.71 },
			{ -0.23, 2.6 },
			{ 0.05, 2.78 },
			{ 0.06, 2.57 },
			{ 0.33, 2.64 },
			{ 0.4, 2.33 },
		})
	else -- zwei Zöpfe
		local w = 0.08 * sin(lauf * 2)
		draw({ { -0.36, 2.4 }, { -0.66, 2.5 + w }, { -0.72, 2.2 + w } })
		draw({ { -0.3, 2.5 }, { 0, 2.66 }, { 0.34, 2.45 } })
	end
	draw({ { -0.13, 1.75 }, { -0.27, 1.49 }, { -0.29, 1.17 }, { 0.37, 1.14 }, { 0.23, 1.68 }, { 0.09, 1.76 } })
	draw({ { -0.21, 1.61 }, { -0.59, 1.55 }, { -0.67, 1.09 }, { -0.32, 1.13 }, { -0.19, 1.59 } }, 0.085, ranzen)
	local w = 0.14 * sin(lauf * 1.3)
	draw({ { 0.24, 1.6 }, { 0.63, 1.42 }, { 0.85 + w, 1.88 }, { 0.93 + w, 2.03 } }) -- winkt
	for seite = -1, 1, 2 do
		local a = 0.75 * sin(lauf) * seite
		local knie = 0.35 + 0.35 * max(0, cos(lauf) * seite)
		local kx, ky = 0.04 + 0.5 * sin(a) + 0.08, 1.13 - 0.5 * cos(a)
		local fx, fy = kx + 0.5 * sin(a - knie), ky - 0.5 * cos(a - knie)
		draw({ { 0.04 + 0.1 * seite, 1.13 }, { kx, ky }, { fx, fy }, { fx + 0.2, fy + 0.03 } })
	end
end
-- Die offene Tür in den Morgen, aus schmalen Streifen. auf = 0 bis 1
local function morgen(p, auf)
	if auf <= 0 then
		return
	end
	local breit, n = 3.3, 22
	for i = 1, n do
		local x = (i - 0.5) / n
		if x <= auf + 0.02 then
			local w = breit / n
			local px = X0 + 3 - breit / 2 + x * breit
			local function streifen(von, bis, farbe, tief)
				p.teil(
					"Block",
					"Licht",
					farbe,
					{ px, (von + bis) / 2, tief },
					{ w * 1.02, bis - von, 0.02 },
					{ 0, 0, 0 }
				)
			end
			streifen(3.72, 8.56, misch({ 1, 0.7, 0.36 }, { 1, 0.86, 0.6 }, x), 0.935)
			local hinten = 5.55 + 0.45 * sin(x * 4.2 + 0.4)
			streifen(3.72, hinten, { 0.56, 0.55, 0.2 }, 0.945)
			streifen(3.72, 5.1 + 0.32 * cos(x * 5 + 0.6), { 0.24, 0.42, 0.15 }, 0.955)
		end
	end
	if auf > 0.85 then
		p.teil("Kugel", "Licht", { 1, 0.93, 0.7 }, { X0 + 3.78, 7.47, 0.95 }, { 1.02, 1.02, 0.03 }, { 0, 0, 0 })
	end
	for _, b in ipairs({ { 4.32, 5.5, 1.28 }, { 4.03, 5.45, 0.86 }, { 1.6, 5.75, 0.97 } }) do
		if (b[1] - 1.35) / breit < auf then
			for j = 0, 3 do
				local w = b[3] * (0.48 - 0.11 * j)
				p.teil(
					"Block",
					"Licht",
					{ 0.14, 0.27, 0.11 },
					{ X0 + b[1], b[2] + 0.24 * j * b[3], 0.965 },
					{ w, 0.25 * b[3], 0.02 },
					{ 0, 0, 0 }
				)
			end
		end
	end
end
M.START = { 8.3, 8.95, 9.6, 10.3, 11 }
-- Die Schokolade: liegt auf der Hand, am Ende nehmt ihr sie. Ort zur Handhöhe passend (haltung: gabe)
local function schokolade(z, p)
	if z.gabe < 0.02 then
		return
	end
	local g, n = z.gabe, z.nehmen
	local o = {
		X0 - 0.235 + 0.3 * (1 - g) + 0.15 * n,
		5.331 - 2.6 * (1 - g) + 0.16 * sin(pi * n) - 1.9 * n * n,
		6.27 - 1.5 * (1 - g) + 2.2 * n,
	}
	local neig = 0.78
	local cs, sn = cos(neig), sin(neig)
	local function auf(h, x, y) -- h über der Platte
		return { o[1] + (x or 0), o[2] + h * cs + (y or 0) * sn, o[3] + h * sn - (y or 0) * cs }
	end
	local function platte(w, l, dick, h, f)
		p.teil("Block", "Kakao", f, auf(h), { w, dick, l }, { neig, 0, 0 })
	end
	platte(0.74, 0.62, 0.14, 0, { 0.3, 0.13, 0.075 })
	platte(0.66, 0.54, 0.1, 0.08, { 0.33, 0.145, 0.07 })
	platte(0.54, 0.42, 0.03, 0.134, { 0.25, 0.1, 0.055 })
	for k = -1, 1 do
		local w = k * pi * 0.31
		local e = bogen(0, 0, 0.052, 0.155, 0, 2 * pi, 14)
		for i = 2, #e do
			local function q(v)
				return auf(0.156, cos(w) * v[1] - sin(w) * v[2], sin(w) * v[1] + cos(w) * v[2])
			end
			p.strich("Gold", { 0.85, 0.55, 0.2 }, q(e[i - 1]), q(e[i]), 0.028)
		end
	end
end
local function gut(z, p)
	local t = z.t
	if z.nr == 1 or z.nr == 3 then
		gesicht(p, "froh", z.nr == 1 and 0.25 + 0.75 * weich(t, 0.2, 1.7) or 1)
		if z.nr == 3 then
			schokolade(z, p)
		end
		staub(p, t, { X0, 6, 5 }, { 3.6, 2, 2 }, 40, { 1, 0.7, 0.35 })
		local glocke = z.nr == 1 and weich(t, 2.3, 3.2) or 1
		p.lampe(1, { X0 - 0.65, 6, 7.45 }, { X0 - 0.3, 5.4, 6 }, { 1, 0.62, 0.28 }, 17, 0.9, 5)
		p.lampe(2, { X0 - 3, 9, 6 }, { X0, 6, 4 }, { 1, 0.67, 0.35 }, 300 + 420 * glocke, 4, 15)
		p.lampe(3, { X0 + 4, 7, 2 }, { X0, 6, 4 }, { 1, 0.85, 0.56 }, 140 + 600 * glocke, 2, 13)
		p.lampe(4, { X0 + 1, 5, 8 }, { X0, 6, 5 }, { 0.48, 0.69, 0.9 }, 150, 3, 12)
		return
	end
	if t < 6.2 then -- „Bin gleich wieder da“ wird weggewischt
		local satz, ende = schrift(z.fr and "Je reviens tout de suite" or "Bin gleich wieder da", 0, 0, 0.82)
		local kante = z.nr == 2 and M.spitze(z)[1] - X0 or 9
		if t < 4.2 then
			kante = -9
		end
		local rest = {}
		for _, l in ipairs(satz) do
			for i = 2, #l do
				local a, b = l[i - 1], l[i]
				local dx = -0.35 - ende / 2
				if (a[1] + b[1]) / 2 + dx > kante then
					rest[#rest + 1] = { { a[1] + dx, a[2] }, { b[1] + dx, b[2] } }
				end
			end
		end
		male(p, rest, KREIDE, 0.06, 1)
		-- Schlieren, wo gerade gewischt wurde
		for i = 1, 14 do
			local x = -4 + i * 0.5
			local alter = kante - x
			if alter > 0 and alter < 2.6 then
				p.strich(
					"Kreide",
					misch({ 0.1, 0.16, 0.14 }, { 0.3, 0.37, 0.34 }, 1 - alter / 2.6),
					{ X0 + x - 0.3, 6.1 + 0.8 * wuerfel(i, 2), 0.925 },
					{
						X0 + x + 0.35,
						6.2 + 0.8 * wuerfel(i, 2),
						0.925,
					},
					0.05 + 0.05 * wuerfel(i, 3)
				)
			end
		end
	end
	M.haken(p, t)
	if z.nr == 2 and t > 6.1 and t < 7.5 then
		M.stift(z, p, KREIDE)
	end
	morgen(p, z.tuer)
	-- Der Türrahmen entsteht, kurz bevor es hell wird
	local rahmen = weich(t, 6.9, 7.6) * (1 - weich(t, 21.6, 21.85))
	if rahmen > 0 then
		male(
			p,
			{ { { 1.31, -2.5 }, { 1.31, 0 }, { 1.31, 2.38 }, { 4.69, 2.38 }, { 4.69, 0 }, { 4.69, -2.5 } } },
			KREIDE,
			0.075,
			rahmen,
			0.985
		)
	end
	if z.nr == 2 then
		for i, los in ipairs(M.START) do
			local u = t - los
			local x = -6.6 + 2.75 * u
			if u > 0 and x < 3.7 then
				kind(p, i, x, -2.38 + 0.1 * (i % 2), 0.86 * (1 - 0.3 * weich(x, 2.5, 3.7)), t)
			end
		end
	else
		-- Zuletzt geht er selbst hinaus, als kleine Zeichnung
		local u = t - 19.35
		local x = -1.3 + 2.55 * u
		if x < 3.75 then
			local f = misch(KREIDE, { 0.55, 0.3, 0.12 }, weich(x, 1.3, 2.4))
			male(
				p,
				lehrer(x, -2.36 + 0.06 * math.abs(sin(t * 7)), 2.9 * (1 - 0.22 * weich(x, 2.6, 3.7)), true, t * 7),
				f,
				0.062,
				1,
				1.0
			)
		end
	end
	staub(p, t, { X0 + 1, 6, 1.95 }, { 5, 2.6, 0.67 }, 50, { 1, 0.72, 0.35 })
	p.lampe(1, { X0 + 3, 6.8, 1.6 }, { X0, 5, 4 }, { 1, 0.62, 0.19 }, 750 * z.tuer, 3, 18)
	p.lampe(2, { X0 - 6, 7, 5 }, { X0, 6, 1 }, { 0.36, 0.68, 1 }, 335 * z.licht, 5, 18)
	p.lampe(3, { X0 - 2, 9, 7 }, { X0 - 2, 6, 1 }, WARM, 260 * z.licht, 3, 15)
end

------------------------------------------------------------------ Schlechtes Ende: das Klassenfoto
local function schlecht(z, p)
	local t, n = z.t, z.spieler
	-- Das Foto hängt mit der Vorderseite nach Norden, deshalb ist X gespiegelt
	local function draw(l, d, f, anteil)
		local ganz = #l - 1
		for i = 1, ganz do
			local k = min(1, (anteil or 1) * ganz - i + 1)
			if k > 0 then
				local a, b = l[i], l[i + 1]
				p.strich(
					"Kreide",
					f,
					{ -a[1], 5.47 + a[2], 48.874 },
					{ -(a[1] + (b[1] - a[1]) * k), 5.47 + a[2] + (b[2] - a[2]) * k, 48.874 },
					d
				)
			end
		end
	end
	local alt = misch({ 0.3, 0.25, 0.17 }, { 0.95, 0.86, 0.66 }, z.laecheln)
	for reihe = 0, 1 do
		for s = -2, 2 do
			local a, h = s * 0.24, 0.324 - reihe * 0.275
			draw(bogen(a, h, 0.056, 0.064, 0, 2 * pi, 10), 0.008, alt)
			draw({
				{ a - 0.091, h - 0.158 },
				{ a - 0.078, h - 0.093 },
				{ a, h - 0.067 },
				{ a + 0.078, h - 0.093 },
				{ a + 0.091, h - 0.158 },
			}, 0.008, alt)
			if z.laecheln > 0 then
				draw(bogen(a, h - 0.008, 0.032, 0.028, 3.35, 6.08, 5), 0.009, { 1, 0.97, 0.89 }, z.laecheln)
				for e = -1, 1, 2 do
					draw(
						{ { a + 0.02 * e, h + 0.022 }, { a + 0.02 * e, h + 0.008 } },
						0.011,
						{ 1, 0.97, 0.89 },
						z.laecheln
					)
				end
			end
		end
		draw({ { -0.62, 0.154 - reihe * 0.275 }, { 0.62, 0.154 - reihe * 0.275 } }, 0.01, alt)
	end
	-- Die drei Fotos selbst, links und rechts ältere Jahrgänge
	for x = -2.4, 2.4, 2.4 do
		p.teil("Block", "Papier", { 0.61, 0.51, 0.36 }, { x, 5.42, 48.93 }, { 1.48, 1.15, 0.039 }, { 0, 0, 0 })
		p.teil("Block", "Papier", { 0.15, 0.17, 0.15 }, { x, 5.47, 48.9 }, { 1.35, 0.94, 0.023 }, { 0, 0, 0 })
		if z.nr == 1 and x ~= 0 then
			for i = 0, 14 do
				local a, h = -x + (i % 5 - 2) * 0.24, 0.31 - floor(i / 5) * 0.297
				draw(bogen(a, h, 0.051, 0.062, 0, 2 * pi, 6), 0.01, alt)
				draw({ { a - 0.08, h - 0.13 }, { a, h - 0.07 }, { a + 0.08, h - 0.13 } }, 0.008, alt)
			end
		end
	end
	-- Eine neue Reihe: ihr
	local dauer = 3.1 / n
	for i = 1, n do
		local a = (i - (n + 1) / 2) * (n > 3 and 0.335 or 0.41)
		local los = 8.3 + (i - 1) * dauer
		local function teil(j)
			return max(0, min(1, (t - los) / dauer * 5 - j))
		end
		draw(
			{ { a - 0.155, -0.433 }, { a - 0.155, -0.34 }, { a + 0.156, -0.34 }, { a + 0.156, -0.433 } },
			0.012,
			KREIDE,
			teil(0)
		)
		draw(
			{ { a - 0.1, -0.344 }, { a - 0.096, -0.284 }, { a, -0.26 }, { a + 0.096, -0.284 }, { a + 0.1, -0.344 } },
			0.01,
			KREIDE,
			teil(1)
		)
		draw(bogen(a, -0.189, 0.069, 0.072, -pi / 2, 1.5 * pi, 14), 0.011, KREIDE, teil(2))
		if i % 2 == 1 then
			draw({ { a - 0.076, -0.157 }, { a + 0.075, -0.157 } }, 0.014, KREIDE, teil(3))
			draw(bogen(a, -0.099, 0.017, 0.017, 0, 2 * pi, 6), 0.01, KREIDE, teil(3.5))
		else
			for s = -1, 1, 2 do
				draw({
					{ a + 0.062 * s, -0.15 },
					{ a + 0.083 * s, -0.192 },
					{ a + 0.075 * s, -0.21 },
					{ a + 0.089 * s, -0.248 },
				}, 0.018, KREIDE, teil(3))
			end
		end
	end
	local v = z.vitrine
	if z.nr == 1 then
		staub(p, t, { 0, 5, 47 }, { 4, 2.4, 1 }, 40)
		p.lampe(1, { 3, 8, 46 }, { 0, 4.7, 49 }, WARM, 540 * v, 3.7, 15)
		p.lampe(2, { -6, 7, 49 }, { 0, 5, 48 }, { 0.26, 0.6, 1 }, 710, 3.7, 15)
		p.lampe(3, { 0, 5, 56 }, { 1, 4, 62 }, { 0.32, 0.51, 1 }, 260, 4, 14)
	else
		p.lampe(1, { 0.91, 6.74, 47.7 }, { 0, 5.2, 49 }, { 1, 0.71, 0.43 }, 34, 1.6, 6)
		p.lampe(2, { -2, 5.2, 47.86 }, { 0, 5.3, 49 }, { 0.32, 0.63, 1 }, 15, 1.1, 6)
	end
end

local FILME = { Kunst = kunst, Kreidewelt = kreidewelt, Sport = sport, Gut = gut, Schlecht = schlecht }
function M.baue(z, p)
	FILME[z.film](z, p)
end
return M
