-- Zugezogenes Scherengitter mit Schild „Bald geöffnet“. Kommt nur vor Aufzüge, die in Naechte.luau geschlossen sind.
-- Die unsichtbare Sperre dahinter hält Spieler draußen.
local r = require("@lune/roblox")
local C, rgb = r.CFrame, r.Color3.fromRGB

-- o: x (Mitte), z (Ebene), breit, hoch, farbe, schild { x, y } verschoben gegen die Mitte
return function(h, o)
	local zier, dreh = h.zier, h.dreh
	local x1, x2 = o.x - o.breit / 2, o.x + o.breit / 2
	local farbe = o.farbe or rgb(104, 98, 86)
	local STEIGUNG = 1.15 -- steil wie ein halb gedehntes Gitter
	local weite = o.hoch / STEIGUNG
	local unten = 0.25
	local n = math.ceil((o.breit + weite) / 1.55)
	for _, s in { -1, 1 } do
		for i = 1, n - 1 do
			-- Schräge durch (start, unten), an den Seiten abgeschnitten
			local start = s == 1 and x1 - weite + i * (o.breit + weite) / n or x2 + weite - i * (o.breit + weite) / n
			local a = s == 1 and math.max(start, x1) or math.min(start, x2)
			local ende = start + s * weite
			local b = s == 1 and math.min(ende, x2) or math.max(ende, x1)
			local ya, yb = unten + (a - start) * s * STEIGUNG, unten + (b - start) * s * STEIGUNG
			local lang = math.sqrt((b - a) ^ 2 + (yb - ya) ^ 2)
			if lang > 0.3 then
				local p = zier("Gitterstab", (a + b) / 2, (ya + yb) / 2, o.z + s * 0.05, 0.15, lang, 0.07, farbe)
				dreh(p, 0, 0, -math.atan2(b - a, yb - ya))
				p.CastShadow = false
			end
		end
	end
	for _, y in { unten, o.hoch + unten } do
		zier("Gitterschiene", o.x, y, o.z, o.breit, 0.28, 0.4, rgb(54, 50, 46), "CorrodedMetal")
	end
	for _, x in { x1 + 0.15, o.x, x2 - 0.15 } do
		zier("Gitterpfosten", x, o.hoch / 2 + unten, o.z, 0.26, o.hoch, 0.26, rgb(62, 58, 52), "CorrodedMetal")
	end
	local sperre = h.part("Sperre", o.x, 6, o.z - 0.3, o.breit + 1, 12, 0.8, farbe)
	sperre.Transparency, sperre.CastShadow, sperre.CanQuery = 1, false, false
	-- Emailleschild an zwei Ketten, hängt ein wenig schief
	local sx, sy = o.x + (o.schild and o.schild[1] or 0), o.schild and o.schild[2] or 5.6
	local lage = C.new(sx, sy, o.z + 0.42) * C.Angles(0, 0, 0.045)
	local platte = zier("Baldschild", 0, 0, 0, 5.2, 1.7, 0.14, rgb(206, 194, 164), "Metal")
	platte.CFrame = lage
	local rand = zier("Schildrand", 0, 0, 0, 5.5, 2, 0.1, rgb(96, 30, 22), "CorrodedMetal")
	rand.CFrame = lage * C.new(0, 0, -0.06)
	h.schrift(platte, "BALD GEÖFFNET", "Back", rgb(96, 24, 16))
	for _, i in { -1, 1 } do
		local kette = zier("Schildkette", 0, 0, 0, 0.1, 1.9, 0.1, rgb(40, 38, 36))
		kette.CFrame = lage * C.new(i * 1.9, 1.85, -0.05) * C.Angles(0, 0, -i * 0.2)
	end
end
