-- Liest die Originalkonturen des Kunststunden-Prototyps. Die Plätze
-- auf der Tafel sind hier zwei beispielhafte Freunde, noch keine Live-Daten.
local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local file = assert(io.open("input/src/shared/Kunststunde/Szene.luau"))
local quelle = file:read("*a")
file:close()
local mensch, lehrer = assert(load(quelle:match("(local function mensch.-)M%.MITTE") .. " return mensch,lehrer"))()
local out = assert(io.open("konturen.txt", "w"))
for _, gruppe in ipairs({ mensch(-2.23, -1.93, 2.62, 1), mensch(0.28, -1.93, 2.39, 0.91), lehrer(-0.97, -2, 4.1) }) do
	for _, linie in ipairs(gruppe) do
		for _, p in ipairs(linie) do
			out:write(p[1], " ", p[2], " ")
		end
		out:write("\n")
	end
end
out:close()
local plan = assert(io.open("runde.txt", "w"))
for _, szene in ipairs(film.runde) do
	for _, z in ipairs(szene.bilder) do
		plan:write(
			z.id,
			"|",
			table.concat(
				{ z.kamera[1], table.concat(z.kamera[2], " "), table.concat(z.kamera[3], " "), z.kamera[4] },
				" "
			),
			"|",
			z.text or "",
			"|",
			fr[z.text] or "",
			"\n"
		)
	end
end
plan:close()
