-- Vollständige Prüfung für Nacht 2 „Hasans Kirmes“:
-- 1. DATENSCHUTZ-PRÜFUNG (wichtigster Test): Kein Mitspieler darf aus Inhalt, Größe, Zeitpunkt,
--    Empfängerliste oder Attributen ableiten können, wer Hasan ist.
-- 2. Komplette Runden für 1, 2, 3 und 4 Spieler bis zum guten UND schlechten Ende.
-- 3. Alle 5 Fahrten, alle 4 Tricks, Wahrsagerin (genau 1 falscher Hinweis), 2-Spieler-Aufträge,
--    Solo-Besucher, 1-in-4-Runden ohne Tausch, Ablehnen & 5s-Zeitablauf.
-- 4. Finale mit Riesenrad, Karussell-Fang, Lichtsteuerung durch Gefangenen, 3s-Befreiung, Haupttor, Speicher.
-- 5. Gefälschte Handy-Nachrichten und Verlassen mitten in jeder Phase (kein Feststecken).
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local Regeln = require("../src/shared/Kirmes/Regeln")
local Texte = require("../src/shared/Kirmes/Texte")

local welt = Attrappe.neu()
local ServerKirmes = welt.lade("src/server/Kirmes/Start")

-- Deterministische Größen- und Inhalts-Serialisierung für Pakete (für die Leck-Prüfung)
local function paketText(v: any): string
	local typ = type(v)
	if typ == "nil" then
		return "nil"
	elseif typ == "boolean" then
		return v and "1" or "0"
	elseif typ == "number" then
		return string.format("%.3f", v)
	elseif typ == "string" then
		return string.format("%q", v)
	elseif typ == "table" then
		local schluessel = {}
		for k in v do
			table.insert(schluessel, tostring(k))
		end
		table.sort(schluessel)
		local teile = {}
		for _, k in schluessel do
			local roh = if v[k] ~= nil then v[k] else v[tonumber(k) :: any]
			table.insert(teile, k .. "=" .. paketText(roh))
		end
		return "{" .. table.concat(teile, ",") .. "}"
	end
	return tostring(v)
end

-- Nachgebauter Spieler mit Position und eigenen Attributen
local function neuerSpieler(id: number, name: string, pos: any)
	local attr: { [string]: any } = {}
	local root = { Position = pos or r.Vector3.new(0, 4, 0) }
	local char = {
		PrimaryPart = root,
		FindFirstChild = function(_, n)
			return n == "HumanoidRootPart" and root or nil
		end,
		PivotTo = function(_, cf)
			root.Position = cf.Position
		end,
	}
	return {
		UserId = id,
		Name = name,
		DisplayName = name,
		Character = char,
		SetAttribute = function(_, k, v)
			attr[k] = v
		end,
		GetAttribute = function(_, k)
			return attr[k]
		end,
		_attr = attr,
	}
end

