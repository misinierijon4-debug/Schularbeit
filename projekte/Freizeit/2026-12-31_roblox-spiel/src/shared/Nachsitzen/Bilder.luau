-- Die Bilder im endlosen Flur. Richtige sind vollständig, bei falschen hat Roan etwas weggewischt.
-- Reine Rechnung: gleiche Eingabe, gleiches Bild.
local Strich = require(script.Parent.Parent.Kunststunde.Kreidestrich)
local Formen = require(script.Parent.Parent.Kunststunde.Formen)
local M = { ARTEN = Formen.ARTEN, FEHLER = 2 }

-- Schneidet aus jeder Linie den Teil weg, der in einem Kasten { x1, y1, x2, y2 } liegt (Anteile der Form, y nach unten)
local KASTEN = {
	Sonne = { { 0.5, -0.1, 1.1, 0.34 }, { -0.1, 0.6, 0.55, 1.1 } }, -- Strahlen fehlen an einer Seite
	Tuer = { { -0.1, 0.06, 0.1, 1.1 }, { 0.1, -0.1, 0.55, 0.1 } }, -- linke Seite, oberer Balken
	Strichmann = { { 0.54, 0.3, 1, 0.58 }, { 0, 0.7, 0.48, 1.1 } }, -- ein Arm, ein Bein
	Bruecke = { { 0.2, 0.03, 0.8, 0.5 }, { 0.34, -0.1, 0.7, 0.03 } }, -- der Bogen, ein Stück Fahrbahn
}
local function drin(k, x, y)
	return x > k[1] and x < k[3] and y > k[2] and y < k[4]
end
-- hoch/breit: so groß soll es höchstens werden. fehler: nil oder 1 bis FEHLER. gespiegelt: nur zur Abwechslung
function M.linien(art, hoch, breit, fehler, gespiegelt)
	local sauber = Formen.sauber[art]
	local x1, y1, x2, y2 = Formen.kasten(sauber)
	local k = math.min(hoch / (y2 - y1), breit / (x2 - x1))
	local kasten = fehler and KASTEN[art][fehler]
	local aus = {}
	for _, s in sauber do
		local teil = nil
		local function punkt(x, y)
			return { (x - (x1 + x2) / 2) * k * (gespiegelt and -1 or 1), -(y - (y1 + y2) / 2) * k }
		end
		if not kasten then
			teil = {}
			for _, p in s do
				table.insert(teil, punkt(p[1], p[2]))
			end
			table.insert(aus, teil)
			continue
		end
		-- In kleinen Schritten entlanggehen und im Kasten absetzen
		for i = 2, #s do
			local a, b = s[i - 1], s[i]
			for j = 0, 10 do
				local u = j / 10
				local x, y = a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u
				if drin(kasten, x, y) then
					teil = nil
				elseif not teil then
					teil = { punkt(x, y) }
					table.insert(aus, teil)
				elseif j == 10 then
					table.insert(teil, punkt(x, y))
				elseif j > 0 then
					-- Nur das Ende einer geraden Strecke merken, damit nicht hunderte Teile entstehen
					local n = u + 0.1
					if drin(kasten, a[1] + (b[1] - a[1]) * n, a[2] + (b[2] - a[2]) * n) then
						table.insert(teil, punkt(x, y))
					end
				end
			end
		end
	end
	local fertig = {}
	for _, t in aus do
		if #t >= 2 then
			table.insert(fertig, t)
		end
	end
	return fertig
end
M.WEISS, M.ROT = Strich.WEISS, Strich.ROT

return M
