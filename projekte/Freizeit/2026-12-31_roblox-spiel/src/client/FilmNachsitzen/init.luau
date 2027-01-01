-- Lokale Wiedergabe. Die Hauptsitzung stellt die aktive Klasse, Roans
-- unbemaltes Rig und den gemeinsamen Startzeitpunkt bereit.
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local Level = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Level")
local Film = require(Level:WaitForChild("NachsitzenFilm"))
local FR = require(Level:WaitForChild("NachsitzenFilmTexte"))
local Tafel = require(script.Tafel)
local figur = require(script.Figur)
local spuren = require(script.Spuren)
local M = {}
local V,C = Vector3.new,CFrame.new
local aktiv

local function neu(klasse,eltern,werte)
    local o=Instance.new(klasse)
    for k,v in pairs(werte) do o[k]=v end
    o.Parent=eltern
    return o
end

local function anzeige(gui,stimme,tr)
    local schwarz=Color3.new(0,0,0)
    local decke=neu("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=schwarz,
        BorderSizePixel=0,BackgroundTransparency=1})
    local oben=neu("Frame",gui,{BackgroundColor3=schwarz,BorderSizePixel=0})
    local unten=neu("Frame",gui,{BackgroundColor3=schwarz,BorderSizePixel=0})
    local text=neu("TextLabel",gui,{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,
        Font=Enum.Font.GothamMedium,TextColor3=Color3.fromRGB(242,237,220),TextScaled=true,Text=""})
    local skip=neu("TextButton",gui,{AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(.96,.04),
        Size=UDim2.fromScale(.19,.085),BackgroundTransparency=.38,BackgroundColor3=schwarz,
        Font=Enum.Font.Gotham,Text=tr("Überspringen"),TextScaled=true,TextColor3=Color3.new(1,1,1)})
    neu("UITextSizeConstraint",skip,{MaxTextSize=18})
    skip.Activated:Connect(function()
        if skip.Active then
            skip.Active=false
            skip.Text=tr("Stimme abgegeben")
            stimme()
        end
    end)
    return function(z,ratio)
        local h=math.min(1,ratio*9/16)
        local top=.5-.455*h
        local bottom=.5+.37*h
        oben.Size=UDim2.fromScale(1,top)
        unten.Position=UDim2.fromScale(0,bottom)
        unten.Size=UDim2.fromScale(1,1-bottom)
        text.Position=UDim2.fromScale(.5,.5+.434*h)
        text.Size=UDim2.fromScale(.91,.055*h)
        text.Text=z.text and tr(z.text) or ""
        decke.BackgroundTransparency=z.sicht
    end
end

