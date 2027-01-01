-- Spielt die Musik in der Lobby und im Spiel und kurze Zeichen, wenn etwas gelingt.
-- Welches Stück passt, entscheidet shared/Musikwahl.luau. Im Film ist sie still, der hat eigene Musik.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local Toene = require(shared:WaitForChild("Toene"))
local Musikwahl = require(shared:WaitForChild("Musikwahl"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
if Toene.Musik == 0 then
	return
end
local spieler = Players.LocalPlayer
local LAUT = Toene.Musiklaut :: { [string]: number }

local gruppe = Instance.new("SoundGroup")
gruppe.Name = "Musik"
gruppe.Parent = SoundService

local function stueck(name)
	local s = Instance.new("Sound")
	s.Name = "Musik" .. name
	Geraeusch.abschnitt(s, name)
	s.Looped = true
	s.Volume = 0
	s.SoundGroup = gruppe
	s.Parent = SoundService
	return s
end
local stuecke = {}
for _, name in Musikwahl.STUECKE do
	stuecke[name] = stueck(name)
end
local welle = stueck("Welle")

local function zeichen(name, ort, laut, weite)
	if Geraeusch.hat(name) then
		local s = Geraeusch.spiele(name, ort, laut or LAUT.Zeichen, 1, weite)
		s.SoundGroup = gruppe
	end
end
local function blende(s, ziel, tempo, dt)
	s.Volume += (ziel - s.Volume) * (1 - math.exp(-tempo * dt))
	if ziel > 0.01 and not s.IsPlaying then
		s:Play()
	elseif ziel <= 0.01 and s.Volume < 0.005 and s.IsPlaying then
		s:Stop()
	end
end

-- Ein leises Klicken für die Knöpfe der Fenster. Nur sie sind „Modal“, die Knöpfe im Spiel bleiben, wie sie sind.
spieler:WaitForChild("PlayerGui").DescendantAdded:Connect(function(o)
	if o:IsA("TextButton") then
		o.Activated:Connect(function()
			if o.Modal then
				zeichen("Knopf", nil, 0.5)
			end
		end)
	end
end)

local AKTIV = { Strom = true, Rezept = true, Kuehlen = true, Schluessel = true, Flucht = true, Tor = true }
local function filmLaeuft()
	return workspace:FindFirstChild("Film") ~= nil
end
local letztePhase, ende = nil, 0
local function phaseGewechselt(phase)
	local war = letztePhase
	letztePhase = phase
	ende += 1
	if not AKTIV[war] or (not AKTIV[phase] and phase ~= "Sieg" and phase ~= "Verloren") then
		return
	end
	if AKTIV[phase] then
		zeichen("Geschafft")
		if phase == "Rezept" then
			zeichen("Strom", nil, 0.7)
		elseif phase == "Tor" then
			local tor = CollectionService:GetTagged("Ausgang")[1]
			zeichen("Rolltor", if tor and tor:IsA("BasePart") then tor else nil, 1, 160)
		end
		return
	end
	-- Schluss: erst Fang oder Schlussbild zu Ende, dann die Musik dazu
	local nr = ende
	task.wait(if phase == "Sieg" then 1.5 else 3)
	while filmLaeuft() and nr == ende do
		task.wait(0.2)
	end
	if nr == ende then
		zeichen(phase, nil, 0.7)
	end
end

-- Der Geist flüstert, bevor man ihn sieht
spieler:GetAttributeChangedSignal("GeistOrt"):Connect(function()
	local ort = spieler:GetAttribute("GeistOrt")
	if ort then
		zeichen("Fluestern", ort, 0.9, 45)
	end
end)

local karte, alans = nil, {}
local naechsteSuche, jagdBis = 0, 0
RunService.Heartbeat:Connect(function(dt)
	if not Geraeusch.hat("Suche") then
		return
	end
	local jetzt = os.clock()
	if jetzt > naechsteSuche then
		naechsteSuche = jetzt + 0.4
		karte = workspace:FindFirstChild("Fabrik")
		alans = {}
		for _, o in workspace:GetChildren() do
			if o:IsA("Model") and o:GetAttribute("Zustand") and o.PrimaryPart then
				table.insert(alans, o)
			end
		end
	end
	local art = ReplicatedStorage:GetAttribute("Betriebsart")
	local reise = spieler:GetAttribute("Reise")
	local still = filmLaeuft() or (reise ~= nil and reise ~= "fehler")
	local phase = if art == "Spiel" and karte and karte.Parent == workspace then karte:GetAttribute("Phase") else nil
	if phase ~= letztePhase then
		task.spawn(phaseGewechselt, phase)
	end
	local ich = spieler.Character and spieler.Character.PrimaryPart
	local abstand, jagd = math.huge, math.huge
	for _, alan in alans do
		local wurzel = alan.PrimaryPart
		if ich and wurzel and alan.Parent then
			local d = (wurzel.Position - ich.Position).Magnitude
			abstand = math.min(abstand, d)
			if alan:GetAttribute("Zustand") == "Jagd" then
				jagd = math.min(jagd, d)
			end
		end
	end
	local laut
	laut, jagdBis = Musikwahl.wahl({
		art = art,
		still = still,
		aktiv = AKTIV[phase] == true,
		phase = phase,
		gefangen = spieler:GetAttribute("Statue") == true,
		abstand = abstand,
		jagd = jagd,
		jagdBis = jagdBis,
		jetzt = jetzt,
	})
	for name, s in stuecke do
		-- Jagd und Flucht setzen schnell ein, alles andere kommt langsam aus dem Dunkeln
		blende(s, laut[name] * LAUT[name], (name == "Jagd" or name == "Flucht") and laut[name] > 0 and 4 or 1.3, dt)
	end
	local start = not still and AKTIV[phase] and karte:GetAttribute("Welle")
	local nah = start and math.clamp(1 - (start - workspace:GetServerTimeNow()) / 13, 0.1, 1) or 0
	blende(welle, nah * 0.7, 2, dt)
end)
