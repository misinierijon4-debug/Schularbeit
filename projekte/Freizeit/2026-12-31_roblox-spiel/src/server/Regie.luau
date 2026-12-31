local tags = game:GetService("CollectionService")
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage").Shared
local g = require(shared.Gefahren)
local wege = require(shared.Wege)
local monster = require(script.Parent.Monster)
local M = {}
function M.neu(map, c, ready)
	local api = {}
	local finale = require(script.Parent.Finale).neu(map, c)
	local valid = wege.raster(map)
	local previous, wave, geisterzeit, wellenzeit, ruhe, erste, alt
	local geist, ort, ende, richtung, signal, dauer
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances = { map }
	filter.RespectCanCollide = true
	local function clear()
		if geist and geist.Parent then
			geist:SetAttribute("GeistOrt", nil)
			geist:SetAttribute("GeistBis", nil)
		end
		geist, richtung, dauer = nil, nil, 0
	end
	function api.stop()
		clear()
		wave = nil
		map:SetAttribute("Welle", nil)
		finale.stop()
	end
	function api.begin()
		api.stop()
		geisterzeit, wellenzeit, ruhe, erste = nil, nil, 0, true
		local plan, id = wege.wahl(c, valid, previous)
		previous = id
		finale.tueren(plan)
		for _, s in tags:GetTagged("Versteck") do
			s:SetAttribute("GesperrtBis", nil)
		end
	end
	function api.flucht()
		api.stop()
		finale.start()
	end
	function api.ziel(p, v)
		if p == geist and typeof(v) == "Vector3" and math.abs(v.Magnitude - 1) < 0.01 then
			richtung, signal = v.Unit, workspace:GetServerTimeNow()
		end
	end
	local function versuch(p, now)
		if not ready(p) or not p:GetAttribute("Lampe") or (p:GetAttribute("GeistPause") or 0) > now then
			return false
		end
		local root = p.Character.PrimaryPart
		local kopf = root.Position + Vector3.yAxis * 1.4
		if g.sicher(c, kopf.X, kopf.Y, kopf.Z) then
			return false
		end
		for _, l in tags:GetTagged("Lampe") do
			if l.Enabled and (l.Parent.Position - kopf).Magnitude < 15 then
				return false
			end
		end
		for _, winkel in { 0, 38, -38, 62, -62 } do
			local delta = -(root.CFrame * CFrame.Angles(0, math.rad(winkel), 0)).LookVector * c.Abstand
			if workspace:Raycast(kopf, delta * 1.2, filter) then
				continue
			end
			geist, ort = p, kopf + delta
			ende = now + (p:GetAttribute("GeistPause") and c.Geistdauer or c.ErsterGeist)
			p:SetAttribute("GeistPause", now + c.Geistpause)
			p:SetAttribute("GeistBis", ende)
			p:SetAttribute("GeistOrt", ort)
			return true
		end
		return false
	end
	local function geistTick(now, dt, zustand)
		if not geist.Parent or not ready(geist) or zustand == "Jagd" or zustand == "Starren" then
			clear()
			return
		end
		local root = geist.Character.PrimaryPart
		local kopf = root.Position + Vector3.yAxis * 1.4
		local delta = ort - kopf
		local licht = richtung
			and now - signal < 0.25
			and delta.Magnitude <= c.Lichtweite
			and richtung:Dot(delta.Unit) >= math.cos(math.rad(c.Kegel))
			and root.CFrame.LookVector:Dot(delta.Unit) > 0.3
			and not workspace:Raycast(kopf, delta, filter)
		local fertig
		dauer, fertig = g.licht(c, dauer, dt, licht)
		if fertig then
			clear()
		elseif now >= ende then
			geist:SetAttribute("DunkelBis", now + c.Ausfall)
			monster.laerm(root.Position)
			clear()
		end
	end
	local function rueckkehr()
		local best, dist = nil, -1
		for _, node in tags:GetTagged("MonsterWeg") do
			local d = (node.Position - alt.ort).Magnitude * 0.3
			for _, p in players:GetPlayers() do
				if p.Character and p.Character.PrimaryPart then
					d = math.min(d, (node.Position - p.Character.PrimaryPart.Position).Magnitude)
				end
			end
			if d > dist then
				best, dist = node, d
			end
		end
		return best
	end
	function api.tick(dt, phase, beast, catch, spawnMonster)
		local now = workspace:GetServerTimeNow()
		if phase == "Flucht" or phase == "Tor" then
			finale.tick(now, beast)
			return
		end
		if phase == "Ankommen" or (not beast and not wave) then
			return
		end
		geisterzeit = geisterzeit or now + c.ErsteGeistzeit
		if phase ~= "Strom" then
			wellenzeit = wellenzeit or now + c.ErsteWelle
		end
		if wave then
			if now < wave then
				return
			end
			local z = g.front(c, now, wave)
			for _, p in players:GetPlayers() do
				if ready(p) then
					local pos = p.Character.PrimaryPart.Position
					local diff = pos.Z - z
					if not g.wellenfrei(c, pos.X, pos.Y, pos.Z) and g.treffer(c, alt[p] or pos.Z - alt.front, diff) then
						catch(p, "Welle")
						if not wave then
							return
						end
					end
					alt[p] = diff
				else
					alt[p] = nil
				end
			end
			alt.front = z
			if z > c.Sued + c.Breite then
				wave = nil
				map:SetAttribute("Welle", nil)
				ruhe = now + c.AbstandEreignisse
				spawnMonster(rueckkehr())
			end
			return
		end
		local zustand = beast and beast:GetAttribute("Zustand")
		if geist then
			geistTick(now, dt, zustand)
			if not geist then
				ruhe = now + c.AbstandEreignisse
			end
			return
		end
		-- Nie zugleich mit einem Ereignis aus Ereignisse.luau
		if now < math.max(ruhe, map:GetAttribute("EreignisBis") or 0) or not g.startbar(zustand, phase) then
			return
		end
		if wellenzeit and now >= wellenzeit then
			wave = now + c.WellenWarnung[erste and 1 or 2]
			erste = false
			wellenzeit = now + math.random(c.WellenPause[1], c.WellenPause[2])
			alt = { ort = beast:GetPivot().Position, front = c.Nord }
			beast:Destroy()
			map:SetAttribute("Welle", wave)
		elseif now >= geisterzeit then
			geisterzeit = now + 2
			for _, p in players:GetPlayers() do
				if versuch(p, now) then
					break
				end
			end
		end
	end
	return api
end
return M
