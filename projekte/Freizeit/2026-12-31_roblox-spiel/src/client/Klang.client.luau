-- Spielt Choco-Alans Geräusche. Alle stecken in einer einzigen Datei (siehe toene/README.md).
-- Liest nur Attribute: Monster "Zustand", Karte "Phase" und Spieler "Statue".
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local Toene = require(shared:WaitForChild("Toene"))
local Zeiten = require(shared:WaitForChild("ToeneZeiten")) :: { [string]: any }
local Posen = require(shared:WaitForChild("MonsterPosen"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))

if Toene.Nummer == 0 then
	return
end

local spieler = Players.LocalPlayer
local zufall = Random.new()

local gruppe = Instance.new("SoundGroup")
gruppe.Name = "ChocoAlan"
gruppe.Parent = SoundService

-- Diese einfachen Geräusche werden durch die neuen ersetzt
local stumm = Instance.new("SoundGroup")
stumm.Name = "Ersetzt"
stumm.Volume = 0
stumm.Parent = SoundService
local ERSETZT = { Puls = true, Nachschlag = true, Schritte = true }

local function ersetze(objekt: Instance)
	if objekt:IsA("Sound") and ERSETZT[objekt.Name] then
		objekt.SoundGroup = stumm
	end
end

local function ton(name: string, ort: Instance?, weite: number?): Sound
	local zeit = Zeiten[name]
	local s = Instance.new("Sound")
	s.Name = "Alan" .. name
	s.SoundId = "rbxassetid://" .. Toene.Nummer
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(zeit.von, zeit.bis)
	s.LoopRegion = NumberRange.new(zeit.von, zeit.bis)
	s.Looped = zeit.schleife
	s.Volume = (Toene.Laut :: any)[(string.gsub(name, "%d", ""))]
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 6
	s.RollOffMaxDistance = weite or 60
	s.SoundGroup = gruppe
	s.Parent = ort or SoundService
	return s
end

local function blende(s: Sound, ziel: number, dt: number)
	s.Volume += (ziel - s.Volume) * (1 - math.exp(-2.5 * dt))
	if ziel > 0 and not s.IsPlaying then
		s:Play()
	elseif ziel == 0 and s.Volume < 0.005 and s.IsPlaying then
		s:Stop()
	end
end

local nacht, musik, alarm = ton("Fabriknacht"), ton("Jagdmusik"), ton("Alarm")
nacht.Volume, musik.Volume, alarm.Volume = 0, 0, 0
local herz, schrei, statue, befreit, schreck =
	ton("Herzschlag"), ton("Schrei"), ton("Statue"), ton("Befreit"), ton("Schreck")

-- Monster: Atem, Schritte passend zur Beinbewegung, Kichern
local monster = {}

local function neuesMonster(wurzel: BasePart)
	local m = {
		atem = ton("Atem", wurzel, 38),
		schritte = {},
		kichern = {},
		phase = 0,
		tempo = 0,
		fuss = 0,
		zustand = "",
		sprung = nil :: number?,
		naechstesKichern = os.clock() + 8,
	}
	for i = 1, 4 do
		m.schritte[i] = ton("Schritt" .. i, wurzel, 65)
	end
	for i = 1, 3 do
		m.kichern[i] = ton("Kichern" .. i, wurzel, 110)
	end
	m.atem:Play()
	return m
end

local function kichere(m)
	m.kichern[zufall:NextInteger(1, 3)]:Play()
	m.naechstesKichern = os.clock() + zufall:NextNumber(12, 26)
end

-- Dabei kichert er nicht
local STILL = { Horchen = true, Jagd = true, Starren = true, Benommen = true }
local function bewege(m, modell: Model, wurzel: BasePart, dt: number)
	local zustand = modell:GetAttribute("Zustand") :: any
	if not table.find(Posen.ZUSTAENDE, zustand) then
		zustand = "Streife"
	end
	if zustand ~= m.zustand then
		if zustand == "Jagd" then
			kichere(m)
		end
		m.zustand = zustand
	end
	-- Beim Horchen ist es still. Genau das macht nervös.
	if not STILL[zustand] and os.clock() > m.naechstesKichern then
		kichere(m)
	end
	-- Er kam gerade irgendwo in der Nähe aus den Rohren
	local sprung = modell:GetAttribute("Sprung")
	if sprung ~= m.sprung then
		m.sprung = sprung
		kichere(m)
	end
	m.atem.Volume = if zustand == "Starren" then 0 else (Toene.Laut :: any).Atem
	m.atem.PlaybackSpeed = if zustand == "Jagd" then 1.2 else 0.8

	local v = wurzel.AssemblyLinearVelocity
	m.tempo += (Vector3.new(v.X, 0, v.Z).Magnitude - m.tempo) * (1 - math.exp(-10 * dt))
	m.phase += Posen.schrittphase(zustand, m.tempo * dt)
	-- Ein Fuß setzt auf, wenn die Beine am weitesten auseinander sind
	local fuss = math.floor(m.phase / math.pi + 0.5)
	if fuss ~= m.fuss then
		m.fuss = fuss
		if m.tempo > 1 then
			local s = m.schritte[fuss % 4 + 1]
			s.PlaybackSpeed = zufall:NextNumber(0.72, 0.82) -- schwere, tiefe Schritte
			s:Play()
		end
	end
end

-- Karte: das Modell mit dem Attribut "Phase"
local karte: Instance?
local letztePhase

