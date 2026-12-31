-- Hilfe für tests/anbau.luau: Gelände mit Höhen. Jede Spalte (1 Stud) kennt alle festen Teile von unten bis oben,
-- auch schräge Rampen und Keile. So lassen sich Wege über mehrere Stockwerke prüfen.
local M = {}
local STUFE = 1.3 -- so hoch steigt eine Figur ohne Sprung

-- Senkrechter Schnitt durch ein Teil bei x/z: Unter- und Oberkante oder nil
local function schnitt(t, x, z, rand)
	local lo, hi = -math.huge, math.huge
	for i = 1, 3 do
		local achse, halb = t.achsen[i], t.halb[i]
		if math.abs(achse.Y) < 0.7 then
			halb += rand
		end
		local d = achse.X * (x - t.x) + achse.Z * (z - t.z)
		if math.abs(achse.Y) < 1e-6 then
			if math.abs(d) > halb then
				return nil
			end
		else
			local a, b = (-halb - d) / achse.Y, (halb - d) / achse.Y
			lo, hi = math.max(lo, math.min(a, b)), math.min(hi, math.max(a, b))
		end
	end
	if lo > hi then
		return nil
	end
	lo += t.y
	hi += t.y
	if t.keil then
		-- Schräge steigt von der Vorderseite (-Z) zur Rückseite (+Z)
		local vor = t.achsen[3].X * (x - t.x) + t.achsen[3].Z * (z - t.z)
		local anteil = math.clamp((vor + t.halb[3]) / (2 * t.halb[3]), 0, 1)
		hi = t.y - t.halb[2] + 2 * t.halb[2] * anteil
	end
	return lo, hi
end
M.schnitt = schnitt

function M.teile(map, ohne)
	local liste = {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide and not (ohne and ohne[p.Name]) then
			local c, s = p.CFrame, p.Size / 2
			local t = {
				teil = p,
				keil = p.ClassName == "WedgePart",
				x = c.Position.X,
				y = c.Position.Y,
				z = c.Position.Z,
				halb = { s.X, s.Y, s.Z },
				achsen = { c.XVector, c.YVector, c.ZVector },
			}
			local function weite(f)
				return math.abs(t.achsen[1][f]) * s.X + math.abs(t.achsen[2][f]) * s.Y + math.abs(t.achsen[3][f]) * s.Z
			end
			t.wx, t.wy, t.wz = weite("X"), weite("Y"), weite("Z")
			table.insert(liste, t)
		end
	end
	return liste
end
local function key(x, z)
	return x * 1000 + z
end
M.key = key

-- Böden und Hindernisse je Spalte, einmal berechnet für eine Figur mit diesem Radius
function M.spalten(teile, radius)
	local boden, koerper = {}, {}
	for _, t in teile do
		for x = math.ceil(t.x - t.wx - radius), math.floor(t.x + t.wx + radius) do
			for z = math.ceil(t.z - t.wz - radius), math.floor(t.z + t.wz + radius) do
				local k = key(x, z)
				local _, oben = schnitt(t, x, z, 0)
				if oben then
					boden[k] = boden[k] or {}
					table.insert(boden[k], oben)
				end
				local lo, hi = schnitt(t, x, z, radius)
				if lo then
					koerper[k] = koerper[k] or {}
					table.insert(koerper[k], { lo, hi, t.teil })
				end
			end
		end
	end
	return { boden = boden, koerper = koerper }
end

-- Alle Stellen, die eine Figur dieser Höhe vom Start aus zu Fuß erreicht.
-- `zu` sperrt zusätzlich eine Tür: { x1, x2, z1, z2, Boden }
function M.laufen(spalten, start, hoehe, zu)
	local boden, koerper = spalten.boden, spalten.koerper
	local gesehen, imWeg = {}, {}
	local function stehen(x, z, y)
		local k = key(x, z)
		if zu and x >= zu[1] and x <= zu[2] and z >= zu[3] and z <= zu[4] and math.abs(y - zu[5]) < 5 then
			return nil
		end
		local hoch
		for _, o in boden[k] or {} do
			if math.abs(o - y) <= STUFE and (not hoch or o > hoch) then
				hoch = o
			end
		end
		if not hoch then
			return nil
		end
		for _, v in koerper[k] or {} do
			if v[2] > hoch + STUFE and v[1] < hoch + hoehe then
				imWeg[k] = v[3]
				return nil
			end
		end
		return hoch
	end
	local liste, i = { { math.round(start.X), math.round(start.Z), start.Y } }, 1
	while i <= #liste do
		local x, z, vorher = table.unpack(liste[i])
		i += 1
		local y = stehen(x, z, vorher)
		local k = key(x, z)
		if y then
			local stock = math.round(y / 2)
			gesehen[k] = gesehen[k] or {}
			if not gesehen[k][stock] then
				gesehen[k][stock] = y
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					table.insert(liste, { x + d[1], z + d[2], y })
				end
			end
		end
	end
	local api = { gesehen = gesehen, imWeg = imWeg }
	-- Höhe des Bodens, falls die Stelle erreichbar ist
	function api.bei(x, z, y, spiel)
		for _, h in gesehen[key(math.round(x), math.round(z))] or {} do
			if math.abs(h - y) <= (spiel or 2) then
				return h
			end
		end
		return nil
	end
	return api
end

-- Füllt den Innenraum mit Luft (Würfel von 1 Stud). Gibt die erste Stelle zurück, an der sie nach außen kommt
function M.leck(teile, start, von, bis)
	local nx, ny, nz = bis.X - von.X + 1, bis.Y - von.Y + 1, bis.Z - von.Z + 1
	local voll = buffer.create(nx * ny * nz)
	local function index(x, y, z)
		return ((x - von.X) * ny + (y - von.Y)) * nz + (z - von.Z)
	end
	for _, t in teile do
		for x = math.max(von.X, math.ceil(t.x - t.wx)), math.min(bis.X, math.floor(t.x + t.wx)) do
			for z = math.max(von.Z, math.ceil(t.z - t.wz)), math.min(bis.Z, math.floor(t.z + t.wz)) do
				local lo, hi = schnitt(t, x, z, 0.01)
				if lo then
					for y = math.max(von.Y, math.ceil(lo - 0.51)), math.min(bis.Y, math.floor(hi - 0.49)) do
						buffer.writeu8(voll, index(x, y, z), 1)
					end
				end
			end
		end
	end
	local sx, sy, sz = start.X, start.Y, start.Z
	local stapel = { sx, sy, sz }
	local herkunft = {}
	local luft = 0
	local n = 3
	buffer.writeu8(voll, index(sx, sy, sz), 1)
	while n > 0 do
		local x, y, z = stapel[n - 2], stapel[n - 1], stapel[n]
		n -= 3
		luft += 1
		for _, d in { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } } do
			local a, h, c = x + d[1], y + d[2], z + d[3]
			if a < von.X or a > bis.X or h < von.Y or h > bis.Y or c < von.Z or c > bis.Z then
				local spur = {}
				local k = index(x, y, z)
				while k and #spur < 40 do
					local rest = k % nz
					local yy = (k - rest) / nz % ny
					table.insert(spur, `{(k - rest - yy * nz) / nz / ny + von.X}/{yy + von.Y}/{rest + von.Z}`)
					for _ = 1, 4 do
						k = k and herkunft[k]
					end
				end
				return table.concat(spur, " < "), luft
			end
			local k = index(a, h, c)
			if buffer.readu8(voll, k) == 0 then
				buffer.writeu8(voll, k, 1)
				herkunft[k] = index(x, y, z)
				stapel[n + 1], stapel[n + 2], stapel[n + 3] = a, h, c
				n += 3
			end
		end
	end
	return nil, luft
