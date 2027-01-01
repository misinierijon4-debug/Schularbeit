-- Ganze Runden am nachgebauten Handy, von der Ankunft bis „Noch einmal“: Der echte Film läuft, und Spieler Eins
-- sieht und drückt nur, was wirklich auf seinem Bildschirm steht. Die anderen sind Testspieler ohne Bildschirm.
-- Start: lune run tests/kirmesspiel/handy [1 bis 4: nur diese Runde, 0: alle] [Ordner für Bilder der Bildschirme]
local process = require("@lune/process")
local r = require("@lune/roblox")
local Welt = require("./welt")
local Spieler = require("./spieler")
local Bild = require("./bild")
local V = r.Vector3.new
local NAMEN = { "Mika", "Zoe", "Ben", "Lina" }
local finger = { UserInputType = r.Enum.UserInputType.Touch }
local nur, ordner = tonumber(process.args[1]) or 0, process.args[2]
local nummer = 0

local function spiele(name, o)
	nummer += 1
	if nur > 0 and nur ~= nummer then
		return
	end
	local s = Welt.neu({ table.unpack(NAMEN, 1, o.anzahl) }, {
		saat = o.saat,
		handy = true,
		sprache = o.sprache,
		tausch = o.tausch,
		akte = o.akte,
	})
	local me, gui = s.leute[1], s.h.gui
	local schirm, vorn = gui.Kirmes, gui.KirmesVorn
	local Texte = s.welt.lade("src/shared/Kirmes/Texte")
	local kamera = s.welt.workspace.CurrentCamera
	local function blicke(ziel)
		local von = s.ort(me) + V(0, 1.5, 0)
		kamera.CFrame = r.CFrame.lookAt(von, ziel or von + me.Character.PrimaryPart.CFrame.LookVector)
	end

	-- Der Film läuft wirklich: Jeder Start und jeder Grund für das Ende wird notiert
	local Film = s.welt.lade("src/client/FilmKirmes")
	local filme, echt = {}, Film.start
	Film.start = function(f)
		local eintrag = { nr = f.runde or 0, grund = nil, bilder = 0 }
		table.insert(filme, eintrag)
		local fertig = f.fertig
		f.fertig = function(grund)
			eintrag.grund = grund
			fertig(grund)
		end
		return echt(f)
	end

	-- Jeder neue Zustand wird einmal geprüft und auf Wunsch als Bild gespeichert
	local gesehen, folge = {}, {}
	local function zustand(was)
		if gesehen[was] then
			return
		end
		gesehen[was] = true
		table.insert(folge, was)
		s.h.pruefeKnoepfe(schirm)
		s.h.pruefeKnoepfe(vorn)
		for _, g in { schirm, vorn } do
			for _, x in g:GetDescendants() do
				if x.ClassName == "TextLabel" or x.ClassName == "TextButton" then
					assert(x.Text == "" or not string.find(x.Text, "#"), x.Text)
				end
			end
		end
		if ordner then
			Bild.speichere(s, `{ordner}/{name}-{#folge}-{was}.json`)
		end
	end

	-- Was Spieler Eins tut, geht über die echten Knöpfe
	local eingabe, daumen = s.welt.dienste.UserInputService, { UserInputType = r.Enum.UserInputType.Touch }
	local sage, wuerfe, trickknopf, fehlt = s.sage, 0, 0, 0
	function s.sage(p, was, wert, punkt)
		if p ~= me then
			sage(p, was, wert)
		elseif was == "Wurf" then
			if not schirm.Enabled then
				return -- Film
			end
			fehlt = schirm.Wurf.Visible and 0 or fehlt + 1
			assert(fehlt < 5, "Der Knopf „Werfen“ fehlt") -- ein Bild Verzug ist normal
			if fehlt > 0 then
				return
			end
			blicke(punkt)
			schirm.Wurf.InputBegan.feuere(finger)
			wuerfe += 1
		elseif was == "Drehen" then
			if wert and schirm.Drehen.Visible and schirm.Enabled then
				schirm.Drehen.InputBegan.feuere(finger)
			elseif not wert then
				eingabe.InputEnded.feuere(finger)
			end
		elseif was == "Ruehren" then
			local k = schirm.Kessel
			if k.Visible and schirm.Enabled then
				local w = math.rad(wert)
				local wo = k.AbsolutePosition + k.AbsoluteSize / 2 + r.Vector2.new(math.sin(w), -math.cos(w)) * 60
				daumen.Position = V(wo.X, wo.Y, 0)
				k.InputBegan.feuere(daumen)
				eingabe.InputChanged.feuere(daumen)
			end
		elseif was == "Ruf" then
			for _, k in schirm.Rufen.Visible and schirm.Enabled and schirm.Rufen:GetChildren() or {} do
				if k:GetAttribute("Bild") == wert then
					k.Activated.feuere()
				end
			end
		elseif was == "Hilfe" then
			if schirm.Hilfe.Visible and schirm.Enabled then
				schirm.Hilfe.Activated.feuere()
			end
		elseif was == "Maske" then
			assert(vorn.Maske.Visible and vorn.Maske.Text == Texte.sag("Maske annehmen"))
			vorn.Maske.Activated.feuere()
		elseif was == "Trick" then
			if schirm.Trick.Visible then
				zustand("Trick")
				trickknopf += 1
				schirm.Trick.Activated.feuere()
			end
		elseif was == "Stimme" then
			assert(schirm.Anklage.Visible, "Die Karten fehlen")
			for _, k in schirm.Anklage:GetChildren() do
				if k:GetAttribute("Wer") == wert then
					k.Activated.feuere()
					return
				end
			end
			error(`Keine Karte für {wert}`)
		elseif was == "Weiter" then
			for _, g in gui:GetChildren() do
				local knopf = g.DisplayOrder == 901 and g:FindFirstChildOfClass("TextButton")
				if knopf and knopf.Visible then
					knopf.Activated.feuere()
				end
			end
		end
	end
	local bots = {}
	for nr, p in s.leute do
		bots[nr] = Spieler.neu(s, p, {
			nr = nr,
			zufall = Welt.zufall(o.saat * 100 + nr),
			wackel = 0.045,
			neugierig = nr == 1,
			ueberspringt = o.schnell,
		})
	end
	local seit = {}
	local augen = false
	local alterSatz, satzSeit, saetze = nil, 0, 0
	local grusel, gruselZeit, gelesen = nil, 0, 0
	local function dauert(was, an, zeit)
		seit[was] = an and (seit[was] or s.welt.zeit) or nil
		if an and s.welt.zeit - seit[was] >= (zeit or 0.3) then
			zustand(was)
		end
	end
	local dauer = Spieler.spiele(s, bots, 900, function(phase)
		while gelesen < #s.post do
			gelesen += 1
			local g = s.post[gelesen]
			if g.p == me and g.name == "Grusel" then
				grusel, gruselZeit = g.daten.art, s.welt.zeit
			end
		end
		local f = filme[#filme]
		local laeuft = f ~= nil and f.grund == nil
		if laeuft then
			assert(not schirm.Enabled, `Die Anzeige liegt über Film {f.nr}, {phase}`)
			f.bilder += kamera.CFrame.Position.Y > 3000 and 1 or 0
		else
			blicke()
		end
		dauert("Maske", vorn.Maske.Visible and vorn.Maske.Text == Texte.sag("Maske annehmen"), 2)
		dauert("Festhalten", vorn.Maske.Visible and vorn.Maske.Text == Texte.sag("Festhalten"), 1)
		if laeuft or not schirm.Enabled then
			return
		end
		local ziel, hinweis = schirm.Aufgabe.Ziel.Text, schirm.Hinweis.Text
		if not augen and s.a("Station") == "Masken" then
			for _, x in s.welt.workspace.KirmesHandy:GetChildren() do
				augen = augen or x.Name == "Maskenauge" and x.Transparency == 0
			end
		end
		-- In Geisterbahn und Spiegelkabinett ist jeder Satz ein eigener Bildschirm
		local satz = s.a("Ort") ~= "Budengasse"
				and (phase == "Fahrt" or phase == "Einlass")
				and string.gsub(string.gsub(ziel, "%d+/?%d*", ""), "[^%w]+", "_")
			or nil
		if satz ~= alterSatz then
			alterSatz, satzSeit = satz, s.welt.zeit
		elseif satz and s.welt.zeit - satzSeit > 0.4 then
			zustand(`{s.a("Ort") == "Geisterbahn" and "G" or "S"}_{satz}`)
			saetze += 1
		end
		dauert("Einlass", phase == "Einlass")
		dauert("Korb", ziel == Texte.sag("Hol dir Bälle aus dem Korb."))
		dauert("Tafel", schirm.Bilder.Visible, 0.6)
		dauert("Rad", schirm.Drehen.Visible and s.a("RadDreht"), 0.6)
		dauert("Zuckersuche", s.a("Station") == "Zucker" and string.find(ziel, "%d/%d") ~= nil, 1)
		dauert("Sack", me:GetAttribute("Sack") == true, 0.6)
		dauert("Ruehren", schirm.Kessel.Visible and s.a("Ruehrt"), 1)
		dauert("Rufen", schirm.Rufen.Visible and schirm.Bilder.Visible, 0.6)
		dauert("Gerufen", schirm.Drehen.Visible and schirm.Gerufen.Visible, 0.3)
		dauert("Leuchten", ziel == Texte.sag("Leuchte über die Masken. Eine blinzelt."), 2.5)
		dauert("TafelSuchen", ziel == Texte.sag("Such die Bildtafel und ruf das Bild."), 1)
		dauert("SackSuchen", s.a("Ruehrt") and string.find(ziel, "%d/%d") ~= nil and not schirm.Wurf.Visible, 1)
		dauert("Auftrag", ziel == Texte.sag("Stell dich heimlich allein an das Licht."), 1)
		dauert("Gefangen", schirm.Hilfe.Visible, 0.5)
		dauert("Befreien", ziel == Texte.sag("Hasan hält jemanden fest. Leuchte hin!"), 1)
		dauert("Zettel", schirm.Zettel.Visible, 0.3)
		dauert("Muenze", schirm.Muenze.Visible, 0.3)
		for _, art in { "Koepfe", "Auftritt", "Bude", "Ring", "Masken", "Gesicht" } do
			dauert("Grusel" .. art, grusel == art and s.welt.zeit - gruselZeit < 1.2, 0.35)
		end
		dauert("Masken", schirm.Wurf.Visible, 2)
		local warnung = schirm.Warnung.TextTransparency == 0 and schirm.Warnung.Text or ""
		dauert("Hasan", warnung == Texte.sag("Hasan ist hinter dir. Schau ihn an!"))
		dauert("Angeschaut", hinweis == Texte.sag("Schau ihn weiter an!"), 0.5)
		dauert("Privat", ziel == Texte.sag("Stör die anderen. Lass dich nicht erwischen."))
		dauert("Spur", schirm.Untersuchen.Visible, 0.6)
		dauert("Beweis", schirm.Beweis.Visible)
		dauert("Zelt", phase == "Zelt")
		dauert("Anklage", schirm.Anklage.Visible, 1)
		dauert("Urteil", phase == "Urteil" and schirm.Warnung.TextTransparency == 0)
	end)
	s.laufe(1)
	zustand("Ende")
	assert(schirm.Ende.Visible and schirm.Nochmal.Visible)
	for _, f in filme do
		assert(f.grund and f.grund ~= "Fehler" and f.grund ~= "Zeitlimit", `Film {f.nr}: {f.grund}`)
		assert(f.bilder > 20 or f.nr == 2 or f.grund == "übersprungen", `Film {f.nr} war nicht zu sehen`)
	end
	assert(filme[1].nr == 0 and filme[2].nr == 1 and filme[#filme].nr >= 5)
	assert(not o.akte or saetze > 20)
	assert(o.akte or wuerfe > (o.anzahl > 2 and 0 or 2), `Kaum geworfen: {wuerfe}, {table.concat(folge, " ")}`)
	assert(not o.film or filme[#filme - 1].nr == o.film, "Der Film zur richtigen Anklage fehlt")
	for _, was in o.braucht do
		assert(gesehen[was], `{name}: Der Bildschirm „{was}“ kam nie vor. Gesehen: {table.concat(folge, " ")}`)
	end
	-- Die Masken müssen auf dem Handy wirklich geglüht haben, nicht nur auf dem Server
	assert(o.akte or augen, "Auf dem Handy hat nie eine Maske geblinzelt")
	-- Noch eine Runde
	s.laufe(3)
	schirm.Nochmal.Activated.feuere()
	s.laufe(2)
	assert(s.a("Runde") == 2 and not schirm.Nochmal.Visible, "Keine zweite Runde")
	local nummern = {}
	for _, f in filme do
		table.insert(nummern, f.nr)
	end
	print(
		`{name}: {math.floor(dauer.alles)} s, Filme {table.concat(nummern, " ")}, {wuerfe} Würfe, {trickknopf} Tricks, Gut: {tostring(
			s.geschafft[1]
		)}, Bilder: {table.concat(folge, " ")}`
	)
end

local function immer(niemand, wer)
	return function()
		return niemand, wer
	end
end
local GEMEINSAM = {
	"Einlass",
	"Korb",
	"Masken",
	"Rad",
	"Ruehren",
	"Muenze",
	"GruselAuftritt",
	"Spur",
	"Beweis",
	"Zelt",
	"Anklage",
	"Ende",
}
local function dazu(...)
	local liste = table.clone(GEMEINSAM)
	for _, x in { ... } do
		table.insert(liste, x)
	end
	return liste
end
spiele("allein-de", {
	anzahl = 1,
	saat = 4,
	sprache = "de",
	braucht = dazu("Hasan", "Festhalten", "Sack", "Tafel", "Zuckersuche", "Zettel"),
})
spiele("vier-de", {
	anzahl = 4,
	saat = 5,
	sprache = "de",
	schnell = true,
	tausch = immer(false, 0.1),
	braucht = dazu("Maske", "Privat", "Trick"),
})
spiele("vier-fr", {
	anzahl = 4,
	saat = 6,
	sprache = "fr",
	schnell = true,
	tausch = immer(false, 0.6),
	braucht = dazu("Festhalten"),
})
spiele(
	"allein-fr",
	{ anzahl = 1, saat = 7, sprache = "fr", schnell = true, tausch = immer(false, 0.3), braucht = GEMEINSAM, film = 3 }
)
-- Zu zweit, das ist der Maßstab: einmal ist Spieler Eins selbst Hasan, einmal der andere
spiele("zwei-de", {
	anzahl = 2,
	saat = 17,
	sprache = "de",
	schnell = true,
	tausch = immer(false, 0.1),
	braucht = dazu(
		"Maske",
		"Privat",
		"Trick",
		"Befreien",
		"Gerufen",
		"Rufen",
		"Leuchten",
		"Auftrag",
		"SackSuchen",
		"Zettel"
	),
})
spiele("zwei-fr", {
	anzahl = 2,
	saat = 14,
	sprache = "fr",
	schnell = true,
	tausch = immer(false, 0.4),
	braucht = dazu("Festhalten", "Gefangen", "Gerufen", "Rufen", "Leuchten", "Auftrag", "SackSuchen", "Zettel"),
})
-- Akt 2 und 3, wieder zu zweit als Maßstab, dazu allein und zu viert
local AKTE = { "Geisterbahn", "Spiegelkabinett" }
local KURZ = { "Spur", "Beweis", "Zelt", "Anklage", "Ende" }
spiele("zwei-akte-de", {
	anzahl = 2,
	saat = 3,
	sprache = "de",
	schnell = true,
	akte = AKTE,
	tausch = immer(false, 0.1),
	braucht = { "Maske", "Privat", "Trick", "Spur", "Beweis", "Zelt", "Anklage", "Ende" },
})
spiele("zwei-akte-fr", {
	anzahl = 2,
	saat = 9,
	sprache = "fr",
	schnell = true,
	akte = AKTE,
	tausch = immer(false, 0.4),
	braucht = KURZ,
})
spiele("allein-akte-de", { anzahl = 1, saat = 6, sprache = "de", schnell = true, akte = AKTE, braucht = KURZ })
spiele("vier-akte-fr", { anzahl = 4, saat = 2, sprache = "fr", schnell = true, akte = AKTE, braucht = KURZ })
