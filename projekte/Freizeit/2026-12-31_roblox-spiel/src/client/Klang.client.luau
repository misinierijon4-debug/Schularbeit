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

-- In Studio wechselt die Lobby im selben Server zur Fabrik. Vorher werden keine
-- Fabrikgeräusche erzeugt, auch nicht für Modelle mit „Zustand“ in anderen Nächten.
local betriebswechsel = ReplicatedStorage:GetAttributeChangedSignal("Betriebsart")
while ReplicatedStorage:GetAttribute("Betriebsart") ~= "Spiel" do
	betriebswechsel:Wait()
end

local spieler = Players.LocalPlayer
local zufall = Random.new()

local gruppe = Instance.new("SoundGroup")
gruppe.Name = "ChocoAlan"
gruppe.Parent = SoundService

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
local schrei, statue, befreit, schreck = ton("Schrei"), ton("Statue"), ton("Befreit"), ton("Schreck")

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
local function fabrikAktiv()
	local reise = spieler:GetAttribute("Reise")
	return ReplicatedStorage:GetAttribute("Betriebsart") == "Spiel"
		and not workspace:FindFirstChild("Film")
		and (reise == nil or reise == "fehler")
end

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
	karte = workspace:FindFirstChild("Fabrik")
	local objekt = workspace:FindFirstChild("ChocoAlan")
	if
		objekt
		and objekt:IsA("Model")
		and objekt.PrimaryPart
		and objekt:GetAttribute("Zustand")
		and not monster[objekt]
	then
		monster[objekt] = neuesMonster(objekt.PrimaryPart)
	end
	local anzahl = 0
	for teil, tonspur in tropfen do
		if karte and teil:IsDescendantOf(karte) then
			anzahl += 1
		else
			tonspur:Destroy()
			tropfen[teil] = nil
		end
	end
	for _, teil in CollectionService:GetTagged("Tropfen") do
		if anzahl < 3 and karte and teil:IsDescendantOf(karte) and not tropfen[teil] and teil:IsA("BasePart") then
			anzahl += 1
			tropfen[teil] = ton("Tropfen", teil, 32)
			tropfen[teil].PlaybackSpeed = 0.85 + 0.1 * anzahl -- damit nicht alle gleichzeitig tropfen
		end
	end
end

-- Der Schatten, der kurz im Dunkeln steht
workspace.ChildAdded:Connect(function(objekt)
	if fabrikAktiv() and objekt.Name == "Erscheinung" and not spieler:GetAttribute("Statue") then
		schreck:Play()
	end
end)

local warStatue = spieler:GetAttribute("Statue") == true
spieler:GetAttributeChangedSignal("Statue"):Connect(function()
	local vorher = warStatue
	warStatue = spieler:GetAttribute("Statue") == true
	if not fabrikAktiv() then
		return
	end
	if warStatue then
		if spieler:GetAttribute("Grund") ~= "Welle" then
			schrei:Play()
			task.wait(1)
		end
		if fabrikAktiv() and spieler:GetAttribute("Statue") then
			statue:Play()
		end
	elseif vorher then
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
	if ort and fabrikAktiv() then
		quelle.Position = ort
		kichern:Play()
	else
		kichern:Stop()
	end
end)
local naechsteSuche = 0

RunService.Heartbeat:Connect(function(dt)
	local jetzt = os.clock()
	local darf = fabrikAktiv()
	if darf and jetzt > naechsteSuche then
		naechsteSuche = jetzt + 0.5
		suche()
	end
	local start = darf and karte and karte.Parent == workspace and karte:GetAttribute("Welle")
	blende(rohre, start and math.clamp(1 - (start - workspace:GetServerTimeNow()) / 13, 0.15, 1) or 0, dt)
	local phase = if darf and karte and karte.Parent == workspace then karte:GetAttribute("Phase") else nil
	if phase ~= letztePhase then
		phaseGewechselt(phase)
	end
	local spielt = phase ~= nil and phase ~= "Sieg" and phase ~= "Verloren"
	for _, s in tropfen do
		if spielt and not s.IsPlaying then
			s:Play()
		elseif not spielt and s.IsPlaying then
			s:Stop()
		end
	end
	local gefangen = spieler:GetAttribute("Statue") == true

	local figur = spieler.Character
	local ich = figur and figur.PrimaryPart
	local jagdAbstand = math.huge
	for modell, m in monster do
		local wurzel = modell.PrimaryPart
		if modell.Parent ~= workspace or not wurzel then
			m.atem:Stop()
			monster[modell] = nil
			continue
		end
		if not spielt then
			if m.atem.IsPlaying then
				m.atem:Stop()
			end
			continue
		end
		if not m.atem.IsPlaying then
			m.atem:Play()
		end
		bewege(m, modell, wurzel, dt)
		if ich and m.zustand == "Jagd" then
			jagdAbstand = math.min(jagdAbstand, (wurzel.Position - ich.Position).Magnitude)
		end
	end

	local jagd = spielt and not gefangen and jagdAbstand < 75
	blende(nacht, if spielt then Toene.Laut.Fabriknacht else 0, dt)
	-- Musik.client.luau spielt die neue Jagdmusik, sobald sie geladen ist
	blende(musik, if jagd and not Geraeusch.hat("Jagd") then Toene.Laut.Jagdmusik else 0, dt)
	blende(alarm, if phase == "Tor" or phase == "Flucht" then Toene.Laut.Alarm else 0, dt)
end)
