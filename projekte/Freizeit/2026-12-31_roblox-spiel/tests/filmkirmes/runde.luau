local film = require("../../src/shared/Level/KirmesFilm")
local fr = require("../../src/shared/Level/KirmesFilmTexte")
local bauen = require("../../src/client/FilmKirmes/Runde")
local function zahl(v)
	assert(type(v) == "number" and v == v and math.abs(v) < 1e5)
end
local max = 0
local function frame(id, t, n, wahl)
	local z = film.rundenbild(id, t, n, wahl, true)
	assert(z.spieler == n and z.wahl == wahl and not z.dunkel)
	assert(math.abs(z.neigung) <= 10 and z.blende >= 0 and z.blende <= 1)
	assert(z.kamera.winkel > 0 and z.kamera.winkel < 100)
	local d = 0
	for i = 1, 3 do
		zahl(z.kamera.ort[i])
		zahl(z.kamera.blick[i])
		d = d + (z.kamera.ort[i] - z.kamera.blick[i]) ^ 2
	end
	assert(d > 1)
	local gruppe, teile = 0, 0
	local gaeste = {}
	bauen(z, function(k, m, x, y, b, w, h, l, a, r, c)
		for _, v in ipairs({ x, y, b, w, h, l, a, r, c }) do
			zahl(v)
		end
		assert(w > 0 and h > 0 and l > 0)
		if k == "+" then
			gruppe = gruppe + 1
		elseif k == "-" then
			gruppe = gruppe - 1
		elseif k:sub(1, 4) == "Gast" then
			local i = tonumber(k:sub(5))
			assert(i <= n)
			gaeste[i] = true
		else
			teile = teile + (k == "Karussell" and 319 or 1)
		end
		assert(gruppe >= 0)
		if id == 5 then
			assert(k ~= "Kopf" and k ~= "Glut" and k ~= "Kiefer")
		end
		if k == "Angebot" then
			assert(id == 2)
		end
	end)
	if id == 6 then
		for i = 1, n do
			assert(gaeste[i])
		end
	end
	assert(gruppe == 0 and teile <= 1500)
	max = math.max(max, teile)
end
local zeiten = { 8, 5, 6, 7, 20, 15 }
assert(#film.runden == 6)
for id, plan in ipairs(film.runden) do
	assert(plan.dauer == zeiten[id])
	local ende = 0
	for _, v in ipairs(plan.texte) do
		assert(v[1] >= ende and v[2] - v[1] >= 2.5 and v[2] <= plan.dauer)
		assert(fr[v[3]] and #fr[v[3]] > 0)
		ende = v[2]
	end
	for _, v in ipairs(plan.toene) do
		assert(v[1] >= 0 and v[1] < plan.dauer and #v[3] > 0)
	end
	for i = 0, plan.dauer * 24 do
		frame(id, i / 24, 2, 1)
		if id == 2 then
			local z = film.rundenbild(id, i / 24, 4, 3, false)
			assert(z.dunkel and not z.text and z.blende == 0)
			bauen(z, function()
				error("Privater Film sichtbar")
			end)
		end
	end
	for n = 1, 4 do
		for i = 0, plan.dauer * 3 do
			frame(id, i / 3, n, n)
		end
	end
end
local function nahe(a, b)
	assert(math.abs(a - b) < 0.05)
end
nahe(film.rundenbild(1, 4.62, 2, 1, true).hoehe, 0)
nahe(film.rundenbild(3, 2.1, 2, 1, true).riss, 1)
nahe(film.rundenbild(4, 4.62, 2, 1, true).dreh, math.pi)
nahe(film.rundenbild(5, 16.8, 2, 1, true).gabe, 1)
nahe(math.cos(film.rundenbild(6, 9.24, 2, 1, true).schlag), 1)
print("Alle sechs Abläufe, Texte, Tausch und Enden geprüft. Größte Kulisse ohne Avatare", max)
