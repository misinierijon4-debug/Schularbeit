-- Die Wurfbude: Masken klappen hoch, alle werfen gleichzeitig. Drei Wellen, dann geht das Licht aus, und Hasan schaut durchs Loch.
-- Der Server entscheidet über Treffer und stellt die Teile auf. Bewegt werden sie nur auf dem Handy (client/Kirmes/Wurfbude.luau)
-- mit den Formeln aus shared/Kirmes/Wurf.luau. Was gerade läuft, steht an unserem Modell: Akt und AktSeit.
local W = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Wurf)
local v3, rgb, pi = Vector3.new, Color3.fromRGB, math.pi
local flach = v3(1, 0, 1)
local MASKEN = { "MaskeLachtFern", "MaskeWeintFern", "MaskeSchreitFern", "MaskeTeufelFern", "MaskeGreisFern" }
local PUPPEN = { { 51.6, 40.6 }, { 54.8, 42 }, { 58.2, 42.6 }, { 61.5, 41.8 }, { 64.6, 40.4 } }
local F = {
	rot = rgb(142, 30, 28),
	dunkelrot = rgb(74, 16, 18),
	elfenbein = rgb(226, 208, 172),
	gold = rgb(190, 140, 54),
	holz = rgb(66, 42, 28),
	schwarz = rgb(18, 12, 10),
	haut = rgb(190, 160, 120),
	glas = rgb(70, 48, 30),
	blau = rgb(44, 70, 92),
	mattrot = rgb(92, 20, 22),
	matthell = rgb(150, 130, 98),
	warm = rgb(255, 176, 92),
}
local S = {
	holz = Enum.Material.Wood,
	dielen = Enum.Material.WoodPlanks,
	stoff = Enum.Material.Fabric,
	metall = Enum.Material.Metal,
	glatt = Enum.Material.SmoothPlastic,
	neon = Enum.Material.Neon,
}
local M = {}

------------------------------------------------------------------ Bauen
local function modell(name, eltern, lage)
	local m = Instance.new("Model")
	m.Name = name
	if lage then
		m:SetAttribute("Ruhe", lage) -- davon aus bewegt das Handy die Teile
	end
	m.Parent = eltern
	return m
end
local function teil(eltern, name, cf, groesse, farbe, stoff, form)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CastShadow = groesse.X * groesse.Y * groesse.Z > 0.6
	p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff or S.holz
	if form then
		p.Shape = Enum.PartType[form]
	end
	p.Parent = eltern
	return p
end
-- Runde Scheibe, Schauseite nach +Z
local function scheibe(eltern, name, cf, breit, dick, farbe, stoff)
	return teil(eltern, name, cf * CFrame.Angles(0, pi / 2, 0), v3(dick, breit, breit), farbe, stoff, "Cylinder")
end
-- Rundstab von a nach b
local function stab(eltern, name, a, b, dick, farbe, stoff)
	local lage = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, pi / 2, 0)
	return teil(eltern, name, lage, v3((b - a).Magnitude, dick, dick), farbe, stoff, "Cylinder")
end
-- Kopiert ein 3D-Teil der Karte. cf: wo sein „Platz“ hinkommt, hoch: gewünschte Höhe. nil, wenn es noch nicht geladen ist
local function kopie(vorlagen, art, cf, hoch, eltern)
	local gruppe = vorlagen[art]
	if not gruppe then
		return nil
	end
	local platz = gruppe.platz
	local f = hoch / platz.Size.Y
	for _, mesh in gruppe.meshes do
		local lage = platz.CFrame:ToObjectSpace(mesh.CFrame)
		local p = mesh:Clone()
		p.Name = art
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Transparency = 0
		p.Size = mesh.Size * f
		p.CFrame = cf * (lage - lage.Position) + cf:VectorToWorldSpace(lage.Position * f)
		p.Parent = eltern
	end
	return true
