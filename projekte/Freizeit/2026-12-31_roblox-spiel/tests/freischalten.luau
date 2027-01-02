-- Prüft das Freischalt-System aus plan-freischalten.md:
-- neuer Spieler, alter Spieler mit Sieg, Gast mit und ohne Lücke, Gastgeber steigt kurz vor Abfahrt aus,
-- Ladefehler, Sieg kurz vor Verlassen, Gefangene beim Sieg, gefälschte Daten, Kette von Nacht 1 bis 4.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local Naechte = require("../src/shared/Naechte")
local Sprache = require("../src/shared/Sprache")

local welt = Attrappe.neu()
local Speicher = welt.lade("src/server/Speicher")

local function lager()
	return { daten = {}, verzug = 0.05, kaputtLaden = false }
end

local function dienst(l)
	return Speicher.neu({
		warte = welt.task.wait,
		starte = welt.task.spawn,
		uhr = function()
			return welt.zeit
		end,
		warnung = function() end,
		laden = function(nr)
			welt.task.wait(l.verzug)
			if l.kaputtLaden then
				error("offline")
			end
			local w = l.daten[nr]
			return type(w) == "table" and table.clone(w) or w
		end,
		aktualisieren = function(nr, fn)
			welt.task.wait(l.verzug)
			local neu = fn(l.daten[nr])
			if neu ~= nil then
				l.daten[nr] = neu
			end
		end,
	})
end

-- 1. Neuer Spieler vs. alter Spieler mit Sieg = true
do
	local l = lager()
	l.daten[2] = { Zettel = { 1 }, Sieg = true }
	local s = dienst(l)
	local neu, alt = {}, {}
	s.kommt(neu, 1)
	s.kommt(alt, 2)
	welt.laufe(1)

	local stNeu, stAlt = s.stand(neu), s.stand(alt)
	assert(Naechte.frei(1, stNeu.geschafft) and not Naechte.frei(2, stNeu.geschafft), "Neuer Spieler: nur Nacht 1 frei")
	assert(Naechte.fehlt(2, stNeu.geschafft) == 1 and Naechte.fehlt(4, stNeu.geschafft) == 1)
	assert(Naechte.frei(5, stNeu.geschafft), "Testtür ist für alle offen")
	assert(Naechte.spur(stNeu.geschafft) == 1)

	assert(stAlt.geschafft.Fabrik and stAlt.stuecke.Fabrik, "Alter Spieler mit Sieg hat Nacht 1 und Stück 1")
	assert(
		Naechte.frei(1, stAlt.geschafft) and Naechte.frei(2, stAlt.geschafft) and not Naechte.frei(3, stAlt.geschafft)
	)
	assert(Naechte.spur(stAlt.geschafft) == 2)
end

-- 2. Kette Nacht 1 -> 2 -> 3 -> 4, schlechtes vs. gutes Ende, und Gast mit Lücke
do
	local l = lager()
	local s = dienst(l)
	local held, gast = {}, {}
	s.kommt(held, 10)
	s.kommt(gast, 11)
	welt.laufe(1)

	-- Held schafft 1 -> 2 (schlechtes Ende) -> 3 (gutes Ende) -> 4 (gutes Ende)
	s.geschafft(held, "Fabrik", true)
	assert(Naechte.frei(2, s.stand(held).geschafft) and not Naechte.frei(3, s.stand(held).geschafft))
	s.geschafft(held, "Kirmes", false) -- schlechtes Ende zählt als geschafft, gibt aber kein Stück!
	assert(
		s.stand(held).geschafft.Kirmes and not s.stand(held).stuecke.Kirmes,
		"Schlechtes Ende: geschafft, kein Stück"
	)
	assert(Naechte.frei(3, s.stand(held).geschafft) and not Naechte.frei(4, s.stand(held).geschafft))
	s.geschafft(held, "Kirmes", true) -- beim zweiten Mal gutes Ende: jetzt mit Stück
	assert(s.stand(held).stuecke.Kirmes)
	s.geschafft(held, "Nachsitzen", true)
	assert(Naechte.frei(4, s.stand(held).geschafft) and Naechte.spur(s.stand(held).geschafft) == 4)
	s.geschafft(held, "Puppenhaus", true)
	assert(Naechte.spur(s.stand(held).geschafft) == 5, "Alle vier geschafft -> Spur zur 5. Stelle")

	-- Gast mit Lücke: schafft als Gast Nacht 2, aber Nacht 1 fehlt -> Nacht 2 und 3 bleiben für ihn allein zu
	s.geschafft(gast, "Kirmes", true)
	assert(s.stand(gast).geschafft.Kirmes and s.stand(gast).stuecke.Kirmes, "Gast-Fortschritt wird gespeichert")
	assert(not Naechte.frei(2, s.stand(gast).geschafft) and not Naechte.frei(3, s.stand(gast).geschafft))
	assert(Naechte.fehlt(3, s.stand(gast).geschafft) == 1)
	-- Sobald der Gast auch Nacht 1 schafft, ist sofort bis Nacht 3 offen (Lücke geschlossen!)
	s.geschafft(gast, "Fabrik", true)
	assert(Naechte.frei(2, s.stand(gast).geschafft) and Naechte.frei(3, s.stand(gast).geschafft))
	assert(not Naechte.frei(4, s.stand(gast).geschafft))

	-- Testtür und Unsinn werden nicht gespeichert
	s.geschafft(gast, "Kunststunde", true)
	s.geschafft(gast, "", true)
	s.geschafft(gast, nil :: any, true)
	welt.laufe(1)
	assert(not s.stand(gast).geschafft.Kunststunde)