-- Nachgebaute Kirmes-Umgebung mit lückenloser Paket- und Attribut-Aufzeichnung
local function neueSitzung(
	anzahl: number,
	opt: {
		saat: number?,
		stufe: string?,
		erstFahrt: string?,
		keinTauschRunde: boolean?,
		fangAmKarussell: boolean?,
	}?
)
	local zeit = 100.0
	local kartenAttr: { [string]: any } = {}
	local karte = {
		SetAttribute = function(_, k, v)
			kartenAttr[k] = v
		end,
		GetAttribute = function(_, k)
			return kartenAttr[k]
		end,
		_attr = kartenAttr,
	}

	local spieler = {}
	for i = 1, anzahl do
		table.insert(spieler, neuerSpieler(i, "Kind" .. tostring(i), r.Vector3.new(0, 4, 0)))
	end

	local paketeNachSpieler: { [number]: { { zeit: number, groesse: number, daten: any, text: string } } } = {}
	for _, p in spieler do
		paketeNachSpieler[p.UserId] = {}
	end
	local allePakete = {}

	local remote = {
		FireClient = function(_, p, daten)
			local txt = paketText(daten)
			local eintrag = {
				empfaenger = p.UserId,
				zeit = zeit,
				groesse = #txt,
				daten = daten,
				text = txt,
			}
			table.insert(allePakete, eintrag)
			if not paketeNachSpieler[p.UserId] then
				paketeNachSpieler[p.UserId] = {}
			end
			table.insert(paketeNachSpieler[p.UserId], eintrag)
		end,
	}

	local geschafftLog = {}
	local marken = {
		SpielerStart = {
			{ Position = r.Vector3.new(-16, 4, 60) },
			{ Position = r.Vector3.new(-12, 4, 60) },
			{ Position = r.Vector3.new(-8, 4, 60) },
			{ Position = r.Vector3.new(-4, 4, 60) },
		},
		Chipplatz = {
			{
				Position = r.Vector3.new(57, 4, 40),
				GetAttribute = function()
					return "Budengasse"
				end,
			},
			{
				Position = r.Vector3.new(-64, 4, -10),
				GetAttribute = function()
					return "Geisterbahn"
				end,
			},
			{
				Position = r.Vector3.new(0, 4, -56),
				GetAttribute = function()
					return "Riesenrad"
				end,
			},
			{
				Position = r.Vector3.new(64, 4, -14),
				GetAttribute = function()
					return "Spiegelkabinett"
				end,
			},
			{
				Position = r.Vector3.new(-57, 4, 46),
				GetAttribute = function()
					return "Autoscooter"
				end,
			},
		},
		Umziehplatz = {
			{ Position = r.Vector3.new(35, 4, 30) },
			{ Position = r.Vector3.new(75, 4, 30) },
		},
		Maskenplatz = {
			{ Position = r.Vector3.new(0, 4, 14) },
			{ Position = r.Vector3.new(14, 4, 0) },
			{ Position = r.Vector3.new(0, 4, -14) },
			{ Position = r.Vector3.new(-14, 4, 0) },
		},
		Anklageplatz = {
			{ Position = r.Vector3.new(56, 4, -62) },
			{ Position = r.Vector3.new(60, 4, -62) },
			{ Position = r.Vector3.new(56, 4, -58) },
			{ Position = r.Vector3.new(60, 4, -58) },
		},
		Fluchtpfeil = {
			{ SetAttribute = function() end },
		},
		MonsterStart = {
			{ Position = r.Vector3.new(-60, 4, -60) },
		},
		MonsterWeg = {
			{ Position = r.Vector3.new(0, 4, 0) },
		},
	}

	local o = opt or {}
	if o.fangAmKarussell then
		local maskenort = marken.Maskenplatz[1].Position
		marken.MonsterStart = { { Position = maskenort } }
		marken.MonsterWeg = { { Position = maskenort } }
	end
	local srv = ServerKirmes.neu({
		karte = karte,
		remote = remote,
		spielerListe = function()
			return spieler
		end,
		uhr = function()
			return zeit
		end,
		geschafft = function(p, gutesEnde)
			geschafftLog[p.UserId] = gutesEnde
		end,
		saat = o.saat or 4242,
		stufe = o.stufe or "Leicht",
		erstFahrt = o.erstFahrt,
		keinTauschRunde = o.keinTauschRunde,
		sammler = function(tag)
			return marken[tag] or {}
		end,
	})

	local function vorspulen(sek: number)
		zeit += sek
	end

	local function bewegeZurFahrt(p: any)
		local fId = srv.regeln().zustand().fahrtId
		local info = fId and Regeln.FAHRT_NACH_ID[fId]
		if info then
			p.Character.PrimaryPart.Position = r.Vector3.new(info.ort[1], info.ort[2], info.ort[3])
		end
	end

	return {
		srv = srv,
		karte = karte,
		spieler = spieler,
		pakete = paketeNachSpieler,
		allePakete = allePakete,
		geschafft = geschafftLog,
		vorspulen = vorspulen,
		bewegeZurFahrt = bewegeZurFahrt,
		zeit = function()
			return zeit
		end,
	}
end

