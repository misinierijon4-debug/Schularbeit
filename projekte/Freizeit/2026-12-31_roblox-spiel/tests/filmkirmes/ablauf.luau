local film = require("../../src/shared/Level/KirmesFilm")
local bauen = require("../../src/client/FilmKirmes/Buehne")
local texte = require("../../src/shared/Level/KirmesFilmTexte")
local maxTeile = 0
local function zahl(x)
	assert(x == x and math.abs(x) < 1e6)
end
local function pruefe(t, spieler, los, kurz)
	local z = film.bild(t, spieler, los, kurz)
	local k = z.kamera
	assert(k.winkel > 0 and k.winkel < 90 and math.abs(z.neigung) <= 10)
	local dist = 0
	for i = 1, 3 do
		zahl(k.ort[i])
		zahl(k.blick[i])
		dist = dist + (k.ort[i] - k.blick[i]) ^ 2
	end
	assert(dist > 0 and z.blende >= 0 and z.blende <= 1)
	local stack, teile, gaeste = 0, 0, 0
	bauen(z, function(art, m, x, y, d, w, h, l, a, b, c)
		for _, v in ipairs({ x, y, d, w, h, l, a, b, c }) do
			zahl(v)
		end
		assert(w > 0 and h > 0 and l > 0)
		if art == "+" then
			stack = stack + 1
		elseif art == "-" then
			stack = stack - 1
		elseif art == "Karussell" then
			teile = teile + 319
		elseif art:sub(1, 4) == "Gast" then
			gaeste = gaeste + 1
		else
			teile = teile + 1
		end
		assert(stack >= 0 and art ~= "Kopf" and art ~= "Kiefer" and art ~= "Glut")
	end)
	assert(stack == 0 and teile <= 1500)
	if z.nr == 8 or z.nr == 9 then
		assert(gaeste == spieler)
	end
	maxTeile = math.max(teile, maxTeile)
end
for _, kurz in ipairs({ false, true }) do
	local dauer = kurz and film.kurz or film.dauer
	for i = 0, dauer * 24 do
		pruefe(i / 24, 2, 1, kurz)
	end
	local ende = 0
	for _, v in ipairs(kurz and film.kurztexte or film.texte) do
		assert(texte[v[3]] and v[1] >= ende and v[2] - v[1] >= 2.5 and v[2] <= dauer)
		ende = v[2]
	end
end
for n = 1, 4 do
	for los = 0, math.max(1, n - 1) do
		for _, t in ipairs({ 35, 38, 40, 41.19, 41.2, 41.36, 42.99 }) do
			pruefe(t, n, los, false)
		end
		pruefe(4.6, n, los, true)
	end
end
local becken
for _, v in ipairs(film.toene) do
	if v[2] == "Becken" then
		becken = v[1]
	end
end
assert(becken == film.schreck and film.bild(becken, 1, 0).kopf == 0 and film.bild(becken + 0.05, 1, 0).kopf > 0)
print(
	"Beide Fassungen, Zeitmarken, Schattengruppen und Größen geprüft. Max. Teile inkl. Vorschau-Karussell",
	maxTeile
)
