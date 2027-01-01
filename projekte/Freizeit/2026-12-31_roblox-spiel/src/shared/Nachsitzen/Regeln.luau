-- Reine Spielregeln für Nacht 3 „Roans Nachsitzen“ (ohne Roblox-Dienste, direkt in Lune prüfbar).
-- Ablauf aus plan-nachsitzen.md:
-- 4 Schulstunden (Kunst -> Pause -> Mathe -> Pause -> Musik -> Pause -> Sport) + Gesichtsende an der Tafel.
-- 7 malbare Formen, Kreide (0..6, Pflichttafel-Rest), Zwei Welten (Schule & Kreidewelt),
-- 1 Durchsage je Stunde, Roan (Wegwischen mit 2s Warnung, Falsche Türen, Rotstift + Schwamm).
local M = {}

M.DAUER = {
	Pause = 40,
	Tuer = 40,
	Sonne = 30,
	Auge = 5,
	Strichmann = 20,
	MusikUmriss = 2,
	WischWarnung = 2,
	Befreien = 3,
	SoloBefreien = 4,
	MalSperre = 1.0, -- höchstens 1 Zeichnung pro Sekunde
	Durchsage = 14,
}

M.KREIDE_MAX = 6
M.SPORT_FELDER = 36

-- Alle 7 Formen mit Kreidekosten und Wirkung aus plan-nachsitzen.md
M.FORMEN = {
	Tuer = { kreide = 3, dauer = 40 },
	Sonne = { kreide = 1, dauer = 30 },
	Leiter = { kreide = 2, dauer = 0 },
	Bruecke = { kreide = 2, dauer = 0 },
	Schluessel = { kreide = 2, dauer = 0 },
	Auge = { kreide = 1, dauer = 5 },
	Strichmann = { kreide = 2, dauer = 20 },
}

M.STUNDEN = {
	{
		nr = 1,
		id = "Kunst",
		titel = "KUNST",
		ort = "Klassenzimmer 1a",
		aufgabe = "Male Sonne, Tür und Strichmännchen",
		durchsage = "Nicht rennen!",
		pflicht = { "Sonne", "Tuer", "Strichmann" },
	},
	{
		nr = 2,
		id = "Mathe",
		titel = "MATHE",
		ort = "Flur oben",
		aufgabe = "Finde den Fehler im Flur und male richtig",
		durchsage = "Alle auf einen Stuhl!",
		runden = 3,
		fehler = {
			{ ding = "Uhr", loesung = "Sonne" },
			{ ding = "Tafelzahl", loesung = "Auge" },
			{ ding = "Schloss", loesung = "Schluessel" },
		},
	},
	{
		nr = 3,
		id = "Musik",
		titel = "MUSIK",
		ort = "Musikraum",
		aufgabe = "Folge den Tönen im Dunkeln",
		durchsage = "Licht aus!",
		toeneZiel = 3,
	},
	{
		nr = 4,
		id = "Sport",
		titel = "SPORT",
		ort = "Turnhalle",
		aufgabe = "Male Brücken bis zum Notausgang",
		durchsage = "Nicht rennen!",
		brueckenZiel = 3,
	},
}

M.STUFEN = {
	Leicht = { roanTempo = 12.0, fangWeite = 5.0, wischPause = 28 },
	Mittel = { roanTempo = 13.8, fangWeite = 5.5, wischPause = 22 },
	Schwer = { roanTempo = 15.2, fangWeite = 6.0, wischPause = 17 },
}

function M.stufe(name: string?)
	if name and M.STUFEN[name] then
		return M.STUFEN[name]
	end
	return M.STUFEN.Leicht
end

