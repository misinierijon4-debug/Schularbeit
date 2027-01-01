-- Holt Choco-Alan aus dem Roblox-Konto und setzt ihn mit Gelenken zusammen.
-- Klappt das nicht, bleibt der einfache Platzhalter in ServerStorage.Monster stehen.
local InsertService = game:GetService("InsertService")
local ServerStorage = game:GetService("ServerStorage")

local MODELL = 98731882600483 -- hochgeladen aus modelle/ChocoAlan.glb
local Figur = {}

-- Aus der Kinderfigur wird ein Riese: jede Gruppe wird an ihrem Gelenk gestreckt.
-- Alt/Neu = Gelenk vorher und nachher, Kern = unsichtbares Bauteil, Mitte = sein Abstand vom Gelenk
local v3 = Vector3.new
local GRUPPEN = {
	Torso = {
		Alt = v3(0, 2, 0),
		Neu = v3(0, 3.55, 0),
		Streckung = v3(1.02, 1.42, 1),
		Kern = v3(1.3, 2.3, 0.8),
		Mitte = v3(0, 1.2, 0),
	},
	Head = {
		Gelenk = "Neck",
		Alt = v3(0, 3.85, 0),
		Neu = v3(0, 6.12, -0.12),
		Streckung = v3(1.18, 1.32, 1.18),
		Kern = v3(1, 1.8, 1),
		Mitte = v3(0, 1, -0.3),
	},
	LeftArm = {
		Gelenk = "Left Shoulder",
		Alt = v3(-0.56, 3.66, 0.02),
		Neu = v3(-0.6, 5.85, 0.02),
		Streckung = v3(1, 1.75, 1.45),
		Kern = v3(0.5, 3, 0.5),
		Mitte = v3(-0.3, -1.8, 0),
	},
	RightArm = {
		Gelenk = "Right Shoulder",
		Alt = v3(0.56, 3.66, 0.02),
		Neu = v3(0.6, 5.85, 0.02),
		Streckung = v3(1, 1.75, 1.45),
		Kern = v3(0.5, 1.6, 1),
		Mitte = v3(0.3, -1.2, -0.4),
	},
	LeftLeg = {
		Gelenk = "Left Hip",
		Alt = v3(-0.27, 2, 0.05),
		Neu = v3(-0.25, 3.6, 0.05),
		Streckung = v3(0.72, 1.8, 0.75),
		Kern = v3(0.5, 3.2, 0.5),
		Mitte = v3(0, -1.8, 0),
	},
	RightLeg = {
		Gelenk = "Right Hip",
		Alt = v3(0.27, 2, 0.05),
		Neu = v3(0.25, 3.6, 0.05),
		Streckung = v3(0.72, 1.8, 0.75),
		Kern = v3(0.5, 3.2, 0.5),
		Mitte = v3(0, -1.8, 0),
	},
}
local SCHUH = v3(1, 1.8, 1.25)
-- Dunkel und schokoladenverschmiert statt sauberer Kinderkleidung
local FARBEN = {
	Gesicht = Color3.fromRGB(205, 196, 188),
	Jacke = Color3.fromRGB(105, 96, 92),
	Aermel = Color3.fromRGB(105, 96, 92),
	Kapuze = Color3.fromRGB(92, 74, 62),
	Hose = Color3.fromRGB(70, 52, 44),
	Becken = Color3.fromRGB(70, 52, 44),
	Schuh = Color3.fromRGB(62, 46, 40),
	Hand = Color3.fromRGB(190, 175, 165),
	Kordeln = Color3.fromRGB(80, 62, 54),
}

-- Diese elf Meshes sind in der Originaldatei die sichtbaren Körperkerne.
-- Die 18 übrigen Details (Haare, Schmelze, Zähne, Knöpfe usw.) dürfen fehlen,
-- ohne einen ansonsten brauchbaren Import zu verwerfen.
local NOETIG = {
	"Head_Gesicht",
	"Head_GlutL",
	"LeftArm_Aermel",
	"LeftArm_Hand",
	"LeftLeg_Hose",
	"LeftLeg_Schuh",
	"RightArm_Aermel",
	"RightArm_Hand",
	"RightLeg_Hose",
	"RightLeg_Schuh",
	"Torso_Jacke",
}
local function brauchbar(objekt)
	if not objekt:IsA("MeshPart") or objekt.Transparency >= 1 or objekt.Archivable == false then
		return false
	end
	local function belegt(uri)
		return type(uri) == "string" and uri ~= "" and uri ~= "rbxassetid://0"
	end
	if belegt(objekt.MeshId) then
		return true
	end
	local ok, uri = pcall(function()
		return objekt.MeshContent.Uri
	end)
	return ok and belegt(uri)
end
local function einheit(v)
	local d = v.Magnitude
	assert(d > 0.0001 and d < math.huge, "Alan: unplausible Importachse")
	return v.Unit
end

