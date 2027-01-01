-- Passt Nacht 3 in die echte Karte? Roans Rundweg, die Plätze vor den Rolltafeln, die Pausenkreide und der Weg nach oben
-- müssen frei von festen Teilen sein. Start: lune run tests/nachsitzen/wege
local Welt = require("./welt")
local s = Welt.neu({ "Eins" })
local teile = {}
for _, o in Welt.karte():GetDescendants() do
	if o:IsA("BasePart") and o.CanCollide then
		local c, h = o.CFrame, o.Size / 2
		local x, y, z = c.RightVector, c.UpVector, c.LookVector
		local function halb(a)
			return math.abs(x[a]) * h.X + math.abs(y[a]) * h.Y + math.abs(z[a]) * h.Z
		end
		local p = c.Position
		local w = { X = halb("X"), Y = halb("Y"), Z = halb("Z") }
		table.insert(teile, {
			name = o:GetFullName(),
			x1 = p.X - w.X,
			x2 = p.X + w.X,
			y1 = p.Y - w.Y,
			y2 = p.Y + w.Y,
			z1 = p.Z - w.Z,
			z2 = p.Z + w.Z,
		})
	end
end
-- Der Kasten um eine Strecke, rund: breit auf beiden Seiten, von 0,4 über dem Boden bis hoch
local function frei(was, a, b, boden, breit, hoch)
	local x1, x2 = math.min(a[1], b[1]) - breit, math.max(a[1], b[1]) + breit
	local z1, z2 = math.min(a[2], b[2]) - breit, math.max(a[2], b[2]) + breit
	for _, t in teile do
		if t.x1 < x2 and t.x2 > x1 and t.z1 < z2 and t.z2 > z1 and t.y1 < boden + hoch and t.y2 > boden + 0.4 then
			error(`{was}: {t.name} steht im Weg ({t.x1}..{t.x2}, {t.y1}..{t.y2}, {t.z1}..{t.z2})`)
		end
	end
end
local Z, Weg = s.Zahlen, s.Weg
for i, e in Weg.ECKEN do
	local n = Weg.ECKEN[i % 4 + 1]
	frei("Roans Weg " .. i, { e.X, e.Z }, { n.X, n.Z }, Z.Oben, 1.1, Z.Roan.Hoch)
end
for nr in Weg.TAFELN do
	local d = Weg.davor(nr)
	frei("Platz vor Tafel " .. nr, { d.X, d.Z }, { d.X, d.Z }, Z.Oben, 1, 5)
end
for i, o in Z.Pause.Orte do
	frei("Pausenkreide " .. i, { o[1], o[2] }, { o[1], o[2] }, 0, 1, 5)
end
frei("Aus Klasse 1a", { -38.5, 27 }, { -27, 27 }, 0, 1, 5)
frei("Zur Treppe", { -27, 27 }, { -30.4, 40 }, 0, 0.5, 5)
print(`Wege geprüft: Roans Runde, {#Weg.TAFELN} Rolltafeln, {#Z.Pause.Orte} Kreiden und der Weg zur Treppe sind frei.`)
