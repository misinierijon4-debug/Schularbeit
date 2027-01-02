-- Zusätzliche Marken aus plan-kirmes.md: Anklage, Besucher im Einzelspiel und Kameras für die Szenen.
-- (Die 20 Logenplätze stehen bei den Rängen in gassen.luau.)
local r = require("@lune/roblox")
local C, V = r.CFrame, r.Vector3.new

return function(k)
	k.neuesModell("Marken")
	for i = 1, 4 do
		local a = k.pi / 4 + i * k.pi / 2
		k.mark("Anklageplatz", 58 + k.sin(a) * 3.5, -62 + k.cos(a) * 3.5, 3, { Nr = i })
	end
	for i, p in
		{
			{ 0, 45 },
			{ 0, 32 },
			{ 20, 24 },
			{ 36, 36 },
			{ 50, 40 },
			{ 66, 40 },
			{ 27, 2 },
			{ 36, -14 },
			{ 20, -28 },
			{ 0, -40 },
			{ 36, -56 },
			{ -20, -28 },
			{ -36, -14 },
			{ -27, 2 },
			{ -20, 24 },
			{ -24, 46 },
		}
	do
		k.mark("Besucherweg", p[1], p[2], 3, { Nr = i })
	end
	-- Kameramarken: die Vorderseite (-Z) zeigt auf das Ziel
	for _, s in
		{
			{ "Einlass", V(0, 4.5, 36), V(0, 11, 0) },
			{ "Hinterbuehne", V(75, 5, -3.5), V(72, 4.6, -18) },
			{ "Geisterbahn", V(-58, 5.5, 1), V(-58, 3.5, -14) },
			{ "Riesenrad", V(7, 52, -49), V(0, 14, -44) },
			{ "AnklageRichtig", V(58, 4.5, -51), V(58, 5, -62) },
			{ "AnklageFalsch", V(58, 5, -62), V(56.5, 5, -76) },
			{ "Finale", V(0, 5, 30), V(0, 5, 18) },
			{ "GutesEnde", V(58, 5, -72), V(58, 5, -58) },
			{ "SchlechtesEnde", V(-2, 5, 58), V(-14, 6.3, 58) },
		}
	do
		local m = k.mark("Szene", s[2].X, s[2].Z, s[2].Y, { Name = s[1] })
		m.CFrame = C.lookAt(s[2], s[3])
	end
end
