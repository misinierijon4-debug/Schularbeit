local zeichne = dofile("src/client/FilmNachsitzen/Kreide.luau")
local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
for i, z in ipairs(film.Filme.lang.einstellungen) do
	local file = io.open(i .. ".txt", "w")
	local c = z.kamera[#z.kamera]
	file:write((arg[1] == "fr" and fr[z.text] or z.text or "") .. "\n")
	file:write(table.concat(c[2], " ") .. " " .. table.concat(c[3], " ") .. " " .. c[4] .. "\n")
	local liste = zeichne(i, tonumber(arg[2]) or 2)
	print(i, #liste)
	for _, s in ipairs(liste) do
		file:write(table.concat(s, " ") .. "\n")
	end
	file:close()
end
