-- Karussell (X -16..16, Z -16..16, Höhe 18).
-- Schritt 1: Begehbarer Rohbau mit Drehteil und den 4 Maskenplätzen.
-- Wird in Schritt 2 zum fertig gestalteten Musterbereich ausgebaut.
local r = require("@lune/roblox")
local C = r.CFrame

return function(k)
	local part, pipe, F = k.part, k.pipe, k.FARBE
	local raum = k.neuesModell("Karussell")

	-- Stationäre untere Stufe (0.45 hoch, leicht begehbar ohne Sprung)
	local basis = pipe(0, 0.225, 0, 0.45, 31.2, "y", F.holzAlt, "WoodPlanks", false)
	basis.Name = "Podest"

	-- 4 Maskenplätze auf dem stationären Außenrand (Radius 14.2, nach außen blickend)
	for i, wkl in { k.pi * 0.25, k.pi * 0.75, k.pi * 1.25, k.pi * 1.75 } do
		local mx = k.sin(wkl) * 14.1
		local mz = k.cos(wkl) * 14.1
		local m = k.mark("Maskenplatz", mx, mz, 3.0, { Nr = i })
		m.CFrame = C.lookAt(r.Vector3.new(mx, 3.0, mz), r.Vector3.new(mx * 2, 3.0, mz * 2))
		local platte = pipe(mx, 0.47, mz, 0.06, 2.2, "y", F.messing, "Metal", true)
		platte.Name = "Maskenring"
	end

	-- Drehbare Karussell-Scheibe (Dreht = true)
	local scheibe, alt = k.drehmodell("KarussellScheibe", 0, 0.65, 0, "y", raum)
	local deck = pipe(0, 0.675, 0, 0.45, 25.4, "y", F.holz, "WoodPlanks", false)
	deck.Name = "Drehboden"
	local kern = pipe(0, 6.2, 0, 10.6, 6.6, "y", F.rot, "Wood", false)
	kern.Name = "Mittelachse"
	local dach = pipe(0, 12.6, 0, 1.4, 28.0, "y", F.rotHell, "Fabric", true)
	dach.Name = "DachRohbau"
	local spitze = pipe(0, 15.6, 0, 4.8, 1.2, "y", F.messing, "Metal", true)
	spitze.Name = "Spitze"

	-- 8 einfache Platzhalter-Stangen und -Pferdeblöcke
	for i = 0, 7 do
		local a = i * (2 * k.pi / 8)
		local px, pz = k.sin(a) * 9.8, k.cos(a) * 9.8
		pipe(px, 6.4, pz, 11.2, 0.32, "y", F.messing, "Metal", false).Name = "Stange"
		local pferd = part("PferdRohbau", px, 3.8, pz, 1.2, 1.8, 2.8, F.elfenbein, "Wood", true)
		pferd.CFrame = C.lookAt(r.Vector3.new(px, 3.8, pz), r.Vector3.new(px * 2, 3.8, pz * 2))
	end

	k.setzeRaum(alt)
	return scheibe
end
