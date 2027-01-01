-- Fertig gestaltete Räume im Erdgeschoss (mit 3D-Bauteilen aus Schulteile.glb):
-- Innenhof, Foyer, Klassenzimmer 1b, Lehrerzimmer, Naturwissenschaften, Turnhalle.
local r = require("@lune/roblox")
local C, E = r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

local M = {}

------------------------------------------------------------------ 1. Innenhof
function M.innenhof(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton, zufall = b.part, b.pipe, w.schmutz, w.ton, w.zufall
	local EG = 0

	-- Verwildertes Kopfsteinpflaster mit Steinplattenweg zwischen Nord- und Südtür
	for z = -16, 16, 4 do
		part("Wegplatte", 0, 0.04, z, 6.2, 0.08, 3.6, ton(rgb(96, 94, 86), 0.14), "Cobblestone", true)
	end
	-- Runder Steinrand + dunkles Erdbeet um den toten Baum
	local beet = pipe(0, 0.18, 0, 0.36, 10.6, "y", rgb(44, 38, 30))
	beet.Material = E.Material.Cobblestone
	for i = 0, 11 do
		local a = i * pi / 6
		local st = part(
			"Randstein",
			math.cos(a) * 5.4,
			0.32,
			math.sin(a) * 5.4,
			1.8,
			0.64,
			0.7,
			rgb(86, 84, 78),
			"Cobblestone",
			true
		)
		st.CFrame *= C.Angles(0, -a, 0)
	end

	-- HINGUCKER: Knorriger 3D-Schulbaum + 6 vergessene 3D-Schulranzen in den Ästen!
	S.setze("Schulbaum", C.new(0, 0.1, 0), 1.0, function(an)
		local stamm = an(pipe(0, 5.5, 0, 11, 2.8, "y", rgb(56, 44, 34)))
		stamm.Material = E.Material.Wood
		stamm.CanCollide = true
	end)
	-- Unsichtbarer Stamm-Kern (CanCollide=true, damit niemand durch den Baum läuft)
	w.sperre(pipe(0, 5.0, 0, 10, 3.0, "y", S.DUNKEL)).CanCollide = true

	-- Sechs hängende Schulranzen hoch in den Ästen + zwei abgefallene am Boden
	local AST_RANZEN = {
		{ -3.8, 7.6, -2.4, 0.4, 0.25 },
		{ 4.1, 8.8, -1.8, -0.7, -0.2 },
		{ -2.9, 9.6, 3.6, 1.3, 0.18 },
		{ 3.5, 7.9, 3.2, -1.8, -0.22 },
		{ 0.6, 10.8, -4.2, 2.4, 0.15 },
		{ -4.6, 8.4, 1.1, 0.9, -0.28 },
	}
	for _, v in AST_RANZEN do
		S.ranzen(v[1], v[2], v[3], v[4], 1.1, v[5])
		w.strecke(
			"Ranzenriemen",
			v[1],
			v[2] + 1.55,
			v[3],
			v[1] * 0.72,
			v[2] + 2.9,
			v[3] * 0.72,
			0.09,
			rgb(36, 28, 22),
			"Fabric",
			true
		)
	end
	S.ranzen(-5.6, EG, 2.4, 1.1, 1.0, 0.35)
	S.ranzen(5.4, EG, -3.2, -0.8, 0.95, -0.3)

	-- Vier Hofbänke (Sitz) + zwei gusseiserne Hof-Laternen (ohne extra Licht -> Schatten-Mondlicht reicht)
	S.flurbank(-12.5, EG, -12.5, pi / 4, 6.4)
	S.flurbank(12.5, EG, -12.5, -pi / 4, 6.4)
	S.flurbank(-12.5, EG, 12.5, -pi / 4, 6.4)
	S.flurbank(12.5, EG, 12.5, pi / 4, 6.4)
	for _, v in { { -16.5, -16.5 }, { 16.5, 16.5 } } do
		pipe(v[1], 5.5, v[2], 11, 0.36, "y", S.DUNKEL).CanCollide = true
		part("Laternenkopf", v[1], 11.4, v[2], 1.3, 1.6, 1.3, rgb(42, 46, 48), "Metal", true)
	end
	-- Laub & Moosflecken
	for i = 1, 10 do
		local a = i * 2.3
		local d = zufall(7, 17)
		schmutz(math.cos(a) * d, 0.06 + i * 0.001, math.sin(a) * d, 5.5, 5.5, "Top", rgb(28, 36, 24), 0.62)
	end
	-- Mondlicht über dem Hof (1 Schattenlicht)
	local mond = part("Hoflicht", 0, 26, 0, 0.4, 0.4, 0.4, S.DUNKEL, "SmoothPlastic", true)
	mond.Transparency = 1
	local ml = b.neu("PointLight", "Licht", mond)
	ml.Color, ml.Range, ml.Brightness, ml.Shadows, ml.Enabled = rgb(146, 174, 214), 48, 0.58, true, true

	S.marke("Heftplatz", 12.5, EG + 2.0, -12.5)
	S.marke("Zettelplatz", -12.5, EG + 2.0, 12.5)
end

------------------------------------------------------------------ 2. Foyer
function M.foyer(S)
	local b, w = S.b, S.w
	local part, pipe, kasten, schmutz, ton = b.part, b.pipe, w.kasten, w.schmutz, w.ton
	local EG, DECK = 0, 14

	-- Marmor-Schachbrettboden + abgetretene Fußmatte am Haupteingang
	for i = 0, 5 do
		for j = 0, 3 do
			local x, z = -16.2 + i * 6.48, 37.8 + j * 6.8
			local hell = (i + j) % 2 == 0
			part(
				"Marmorfliese",
				x,
				0.02,
				z,
				6.38,
				0.04,
				6.7,
				ton(hell and rgb(128, 122, 110) or rgb(54, 52, 48), 0.12),
				"Marble",
				true
			)
		end
	end
	part("Eingangsmatte", 0, 0.06, 58.6, 12.5, 0.06, 4.4, rgb(66, 26, 24), "Fabric", true)
	for _, z in { 42, 54 } do
		part("Deckenbalken", 0, DECK - 0.4, z, 39, 0.8, 0.9, rgb(86, 82, 76), "Concrete", true)
	end

	-- HINGUCKER 1: Schwer vernagelter Haupteingang mit Ketten, Querbrettern und Schild
	kasten("Haupteingang", -6, 6, EG, 10, 61.6, 62.4, S.HOLZ_DUNKEL, "WoodPlanks")
	for i = 0, 4 do
		local brett =
			part("Brett", 0, 1.8 + i * 1.85, 61.22, 13.6, 0.82, 0.32, ton(S.HOLZ_HELL, 0.2), "WoodPlanks", true)
		brett.CFrame *= C.Angles(0, 0, i % 2 == 0 and 0.07 or -0.05)
	end
	local torSchild = part("Eingangsschild", 0, 7.6, 60.96, 8.6, 1.35, 0.12, rgb(52, 22, 18), "Metal", true)
	b.sign(torSchild, "HAUPTEINGANG  •  ZU", "Front", false)
	-- Schräge Stützbalken & rostige Kette vor dem Tor
	w.strecke("Kette", -5.2, 5.2, 61.0, 5.2, 4.8, 61.0, 0.22, S.STAHL, "CorrodedMetal", true)
	part("Schloss", 0, 4.8, 60.85, 0.8, 1.0, 0.4, S.MESSING, "CorrodedMetal", true)

	-- HINGUCKER 2: 3D-Schulvitrine voller Klassenfotos ohne Gesichter + Pokale
	S.setze("Schulvitrine", C.new(0, EG, 49.5), 1.0, function(an)
		an(part("Vitrine", 0, 3.6, 0, 8.0, 7.2, 3.1, S.HOLZ_DUNKEL, "Wood", false))
	end)
	w.sperre(part("Vitrinenkern", 0, 3.6, 49.5, 8.2, 7.3, 3.2, S.DUNKEL))
	-- Transparente Glasscheiben & Klassenfotos ohne Gesichter (mit Texttafel)
	for _, sz in { -1.55, 1.55 } do
		local g = part("Vitrinenglas", 0, 4.7, 49.5 + sz, 7.5, 4.3, 0.06, S.GLAS, "Glass", true)
		g.Transparency = 0.78
	end
	local schild = part("Vitrinenschild", 0, 1.35, 47.92, 5.4, 1.0, 0.06, S.MESSING, "Metal", true)
	b.sign(schild, "KLASSENFOTOS\n1974  –  1989", "Front", false).TextColor3 = rgb(28, 20, 14)
	-- Drei Klassenfotos im oberen Fach (blasse Körper-Umrisse, leere weiße Kreidegesichter!)
	for i, px in { -2.4, 0, 2.4 } do
		local foto = part("Klassenfoto", px, 5.42, 49.08, 1.48, 1.15, 0.04, rgb(124, 116, 102), "Fabric", true)
		if i == 2 then
			b.sign(foto, "KLASSE 1a\nALLE ANWESEND", "Front", false).TextColor3 = rgb(36, 24, 20)
		end
	end

	-- Kleiner vergessener Pförtner-Tresen an der Südwand links
	part("Tresen", -14.5, 1.7, 58.2, 7.2, 3.4, 2.6, S.HOLZ_DUNKEL, "Wood")
	local hinw = part("Schild", -14.5, 4.4, 56.85, 5.2, 1.1, 0.08, rgb(36, 46, 42), "Metal", true)
	b.sign(hinw, "BESUCHER\nBITTE ANMELDEN", "Front", false)
	S.ranzen(14.5, EG, 57.8, 2.6, 1.05, 0.14)

	-- Sitzbänke & Stühle
	S.flurbank(-12, EG, 58.6, pi, 5.8)
	S.flurbank(12, EG, 58.6, pi, 5.8)
	S.stuhl(-15.5, EG, 49.5, -pi / 2)
	S.stuhl(15.5, EG, 49.5, pi / 2)

	S.lautsprecher(0, 11.8, 34.9, "N")
	S.leuchte(0, 12.6, 46.5, DECK, true, true, rgb(224, 208, 178), 0)
	S.leuchte(0, 12.6, 56.5, DECK, true, false, rgb(212, 198, 172), 0.08)
	schmutz(0, 0.07, 53, 9, 8, "Top", rgb(34, 30, 26), 0.65)

	S.marke("Heftplatz", -14.5, 3.55, 58.2)
	S.marke("Zettelplatz", 0, 2.6, 47.2)
	S.szene("SchlechtesEnde", 0, 5.2, 41.5, 0, 5.0, 49.5)
end

------------------------------------------------------------------ 3. Klassenzimmer 1b
function M.klasse1b(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton, zufall = b.part, b.pipe, w.schmutz, w.ton, w.zufall
	local EG, DECK = 0, 14

	for i = 0, 6 do
		part("Dielenstreifen", -60 + i * 4, 0.02, -17, 3.88, 0.04, 33, ton(rgb(82, 58, 38), 0.14), "WoodPlanks", true)
	end
	for _, z in { -27, -17, -7 } do
		part("Deckenbalken", -48, DECK - 0.35, z, 27.2, 0.7, 0.85, rgb(88, 86, 80), "Concrete", true)
	end
	S.leuchte(-48, 12.6, -17, DECK, true, false, rgb(198, 214, 194), 0)
	S.leuchte(-54, 11.6, -8, DECK, false, false, nil, 0.22)

	-- Tafel an der Nordwand (Z = -34) mit unheimlicher Warnung
	part("Podest", -48, 0.16, -31.0, 19.5, 0.32, 4.2, rgb(66, 46, 30), "WoodPlanks", true)
	S.tafel(-48, 6.2, -33.24, 14.5, 5.0, "N", "NICHT UMDREHEN.")
	local pl = part("Plakat", -34.62, 6.5, -17, 0.06, 2.2, 4.2, S.PAPIER, "Fabric", true)
	b.sign(pl, "ANWESENHEIT\nALLE SITZEN STILL.", "Left", false).TextColor3 = rgb(44, 24, 20)

	-- HINGUCKER: 4 3D-Schultische + 6 bewegungslose 3D-Kreidefiguren sitzen auf den 3D-Stühlen!
	local TISCHE = {
		{ -55.2, -22.2, true, true },
		{ -46.4, -22.2, true, false },
		{ -55.2, -12.6, true, true },
		{ -46.4, -12.6, false, true },
	}
	for _, t in TISCHE do
		S.schultisch(t[1], EG, t[2], pi, true)
		S.stuhl(t[1] - 1.3, EG, t[2] + 1.85, 0, S.HOLZ_HELL)
		S.stuhl(t[1] + 1.3, EG, t[2] + 1.85, 0, S.HOLZ_HELL)
		if t[3] then
			-- Schaut stur nach Norden (-Z -> dreh = pi, da Kreidefigur lokal nach +Z blickt!)
			S.kreidefigur(t[1] - 1.3, EG, t[2] + 1.75, pi + zufall(-0.08, 0.08), zufall(0.95, 1.05))
		end
		if t[4] then
			S.kreidefigur(t[1] + 1.3, EG, t[2] + 1.75, pi + zufall(-0.08, 0.08), zufall(0.95, 1.05))
		end
	end
	-- Kreidestaub rund um die Stühle
	for i = 1, 5 do
		schmutz(-55 + i * 2.5, 0.06, -17 + (i % 2) * 5, 6, 6, "Top", rgb(196, 194, 186), 0.72)
	end
	-- Heizkörper unter den Fenstern + Klassenschrank (Versteck) + Maltuer #2
	for _, mz in { -26, -16, -6 } do
		part("Heizkörper", -61.0, 1.5, mz, 0.72, 2.3, 6.0, rgb(124, 122, 114), "CorrodedMetal", true)
	end
	S.ranzen(-58.4, EG, -22.2, 0.5, 1.0, 0.08)
	S.versteck(-59.0, EG, -2.4, 0, S.HOLZ_DUNKEL, "Klassenschrank1b")
	S.lautsprecher(-34.85, 11.8, -17, "O")
	S.maltuer(-48.0, EG, -0.65, "S")

	S.marke("Heftplatz", -55.2, 3.1, -22.2)
	S.marke("Heftplatz", -46.4, 3.1, -12.6)
end

------------------------------------------------------------------ 4. Lehrerzimmer
function M.lehrerzimmer(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton = b.part, b.pipe, w.schmutz, w.ton
	local EG, DECK = 0, 14

	for i = 0, 6 do
		part("Parkett", 36 + i * 4, 0.02, 17, 3.88, 0.04, 33, ton(rgb(78, 56, 38), 0.14), "WoodPlanks", true)
	end
	part("Teppich", 50, 0.06, 17, 15, 0.05, 13, rgb(64, 28, 24), "Fabric", true)
	for _, z in { 7, 17, 27 } do
		part("Deckenbalken", 48, DECK - 0.35, z, 27.2, 0.7, 0.85, rgb(84, 78, 70), "Concrete", true)
	end

	-- HINGUCKER: Roans Pult mit riesigem 3D-Heftberg obenauf + Schokoladentafel aus Alans Fabrik!
	local RX, RZ = 52.0, 17.0
	part("RoansPult", RX, EG + 1.5, RZ, 7.8, 3.0, 4.8, S.HOLZ_DUNKEL, "Wood")
	part("Pultplatte", RX, EG + 3.11, RZ, 8.3, 0.22, 5.2, rgb(48, 30, 18), "Wood")
	S.setze("Heftberg", C.new(RX + 0.8, EG + 3.22, RZ - 0.15) * C.Angles(0, 0.25, 0), 0.72, function(an)
		an(part("Heftsockel", 0, 0.7, 0, 5.2, 1.4, 4.2, rgb(146, 136, 114), "Fabric", true))
	end)
	-- Schokoladentafel aus Alans Fabrik (Verbindung zur großen Geschichte!)
	part("Schokolade", RX - 2.6, EG + 3.29, RZ + 0.9, 1.15, 0.14, 0.68, rgb(62, 32, 16), "SmoothPlastic", true)
	part("Goldpapier", RX - 3.0, EG + 3.29, RZ + 0.9, 0.45, 0.15, 0.7, rgb(172, 136, 54), "Foil", true)
	-- Roter Korrekturstift + Stempel
	pipe(RX - 2.2, EG + 3.27, RZ - 0.7, 0.8, 0.08, "x", rgb(172, 32, 26))
	S.marke("Abgabe", RX - 2.6, EG + 3.5, RZ - 1.2)
	S.marke("Zettelplatz", RX - 2.4, EG + 3.4, RZ + 1.4)

	-- Lehrer-Postfächer an der Nordwand rechts & Kaffeetheke an der Ostwand
	part("PostfachSchrank", 57.5, 4.5, 1.8, 6.8, 8.8, 2.2, S.HOLZ_DUNKEL, "Wood")
	for row = 0, 3 do
		for col = 0, 3 do
			part("Fach", 54.8 + col * 1.75, 1.6 + row * 1.9, 2.95, 1.45, 1.45, 0.1, rgb(28, 20, 14), "Wood", true)
		end
	end
	local fSchild = part("Schild", 57.5, 9.6, 1.8, 6.2, 1.0, 0.12, S.HOLZ_DUNKEL, "Wood", true)
	b.sign(fSchild, "LEHRERFÄCHER\nNUR FÜR PERSONAL", "Back", false)

	-- Kaffeetisch & Kaffeemaschine an der Ostwand
	part("Kaffeetisch", 60.0, 1.5, 9.0, 2.6, 3.0, 6.4, S.HOLZ_HELL, "Wood")
	part("Kaffeemaschine", 60.0, 3.65, 7.6, 1.2, 1.3, 1.4, S.DUNKEL, "Metal", true)
	pipe(60.0, 3.45, 9.4, 0.7, 0.65, "y", rgb(46, 32, 24))
	local vplan = part("Vertretungsplan", 34.62, 6.5, 17, 0.06, 3.4, 4.4, S.PAPIER, "Fabric", true)
	b.sign(vplan, "VERTRETUNGSPLAN\nALLE STUNDEN:\nHERR ROAN", "Right", false).TextColor3 = rgb(88, 24, 20)

	-- Tafel, Versteck-Lehrerschrank, 4 3D-Stühle, Maltuer #3
	S.tafel(46.0, 6.2, 0.76, 12.0, 4.6, "N", "HAUSAUFGABEN\nHIER ABGEBEN")
	S.versteck(59.4, EG, 31.8, 0, S.HOLZ_DUNKEL, "Lehrerschrank")
	S.stuhl(46.0, EG, 12.0, pi)
	S.stuhl(46.0, EG, 22.0, 0)
	S.stuhl(58.5, EG, 17.0, pi / 2)
	S.stuhl(42.0, EG, 17.0, -pi / 2)

	S.lautsprecher(34.85, 11.8, 17, "W")
	S.leuchte(52.5, 11.8, 17, DECK, true, true, rgb(238, 204, 152), 0)
	S.leuchte(42.0, 12.6, 17, DECK, true, false, rgb(206, 218, 198), 0)
	S.maltuer(48.0, EG, 33.35, "S")
	schmutz(48, 0.08, 17, 9, 9, "Top", rgb(34, 28, 22), 0.65)
	S.marke("Heftplatz", 60.0, 3.2, 10.6)
end

------------------------------------------------------------------ 5. Naturwissenschaften
function M.naturwissenschaften(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton = b.part, b.pipe, w.schmutz, w.ton
	local EG, DECK = 0, 14

	-- Helle kalte Laborfliesen
	for i = 0, 4 do
		for j = 0, 5 do
			local x, z = 37.5 + i * 5.2, -31.0 + j * 5.6
			part("Laborfliese", x, 0.02, z, 5.1, 0.04, 5.5, ton(rgb(118, 124, 116), 0.1), "Marble", true)
		end
	end
	for _, z in { -26, -16, -6 } do
		part("Deckenbalken", 48, DECK - 0.35, z, 27.2, 0.7, 0.85, rgb(88, 94, 90), "Concrete", true)
	end
	pipe(48, DECK - 1.1, -17, 26, 0.35, "x", rgb(68, 86, 78))

	-- HINGUCKER 1: 3D-Schulskelett mit schiefer roter Krawatte neben der Tafel!
	S.setze("Schulskelett", C.new(40.2, EG, -29.5) * C.Angles(0, 0.35, 0), 1.08, function(an)
		an(part("SkelettKern", 0, 3.0, 0, 1.5, 5.8, 1.3, rgb(186, 178, 152), "Concrete", false))
	end)
	w.sperre(part("SkelettSperre", 40.2, 3.0, -29.5, 1.7, 6.0, 1.5, S.DUNKEL))

	-- HINGUCKER 2: Zwei Labortische mit Schubladen, Gashähnen und dem Versuch, der danebenging
	for i, tz in { -21.5, -11.5 } do
		part("Labortisch", 49.5, 1.7, tz, 14.2, 3.0, 3.1, rgb(64, 78, 70), "Metal")
		part("Laborsockel", 49.5, 0.1, tz, 13.8, 0.2, 2.7, S.DUNKEL, "Metal", true)
		part("Laborplatte", 49.5, 3.3, tz, 14.8, 0.22, 3.6, rgb(32, 36, 36), "Slate")
		for k = 0, 5 do
			for _, s in { -1, 1 } do
				local x, z = 43.55 + k * 2.38, tz + s * 1.58
				local hoch = (k + i) % 3 == 0
				local offen = k == 3 and s == i * 2 - 3 and 0.5 or 0
				part(
					"Schublade",
					x,
					2.55,
					z + s * offen,
					2.2,
					0.95,
					0.1 + offen * 2,
					ton(rgb(92, 108, 98), 0.12),
					"CorrodedMetal",
					true
				)
				part("Labortür", x, 1.15, z, 2.2, 1.65, 0.1, ton(rgb(88, 104, 94), 0.12), "CorrodedMetal", true)
				part(
					"Griff",
					x,
					hoch and 2.5 or 2.6,
					z + s * (0.1 + offen * 2),
					0.7,
					0.09,
					0.1,
					S.MESSING,
					"Metal",
					true
				)
			end
		end
		S.stelle("Gashahn", 43.2, 3.41, tz, pi / 2)
		S.stelle("Gashahn", 51.4, 3.41, tz, pi / 2)
		S.stuhl(45.2, EG, tz + 2.75, 0.1 * i, S.STAHL)
		S.stuhl(53.8, EG, tz + 2.75, -0.35, S.STAHL)
	end
	-- Tisch hinten: Mikroskop, Waage, ein Aufbau, der noch läuft
	part("Mulde", 49.3, 3.37, -11.5, 1.8, 0.1, 1.6, rgb(12, 15, 15), "Slate", true)
	pipe(49.3, 3.9, -12.5, 1.0, 0.12, "y", S.MESSING)
	pipe(49.3, 4.38, -12.15, 0.75, 0.12, "z", S.MESSING)
	S.setze("Laborglas", C.new(45.4, 3.41, -11.6) * C.Angles(0, 0.4, 0), 1.05, function(an)
		an(pipe(0, 0.8, 0, 1.5, 0.8, "y", rgb(62, 124, 84)))
	end)
	S.stelle("Mikroskop", 52.9, 3.41, -11.3, 0.3)
	S.stelle("Waage", 47.3, 3.41, -12.0, 0.15)
	S.stelle("Schutzbrille", 54.6, 3.41, -10.7, -0.5)
	S.stelle("Papierblaetter", 51.0, 3.42, -10.9, 0.2, 0.5)
	-- Tisch vorn: Mischkessel mit Dreibein, Brenner darunter
	S.setze("Laborglas", C.new(53.6, 3.41, -21.9) * C.Angles(0, pi - 0.4, 0), 1.0, function(an)
		an(pipe(0, 0.8, 0, 1.5, 0.8, "y", rgb(62, 124, 84)))
	end)
	S.gruppe("Mischkessel", function()
		S.stelle("Mischkessel", 47.2, 3.41, -21.6, 0)
		S.stelle("Brenner", 47.2, 3.41, -21.6, 0.5, 0.75)
		local kolben = part("Kolben", 47.2, 5.0, -21.6, 1.5, 1.5, 1.5, rgb(120, 146, 134), "Glass", true)
		kolben.Shape = E.PartType.Ball
		kolben.Transparency = 0.6
		kolben.CastShadow = false
		local hals = pipe(47.2, 5.95, -21.6, 0.7, 0.55, "y", rgb(120, 146, 134))
		hals.Material = E.Material.Glass
		hals.Transparency = 0.6
		-- Füllung: Der Server färbt sie, solange etwas im Kolben ist
		local brei = part("Fuellung", 47.2, 4.78, -21.6, 1.0, 0.9, 1.0, rgb(40, 46, 40), "SmoothPlastic", true)
		b.neu("SpecialMesh", "Form", brei).MeshType = E.MeshType.Sphere
		brei.Transparency = 1
		S.ding("Mischkessel", 47.2, 5.0, -21.6)
	end)
	-- Drei Gläser im Raum: erst nehmen, dann in den Kolben gießen (Anleitung hängt neben der Tafel)
	for _, v in
		{
			{ "Rot", 44.6, 3.41, -22.4, rgb(178, 34, 26) },
			{ "Blau", 55.6, 3.41, -12.1, rgb(36, 82, 186) },
			{ "Gelb", 59.0, 2.95, -30.9, rgb(214, 160, 30) },
		}
	do
		S.gruppe("Glas" .. v[1], function()
			local saft = pipe(v[2], v[3] + 0.3, v[4], 0.56, 0.5, "y", v[5])
			saft.Name = "Saft"
			saft.Material = E.Material.SmoothPlastic
			local glas = pipe(v[2], v[3] + 0.46, v[4], 0.9, 0.62, "y", rgb(150, 170, 160))
			glas.Name = "Becher"
			glas.Material = E.Material.Glass
			glas.Transparency = 0.62
			glas.CastShadow = false
			S.ding("Glas", v[2], v[3] + 0.6, v[4], { Farbe = v[1] })
		end)
	end

	-- Hier ist es passiert: Brandfleck am Boden und an der Decke, Scherben, ein umgeworfener Stuhl
	S.stelle("Brandfleck", 45.6, EG + 0.05, -16.4, 0.4, 1.15)
	S.detail("Brandfleck", C.new(45.6, DECK - 0.02, -14.2) * C.Angles(pi, 0.9, 0), 0.95)
	S.stelle("Scherben", 47.3, EG + 0.05, -15.4, 1.1, 1.2)
	S.stelle("Scherben", 43.9, EG + 0.05, -17.6, 2.7, 0.8)
	S.detail("SchulstuhlB", C.new(50.6, EG + 0.85, -16.8) * C.Angles(0, 0.8, 0) * C.Angles(0, 0, pi / 2))
	S.stelle("Papierblaetter", 56.4, EG + 0.05, -16.6, 2.2, 1.05)

	-- Präparateschrank mit echtem Innenraum: Steine, Pflanzen, eine Hand aus Kreide. Die Ranke wächst heraus
	local sx, sz = 40.5, -1.75
	w.sperre(part("Schrankkern", sx, 4.4, sz, 7.6, 8.6, 2.2, S.HOLZ_DUNKEL, "Wood"))
	part("Schrankrücken", sx, 4.4, -0.75, 7.6, 8.6, 0.14, rgb(36, 26, 18), "Wood", true)
	part("Schrankunterteil", sx, 1.45, sz, 7.6, 2.7, 2.2, S.HOLZ_DUNKEL, "Wood", true)
	part("Schrankdach", sx, 8.6, sz, 8.0, 0.35, 2.5, S.HOLZ_DUNKEL, "Wood", true)
	for _, s in { -1, 1 } do
		part("Schrankseite", sx + s * 3.72, 4.4, sz, 0.18, 8.4, 2.2, S.HOLZ_DUNKEL, "Wood", true)
		part("Schranktür", sx + s * 1.85, 1.45, -2.9, 3.5, 2.3, 0.1, rgb(74, 52, 34), "Wood", true)
		part("Griff", sx + s * 0.35, 1.7, -3.0, 0.12, 0.6, 0.12, S.MESSING, "Metal", true)
	end
	part("Schrankpfosten", sx, 5.7, -2.85, 0.16, 5.6, 0.12, S.HOLZ_DUNKEL, "Wood", true)
	for row = 0, 2 do
		local y = 2.85 + row * 1.92
		part("Regalboden", sx, y, sz, 7.3, 0.1, 2.0, rgb(66, 46, 30), "Wood", true)
		S.stelle(row == 1 and "PraeparateB" or "Praeparate", sx, y + 0.06, sz - 0.3, pi, 1.1)
		for k = -2, 2 do
			local gl = pipe(sx + k * 1.375, y + 0.8, sz - 0.3, 1.45, 0.95, "y", rgb(112, 142, 112))
			gl.Name = "Präparateglas"
			gl.Material = E.Material.Glass
			gl.Transparency = 0.68
			gl.CastShadow = false
		end
	end
	local pg = part("Schrankglas", sx - 1.85, 5.7, -2.86, 3.5, 5.5, 0.05, S.GLAS, "Glass", true)
	pg.Transparency = 0.8
	pg.CastShadow = false
	S.haenge("Ranke", sx + 1.9, 2.9, -2.9, "S", 0.95)
	S.haenge("RankeB", sx - 2.9, 7.2, -2.95, "S", 0.9, 0.2)
	S.haenge("RankeB", 34.66, 8.3, -1.9, "W", 0.75, -0.5)

	-- Tafel, Lehrtafeln, Kittel am Haken, Beistelltisch mit Planetenmodell, Maltuer #4
	S.handschrift(S.tafel(49.5, 6.2, -33.24, 13.5, 4.8, "N", "Versuch 4:  Rot + Blau\nNICHT noch einmal machen!"))
	S.haenge("Elementetafel", 34.66, 7.0, -17, "W", 0.9)
	S.haenge("Mischtafel", 58.9, 7.9, -33.36, "N", 1.0)
	S.haenge("Handtafel", 37.2, 6.6, -33.36, "N", 1.0)
	part("Beistelltisch", 59.0, 1.45, -31.6, 3.4, 2.9, 2.9, rgb(70, 82, 74), "Metal")
	S.stelle("Planetenmodell", 59.5, 2.91, -32.1, 0.4, 0.72)
	S.haenge("Laborkittel", 61.34, 3.0, -21.1, "O", 1.0)
	S.stelle("Flaschenreihe", 61.1, 3.76, -15.4, -pi / 2, 1.05)
	S.stelle("Papierkorb", 36.0, EG + 0.02, -32.0, 1.2)
	S.schalter(34.66, 4.1, -17, "W")
	local warn = part("Warnschild", 45.9, 10.6, -0.7, 4.2, 1.5, 0.06, rgb(206, 168, 48), "SmoothPlastic", true)
	b.sign(warn, "SCHUTZBRILLE\nPFLICHT", "Front", false).TextColor3 = S.DUNKEL

	S.versteck(59.4, EG, -2.4, 0, S.SPIND_GRAU, "Laborschrank")
	S.lautsprecher(34.85, 11.8, -17, "W")
	S.leuchte(49.5, 12.4, -22, DECK, true, true, rgb(186, 232, 198), 0)
	S.leuchte(49.5, 12.4, -10, DECK, true, false, rgb(186, 224, 196), 0)
	S.maltuer(48.0, EG, -0.65, "S")
	schmutz(49, 0.07, -17, 8, 8, "Top", rgb(28, 38, 32), 0.65)

	S.marke("Heftplatz", 49.5, 3.55, -21.5)
	S.marke("Heftplatz", 53.8, 3.55, -11.5)
end

------------------------------------------------------------------ 6. Turnhalle (26 hoch, 36 Bodenfelder, Seilwald!)
function M.turnhalle(S)
	local b, w = S.b, S.w
	local part, pipe, kasten, ton = b.part, b.pipe, w.kasten, w.ton
	local EG, HOCH = 0, 26

	-- HINGUCKER 1: 36 Bodenfelder (6×6 Riesentafel am Hallenboden für die Sportstunde!)
	-- Jedes Feld hat Tag = Bodenfeld, Attribut Raum = Turnhalle, Spalte 1..6, Reihe 1..6
	local SCHIEFER = rgb(24, 34, 30)
	for sp = 1, 6 do
		for rh = 1, 6 do
			local x = -25 + (sp - 1) * 10
			local z = -82 + (rh - 1) * 8
			local feld = part("Bodenfeld", x, 0.04, z, 9.65, 0.08, 7.65, ton(SCHIEFER, 0.08), "Slate", true)
			feld:AddTag("Bodenfeld")
			feld:SetAttribute("Raum", "Turnhalle")
			feld:SetAttribute("Spalte", sp)
			feld:SetAttribute("Reihe", rh)
		end
	end
	-- Weiße Kreide-Spielfeldlinien zwischen den 36 Bodenfeldern
	for sp = 0, 6 do
		part("Spielfeldlinie", -30 + sp * 10, 0.09, -62, 0.14, 0.02, 48.2, S.KREIDE, "Concrete", true)
	end
	for rh = 0, 6 do
		part("Spielfeldlinie", 0, 0.09, -86 + rh * 8, 60.2, 0.02, 0.14, S.KREIDE, "Concrete", true)
	end

	-- Hohe Hallen-Holzbinder unter der 26-Studs-Decke
	for z = -84, -40, 11 do
		part("Dachbinder", 0, HOCH - 1.1, z, 67, 1.8, 1.1, S.HOLZ_DUNKEL, "Wood", true)
	end

	-- HINGUCKER 2: Wald aus 12 geflochtenen 3D-Kletterseilen von der Decke!
	local SEILE = {
		{ -18, -74 },
		{ -8, -78 },
		{ 8, -78 },
		{ 18, -74 },
		{ -22, -62 },
		{ -10, -64 },
		{ 0, -60 },
		{ 10, -64 },
		{ 22, -62 },
		{ -14, -50 },
		{ 0, -48 },
		{ 14, -50 },
	}
	for i, s in SEILE do
		S.setze("Kletterseil", C.new(s[1], 3.2, s[2]) * C.Angles(0, i * 0.9, 0), 1.0, function(an)
			an(w.strecke("Seil", 0, 0, 0, 0, 22.4, 0, 0.28, rgb(128, 106, 72), "Fabric", true))
		end)
	end

	-- Sprossenwände an West- und Ostwand + zwei Basketballkörbe
	for _, sx in { -33.2, 33.2 } do
		for _, sz in { -72, -52 } do
			for _, dz in { -2.8, 2.8 } do
				part("Sprossenholm", sx, 6.2, sz + dz, 0.35, 11.5, 0.35, S.HOLZ_HELL, "Wood", true)
			end
			for y = 1.6, 11.2, 1.2 do
				part("Sprosse", sx, y, sz, 0.22, 0.18, 5.6, S.HOLZ_HELL, "Wood", true)
			end
		end
	end
	-- Basketballbretter an Ost- und Westwand
	for _, s in { -1, 1 } do
		part("Korbbrett", s * 31.8, 13.5, -62, 0.25, 4.4, 6.8, rgb(196, 194, 186), "Wood", true)
		part("Korbring", s * 30.6, 12.1, -62, 2.0, 0.16, 2.0, rgb(184, 58, 28), "Metal", true)
	end
	-- Blaue Turnmatten an der Wand gestapelt
	part("Turnmatte", -31.8, 2.4, -84, 1.2, 4.8, 7.6, rgb(42, 62, 88), "Fabric", false)
	part("Turnmatte", 24.0, 0.35, -88.2, 7.6, 0.7, 2.4, rgb(42, 62, 88), "Fabric", true)

	-- Notausgang im Norden (Z = -90): zwei bewegliche Flügel (Dreht) + 2 Riegel
	for _, s in { -1, 1 } do
		local alt = b.raum()
		local fl = b.neu("Model", s == -1 and "NotausgangLinks" or "NotausgangRechts", alt)
		fl:SetAttribute("Dreht", true)
		b.raum(fl)
		local p = part("Drehpunkt", s * 5, EG + 5, -90, 0.25, 10, 0.25, S.STAHL, "Metal", true)
		p.Transparency = 1
		fl.PrimaryPart = p
		local blatt = part("Torblatt", s * 2.5, EG + 5, -90, 5, 10, 0.8, rgb(46, 72, 54), "Metal")
		if s == -1 then
			b.sign(blatt, "NOTAUSGANG", "Back", true)
		end
		b.raum(alt)
		local riegel = part("Riegel", s * 2.2, EG + 4.4, -89.3, 3.6, 0.5, 0.45, S.MESSING, "Metal", true)
		riegel:AddTag("Riegel")
		riegel:SetAttribute("Raum", "Turnhalle")
	end

	-- Anzeigetafel (Tafel), Geräteraum-Versteck, 4 Turnbänke (Sitz), 3 Lichter (1 Schatten)
	S.tafel(33.24, 10.5, -42, 11.5, 4.8, "O", "PUNKTE\n0  :  0")
	local sportSchild = part("Schild", -33.24, 10.5, -42, 0.14, 2.0, 7.2, rgb(36, 48, 42), "Metal", true)
	b.sign(sportSchild, "SPORTSTUNDE\nNICHT FALLEN", "Right", false)
	S.versteck(31.2, EG, -86, pi / 2, S.SPIND_GRAU, "GeraeteraumSpind")
	local gSchild = part("Schild", 31.2, 8.6, -86, 0.12, 1.0, 4.2, rgb(36, 46, 42), "Metal", true)
	b.sign(gSchild, "GERÄTERAUM", "Left", false)

	S.flurbank(-29.5, EG, -54, pi / 2, 7.6)
	S.flurbank(-29.5, EG, -72, pi / 2, 7.6)
	S.flurbank(29.5, EG, -54, -pi / 2, 7.6)
	S.flurbank(29.5, EG, -72, -pi / 2, 7.6)

	S.lautsprecher(-33.1, 18, -62, "W")
	S.leuchte(-16, 23.6, -54, HOCH, true, false, rgb(206, 220, 200), 0)
	S.leuchte(16, 23.6, -72, HOCH, true, true, rgb(206, 220, 200), 0)
	S.leuchte(0, 23.6, -62, HOCH, true, false, rgb(200, 214, 198), 0)

	S.maltuer(-33.35, EG, -62, "W")
	S.szene("VorSport", 0, 5.8, -42, 0, 14.5, -66)
	S.marke("MonsterStart", 0, EG + 3, -76)
	S.marke("Heftplatz", -29.5, EG + 2.0, -72)
	S.marke("Heftplatz", 29.5, EG + 2.0, -54)
end

return M
