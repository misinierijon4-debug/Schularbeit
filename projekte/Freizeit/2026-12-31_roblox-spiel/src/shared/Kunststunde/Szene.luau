-- Die Szene am Ende: Roan malt ruhig an die Tafel. Er malt euch von hinten, genau so, wie ihr gerade steht.
-- Dann malt er sich dahinter. Reine Rechnung: Alle Handys bekommen dieselben Plätze und sehen dasselbe.
-- leute: { x, z, blickX, blickZ }, der Spieler am Ausgang steht vorn in der Liste.
local Zahlen = require(script.Parent.Zahlen)
local Bewegung = require(script.Parent.Bewegung)
local M = {}
local T = Zahlen.Tafel
local V = Vector3.new
local weich = Bewegung.weich

-- Hinter dem ersten Spieler, Blick über die Schulter zur Tafel
function M.auge(leute)
	local p = leute[1] or { -38, 25, 0, -1 }
	local hier = V(p[1], 0, p[2])
	local weg = (V(T.X, 0, T.Z) - hier).Unit
	local ort = hier - weg * 6.2 + weg:Cross(V(0, 1, 0)) * 1.6
	return CFrame.lookAt(V(math.clamp(ort.X, -60.5, -35.5), 7.2, math.clamp(ort.Z, 6, 32.8)), V(T.X, T.Y - 1, T.Z))
end

-- Umriss von hinten: Kopf, Schultern, Arme, Beine. breit < 1, wenn jemand seitlich steht
local function mensch(x, y, h, breit)
	local b = h * 0.17 * breit
	local function p(px, py)
		return { x + px * b, y + py * h }
	end
	local kopf = {}
	for i = 0, 10 do
		local w = -math.pi / 2 + i * 2 * math.pi / 10
		table.insert(kopf, { x + math.cos(w) * h * 0.095, y + h * 0.9 + math.sin(w) * h * 0.1 })
	end
	return {
		kopf,
		{
			p(-0.45, 0.02),
			p(-0.5, 0.42),
			p(-0.8, 0.42),
			p(-1.25, 0.46),
			p(-1.05, 0.76),
			p(-0.4, 0.8),
			p(0.4, 0.8),
			p(1.05, 0.76),
			p(1.25, 0.46),
			p(0.8, 0.42),
			p(0.5, 0.42),
			p(0.45, 0.02),
		},
		{ p(-0.45, 0.02), p(-0.06, 0.02), p(0, 0.38), p(0.06, 0.02), p(0.45, 0.02) },
	}
end
-- Er selbst: lang, dünn, eckiger Kopf, die Arme nach vorn um euch herum
local function lehrer(x, y, h)
	local b = h * 0.12
	local function p(px, py)
		return { x + px * b, y + py * h }
	end
	return {
		{ p(-0.95, 0.84), p(-0.95, 1), p(0.95, 1), p(0.95, 0.84), p(-0.95, 0.84) },
		{ p(-0.5, 0), p(-0.7, 0.4), p(-1.3, 0.74), p(-0.3, 0.8), p(0.3, 0.8), p(1.3, 0.74), p(0.7, 0.4), p(0.5, 0) },
		{ p(-1.3, 0.74), p(-2.3, 0.56), p(-1.6, 0.4), p(-1.3, 0.34) },
		{ p(1.3, 0.74), p(2.3, 0.56), p(1.6, 0.4), p(1.3, 0.34) },
		{ p(-0.5, 0.95), p(-0.42, 0.93) },
		{ p(0.42, 0.93), p(0.5, 0.95) },
		{ p(-0.6, 0.895), p(-0.3, 0.872), p(0.3, 0.872), p(0.6, 0.895) },
		{ p(-0.5, 1), p(-0.3, 1.05), p(0.1, 1), p(0.4, 1.04), p(0.7, 1) },
	}
end