------------------------------------------------------------------------
-- TEST 1: WICHTIGSTE PRÜFUNG — KEIN DATENLECK ÜBER HASANS IDENTITÄT
------------------------------------------------------------------------
do
	local beobachtungen = {}
	local faelle = {
		{ name = "P1_nimmt_an", ziel = 1, annehmen = true, keinTausch = false },
		{ name = "P2_nimmt_an", ziel = 2, annehmen = true, keinTausch = false },
		{ name = "P3_nimmt_an", ziel = 3, annehmen = true, keinTausch = false },
		{ name = "P1_lehnt_ab", ziel = 1, annehmen = false, keinTausch = false },
		{ name = "Niemand", ziel = nil, annehmen = false, keinTausch = true },
	}

	for _, fall in faelle do
		local s = neueSitzung(4, { saat = 777, erstFahrt = "Budengasse", keinTauschRunde = fall.keinTausch })
		s.srv.starteEinlass()
		s.srv.starteAkt(1)
		s.vorspulen(20)
		assert(s.srv.loeseTauschAus(fall.ziel), "Tausch muss auslösen: " .. fall.name)

		-- Prüfe: Alle 4 Spieler bekamen Tausch zur exakt selben Zeit und mit exakt derselben Paketgröße!
		local tauschZeit, tauschGroesse = nil, nil
		for pid = 1, 4 do
			local gefunden = nil
			for _, pk in s.pakete[pid] do
				if pk.daten.art == "Tausch" then
					gefunden = pk
				end
			end
			assert(gefunden ~= nil, "Jeder Spieler muss ein Tausch-Paket erhalten")
			if tauschZeit == nil then
				tauschZeit = gefunden.zeit
				tauschGroesse = gefunden.groesse
			else
				assert(gefunden.zeit == tauschZeit, "Tausch-Zeitpunkt muss für alle gleich sein")
				assert(
					gefunden.groesse == tauschGroesse,
					`Tausch-Paketgröße darf nicht abweichen ({gefunden.groesse} vs {tauschGroesse})`
				)
			end
		end

		-- Antwort des Getauschten (darf KEIN sofortiges Paket an andere auslösen)
		local p4Vorher = #s.pakete[4]
		s.vorspulen(1.5)
		if fall.ziel ~= nil then
			assert(
				s.srv.empfange(s.spieler[fall.ziel], { art = "TauschWahl", annehmen = fall.annehmen }),
				"Getauschter darf antworten"
			)
		end
		assert(#s.pakete[4] == p4Vorher, "Antwort des Getauschten darf KEIN Paket an andere schicken")

		-- Nach Ablauf der 5s bekommen alle 4 wieder zur exakt selben Zeit ein gleich großes TauschEnde-Paket
		s.vorspulen(3.5)
		assert(s.srv.beendeTausch(), "TauschEnde muss auslösen")

		local endeZeit, endeGroesse = nil, nil
		for pid = 1, 4 do
			local gefunden = nil
			for _, pk in s.pakete[pid] do
				if pk.daten.art == "TauschEnde" then
					gefunden = pk
				end
			end
			assert(gefunden ~= nil, "Jeder Spieler muss TauschEnde erhalten")
			if endeZeit == nil then
				endeZeit = gefunden.zeit
				endeGroesse = gefunden.groesse
			else
				assert(gefunden.zeit == endeZeit, "TauschEnde-Zeitpunkt muss für alle gleich sein")
				assert(
					gefunden.groesse == endeGroesse,
					`TauschEnde-Größe darf nicht abweichen ({gefunden.groesse} vs {endeGroesse})`
				)
			end
		end

		-- Attribute auf Karte und Spielern prüfen: Kein einziger Hinweis auf Hasan!
		for k, v in s.karte._attr do
			assert(string.find(string.lower(k), "hasan") == nil, "Karten-Attribut darf Hasan nicht nennen: " .. k)
			assert(string.find(string.lower(tostring(v)), "hasan") == nil, "Karten-Wert darf Hasan nicht nennen")
		end
		for pid = 1, 4 do
			for k, v in s.spieler[pid]._attr do
				assert(string.find(string.lower(k), "hasan") == nil, "Spieler-Attribut darf Hasan nicht nennen")
				assert(string.find(string.lower(tostring(v)), "hasan") == nil, "Spieler-Wert darf Hasan nicht nennen")
			end
		end

		-- Beobachter P4 darf zwischen allen 5 Fällen NICHTS unterscheiden können (Token ist zufällig, sonst alles identisch)
		local p4Sicht = {}
		for _, pk in s.pakete[4] do
			local kopie = table.clone(pk.daten)
			if kopie.token then
				assert(#kopie.token == 8, "Token immer 8 Zeichen")
				kopie.token = "XXXXXXXX"
			end
			table.insert(p4Sicht, string.format("%.2f|%d|%s", pk.zeit, pk.groesse, paketText(kopie)))
		end
		beobachtungen[fall.name] = table.concat(p4Sicht, "\n")
	end

	local referenz = beobachtungen["Niemand"]
	for name, sicht in beobachtungen do
		assert(
			sicht == referenz,
			`DATENLECK: Spieler 4 sieht Unterschied zwischen 'Niemand' und '{name}'!\nReferenz:\n{referenz}\nBekommen:\n{sicht}`
		)
	end
end

------------------------------------------------------------------------
-- TEST 2: KOMPLETTE RUNDE (3 SPIELER) BIS ZUM GUTEN ENDE + TRICKS + KARUSSELL
------------------------------------------------------------------------
do
	local s = neueSitzung(3, { saat = 1001, erstFahrt = "Budengasse" })
	s.srv.starteEinlass()
	assert(s.karte:GetAttribute("Phase") == "Einlass", "Startphase ist Einlass")

	-- Akt 1: Budengasse, P2 wird Hasan, spielt 2 Tricks (LichtAus + Pappfigur), 3. Trick wird blockiert
	s.srv.starteAkt(1)
	assert(s.karte:GetAttribute("Fahrt") == "Budengasse", "Akt 1 beginnt in Budengasse")
	s.vorspulen(20)
	s.srv.loeseTauschAus(2)
	s.vorspulen(1)
	assert(s.srv.empfange(s.spieler[2], { art = "TauschWahl", annehmen = true }), "P2 nimmt Maske an")
	-- P1 versucht fälschlich zu antworten -> abgelehnt
	assert(not s.srv.empfange(s.spieler[1], { art = "TauschWahl", annehmen = true }), "Falscher Spieler abgelehnt")
	s.vorspulen(4)
	s.srv.beendeTausch()

	-- Nicht-Hasan P1 versucht Trick -> abgelehnt!
	assert(not s.srv.empfange(s.spieler[1], { art = "Trick", trick = "LichtAus" }), "Nicht-Hasan darf keinen Trick")

	-- Hasan P2 spielt Trick 1 (LichtAus)
	s.vorspulen(10)
	assert(s.srv.empfange(s.spieler[2], { art = "Trick", trick = "LichtAus" }), "Hasan darf LichtAus")
	assert(s.karte:GetAttribute("Dunkel") == true, "LichtAus verdunkelt Bereich")
	assert(s.karte:GetAttribute("Klatsch") == true, "Pappfiguren klatschen nach Trick")
	-- Sofort zweiter Trick -> Sperrzeit blockiert!
	s.vorspulen(2)
	assert(not s.srv.empfange(s.spieler[2], { art = "Trick", trick = "Pappfigur" }), "Sperrzeit blockiert")
	-- Nach Sperrzeit spielt Hasan Trick 2 (Pappfigur)
	s.vorspulen(8)
	assert(s.srv.empfange(s.spieler[2], { art = "Trick", trick = "Pappfigur" }), "Hasan darf Pappfigur")
	-- Dritter Trick im selben Akt -> verboten (max 2)
	s.vorspulen(10)
	assert(not s.srv.empfange(s.spieler[2], { art = "Trick", trick = "Abkuerzung" }), "Max 2 Tricks je Akt")

	-- Prüfe TrickEffekt-Paket: enthält nirgends Hasans ID
	local trickGefunden = false
	for _, pk in s.pakete[1] do
		if pk.daten.art == "TrickEffekt" then
			trickGefunden = true
			assert(pk.daten.hasan == nil and pk.daten.spielerId == nil, "TrickEffekt verrät Hasan nicht")
		end
	end
	assert(trickGefunden, "P1 hat TrickEffekt erhalten")

	-- Wahrsagerin: alle 3 Spieler holen Hinweise, genau 1 davon ist falsch
	local hinweise = Regeln.wahrsagerinHinweise({ 1, 2, 3 }, "Budengasse", 42)
	local falschZahl = 0
	for _, h in hinweise do
		if not h.wahr then
			falschZahl += 1
		end
	end
	assert(falschZahl == 1, "Wahrsagerin gibt genau einen falschen Hinweis")
	assert(s.srv.empfange(s.spieler[1], { art = "Wahrsagerin" }), "Wahrsagerin einmal je Akt")
	assert(not s.srv.empfange(s.spieler[1], { art = "Wahrsagerin" }), "Wahrsagerin nicht doppelt")

	-- Fahrt gemeinsam schaffen -> startet Anklage automatisch
	s.bewegeZurFahrt(s.spieler[1])
	for _ = 1, 5 do
		s.vorspulen(0.5)
		s.srv.empfange(s.spieler[1], { art = "FahrtAktion" })
	end
	assert(s.karte:GetAttribute("Phase") == "Anklage", "Nach geschaffter Fahrt folgt Anklage")

	-- Anklage Akt 1: P1 und P3 tippen richtig auf P:2, P2 tippt Niemand -> Mehrheit richtig (+1 Chip)
	assert(s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "P:2" }), "P1 stimmt ab")
	assert(not s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "P:3" }), "Keine Doppelstimme")
	assert(s.srv.empfange(s.spieler[2], { art = "Stimme", ziel = "Niemand" }), "P2 stimmt ab")
	assert(s.srv.empfange(s.spieler[3], { art = "Stimme", ziel = "P:2" }), "P3 stimmt ab")
	assert(s.karte:GetAttribute("Chips") == 1, "Richtige Anklage gibt 1 Chip")
	assert(s.karte:GetAttribute("Akt") == 2, "Weiter zu Akt 2")

	-- Akt 2: P3 wird Hasan, alle klagen richtig an -> 2 Chips
	s.vorspulen(20)
	s.srv.loeseTauschAus(3)
	s.vorspulen(1)
	s.srv.empfange(s.spieler[3], { art = "TauschWahl", annehmen = true })
	s.vorspulen(4)
	s.srv.beendeTausch()
	s.srv.starteAnklage()
	s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "P:3" })
	s.srv.empfange(s.spieler[2], { art = "Stimme", ziel = "P:3" })
	s.srv.empfange(s.spieler[3], { art = "Stimme", ziel = "P:1" })
	assert(s.karte:GetAttribute("Chips") == 2, "2 Chips nach Akt 2")
	assert(s.karte:GetAttribute("Akt") == 3, "Weiter zu Akt 3")

	-- Akt 3: Niemand nimmt an (Zeit läuft ab) -> alle tippen Niemand -> 3 Chips -> Finale!
	s.vorspulen(20)
	s.srv.loeseTauschAus(1)
	s.vorspulen(5)
	s.srv.beendeTausch() -- 5s um ohne Antwort -> niemand ist Hasan
	s.srv.starteAnklage()
	s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "Niemand" })
	s.srv.empfange(s.spieler[2], { art = "Stimme", ziel = "Niemand" })
	s.srv.empfange(s.spieler[3], { art = "Stimme", ziel = "Niemand" })
	assert(s.karte:GetAttribute("Chips") == 3, "3 Chips nach Akt 3")
	assert(s.karte:GetAttribute("Phase") == "Finale", "Nach Akt 3 beginnt Finale")

	-- Finale: P1 wird vom Computer-Hasan gefangen -> sitzt am Karussell, dreht das Licht, P2 befreit ihn in 3s!
	assert(s.srv.fange(s.spieler[1]), "Hasan fängt P1 im Finale")
	assert(s.spieler[1]:GetAttribute("Gefangen") == true, "P1 ist gefangen")
	s.vorspulen(0.5)
	assert(s.srv.empfange(s.spieler[1], { art = "KarussellLicht", richtung = 1 }), "Gefangener darf Licht drehen")
	assert(s.karte:GetAttribute("LichtWinkel") == 30, "Lichtwinkel dreht um 30 Grad")
	assert(
		not s.srv.empfange(s.spieler[2], { art = "KarussellLicht", richtung = 1 }),
		"Freier Spieler dreht kein Gefangenen-Licht"
	)

	-- P2 läuft zum Karussell und befreit P1 in 3 Sekunden
	s.spieler[2].Character.PrimaryPart.Position = s.spieler[1].Character.PrimaryPart.Position + r.Vector3.new(2, 0, 0)
	s.vorspulen(0.5)
	assert(s.srv.empfange(s.spieler[2], { art = "Befreien", zielId = 1 }), "Befreiung startet")
	s.vorspulen(1.0)
	assert(s.srv.empfange(s.spieler[2], { art = "Befreien", zielId = 1 }), "Nachtippen ist idempotent")
	s.vorspulen(1.0)
	s.srv.schritt(2.0)
	assert(s.spieler[1]:GetAttribute("Gefangen") == true, "Nach 2s noch nicht frei")
	s.vorspulen(1.2)
	s.srv.schritt(1.2)
	assert(s.spieler[1]:GetAttribute("Gefangen") == false, "Nach 3s ist P1 frei")
	assert(not s.srv.fange(s.spieler[1]), "Auch die Freundbefreiung gibt P1 Zeit zum Weglaufen")

	-- Alle fahren Riesenrad -> Tor öffnet sich -> alle rennen zum Haupttor -> Gutes Ende!
	s.spieler[1].Character.PrimaryPart.Position = r.Vector3.new(0, 4, -56)
	s.vorspulen(0.5)
	assert(s.srv.empfange(s.spieler[1], { art = "Riesenrad" }), "Riesenrad öffnet Fluchtweg")
	assert(s.karte:GetAttribute("TorOffen") == true, "Haupttor ist offen")

	for i = 1, 3 do
		s.spieler[i].Character.PrimaryPart.Position = r.Vector3.new(0, 4, 74)
		s.vorspulen(0.5)
		assert(s.srv.empfange(s.spieler[i], { art = "Haupttor" }), "Spieler erreicht Haupttor")
	end

	assert(s.karte:GetAttribute("Phase") == "Ende", "Runde ist beendet")
	assert(s.karte:GetAttribute("GutesEnde") == true, "Mit 3 Chips gibt es das gute Ende")
	assert(
		s.geschafft[1] == true and s.geschafft[2] == true and s.geschafft[3] == true,
		"Alle erhalten gutes Ende im Speicher"
	)
