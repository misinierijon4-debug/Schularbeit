-- Aufruf und benötigte Modelle siehe karte/filmkirmes/README.md.
-- Der Server liefert Startzeit und Los, der Client verändert nur eigene Kopien.
local bauen=require(script:WaitForChild("Buehne"))
local rundenBuehne=require(script:WaitForChild("Runde"))
local RunService=game:GetService("RunService")
local M={}
local null=CFrame.new()
local schwarz=Color3.new()
local mitte=Vector2.new(.5,.5)
local farben={
    Samt=0xAD101E, Gold=0xD99C46, Filz=0x19111B, Haar=0x241917, Hand=0x39221D,
    Licht=0xFFD888, Schatten=0x030104, Rotlicht=0xFF3F21, Boden=0x3C2620, Creme=0xF6CD97,
    Blau=0x295480, Kakao=0x783318, Papier=0xFEE2AD, Leinwand=0xED4434, Regen=0x9FA7B3,
}
-- Lokale Mittelpunkte vor der 180-Grad-Drehung in Hasans Studio/Montage.luau.
local lage={
    Kopf=CFrame.new(.05851,7.35838,.04087),
    Kiefer=CFrame.new(-.03805,6.48745,.37750),
    Glut=CFrame.new(.26838,6.91345,.55904),
    Trophaeen=CFrame.new(.01199,3.44783,.26498),
    Rumpf=CFrame.new(0.00104,4.98065,-0.37337),
    Schoesse=CFrame.new(-0.01720,2.49740,-0.65530),
    ArmL1=CFrame.new(0.90175,4.99349,-0.17284),
    ArmL2=CFrame.new(1.19210,3.67755,-0.25839),
    ArmL3=CFrame.new(1.09396,1.77554,-0.28813),
    ArmR1=CFrame.new(-0.90387,4.84423,-0.16734),
    ArmR2=CFrame.new(-1.16329,2.44263,-0.06959),
    BeinL1=CFrame.new(0.33566,2.86279,0.13602),
    BeinL2=CFrame.new(0.54654,1.16338,0.12671),
    FussL=CFrame.new(0.44645,0.26098,0.36887),
    BeinR1=CFrame.new(-0.35823,2.83244,-0.13649),
    BeinR2=CFrame.new(-0.54655,1.16141,-0.24158),
    FussR=CFrame.new(-0.44254,0.26098,0.44887),
}
local function neu(typ,eltern,werte)
    local o=Instance.new(typ)
    for k,v in pairs(werte) do o[k]=v end
    o.Parent=eltern
    return o
end
local function sichern(o)
    if o:IsA("BaseScript") or o:IsA("Light") or o:IsA("Sound") or o:IsA("JointInstance")
        or o:IsA("Constraint") or o:IsA("ParticleEmitter") or o:IsA("Humanoid") then
        o:Destroy()
    elseif o:IsA("BasePart") then
        o.Anchored=true
        o.CanCollide=false
        o.CanQuery=false
        o.CanTouch=false
        o.CastShadow=false
        o.LocalTransparencyModifier=0
    end
end
local function kopie(vorlage)
    -- Auch Figuren mit Archivable=false lokal kopieren, Original sofort zurückstellen.
    local alt=vorlage.Archivable
    vorlage.Archivable=true
    local ok,o=pcall(function() return vorlage:Clone() end)
    vorlage.Archivable=alt
    assert(ok and o,"Filmfigur nicht kopierbar")
    for _,d in ipairs(o:GetDescendants()) do sichern(d) end
    sichern(o)
    return o