M.MITTE = { -1.2, 0 } -- Platz der Zeichnung auf der Tafel, rechts daneben steht er
-- Linien auf der Tafel (Mitte 0/0, y nach oben): erst die Leute, dann er
function M.zeichnung(leute)
	local auge = M.auge(leute)
	local bilder = {}
	for i, p in leute do
		local ort = auge:PointToObjectSpace(V(p[1], 0, p[2]))
		local tief = math.max(-ort.Z, 1.5)
		local zumAuge = (V(auge.X, 0, auge.Z) - V(p[1], 0, p[2])).Unit
		local von = math.abs(V(p[3], 0, p[4]):Dot(zumAuge))
		-- So groß und so weit seitlich, wie man sie vom Platz der Kamera aus sieht
		bilder[i] = {
			x = ort.X / tief * 4,
			y = ort.Y / tief * 4,
			h = 5.2 / tief * 4,
			breit = 0.55 + 0.45 * von,
		}
	end
	local vorn = bilder[1] or { x = 0, y = -2, h = 2.6, breit = 1 }
	local k = 2.9 / vorn.h -- der vordere ist 2,9 hoch, alle anderen im selben Maßstab
	local euch, ihn = {}, {}
	for i, b in bilder do
		local h = math.clamp(b.h * k, 0.7, 2.9)
		local x = math.clamp(M.MITTE[1] + (b.x - vorn.x) * k, -4.9, 2.2)
		local y = math.clamp(-2.25 + (b.y - vorn.y) * k, -2.25, 2.2 - h)
		if i > 1 and math.abs(x - M.MITTE[1]) < 1.1 then -- nicht übereinander
			x = M.MITTE[1] + (x < M.MITTE[1] and -1.4 or 1.4)
		end
		for _, s in mensch(x, y, h, b.breit) do
			table.insert(euch, s)
		end
	end
	for _, s in lehrer(M.MITTE[1], -2.25, 4.45) do
		table.insert(ihn, s)
	end
	return euch, ihn
end

-- Ein Bild des Films. Liefert Kamera, Licht (Ort und Ziel), Winkel, wie viel schon gemalt ist, Roans Platz und Haltung, Schwarz, Text
function M.bild(t, kurz, leute)
	local z = { schwarz = 0, euch = 1, ihn = 1, winkel = 60 }
	local schnitt = kurz and 1.7 or 6.1
	local dauer = kurz and Zahlen.Film.Kurz or Zahlen.Film.Lang
	local auge = M.auge(leute)
	local nah = CFrame.lookAt(V(T.X - 2, T.Y + 0.4, T.Z + 9), V(T.X - 0.2, T.Y - 0.1, T.Z))
	if t < schnitt then
		if kurz then
			z.kamera = nah
			z.euch, z.ihn = math.clamp(t / 0.9, 0, 1), math.clamp((t - 0.9) / 0.6, 0, 1)
		else
			z.kamera = auge:Lerp(nah, weich((t - 1.2) / 3.4))
			z.winkel = 60 - 8 * weich((t - 1.2) / 3.4)
			z.euch, z.ihn = math.clamp((t - 0.5) / 3.6, 0, 1), math.clamp((t - 4.3) / 1.5, 0, 1)
			z.text = t < 4.2 and (#leute > 1 and "Er malt euch." or "Er malt dich.") or "Und dann malt er sich."
		end
		-- Die Lampe des vorderen Spielers leuchtet zur Tafel
		local p = leute[1] or { -38, 25, 0, -1 }
		local hier = V(p[1], 5.6, p[2])
		local ziel = V(T.X, T.Y - 0.6, T.Z)
		local vor = kurz and nah.Position + V(0, 1, 0) or hier + (ziel - hier).Unit * 2
		z.licht = { vor, ziel }
		z.roan = { ort = V(-44.3, 0.3, 4.2), blick = V(-0.45, 0, -1).Unit, haltung = "Malt" }
		z.schwarz = 1 - math.clamp(t / 0.35, 0, 1)
	else
		-- Umschnitt: ihr von vorn, und er steht wirklich hinter euch
		local p = leute[1] or { -38, 25, 0, -1 }
		local hier = V(p[1], 0, p[2])
		local weg = (V(T.X, 0, T.Z) - hier).Unit
		local da = hier - weg * 3.1
		da = V(math.clamp(da.X, -59.5, -36), 0, math.clamp(da.Z, 4, 31.5))
		local u = weich((t - schnitt) / (dauer - schnitt))
		local kam = hier + weg * (9.5 - 1.4 * u)
		z.kamera = CFrame.lookAt(
			V(math.clamp(kam.X, -60, -36), 4.2, math.clamp(kam.Z, 3, 31)),
			V(hier.X, 5.4 + 0.5 * u, hier.Z)
		)
		z.winkel = 56
		z.licht = { z.kamera.Position - V(0, 1.8, 0), V(hier.X, 6, hier.Z) } -- von unten
		z.roan = { ort = da, blick = (hier - da).Magnitude > 0.1 and (hier - da).Unit or weg, haltung = "Dahinter" }
		z.schwarz = math.clamp((t - (dauer - 0.45)) / 0.4, 0, 1)
	end
	return z
end

return M