-- Reine Zustandsmaschine einer kompletten Nachsitzen-Runde (1 bis 4 Spieler).
function M.neu(optionen: { stufe: string? }?)
	local opt = optionen or {}
	local s = {
		stufe = opt.stufe or "Leicht",
		phase = "Kunst", -- Kunst | Pause | Mathe | Musik | Sport | Gesicht | Ende
		stundeNr = 1, -- 1..4
		naechsteStunde = 2,
		pauseSeit = 0,
		gutesEnde = nil :: boolean?,
		-- Spieler
		spieler = {} :: { number },
		spielerAktiv = {} :: { [number]: boolean },
		kreide = {} :: { [number]: number },
		welt = {} :: { [number]: string }, -- "Schule" | "Kreide"
		schwamm = {} :: { [number]: boolean },
		fehlversuche = {} :: { [number]: number },
		letztesMalen = {} :: { [number]: number },
		-- Zwei Welten & Gefangene in der Kreidewelt
		gefangene = {} :: { [number]: { seit: number, retter: number?, rettungSeit: number? } },
		kreideBruecke = false,
		kreideDingDraussen = false,
		-- Gemalte Objekte in der Welt
		gemalt = {} :: {
			{
				id: number,
				form: string,
				raum: string,
				seit: number,
				ablauf: number?,
				wischSeit: number?,
				rot: boolean,
			}
		},
		naechsteMalId = 1,
		-- Roan
		roanWelt = "Schule",
		roanZiel = nil :: number?,
		roanAblenkBis = 0,
		augeBis = 0,
		roterMannAktiv = false,
		-- Durchsage (genau 1 je Stunde)
		durchsageAktiv = nil :: string?,
		durchsageBis = 0,
		durchsageGenutzt = false,
		-- Stunden-Fortschritt
		kunstErledigt = {} :: { [string]: boolean },
		matheRunde = 1,
		musikToene = 0,
		musikUmrissBis = 0,
		dunkel = false,
		sportFelder = M.SPORT_FELDER,
		sportBruecken = 0,
		sportAusgangOffen = false,
		-- Gesichtsende: Links & Rechts ("Hoch" | "Runter" | nil)
		gesichtLinks = nil :: string?,
		gesichtRechts = nil :: string?,
		gesichtVerwirrt = 0,
	}

	local api = {}

	function api.zustand()
		return s
	end

	function api.istSolo(): boolean
		return #s.spieler <= 1
	end

	function api.spielerDazu(id: number)
		if s.spielerAktiv[id] then
			return
		end
		s.spielerAktiv[id] = true
		table.insert(s.spieler, id)
		table.sort(s.spieler)
		s.kreide[id] = M.KREIDE_MAX
		s.welt[id] = "Schule"
		s.schwamm[id] = false
		s.fehlversuche[id] = 0
		s.letztesMalen[id] = -999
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
		s.gefangene[id] = nil
		s.kreide[id] = nil
		s.welt[id] = nil
		s.schwamm[id] = nil
		s.fehlversuche[id] = nil
		s.letztesMalen[id] = nil
	end

	function api.starteStunde(nr: number)
		assert(nr >= 1 and nr <= 4, "Ungültige Stundennummer")
		local info = M.STUNDEN[nr]
		s.stundeNr = nr
		s.phase = info.id
		s.durchsageAktiv = nil
		s.durchsageBis = 0
		s.durchsageGenutzt = false
		s.dunkel = (info.id == "Musik")
		if info.id == "Kunst" then
			table.clear(s.kunstErledigt)
		elseif info.id == "Mathe" then
			s.matheRunde = 1
		elseif info.id == "Musik" then
			s.musikToene = 0
			s.musikUmrissBis = 0
		elseif info.id == "Sport" then
			s.sportFelder = M.SPORT_FELDER
			s.sportBruecken = 0
			s.sportAusgangOffen = false
		end
		return info
	end

	function api.startePause(zeit: number, naechsteNr: number)
		s.phase = "Pause"
		s.pauseSeit = zeit
		s.naechsteStunde = naechsteNr
		s.dunkel = false
		s.durchsageAktiv = nil
	end

	-- Kreide aufnehmen (z. B. Heftplatz) oder mit Freund teilen
	function api.nimmKreide(spielerId: number, menge: number?): boolean
		if not s.spielerAktiv[spielerId] then
			return false
		end
		local alt = s.kreide[spielerId] or 0
		if alt >= M.KREIDE_MAX then
			return false
		end
		s.kreide[spielerId] = math.min(M.KREIDE_MAX, alt + (menge or 3))
		return true
	end

	function api.teileKreide(geberId: number, empfaengerId: number): boolean
		if not s.spielerAktiv[geberId] or not s.spielerAktiv[empfaengerId] or geberId == empfaengerId then
			return false
		end
		local hat = s.kreide[geberId] or 0
		local ziel = s.kreide[empfaengerId] or 0
		if hat < 2 or ziel >= M.KREIDE_MAX then
			return false
		end
		s.kreide[geberId] = hat - 1
		s.kreide[empfaengerId] = math.min(M.KREIDE_MAX, ziel + 1)
		return true
	end

	-- Sicherstellen, dass an einer Pflichttafel niemand ohne Kreide steckenbleibt
	function api.pflichtKreideRest(spielerId: number, mindest: number)
		if not s.spielerAktiv[spielerId] then
			return
		end
		if (s.kreide[spielerId] or 0) < mindest then
			s.kreide[spielerId] = mindest
		end
	end

	-- Malen einer erkannten Form (Server prüft Sperrzeit, Kosten, Pflichttafel-Rest)
	function api.maleForm(spielerId: number, form: string, raum: string, zeit: number)
		if not s.spielerAktiv[spielerId] then
			return false, "unbekannt"
		end
		if zeit - (s.letztesMalen[spielerId] or -999) < M.DAUER.MalSperre then
			return false, "zu_schnell"
		end
		local info = M.FORMEN[form]
		if not info then
			s.fehlversuche[spielerId] = (s.fehlversuche[spielerId] or 0) + 1
			s.letztesMalen[spielerId] = zeit
			return false, "nicht_erkannt"
		end
		-- Das Lernziel der laufenden Stunde bestimmt die Kreidereserve.
		local mathe = if s.phase == "Mathe" then M.STUNDEN[2].fehler[s.matheRunde] else nil
		local istPflichttafel = (
			s.phase == "Kunst"
			and not s.kunstErledigt[form]
			and table.find(M.STUNDEN[1].pflicht, form) ~= nil
		)
			or (mathe ~= nil and mathe.loesung == form)
			or (s.phase == "Sport" and not s.sportAusgangOffen and form == "Bruecke")
		if istPflichttafel then
			api.pflichtKreideRest(spielerId, info.kreide)
		end
		local hat = s.kreide[spielerId] or 0
		if hat < info.kreide then
			return false, "keine_kreide"
		end
		s.kreide[spielerId] = hat - info.kreide
		s.letztesMalen[spielerId] = zeit
		s.fehlversuche[spielerId] = 0

		local eintrag = {
			id = s.naechsteMalId,
			form = form,
			raum = raum,
			seit = zeit,
			ablauf = info.dauer > 0 and (zeit + info.dauer) or nil,
			wischSeit = nil,
			rot = false,
		}
		s.naechsteMalId += 1
		table.insert(s.gemalt, eintrag)

		-- Wirkungen der 7 Formen
		if form == "Bruecke" then
			s.kreideBruecke = true
		elseif form == "Auge" then
			s.augeBis = math.max(s.augeBis, zeit + M.DAUER.Auge)
		elseif form == "Strichmann" then
			s.roanAblenkBis = math.max(s.roanAblenkBis, zeit + M.DAUER.Strichmann)
		end

		-- Fortschritt in den 4 Stunden prüfen
		local stundeFertig = false
		if s.phase == "Kunst" then
			if form == "Sonne" or form == "Tuer" or form == "Strichmann" then
				s.kunstErledigt[form] = true
			end
			if s.kunstErledigt.Sonne and s.kunstErledigt.Tuer and s.kunstErledigt.Strichmann then
				stundeFertig = true
			end
		elseif s.phase == "Mathe" then
			local matheInfo = M.STUNDEN[2]
			local aufgabe = matheInfo.fehler[s.matheRunde]
			if aufgabe and form == aufgabe.loesung then
				if s.matheRunde >= matheInfo.runden then
					stundeFertig = true
				else
					s.matheRunde += 1
				end
			end
		elseif s.phase == "Sport" then
			if form == "Bruecke" then
				s.sportBruecken += 1
				if s.sportBruecken >= M.STUNDEN[4].brueckenZiel then
					s.sportAusgangOffen = true
				end
			end
		end

		return true, eintrag, stundeFertig
	end

	-- Hilfsfunktion: Braucht dieser Spieler nach >= 2 Fehlversuchen die blasse Nachfahr-Vorlage?
	function api.brauchtHilfe(spielerId: number): boolean
		return (s.fehlversuche[spielerId] or 0) >= 2
	end

	-- Musikstunde: Jeder Ton zeigt 2s lang Kreideumrisse und bringt die Musikstunde voran (lockt aber auch Roan!)
	function api.musikTon(spielerId: number, zeit: number): (boolean, boolean)
		if s.phase ~= "Musik" or not s.spielerAktiv[spielerId] then
			return false, false
		end
		s.musikUmrissBis = zeit + M.DAUER.MusikUmriss
		s.roanZiel = spielerId
		s.musikToene += 1
		local fertig = s.musikToene >= M.STUNDEN[3].toeneZiel
		return true, fertig
	end

	-- Zwei Welten: Durch eine gemalte Tür (oder falsche Roan-Tür ohne Griff) wechseln
	function api.wechsleWelt(spielerId: number, zielWelt: string?): boolean
		if not s.spielerAktiv[spielerId] or s.gefangene[spielerId] or s.phase == "Gesicht" or s.phase == "Ende" then
			return false
		end
		local neu = zielWelt or (s.welt[spielerId] == "Kreide" and "Schule" or "Kreide")
		if
			neu == s.welt[spielerId]
			or (neu == "Kreide" and s.phase == "Pause")
			or (neu ~= "Schule" and neu ~= "Kreide")
		then
			return false
		end
		s.welt[spielerId] = neu
		return true
	end

	-- Wer in der Kreidewelt ist, schiebt ein gefundenes Ding durch die Tafel hinaus
	function api.schiebeDingHinaus(spielerId: number): boolean
		if
			not s.spielerAktiv[spielerId]
			or s.gefangene[spielerId]
			or s.welt[spielerId] ~= "Kreide"
			or s.phase == "Gesicht"
			or s.phase == "Ende"
			or not s.kreideBruecke
			or s.kreideDingDraussen
		then
			return false
		end
		s.kreideDingDraussen = true
		return true
	end

	-- Roan wechselt die Seite (Schule <-> Kreidewelt)
	function api.roanSeitenwechsel(): string
		s.roanWelt = s.roanWelt == "Schule" and "Kreide" or "Schule"
		return s.roanWelt
	end

	-- Roan startet Wegwischen eines Bildes (2 Sekunden Vorwarnung!)
	function api.roanStarteWischen(malId: number, zeit: number): boolean
		for _, g in s.gemalt do
			if g.id == malId and not g.wischSeit then
				g.wischSeit = zeit
				return true
			end
		end
		return false
	end

	-- Roan wischt im Sport ein Turnhallen-Bodenfeld weg (sanfte Rücksetzung, kein Sturz)
	function api.roanWischeBodenfeld(): number
		if s.phase == "Sport" and s.sportFelder > 6 then
			s.sportFelder -= 1
		end
		return s.sportFelder
	end

	-- Roan verbessert ein Strichmännchen mit Rotstift -> läuft jetzt den Spielern nach
	function api.roanRotstift(): boolean
		for _, g in s.gemalt do
			if g.form == "Strichmann" and not g.rot then
				g.rot = true
				s.roterMannAktiv = true
				return true
			end
		end
		return false
	end

	-- Spieler nutzt den Schwamm (aus Alltag.wischeRot), um den roten Strichmann wegzuwischen
	function api.wischeRotenMann(spielerId: number): boolean
		if not s.spielerAktiv[spielerId] or not s.roterMannAktiv then
			return false
		end
		s.roterMannAktiv = false
		for i = #s.gemalt, 1, -1 do
			if s.gemalt[i].rot then
				table.remove(s.gemalt, i)
			end
		end
		return true
	end

	-- Durchsage auslösen (genau 1 je Stunde)
	function api.starteDurchsage(zeit: number): string?
		if s.durchsageGenutzt or s.phase == "Pause" or s.phase == "Gesicht" or s.phase == "Ende" then
			return nil
		end
		local info = M.STUNDEN[s.stundeNr]
		if not info then
			return nil
		end
		s.durchsageGenutzt = true
		s.durchsageAktiv = info.durchsage
		s.durchsageBis = zeit + M.DAUER.Durchsage
		return info.durchsage
	end

	-- Wer die aktive Durchsage bricht, bekommt Besuch von Roan (sonst keine Strafe)
	function api.durchsageGebrochen(spielerId: number, regel: string): boolean
		if not s.spielerAktiv[spielerId] or s.durchsageAktiv ~= regel then
			return false
		end
		s.roanZiel = spielerId
		return true
	end

	-- Fangen -> landet als Zeichnung in der Kreidewelt und spielt dort weiter!
	function api.fangeSpieler(spielerId: number, zeit: number): boolean
		if not s.spielerAktiv[spielerId] or s.gefangene[spielerId] then
			return false
		end
		if s.phase == "Pause" or s.phase == "Gesicht" or s.phase == "Ende" then
			return false
		end
		s.welt[spielerId] = "Kreide"
		s.gefangene[spielerId] = {
			seit = zeit,
			retter = nil,
			rettungSeit = nil,
		}
		return true
	end

	function api.starteFreiwischen(retterId: number, zielId: number, zeit: number): boolean
		local g = s.gefangene[zielId]
		if not g or not s.spielerAktiv[retterId] or retterId == zielId or s.gefangene[retterId] then
			return false
		end
		if g.retter and s.spielerAktiv[g.retter] and not s.gefangene[g.retter] then
			return g.retter == retterId
		end
		g.retter = retterId
		g.rettungSeit = zeit
		return true
	end

	-- Notausgang im Sport erreichen -> startet das große Gesichtsende an der Tafel
	function api.erreicheNotausgang(spielerId: number): boolean
		if s.phase ~= "Sport" or not s.sportAusgangOffen or not s.spielerAktiv[spielerId] then
			return false
		end
		api.starteGesicht()
		return true
	end

	function api.starteGesicht()
		s.phase = "Gesicht"
		s.dunkel = false
		s.durchsageAktiv = nil
		s.gesichtLinks = nil
		s.gesichtRechts = nil
		table.clear(s.gefangene)
		for _, pid in s.spieler do
			s.welt[pid] = "Schule"
		end
	end

	-- Die sortierte Gruppenposition, niemals die gerade/ungerade Konto-ID, verteilt die Hälften.
	function api.gesichtSeite(id: number): string?
		if s.phase ~= "Gesicht" or not s.spielerAktiv[id] then
			return nil
		end
		if #s.spieler == 1 then
			if not s.gesichtLinks then
				return "Links"
			end
			return if not s.gesichtRechts then "Rechts" else nil
		end
		local rang = table.find(s.spieler, id)
		if rang and rang % 2 == 1 then
			return if not s.gesichtLinks then "Links" else nil
		end
		return if not s.gesichtRechts then "Rechts" else nil
	end

	-- Gesichtsende: Jeder malt eine Hälfte (Links oder Rechts); Solo malt beide.
	-- Beide Hoch -> gutes Ende, beide Runter -> schlechtes Ende, gemischt -> verwirrt & nochmal!
	function api.maleGesichtHaelfte(spielerId: number, seite: string, richtung: string): (boolean, string)
		if s.phase ~= "Gesicht" or not s.spielerAktiv[spielerId] then
			return false, "falsche_phase"
		end
		if seite ~= api.gesichtSeite(spielerId) then
			return false, "falsche_seite"
		end
		if richtung ~= "Hoch" and richtung ~= "Runter" then
			return false, "falsche_richtung"
		end
		if seite == "Links" then
			s.gesichtLinks = richtung
		else
			s.gesichtRechts = richtung
		end
		if s.gesichtLinks and s.gesichtRechts then
			if s.gesichtLinks == s.gesichtRechts then
				s.phase = "Ende"
				s.gutesEnde = (s.gesichtLinks == "Hoch")
				return true, s.gutesEnde and "GutesEnde" or "SchlechtesEnde"
			else
				-- Passen nicht zusammen: Roan schaut verwirrt, beide Hälften zurücksetzen -> nochmal!
				s.gesichtVerwirrt += 1
				s.gesichtLinks = nil
				s.gesichtRechts = nil
				return true, "Verwirrt"
			end
		end
		return true, "Wartet"
	end

	-- Regelmäßiger Zeitschritt: prüft Ablaufzeiten, 2s-Wegwischen, Pause (40s) und Befreiungen (3s/4s)
	function api.tick(zeit: number)
		local ereignisse = {
			gewischt = {} :: { number },
			befreit = {} :: { number },
			pauseVorbei = false,
		}

		-- Gemalte Formen: nach Ablaufzeit oder 2s nach Wischwarnung entfernen
		for i = #s.gemalt, 1, -1 do
			local g = s.gemalt[i]
			local abgelaufen = g.ablauf ~= nil and zeit >= g.ablauf
			local weggewischt = g.wischSeit ~= nil and (zeit - g.wischSeit) >= M.DAUER.WischWarnung
			if abgelaufen or weggewischt then
				if weggewischt then
					table.insert(ereignisse.gewischt, g.id)
				end
				if g.rot then
					s.roterMannAktiv = false
				end
				table.remove(s.gemalt, i)
			end
		end

		if s.durchsageAktiv and zeit >= s.durchsageBis then
			s.durchsageAktiv = nil
		end

		-- Gefangene in der Kreidewelt befreien (3s durch Freund, 4s im Solo oder wenn alle drin sind)
		local alleGefangen = #s.spieler > 0
		for _, pid in s.spieler do
			if not s.gefangene[pid] then
				alleGefangen = false
				break
			end
		end
		for pid, g in s.gefangene do
			if g.retter and s.spielerAktiv[g.retter] and not s.gefangene[g.retter] then
				if zeit - (g.rettungSeit or zeit) >= M.DAUER.Befreien then
					table.insert(ereignisse.befreit, pid)
				end
			elseif (api.istSolo() or alleGefangen) and zeit - g.seit >= M.DAUER.SoloBefreien then
				table.insert(ereignisse.befreit, pid)
			end
		end
		for _, pid in ereignisse.befreit do
			s.gefangene[pid] = nil
			s.welt[pid] = "Schule"
		end

		-- 40s Pause zwischen den Stunden
		if s.phase == "Pause" and zeit - s.pauseSeit >= M.DAUER.Pause then
			ereignisse.pauseVorbei = true
			api.starteStunde(s.naechsteStunde)
		end

		return ereignisse
	end

	return api
end

return M
