-- Erweitert die Formerkennung aus Kunststunde (Sonne, Tuer, Strichmann, Bruecke)
-- um die drei weiteren Nachsitzen-Formen (Leiter, Schluessel, Auge) sowie die
-- zwei Mund-Hälften für das Ende (Hoch / Runter).
-- Läuft auf dem Server: prüft Punktzahl (<= 64) und liefert nur saubere Formnamen zurück.
local Kunststunde = script.Parent.Parent:WaitForChild("Kunststunde")
local BasisErkennen = require(Kunststunde:WaitForChild("Erkennen"))
local Formen = require(Kunststunde:WaitForChild("Formen"))
local Stift = require(Kunststunde:WaitForChild("Stift"))

local M = {
	MAX_PUNKTE = 64,
	ALLE_FORMEN = { "Sonne", "Tuer", "Strichmann", "Bruecke", "Leiter", "Schluessel", "Auge" },
	EXTRA_FORMEN = { "Leiter", "Schluessel", "Auge" },
	GRENZE_EXTRA = {
		Leiter = 0.115,
		Schluessel = 0.115,
		Auge = 0.115,
	},
	HILFE_GRENZE = 0.165,
}

local N = 32

-- Hilfsfunktionen für Vorlagen-Geometrie
local function linie(x1: number, y1: number, x2: number, y2: number, schritte: number?)
	local k = schritte or 8
	local s = {}
	for i = 0, k do
		local u = i / k
		table.insert(s, { x1 + (x2 - x1) * u, y1 + (y2 - y1) * u })
	end
	return s
end

local function kreis(cx: number, cy: number, rx: number, ry: number, schritte: number?)
	local k = schritte or 16
	local s = {}
	for i = 0, k do
		local w = (i / k) * math.pi * 2
		table.insert(s, { cx + math.cos(w) * rx, cy + math.sin(w) * ry })
	end
	return s
end

local function bogen(cx: number, cy: number, rx: number, ry: number, w1: number, w2: number, schritte: number?)
	local k = schritte or 12
	local s = {}
	for i = 0, k do
		local w = w1 + (w2 - w1) * (i / k)
		table.insert(s, { cx + math.cos(w) * rx, cy + math.sin(w) * ry })
	end
	return s
end

-- Saubere Vorlagen für die 3 neuen Formen (Leiter, Schluessel, Auge)
M.VORLAGEN_EXTRA = {
	Leiter = {
		-- Zwei Holme + drei Sprossen
		{
			linie(0.3, 0.1, 0.3, 0.9, 8),
			linie(0.7, 0.1, 0.7, 0.9, 8),
			linie(0.3, 0.3, 0.7, 0.3, 5),
			linie(0.3, 0.5, 0.7, 0.5, 5),
			linie(0.3, 0.7, 0.7, 0.7, 5),
		},
		-- Zwei Holme + vier Sprossen
		{
			linie(0.32, 0.1, 0.32, 0.9, 8),
			linie(0.68, 0.1, 0.68, 0.9, 8),
			linie(0.32, 0.25, 0.68, 0.25, 4),
			linie(0.32, 0.45, 0.68, 0.45, 4),
			linie(0.32, 0.65, 0.68, 0.65, 4),
			linie(0.32, 0.8, 0.68, 0.8, 4),
		},
	},
	Schluessel = {
		-- Ring links + langer Schaft nach rechts + zwei Zacken nach unten
		{
			kreis(0.24, 0.5, 0.15, 0.15, 14),
			linie(0.39, 0.5, 0.88, 0.5, 8),
			linie(0.72, 0.5, 0.72, 0.66, 4),
			linie(0.84, 0.5, 0.84, 0.66, 4),
		},
		-- Ring oben + Schaft nach unten + zwei Zacken rechts
		{
			kreis(0.5, 0.24, 0.15, 0.15, 14),
			linie(0.5, 0.39, 0.5, 0.88, 8),
			linie(0.5, 0.72, 0.66, 0.72, 4),
			linie(0.5, 0.84, 0.66, 0.84, 4),
		},
	},
	Auge = {
		-- Oberbogen + Unterbogen (Mandelform) + Pupille in der Mitte
		{
			bogen(0.5, 0.62, 0.4, 0.28, -math.pi * 0.85, -math.pi * 0.15, 10),
			bogen(0.5, 0.38, 0.4, 0.28, math.pi * 0.15, math.pi * 0.85, 10),
			kreis(0.5, 0.5, 0.11, 0.11, 12),
		},
		-- Flaches Oval + kleiner Pupillenkreis
		{
			kreis(0.5, 0.5, 0.4, 0.2, 16),
			kreis(0.5, 0.5, 0.1, 0.1, 10),
		},
	},
}

