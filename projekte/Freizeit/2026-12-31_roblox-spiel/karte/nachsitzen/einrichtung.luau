-- Einrichtung der Räume: setzt die Teile aus Detailteile.glb (mit einfachen Ersatzteilen als Rückfall) und die
-- Dinge, die man benutzen kann. Ein Ding ist ein unsichtbares kleines Teil mit dem Tag „Ding“ und den Attributen
-- „Art“ und „Raum“. Was beim Benutzen passiert, steht in src/server/Schule und src/client/Schule.
local r = require("@lune/roblox")
local V, C, E = r.Vector3.new, r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

-- Drehung für Teile an einer Wand: Die Vorderseite (+Z) zeigt von dieser Wand in den Raum
local WAND = { N = 0, S = pi, W = pi / 2, O = -pi / 2 }

-- Ersatz, bis es das 3D-Teil im Spiel gibt: { Breite, Höhe, Tiefe, x, y, z, Farbe, Material }
local GRAU, HOLZ, BLECH = rgb(122, 120, 112), rgb(74, 52, 34), rgb(58, 62, 64)
local MESSING, PAPIER, WEISS = rgb(154, 124, 66), rgb(182, 174, 152), rgb(170, 168, 158)
local ROT, BLAU, GELB = rgb(142, 42, 34), rgb(44, 72, 108), rgb(164, 134, 48)
local GRUEN, TON, TUCH = rgb(44, 74, 36), rgb(124, 96, 78), rgb(150, 146, 134)
local RUND = "Cylinder"
local ERSATZ = {
	Trinkbrunnen = {
		{ 2.7, 2.9, 0.1, 0, 3.7, 0.05, WEISS, "Marble" },
		{ 2.2, 0.8, 1.7, 0, 2.5, 0.85, WEISS, "Marble" },
		{ 0.2, 0.2, 0.8, 0, 3.5, 0.4, MESSING, "Metal" },
	},
	Papierkorb = {
		{ 1.3, 1.5, 1.3, 0, 0.75, 0, BLECH, "Metal", RUND },
		{ 0.8, 0.4, 0.8, 0, 1.5, 0, PAPIER, "Fabric" },
	},
	Heizkoerper = {
		{ 5.1, 2, 0.5, 0, 1.35, 0.38, GRAU, "CorrodedMetal" },
		{ 0.1, 0.5, 0.1, 2.85, 0.25, 0.38, BLECH, "Metal" },
	},
	KinderbildA = { { 2.3, 1.7, 0.05, 0, 0, 0.05, rgb(130, 142, 140), "Fabric" } },
	KinderbildB = { { 2.3, 1.7, 0.05, 0, 0, 0.05, rgb(130, 142, 140), "Fabric" } },
	KinderbildC = { { 2.3, 1.7, 0.05, 0, 0, 0.05, rgb(158, 120, 72), "Fabric" } },
	KinderbildD = { { 2.3, 1.7, 0.05, 0, 0, 0.05, rgb(84, 80, 122), "Fabric" } },
	KinderbildE = { { 2.3, 1.7, 0.05, 0, 0, 0.05, rgb(44, 42, 70), "Fabric" } },
	KlassenfotoA = { { 2.66, 1.9, 0.08, 0, 0, 0.05, rgb(98, 76, 48), "Wood" } },
	KlassenfotoB = { { 2.66, 1.9, 0.08, 0, 0, 0.05, rgb(98, 76, 48), "Wood" } },
	Pinnwand = {
		{ 5.6, 4.2, 0.16, 0, 0, 0.08, HOLZ, "Wood" },
		{ 1.3, 1.7, 0.04, -1.5, 0.6, 0.18, PAPIER, "Fabric" },
		{ 1.5, 1.2, 0.04, 1.2, -0.7, 0.18, PAPIER, "Fabric" },
	},
	Jacke = { { 1.5, 2.9, 0.6, 0, 1.45, 0.35, ROT, "Fabric" } },
	JackeB = { { 1.4, 2.6, 0.6, 0, 1.3, 0.35, BLAU, "Fabric" } },
	Laborkittel = { { 1.7, 4.2, 0.6, 0, 2.1, 0.35, WEISS, "Fabric" } },
	Turnbeutel = { { 1.1, 1.6, 0.6, 0, 0.8, 0.38, GELB, "Fabric" } },
	Putzeimer = {
		{ 1.5, 1.4, 1.5, 0, 0.7, 0, BLECH, "Metal", RUND },
		{ 0.14, 5.3, 0.14, 1.25, 2.8, -0.4, HOLZ, "Wood" },
	},
	Papierblaetter = {
		{ 0.9, 0.04, 1.2, -0.7, 0.03, -0.3, PAPIER, "Fabric" },
		{ 1.2, 0.04, 0.9, 0.8, 0.04, 0.4, PAPIER, "Fabric" },
	},
	Feuerloescher = { { 0.85, 2, 0.85, 0, 1.1, 0.5, rgb(146, 30, 26), "Metal", RUND } },
	Wandschaden = { { 2.8, 1.8, 0.06, 0, 0, 0.03, rgb(98, 60, 48), "Brick" } },
	WandschadenB = { { 1.7, 2.6, 0.06, 0, 0, 0.03, rgb(98, 60, 48), "Brick" } },
	Kinderschuhe = {
		{ 0.38, 0.28, 1, -0.27, 0.14, 0, ROT, "Fabric" },
		{ 0.38, 0.28, 1, 0.27, 0.14, 0, ROT, "Fabric" },
	},
	Spindinhalt = {
		{ 1.7, 0.06, 1.2, 0, 4.9, 0, BLECH, "Metal" },
		{ 1.3, 1, 0.8, -0.2, 5.45, 0, BLAU, "Fabric" },
		{ 1, 2.2, 0.5, 0.1, 3.3, -0.25, ROT, "Fabric" },
	},
	Farbspritzer = {
		{ 1.8, 0.03, 1.4, 0, 0.02, 0, ROT, "SmoothPlastic" },
		{ 0.9, 0.03, 0.7, 1.3, 0.02, -0.9, BLAU, "SmoothPlastic" },
	},
	FarbspritzerB = {
		{ 1.4, 0.03, 1.2, 0, 0.02, 0, BLAU, "SmoothPlastic" },
		{ 1, 0.03, 0.8, -1.2, 0.02, -0.3, GELB, "SmoothPlastic" },
	},
	FarbspritzerC = { { 0.9, 0.03, 0.8, 0, 0.02, 0, WEISS, "SmoothPlastic" } },
	Farbverlauf = {
		{ 1.3, 1.3, 0.03, -0.5, 0.6, 0.02, ROT, "SmoothPlastic" },
		{ 1, 1, 0.03, 0.7, 0.2, 0.02, BLECH, "SmoothPlastic" },
	},
	Farbeimer = {
		{ 1.1, 0.9, 0.9, -0.55, 0.45, 0, BLECH, "Metal" },
		{ 2.6, 0.04, 1.6, 1.1, 0.02, 0, ROT, "SmoothPlastic" },
	},
	Trockenregal = {
		{ 0.12, 6.2, 2, -1.6, 3.1, 0, BLECH, "Metal" },
		{ 0.12, 6.2, 2, 1.6, 3.1, 0, BLECH, "Metal" },
		{ 3.1, 0.1, 1.9, 0, 2, 0, PAPIER, "Fabric" },
		{ 3.1, 0.1, 1.9, 0, 4.3, 0, PAPIER, "Fabric" },
	},
	Bilderleine = {
		{ 9.2, 0.05, 0.05, 0, -0.3, 0, HOLZ, "Fabric" },
		{ 1.2, 1.5, 0.04, -3, -1.2, 0, PAPIER, "Fabric" },
		{ 1.2, 1.5, 0.04, 0, -1.3, 0, PAPIER, "Fabric" },
		{ 1.2, 1.5, 0.04, 3, -1.2, 0, PAPIER, "Fabric" },
	},
	Tonfiguren = {
		{ 4.8, 0.1, 0.95, 0, 0.05, 0.5, HOLZ, "Wood" },
		{ 0.4, 0.9, 0.4, -1.2, 0.55, 0.5, TON, "Concrete" },
		{ 0.5, 1.3, 0.5, 0.4, 0.75, 0.5, TON, "Concrete" },
	},
	Tonkopf = {
		{ 1.5, 0.7, 0.8, 0, 0.4, 0, TON, "Concrete" },
		{ 1, 1.5, 1.1, 0, 1.75, 0, TON, "Concrete" },
	},
	Statue = {
		{ 2.3, 5.1, 1.7, 0, 2.55, 0, TUCH, "Fabric" },
		{ 0.9, 1.4, 0.9, 0, 5.8, 0, TUCH, "Fabric" },
	},
	Pinselglas = { { 0.55, 0.65, 0.55, 0, 0.33, 0, GRAU, "Glass", RUND }, { 0.1, 1.4, 0.1, 0.1, 1, 0, HOLZ, "Wood" } },
	Malzeug = { { 1.9, 0.07, 1.3, 0, 0.04, 0, HOLZ, "Wood" } },
	Kunstbecken = {
		{ 4.4, 1.1, 2, 0, 2.75, 1.05, WEISS, "Marble" },
		{ 4.4, 1, 0.14, 0, 3.6, 0.07, WEISS, "Marble" },
		{ 3.8, 2.2, 0.16, 0, 1.1, 0.9, HOLZ, "Wood" },
	},
	Leinwandstapel = {
		{ 3.2, 3.7, 0.3, -0.2, 1.85, 0.5, HOLZ, "Wood" },
		{ 2.8, 2.5, 0.2, -0.5, 1.25, 0.9, TUCH, "Fabric" },
	},
	Hocker = {
		{ 1.65, 0.2, 1.65, 0, 2.4, 0, HOLZ, "Wood", RUND },
		{ 0.16, 2.3, 0.16, -0.5, 1.15, -0.5, HOLZ, "Wood" },
		{ 0.16, 2.3, 0.16, 0.5, 1.15, 0.5, HOLZ, "Wood" },
	},
	Schuhabdruck = { { 0.45, 0.02, 1, 0, 0.02, -0.3, rgb(66, 58, 62), "SmoothPlastic" } },
	Mikroskop = { { 0.8, 0.16, 1.1, 0, 0.08, 0, BLECH, "Metal" }, { 0.3, 2.1, 0.4, 0, 1.2, 0, BLECH, "Metal" } },
	Waage = {
		{ 2.3, 0.2, 0.85, 0, 0.1, 0, HOLZ, "Wood" },
		{ 0.14, 2.1, 0.14, 0, 1.2, 0, MESSING, "Metal" },
		{ 2, 0.1, 0.1, 0, 2.2, 0, MESSING, "Metal" },
	},
	Planetenmodell = {
		{ 1.5, 0.16, 1.5, 0, 0.08, 0, HOLZ, "Wood" },
		{ 0.14, 2.3, 0.14, 0, 1.2, 0, MESSING, "Metal" },
		{ 0.68, 0.68, 0.68, 0, 2.45, 0, GELB, "Metal" },
	},
	Gashahn = { { 0.2, 0.8, 0.2, 0, 0.4, 0, MESSING, "Metal" }, { 1, 0.12, 0.12, 0, 0.82, 0, MESSING, "Metal" } },
	Brenner = { { 0.7, 0.1, 0.7, 0, 0.05, 0, BLECH, "Metal" }, { 0.16, 1, 0.16, 0, 0.6, 0, MESSING, "Metal" } },
	Praeparate = { { 5.6, 0.5, 0.5, 0, 0.3, 0, GRUEN, "Grass" } },
	PraeparateB = { { 5.6, 0.5, 0.5, 0, 0.3, 0, WEISS, "Concrete" } },
	Flaschenreihe = { { 3.8, 0.8, 0.45, 0, 0.4, 0, rgb(70, 42, 24), "Glass" } },
	Brandfleck = { { 2.4, 0.02, 2.4, 0, 0.01, 0, rgb(20, 19, 18), "Concrete" } },
	Scherben = { { 0.7, 0.2, 0.7, 0, 0.1, 0, rgb(86, 118, 92), "Glass" } },
	Schutzbrille = { { 1, 0.4, 0.3, 0, 0.2, 0, BLECH, "SmoothPlastic" } },
	Ranke = { { 0.4, 6, 0.2, 0, 3, 0.15, GRUEN, "Grass" }, { 4, 0.5, 0.2, 0, 4, 0.15, GRUEN, "Grass" } },
	RankeB = { { 0.5, 7, 0.2, 0, 3.5, 0.15, GRUEN, "Grass" } },
	Mischtafel = { { 3.5, 4.2, 0.06, 0, 0, 0.1, PAPIER, "Fabric" } },
	Elementetafel = { { 6.4, 4, 0.06, 0, 0, 0.1, PAPIER, "Fabric" } },
	Handtafel = { { 3.4, 4.4, 0.06, 0, 0, 0.1, PAPIER, "Fabric" } },
	Mischkessel = {
		{ 1.2, 0.1, 1.2, 0, 0.9, 0, BLECH, "Metal" },
		{ 0.1, 0.9, 0.1, 0.5, 0.45, 0.4, BLECH, "Metal" },
		{ 0.1, 0.9, 0.1, -0.5, 0.45, 0.4, BLECH, "Metal" },
	},
	SchulstuhlB = { { 1.88, 0.14, 1.72, 0, 1.84, 0, HOLZ, "Wood" }, { 1.85, 1.05, 0.14, 0, 3.05, -0.82, HOLZ, "Wood" } },
}
for _, k in { "A", "B", "C", "D", "E", "F", "G" } do
	ERSATZ["Roanbild" .. k] = { { 2.2, 2.85, 0.05, 0, 0, 0.02, rgb(70, 56, 32), "Fabric" } }
