-- Nur einmal im Bearbeitungsmodus in der Befehlszeile von Roblox Studio ausführen.
-- Das importierte Modell im Workspace auswählen. Das Original bleibt unverändert.
-- Erzeugt von werkstatt/bauen.py, Änderungen bitte in werkstatt/Montage.template.
do
    local selection = game:GetService("Selection")
    local chosen = selection:Get()
    assert(#chosen == 1 and chosen[1]:IsA("Model"), "Wähle das eine importierte Hasan-Modell aus.")
    local source = chosen[1]
    assert(source:IsDescendantOf(workspace), "Wähle den Import im Workspace aus.")
    local V = Vector3.new
    -- Name = Mitte, Größe (Studs), Kern
    local spec = {
        Kopf = { 0.05851, 7.35838, 0.04087, 1.81712, 2.51795, 1.67899, "Head" },
        Kiefer = { -0.03805, 6.48745, 0.37750, 0.98268, 0.74038, 0.59391, "Jaw" },
        Rumpf = { 0.00104, 4.98065, -0.37337, 2.17770, 3.40130, 1.66674, "Torso" },
        Schoesse = { -0.01720, 2.49740, -0.65530, 1.46161, 3.44520, 1.91133, "Coat" },
        Trophaeen = { 0.01199, 3.44783, 0.26498, 1.34496, 0.97499, 0.75214, "Torso" },
        ArmL1 = { 0.90175, 4.99349, -0.17284, 0.76437, 1.62931, 0.69719, "LeftArm" },
        ArmL2 = { 1.19210, 3.67755, -0.25839, 0.37089, 1.43696, 0.72449, "LeftForearm" },
        ArmL3 = { 1.09396, 1.77554, -0.28813, 1.04967, 2.61211, 0.86658, "LeftHand" },
        ArmR1 = { -0.90387, 4.84423, -0.16734, 0.77124, 1.92784, 0.67120, "RightArm" },
        ArmR2 = { -1.16329, 2.44263, -0.06959, 0.84734, 3.16873, 0.77022, "RightForearm" },
        BeinL1 = { 0.33566, 2.86279, 0.13602, 0.55797, 1.79426, 0.73698, "LeftLeg" },
        BeinL2 = { 0.54654, 1.16338, 0.12671, 0.58846, 1.95660, 0.64795, "LeftShin" },
        FussL = { 0.44645, 0.26098, 0.36887, 0.36217, 0.52195, 1.29532, "LeftFoot" },
        BeinR1 = { -0.35823, 2.83244, -0.13649, 0.56791, 1.85497, 0.73196, "RightLeg" },
        BeinR2 = { -0.54655, 1.16141, -0.24158, 0.58846, 1.92132, 0.92340, "RightShin" },
        FussR = { -0.44254, 0.26098, 0.44887, 0.36996, 0.52195, 1.29532, "RightFoot" },
        Glut = { 0.26838, 6.91345, 0.55904, 0.07315, 0.07320, 0.07360, "Head" },
    }
    -- Kern, Gelenk, Elternteil, Drehpunkt, Mitte, Größe, fest
    local cores = {
        { "Torso", "RootJoint", "HumanoidRootPart", V(0.00000, 3.55000, 0.00000), V(0.00000, 4.90000, -0.10000), V(1.10000, 1.90000, 0.80000), true },
        { "Head", "Neck", "Torso", V(0.00000, 6.12000, 0.12000), V(0.00000, 6.97000, 0.10000), V(1.00000, 1.50000, 1.00000), true },
        { "LeftArm", "Left Shoulder", "Torso", V(0.78000, 5.62000, -0.06000), V(0.78000, 5.62000, -0.06000), V(0.30000, 0.30000, 0.30000), false },
        { "RightArm", "Right Shoulder", "Torso", V(-0.78000, 5.62000, -0.06000), V(-0.78000, 5.62000, -0.06000), V(0.30000, 0.30000, 0.30000), false },
        { "LeftLeg", "Left Hip", "Torso", V(0.28000, 3.60000, 0.00000), V(0.28000, 3.60000, 0.00000), V(0.30000, 0.30000, 0.30000), false },
        { "RightLeg", "Right Hip", "Torso", V(-0.28000, 3.60000, 0.00000), V(-0.28000, 3.60000, 0.00000), V(0.30000, 0.30000, 0.30000), false },
        { "Jaw", "Jaw", "Head", V(-0.02662, 6.78694, 0.18926), V(-0.02662, 6.78694, 0.18926), V(0.30000, 0.30000, 0.30000), false },
        { "LeftForearm", "Left Elbow", "LeftArm", V(1.14000, 4.20000, -0.36000), V(1.14000, 4.20000, -0.36000), V(0.30000, 0.30000, 0.30000), false },
        { "LeftHand", "Left Elbow 2", "LeftForearm", V(1.12000, 2.98000, 0.04000), V(1.12000, 2.98000, 0.04000), V(0.30000, 0.30000, 0.30000), false },
        { "RightForearm", "Right Elbow", "RightArm", V(-1.14000, 3.90000, -0.32000), V(-1.14000, 3.90000, -0.32000), V(0.30000, 0.30000, 0.30000), false },
        { "LeftShin", "Left Knee", "LeftLeg", V(0.42000, 1.98000, 0.30000), V(0.42000, 1.98000, 0.30000), V(0.30000, 0.30000, 0.30000), false },
        { "RightShin", "Right Knee", "RightLeg", V(-0.42000, 1.92000, -0.34000), V(-0.42000, 1.92000, -0.34000), V(0.30000, 0.30000, 0.30000), false },
        { "LeftFoot", "Left Ankle", "LeftShin", V(0.42000, 0.42000, -0.06000), V(0.42000, 0.42000, -0.06000), V(0.30000, 0.30000, 0.30000), false },
        { "RightFoot", "Right Ankle", "RightShin", V(-0.42000, 0.42000, 0.02000), V(-0.42000, 0.42000, 0.02000), V(0.30000, 0.30000, 0.30000), false },
        { "Coat", "Coat", "Torso", V(0.00000, 4.20000, -0.20000), V(0.00000, 4.20000, -0.20000), V(0.30000, 0.30000, 0.30000), false },
    }
    local meshes, count = {}, 0
    for _,p in ipairs(source:GetDescendants()) do
        if p:IsA("MeshPart") and spec[p.Name] then
            assert(not meshes[p.Name], "Doppelter Name im Import: "..p.Name)
            meshes[p.Name] = p
        end
    end
    for name in pairs(spec) do
        count = count + 1
        assert(meshes[name], "Mesh fehlt: "..name..". Beim Import alle Meshes getrennt lassen.")
    end
    local box, size = source:GetBoundingBox()
    local base = CFrame.new(box.Position + V(size.X/2 + 3, -size.Y/2, 0))
    -- ACHTUNG: Diese Drehung gilt nur für einen Import, der die Geometrie NICHT umrechnet. Beim Hochladen über die
    -- Schnittstelle dreht Roblox sie schon selbst, dann turn = CFrame.new() (siehe src/server/Kirmes/Figur.luau).
    local turn = CFrame.Angles(0,math.pi,0)
    -- Das Modell blickt in der glTF-Datei nach +Z, in Roblox nach -Z.
    local function cf(v)
        return base * CFrame.new(-v.X,v.Y,-v.Z)
    end
    local model = Instance.new("Model")
    model.Name = "Hasan"
    local anchors = {}
    local function body(name,origin,dims,solid)
        local p = Instance.new("Part")
        p.Name, p.Size, p.CFrame = name,dims,origin
        p.Anchored = false
        p.Transparency = 1
        p.CanCollide,p.CanTouch,p.CanQuery = solid,solid,solid
        p.Massless = name ~= "HumanoidRootPart"
        p.CastShadow = false
        p.Parent = model
        anchors[name] = p
        return p
    end
    -- Wurzel und Hüfthöhe wie bei Choco-Alan
    local root = body("HumanoidRootPart",cf(V(0,2.6,0)),V(1.6,1.8,1),true)
    model.PrimaryPart = root
    root.RootPriority = 127
    for _,c in ipairs(cores) do
        local part = body(c[1],cf(c[5]),c[6],c[7])
        local parent, pivot = anchors[c[3]], cf(c[4])
        local m = Instance.new("Motor6D")
        m.Name, m.Part0, m.Part1 = c[2],parent,part
        m.C0 = parent.CFrame:ToObjectSpace(pivot)
        m.C1 = part.CFrame:ToObjectSpace(pivot)
        m.Parent = parent
    end
    for name,d in pairs(spec) do
        local p = meshes[name]:Clone()
        for _,child in ipairs(p:GetChildren()) do
            if not child:IsA("SurfaceAppearance") then child:Destroy() end
        end
        p.Anchored,p.Massless = false,true
        p.CanCollide,p.CanTouch,p.CanQuery = false,false,false
        p.Size = V(d[4],d[5],d[6])
        p.CFrame = cf(V(d[1],d[2],d[3]))*turn
        p.PivotOffset = CFrame.new()
        -- Handys: entfernte Meshes vereinfachen, Kleinteile werfen keinen eigenen Schatten
        pcall(function() p.RenderFidelity = Enum.RenderFidelity.Automatic end)
        p.CastShadow = not (name == "Trophaeen" or name == "Kiefer" or name == "Glut")
        p.Parent = model
        local weld = Instance.new("WeldConstraint")
        weld.Part0,weld.Part1 = anchors[d[7]],p
        weld.Parent = p
        if name == "Glut" then
            local skin = p:FindFirstChildOfClass("SurfaceAppearance")
            if skin then skin:Destroy() end
            p.TextureID = ""
            p.Color = Color3.fromRGB(255,150,40)
            p.Material = Enum.Material.Neon
            local light = Instance.new("PointLight")
            light.Color = Color3.fromRGB(255,104,16)
            light.Brightness,light.Range = 1.5,1.6
            light.Shadows = false
            light.Parent = p
        end
    end
    local hum = Instance.new("Humanoid")
    hum.RequiresNeck = false
    hum.RigType = Enum.HumanoidRigType.R15
    hum.HipHeight = 1.7
    hum.WalkSpeed = 12
    hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    hum.Parent = model
    -- Schaltet die Zusatzgelenke aus src/shared/HasanPosen.luau frei.
    model:SetAttribute("Bewegung","Hasan")
    model.Parent = workspace
    selection:Set({model})
    print("Hasan steht neben dem Import: "..count.." Meshes, "..#cores.." Gelenke. Das fertige Modell ist ausgewählt.")
end