local function wolke(striche)
	local gesamt = 0
	for _, s in striche do
		gesamt += Stift.laenge(s)
	end
	if gesamt <= 0 then
		return nil
	end
	local punkte = {}
	local schritt, rest = gesamt / N, gesamt / N / 2
	for _, s in striche do
		for i = 2, #s do
			local a, b = s[i - 1], s[i]
			local l = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			local weg = rest
			while weg <= l and #punkte < N do
				local u = weg / l
				table.insert(punkte, { a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u })
				weg += schritt
			end
			rest = weg - l
		end
	end
	while #punkte < N do
		table.insert(punkte, table.clone(punkte[#punkte]))
	end
	local x1, y1, x2, y2 = Formen.kasten(striche)
	local k = 1 / math.max(x2 - x1, y2 - y1, 1e-6)
	local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
	for _, p in punkte do
		p[1], p[2] = (p[1] - mx) * k, (p[2] - my) * k
	end
	return punkte
end

local function zuordnen(a, b, start, grenze)
	local frei, n, summe = table.create(N), N, 0
	for i = 1, N do
		frei[i] = i
	end
	local i = start
	for schritt = 0, N - 1 do
		local p, bestes, platz = a[i], math.huge, 1
		local px, py = p[1], p[2]
		for k = 1, n do
			local q = b[frei[k]]
			local dx, dy = px - q[1], py - q[2]
			local d = dx * dx + dy * dy
			if d < bestes then
				bestes, platz = d, k
			end
		end
		frei[platz] = frei[n]
		n -= 1
		summe += (1 - schritt / N) * math.sqrt(bestes)
		if summe >= grenze then
			return grenze
		end
		i = i % N + 1
	end
	return summe
end

local GEWICHT = (N + 1) / 2
local function abstand(a, b, grenze)
	local bestes = grenze * GEWICHT
	for start = 1, N, 7 do
		bestes = math.min(bestes, zuordnen(a, b, start, bestes), zuordnen(b, a, start, bestes))
	end
	return bestes / GEWICHT
end

local extraWolken
local function holeExtraWolken()
	if not extraWolken then
		extraWolken = {}
		for _, art in M.EXTRA_FORMEN do
			extraWolken[art] = {}
			for _, v in M.VORLAGEN_EXTRA[art] do
				table.insert(extraWolken[art], wolke(v))
			end
		end
	end
	return extraWolken
end

-- Prüft Rohdaten vom Handy (höchstens 64 Punkte, endliche Koordinaten in [0..1])
function M.pruefeStriche(striche: any): (boolean, number)
	if type(striche) ~= "table" or #striche == 0 or #striche > 12 then
		return false, 0
	end
	local punkte = 0
	for _, s in striche do
		if type(s) ~= "table" or #s < 2 then
			return false, 0
		end
		for _, p in s do
			if type(p) ~= "table" or type(p[1]) ~= "number" or type(p[2]) ~= "number" then
				return false, 0
			end
			if p[1] ~= p[1] or p[2] ~= p[2] or p[1] < -0.2 or p[1] > 1.2 or p[2] < -0.2 or p[2] > 1.2 then
				return false, 0
			end
			punkte += 1
			if punkte > M.MAX_PUNKTE then
				return false, punkte
			end
		end
	end
	return true, punkte
end

-- Erkennt alle 7 Formen (nutzt Kunststunde/Erkennen für die 4 Grundformen + eigene Vorlagen für Leiter/Schluessel/Auge).
function M.erkenne(striche: any, hilfe: string?): string?
	local ok = M.pruefeStriche(striche)
	if not ok then
		return nil
	end

	-- 1. Erst die 4 Grundformen + deren Werte aus Kunststunde/Erkennen holen
	local basisWerte = BasisErkennen.werte(striche)
	local w = wolke(striche)
	if not basisWerte or not w then
		return nil
	end

	local alleWerte: { [string]: number } = table.clone(basisWerte)
	for art, liste in holeExtraWolken() do
		local bestes = 0.4
		for _, v in liste do
			bestes = math.min(bestes, abstand(w, v, bestes))
		end
		alleWerte[art] = bestes
	end

	-- 2. Blasse Nachfahr-Hilfe nach 2 Fehlversuchen (besonders großzügig)
	if hilfe and alleWerte[hilfe] then
		local grenze = M.GRENZE_EXTRA[hilfe] and M.HILFE_GRENZE or BasisErkennen.HILFE
		if alleWerte[hilfe] <= grenze then
			return hilfe
		end
	end

	-- 3. Wenn eine der 3 neuen Formen deutlich am besten passt, diese wählen
	local besteArt, besterWert, zweiterWert = nil, math.huge, math.huge
	for _, art in M.ALLE_FORMEN do
		local wert = alleWerte[art] or math.huge
		if wert < besterWert then
			besteArt, besterWert, zweiterWert = art, wert, besterWert
		elseif wert < zweiterWert then
			zweiterWert = wert
		end
	end

	if besteArt and M.GRENZE_EXTRA[besteArt] then
		local x1, y1, x2, y2 = Formen.kasten(striche)
		local breit, hoch = x2 - x1, y2 - y1
		-- Kleine Form-Plausibilität gegen Verwechslungen
		local extraPasst = true
		if besteArt == "Leiter" then
			extraPasst = #striche >= 4 and hoch > breit * 0.9
		elseif besteArt == "Auge" then
			extraPasst = breit > hoch * 1.15 and #striche >= 2
		elseif besteArt == "Schluessel" then
			extraPasst = #striche >= 2
		end
		if extraPasst and besterWert <= M.GRENZE_EXTRA[besteArt] and (zweiterWert - besterWert) >= 0.006 then
			return besteArt
		end
	end

	-- 4. Sonst direkt den bewährten Erkenner aus Kunststunde fragen
	local basisTreffer = BasisErkennen.erkenne(striche, hilfe)
	return basisTreffer
end

-- Erkennt für das Ende, ob die gezeichnete Mundhälfte nach oben („Hoch“) oder nach unten („Runter“) gebogen ist.
-- In Bildschirm-Koordinaten ist Y=0 oben, Y=1 unten: ein Lächeln liegt in der Mitte tiefer (größeres Y) als außen.
function M.erkenneMund(striche: any): string?
	local ok = M.pruefeStriche(striche)
	if not ok then
		return nil
	end
	local s = striche[1]
	if #s < 3 then
		return nil
	end
	local anfangY = s[1][2]
	local endeY = s[#s][2]
	local randMitteY = (anfangY + endeY) * 0.5
	local mitteY = 0
	local anzahl = 0
	for i = 2, #s - 1 do
		mitteY += s[i][2]
		anzahl += 1
	end
	mitteY = mitteY / math.max(1, anzahl)
	local krumm = mitteY - randMitteY
	if krumm > 0.04 then
		return "Hoch" -- Lächeln (Bogen nach unten in Y = Mundwinkel nach oben)
	elseif krumm < -0.04 then
		return "Runter" -- Traurig (Bogen nach oben in Y = Mundwinkel nach unten)
	end
	return nil
end

return M
