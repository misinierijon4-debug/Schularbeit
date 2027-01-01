-- Nacht 3 mit einem nachgebauten Handy: Film, Malen mit dem Finger, Pause, Flur, Erwischtwerden, Kreidewelt, Ende.
-- Start: lune run tests/nachsitzen/handy [Ordner], mit Ordner speichert er jeden Bildschirm für karte/kunststunde/bildschirm.py
local process = require("@lune/process")
local r = require("@lune/roblox")
local Welt = require("./welt")
local Spieler = require("./spieler")
local krakel = require("../kunststunde/krakel")
local ordner = process.args[1]
local V = r.Vector3.new

-- Als zweites Wort „de“ oder „fr“: nur diese Sprache
for _, sprache in process.args[2] and { process.args[2] } or { "de", "fr" } do
	local s = Welt.neu({ "Eins", "Zwei" }, { handy = true, sprache = sprache })
	local h, p, q, map = s.h, s.leute[1], s.leute[2], s.map
	local kamera = s.welt.workspace.CurrentCamera
	local CUSTOM, FEST = r.Enum.CameraType.Custom, r.Enum.CameraType.Scriptable
	s.Zahlen.Mathe.Runden = { 9, 9, 9, 9 } -- viel Platz zum Ausprobieren, unten wird gekürzt
	s.client()
	local schirm = h.gui.Nachsitzen
	local function bild(name)
		if ordner then
			h.speichere(`{ordner}/{sprache}-{name}.json`)
		end
	end
	local function texte()
		local aus = {}
		local function geh(o)
			if o.Visible == false then
				return
			end
			if string.find(o.ClassName, "^Text") and o.Text ~= "" and (o.TextTransparency or 0) < 0.9 then
				table.insert(aus, o.Text)
			end
			for _, k in o:GetChildren() do
				geh(k)
			end
		end
		geh(schirm)
		return table.concat(aus, " | ")
	end
	local function schau(ziel)
		kamera.CFrame = r.CFrame.lookAt(s.ort(p) + V(0, 1.6, 0), ziel)
	end
	local function zeigt(de, fr)
		local soll = sprache == "de" and de or fr
		assert(string.find(texte(), soll, 1, true), `{sprache}: „{soll}“ fehlt, da steht: {texte()}`)
	end
	local function finger(k, form, merke)
		s.druecke(s.tafel(k).ProximityPrompt, p)
		s.laufe(1)
		assert(h.gui.Leinwand.Enabled and kamera.CameraType == FEST, "Die Tafel geht nicht auf")
		assert(not schirm.Enabled, "Beim Malen ist die Anzeige weg")
		h.groesse()
		for _, strich in krakel.male(form, 7) do
			h.finger(h.gui.Leinwand.Flaeche, strich)
			s.laufe(0.3)
		end
		if merke then
			bild(merke)
		end
		s.laufe(2.4)
		assert(not h.gui.Leinwand.Enabled and kamera.CameraType == CUSTOM, "Man kommt von allein zurück")
	end

	-- Ankunftsfilm: echter Film mit Figur, 48 Sekunden
	s.laufe(1.5)
	assert(s.a("Phase") == "Ankunft" and s.fest(p))
	assert(kamera.CameraType == FEST, "Der Film führt die Kamera")
	assert(not schirm.Enabled)
	local function laeuft()
		local film = s.welt.workspace:FindFirstChild("NachsitzenFilm")
		assert(film and h.gui:FindFirstChild("NachsitzenFilm"), "Der Film läuft nicht")
		return film
	end
	local roanDa = false
	for i, t in { 6, 12, 14, 10 } do
		s.laufe(t)
		assert(s.a("Phase") == "Ankunft")
		roanDa = laeuft():FindFirstChild("RoanFilm") ~= nil or roanDa
		bild("film" .. i)
	end
	assert(roanDa, "Roan ist im Film nicht zu sehen")
	s.warteAuf("Stunde", 12)
	s.laufe(0.3)
	assert(kamera.CameraType == CUSTOM and not s.fest(p) and schirm.Enabled, "Nach dem Film ist man frei")

	-- Kunst: Der zweite Spieler hilft, das Handy malt die Sonne mit dem Finger
	schau(V(-50, 5, 3))
	zeigt("Sonne", "soleil")
	bild("kunst")
	s.gehe(p, { { -48, 9.4 } })
	finger(nil, "Sonne", "malen")
	assert(s.a("Sonne"), "Die Sonne ist nicht echt geworden")
	local b = Spieler.neu(s, p, "faul")
	local zwei = Spieler.neu(s, q, "faul")
	local kreide, kreidefilm, drin = false, false, 0
	s.laufe(200, function()
		b.schritt()
		zwei.schritt()
		if p:GetAttribute("Welt") == "Kreide" and s.a("Phase") == "Stunde" then
			if s.welt.workspace:FindFirstChild("NachsitzenFilm") then
				kreidefilm, drin = true, 0 -- der erste Gang in die Tafel
			elseif drin > 2 then
				kreide = true
				assert(kamera.CFrame.Position.Y < -50, "Kreidewelt von der Seite")
			end
			drin += 1
		else
			drin = 0
		end
		return s.a("Phase") == "Film"
	end)
	assert(kreide and kreidefilm and s.a("Phase") == "Film", "Kunst nicht geschafft")
	s.laufe(4)
	assert(kamera.CameraType == FEST and laeuft().RoanFilm, "Kunstfilm ohne Roan")
	bild("kunstfilm")
	s.warteAuf("Pause", 10)
	s.laufe(0.3)
	zeigt("Sammle Kreide", "Ramasse des craies")
	bild("pause")
	-- Die Kiste auf dem Spind: Der Knopf heißt für den Zweiten anders
	local kiste = map.Kiste
	local o = s.Weg.boden(kiste.PrimaryPart.Position) * V(1, 0, 1) + V(0, 3.2, 0)
	s.setze(p, o, V(0, 0, 1))
	s.setze(q, o + V(1, 0, 0), V(0, 0, 1))
	local griff = kiste.PrimaryPart.ProximityPrompt
	s.druecke(griff, q)
	s.laufe(0.5)
	assert(griff.ActionText == (sprache == "de" and "Hochsteigen" or "Grimper"), griff.ActionText)
	s.druecke(griff, p)
	s.laufe(0.3)
	assert(p:GetAttribute("Schwamm") and q:GetAttribute("Schwamm") and not kiste.Parent)
	zeigt("Ein Schwamm!", "Une éponge !")
	bild("kiste")
	p:SetAttribute("Schwamm", nil)
	q:SetAttribute("Schwamm", nil)
	s.laufe(60, function()
		b.schritt()
		zwei.schritt()
		return s.a("Phase") == "Mathe"
	end)
	s.warteAuf("Mathe", 1)

	-- Mathe: erst lesen, dann mit dem Finger das falsche Bild richten
	local function falsch(ja)
		for nr = 1, 8 do
			local f, art = s.bildfalsch(nr)
			-- Ein Strichmännchen auf einem guten Bild ist Ablenkung, kein Fehler
			if f == ja and (ja or art ~= "Strichmann") then
				return nr, art
			end
		end
		error("Kein Bild")
	end
	local function davor(nr)
		local cf = s.Weg.TAFELN[nr]
		s.setze(p, s.Weg.davor(nr) + V(0, 3.2, 0), -cf.LookVector)
		schau(cf.Position)
	end
	-- Roan bleibt so lange stehen, damit der Ablauf des Handys allein geprüft wird
	local mathe = s.spiel.mathe
	local schritt = mathe.roan.schritt
	mathe.roan.schritt = function() end
	local function stelle(art, rolle)
		mathe.wunschart = art
		for _ = 1, 2 do
			mathe.neueRunde()
			if p:GetAttribute("Rolle") == rolle then
				s.laufe(0.5)
				return
			end
		end
		error("Rolle")
	end
	local function knopf(k)
		return s.tafel(k).ProximityPrompt.ActionText
	end
	local function neben(k)
		s.setze(q, s.Weg.davor(k) + V(0, 3.2, 1.5), V(0, 0, 1))
	end
	local function unsichtbar(k)
		for _, x in map.Mathebilder[tostring(k)]:GetChildren() do
			if tonumber(x.Name) and x.Transparency ~= 1 then
				return false
			end
		end
		return true
	end

	-- Falsches Bild als Auge: Man sieht es und zeigt darauf, die Kamera bleibt weg
	stelle("Bild", "Auge")
	local nr, art = falsch(true)
	davor(nr)
	s.laufe(0.5)
	zeigt("Zeig deinem Freund", "Montre le mauvais")
	assert(knopf(nr) == (sprache == "de" and "Zeigen" or "Montrer") and not unsichtbar(nr))
	bild("bild-auge")
	s.druecke(s.tafel(nr).ProximityPrompt, p)
	s.laufe(0.5)
	assert(s.a("Markiert") == nr and not h.gui.Leinwand.Enabled, "Zeigen öffnet die Tafel nicht")
	zeigt("Pass auf ihn auf", "Surveille")
	-- … und als Hand: leere Tafeln, bis der Freund zeigt
	stelle("Bild", "Hand")
	nr, art = falsch(true)
	davor(nr)
	neben(nr)
	s.laufe(0.5)
	zeigt("Nur dein Freund sieht", "Seul ton ami voit")
	assert(unsichtbar(nr), "Die Hand sieht das Bild schon")
	bild("bild-hand")
	s.druecke(s.tafel(nr).ProximityPrompt, q)
	s.laufe(0.5)
	assert(not unsichtbar(nr) and s.welt.workspace:FindFirstChild("Zeigerahmen"))
	zeigt("das leuchtet", "qui brille")
	local vor = s.a("Richtig")
	finger(nr, art, "rolltafel")
	assert(s.a("Richtig") == vor + 1, "Das Bild ist gerichtet")
	zeigt("Geschafft!", "Réussi !")
	bild("gong")

	-- Wagen: Das Auge sieht die Fallen, die Hand nicht
	local function bilder(name)
		local n = 0
		for _, x in s.welt.workspace.Aufgabenbilder:GetChildren() do
			n += x.Name == name and 1 or 0
		end
		return n
	end
	stelle("Wagen", "Auge")
	assert(bilder("Schulwagen") == 1 and bilder("Fallenbild") == 3)
	zeigt("roten Fallen", "pièges rouges")
	bild("wagen-auge")
	stelle("Wagen", "Hand")
	assert(bilder("Schulwagen") == 1 and bilder("Fallenbild") == 0)
	zeigt("von Haken zu Haken", "de coche en coche")
	bild("wagen-hand")

	-- Augen: Ein Tipp auf den Bildschirm fliegt genau dorthin
	stelle("Augen", "Auge")
	zeigt("sieh es an", "fixe-le")
	bild("augen-auge")
	stelle("Augen", "Hand")
	zeigt("wirf den Schwamm", "lancer l’éponge")
	local auge
	for k = 1, 4 do
		auge = auge or s.a("Auge" .. k) and k or nil
	end
	local cf = s.Weg.AUGEN[auge]
	for i, wer in { p, q } do
		local ort = s.Weg.boden((cf * r.CFrame.new(i * 6 - 9, 0, 8)).Position) + V(0, 3.2, 0)
		s.setze(wer, ort, ((cf.Position - ort) * V(1, 0, 1)).Unit)
	end
	kamera.CFrame = r.CFrame.lookAt(s.ort(p) + V(0, 1.6, 0), cf.Position - V(0, 3, 0))
	s.laufe(1.5)
	assert(s.a("Auge" .. auge) == "auf")
	bild("augen-hand")
	local lokal = kamera.CFrame:PointToObjectSpace(cf.Position)
	local k = 195 / math.tan(math.rad(35)) / -lokal.Z
	s.welt.dienste.UserInputService.TouchTap.feuere({ r.Vector2.new(422 + lokal.X * k, 195 - lokal.Y * k) }, true)
	s.laufe(0.3)
	assert(s.a("Auge" .. auge) == "auf", "Ein Tipp auf einen Knopf wirft nicht")
	s.welt.dienste.UserInputService.TouchTap.feuere({ r.Vector2.new(422 + lokal.X * k, 195 - lokal.Y * k) }, false)
	s.laufe(0.3)
	assert(s.a("Auge" .. auge) == "aus", "Der Schwamm trifft, wohin man tippt")

	-- Gang: als Auge hinein und klopfen, dann als Hand draußen hören
	stelle("Gang", "Auge")
	zeigt("malt dir eine Tür", "te dessine une porte")
	s.setze(q, s.Weg.davor(3) + V(0, 3.2, 0), V(0, 0, 1))
	s.druecke(s.tafel(3).ProximityPrompt, q)
	assert(s.male(q, "Tuer").ok)
	davor(3)
	s.laufe(1)
	zeigt("Geh durch", "Passe par")
	assert(knopf(3) == (sprache == "de" and "Hineingehen" or "Entrer") and knopf(4) ~= knopf(3))
	bild("gang-tuer")
	s.druecke(s.tafel(3).ProximityPrompt, p)
	s.laufe(0.5)
	assert(p:GetAttribute("Innen") and kamera.CameraType == FEST and kamera.CFrame.Position.Y < -50)
	assert(not h.gui.Leinwand.Enabled)
	zeigt("Klopf an die Wand", "Frappe au mur")
	s.gehe(p, { { s.Zahlen.Gang.Klopfen, 0 } })
	bild("gang-innen")
	s.druecke(map.Kreidewelt.Klopfstelle.ProximityPrompt, p)
	local laut = s.a("KlopfNr")
	assert(laut)
	s.setze(q, s.Weg.davor(laut) + V(0, 3.2, 0), V(0, 0, 1))
	s.druecke(s.tafel(laut).ProximityPrompt, q)
	assert(s.male(q, "Bruecke").ok)
	s.laufe(0.3)
	zeigt("Lauf über die Brücke", "Traverse le pont")
	s.gehe(p, { { s.Zahlen.Strafe.Fenster + 2, 0 } }, function()
		return not p:GetAttribute("Innen")
	end)
	s.laufe(0.3)
	assert(s.ort(p).Y > 18 and kamera.CameraType == CUSTOM)
	s.laufe(3)
	stelle("Gang", "Hand")
	zeigt("Mal eine Tür", "Dessine une porte")
	davor(3)
	finger(3, "Tuer")
	s.setze(q, s.Weg.davor(3) + V(0, 3.2, 0), V(0, 0, 1))
	s.druecke(s.tafel(3).ProximityPrompt, q)
	s.laufe(0.3)
	s.setze(q, V(s.Zahlen.Gang.Klopfen, s.ort(q).Y, 0), V(1, 0, 0))
	s.druecke(map.Kreidewelt.Klopfstelle.ProximityPrompt, q)
	laut = s.a("KlopfNr")
	davor(laut)
	s.laufe(0.3)
	zeigt("Wo klopft es?", "où frappe-t-on ?")
	assert(map.Rolltafeln[tostring(laut)].Platte:FindFirstChild("Klopflicht"), "Man sieht das Klopfen auch")
	bild("gang-hand")
	finger(laut, "Bruecke")
	assert(s.a("Strafbruecke"))

	-- Jeder Schreck baut sich auf, zeigt etwas und räumt sich wieder weg
	stelle("Wagen", "Hand")
	local schreckbilder = s.welt.workspace.Schreckbilder
	for _, was in { "Selbst", "Schueler", "Haende", "Dunkel", "Nichts" } do
		s.setze(p, V(-28, 21.2, 20), V(0, 0, -1))
		schau(V(-28, 22.8, -20))
		map:SetAttribute("SchreckArt", nil)
		s.laufe(0.2)
		map:SetAttribute("SchreckWer", "Eins")
		map:SetAttribute("SchreckSeit", s.welt.zeit)
		map:SetAttribute("SchreckArt", was)
		s.laufe(5)
		assert(#schreckbilder:GetChildren() == 0, "Zu früh: " .. was)
		local meiste = 0
		s.laufe(7, function()
			meiste = math.max(meiste, #schreckbilder:GetChildren())
		end)
		assert((meiste > 0) == (was ~= "Nichts"), `{was}: {meiste} Teile`)
		assert(#schreckbilder:GetChildren() == 0, was .. " bleibt stehen")
	end
	map:SetAttribute("SchreckArt", nil)

	-- Ein gutes Bild verderben: q zeigt falsch, p malt
	stelle("Bild", "Hand")
	nr, art = falsch(false)
	davor(nr)
	neben(nr)
	s.druecke(s.tafel(nr).ProximityPrompt, q)
	vor = s.a("Richtig")
	finger(nr, art)
	assert(s.a("Richtig") == math.max(0, vor - 1), "Ein gutes Bild verderben kostet eine Aufgabe")
	zeigt("Das Bild war richtig", "Ce dessin était juste")
	bild("fehler")
	mathe.wunschart = nil
	s.spiel.mathe.roan.schritt = schritt
	s.laufe(40, function()
		if not s.gejagt and string.find(texte(), sprache == "de" and "Lauf weg!" or "Fuis !", 1, true) then
			s.gejagt = true
			assert(s.a("Gejagt") == "Eins")
			bild("jagd")
		end
		return p:GetAttribute("Straft") == true
	end)
	assert(s.gejagt and p:GetAttribute("Straft"), "Roan holt den, der stehen bleibt")
	s.laufe(0.5)
	assert(kamera.CameraType == FEST and kamera.CFrame.Position.Y < -50)
	zeigt("Mal dir eine Brücke", "Dessine-toi un pont")
	bild("strafe")
	s.gehe(p, { { s.Zahlen.Strafe.Tafel, 0 } })
	s.druecke(s.tafel(0).ProximityPrompt, p)
	s.laufe(1)
	h.groesse()
	for _, strich in krakel.male("Bruecke", 7) do
		h.finger(h.gui.Leinwand.Flaeche, strich)
		s.laufe(0.3)
	end
	bild("strafmalen")
	s.laufe(2.4)
	assert(s.a("Strafbruecke"), "Die Brücke steht")
	zeigt("Brücke nach draußen", "Traverse le pont")
	bild("strafbruecke")
	s.gehe(p, { { s.Zahlen.Strafe.Fenster + 2, 0 } }, function()
		return not p:GetAttribute("Straft")
	end)
	s.laufe(0.3)
	assert(s.ort(p).Y > 18 and kamera.CameraType == CUSTOM, "Wieder im Flur")
	assert(s.a("Phase") == "Mathe")

	-- Bis zur Glocke, dann noch einmal mit dem kurzen Film
	local gut = { Spieler.neu(s, p, "gut"), Spieler.neu(s, q, "gut") }
	s.laufe(900, function()
		for _, g in gut do
			g.schritt()
		end
		return s.a("Phase") == "Ende"
	end)
	assert(s.a("Phase") == "Ende")
	s.laufe(1)
	zeigt("Die Glocke!", "La cloche !")
	assert(not schirm.Nochmal.Visible, "Erst Roans Abschied, dann der Knopf")
	s.laufe(4.5)
	assert(schirm.Nochmal.Visible)
	h.pruefeKnoepfe(schirm)
	bild("ende")
	schirm.Nochmal.Activated.feuere()
	s.laufe(1)
	assert(s.a("Phase") == "Ankunft", "Noch einmal")
	s.warteAuf("Stunde", 8)
end
print(
	"Nachsitzen mit Handy geprüft: Deutsch und Französisch, alle drei Filme, Finger, Jagd, Strafe, Ende, noch einmal."
)
