local paths = game:GetService("PathfindingService")
local players = game:GetService("Players")
local storage = game:GetService("ServerStorage")
local cfg = require(game.ReplicatedStorage.Shared.Config)
local M = {}
local function clear(model, origin, pos, char)
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { model }
	filter.RespectCanCollide = true
	local hit = workspace:Raycast(origin, pos - origin, filter)
	return not hit or hit.Instance:IsDescendantOf(char)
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
			for _, p in players:GetPlayers() do
				local char = p.Character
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
			for _, p in players:GetPlayers() do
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
			if nearest then
				state = "Jagd"
				last = nearest.Character.PrimaryPart.Position
				untilTime = now + cfg.Gedaechtnis
				seen[nearest] = now
				goal = last
				if dist < cfg.Greifen then
					catch(nearest)
					if not active() then
						return
					end
				end
			elseif spind then
				state = "Jagd"
				goal = spindOrt
				last = goal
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
			elseif last and now < untilTime then
				state = "Suche"
				goal = last
			else
				state = "Streife"
				if last or not goal or (goal - origin).Magnitude < 3 or now > patrolUntil then
					local pool = guarding and #guard > 0 and guard or nodes
					goal = pool[math.random(#pool)].Position
					patrolUntil = now + 14
				end
				last = nil
			end
			model:SetAttribute("Zustand", state)
			hum.WalkSpeed = state == "Jagd" and speed[2] or speed[1]
			if nearest and math.abs(goal.Y - origin.Y) < 2.5 then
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
