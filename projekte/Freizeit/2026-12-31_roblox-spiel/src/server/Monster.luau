local paths = game:GetService("PathfindingService")
local players = game:GetService("Players")
local storage = game:GetService("ServerStorage")
local tags = game:GetService("CollectionService")
local cfg = require(game.ReplicatedStorage.Shared.Config)
local M = {}
local FLACH = Vector3.new(1, 0, 1)
local laut -- Ort des letzten lauten Geräuschs aus der Runde
-- Als Funktion, damit Tests eigene Spieler einsetzen können
function M.spieler()
	return players:GetPlayers()
end
-- Lautes Ereignis (Sicherung, Kessel): Alan kommt nachsehen
function M.laerm(ort)
	laut = ort
end
local function clear(model, origin, pos, char)
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { model }
	filter.RespectCanCollide = true
	local hit = workspace:Raycast(origin, pos - origin, filter)
	return not hit or hit.Instance:IsDescendantOf(char)
end
-- Darf er geradeaus laufen? Nur wenn auch in Kniehöhe nichts im Weg steht und überall Boden ist.
-- Sonst nimmt er die Wegsuche, damit er nicht an niedrigen Möbeln hängen bleibt.
local function geradeaus(model, origin, ziel, char)
	if ((ziel - origin) * Vector3.new(1, 0, 1)).Magnitude < 4 then
		return true
	end
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { model, char }
	filter.RespectCanCollide = true
	local knie = Vector3.new(0, -0.9, 0)
	if workspace:Spherecast(origin + knie, 1.1, ziel - origin, filter) then
		return false
	end
	local schritte = math.ceil((ziel - origin).Magnitude / 3)
	for i = 1, schritte do
		if not workspace:Raycast(origin:Lerp(ziel, i / schritte), Vector3.new(0, -6, 0), filter) then
			return false
		end
	end
	return true
end
M.geradeaus = geradeaus
local function flach(a, b)
	return ((a - b) * FLACH).Magnitude
end
local function schaue(root, ort)
	local p = root.Position
	if flach(ort, p) > 0.5 then
		root.CFrame = CFrame.lookAt(p, Vector3.new(ort.X, p.Y, ort.Z))
	end
end
-- Spinde in der Nähe, der nächste zuerst
local function naheSpinde(ort)
	local liste = {}
	for _, spind in tags:GetTagged("Versteck") do
		if flach(spind.Position, ort) < 32 then
			table.insert(liste, spind)
		end
	end
	table.sort(liste, function(a, b)
		return flach(a.Position, ort) < flach(b.Position, ort)
	end)
	return { liste[1], liste[2] }
end
-- Ein Wegpunkt in der Nähe der Spieler. `heimlich`: keiner kann ihn von dort aus sehen
local function nahePunkte(nodes, orte, von, bis, heimlich, model)
	local liste = {}
	for _, node in nodes do
		local naechster, sichtbar = math.huge, false
		for _, ort in orte do
			naechster = math.min(naechster, (node.Position - ort).Magnitude)
			sichtbar = sichtbar or heimlich and clear(model, ort, node.Position + Vector3.new(0, 3, 0), model)
		end
		if naechster >= von and naechster <= bis and not sichtbar then
			table.insert(liste, node)
		end
	end
	return liste