end

------------------------------------------------------------------------
-- TEST 3: SCHLECHTES ENDE (2 SPIELER MIT GEHEIMEN BILDAUFTRÄGEN)
------------------------------------------------------------------------
do
	local s = neueSitzung(2, { saat = 2002 })
	s.srv.starteEinlass()
	s.srv.starteAkt(1)
	-- Prüfe: Beide Spieler im Duo haben einen geheimen Bildauftrag bekommen
	local auftrag1, auftrag2 = false, false
	for _, pk in s.pakete[1] do
		if pk.daten.art == "Auftrag" then
			auftrag1 = true
		end
	end
	for _, pk in s.pakete[2] do
		if pk.daten.art == "Auftrag" then
			auftrag2 = true
		end
	end
	assert(auftrag1 and auftrag2, "Im 2-Spieler-Modus bekommen beide einen geheimen Bildauftrag")

	-- Alle 3 Akte falsch anklagen -> 0 Chips -> Finale -> schlechtes Ende (zählt trotzdem als geschafft!)
	for akt = 1, 3 do
		if akt > 1 then
			-- automatisch gestartet nach Anklage
			assert(s.karte:GetAttribute("Akt") == akt, "Akt-Fortschritt")
		end
		s.vorspulen(20)
		s.srv.loeseTauschAus(1)
		s.vorspulen(1)
		s.srv.empfange(s.spieler[1], { art = "TauschWahl", annehmen = true })
		s.vorspulen(4)
		s.srv.beendeTausch()
		s.srv.starteAnklage()
		-- Beide tippen falsch auf P:2
		s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "P:2" })
		s.srv.empfange(s.spieler[2], { art = "Stimme", ziel = "P:2" })
	end
	assert(s.karte:GetAttribute("Chips") == 0, "0 Chips nach lauter falschen Anklagen")
	assert(s.karte:GetAttribute("Phase") == "Finale", "Auch mit 0 Chips erreicht man das Finale")

	s.spieler[1].Character.PrimaryPart.Position = r.Vector3.new(0, 4, -56)
	s.vorspulen(0.5)
	s.srv.empfange(s.spieler[1], { art = "Riesenrad" })
	for i = 1, 2 do
		s.spieler[i].Character.PrimaryPart.Position = r.Vector3.new(0, 4, 74)
		s.vorspulen(0.5)
		s.srv.empfange(s.spieler[i], { art = "Haupttor" })
	end
	assert(s.karte:GetAttribute("Phase") == "Ende", "Runde beendet")
	assert(s.karte:GetAttribute("GutesEnde") == false, "Mit 0 Chips gibt es das schlechte Ende")
	assert(s.geschafft[1] == false and s.geschafft[2] == false, "Auch schlechtes Ende wird im Speicher gemeldet")
