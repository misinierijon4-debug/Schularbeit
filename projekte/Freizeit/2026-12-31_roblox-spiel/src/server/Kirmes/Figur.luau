-- Setzt Hasan mit allen 15 Gelenken zusammen. Dieselben Maße wie figuren/hasan/Studio/Montage.luau.
-- Lädt sein 3D-Modell nicht (oder MODELL = 0), steht an jeder Stelle ein einfaches ERSATZTEIL
-- in der richtigen Größe. Bewegungen und Filme laufen damit schon genauso.
local InsertService = game:GetService("InsertService")
local v3 = Vector3.new
local M = {
	MODELL = 111700244321051, -- figuren/hasan/Studio/Hasan.gltf bei Roblox (17 Meshes, Namen behalten)
}

-- Name = Mitte, Größe, Kern
local TEILE = {
	Kopf = { 0.0585, 7.3584, 0.0409, 1.8171, 2.5179, 1.679, "Head" },
	Kiefer = { -0.0381, 6.4874, 0.3775, 0.9827, 0.7404, 0.5939, "Jaw" },
	Rumpf = { 0.001, 4.9806, -0.3734, 2.1777, 3.4013, 1.6667, "Torso" },
	Schoesse = { -0.0172, 2.4974, -0.6553, 1.4616, 3.4452, 1.9113, "Coat" },
	Trophaeen = { 0.012, 3.4478, 0.265, 1.345, 0.975, 0.7521, "Torso" },
	ArmL1 = { 0.9018, 4.9935, -0.1728, 0.7644, 1.6293, 0.6972, "LeftArm" },
	ArmL2 = { 1.1921, 3.6776, -0.2584, 0.3709, 1.437, 0.7245, "LeftForearm" },
	ArmL3 = { 1.094, 1.7755, -0.2881, 1.0497, 2.6121, 0.8666, "LeftHand" },
	ArmR1 = { -0.9039, 4.8442, -0.1673, 0.7712, 1.9278, 0.6712, "RightArm" },
	ArmR2 = { -1.1633, 2.4426, -0.0696, 0.8473, 3.1687, 0.7702, "RightForearm" },
	BeinL1 = { 0.3357, 2.8628, 0.136, 0.558, 1.7943, 0.737, "LeftLeg" },
	BeinL2 = { 0.5465, 1.1634, 0.1267, 0.5885, 1.9566, 0.648, "LeftShin" },
	FussL = { 0.4465, 0.261, 0.3689, 0.3622, 0.522, 1.2953, "LeftFoot" },
	BeinR1 = { -0.3582, 2.8324, -0.1365, 0.5679, 1.855, 0.732, "RightLeg" },
	BeinR2 = { -0.5465, 1.1614, -0.2416, 0.5885, 1.9213, 0.9234, "RightShin" },
	FussR = { -0.4425, 0.261, 0.4489, 0.37, 0.522, 1.2953, "RightFoot" },
	Glut = { 0.2684, 6.9135, 0.559, 0.0732, 0.0732, 0.0736, "Head" },
}
-- Kern, Gelenk, Elternteil, Drehpunkt, Mitte, Größe, fest
local KERNE = {
	{ "Torso", "RootJoint", "HumanoidRootPart", v3(0, 3.55, 0), v3(0, 4.9, -0.1), v3(1.1, 1.9, 0.8), true },
	{ "Head", "Neck", "Torso", v3(0, 6.12, 0.12), v3(0, 6.97, 0.1), v3(1, 1.5, 1), true },
	{ "LeftArm", "Left Shoulder", "Torso", v3(0.78, 5.62, -0.06), v3(0.78, 5.62, -0.06), v3(0.3, 0.3, 0.3), false },
	{ "RightArm", "Right Shoulder", "Torso", v3(-0.78, 5.62, -0.06), v3(-0.78, 5.62, -0.06), v3(0.3, 0.3, 0.3), false },
	{ "LeftLeg", "Left Hip", "Torso", v3(0.28, 3.6, 0), v3(0.28, 3.6, 0), v3(0.3, 0.3, 0.3), false },
	{ "RightLeg", "Right Hip", "Torso", v3(-0.28, 3.6, 0), v3(-0.28, 3.6, 0), v3(0.3, 0.3, 0.3), false },
	{ "Jaw", "Jaw", "Head", v3(-0.0266, 6.7869, 0.1893), v3(-0.0266, 6.7869, 0.1893), v3(0.3, 0.3, 0.3), false },
	{ "LeftForearm", "Left Elbow", "LeftArm", v3(1.14, 4.2, -0.36), v3(1.14, 4.2, -0.36), v3(0.3, 0.3, 0.3), false },
	{ "LeftHand", "Left Elbow 2", "LeftForearm", v3(1.12, 2.98, 0.04), v3(1.12, 2.98, 0.04), v3(0.3, 0.3, 0.3), false },
	{
		"RightForearm",
		"Right Elbow",
		"RightArm",
		v3(-1.14, 3.9, -0.32),
		v3(-1.14, 3.9, -0.32),
		v3(0.3, 0.3, 0.3),
		false,
	},
	{ "LeftShin", "Left Knee", "LeftLeg", v3(0.42, 1.98, 0.3), v3(0.42, 1.98, 0.3), v3(0.3, 0.3, 0.3), false },
	{ "RightShin", "Right Knee", "RightLeg", v3(-0.42, 1.92, -0.34), v3(-0.42, 1.92, -0.34), v3(0.3, 0.3, 0.3), false },
	{ "LeftFoot", "Left Ankle", "LeftShin", v3(0.42, 0.42, -0.06), v3(0.42, 0.42, -0.06), v3(0.3, 0.3, 0.3), false },
	{ "RightFoot", "Right Ankle", "RightShin", v3(-0.42, 0.42, 0.02), v3(-0.42, 0.42, 0.02), v3(0.3, 0.3, 0.3), false },
	{ "Coat", "Coat", "Torso", v3(0, 4.2, -0.2), v3(0, 4.2, -0.2), v3(0.3, 0.3, 0.3), false },
}
-- Nur für die Ersatzteile
local FARBEN = {
	Kopf = Color3.fromRGB(186, 150, 104),
	Kiefer = Color3.fromRGB(150, 112, 74),
	Glut = Color3.fromRGB(255, 150, 40),
	Rumpf = Color3.fromRGB(96, 22, 24),
	Schoesse = Color3.fromRGB(78, 18, 20),
	Trophaeen = Color3.fromRGB(164, 130, 64),
}
local STOFF = Color3.fromRGB(44, 30, 34)

