-- Die Testtür „Kunststunde“: eine alte Klassenzimmertür in der linken Hofmauer, mit Kreide bemalt.
-- Davor ein Kreidefeld auf dem Pflaster, wer darin steht, zählt mit. Bleibt nur, solange sie in Naechte.luau offen ist.
local r = require("@lune/roblox")
local Naechte = require("../../src/shared/Naechte")
local Strich = require("../../tests/kunststunde/laden").lade("Kreidestrich")
local C, E, rgb = r.CFrame, r.Enum, r.Color3.fromRGB
local HOLZ, HOLZ_D, MESSING = rgb(98, 72, 46), rgb(52, 36, 25), rgb(154, 124, 66)
local TAFEL, KREIDE, DUNKEL = rgb(28, 48, 38), rgb(214, 210, 194), rgb(22, 20, 18)
local BERNSTEIN = rgb(255, 176, 74)

-- wand: x der Mauerfläche, z: Mitte der Tür. Die Tür zeigt nach +x in den Hof
return function(h, nr, wand, z)
	local zier, ei, licht, rolle, schrift, ton, zufall = h.zier, h.ei, h.licht, h.rolle, h.schrift, h.ton, h.zufall
	-- Ebene der Tür: X nach rechts, Y nach oben, Z zum Betrachter
	local vorn = C.new(wand, 0, z) * C.Angles(0, math.pi / 2, 0)
	local function auf(name, x, y, t, b, ho, d, farbe, stoff)
		local p = zier(name, 0, 0, 0, b, ho, d, farbe, stoff)
		p.CFrame = vorn * C.new(x, y, t)
		return p
	end
	local function kreide(ebene, linien, dick, wackeln, laenge)
		for _, punkte in linien do
			for _, s in Strich.stuecke(punkte, laenge or 1, wackeln or 0.03) do
				local cf, g = Strich.teil(ebene, s, dick)
				local p = zier("Kreide", 0, 0, 0, g.X, g.Y, g.Z, KREIDE, "SmoothPlastic")
				p.CFrame, p.CastShadow = cf, false
			end
		end
	end

	-- Gewände aus Stein, Türblatt mit Füllungen, einen Spalt weit offen: Dahinter brennt Licht
	for _, s in { -1, 1 } do
		auf("Gewände", s * 2.75, 4.1, 0.2, 0.9, 8.2, 0.9, rgb(104, 98, 88), "Concrete")
		auf("Zarge", s * 2.15, 3.95, 0.3, 0.3, 7.9, 0.5, HOLZ_D, "Wood")
	end
	auf("Sturz", 0, 8.5, 0.25, 6.8, 0.9, 1, rgb(112, 104, 92), "Concrete")
	auf("Zarge", 0, 7.8, 0.3, 4.6, 0.3, 0.5, HOLZ_D, "Wood")
	auf("Stufe", 0, 0.12, 0.75, 5.6, 0.24, 1.5, rgb(104, 98, 88), "Concrete")
	auf("Dahinter", 0, 3.95, 0.06, 4, 7.5, 0.06, rgb(255, 196, 120), "Neon")
	local blatt = vorn * C.new(-2, 0, 0.3) * C.Angles(0, -0.16, 0) * C.new(2, 0, 0)
	local function amBlatt(name, x, y, t, b, ho, d, farbe, stoff)
		local p = zier(name, 0, 0, 0, b, ho, d, farbe, stoff)
		p.CFrame = blatt * C.new(x, y, t)
		return p
	end
	amBlatt("Türblatt", 0, 3.95, 0, 4, 7.5, 0.24, HOLZ, "Wood")
	for _, s in { -1, 1 } do
		amBlatt("Füllung", s * 0.95, 1.6, 0.13, 1.4, 2, 0.06, ton(HOLZ_D, 0.1), "Wood")
	end
	amBlatt("Kickblech", 0, 0.42, 0.14, 3.8, 0.5, 0.05, MESSING, "CorrodedMetal")
	amBlatt("Schlossblech", 1.68, 3.3, 0.14, 0.34, 0.9, 0.05, MESSING, "Metal")
	amBlatt("Klinke", 1.5, 3.45, 0.3, 0.7, 0.14, 0.14, MESSING, "Metal")
	-- Kleine Schultafel auf der Tür: Sonne, Haus und ein Strichmännchen
	amBlatt("Tafelrand", -0.05, 5.05, 0.13, 3.3, 3.5, 0.06, HOLZ_D, "Wood")
	amBlatt("Türtafel", -0.05, 5.05, 0.17, 3, 3.2, 0.06, TAFEL, "Slate")
	local bild = blatt * C.new(-0.05, 5.05, 0.22)
	kreide(bild * C.new(-0.8, 0.9, 0), Strich.form("Sonne", 1), 0.06, 0.015, 0.6)
	kreide(bild * C.new(0.72, -0.35, 0), Strich.form("Strichmann", 1.7), 0.06, 0.02, 0.8)
	kreide(bild * C.new(-0.65, -0.55, 0), Strich.form("Tuer", 1.35), 0.06, 0.02, 0.8)
	kreide(bild, { { { -1.4, -1.32 }, { 1.4, -1.28 } } }, 0.05, 0.03)
	-- Kreidestaub und verirrte Striche an der Mauer: Was drinnen gemalt wird, kommt heraus
	kreide(vorn * C.new(4.6, 4.2, 0.06), Strich.form("Sonne", 1.5), 0.08, 0.03, 0.8)
	kreide(vorn * C.new(-4.4, 4, 0.06), Strich.form("Strichmann", 2.4), 0.08, 0.03, 0.8)

	-- Schild und Anzeige über der Tür
	local schild = auf("Türschild", 0, 9.72, 0.45, 6.4, 0.95, 0.16, rgb(206, 194, 164), "SmoothPlastic")
	-- Die Aufschrift liegt auf der Seite, die in den Hof zeigt
	schrift(schild, Naechte.LISTE[nr].name, "Back", rgb(40, 34, 28))
	local tafel = auf("Anzeigetafel", 0, 8.62, 0.82, 4.2, 0.62, 0.12, DUNKEL, "SmoothPlastic")
	rolle(tafel, "Anzeige", nr)
	schrift(tafel, "FREI", "Back", BERNSTEIN, true, "RobotoMono")
	for k = 1, 4 do
		local birne = ei("Birne", 0, 0, 0, 0.26, 0.26, 0.2, rgb(52, 36, 20), "Neon")
		birne.CFrame = vorn * C.new(-1.5 + k * 0.6, 8.18, 0.84)
		birne.CastShadow = false
		rolle(birne, "Platz" .. k, nr)
	end
	-- Schirmlampe über dem Schild
	auf("Lampenarm", 0, 10.75, 0.7, 0.14, 0.14, 1.4, DUNKEL)
	auf("Lampenschirm", 0, 10.66, 1.4, 1.5, 0.22, 1, DUNKEL)
	local lampe = auf("Kabinenlampe", 0, 10.5, 1.4, 1.1, 0.14, 0.6, rgb(255, 214, 150), "Neon")
	rolle(lampe, "Kabine", nr)
	lampe:SetAttribute("Hell", 1.6)
	licht(lampe, "PointLight", rgb(255, 196, 126), 1.6, 15)

	-- Kreidefeld auf dem Pflaster
	local mx, B, T = wand + 4.5, 7.4, 7.4
	local feld = rolle(zier("Feld", mx, 0.1, z, B, 0.06, T, BERNSTEIN, "Neon"), "Feld", nr)
	feld.Transparency, feld.CastShadow = 0.94, false
	for _, s in { -1, 1 } do
		for k = 0, 4 do
			-- kurze, leicht schiefe Striche wie mit Straßenkreide gezogen
			local l = zufall(1.15, 1.4)
			local d = -B / 2 + (k + 0.5) * B / 5
			local p = zier("Leuchtrand", mx + d, 0.14, z + s * T / 2, l, 0.05, 0.16, BERNSTEIN, "Neon")
			local q = zier("Leuchtrand", mx + s * B / 2, 0.14, z + d, 0.16, 0.05, l, BERNSTEIN, "Neon")
			p.CFrame *= C.Angles(0, zufall(-0.05, 0.05), 0)
			q.CFrame *= C.Angles(0, zufall(-0.05, 0.05), 0)
			p.CastShadow, q.CastShadow = false, false
			rolle(p, "Rand", nr)
			rolle(q, "Rand", nr)
		end
	end
	local bereich = zier("Bereich", mx, 5, z, B, 12, T, DUNKEL)
	bereich.Transparency, bereich.CastShadow = 1, false
	bereich.Material = E.Material.SmoothPlastic
	bereich:SetAttribute("Portal", nr)
end