end

-- Wie drinnen() in Runde.luau: Über jeder erreichten Stelle muss eine Decke sein (90 Studs), darunter ein Boden (60).
-- Ohne beides setzt das Spiel den Spieler an den Start zurück. Gibt Fehlertexte und die Zahl der Proben zurück.
function M.huelle(teile, gesehen, gilt)
	local fach = {}
	for _, t in teile do
		for x = math.floor(t.x - t.wx), math.floor(t.x + t.wx) do
			for z = math.floor(t.z - t.wz), math.floor(t.z + t.wz) do
				local k = key(x, z)
				fach[k] = fach[k] or {}
				table.insert(fach[k], t)
			end
		end
	end
	local fehler, proben = {}, 0
	for k, stellen in gesehen do
		local x = math.round(k / 1000)
		local z = k - x * 1000
		for _, y in stellen do
			if not gilt(x, z) then
				continue
			end
			-- Mehrere Punkte je Feld, damit auch schmale Schlitze auffallen
			for _, d in { { 0.02, 0.03 }, { 0.51, 0.02 }, { 0.03, 0.52 }, { 0.53, 0.51 } } do
				local px, pz, mitte = x + d[1], z + d[2], y + 3
				local oben, unten = false, false
				for _, t in fach[key(x, z)] or {} do
					local lo, hi = schnitt(t, px, pz, 0)
					if lo then
						oben = oben or lo > mitte and lo < mitte + 90
						unten = unten or hi < mitte and hi > mitte - 60
					end
				end
				proben += 1
				if not (oben and unten) then
					table.insert(fehler, `{px}/{y}/{pz}: {oben and "kein Boden" or "keine Decke"}`)
				end
			end
		end
	end
	return fehler, proben
end
return M
