local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config)
local ton = require(script.Parent.Geraeusch)
local g = require(shared:WaitForChild("Gefahren"))
local t = require(shared.Sprache).t
local tags = game:GetService("CollectionService")
local M = {}
local V = Vector3.new
local C = CFrame.new
local braun = Color3.fromRGB(88, 37, 20)
local function kugel(model, pos, size, color)
	local p = Instance.new("Part")
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	p.Name = "Guss"
	p.Size = size
	p.CFrame = C(pos)
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Reflectance = 0.06
	p.Anchored = true
	p.CastShadow = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Parent = model
	return p
end
local function klumpen()
	local m = Instance.new("Model")
	m.Name = "Schokogeist"
	m.PrimaryPart = kugel(m, V(0, 0, 0), V(2.6, 2.9, 2.1), braun)
	for i = -2, 2 do
		kugel(m, V(i * 0.46, -0.92, 0.1), V(0.6, 1.45 + 0.55 * math.cos(i * 4), 0.92), braun)
	end
	for _, a in { -1, 1 } do
		local eye = kugel(m, V(a * 0.54, 0.22, -0.95), V(0.58, 0.27, 0.2), Color3.fromRGB(255, 115, 18))
		eye.CFrame *= CFrame.Angles(0, 0, 0.38 * a)
		eye.Material = Enum.Material.Neon
		kugel(m, V(a * 0.54, 0.22, -1.05), V(0.08, 0.24, 0.05), Color3.new())
	end
	local l = Instance.new("PointLight")
	l.Color = Color3.fromRGB(255, 96, 15)
	l.Range = 6
	l.Brightness = 1.8
	l.Parent = m.PrimaryPart
	m.Parent = workspace
	return m
end
local function welle()
	local m = Instance.new("Model")
	m.Name = "Schokoladenwelle"
	for x = -75, 25, 10 do
		kugel(m, V(x, 1, 0), V(14, 6 + math.sin(x), 6), braun)
		kugel(m, V(x, 3.5, 0.3), V(13, 1.6, 3.4), Color3.fromRGB(132, 67, 38))
	end
	for x = -78, 28, 4 do
		kugel(m, V(x, 4 + math.sin(x), 1), V(1, 1.2, 1), braun)
	end
	m.WorldPivot = C(0, 0, 0)
	m.Parent = workspace
	local arm = Instance.new("Model")
	arm.Name = "Ostwelle"
	for x = 35, 75, 10 do
		kugel(arm, V(x, 1, 0), V(x == 35 and 10 or 14, 6 + math.sin(x), 6), braun)
		kugel(arm, V(x, 3.5, 0.3), V(x == 35 and 10 or 13, 1.6, 3.4), Color3.fromRGB(132, 67, 38))
	end
	arm.WorldPivot = C(0, 0, 0)
	arm.Parent = workspace
	return m, arm
