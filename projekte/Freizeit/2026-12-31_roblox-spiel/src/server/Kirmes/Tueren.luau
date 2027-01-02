-- Hasans verschlossene Türen: drei Abkürzungen durch die Hallen. Sie gehen nur für den auf, der die schwarze Karte trägt,
-- und hinter ihm gleich wieder zu. Hasan selbst läuft außen herum.
-- bauen() muss vor den 3D-Teilen und vor Hasans Landkarte laufen: Ein Stück Hallenwand wird ausgetauscht.
local V = Vector3.new
local M = {
	WEITE = 12, -- so nah muss der Träger sein
	OFFEN = 2.6,
	-- Mitte des Wandstücks und die Richtung nach draußen
	ORTE = {
		{ halle = "Geisterbahn", ort = V(-79, 0, 14), raus = 1 },
		{ halle = "Spiegelkabinett", ort = V(79, 0, 6), raus = 1 },
		{ halle = "Autoscooter", ort = V(-57, 0, 66), raus = 1 },
	},
}
local samt, gold = Color3.fromRGB(104, 12, 20), Color3.fromRGB(214, 160, 62)

local function teil(eltern, name, cf, groesse, farbe, stoff, fest)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, fest == true, false, fest == true
	p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff
	p.Parent = eltern
	return p
end

function M.bauen(karte)
	local liste = {}
	for nr, t in M.ORTE do
		local halle = karte:WaitForChild(t.halle)
		local wand, mauer
		for _, o in halle:GetDescendants() do
			if o.Name == "Mauer" and o:IsA("BasePart") and ((o.Position - t.ort) * V(1, 0, 1)).Magnitude < 2 then
				wand, mauer = o.Parent, o
			end
		end
		if not wand then
			warn("Keine Wand für die Tür: " .. t.halle)
			continue
		end
		local breit, hoch, farbe, stoff = mauer.Size.X, mauer.Size.Y, mauer.Color, mauer.Material
		local mitte = CFrame.new(t.ort.X, 0, mauer.Position.Z)
		wand:Destroy()
		local g = Instance.new("Model")
		g.Name = "Geheimtuer" .. nr
		local seite = (breit - 6) / 2
		for _, s in { -1, 1 } do
			teil(g, "Wand", mitte * CFrame.new(s * (3 + seite / 2), hoch / 2, 0), V(seite, hoch, 1), farbe, stoff, true)
			for _, v in { -1, 1 } do
				teil(
					g,
					"Rahmen",
					mitte * CFrame.new(s * 3.1, 4.7, v * 0.62),
					V(0.45, 9.4, 0.3),
					gold,
					Enum.Material.Metal
				)
			end
		end
		teil(g, "Wand", mitte * CFrame.new(0, 9 + (hoch - 9) / 2, 0), V(6, hoch - 9, 1), farbe, stoff, true)
		local tuer = teil(g, "Tuer", mitte * CFrame.new(0, 4.5, 0), V(6, 9, 0.5), samt, Enum.Material.Fabric, true)
		-- Falten im Samt und auf beiden Seiten Hasans Zeichen: eine schwarze Karte im goldenen Ring
		local falten = { tuer }
		for _, v in { -1, 1 } do
			for i = -2, 2 do
				local p = teil(
					g,
					"Falte",
					mitte * CFrame.new(i * 1.2, 4.5, v * 0.3),
					V(0.5, 9, 0.3),
					samt:Lerp(Color3.new(), i % 2 == 0 and 0.35 or 0.1),
					Enum.Material.Fabric
				)
				table.insert(falten, p)
			end
			local ring = teil(
				g,
				"Ring",
				mitte * CFrame.new(0, 5.4, v * 0.5) * CFrame.Angles(0, math.pi / 2, 0),
				V(0.12, 2.3, 2.3),
				gold,
				Enum.Material.Neon
			)
			ring.Shape = Enum.PartType.Cylinder
			local karteTeil = teil(
				g,
				"Karte",
				mitte * CFrame.new(0, 5.4, v * 0.6) * CFrame.Angles(0, 0, 0.14),
				V(1.05, 1.5, 0.1),
				Color3.fromRGB(14, 11, 14),
				Enum.Material.SmoothPlastic
			)
			table.insert(falten, ring)
			table.insert(falten, karteTeil)
		end
		g:SetAttribute("Offen", false)
		g.Parent = halle
		table.insert(liste, { nr = nr, modell = g, tuer = tuer, teile = falten, ort = t.ort + V(0, 4, 0), zu = 0 })
	end
	return liste
end

-- sende(name, daten), ton(name, ort), netz: Hasans Landkarte
function M.neu(liste, netz, sende, ton)
	local api = {}
	local function stelle(t, auf)
		t.offen = auf
		t.modell:SetAttribute("Offen", auf)
		t.tuer.CanCollide = not auf
		t.tuer.CanQuery = not auf
		netz.offen[t.tuer] = auf or nil
		for _, p in t.teile do
			p.Transparency = auf and 1 or 0
		end
	end
	-- traeger: Ort des Kartenträgers oder nil, leute: Orte aller, damit niemand eingeklemmt wird
	function api.schritt(jetzt, traeger, leute)
		for _, t in liste do
			if traeger and ((traeger - t.ort) * V(1, 0, 1)).Magnitude < M.WEITE then
				t.zu = jetzt + M.OFFEN
				if not t.offen then
					stelle(t, true)
					ton("TuerAuf", t.ort)
					sende("Tuer", { nr = t.nr, ort = t.ort })
				end
			elseif t.offen and jetzt >= t.zu then
				local steht = false
				for _, o in leute do
					steht = steht or (math.abs(o.X - t.ort.X) < 5 and math.abs(o.Z - t.ort.Z) < 2)
				end
				if not steht then
					stelle(t, false)
				end
			end
		end
	end
	function api.zu()
		for _, t in liste do
			stelle(t, false)
		end
	end
	return api
end

return M
