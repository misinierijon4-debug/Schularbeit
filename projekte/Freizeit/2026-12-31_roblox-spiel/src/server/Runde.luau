local players = game:GetService("Players")
local tags = game:GetService("CollectionService")
local shared = game:GetService("ReplicatedStorage")
local cfg = require(shared.Shared.Config)
local hide = require(script.Parent.Versteck)
local monster = require(script.Parent.Monster)
local map = workspace:WaitForChild(cfg.Karte)
local input = Instance.new("RemoteEvent")
input.Name = "Steuerung"
input.Parent = shared
local function tagged(tag)
	return tags:GetTagged(tag)
end
local starts = tagged("SpielerStart")
local box = tagged("Sicherungskasten")[1]
local lamps = tagged("Taschenlampe")
local held = {}
local phase, count, installed, round, beast = "Warten", 0, 0, 0, nil
local solo = false
local energy, statues, rescue, spawnAt = {}, {}, {}, {}
local function running()
	return phase == "Ankommen" or phase == "Strom"
end
local function publish()
	map:SetAttribute(
		"Aufgabe",
		if phase == "Ankommen"
			then cfg.Start
			elseif phase == "Strom" then (if count == cfg.Ziel
				then cfg.Auftrag
				else cfg.Suche .. "  " .. count .. "/" .. cfg.Ziel) .. "   •   Eingesetzt " .. installed
			elseif phase == "Sieg" then cfg.Ende
			else cfg.Verloren
	)
end
local function near(a, b, radius)
	if (a.Position - b.Position).Magnitude > radius then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	params.RespectCanCollide = true
	local origin = a.Position + Vector3.new(0, 1.4, 0)
	local hit = workspace:Raycast(origin, b.Position - origin, params)
	return not hit or hit.Instance == b
end
local function ready(p)
	local c = p.Character
	return c
		and c.PrimaryPart
		and c:FindFirstChildOfClass("Humanoid")
		and c.Humanoid.Health > 0
		and not p:GetAttribute("Statue")
		and not p:GetAttribute("Versteckt")
end
local function prompt(part, name, action, fn)
	local use = Instance.new("ProximityPrompt")
	use.ObjectText = name
	use.ActionText = action
	use.MaxActivationDistance = 8
	use.RequiresLineOfSight = false
	use.HoldDuration = 0.18
	use.Parent = part
	use.Triggered:Connect(function(p)
		if running() and use.Enabled and ready(p) and near(p.Character.PrimaryPart, part, 8.5) then
			fn(p, use)
		end
	end)
end
local function restore(p)
	hide.exit(p)
	local c = p.Character
	if statues[p] and c then
		for obj, props in statues[p] do
			if obj.Parent then
				for k, v in props do
					obj[k] = v
				end
			end
		end
		if c.PrimaryPart then
			c.PrimaryPart.Anchored = false
		end
	end
	statues[p], rescue[p] = nil, nil
	p:SetAttribute("Statue", false)
	p:SetAttribute("Rettung", 0)
	p:SetAttribute("Schutz", workspace:GetServerTimeNow() + 6)
end
local function place(p)
	local c = p.Character
	if c and c.PrimaryPart then
		c:PivotTo(spawnAt[p].CFrame)
	end
end
local function finish(outcome)
	phase = outcome
	map:SetAttribute("Strom", outcome == "Sieg")
	if beast then
		beast:Destroy()
		beast = nil
	end
	for _, p in players:GetPlayers() do
		hide.exit(p)
	end
	publish()
	if outcome == "Sieg" then
		for _, l in tagged("Lampe") do
			l.Enabled = true
			l.Parent.Material = Enum.Material.Neon
		end
		local lamp = tagged("Lampe")[1]
		local id = round
		task.spawn(function()
			while round == id and phase == "Sieg" do
				task.wait(3.7)
				if round ~= id or phase ~= "Sieg" then
					break
				end
				lamp.Enabled = false
				lamp.Parent.Material = Enum.Material.Metal
				task.wait(0.23)
				if round ~= id then
					break
				end
				lamp.Enabled = true
				lamp.Parent.Material = Enum.Material.Neon
			end
		end)
		for _, b in tagged("Band") do
			b.AssemblyLinearVelocity = Vector3.new(6, 0, 0)
		end
	end
