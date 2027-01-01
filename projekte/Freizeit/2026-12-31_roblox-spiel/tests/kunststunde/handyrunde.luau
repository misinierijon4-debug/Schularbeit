-- Die ganze Stunde mit einem nachgebauten Handy: jede Form mit dem Finger, Kreidewelt, Roan, Film, Ende.
-- Start: lune run tests/kunststunde/handyrunde [Ordner], mit Ordner speichert er Augenblicke für karte/ansicht.py
local process = require("@lune/process")
local r = require("@lune/roblox")
local Welt = require("./welt")
local krakel = require("./krakel")
local ordner = process.args[1]
local V = r.Vector3.new

for runde, sprache in { "de", "fr" } do
	local s = Welt.neu(
		runde == 1 and { "Eins", "Zwei" } or { "Eins" },
		{ handy = true, sprache = sprache, gewaehlt = runde == 1 }
	)
	local h, p, map, a = s.h, s.leute[1], s.map, s.attribut
	local schirm, kamera = h.gui.Kunststunde, s.welt.workspace.CurrentCamera
	local CUSTOM, FEST = r.Enum.CameraType.Custom, r.Enum.CameraType.Scriptable
	local function bild(name)
		if ordner and runde == 1 then
			s.ausgeben(`{ordner}/{name}.json`)
			h.speichere(`{ordner}/{name}.schirm.json`)
		end
	end
	-- In Ich-Perspektive führt Roblox die Kamera, hier von Hand
	local function schau(ziel)
		local auge = s.ort(p) + V(0, 1.6, 0)
		kamera.CFrame = r.CFrame.lookAt(auge, ziel)
	end
	local function tafel()
		for _, o in map:GetDescendants() do
			if o:HasTag("Tafel") then
				return o
			end
		end
		error("Keine Tafel")
	end
	local function male(form, merke)
		s.gehe(p, { { -48, 8 } })
		s.druecke(tafel().ProximityPrompt, p)
		s.laufe(0.6)
		assert(h.gui.Leinwand.Enabled and kamera.CameraType == FEST)
		h.groesse()
		for _, strich in krakel.male(form, 7) do
			h.finger(h.gui.Leinwand.Flaeche, strich)
			s.laufe(0.25)
		end
		if merke then
			bild(merke)
		end
		s.laufe(2.2)
		assert(map:GetAttribute(form == "Strichmann" and "Mann" or form), form .. " ist nicht echt geworden")
		assert(not h.gui.Leinwand.Enabled and kamera.CameraType == CUSTOM, "Man kommt von allein zurück")
	end
	local function teil(name)
		return map.Gemaltes[name]
	end

	if runde == 2 then
		-- Erster Start: Sprache wählen
		local knopf
		for _, o in schirm:GetDescendants() do
			if o.ClassName == "TextButton" and string.find(o.Text, "Fran") then
				knopf = o
			end
		end
		assert(knopf, "Keine Sprachwahl")
		knopf.Activated.feuere()
	end
	s.laufe(1)
	assert(schirm.Satz.Text == (runde == 1 and "Geh an die Tafel und mal eine Sonne." or schirm.Satz.Text))
	assert(runde == 1 or not string.find(schirm.Satz.Text, "Tafel"), "Satz ist nicht übersetzt")
	local zu_lesen = schirm.Satz.TextTransparency
	s.laufe(7)
	assert(zu_lesen < 0.1 and schirm.Satz.TextTransparency == 1, "Der Bildschirm wird wieder frei")
	if runde == 2 then
		for _, o in map:GetDescendants() do
			if o.ClassName == "ProximityPrompt" then
				assert(not string.find(o.ActionText, "Mal") and not string.find(o.ActionText, "Nehmen"), o.ActionText)
			end
		end
	end
	schau(V(-50, 5, 30))
	s.laufe(0.3)
	bild("dunkel")
	male("Sonne", "malen")
	s.laufe(4)
	s.setze(p, V(-46, 3.2, 6), V(0, 0, 1))
	schau(V(-51, 5, 30))
	s.laufe(0.5)
	assert(teil("Sonne").PrimaryPart.Licht.Brightness > 1.5, "Die Sonne macht hell")
	bild("sonne")
	male("Tuer")
	s.setze(p, V(-46, 3.2, 15), V(1, 0, 0))
	schau(V(-34.6, 5, 17.5))
	s.laufe(0.5)
	bild("tuer")
	s.gehe(p, { { -40.8, 17 }, { -34.6, 17 } }, function()
		return p:GetAttribute("Welt") == "Kreide"
	end)
	s.laufe(0.2)
	assert(kamera.CameraType == FEST and kamera.CFrame.Position.Y < -100, "Blick von der Seite")
	s.gehe(p, { { -62, 0 } })
	s.laufe(1)
	bild("loch")
	if runde == 1 then
		s.laufe(0.3)
		assert(s.male(s.leute[2], "Bruecke").ok)
		s.laufe(8)
	else
		s.gehe(p, { { -77, 0 } }, function()
			return p:GetAttribute("Welt") ~= "Kreide"
		end)
		s.laufe(0.2)
		assert(kamera.CameraType == CUSTOM and kamera.CFrame, "Kamera wieder frei")
		male("Bruecke")
		s.laufe(5)
		s.gehe(p, { { -40.8, 8 }, { -40.8, 17 }, { -34.6, 17 } }, function()
			return p:GetAttribute("Welt") == "Kreide"
		end)
	end
	bild("bruecke")
	-- Der Schwamm: erst sichtbar, dann wischt er von rechts nach links
	s.gehe(p, { { -54, 0 } })
	s.laufe(1)
	assert(map.Schwamm:GetPivot().Position.Y > -125, "Man sieht den Schwamm vorher")
	assert(schirm.Satz.Text ~= "", "Und liest es")
	bild("schwamm")
	local hell = kamera.CFrame
	kamera.CFrame = r.CFrame.lookAt(V(-50, 5.2, 15), V(-43, 5.4, 3))
	local art = kamera.CameraType
	kamera.CameraType = CUSTOM
	if ordner then
		bild("wischt")
	end
	kamera.CFrame, kamera.CameraType = hell, art
	s.laufe(1.2)
	local weg, da = 0, 0
	if map.Gemaltes:FindFirstChild("Bruecke") then
		for _, o in teil("Bruecke"):GetChildren() do
			if tonumber(o.Name) then
				if o.LocalTransparencyModifier == 1 then
					weg += 1
				else
					da += 1
				end
			end
		end
		assert(weg > 0 and da > 0, "Halb gewischt")
	end
	bild("gewischt")
	s.laufe(1.5)
	assert(not a("Bruecke"))
	if runde == 1 then
		assert(s.male(s.leute[2], "Bruecke").ok)
	else
		s.gehe(p, { { -77, 0 } }, function()
			return p:GetAttribute("Welt") ~= "Kreide"
		end)
		s.laufe(0.2)
		male("Bruecke")
		s.gehe(p, { { -40.8, 8 }, { -40.8, 17 }, { -34.6, 17 } }, function()
			return p:GetAttribute("Welt") == "Kreide"
		end)
	end
	s.gehe(p, { { -36, 0 } })
	assert(a("GriffBei") == "Eins")
	s.gehe(p, { { -77, 0 } }, function()
		return p:GetAttribute("Welt") ~= "Kreide"
	end)
	s.laufe(0.3)
	s.druecke(map.Griffplatz.ProximityPrompt, p)
	assert(a("GriffBei") == "Eins")
	s.laufe(8)
	s.setze(p, V(-46, 3.2, 14), V(1, 0, 1))
	schau(V(-38, 5, 27))
	s.laufe(0.3)
	bild("versperrt")
	male("Strichmann")
	s.setze(p, V(-44, 3.2, 17), V(0, 0, -1))
	schau(V(-50, 4, 5))
	s.laufe(4)
	bild("strichmann")
	assert(a("RoanFrei"))
	s.gehe(p, { { -40.8, 25 }, { -38, 26.6 } })
	s.setze(p, V(-38, 3.2, 26.6), V(1, 0, 0.1).Unit)
	if runde == 1 then
		s.setze(s.leute[2], V(-43, 3.2, 21), V(0.6, 0, 0.8))
	end
	local ausgang
	for _, o in map["Klassenzimmer 1a"]:GetChildren() do
		ausgang = o:HasTag("Ausgang") and o or ausgang
	end
	s.druecke(ausgang.ProximityPrompt, p)
	assert(a("Phase") == "Film" and h.gui.Szene.Enabled and kamera.CameraType == FEST)
	local zuletzt = 0
	for i, t in { 0.9, 2.6, 5.6, 7 } do
		s.laufe(t - zuletzt)
		zuletzt = t
		bild("film" .. i)
	end
	s.laufe(1.8)
	assert(a("Phase") == "Ende" and not h.gui.Szene.Enabled and kamera.CameraType == CUSTOM, "Kamera frei")
	s.setze(p, V(-46, 3.2, 14), V(0, 0, -1))
	schau(V(-48, 6, 1))
	s.laufe(5)
	bild("ende")
	assert(schirm.Nochmal.Visible)
	h.pruefeKnoepfe(schirm)
	schirm.Nochmal.Activated.feuere()
	s.laufe(0.3)
	assert(a("Phase") == "Stunde" and not schirm.Nochmal.Visible)
	assert(s.welt.workspace.KunststundeBild:FindFirstChild("Rotstift") == nil, "Die Tafel ist wieder sauber")
	-- Was gemalt wurde, geht nie an andere: Der Server schickt nur ja oder nein an den, der malt
	for _, g in s.welt.gesendet do
		if g.name == "Ergebnis" then
			assert(g.p)
			for name, wert in g.daten do
				assert(type(wert) ~= "table", name)
			end
		else
			assert(g.name == "Film")
		end
	end
end
print("Handy auf Deutsch zu zweit und auf Französisch allein: ganze Stunde mit dem Finger gespielt.")
