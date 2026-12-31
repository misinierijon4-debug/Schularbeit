-- Holt Choco-Alan aus dem Roblox-Konto und setzt ihn mit Gelenken zusammen.
-- Klappt das nicht, bleibt der einfache Platzhalter in ServerStorage.Monster stehen.
local InsertService = game:GetService("InsertService")
local ServerStorage = game:GetService("ServerStorage")

local MODELL = 98731882600483 -- hochgeladen aus modelle/ChocoAlan.glb
local Figur = {}

function Figur.bauen(import: Instance): Model
	local teile = {}
	for _, objekt in import:GetDescendants() do
		if objekt:IsA("MeshPart") then
			teile[objekt.Name] = objekt
		end
	end
	for _, name in { "Head_GlutL", "LeftLeg_Schuh", "RightLeg_Schuh" } do
		assert(teile[name], name .. " fehlt im Modell")
	end

	-- Größe und Drehung des Imports an drei bekannten Punkten ablesen
	local function rahmen(auge, links, rechts)
		local seite = (rechts - links).Unit
		local vor = seite:Cross((auge - links).Unit).Unit
		return CFrame.fromMatrix(links, seite, vor:Cross(seite), vor)
	end
	local SOLL_AUGE = Vector3.new(-0.2099, 4.6560, -0.8111)
	local SOLL_LINKS = Vector3.new(-0.3803, 0.2342, -0.1346)
	local SOLL_RECHTS = Vector3.new(0.3762, 0.2307, -0.1396)
	local auge, links, rechts =
		teile.Head_GlutL.CFrame.Position, teile.LeftLeg_Schuh.CFrame.Position, teile.RightLeg_Schuh.CFrame.Position
	local groesse = (SOLL_AUGE - SOLL_LINKS).Magnitude / (auge - links).Magnitude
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
	local rumpf = kern("Torso", Vector3.new(1.3, 1.7, 0.8), Vector3.new(0, 2.85, 0))
	gelenk("RootJoint", wurzel, rumpf, Vector3.new(0, 2, 0))
	local kerne = { Torso = rumpf }
	for _, k in
		{
			{ "Head", "Neck", Vector3.new(1, 1.4, 1), Vector3.new(0, 4.6, -0.3), Vector3.new(0, 3.85, 0) },
			{
				"LeftArm",
				"Left Shoulder",
				Vector3.new(0.5, 2, 0.5),
				Vector3.new(-0.85, 2.6, 0),
				Vector3.new(-0.56, 3.66, 0.02),
			},
			{
				"RightArm",
				"Right Shoulder",
				Vector3.new(0.5, 1, 1),
				Vector3.new(0.9, 3, -0.3),
				Vector3.new(0.56, 3.66, 0.02),
			},
			{
				"LeftLeg",
				"Left Hip",
				Vector3.new(0.6, 1.8, 0.6),
				Vector3.new(-0.33, 1, 0),
				Vector3.new(-0.27, 2, 0.05),
			},
			{
				"RightLeg",
				"Right Hip",
				Vector3.new(0.6, 1.8, 0.6),
				Vector3.new(0.33, 1, 0),
				Vector3.new(0.27, 2, 0.05),
			},
		}
	do
		kerne[k[1]] = kern(k[1], k[3], k[4])
		gelenk(k[2], rumpf, kerne[k[1]], k[5])
	end

	for name, original in teile do
		local haupt = kerne[string.match(name, "^(%a+)_") or ""]
		if haupt then
			local p = original:Clone()
			local lage = ist:ToObjectSpace(p.CFrame)
			p.Size = p.Size * groesse
			p.CFrame = soll * (lage - lage.Position + lage.Position * groesse)
			p.Anchored = false
			p.CanCollide = false
			p.Massless = true
			if string.find(name, "Glut") then
				p.Material = Enum.Material.Neon
				p.Color = Color3.fromRGB(255, 45, 10)
				local licht = Instance.new("PointLight")
				licht.Color = Color3.fromRGB(255, 50, 15)
				licht.Range = 6
				licht.Brightness = 1.5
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
		local ok, ergebnis = pcall(function()
			return Figur.bauen(InsertService:LoadAsset(MODELL))
		end)
		if ok then
			local alt = ordner:FindFirstChild("ChocoAlan")
			if alt then
				alt:Destroy()
			end
			ergebnis.Parent = ordner
			return true
		end
		warn(`Choco-Alan lädt nicht (Versuch {versuch}): {ergebnis}`)
		task.wait(1)
	end
	return false
end

return Figur