end
local function checkLoss()
	if not running() then
		return
	end
	for _, p in players:GetPlayers() do
		if not p:GetAttribute("Statue") or (solo and p:GetAttribute("Leben") > 0) then
			return
		end
	end
	finish("Verloren")
end
local function catch(p)
	if not ready(p) or not running() then
		return
	end
	local c = p.Character
	c.PrimaryPart.Anchored = true
	statues[p] = {}
	for _, v in c:GetDescendants() do
		if v:IsA("BasePart") and v.Transparency < 1 then
			local props = { Color = v.Color, Material = v.Material }
			if v:IsA("MeshPart") then
				props.TextureID = v.TextureID
				v.TextureID = ""
			end
			statues[p][v] = props
			v.Color = Color3.fromRGB(88, 42, 22)
			v.Material = Enum.Material.SmoothPlastic
		elseif v:IsA("Decal") then
			statues[p][v] = { Transparency = v.Transparency }
			v.Transparency = 1
		elseif v:IsA("Shirt") then
			statues[p][v] = { ShirtTemplate = v.ShirtTemplate }
			v.ShirtTemplate = ""
		elseif v:IsA("Pants") then
			statues[p][v] = { PantsTemplate = v.PantsTemplate }
			v.PantsTemplate = ""
		elseif v:IsA("SpecialMesh") then
			statues[p][v] = { TextureId = v.TextureId }
			v.TextureId = ""
		end
	end
	p:SetAttribute("Statue", true)
	if solo then
		local lives = p:GetAttribute("Leben") - 1
		p:SetAttribute("Leben", lives)
		local id = round
		if lives > 0 then
			task.delay(3, function()
				if round == id and p.Parent and running() and statues[p] then
					restore(p)
					place(p)
				end
			end)
		end
	end
	checkLoss()
end
local function wake()
	if phase ~= "Ankommen" then
		return
	end
	phase = "Strom"
	publish()
	local id = round
	beast = monster.start(tagged("MonsterStart")[1], tagged("MonsterWeg"), function()
		return round == id and phase == "Strom"
	end, catch)
end
local function reset(p)
	restore(p)
	place(p)
	energy[p] = 5
	p:SetAttribute("Leben", cfg.Leben)
	p:SetAttribute("Lampe", false)
	p:SetAttribute("Tempo", "Schritt")