-- Das Modell blickt in der Datei nach +Z, in Roblox nach -Z
local function stelle(x, y, z)
	return CFrame.new(-x, y, -z)
end

local function ersatz(name, d)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = v3(d[4], d[5], d[6])
	p.Color = FARBEN[name] or STOFF
	p.Material = if name == "Kopf" or name == "Kiefer" then Enum.Material.Wood else Enum.Material.Fabric
	p:SetAttribute("Ersatz", true)
	return p
end

-- vorlagen: importiertes Modell oder nil. Fehlt darin etwas, gilt der ganze Import als kaputt
function M.bauen(vorlagen)
	local meshes = {}
	for _, o in vorlagen and vorlagen:GetDescendants() or {} do
		if o:IsA("MeshPart") and TEILE[o.Name] then
			meshes[o.Name] = meshes[o.Name] or o
		end
	end
	for name in TEILE do
		assert(not vorlagen or meshes[name], "Hasan: Mesh fehlt: " .. name)
	end
	local figur = Instance.new("Model")
	figur.Name = "Hasan"
	local kerne = {}
	local function kern(name, ort, groesse, fest)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, groesse, stelle(ort.X, ort.Y, ort.Z)
		p.Transparency = 1
		p.CanCollide, p.CanTouch, p.CanQuery = fest, false, false
		p.Massless = name ~= "HumanoidRootPart"
		p.CastShadow = false
		p.Parent = figur
		kerne[name] = p
		return p
	end
	local wurzel = kern("HumanoidRootPart", v3(0, 2.6, 0), v3(1.6, 1.8, 1), true)
	wurzel.RootPriority = 127
	figur.PrimaryPart = wurzel
	for _, c in KERNE do
		-- Nur die Wurzel stößt an. Sonst bleibt er an niedrigen Kabeln hängen oder schiebt Spieler weg
		local teil = kern(c[1], c[5], c[6], false)
		local von, punkt = kerne[c[3]], stelle(c[4].X, c[4].Y, c[4].Z)
		local m = Instance.new("Motor6D")
		m.Name, m.Part0, m.Part1 = c[2], von, teil
		m.C0 = von.CFrame:ToObjectSpace(punkt)
		m.C1 = teil.CFrame:ToObjectSpace(punkt)
		m.Parent = von
	end
	for name, d in TEILE do
		local p = meshes[name] and meshes[name]:Clone() or ersatz(name, d)
		for _, kind in p:GetChildren() do
			if not kind:IsA("SurfaceAppearance") then
				kind:Destroy()
			end
		end
		p.Anchored, p.Massless = false, true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Size = v3(d[4], d[5], d[6])
		-- Roblox hat die Geometrie beim Hochladen schon gedreht: Die Meshes blicken ohne eigene Drehung nach -Z
		p.CFrame = stelle(d[1], d[2], d[3])
		p.CastShadow = not (name == "Trophaeen" or name == "Kiefer" or name == "Glut")
		local naht = Instance.new("WeldConstraint")
		naht.Part0, naht.Part1 = kerne[d[7]], p
		naht.Parent = p
		if name == "Glut" then
			local haut = p:FindFirstChildOfClass("SurfaceAppearance")
			if haut then
				haut:Destroy()
			end
			p.Color = FARBEN.Glut
			p.Material = Enum.Material.Neon
			local licht = Instance.new("PointLight")
			licht.Color = Color3.fromRGB(255, 104, 16)
			licht.Brightness, licht.Range, licht.Shadows = 1.5, 1.6, false
			licht.Parent = p
		end
		p.Parent = figur
	end
	local mensch = Instance.new("Humanoid")
	mensch.RequiresNeck = false
	mensch.RigType = Enum.HumanoidRigType.R15
	mensch.HipHeight = 1.7
	mensch.WalkSpeed = 0
	mensch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	mensch.Parent = figur
	figur:SetAttribute("Bewegung", "Hasan")
	figur:SetAttribute("Ersatz", vorlagen == nil)
	figur:SetAttribute("Zustand", "Ruhe")
	return figur
end

-- Holt das Modell, sonst kommt der Ersatz. Scheitert nie
function M.laden()
	if M.MODELL ~= 0 then
		for versuch = 1, 2 do
			local paket
			local ok, ergebnis = pcall(function()
				paket = InsertService:LoadAsset(M.MODELL)
				return M.bauen(paket)
			end)
			if paket then
				paket:Destroy()
			end
			if ok then
				return ergebnis
			end
			warn(`Hasan lädt nicht (Versuch {versuch}): {ergebnis}`)
			task.wait(1)
		end
	end
	return M.bauen(nil)
end

return M
