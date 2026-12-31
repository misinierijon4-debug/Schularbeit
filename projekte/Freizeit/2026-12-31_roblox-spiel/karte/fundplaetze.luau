-- Mögliche Fundorte für Dosen und Batterien in den alten Räumen, immer am Boden am Rand.
-- Weitere Plätze in den alten und alle in den neuen Räumen stehen in anbau.luau und museum.luau.
-- Der Server wählt jede Runde einige davon aus. Neue Räume setzen dieselben Marken selbst:
-- unsichtbares Teil mit dem Tag „DosenPlatz“ oder „BatteriePlatz“, Mitte 0,5 Studs über dem Boden.
local PLAETZE = {
	DosenPlatz = {
		Eingang = { { -26, -11 }, { -26, 26 } },
		Stromraum = { { 76, -12 } },
		Umkleide = { { 77, -60 } },
		["Fließband"] = { { -26, -28 }, { 26, -61 } },
		Formenraum = { { -77, -63 } },
		["Kühlraum"] = { { -76, -137 } },
		Lager = { { 76, -137 } },
		Kesselhalle = { { -5, -137 } },
	},
	BatteriePlatz = {
		Eingang = { { 26, -15 } },
		Stromraum = { { 36, 23 } },
		Umkleide = { { 34, -30 } },
		Formenraum = { { -44, -28 } },
		["Kühlraum"] = { { -35, -95 } },
		Kesselhalle = { { 10, -79 } },
	},
}
return function(map, bau, mark)
	local vorher = bau.raum()
	for _, tag in { "DosenPlatz", "BatteriePlatz" } do
		for _, raum in map:GetChildren() do
			bau.raum(raum)
			for _, v in PLAETZE[tag][raum.Name] or {} do
				mark(tag, v[1], v[2], 0.5)
			end
		end
	end
	bau.raum(vorher)
end
