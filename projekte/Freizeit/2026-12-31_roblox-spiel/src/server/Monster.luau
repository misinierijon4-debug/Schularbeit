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
function M.start(start, nodes, active, catch)
	local model = storage.Monster[cfg.Monster]:Clone()
	model:PivotTo(start.CFrame)
	model.Parent = workspace
	local root = model.PrimaryPart
	root:SetNetworkOwner(nil)
	local hum = model.Humanoid
	task.spawn(function()
		local goal, last, untilTime, route, index, repath, previous = nil, nil, 0, {}, 1, 0, nil
		local patrolUntil = 0
		while model.Parent and active() do
			local now = os.clock()
			local nearest, dist, noise = nil, cfg.Reichweite, nil
			local origin = root.Position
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
					if
						d < cfg.Hoeren
						and p:GetAttribute("Tempo") == "Rennen"
						and char.PrimaryPart.AssemblyLinearVelocity.Magnitude > 5
					then
						noise = char.PrimaryPart.Position
					end
					if
						d < dist
						and (d < 10 or root.CFrame.LookVector:Dot(delta.Unit) > 0.1)
						and clear(model, origin, char.PrimaryPart.Position, char)
					then
						nearest, dist = p, d
					end
				end
			end
			local state
			if nearest then
				state = "Jagd"
				last = nearest.Character.PrimaryPart.Position
				untilTime = now + 4
				goal = last
				if dist < 3.8 then
					catch(nearest)
					if not active() then
						return
					end
				end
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
					goal = nodes[math.random(#nodes)].Position
					patrolUntil = now + 14
				end
				last = nil
			end
			model:SetAttribute("Zustand", state)
			hum.WalkSpeed = nearest and cfg.Jagd or cfg.Streife
			if nearest then
				hum:MoveTo(goal)
				repath = 0
			else
				if now >= repath or not previous or (goal - previous).Magnitude > 4 then
					local path = paths:CreatePath({
						AgentRadius = 2,
						AgentHeight = 6,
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
					repath = now + 1.25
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
