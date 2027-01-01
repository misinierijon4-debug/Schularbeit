-- Fertig gestaltete Treppenhäuser und Räume im Obergeschoss (Y = 18..31)
-- mit 3D-Bauteilen aus Schulteile.glb: Schulklavier, Staffelei, Schulmikrofon, Schulspind, Schulstuhl, Kreidefigur, Schulranzen.
local r = require("@lune/roblox")
local C, E = r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

local M = {}

------------------------------------------------------------------ Treppenhaus West (Strichmännchen an der Wand!)
function M.treppenhaus_west(S)
	local b, w = S.b, S.w
	local part, strecke, ei = b.part, w.strecke, w.ei
	local KREIDE = S.KREIDE

	-- HINGUCKER: 7 gezeichnete Kreide-Strichmännchen klettern an der Westwand (X = -33.38) die Stufen mit hoch!
	for i = 0, 6 do
		local t = i / 6
		local z = 43.0 + t * 12.0
		local y = 2.8 + t * 8.6
		local x = -33.38
		-- Kopf
		ei("Kreidekopf", x, y + 1.35, z, 0.06, 0.55, 0.55, KREIDE, "Concrete")
		-- Rumpf
		strecke("Kreidekörper", x, y + 1.05, z, x, y + 0.15, z + 0.12, 0.09, KREIDE, "Concrete", false, true)
		-- Schreitende Beine (wechseln Schritt!)
		local s = i % 2 == 0 and 0.45 or -0.35
		strecke("Kreidebein", x, y + 0.15, z + 0.12, x, y - 0.65, z + 0.12 + s, 0.08, KREIDE, "Concrete", false, true)
		strecke("Kreidebein", x, y + 0.15, z + 0.12, x, y - 0.55, z + 0.12 - s, 0.08, KREIDE, "Concrete", false, true)
		-- Arme greifen nach oben!
		strecke("Kreidearm", x, y + 0.85, z, x, y + 1.2, z + 0.55, 0.08, KREIDE, "Concrete", false, true)
		strecke("Kreidearm", x, y + 0.85, z, x, y + 0.5, z - 0.4, 0.08, KREIDE, "Concrete", false, true)
	end
	-- Große Kreidefigur am Zwischenpodest winkt hinauf (Südwand Z = 61.38)
	ei("Kreidekopf", -27, 13.6, 61.38, 0.72, 0.72, 0.06, KREIDE, "Concrete")
	strecke("Kreidekörper", -27, 13.2, 61.38, -27, 11.8, 61.38, 0.1, KREIDE, "Concrete", false, true)
	strecke("Kreidearm", -27, 12.9, 61.38, -26.1, 13.6, 61.38, 0.09, KREIDE, "Concrete", false, true)
	strecke("Kreidearm", -27, 12.9, 61.38, -27.9, 12.4, 61.38, 0.09, KREIDE, "Concrete", false, true)
	-- Vergessener Schulranzen auf dem Zwischenpodest in der Ecke
	S.ranzen(-32.2, 9.0, 60.2, 0.6, 0.95, 0.1)
end

------------------------------------------------------------------ Treppenhaus Ost (Kaugummi & Kreidehände!)
function M.treppenhaus_ost(S)
	local b, w = S.b, S.w
	local ei, zufall = w.ei, w.zufall
	local KREIDE = S.KREIDE

	-- HINGUCKER 1: Dutzende alte bunte Kaugummis kleben am Handlauf des Geländers (X = 27)
	local KAUGUMMI = { rgb(176, 98, 118), rgb(96, 152, 122), rgb(186, 168, 92), rgb(118, 134, 178) }
	for i = 0, 13 do
		local t = i / 13
		local z = 42.5 + t * 12.5
		local y = 3.15 + t * 8.9
		ei(
			"Kaugummi",
			27.0 + zufall(-0.14, 0.14),
			y,
			z,
			zufall(0.18, 0.34),
			zufall(0.12, 0.22),
			zufall(0.22, 0.38),
			KAUGUMMI[i % 4 + 1],
			"SmoothPlastic"
		)
		ei(
			"Kaugummi",
			27.0 + zufall(-0.14, 0.14),
			12.1 + (1 - t) * 8.9,
			z,
			zufall(0.18, 0.32),
			zufall(0.12, 0.2),
			zufall(0.22, 0.34),
			KAUGUMMI[(i + 2) % 4 + 1],
			"SmoothPlastic"
		)
	end
	-- HINGUCKER 2: Blasse Kreidehände greifen an der Ostwand (X = 33.38) die Treppe hoch!
	for i = 0, 8 do
		local t = i / 8
		local z = 43.0 + t * 12.0
		local y = 3.2 + t * 8.8 + (i % 2) * 0.7
		ei("Kreidehand", 33.38, y, z, 0.05, 0.52, 0.46, KREIDE, "Concrete")
		for f = -2, 2 do
			ei("Finger", 33.38, y + 0.36, z + f * 0.11, 0.04, 0.34, 0.09, KREIDE, "Concrete")
		end
	end
	S.ranzen(32.2, 9.0, 60.2, -0.7, 0.95, -0.1)
