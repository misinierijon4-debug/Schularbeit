-- Restlicher Hof: große Nummern 1–4 mit Kreide-Häkchen, Schokoladenschlösser für verriegelte Nächte,
-- zugemauerte fünfte Stelle (vier Tafelfächer), Alans Fußspuren zwischen den Aufzügen, Hof-Details
-- (Laub, Gully mit Dampf, tropfende Rinne, alte Plakate) und die 3 Dinge beim Warten (Dose, Lichtschalter, Bank).
local r = require("@lune/roblox")
local C, E, V, rgb = r.CFrame, r.Enum, r.Vector3.new, r.Color3.fromRGB
local Naechte = require("../../src/shared/Naechte")
local KAKAO, GOLD = rgb(62, 34, 20), rgb(196, 154, 76)
local KREIDE, ZIEGEL = rgb(236, 234, 224), rgb(82, 48, 38)
local STAHL, DUNKEL = rgb(64, 66, 66), rgb(24, 22, 20)
local HOLZ, ROST = rgb(94, 62, 38), rgb(118, 66, 42)

return function(h, aufzuege, FZ)
	local part, zier, pipe, ei, dreh, neu, rolle, schrift =
		h.part, h.zier, h.pipe, h.ei, h.dreh, h.neu, h.rolle, h.schrift
	local zufall, ton = h.zufall, h.ton

	------------------------------------------------------------------ Große Nummern 1–4, Kreide-Häkchen & Schokoladenschlösser
	for nr, x in aufzuege do
		-- Große Nummer hoch über dem Aufzug, auch von weitem lesbar
		local schild = zier("NachtNummer", x, 17.5, FZ + 1.05, 2.5, 2.5, 0.2, DUNKEL, "CorrodedMetal")
		schrift(schild, tostring(nr), "Back", rgb(243, 227, 200), true)
		-- Kreide-Häkchen neben der Nummer: sichtbar, wenn der Spieler diese Nacht geschafft hat
		local haken = zier("Kreidehaken", x + 1.95, 17.5, FZ + 1.08, 1.5, 1.5, 0.14, KREIDE, "SmoothPlastic")
		haken.Transparency = 1
		local hlabel = schrift(haken, "✓", "Back", KREIDE, true)
		hlabel.TextTransparency = 1
		rolle(haken, "Haken", nr)

		-- Schokoladenschloss + Kette für Nächte 2–4 (nur sichtbar, wenn offen = true aber für den Spieler verriegelt)
		if nr >= 2 then
			local kz = FZ + 0.15
			local kette = zier("SchlossKette", x, 4.6, kz, 9.6, 0.34, 0.34, STAHL, "CorrodedMetal")
			kette.Transparency = 1
			rolle(kette, "SchlossKette", nr)
			local schloss = zier("Schokoladenschloss", x, 4.2, kz + 0.22, 1.4, 1.7, 0.55, KAKAO, "SmoothPlastic")
			schloss.Reflectance = 0.14
			schloss.Transparency = 1
			rolle(schloss, "Schloss", nr)
			local buegel = zier("SchlossBuegel", x, 5.25, kz + 0.2, 0.9, 0.65, 0.26, GOLD, "Metal")
			buegel.Transparency = 1
			rolle(buegel, "Schloss", nr)
			-- Unsichtbare Wand über die ganze Öffnung. Der Client macht sie nur für Spieler auf, die hineindürfen
			if Naechte.offen(nr) then
				local riegel = part("Riegel", x, 6, FZ - 0.6, 11.6, 12, 0.8, STAHL)
				riegel.Transparency, riegel.CastShadow, riegel.CanQuery = 1, false, false
				rolle(riegel, "Riegel", nr)
			end
		end
	end

	------------------------------------------------------------------ Zugemauerte fünfte Stelle (Die letzte Nacht)
	-- An der rechten Hofmauer (x = 41.8, z = -3): vier Fächer in Form einer Schokoladentafel
	local mx, mz = 41.8, -3
	zier("Bogenmauer", mx, 4.8, mz, 0.6, 9.2, 7.6, ton(ZIEGEL, 0.15), "Brick")
	for _, s in { -1, 1 } do
		zier("Bogenpfeiler", mx - 0.2, 4.8, mz + s * 3.9, 0.9, 9.4, 0.8, rgb(92, 86, 78), "Concrete")
	end
	zier("Bogensturz", mx - 0.2, 9.5, mz, 0.9, 0.8, 8.6, rgb(92, 86, 78), "Concrete")
	-- Vier Fächer in Form einer Schokoladentafel (2x2), füllen sich je Spieler
	local rahmen = zier("Tafelmulde", mx - 0.34, 5.0, mz, 0.26, 3.8, 3.8, DUNKEL, "Concrete")
	rahmen.CastShadow = false
	local versatz = { { -0.85, 0.85 }, { 0.85, 0.85 }, { -0.85, -0.85 }, { 0.85, -0.85 } }
	for k, v in versatz do
		local fach = zier("Tafelfach", mx - 0.48, 5.0 + v[2], mz + v[1], 0.22, 1.5, 1.5, rgb(34, 24, 18), "Concrete")
		rolle(fach, "Fach", k)
	end

	------------------------------------------------------------------ Alans Schokoladenfußspuren zwischen den Aufzügen
	-- Spur 1: Start -> Aufzug 1, Spur 2: 1 -> 2, Spur 3: 2 -> 3, Spur 4: 3 -> 4, Spur 5: 4 -> fünfte Stelle
	local pfade = {
		{ { -10, -24 }, { -20, -22 }, { -28, -23 } },
		{ { -27, -21 }, { -21.5, -19.5 }, { -16, -21 } },
		{ { -9, -20.5 }, { 0, -19.2 }, { 9, -20.5 } },
		{ { 16, -21 }, { 21.5, -19.5 }, { 27, -21 } },
		{ { 31, -20 }, { 34.5, -13 }, { 38.5, -5 } },
	}
	for nr, punkte in pfade do
		for j, p in punkte do
			local spur = ei("SpurTritt", p[1], 0.11, p[2], 1.5, 0.08, 0.85, KAKAO, "SmoothPlastic")
			spur.Reflectance = 0.12
			spur.CastShadow = false
			spur.Transparency = nr == 1 and 0 or 1
			rolle(spur, "Spur", nr)
		end
	end

	------------------------------------------------------------------ Hof-Details: Laub, Gully mit Dampf, tropfende Rinne, Plakate
	-- Herbstlaub verstreut am Boden
	local laubFarben = { rgb(98, 58, 28), rgb(122, 74, 30), rgb(78, 52, 26) }
	for i = 1, 22 do
		local lx = zufall(-38, 38)
		local lz = zufall(-24, 22)
		local blatt =
			zier("Laub", lx, 0.08, lz, zufall(0.45, 0.85), 0.04, zufall(0.35, 0.7), laubFarben[i % 3 + 1], "Grass")
		dreh(blatt, 0, zufall(0, 6.2), 0)
		blatt.CastShadow = false
	end

	-- Gully mit Dampf im Hof (bei x = -18, z = 6)
	local gully = zier("Gully", -18, 0.06, 6, 2.2, 0.1, 2.2, STAHL, "CorrodedMetal")
	for k = -2, 2 do
		zier("Gullystab", -18 + k * 0.4, 0.1, 6, 0.12, 0.05, 2, DUNKEL, "Metal")
	end
	local dampf = neu("ParticleEmitter", "Dampf", gully)
	dampf.Rate = 5
	dampf.Lifetime = r.NumberRange.new(2.2, 3.8)
	dampf.Speed = r.NumberRange.new(1.1, 2.0)
	dampf.SpreadAngle = r.Vector2.new(14, 14)
	dampf.LightEmission = 0.05
	dampf.Transparency = r.NumberSequence.new({
		r.NumberSequenceKeypoint.new(0, 0.85),
		r.NumberSequenceKeypoint.new(0.4, 0.72),
		r.NumberSequenceKeypoint.new(1, 1),
	})
	dampf.Size = r.NumberSequence.new({
		r.NumberSequenceKeypoint.new(0, 1.2),
		r.NumberSequenceKeypoint.new(1, 3.4),
	})

	-- Tropfende Dachrinne über der Fassade
	local tropfOrt = zier("Rinnenleck", -8.5, 27.1, FZ + 1.1, 0.4, 0.2, 0.4, ROST, "CorrodedMetal")
	local tropfen = neu("ParticleEmitter", "Tropfen", tropfOrt)
	tropfen.Rate = 3
	tropfen.Lifetime = r.NumberRange.new(1.4, 1.9)
	tropfen.Speed = r.NumberRange.new(0.4, 0.8)
	tropfen.Acceleration = V(0, -28, 0)
	tropfen.EmissionDirection = E.NormalId.Bottom
	tropfen.Size = r.NumberSequence.new(0.14)
	tropfen.Transparency = r.NumberSequence.new(0.35)

	-- Alte Plakate an der linken und rechten Hofmauer
	for _, v in
		{
			{ -41.9, 5.2, -16, "Right", "WERK 13\nERÖFFNUNG\nBALD" },
			{ 41.9, 5.2, 16, "Left", "ACHTUNG\nNASSES PFLASTER" },
		}
	do
		local p = zier("Plakat", v[1], v[2], v[3], 0.08, 3.2, 2.3, rgb(196, 184, 152), "Fabric")
		schrift(p, v[5], v[4], rgb(42, 30, 22), false, "SpecialElite")
	end

	------------------------------------------------------------------ Drei Dinge beim Warten: Dose, Lichtschalter, Bank
	-- 1. Dose zum Kicken (im Hof, leicht seitlich vom Start; Client/Server animieren das Kicken)
	local dose = pipe(-5.2, 0.42, 3.8, 0.72, 0.48, "y", ROST)
	dose.Name = "Kickdose"
	dose.Material = E.Material.Metal
	dose.CanCollide = true -- rollt und prallt ab, sobald der Server sie anstößt
	rolle(dose, "Dose")

	-- 2. Lichtschalter an der linken Hofmauer (flackert kurz die Hoflampen)
	local kasten = zier("Schalterkasten", -41.8, 4.6, -4.5, 0.35, 1.2, 0.85, STAHL, "CorrodedMetal")
	rolle(kasten, "Lichtschalter")
	zier("Schalterhebel", -41.55, 4.6, -4.5, 0.25, 0.42, 0.18, rgb(186, 48, 36), "Metal")

	-- 3. Bank zum Sitzen (rechts auf dem Hof, niedrig damit kein Aufzug verdeckt wird)
	local bx, bz = 22.5, 11.5
	for _, sx in { -2.6, 2.6 } do
		part("Bankfuss", bx + sx, 0.7, bz, 0.25, 1.4, 1.5, DUNKEL, "Metal")
	end
	part("Bankbrett", bx, 1.45, bz, 6.2, 0.22, 1.45, HOLZ, "WoodPlanks")
	zier("Banklehne", bx, 2.35, bz + 0.65, 6.2, 0.9, 0.18, HOLZ, "WoodPlanks")
	-- Bewusst ohne Seat: Springen ist ausgeschaltet, und nur mit einem Sprung käme man vom Sitz wieder herunter.
end
