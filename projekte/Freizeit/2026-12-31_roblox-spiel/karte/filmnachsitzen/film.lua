local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local zeichne = dofile("src/client/FilmNachsitzen/Kreide.luau")
local env = setmetatable({
	script = { Parent = { Kreide = zeichne } },
	require = function(x)
		return x
	end,
}, { __index = _G })
local spuren = assert(loadfile("src/client/FilmNachsitzen/Spuren.luau", "t", env))()
local spieler = tonumber(arg[1]) or 2
local function schreibe(f, p)
	for _, s in ipairs(p) do
		f:write(string.format("%.3f %.3f %.3f %.3f %.3f %.3f\n", s[1], s[2], s[3], s[4], s[5], s[6] or 1))
	end
end
for _, art in ipairs({ "lang", "kurz" }) do
	local f = assert(io.open(art .. ".dat", "w"))
	for i = 0, film.Filme[art].dauer * 24 - 1 do
		local z = film.bild(art, i / 24)
		local a, b = spuren(z, spieler)
		local c = z.kamera
		f:write(
			table.concat({
				z.n,
				z.t,
				table.concat(c.ort, " "),
				table.concat(c.blick, " "),
				c.winkel,
				z.raum,
				z.licht,
				z.sicht,
				z.mund,
				z.dreh,
				z.wisch,
				#a,
				#b,
			}, " "),
			"\n"
		)
		schreibe(f, a)
		schreibe(f, b)
	end
	f:close()
	for _, sprache in ipairs({ "de", "fr" }) do
		local out = io.open(art .. sprache .. ".srt", "w")
		local j = 0
		local function stamp(t)
			return string.format("00:00:%02d,000", t)
		end
		for _, e in ipairs(film.Filme[art].einstellungen) do
			if e.text then
				j = j + 1
				out:write(
					j,
					"\n",
					stamp(e.von),
					" --> ",
					stamp(e.bis),
					"\n",
					sprache == "fr" and fr[e.text] or e.text,
					"\n\n"
				)
			end
		end
		out:close()
	end
end