end
function M.neu(map, me, c, remote)
	local api = {}
	local gui = Instance.new("ScreenGui")
	gui.Name = "Fangtipps"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 110
	gui.IgnoreGuiInset = true
	gui.Parent = me.PlayerGui
	api.fangGui = gui
	-- Leuchtende Bruchkante auf der Schokoladenschicht, keine Teile in der Welt.
	local riss = Instance.new("Frame")
	riss.Name = "Riss"
	riss.AnchorPoint = Vector2.one / 2
	riss.Position = UDim2.fromScale(0.5, 0.38)
	riss.Size = UDim2.fromOffset(120, 100)
	riss.BackgroundTransparency = 1
	riss.Visible = false
	riss.Parent = gui
	local function linie(x, y, a, b, dicke)
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.one / 2
		l.Position = UDim2.fromOffset((x + a) / 2, (y + b) / 2)
		l.Size = UDim2.fromOffset(math.sqrt((x - a) ^ 2 + (y - b) ^ 2) + 1, dicke)
		l.Rotation = math.deg(math.atan2(b - y, a - x))
		l.BackgroundColor3 = Color3.fromRGB(250, 199, 126)
		l.BorderSizePixel = 0
		l.Parent = riss
	end
	linie(75, 0, 48, 37, 2)
	linie(48, 37, 69, 45, 3)
	linie(69, 45, 42, 92, 2)
	linie(48, 37, 38, 30, 1)
	linie(38, 30, 14, 41, 1)
	linie(61, 59, 91, 55, 1)
	linie(91, 55, 108, 69, 1)
	local stand = Instance.new("TextLabel")
	stand.Name = "Rettung"
	stand.Position = UDim2.fromScale(0.15, 0.51)
	stand.Size = UDim2.fromScale(0.7, 0.07)
	stand.TextColor3 = Color3.fromRGB(255, 224, 173)
	stand.BackgroundTransparency = 1
	stand.TextStrokeTransparency = 0.25
	stand.TextSize = 17
	stand.Font = Enum.Font.GothamBold
	stand.Visible = false
	stand.Parent = gui
	me:GetAttributeChangedSignal("Geklopft"):Connect(function()
		if me:GetAttribute("Geklopft") then
			ton.spiele("Aufprall", nil, 0.55, 0.75)
		end
	end)
	local tip = Instance.new("TextLabel")
	tip.Position = UDim2.fromScale(0.1, 0.62)
	tip.Size = UDim2.fromScale(0.8, 0.09)
	tip.Font = Enum.Font.GothamBold
	tip.TextColor3 = Color3.fromRGB(255, 224, 173)
	tip.TextStrokeTransparency = 0.2
	tip.BackgroundTransparency = 1
	tip.TextWrapped = true
	tip.TextScaled = true
	tip.Visible = false
	tip.Parent = gui
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 25
	limit.Parent = tip
	local streifen = {}
	for i = 0, 19 do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = braun
		f.Position = UDim2.fromScale(i * 0.05, -0.12)
		f.Visible = false
		f.Parent = gui
		local radius = Instance.new("UICorner")
		radius.CornerRadius = UDim.new(0.5, 0)
		radius.Parent = f
		table.insert(streifen, f)
	end
	function api.hinweis(default)
		local now = workspace:GetServerTimeNow()
		local grund = me:GetAttribute("Grund")
		local solo = map:GetAttribute("Solo")
		local fortschritt = me:GetAttribute("Rettung") or 0
		local aktiv = me:GetAttribute("Statue")
			and map:GetAttribute("Phase") ~= "Verloren"
			and map:GetAttribute("Phase") ~= "Sieg"
		riss.Visible = aktiv == true
			and (
				solo and (me:GetAttribute("Leben") or 0) > 0
				or me:GetAttribute("Geklopft") == true
				or fortschritt >= cfg.Rettung / 2
			)
		stand.Visible = aktiv == true and not solo and fortschritt > 0
		if stand.Visible then
			stand.Text = fortschritt >= cfg.Rettung / 2 and t("Schon halb frei!")
				or me:GetAttribute("Geklopft") and t("Hilfe gerufen")
				or t("wird befreit " .. math.floor(fortschritt * 100 / cfg.Rettung) .. "%")
		end
		tip.Position = UDim2.fromScale(0.1, aktiv and not solo and 0.16 or 0.62)
		tip.Visible = (me:GetAttribute("TippBis") or 0) > now
		if tip.Visible then
			tip.Text = grund == "Welle" and t("Die Rohre gluckern? Ab in den Spind!")
				or grund == "Laut" and t("Er hört dich, wenn du rennst.")
				or grund == "Luft" and t("Halt im Spind die Luft an, wenn er lauscht.")
				or grund == "Spind" and t("Versteck dich erst, wenn Alan dich nicht mehr sieht.")
				or t("Lauf um eine Ecke und versteck dich.")
		end
		local start = map:GetAttribute("Welle")
		local rest = me:GetAttribute("Schmilzt")
		for i, f in streifen do
			f.Visible = rest ~= nil and not start
			if f.Visible then
				f.Size = UDim2.fromScale(0.052, 0.12 + (6 - rest) * (0.035 + 0.02 * math.sin(i * 4)))
			end
		end
		if me:GetAttribute("Statue") then
			return default
		end
		if start then
			local n = math.ceil(start - now)
			if me:GetAttribute("Versteckt") then
				return t("Welle! Bleib im Spind.")
			end
			local wurzel = me.Character and me.Character.PrimaryPart
			if wurzel and g.wellenfrei(c, wurzel.Position.X, wurzel.Position.Y, wurzel.Position.Z) then
				return t("Welle! Hier bist du sicher.")
			end
			return t("Welle! Spind oder Steg!") .. (n > 0 and "  " .. n .. " s" or "")
		end
		if rest then
			return t("Spind schmilzt!") .. "  " .. rest .. " s"
		end
		if me:GetAttribute("GeistOrt") then
			return t("Dreh dich um! Leuchte den Geist an!")
				.. "  "
				.. math.max(0, math.ceil((me:GetAttribute("GeistBis") or now) - now))
				.. " s"
		end
		local dunkel = (me:GetAttribute("DunkelBis") or 0) - now
		if dunkel > 0 then
			return t("Alan hat dich gehört! Licht aus für") .. " " .. math.ceil(dunkel) .. " s"
		end
		local warn = map:GetAttribute("Warnung")
		if warn == "Wand" then
			return t("Die Wand bricht! Folge den roten Pfeilen!")
		elseif warn == "Rohr" then
			return t("Rohr platzt! Bleib bei den Pfeilen!")
		elseif warn == "Kisten" then
			return t("Kisten kippen! Am Band entlang!")
		end
		local char = me.Character
		if char and char.PrimaryPart then
			for _, slot in tags:GetTagged("Versteck") do
				local lock = (slot:GetAttribute("GesperrtBis") or 0) - now
				if lock > 0 and (slot.Position - char.PrimaryPart.Position).Magnitude < 7 then
					return t("Spind gesperrt") .. "  " .. math.ceil(lock) .. " s"
				end
			end
		end
		return default
	end
	local geist, front, arm
	local naechste = 0
	function api.step(camera, beam, target, dt)
		local now = workspace:GetServerTimeNow()
		local ort = me:GetAttribute("GeistOrt")
		if ort then
			geist = geist or klumpen()
			geist:PivotTo(CFrame.lookAt(ort + V(0, 0.28 * math.sin(now * 4), 0), camera.CFrame.Position))
			if beam.Enabled and now >= naechste then
				remote:FireServer("Licht", target.CFrame.LookVector)
				naechste = now + 0.09
			end
		elseif geist then
			local k = geist:GetScale() - dt * 2
			if k < 0.08 then
				geist:Destroy()
				geist = nil
			else
				geist:ScaleTo(k)
				geist:PivotTo(geist:GetPivot() - V(0, dt * 6, 0))
			end
		end
		local start = map:GetAttribute("Welle")
		if start and now >= start then
			local z = g.front(c, now, start)
			if not arm then
				front, arm = welle()
			end
			local cf = C(0, 0.23 * math.sin(now * 10), z - c.Breite / 2)
			if front then
				if z >= -20 then
					front:Destroy()
					front = nil
				else
					front:PivotTo(cf)
				end
			end
			arm:PivotTo(cf)
		elseif arm then
			if front then
				front:Destroy()
				front = nil
			end
			arm:Destroy()
			arm = nil
		end
		if start then
			beam.Brightness *= 0.72 + 0.28 * math.cos(now * 9)
		end
	end
	return api
end
return M
