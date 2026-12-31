-- Bodenraster mit 3 Studs Breite. Eine Suche deckt alle Räume und alle möglichen Fundorte ab.
local M = {}
local function key(x, z)
	return math.round(x) * 1000 + math.round(z)
end
-- Der Anbau hat mehrere Stockwerke und hängt am Empfang, den kein Rolltor versperrt.
-- Er bleibt also immer erreichbar, geprüft werden nur die alten Räume.
local function imAnbau(p, map)
	while p.Parent ~= map do
		p = p.Parent
	end
	return p:GetAttribute("Anbau") == true
end
local function box(set, x, z, w, d)
	for a = math.ceil(x - w / 2 - 1.49), math.floor(x + w / 2 + 1.49) do
		for b = math.ceil(z - d / 2 - 1.49), math.floor(z + d / 2 + 1.49) do
			set[key(a, b)] = true
		end
	end
end
function M.raster(map)
	local walls, goals = {}, {}
	local start
	for _, p in map:GetDescendants() do
		if not p:IsA("BasePart") or imAnbau(p, map) then
			continue
		end
		local cf = p.CFrame
		local pos = cf.Position
		local x, z = pos.X, pos.Z
		local size = p.Size
		local function span(a, b, c)
			return math.abs(a) * size.X + math.abs(b) * size.Y + math.abs(c) * size.Z
		end
		local _, _, _, a, b, c, d, e, f, g, h, i = cf:GetComponents()
		local height = span(d, e, f)
		if p.CanCollide and pos.Y + height / 2 > 0.01 and pos.Y - height / 2 < 5.5 then
			box(walls, x, z, span(a, b, c), span(g, h, i))
		end
		if p:HasTag("SpielerStart") then
			start = key(x, z)
		elseif p:HasTag("Versteck") then
			z += 4.5
		elseif p:HasTag("Taschenlampe") then
			z += 4
		elseif p:HasTag("Sicherungskasten") then
			x -= 5
		elseif p:HasTag("Schluessel") then
			x += 4
		elseif p:HasTag("Ausgang") then
			z -= 4
		elseif not (p:HasTag("MonsterWeg") or p:HasTag("ZutatPlatz") or p:HasTag("SicherungPlatz")) then
			continue
		end
		table.insert(goals, key(x, z))
	end
	for _, x in { -19, 19 } do
		table.insert(goals, key(x, -76))
	end
	return function(tueren, extra)
		local blocked = table.clone(walls)
		for _, v in tueren do
			box(blocked, v[1], v[2], v[3] and 1 or 8, v[3] and 8 or 1)
		end
		for _, v in extra or {} do
			box(blocked, table.unpack(v))
		end
		if not start or blocked[start] then
			return false
		end
		local seen = { [start] = true }
		local queue = { start }
		local j = 1
		local offsets = { 1, -1, 1000, -1000 }
		while j <= #queue do
			local id = queue[j]
			j += 1
			for _, o in offsets do
				local k = id + o
				if seen[k] or blocked[k] then
					continue
				end
				local x = math.round(k / 1000)
				local z = k - x * 1000
				if x <= -80 or x >= 80 or z <= -140 or z >= 30 or (z >= -20 and x <= -30) then
					continue
				end
				seen[k] = true
				table.insert(queue, k)
			end
		end
		for _, k in goals do
			if not seen[k] then
				return false
			end
		end
		return true, seen
	end
end
function M.wahl(c, valid, previous)
	local candidates = {}
	for i = 1, #c.Tueren do
		for j = i + 1, #c.Tueren do
			if i * 100 + j ~= previous then
				table.insert(candidates, { i, j })
			end
		end
	end
	for _ = 1, math.min(6, #candidates) do
		local pair = table.remove(candidates, math.random(#candidates))
		local plan = { c.Tueren[pair[1]], c.Tueren[pair[2]] }
		if c.Tuerzahl == 2 and valid(plan) then
			return plan, pair[1] * 100 + pair[2]
		end
	end
	return {}, 0
end
return M