end
local function begin()
	table.clear(held)
	round += 1
	map:SetAttribute("Strom", false)
	phase, count, installed = "Ankommen", 0, 0
	solo = #players:GetPlayers() == 1
	map:SetAttribute("Solo", solo)
	for _, p in players:GetPlayers() do
		reset(p)
	end
	for _, l in tagged("Lampe") do
		l.Enabled = false
		l.Parent.Material = Enum.Material.Metal
	end
	for _, b in tagged("Band") do
		b.AssemblyLinearVelocity = Vector3.zero
	end
	for _, v in lamps do
		v.Transparency = 0
		v.ProximityPrompt.Enabled = true
	end
	for i = 1, cfg.Ziel do
		box.Parent["Sockel" .. i].Color = Color3.fromRGB(30, 29, 28)
		box.Parent["Sockel" .. i].Material = Enum.Material.Metal
	end
	for _, v in tagged("Fund") do
		v:Destroy()
	end
	local spots = tagged("SicherungPlatz")
	for _ = 1, cfg.Ziel do
		local point = table.remove(spots, math.random(#spots))
		local fuse = Instance.new("Part")
		fuse.Name = "Sicherung"
		fuse.Shape = Enum.PartType.Cylinder
		fuse.Size = Vector3.new(2, 0.95, 0.95)
		fuse.CFrame = point.CFrame * CFrame.Angles(0, 0, math.pi / 2)
		fuse.Color = Color3.fromRGB(255, 187, 62)
		fuse.Anchored = true
		fuse.CanCollide = false
		fuse:AddTag("Fund")
		fuse.Parent = map
		prompt(fuse, "Sicherung", "Mitnehmen", function(_, use)
			use.Enabled = false
			fuse:Destroy()
			count += 1
			wake()
			publish()
		end)
	end
	publish()
	local id = round
	task.delay(cfg.Ruhe, function()
		if id == round then
			wake()
		end
	end)
end
local function join(p)
	local occupied = {}
	for _, point in spawnAt do
		occupied[point] = true
	end
	spawnAt[p] = starts[1]
	for _, point in starts do
		if not occupied[point] then
			spawnAt[p] = point
			break
		end
	end
	if #players:GetPlayers() > 1 then
		solo = false
		map:SetAttribute("Solo", false)
	end
	reset(p)
	local function spawned(c)
		c:WaitForChild("HumanoidRootPart")
		if not p.Parent or p.Character ~= c then
			return
		end
		hide.exit(p)
		place(p)
		if p:GetAttribute("Statue") then
			statues[p] = nil
			p:SetAttribute("Statue", false)
			local lives = p:GetAttribute("Leben")
			if solo then
				p:SetAttribute("Leben", lives + 1)
			end
			catch(p)
		end
	end
	p.CharacterAdded:Connect(spawned)
	if p.Character then
		task.spawn(spawned, p.Character)
	end
end
local function tickPlayer(p, dt)
	local c = p.Character
	if not c or not c.PrimaryPart or not c:FindFirstChild("Humanoid") or not energy[p] then
		return
	end
	if statues[p] and running() and not solo then
		local helper
		for _, q in players:GetPlayers() do
			if ready(q) and near(q.Character.PrimaryPart, c.PrimaryPart, 6) then
				helper = q
				break
			end
		end
		if rescue[p] ~= helper then
			rescue[p] = helper
			p:SetAttribute("Rettung", 0)
		end
		if helper then
			local t = p:GetAttribute("Rettung") + dt
			p:SetAttribute("Rettung", t)
			if t >= cfg.Rettung then
				restore(p)
			end
		end
	end
	local mode = p:GetAttribute("Tempo")
	if mode == "Rennen" and ready(p) and c.PrimaryPart.AssemblyLinearVelocity.Magnitude > 3 then
		energy[p] = math.max(0, energy[p] - dt)
		if energy[p] == 0 then
			mode = "Schritt"
			p:SetAttribute("Tempo", mode)
		end
	else
		energy[p] = math.min(5, energy[p] + dt * 0.7)
	end
	c.Humanoid.WalkSpeed = cfg[mode]
	p:SetAttribute("Kraft", math.floor(energy[p] * 20))
end
local M = {}
function M.start()
	for _, v in lamps do
		prompt(v, "Taschenlampe", "Nehmen", function(p, use)
			if p:GetAttribute("Lampe") then
				return
			end
			held[p] = v
			p:SetAttribute("Lampe", true)
			use.Enabled = false
			v.Transparency = 1
			if phase == "Ankommen" then
				local id = round
				task.delay(12, function()
					if id == round then
						wake()
					end
				end)
				map:SetAttribute("Aufgabe", "Sucht 3 Sicherungen • Bleibt zusammen")
			end
		end)
	end
	for _, v in tagged("Versteck") do
		prompt(v, "Spind", "Verstecken", function(p)
			if p.Character.PrimaryPart.Position.Z > v.Position.Z + 1.8 then
				hide.enter(p, v)
			end
		end)
	end
	prompt(box, "Sicherungskasten", "Einsetzen", function()
		if installed >= count then
			return
		end
		installed += 1
		local socket = box.Parent["Sockel" .. installed]
		socket.Color = Color3.fromRGB(227, 171, 80)
		socket.Material = Enum.Material.Neon
		if installed == cfg.Ziel then
			finish("Sieg")
		else
			publish()
		end
	end)
	input.OnServerEvent:Connect(function(p, key)
		if key == "Raus" then
			hide.exit(p)
		elseif key == "Schritt" or key == "Schleichen" or (key == "Rennen" and (energy[p] or 0) > 1) then
			p:SetAttribute("Tempo", key)
		end
	end)
	players.PlayerAdded:Connect(join)
	players.PlayerRemoving:Connect(function(p)
		if held[p] then
			held[p].Transparency = 0
			held[p].ProximityPrompt.Enabled = true
			held[p] = nil
		end
		hide.exit(p)
		statues[p], rescue[p], spawnAt[p], energy[p] = nil, nil, nil, nil
		task.defer(checkLoss)
	end)
	for _, p in players:GetPlayers() do
		join(p)
	end
	while true do
		repeat
			task.wait(0.2)
		until #players:GetPlayers() > 0
		begin()
		while running() do
			local dt = task.wait(0.15)
			for _, p in players:GetPlayers() do
				tickPlayer(p, dt)
			end
			if #players:GetPlayers() == 0 then
				finish("Verloren")
			end
		end
		task.wait(cfg.Pause)
	end
end
return M
