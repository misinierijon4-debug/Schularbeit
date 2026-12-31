local players = game:GetService("Players")
local tags = game:GetService("CollectionService")
local input = game:GetService("UserInputService")
local shared = game:GetService("ReplicatedStorage")
local binding = game:GetService("ContextActionService")
local cfg = require(shared:WaitForChild("Shared"):WaitForChild("Config"))
local remote = shared:WaitForChild("Steuerung")
local map = workspace:WaitForChild(cfg.Karte)
local me = players.LocalPlayer
local screen = Instance.new("ScreenGui")
screen.Name = "Nachtschicht"
screen.ResetOnSpawn = false
screen.Parent = me:WaitForChild("PlayerGui")
local function label(y, w, h)
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0)
	l.Position = UDim2.new(0.5, 0, 0, y)
	l.Size = UDim2.new(w, 0, 0, h)
	l.BackgroundColor3 = Color3.fromRGB(24, 18, 16)
	l.BackgroundTransparency = 0.23
	l.BorderSizePixel = 0
	l.TextColor3 = Color3.fromRGB(255, 223, 174)
	l.TextScaled = true
	l.Font = Enum.Font.GothamMedium
	l.Text = ""
	l.Parent = screen
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 18
	cap.Parent = l
	return l
end
local taskText = label(5, 0.72, 32)
local stamina = label(38, 0.5, 4)
stamina.BackgroundColor3 = Color3.fromRGB(230, 170, 73)
local team = label(46, 0.55, 22)
local hint = label(72, 0.6, 23)
local shade = label(0, 1, 1)
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(70, 32, 16)
shade.ZIndex = 0
shade.Visible = false
local target = Instance.new("Part")
target.Name = "Lichtkegel"
target.Size = Vector3.one * 0.1
target.Anchored = true
target.CanCollide = false
target.CanTouch = false
target.CanQuery = false
target.Transparency = 1
target.Parent = workspace
local beam = Instance.new("SpotLight")
beam.Angle = 67
beam.Range = 58
beam.Brightness = 4
beam.Color = Color3.fromRGB(255, 230, 194)
beam.Shadows = true
beam.Enabled = false
beam.Parent = target
local on = true
local function action(key, state)
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if key == "Lampe" then
		if me:GetAttribute("Versteckt") then
			remote:FireServer("Raus")
		else
			on = not on
		end
	else
		remote:FireServer(me:GetAttribute("Tempo") == key and "Schritt" or key)
	end
	return Enum.ContextActionResult.Sink
end
for i, v in { { "Lampe", Enum.KeyCode.F }, { "Rennen", Enum.KeyCode.LeftShift }, { "Schleichen", Enum.KeyCode.C } } do
	binding:BindAction(v[1], action, true, v[2])
	binding:SetTitle(v[1], v[1])
	binding:SetPosition(v[1], UDim2.new(1, -75 - (i - 1) * 75, 1, -160))
end
me:GetAttributeChangedSignal("Lampe"):Connect(function()
	on = true
end)
me:GetAttributeChangedSignal("Versteckt"):Connect(function()
	binding:SetTitle("Lampe", me:GetAttribute("Versteckt") and "Raus" or "Lampe")
end)
local bars = {}
local drops = {}
for _, v in tags:GetTagged("Tafel") do
	bars[v] = v.CFrame
end
for _, v in tags:GetTagged("Tropfen") do
	drops[v] = v.CFrame
