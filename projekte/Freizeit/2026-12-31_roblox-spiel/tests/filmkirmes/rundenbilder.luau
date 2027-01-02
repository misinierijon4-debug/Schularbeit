-- Nur die vereinbarten Einzelbilder. Die Szenenzeiten laufen jeweils ab null.
local bilder = require("../../karte/filmkirmes/runde")
local dauer = { Einlass = 8, Tausch = 5, Anklage = 6, Finale = 7, Gut = 20, Schlecht = 15 }
local letzte = {}
local function gueltig(x)
	assert(type(x) == "number" and x == x and math.abs(x) < 1000)
end
for _, bild in ipairs(bilder) do
	local k = bild.kamera[1]
	assert(#bild.kamera == 1 and #bild.motiv > 0)
	gueltig(k[1])
	assert(k[1] > (letzte[bild.film] or -1) and k[1] < dauer[bild.film])
	letzte[bild.film] = k[1]
	local abstand = 0
	for i = 1, 3 do
		gueltig(k[2][i])
		gueltig(k[3][i])
		abstand = abstand + (k[2][i] - k[3][i]) ^ 2
	end
	assert(abstand > 1 and k[4] > 10 and k[4] < 90)
end
for name in pairs(dauer) do
	assert(letzte[name], name)
end
assert(#bilder == 11)
print("Alle elf Kameraproben liegen innerhalb der sechs Szenen.")
