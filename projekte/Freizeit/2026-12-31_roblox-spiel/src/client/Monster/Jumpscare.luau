-- Wenn man gefangen wird: Choco-Alan springt ins Bild, danach läuft Schokolade über den Bildschirm.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Posen = require(game:GetService("ReplicatedStorage").Shared.MonsterPosen)
local Figur = require(script.Parent.Figur)

local spieler = Players.LocalPlayer
local Jumpscare = {}
local laeuft = false

-- Mitte des Gesichts, von der Wurzel aus gesehen, in der Haltung "Fang"
local GESICHT = CFrame.new(
	(
		CFrame.new(0, 3.55 - 2.6, 0)
		* CFrame.Angles(math.rad(Posen.FANG_RUMPF), 0, 0)
		* CFrame.new(0, 2.57, -0.12)
		* CFrame.Angles(math.rad(Posen.FANG_KOPF), 0, 0)
		* CFrame.new(0, 0.85, -0.6)
	).Position
)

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
			if not streifen.Parent then
				return
			end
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
		if objekt:IsA("BasePart") then
			objekt.CanCollide = false
			objekt.CanTouch = false
			objekt.CanQuery = false
		elseif objekt:IsA("Humanoid") or objekt:IsA("BaseScript") or objekt:IsA("Sound") then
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
	local beendet = false
	local function aufraeumen()
		if beendet then
			return
		end
		beendet = true
		kopie:Destroy()
		lampe:Destroy()
		rot:Destroy()
		if kamera.CameraType == Enum.CameraType.Scriptable then
			kamera.CFrame = start
			kamera.CameraType = alterTyp
		end
	end
	task.delay(3, aufraeumen) -- Kamera auch bei vorzeitigem Abbruch freigeben
	local zufall = Random.new()

	-- Kamera schaut waagerecht, damit das Gesicht immer genau im Bild landet
	local _, dreh = start:ToOrientation()
	local blick = CFrame.new(start.Position) * CFrame.Angles(0, dreh, 0)
	kopie.Parent = workspace

	while t < dauer do
		local dt = RunService.PreRender:Wait()
		if beendet then
			return
		end
		if not spieler:GetAttribute("Statue") or workspace.CurrentCamera ~= kamera then
			aufraeumen()
			return
		end
		t = math.min(dauer, t + dt)
		local nah = 1 - (1 - math.min(t / 0.16, 1)) ^ 3 -- schießt in 0,16 Sekunden heran
		local biss = math.clamp((t - 0.75) / 0.1, 0, 1) -- kurz vor Schluss schnappt er noch einmal zu
		local abstand = 8 - 5.7 * nah - 0.8 * biss
		local ort = blick * CFrame.new(0, 0, -abstand) * CFrame.Angles(0, math.pi, 0) * GESICHT:Inverse()
		-- Der eigene Körper darf die Sicht nicht verdecken
		if spieler.Character then
			for _, teil in spieler.Character:GetDescendants() do
				if teil:IsA("BasePart") then
					teil.LocalTransparencyModifier = 1
				end
			end
		end
		wurzel.CFrame = ort
		figur:schritt(dt, "Fang", 0, true)
		local wackeln = 0.16 * (1 - t / dauer)
		kamera.CFrame = blick
			* CFrame.new(zufall:NextNumber(-wackeln, wackeln), zufall:NextNumber(-wackeln, wackeln), 0)
			* CFrame.Angles(0, 0, zufall:NextNumber(-wackeln, wackeln) * 0.5)
		lampe.CFrame = blick * CFrame.new(0, -0.6, -0.6)
		lampe.Parent = workspace
		rot.BackgroundTransparency = 1 - 0.35 * math.abs(math.sin(t * 22)) * (1 - t / dauer)
	end

	rot.Visible = false
	task.delay(0.9, aufraeumen)
end

function Jumpscare.zeigen(vorlage: Model?)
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

	if spieler:GetAttribute("Grund") ~= "Welle" then
		sprung(gui, vorlage)
	end
	schokolade(gui)
	local seit = os.clock()
	while spieler:GetAttribute("Statue") and os.clock() - seit < 2.2 do
		task.wait(0.05)
	end
	for _, streifen in gui:GetChildren() do
		if streifen:IsA("Frame") then
			TweenService:Create(streifen, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
		end
	end
	task.wait(0.45)
	gui:Destroy()
	laeuft = false
end

return Jumpscare