end
local powered = false
local beltTime = 0
local function update()
	local hidden = me:GetAttribute("Versteckt")
	local caught = me:GetAttribute("Statue")
	local objective = map:GetAttribute("Aufgabe") or cfg.Start
	powered = map:GetAttribute("Strom") == true
	local phase = map:GetAttribute("Phase")
	local playing = phase ~= "Sieg" and phase ~= "Verloren"
	if phase == "Kuehlen" then
		objective ..= "  " .. math.max(0, math.ceil((map:GetAttribute("GussBis") or 0) - workspace:GetServerTimeNow())) .. " s"
	end
	local alarm = phase == "Tor" or phase == "Flucht"
	taskText.BackgroundColor3 = alarm and Color3.fromRGB(123, 32, 16) or Color3.fromRGB(24, 18, 16)
	taskText.Text = objective
	stamina.Size = UDim2.new((me:GetAttribute("Kraft") or 100) / 200, 0, 0, 4)
	shade.Visible = caught or hidden or false
	shade.BackgroundTransparency = hidden and 0.52 or 0.28
	local info = {}
	for _, p in players:GetPlayers() do
		if p:GetAttribute("Statue") then
			table.insert(info, "Statue • " .. math.floor(100 * (p:GetAttribute("Rettung") or 0) / cfg.Rettung) .. "%")
		else
			table.insert(info, p:GetAttribute("Versteckt") and "Versteckt" or "Frei")
		end
	end
	team.Text = map:GetAttribute("Solo") and ("Leben  " .. (me:GetAttribute("Leben") or 3))
		or table.concat(info, "   /   ")
	if not playing then
		hint.Text = "Neue Runde in Kürze"
	elseif hidden then
		hint.Text = input.TouchEnabled and "Im Spind • Raus antippen" or "Im Spind • F zum Verlassen"
	elseif table.find(info, "Frei") and #info > 1 and string.find(team.Text, "Statue") then
		hint.Text = "Rettung • 4 Sekunden neben der Statue bleiben"
	elseif caught then
		hint.Text = "Zu Schokolade geworden"
	elseif input.TouchEnabled then
		hint.Text = me:GetAttribute("Tempo") or ""
	else
		hint.Text = "F Licht    •    Shift Rennen    •    C Schleichen    •    E Benutzen"
	end
	for _, tag in { "Versteck", "Taschenlampe", "Fund", "Sicherungskasten", "Schluessel", "Kessel", "Ausgang" } do
		for _, v in tags:GetTagged(tag) do
			local use = v:FindFirstChildOfClass("ProximityPrompt")
			if not use then
				continue
			end
			local allowed = playing and not hidden and not caught
			if tag == "Schluessel" then
				allowed = allowed and phase == "Schluessel"
			elseif tag == "Kessel" then
				allowed = allowed and phase == "Rezept" and v:GetAttribute("Bereit")
			elseif tag == "Ausgang" then
				allowed = allowed and phase == "Flucht"
			elseif tag == "Sicherungskasten" then
				allowed = allowed and phase == "Strom" and map:GetAttribute("Einsetzbar")
			elseif tag == "Versteck" then
				local c = me.Character
				allowed = allowed
					and not v:GetAttribute("Besetzt")
					and c
					and c.PrimaryPart
					and c.PrimaryPart.Position.Z > v.Position.Z + 1.8
			elseif tag == "Taschenlampe" then
				allowed = allowed and not me:GetAttribute("Lampe") and v.Transparency == 0
			end
			use.Enabled = allowed == true
		end
	end
end
local alarmLights = tags:GetTagged("Alarm")
local elapsed = 0
game:GetService("RunService").RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local c = me.Character
	if not camera or not c or not c.PrimaryPart then
		return
	end
	local t = os.clock()
	if map:GetAttribute("Phase") == "Flucht" or map:GetAttribute("Phase") == "Tor" then
		for _, l in alarmLights do
			l.Brightness = 2.5 + 1.7 * math.sin(4 * t)
		end
	end
	elapsed += dt
	if elapsed > 0.15 then
		update()
		elapsed = 0
	end
	local pos = c.PrimaryPart.Position + Vector3.new(0, 1.35, 0)
	target.CFrame = CFrame.lookAt(pos, pos + camera.CFrame.LookVector)
	beam.Enabled = on
		and me:GetAttribute("Lampe") == true
		and not me:GetAttribute("Versteckt")
		and not me:GetAttribute("Statue")
	local monster = workspace:FindFirstChild(cfg.Monster)
	local close = monster and monster.PrimaryPart and (monster.PrimaryPart.Position - pos).Magnitude < 19
	beam.Brightness = close and math.sin(t * 6) > 0.85 and 1.6 or 4
	for v, cf in drops do
		v.CFrame = cf - Vector3.new(0, 6.7 * (t % 1) ^ 2, 0)
	end
	beltTime = powered and beltTime + dt or 0
	for v, cf in bars do
		v.CFrame = powered and cf + Vector3.new((cf.X + 17 + beltTime * 6) % 34 - 17 - cf.X, 0, 0) or cf
	end
end)
