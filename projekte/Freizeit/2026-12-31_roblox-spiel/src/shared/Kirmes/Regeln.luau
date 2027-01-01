-- Reine Spielregeln für Nacht 2 „Hasans Kirmes“ (ohne Roblox-Dienste, direkt in Lune prüfbar).
-- Ablauf aus plan-kirmes.md: Einlass -> Akt 1..3 (Fahrt + Tausch + Anklage) -> Finale (Riesenrad -> Haupttor).
-- Datenschutz: Wer Hasan ist, steht nur im privaten Server-Zustand und nie in öffentlichen Feldern.
local M = {}

M.DAUER = {
	Einlass = 60,
	Akt = 180,
	TauschDunkel = 2,
	TauschWahl = 5,
	Anklage = 25,
	TrickSperre = 8,
	LichtAus = 5,
	Befreien = 3,
	SoloBefreien = 4,
	FinaleMax = 210,
	Nachrunde = 12,
}

M.AKTE = 3
M.TRICKS_JE_AKT = 2
M.CHIPS_GUTES_ENDE = 2
M.SOLO_BESUCHER = 6

M.FAHRTEN = {
	{
		id = "Budengasse",
		ziel = 5,
		aufgabe = "Blinzelnde Masken treffen",
		symbol = "M",
		ort = { 57, 4, 40 },
		stoerung = "falsche Maske",
	},
	{
		id = "Geisterbahn",
		ziel = 4,
		aufgabe = "Wagen schieben & Weichen stellen",
		symbol = "G",
		ort = { -64, 4, -10 },
		stoerung = "falsche Weiche",
	},
	{
		id = "Riesenrad",
		ziel = 4,
		aufgabe = "Weg von oben zeigen",
		symbol = "R",
		ort = { 0, 4, -56 },
		stoerung = "falscher Weg",
	},
	{
		id = "Spiegelkabinett",
		ziel = 3,
		aufgabe = "Anderen Spiegel finden",
		symbol = "S",
		ort = { 64, 4, -14 },
		stoerung = "Spiegel gedreht",
	},
	{
		id = "Autoscooter",
		ziel = 5,
		aufgabe = "Lampen der Reihe nach anfahren",
		symbol = "A",
		ort = { -57, 4, 46 },
		stoerung = "gerammt",
	},
}

M.FAHRT_NACH_ID = {}
for _, fahrt in M.FAHRTEN do
	M.FAHRT_NACH_ID[fahrt.id] = fahrt
end

M.TRICKS = {
	LichtAus = {
		name = "Licht aus",
		spur = "Konfetti am Boden",
		dauer = 5,
		abzug = 0,
	},
	Pappfigur = {
		name = "Pappfigur",
		spur = "Schleifspur",
		dauer = 0,
		abzug = 0,
	},
	FalscherRuf = {
		name = "Falscher Ruf",
		spur = "Flackernder Name",
		dauer = 4,
		abzug = 0,
	},
	Abkuerzung = {
		name = "Abkürzung",
		spur = "Schwingender Vorhang",
		dauer = 0,
		abzug = 0,
	},
}

M.TRICK_REIHE = { "LichtAus", "Pappfigur", "FalscherRuf", "Abkuerzung" }

M.HINWEISE = {
	"Achte auf die blinzelnden Augen.",
	"Im Dunkeln verliert jemand Konfetti.",
	"Die Ränge klatschen nicht ohne Grund.",
	"Ein Vorhang schwingt noch nach.",
	"Manchmal ist wirklich niemand Hasan.",
}

M.AUFTRAEGE_DUO = {
	{ id = "Karussell", text = "Stell dich kurz ans Karussell", ort = { 0, 4, 18 }, symbol = "K" },
	{ id = "Spiegel", text = "Schau kurz in einen Spiegel", ort = { 44, 4, -14 }, symbol = "S" },
	{ id = "Kasse", text = "Klopf ans Kassenhaus", ort = { -16, 4, 58 }, symbol = "C" },
	{ id = "Pappfigur", text = "Wink einer Pappfigur", ort = { 24, 4, 24 }, symbol = "P" },
	{ id = "Zelt", text = "Steh kurz vor dem Zelt", ort = { 58, 4, -46 }, symbol = "Z" },
}

