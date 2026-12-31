-- Wenn man gefangen wird: Choco-Alan springt ins Bild, danach läuft Schokolade über den Bildschirm.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Figur = require(script.Parent.Figur)

local spieler = Players.LocalPlayer
local Jumpscare = {}
local laeuft = false

local KOPFHOEHE = 4.45 -- Mitte des Gesichts über dem Boden
local WURZELHOEHE = 2.6

local function schokolade(gui: ScreenGui)
	local zufall = Random.new()
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for i = 0, 15 do
		local streifen = Instance.new("Frame")
		streifen.BorderSizePixel = 0
		streifen.BackgroundColor3 = Color3.fromRGB(38, 18, 9)
		streifen.Position = UDim2.fromScale(i / 16 - 0.01, -0.1)
		streifen.Size = UDim2.fromScale(0.085, 0)
		streifen.ZIndex = 2
		local ecke = Instance.new("UICorner")
		ecke.CornerRadius = UDim.new(0.5, 0)
		ecke.Parent = streifen
		streifen.Parent = gui
		task.delay(zufall:NextNumber(0, 0.45), function()
			TweenService:Create(streifen, info, { Size = UDim2.fromScale(0.085, 1.3) }):Play()
		end)
	end
end

local function sprung(gui: ScreenGui, vorlage: Model?)
	local kamera = workspace.CurrentCamera
	if not vorlage or not kamera then
		return
	end

	local kopie = vorlage:Clone()
	kopie:SetAttribute("Zustand", nil) -- sonst würde die Kopie doppelt bewegt
	for _, objekt in kopie:GetDescendants() do
		if objekt:IsA("Humanoid") or objekt:IsA("BaseScript") or objekt:IsA("Sound") then
			objekt:Destroy()
		end
	end
	local wurzel = kopie:FindFirstChild("HumanoidRootPart")
	if not wurzel then
		kopie:Destroy()
		return
	end
	wurzel.Anchored = true

	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 190, 150)
	licht.Range = 9
	licht.Brightness = 2.5
	local lampe = Instance.new("Part")
	lampe.Transparency = 1
	lampe.Anchored = true
	lampe.CanCollide, lampe.CanQuery, lampe.CanTouch = false, false, false
	lampe.Size = Vector3.one * 0.1
	licht.Parent = lampe

	local rot = Instance.new("Frame")
	rot.Size = UDim2.fromScale(1, 1)
	rot.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
	rot.BackgroundTransparency = 1
	rot.BorderSizePixel = 0
	rot.Parent = gui

	local alterTyp, start = kamera.CameraType, kamera.CFrame
	kamera.CameraType = Enum.CameraType.Scriptable
	local figur = Figur.neu(kopie)
	local dauer, t = 1.15, 0
	local zufall = Random.new()

	-- Kamera schaut waagerecht, damit das Gesicht immer genau im Bild landet
	local _, dreh = start:ToOrientation()
	local blick = CFrame.new(start.Position) * CFrame.Angles(0, dreh, 0)
	kopie.Parent = workspace

	while t < dauer do
		local dt = RunService.PreRender:Wait()
		t += dt
		local nah = 1 - (1 - math.min(t / 0.16, 1)) ^ 3 -- schießt in 0,16 Sekunden heran
		local abstand = 7 - 4.6 * nah
		local ort = blick * CFrame.new(0, WURZELHOEHE - KOPFHOEHE, -abstand) * CFrame.Angles(0, math.pi, 0)
		wurzel.CFrame = ort
		figur:schritt(dt, "Fang", 0, true)
		local wackeln = 0.09 * (1 - t / dauer)
		kamera.CFrame = blick
			* CFrame.new(zufall:NextNumber(-wackeln, wackeln), zufall:NextNumber(-wackeln, wackeln), 0)
			* CFrame.Angles(0, 0, zufall:NextNumber(-wackeln, wackeln) * 0.5)
		lampe.CFrame = blick * CFrame.new(0, -0.6, -0.6)
		lampe.Parent = workspace
		rot.BackgroundTransparency = 1 - 0.35 * math.abs(math.sin(t * 22)) * (1 - t / dauer)
	end

	rot:Destroy()
	task.delay(0.9, function() -- erst wegräumen, wenn die Schokolade alles verdeckt
		kopie:Destroy()
		lampe:Destroy()
		kamera.CameraType = alterTyp
	end)
end

function Jumpscare.zeigen(vorlage: Model?, wenigerGrusel: boolean)
	if laeuft then
		return
	end
	laeuft = true

	local gui = Instance.new("ScreenGui")
	gui.Name = "Jumpscare"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 100
	gui.ResetOnSpawn = false
	gui.Parent = spieler:WaitForChild("PlayerGui")

	if not wenigerGrusel then
		sprung(gui, vorlage)
	end
	schokolade(gui)
	task.wait(2.2)
	for _, streifen in gui:GetChildren() do
		if streifen:IsA("Frame") then
			TweenService:Create(streifen, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
		end
	end
	task.wait(0.9)
	gui:Destroy()
	laeuft = false
end

return Jumpscare
