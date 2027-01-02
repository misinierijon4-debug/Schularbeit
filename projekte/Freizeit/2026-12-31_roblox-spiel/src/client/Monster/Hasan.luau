-- Bewegt Hasan: liest Zustand, ZustandSeit und Weg vom Modell, rechnet die Haltung mit HasanPosen aus und
-- stellt die Gelenke. Dazu Riss, Konfetti und Staub beim Enttarnen.
-- Noch nicht angeschlossen, siehe figuren/hasan/bewegung/README.md.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Posen = require(Shared:WaitForChild("HasanPosen"))
local Bewegung = require(Shared:WaitForChild("Level"):WaitForChild("HasanBewegung"))

local Hasan = {}
Hasan.__index = Hasan

function Hasan.neu(modell: Model)
	return setmetatable({
		modell = modell,
		gelenke = {} :: { [string]: Motor6D },
		zustand = nil :: string?,
		phase = 0,
		tempo = 0,
		kurve = 0,
		richtung = nil :: Vector3?,
		haltung = nil :: any,
		vorher = nil :: any,
		seitBild = 0,
	}, Hasan)
end

local function stelle(self, haltung)
	for name, g in Posen.gelenke(haltung) do
		local motor = self.gelenke[name]
		if not motor or not motor.Parent then
			local gefunden = self.modell:FindFirstChild(name, true)
			if not gefunden or not gefunden:IsA("Motor6D") then
				continue
			end
			motor = gefunden
			self.gelenke[name] = motor
		end
		local d, o = g.dreh, g.ort
		motor.Transform = CFrame.new(o.x, o.y, o.z, d.x, d.y, d.z, d.w)
	end
end

-- Einmal je Bild vor der Physik. `jetzt` = workspace:GetServerTimeNow(), `entfernung` = Studs bis zur Kamera.
-- `v` ist die Geschwindigkeit der Wurzel in Studs je Sekunde.
function Hasan.schritt(self, dt: number, jetzt: number, v: Vector3, entfernung: number)
	local zustand = self.modell:GetAttribute("Zustand") or "Streife"
	local zeit = self.modell:GetAttribute("Posenzeit")
		or self.modell:GetAttribute("Schrittzeit")
		or math.max(0, jetzt - (self.modell:GetAttribute("ZustandSeit") or jetzt))
	if zustand ~= self.zustand then
		self.vorher = self.haltung -- aus der letzten Haltung weich in die neue
		self.zustand = zustand
		self.phase = Bewegung.EINSATZ[zustand] or 0
	end

	local eben = Vector3.new(v.X, 0, v.Z)
	local tempo = eben.Magnitude
	self.tempo += (tempo - self.tempo) * (1 - math.exp(-10 * dt))
	self.phase += Posen.schlaege(zustand, tempo * dt, self.tempo)
	-- Kurve: wie stark sich die Laufrichtung je Stud dreht, damit die Füße auch im Bogen stehen bleiben
	if tempo > 1 then
		local r, alt = eben.Unit, self.richtung
		if alt then
			local kurve = math.clamp(math.asin(math.clamp(alt:Cross(r).Y, -1, 1)) / (tempo * dt), -0.2, 0.2)
			self.kurve += (kurve - self.kurve) * (1 - math.exp(-8 * dt))
		end
		self.richtung = r
	else
		self.kurve = 0
		self.richtung = nil
	end

	self.seitBild += dt
	if entfernung > Bewegung.FERN and self.haltung and self.seitBild < 1 / Bewegung.FERN_RATE then
		return
	end
	self.seitBild = 0

	local haltung = Posen.haltung(zustand, zeit, self.phase, self.tempo, self.kurve)
	local weich = Bewegung.UEBERGANG[zustand] or Bewegung.UEBERGANG.Streife
	if self.vorher and zeit < weich then
		haltung = Posen.uebergang(self.vorher, haltung, zeit / weich)
	end
	self.haltung = haltung
	stelle(self, haltung)
end

