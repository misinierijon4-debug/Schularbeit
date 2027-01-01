-- Musterraum: Klassenzimmer 1a (Startraum, X -62..-34, Z 0..34, Y 0..14).
-- Hingucker: Große Flügeltafel voller hundertfach wiederholter Strafsätze,
-- Schultische mit Taschenlampen im Fach, Kreidestaub, umgekippter Stuhl, alte Heizkörper.
local r = require("@lune/roblox")
local C, E = r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

return function(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, strecke, zufall, ton = b.part, b.pipe, w.schmutz, w.strecke, w.zufall, w.ton
	local EG, DECK = 0, 14

	local HOLZ_D = S.HOLZ_DUNKEL
	local HOLZ_H = S.HOLZ_HELL
	local HOLZ_T = rgb(98, 72, 46)
	local METALL_G = rgb(52, 58, 56)
	local KREIDE = S.KREIDE

	-- 1. Abgenutzter Holzdielenboden mit Fugen, Kreidestaub und Schmutzspuren
	for i = 0, 6 do
		local x = -60 + i * 4
		part("Dielenstreifen", x, 0.02, 17, 3.88, 0.04, 33, ton(rgb(88, 62, 40), 0.14), "WoodPlanks", true)
	end
	for i = 1, 9 do
		local x, z = zufall(-59, -37), zufall(4, 31)
		schmutz(x, 0.06 + i * 0.001, z, zufall(6, 11), zufall(6, 11), "Top", rgb(34, 28, 22), 0.65)
	end
	-- Kreidestaub direkt unter der Tafel
	for _, x in { -53, -48, -43 } do
		schmutz(x, 0.075, 2.3, 6.5, 3.2, "Top", rgb(196, 194, 184), 0.62)
	end

	-- 2. Decke: Querträger, Kabelrohr, 2 Leuchten (eine brennt schwach, eine hängt schief und kaputt)
	for _, z in { 7, 17, 27 } do
		part("Deckenbalken", -48, DECK - 0.35, z, 27.2, 0.7, 0.85, rgb(92, 90, 82), "Concrete", true)
	end
	pipe(-36.2, DECK - 0.9, 17, 32.5, 0.24, "z", METALL_G)
	pipe(-60.2, DECK - 0.9, 17, 32.5, 0.24, "z", METALL_G)
	-- Zwei Lichter (1 Schattenlicht vorne über Tafel/Tischen, 1 weiches Licht hinten)
	S.leuchte(-48, 12.6, 10.5, DECK, true, true, rgb(206, 224, 196), 0)
	S.leuchte(-48, 12.5, 24.0, DECK, true, false, rgb(196, 212, 188), 0.03)
	-- Kaputte, schief hängende dritte Leuchte (ohne PointLight, reine Atmosphäre)
	S.leuchte(-55, 11.4, 17.5, DECK, false, false, nil, -0.28)
	-- Wandleiste oben rundherum
	for _, z in { 0.62, 33.38 } do
		part("Deckenleiste", -48, DECK - 0.22, z, 27.2, 0.36, 0.22, HOLZ_D, "Wood", true)
	end
	for _, x in { -61.38, -34.62 } do
		part("Deckenleiste", x, DECK - 0.22, 17, 0.22, 0.36, 33.2, HOLZ_D, "Wood", true)
	end

	-- 3. HINGUCKER: Lehrerpodest & große dreiteilige Flügeltafel an der Nordwand (Z = 0)
	part("Podest", -48, 0.16, 2.9, 20.5, 0.32, 4.4, rgb(70, 48, 32), "WoodPlanks", true)
	part("Podestkante", -48, 0.16, 5.15, 20.7, 0.34, 0.18, HOLZ_D, "Wood", true)
	-- Haupttafel (Tag = Tafel, Attribut Raum = Klassenzimmer 1a) voller Strafsätze
	local strafsatz = "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen.\n"
		.. "Ich darf im Flur nicht rennen."
	S.tafel(-48, 6.2, 0.8, 11.4, 5.0, "N", strafsatz)
	-- Überschrift über der Tafel: „Nachsitzen bis 6 Uhr.“
	local kopf = part("Tafelkopf", -48, 9.65, 0.72, 11.8, 1.15, 0.14, rgb(24, 40, 32), "Slate", true)
	local kLbl = b.sign(kopf, "Nachsitzen bis 6 Uhr.", "Back", false)
	kLbl.TextColor3 = KREIDE
	part("TafelkopfRahmen", -48, 9.65, 0.68, 12.2, 1.4, 0.1, HOLZ_D, "Wood", true)
	-- Linker und rechter Tafelflügel (leicht eingewinkelt)
	for _, s in { -1, 1 } do
		local lageF = C.new(-48 + s * 5.95, 6.2, 0.85) * C.Angles(0, -s * 0.18, 0) * C.new(s * 1.85, 0, 0)
		local fl = part("Tafelflügel", 0, 0, 0, 3.6, 4.9, 0.16, rgb(26, 45, 36), "Slate", true)
		fl.CFrame = lageF
		local fr = part("Flügelrahmen", 0, 0, 0, 3.85, 5.15, 0.12, HOLZ_D, "Wood", true)
		fr.CFrame = lageF * C.new(0, 0, -0.05)
		local flLbl = b.sign(
			fl,
			s == -1 and "A  B  C  D\nE  F  G  H\nI  J  K  L  M" or "N  O  P  Q\nR  S  T  U\nV  W  X  Y  Z",
			"Back",
			false
		)
		flLbl.TextColor3 = rgb(196, 194, 180)
		-- Scharniere
		for _, hy in { 4.3, 8.1 } do
			part("Scharnier", -48 + s * 5.9, hy, 0.9, 0.24, 0.55, 0.22, METALL_G, "Metal", true)
		end
	end
	-- Großes hölzernes Tafellineal und Zeigestock neben der Tafel
	local lineal = part("Tafellineal", -37.2, 6.1, 0.72, 0.35, 3.8, 0.08, rgb(146, 114, 56), "Wood", true)
	lineal.CFrame *= C.Angles(0, 0, 0.08)
	strecke("Zeigestock", -36.5, 3.6, 0.9, -35.8, 7.2, 0.75, 0.09, HOLZ_H, "Wood", true)
	schmutz(-48, 5.2, 0.95, 13, 4.8, "Back", rgb(210, 208, 198), 0.72)

	-- 4. Lehrerpult mit Schubladen, Heftstapel, Kaffeetasse, Schulglocke und Heftplatz
	local LX, LZ = -48.0, 6.4
	part("Lehrerpult", LX, 1.55, LZ, 6.0, 3.1, 3.0, HOLZ_D, "Wood")
	part("Pultplatte", LX, 3.18, LZ, 6.5, 0.2, 3.4, HOLZ_T, "Wood")
	-- Kassette und Schubladenfront
	part("Pultblende", LX - 0.8, 1.6, LZ + 1.52, 3.6, 2.3, 0.1, rgb(48, 32, 20), "Wood", true)
	for j = 0, 2 do
		part("Schublade", LX + 1.9, 0.75 + j * 0.88, LZ + 1.52, 1.7, 0.74, 0.12, rgb(54, 36, 24), "Wood", true)
		part("Griff", LX + 1.9, 0.75 + j * 0.88, LZ + 1.62, 0.55, 0.1, 0.12, S.MESSING, "Metal", true)
	end
	-- Schreibunterlage, Heftstapel, umgefallene Tasse, Glocke
	part("Unterlage", LX - 0.4, 3.3, LZ, 2.8, 0.04, 1.8, rgb(38, 48, 42), "Fabric", true)
	for k = 0, 3 do
		local h = part(
			"Heft",
			LX + 1.9,
			3.34 + k * 0.11,
			LZ - 0.4,
			1.25,
			0.09,
			1.65,
			ton(rgb(148, 126, 98), 0.2),
			"Fabric",
			true
		)
		h.CFrame *= C.Angles(0, (k - 1.5) * 0.14, 0)
	end
	local tasse = pipe(LX - 2.1, 3.46, LZ + 0.6, 0.52, 0.4, "x", rgb(172, 168, 156))
	tasse.Material = E.Material.SmoothPlastic
	w.ei("Kaffeefleck", LX - 1.6, 3.3, LZ + 0.7, 0.9, 0.02, 0.7, rgb(48, 28, 16), "SmoothPlastic")
	-- Klassische Lehrerglocke mit Rand und Holzgriff
	pipe(LX + 2.3, 3.38, LZ + 0.9, 0.28, 0.44, "y", S.MESSING)
	pipe(LX + 2.3, 3.66, LZ + 0.9, 0.34, 0.12, "y", HOLZ_D).Material = E.Material.Wood
	-- Lehrerstuhl hinter dem Pult (leicht weggedreht)
	S.stuhl(LX - 0.4, EG, LZ - 2.6, pi + 0.22, HOLZ_D)
	S.marke("Heftplatz", LX + 1.9, 3.9, LZ - 0.4)

	-- 5. Vier Doppelschultische (2 Spalten × 2 Reihen) mit 8 Sitzplätzen und 4 Lampenplätzen im Fach
	-- Breite Wege: Ostgang X -43..-34.5 (8.5 breit für Roan!), Mittelgang 3.6 breit, Nord/Süd breit
	local function doppeltisch(tx, tz, mitLampeLinks, mitLampeRechts, stuhlKippt)
		-- Tischplatte und stabiles Kollisionsvolumen (CanCollide=true)
		part("Tischplatte", tx, 2.75, tz, 5.2, 0.18, 2.3, ton(HOLZ_T, 0.1), "Wood")
		-- Offenes Metallfach unter der Platte (hier liegen die Taschenlampen!)
		part("Tischfach", tx, 2.18, tz, 4.7, 0.08, 1.95, METALL_G, "Metal", true)
		part("Tischwand", tx, 2.46, tz - 0.96, 4.7, 0.54, 0.08, METALL_G, "Metal", true)
		-- Vier Stahlbeine + Querstrebe
		for _, sx in { -2.35, 2.35 } do
			for _, sz in { -0.95, 0.95 } do
				part("Tischbein", tx + sx, 1.36, tz + sz, 0.16, 2.72, 0.16, METALL_G, "Metal", false)
			end
			part("Kufe", tx + sx, 0.1, tz, 0.18, 0.16, 2.1, METALL_G, "Metal", true)
		end
		-- Aufgeschlagene Hefte & Stifte oben drauf
		local blatt = part("Aufgabe", tx - 1.1, 2.86, tz + 0.1, 1.4, 0.03, 1.0, S.PAPIER, "Fabric", true)
		blatt.CFrame *= C.Angles(0, zufall(-0.18, 0.18), 0)
		local stift = pipe(tx - 0.2, 2.87, tz + 0.2, 0.65, 0.06, "z", rgb(172, 134, 42))
		stift.CFrame *= C.Angles(0, 0.4, 0)
		local heft = part("Heft", tx + 1.2, 2.87, tz - 0.1, 1.1, 0.08, 1.45, rgb(66, 86, 112), "Fabric", true)
		heft.CFrame *= C.Angles(0, zufall(-0.2, 0.2), 0)
		-- Taschenlampen-Attrappen & Lampenplatz-Marken im Fach
		if mitLampeLinks then
			local l1 = pipe(tx - 1.2, 2.36, tz + 0.2, 1.1, 0.28, "z", S.DUNKEL)
			l1.Material = E.Material.Metal
			pipe(tx - 1.2, 2.36, tz - 0.35, 0.22, 0.36, "z", S.STAHL)
			S.marke("Lampenplatz", tx - 1.2, 2.5, tz + 0.2)
		end
		if mitLampeRechts then
			local l2 = pipe(tx + 1.2, 2.36, tz + 0.2, 1.1, 0.28, "z", S.DUNKEL)
			l2.Material = E.Material.Metal
			pipe(tx + 1.2, 2.36, tz - 0.35, 0.22, 0.36, "z", S.STAHL)
			S.marke("Lampenplatz", tx + 1.2, 2.5, tz + 0.2)
		end
		-- Zwei Stühle je Tisch (als Sitz getaggt)
		S.stuhl(tx - 1.3, EG, tz + 1.85, zufall(-0.15, 0.15), HOLZ_H)
		if stuhlKippt then
			S.stuhl(tx + 1.3, EG, tz + 1.95, 0.42, HOLZ_H)
			-- Vollständig umgekippter Stuhl neben dem Tisch (feste Sitzfläche, niemand läuft hindurch)
			local kl = C.new(tx + 3.4, 0.95, tz + 0.8) * C.Angles(0, 0.65, pi / 2)
			part("StuhlSitz", 0, 0, 0, 1.9, 0.16, 1.8, HOLZ_H, "Wood", false).CFrame = kl
			part("StuhlLehne", 0, 0, 0, 1.85, 1.4, 0.15, HOLZ_H, "Wood", true).CFrame = kl * C.new(0, 1.05, 0.85)
			for _, bx in { -0.8, 0.8 } do
				part("Bein", 0, 0, 0, 0.13, 1.75, 0.13, METALL_G, "Metal", true).CFrame = kl * C.new(bx, -0.88, -0.78)
				part("Bein", 0, 0, 0, 0.13, 3.4, 0.13, METALL_G, "Metal", true).CFrame = kl * C.new(bx, 0, 0.78)
			end
		else
			S.stuhl(tx + 1.3, EG, tz + 1.85, zufall(-0.18, 0.18), HOLZ_H)
		end
	end
	doppeltisch(-55.2, 12.2, true, false, false)
	doppeltisch(-46.4, 12.2, false, true, false)
	doppeltisch(-55.2, 21.6, true, false, false)
	doppeltisch(-46.4, 21.6, false, true, true)

	-- Vergessene alte Leder-Schulranzen neben den Tischen und zerstreute Blätter am Boden
	for i, v in { { -58.3, 12.4, rgb(86, 44, 28) }, { -58.2, 21.8, rgb(56, 42, 32) } } do
		local rl = C.new(v[1], 0.75, v[2]) * C.Angles(0.18, i * 0.85, 0.14)
		part("Schulranzen", 0, 0, 0, 1.35, 1.4, 0.65, v[3], "Leather", true).CFrame = rl
		part("Ranzenklappe", 0, 0, 0, 1.4, 0.68, 0.16, ton(v[3], 0.18), "Leather", true).CFrame = rl
			* C.new(0, 0.34, 0.34)
		for _, sx in { -0.4, 0.4 } do
			part("Riemen", 0, 0, 0, 0.16, 1.15, 0.08, HOLZ_D, "Leather", true).CFrame = rl * C.new(sx, 0.05, 0.42)
			part("Schnalle", 0, 0, 0, 0.18, 0.18, 0.1, S.MESSING, "Metal", true).CFrame = rl * C.new(sx, -0.22, 0.44)
		end
	end
	for i = 1, 7 do
		local bl =
			part("Blatt", zufall(-58, -38), 0.055, zufall(9, 28), 0.85, 0.02, 1.15, ton(S.PAPIER, 0.15), "Fabric", true)
		bl.CFrame *= C.Angles(0, i * 1.1, 0)
	end

	-- 6. Westwand (X = -62): Alte gusseiserne Heizkörper, Heizungsrohre, Jalousien, tote Topfpflanze
	for _, mz in { 8, 18, 28 } do
		-- Gusseiserner Rippenheizkörper unter jedem Fenster
		part("HeizungKern", -61.0, 1.55, mz, 0.7, 2.3, 6.2, rgb(134, 132, 122), "Metal", true)
		for k = -4, 4 do
			part("Heizrippe", -60.95, 1.55, mz + k * 0.68, 0.82, 2.45, 0.22, rgb(124, 122, 112), "CorrodedMetal", true)
		end
		-- Hochgerollte, leicht schiefe Jalousie oben am Fenster
		local jal = part("Jalousie", -61.2, 10.65, mz, 0.3, 0.65, 8.1, rgb(144, 138, 122), "Wood", true)
		if mz == 18 then
			jal.CFrame *= C.Angles(0.08, 0, 0)
		end
		schmutz(-61.3, 2.6, mz, 7.5, 4.2, "Right", rgb(28, 24, 20), 0.55)
	end
	-- Steigrohre der Heizung in den Ecken
	pipe(-60.8, 7, 2.4, 14, 0.26, "y", rgb(118, 114, 104))
	pipe(-60.8, 7, 32.0, 14, 0.26, "y", rgb(118, 114, 104))
	-- Vertrocknete Topfpflanze auf der mittleren Fensterbank + Zettelplatz
	pipe(-61.0, 4.05, 18.8, 0.75, 0.72, "y", rgb(128, 66, 42)).Material = E.Material.Brick
	for k = 0, 3 do
		strecke(
			"Stängel",
			-61.0,
			4.4,
			18.8,
			-60.8 + k * 0.08,
			5.4 - k * 0.15,
			18.3 + k * 0.35,
			0.06,
			rgb(76, 62, 40),
			"Wood",
			true
		)
	end
	S.marke("Zettelplatz", -60.7, 3.85, 17.0)

	-- 7. Südwand (Z = 34): Klassenschrank (Versteck), Garderobe, Pinnwand, Waschbecken
	S.versteck(-58.8, EG, 31.8, 0, HOLZ_D, "Klassenschrank1a")
	-- Kreidekisten und Globus auf dem Schrank
	part("Kiste", -59.5, 8.3, 31.8, 1.5, 1.0, 1.4, rgb(112, 86, 56), "Cardboard", true)
	pipe(-57.6, 8.15, 31.8, 0.7, 0.22, "y", S.MESSING)
	w.ei("Globus", -57.6, 9.0, 31.8, 1.25, 1.25, 1.25, rgb(66, 94, 88), "SmoothPlastic")

	-- Pinnwand mit Schulordnung und Stundenplan (alle Schlüssel in NachsitzenTexte.luau!)
	part("PinnwandRahmen", -49.5, 6.6, 33.36, 9.8, 4.6, 0.16, HOLZ_D, "Wood", true)
	part("Kork", -49.5, 6.6, 33.26, 9.3, 4.1, 0.1, rgb(124, 92, 60), "Fabric", true)
	local aushang1 = part("Plakat", -51.8, 6.7, 33.18, 3.6, 3.4, 0.04, S.PAPIER, "Fabric", true)
	aushang1.CFrame *= C.Angles(0, 0, 0.04)
	b.sign(
		aushang1,
		"SCHULORDNUNG\n\n1. Nicht rennen!\n2. Auf den Platz!\n3. Licht aus!\n4. Still bleiben!",
		"Front",
		false
	).TextColor3 =
		rgb(36, 26, 22)
	local aushang2 = part("Plakat", -47.2, 6.5, 33.18, 3.5, 3.2, 0.04, rgb(166, 162, 146), "Fabric", true)
	aushang2.CFrame *= C.Angles(0, 0, -0.05)
	b.sign(aushang2, "STUNDENPLAN 1a\nMo: Ruhe\nDi: Ruhe\nMi: Ruhe\nDo: Ruhe\nFr: Nachsitzen", "Front", false).TextColor3 =
		rgb(34, 34, 38)

	-- Garderobenleiste unter der Pinnwand mit vergessenen Jacken
	part("Garderobenleiste", -49.5, 3.6, 33.3, 10.5, 0.45, 0.18, HOLZ_D, "Wood", true)
	for i = 0, 4 do
		local gx = -53.5 + i * 2.0
		part("Haken", gx, 3.45, 33.12, 0.1, 0.3, 0.25, S.MESSING, "Metal", true)
		if i == 1 or i == 3 then
			local jFarbe = i == 1 and rgb(58, 72, 60) or rgb(84, 42, 36)
			local jacke = part("Jacke", gx, 2.0, 32.95, 1.35, 2.5, 0.38, jFarbe, "Fabric", true)
			jacke.CFrame *= C.Angles(0.06, 0, (i == 1 and 0.08 or -0.06))
		end
	end

	-- Waschbecken in der Südost-Ecke (X = -38.5, Z = 32.6)
	part("Becken", -38.5, 2.85, 32.65, 2.4, 0.85, 1.5, rgb(168, 168, 160), "Concrete", false)
	part("BeckenMulde", -38.5, 3.22, 32.65, 1.9, 0.16, 1.1, rgb(104, 108, 104), "Concrete", true)
	pipe(-38.5, 1.4, 32.9, 2.4, 0.28, "y", METALL_G)
	pipe(-38.5, 3.65, 33.2, 0.6, 0.12, "y", rgb(138, 140, 138))
	pipe(-38.5, 3.9, 32.95, 0.55, 0.1, "z", rgb(138, 140, 138))
	part("Spiegel", -38.5, 5.6, 33.35, 2.2, 2.8, 0.08, rgb(86, 96, 94), "Glass", true).Reflectance = 0.25
	part("Spender", -40.7, 5.0, 33.18, 1.1, 1.5, 0.45, rgb(124, 122, 114), "Concrete", true)
	schmutz(-38.5, 2.2, 33.32, 3.6, 4.2, "Front", rgb(34, 30, 24), 0.55)

	-- 8. Ostwand (X = -34): Lautsprecher, Hinweisplakat und stehengebliebene Uhr (3:00 Uhr!)
	S.lautsprecher(-34.85, 11.8, 17, "O")
	local hinweis = part("Plakat", -34.62, 6.4, 17, 0.06, 2.2, 4.2, S.PAPIER, "Fabric", true)
	b.sign(hinweis, "HEFTABGABE\nIM LEHRERZIMMER", "Left", false).TextColor3 = rgb(94, 24, 20)
	-- Klassenuhr über der vorderen Tür auf 3:00 Uhr stehen geblieben
	pipe(-34.72, 11.9, 7, 0.24, 2.1, "x", HOLZ_D)
	pipe(-34.84, 11.9, 7, 0.06, 1.85, "x", rgb(188, 182, 164)).Material = E.Material.SmoothPlastic
	part("Zeiger", -34.9, 12.25, 7, 0.04, 0.72, 0.08, S.DUNKEL, "Metal", true) -- 12 Uhr (Minute)
	part("Zeiger", -34.9, 11.9, 7.26, 0.04, 0.09, 0.52, S.DUNKEL, "Metal", true) -- 3 Uhr (Stunde)

	-- Wandflecken für realistischen Verfall
	schmutz(-34.65, 3.8, 14, 6, 5.5, "Left", rgb(20, 18, 14), 0.35)
	schmutz(-49.5, 4.2, 33.32, 9, 5.5, "Front", rgb(20, 18, 14), 0.35)
end