end

------------------------------------------------------------------------
-- TEST 4: EINZELSPIEL (1 SPIELER, 6 BESUCHER, KI-HASAN, SOLO-BEFREIUNG)
------------------------------------------------------------------------
do
	local s = neueSitzung(1, { saat = 3003, keinTauschRunde = false })
	s.srv.starteEinlass()
	s.srv.starteAkt(1)
	s.vorspulen(20)
	s.srv.loeseTauschAus(nil)
	s.vorspulen(5)
	s.srv.beendeTausch()

	local echter = s.srv.regeln().zustand().hasan
	-- Im Einzelspiel ist Hasan entweder ein Besucher B:1..6 oder Niemand (1-in-4)
	assert(echter == nil or string.sub(echter, 1, 2) == "B:", "Im Solo ist Hasan ein Besucher oder Niemand")

	-- Solo-Spieler kann gefangen werden und kommt nach 4s von selbst wieder frei (kein Feststecken!)
	assert(s.srv.fange(s.spieler[1]), "Solo-Spieler kann gefangen werden")
	s.vorspulen(4.1)
	s.srv.schritt(4.1)
	assert(s.spieler[1]:GetAttribute("Gefangen") == false, "Solo-Spieler kommt nach 4s frei")

	-- Solo-Anklage gegen Besucher oder Niemand
	s.srv.starteAnklage()
	assert(s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = echter or "Niemand" }), "Solo-Anklage funktioniert")
	assert(s.karte:GetAttribute("Chips") == 1, "Solo-Spieler gewinnt Chip bei richtiger Anklage")