end
function M.start(start, nodes, active, catch, pull, phase, keyPosition)
	local model = storage.Monster[cfg.Monster]:Clone()
	model:PivotTo(start.CFrame)
	model.Parent = workspace
	local root = model.PrimaryPart
	root:SetNetworkOwner(nil)
	local hum = model.Humanoid
	task.spawn(function()
		local goal, last, untilTime, route, index, repath, previous = nil, nil, 0, {}, 1, 0, nil
		local patrolUntil = 0
		local guard = {}
		for _, v in nodes do
			if (v.Position - keyPosition).Magnitude < 32 then
				table.insert(guard, v)
			end
		end
		local prior = nil
		local starrt, naechstesStarren = nil, 0 -- steht reglos da und starrt, bis wann
		local jagt = false
		local pruefen, warten = nil, nil -- Spinde, die er beim Suchen öffnet
		local fern, naechsterSprung = nil, os.clock() + cfg.Rohrpause
		laut = nil
		local heard = {}
		local seen, found = {}, {} -- wen es zuletzt gesehen hat und wessen Spind es kennt
		while model.Parent and active() do
			local now = os.clock()
			local stage = phase()
			local speed = cfg.Tempo[stage]
			local alarm = stage == "Flucht" or stage == "Tor"
			local guarding = stage == "Schluessel" or stage == "Kuehlen"
			if prior ~= stage then
				patrolUntil = 0
				repath = 0
				prior = stage
			end
			local target, distance = nil, math.huge
			local nearest, dist, noise = nil, cfg.Reichweite, nil
			local origin = root.Position
			local eyes = origin + Vector3.new(0, 3.5, 0) -- schaut über Möbel hinweg
			local spind, spindOrt
			local orte, abstand = {}, math.huge
			for _, p in M.spieler() do
				local char = p.Character
				if char and char.PrimaryPart and not p:GetAttribute("Statue") then
					table.insert(orte, char.PrimaryPart.Position)
					abstand = math.min(abstand, (char.PrimaryPart.Position - origin).Magnitude)
				end
				if not p:GetAttribute("Versteckt") or not char or not char.PrimaryPart then
					found[p] = nil
				else
					-- Wer sich vor seinen Augen versteckt, wird herausgezogen
					if not found[p] and now - (seen[p] or -math.huge) < 1.5 then
						found[p] = now + 14
					end
					if found[p] and now < found[p] then
						spind, spindOrt = p, char.PrimaryPart.Position + Vector3.new(0, 0, 4.5)
					end
				end
			end
			for _, p in M.spieler() do
				local char = p.Character
				if
					char
					and char.PrimaryPart
					and not p:GetAttribute("Statue")
					and not p:GetAttribute("Versteckt")
					and (p:GetAttribute("Schutz") or 0) < workspace:GetServerTimeNow()
				then
					local delta = char.PrimaryPart.Position - origin
					local d = delta.Magnitude
					if alarm and d < distance then
						target = char.PrimaryPart.Position
						distance = d
					end
					local tempo = p:GetAttribute("Tempo")
					if
						d < (tempo == "Rennen" and cfg.Hoeren or tempo == "Schritt" and cfg.HoerenGehen or 0)
						and char.PrimaryPart.AssemblyLinearVelocity.Magnitude > 5
					then
						noise = char.PrimaryPart.Position
						if tempo == "Rennen" and now - (seen[p] or -math.huge) > 2 then
							heard[p] = now
						end
					end
					if
						d < dist
						and (alarm or d < 10 or root.CFrame.LookVector:Dot(delta.Unit) > -0.1)
						and clear(model, eyes, char.PrimaryPart.Position, char)
					then
						nearest, dist = p, d
					end
				end
			end
			local state
			local angesehen = false
			local tempo
			if nearest or spind or target or noise or laut then
				pruefen, warten = nil, nil
			end
			if nearest then
				-- Manchmal rennt er nicht sofort los. Er bleibt stehen und starrt.
				-- Wer ihn ansieht, hält ihn fest. Wer wegsieht, hat ihn plötzlich vor sich.
				if not jagt and not alarm and dist > 14 and now > naechstesStarren then
					naechstesStarren = now + 25
					if math.random() < cfg.Starren then
						starrt = now + 7
					end
				end
				if starrt and (alarm or now > starrt or dist < 9) then
					starrt = nil
				end
				jagt = not starrt
				state = starrt and "Starren" or "Jagd"
				if starrt then
					local teil = nearest.Character.PrimaryPart
					local richtung = (origin - teil.Position) * FLACH
					angesehen = teil.CFrame.LookVector:Dot(richtung.Unit) > 0.5
					tempo = cfg.Anschleichen
				end
				last = nearest.Character.PrimaryPart.Position
				untilTime = now + cfg.Gedaechtnis
				seen[nearest] = now
				goal = last
				if dist < cfg.Greifen then
					catch(nearest, now - (heard[nearest] or -math.huge) < 9 and "Laut" or "Sicht")
					if not active() then
						return
					end
				end
			elseif spind then
				state = "Jagd"
				goal = spindOrt
				last = goal
				jagt = true
				untilTime = now + 2
				if ((goal - origin) * Vector3.new(1, 0, 1)).Magnitude < 3.5 then
					found[spind] = nil
					seen[spind] = nil
					pull(spind)
					if not active() then
						return
					end
				end
			elseif target then
				state = "Jagd"
				goal = target
				last = target
				untilTime = now + 2
			elseif noise then
				state = "Horchen"
				last = noise
				goal = noise
				untilTime = now + 3
			elseif laut then
				state = "Horchen"
				last, goal = laut, laut
				untilTime = now + 5 + flach(laut, origin) / speed[1]
				laut = nil
			elseif last and now < untilTime then
				state = "Suche"
				goal = last
				if not pruefen and flach(last, origin) < 5 then
					pruefen = naheSpinde(last)
					untilTime = now + 4 + 6 * #pruefen
				end
				local slot = pruefen and pruefen[1]
				if slot then
					goal = Vector3.new(slot.Position.X, origin.Y, slot.Position.Z + 4.5)
					if flach(goal, origin) < 3 then
						-- Steht vor der Tür und lauscht, dann reißt er sie vielleicht auf
						warten = warten or now + 1.8
						schaue(root, slot.Position)
						if now > warten then
							table.remove(pruefen, 1)
							warten = nil
							for _, p in M.spieler() do
								local char = p.Character
								if
									p:GetAttribute("Versteckt")
									and char
									and char.PrimaryPart
									and flach(char.PrimaryPart.Position, slot.Position) < 2
									and math.random() < cfg.Spindgriff
								then
									pull(p)
								end
							end
							if not active() then
								return
							end
						end
					end
				end
			else
				state = "Streife"
				jagt = false
				pruefen, warten = nil, nil
				-- Zu weit weg? Dann verschwindet er in den Rohren und kommt in eurer Nähe wieder heraus
				fern = abstand > 60 and abstand < math.huge and (fern or now) or nil
				if fern and now - fern > 6 and now > naechsterSprung and not guarding then
					local punkte = nahePunkte(nodes, orte, 32, 62, true, model)
					if #punkte > 0 then
						model:PivotTo(CFrame.new(punkte[math.random(#punkte)].Position))
						model:SetAttribute("Sprung", now)
						origin = root.Position
						naechsterSprung = now + cfg.Rohrpause
						fern, goal, previous = nil, nil, nil
					end
				end
				if last or not goal or (goal - origin).Magnitude < 3 or now > patrolUntil then
					local pool = guarding and #guard > 0 and guard or nodes
					-- Meistens streift er dort herum, wo ihr gerade seid
					if not guarding and math.random() < 0.8 then
						local nah = nahePunkte(nodes, orte, 8, 45, false, model)
						pool = #nah > 0 and nah or pool
					end
					goal = pool[math.random(#pool)].Position
					patrolUntil = now + 14
				end
				last = nil
			end
			model:SetAttribute("Zustand", state)
			hum.WalkSpeed = tempo or (state == "Jagd" and speed[2] or speed[1])
			if state ~= "Starren" and starrt then
				starrt = nil
			end
			if angesehen then
				hum:MoveTo(origin)
				schaue(root, goal)
			elseif warten then
				hum:MoveTo(origin)
			elseif
				nearest
				and math.abs(goal.Y - origin.Y) < 2.5
				and geradeaus(model, origin, goal, nearest.Character)
			then
				hum:MoveTo(goal)
				repath = 0
			else
				if now >= repath or not previous or (goal - previous).Magnitude > 4 then
					local path = paths:CreatePath({
						AgentRadius = 2,
						AgentHeight = 8,
						AgentCanJump = false,
						WaypointSpacing = 5,
					})
					local ok = pcall(function()
						path:ComputeAsync(origin, goal)
					end)
					if not model.Parent or not active() then
						break
					end
					route = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or {}
					index = 2
					previous = goal
					repath = now + (alarm and 0.45 or 1.25)
					if #route == 0 then
						patrolUntil = 0
					end
				end
				while route[index] and ((route[index].Position - origin) * Vector3.new(1, 0, 1)).Magnitude < 2 do
					index += 1
				end
				hum:MoveTo(route[index] and route[index].Position or goal)
			end
			task.wait(0.12)
		end
	end)
	return model
end
return M
