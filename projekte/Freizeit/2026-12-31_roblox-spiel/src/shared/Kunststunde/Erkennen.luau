-- Erkennt gemalte Formen. Die Zeichnung wird zu einer Punktwolke, die mit den Vorlagen verglichen wird:
-- Wie weit muss man die Punkte schieben, bis die Vorlage daraus wird? Dadurch sind Größe, Lage, Richtung und
-- Reihenfolge der Striche egal. Verfahren: Punktwolken-Vergleich nach Vatavu, Anthony und Wobbrock („$P“, 2012),
-- hier selbst geschrieben und in beide Richtungen gemessen. Läuft auf dem Server.
local Formen = require(script.Parent.Formen)
local Stift = require(script.Parent.Stift)
local M = {
	-- schlechter passt nicht. Flache Dinge (ein Strich, ein Zickzack) ähneln der Brücke, deshalb ist sie strenger
	GRENZE = { Sonne = 0.105, Tuer = 0.1, Strichmann = 0.1, Bruecke = 0.075 },
	TINTE = { Sonne = 2.1, Tuer = 2, Strichmann = 1.8, Bruecke = 1.9 }, -- so viel Strich je Größe ist mindestens nötig
	EINZUG = 0.075, -- Sonne aus weniger als vier Strichen
	HILFE = 0.15, -- beim Nachfahren der blassen Form
	VORSPRUNG = 0.008, -- so viel besser als die zweitbeste Form
}
local N = 32

local function wolke(striche)
	local gesamt = 0
	for _, s in striche do
		gesamt += Stift.laenge(s)
	end
	local punkte = {}
	if gesamt <= 0 then
		return nil
	end
	-- Ein Punkt alle gesamt/N, über alle Striche hinweg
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

-- Ordnet jedem Punkt aus a den nächsten freien aus b zu, beginnend bei start. Bricht ab, wenn es zu teuer wird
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
		-- Die ersten Punkte durften frei wählen, sie zählen deshalb mehr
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

local fertig
local function vorlagen()
	if not fertig then
		fertig = {}
		for _, art in Formen.ARTEN do
			fertig[art] = {}
			for _, v in Formen.vorlagen[art] do
				table.insert(fertig[art], (wolke(v)))
			end
		end
	end
	return fertig
end

-- Liefert für jede Form, wie weit die Zeichnung entfernt ist (kleiner ist besser)
function M.werte(striche)
	local w, aus = wolke(striche), {}
	if not w then
		return nil
	end
	for art, liste in vorlagen() do
		local bestes = 0.4
		for _, v in liste do
			bestes = math.min(bestes, abstand(w, v, bestes))
		end
		aus[art] = bestes
	end
	return aus
end

-- Was die Punktwolke nicht sieht: Eine Sonne hat Strahlen, also mehrere Striche. Eine Tür ist höher als breit
local function passt(art, wert, striche)
	local l = 0
	for _, s in striche do
		l += Stift.laenge(s)
	end
	local x1, y1, x2, y2 = Formen.kasten(striche)
	local breit, hoch = x2 - x1, y2 - y1
	if l / math.max(breit, hoch, 1e-6) < M.TINTE[art] then
		return false
	elseif art == "Sonne" and #striche < 4 then
		return wert <= M.EINZUG
	elseif art == "Tuer" then
		return breit < hoch * 0.86
	end
	return true
end

-- hilfe: Form, die gerade blass zum Nachfahren zu sehen ist. Dann reicht es schon, sie ungefähr zu treffen.
function M.erkenne(striche, hilfe)
	local werte = M.werte(striche)
	if not werte then
		return nil
	end
	if hilfe and werte[hilfe] and werte[hilfe] <= M.HILFE then
		return hilfe, werte
	end
	local beste, wert, zweiter = nil, math.huge, math.huge
	for _, art in Formen.ARTEN do
		local w = werte[art]
		if w < wert then
			beste, wert, zweiter = art, w, wert
		elseif w < zweiter then
			zweiter = w
		end
	end
	if wert > M.GRENZE[beste] or not passt(beste, wert, striche) or zweiter - wert < M.VORSPRUNG then
		return nil, werte
	end
	return beste, werte
end

return M