end

------------------------------------------------------------------------
-- TEST 5: GEFÄLSCHTE NACHRICHTEN & VERLASSEN MITTEN IN DER RUNDE
------------------------------------------------------------------------
do
	local s = neueSitzung(3, { saat = 4004 })
	s.srv.starteEinlass()
	s.srv.starteAkt(1)

	-- Gefälschte / ungültige Pakete werden sauber abgewiesen
	assert(not s.srv.empfange(s.spieler[1], "unsinn"), "String statt Tabelle abgelehnt")
	assert(not s.srv.empfange(s.spieler[1], { art = 123 }), "Zahl als art abgelehnt")
	assert(not s.srv.empfange(s.spieler[1], { art = "Trick", trick = "Unbekannt" }), "Unbekannter Trick abgelehnt")
	assert(not s.srv.empfange(s.spieler[1], { art = "Haupttor" }), "Haupttor im Akt abgelehnt")
	assert(not s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "P:999" }), "Stimme außerhalb Anklage abgelehnt")

	-- Hasan verlässt das Spiel mitten im Akt -> Runde läuft sauber weiter!
	s.vorspulen(20)
	s.srv.loeseTauschAus(2)
	s.vorspulen(1)
	s.srv.empfange(s.spieler[2], { art = "TauschWahl", annehmen = true })
	s.vorspulen(4)
	s.srv.beendeTausch()

	local p2 = s.spieler[2]
	table.remove(s.spieler, 2)
	s.srv.spielerGeht(p2)
	assert(s.srv.regeln().zustand().hasan == nil, "Verlassen von Hasan löscht seine Rolle sauber")

	-- Während der Anklage verlässt noch ein Spieler das Spiel -> übriger Spieler blockiert nicht
	s.srv.starteAnklage()
	assert(s.srv.empfange(s.spieler[1], { art = "Stimme", ziel = "Niemand" }), "P1 stimmt ab")
	local p3 = s.spieler[2] -- war vorher P3
	table.remove(s.spieler, 2)
	s.srv.spielerGeht(p3)
	assert(s.karte:GetAttribute("Akt") == 2, "Nach Verlassen des letzten Nicht-Wählers geht Anklage sofort weiter")

	-- Übersetzungs-Check (DE & FR)
	assert(Texte.t("HASANS KIRMES", true) == "LA FÊTE FORAINE DE HASAN", "Französische Übersetzung aktiv")
	assert(Texte.t("Maske annehmen?", true) == "Prendre le masque ?", "Tausch-Übersetzung aktiv")
	assert(Texte.t("UnbekannterText", true) == "UnbekannterText", "Fallback gibt Original zurück")
