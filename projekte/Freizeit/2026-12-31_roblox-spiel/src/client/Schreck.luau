local tags = game:GetService("CollectionService")
local storage = game:GetService("ReplicatedStorage")
local logic = require(script.Parent:WaitForChild("Grusel"))
local M = {}
-- Kurze rein lokale Bewegungen. Originalpositionen auch bei Abbruch wiederherstellen.
local function turn(item, angle)
	if item:IsA("Model") then
		local base = item:GetPivot()
		local pivot = CFrame.new(-1.84, 0, 0)
		return function(k)
			item:PivotTo(base * pivot * CFrame.Angles(0, -angle * k, 0) * pivot:Inverse())
		end
	end
	local base = item.CFrame
	local eyes = {}
	for _, p in item:GetChildren() do
		if p:IsA("BasePart") then
			eyes[p] = base:ToObjectSpace(p.CFrame)
		end
	end
	return function(k)
		item.CFrame = base * CFrame.Angles(0, angle * k, 0)
		for p, offset in eyes do
			p.CFrame = item.CFrame * offset
		end
	end
end
local function visible(tag, camera, char, minimum, maximum)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	params.RespectCanCollide = true
	local found
	for _, p in tags:GetTagged(tag) do
		local pos = p:GetPivot().Position
		local delta = pos - camera.CFrame.Position
		local d = delta.Magnitude
		if d < minimum or d > maximum or camera.CFrame.LookVector:Dot(delta.Unit) < 0.8 then
			continue
		end
		if tag == "Spindtuer" and (p.Parent:GetAttribute("Besetzt") or camera.CFrame.Position.Z < pos.Z + 2) then
			continue
		end
		local _, inside = camera:WorldToViewportPoint(pos)
		if not inside then
			continue
		end
		local hit = workspace:Raycast(camera.CFrame.Position, delta, params)
		if hit and hit.Instance ~= p and hit.Instance ~= p.Parent then
			continue
		end
		found = p
		maximum = d
	end
	return found
end
function M.neu(screen, map, me, status, audio)
	local source = storage:WaitForChild("Erscheinung")
	local api = {}
	local event
	local used = {}
	local lastRound
	local nextCheck = os.clock() + 10
	local view = Instance.new("ViewportFrame")
	view.Name = "Fang"
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundColor3 = Color3.fromRGB(19, 10, 8)
	view.BackgroundTransparency = 0.18
	view.Ambient = Color3.fromRGB(155, 101, 82)
	view.LightColor = Color3.fromRGB(255, 189, 119)
	view.LightDirection = Vector3.new(0.3, -0.2, 1)
	view.Visible = false
	view.ZIndex = 6
	view.Parent = screen
	local lens = Instance.new("Camera")
	lens.FieldOfView = 57
	lens.Parent = view
	view.CurrentCamera = lens
	local face = source:Clone()
	face.Parent = view
	face:PivotTo(CFrame.new())
	local head = face:FindFirstChild("Head") or face:FindFirstChild("Head_GlutL")
	local aim = head and head.Position or Vector3.new(0, 2, 0)
	local function stop()
		if event then
			if event.turn and event.item.Parent then
				event.turn(0)
			end
			if event.ghost then
				event.ghost:Destroy()
			end
			event = nil
		end
		view.Visible = false
	end
	api.stop = stop
	function api.fang()
		stop()
		local now = os.clock()
		if not logic.beginnen(status, now) then
			return
		end
		event = { kind = "Fang", start = now }
		audio.schreck()
	end
	local function spooky(now, camera, char)
		if now < nextCheck or now < status.fruehestens or status.ruhig then
			return
		end
		nextCheck = now + 0.38
		for _, kind in { "Statue", "Spindtuer", "Schatten" } do
			if used[kind] then
				continue
			end
			local isGhost = kind == "Schatten"
			if isGhost and not map:GetAttribute("Strom") and map:GetAttribute("Phase") ~= "Ankommen" then
				continue
			end
			local item = visible(kind, camera, char, isGhost and 20 or 7, isGhost and 47 or 22)
			if not item or not logic.beginnen(status, now) then
				continue
			end
			used[kind] = true
			event = { kind = kind, item = item, start = now }
			if isGhost then
				local ghost = source:Clone()
				local pos = item.Position
				local look = camera.CFrame.Position
				ghost:PivotTo(CFrame.lookAt(pos, Vector3.new(look.X, pos.Y, look.Z)))
				for _, p in ghost:GetChildren() do
					if p.Material ~= Enum.Material.Neon then
						p.Color = Color3.fromRGB(14, 9, 7)
					end
				end
				ghost.Parent = workspace
				event.ghost = ghost
				audio.schreck()
			elseif kind == "Statue" then
				local angle = camera.CFrame.Position.X > item.Position.X and 1.15 or -1.15
				event.turn = turn(item, angle)
			else
				event.turn = turn(item, 1.1)
				audio.klick()
			end
			break
		end
	end
	function api.step(now, camera, char, playing, near)
		local id = map:GetAttribute("Runde")
		if id ~= lastRound then
			lastRound = id
			table.clear(used)
			nextCheck = now + 12
			stop()
		end
		if status.ruhig then
			stop()
			return 0
		end
		if not event or event.kind ~= "Fang" then
			if not playing or me:GetAttribute("Statue") or me:GetAttribute("Versteckt") or near > 0.64 then
				stop()
				return 0
			end
		end
		if not event then
			spooky(now, camera, char)
		end
		if not event then
			return 0
		end
		local elapsed = now - event.start
		if event.kind == "Fang" then
			if elapsed > 0.78 then
				stop()
				return 0
			end
			local d = 1.77 + 6.6 * (1 - math.min(elapsed / 0.28, 1)) ^ 3
			lens.CFrame = CFrame.lookAt(aim + Vector3.new(0.12, -0.16, -d), aim) * CFrame.Angles(0, 0, -0.065)
			view.Visible = true
		elseif not event.item.Parent or elapsed > 2.6 then
			stop()
		elseif event.kind == "Schatten" then
			if elapsed > 0.97 then
				stop()
				return 0
			end
			return math.clamp(1 - elapsed / 0.68, 0, 1)
		elseif event.kind == "Spindtuer" then
			if event.item.Parent:GetAttribute("Besetzt") then
				stop()
			elseif elapsed > 0.78 then
				audio.knall()
				stop()
			else
				event.turn(math.min(1, elapsed / 0.39, (0.78 - elapsed) / 0.11))
			end
		else
			event.turn(math.min(1, elapsed / 0.36, (2.6 - elapsed) / 0.65))
		end
		return 0
	end
	return api
end
return M
