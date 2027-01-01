-- Lokale Kreide für eine Tafel mit sichtbarer Back-Seite (+Z).
-- Die übergebene Ebene liegt auf der Oberfläche. Keine Karte ändern.
local zeichne = require(script.Parent.Kreide)
local M = {}

function M.neu(eltern)
    local pool = {}
    local bild, anzahl, liste, sichtbar

    local function teil(i)
        if pool[i] then return pool[i] end
        local p = Instance.new("Part")
        p.Name = "Kreide"
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        p.Parent = eltern
        pool[i] = p
        return p
    end

    local api = {}
    function api.stelle(n, spieler, ebene, breite, hoehe, fortschritt)
        if bild ~= n or anzahl ~= spieler then
            liste = zeichne(n, spieler)
            bild, anzahl = n, spieler
        end
        api.linien(liste,ebene,breite,hoehe,math.floor(math.clamp(fortschritt,0,1)*#liste))
    end

    function api.linien(striche,ebene,breite,hoehe,ende)
        local sx, sy = breite / 1600, hoehe / 900
        ende=ende or #striche
        for i = 1, ende do
            local s = striche[i]
            local dx, dy = (s[3]-s[1])*sx, (s[2]-s[4])*sy
            local p = teil(i)
            p.Size = Vector3.new(math.max(.001, math.sqrt(dx*dx+dy*dy)),
                math.max(.001, math.abs(s[5])*math.min(sx,sy)), .005)
            p.CFrame = ebene * CFrame.new(((s[1]+s[3])*.5-800)*sx,
                (450-(s[2]+s[4])*.5)*sy, .005+.0001*(i%7))
                * CFrame.Angles(0, 0, math.atan2(dy,dx))
            p.Color = s[5]<0 and Color3.fromRGB(255,192,55) or Color3.fromRGB(236,233,220)
            p.Transparency = 1-(s[6] or 1)*(.92-.13*(.5+.5*math.sin(i*19)))
        end
        for i = ende+1, sichtbar or 0 do pool[i].Transparency = 1 end
        sichtbar = ende
    end

    function api.weg()
        for _,p in ipairs(pool) do p:Destroy() end
        table.clear(pool)
        sichtbar = 0
    end
    return api
end
return M
