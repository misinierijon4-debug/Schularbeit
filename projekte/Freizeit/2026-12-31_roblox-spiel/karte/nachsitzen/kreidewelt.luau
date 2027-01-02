-- Kreidewelt (neu aus plan-nachsitzen.md): eigener Bereich weit unter der Schule,
-- Y = -120, X = -80..80, Z = -4..4. Sechs Abschnitte von je 25 Studs aus schwarzem Schiefer
-- mit leuchtend weißen Kreidestrichen (und roten zackigen Linien von Roan in den letzten Abschnitten).
-- Enthält 12 Kreideort-Marken (2 pro Abschnitt) und ein Raumfeld.
local r = require("@lune/roblox")
local C = r.CFrame
local rgb = r.Color3.fromRGB

return function(S)
	local b, w = S.b, S.w
	local part, kasten, strecke = b.part, w.kasten, w.strecke

	local Y0, HOCH = -120, 16
	local SCHIEFER = rgb(16, 20, 19)
	local WEISS = rgb(238, 238, 228)
	local ROT = rgb(212, 46, 38)

	S.raum("Kreidewelt")
	-- Durchgehender schwarzer Schieferboden (X -80..80, Z -4..4) und Rückwand (Z = -4)
	kasten("Boden", -80.5, 80.5, Y0 - 1, Y0, -4.5, 4.5, SCHIEFER, "Slate")
	kasten("Decke", -80.5, 80.5, Y0 + HOCH, Y0 + HOCH + 1, -4.5, 4.5, SCHIEFER, "Slate")
	kasten("Rückwand", -80.5, 80.5, Y0, Y0 + HOCH, -4.5, -3.5, SCHIEFER, "Slate")
	-- Unsichtbare Vorderwand bei Z = +4 (Seitenansicht-Kamera schaut von +Z hinein!)
	local vorn = kasten("Sichtwand", -80.5, 80.5, Y0, Y0 + HOCH, 3.5, 4.5, SCHIEFER, "Glass")
	vorn.Transparency = 1
	vorn.CastShadow = false
	-- Endwände links und rechts
	kasten("EndwandWest", -80.5, -79.5, Y0, Y0 + HOCH, -4.5, 4.5, SCHIEFER, "Slate")
	kasten("EndwandOst", 79.5, 80.5, Y0, Y0 + HOCH, -4.5, 4.5, SCHIEFER, "Slate")
	S.raumfeld(-79.5, 79.5, Y0, Y0 + HOCH, -3.5, 3.5, false)

	-- Kreidelinien-Helfer an der Rückwand (Z = -3.4) oder am Boden (Y = Y0 + 0.05)
	local function strich(x1, y1, x2, y2, dick, farbe, z)
		local p = strecke(
			"Kreidestrich",
			x1,
			Y0 + y1,
			z or -3.38,
			x2,
			Y0 + y2,
			z or -3.38,
			dick or 0.14,
			farbe or WEISS,
			"Neon",
			false,
			true
		)
		p.CastShadow = false
		return p
	end
	local function rahmen(x, y, br, h, farbe)
		strich(x - br / 2, y, x + br / 2, y, 0.14, farbe)
		strich(x - br / 2, y + h, x + br / 2, y + h, 0.14, farbe)
		strich(x - br / 2, y, x - br / 2, y + h, 0.14, farbe)
		strich(x + br / 2, y, x + br / 2, y + h, 0.14, farbe)
	end

	-- Durchgehende weiße Boden- und Deckenlinie (wie ein Bilderbuch-Rahmen)
	strich(-79, 0.15, 79, 0.15, 0.18, WEISS, -3.35)
	strich(-79, HOCH - 0.4, 79, HOCH - 0.4, 0.16, WEISS, -3.35)
	strich(-79, 0.05, 79, 0.05, 0.14, WEISS, 2.8)

	-- 6 Abschnitte à 25 Studs (-75..-50, -50..-25, -25..0, 0..25, 25..50, 50..75)
	for i = 1, 6 do
		local x0 = -75 + (i - 1) * 25
		local xm = x0 + 12.5
		-- Abschnitt-Trennlinie (gestrichelter Kreidebogen)
		if i > 1 then
			strich(x0, 0.2, x0, HOCH - 0.4, 0.1, rgb(132, 138, 134))
		end
		-- 2 Kreideort-Marken je Abschnitt (gesamt 12!)
		for k, dx in { -6, 6 } do
			local ort = S.marke("Kreideort", xm + dx, Y0 + 3, 0)
			ort:SetAttribute("Abschnitt", i)
			ort:SetAttribute("Platz", k)
		end

		if i == 1 then
			-- Abschnitt 1: Klassenzimmer-Skizze (gemalte Tür, Sonne, Schultisch, Fenster)
			rahmen(xm - 7, 0.2, 4.6, 8.6)
			strich(xm - 5.4, 4.4, xm - 5.0, 4.4, 0.2) -- Türgriff!
			rahmen(xm + 5, 4.5, 6.2, 5.2) -- Fenster
			strich(xm + 5, 4.5, xm + 5, 9.7, 0.1)
			strich(xm + 1.9, 7.1, xm + 8.1, 7.1, 0.1)
			-- Gemalte Sonne oben rechts
			for a = 0, 7 do
				local w1 = a * math.pi / 4
				strich(
					xm - 1 + math.cos(w1) * 1.3,
					12.2 + math.sin(w1) * 1.3,
					xm - 1 + math.cos(w1) * 2.4,
					12.2 + math.sin(w1) * 2.4,
					0.12
				)
			end
			rahmen(xm - 1, 11.2, 2.0, 2.0)
			-- Gemalter Schultisch
			strich(xm - 2, 2.8, xm + 3, 2.8, 0.14)
			strich(xm - 1.6, 0.2, xm - 1.6, 2.8, 0.12)
			strich(xm + 2.6, 0.2, xm + 2.6, 2.8, 0.12)
		elseif i == 2 then
			-- Abschnitt 2: Flur-Spinde und Rückwärts-Uhr aus Kreide
			for s = 0, 4 do
				local sx = xm - 8 + s * 3.0
				rahmen(sx, 0.2, 2.4, 7.4)
				strich(sx - 0.7, 6.2, sx + 0.7, 6.2, 0.1)
				strich(sx - 0.7, 5.6, sx + 0.7, 5.6, 0.1)
			end
			-- Große Kreide-Uhr
			rahmen(xm + 7.5, 8.8, 4.0, 4.0)
			strich(xm + 7.5, 10.8, xm + 7.5, 12.3, 0.14)
			strich(xm + 7.5, 10.8, xm + 9.0, 10.8, 0.14)
		elseif i == 3 then
			-- Abschnitt 3: Der tote Baum aus dem Innenhof mit hängenden Ranzen-Umrissen
			strich(xm, 0.2, xm - 0.5, 7.5, 0.3)
			strich(xm - 0.5, 7.5, xm - 6.5, 12.5, 0.2)
			strich(xm - 0.5, 7.5, xm + 6.0, 12.0, 0.2)
			strich(xm - 0.2, 5.8, xm - 5.2, 8.2, 0.16)
			strich(xm - 0.2, 6.2, xm + 5.0, 8.8, 0.16)
			for _, bx in { -5.4, 4.6, -2.8 } do
				rahmen(xm + bx, 6.4, 1.4, 1.6)
			end
		elseif i == 4 then
			-- Abschnitt 4: Gemalte Leiter, Brücke über gezeichneten Abgrund + erste rote Zacken von Roan
			-- Leiter links
			strich(xm - 8, 0.2, xm - 8, 12.0, 0.16)
			strich(xm - 5.5, 0.2, xm - 5.5, 12.0, 0.16)
			for ry = 1.6, 11.2, 1.6 do
				strich(xm - 8, ry, xm - 5.5, ry, 0.12)
			end
			-- Gemalte Brücke mit Stützen
			strich(xm - 2, 3.2, xm + 8, 3.2, 0.2)
			strich(xm - 1, 0.2, xm - 1, 3.2, 0.14)
			strich(xm + 7, 0.2, xm + 7, 3.2, 0.14)
			-- Roter zackiger Warnblitz von Roan
			strich(xm + 1, 9.5, xm + 3, 11.5, 0.16, ROT)
			strich(xm + 3, 11.5, xm + 5, 9.2, 0.16, ROT)
			strich(xm + 5, 9.2, xm + 7, 11.2, 0.16, ROT)
		elseif i == 5 then
			-- Abschnitt 5: Musik-Notenlinien und falsche Tür ohne Griff (rot!)
			for ny = 6.2, 10.2, 1.0 do
				strich(xm - 10, ny, xm + 10, ny, 0.08, rgb(186, 190, 184))
			end
			for k = 0, 3 do
				local nx = xm - 7 + k * 4.5
				strich(nx, 6.8 + (k % 2) * 1.4, nx, 10.8 + (k % 2) * 1.4, 0.14)
				rahmen(nx - 0.5, 6.4 + (k % 2) * 1.4, 0.9, 0.8)
			end
			-- Falsche rote Tür ohne Griff
			rahmen(xm + 7, 0.2, 4.4, 8.4, ROT)
			strich(xm + 5.2, 0.6, xm + 8.8, 8.2, 0.12, ROT)
		else
			-- Abschnitt 6: Großes Kreide-Gesicht (halb leer für das Ende!) und rote Zacken
			rahmen(xm, 2.2, 9.0, 10.5)
			rahmen(xm - 2.2, 8.8, 1.6, 1.6)
			rahmen(xm + 2.2, 8.8, 1.6, 1.6)
			-- Rotes Zackengrinsen daneben
			for k = 0, 4 do
				local zx = xm - 4 + k * 2.0
				strich(zx, 4.2, zx + 1.0, 5.4, 0.18, ROT)
				strich(zx + 1.0, 5.4, zx + 2.0, 4.2, 0.18, ROT)
			end
			-- Ausgangstür nach rechts
			rahmen(xm + 8.5, 0.2, 4.6, 8.8, WEISS)
		end
	end

	-- 3 schwache schattenlose Lichter über der Kreidewelt (im 40-Lichter-Budget enthalten)
	for _, lx in { -50, 0, 50 } do
		local lamp = part("Kreidelicht", lx, Y0 + 13.5, 1.5, 0.5, 0.5, 0.5, WEISS, "SmoothPlastic", true)
		lamp.Transparency = 1
		local pl = b.neu("PointLight", "Licht", lamp)
		pl.Color, pl.Range, pl.Brightness, pl.Shadows, pl.Enabled = rgb(216, 224, 232), 48, 0.55, false, true
	end
end