function M.spiele(o)
    if aktiv then aktiv() end
    local art=o.wiederholung and "kurz" or "lang"
    local dauer=Film.Filme[art].dauer
    local anzahl=math.clamp(o.spieler or 1,1,4)
    local start=o.start or workspace:GetServerTimeNow()
    local kamera=workspace.CurrentCamera
    local alt={kamera.CameraType,kamera.CFrame,kamera.FieldOfView,kamera.Focus,kamera.FieldOfViewMode}
    local gui,ordner,modell,verbindung
    local schilder={}
    local fertig=false
    local function ende()
        if fertig then return end
        fertig=true
        aktiv=nil
        if verbindung then verbindung:Disconnect() end
        kamera.CameraType=alt[1]
        kamera.CFrame=alt[2]
        kamera.FieldOfViewMode=alt[5]
        kamera.FieldOfView=alt[3]
        kamera.Focus=alt[4]
        if gui then gui:Destroy() end
        if modell then modell:Destroy() end
        if ordner then ordner:Destroy() end
        for _,schild in ipairs(schilder) do
            if schild.Parent then schild.Enabled=true end
        end
        if o.fertig then task.defer(o.fertig) end
    end
    aktiv=ende
    local function fehler(err)
        ende()
        warn("FilmNachsitzen",err)
    end
    local function aufbau()
        local function tr(s) return o.sprache=="fr" and assert(FR[s]) or s end
        ordner=neu("Folder",workspace,{Name="NachsitzenFilm"})
        gui=neu("ScreenGui",assert(Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")),
            {Name="NachsitzenFilm",DisplayOrder=210,IgnoreGuiInset=true,ResetOnSpawn=false})
        local zeige=anzeige(gui,function()
            if o.stimme then o.stimme() elseif anzahl==1 then ende() end
        end,tr)
        local pose
        pose,modell=figur(o.roan,ordner)
        local tafel,mund=Tafel.neu(ordner),Tafel.neu(ordner)
        local ebene=C(-48,6.2,.908)
        local h=4.93
        local w=h*16/9
        local function teil(cf,size,farbe,material)
            return neu("Part",ordner,{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,
                CastShadow=false,Size=size,CFrame=cf,Color=farbe,Material=material})
        end
        -- Lokale Auflage über der Schrift. Rückfahrt und Kreide bleiben auf derselben Ebene.
        local schiefer=teil(C(-48,6.2,.899),V(11.4,5,.014),Color3.fromRGB(28,48,38),Enum.Material.Slate)
        for _,obj in ipairs(o.klasse:GetDescendants()) do
            if obj:IsA("SurfaceGui") and obj.Enabled and obj.Parent.Name:find("Tafel") then
                schilder[#schilder+1]=obj
                obj.Enabled=false
            end
        end
        local licht={}
        for _,p in ipairs({
            {-58,9,6,122,178,252,2.9,19},
            {-45,8.6,3.8,255,178,106,1.3,11},
            {-47,7,8,181,209,255,.75,14},
        }) do
            local halter=teil(C(p[1],p[2],p[3]),V(.1,.1,.1),Color3.new(),Enum.Material.SmoothPlastic)
            halter.Transparency=1
            local l=neu("PointLight",halter,{Color=Color3.fromRGB(p[4],p[5],p[6]),Range=p[8],Shadows=#licht==0})
            licht[#licht+1]={l,p[7]}
        end
        local papier=teil(C(-46.95,2.85,12.53),V(2.1,.03,1.34),Color3.fromRGB(184,169,137),Enum.Material.SmoothPlastic)
        for j=1,10 do
            teil(papier.CFrame*C(0,.017,-.59+j*.108),V(1.94,.003,.006),Color3.fromRGB(102,121,121),Enum.Material.SmoothPlastic)
        end
        teil(C(-46.08,2.91,12.62)*CFrame.Angles(0,.41,0),V(.068,.068,1.34),Color3.fromRGB(202,141,51),Enum.Material.Wood)
        kamera.CameraType=Enum.CameraType.Scriptable
        kamera.FieldOfViewMode=Enum.FieldOfViewMode.Vertical
        local flacheKamera=Film.bild("lang",26).kamera
        local letzter
        local function schritt()
            local zeit=math.max(0,workspace:GetServerTimeNow()-start)
            if zeit>=dauer or workspace.CurrentCamera~=kamera then ende() return end
            local z=Film.bild(art,zeit)
            local ratio=kamera.ViewportSize.X/math.max(1,kamera.ViewportSize.Y)
            -- Flache Bilder auf die kleine Fläche des ersten Rückfahrtbildes setzen.
            local flach=z.raum==0
            local c=flach and flacheKamera or z.kamera
            kamera.CFrame=CFrame.lookAt(V(table.unpack(c.ort)),V(table.unpack(c.blick)))
            kamera.Focus=C(table.unpack(c.blick))
            kamera.FieldOfView=math.min(118,math.deg(2*math.atan(math.tan(math.rad(c.winkel/2))*math.max(1,16/9/ratio))))
            zeige(z,ratio)
            local tick=z.n*10000+math.floor(z.t*(flach and 8 or 24))
            if letzter==tick then return end
            letzter=tick
            local gesicht=pose(z)
            local a,b=spuren(z,anzahl)
            local groesse=flach and .27 or 1
            local feld=flach and ebene*C(1.42,.36,0) or ebene
            tafel.linien(a,feld,w*groesse,h*groesse)
            mund.linien(b,gesicht,.427*2.14,.676*2.14)
            schiefer.Color=flach and Color3.fromRGB(18,21,22) or Color3.fromRGB(28,48,38)
            for _,p in ipairs(licht) do p[1].Brightness=p[2]*z.licht*z.raum end
        end
        verbindung=Run.RenderStepped:Connect(function() xpcall(schritt,fehler) end)
        schritt()
    end
    xpcall(aufbau,fehler)
    return ende
end
return M