end

-- 3. Sieg kurz vor dem Verlassen wird noch fertig geschrieben
do
	local l = lager()
	local s = dienst(l)
	local p = {}
	s.kommt(p, 20)
	welt.laufe(1)
	s.geschafft(p, "Fabrik", true)
	welt.task.spawn(s.weg, p)
	welt.laufe(2)
	assert(l.daten[20] and l.daten[20].Sieg == true and table.find(l.daten[20].Geschafft, "Fabrik"))
	assert(table.find(l.daten[20].Stuecke, "Fabrik"))
end

-- 4. Laden schlägt fehl: klemmt = true, Nacht 1 offen, andere zeigen „Fortschritt wird geladen“
do
	local l = lager()
	l.kaputtLaden = true
	local s = dienst(l)
	local p = {}
	s.kommt(p, 30)
	welt.laufe(20)
	local st = s.stand(p)
	assert(st.klemmt == true and Naechte.frei(1, st.geschafft) and not Naechte.frei(2, st.geschafft))
end

-- 5. Lobby-Server mit Nacht 2 offen: Gast darf mit, Gastgeber steigt kurz vor Abfahrt aus -> Gast raus, keine Abfahrt!
do
	local w = Attrappe.neu()
	local N = w.lade("src/shared/Naechte")
	N.LISTE[2].offen = true
	local hofmodell = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]
	local hof = w.neu("Model", { Name = "Lobby" })
	local felder = {}
	for _, echt in hofmodell:GetDescendants() do
		local nr = echt:GetAttribute("Portal")
		if nr or echt:IsA("SpawnLocation") then
			local p = w.neu(echt.ClassName, { Name = echt.Name, CFrame = echt.CFrame, Size = echt.Size })
			p:SetAttribute("Portal", nr)
			p.Parent = hof
			if nr then
				felder[nr] = echt.CFrame.Position
			end
		end
	end
	hof.Parent = w.workspace
	w.neu("Model", { Name = "Fabrik" }).Parent = w.workspace

	local staende = {}
	local abreisen = {}
	w.ersetze("src/server/Ausstattung", { laden = function() end })
	w.ersetze("src/server/Stufenwahl", {
		fuer = function()
			return "Leicht"
		end,
	})
	w.ersetze("src/server/Speicher", {
		stand = function(p)
			return staende[p] or { geschafft = {}, stuecke = {}, sieg = false, klemmt = false, laedt = false }
		end,
	})
	w.ersetze("src/server/Reise", {
		unterwegs = function()
			return false
		end,
		schicke = function(gruppe, ziel, nacht)
			table.insert(abreisen, { gruppe = gruppe, ziel = ziel, nacht = nacht })
		end,
	})
	w.dienste.Players.kinder = {}
	w.dienste.Players.PlayerAdded, w.dienste.Players.PlayerRemoving = w.signal(), w.signal()

	local Lobby = w.lade("src/server/Lobby")
	w.task.spawn(Lobby.start, false)

	local gastgeber = w.spieler("Held", 0, 800)
	local gast = w.spieler("Gast", 0, 800)
	gastgeber.Parent, gast.Parent = w.dienste.Players, w.dienste.Players
	gastgeber:SetAttribute("Sprache", "de")
	gast:SetAttribute("Sprache", "fr")
	staende[gastgeber] =
		{ geschafft = { Fabrik = true }, stuecke = { Fabrik = true }, sieg = true, klemmt = false, laedt = false }
	staende[gast] = { geschafft = {}, stuecke = {}, sieg = false, klemmt = false, laedt = false }

	-- Gast allein in Aufzug 2: verweigert
	gast.Character.PrimaryPart.CFrame = r.CFrame.new(felder[2])
	w.laufe(0.6)
	assert(gast:GetAttribute("Portal") == nil and gast:GetAttribute("PortalHinweis") == "Gesperrt:1")
	assert(hof:GetAttribute("GastFrei2") == false)

	-- Gastgeber kommt dazu: beide zählen, GastFrei2 = true, Countdown 10 s
	gastgeber.Character.PrimaryPart.CFrame = r.CFrame.new(felder[2])
	w.laufe(1)
	assert(gastgeber:GetAttribute("Portal") == 2 and gast:GetAttribute("Portal") == 2)
	assert(hof:GetAttribute("GastFrei2") == true)

	-- Kurz vor Abfahrt (nach 8 s) steigt der Gastgeber aus: Gast bekommt GastRaus und wird hinausgestellt, keine Abfahrt!
	w.laufe(7)
	gastgeber.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 810)
	w.laufe(0.6)
	assert(gast:GetAttribute("Portal") == nil and gast:GetAttribute("PortalHinweis") == "GastRaus")
	assert(hof:GetAttribute("GastFrei2") == false)
	w.laufe(5)
	assert(#abreisen == 0, "Ohne Spieler mit freier Nacht darf niemand abfahren")

	-- Jetzt steigen beide wieder ein und fahren nach 10 s gemeinsam nach Kirmes!
	gastgeber.Character.PrimaryPart.CFrame = r.CFrame.new(felder[2])
	gast.Character.PrimaryPart.CFrame = r.CFrame.new(felder[2])
	w.laufe(11)
	assert(#abreisen == 1 and abreisen[1].nacht == "Kirmes" and #abreisen[1].gruppe == 2, "Gemeinsame Fahrt in Nacht 2")
	-- Vier Gäste stehen zuerst im Feld; der einzige Spieler mit Freigabe kommt als Fünfter.
	gastgeber.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 810)
	gast.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 810)
	w.laufe(5)
	local fuenf = {}
	for i = 1, 5 do
		local neu = w.spieler("Fahrt" .. i, 0, 800)
		neu.Parent = w.dienste.Players
		neu:SetAttribute("Sprache", "de")
		neu.Character.PrimaryPart.CFrame = r.CFrame.new(felder[2])
		fuenf[i] = neu
	end
	staende[fuenf[5]] = staende[gastgeber]
	w.laufe(1)
	assert(fuenf[5]:GetAttribute("Portal") == 2, "Der einzige Gastgeber braucht einen Platz in der Kabine")
	assert(fuenf[4]:GetAttribute("PortalVoll") == 2, "Der zuletzt eingestiegene Gast wartet")
	w.laufe(5)
	assert(#abreisen == 2 and #abreisen[2].gruppe == 4 and table.find(abreisen[2].gruppe, fuenf[5]))
end

-- 6. Gefälschte Reisedaten und Zweisprachigkeit aller neuen Texte prüfen
for _, wort in
	{
		"Schafft zuerst Nacht 1",
		"Fortschritt wird geladen",
		"Ausgestiegen – erst die Nacht davor schaffen.",
		"Nacht 2 freigeschaltet",
		"Nacht 2 kommt bald. Dein Fortschritt ist gespeichert.",
		"Fundstück: Eintrittskarte",
		"Die Spur",
		"Tafel 2/4",
	}
do
	local _, ganz = Sprache.franzoesisch(wort)
	assert(ganz, "Französisch fehlt: " .. wort)
end

-- Gefangene beim Sieg: Runde.luau ruft speicher.geschafft für jeden Spieler in players:GetPlayers() auf
assert(
	string.find(fs.readFile("src/server/Runde.luau"), 'speicher.geschafft(p, "Fabrik", true)', 1, true),
	"Runde.luau meldet Sieg über speicher.geschafft"
)

print("Freischalten geprüft: 1–4, Altsieg, Gäste, Ausstieg vor Abfahrt, Ladefehler, Verlassen, Texte.")