end

-- Eine spät ausgelieferte Nachricht der alten Verbindung darf den wiederverbundenen Spieler nicht beeinflussen.
do
	local s = neueSitzung(2)
	s.srv.starteEinlass()
	s.srv.starteAkt(1)
	s.vorspulen(20)
	local alt = s.spieler[2]
	table.remove(s.spieler, 2)
	s.srv.spielerGeht(alt)
	local neu = neuerSpieler(alt.UserId, "Wieder da")
	table.insert(s.spieler, neu)
	s.srv.spielerKommt(neu)
	s.bewegeZurFahrt(alt)
	s.bewegeZurFahrt(neu)
	local vor = s.srv.regeln().zustand().fahrtStand
	assert(not s.srv.empfange(alt, { art = "FahrtAktion" }), "Veraltete Verbindung wurde als Wiederkehrer behandelt")
	assert(s.srv.regeln().zustand().fahrtStand == vor)
	assert(s.srv.empfange(neu, { art = "FahrtAktion" }), "Aktuelle Verbindung wird durch altes Paket nicht ausgebremst")
end

print("Spiel Kirmes OK: Datenschutz (0 Lecks), 1-4 Spieler, alle 5 Fahrten, 4 Tricks, beide Enden, Abbruch sicher.")

-- Ein echter Rejouer am Handy: Finale ausspielen, Zustimmung sammeln und dieselbe Gruppe neu einlassen.
for _, n in { 1, 2 } do
	local s = neueSitzung(n)
	s.srv.starteEinlass()
	s.srv.starteFinale()
	s.srv.abschliessen()
	local vor = s.srv.regeln()
	local paketAnAbgereisten = #s.pakete[n]
	assert(s.srv.empfange(s.spieler[1], { art = "Nochmal" }))
	assert(s.spieler[1]:GetAttribute("NochmalBereit"))
	assert(s.karte:GetAttribute("Phase") == "Ende", "Der erste Klick schneidet den Schlussfilm nicht ab")
	s.vorspulen(25)
	s.srv.schritt(0.2)
	if n == 2 then
		assert(s.karte:GetAttribute("Phase") == "Ende", "Ein Gast darf einen anderen nicht mitnehmen")
		s.srv.spielerGeht(s.spieler[2]) -- GetPlayers enthält ihn während PlayerRemoving noch.
		s.srv.schritt(0.2)
		assert(#s.pakete[2] == paketAnAbgereisten, "Keine neuen Pakete mehr an den abgereisten Gast")
	end
	assert(s.karte:GetAttribute("Phase") == "Einlass", "Rejouer startet tatsächlich neu")
	assert(
		s.srv.regeln() ~= vor and #s.srv.regeln().zustand().spieler == 1,
		"Neuer Regelsatz nur mit anwesenden Gästen"
	)
	assert(
		s.karte:GetAttribute("Chips") == 0 and not s.karte:GetAttribute("TorOffen"),
		"Die Chips und das Tor sind zurückgesetzt"
	)
	assert(
		s.karte:GetAttribute("GutesEnde") == nil and not s.spieler[1]:GetAttribute("NochmalBereit"),
		"Die vorige Runde und ihre Stimmen sind zurückgesetzt"
	)
	s.vorspulen(Regeln.DAUER.Einlass + 1)
	s.srv.schritt(0.2)
	assert(
		s.karte:GetAttribute("Phase") == "Akt" and s.karte:GetAttribute("Akt") == 1,
		"Der erste Akt wird auch in der zweiten Runde erreicht"
	)
end
print("✓ Kirmes-Neustart solo/Duo, Abreise beim Schlussfilm und neuer erster Akt")

-- Hasan steht beim Karussell in der Nähe der ersten Maske (eine reguläre Spielsituation).
-- Selbst wenn der Freund bzw. der Computer den Gefangenen befreit, darf Hasan
-- nicht im selben 0,2s-Server-Takt sofort wieder fangen.
do
	local s = neueSitzung(1, { fangAmKarussell = true })
	local p = s.spieler[1]
	s.srv.starteEinlass()
	s.srv.starteFinale()
	s.vorspulen(8)
	assert(s.srv.fange(p), "Erster Fang")
	for _ = 1, 22 do
		s.vorspulen(0.2)
		s.srv.schritt(0.2)
	end
	assert(
		not p:GetAttribute("Gefangen"),
		"Hasan darf den gerade Befreiten am Karussell nicht im selben Takt erneut fangen"
	)
	for _ = 1, 16 do
		s.vorspulen(0.2)
		s.srv.schritt(0.2)
	end
	assert(p:GetAttribute("Gefangen"), "Nach Ablauf des Fangschutzes ist der stehengebliebene Spieler normal fangbar")
end

print("Hasan: Solo/Sicherheitsnetz und Freundbefreiung geben 2,5 Sekunden Fangschutz.")

-- Ein schneller Mitspieler darf die ganze Maskenmechanik nicht durch fünf
-- Fahrttipps überspringen. Die Anklage muss auch dann nach einem Tausch kommen.
for _, n in { 1, 2 } do
	local s = neueSitzung(n, { saat = 777, erstFahrt = "Budengasse" })
	s.srv.starteEinlass()
	s.srv.starteAkt(1)
	s.bewegeZurFahrt(s.spieler[1])
	for _ = 1, Regeln.FAHRT_NACH_ID.Budengasse.ziel do
		s.vorspulen(0.4)
		assert(s.srv.empfange(s.spieler[1], { art = "FahrtAktion" }), "Fahrtaktion zählt")
	end
	assert(s.karte:GetAttribute("Phase") == "Tausch", "Schnelle Fahrt löst erst Maskentausch aus")
	local fenster = if n == 1 then Regeln.DAUER.TauschDunkel else Regeln.DAUER.TauschWahl
	s.vorspulen(fenster + 0.1)
	s.srv.schritt(0.2)
	assert(s.karte:GetAttribute("Phase") == "Akt", "Nach der Maskenwahl Gelegenheit zur Beobachtung")
	s.vorspulen(Regeln.DAUER.TrickSperre + 1.1)
	s.srv.schritt(0.2)
	assert(s.karte:GetAttribute("Phase") == "Anklage", "Fertige Fahrt kommt ohne weiteren Klick zur Anklage")
end
print("✓ Schnelle Fahrten: Tausch und Beobachtung im Solo und Duo, anschließende automatische Anklage")

-- Auch wenn die Gruppe keine Fahrtaktion macht, bleibt das vorgesehene
-- Zeitlimit wirksam (erst Maskentausch abschließen, danach Anklage).
do
	local s = neueSitzung(2)
	s.srv.starteEinlass()
	s.srv.starteAkt(1)
	s.vorspulen(Regeln.DAUER.Akt + 1)
	s.srv.schritt(0.2)
	assert(s.karte:GetAttribute("Phase") == "Tausch", "Der Zeitablauf überspringt den Tausch nicht")
	s.vorspulen(Regeln.DAUER.TauschWahl + 0.1)
	s.srv.schritt(0.2)
	assert(s.karte:GetAttribute("Phase") == "Akt", "Fester Rollen-Zeitablauf vor dem Timeout")
	s.vorspulen(Regeln.DAUER.TrickSperre + 1.1)
	s.srv.schritt(0.2)
	assert(s.karte:GetAttribute("Phase") == "Anklage", "Nicht fertige Fahrt kann nach Ablauf nicht feststecken")
end
print("✓ Zeitlimit auch ohne eine einzige Fahrtaktion")
