local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local zeiten = { Kunst = 8, Kreidewelt = 6, Sport = 8, Gut = 22, Schlecht = 15 }
local ids = {}
local anzahl = 0
assert(#film.runde == 5)
for _, szene in ipairs(film.runde) do
	assert(zeiten[szene.name] == szene.dauer and #szene.bilder > 0)
	zeiten[szene.name] = nil
	local zeit = -1
	for _, bild in ipairs(szene.bilder) do
		assert(not ids[bild.id])
		ids[bild.id] = true
		anzahl = anzahl + 1
		local k = bild.kamera
		assert(k[1] >= 0 and k[1] > zeit and k[1] < szene.dauer)
		zeit = k[1]
		assert(#k[2] == 3 and #k[3] == 3 and k[4] > 0 and k[4] < 120)
		local abstand = 0
		for j = 1, 3 do
			abstand = abstand + (k[2][j] - k[3][j]) ^ 2
		end
		assert(abstand > 0)
		if bild.text then
			assert(bild.text ~= "" and fr[bild.text] and fr[bild.text] ~= "")
		end
	end
end
assert(anzahl == 9)
print("5 Szenen, 9 Kamerabilder und Texte DE/FR geprüft")
