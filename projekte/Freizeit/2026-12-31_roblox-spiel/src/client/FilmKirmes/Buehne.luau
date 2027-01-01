-- Dieselben lokalen Transformationen für die Client-Kopie und den 3D-Renderer.
-- Ausgabe: Art, Material, Position, Größe, Eulerwinkel (XYZ, Radiant).
local sin,cos,pi=math.sin,math.cos,math.pi
local function begrenze(x) return math.min(1,math.max(0,x)) end
return function(z,p)
    local n,t,u=z.nr,z.t,z.u
    local function gruppe(x,y,d,a,b,c) p("+","",x,y,d,1,1,1,a or 0,b or 0,c or 0) end
    local function ende() p("-","",0,0,0,1,1,1,0,0,0) end
    local function form(k,m,x,y,d,w,h,l,a,b,c)
        p(k,m,x,y,d,w,h,l,a or 0,b or 0,c or 0)
    end
    local function ei(m,x,y,d,w,h,l,r) form("Kugel",m,x,y,d,w,h,l,0,0,r) end
    local function rohr(m,x,y,d,w,h,r) form("Walze",m,x,y,d,w,h,w,0,0,r) end
    local function glanz(x,y,d,s) ei("Licht",x,y,d,s,s,s) end
    local function vorhang(x,y,d,w,h,m)
        form("Block",m,x,y,d-.28,w,h,.28)
        local zahl=math.ceil(w/.78)
        for i=1,zahl do
            local a=x+w*((i-.5)/zahl-.5)
            rohr(m,a,y,d+.053*cos(i*3),w/zahl*1.18,h)
        end
    end
    local function kette(x,y,d,w,h,zahl)
        for i=0,zahl-1 do
            local a=(i+.5)/zahl-.5
            local b=y-h*(1-4*a*a)
            local l=8*a*h/w
            form("Block","Gold",x+w*a,b,d,w/zahl*math.sqrt(1+l*l)+.04,.043,.043,0,0,math.atan(l))
            glanz(x+w*a,b-.1,d+.08,.17)
        end
    end
    local function hut(s,schwarz)
        local m=schwarz and "Schatten" or "Filz"
        rohr(m,0,0,0,2*s,.09*s)
        rohr(m,0,.61*s,0,1.38*s,1.2*s)
        rohr(m,0,1.21*s,0,1.45*s,.07*s)
        if not schwarz then
            rohr("Samt",0,.21*s,0,1.405*s,.28*s)
            rohr("Gold",0,.36*s,0,1.42*s,.027*s)
        end
    end
    local function haar()
        ei("Filz",0,0,0,1.23,1.52,1.22)
        for i=1,18 do
            ei("Haar",.52*sin(i*.349),-.11,.52*cos(i*.349),.3,1+.16*cos(i),.32,.08*sin(i))
        end
    end
    local function gast(x,y,d,j,klatscht,maske)
        local lachen=n==4 and sin(u*15+j)*.16 or 0
        gruppe(x,y+math.abs(lachen),d,0,0,lachen)
        ei("Filz",0,-1.27,0,1.57,1.94,.81)
        ei("Filz",0,0,0,.83,1.07,.74)
        if j%3==0 then rohr("Haar",0,.35,0,1.03,.12) end
        if n==2 then
            for a=-1,1,2 do ei("Filz",a*.28,-2.63,0,.51,2.6,.62) end
        end
        if klatscht then
            local v=(1+cos(z.schlag+.13*j*(n==6 and (1-u/6) or 2)))/2
            for a=-1,1,2 do
                ei("Hand",a*(.39+.56*v),-.45,.64,.32,.63,.33,-a*.28)
                ei("Filz",a*(.45+.4*v),-1.17,.48,.28,.94,.32,a*(.65-.8*v))
            end
        end
        if maske then form("MaskeLacht","Holz",0,0,.38,1,1,1) end
        ende()
    end
    local function raenge()
        vorhang(0,11,-11,54,26,"Samt")
        for a=-1,1,2 do
            gruppe(a*20,0,0,0,-a*pi/2,0)
            vorhang(0,11,0,23,26,"Samt")
            kette(0,9,.9,17,2,16)
            ende()
        end
        for i=-2,2 do kette(i*8,10,-9,8,2,13) end
        for j=0,2 do
            local y=1.92+j*1.88
            form("Block","Samt",0,y-1.45,-2-j*1.8,40,1.3,.16)
            form("Block","Gold",0,y-.8,-1.88-j*1.8,40,.09,.1)
            for i=-10,10 do
                local a=i*1.75+.7*(j%2)
                local index=({[0]=7,2,10,5,12,3,8,1,9,6,11,4})[j*4+(i<0 and i+2 or i+1)%4]
                local m=n==6 and (i==-2 or i==-1 or i==1 or i==2) and index<=z.masken
                gast(a,y,-3-j*1.8,i+11*j,true,m)
            end
        end
    end
    if n~=5 then form("Block","Boden",0,-.12,0,165,.22,165) end
    if n==1 or n==2 then
        for a=-1,1,2 do
            local x=a*(9+z.offen*14)
            vorhang(x,n==1 and 6 or 10,n==1 and 0 or 49,18,n==1 and 12 or 24,"Samt")
            if n==1 then
                kette(x-a*4.6,11,1,8.8,2.6,13)
                form("Block","Gold",x-a*8.91,6,.46,.08,12,.08)
            end
        end
    end
    if n==2 or n==10 then
        gruppe(0,0,0,0,n==2 and u*.15 or -.12,0)
        form("Karussell","Karte",0,0,0,1,1,1)
        if n==2 then
            for j=0,2 do for i=1,40 do
                local a=i*pi/20
                glanz((15-j*.5)*sin(a),11.68+j*.44,(15-j*.5)*cos(a),.27)
            end end
        elseif z.lampe>.1 then
            ei("Rotlicht",0,11.8,15.46,.58,.78,.58)
        end
        ende()
    end
    if n==2 then
        for i=1,10 do kette(-53+i*5,6,-12,5,.8,7) end
        for j=1,3 do kette(0,19+j*3,29-3*j,49,6,39) end
        for i=1,59 do
            gast(19*sin(i*12.46),4+.42*sin(i)+.1*sin(t*5+i),23+6*sin(i*7.7),i,false,false)
        end
        for a=-1,1,2 do
            form("Block","Gold",-23+5*a,14,-32,.77,30,.76,0,0,a*.34)
        end
        gruppe(-23,27,-31,0,0,.104*t)
        for i=1,48 do
            gruppe(0,0,0,0,0,i*pi/24)
            for j=0,1 do
                form("Block","Licht",0,19+j*2,0,2.51+j*.26,.15,.16)
            end
            if i%3==0 then
                form("Block","Licht",0,10,0,.105,20,.1)
                gruppe(0,20,.8,0,0,-i*pi/24-.104*t)
                ei("Samt",0,-.75,0,3.3,1.88,2.3)
                rohr("Gold",0,0,0,3.35,.24)
                rohr("Licht",0,1,0,2.87,.14)
                ende()
            end
            ende()
        end
        ende()
        for j=0,3 do
            local x=19+6*j
            rohr("Samt",x,5,-6,6,10)
            for i=1,16 do
                gruppe(x,10,-6,0,i*pi/8,0)
                form("Block",i%2==0 and "Creme" or "Samt",0,3,1.6,1.25,7.15,.3,-.49)
                ende()
            end
            kette(x,10,-2,6,1,9)
        end
    elseif n==3 then
        raenge()
        local r=.21*sin(z.walzer)*.25
        gruppe(-1.6*z.sturz,-.18*z.sturz,0,-.048+.44*z.sturz,pi,.06*r-.58*z.sturz)
        for _,name in ipairs({"Rumpf","Schoesse","BeinL1","BeinL2","BeinR1","BeinR2","FussL","FussR"}) do
            form(name,"Hasan",0,0,0,1,1,1)
        end
        for a=-1,1,2 do
            local x=a*.85
            gruppe(x,5,0,.1+r,0,a*(.15+.78*math.sin(pi*u/6)^2+.38*z.sturz))
            for i=1,(a==1 and 3 or 2) do
                form("Arm"..(a==1 and "L" or "R")..i,"Hasan",-x,-5,0,1,1,1)
            end
            ende()
        end
        gruppe(0,6.76+.05*sin(z.walzer),0,.1*sin(u*1.7),.21*sin(u*1.6),r)
        haar()
        gruppe(-.62*z.sturz,.52+.72*z.sturz,0,0,0,-.077-.51*z.sturz)
        hut(1,false)
        ende()
        ende()
        ende()
    elseif n==4 then
        raenge()
        gruppe(z.hutX,z.hutY,.64,0,0,-.24-1.08*begrenze(u/1.26))
        gruppe(0,0,0,0,z.roll*5,0)
        hut(1,false)
        ende()
        ende()
        gruppe(-3+.68*begrenze(u/.46),.33,1,0,0,0)
        rohr("Samt",-3.6,0,0,.78,7.2,pi/2)
        rohr("Gold",0,0,0,.85,.17,pi/2)
        ei("Filz",.42,-.04,0,.96,.46,.65)
        for i=1,4 do
            ei("Hand",.9,-.13,.18*i-.43,.82-.06*i,.2,.19,-.11)
        end
        ende()
        for i=1,66 do ei("Gold",4*sin(i*4),.025,2*cos(i),.072,.04,.13) end
    elseif n==5 then
        vorhang(0,0,-2,10,9,"Samt")
        local f=z.maske
        gruppe(0,0,2.91*f,0,pi*f+.12*sin(2*u)*(1-f),-.055*cos(u))
        form("MaskeLacht","Holz",0,0,0,2.06,1.85,1.85)
        ende()
        for a=-1,1,2 do
            gruppe(a*(1.04+2*f),-.44+.047*sin(11*u),.18,0,0,a*.52)
            ei("Samt",0,-1.21,0,.92,1.94,.84)
            rohr("Gold",0,-.54,0,.84,.092)
            ei("Filz",0,0,0,.79,1.15,.68)
            for i=1,4 do ei("Hand",a*(.13*i-.4),.26,.23,.215,.65,.29,a*.27) end
            ei("Hand",-.34*a,-.07,.25,.37,.72,.33,-a*.64)
            ende()
        end
        gruppe(.36+.09*sin(11*u)+2*f,-.34+.055*sin(u*11),.56,0,0,-.26+.12*cos(u*11))
        rohr("Gold",.56,0,0,.137,.55,pi/2)
        rohr("Creme",.15,0,0,.054,.3,pi/2)
        ende()
    elseif n==6 then
        raenge()
    elseif n==7 then
        local f=z.flug
        gruppe(.28*f*sin(u*5),.245+f*(.58+.12*sin(u*6)), -6*f,-1.22+.23*f*cos(u*6),.19+.75*f*cos(4*u),.42*f*sin(5*u))
        form("Karte","Papier",0,0,0,2.28,1.2,.025)
        ende()
        for a=-1,1,2 do
            ei("Filz",a*1.79,.16,.76,.78,.48,1.3)
            for j=1,4 do form("Block","Gold",a*1.79,.38,.58+j*.086,.45,.038,.036) end
        end
        for i=1,100 do ei("Regen",4*sin(i*4),.01,5*cos(i)-4,.04,.02,.062) end
    elseif n==8 or n==9 then
        vorhang(0,10,-6.68,43,21,"Leinwand")
        kette(0,15.3,-5,24,2,24)
        for a=-1,1,2 do
            vorhang(a*11,8,-3,5,17,"Samt")
            rohr("Gold",a*7,6,2,.36,13)
            for i=1,11 do ei("Rotlicht",a*7,i,2.2,.26,.26,.26) end
        end
        for i=1,z.schatten do
            local x=(i-(z.schatten+1)/2)*z.abstand
            local gross=n==8 and begrenze((u-.48-.42*(i-1))/.28) or 1
            local a=x<0 and 1 or -1
            if gross>0 then
                gruppe(x,8*(gross-1),-5.41,0,0,0)
                ei("Schatten",0,4,0,3.32,6.84,.41)
                for j=-1,1,2 do ei("Schatten",j*.72,1.2,0,1.39,3.84,.44) end
                for j=-1,1,2 do
                    ei("Schatten",j*1.69,3.7,0,.76,5.43,.45,j*.13)
                end
                local wahl=i==z.zylinder and n==9
                gruppe(0,8,0,0,wahl and a*1.48*z.kopf or 0,wahl and -.09*z.kopf or 0)
                ei("Schatten",0,0,0,1.88,2.47,1.87)
                if wahl then
                    ei("Schatten",0,.06,.96,.39,.39,.78)
                    ei("Schatten",0,-.48,.77,.67,.65,.69)
                    if z.kopf>.3 then
                        ei("Rotlicht",-a*.61,-.276,.81,.56,.096,.78,-a*.11)
                    end
                end
                ende()
                if wahl and z.hut>.01 then
                    gruppe(0,8.8+1.28*z.ziehen,.24,0,0,a*(.05+.15*z.kopf+.45*z.ziehen))
                    hut(1.88*z.hut,true)
                    ende()
                    if z.ziehen>.01 then
                        ei("Schatten",-a*1.82,6.55+.62*z.ziehen,.37,.69,4.6+1.4*z.ziehen,.54,-a*.05)
                        ei("Schatten",-a*1.79,8.42+1.08*z.ziehen,.48,.78,.82,.61)
                    end
                end
                ende()
            end
        end
        for i=1,z.spieler do
            form("Gast"..i,"Spieler",(i-(z.spieler+1)/2)*math.min(2.84,8/z.spieler),0,0,1,1,1)
        end
    elseif n==10 and u<.46 then
        form("Gast1","Spieler",-1.42,0,32,1,1,1)
    end
end
