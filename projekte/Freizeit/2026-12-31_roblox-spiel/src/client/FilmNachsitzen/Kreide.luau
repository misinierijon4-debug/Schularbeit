-- Zeichenfläche 1600 × 900. Reihenfolge = Schreibreihenfolge, keine Bilddateien.
local function zeichnung(n,spieler,zeit)
    local liste = {}
    local t=zeit or 0
    local function k(a,b)
        return math.min(1,math.max(0,(t-a)/(b-a)))
    end
    local function anfang(index,anteil)
        for i=#liste,index+math.floor((#liste-index)*anteil)+1,-1 do liste[i]=nil end
    end
    local function linie(w,...)
        local p={...}
        for i=1,#p-2,2 do
            local j=#liste+1
            local dx,dy=p[i+2]-p[i],p[i+3]-p[i+1]
            local l=math.sqrt(dx*dx+dy*dy)
            local gap=math.min(.06,(1.2+.9*math.sin(j*47))/math.max(l,1))
            liste[j]={p[i]+gap*dx,p[i+1]+gap*dy,p[i+2],p[i+3],w*(1+.14*math.sin(j*19.4))}
        end
    end
    local function stift(x,y,s)
        return function(w,...)
            local p={...}
            for i=1,#p,2 do p[i],p[i+1]=x+p[i]*s,y+p[i+1]*s end
            linie(w*s,table.unpack(p))
        end
    end
    local function bogen(f,w,x,y,r,h,a,b,k)
        local p={}
        for i=0,k do
            local t=a+(b-a)*i/k
            p[#p+1]=x+r*math.cos(t)+1.4*math.sin(i*3.9)
            p[#p+1]=y+h*math.sin(t)+1.6*math.cos(i*2.5)
        end
        f(w,table.unpack(p))
    end
    local function uhr(x,y,r,t)
        local f=stift(x,y,r/100)
        bogen(f,7,0,0,100,99,0,6.32,24)
        for i=1,12 do
            local a=i*math.pi/6
            f(4,88*math.cos(a),88*math.sin(a),76*math.cos(a),76*math.sin(a))
        end
        local stunde=-2.1
        if zeit and n==4 then
            t=1.4+1.2*(zeit-14)^2
            stunde=stunde+(t-1.4)/12
        end
        f(9,55*math.cos(stunde),55*math.sin(stunde),0,0,69*math.cos(t),69*math.sin(t))
    end
    local function schnee(k)
        for i=1,k do
            local x,y=88+i*277%1430,63+i*i*19%555
            if zeit then
                x=x+14*math.sin(t*1.5+i)
                y=55+(y+t*(42+13*(i%7)))%634
            end
            linie(3+i%6,x,y,x-2,y+4+i%7)
        end
    end
    local function gesicht(f,art)
        bogen(f,7,0,0,65,63,-.4,5.94,18)
        if art==1 then
            f(7,-65,-8,-55,-56,-20,-68,30,-63,63,-37,64,-15,-64,-18)
            f(5,-53,-26,47,-23)
            bogen(f,6,-6,-82,16,16,0,6.3,8)
        elseif art==2 then
            f(7,-63,23,-82,49,-85,-20,-61,-59,-24,-72,21,-66,59,-44,74,12,84,49,58,32)
            f(7,-61,-14,-26,-42,18,-24,16,-44,58,-17)
        else
            f(8,-62,-11,-76,-54,-51,-48,-47,-82,-21,-61,14,-85,19,-62,69,-68,56,-38,68,-13)
        end
        for _,x in ipairs({-24,25}) do f(8,x,-4,x+1,8) end
        bogen(f,7,2,13,27,24,.15,3,6)
    end
    local function kind(x,y,s,art,aktion)
        local f=stift(x,y,s)
        gesicht(f,art)
        f(7,-22,61,-40,76,-50,142,43,141,34,75,17,62)
        f(5,-26,67,7,85,27,66)
        if aktion=="weg" then
            f(8,-39,78,-74,73,-91,129,-50,139,-36,86,5,119)
            local schritt=zeit and math.sin(t*12+art)*32 or 0
            f(7,-22,143,-65,174,-99+schritt,149,-105+schritt,166,-66,195,-6,168)
            f(8,12,144,52,156,78-schritt,201,102-schritt,191,78-schritt,190)
            f(7,29,82,79,108,119,62,119,42,127,56,141,42)
            f(5,-116,87,-158,87)
            f(5,-110,105,-135,106)
            f(6,-28,72,-98,48,-132,59)
        elseif aktion=="hand" then
            local a=zeit and k(32.84,33.62) or 1
            a=a*a*(3-2*a)
            f(8,32,76,74+10*a,117-68*a)
            local function arm(w,...)
                local p={...}
                for j=1,#p,2 do
                    p[j]=29+(p[j]-29)*a
                    p[j+1]=118+(p[j+1]-118)*a
                end
                f(w,74+10*a,117-68*a,table.unpack(p))
            end
            arm(8,109,-91,95,-119,112,-109,112,-146,123,-117,135,-137,129,-98,114,-89)
            if a>.2 then arm(6,126,-83) end
            f(7,-39,78,-75,120,-27,121)
        else
            f(7,35,78,74,117,29,118)
            f(7,-39,78,-75,120,-27,121)
        end
    end
    local function bank(x,y,s)
        local f=stift(x,y,s)
        f(7,-130,0,-114,-27,110,-29,134,2,-130,0,-129,18,131,18,133,3)
        for _,a in ipairs({-113,111}) do f(7,a,18,a-3,120,a+8,120) end
        f(4,-113,79,110,75)
        f(4,-79,-9,-25,-23,12,-11,57,-23,72,-10)
    end
    local function lehrer(x,y,s,traurig)
        local f=stift(x,y,s)
        bogen(f,6,0,0,90,97,-.2,6.14,27)
        f(9,-86,-8,-112,-85,-73,-68,-89,-120,-28,-92,15,-139,28,-102,92,-119,73,-79,110,-68,89,-12)
        f(5,-87,-16,-35,-66,-39,-45,4,-81,79,-35)
        for _,a in ipairs({-39,38}) do
            bogen(f,5,a,-1,29,28,0,6.34,12)
            f(10,a,-6,a+1,6)
            f(6,a-17,-38,a+15,-47)
        end
        f(5,-10,-4,9,-6,3,16,-5,25,9,26)
        if traurig then
            local m=zeit and k(22.3,24.6) or 1
            if m<1 then bogen(f,8,0,36+14*m,44,30-26*m,.2+m,2.9-m,9) else f(4,-26,56,1,53,24,58) end
        else bogen(f,8,0,36,44,30,.2,2.9,9) end
        f(7,-32,94,-102,123,-90,318,-12,314,2,273,24,316,97,311,88,122,31,91)
        f(5,-32,97,-54,140,-33,149,-49,164,3,265,44,159,31,143,49,128,34,93)
        f(7,-27,98,1,128,30,97)
        f(8,1,128,-11,176,1,203,13,175,0,128)
        for i=1,4 do f(3,-92,172+i*28,-54,171+i*28) end
        if traurig then
            f(8,-99,125,-154,253,-109,283,-66,142,-44,90,-73,47,-79,81,-68,119,-140,232)
            f(9,86,125,143,259,9,266,-4,246,93,231,84,181)
            for i=1,10 do f(9,43+i*7,98+i*3%17,50+i*7,106+i*3%17) end
            f(10,-230,283,193,282,206,306,-230,311,-231,284)
            f(6,-209,314,-204,397,184,396,189,305)
        else
            f(7,-100,124,-128,204,-205,162,-214,135,-229,149,-215,180,-120,243,-90,217)
            if n==3 then
                f(8,-220,145,-236,113,-246,121,-232,154)
                f(5,-248,153,-271,148)
                f(5,-237,103,-249,86)
            else
                f(5,-217,153,-295,15)
            end
            f(8,89,123,143,217,92,273,70,257,114,211,92,181)
            if n==3 then
                f(8,-71,316,-61,407,-141,425,-145,465,-28,430,0,336,55,477,137,465,90,449,72,314)
            else
                f(8,-71,316,-64,457,-109,479,-25,474,0,336,32,478,114,473,68,453,72,314)
            end
        end
    end
    if n==1 then
        linie(6,80,690,242,675,449,690,456,416,808,143,1161,421,1152,683,1342,671,1525,683)
        linie(8,393,432,805,107,1208,433,1156,419)
        linie(5,394,429,456,415)
        linie(6,997,245,998,159,1067,159,1067,305)
        linie(4,1032,133,1083,106,1138,114,1193,76)
        linie(6,456,420,1146,426)
        linie(5,469,436,1144,440)
        uhr(804,316,75,0)
        for _,x in ipairs({533,655,952,1074}) do
            local f=stift(x,495,1)
            f(6,-38,0,38,-1,39,109,-39,110,-38,0)
            f(4,0,0,-1,108)
            f(4,-38,48,38,47)
            f(6,-49,117,47,116)
        end
        linie(8,734,681,740,491,868,490,872,683,734,681)
        linie(5,804,493,802,681)
        for i=1,3 do linie(6,716-11*i,681+i*14,891+i*12,681+i*14) end
        for _,x in ipairs({198,329,1284,1420}) do
            local f=stift(x,678,.8+x%4*.18)
            f(7,0,0,4,-282)
            for i=1,4 do f(6,-22*i,-289+i*63,4,-354+i*55,22*i,-288+i*60) end
        end
        schnee(86)
        for i=0,5 do linie(-12,622+i*13,504,623+i*13,599) end
    elseif n==2 or n==3 then
        local rand=n==3 and 865 or 1006
        linie(6,124,99,rand,96,rand-5,429,128,431,124,99)
        linie(8,110,446,rand+12,444)
        if n==2 then
            linie(7,235,331,370,162,512,332,235,331,370,165,417,332)
            bogen(linie,6,614,254,96,96,0,6.3,25)
            linie(5,524,284,704,225,614,254,640,344)
        else
            local start=#liste
            uhr(586,261,127,1.4)
            if zeit then anfang(start,k(9,10.65)) end
            linie(8,1107,700,1108,111,1408,106,1415,689,1107,700)
            linie(6,1413,108,1516,56,1523,734,1416,691)
            linie(12,1495,408,1495,419)
        end
        for i=1,3 do
            kind(12+270*i,507,.84,i,"")
            bank(12+270*i,621,.93)
        end
        if n==3 and zeit then
            local weg=k(10.75,13.75)
            if weg<1 then
                local x=1008+277*weg
                local y=249-12*math.abs(math.sin(weg*13))
                local s=.92-.16*k(12.7,13.8)
                lehrer(x,y,s,false)
                if t<10.875 then
                    local a=math.min(1,(t-9)/1.12)*6.32
                    linie(5,x-213*s,y+162*s,586+126*math.cos(a),261+126*math.sin(a))
                end
            end
        else lehrer(n==2 and 1200 or 1280,249,.92,false) end
    elseif n==4 then
        uhr(274,238,139,5.7)
        for i=0,1 do
            local x=162+251*i
            linie(7,x,601,x-3,473,x+133,475,x+138,591)
            bank(x+63,595,.92)
        end
        linie(8,543,711,545,140,759,138,764,324)
        linie(6,545,139,473,89,472,411)
        linie(5,809,661,1053,642,1245,665,1499,633)
        linie(6,1133,335,1314,186,1482,330,1453,320,1455,484,1160,488,1159,319,1133,335)
        linie(7,1272,485,1275,363,1342,363,1344,483)
        for _,x in ipairs({1210,1400}) do
            linie(5,x-32,350,x+28,349,x+29,415,x-34,415,x-32,350,x,415,x+28,350)
        end
        if zeit then
            for i=1,3 do
                local start=14.3+(3-i)*1.03
                local lauf=k(start,start+3.22)
                local heim=k(start+2.55,start+3.22)
                if t>=start and lauf<1 then
                    local x=599+710*lauf
                    local y=465+(i-2)*52-19*math.abs(math.sin(12*t+i))
                    kind(x,y*(1-heim)+424*heim,1.01-.78*heim,i,"weg")
                end
            end
        else
            kind(708,478,1.08,1,"weg")
            kind(965,408,.98,2,"weg")
            kind(1192,553,.79,3,"weg")
        end
        schnee(89)
    elseif n==5 then
        linie(5,172,126,641,122,641,430,175,431,172,126)
        uhr(396,275,114,1.57)
        for i=1,2 do
            local x=304*i
            linie(7,x-95,601,x-93,470,x+92,476,x+96,587)
            bank(x,590,1.12)
        end
        if zeit and t<21.4 then
            local a=k(20,21.4)
            lehrer(1390-260*a,211-13*math.abs(math.sin(t*9)),.99,false)
        else
            local a=zeit and k(21.4,22.14) or 1
            lehrer(1130,211+51*a,1.08+.1*a,true)
        end
    elseif n==6 or n==7 then
        for _,i in ipairs({3,2,1,5,4}) do
            local x=274*i-14
            kind(x,407,.99,1+(i+1)%3,(n==7 and i==4) and "hand" or "")
            bank(x,548,.97)
        end
    elseif n==8 then
        bogen(linie,26,801,506,619,195,.29,2.92,28)
        bogen(linie,9,810,499,604,191,.47,2.6,18)
    elseif n==9 then
        linie(5,297,83,1304,84,1300,724,294,728,297,83)
        linie(13,539,107,1060,108)
        linie(5,452,129,549,111,1054,111,1144,126)
        for j=1,3 do
            local y=174+j*135
            linie(7,319,y,319,y+74)
            linie(4,328,y,328,y+74)
        end
        linie(6,1303,563,1201,564)
        bogen(linie,4,1302,563,101,102,1.58,3.14,10)
        for i=1,4 do
            local x,y=575+(i-1)%2*442,218+math.floor((i-1)/2)*273
            local f=stift(x,y,1)
            f(7,-163,0,163,-3,165,105,-162,108,-163,0)
            f(4,-150,94,154,92)
            for _,a in ipairs({-87,85}) do
                f(4,a-39,68,a-36,11,a+39,16,a+36,73,a-39,68)
                f(4,a,15,a-2,70)
                local besetzt=i<=2 and ((a<0 and i<=spieler) or (a>0 and i+2<=spieler))
                if not besetzt then f(5,a-52,137,a-50,204,a+49,201,a+48,137) end
            end
        end
        for i=1,spieler do
            local f=stift(575+((i-1)%2)*442+(i<=2 and -87 or 85),389,1)
            f(10,-24,21,-58,6,-62,-61,-52,-76,-43,-43,-44,-14)
            f(10,28,21,61,4,60,-53,48,-74,43,-40,46,-11)
            bogen(f,9,0,-16,41,43,0,6.3,18)
            f(7,-46,22,-38,45,40,44,49,20)
            f(5,-22,32,20,32)
            if i%2==0 then f(7,-38,-29,-55,-67,0,-59,49,-81,35,-31)
            else bogen(f,8,0,-26,38,15,3.2,6.2,9) end
        end
    elseif n==10 then
        linie(14,588,824,589,87,1003,89,1009,823,588,824)
        linie(6,612,804,608,112,982,108,984,790)
        bogen(linie,12,926,495,26,26,0,6.3,14)
        for i=1,14 do linie(5,597,130+i*44,609,115+i*44) end
    end
    if zeit then
        if n==1 then anfang(0,k(-.07,2.42))
        elseif n==2 then anfang(0,k(3,7.5))
        elseif n==5 and t>=26 then
            for _,s in ipairs(liste) do s[6]=1-k(26.15,27.47) end
        elseif n==6 then anfang(0,k(26.95,30.72))
        elseif n==9 then anfang(0,k(39,42.88))
        elseif n==10 then
            anfang(0,k(44.84,46.56))
            local w=k(46.78,47.6)
            w=w*w*(3-2*w)
            if w>0 then
                local rest={}
                for _,s in ipairs(liste) do
                    local grenze=1045-512*w
                    if math.min(s[1],s[3])<grenze then
                        s[1],s[3]=math.min(grenze,s[1]),math.min(grenze,s[3])
                        if w<1 then rest[#rest+1]=s end
                    end
                end
                liste=rest
            end
        end
    end
    assert(#liste<=500,"Zu viele Striche")
    return liste
end
return zeichnung
