local zeichne=require(script.Parent.Kreide)
local function spuren(z,spieler)
    local n,t=z.n,z.t
    if n<=5 or n==9 then t=math.floor(t*8)/8 end
    local tafel,mund={},{}
    local function dazu(bild,zeit,dx,zoom,dy)
        for _,s in ipairs(zeichne(bild,spieler,zeit)) do
            for i=1,3,2 do
                s[i]=800+(s[i]-800)*zoom+dx
                s[i+1]=450+(s[i+1]-450)*zoom+(dy or 0)
            end
            s[5]=s[5]*zoom
            if math.max(s[1],s[3])>=0 and math.min(s[1],s[3])<=1600 then
                tafel[#tafel+1]=s
            end
        end
    end
    if n==2 and t<4 then
        local a=t-3
        local dx=1600*(1-a*a*(3-2*a))
        dazu(1,3,dx-1600,1)
        dazu(2,t,dx,1)
    elseif n==6 then
        if t<27.5 then dazu(5,t,1.42*900/4.93,.27,-.36*900/4.93) end
        dazu(6,t,0,1)
    elseif n==8 then
        dazu(7,35,0,1)
        local striche=zeichne(8,spieler)
        local k=z.mund*28
        for i=1,math.ceil(k) do
            local s=striche[i]
            local a=math.min(1,k-i+1)
            s[3]=s[1]+(s[3]-s[1])*a
            s[4]=s[2]+(s[4]-s[2])*a
            mund[i]=s
        end
        if k==28 then
            for i=29,#striche do mund[i]=striche[i] end
        end
    else
        dazu(n,t,z.pan,z.zoom)
    end
    assert(#tafel+#mund<=500)
    return tafel,mund
end
return spuren
