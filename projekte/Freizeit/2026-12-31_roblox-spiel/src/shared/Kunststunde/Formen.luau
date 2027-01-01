-- Die Formen, die man malen kann. Jede hat eine saubere Zeichnung (nur die sehen alle) und dazu Vorlagen,
-- mit denen Erkennen.luau vergleicht. Ein Strich ist eine Liste von Punkten { x, y }, y zeigt nach unten.
local M = { ARTEN = { "Sonne", "Tuer", "Strichmann", "Bruecke" } }
local pi = math.pi

local function bogen(mx, my, rx, ry, von, bis, teile)
	local s = {}
	for i = 0, teile do
		local w = von + (bis - von) * i / teile
		s[i + 1] = { mx + rx * math.cos(w), my + ry * math.sin(w) }
	end
	return s
end
local function kreis(x, y, r, teile)
	return bogen(x, y, r, r, -pi / 2, 1.5 * pi, teile or 14)
end

local function sonne(strahlen, innen, von, bis, dreh)
	local s = { kreis(0.5, 0.5, innen, 16) }
	for i = 1, strahlen do
		local w = i * 2 * pi / strahlen + (dreh or 0)
		local c, n = math.cos(w), math.sin(w)
		table.insert(s, { { 0.5 + von * c, 0.5 + von * n }, { 0.5 + bis * c, 0.5 + bis * n } })
	end
	return s
end
local function tuer(breite, knauf, unten)
	local s = { { { 0, 1 }, { 0, 0 }, { breite, 0 }, { breite, 1 } } }
	if unten then
		table.insert(s[1], { 0, 1 })
	end
	if knauf then
		table.insert(s, kreis(breite * 0.8, 0.53, knauf, 8))
	end
	return s
end
-- arme: Höhe der Hände, kopf: Radius
local function mann(kopf, arme, spreiz, schulter)
	local hals = kopf * 2
	schulter = schulter or hals + 0.1
	return {
		kreis(0.5, kopf, kopf, 12),
		{ { 0.5, hals }, { 0.5, 0.64 } },
		{ { 0.5 - 0.25, arme }, { 0.5, schulter }, { 0.5 + 0.25, arme } },
		{ { 0.5 - spreiz, 1 }, { 0.5, 0.64 }, { 0.5 + spreiz, 1 } },
	}
end
-- Fahrbahn oben, Bogen darunter
local function bruecke(hoehe, pfosten, gelaender, enden)
	local s = { { { 0, 0 }, { 1, 0 } }, bogen(0.5, hoehe, 0.42, hoehe * 0.8, -pi, 0, 14) }
	for _, x in pfosten do
		local u = (x - 0.5) / 0.42
		table.insert(s, { { x, 0 }, { x, hoehe - hoehe * 0.8 * math.sqrt(math.max(0, 1 - u * u)) } })
	end
	if enden then
		table.insert(s, { { 0, 0 }, { 0, hoehe } })
		table.insert(s, { { 1, 0 }, { 1, hoehe } })
	end
	if gelaender then
		table.insert(s, { { 0, -gelaender }, { 1, -gelaender } })
		for _, x in { 0, 0.25, 0.5, 0.75, 1 } do
			table.insert(s, { { x, -gelaender }, { x, 0 } })
		end
	end
	return s
end

M.sauber = {
	Sonne = sonne(8, 0.24, 0.33, 0.5),
	Tuer = tuer(0.6, 0.035, true),
	Strichmann = mann(0.14, 0.5, 0.2),
	Bruecke = bruecke(0.34, { 0.16, 0.84 }, nil, true),
}
M.vorlagen = {
	Sonne = {
		M.sauber.Sonne,
		sonne(6, 0.26, 0.28, 0.5),
		sonne(10, 0.22, 0.3, 0.5, 0.2),
		sonne(12, 0.28, 0.36, 0.5),
		sonne(8, 0.17, 0.2, 0.5, 0.3),
		sonne(8, 0.33, 0.37, 0.5),
		sonne(5, 0.27, 0.32, 0.5, 0.3),
	},
	Tuer = {
		M.sauber.Tuer,
		tuer(0.5, nil, true),
		tuer(0.48, 0.05, false),
		tuer(0.38, nil, true), -- schmal
		tuer(0.38, nil, false),
		tuer(0.68, 0.06, true),
		tuer(0.7, nil, false),
		-- oben rund
		{ { { 0, 1 }, { 0, 0.3 }, { 0.08, 0.1 }, { 0.28, 0 }, { 0.48, 0.1 }, { 0.56, 0.3 }, { 0.56, 1 }, { 0, 1 } } },
	},
	Strichmann = {
		M.sauber.Strichmann,
		mann(0.14, 0.38, 0.2), -- Arme waagerecht
		mann(0.14, 0.2, 0.2, 0.42), -- Arme hoch
		mann(0.2, 0.52, 0.2), -- großer Kopf
		mann(0.1, 0.34, 0.14),
		mann(0.17, 0.45, 0.28),
	},
	Bruecke = {
		M.sauber.Bruecke,
		bruecke(0.34, {}),
		bruecke(0.25, { 0.16, 0.5, 0.84 }),
		bruecke(0.5, { 0.16, 0.84 }),
		bruecke(0.3, {}, 0.16),
		bruecke(0.3, {}, nil, true),
		bruecke(0.45, {}, nil, true),
		-- nur Geländer und Fahrbahn
		{
			{ { 0, 0 }, { 1, 0 } },
			{ { 0, 0.25 }, { 1, 0.25 } },
			{ { 0, 0 }, { 0, 0.4 } },
			{ { 0.33, 0 }, { 0.33, 0.25 } },
			{ { 0.66, 0 }, { 0.66, 0.25 } },
			{ { 1, 0 }, { 1, 0.4 } },
		},
		-- gewölbt: zwei Bögen übereinander
		{ bogen(0.5, 0.4, 0.5, 0.38, -pi, 0, 14), bogen(0.5, 0.4, 0.34, 0.2, -pi, 0, 12) },
	},
}

-- Kleinster Kasten um eine Zeichnung
function M.kasten(striche)
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	for _, s in striche do
		for _, p in s do
			x1, y1 = math.min(x1, p[1]), math.min(y1, p[2])
			x2, y2 = math.max(x2, p[1]), math.max(y2, p[2])
		end
	end
	return x1, y1, x2, y2
end

return M