-- Der Riss im Gesicht der Kopie: Ecken im Zickzack, gemessen in Kopfgrößen ab der Kopfmitte (rechts, oben)
local RISS = { { 0.14, 0.5 }, { 0.02, 0.26 }, { 0.13, 0.16 }, { -0.1, -0.14 }, { 0.02, -0.22 }, { -0.08, -0.46 } }

-- Zeigt den Riss auf dem Kopf der Kopie. Verschwindet mit der Kopie.
function Hasan.riss(kopf: BasePart)
	for i = 1, #RISS - 1 do
		local a = Vector3.new(RISS[i][1] * kopf.Size.X, RISS[i][2] * kopf.Size.Y, -kopf.Size.Z / 2)
		local b = Vector3.new(RISS[i + 1][1] * kopf.Size.X, RISS[i + 1][2] * kopf.Size.Y, -kopf.Size.Z / 2)
		for _, schicht in { { 0.09, 0.02, Color3.fromRGB(10, 5, 4) }, { 0.03, 0.035, Color3.fromRGB(255, 122, 26) } } do
			local teil = Instance.new("Part")
			teil.Name = "Riss"
			teil.Size = Vector3.new(schicht[1], (b - a).Magnitude + 0.04, 0.03)
			teil.Color = schicht[3]
			teil.Material = if schicht[1] < 0.05 then Enum.Material.Neon else Enum.Material.SmoothPlastic
			teil.CanCollide, teil.CanTouch, teil.CanQuery, teil.CastShadow = false, false, false, false
			teil.Massless = true
			local mitte = (a + b) / 2 - Vector3.new(0, 0, schicht[2])
			teil.CFrame = kopf.CFrame * CFrame.new(mitte) * CFrame.Angles(0, 0, math.atan2(a.X - b.X, b.Y - a.Y))
			local naht = Instance.new("WeldConstraint")
			naht.Part0, naht.Part1 = kopf, teil
			naht.Parent = teil
			teil.Parent = kopf
		end
	end
end

local FARBEN = {
	Color3.fromRGB(216, 52, 44),
	Color3.fromRGB(232, 185, 58),
	Color3.fromRGB(233, 226, 208),
	Color3.fromRGB(63, 127, 192),
}

-- Wolke aus Konfetti und Staub an der Stelle der Kopie, zusammen höchstens 40 Partikel. Räumt sich selbst auf.
function Hasan.wolke(ort: CFrame, eltern: Instance)
	local kern = Instance.new("Part")
	kern.Name = "Konfetti"
	kern.Anchored = true
	kern.Transparency = 1
	kern.CanCollide, kern.CanTouch, kern.CanQuery = false, false, false
	kern.Size = Vector3.new(2.4, 4, 1)
	kern.CFrame = ort
	kern.Parent = eltern
	for i, farbe in FARBEN do
		local p = Instance.new("ParticleEmitter")
		p.Enabled = false
		p.Color = ColorSequence.new(farbe)
		p.Size = NumberSequence.new(0.16)
		p.Lifetime = NumberRange.new(1.4, 2.2)
		p.Speed = NumberRange.new(5, 13)
		p.SpreadAngle = Vector2.new(75, 75)
		p.Acceleration = Vector3.new(0, -11, 0)
		p.Drag = 1.6
		p.Rotation = NumberRange.new(0, 360)
		p.RotSpeed = NumberRange.new(-400, 400)
		p.LightInfluence = 1
		p.Parent = kern
		p:Emit(math.floor(Bewegung.KONFETTI / #FARBEN) + (if i <= Bewegung.KONFETTI % #FARBEN then 1 else 0))
	end
	local staub = Instance.new("ParticleEmitter")
	staub.Enabled = false
	staub.Texture = "rbxasset://textures/particles/smoke_main.dds"
	staub.Color = ColorSequence.new(Color3.fromRGB(150, 130, 112))
	staub.Size = NumberSequence.new(2, 5)
	staub.Transparency = NumberSequence.new(0.5, 1)
	staub.Lifetime = NumberRange.new(0.6, 0.9)
	staub.Speed = NumberRange.new(1, 3)
	staub.LightInfluence = 1
	staub.Parent = kern
	staub:Emit(Bewegung.STAUB)
	task.delay(3, function()
		kern:Destroy()
	end)
end

return Hasan
