-- Nur einmal im Bearbeitungsmodus in der Befehlszeile von Roblox Studio ausführen.
-- Das importierte Modell im Workspace auswählen. Das Original bleibt unverändert.
do
    local selection = game:GetService("Selection")
    local chosen = selection:Get()
    assert(#chosen == 1 and chosen[1]:IsA("Model"), "Wähle das eine importierte Hasan-Modell aus.")
    local source = chosen[1]
    assert(source:IsDescendantOf(workspace), "Wähle den Import im Workspace aus.")
    local spec = {
        Visier = {0.1260001, 7.6019459, 1.4117176, 1.9529742, 2.3441730, 1.1808512, "Head"},
        Kopf = {0.2229919, 8.1918054, 0.9090136, 2.7399634, 3.2880483, 2.3819803, "Head"},
        Glut = {0.3988328, 7.3995059, 1.6334398, 0.0861127, 0.0946689, 0.0510784, "Head"},
        Rumpf = {-0.0001852, 4.2738846, 0.0448309, 3.0071893, 6.7848936, 2.4870118, "Torso"},
        Trophaeen = {0.0006202, 3.9508249, 0.5790983, 2.4331784, 1.3022187, 1.0402155, "Torso"},
        Griff = {-1.5212724, 5.5863987, 2.1214796, 2.2591667, 2.4814568, 5.0069592, "Arm1"},
        Schritt = {-0.7105808, 2.1737383, 0.5984130, 1.2481101, 4.3474766, 2.0418993, "Bein1"},
        Klaue = {1.3923600, 3.7406600, 0.7876935, 2.0013420, 6.1729342, 2.5982982, "Arm-1"},
        Stand = {0.7133924, 2.1200500, -0.3568382, 1.2424867, 4.2401000, 1.7244017, "Bein-1"},
    }
    local meshes = {}
    for _,p in ipairs(source:GetDescendants()) do
        if p:IsA("MeshPart") and spec[p.Name] then
            assert(not meshes[p.Name], "Doppelter Name im Import: "..p.Name)
            meshes[p.Name] = p
        end
    end
    for name in pairs(spec) do
        assert(meshes[name], "Mesh fehlt: "..name..". Beim Import die neun Meshes getrennt lassen.")
    end
    local scale = 0.782
    local box, size = source:GetBoundingBox()
    local base = CFrame.new(box.Position + Vector3.new(size.X/2 + 3, -size.Y/2, 0))
    local turn = CFrame.Angles(0,math.pi,0)
    local function cf(x,y,z)
        return base * CFrame.new(-x*scale,y*scale,-z*scale)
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
    local root = body("HumanoidRootPart",base*CFrame.new(0,2.75,0),Vector3.new(2,2,1),true)
    model.PrimaryPart = root
    root.RootPriority = 127
    local torso = body("Torso",cf(0,5.51,.08),Vector3.new(1.42,1.93,.81),true)
    local head = body("Head",cf(.065,7.61,.94),Vector3.new(1.22,1.34,1.15),true)
    local function motor(name,a,b,pivot)
        local m = Instance.new("Motor6D")
        m.Name, m.Part0, m.Part1 = name,a,b
        m.C0 = a.CFrame:ToObjectSpace(pivot)
        m.C1 = b.CFrame:ToObjectSpace(pivot)
        m.Parent = a
    end
    motor("RootJoint",root,torso,cf(0,4.2,-.041))
    motor("Neck",torso,head,cf(0,6.794,.526))
    for _,s in ipairs({-1,1}) do
        local side = s < 0 and "Left" or "Right"
        local arm = body("Arm"..s,cf(-s*1.206,6.4,.229),Vector3.new(.28,.28,.28),false)
        local leg = body("Bein"..s,cf(-s*.451,4.202,-.041),Vector3.new(.28,.28,.28),false)
        motor(side.." Shoulder",torso,arm,arm.CFrame)
        motor(side.." Hip",torso,leg,leg.CFrame)
    end
    for name,d in pairs(spec) do
        local p = meshes[name]:Clone()
        for _,child in ipairs(p:GetChildren()) do
            if not child:IsA("SurfaceAppearance") then child:Destroy() end
        end
        p.Anchored,p.Massless = false,true
        p.CanCollide,p.CanTouch,p.CanQuery = false,false,false
        p.Size = Vector3.new(d[4],d[5],d[6])*scale
        p.CFrame = cf(d[1],d[2],d[3])*turn
        p.PivotOffset = CFrame.new()
        p.Parent = model
        local weld = Instance.new("WeldConstraint")
        weld.Part0,weld.Part1 = anchors[d[7]],p
        weld.Parent = p
        if name == "Glut" then
            local skin = p:FindFirstChildOfClass("SurfaceAppearance")
            if skin then skin:Destroy() end
            p.TextureID = ""
            p.Color = Color3.fromRGB(255,183,57)
            p.Material = Enum.Material.Neon
            p.CastShadow = false
            local light = Instance.new("PointLight")
            light.Color = Color3.fromRGB(255,104,16)
            light.Brightness,light.Range = 1.35,1.13
            light.Parent = p
        end
    end
    local hum = Instance.new("Humanoid")
    hum.RequiresNeck = false
    hum.RigType = Enum.HumanoidRigType.R15
    hum.HipHeight = 1.75
    hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    hum.Parent = model
    model.Parent = workspace
    selection:Set({model})
    print("Hasan steht neben dem Import. Das fertige Modell ist ausgewählt.")
end
