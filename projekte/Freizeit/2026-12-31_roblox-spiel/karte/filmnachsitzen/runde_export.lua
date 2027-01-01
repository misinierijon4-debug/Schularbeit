-- Schreibt je Film eine Datei mit allen Bildern für runde_film.py.
-- texlua karte/filmnachsitzen/runde_export.lua <Spieler> [fr]
local film = dofile("src/shared/Level/NachsitzenRunde.luau")
local buehne = dofile("src/client/FilmNachsitzen/Runde.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local spieler = tonumber(arg[1]) or 2
local function zahlen(...)
	local l = {}
	for _, g in ipairs({ ... }) do
		if type(g) == "table" then
			for _, v in ipairs(g) do
				l[#l + 1] = string.format("%.5g", type(v) == "boolean" and (v and 1 or 0) or v)
			end
		else
			l[#l + 1] = string.format("%.5g", g)
		end
	end
	return table.concat(l, ",")
end
for _, name in ipairs(film.reihenfolge) do
	local f = assert(io.open("film_" .. name .. ".jsonl", "w"))
	for i = 0, film.filme[name].dauer * 24 - 1 do
		local z = film.bild(name, i / 24, spieler)
		z.fr = arg[2] == "fr"
		local s, t, g, l, k = {}, {}, {}, {}, {}
		buehne.baue(z, {
			strich = function(a, c, p, q, d)
				s[#s + 1] = '["' .. a .. '",' .. zahlen(c, p, q, d) .. "]"
			end,
			teil = function(a, m, c, o, w, r)
				t[#t + 1] = '["' .. a .. '","' .. m .. '",' .. zahlen(c, o, w, r) .. "]"
			end,
			gast = function(n, o, r)
				g[#g + 1] = "[" .. zahlen(n, o, r) .. "]"
			end,
			lampe = function(n, o, q, c, w, d, r)
				l[#l + 1] = "[" .. zahlen(n, o, q, c, w, d, r) .. "]"
			end,
			gesicht = function(a, b, d)
				k[#k + 1] = "[" .. zahlen(a, b, d) .. "]"
			end,
		})
		local r, sp = buehne.stand(z), buehne.spitze(z)
		f:write(
			string.format(
				'{"t":%.5f,"nr":%d,"kamera":[%s],"sicht":%.4f,"gabe":%.4f,"roan":[%s],"spitze":[%s],"strich":[%s],"teil":[%s],"gast":[%s],"lampe":[%s],"gesicht":[%s]}\n',
				z.t,
				z.nr,
				zahlen(z.kamera.ort, z.kamera.blick, z.kamera.winkel),
				z.sicht,
				z.gabe or 0,
				r and zahlen(r) or "",
				sp and zahlen(sp) or "",
				table.concat(s, ","),
				table.concat(t, ","),
				table.concat(g, ","),
				table.concat(l, ","),
				table.concat(k, ",")
			)
		)
	end
	f:close()
	for _, sprache in ipairs({ "de", "fr" }) do
		local out = assert(io.open(name .. sprache .. ".srt", "w"))
		for j, v in ipairs(film.filme[name].texte) do
			local function s(x)
				return string.format("00:00:%02d,%03d", math.floor(x), math.floor((x % 1) * 1000 + 0.5))
			end
			local text = spieler == 1 and v[4] or v[3]
			out:write(j, "\n", s(v[1]), " --> ", s(v[2]), "\n", sprache == "fr" and assert(fr[text]) or text, "\n\n")
		end
		out:close()
	end
end
