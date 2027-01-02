-- Bewegt Roan nach RoanPosen: Gelenke, gemaltes Gesicht, Kreidestriche und Staub.
-- Läuft nur, wenn jemand Roan.neu(modell) aufruft und jedes Bild figur:schritt(dt) ausführt.
-- Attribute am Modell: Zustand, ZustandSeit (Serverzeit), bei "Fehler" zusätzlich Schuldiger (Name des Spielers).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Posen = require(Shared:WaitForChild("RoanPosen"))
local Bewegung = require(Shared:WaitForChild("Level"):WaitForChild("RoanBewegung"))

local Roan = {}
Roan.__index = Roan

local KREIDE = Color3.fromRGB(238, 235, 224)
local FERN, FERNBILD = 90, 0.1 -- weiter weg nur noch 10 Haltungen pro Sekunde

------------------------------------------------------------------ Aufbau
-- Liest die Ruhehaltung aus dem Modell. So ist es egal, wie Roblox die Gelenke beim Import dreht oder vergrößert.
local function skelett(modell: Model)
	local knochen, lage = {}, {}
	for _, o in modell:GetDescendants() do
		if o:IsA("Bone") and Posen.ORT[o.Name] then
			knochen[o.Name] = o
		end
	end
	for _, name in Posen.GELENKE do -- Eltern stehen in der Liste immer vor ihren Kindern
		local b = knochen[name]
		assert(b, "Roan: Gelenk fehlt: " .. name)
		local eltern = lage[Posen.ELTERN[name]]
		lage[name] = if eltern then eltern * b.CFrame else b.CFrame
	end
	local function ort(name: string): Vector3
		return lage[name].Position
	end
	local rechts = (ort("Oberschenkel.R") - ort("Oberschenkel.L")).Unit
	local hoch = ort("Huefte") - (ort("Fuss.R") + ort("Fuss.L")) / 2
	hoch = (hoch - rechts * hoch:Dot(rechts)).Unit
	-- Beim Aufrichten hilft die Länge des Rumpfs: Wurzel liegt am Boden, Brust gerade darüber
	local achsen = CFrame.fromMatrix(Vector3.zero, rechts, hoch, rechts:Cross(hoch))
	local eigen = (Posen.ORT["Fuss.R"] + Posen.ORT["Fuss.L"]) / 2 - Posen.ORT.Huefte
	local kipp = math.atan2(eigen.Z, -eigen.Y)
	achsen *= CFrame.Angles(kipp, 0, 0)
	local mass = (ort("Kopf") - ort("Huefte")).Magnitude / (Posen.ORT.Kopf - Posen.ORT.Huefte).Magnitude
	local bezug = CFrame.new(ort("Huefte")) * achsen * CFrame.new(-Posen.ORT.Huefte * mass)
	local ruhe = {}
	for name, m in lage do
		ruhe[name] = bezug:Inverse() * m
	end
	return knochen, ruhe, mass, bezug
end
Roan.skelett = skelett -- für den Test

function Roan.neu(modell: Model)
	local knochen, ruhe, mass = skelett(modell)
	local teile = {}
	for _, o in modell:GetDescendants() do
		if o:IsA("BasePart") then
			teile[o.Name] = o
			if string.sub(o.Name, 1, 4) == "Glut" then
				o.Material = Enum.Material.Neon
			end
		end
	end
	if teile.Krawatte_jagd then
		teile.Krawatte_jagd.Transparency = 1
	end
	local ordner = Instance.new("Folder")
	ordner.Name = "RoansKreide"
	ordner.Parent = workspace
	local selbst = setmetatable({
		modell = modell,
		knochen = knochen,
		ruhe = ruhe,
		mass = mass,
		teile = teile,
		ordner = ordner,
		merk = Posen.gedaechtnis(),
		strecke = 0,
		warten = 0,
		tastzeit = 0,
		sichtbar = {},
		striche = {},
	}, Roan)
	local staub = Instance.new("ParticleEmitter")
	staub.Color = ColorSequence.new(KREIDE)
	staub.Transparency = NumberSequence.new(0.65, 1)
	staub.Size = NumberSequence.new(0.25, 0.9)
	staub.Lifetime = NumberRange.new(0.4, 0.9)
	staub.Speed = NumberRange.new(0.4, 1.4)
	staub.SpreadAngle = Vector2.new(180, 180)
	staub.Acceleration = Vector3.new(0, -2, 0)
	staub.Enabled = false
	local punkt = Instance.new("Attachment")
	punkt.Parent = workspace.Terrain
	staub.Parent = punkt
	selbst.staub, selbst.punkt = staub, punkt
	return selbst