-- Schwierigkeitsanpassung für Finale-Tempo und Fangreichweite (wie in Schwierigkeit.luau)
M.STUFEN = {
	Leicht = { hasanTempo = 12.5, fangWeite = 5.0, vorwarnung = 2.0 },
	Mittel = { hasanTempo = 14.0, fangWeite = 5.5, vorwarnung = 1.6 },
	Schwer = { hasanTempo = 15.5, fangWeite = 6.0, vorwarnung = 1.2 },
}

function M.stufe(name: string?)
	if name and M.STUFEN[name] then
		return M.STUFEN[name]
	end
	return M.STUFEN.Leicht
end

-- Deterministischer einfacher Zufallsgenerator, damit Tests reproduzierbar bleiben.
function M.zufall(saat: number)
	local z = math.floor(math.abs(saat)) % 2147483647
	if z == 0 then
		z = 1234567
	end
	return function(minWert: number, maxWert: number): number
		z = (z * 48271) % 2147483647
		local spanne = maxWert - minWert + 1
		return minWert + (z % spanne)
	end
end

-- Wählt 3 unterschiedliche Fahrten für die 3 Akte.
-- Wenn erstFahrt gesetzt ist (z. B. Prototyp "Budengasse"), beginnt Akt 1 damit.
function M.waehleFahrten(saat: number, erstFahrt: string?): { string }
	local rand = M.zufall(saat)
	local pool = {}
	for _, fahrt in M.FAHRTEN do
		if fahrt.id ~= erstFahrt then
			table.insert(pool, fahrt.id)
		end
	end
	for i = #pool, 2, -1 do
		local j = rand(1, i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	local ergebnis = {}
	if erstFahrt and M.FAHRT_NACH_ID[erstFahrt] then
		table.insert(ergebnis, erstFahrt)
	end
	for _, id in pool do
		if #ergebnis >= M.AKTE then
			break
		end
		table.insert(ergebnis, id)
	end
	return ergebnis
end

-- Fester 8-Zeichen-Code (immer exakt gleich lang für Datenschutz beim Tausch).
function M.festerCode(zahl: number): string
	local v = math.floor(math.abs(zahl)) % 0xFFFFFFFF
	return string.format("%08x", v)
end

-- Baut die Tausch-Nachricht für genau einen Spieler.
-- WICHTIG: Jede Nachricht hat exakt dieselben Felder, Typen und Stringlängen,
-- egal ob der Empfänger getauscht wird (istZiel = true) oder im Dunkeln bleibt (false).
function M.tauschPaket(zeit: number, akt: number, los: number, istZiel: boolean, wahlIndex: number, codeZahl: number)
	return {
		art = "Tausch",
		zeit = zeit,
		akt = akt,
		los = los,
		rolle = istZiel and 1 or 0,
		wahl = istZiel and wahlIndex or 0,
		dauer = M.DAUER.TauschWahl,
		token = M.festerCode(codeZahl),
	}
end

-- Baut die synchrone Abschluss-Nachricht nach dem 5-Sekunden-Tauschfenster.
-- Wieder exakt identische Größe und Feldstruktur für alle Spieler.
function M.tauschEndePaket(zeit: number, akt: number, istHasan: boolean, tricks: number)
	return {
		art = "TauschEnde",
		zeit = zeit,
		akt = akt,
		status = istHasan and 1 or 0,
		tricks = istHasan and tricks or 0,
	}
end

-- Baut das geheime Bildauftrag-Paket für den 2-Spieler-Modus (gleiche Struktur für beide).
function M.auftragPaket(zeit: number, akt: number, auftragIndex: number, vonHasan: boolean)
	local a = M.AUFTRAEGE_DUO[((auftragIndex - 1) % #M.AUFTRAEGE_DUO) + 1]
	return {
		art = "Auftrag",
		zeit = zeit,
		akt = akt,
		id = a.id,
		symbol = a.symbol,
		hinweis = vonHasan and 1 or 0,
	}
end

-- Verteilt Wahrsagerin-Hinweise an eine Liste von Spieler-IDs: genau 1 Hinweis ist falsch.
function M.wahrsagerinHinweise(spielerIds: { number }, aktFahrt: string, saat: number)
	local rand = M.zufall(saat + 97)
	local n = #spielerIds
	if n == 0 then
		return {}
	end
	local falscherIndex = rand(1, n)
	local ergebnis = {}
	for i, id in spielerIds do
		local istFalsch = (i == falscherIndex)
		local textIndex = ((i + rand(0, #M.HINWEISE - 1) - 1) % #M.HINWEISE) + 1
		ergebnis[id] = {
			fahrt = aktFahrt,
			text = M.HINWEISE[textIndex],
			wahr = not istFalsch,
		}
	end
	return ergebnis
end

-- Wertet die geheimen Anklage-Stimmen aus.
-- stimmen: { [spielerId] = zielSchluessel ("Niemand" | "P:<id>" | "B:<1..6>") }
-- Gibt gewaehlt, stimmenZahl, richtig zurück.
function M.werteAnklage(stimmen: { [number]: string }, echterHasan: string?)
	local zaehler: { [string]: number } = {}
	local reihe: { string } = {}
	for _, ziel in stimmen do
		if type(ziel) == "string" and ziel ~= "" then
			if not zaehler[ziel] then
				zaehler[ziel] = 0
				table.insert(reihe, ziel)
			end
			zaehler[ziel] += 1
		end
	end
	table.sort(reihe)
	local gewaehlt = "Niemand"
	local beste = 0
	local gleichstand = false
	for _, ziel in reihe do
		local c = zaehler[ziel]
		if c > beste then
			beste = c
			gewaehlt = ziel
			gleichstand = false
		elseif c == beste and c > 0 then
			gleichstand = true
		end
	end
	if gleichstand or beste == 0 then
		gewaehlt = "Niemand"
	end
	local erwartet = echterHasan or "Niemand"
	local richtig = (gewaehlt == erwartet)
	return gewaehlt, beste, richtig
end

function M.istGutesEnde(chips: number): boolean
	return chips >= M.CHIPS_GUTES_ENDE
end

-- Reine Zustandsmaschine einer kompletten Kirmes-Runde (1 bis 4 Spieler).
-- Der Server treibt sie über Methoden an und prüft alle Spielerwünsche hierüber.
function M.neu(optionen: { saat: number?, stufe: string?, erstFahrt: string?, keinTauschRunde: boolean? }?)
	local opt = optionen or {}
	local saat = opt.saat or 101
	local rand = M.zufall(saat)
	local fahrten = M.waehleFahrten(saat + 13, opt.erstFahrt)
	local keinTauschWurf = rand(1, 4)
	local keinTauschZufallAkt = rand(1, M.AKTE)

	local s = {
		saat = saat,
		stufe = opt.stufe or "Leicht",
		phase = "Einlass", -- Einlass | Akt | Tausch | Anklage | Finale | Ende
		akt = 0,
		fahrten = fahrten,
		fahrtId = nil :: string?,
		fahrtZiel = 0,
		fahrtStand = 0,
		fahrtStoerungen = 0,
		chips = 0,
		gutesEnde = nil :: boolean?,
		-- Spieler-Liste (stabile Reihenfolge nach ID)
		spieler = {} :: { number },
		spielerAktiv = {} :: { [number]: boolean },
		-- Privater Tausch-Zustand (NIE öffentlich senden!)
		tauschKandidat = nil :: string?, -- "P:<id>" oder "B:<1..6>" oder nil (niemand)
		tauschAngeboten = nil :: number?, -- Spieler-ID, die 5s wählen darf
		tauschEntschieden = false,
		hasan = nil :: string?, -- "P:<id>" oder "B:<1..6>" oder nil
		hasanSpielerId = nil :: number?, -- nur gesetzt, wenn ein Mensch Hasan angenommen hat
		tricksUebrig = 0,
		letzterTrick = -999,
		klatschOhneGrund = false,
		-- Solo-Besucher (1..6)
		besucher = {} :: { { id: string, name: string, ort: number, fehler: number } },
		-- Anklage
		stimmen = {} :: { [number]: string },
		-- Finale & Gefangene am Karussell
		riesenradErreicht = false,
		torOffen = false,
		gefangene = {} :: {
			[number]: { seit: number, platz: number, lichtWinkel: number, retter: number?, rettungSeit: number? },
		},
		entkommen = {} :: { [number]: boolean },
		-- Zähler für 1-in-4-Runden ohne Tausch
		keinTauschAkt = if opt.keinTauschRunde then 1 elseif keinTauschWurf == 1 then keinTauschZufallAkt else 0,
	}

	for i = 1, M.SOLO_BESUCHER do
		table.insert(s.besucher, {
			id = "B:" .. tostring(i),
			name = "Besucher " .. tostring(i),
			ort = i,
			fehler = 0,
		})
	end

	local api = {}

	function api.zustand()
		return s
	end

	function api.spielerSchluessel(id: number): string
		return "P:" .. tostring(id)
	end

	function api.spielerDazu(id: number)
		if s.spielerAktiv[id] then
			return
		end
		s.spielerAktiv[id] = true
		table.insert(s.spieler, id)
		table.sort(s.spieler)
	end

	function api.spielerWeg(id: number)
		if not s.spielerAktiv[id] then
			return
		end
		s.spielerAktiv[id] = nil
		for i, sid in s.spieler do
			if sid == id then
				table.remove(s.spieler, i)
				break
			end
		end
		s.stimmen[id] = nil
		s.gefangene[id] = nil
		s.entkommen[id] = nil
		-- Wenn der aktuelle Hasan oder Tausch-Kandidat geht, bleibt die Runde ungestört spielbar
		if s.hasanSpielerId == id then
			s.hasanSpielerId = nil
			s.hasan = nil
			s.tricksUebrig = 0
		end
		if s.tauschAngeboten == id then
			s.tauschAngeboten = nil
			s.tauschKandidat = nil
			s.tauschEntschieden = true
		end
	end

	function api.istSolo(): boolean
		return #s.spieler <= 1
	end

	function api.starteAkt(aktNr: number)
		assert(aktNr >= 1 and aktNr <= M.AKTE, "Ungültige Aktnummer")
		s.phase = "Akt"
		s.akt = aktNr
		s.fahrtId = s.fahrten[aktNr]
		local fahrt = M.FAHRT_NACH_ID[s.fahrtId :: string]
		s.fahrtZiel = fahrt.ziel
		s.fahrtStand = 0
		s.fahrtStoerungen = 0
		s.tauschKandidat = nil
		s.tauschAngeboten = nil
		s.tauschEntschieden = false
		s.hasan = nil
		s.hasanSpielerId = nil
		s.tricksUebrig = 0
		s.letzterTrick = -999
		table.clear(s.stimmen)
		return fahrt
	end

	-- Startet das 5-Sekunden-Tausch-Fenster im aktuellen Akt.
	-- Gibt für JEDEN Spieler ein exakt gleich großes Tausch-Paket zurück.
	function api.starteTausch(zeit: number, wahlSpielerId: number?)
		assert(s.phase == "Akt", "Tausch nur während eines Akts möglich")
		s.phase = "Tausch"
		s.tauschEntschieden = false
		s.tauschAngeboten = nil
		s.tauschKandidat = nil
		s.hasan = nil
		s.hasanSpielerId = nil

		-- Los immer unabhängig vom Tausch ziehen und immer 6-stellig halten
		local los = rand(100000, 999999)
		local vorzug = rand(1, math.max(1, #s.spieler))
		local soloWahl = rand(1, M.SOLO_BESUCHER)

		local keinTausch = (s.akt == s.keinTauschAkt)
		if not keinTausch then
			if api.istSolo() then
				-- Im Einzelspiel übernimmt der Computer-Hasan einen der 6 Besucher
				s.tauschKandidat = "B:" .. tostring(soloWahl)
				s.hasan = s.tauschKandidat
				s.tauschEntschieden = true
				s.tricksUebrig = M.TRICKS_JE_AKT
				s.besucher[soloWahl].fehler += 1
			elseif #s.spieler >= 2 then
				local zielId = wahlSpielerId
				if not zielId or not s.spielerAktiv[zielId] then
					zielId = s.spieler[vorzug]
				end
				s.tauschAngeboten = zielId
				s.tauschKandidat = api.spielerSchluessel(zielId)
			end
		end

		local pakete = {}
		for idx, pid in s.spieler do
			local istZiel = (s.tauschAngeboten ~= nil and pid == s.tauschAngeboten)
			local codeZahl = rand(1, 2000000000)
			pakete[pid] = M.tauschPaket(zeit, s.akt, los, istZiel, idx, codeZahl)
		end
		return pakete, los
	end

	-- Spieler beantwortet das Tausch-Angebot (nur der ausgewählte Spieler darf annehmen).
	function api.beantworteTausch(spielerId: number, annehmen: boolean): boolean
		if s.phase ~= "Tausch" then
			return false
		end
		if s.tauschEntschieden or s.tauschAngeboten ~= spielerId then
			return false
		end
		s.tauschEntschieden = true
		if annehmen == true then
			s.hasanSpielerId = spielerId
			s.hasan = api.spielerSchluessel(spielerId)
			s.tricksUebrig = M.TRICKS_JE_AKT
		else
			-- Abgelehnt: niemand wird Hasan in diesem Akt (kein Kind muss spielen)
			s.hasanSpielerId = nil
			s.hasan = nil
			s.tricksUebrig = 0
		end
		return true
	end

	-- Schließt das 5-Sekunden-Tausch-Fenster ab (bei Nicht-Antwort bleibt es bei niemandem)
	-- und baut exakt gleich große TauschEnde-Pakete für jeden Spieler.
	function api.beendeTausch(zeit: number)
		if s.phase ~= "Tausch" then
			return {}
		end
		s.tauschEntschieden = true
		s.tauschAngeboten = nil
		s.phase = "Akt"
		local pakete = {}
		for _, pid in s.spieler do
			local istHasan = (s.hasanSpielerId == pid)
			pakete[pid] = M.tauschEndePaket(zeit, s.akt, istHasan, s.tricksUebrig)
		end
		return pakete
	end

	-- Gemeinsamer Fortschritt in der aktiven Fahrt.
	function api.fahrtAktion(spielerId: number, schritt: number?): (boolean, boolean)
		if s.phase ~= "Akt" or not s.spielerAktiv[spielerId] then
			return false, false
		end
		local menge = schritt or 1
		if menge ~= 1 and menge ~= -1 then
			return false, false
		end
		-- Nur Hasan darf aktiv stören (menge == -1)
		if menge < 0 then
			if s.hasanSpielerId ~= spielerId then
				return false, false
			end
			s.fahrtStoerungen += 1
			s.fahrtStand = math.max(0, s.fahrtStand - 1)
			return true, false
		end
		s.fahrtStand = math.min(s.fahrtZiel, s.fahrtStand + 1)
		return true, s.fahrtStand >= s.fahrtZiel
	end

	-- Hasan (Mensch oder Solo-KI) spielt einen der 4 Tricks.
	-- Liefert erfolg, effektTabelle (OHNE hasanId!) zurück.
	function api.nutzeTrick(spielerId: number?, trickId: string, zeit: number, zielId: number?)
		if s.phase ~= "Akt" then
			return false, nil
		end
		if not M.TRICKS[trickId] then
			return false, nil
		end
		if s.tricksUebrig <= 0 then
			return false, nil
		end
		if zeit - s.letzterTrick < M.DAUER.TrickSperre then
			return false, nil
		end
		-- Berechtigungsprüfung: entweder der echte menschliche Hasan ODER Solo-KI (spielerId == nil)
		if spielerId ~= nil then
			if s.hasanSpielerId ~= spielerId then
				return false, nil
			end
		else
			if not api.istSolo() or s.hasan == nil then
				return false, nil
			end
		end

		s.tricksUebrig -= 1
		s.letzterTrick = zeit
		s.fahrtStoerungen += 1

		-- Zielspieler bei FalscherRuf (darf nie Hasan selbst verraten)
		local scheinZiel = nil
		if trickId == "FalscherRuf" and #s.spieler > 0 then
			if zielId and s.spielerAktiv[zielId] and zielId ~= spielerId then
				scheinZiel = zielId
			else
				for _, pid in s.spieler do
					if pid ~= spielerId then
						scheinZiel = pid
						break
					end
				end
				scheinZiel = scheinZiel or s.spieler[1]
			end
		end

		local trickInfo = M.TRICKS[trickId]
		-- WICHTIG: Kein Spielername / keine Hasan-ID im öffentlichen Effekt!
		return true,
			{
				art = "TrickEffekt",
				trick = trickId,
				spur = trickInfo.spur,
				dauer = trickInfo.dauer,
				klatschen = true,
				scheinZiel = scheinZiel,
			}
	end

	-- Einmal pro Runde dürfen die Pappfiguren ohne Grund klatschen.
	function api.klatschOhneGrund(): boolean
		if s.phase ~= "Akt" or s.klatschOhneGrund then
			return false
		end
		s.klatschOhneGrund = true
		return true
	end

	-- Eröffnet die Anklage im Zirkuszelt.
	function api.starteAnklage()
		s.phase = "Anklage"
		table.clear(s.stimmen)
		-- Liste der zulässigen Wahlziele
		local ziele = { "Niemand" }
		if api.istSolo() then
			for _, b in s.besucher do
				table.insert(ziele, b.id)
			end
		else
			for _, pid in s.spieler do
				table.insert(ziele, api.spielerSchluessel(pid))
			end
		end
		return ziele
	end

	function api.gueltigesAnklageZiel(ziel: string): boolean
		if ziel == "Niemand" then
			return true
		end
		if api.istSolo() then
			for _, b in s.besucher do
				if b.id == ziel then
					return true
				end
			end
			return false
		end
		for _, pid in s.spieler do
			if api.spielerSchluessel(pid) == ziel then
				return true
			end
		end
		return false
	end

	function api.stimmeAb(spielerId: number, ziel: string): (boolean, boolean)
		if s.phase ~= "Anklage" then
			return false, false
		end
		if not s.spielerAktiv[spielerId] or s.stimmen[spielerId] ~= nil then
			return false, false
		end
		if type(ziel) ~= "string" or not api.gueltigesAnklageZiel(ziel) then
			return false, false
		end
		s.stimmen[spielerId] = ziel
		local alle = true
		for _, pid in s.spieler do
			if s.stimmen[pid] == nil then
				alle = false
				break
			end
		end
		return true, alle
	end

	function api.werteAnklageAus()
		assert(s.phase == "Anklage", "Auswertung nur in Phase Anklage")
		local gewaehlt, anzahl, richtig = M.werteAnklage(s.stimmen, s.hasan)
		local fahrtGeschafft = s.fahrtStand >= s.fahrtZiel
		local chipAenderung = 0
		if richtig then
			-- Richtig entlarvt: Gruppe bekommt den Chip, auch wenn die Fahrt gestört war
			s.chips = math.min(M.AKTE, s.chips + 1)
			chipAenderung = 1
		else
			-- Falsch: wenn die Fahrt geschafft war, heben sich +1 und -1 auf; sonst -1
			if fahrtGeschafft then
				chipAenderung = 0
			else
				local vorher = s.chips
				s.chips = math.max(0, s.chips - 1)
				chipAenderung = s.chips - vorher
			end
		end
		local warHasan = s.hasan
		-- Danach ist der Getauschte wieder er selbst
		s.hasan = nil
		s.hasanSpielerId = nil
		s.tricksUebrig = 0
		return {
			gewaehlt = gewaehlt,
			stimmen = anzahl,
			richtig = richtig,
			warHasan = warHasan or "Niemand",
			chips = s.chips,
			chipAenderung = chipAenderung,
		}
	end

	-- Startet das Finale: Ab hier spielen alle zusammen gegen den Computer-Hasan.
	function api.starteFinale()
		s.phase = "Finale"
		s.hasan = nil
		s.hasanSpielerId = nil
		s.tricksUebrig = 0
		s.riesenradErreicht = false
		s.torOffen = false
		table.clear(s.gefangene)
		table.clear(s.entkommen)
	end

	function api.riesenradFahren(spielerId: number): boolean
		if s.phase ~= "Finale" or not s.spielerAktiv[spielerId] or s.gefangene[spielerId] then
			return false
		end
		s.riesenradErreicht = true
		s.torOffen = true
		return true
	end

	-- Computer-Hasan fängt einen Spieler (nur im Finale oder im Einzelspiel).
	function api.fangeSpieler(spielerId: number, zeit: number): boolean
		if s.phase ~= "Finale" and not (api.istSolo() and s.phase == "Akt") then
			return false
		end
		if not s.spielerAktiv[spielerId] or s.gefangene[spielerId] or s.entkommen[spielerId] then
			return false
		end
		local belegt = {}
		for _, g in s.gefangene do
			belegt[g.platz] = true
		end
		local platz = 1
		for i = 1, 4 do
			if not belegt[i] then
				platz = i
				break
			end
		end
		s.gefangene[spielerId] = {
			seit = zeit,
			platz = platz,
			lichtWinkel = 0,
			retter = nil,
			rettungSeit = nil,
		}
		-- Sicherheitsnetz: Wenn ALLE Spieler gleichzeitig gefangen sind (kein Softlock, man kann immer entkommen),
		-- hält das Karussell kurz an und lässt alle nach kurzem Chip-Verlust (im Solo ohne Softlock) wieder frei.
		return true
	end

	-- Gefangener am Karussell steuert das Karussell-Licht, um Freunden den Weg zu zeigen.
	function api.dreheKarussellLicht(spielerId: number, richtung: number): (boolean, number?)
		local g = s.gefangene[spielerId]
		if not g then
			return false, nil
		end
		if richtung ~= -1 and richtung ~= 1 then
			return false, nil
		end
		g.lichtWinkel = (g.lichtWinkel + richtung * 30) % 360
		return true, g.lichtWinkel
	end

	-- Ein Freund befreit den Gefangenen in 3 Sekunden (oder Selbstbefreiung im Einzelspiel / wenn alle gefangen sind).
	function api.starteBefreien(retterId: number, zielId: number, zeit: number): boolean
		local g = s.gefangene[zielId]
		if not g or not s.spielerAktiv[retterId] or retterId == zielId or s.gefangene[retterId] then
			return false
		end
		if g.retter and s.spielerAktiv[g.retter] and not s.gefangene[g.retter] and not s.entkommen[g.retter] then
			return g.retter == retterId -- erneutes Tippen startet dieselben drei Sekunden nicht von vorn
		end
		if s.entkommen[retterId] then
			return false
		end
		g.retter = retterId
		g.rettungSeit = zeit
		return true
	end

	function api.pruefeBefreien(zeit: number): { number }
		local befreit = {}
		local alleGefangen = #s.spieler > 0
		for _, pid in s.spieler do
			if not s.gefangene[pid] and not s.entkommen[pid] then
				alleGefangen = false
				break
			end
		end
		for pid, g in s.gefangene do
			if g.retter and s.spielerAktiv[g.retter] and not s.gefangene[g.retter] then
				if zeit - (g.rettungSeit or zeit) >= M.DAUER.Befreien then
					table.insert(befreit, pid)
				end
			elseif (api.istSolo() or alleGefangen) and zeit - g.seit >= M.DAUER.SoloBefreien then
				-- Im Einzelspiel oder wenn alle gleichzeitig sitzen: Karussell bremst ab, damit niemand feststeckt
				table.insert(befreit, pid)
			end
		end
		for _, pid in befreit do
			s.gefangene[pid] = nil
		end
		return befreit
	end

	-- Spieler erreicht im Finale das Haupttor (nachdem das Riesenrad erreicht wurde).
	function api.erreicheHaupttor(spielerId: number): (boolean, boolean)
		if s.phase ~= "Finale" or not s.torOffen then
			return false, false
		end
		if not s.spielerAktiv[spielerId] or s.gefangene[spielerId] then
			return false, false
		end
		s.entkommen[spielerId] = true
		-- Sobald mindestens ein Spieler durch das Haupttor ist und niemand mehr aktiv draußen ist (oder alle durch sind), endet die Runde
		local alleDurch = true
		for _, pid in s.spieler do
			if not s.entkommen[pid] then
				alleDurch = false
				break
			end
		end
		if alleDurch then
			api.beendeRunde()
			return true, true
		end
		return true, false
	end

	function api.beendeRunde(): boolean
		s.phase = "Ende"
		s.gutesEnde = M.istGutesEnde(s.chips)
		return s.gutesEnde :: boolean
	end

	return api
end

return M