end

return function(S)
	local b, w = S.b, S.w
	local part, neu = b.part, b.neu

	-- Ein Teil aus Detailteile.glb. lage: Fußpunkt bzw. Wandpunkt, Vorderseite = +Z
	function S.detail(name, lage, gross)
		local g = gross or 1
		return S.setze(name, lage, g, function(an)
			for _, e in ERSATZ[name] do
				local p = part(name, 0, 0, 0, e[1] * g, e[2] * g, e[3] * g, e[7], e[8], true)
				p.CFrame = C.new(e[4] * g, e[5] * g, e[6] * g)
				if e[9] == RUND then
					p.Shape = E.PartType.Cylinder
					p.Size = V(e[2] * g, e[1] * g, e[3] * g)
					p.CFrame *= C.Angles(0, 0, pi / 2)
				end
				an(p)
			end
		end)
	end
	-- Steht auf dem Boden oder auf einem Tisch
	function S.stelle(name, x, y, z, dreh, gross)
		return S.detail(name, C.new(x, y, z) * C.Angles(0, dreh or 0, 0), gross)
	end
	-- Hängt an der Wand N, S, W oder O
	function S.haenge(name, x, y, z, seite, gross, kippen)
		return S.detail(name, C.new(x, y, z) * C.Angles(0, WAND[seite], 0) * C.Angles(0, 0, kippen or 0), gross)
	end

	-- Ansprechpunkt eines benutzbaren Dings
	function S.ding(art, x, y, z, werte)
		local p = part("Ding", x, y, z, 0.3, 0.3, 0.3, S.DUNKEL, "SmoothPlastic", true)
		p.Transparency = 1
		p.CastShadow = false
		p:AddTag("Ding")
		p:SetAttribute("Art", art)
		local raum = b.raum()
		while raum.Parent ~= b.map do
			raum = raum.Parent
		end
		p:SetAttribute("Raum", raum.Name)
		for k, v in werte or {} do
			p:SetAttribute(k, v)
		end
		return p
	end
	-- Alles, was im selben Model gebaut wird, gehört zusammen
	function S.gruppe(name, bauen)
		local alt = b.raum()
		local m = neu("Model", name, alt)
		b.raum(m)
		bauen(m)
		b.raum(alt)
		return m
	end

	-- Drehbares Model: drehpunkt ist die Angel, `winkel` der Weg von „wie gebaut“ bis zur anderen Stellung
	function S.drehbar(name, angel, hoch, winkel, bauen)
		return S.gruppe(name, function(m)
			m:SetAttribute("Dreht", true)
			m:SetAttribute("Winkel", winkel)
			local p = part("Drehpunkt", 0, 0, 0, 0.16, hoch, 0.16, S.STAHL, "Metal", true)
			p.CFrame = angel
			p.Transparency = 1
			p.CastShadow = false
			m.PrimaryPart = p
			bauen(angel)
		end)
	end

	-- Zweiflüglige Tür. In der Karte steht sie offen (`Offen = true`), die Flügel liegen flach an der Wand.
	-- Die Flügel sind nie fest: Niemand kann ausgesperrt oder eingeklemmt werden.
	function S.tuer(achse, lage, m, y, breit, hoch, seite, farbe)
		breit, hoch = breit or 8, hoch or 10
		return S.gruppe("Durchgang", function()
			local x, z = achse == "x" and m or lage, achse == "x" and lage or m
			S.ding("Tuer", x, y + 4.6, z, { Offen = true, Grund = true, Breit = breit, Achse = achse })
			for i, s in { -1, 1 } do
				local kante, quer = m + s * (breit / 2 - 0.06), lage + seite * 0.55
				local angel = C.new(achse == "x" and kante or quer, y + hoch / 2, achse == "x" and quer or kante)
				-- Zu: Flügel zeigt von der Angel zur Mitte. Offen: fast ganz zur Wand geklappt
				local zu = achse == "x" and (s == -1 and 0 or pi) or (s == -1 and -pi / 2 or pi / 2)
				-- Steht dort gleich die nächste Wand, geht der Flügel nur bis zum rechten Winkel auf
				local ende = m + s * breit
				local eng = achse == "z" and (math.abs(ende) < 1.5 or math.abs(ende) > 32.5)
				local weit = eng and 0.5 or (i == 1 and 0.93 or 0.9)
				local dreh = -s * seite * (achse == "x" and -1 or 1) * pi * weit
				S.drehbar("Tür", angel * C.Angles(0, zu + dreh, 0), hoch, -dreh, function(a)
					local b2, h2 = breit / 2 - 0.1, hoch - 0.16
					local mitte = a * C.new(b2 / 2, -0.04, 0)
					w.bauteil("Tuerblatt", mitte, b2, h2, 0.68, function(an)
						an(
							part(
								"Türblatt",
								0,
								-h2 * 0.25,
								0,
								b2,
								h2 * 0.5,
								0.28,
								farbe or S.HOLZ_DUNKEL,
								"Wood",
								true
							)
						)
						an(
							part(
								"Türblatt",
								0,
								h2 * 0.47,
								0,
								b2,
								h2 * 0.06,
								0.28,
								farbe or S.HOLZ_DUNKEL,
								"Wood",
								true
							)
						)
						for _, q in { -1, 1 } do
							an(
								part(
									"Türblatt",
									q * b2 * 0.42,
									h2 * 0.22,
									0,
									b2 * 0.16,
									h2 * 0.44,
									0.28,
									farbe or S.HOLZ_DUNKEL,
									"Wood",
									true
								)
							)
						end
					end)
					local glas = part("Türglas", 0, 0, 0, b2 * 0.7, h2 * 0.37, 0.06, S.GLAS, "Glass", true)
					glas.CFrame = mitte * C.new(0, h2 * 0.258, 0)
					glas.Transparency = 0.6
				end)
			end
		end)
	end

	-- Lichtschalter an der Wand. Er schaltet alle Lampen im Raum
	function S.schalter(x, y, z, seite)
		local lage = C.new(x, y, z) * C.Angles(0, WAND[seite], 0)
		S.gruppe("Lichtschalter", function()
			local platte = part("Schalterplatte", 0, 0, 0, 0.62, 0.86, 0.1, rgb(150, 142, 118), "SmoothPlastic", true)
			platte.CFrame = lage * C.new(0, 0, 0.05)
			local wippe = part("Wippe", 0, 0, 0, 0.24, 0.4, 0.14, rgb(46, 42, 38), "SmoothPlastic", true)
			wippe.CFrame = lage * C.new(0, 0, 0.12) * C.Angles(0.24, 0, 0)
			local o = (lage * C.new(0, 0, 0.3)).Position
			S.ding("Licht", o.X, o.Y, o.Z)
		end)
	end

	local BLATT =
		{ "Schulspind", "SpindSticker", "SpindBeule", "Schulspind", "SpindStickerB", "Schulspind", "SpindBeule" }
	local blattNr = 0
	-- Reihe aus Spinden mit echtem Innenraum. wie[k]: "zu" (normal), "auf" (steht offen), "ding" (kann man öffnen)
	-- lage: linke untere Ecke an der Wand (von vorn gesehen), Vorderseite = +Z
	function S.spindreihe(lage, anzahl, wie)
		local b1, h, t = 2.1, 7.2, 1.72
		local lang = anzahl * b1
		local function stueck(name, x, y, z, bx, by, bz, farbe, mat, fest)
			local p = part(name, 0, 0, 0, bx, by, bz, farbe, mat or "Metal", not fest)
			p.CFrame = lage * C.new(x, y, z)
			return p
		end
		w.sperre(stueck("Spindbank", lang / 2, h / 2, t / 2, lang, h, t, S.SPIND_BLAU, "Metal", true))
		stueck("Spindrückwand", lang / 2, h / 2, 0.06, lang, h, 0.1, rgb(26, 32, 38))
		stueck("Spindsockel", lang / 2, 0.2, t / 2, lang + 0.06, 0.4, t, S.DUNKEL)
		stueck("Spinddach", lang / 2, h, t / 2, lang + 0.1, 0.16, t + 0.1, rgb(42, 54, 64), "CorrodedMetal")
		for k = 0, anzahl do
			stueck("Spindwand", k * b1, h / 2, t / 2, 0.1, h, t, rgb(44, 58, 68), "CorrodedMetal")
		end
		for k = 1, anzahl do
			local art = wie[k] or "zu"
			blattNr += 1
			local name = BLATT[blattNr % #BLATT + 1]
			local function blatt(l)
				S.setze(name, l, 1, function(an)
					an(part("Spindtür", 0, 0, 0, 1.96, 6.45, 0.14, S.SPIND_BLAU, "CorrodedMetal", true))
				end)
			end
			local mitte = lage * C.new((k - 0.5) * b1, 3.66, t - 0.02)
			if art == "zu" then
				blatt(mitte)
			else
				S.gruppe("Spind", function()
					local zu = lage * C.new((k - 1) * b1 + 0.06, 3.66, t - 0.02)
					local auf = -1.95 - (k % 3) * 0.16
					local offen = art == "auf"
					S.drehbar(
						"Spindtür",
						offen and zu * C.Angles(0, auf, 0) or zu,
						6.4,
						offen and -auf or auf,
						function(a)
							blatt(a * C.new(b1 / 2 - 0.06, 0, 0))
						end
					)
					if offen then
						S.detail("Spindinhalt", lage * C.new((k - 0.5) * b1, 0.42, 0.78))
					else
						local o = (mitte * C.new(0.5, 0, 0.3)).Position
						local d = S.ding("Spind", o.X, o.Y, o.Z, { Offen = false, Grund = false })
						-- Hier legt der Server den Fund hinein
						d:SetAttribute("Fach", (lage * C.new((k - 0.5) * b1, 2.6, 0.85)).Position)
					end
				end)
			end
		end
	end

	-- Tafeltext in Handschrift statt Blockbuchstaben
	function S.handschrift(tafel)
		tafel.Aufschrift.Text.FontFace = r.Font.new("rbxasset://fonts/families/IndieFlower.json")
		return tafel
	end
	-- Dünne, zittrige Kreidestriche. punkte: { { x, y }, … } auf der Fläche `lage` (Vorderseite = +Z)
	function S.kreidestrich(lage, punkte, dick, farbe)
		for i = 1, #punkte - 1 do
			local p, q = punkte[i], punkte[i + 1]
			local a = lage * C.new(p[1] + w.zufall(-0.03, 0.03), p[2] + w.zufall(-0.03, 0.03), 0)
			local e = lage * C.new(q[1] + w.zufall(-0.03, 0.03), q[2] + w.zufall(-0.03, 0.03), 0)
			local u, v = a.Position, e.Position
			w.strecke("Kreidestrich", u.X, u.Y, u.Z, v.X, v.Y, v.Z, dick or 0.05, farbe or S.KREIDE, "Concrete").CastShadow =
				false
		end
	end
end
