-- Prüft die echten Kamerabahnen gegen die Filmkulisse. Keine Roblox-Physik nötig.
local film=require("../../src/shared/Level/KirmesFilm")
local bauen=require("../../src/client/FilmKirmes/Buehne")
local function zurueck(v,x,y,z,a,b,c)
    local i,j,k=v[1]-x,v[2]-y,v[3]-z
    local cos,sin=math.cos,math.sin
    j,k=j*cos(a)+k*sin(a),k*cos(a)-j*sin(a)
    i,k=i*cos(b)-k*sin(b),k*cos(b)+i*sin(b)
    return {i*cos(c)+j*sin(c),j*cos(c)-i*sin(c),k}
end
local function trifft(v,w,g)
    local l,r=0,1
    for i=1,3 do
        local d=w[i]-v[i]
        if math.abs(d)<1e-6 then
            if math.abs(v[i])>g[i] then return false end
        else
            local a,b=(-g[i]-v[i])/d,(g[i]-v[i])/d
            l=math.max(l,math.min(a,b))
            r=math.min(r,math.max(a,b))
        end
    end
    return l<=r
end
local function pruefe(z,buehne)
    local cam,ziel=z.kamera.ort,z.kamera.blick
    local stack={}
    local function teil(k,m,x,y,d,w,h,l,a,b,c)
        if k=="-" then
            local paar=table.remove(stack)
            cam,ziel=paar[1],paar[2]
            return
        end
        local v=zurueck(cam,x,y,d,a,b,c)
        if k=="+" then
            table.insert(stack,{cam,ziel})
            cam,ziel=v,zurueck(ziel,x,y,d,a,b,c)
            return
        end
        if k=="Karussell" then
            assert(v[1]^2+v[3]^2>16^2)
        elseif k:sub(1,4)=="Gast" then
            assert(math.abs(v[3])>1 or math.abs(v[1])>1.35 or v[2]>5.8)
        elseif k=="MaskeLacht" then
            assert(math.abs(v[3])>.65 or math.abs(v[1])>.85)
        elseif m=="Hasan" and not z.id then
            assert(cam[1]^2+cam[3]^2>4^2)
        else
            assert(math.abs(v[1])>w/2+.08 or math.abs(v[2])>h/2+.08 or math.abs(v[3])>l/2+.08,
                "Kamera in "..m.." bei "..z.t)
        end
        -- Der Vorhang ist in 1 das Motiv und enthüllt in 2 absichtlich den Platz.
        if (m=="Samt" or m=="Leinwand") and z.nr>=3 and (k=="Block" or h>10) then
            local bZ=zurueck(ziel,x,y,d,a,b,c)
            assert(not trifft(v,bZ,{w/2,h/2,l/2}),"Wand vor Motiv bei "..z.t)
        end
    end
    local szene=buehne or bauen
    szene(z,teil)
end
for _,kurz in ipairs({false,true}) do
    for i=0,24*(kurz and film.kurz or film.dauer) do pruefe(film.bild(i/24,2,1,kurz)) end
end
for n=1,4 do
    for los=0,math.max(n,2)-1 do
        for i=0,96 do pruefe(film.bild(35+i/12,n,los,false)) end
    end
end
print("Kameraraum und Blickstrahl gegen die Bühnenwände geprüft")
local runde=require("../../src/client/FilmKirmes/Runde")
for id,plan in ipairs(film.runden) do
    for i=0,plan.dauer*24 do
        pruefe(film.rundenbild(id,i/24,2,1,true),runde)
    end
end
print("Kamerabahnen der sechs Rundenfilme geprüft")
