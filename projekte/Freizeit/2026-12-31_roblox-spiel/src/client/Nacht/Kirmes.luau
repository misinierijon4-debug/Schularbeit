-- Einstieg beim Spieler für Nacht 2 „Hasans Kirmes“.
-- Setzt Mondlicht & Nachtnebel aus kirmes.project.json, aktiviert Taschenlampe, Rennen,
-- Sprachschilder (DE/FR), bewegliche Fahrgeschäfte (Karussell, Riesenrad, Tore, Kassierer)
-- und startet das Kirmes-HUD inkl. Intro-Kamera.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Client = script.Parent.Parent

local M = {
	LICHT = {
		ClockTime = 3.4,
		Brightness = 0.8,
		ColorShift_Top = Color3.new(0.5, 0.68, 1),
		Ambient = Color3.new(0.015, 0.014, 0.018),
		OutdoorAmbient = Color3.new(0.016, 0.021, 0.034),
	},
	DUNST = {
		Density = 0.42,
		Haze = 1.25,
		Glare = 0,
		Color = Color3.new(0.034, 0.044, 0.066),
		Decay = Color3.new(0.02, 0.026, 0.04),
	},
	FABRIK = { "Klang", "Musik", "Monster" },
}

local function versteckeFremdsprache(karte: Instance, fr: boolean)
	local erwuenscht = fr and "fr" or "de"
	for _, o in karte:GetDescendants() do
		local spr = o:GetAttribute("Sprache")
		if spr == "de" or spr == "fr" then
			local zeigen = (spr == erwuenscht)
			for _, d in o:GetDescendants() do
				if d:IsA("BasePart") and d.Name ~= "Platz" then
					d.LocalTransparencyModifier = zeigen and 0 or 1
				elseif d:IsA("SurfaceGui") then
					d.Enabled = zeigen
				end
			end
		end
	end
end

local function baueTaschenlampe(me: Player)
	local halter = Instance.new("Part")
	halter.Name = "KirmesTaschenlampe"
	halter.Size = Vector3.one * 0.1
	halter.Anchored = true
	halter.CanCollide = false
	halter.CanTouch = false
	halter.CanQuery = false
	halter.Transparency = 1
	halter.Parent = workspace

	local kegel = Instance.new("SpotLight")
	kegel.Name = "Kegel"
	kegel.Angle = 84
	kegel.Range = 64
	kegel.Brightness = 4.6
	kegel.Color = Color3.fromRGB(255, 232, 196)
	kegel.Shadows = true
	kegel.Enabled = true
	kegel.Parent = halter

	local streu = Instance.new("SpotLight")
	streu.Name = "Streulicht"
	streu.Angle = 135
	streu.Range = 34
	streu.Brightness = 1.5
	streu.Color = Color3.fromRGB(255, 224, 184)
	streu.Shadows = false
	streu.Enabled = true
	streu.Parent = halter

	local an = true
	me:SetAttribute("KirmesLampeAn", true)
	me:GetAttributeChangedSignal("KirmesLampeAn"):Connect(function()
		an = me:GetAttribute("KirmesLampeAn") ~= false
	end)

	UserInputService.InputBegan:Connect(function(inp, verarbeitet)
		if verarbeitet then
			return
		end
		if inp.KeyCode == Enum.KeyCode.F then
			an = not an
			me:SetAttribute("KirmesLampeAn", an)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local kam = workspace.CurrentCamera
		if not kam or not halter.Parent then
			return
		end
		local dunkel = workspace:FindFirstChild("Kirmes") and workspace.Kirmes:GetAttribute("Dunkel") == true
		local film = me:GetAttribute("FilmLaeuft") == true
		local aktiv = an and not dunkel and not film
		kegel.Enabled = aktiv
		streu.Enabled = aktiv
		halter.CFrame = kam.CFrame
	end)
end

-- Die Meshes werden serverseitig aus der unveränderten Karte nachgeladen.
-- Der Client hat das Fahrgeschäft zu diesem Zeitpunkt bereits gedreht. Ein
-- neuer MeshPart muss deshalb einmal aus der Ruhelage in den aktuellen Pivot.
-- Die Korrektur ist absolut (auch zweimal aufgerufen kein Versatz).
function M.bindeBauteilNachlauf(modell, basis)
	if not modell or not basis then
		return
	end
	modell.DescendantAdded:Connect(function(d)
		if not d:IsA("MeshPart") then
			return
		end
		local function ausrichten()
			local ruhe = d:GetAttribute("BauteilRuhe")
			if typeof(ruhe) == "CFrame" and d.Anchored and d:IsDescendantOf(modell) then
				d.CFrame = modell:GetPivot() * basis:ToObjectSpace(ruhe)
			end
		end
		-- Attribute können zusammen mit oder kurz nach dem Mesh eintreffen.
		if typeof(d:GetAttribute("BauteilRuhe")) ~= "CFrame" then
			d:GetAttributeChangedSignal("BauteilRuhe"):Once(ausrichten)
		end
		ausrichten()
	end)
end