local function phaseGewechselt(phase)
	if phase == "Schluessel" and letztePhase == "Kuehlen" then
		local ort = CollectionService:GetTagged("Schluessel")[1]
		local s = ton("Presse", if ort and ort:IsA("BasePart") then ort else nil, 90)
		s.Ended:Once(function()
			s:Destroy()
		end)
		s:Play()
	end
	letztePhase = phase
end

local tropfen: { [Instance]: Sound } = {}

local function suche()
	for _, objekt in workspace:GetChildren() do
		if not objekt:IsA("Model") then
			continue
		end
		if objekt:GetAttribute("Phase") then
			karte = objekt
		end
		local wurzel = objekt.PrimaryPart
		if objekt:GetAttribute("Zustand") and wurzel and not monster[objekt] then
			monster[objekt] = neuesMonster(wurzel)
			for _, teil in objekt:GetDescendants() do
				ersetze(teil)
			end
			objekt.DescendantAdded:Connect(ersetze)
		end
	end
	local anzahl = 0
	for teil in tropfen do
		if teil.Parent then
			anzahl += 1
		else
			tropfen[teil] = nil
		end
	end
	for _, teil in CollectionService:GetTagged("Tropfen") do
		if anzahl < 3 and not tropfen[teil] and teil:IsA("BasePart") then
			anzahl += 1
			tropfen[teil] = ton("Tropfen", teil, 32)
			tropfen[teil].PlaybackSpeed = 0.85 + 0.1 * anzahl -- damit nicht alle gleichzeitig tropfen
			tropfen[teil]:Play()
		end
	end
end

for _, objekt in SoundService:GetChildren() do
	ersetze(objekt)
end
SoundService.ChildAdded:Connect(ersetze)

-- Der Schatten, der kurz im Dunkeln steht
workspace.ChildAdded:Connect(function(objekt)
	if objekt.Name == "Erscheinung" and not spieler:GetAttribute("Statue") then
		schreck:Play()
	end
end)

spieler:GetAttributeChangedSignal("Statue"):Connect(function()
	if spieler:GetAttribute("Statue") then
		herz:Stop()
		if spieler:GetAttribute("Grund") ~= "Welle" then
			schrei:Play()
			task.wait(1)
		end
		if spieler:GetAttribute("Statue") then
			statue:Play()
		end
	else
		statue:Stop()
		befreit:Play()
	end
end)

local rohre = ton("Tropfen")
rohre.Volume = 0
rohre.PlaybackSpeed = 1.45
local quelle = Instance.new("Part")
quelle.Name = "Geiststimme"
quelle.Anchored = true
quelle.CanCollide = false
quelle.CanTouch = false
quelle.CanQuery = false
quelle.Transparency = 1
quelle.Parent = workspace
local kichern = ton("Kichern2", quelle, 35)
kichern.PlaybackSpeed = 1.43
kichern.Volume = 0.48
spieler:GetAttributeChangedSignal("GeistOrt"):Connect(function()
	local ort = spieler:GetAttribute("GeistOrt")
	if ort then
		quelle.Position = ort
		kichern:Play()
	else
		kichern:Stop()
	end
end)
local naechsteSuche, naechsterSchlag = 0, 0

RunService.Heartbeat:Connect(function(dt)
	local jetzt = os.clock()
	if jetzt > naechsteSuche then
		naechsteSuche = jetzt + 0.5
		suche()
	end
	local start = karte and karte:GetAttribute("Welle")
	blende(rohre, start and math.clamp(1 - (start - workspace:GetServerTimeNow()) / 13, 0.15, 1) or 0, dt)
	local phase = karte and karte:GetAttribute("Phase")
	if phase ~= letztePhase then
		phaseGewechselt(phase)
	end
	local spielt = phase ~= "Sieg" and phase ~= "Verloren"
	local gefangen = spieler:GetAttribute("Statue") == true

	local figur = spieler.Character
	local ich = figur and figur.PrimaryPart
	local abstand, jagdAbstand = math.huge, math.huge
	for modell, m in monster do
		local wurzel = modell.PrimaryPart
		if not modell.Parent or not wurzel then
			monster[modell] = nil
			continue
		end
		bewege(m, modell, wurzel, dt)
		if ich then
			local d = (wurzel.Position - ich.Position).Magnitude
			abstand = math.min(abstand, d)
			if m.zustand == "Jagd" then
				jagdAbstand = math.min(jagdAbstand, d)
			end
		end
	end

	local jagd = spielt and not gefangen and jagdAbstand < 75
	blende(nacht, if spielt then Toene.Laut.Fabriknacht else 0, dt)
	-- Musik.client.luau spielt die neue Jagdmusik, sobald sie geladen ist
	blende(musik, if jagd and not Geraeusch.hat("Jagd") then Toene.Laut.Jagdmusik else 0, dt)
	blende(alarm, if phase == "Tor" or phase == "Flucht" then Toene.Laut.Alarm else 0, dt)

	-- Je näher das Monster, desto schneller und lauter das Herz
	local naehe = math.clamp(1 - (abstand - 6) / 44, 0, 1)
	if spielt and not gefangen and naehe > 0 and jetzt > naechsterSchlag then
		herz.Volume = Toene.Laut.Herzschlag * (0.25 + 0.75 * naehe)
		herz.PlaybackSpeed = 1 + 0.35 * naehe
		herz:Play()
		naechsterSchlag = jetzt + 1.15 - 0.7 * naehe
	end
end)
