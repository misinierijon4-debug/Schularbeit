-- Bewegt die Gelenke einer Monsterfigur nach den Vorgaben aus MonsterPosen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Posen = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterPosen"))

local Figur = {}
Figur.__index = Figur

function Figur.neu(modell: Model)
	return setmetatable({
		modell = modell,
		gelenke = {} :: { [string]: Motor6D },
		pose = Posen.berechne("Ruhe", 0, 0, 0),
		phase = 0,
		zeit = 0,
		tempo = 0,
		bild = -1,
	}, Figur)
end

function Figur.schritt(self, dt: number, zustand: string, tempo: number, sofort: boolean?)
	self.zeit += dt
	self.tempo += (tempo - self.tempo) * (1 - math.exp(-10 * dt))
	self.phase += Posen.schrittphase(zustand, self.tempo * dt)

	local ziel = Posen.berechne(zustand, self.zeit, self.phase, self.tempo)
	local neu = Posen.mische(self.pose, ziel, if sofort then 1 else 1 - math.exp(-14 * dt))
	if not sofort then
		-- Der Oberkörper bewegt sich nur 11 Mal pro Sekunde, das wirkt unnatürlich. Beine bleiben flüssig.
		local bild = math.floor(self.zeit * 11)
		local springen = bild ~= self.bild
		self.bild = bild
		local ruck = Posen.mische(self.pose, ziel, 0.75)
		for _, name in { "Neck", "Left Shoulder", "Right Shoulder" } do
			neu[name] = if springen then ruck[name] else self.pose[name]
		end
	end
	self.pose = neu

	for name, g in self.pose do
		local motor = self.gelenke[name]
		if not motor or not motor.Parent then
			local gefunden = self.modell:FindFirstChild(name, true)
			if not gefunden or not gefunden:IsA("Motor6D") then
				continue
			end
			motor = gefunden
			self.gelenke[name] = motor
		end
		motor.Transform = CFrame.new(0, g.hoch, 0) * CFrame.Angles(math.rad(g.x), math.rad(g.y), math.rad(g.z))
	end
end

return Figur