local function animiereWelt(karte: Instance, me: Player)
	local karussell = karte:FindFirstChild("Karussell")
	local scheibe = karussell and karussell:FindFirstChild("KarussellScheibe")
	local riesenrad = karte:FindFirstChild("Riesenrad")
	local rad = riesenrad and riesenrad:FindFirstChild("RiesenradRad")
	local haupttor = karte:FindFirstChild("Haupttor")
	local torL = haupttor and haupttor:FindFirstChild("TorfluegelLinks")
	local torR = haupttor and haupttor:FindFirstChild("TorfluegelRechts")
	local kasse = karte:FindFirstChild("Kassenhaus")
	local kassierer = kasse and kasse:FindFirstChild("KassiererGesicht")

	local basisScheibe = scheibe and scheibe:GetPivot()
	local basisRad = rad and rad:GetPivot()
	local basisTorL = torL and torL:GetPivot()
	local basisTorR = torR and torR:GetPivot()
	local basisKassierer = kassierer and kassierer:GetPivot()

	M.bindeBauteilNachlauf(scheibe, basisScheibe)
	M.bindeBauteilNachlauf(rad, basisRad)
	M.bindeBauteilNachlauf(torL, basisTorL)
	M.bindeBauteilNachlauf(torR, basisTorR)
	M.bindeBauteilNachlauf(kassierer, basisKassierer)

	local scheibenWinkel = 0
	local radWinkel = 0
	local torStand = 0

	RunService.RenderStepped:Connect(function(dt)
		if not karte.Parent then
			return
		end
		local phase = karte:GetAttribute("Phase") or "Einlass"
		local torOffen = karte:GetAttribute("TorOffen") == true

		-- Karussell: im Einlass rückwärts, danach sanft vorwärts, im Finale schneller
		if scheibe and basisScheibe then
			local tempo = if phase == "Einlass" then -0.45 elseif phase == "Finale" then 0.85 else 0.32
			scheibenWinkel += dt * tempo
			scheibe:PivotTo(basisScheibe * CFrame.Angles(0, scheibenWinkel, 0))
		end

		-- Riesenrad dreht langsam im Nachthimmel
		if rad and basisRad then
			radWinkel += dt * 0.14
			rad:PivotTo(basisRad * CFrame.Angles(0, 0, radWinkel))
		end

		-- Haupttor: im Einlass zu, im Finale nach dem Riesenrad weit offen
		local zielTor = torOffen and 1 or 0
		torStand += (zielTor - torStand) * math.min(1, dt * 3)
		if torL and basisTorL then
			torL:PivotTo(basisTorL * CFrame.Angles(0, -torStand * 1.35, 0))
		end
		if torR and basisTorR then
			torR:PivotTo(basisTorR * CFrame.Angles(0, torStand * 1.35, 0))
		end

		-- Kassierer dreht langsam den Kopf Richtung Spieler
		if kassierer and basisKassierer and me.Character and me.Character.PrimaryPart then
			local pos = me.Character.PrimaryPart.Position
			local diff = pos - basisKassierer.Position
			if diff.Magnitude < 35 then
				local ziel = math.atan2(diff.X, diff.Z)
				kassierer:PivotTo(CFrame.new(basisKassierer.Position) * CFrame.Angles(0, ziel, 0))
			end
		end
	end)
end

local function bindeLaufen(me: Player)
	local rennt = false
	UserInputService.InputBegan:Connect(function(inp, verarbeitet)
		if not verarbeitet and inp.KeyCode == Enum.KeyCode.LeftShift then
			rennt = true
			me:SetAttribute("KirmesRennt", true)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.LeftShift then
			rennt = false
			me:SetAttribute("KirmesRennt", false)
		end
	end)
	RunService.Heartbeat:Connect(function()
		local c = me.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if not h then
			return
		end
		local gefangen = me:GetAttribute("Gefangen") == true
		local film = me:GetAttribute("FilmLaeuft") == true
		local willRennen = rennt or me:GetAttribute("KirmesRennt") == true
		if gefangen or film then
			h.WalkSpeed = 0
		else
			h.WalkSpeed = willRennen and 24 or 14
		end
	end)
end

function M.start()
	local me = Players.LocalPlayer
	for _, name in M.FABRIK do
		local skript = Client:FindFirstChild(name)
		if skript then
			skript.Enabled = false
		end
	end
	for _, o in SoundService:GetChildren() do
		if o:IsA("SoundGroup") then
			o.Volume = 0
		end
	end
	for k, v in M.LICHT do
		Lighting[k] = v
	end
	local dunst = Lighting:FindFirstChild("Dunst")
	if dunst then
		for k, v in M.DUNST do
			dunst[k] = v
		end
	end

	local karte = workspace:WaitForChild("Kirmes")
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local texte = require(shared:WaitForChild("Kirmes"):WaitForChild("Texte"))
	local sprache = require(shared:WaitForChild("Sprache"))
	require(Client:WaitForChild("PromptSprache")).binde(karte, me, function(text)
		return texte.FR[text] or (sprache.franzoesisch(text))
	end)
	versteckeFremdsprache(karte, me:GetAttribute("Sprache") == "fr")
	me:GetAttributeChangedSignal("Sprache"):Connect(function()
		versteckeFremdsprache(karte, me:GetAttribute("Sprache") == "fr")
	end)
	karte.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			local eltern = d.Parent
			local spr = eltern and eltern:GetAttribute("Sprache")
			if spr == "de" or spr == "fr" then
				local erwuenscht = me:GetAttribute("Sprache") == "fr" and "fr" or "de"
				d.LocalTransparencyModifier = (spr == erwuenscht) and 0 or 1
			end
		end
	end)

	baueTaschenlampe(me)
	bindeLaufen(me)
	animiereWelt(karte, me)
	require(script.Parent:WaitForChild("Gegnerbild")).binde(karte, me, "Hasan", RunService.RenderStepped)

	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	while not ReplicatedStorage:FindFirstChild("Kirmes") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Kirmes"):WaitForChild("Start")).start(karte)
end

return M
