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
beam.Angle = 46
beam.Range = 44
beam.Brightness = 2.6
beam.Color = Color3.fromRGB(255, 230, 194)
beam.Shadows = true
beam.Enabled = false
beam.Parent = target
local mood = require(script:WaitForChild("Stimmung")).neu(map, me, cfg.Stimmung)
local on = true

-- Im Spind sieht man nur durch die Lüftungsschlitze der Tür
local schlitze = Instance.new("Frame")
schlitze.Name = "Schlitze"
schlitze.Size = UDim2.fromScale(1, 1)
schlitze.BackgroundTransparency = 1
schlitze.ZIndex = 0
schlitze.Visible = false
schlitze.Parent = screen
for i = 0, 5 do
	local blech = Instance.new("Frame")
	blech.BorderSizePixel = 0
	blech.BackgroundColor3 = Color3.fromRGB(6, 7, 6)
	blech.Position = UDim2.fromScale(0, i == 0 and -0.3 or i * 0.18 - 0.06)
	blech.Size = UDim2.fromScale(1, i == 0 and 0.36 or i == 5 and 0.6 or 0.11)
	blech.ZIndex = 0
	blech.Parent = schlitze
end
local offeneTuer
local function spindblick(drin)
	if offeneTuer then
		for _, teil in offeneTuer:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.LocalTransparencyModifier = 0
			elseif teil:IsA("SurfaceGui") then
				teil.Enabled = true
			end
		end
		offeneTuer = nil
	end
	schlitze.Visible = drin
	local c = me.Character
	if not drin or not c or not c.PrimaryPart then
		return
	end
	local naechster, abstand = nil, math.huge
	for _, spind in tags:GetTagged("Versteck") do
		-- Die Figur wird erst kurz nach dem Attribut versetzt, steht aber schon direkt davor
		local d = (spind.Position - c.PrimaryPart.Position).Magnitude
		if d < abstand then
			naechster, abstand = spind, d
		end
	end
	if naechster then
		offeneTuer = naechster
		for _, teil in naechster:GetDescendants() do
			if teil:IsA("BasePart") then
				teil.LocalTransparencyModifier = 1
			elseif teil:IsA("SurfaceGui") then
				teil.Enabled = false
			end
		end
		local kamera = workspace.CurrentCamera
		kamera.CFrame = CFrame.lookAt(kamera.CFrame.Position, kamera.CFrame.Position + Vector3.zAxis)
	end
end
local function action(key, state)
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if key == "Lampe" then
		if me:GetAttribute("Versteckt") then
			remote:FireServer("Raus")
		else
			if me:GetAttribute("Lampe") then
				mood.klick()
				on = not on
			end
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
	spindblick(me:GetAttribute("Versteckt") == true)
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
	shade.Visible = caught == true
	shade.BackgroundTransparency = 0.28
	local info = {}
	for _, p in players:GetPlayers() do
		if p:GetAttribute("Statue") then
			table.insert(info, "Statue • " .. math.floor(100 * (p:GetAttribute("Rettung") or 0) / cfg.Rettung) .. "%")
		else
			table.insert(info, p:GetAttribute("Versteckt") and "Versteckt" or "Frei")
		end
	end
	team.Text = map:GetAttribute("Solo") and ("Leben  " .. (me:GetAttribute("Leben") or cfg.Leben))
		or table.concat(info, "   /   ")
	if not playing then
		hint.Text = "Neue Runde in Kürze"
	elseif hidden then
		hint.Text = input.TouchEnabled and "Im Spind • Raus antippen" or "Im Spind • F zum Verlassen"
	elseif table.find(info, "Frei") and #info > 1 and string.find(team.Text, "Statue") then
		hint.Text = "Rettung • " .. cfg.Rettung .. " Sekunden neben der Statue bleiben"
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

local elapsed = 0
game:GetService("RunService").RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera
	local c = me.Character
	if not camera or not c or not c.PrimaryPart then
		return
	end
	local t = os.clock()
	elapsed += dt
	if elapsed > 0.15 then
		update()
		elapsed = 0
	end
	-- Erste Person: Das Licht kommt aus der rechten Hand und folgt dem Blick leicht verzögert
	local pos = c.PrimaryPart.Position
	local ziel = camera.CFrame * CFrame.new(0.7, -0.5, -0.4)
	target.CFrame = CFrame.new(ziel.Position) * target.CFrame.Rotation:Lerp(ziel.Rotation, 1 - math.exp(-14 * dt))
	beam.Enabled = on
		and me:GetAttribute("Lampe") == true
		and not me:GetAttribute("Versteckt")
		and not me:GetAttribute("Statue")
	local monster = workspace:FindFirstChild(cfg.Monster)
	-- Der Boden bebt, wenn der Riese in der Nähe läuft
	local mensch = c:FindFirstChildOfClass("Humanoid")
	local alan = monster and monster.PrimaryPart
	if mensch then
		local beben = 0
		if alan and alan.AssemblyLinearVelocity.Magnitude > 2 and not me:GetAttribute("Statue") then
			beben = 0.16 * math.clamp(1 - (alan.Position - pos).Magnitude / 32, 0, 1) ^ 2
		end
		mensch.CameraOffset = Vector3.new(math.noise(t * 14, 1) * beben, math.noise(t * 14, 9) * beben, 0) * 2
	end
	beam.Brightness = mood.step(t, dt, camera, c, monster, powered)
	for v, cf in drops do
		v.CFrame = cf - Vector3.new(0, 6.7 * (t % 1) ^ 2, 0)
	end
	beltTime = powered and beltTime + dt or 0
	for v, cf in bars do
		v.CFrame = powered and cf + Vector3.new((cf.X + 17 + beltTime * 6) % 34 - 17 - cf.X, 0, 0) or cf
	end
end)