end
local function auge(gui)
    local rahmen=neu("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false})
    local reihen={}
    for i=0,95 do
        local y=(i+.5)/96-.5
        local breite=.209*math.sqrt(math.max(0,1-(y/.27)^2))
        for _,paar in ipairs({{0,.267-breite},{.267+breite,.466-2*breite},{.733+breite,.267-breite}}) do
            table.insert(reihen,neu("Frame",rahmen,{
                Position=UDim2.fromScale(paar[1],i/96),Size=UDim2.new(paar[2],1,1/96,1),
                BackgroundColor3=Color3.fromRGB(24,4,2),BorderSizePixel=0,
            }))
        end
    end
    local zuletzt=0
    return function(w)
        if w==zuletzt then return end
        zuletzt=w
        rahmen.Visible=w>0
        if w>0 then for _,r in ipairs(reihen) do r.BackgroundTransparency=1-w end end
    end
end
local lauf
function M.start(o)
    if lauf then lauf() end
    local kamera=workspace.CurrentCamera
    local vorher={CameraType=kamera.CameraType,CFrame=kamera.CFrame,Focus=kamera.Focus,FieldOfView=kamera.FieldOfView}
    local plan=o.runde and assert(o.film.runden[o.runde],"Unbekannter Kirmesfilm")
    local dauer=plan and plan.dauer or (o.kurz and o.film.kurz or o.film.dauer)
    local privat=plan and plan.privat
    local zeigen=not privat or o.tauschSicht==true
    local wahl=o.wahl or 1
    local aktiv=true
    local wurzel=Instance.new("Folder")
    local gui=Instance.new("ScreenGui")
    local effekt=Instance.new("ColorCorrectionEffect")
    local bindung
    local function stopp(grund)
        if not aktiv then return end
        aktiv=false
        if bindung then bindung:Disconnect() end
        lauf=nil
        effekt:Destroy()
        gui:Destroy()
        wurzel:Destroy()
        if kamera.Parent then
            for k,v in pairs(vorher) do kamera[k]=v end
        end
        if o.fertig then task.defer(o.fertig,grund or "ersetzt") end
    end
    lauf=stopp
    local function sicher(fn)
        local ok,fehler=pcall(fn)
        if not ok then
            warn("Kirmesfilm",fehler)
            stopp("Fehler")
        end
    end
    sicher(function()
        assert(#o.gaeste>=1 and #o.gaeste<=4)
        wurzel.Name="KirmesFilm"
        wurzel.Parent=workspace
        gui.ResetOnSpawn=false
        gui.DisplayOrder=900
        gui.IgnoreGuiInset=true
        gui.Parent=o.gui
        effekt.Parent=kamera
        local ursprung=o.ursprung or CFrame.new(0,3800,0)
        local function text(s) return o.fr and assert(o.texte[s],s) or s end
        local augen=plan and function() end or auge(gui)
        local titel=neu("TextLabel",gui,{
            AnchorPoint=mitte,Position=UDim2.fromScale(.5,.87),Size=UDim2.fromScale(.9,.08),
            BackgroundTransparency=1,TextColor3=Color3.fromRGB(255,237,209),TextStrokeTransparency=.15,
            TextScaled=true,Font=Enum.Font.GothamMedium,Text="",ZIndex=5,
        })
        neu("UITextSizeConstraint",titel,{MaxTextSize=32})
        local dunkel=neu("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=schwarz,BorderSizePixel=0,ZIndex=4})
        local skip=neu("TextButton",gui,{
            AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(.97,.08),Size=UDim2.fromOffset(132,42),
            Text=o.fr and "Passer" or "Überspringen",Font=Enum.Font.GothamMedium,TextSize=15,
            BackgroundColor3=schwarz,BackgroundTransparency=.46,TextColor3=Color3.new(1,1,1),ZIndex=6,
        })
        -- Kein Hinweis auf die Auswahl und kein lokaler vorzeitiger Ausstieg beim Tausch.
        skip.Visible=not privat and (not plan or o.ueberspringen~=nil)
        skip.Activated:Connect(function()
            sicher(function()
                if o.ueberspringen then o.ueberspringen() else stopp("übersprungen") end
            end)
        end)
        local function lampe(x,y,d,ziel,farbe,winkel)
            local halter=neu("Part",wurzel,{Transparency=1,Size=Vector3.new(.1,.1,.1),
                CFrame=ursprung*CFrame.lookAt(Vector3.new(x,y,d),ziel)})
            sichern(halter)
            return neu("SpotLight",halter,{Angle=winkel,Range=60,Color=farbe,Shadows=false,Face=Enum.NormalId.Front})
        end
        local spot=lampe(0,6,12,Vector3.new(0,5,0),Color3.fromRGB(255,219,149),34)
        local oben=lampe(0,15,4,Vector3.new(0,2,0),Color3.fromRGB(255,183,94),86)
        local rot=lampe(2,8,8,Vector3.new(1,7,-6),Color3.fromRGB(255,74,49),80)
        local birne=lampe(-2,12,17,Vector3.new(0,6,8),Color3.fromRGB(255,40,23),114)
        local vorn
        if plan then
            local z=o.runde==1 and 23 or 7
            vorn=lampe(-3,8,z,Vector3.new(0,5,z-8),Color3.fromRGB(255,220,188),95)
        end
        local pool,zahl,stack={},{},{}
        local cf=ursprung
        local function erzeuge(k,m)
            local r={offset=null}
            local teil
            if k=="Karussell" then
                teil=kopie(o.karussell)
                r.offset=o.kartenNull:ToObjectSpace(teil:GetPivot())
                for _,d in ipairs(teil:GetDescendants()) do
                    if d:IsA("BasePart") and d.Material==Enum.Material.Neon then d.Material=Enum.Material.Metal end
                end
            elseif k=="Angebot" then
                local quelle=assert(o.gaeste[wahl]:FindFirstChild("Head"),"Avatar ohne Kopf")
                teil=kopie(quelle)
                r.offset=CFrame.Angles(0,math.pi,0)
            elseif k:sub(1,4)=="Gast" then
                teil=kopie(o.gaeste[tonumber(k:sub(5))])
                local box,size=teil:GetBoundingBox()
                local fuss=CFrame.new(box.Position-Vector3.new(0,size.Y/2,0))*teil:GetPivot().Rotation
                r.offset=fuss:ToObjectSpace(teil:GetPivot())
            elseif lage[k] then
                teil=kopie(assert(o.hasan:FindFirstChild(k,true),k))
                r.offset=lage[k]
                if k=="Glut" then teil.Material=Enum.Material.Neon end
            elseif k=="MaskeLacht" then
                teil=kopie(o.maske)
                assert(teil:IsA("BasePart"),"MaskeLacht als MeshPart übergeben")
                r.groesse=teil.Size
            else
                teil=Instance.new("Part")
                sichern(teil)
                if k=="Kugel" then teil.Shape=Enum.PartType.Ball end
                if k=="Walze" then
                    teil.Shape=Enum.PartType.Cylinder
                    r.offset=CFrame.Angles(0,0,math.pi/2)
                end
                teil.Color=Color3.fromHex(string.format("%06x",farben[m]))
                if m=="Gold" then teil.Material=Enum.Material.Metal
                elseif m=="Samt" or m=="Leinwand" then teil.Material=Enum.Material.Fabric
                elseif m=="Schatten" or m=="Rotlicht" or m=="Licht" then teil.Material=Enum.Material.Neon
                else teil.Material=Enum.Material.SmoothPlastic end
                if k=="Karte" then
                    local schild=neu("SurfaceGui",teil,{Face=Enum.NormalId.Back,CanvasSize=Vector2.new(900,470),LightInfluence=.12})
                    neu("TextLabel",schild,{AnchorPoint=mitte,Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.93,.88),
                        Text=string.upper(text("Heute! Freier Eintritt!")),TextColor3=Color3.fromRGB(96,19,13),
                        Font=Enum.Font.Antique,TextWrapped=true,TextScaled=true,BackgroundTransparency=1})
                end
            end
            r.teil=teil
            return r
        end
        local function stelle(k,m,x,y,d,w,h,l,a,b,c)
            if k=="-" then cf=table.remove(stack) return end
            local pose=cf*CFrame.new(x,y,d)*CFrame.Angles(a,b,c)
            if k=="+" then table.insert(stack,cf) cf=pose return end
            local id=k.."/"..m
            local i=(zahl[id] or 0)+1
            zahl[id]=i
            local liste=pool[id]
            if not liste then liste={} pool[id]=liste end
            local r=liste[i]
            if not r then r=erzeuge(k,m) liste[i]=r end
            local teil=r.teil
            if not lage[k] and teil:IsA("BasePart") then
                local mass=k=="Walze" and Vector3.new(h,w,l) or Vector3.new(w,h,l)
                if r.groesse then mass=mass*r.groesse end
                if r.mass~=mass then teil.Size=mass r.mass=mass end
            end
            if pose~=r.pose then teil:PivotTo(pose*r.offset) r.pose=pose end
            if not teil.Parent then teil.Parent=wurzel end
        end
        local alt=0
        local function bild()
            if not aktiv then return end
            local t=workspace:GetServerTimeNow()-o.start
            if t>=dauer then stopp("Ende") return end
            if t<0 then
                if plan then dunkel.BackgroundTransparency=1 end
                return
            end
            if not zeigen then dunkel.BackgroundTransparency=0 return end
            local z
            if plan then
                z=o.film.rundenbild(o.runde,t,#o.gaeste,wahl,zeigen)
                if z.dunkel then return end
            else
                z=o.film.bild(t,#o.gaeste,o.los,o.kurz)
            end
            local n=z.nr
            if n~=alt then
                for _,liste in pairs(pool) do
                    for _,r in ipairs(liste) do r.teil:Destroy() end
                end
                pool={}
                alt=n
            end
            zahl={}
            if plan then rundenBuehne(z,stelle) else bauen(z,stelle) end
            for id,liste in pairs(pool) do
                for i=#liste,(zahl[id] or 0)+1,-1 do
                    liste[i].teil:Destroy()
                    liste[i]=nil
                end
            end
            spot.Brightness=n==1 and 10 or (n==5 and 4 or 0)
            oben.Brightness=n>=2 and n<=7 and 5*z.licht or 0
            rot.Brightness=(n==8 or n==9) and 9*z.licht or 0
            birne.Brightness=9*(z.lampe or 0)
            effekt.Saturation=-.45*(1-z.farbe)
            effekt.TintColor=Color3.new(1,.36+.64*z.farbe,.32+.68*z.farbe)
            if n==7 then effekt.Saturation=-.85 effekt.TintColor=Color3.new(.81,.85,.9) end
            if plan then
                vorn.Brightness=4.6*z.licht
                spot.Brightness=(n==15 or n==17 or n==18) and 6*z.licht or 0
                oben.Brightness=3.4*z.licht
                rot.Brightness=(3.5-2.4*z.farbe)*z.licht
                birne.Brightness=(n==11 or n==12) and 3 or 0
            end
            effekt.Contrast=.14
            augen(z.augen)
            dunkel.BackgroundTransparency=z.blende
            titel.Text=z.text and text(z.text) or ""
            local k=z.kamera
            local blick=Vector3.new(table.unpack(k.blick))
            kamera.CameraType=Enum.CameraType.Scriptable
            kamera.CFrame=ursprung*CFrame.lookAt(Vector3.new(table.unpack(k.ort)),blick)*CFrame.Angles(0,0,math.rad(z.neigung))
            kamera.Focus=ursprung*CFrame.new(blick)
            kamera.FieldOfView=k.winkel
            if plan and (t<.11 or dauer-t<.11) then
                -- Den Ortswechsel hinter Schwarz halten. Der Avatar bleibt an seinem Platz.
                local f=math.clamp(math.min(t,dauer-t)/.11,0,1)
                kamera.CFrame=vorher.CFrame*CFrame.new(0,0,.17*f)
                effekt.Enabled=false
                dunkel.BackgroundTransparency=1-f
                titel.Text=""
            else
                effekt.Enabled=true
            end
        end
        bindung=RunService.RenderStepped:Connect(function() sicher(bild) end)
        bild()
        task.delay(math.max(0,o.start-workspace:GetServerTimeNow())+dauer+1,function() stopp("Zeitlimit") end)
    end)
    return stopp
end
return M
