local tween = game:GetService("TweenService")
local players = game:GetService("Players")
local M = {}
local rot = Color3.fromRGB(255, 52, 20)
local rost = Color3.fromRGB(98, 53, 36)
local V = Vector3.new
local C = CFrame.new
local function bewege(p, ziel)
	tween:Create(p, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = ziel }):Play()
end
local function abstand(pos)
	local d = math.huge
	for _, p in players:GetPlayers() do
		local char = p.Character
		if char and char.PrimaryPart then
			d = math.min(d, (char.PrimaryPart.Position - pos).Magnitude)
		end
	end
	return d
end
function M.neu(map, c)
	local api = {}
	local ordner = Instance.new("Folder")
	ordner.Name = "Nachtschicht"
	ordner.Parent = map
	local function teil(name, cf, size, mat, color, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf
		p.Material = mat
		p.Color = color
		p.Anchored = true
		p.CanCollide = solid == true
		p.CanQuery = p.CanCollide
		p.CanTouch = false
		p.Parent = ordner
		return p
	end
	local function signal(cf, size)
		local p = teil("Warnlicht", cf, size, Enum.Material.Neon, rot)
		local l = Instance.new("PointLight")
		l.Color = rot
		l.Range = 10
		l.Brightness = 1.8
		l.Parent = p
		return p
	end
	function api.tueren(plan)
		for _, v in plan do
			local cf = C(v[1], 5, v[2]) * CFrame.Angles(0, v[3] and math.pi / 2 or 0, 0)
			teil("Rolltor", cf, V(8, 10, 1), Enum.Material.DiamondPlate, Color3.fromRGB(50, 45, 41), true)
			for i = -4, 4 do
				teil("Lamelle", cf * C(0, i, 0), V(8, 0.12, 1.14), Enum.Material.Metal, rost)
			end
			for _, a in { -1, 1 } do
				teil(
					"Sperrbalken",
					cf * C(0, 0, 0.72 * a) * CFrame.Angles(0, 0, a * 0.48),
					V(8, 0.68, 0.22),
					Enum.Material.WoodPlanks,
					Color3.fromRGB(174, 111, 43)
				)
			end
			signal(cf * C(0, 3, 0), V(2, 0.3, 1.3))
		end
	end
	local index, bis, licht, wand, rohr, kisten
	function api.stop()
		ordner:ClearAllChildren()
		index, bis = nil, nil
		map:SetAttribute("Warnung", nil)
	end
	local punkte = { { "Wand", V(-55, 4, -39) }, { "Rohr", V(-18, 5, -43) }, { "Kisten", V(-12.2, 3, -22) } }
	function api.start()
		index = 1
		for i = 1, #c.Fluchtweg - 1 do
			local a, b = c.Fluchtweg[i], c.Fluchtweg[i + 1]
			local cf = CFrame.lookAt(V(a[1], 0.08, a[2]), V(b[1], 0.08, b[2]))
			for _, seite in { -1, 1 } do
				local p = teil(
					"Pfeil",
					cf * C(seite * 0.6, 0, 0) * CFrame.Angles(0, seite * 0.65, 0),
					V(0.32, 0.09, 2.2),
					Enum.Material.Neon,
					rot
				)
				if seite == 1 then
					local l = Instance.new("PointLight")
					l.Color = rot
					l.Range = 7
					l.Parent = p
				end
			end
		end
		wand = {}
		for i = -1, 1 do
			for j = 1, 5 do
				table.insert(
					wand,
					teil("Bruchwand", C(-55 + i * 2.5, j * 2 - 1, -39), V(2.49, 1.98, 0.6), Enum.Material.Brick, rost)
				)
			end
		end
		rohr = teil("Druckrohr", C(-18, 10, -43), V(14, 1, 1), Enum.Material.CorrodedMetal, rost)
		rohr.Shape = Enum.PartType.Cylinder
		kisten = {}
		for i = 0, 1 do
			local cf = C(-12.2, 1.5 + i * 3, -22)
			table.insert(kisten, teil("Kiste", cf, V(3, 3, 3), Enum.Material.WoodPlanks, rost))
			for _, dx in { -1, 1 } do
				table.insert(
					kisten,
					teil("Band", cf * C(dx, 0, 0), V(0.2, 3.06, 3.06), Enum.Material.Metal, Color3.fromRGB(50, 46, 42))
				)
			end
		end
	end
	local function bruch(beast)
		local ort = V(-55, 3, -37)
		if beast and beast.Parent and abstand(ort) > 14 then
			beast:PivotTo(CFrame.lookAt(ort, V(-55, 3, -45)))
		end
		for _, p in wand do
			bewege(
				p,
				C(p.Position.X + math.random(-2, 2), 0.1, -41 + math.random(-2, 2))
					* CFrame.Angles(math.pi / 2, math.random(), 0)
			)
		end
	end
	local function dampf()
		bewege(rohr, C(-18, 8, -43) * CFrame.Angles(0, 0, -0.32))
		local jet = teil("Leck", C(-11.4, 5.8, -43), V(0.6, 0.6, 0.6), Enum.Material.Metal, rost)
		local smoke = Instance.new("Smoke")
		smoke.Color = Color3.fromRGB(185, 166, 141)
		smoke.Size = 6
		smoke.RiseVelocity = 6
		smoke.Opacity = 0.6
		smoke.Parent = jet
		local fluss = teil("Guss", C(-11.4, 2.9, -43), V(5.8, 0.85, 0.85), Enum.Material.SmoothPlastic, rost)
		fluss.Shape = Enum.PartType.Cylinder
		fluss.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	end
	local function kippen()
		local pivot = C(-13.7, 0, -22)
		local stapel = kisten
		for _, p in kisten do
			local ziel = pivot * CFrame.Angles(0, 0, math.pi / 2) * pivot:ToObjectSpace(p.CFrame)
			bewege(p, ziel)
		end
		-- Erst nach der Bewegung sperren, niemals jemanden in der Kiste einschließen.
		task.delay(0.6, function()
			if not stapel[1].Parent then
				return
			end
			for _, i in { 1, 4 } do
				local p = stapel[i]
				if abstand(p.Position) > 5 then
					p.CanQuery = true
					p.CanCollide = true
				end
			end
		end)
	end
	function api.tick(now, beast)
		local punkt = punkte[index]
		if not punkt then
			return
		end
		if not bis then
			bis = now + c.Warnzeit
			licht = signal(C(punkt[2]), V(1, 0.6, 1))
			map:SetAttribute("Warnung", punkt[1])
		elseif now >= bis then
			licht:Destroy()
			if index == 1 then
				bruch(beast)
			elseif index == 2 then
				dampf()
			else
				kippen()
			end
			map:SetAttribute("Warnung", nil)
			index += 1
			bis = nil
		else
			licht.PointLight.Brightness = 3 + 2 * math.sin(now * 9)
		end
	end
	return api
end
return M
