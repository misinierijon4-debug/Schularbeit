-- Wege, Alan zu entkommen: Fallgitter an den Innentüren und Dampfventile in den Räumen.
-- Die Regeln stehen in src/server/Flucht.luau. Alles bleibt über 10 Studs oder flach an der Wand,
-- damit Alan (9 hoch, Radius 2) überall durchpasst, solange kein Gitter unten ist.
local r = require("@lune/roblox")
local C, V = r.CFrame, r.Vector3.new
local rgb = r.Color3.fromRGB

-- Gleich hinter der Tür beginnt ein schmaler Gang: Der Hebel hängt dort an der Seitenwand (Zahl: so viel tiefer)
local GANG, RAMPE = { 0 }, { 1.1 }
-- Raum, x, Boden, z, Achse der Wand, Hebel auf der kleineren und der größeren Seite (Abstand zur Türmitte)
local TUEREN = {
	{ "Eingang", 0, 0, -20, "x", 5.3, 5.3 },
	{ "Eingang", 30, 0, 5, "z", 5.3, 5.3 },
	{ "Stromraum", 55, 0, -20, "x", 5.3, 5.3 },
	{ "Umkleide", 30, 0, -45, "z", -5.3, 5.3 },
	{ "Fließband", 0, 0, -70, "x", 5.3, 5.3 },
	{ "Umkleide", 55, 0, -70, "x", 5.3, -5.3 },
	{ "Fließband", -30, 0, -45, "z", 5.3, -5.3 },
	{ "Kesselhalle", -30, 0, -105, "z", 5.3, 5.3 },
	{ "Kesselhalle", 30, 0, -105, "z", 5.3, 5.3 },
	{ "Formenraum", -55, 0, -70, "x", 5.3, 5.3 },
	{ "Museum", -30, 0, 18, "z", 5.3, 5.3 },
	{ "Museum", -80, 0, 18, "z", -5.3, 5.3 },
	{ "Büro", -88, 12, 6, "x", 5.3, GANG },
	{ "Büro", -100, 12, -20, "x", -5.3, -5.3 },
	{ "Packhalle", -150, 0, -20, "x", 5.3, 5.3 },
	{ "Packhalle", -120, 0, -90, "x", -5.3, 5.3 },
	{ "Labor", -80, 0, -105, "z", 5.3, 5.3 },
	{ "Packhalle", -160, 0, -55, "z", RAMPE, 5.3 },
	{ "Labor", -160, 0, -125, "z", RAMPE, 5.3 },
}
-- Raum, x und z auf der Wandmitte, Boden, Richtung in den Raum
local VENTILE = {
	{ "Eingang", 30, 0, 19, -1, 0 },
	{ "Stromraum", 55, 0, 30, 0, -1 },
	{ "Umkleide", 30, 0, -33, 1, 0 },
	{ "Fließband", 15, 0, -20, 0, -1 },
	{ "Formenraum", -30, 0, -55, -1, 0 },
	{ "Kühlraum", -70, 0, -70, 0, -1 },
	{ "Lager", 80, 0, -111, -1, 0 },
	{ "Kesselhalle", 30, 0, -89, -1, 0 },
	{ "Museum", -80, 0, 9, 1, 0 },
	{ "Treppenhaus", -160, 0, 18, 1, 0 },
	{ "Büro", -114, 12, -20, 0, 1 },
	{ "Packhalle", -95, 0, -90, 0, 1 },
	{ "Labor", -160, 0, -115, 1, 0 },
	{ "Keller", -230, -14, -80, 1, 0 },
}
local STUFE = 1.2 -- Höhe einer Gitterlage, drei Stück liegen im Sturz übereinander
return function(b)
	local w = require("./anbauwerkzeug")(b)
	local part, neu, map = b.part, b.neu, b.map
	local GRIFF = rgb(255, 52, 30)
	local vorher = b.raum()
	for _, t in TUEREN do
		local gitter = neu("Model", "Fallgitter", map[t[1]])
		gitter:AddTag("Fallgitter")
		b.raum(gitter)
		-- lage: Mitte der Öffnung am Boden, der Blick geht quer durch die Tür
		local lage = C.new(t[2], t[3], t[4]) * C.Angles(0, t[5] == "z" and math.pi / 2 or 0, 0)
		for i = 1, 3 do
			local p = part("Lage" .. i, 0, 0, 0, 7.9, STUFE, 0.42, rgb(66, 60, 54), "DiamondPlate")
			p.CFrame = lage * C.new(0, 10.65, 0)
			if i == 1 then
				p.Color, p.Material = rgb(140, 92, 26), r.Enum.Material.CorrodedMetal -- unten die gelbe Kante
			end
		end
		for i, seite in { -1, 1 } do
			local gang = type(t[5 + i]) == "table" and t[5 + i]
			local laengs, quer = gang and 3.85 or t[5 + i], seite * (gang and 2.4 or 0.75)
			local x, z = t[2] + (t[5] == "x" and laengs or quer), t[4] + (t[5] == "x" and quer or laengs)
			local raus = t[5] == "x" and V(0, 0, seite) or V(seite, 0, 0)
			if gang then
				raus = t[5] == "x" and V(-1, 0, 0) or V(0, 0, -1)
			end
			local ort = V(x, t[3] + 4.2 - (gang and gang[1] or 0), z)
			local platte = part("Hebelplatte", 0, 0, 0, 0.8, 1.7, 0.3, w.STAHL, "CorrodedMetal", true)
			platte.CFrame = C.lookAt(ort, ort + raus)
			local knauf = ort + raus * 0.62 + V(0, 0.62, 0)
			w.strecke("Hebelarm", x, ort.Y - 0.2, z, knauf.X, knauf.Y, knauf.Z, 0.16, w.ROST, "Metal", true)
			-- Der rote Knauf glüht von selbst, damit man ihn auch ohne Lampe findet
			local griff = w.ei("Hebelknauf", 0, 0, 0, 0.6, 0.6, 0.6, GRIFF, "Neon")
			griff.CFrame = C.lookAt(knauf, knauf + raus)
			griff:AddTag("Fallhebel")
		end
	end
	for _, v in VENTILE do
		b.raum(map[v[1]])
		local raus = V(v[5], 0, v[6])
		local fuss = V(v[2], v[3], v[4])
		local function an(tiefe, hoch)
			return fuss + raus * tiefe + V(0, hoch, 0)
		end
		local von, bis = an(1, 0), an(1, 8.4)
		w.strecke("Dampfrohr", von.X, von.Y, von.Z, bis.X, bis.Y, bis.Z, 0.5, w.ROST, "CorrodedMetal", true)
		von, bis = an(1, 6.2), an(1.9, 5.9)
		w.strecke("Duese", von.X, von.Y, von.Z, bis.X, bis.Y, bis.Z, 0.42, w.DUNKEL, "Metal", true)
		for i = 0, 1 do
			local quer = part("Ventilrad", 0, 0, 0, 1.7, 0.2, 0.16, rgb(140, 28, 18), "Metal", true)
			quer.CFrame = C.lookAt(an(1.5, 4.2), an(2.5, 4.2)) * C.Angles(0, 0, math.pi / 4 + i * math.pi / 2)
		end
		local nabe = w.ei("Ventilnabe", 0, 0, 0, 0.5, 0.5, 0.5, rgb(255, 150, 40), "Neon")
		nabe.CFrame = C.lookAt(an(1.62, 4.2), an(2.6, 4.2))
		nabe:AddTag("Dampfventil")
	end
	b.raum(vorher)
end