end

------------------------------------------------------------------ Kreide
local function strichteil(ordner: Instance, dicke: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.Color = Enum.Material.SmoothPlastic, KREIDE
	p.Size = Vector3.one * dicke
	p.Parent = ordner
	return p
end
local function spanne(p: Part, a: Vector3, b: Vector3, dicke: number)
	local weit = (b - a).Magnitude
	if weit > 0.02 then
		p.Size = Vector3.new(dicke, dicke, weit)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end
end
function Roan.wolke(self, ort: Vector3, menge: number)
	self.punkt.WorldPosition = ort
	self.staub:Emit(menge)
end

-- Ein Strichstück reicht höchstens 6 Studs, dann beginnt das nächste. Zu alte verschwinden.
function Roan.wandstrich(self, ort: Vector3?)
	local jetzt = os.clock()
	while self.striche[1] and jetzt - self.striche[1].seit > Bewegung.Wand.bleibt do
		table.remove(self.striche, 1).teil:Destroy()
	end
	if not ort then
		self.offen = nil
		return
	end
	local s = self.offen
	if not s or (ort - s.von).Magnitude > 6 then
		local von = if s then s.bis else ort
		s = { von = von, bis = ort, seit = jetzt, teil = strichteil(self.ordner, 0.09) }
		table.insert(self.striche, s)
		if #self.striche > Bewegung.Wand.stuecke then
			table.remove(self.striche, 1).teil:Destroy()
		end
		self.offen = s
	end
	if (ort - s.bis).Magnitude > 0.05 then
		s.bis = ort
		s.seit = jetzt
		spanne(s.teil, s.von, s.bis, 0.09)
		self:wolke(ort, 1)
	end
end

------------------------------------------------------------------ Gesicht
function Roan.zeige(self, name: string, an: boolean)
	local teil = self.teile[name]
	if teil and self.sichtbar[name] ~= an then
		self.sichtbar[name] = an
		teil.Transparency = if an then 0 else 1
	end
end
local ARTEN = { "laecheln", "strich", "runde_augen", "wisch" }
function Roan.gesicht(self, felder: { [string]: string }, platte: number, klappe: number)
	local gewendet = platte > 95 -- ab hier schaut man auf die Rückseite
	for _, feld in Posen.FELDER do
		for _, art in ARTEN do
			self:zeige(`{feld}_{art}`, not gewendet and felder[feld] == art)
		end
	end
	for _, s in { "L", "R" } do
		for _, art in ARTEN do
			self:zeige(`Glut{s}_{art}`, not gewendet and felder["Auge" .. s] == art)
		end
		self:zeige(`Glut{s}_jagd`, platte > 1)
	end
	self:zeige("Gesicht_grund", not gewendet)
	self:zeige("Gesicht_jagd", platte > 1 or math.abs(klappe) > 1)
end

------------------------------------------------------------------ Was Roan von der Welt wissen muss
function Roan.taste(self, wurzel: BasePart)
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	local weg = { self.modell, self.ordner }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(weg, p.Character)
		end
	end
	filter.FilterDescendantsInstances = weg
	local boden = self.fuss
	local function strahl(x: number, y: number, z: number, rx: number, ry: number, rz: number)
		return workspace:Raycast(
			boden * Vector3.new(x, y, z),
			boden:VectorToWorldSpace(Vector3.new(rx, ry, rz)),
			filter
		)
	end
	self.wand = nil
	for _, seite in { 1, -1 } do
		local treffer = strahl(0, Bewegung.Wand.hoehe, -1.25, seite * Bewegung.Wand.weit, 0, 0)
		if treffer and math.abs(treffer.Normal.Y) < 0.1 then
			self.wand = { seite = seite, abstand = treffer.Distance }
			break
		end
	end
	local naechster = math.huge
	for _, p in Players:GetPlayers() do
		local k = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if k and not p:GetAttribute("Statue") then
			naechster = math.min(naechster, (k.Position - wurzel.Position).Magnitude)
		end
	end
	self.nah = naechster < Bewegung.Griffweite
	-- Niedrige Decke kurz vor ihm: Rumpf kippt nach vorn
	self.tief = strahl(0, 5, -3, 0, 3.2, 0) ~= nil or strahl(0, 5, 0, 0, 3.2, 0) ~= nil
end

local function annaehern(wert: number, ziel: number, weit: number): number
	return if ziel > wert then math.min(ziel, wert + weit) else math.max(ziel, wert - weit)
end

------------------------------------------------------------------ Ein Bild
function Roan.schritt(self, dt: number)
	local wurzel = self.modell:FindFirstChild("HumanoidRootPart")
	if not wurzel then
		return
	end
	local v = wurzel.AssemblyLinearVelocity
	self.strecke += Vector3.new(v.X, 0, v.Z).Magnitude * dt
	self.griff = annaehern(self.griff or 0, if self.nah then 1 else 0, dt / Bewegung.Griffzeit)
	self.ducken = annaehern(self.ducken or 0, if self.tief then 1 else 0, dt / 0.15)
	local kamera = workspace.CurrentCamera
	self.warten += dt
	if kamera and (kamera.CFrame.Position - wurzel.Position).Magnitude > FERN and self.warten < FERNBILD then
		return
	end
	self.tastzeit -= self.warten
	self.warten = 0
	local hoehe = self.modell:GetAttribute("Bodenabstand") or 3 -- von der Mitte der Wurzel bis zum Boden
	self.fuss = wurzel.CFrame * CFrame.new(0, -hoehe, 0)
	if self.tastzeit <= 0 then
		self.tastzeit = 0.15
		self:taste(wurzel)
	end

	local jetzt = workspace:GetServerTimeNow()
	local zustand = self.modell:GetAttribute("Zustand") or "Ruhe"
	local seit = math.max(0, jetzt - (self.modell:GetAttribute("ZustandSeit") or jetzt))
	if not table.find(Posen.ZUSTAENDE, zustand) then
		zustand = "Streife"
	end
	if zustand == "Streife" and self.wand then
		zustand = "Wandstrich"
	elseif zustand == "Wandstrich" and not self.wand then
		zustand = "Streife"
	end
	if zustand ~= self.merk.zustand then
		self.beginn = if zustand == "Streife" or zustand == "Wandstrich" then jetzt else jetzt - seit
		self.zielseite = nil
		self.luft = nil
	end
	seit = jetzt - self.beginn
	local eingabe = {
		zustand = zustand,
		seit = seit,
		strecke = self.strecke,
		wand = self.wand,
		griff = self.griff,
		ducken = self.ducken,
	}
	if zustand == "Fehler" then
		local p = Players:FindFirstChild(self.modell:GetAttribute("Schuldiger") or "")
		local k = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if k then
			eingabe.ziel = self.fuss:PointToObjectSpace(k.Position)
			self.zielseite = self.zielseite or Posen.zielseite(eingabe.ziel)
			eingabe.zielseite = self.zielseite
		end
	end

	local vorgabe = Posen.schritt(self.merk, eingabe)
	local lage = Posen.loese(vorgabe)
	for name, d in Posen.gelenke(lage) do
		local m = self.ruhe[name]
		self.knochen[name].Transform = m:Inverse() * (CFrame.new(d.Position * self.mass) * d.Rotation) * m
	end
	self:gesicht(Posen.gesicht(self.merk.gesicht, seit, self.merk.vorher), vorgabe.platte, vorgabe.klappe)

	-- Kreide
	local function spitze(s: string): Vector3
		return self.fuss * (lage["Zeige3." .. s] * Posen.SPITZE["Zeige3." .. s])
	end
	if zustand == "Wandstrich" and seit > Bewegung.Uebergang.Wandstrich then
		self:wandstrich(spitze(if self.wand.seite > 0 then "R" else "L"))
	else
		self:wandstrich(nil)
	end
	if zustand == "Fehler" and seit > 0.78 and seit < 0.91 then
		local p = spitze("R")
		if not self.luft then
			self.luft = { von = p, teil = strichteil(self.ordner, 0.07) }
			game:GetService("Debris"):AddItem(self.luft.teil, 2)
		end
		spanne(self.luft.teil, self.luft.von, p, 0.07)
		self:wolke(p, 3)
	end
	local laenge = Bewegung.Schritt[if zustand == "Jagd" then "Jagd" else "Streife"].laenge
	local nummer = math.floor(self.strecke / laenge + 0.06)
	if nummer ~= self.nummer then
		self.nummer = nummer
		self:wolke(self.fuss * Vector3.new(0, 0.15, -1.5), if zustand == "Jagd" then 6 else 3)
	end
end

function Roan.ende(self)
	self.ordner:Destroy()
	self.punkt:Destroy()
end

return Roan
