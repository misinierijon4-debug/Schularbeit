-- Alle Bewegungen der Kunststunde als reine Rechnung aus der Serverzeit. So sehen alle Handys dasselbe,
-- und der Server weiß ohne Nachfragen, wo Roan gerade steht.
local Zahlen = require(script.Parent.Zahlen)
local M = {}
local pi = math.pi

local function weich(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
M.weich = weich

-- Die Sonne: malt sich, löst sich von der Tafel, schwebt ins Zimmer, geht langsam aus. Liefert Ort und Helligkeit 0 bis 1
function M.sonne(t)
	local p = Zahlen.Platz.Sonne
	local von = Vector3.new(p[1], p[2], Zahlen.Tafel.Z + 0.15)
	local nach = Vector3.new(-48, 9.4, 17.5)
	local u = weich((t - 1.2) / 3)
	local ort = von:Lerp(nach, u) + Vector3.new(0, math.sin(u * pi) * 1.2 + math.sin(t * 1.3) * 0.18 * u, 0)
	local hell = weich((t - 0.8) / 2.5) * weich((Zahlen.Dauer.Sonne - t) / 4)
	return ort, hell, 1 + 0.6 * u
end

-- Das Strichmännchen: springt von der Tafel, rennt zum Lehrerpult und tanzt darauf
local LAUF = { { -44.2, 3.4 }, { -45, 7.6 }, { -56.4, 7.4 }, { -57.6, 5.4 } }
M.TANZ = Vector3.new(-59.5, 3.2, 4.6)
function M.strichmann(t)
	local p = Zahlen.Platz.Strichmann
	local tafel = Vector3.new(p[1], p[2] - 1.3, Zahlen.Tafel.Z + 0.2)
	local start = Vector3.new(LAUF[1][1], 0.35, LAUF[1][2])
	if t < 1 then
		return tafel, 0, "Steht"
	elseif t < 1.6 then
		local u = (t - 1) / 0.6
		return tafel:Lerp(start, u) + Vector3.new(0, math.sin(u * pi) * 0.8, 0), 0, "Springt"
	end
	local weg = (t - 1.6) * 9
	for i = 2, #LAUF do
		local a, b = LAUF[i - 1], LAUF[i]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local l = math.sqrt(dx * dx + dz * dz)
		if weg <= l then
			local u = weg / l
			return Vector3.new(a[1] + dx * u, 0.35, a[2] + dz * u), weg, "Rennt"
		end
		weg -= l
	end
	local letzter = Vector3.new(LAUF[#LAUF][1], 0.35, LAUF[#LAUF][2])
	local u = weg / 9 / 0.4
	if u < 1 then
		return letzter:Lerp(M.TANZ, u) + Vector3.new(0, math.sin(u * pi) * 1.2, 0), 0, "Springt"
	end
	return M.TANZ + Vector3.new(0, math.abs(math.sin(t * 5)) * 0.5, 0), 0, "Tanzt"
end
-- Seine zehn Striche in der Ebene, Füße bei 0, 3 hoch
function M.glieder(t, weg, art)
	local b, a = 0.55, 0.5
	local dreh = 0
	if art == "Rennt" then
		b, a = math.sin(weg * 1.5) * 0.9, math.sin(weg * 1.5) * 0.8
	elseif art == "Springt" then
		b, a = 0.9, 2.4
	elseif art == "Tanzt" then
		b, a = 0.35 + 0.2 * math.sin(t * 5), 2.2 + 0.5 * math.sin(t * 10)
		dreh = 0.2 * math.sin(t * 5)
	end
	local hx, hy, sx, sy = 0, 1.1, -math.sin(dreh) * 1, 2.0
	local aus = { { hx, hy, sx, sy } }
	for _, s in { -1, 1 } do
		local w = art == "Rennt" and s * b or s * math.abs(b)
		table.insert(aus, { hx, hy, hx + math.sin(w) * 1.1, hy - math.cos(w) * 1.1 })
		local v = art == "Rennt" and -s * a or s * a
		table.insert(aus, { sx, sy - 0.1, sx + math.sin(v) * 0.9, sy - 0.1 - math.cos(v) * 0.9 })
	end
	local kx, ky = sx - math.sin(dreh) * 0.4, sy + 0.42
	for i = 1, 8 do
		local w, v = i * pi / 4, (i + 1) * pi / 4
		table.insert(aus, {
			kx + 0.42 * math.cos(w),
			ky + 0.42 * math.sin(w),
			kx + 0.42 * math.cos(v),
			ky + 0.42 * math.sin(v),
		})
	end
	return aus
end

-- Roans Wege durch das Zimmer. Die Ecken liegen in den Gängen, er geht nie durch einen Tisch
local R = Zahlen.Roan
local WEGE = {
	{ "Sitz", "Tafel", { { -50.9, 30.4 }, { -50.9, 25.8 }, { -40.8, 25.8 }, { -40.8, 8 } } },
	{ "Sitz", "Tuer", { { -50.9, 30.4 }, { -50.9, 25.8 }, { -41, 25.8 } } },
	{ "Tafel", "Tuer", { { -40.8, 8 }, { -40.8, 24 } } },
	{ "Tuer", "Ecke", { { -40.8, 24 }, { -40.8, 8.2 } } },
}
-- Wohin er schaut, wenn er steht
local BLICK = { Sitz = { 0, -1 }, Tafel = { -0.55, 1 }, Tuer = { -1, 0 }, Ecke = { -1, -0.9 } }
M.LAUF, M.WEGE, M.BLICK = LAUF, WEGE, BLICK -- shared/Nachsitzen/Zimmer.luau passt sie ans echte Zimmer an
M.ORTE = { "Sitz", "Tafel", "Tuer", "Ecke" }
local function punkte(von, nach)
	for _, w in WEGE do
		if w[1] == von and w[2] == nach then
			local p = { R[von] }
			for _, q in w[3] do
				table.insert(p, q)
			end
			table.insert(p, R[nach])
			return p
		elseif w[1] == nach and w[2] == von then
			local p = { R[von] }
			for i = #w[3], 1, -1 do
				table.insert(p, w[3][i])
			end
			table.insert(p, R[nach])
			return p
		end
	end
	return { R[nach] }
end
M.punkte = punkte
-- Liefert Ort (Füße), Blickrichtung, gegangene Strecke und ob er angekommen ist
function M.roan(von, nach, t)
	local p, weg = punkte(von, nach), t * R.Tempo
	local ganz = 0
	for i = 2, #p do
		local a, b = p[i - 1], p[i]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local l = math.sqrt(dx * dx + dz * dz)
		if weg - ganz < l then
			local u = math.max(0, weg - ganz) / l
			return Vector3.new(a[1] + dx * u, 0, a[2] + dz * u), Vector3.new(dx / l, 0, dz / l), weg, false
		end
		ganz += l
	end
	local b = BLICK[nach]
	return Vector3.new(R[nach][1], 0, R[nach][2]), Vector3.new(b[1], 0, b[2]).Unit, ganz, true
end

-- Der Schwamm in der Kreidewelt: erst 2 Sekunden Warnung über der Brücke, dann wischt er von rechts nach links.
-- Liefert Ort oder nil und die Stelle, ab der rechts alles weg ist
function M.wisch(t)
	local k = Zahlen.Kreidewelt
	local links, rechts = k.Loch[1] - 2, k.Loch[2] + 3
	if t < 0 or t > R.Warnung + R.Wischen + 0.6 then
		return nil, t < 0 and math.huge or -math.huge
	end
	if t < R.Warnung then
		local u = weich(t / 0.7)
		local zittern = t > 0.7 and math.sin(t * 22) * 0.18 or 0
		return Vector3.new(rechts + zittern, k.Y + 15 - 7 * u, -1), math.huge
	end
	local u = (t - R.Warnung) / R.Wischen
	if u < 1 then
		local x = rechts + (links - rechts) * u
		return Vector3.new(x, k.Y + 8 - 7.6 * weich(u * 5) + math.sin(u * 12) * 0.3, -1), x
	end
	local v = (u - 1) * R.Wischen / 0.6
	return Vector3.new(links, k.Y + 0.4 + 16 * v, -1), -math.huge
end

return M
