-- Vervollständigt Details und benutzbare Dinge in allen übrigen Schulräumen (schule-detail.md):
-- 1a, 1b, Innenhof, Foyer, Lehrerzimmer, Turnhalle, Flur oben, Musikraum, Bibliothek, Direktorat und Kreidewelt.
-- Jedes „Ding“ sitzt wie in einrichtung.luau in einer eigenen S.gruppe(...), damit der Baum sauber bleibt.
-- Alle Zierteile sind nicht kollidierend, alle Wege und 3,8-Studs-Flure bleiben frei, keine zusätzlichen Lichter.
local r = require("@lune/roblox")
local C, E, rgb = r.CFrame, r.Enum, r.Color3.fromRGB
local pi = math.pi

return function(S)
	local b = S.b
	local part, pipe = b.part, b.pipe
	local EG, OG = 0, 18
	local HOLZ = rgb(78, 54, 34)
	local STAHL = rgb(62, 66, 68)
	local KREIDE = rgb(228, 228, 220)
	local PAPIER = rgb(198, 190, 166)
	local BLAU = rgb(44, 72, 112)
	local ROT = rgb(146, 38, 30)
	local GRUEN = rgb(52, 84, 58)
	local GELB = rgb(190, 152, 56)

	local function inRaum(name, fn)
		local ziel = assert(b.map:FindFirstChild(name), "Raum fehlt: " .. name)
		local alt = b.raum()
		b.raum(ziel)
		fn(ziel)
		b.raum(alt)
	end

	------------------------------------------------------------------ 1. Klassenzimmer 1a: Landkarte, Zettel, Schwamm
	inRaum("Klassenzimmer 1a", function()
		part("Landkarte", -61.35, 6.8, 16, 0.08, 4.4, 6.2, rgb(174, 166, 138), "Fabric", true)
		part("Kartenleiste", -61.3, 9.05, 16, 0.14, 0.2, 6.5, HOLZ, "Wood", true)
		part("Kartenleiste", -61.3, 4.55, 16, 0.14, 0.2, 6.5, HOLZ, "Wood", true)
		for i, v in { { -54, 12 }, { -43, 18 }, { -52, 24 } } do
			local zettel = part("Bankzettel", v[1], 0.07, v[2], 0.85, 0.03, 1.05, PAPIER, "Fabric", true)
			zettel.CFrame *= C.Angles(0, i * 0.6, 0)
		end
		S.gruppe("Schwamm1a", function()
			local d = S.ding("Schwamm", -38.1, 3.55, 32.5)
			local schwamm = part("Schwamm", -38.1, 3.38, 32.5, 0.7, 0.34, 0.48, GELB, "Fabric", true)
			schwamm.Parent = d
		end)
		S.haenge("Jacke", -51.5, 2.2, 33.2, "S")
		S.haenge("JackeB", -47.5, 2.2, 33.2, "S")
	end)

	------------------------------------------------------------------ 2. Klassenzimmer 1b: zittrige Kreidefiguren, freier Platz mit Heft, Schwamm
	inRaum("Klassenzimmer 1b", function()
		for nr, v in { { -54, -10 }, { -46, -16 }, { -52, -22 }, { -42, -24 } } do
			local x, z = v[1], v[2]
			S.gruppe("KreidefigurGruppe" .. nr, function()
				local d = S.ding("Kreidefigur", x, 4.2, z, { Nr = nr })
				local figur = b.neu("Model", "Kreidefigur" .. nr, d)
				local kopf = part("Kreidekopf", x, 4.7, z, 0.9, 0.95, 0.35, KREIDE, "SmoothPlastic", true)
				kopf.Parent = figur
				figur.PrimaryPart = kopf
				for _, ax in { -0.2, 0.2 } do
					local auge = part("Auge", x + ax, 4.78, z + 0.19, 0.12, 0.14, 0.04, S.DUNKEL, "SmoothPlastic", true)
					auge.Parent = figur
				end
				local rumpf = part("Rumpfstrich", x, 3.4, z, 0.16, 1.8, 0.16, KREIDE, "SmoothPlastic", true)
				rumpf.CFrame *= C.Angles(0, 0, (nr % 2 == 0 and 1 or -1) * 0.06)
				rumpf.Parent = figur
				for _, s in { -1, 1 } do
					local arm =
						part("Armstrich", x + s * 0.55, 3.6, z + 0.15, 0.9, 0.12, 0.12, KREIDE, "SmoothPlastic", true)
					arm.CFrame *= C.Angles(0, 0, s * -0.25)
					arm.Parent = figur
				end
			end)
		end
		part("FrischesHeft", -42.5, 2.66, -10.5, 1.25, 0.08, 1.65, rgb(64, 96, 138), "SmoothPlastic", true)
		S.gruppe("Schwamm1b", function()
			local d = S.ding("Schwamm", -49.5, 3.45, -33.1)
			local schwamm = part("Schwamm", -49.5, 3.25, -33.1, 0.7, 0.34, 0.48, GELB, "Fabric", true)
			schwamm.Parent = d
		end)
	end)

	------------------------------------------------------------------ 3. Innenhof: Hüpfspiel, Pfützen, Laub, Fahrradständer, Tischtennisplatte
	inRaum("Innenhof", function()
		local felder = {
			{ 0, 11 },
			{ 0, 8.2 },
			{ -1.4, 5.4 },
			{ 1.4, 5.4 },
			{ 0, 2.6 },
			{ -1.4, -0.2 },
			{ 1.4, -0.2 },
			{ 0, -3.2 },
		}
		S.gruppe("Huepfspiel", function()
			for nr, f in felder do
				local p = part("Huepffeld", f[1], 0.05, f[2], 2.2, 0.04, 2.2, KREIDE, "SmoothPlastic", true)
				p.Transparency = 0.25
				b.sign(p, tostring(nr), "Top", false).TextColor3 = S.DUNKEL
				S.ding("Huepfspiel", f[1], 0.5, f[2], { Feld = nr })
			end
		end)
		for _, v in { { -11, 8, 4.5, 3.2 }, { 10, -9, 5.2, 3.8 } } do
			local pf = part("Pfuetze", v[1], 0.04, v[2], v[3], 0.05, v[4], rgb(36, 44, 54), "Glass", true)
			pf.Reflectance = 0.35
		end
		for i = 1, 14 do
			local lx = -16 + (i * 7) % 32
			local lz = -16 + (i * 11) % 32
			local blatt = part("Laub", lx, 0.05, lz, 0.65, 0.03, 0.5, rgb(104, 64, 30), "Grass", true)
			blatt.CFrame *= C.Angles(0, i * 0.9, 0)
		end
		part("Staenderbasis", -10, 0.14, -17.5, 8.5, 0.2, 1.4, STAHL, "CorrodedMetal", true)
		for k = -3, 3 do
			pipe(-10 + k * 1.1, 1.0, -17.5, 1.8, 0.14, "y", STAHL)
		end
		part("TTPlatte", 12, 2.55, 12, 7.6, 0.25, 4.6, rgb(108, 114, 108), "Concrete", true)
		part("TTNetz", 12, 2.92, 12, 0.12, 0.5, 4.6, STAHL, "Metal", true)
		for _, dx in { -2.2, 2.2 } do
			part("TTBein", 12 + dx, 1.25, 12, 0.45, 2.4, 3.2, rgb(96, 98, 94), "Concrete", true)
		end
	end)

	------------------------------------------------------------------ 4. Foyer: Empfang, Garderobe, Fundkiste, Girlande, Vertretungsplan, Klassenfotos
	inRaum("Foyer", function()
		part("Empfangstresen", -17.8, 1.8, 48, 2.4, 3.6, 8.2, HOLZ, "WoodPlanks", true)
		part("Empfangsglas", -18.9, 5.2, 48, 0.14, 3.4, 7.2, rgb(64, 78, 84), "Glass", true).Transparency = 0.45
		S.haenge("Jacke", 19.3, 2.6, 44, "O")
		S.haenge("JackeB", 19.3, 2.6, 46.5, "O")
		S.stelle("Kinderschuhe", 18.2, EG, 44.2, -pi / 2)
		S.stelle("Kinderschuhe", 18.2, EG, 46.8, -pi / 2)
		S.gruppe("FundkisteGruppe", function()
			local kiste = part("Fundkiste", 17.5, 1.0, 52, 2.4, 1.9, 3.2, HOLZ, "WoodPlanks", true)
			b.sign(kiste, "FUNDKISTE", "Left", false).TextColor3 = KREIDE
			S.ding("Fundkiste", 17.5, 1.8, 52)
		end)
		for i = -5, 5 do
			local f = part(
				"Girlande",
				i * 2.8,
				11.4 - math.abs(i) * 0.14,
				48,
				1.1,
				1.3,
				0.06,
				i % 2 == 0 and ROT or GELB,
				"Fabric",
				true
			)
			f.CFrame *= C.Angles(0, 0, i * 0.06)
		end
		local plan = part("Vertretungsplan", -12, 6.2, 34.65, 5.2, 4.2, 0.12, PAPIER, "Fabric", true)
		b.sign(plan, "VERTRETUNG\n1. Std: Roan\n2. Std: Roan\n3. Std: Roan\n4. Std: Roan", "Back", false).TextColor3 =
			S.DUNKEL
		S.haenge("KlassenfotoA", 9, 5.8, 34.65, "N")
		S.haenge("KlassenfotoB", 12.6, 5.8, 34.65, "N")
		S.gruppe("KlassenfotoGruppe", function()
			S.ding("Klassenfoto", 10.8, 5.6, 35.0, { Stunde = 0 })
		end)
	end)

	------------------------------------------------------------------ 5. Lehrerzimmer: Hefttürme, Kaffeemaschine, Postfächer, Roans Mantel
	inRaum("Lehrerzimmer", function()
		for _, v in { { 58, 6, 9.5 }, { 59, 26, 8.8 }, { 40, 29, 7.6 } } do
			for k = 0, math.floor(v[3]) do
				local h = part(
					"Heftstapel",
					v[1] + (k % 2) * 0.12,
					0.45 + k * 0.9,
					v[2],
					1.8,
					0.85,
					2.2,
					k % 2 == 0 and PAPIER or BLAU,
					"Fabric",
					true
				)
				h.CFrame *= C.Angles(0, k * 0.14, 0)
			end
		end
		S.gruppe("KaffeemaschineGruppe", function()
			part("Kaffeetisch", 58.5, 1.5, 17, 2.4, 3.0, 5.2, HOLZ, "Wood", true)
			part("Kaffeemaschine", 58.5, 3.7, 16.5, 1.2, 1.4, 1.2, S.DUNKEL, "Metal", true)
			part("Kaffeekanne", 58.2, 3.4, 17.6, 0.7, 0.8, 0.7, rgb(42, 24, 14), "Glass", true)
			S.ding("Kaffeemaschine", 58.2, 3.8, 16.8)
		end)
		S.gruppe("PostfachGruppe", function()
			part("Postfachregal", 48, 5.2, 33.1, 7.2, 5.2, 1.1, HOLZ, "WoodPlanks", true)
			for k = -2, 2 do
				part("Postfach", 48 + k * 1.3, 5.2, 32.5, 1.1, 1.1, 0.08, S.DUNKEL, "Wood", true)
			end
			S.ding("Postfach", 48, 4.6, 32.2)
		end)
		part("MantelRumpf", 60.8, 4.4, 10, 0.55, 5.4, 2.0, rgb(32, 30, 32), "Fabric", true)
		part("MantelHut", 60.8, 7.5, 10, 0.6, 0.8, 1.2, rgb(28, 26, 28), "Fabric", true)
	end)

	------------------------------------------------------------------ 6. Turnhalle: Sprossenwand, Basketballkorb, Kästen, Matten, Ballwagen, Anzeigetafel, Linien
	inRaum("Turnhalle", function()
		for _, dz in { -68, -62, -56 } do
			for _, s in { -1.2, 1.2 } do
				part("Sprossenholm", -33.2, 5.5, dz + s, 0.25, 10.5, 0.2, HOLZ, "Wood", true)
			end
			for h = 1, 9 do
				pipe(-33.1, h * 1.05, dz, 2.3, 0.14, "z", HOLZ)
			end
		end
		part("Korbbrett", 0, 12.2, -34.9, 5.8, 3.6, 0.2, KREIDE, "SmoothPlastic", true)
		part("Korbring", 0, 11.0, -36.1, 1.8, 0.14, 1.8, ROT, "Metal", true)
		part("Sprungkasten", 27, 1.8, -50, 3.2, 3.4, 5.2, rgb(146, 104, 58), "Wood", true)
		part("Kastenpolster", 27, 3.65, -50, 3.3, 0.4, 5.3, rgb(92, 46, 30), "Fabric", true)
		for _, mz in { -62, -70 } do
			part("Turnmatte", 26.5, 0.25, mz, 5.4, 0.45, 7.2, BLAU, "Fabric", true)
		end
		S.gruppe("BallGruppe", function()
			part("Ballwagen", -27.5, 1.5, -46, 2.6, 2.8, 3.4, STAHL, "Metal", true)
			local bd = S.ding("Ball", -27.2, 3.2, -46)
			local ball = part("Turnball", -27.2, 3.2, -46, 1.2, 1.2, 1.2, rgb(186, 86, 34), "SmoothPlastic", true)
			ball.Shape = E.PartType.Ball
			ball.Parent = bd
		end)
		S.gruppe("AnzeigetafelGruppe", function()
			local ad = S.ding("Anzeigetafel", 0, 14.5, -88.8, { Felder = 36 })
			local tafel = part("Anzeigetafel", 0, 14.5, -89.2, 9.6, 3.2, 0.3, S.DUNKEL, "Metal", true)
			b.sign(tafel, "FELDER: 36", "Back", true).TextColor3 = rgb(255, 176, 74)
			tafel.Parent = ad
		end)
		part("Hallenlinie", 0, 0.05, -62, 58, 0.03, 0.22, KREIDE, "SmoothPlastic", true).Transparency = 0.45
	end)

	------------------------------------------------------------------ 7. Flur oben: Pinnwand, Kinderbilder, Papierkörbe, Feuerlöscher
	inRaum("Flur oben", function()
		S.haenge("Pinnwand", 0, 23.6, -20.6, "S")
		S.haenge("KinderbildA", -10, 23.5, 20.6, "N")
		S.haenge("KinderbildB", 10, 23.5, 20.6, "N")
		S.stelle("Papierkorb", -29, OG, 29, 0)
		S.stelle("Papierkorb", 29, OG, -29, 0)
		S.haenge("Feuerloescher", -20.6, 22.0, 0, "O")
	end)

	------------------------------------------------------------------ 8. Musikraum: Notenständer, Trommeln, Notenblätter, Metronom, Eierkartons, Klavier
	inRaum("Musikraum", function()
		for k = 0, 4 do
			part("Schallschutz", -61.3, 24.0, 6 + k * 5.2, 0.16, 4.4, 4.4, rgb(126, 118, 102), "Fabric", true)
		end
		for i, v in { { -50, 14 }, { -44, 21 }, { -53, 25 } } do
			local blatt = part("Notenblatt", v[1], OG + 0.05, v[2], 0.9, 0.03, 1.2, PAPIER, "Fabric", true)
			blatt.CFrame *= C.Angles(0, i * 0.8, 0)
		end
		for _, v in { { -54, 10 }, { -42, 12 } } do
			pipe(v[1], OG + 1.8, v[2], 3.6, 0.12, "y", S.DUNKEL)
			local pult = part("Notenpult", v[1], OG + 3.6, v[2], 1.6, 1.1, 0.08, S.DUNKEL, "Metal", true)
			pult.CFrame *= C.Angles(-0.5, 0, 0)
		end
		S.gruppe("KlavierGruppe", function()
			S.ding("Klavier", -54, OG + 3.0, 26)
		end)
		S.gruppe("TrommelGruppe", function()
			local trommel = pipe(-41, OG + 1.4, 24, 2.2, 2.2, "y", ROT)
			trommel.Material = E.Material.SmoothPlastic
			S.ding("Trommel", -41, OG + 2.6, 24)
		end)
		S.gruppe("MetronomGruppe", function()
			part("Metronom", -48, OG + 3.2, 6, 0.7, 1.2, 0.7, HOLZ, "Wood", true)
			S.ding("Metronom", -48, OG + 3.6, 6)
		end)
	end)

	------------------------------------------------------------------ 9. Bibliothek: Buchrücken, Ausleihtheke, Leselampen, Geheimregal
	inRaum("Bibliothek", function()
		part("Ausleihtheke", 40, OG + 1.7, 25, 6.2, 3.4, 2.2, HOLZ, "WoodPlanks", true)
		for _, lx in { 38, 42 } do
			pipe(lx, OG + 4.1, 25, 1.4, 0.16, "y", S.MESSING)
			part("Lampenschirm", lx, OG + 4.9, 25, 1.1, 0.55, 0.8, GRUEN, "Neon", true)
		end
		local buchFarben = { ROT, BLAU, GRUEN, GELB, HOLZ }
		for i = 1, 10 do
			local bx = 46 + (i % 5) * 2.4
			local bz = -18 + math.floor((i - 1) / 5) * 18
			part("Buchruecken", bx, OG + 3.2, bz, 0.35, 1.2, 0.9, buchFarben[i % 5 + 1], "Fabric", true)
		end
		S.gruppe("Geheimregal", function()
			S.ding("Buchregal", 52, OG + 4.2, 0, { Offen = false, Grund = false })
			S.drehbar("Regalfluegel", C.new(52, OG + 4.5, -3.5), 8.6, pi * 0.48, function(a)
				local p = part("Regalbrett", 0, 0, 0, 1.2, 8.6, 5.4, HOLZ, "WoodPlanks", true)
				p.CFrame = a * C.new(0, 0, 2.7)
				local buch = part("Ziehbuch", 0, 0, 0, 1.4, 1.1, 0.35, ROT, "Fabric", true)
				buch.CFrame = a * C.new(0.15, -0.4, 4.4)
			end)
		end)
	end)

	------------------------------------------------------------------ 10. Direktorat: Aktenschränke, Strafzettel, Schlüsselbrett, Teppich, Uhrensammlung, Durchsage
	inRaum("Direktorat", function()
		part("Teppich", 0, OG + 0.05, 48, 14, 0.05, 12, rgb(92, 34, 32), "Fabric", true)
		for k = 0, 2 do
			part("Aktenschrank", -18.2, OG + 3.4, 40 + k * 4.5, 2.4, 6.8, 3.2, STAHL, "Metal", true)
		end
		part("Schluesselbrett", 19.3, OG + 5.6, 44, 0.14, 2.8, 3.4, HOLZ, "Wood", true)
		for k = -2, 2 do
			local ux = k * 3.8
			local ziffer = pipe(ux, OG + 8.6, 34.8, 0.14, 2.0, "z", PAPIER)
			ziffer.Material = E.Material.SmoothPlastic
			part("Uhrzeiger", ux, OG + 8.95, 34.92, 0.08, 0.7, 0.04, S.DUNKEL, "Metal", true)
			part("Uhrzeiger", ux + 0.25, OG + 8.6, 34.92, 0.52, 0.08, 0.04, S.DUNKEL, "Metal", true)
		end
		for k = 0, 2 do
			part("StrafzettelStapel", -4 + k * 1.4, OG + 3.3, 52, 1.0, 0.65, 1.3, PAPIER, "Fabric", true)
		end
		S.gruppe("DurchsageGruppe", function()
			S.ding("Durchsage", 0, OG + 3.8, 52)
		end)
	end)

	------------------------------------------------------------------ 11. Kreidewelt: halb weggewischte Häuser, traurige Sonne, Staubpunkte
	inRaum("Kreidewelt", function()
		local KY = -120
		local sx, sy, sz = 0, KY + 15.5, -3.5
		local sonne = pipe(sx, sy, sz, 0.12, 4.4, "z", KREIDE)
		sonne.Material = E.Material.Neon
		for _, ax in { -0.75, 0.75 } do
			part("Sonnenauge", sx + ax, sy + 0.45, sz + 0.14, 0.35, 0.45, 0.08, S.DUNKEL, "SmoothPlastic", true)
		end
		for k = -2, 2 do
			local mx = sx + k * 0.45
			local my = sy - 0.85 - (k * k) * 0.09
			part("Sonnenmund", mx, my, sz + 0.14, 0.42, 0.18, 0.08, S.DUNKEL, "SmoothPlastic", true)
		end
		for _, hx in { -55, -22, 24, 56 } do
			local haus = part("Kreidehaus", hx, KY + 4.5, -3.6, 8.5, 7.5, 0.08, KREIDE, "SmoothPlastic", true)
			haus.Transparency = 0.55
			part("Kreidedach", hx, KY + 9.2, -3.6, 9.4, 0.22, 0.1, KREIDE, "Neon", true).Transparency = 0.3
			for p = 1, 4 do
				part(
					"Kreidestaub",
					hx - 3 + p * 1.8,
					KY + 1.2 + (p % 2) * 2.2,
					-3.5,
					0.24,
					0.24,
					0.08,
					KREIDE,
					"SmoothPlastic",
					true
				)
			end
		end
	end)
end
