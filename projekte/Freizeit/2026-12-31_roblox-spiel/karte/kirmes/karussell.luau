-- Karussell (X -16..16, Z -16..16, Höhe 18) – fertig gestalteter Musterbereich.
-- Hingucker: 8 alte Holzpferde mit geschnitzten Holzmasken, die alle nach außen schauen.
-- Die drehbare Plattform mit Pferden, Achse und Dach steckt im Model KarussellScheibe (Dreht = true).
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

return function(k)
	local part, pipe, wedge, w, F = k.part, k.pipe, k.wedge, k.w, k.FARBE
	local raum = k.neuesModell("Karussell")

	local PFERD_FARBEN = {
		rgb(154, 140, 118), -- verblasstes Elfenbein
		rgb(68, 82, 92), -- staubiges Schieferblau
		rgb(126, 94, 54), -- angelaufenes Ocker
		rgb(86, 30, 28), -- altes Bordeaux
	}
	local HAAR_FARBE = rgb(26, 18, 15)
	local LEDER_FARBE = rgb(52, 20, 16)
	local DACH_ROT = rgb(88, 22, 20)
	local DACH_CREME = rgb(138, 124, 98)
	local GOLD_ALT = rgb(150, 116, 56)
	local HOLZ_DUNKEL = rgb(44, 29, 20)
	local HOLZ_DECK = rgb(66, 44, 30)

	-- ----------------------------------------------------------------
	-- Stationärer Unterbau (dunkles Holzpodest Y = 0..0.44, Messingrand nur an der Kante!)
	-- ----------------------------------------------------------------
	local basis = pipe(0, 0.22, 0, 0.44, 31.2, "y", HOLZ_DUNKEL, "WoodPlanks", false)
	basis.Name = "Podest"
	-- Schmaler Messingring sitzt tiefer (Oberkante 0.38 < 0.44), damit oben das Holz sichtbar bleibt
	local randRing = pipe(0, 0.24, 0, 0.28, 31.46, "y", GOLD_ALT, "CorrodedMetal", true)
	randRing.Name = "Podestrand"
	randRing.CastShadow = false

	-- 16 alte Messingbeschläge rund um die vertikale Stufenkante
	for i = 0, 15 do
		local a = i * (2 * pi / 16)
		local bx, bz = sin(a) * 15.72, cos(a) * 15.72
		local beschlag = part("Beschlag", bx, 0.22, bz, 0.65, 0.26, 0.14, F.messing, "CorrodedMetal", true)
		beschlag.CFrame = C.lookAt(V(bx, 0.22, bz), V(bx * 2, 0.22, bz * 2))
		beschlag.CastShadow = false
	end

	-- 4 Maskenplätze auf dem stationären Außenrand (Radius 14.2, nach außen gerichtet)
	for i, wkl in { pi * 0.25, pi * 0.75, pi * 1.25, pi * 1.75 } do
		local mx, mz = sin(wkl) * 14.2, cos(wkl) * 14.2
		local m = k.mark("Maskenplatz", mx, mz, 3.0, { Nr = i })
		m.CFrame = C.lookAt(V(mx, 3.0, mz), V(mx * 2, 3.0, mz * 2))
		local platte = pipe(mx, 0.46, mz, 0.04, 2.3, "y", GOLD_ALT, "CorrodedMetal", true)
		platte.Name = "Maskenring"
		platte.CastShadow = false
		local innen = pipe(mx, 0.475, mz, 0.03, 1.8, "y", HOLZ_DUNKEL, "Wood", true)
		innen.Name = "Maskenplatte"
		innen.CastShadow = false
	end

	-- Erzähl-Details auf dem Podest: heruntergefallene Holzmaske & alte Eintrittskarten im Süden
	k.holzmaske(C.new(-3.2, 0.6, 14.55) * C.Angles(-pi / 2 + 0.14, 0.4, 0.25), 0.74, 0.16, raum)
	for i, tpos in { { 2.4, 14.4, 0.4 }, { 3.1, 14.9, -0.8 }, { -1.2, 14.8, 1.1 }, { 4.2, 13.9, 0.2 } } do
		local ticket =
			part("Eintrittskarte", tpos[1], 0.46, tpos[2], 0.55, 0.02, 0.28, w.ton(F.elfenbein, 0.2), "Fabric", true)
		ticket.CFrame *= C.Angles(0, tpos[3] + i * 0.1, 0)
		ticket.CastShadow = false
	end
	for i = 0, 4 do
		local a = i * 1.25 + 0.3
		w.schmutz(sin(a) * 14.1, 0.46, cos(a) * 14.1, 3.6, 3.2, "Top", rgb(14, 10, 9), 0.22)
	end

	-- ----------------------------------------------------------------
	-- Drehbare Karussell-Scheibe (Attribut Dreht = true, Achse Y)
	-- ----------------------------------------------------------------
	local scheibe, alt = k.drehmodell("KarussellScheibe", 0, 0.66, 0, "y", raum)

	-- Holzboden (Y = 0.44..0.88, Stufe 0.44 hoch)
	local deck = pipe(0, 0.66, 0, 0.44, 25.8, "y", HOLZ_DECK, "WoodPlanks", false)
	deck.Name = "Drehboden"
	local deckRand = pipe(0, 0.7, 0, 0.28, 26.0, "y", GOLD_ALT, "CorrodedMetal", true)
	deckRand.Name = "Drehbodenrand"
	deckRand.CastShadow = false
	local innenRing = pipe(0, 0.89, 0, 0.03, 19.6, "y", rgb(54, 22, 20), "Fabric", true)
	innenRing.Name = "Läuferring"
	innenRing.CastShadow = false
	local mitteRing = pipe(0, 0.905, 0, 0.035, 8.6, "y", GOLD_ALT, "CorrodedMetal", true)
	mitteRing.Name = "Mittelring"
	mitteRing.CastShadow = false

	-- 8 radiale Bretterfugen auf dem Deck
	for i = 0, 7 do
		local a = i * (2 * pi / 8)
		local fug = part("Deckleiste", sin(a) * 8.1, 0.895, cos(a) * 8.1, 0.22, 0.03, 9.6, HOLZ_DUNKEL, "Wood", true)
		fug.CFrame = C.lookAt(V(sin(a) * 8.1, 0.895, cos(a) * 8.1), V(sin(a) * 14, 0.895, cos(a) * 14))
		fug.CastShadow = false
	end

	-- ----------------------------------------------------------------
	-- Verzierte Mittelachse mit dunklen Spiegeln & Maskenreliefs
	-- ----------------------------------------------------------------
	local kern = pipe(0, 6.4, 0, 11.2, 6.4, "y", HOLZ_DUNKEL, "Wood", false)
	kern.Name = "Mittelachse"
	local sockel = pipe(0, 1.35, 0, 1.0, 7.1, "y", DACH_ROT, "Wood", false)
	sockel.Name = "Achsensockel"
	pipe(0, 1.88, 0, 0.16, 7.35, "y", GOLD_ALT, "CorrodedMetal", true).Name = "Sockelleiste"
	pipe(0, 4.55, 0, 0.2, 6.9, "y", GOLD_ALT, "CorrodedMetal", true).Name = "Gurtgesims"
	pipe(0, 9.85, 0, 0.24, 7.1, "y", GOLD_ALT, "CorrodedMetal", true).Name = "Obergesims"
	pipe(0, 11.2, 0, 1.7, 6.9, "y", DACH_ROT, "Wood", true).Name = "Fries"

	-- 8 Seiten: unten Samtfeld, Mitte dunkle Glasscheibe (kein echter Spiegel!), oben Maske
	for i = 0, 7 do
		local a = i * (2 * pi / 8)
		local rWand = 3.22
		local basisCF = C.new(sin(a) * rWand, 0, cos(a) * rWand) * C.Angles(0, a, 0)

		-- Vertikale Messing-Pilaster an den Ecken
		local pA = a + pi / 8
		local pil =
			part("Pilaster", sin(pA) * 3.3, 6.4, cos(pA) * 3.3, 0.24, 10.6, 0.24, GOLD_ALT, "CorrodedMetal", true)
		pil.CFrame = C.new(sin(pA) * 3.3, 6.4, cos(pA) * 3.3) * C.Angles(0, pA, 0)

		-- Unteres Füllungsfeld
		local unten = part("Kassette", 0, 0, 0, 1.9, 2.2, 0.14, DACH_ROT, "Fabric", true)
		unten.CFrame = basisCF * C.new(0, 3.2, 0.08)

		-- Dunkle Glasscheibe im Goldrahmen (wirkt wie ein blindes Spiegelglas)
		local rahmen = part("Spiegelrahmen", 0, 0, 0, 2.1, 4.9, 0.18, GOLD_ALT, "CorrodedMetal", true)
		rahmen.CFrame = basisCF * C.new(0, 7.15, 0.08)
		local glas = part("Dunkelspiegel", 0, 0, 0, 1.76, 4.5, 0.22, F.spiegel, "Glass", true)
		glas.CFrame = basisCF * C.new(0, 7.15, 0.09)
		glas.Reflectance = 0.38
		glas.Transparency = 0.1

		-- Geschnitztes Maskenrelief im oberen Fries
		k.holzmaske(basisCF * C.new(0, 11.15, 0.32), 0.56, (i % 2 == 0 and 0.08 or -0.08), scheibe)
	end

	-- ----------------------------------------------------------------
	-- 8 schlank geschnitzte Holzpferde mit Holzmasken (ALLE schauen nach außen!)
	-- ----------------------------------------------------------------
	local function pferdMitMaske(idx)
		local a = idx * (2 * pi / 8)
		local radius = 9.75
		local px, pz = sin(a) * radius, cos(a) * radius
		-- Stange ist dünn & fest (CanCollide = true), Pferd selbst als Skulptur (Zier)
		local stange = pipe(px, 6.5, pz, 11.4, 0.28, "y", F.messing, "Metal", false)
		stange.Name = "Pferdestange_" .. (idx + 1)
		local fuss = pipe(px, 0.94, pz, 0.16, 0.85, "y", GOLD_ALT, "CorrodedMetal", true)
		fuss.Name = "Stangenfuss"

		-- Abwechselnde Wellenhöhe (eingefrorene Bewegung)
		local hoehe = idx % 2 == 0 and 3.5 or 4.5
		local neig = idx % 2 == 0 and 0.06 or -0.05
		-- Vorderseite (+Z) zeigt radial NACH AUSSEN!
		local pferdCF = C.new(px, hoehe, pz) * C.Angles(0, a, 0) * C.Angles(neig, 0, 0)
		local farbe = PFERD_FARBEN[(idx % #PFERD_FARBEN) + 1]

		local gruppe = k.neuesModell("Pferd_" .. (idx + 1), scheibe)
		local function teil(name, x, y, z, sx, sy, sz, c, mat, rx, ry, rz, rund)
			local p
			if rund then
				p = w.ei(name, 0, 0, 0, sx, sy, sz, c or farbe, mat or "SmoothPlastic")
			else
				p = part(name, 0, 0, 0, sx, sy, sz, c or farbe, mat or "Wood", true)
			end
			p.CFrame = pferdCF * C.new(x, y, z) * C.Angles(rx or 0, ry or 0, rz or 0)
			p.Parent = gruppe
			return p
		end

		local function glied(name, x, y, z, lang, dick, c, mat, rx, ry, rz)
			local p = part(name, 0, 0, 0, lang, dick, dick, c or farbe, mat or "Wood", true)
			p.Shape = E.PartType.Cylinder
			p.CFrame = pferdCF * C.new(x, y, z) * C.Angles(rx or 0, ry or 0, rz or 0) * C.Angles(0, 0, pi / 2)
			p.Parent = gruppe
			return p
		end

		-- Schlanker, durchgehender Pferderumpf (glatt ineinander übergehend)
		teil("Bauch", 0, 0, -0.05, 1.24, 1.22, 3.25, farbe, "Wood", 0, 0, 0, true)
		teil("Brust", 0, 0.08, 1.15, 1.26, 1.32, 1.45, farbe, "Wood", 0, 0, 0, true)
		teil("Kruppe", 0, 0.1, -1.25, 1.22, 1.28, 1.35, farbe, "Wood", 0, 0, 0, true)

		-- Geschwungener runder Hals (Zylinder statt Kasten!)
		glied("Hals", 0, 1.05, 1.56, 2.05, 0.86, farbe, "Wood", -0.38, 0, 0)
		teil("Halsansatz", 0, 0.36, 1.3, 1.06, 1.18, 1.16, farbe, "Wood", 0, 0, 0, true)
		teil("Nacken", 0, 1.82, 1.9, 0.72, 0.86, 0.88, farbe, "Wood", -0.25, 0, 0, true)

		-- Zerschlissene dunkle Mähne entlang des Halsrückens
		local maehne = part("Maehne", 0, 0, 0, 0.18, 1.65, 0.42, HAAR_FARBE, "Fabric", true)
		maehne.CFrame = pferdCF * C.new(0, 1.24, 1.18) * C.Angles(-0.4, 0, 0)
		maehne.Parent = gruppe

		-- Geschmeidig geschnitzter Pferdekopf & schmale Schnauze (verschwindet sauber hinter der Maske)
		teil("Kopf", 0, 1.98, 2.26, 0.72, 0.84, 1.28, farbe, "Wood", 0.32, 0, 0, true)
		teil("Schnauze", 0, 1.72, 2.74, 0.46, 0.5, 0.88, farbe, "Wood", 0.36, 0, 0, true)
		for _, s in { -1, 1 } do
			teil("Ohr", s * 0.24, 2.48, 2.02, 0.16, 0.46, 0.24, farbe, "Wood", -0.18, 0, -s * 0.16, true)
		end

		-- Geschnitzte Holzmaske bündig VOR dem Gesicht (verdeckt Schnauze komplett, leicht schief!)
		local maskSchief = (idx % 3 - 1) * 0.13
		local maskCF = pferdCF * C.new(0, 1.86, 3.06) * C.Angles(0.32, 0, maskSchief)
		k.holzmaske(maskCF, 0.74, 0, gruppe)
		local riemen = part("Maskenriemen", 0, 0, 0, 0.8, 0.12, 1.05, LEDER_FARBE, "Fabric", true)
		riemen.CFrame = pferdCF * C.new(0, 1.96, 2.52) * C.Angles(0.3, 0, 0)
		riemen.Parent = gruppe

		-- 4 schlanke gedrechselte Galopp-Beine mit dunklen Hufen
		for _, s in { -1, 1 } do
			local fv = s < 0 and 0.52 or 0.78
			glied("Vorderbein", s * 0.4, -0.78, 1.28, 1.48, 0.3, farbe, "Wood", -fv, 0, 0)
			teil(
				"Vorderhuf",
				s * 0.4,
				-1.36,
				1.72 + (s < 0 and -0.08 or 0.14),
				0.28,
				0.24,
				0.34,
				HAAR_FARBE,
				"SmoothPlastic",
				-0.35,
				0,
				0,
				false
			)
			local hb = s < 0 and 0.5 or 0.76
			glied("Hinterbein", s * 0.4, -0.82, -1.38, 1.56, 0.32, farbe, "Wood", hb, 0, 0)
			teil(
				"Hinterhuf",
				s * 0.4,
				-1.46,
				-1.86 + (s < 0 and 0.08 or -0.14),
				0.28,
				0.24,
				0.34,
				HAAR_FARBE,
				"SmoothPlastic",
				0.35,
				0,
				0,
				false
			)
		end

		-- Sattel, Decke & Riemen
		teil("Satteldecke", 0, 0.56, -0.06, 1.44, 0.28, 1.58, DACH_ROT, "Fabric", 0, 0, 0, false)
		teil("Sattelborte", 0, 0.42, -0.06, 1.5, 0.1, 1.64, GOLD_ALT, "Metal", 0, 0, 0, false)
		teil("Sattel", 0, 0.74, -0.04, 1.06, 0.28, 0.98, LEDER_FARBE, "Fabric", 0, 0, 0, true)
		teil("Stangenring", 0, 0.94, 0.0, 0.48, 0.26, 0.48, GOLD_ALT, "Metal", 0, 0, 0, true)

		-- Schweif
		glied("Schweif", 0, -0.18, -2.02, 1.25, 0.3, HAAR_FARBE, "Fabric", 0.42, 0, 0)
		glied("Schweifspitze", 0, -0.84, -2.38, 0.88, 0.22, HAAR_FARBE, "Fabric", 0.2, 0, 0)

		k.setzeRaum(scheibe)
	end

	for i = 0, 7 do
		pferdMitMaske(i)
	end

	-- ----------------------------------------------------------------
	-- Exakt schließendes 16-teiliges Zelt-Dach (32 WedgeParts = 0 Überlappung, 0 Lücken!)
	-- ----------------------------------------------------------------
	local rDach = 14.6
	local deckeInnen = pipe(0, 12.18, 0, 0.22, 28.8, "y", HOLZ_DUNKEL, "Wood", true)
	deckeInnen.Name = "DeckeUnten"
	local schlossRing = pipe(0, 16.4, 0, 0.48, 3.0, "y", GOLD_ALT, "CorrodedMetal", true)
	schlossRing.Name = "Kronenring"

	-- 8 radiale Eisenträger unter dem Dach
	for i = 0, 7 do
		local a = i * (2 * pi / 8)
		local bx, bz = sin(a) * 8.2, cos(a) * 8.2
		local tr = part("Dachbalken", bx, 12.02, bz, 0.34, 0.42, 12.6, HOLZ_DUNKEL, "Wood", true)
		tr.CFrame = C.lookAt(V(bx, 12.02, bz), V(bx * 2, 12.02, bz * 2))
	end

	local SEGS = 16
	local breiteSeg = 2 * rDach * math.tan(pi / SEGS)
	local dachHoch = 16.48 - 12.52
	local steigungLen = math.sqrt(rDach ^ 2 + dachHoch ^ 2)
	local dachNeigung = math.atan2(dachHoch, rDach)
	local halbBreite = breiteSeg / 2 + 0.04

	for i = 0, SEGS - 1 do
		local a = i * (2 * pi / SEGS)
		local rot = i % 2 == 0
		local cDach = rot and DACH_ROT or DACH_CREME

		-- Zwei gespiegelte flache WedgeParts bilden ein exaktes Tortenstück von der Spitze (-Z, oben) bis zur Traufe (+Z, unten)
		local rm = rDach / 2
		local ym = (12.52 + 16.48) / 2
		local mitteCF = C.new(sin(a) * rm, ym, cos(a) * rm) * C.Angles(0, a, 0) * C.Angles(dachNeigung, 0, 0)
		for _, seite in { -1, 1 } do
			local keil = wedge("Dachbahn", 0, 0, 0, 0.16, halbBreite, steigungLen, cDach, "Fabric", true)
			keil.CFrame = mitteCF * C.new(seite * (halbBreite / 2), 0, 0) * C.Angles(0, 0, -seite * (pi / 2))
		end

		-- Goldene Dachrippe von der Traufe bis zur Krone
		local rA = a + pi / SEGS
		w.strecke(
			"Dachrippe",
			sin(rA) * rDach,
			12.58,
			cos(rA) * rDach,
			sin(rA) * 1.1,
			16.52,
			cos(rA) * 1.1,
			0.16,
			GOLD_ALT,
			"CorrodedMetal",
			true
		)

		-- Außenkranz / Blende (Fascia) sauber ausgerichtet mit Goldleisten
		local fCF = C.new(sin(a) * rDach, 11.95, cos(a) * rDach) * C.Angles(0, a, 0)
		local blende =
			part("Blende", 0, 0, 0, breiteSeg + 0.08, 1.12, 0.28, rot and DACH_CREME or DACH_ROT, "Wood", true)
		blende.CFrame = fCF
		local leisteO = part("Goldleiste", 0, 0, 0, breiteSeg + 0.16, 0.16, 0.42, GOLD_ALT, "CorrodedMetal", true)
		leisteO.CFrame = fCF * C.new(0, 0.56, 0.04)
		local leisteU = part("Goldleiste", 0, 0, 0, breiteSeg + 0.16, 0.16, 0.42, GOLD_ALT, "CorrodedMetal", true)
		leisteU.CFrame = fCF * C.new(0, -0.56, 0.04)

		-- Zerschlissene Stoff-Zacken direkt unter der unteren Goldleiste (keine Überlappung mit Schild im Süden)
		if i ~= 0 and i ~= 5 and i ~= 12 then
			local schief = (i % 4 == 1) and 0.14 or 0
			local fahne = part("Franse", 0, 0, 0, breiteSeg * 0.72, 0.68, 0.08, cDach, "Fabric", true)
			fahne.CFrame = fCF * C.new(0, -0.96, 0.06) * C.Angles(0.06, 0, schief)
			fahne.CastShadow = false
		end

		-- Vintage-Glühbirne (nur optisch – echte PointLights nur 3 Stück gesamt!)
		local birne = w.ei("Birne", 0, 0, 0, 0.32, 0.38, 0.32, rgb(140, 122, 92), "Glass")
		birne.CFrame = fCF * C.new(0, -0.02, 0.3)
		birne.CastShadow = false
		if i == 1 or i == 4 or i == 8 or i == 12 or i == 15 then
			birne.Material = E.Material.Neon
			birne.Color = F.gluehWarm
		end
	end

	-- Schild sauber vor der Südblende (Blickrichtung Kassenhaus / Eingang)
	local schildRahmen = part("Schildrahmen", 0, 11.98, rDach + 0.36, 9.2, 1.88, 0.2, GOLD_ALT, "CorrodedMetal", true)
	schildRahmen.CastShadow = false
	local schild = part("KarussellSchild", 0, 11.98, rDach + 0.48, 8.7, 1.48, 0.18, HOLZ_DUNKEL, "Wood", true)
	k.sign(schild, "KARUSSELL", "Back", false, GOLD_ALT)

	-- Gerissenes Birnenkabel hängt an der Südost-Kante leicht herab
	local kA1 = 2 * pi / 16 * 1
	local kA2 = 2 * pi / 16 * 2
	w.strecke(
		"Kabel",
		sin(kA1) * rDach,
		11.55,
		cos(kA1) * rDach,
		sin((kA1 + kA2) / 2) * (rDach + 0.35),
		9.9,
		cos((kA1 + kA2) / 2) * (rDach + 0.35),
		0.09,
		F.dunkel,
		"SmoothPlastic",
		true
	)
	w.strecke(
		"Kabel",
		sin((kA1 + kA2) / 2) * (rDach + 0.35),
		9.9,
		cos((kA1 + kA2) / 2) * (rDach + 0.35),
		sin(kA2) * rDach,
		11.55,
		cos(kA2) * rDach,
		0.09,
		F.dunkel,
		"SmoothPlastic",
		true
	)

	-- Krumme Messingspitze bis genau Y = 18.0
	local spitzeCF = C.new(0, 16.5, 0) * C.Angles(0.06, 0, -0.05)
	local mast = pipe(0, 17.0, 0, 1.4, 0.52, "y", GOLD_ALT, "CorrodedMetal", true)
	mast.CFrame = spitzeCF * C.new(0, 0.55, 0) * C.Angles(0, 0, pi / 2)
	local kugel = w.ei("Knauf", 0, 0, 0, 0.85, 0.85, 0.85, GOLD_ALT, "Metal")
	kugel.CFrame = spitzeCF * C.new(0, 1.15, 0)

	-- ----------------------------------------------------------------
	-- Sparsames Licht (3 Lichter gesamt, nur 1 mit Schatten!)
	-- ----------------------------------------------------------------
	local hauptLampe = w.ei("Zentrallampe", 0, 11.4, 4.0, 0.65, 0.72, 0.65, F.gluehWarm, "Neon")
	hauptLampe.CastShadow = false
	k.light(hauptLampe, F.gluehWarm, 36, 1.25, true)

	local suedLampe = w.ei("Suedlampe", 0, 11.0, rDach - 0.8, 0.48, 0.52, 0.48, F.gluehWarm, "Neon")
	suedLampe.CastShadow = false
	k.light(suedLampe, F.gluehWarm, 24, 0.55, false)

	local nordLampe = w.ei("Nordlampe", 0, 11.0, -rDach + 0.8, 0.48, 0.52, 0.48, F.gluehKalt, "Neon")
	nordLampe.CastShadow = false
	k.light(nordLampe, F.gluehKalt, 22, 0.35, false)

	k.setzeRaum(alt)
	return scheibe
end
