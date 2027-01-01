-- Baut die sauberen Zeichnungen aus dünnen Teilen. Nur diese sehen die Spieler, für jede Form immer genau gleich.
-- Das Handy liest „Seit“ und malt die Striche danach einen nach dem anderen sichtbar (client/Bild.luau).
local Shared = game:GetService("ReplicatedStorage").Shared.Kunststunde
local Strich = require(Shared.Kreidestrich)
local M = {}

local function teil(eltern, name, farbe, groesse, cf)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = groesse
	p.CFrame = cf
	p.Color = farbe
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Parent = eltern
	return p
end

-- linien: Listen von Punkten, ebene: Z zeigt zum Betrachter. Die Teile heißen 1, 2, 3 … in Malreihenfolge
function M.linien(eltern, name, ebene, linien, dick)
	local m = Instance.new("Model")
	m.Name = name
	local kern = teil(m, "Kern", Strich.WEISS, Vector3.one * 0.1, ebene)
	kern.Transparency = 1
	m.PrimaryPart = kern
	local nr = 0
	for _, punkte in linien do
		for _, s in Strich.stuecke(punkte, dick * 7, dick * 0.22) do
			nr += 1
			local cf, groesse = Strich.teil(ebene, s, dick)
			teil(m, tostring(nr), Strich.WEISS, groesse, cf)
		end
	end
	m:SetAttribute("Striche", nr)
	m:SetAttribute("Seit", workspace:GetServerTimeNow())
	m.Parent = eltern
	return m
end

function M.form(eltern, name, art, ebene, hoch, breit, dick)
	return M.linien(eltern, name, ebene, Strich.form(art, hoch, breit), dick)
end

return M
