-- Einstieg beim Spieler für Nacht 3 „Roans Nachsitzen“.
-- Setzt Schul-Beleuchtung aus nachsitzen.project.json, aktiviert Taschenlampe, Rennen,
-- übersetzt Schilder auf Französisch und startet Schule + Nachsitzen-HUD.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Client = script.Parent.Parent

local M = {
	LICHT = {
		ClockTime = 3.0,
		Brightness = 0.25,
		Ambient = Color3.new(0.016, 0.017, 0.02),
		OutdoorAmbient = Color3.new(0.014, 0.016, 0.024),
	},
	DUNST = {
		Density = 0.36,
		Haze = 1.1,
		Glare = 0,
		Color = Color3.new(0.026, 0.028, 0.032),
		Decay = Color3.new(0.018, 0.02, 0.024),
	},
	FABRIK = { "Klang", "Musik", "Monster" },
}

local function uebersetzeSchilder(karte: Instance, fr: boolean)
	local texte =
		require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Level"):WaitForChild("NachsitzenTexte"))
	for _, o in karte:GetDescendants() do
		if o:IsA("TextLabel") then
			local orig = o:GetAttribute("OriginalText")
			if type(orig) ~= "string" then
				orig = o.Text
				o:SetAttribute("OriginalText", orig)
			end
			o.Text = (fr and texte[orig]) and texte[orig] or orig
		end
	end
end

local function baueTaschenlampe(me: Player)
	local halter = Instance.new("Part")
	halter.Name = "SchuleTaschenlampe"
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
	kegel.Range = 58
	kegel.Brightness = 4.4
	kegel.Color = Color3.fromRGB(255, 234, 200)
	kegel.Shadows = true
	kegel.Enabled = true
	kegel.Parent = halter

	local streu = Instance.new("SpotLight")
	streu.Name = "Streulicht"
	streu.Angle = 135
	streu.Range = 30
	streu.Brightness = 1.4
	streu.Color = Color3.fromRGB(255, 226, 186)
	streu.Shadows = false
	streu.Enabled = true
	streu.Parent = halter

	local an = true
	me:SetAttribute("SchuleLampeAn", true)
	me:GetAttributeChangedSignal("SchuleLampeAn"):Connect(function()
		an = me:GetAttribute("SchuleLampeAn") ~= false
	end)

	UserInputService.InputBegan:Connect(function(inp, verarbeitet)
		if not verarbeitet and inp.KeyCode == Enum.KeyCode.F then
			an = not an
			me:SetAttribute("SchuleLampeAn", an)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local kam = workspace.CurrentCamera
		if not kam or not halter.Parent then
			return
		end
		local schule = workspace:FindFirstChild("Nachsitzen")
		local musikDunkel = schule and schule:GetAttribute("Dunkel") == true
		local film = me:GetAttribute("FilmLaeuft") == true
		local aktiv = an and not musikDunkel and not film
		kegel.Enabled = aktiv
		streu.Enabled = aktiv
		halter.CFrame = kam.CFrame
	end)
end

local function bindeLaufen(me: Player)
	local rennt = false
	UserInputService.InputBegan:Connect(function(inp, verarbeitet)
		if not verarbeitet and inp.KeyCode == Enum.KeyCode.LeftShift then
			rennt = true
			me:SetAttribute("SchuleRennt", true)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.LeftShift then
			rennt = false
			me:SetAttribute("SchuleRennt", false)
		end
	end)
	RunService.Heartbeat:Connect(function()
		local c = me.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if not h then
			return
		end
		local film = me:GetAttribute("FilmLaeuft") == true
		local willRennen = rennt or me:GetAttribute("SchuleRennt") == true
		h.WalkSpeed = film and 0 or (willRennen and 23 or 14)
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

	local karte = workspace:WaitForChild("Nachsitzen")
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local texte = require(shared:WaitForChild("Schule"):WaitForChild("Texte"))
	local sprache = require(shared:WaitForChild("Sprache"))
	require(Client:WaitForChild("PromptSprache")).binde(karte, me, function(text)
		return texte.fr[text] or (sprache.franzoesisch(text))
	end)
	uebersetzeSchilder(karte, me:GetAttribute("Sprache") == "fr")
	me:GetAttributeChangedSignal("Sprache"):Connect(function()
		uebersetzeSchilder(karte, me:GetAttribute("Sprache") == "fr")
	end)

	baueTaschenlampe(me)
	bindeLaufen(me)
	require(script.Parent:WaitForChild("Gegnerbild")).binde(karte, me, "Roan", RunService.RenderStepped, function()
		return ReplicatedStorage:FindFirstChild("Roan")
	end, function(modell)
		return require(script.Parent:WaitForChild("RoanVorlage")).neu(modell)
	end)

	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	while not ReplicatedStorage:FindFirstChild("Nachsitzen") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Nachsitzen"):WaitForChild("Start")).start(karte)
end

return M