end

------------------------------------------------------------------ Flur oben (Y = 18..31, Mathe-Endlosflur, Blick in den Hof)
function M.flur_oben(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton = b.part, b.pipe, w.schmutz, w.ton
	local OG, DECK = 18, 31
	local SPIND = S.SPIND_BLAU

	-- Kachelboden in kaltem Blaugrau rund um alle 4 Flügel
	for _, x in { -30.2, -23.8, 23.8, 30.2 } do
		for j = 0, 10 do
			local z = -30.5 + j * 6.1
			local hell = ((x > 0 and 1 or 0) + (math.abs(x) > 27 and 1 or 0) + j) % 2 == 0
			part(
				"FlurflieseOben",
				x,
				OG + 0.02,
				z,
				6.28,
				0.04,
				6.0,
				ton(hell and rgb(112, 118, 116) or rgb(66, 74, 78), 0.1),
				"Concrete",
				true
			)
		end
	end
	for _, z in { -30.2, -23.8, 23.8, 30.2 } do
		for i = 0, 5 do
			local x = -17.0 + i * 6.8
			local hell = ((z > 0 and 1 or 0) + (math.abs(z) > 27 and 1 or 0) + i) % 2 == 0
			part(
				"FlurflieseOben",
				x,
				OG + 0.02,
				z,
				6.68,
				0.04,
				6.28,
				ton(hell and rgb(112, 118, 116) or rgb(66, 74, 78), 0.1),
				"Concrete",
				true
			)
		end
	end

	-- Deckenbalken & Leitungen + 4 Lichter (1 Schattenlicht im Westflur)
	for z = -30, 30, 12 do
		part("Flurträger", -27, DECK - 0.35, z, 13.0, 0.7, 0.85, rgb(84, 88, 90), "Concrete", true)
		part("Flurträger", 27, DECK - 0.35, z, 13.0, 0.7, 0.85, rgb(84, 88, 90), "Concrete", true)
	end
	for x = -18, 18, 12 do
		part("Flurträger", x, DECK - 0.35, -27, 0.85, 0.7, 13.0, rgb(84, 88, 90), "Concrete", true)
		part("Flurträger", x, DECK - 0.35, 27, 0.85, 0.7, 13.0, rgb(84, 88, 90), "Concrete", true)
	end
	pipe(-22.2, DECK - 1.0, 0, 66, 0.32, "z", S.STAHL)
	pipe(22.2, DECK - 1.0, 0, 66, 0.32, "z", S.STAHL)

	S.leuchte(-27, OG + 11.8, 14, DECK, true, true, rgb(192, 212, 224), 0)
	S.leuchte(-27, OG + 11.8, -14, DECK, true, false, rgb(192, 212, 224), 0)
	S.leuchte(27, OG + 11.8, 14, DECK, true, false, rgb(192, 212, 224), 0)
	S.leuchte(27, OG + 11.8, -14, DECK, true, false, rgb(192, 212, 224), 0)

	-- 3D-Spindreihen (Schulspind) im West- und Ostflur oben (für die Mathe-Wiederholungs-Stunde!)
	local function spindReihe(seiteX, zStart, anzahl)
		local xKern = seiteX * 32.6
		local xTuer = seiteX * 31.68
		local dreh = seiteX == -1 and pi / 2 or -pi / 2
		local breite = anzahl * 2.1
		local zMitte = zStart + breite / 2 - 1.05
		part("Spindbank", xKern, OG + 3.6, zMitte, 1.75, 7.2, breite, SPIND, "Metal", false)
		for k = 0, anzahl - 1 do
			S.spindblatt3d(xTuer, OG + 3.6, zStart + k * 2.1, dreh)
		end
	end
	spindReihe(-1, 12.8, 5)
	spindReihe(-1, -2.1, 3)
	spindReihe(-1, -21.2, 5)
	spindReihe(1, -12.0, 5)
	spindReihe(1, 2.0, 5)

	-- Mathe-Hinweisplakat im Westflur oben
	local mathe = part("Schild", -33.42, OG + 9.2, 17.0, 0.1, 1.45, 7.4, rgb(34, 46, 56), "Metal", true)
	b.sign(mathe, "MATHEMATIK\n1 + 1 = ?", "Right", false)
	-- Heizkörper unter den großen Hoffenstern (mit freiem Blick quer über den Innenhof!)
	for _, hx in { -21.0, 21.0 } do
		for _, hz in { -11, 0, 11 } do
			part("Heizkörper", hx, OG + 1.5, hz, 0.65, 2.2, 5.2, rgb(120, 124, 122), "CorrodedMetal", true)
		end
	end
	schmutz(-27, OG + 0.06, 0, 8, 12, "Top", rgb(32, 34, 36), 0.68)

	-- Szene-Kamera für Mathe-Stunde (endloser Flur)
	S.szene("Mathe", -27, OG + 5.0, 26, -27, OG + 5.0, -24)
end

------------------------------------------------------------------ Musikraum (oben, X -62..-34, Z 0..34)
function M.musikraum(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton = b.part, b.pipe, w.schmutz, w.ton
	local OG, DECK = 18, 31

	for i = 0, 6 do
		part("Parkett", -60 + i * 4, OG + 0.02, 17, 3.88, 0.04, 33, ton(rgb(94, 68, 44), 0.14), "WoodPlanks", true)
	end
	-- Akustik-Holzlatten an der Decke und Rückwand
	for _, z in { 7, 17, 27 } do
		part("Akustikbalken", -48, DECK - 0.35, z, 27, 0.7, 0.85, S.HOLZ_DUNKEL, "Wood", true)
	end
	for _, ax in { -57.5, -53.2, -42.8, -38.5 } do
		part("Akustikplatte", ax, OG + 6.5, 33.35, 3.4, 4.8, 0.16, rgb(76, 56, 40), "Fabric", true)
	end

	-- HINGUCKER: Großes schwarzes 3D-Schulklavier auf kleinem Podest + Versteck darunter!
	part("Klavierpodest", -57.2, OG + 0.15, 17, 5.4, 0.3, 9.2, rgb(58, 38, 24), "WoodPlanks", true)
	-- Klavier schaut nach +X (dreh = pi/2, weil Vorderseite +Z ist!)
	S.setze("Schulklavier", C.new(-57.5, OG + 0.3, 17) * C.Angles(0, pi / 2, 0), 1.12, function(an)
		an(part("Klavierkorpus", 0, 2.5, 0, 6.2, 5.0, 3.2, rgb(24, 22, 22), "SmoothPlastic", false))
	end)
	-- Versteck direkt am/unter dem Klavier (LookVector nach +X in den Raum -> dreh = -pi/2)
	local verst = part("KlavierVersteck", -57.5, OG + 3.9, 17, 3.4, 6.2, 4.2, rgb(24, 22, 22), "Wood", false)
	verst.CFrame = C.new(-57.5, OG + 3.1, 17) * C.Angles(0, -pi / 2, 0)
	verst.Transparency = 1
	verst:AddTag("Versteck")
	verst:SetAttribute("Raum", "Musikraum")
	-- Klavierhocker vor den Tasten (Sitz) + offenes Notenheft
	S.stuhl(-53.4, OG, 17, pi / 2, S.HOLZ_DUNKEL)
	part("Notenblatt", -56.4, OG + 4.0, 17, 0.1, 1.0, 1.6, S.PAPIER, "Fabric", true)

	-- Notenständer + Halbkreis aus 3D-Schulstühlen (mit 2 stillen 3D-Kreidefiguren für die Musik-Szene!)
	local PLAETZE = {
		{ -48.5, 11.0, 0.45, true },
		{ -47.0, 17.0, pi / 2, false },
		{ -48.5, 23.0, pi - 0.45, true },
		{ -44.0, 26.0, 0.2, false },
	}
	for _, p in PLAETZE do
		S.stuhl(p[1], OG, p[2], p[3])
		-- Schmaler Notenständer davor
		pipe(p[1] - 1.6, OG + 1.8, p[2], 3.4, 0.12, "y", S.DUNKEL)
		local pult = part("Notenpult", p[1] - 1.6, OG + 3.6, p[2], 0.1, 1.0, 1.5, S.DUNKEL, "Metal", true)
		pult.CFrame *= C.Angles(0, 0, -0.35)
		if p[4] then
			S.kreidefigur(p[1], OG, p[2], p[3] + pi, 0.98)
		end
	end

	-- Tafel mit Tonleiter + Ruhe-Schild + Maltuer #6 + Szene „Musik“ + 2 Lichter (1 Schatten auf Klavier!)
	S.tafel(-48, OG + 6.0, 0.76, 13.0, 4.6, "N", "TONLEITER\nC  D  E  F  G  A  H")
	local schild = part("Schild", -34.62, OG + 6.6, 17, 0.06, 1.8, 5.2, rgb(42, 34, 28), "Wood", true)
	b.sign(schild, "RUHE BEIM SPIELEN", "Left", false)

	S.lautsprecher(-34.85, OG + 10.8, 17, "O")
	S.leuchte(-55.5, OG + 11.8, 17, DECK, true, true, rgb(232, 206, 162), 0)
	S.leuchte(-43.0, OG + 11.8, 17, DECK, true, false, rgb(196, 208, 218), 0)
	S.maltuer(-48.0, OG, 33.35, "S")
	S.szene("Musik", -40, OG + 5.0, 17, -57.5, OG + 3.5, 17)
	schmutz(-49, OG + 0.06, 17, 9, 9, "Top", rgb(30, 26, 22), 0.65)

	S.marke("Heftplatz", -54.5, OG + 3.8, 17)
	S.marke("Heftplatz", -46.0, OG + 2.2, 8)
end

------------------------------------------------------------------ Kunstraum (oben, X -62..-34, Z -34..0)
function M.kunstraum(S)
	local b, w = S.b, S.w
	local part, pipe, ei, schmutz, ton = b.part, b.pipe, w.ei, w.schmutz, w.ton
	local OG, DECK = 18, 31

	-- Abgetretene Dielen mit echten Farbspritzern
	for i = 0, 8 do
		part("Diele", -60 + i * 3, OG + 0.02, -17, 2.94, 0.04, 33, ton(rgb(104, 84, 62), 0.14), "WoodPlanks", true)
	end
	for _, z in { -26, -17, -8 } do
		part("Deckenbalken", -48, DECK - 0.35, z, 27, 0.7, 0.85, rgb(86, 72, 54), "Wood", true)
	end
	for i, v in
		{
			{ "Farbspritzer", -51.4, -19.4, 0.4, 1.0 },
			{ "FarbspritzerB", -44.6, -26.0, 2.2, 1.0 },
			{ "FarbspritzerC", -42.2, -16.4, 1.2, 1.1 },
			{ "FarbspritzerB", -57.3, -12.6, 4.1, 0.8 },
			{ "Farbspritzer", -38.0, -11.5, 3.3, 0.6 },
			{ "FarbspritzerC", -50.2, -28.6, 5.0, 1.2 },
		}
	do
		S.stelle(v[1], v[2], OG + 0.045 + i * 0.003, v[3], v[4], v[5])
	end

	-- HINGUCKER: fünf Staffeleien. Auf jedem Bild steht Roan näher. Wer wegschaut und wieder hinsieht,
	-- sieht ihn einen Schritt weiter. Das letzte Bild ist danach leer.
	-- Das nächste Bild steckt schon unsichtbar in der Leinwand, das eigene Handy tauscht die beiden.
	local STAFFELEIEN = {
		{ -54.6, -28.2, 0.95, "RoanbildA", "RoanbildB" },
		{ -53.0, -23.9, 1.25, "RoanbildB", "RoanbildC" },
		{ -52.4, -19.6, 1.5, "RoanbildC", "RoanbildD" },
		{ -52.9, -15.3, 1.75, "RoanbildD", "RoanbildE" },
		{ -52.7, -11.1, 2.0, "RoanbildF", "RoanbildG" },
	}
	for i, st in STAFFELEIEN do
		local lage = C.new(st[1], OG, st[2]) * C.Angles(0, st[3], 0)
		S.setze("Staffelei", lage, 1.0, function(an)
			an(part("Staffeleibein", -0.7, 2.8, 0, 0.16, 5.6, 0.2, S.HOLZ_DUNKEL, "Wood", true))
			an(part("Staffeleibein", 0.7, 2.8, 0, 0.16, 5.6, 0.2, S.HOLZ_DUNKEL, "Wood", true))
		end)
		w.sperre(part("Staffeleisperre", st[1], OG + 2.8, st[2], 1.8, 5.6, 1.6, S.DUNKEL))
		S.gruppe("Bild", function()
			local flaeche = lage * C.new(0, 4.22, 0.3) * C.Angles(-0.1, 0, 0)
			S.detail(st[4], flaeche).Name = "Jetzt"
			S.detail(st[5], flaeche * C.new(0, 0, -0.08)).Name = "Danach"
			local o = flaeche.Position
			S.ding("Bild", o.X, o.Y, o.Z, { Nr = i })
		end)
	end
	-- Vom letzten Bild führen Schuhabdrücke aus Farbe zur Tür
	S.gruppe("Spur", function()
		for i = 0, 11 do
			local x, z = -53.0 + i * 1.5, -8.0 + math.sin(i * 0.5) * 0.35
			S.stelle("Schuhabdruck", x, OG + 0.07, z + (i % 2 == 0 and -0.42 or 0.42), -pi / 2, 1.05 - i * 0.012)
		end
		S.ding("Spur", -50, OG + 0.3, -8)
	end)
	for i, v in { { -49.4, -26.4, 0.9 }, { -48.2, -21.8, 1.3 }, { -48.0, -17.4, 1.8 }, { -47.7, -13.6, 1.5 } } do
		S.stuhl(v[1], OG, v[2], v[3] + pi + (i % 2) * 0.25)
	end

	-- Der leere Hocker, den alle gemalt haben, auf seinem Podest
	local podest = part("Podest", -44, OG + 0.16, -6, 0.24, 3.6, 3.6, rgb(88, 64, 42), "Wood", true)
	podest.Shape = E.PartType.Cylinder
	podest.CFrame *= C.Angles(0, 0, pi / 2)
	S.stelle("Hocker", -44, OG + 0.28, -6, 0.3, 0.76)
	S.haenge("Farbverlauf", -43.2, OG + 6.3, -0.62, "S", 1.15)

	-- Malertisch an der Westwand, darüber die Tonmenschen. Auf dem Tisch trocknet ein Kopf
	part("Arbeitstisch", -59.9, OG + 2.85, -17, 2.9, 0.22, 9.4, S.HOLZ_DUNKEL, "Wood")
	w.sperre(part("Tischkern", -59.9, OG + 1.4, -17, 2.6, 2.7, 9.0, S.DUNKEL))
	for _, dz in { -4.4, 0, 4.4 } do
		part("Tischbein", -58.7, OG + 1.4, -17 + dz, 0.3, 2.8, 0.3, S.HOLZ_DUNKEL, "Wood", true)
		part("Tischbein", -61.0, OG + 1.4, -17 + dz, 0.3, 2.8, 0.3, S.HOLZ_DUNKEL, "Wood", true)
	end
	part("Tischboden", -59.9, OG + 0.7, -17, 2.5, 0.12, 9.0, rgb(70, 52, 36), "Wood", true)
	S.stelle("Farbeimer", -60.2, OG + 0.76, -18.6, pi / 2, 0.55)
	S.stelle("Tonkopf", -59.9, OG + 2.96, -13.6, pi / 2 + 0.35, 1.0)
	S.stelle("Malzeug", -59.6, OG + 2.96, -17.6, pi / 2, 0.95)
	S.stelle("Pinselglas", -60.4, OG + 2.96, -15.6, 0.4, 1.0)
	S.stelle("Pinselglas", -60.5, OG + 2.96, -20.9, 1.9, 0.9)
	S.haenge("Tonfiguren", -61.34, OG + 6.1, -17, "W", 1.1)

	-- Waschbecken, Trockenregal, Leinwände, Bilderleine und die verhüllte Figur in der Ecke
	S.haenge("Kunstbecken", -38.2, OG, -33.34, "N", 1.0)
	w.sperre(part("Beckensperre", -38.2, OG + 1.9, -32.3, 4.4, 3.8, 2.0, S.DUNKEL))
	S.stelle("Trockenregal", -37.3, OG, -1.75, pi)
	w.sperre(part("Regalsperre", -37.3, OG + 3.1, -1.75, 3.3, 6.2, 2.0, S.DUNKEL))
	S.haenge("Leinwandstapel", -54.0, OG + 0.04, -0.66, "S", 0.95)
	S.stelle("Bilderleine", -42.5, OG + 12.35, -17, 0, 1.15)
	S.stelle("Statue", -59.3, OG + 0.02, -31.4, 0.75, 1.08)
	w.sperre(part("Statuensperre", -59.3, OG + 3.2, -31.4, 2.2, 6.4, 2.2, S.DUNKEL))
	S.stelle("Farbeimer", -45.8, OG + 0.05, -30.6, 0.6, 1.0)
	S.stelle("Papierblaetter", -40.0, OG + 0.06, -21.4, 0.9, 1.0)
	S.schalter(-34.66, OG + 4.1, -17, "O")

	-- Tafel in Handschrift, daneben mit Kreide an die Wand gezeichnet: der leere Hocker
	S.handschrift(S.tafel(-48, OG + 6.0, -33.24, 13.0, 4.6, "N", "Heute malen wir Herrn Roan.\nEr sitzt ganz still."))
	local flaeche = C.new(-56.6, OG + 6.2, -33.38)
	for _, zug in
		{
			{
				{ -0.7, 0.5 },
				{ -0.3, 0.68 },
				{ 0.3, 0.68 },
				{ 0.7, 0.5 },
				{ 0.3, 0.34 },
				{ -0.3, 0.34 },
				{ -0.7, 0.5 },
			},
			{ { -0.5, 0.4 }, { -0.72, -1.3 } },
			{ { 0.5, 0.4 }, { 0.72, -1.3 } },
			{ { -0.1, 0.32 }, { -0.16, -1.1 } },
			{ { -0.62, -0.5 }, { 0.62, -0.46 } },
		}
	do
		S.kreidestrich(flaeche, zug, 0.055)
	end
	local motto = part("Plakat", -34.66, OG + 5.9, -17, 0.06, 2.2, 5.0, S.PAPIER, "Fabric", true)
	b.sign(motto, "WAS DU MALST,\nWIRD ECHT.", "Left", false).TextColor3 = rgb(92, 22, 18)
	S.versteck(-59.2, OG, -2.4, 0, S.HOLZ_DUNKEL, "Farbschrank")
	S.haenge("KinderbildC", -57.17, OG + 5.3, -2.6, "W", 1.0)
	S.haenge("Farbverlauf", -57.17, OG + 2.6, -2.1, "W", 0.9)
	S.lautsprecher(-34.85, OG + 10.8, -17, "O")
	S.leuchte(-52, OG + 11.8, -18, DECK, true, true, rgb(224, 214, 192), 0)
	S.leuchte(-42, OG + 11.8, -12, DECK, true, false, rgb(206, 214, 210), 0)
	S.maltuer(-48.0, OG, -0.65, "S")
	schmutz(-48, OG + 0.06, -17, 9, 9, "Top", rgb(34, 28, 26), 0.65)

	S.marke("Heftplatz", -59.2, OG + 3.2, -20)
	S.marke("Heftplatz", -44.0, OG + 2.2, -6)
end

------------------------------------------------------------------ Bibliothek (oben, X 34..62, Z -34..34)
function M.bibliothek(S)
	local b, w = S.b, S.w
	local part, pipe, kasten, strecke, ton = b.part, b.pipe, w.kasten, w.strecke, w.ton
	local OG, DECK = 18, 31

	-- Dunkler Holzboden + langer roter Leseteppich
	part("Leseteppich", 40.5, OG + 0.04, 0, 5.2, 0.05, 58, rgb(66, 24, 24), "Fabric", true)
	for z = -28, 28, 14 do
		part("Deckenbalken", 48, DECK - 0.35, z, 27, 0.7, 0.9, S.HOLZ_DUNKEL, "Wood", true)
	end

	-- HINGUCKER: Hohes Bücherregal-Labyrinth (68 Studs lang!) voller bunter Buchreihen + Bibliotheksleiter!
	local BUCH_FARBEN = { rgb(86, 30, 26), rgb(34, 58, 46), rgb(38, 52, 78), rgb(118, 86, 42), rgb(64, 42, 32) }
	local REGALE = {
		{ 46.5, -15, -3, "REGAL A – F" },
		{ 46.5, 3, 15, "REGAL G – M" },
		{ 56.5, -26, -6, "REGAL N – S" },
		{ 56.5, 6, 26, "REGAL T – Z" },
	}
	for rIdx, v in REGALE do
		local x, z1, z2 = v[1], v[2], v[3]
		kasten("Bücherregal", x - 1.05, x + 1.05, OG, OG + 9.6, z1, z2, S.HOLZ_DUNKEL, "Wood")
		-- Regalböden + farbige Buchblöcke auf beiden Seiten
		for ebene = 0, 3 do
			local by = OG + 1.4 + ebene * 2.1
			kasten("Regalbrett", x - 1.14, x + 1.14, by - 0.14, by, z1, z2, S.HOLZ_HELL, "Wood", true)
			local segmente = math.max(2, math.floor((z2 - z1) / 4))
			for s = 0, segmente - 1 do
				local bz = z1 + 2.0 + s * ((z2 - z1 - 4.0) / math.max(1, segmente - 1))
				local bf = ton(BUCH_FARBEN[(rIdx + ebene + s) % #BUCH_FARBEN + 1], 0.18)
				part("Buchreihe", x, by + 0.72, bz, 2.18, 1.35, 3.0, bf, "Fabric", true)
			end
		end
		-- Regalschild oben an der Stirnseite
		local rs = part("Regalschild", x, OG + 10.2, z2 + 0.08, 2.1, 0.9, 0.1, S.MESSING, "Metal", true)
		b.sign(rs, v[4], "Back", false).TextColor3 = rgb(28, 20, 14)
	end
	-- Schräge Bibliotheksleiter am Regal G-M
	for _, dz in { -0.7, 0.7 } do
		strecke("Leiterholm", 44.1, OG + 0.1, 9 + dz, 45.4, OG + 9.5, 9 + dz, 0.14, S.HOLZ_HELL, "Wood", true)
	end
	for k = 1, 6 do
		local t = k / 7
		part("Sprosse", 44.1 + t * 1.3, OG + t * 9.4, 9, 0.16, 0.1, 1.4, S.HOLZ_HELL, "Wood", true)
	end

	-- Zwei Lesetische mit grünen Bibliotheks-Tischlampen & 3D-Stühlen (lassen den Hauptgang bei X=42 frei)
	for _, tz in { -10, 10 } do
		part("Lesetisch", 36.8, OG + 1.4, tz, 2.8, 2.8, 5.2, S.HOLZ_DUNKEL, "Wood")
		-- Grüne Tischlampe (reines Zierteil mit leichtem Messingfuß)
		pipe(36.8, OG + 3.25, tz, 0.9, 0.2, "y", S.MESSING)
		part("Lampenschirm", 36.8, OG + 3.85, tz, 1.1, 0.45, 0.8, rgb(32, 92, 54), "Glass", true)
		S.stuhl(36.8, OG, tz + (tz < 0 and -3.6 or 3.6), tz < 0 and pi or 0)
	end
	S.stuhl(59.6, OG, 0, pi / 2)
	S.stuhl(48.0, OG, 26, 0)
	-- Heruntergefallene offene Bücher
	for i, v in { { 51.5, -18 }, { 42.5, 2 }, { 52.0, 19 } } do
		local bu = part("Buch", v[1], OG + 0.08, v[2], 1.1, 0.14, 1.5, BUCH_FARBEN[i], "Fabric", true)
		bu.CFrame *= C.Angles(0, i * 1.2, 0)
	end

	local schild = part("Schild", 34.62, OG + 9.2, 0, 0.08, 1.5, 6.2, S.HOLZ_DUNKEL, "Wood", true)
	b.sign(schild, "LESESAAL\nFLÜSTERN!", "Right", false)
	S.versteck(59.4, OG, 31.8, 0, S.HOLZ_DUNKEL, "Bibliotheksschrank")
	S.lautsprecher(34.85, OG + 10.8, 0, "W")
	S.leuchte(48, OG + 11.8, -18, DECK, true, false, rgb(228, 200, 152), 0)
	S.leuchte(48, OG + 11.8, 18, DECK, true, false, rgb(228, 200, 152), 0)
	S.maltuer(48.0, OG, -33.35, "N")

	S.marke("Heftplatz", 36.8, OG + 3.0, -10)
	S.marke("Heftplatz", 59.6, OG + 2.0, 0)
	S.marke("Zettelplatz", 36.8, OG + 3.0, 10)
end

------------------------------------------------------------------ Direktorat (oben, X -20..20, Z 34..62)
function M.direktorat(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton = b.part, b.pipe, w.schmutz, w.ton
	local OG, DECK = 18, 31

	-- Edler Holzboden + großer Perserteppich
	for i = 0, 7 do
		part("Parkett", -17.5 + i * 5, OG + 0.02, 48, 4.88, 0.04, 27, ton(rgb(72, 48, 32), 0.12), "WoodPlanks", true)
	end
	part("Teppich", 0, OG + 0.05, 49, 22, 0.05, 16, rgb(74, 24, 24), "Fabric", true)
	part("Teppichrand", 0, OG + 0.04, 49, 23, 0.04, 17, rgb(138, 106, 52), "Fabric", true)
	for _, z in { 42, 54 } do
		part("Deckenbalken", 0, DECK - 0.35, z, 39, 0.7, 0.9, S.HOLZ_DUNKEL, "Wood", true)
	end

	-- HINGUCKER: Verglaster Sprecherraum / Durchsagepult mit 3D-Schulmikrofon — davor sitzt niemand!
	part("Sprecherpult", 0, OG + 1.6, 51, 9.6, 3.2, 4.2, S.HOLZ_DUNKEL, "Wood")
	part("Pultplatte", 0, OG + 3.3, 51, 10.2, 0.22, 4.6, rgb(44, 26, 16), "Wood")
	-- Altes Durchsage-Mischpult mit rot leuchtender „ON AIR“-Anzeige und Kippschaltern
	part("Mischpult", -2.6, OG + 3.7, 50.6, 3.4, 0.72, 1.8, rgb(44, 48, 46), "Metal", true)
	part("Sendelampe", -3.6, OG + 4.12, 49.9, 0.45, 0.22, 0.22, S.ROT_LED, "Neon", true)
	for k = 0, 4 do
		part("Regler", -3.4 + k * 0.52, OG + 4.1, 50.7, 0.14, 0.22, 0.42, S.MESSING, "Metal", true)
	end
	-- Das 3D-Durchsagemikrofon mittig auf dem Pult!
	S.setze("Schulmikrofon", C.new(0.4, OG + 3.42, 50.6) * C.Angles(0, pi, 0), 1.05, function(an)
		an(pipe(0, 0.8, 0, 1.5, 0.45, "y", S.STAHL))
	end)
	-- Glas-Trennwand rechts und links am Sprecherbereich + Schild „SPRECHERRAUM / MIKROFON EIN“
	for _, s in { -1, 1 } do
		local g = part("Sprecherglas", s * 7.8, OG + 5.8, 51, 0.14, 6.4, 7.6, S.GLAS, "Glass", true)
		g.Transparency = 0.72
		part("Glasrahmen", s * 7.8, OG + 9.0, 51, 0.3, 0.3, 7.8, S.HOLZ_DUNKEL, "Wood", true)
	end
	local onAir = part("Schild", 0, OG + 9.6, 51, 6.4, 1.35, 0.2, rgb(76, 20, 18), "Metal", true)
	b.sign(onAir, "SPRECHERRAUM\nMIKROFON EIN", "Front", true).TextColor3 = rgb(246, 176, 152)

	-- Aktenschränke an den Seiten + altes Tonbandgerät
	for _, sx in { -17.8, 17.8 } do
		part("Aktenschrank", sx, OG + 4.4, 52, 2.4, 8.8, 7.6, S.HOLZ_DUNKEL, "Wood")
	end
	-- Leerer Chefsessel hinter dem Mikrofon + 3 Besucherstühle (4 Sitz)
	S.stuhl(0.4, OG, 55.0, 0, S.HOLZ_DUNKEL)
	S.stuhl(-12, OG, 56, pi / 4)
	S.stuhl(12, OG, 56, -pi / 4)
	S.stuhl(0, OG, 46.2, pi)

	S.tafel(0, OG + 6.0, 34.76, 10.5, 4.4, "N", "DURCHSAGE\nBEREIT")
	local schulSchild = part("Schild", 0, OG + 10.2, 34.72, 6.8, 1.1, 0.14, S.MESSING, "Metal", true)
	b.sign(schulSchild, "SCHULLEITUNG", "Back", false).TextColor3 = rgb(28, 20, 14)

	S.lautsprecher(0, OG + 10.8, 34.9, "N")
	S.leuchte(0, OG + 11.4, 51, DECK, true, true, rgb(238, 204, 154), 0)
	S.leuchte(0, OG + 11.8, 41, DECK, true, false, rgb(212, 202, 182), 0)
	schmutz(0, OG + 0.08, 48, 8, 8, "Top", rgb(30, 24, 20), 0.65)

	S.marke("MonsterStart", 0, OG + 3, 42)
	S.marke("Heftplatz", 2.8, OG + 3.55, 51)
	S.marke("Heftplatz", -12, OG + 2.0, 56)
	S.marke("Zettelplatz", 12, OG + 2.0, 56)
end

return M