end
-- Welche 3D-Teile der Karte schon geladen sind
local function vorlagenVon(karte)
	local liste = {}
	for _, g in karte:GetDescendants() do
		local art = g:GetAttribute("Bauteil")
		if art and not liste[art] and (art == "Mantelpuppe" or table.find(MASKEN, art)) then
			local platz, meshes = g:FindFirstChild("Platz"), {}
			for _, p in g:GetChildren() do
				if p:IsA("MeshPart") then
					table.insert(meshes, p)
				end
			end
			if platz and #meshes > 0 then
				liste[art] = { platz = platz, meshes = meshes }
			end
		end
	end
	return liste
end
-- Holzmaske, Mitte bei cf, Schauseite +Z. Ohne 3D-Teil eine einfache geschnitzte aus vier Teilen
local function maske(vorlagen, nr, cf, hoch, eltern)
	if kopie(vorlagen, MASKEN[(nr - 1) % #MASKEN + 1], cf, hoch, eltern) then
		return
	end
	local oval = teil(eltern, "Maske", cf, v3(hoch * 0.64, hoch, hoch * 0.34), F.elfenbein)
	local form = Instance.new("SpecialMesh")
	form.MeshType = Enum.MeshType.Sphere
	form.Parent = oval
	for _, seite in { -1, 1 } do
		scheibe(
			eltern,
			"Auge",
			cf * CFrame.new(seite * hoch * 0.14, hoch * 0.1, hoch * 0.14),
			hoch * 0.17,
			hoch * 0.06,
			F.schwarz,
			S.glatt
		)
	end
	teil(
		eltern,
		"Mund",
		cf * CFrame.new(0, -hoch * 0.2, hoch * 0.13),
		v3(hoch * 0.3, hoch * 0.07, hoch * 0.08),
		F.schwarz,
		S.glatt
	)
end
-- Puppe im Mantel mit Maske, die Füße bei cf, Schauseite +Z
local function puppe(vorlagen, nr, cf, eltern)
	local g = 0.8
	if not kopie(vorlagen, "Mantelpuppe", cf * CFrame.new(0, 3.684 * g, 0.355 * g), 7.372 * g, eltern) then
		stab(eltern, "Mantel", cf.Position, cf * v3(0, 4.3, 0), 1.3, F.dunkelrot, S.stoff)
		teil(eltern, "Kopf", cf * CFrame.new(0, 4.7, 0), v3(1.1, 1.1, 1.1), F.holz, S.holz, "Ball")
	end
	maske(vorlagen, nr, cf * CFrame.new(0, 5.9 * g, 0.5 * g) * CFrame.Angles(0.06, 0, 0.1), 1.44 * g, eltern)
end

-- Ein Ziel in Ruhelage. Das Handy klappt es hoch und runter
local function ziel(eltern, vorlagen, art, nr)
	local A = W.ART[art]
	local lage = CFrame.new(W.LOCH.X, W.SCHIENE[2].y + A.arm, W.SCHIENE[2].z)
	local m = modell("Ziel", eltern, lage)
	m:SetAttribute("Art", art)
	m:SetAttribute("Nr", nr)
	stab(m, "Stab", lage * v3(0, -A.arm, -0.06), lage * v3(0, 0, -0.06), 0.16, F.gold, S.metall)
	if art ~= "Letzte" then
		scheibe(m, "Rand", lage * CFrame.new(0, 0, -0.03), A.scheibe, 0.1, art == "Gesicht" and F.gold or F.rot, S.holz)
	end
	if art == "Gesicht" then
		-- Blau und golden statt rot und hell: Das hier ist ein Freund. Das Bild malt das Handy auf die Tafel
		scheibe(m, "Scheibe", lage, A.scheibe * 0.9, 0.12, F.blau)
		local tafel = teil(m, "Tafel", lage * CFrame.new(0, 0, 0.08), v3(1.5, 1.5, 0.02), F.elfenbein)
		tafel.Transparency = 1
		tafel.CastShadow = false
	else
		if art ~= "Letzte" then
			scheibe(m, "Scheibe", lage, A.scheibe * 0.78, 0.14, F.elfenbein)
		end
		maske(vorlagen, nr, lage * CFrame.new(0, 0, 0.16), A.maske, m)
	end
	return m
end

-- Rollladen mit Licht dahinter, Kette an der Markise und Lichter. Das sieht man schon von weitem
local function aussen(eltern)
	local x, pitch = W.LOCH.X, 0.57
	local rollo = modell("Rollladen", eltern)
	for i = 1, W.LATTEN do
		local cf = CFrame.new(x, 3.66 + (i - 0.5) * pitch, 29.5) * CFrame.Angles(0.16, 0, 0)
		local latte = teil(rollo, "Latte", cf, v3(9.16, 0.47, 0.13), i % 2 == 0 and F.elfenbein or F.rot, S.dielen)
		latte:SetAttribute("Nr", i)
		latte:SetAttribute("Ruhe", cf)
	end
	teil(rollo, "Schein", CFrame.new(x, 6.45, 29.1), v3(9.1, 5.6, 0.05), rgb(150, 82, 28), S.neon).CastShadow = false
	teil(eltern, "Rollkasten", CFrame.new(x, 8.98, 29.4), v3(9.16, 0.62, 0.62), F.holz, S.holz, "Cylinder")
	local kette = modell("Kette", eltern)
	for i = 1, 9 do
		local ort = CFrame.new(x - 5 + i, 7.38 - (i % 2) * 0.1, 32.12)
		teil(kette, "Birne", ort, v3(0.3, 0.3, 0.3), F.glas, S.glatt, "Ball"):SetAttribute("Nr", i)
	end
	local function licht(art, name, cf, werte)
		local p = teil(eltern, name, cf, v3(0.2, 0.2, 0.2), F.schwarz)
		p.Transparency, p.CastShadow = 1, false
		local l = Instance.new(art)
		l.Name = "Licht"
		l.Color, l.Brightness, l.Range = F.warm, 0, werte.weite
		l.Shadows = werte.schatten == true
		if werte.winkel then
			l.Angle = werte.winkel
		end
		l:SetAttribute("Hell", werte.hell)
		l.Parent = p
	end
	licht("PointLight", "Innenlicht", CFrame.new(x, 7.7, 29.5), { weite = 14, hell = 1.5, schatten = true })
	licht("PointLight", "Vorlicht", CFrame.new(x, 5.4, 31.4), { weite = 13, hell = 1.1 })
	local hoch = v3(x, 6.6, 30.6)
	licht("SpotLight", "Strahler", CFrame.lookAt(hoch, W.LOCH), { weite = 14, hell = 2.4, winkel = 42 })
end

-- Kulisse mit Loch, Schienen, Lampen für den Fortschritt, Bälle und das Kissen für den Chip
local function innen(eltern, vorlagen)
	local L, r = W.LOCH, W.LOCHRADIUS
	local unten, oben = 3.3, 9.25
	for i = 1, 8 do
		local x = L.X + (i - 4.5) * r
		local farbe = i % 2 == 0 and F.matthell or F.mattrot -- matt, damit die Ziele davor leuchten
		local function bahn(y1, y2)
			local cf = CFrame.new(x, (y1 + y2) / 2, L.Z)
			teil(eltern, "Bahn", cf, v3(r, y2 - y1, 0.12), farbe, S.dielen)
		end
		if i == 4 or i == 5 then
			bahn(unten, L.Y - r)
			bahn(L.Y + r, oben)
		else
			bahn(unten, oben)
		end
	end
	-- Ecken und goldener Ring machen das Loch rund
	for i = 1, 4 do
		local lage = CFrame.new(L) * CFrame.Angles(0, 0, pi / 4 + i * pi / 2)
		teil(eltern, "Ecke", lage * CFrame.new(r + 0.24, 0, -0.03), v3(0.5, 1.5, 0.1), F.dunkelrot, S.holz)
	end
	for i = 1, 12 do
		local lage = CFrame.new(L) * CFrame.Angles(0, 0, i * pi / 6)
		teil(eltern, "Ring", lage * CFrame.new(r + 0.07, 0, 0.1), v3(0.17, 0.68, 0.14), F.gold, S.metall)
	end
	local hinten = CFrame.new(L.X, L.Y, L.Z - 0.2)
	local deckel = modell("Deckel", eltern, hinten)
	scheibe(deckel, "Deckel", hinten, 2.7, 0.1, F.rot)
	scheibe(deckel, "Deckelring", hinten * CFrame.new(0, 0, 0.03), 1.5, 0.1, F.elfenbein)
	scheibe(deckel, "Deckelmitte", hinten * CFrame.new(0, 0, 0.06), 0.7, 0.1, F.rot)

	for _, schiene in W.SCHIENE do
		local cf = CFrame.new(L.X, schiene.y - 0.32, schiene.z + 0.2)
		teil(eltern, "Blende", cf, v3(9.16, 0.62, 0.16), F.holz, S.dielen)
		teil(eltern, "Leiste", cf * CFrame.new(0, 0.33, 0.02), v3(9.16, 0.07, 0.2), F.gold, S.metall)
	end
	local lampen = modell("Lampen", eltern)
	for i = 1, W.LAMPEN do
		local cf = CFrame.new(L.X + (i - (W.LAMPEN + 1) / 2) * 0.88, W.SCHIENE[2].y - 0.32, W.SCHIENE[2].z + 0.32)
		teil(lampen, "Lampe", cf, v3(0.36, 0.36, 0.36), F.glas, S.glatt, "Ball"):SetAttribute("Nr", i)
	end

	local T = W.TRESEN
	for _, seite in { -1, 1 } do
		local mitte = v3(T.X + seite * 2.9, T.Y, T.Z)
		scheibe(
			eltern,
			"Schale",
			CFrame.new(mitte + v3(0, 0.07, 0)) * CFrame.Angles(pi / 2, 0, 0),
			0.86,
			0.14,
			F.gold,
			S.metall
		)
		for i = 1, 4 do
			local a = i * 2 * pi / 3
			local ort = mitte + (i == 4 and v3(0, 0.56, 0) or v3(0.21 * math.cos(a), 0.27, 0.21 * math.sin(a)))
			local farbe = i % 2 == 0 and F.elfenbein or F.rot
			teil(eltern, "Ball", CFrame.new(ort), v3(0.36, 0.36, 0.36), farbe, S.stoff, "Ball")
		end
	end
	teil(eltern, "Kissen", CFrame.new(T.X, T.Y + 0.05, T.Z), v3(0.95, 0.1, 0.56), F.dunkelrot, S.stoff)

	-- Die lange Hand. Ihr Ursprung liegt oben auf der letzten Maske
	local griff = CFrame.new(L.X, W.SCHIENE[2].y + W.ART.Letzte.arm + 0.82, W.SCHIENE[2].z + 0.1)
	local hand = modell("Hand", eltern, griff)
	local function knochen(name, a, b, dick, farbe, stoff)
		stab(hand, name, griff * a, griff * b, dick, farbe, stoff)
	end
	knochen("Aermel", v3(0, -0.5, -3.6), v3(0, -0.22, -1.9), 0.55, F.dunkelrot, S.stoff)
	knochen("Unterarm", v3(0, -0.24, -2), v3(0, 0.06, -0.3), 0.24, F.haut)
	teil(hand, "Hand", griff * CFrame.new(0, 0.08, -0.08), v3(0.66, 0.2, 0.62), F.haut)
	for i = 1, 4 do
		local x = (i - 2.5) * 0.2
		local lang = (i == 1 or i == 4) and 0.95 or 1.2
		local a, b, c = v3(x * 1.5, 0.16, 0.46), v3(x * 2, -0.45 * lang, 0.72), v3(x * 1.5, -lang, 0.62)
		knochen("Finger", v3(x, 0.1, 0.15), a, 0.15, F.haut)
		knochen("Finger", a, b, 0.14, F.haut)
		knochen("Finger", b, c, 0.1, F.haut)
	end
	knochen("Daumen", v3(0.28, 0.04, -0.1), v3(0.74, -0.5, 0.3), 0.15, F.haut)

	local ziele = {}
	local function stelle(art, zahl)
		for i = 1, zahl do
			table.insert(ziele, { Art = art, modell = ziel(eltern, vorlagen, art, i) })
		end
	end
	stelle("Gross", 5)
	stelle("Klein", 3)
	stelle("Gesicht", 2)
	stelle("Letzte", 1)
	return ziele
end

------------------------------------------------------------------ Spiel
-- o: siehe schritt1-schnittstelle.md, „Server-Modul Wurfbude“
function M.neu(o)
	local api = {}
	local jetzt, zufall = o.jetzt, o.zufall
	local lebt, akt, seit = true, "Zu", o.jetzt()
	local welle, punkte = 0, 0
	local ziele, letzte = {}, nil
	local wuerfe = {} -- Spieler -> Zeit des letzten Wurfs
	local spaeter = {} -- { zeit, tun }: was geschieht, wenn ein Ball ankommt
	local naechstes, leer = 0, 0
	local hasanDa, geworfen = false, false
	local versteckt, suche = {}, 0 -- alte Teile -> vorherige Durchsichtigkeit
	local bude = modell("Wurfbude", o.eltern)
	local puppen

	------------------------------------------------------------------ Alte Zielreihe ausblenden, auch wenn ihre 3D-Teile erst später kommen
	local alteGruppen, kiste = {}, nil
	for _, g in o.karte.Budengasse:GetChildren() do
		local art = g:GetAttribute("Bauteil") or ""
		local platz = g:FindFirstChild("Platz")
		local ort = platz and platz.CFrame.Position
		if ort and math.abs(ort.X - W.LOCH.X) < 6 and ort.Z < 32 then
			if art == "Zielreihe" or table.find(MASKEN, art) then
				table.insert(alteGruppen, g)
			elseif art == "Bude" then
				kiste = g
			end
		end
	end
	local function verstecke()
		for _, g in alteGruppen do
			for _, p in g:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "Platz" and p.Transparency < 1 then
					versteckt[p] = p.Transparency
					p.Transparency = 1
				end
			end
		end
	end
	-- Ist das 3D-Teil der Bude noch nicht da, ist sie ein zugenagelter Kasten: dann Wände aus Brettern.
	-- Sie stoßen nicht an, deshalb räumt Ausstattung.luau sie weg, sobald das 3D-Teil kommt
	local kasten = kiste and kiste:FindFirstChild("Budenkasten")
	if kasten and kasten.Transparency < 1 then
		kasten.Transparency, kasten.CastShadow = 1, false
		for _, b in
			{
				{ v3(0, 0, -3.85), v3(10, 9.2, 0.3), F.holz },
				{ v3(-4.85, 0, 0), v3(0.3, 9.2, 8), F.rot },
				{ v3(4.85, 0, 0), v3(0.3, 9.2, 8), F.rot },
				{ v3(0, -2.77, 3.5), v3(10, 3.66, 1), F.rot },
				{ v3(0, 4.75, 0.3), v3(10.6, 0.3, 9), F.holz },
			}
		do
			teil(kiste, "Brett", kasten.CFrame * CFrame.new(b[1]), b[2], b[3], S.dielen)
		end
	end

	------------------------------------------------------------------ Kleine Helfer
	local function wechsle(name)
		akt, seit = name, jetzt()
		bude:SetAttribute("AktSeit", seit)
		bude:SetAttribute("Akt", name)
	end
	local function zeige(z)
		for _, n in { "Reihe", "X", "Weite", "Takt", "Seit", "Auf", "Ab", "Wucht" } do
			z.modell:SetAttribute(n, z[n])
		end
	end
	local function klappeAb(z, t, wucht)
		z.Ab, z.Wucht = math.min(z.Ab, t), wucht
		zeige(z)
	end
	local function spieler()
		local liste = {}
		for _, p in o.alle() do
			local r = o.wurzel(p)
			if r and W.amStand(r.Position) then
				table.insert(liste, p)
			end
		end
		return liste
	end
	-- Eine Zahl für alle, oder eine je Spielerzahl
	local function je(werte)
		return type(werte) == "number" and werte or werte[math.clamp(#spieler(), 1, 4)]
	end
	local function stand()
		local w = W.WELLEN[welle]
		local ganz = welle == 0 and 0 or (welle - 1 + (w and math.min(1, punkte) or 0)) * W.ANTEIL
		o.setze("BudeStand", akt == "Fertig" and 1 or ganz)
	end

	------------------------------------------------------------------ Wellen
	local function hoch(art, t)
		local w = W.WELLEN[welle]
		local frei, plaetze = {}, {}
		for _, z in ziele do
			if z.Art == art and t > z.Ab + 0.7 then
				table.insert(frei, z)
			end
		end
		for reihe = 1, 2 do
			for _, x in w.plaetze do
				local belegt = false
				for _, z in ziele do
					-- Kurz nach dem Umfallen bleibt der Platz leer, sonst steht die nächste Maske mitten im Splitterregen
					belegt = belegt or (z.Reihe == reihe and z.X == x and t < z.Ab + 0.9)
				end
				if not belegt then
					table.insert(plaetze, { reihe, x })
				end
			end
		end
		if #frei == 0 or #plaetze == 0 then
			return
		end
		local z = frei[math.floor(zufall(1, #frei + 0.999))]
		local platz = plaetze[math.floor(zufall(1, #plaetze + 0.999))]
		z.Reihe, z.X = platz[1], platz[2]
		-- Die beiden Schienen laufen gegeneinander
		z.Weite, z.Takt, z.Seit = w.weite * (z.Reihe == 1 and 1 or -1), w.takt, seit
		z.Auf, z.Ab, z.Wucht = t, t + zufall(w.steht[1], w.steht[2]), false
		zeige(z)
	end
	local function wellenschritt(t)
		if t < naechstes then
			return
		end
		local w = W.WELLEN[welle]
		local zahl = { Gross = 0, Klein = 0, Gesicht = 0 }
		for _, z in ziele do
			if z.Ab > t and zahl[z.Art] then
				zahl[z.Art] += 1
			end
		end
		if zahl.Gross + zahl.Klein < je(w.zugleich) then
			hoch((zahl.Klein < w.klein and zufall(0, 1) < 0.45) and "Klein" or "Gross", t)
			naechstes = t + zufall(0.2, 0.45)
		elseif zahl.Gesicht < je(w.gesichter) then
			hoch("Gesicht", t)
			naechstes = t + 0.3
		end
	end
	local function alleAb(t)
		for i, z in ziele do
			klappeAb(z, t + i % 4 * 0.07, false)
		end
	end
	local function zaehle(menge)
		local t = jetzt()
		if akt ~= "Welle" then
			return
		end
		punkte = math.max(0, punkte + menge / je(W.WELLEN[welle].ziel))
		stand()
		if punkte >= 0.999 then
			alleAb(t)
			o.ton("Umfallen", W.LOCH)
			punkte = 0
			welle += 1
			wechsle(W.WELLEN[welle] and "Pause" or "Dunkel")
			stand()
		end
	end

	------------------------------------------------------------------ Schluss
	local function hasanWeg()
		if hasanDa then
			hasanDa = false
			o.hasanWeg()
		end
	end
	local function stellePuppen()
		puppen = modell("Puppen", bude)
		local vorlagen = vorlagenVon(o.karte)
		local leute, mitte = o.alle(), v3(58, 0, 33)
		local da = spieler()
		if #da > 0 then
			mitte = v3(0, 0, 0)
			for _, p in da do
				mitte += o.wurzel(p).Position * flach / #da
			end
		end
		for i, platz in PUPPEN do
			local ort = v3(platz[1], 0.05, platz[2])
			local frei = true
			for _, p in leute do
				local r = o.wurzel(p)
				frei = frei and not (r and ((r.Position - ort) * flach).Magnitude < 4)
			end
			if frei then
				-- Schauseite (+Z) zu den Spielern
				local cf = CFrame.lookAt(ort, v3(mitte.X, ort.Y, mitte.Z)) * CFrame.Angles(0, pi, 0)
				puppe(vorlagen, i, cf, puppen)
			end
		end
	end
	local function hasanGetroffen()
		wechsle("Treffer")
		o.ton("Aufprall", W.LOCH)
		o.hasanZeig(W.HASANTIEF, "Ruhe")
		table.insert(spaeter, { jetzt() + 0.9, hasanWeg })
		table.insert(spaeter, { jetzt() + 0.5, stellePuppen }) -- jetzt schauen alle zum Loch
	end

	local function aktschritt(t, dt)
		local s, D = t - seit, W.DAUER
		local jemand = #spieler() > 0
		if akt == "Welle" then
			wellenschritt(t)
		elseif (akt == "Oeffnen" or akt == "Pause") and s >= D[akt] then
			welle = math.max(1, welle)
			naechstes = t
			wechsle("Welle")
		elseif akt == "Dunkel" and s >= D.Dunkel then
			wechsle("Stille")
		elseif akt == "Stille" and s >= D.Stille and jemand then
			letzte.Reihe, letzte.X, letzte.Weite, letzte.Takt, letzte.Seit = 2, 0, 0, 0, t
			letzte.Auf, letzte.Ab, letzte.Wucht = t, t + 999, false
			zeige(letzte)
			geworfen = false
			wechsle("Letzte")
		elseif akt == "Letzte" and (s >= D.Letzte or geworfen and s > 1.7) then
			wechsle("Hand")
		elseif akt == "Hand" then
			if s >= 1.7 and not hasanDa then
				hasanDa = true
				letzte.Ab = t
				zeige(letzte)
				o.hasanZeig(W.HASAN, "Ruhe")
			end
			if s >= D.Hand then
				leer = 0
				wechsle("Gesicht")
				o.ton("Starren", W.LOCH)
			end
		elseif akt == "Gesicht" then
			-- Ist niemand mehr da oder trifft keiner, geht er, und die letzte Maske kommt noch einmal
			leer = jemand and 0 or leer + dt
			if s >= D.Gesicht or leer >= 4 then
				hasanWeg()
				o.ton("Kichern", W.LOCH)
				wechsle("Stille")
			end
		elseif akt == "Treffer" and s >= D.Treffer then
			hasanWeg()
			wechsle("Fertig")
			stand()
			o.setze("Bude", "Fertig")
			o.fertig(W.TRESEN + v3(0, 0.1, 0))
		end
	end

	------------------------------------------------------------------ Was die Runde aufruft
	function api.oeffne()
		if not lebt or akt ~= "Zu" then
			return
		end
		ziele = innen(bude, vorlagenVon(o.karte))
		for _, z in ziele do
			z.Reihe, z.X, z.Weite, z.Takt, z.Seit, z.Auf, z.Ab, z.Wucht = 1, 0, 0, 0, 0, 0, 0, false
			zeige(z)
		end
		letzte = table.remove(ziele)
		o.setze("Bude", "Offen")
		wechsle("Oeffnen")
		o.ton("TuerAuf", W.LOCH)
	end
	function api.amStand(_, ort)
		return lebt and akt ~= "Zu" and akt ~= "Fertig" and typeof(ort) == "Vector3" and W.amStand(ort)
	end
	function api.wirf(p, richtung)
		local r = o.wurzel(p)
		if not r or not api.amStand(p, r.Position) or not table.find(o.alle(), p) then
			return
		end
		local t = jetzt()
		if typeof(richtung) ~= "Vector3" or t - (wuerfe[p] or -9) < W.PAUSE then
			return
		end
		-- So geschrieben fallen auch „keine Zahl“ und unendlich durch
		if not (math.abs(richtung.Magnitude - 1) < 0.1) or not (richtung.Z < -0.2) then
			return
		end
		richtung = richtung.Unit
		wuerfe[p] = t
		local von = r.Position + v3(0, W.KOPF, 0)
		local nach, was, treffer = W.vorbei(von, richtung), "Daneben", nil
		if akt == "Welle" then
			local ok, ping = pcall(function()
				return p:GetNetworkPing()
			end)
			local alt = math.clamp(ok and tonumber(ping) or 0, 0, W.ZURUECK)
			treffer = ziele[W.finde(von, richtung, ziele, t, alt)]
			if treffer then
				was = treffer.Art == "Gesicht" and "Gesicht" or "Maske"
				nach = W.lage(treffer, t).Position
				nach = W.lage(treffer, t + W.flugdauer(von, nach)).Position
			end
		elseif akt == "Letzte" and W.daneben(von, richtung, W.LOCH) < W.ART.Letzte.treffer then
			-- Der Ball geht knapp an ihr vorbei ins dunkle Loch, kein Ton kommt zurück. Dann greift die Hand zu
			geworfen = true
			nach, was = W.LOCH + v3(richtung.X < 0 and -0.85 or 0.85, 0.35, 0), "Loch"
		elseif akt == "Gesicht" and t - seit > 0.5 and W.daneben(von, richtung, W.LOCH) < W.HASANTREFFER then
			nach, was = W.LOCH, "Hasan"
		end
		local an = t + W.flugdauer(von, nach)
		o.sende("Bude", { art = "Wurf", wer = p.Name, von = von, nach = nach, an = an, was = was })
		if treffer then
			klappeAb(treffer, an, true)
		end
		table.insert(spaeter, {
			an,
			function()
				if was == "Hasan" then
					if akt == "Gesicht" then
						hasanGetroffen()
					end
				elseif was == "Maske" then
					o.ton("Umfallen", nach)
					zaehle(1)
				elseif was == "Gesicht" then
					o.ton("Kichern", nach)
					o.laerm(nach)
					zaehle(-W.FALSCH)
				elseif was == "Daneben" then
					o.ton("Aufprall", nach)
				end
			end,
		})
	end
	function api.schritt(dt)
		if not lebt then
			return
		end
		local t = jetzt()
		if t >= suche then
			suche = t + 1
			verstecke()
		end
		for i = #spaeter, 1, -1 do
			if t >= spaeter[i][1] then
				table.remove(spaeter, i)[2]()
			end
		end
		aktschritt(t, dt)
	end
	function api.ende()
		if not lebt then
			return
		end
		lebt = false
		hasanWeg()
		table.clear(spaeter)
		table.clear(wuerfe)
		for p, vorher in versteckt do
			if p.Parent then
				p.Transparency = vorher
			end
		end
		bude:Destroy()
	end

	aussen(bude)
	verstecke()
	o.setze("Bude", "Zu")
	o.setze("BudeStand", 0)
	wechsle("Zu")
	bude:AddTag("Wurfbude") -- daran findet sie das Handy
	return api
end

return M