function Figur.bauen(import: Instance): Model
	local teile = {}
	for _, objekt in import:GetDescendants() do
		if brauchbar(objekt) then
			teile[objekt.Name] = teile[objekt.Name] or objekt
		end
	end
	for _, name in NOETIG do
		assert(teile[name], name .. " fehlt oder ist im Modell unsichtbar")
	end

	-- Größe und Drehung des Imports an drei bekannten Punkten ablesen
	local function rahmen(auge, links, rechts)
		local seite = einheit(rechts - links)
		local vor = einheit(seite:Cross(einheit(auge - links)))
		return CFrame.fromMatrix(links, seite, vor:Cross(seite), vor)
	end
	local SOLL_AUGE = Vector3.new(-0.2099, 4.6560, -0.8111)
	local SOLL_LINKS = Vector3.new(-0.3803, 0.2342, -0.1346)
	local SOLL_RECHTS = Vector3.new(0.3762, 0.2307, -0.1396)
	local auge, links, rechts =
		teile.Head_GlutL.CFrame.Position, teile.LeftLeg_Schuh.CFrame.Position, teile.RightLeg_Schuh.CFrame.Position
	local groesse = (SOLL_AUGE - SOLL_LINKS).Magnitude / (auge - links).Magnitude
	assert(groesse > 0 and groesse < math.huge, "Alan: unplausible Importgroesse")
	local ist, soll = rahmen(auge, links, rechts), rahmen(SOLL_AUGE, SOLL_LINKS, SOLL_RECHTS)

	local figur = Instance.new("Model")
	figur.Name = "ChocoAlan"

	local function kern(name, breite, ort)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = breite
		p.CFrame = CFrame.new(ort)
		p.Transparency = 1
		p.CanCollide = false
		p.Massless = name ~= "HumanoidRootPart"
		p.Parent = figur
		return p
	end

	local function gelenk(name, von, nach, ort)
		local m = Instance.new("Motor6D")
		m.Name = name
		m.Part0, m.Part1 = von, nach
		m.C0 = von.CFrame:Inverse() * CFrame.new(ort)
		m.C1 = nach.CFrame:Inverse() * CFrame.new(ort)
		m.Parent = von
	end

	local wurzel = kern("HumanoidRootPart", Vector3.new(1.6, 1.8, 1), Vector3.new(0, 2.6, 0))
	local kerne = {}
	for gruppe, g in GRUPPEN do
		kerne[gruppe] = kern(gruppe, g.Kern, g.Neu + g.Mitte)
	end
	gelenk("RootJoint", wurzel, kerne.Torso, GRUPPEN.Torso.Neu)
	for gruppe, g in GRUPPEN do
		if gruppe ~= "Torso" then
			gelenk(g.Gelenk, kerne.Torso, kerne[gruppe], g.Neu)
		end
	end

	for name, original in teile do
		local gruppe = string.match(name, "^(%a+)_") or ""
		local haupt, g = kerne[gruppe], GRUPPEN[gruppe]
		if haupt then
			local p = original:Clone()
			assert(p, "Alan: Mesh nicht klonbar")
			for _, d in p:GetDescendants() do
				if d:IsA("LuaSourceContainer") then
					d:Destroy()
				end
			end
			local lage = ist:ToObjectSpace(p.CFrame)
			local cf = soll * (lage - lage.Position + lage.Position * groesse)
			local streckung = if string.find(name, "Schuh") then SCHUH else g.Streckung
			p.Size = p.Size * groesse * streckung
			p.CFrame = cf - cf.Position + g.Neu + (cf.Position - g.Alt) * streckung
			for _, wert in { p.CFrame:GetComponents() } do
				assert(math.abs(wert) < math.huge, "Alan: unplausible Meshposition")
			end
			p.Anchored = false
			p.CanCollide = false
			p.Massless = true
			local haut = p:FindFirstChildOfClass("SurfaceAppearance")
			if haut then
				haut.Color = FARBEN[string.match(name, "_(%a+)$")] or Color3.new(1, 1, 1)
			end
			if string.find(name, "Glut") then
				p.Material = Enum.Material.Neon
				p.Color = Color3.fromRGB(255, 45, 10)
				local licht = Instance.new("PointLight")
				licht.Color = Color3.fromRGB(255, 40, 10)
				licht.Range = 5
				licht.Brightness = 0.9
				licht.Parent = p
			elseif string.find(name, "Auge") then
				p.Color = Color3.fromRGB(5, 3, 3)
				p.Reflectance = 0.15
			end
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = haupt, p
			w.C0 = haupt.CFrame:Inverse() * p.CFrame
			w.Parent = p
			p.Parent = figur
		end
	end

	local mensch = Instance.new("Humanoid")
	mensch.RigType = Enum.HumanoidRigType.R15
	mensch.HipHeight = 1.7
	mensch.WalkSpeed = 12
	mensch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	mensch.Parent = figur
	figur.PrimaryPart = wurzel
	return figur
end

function Figur.laden(): boolean
	local ordner = ServerStorage:WaitForChild("Monster")
	for versuch = 1, 3 do
		local paket
		local ok, ergebnis = pcall(function()
			paket = InsertService:LoadAsset(MODELL)
			return Figur.bauen(paket)
		end)
		if paket then
			paket:Destroy()
		end
		if ok then
			local alt = ordner:FindFirstChild("ChocoAlan")
			local eingesetzt, fehler = pcall(function()
				ergebnis.Parent = ordner
			end)
			if eingesetzt then
				if alt then
					alt:Destroy()
				end
				return true
			end
			ergebnis:Destroy()
			ergebnis = fehler
		end
		warn(`Choco-Alan lädt nicht (Versuch {versuch}): {ergebnis}`)
		task.wait(1)
	end
	return false
end

return Figur
