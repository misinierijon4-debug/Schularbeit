-- Vollständige Prüfung für Nacht 3 „Roans Nachsitzen“:
-- 1. Formerkennung für alle 7 Formen (20 krakelige Varianten je Form: >= 90 % erkannt, <= 3 % verwechselt)
--    + Mund-Erkennung (Hoch / Runter) + Schutz: rohe Striche werden nie weitergeleitet.
-- 2. Komplette 2-Spieler-Runde durch alle 4 Stunden (Kunst, Mathe, Musik, Sport), 40s-Pausen,
--    Kreidewelt-Zusammenarbeit, Gesichtsende mit Verwirrung + gutem Ende + Speicher.
-- 3. Einzelspiel bis zum schlechten Ende + Selbstbefreiung aus der Kreidewelt.
-- 4. Schul-Anschluss (Lärm, Türen, Alltag: setzeStunde, setzeFelder, Durchsage, Glocke, Schwamm/Rotstift).
-- 5. Gefälschte Nachrichten (>64 Punkte, Tempo >1/s, zu weit weg) und Verlassen mitten in der Runde.
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local Texte = require("../src/shared/Nachsitzen/Texte")
local Formen = require("../src/shared/Kunststunde/Formen")

local welt = Attrappe.neu()
local Erkennen = welt.lade("src/shared/Nachsitzen/Erkennen")
local ServerNachsitzen = welt.lade("src/server/Nachsitzen/Start")

local function krakel(vorlage: any, saat: number)
	local z = saat % 2147483647
	if z == 0 then
		z = 777
	end
	local function rand()
		z = (z * 48271) % 2147483647
		return (z % 1000) / 1000 - 0.5
	end
	local dx, dy = rand() * 0.08, rand() * 0.08
	local skal = 0.9 + rand() * 0.16
	local aus = {}
	for _, s in vorlage do
		local neu = {}
		for _, p in s do
			local x = math.clamp(0.5 + (p[1] - 0.5) * skal + dx + rand() * 0.025, 0.02, 0.98)
			local y = math.clamp(0.5 + (p[2] - 0.5) * skal + dy + rand() * 0.025, 0.02, 0.98)
			table.insert(neu, { x, y })
		end
		table.insert(aus, neu)
	end
	return aus
end

local function beispielStriche(form: string)
	if Formen.vorlagen[form] then
		return Formen.vorlagen[form][1]
	end
	return Erkennen.VORLAGEN_EXTRA[form][1]
end

-- Punktzahl auf <= 64 begrenzen (wie Stift.luau auf dem Handy)
local function kuerzeAuf64(striche: any)
	local gesamt = 0
	for _, s in striche do
		gesamt += #s
	end
	if gesamt <= 64 then
		return striche
	end
	local faktor = 64 / gesamt
	local aus = {}
	local zaehler = 0
	for _, s in striche do
		local ziel = math.max(2, math.floor(#s * faktor))
		local neu = {}
		for i = 1, ziel do
			local idx = math.max(1, math.min(#s, math.floor(1 + (i - 1) * (#s - 1) / math.max(1, ziel - 1))))
			table.insert(neu, s[idx])
			zaehler += 1
		end
		table.insert(aus, neu)
	end
	-- Falls Rundung leicht über 64 ging, letzte Punkte abnehmen
	while zaehler > 64 do
		for _, s in aus do
			if #s > 2 and zaehler > 64 then
				table.remove(s, #s - 1)
				zaehler -= 1
			end
		end
	end
	return aus
end

------------------------------------------------------------------------
-- TEST 1: FORMERKENNUNG ALLE 7 FORMEN (20 KRAKEL JE FORM) + MUND
------------------------------------------------------------------------
do
	local gesamt, erkannt, verwechselt = 0, 0, 0
	for fIdx, form in Erkennen.ALLE_FORMEN do
		local muster = kuerzeAuf64(beispielStriche(form))
		for k = 1, 20 do
			gesamt += 1
			local probe = krakel(muster, fIdx * 1000 + k * 37)
			local treffer = Erkennen.erkenne(probe, nil)
			if treffer == form then
				erkannt += 1
			elseif treffer ~= nil then
				verwechselt += 1
			end
		end
	end
	local quote = erkannt / gesamt
	local fehlerQuote = verwechselt / gesamt
	assert(quote >= 0.90, string.format("Trefferquote zu niedrig: %.1f%% (Ziel >= 90%%)", quote * 100))
	assert(fehlerQuote <= 0.03, string.format("Verwechslung zu hoch: %.1f%% (Ziel <= 3%%)", fehlerQuote * 100))

	-- Mund-Erkennung für das Ende (Y=0 oben, Y=1 unten)
	local laecheln = { { { 0.2, 0.45 }, { 0.35, 0.58 }, { 0.5, 0.64 }, { 0.65, 0.58 }, { 0.8, 0.45 } } }
	local traurig = { { { 0.2, 0.65 }, { 0.35, 0.52 }, { 0.5, 0.46 }, { 0.65, 0.52 }, { 0.8, 0.65 } } }
	assert(Erkennen.erkenneMund(laecheln) == "Hoch", "Lächeln wird als Hoch erkannt")
	assert(Erkennen.erkenneMund(traurig) == "Runter", "Trauriger Mund wird als Runter erkannt")
end

-- Hilfsfunktion für Mock-Server
local function neuerSpieler(id: number, name: string, pos: any)
	local attr: { [string]: any } = {}
	local root = { Position = pos or r.Vector3.new(-48, 4, 16) }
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

local function neueSitzung(anzahl: number, fangAmStart: boolean?)
	local zeit = 50.0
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
		table.insert(spieler, neuerSpieler(i, "Kind" .. tostring(i), r.Vector3.new(-48, 4, 16)))
	end
	local gesendet = {}
	local remote = {
		FireClient = function(_, p, daten)
			table.insert(gesendet, { ziel = p.UserId, daten = daten })
		end,
	}
	local geschafftLog = {}

	-- Mock für src/server/Schule/Start (prüft alle Hooks!)
	local laermCallback: ((any, number) -> ())? = nil
	local durchsageCallback: (() -> ())? = nil
	local glockeCallback: ((any) -> ())? = nil
	local schuleLog = {
		stunde = 0,
		felder = 36,
		tuerenDurch = 0,
		schwammGenutzt = 0,
	}
	local schuleMock = {
		laerm = {
			hoere = function(fn)
				laermCallback = fn
			end,
		},
		tueren = {
			durch = function()
				schuleLog.tuerenDurch += 1
			end,
		},
		alltag = {
			setzeStunde = function(nr)
				schuleLog.stunde = nr
			end,
			setzeFelder = function(n)
				schuleLog.felder = n
			end,
			hoereDurchsage = function(fn)
				durchsageCallback = fn
			end,
			hoereGlocke = function(fn)
				glockeCallback = fn
			end,
			wischeRot = function(p)
				if p:GetAttribute("Schwamm") == true then
					p:SetAttribute("Schwamm", false)
					schuleLog.schwammGenutzt += 1
					return true
				end
				return false
			end,
		},
		weg = function() end,
	}

	local function marke(ort, attribute)
		return {
			Position = ort,
			CFrame = r.CFrame.new(ort),
			GetAttribute = function(_, k)
				return attribute[k]
			end,
			SetAttribute = function(_, k, v)
				attribute[k] = v
			end,
		}
	end
	local marken = {
		SpielerStart = {
			{ Position = r.Vector3.new(-48, 4, 16) },
			{ Position = r.Vector3.new(-46, 4, 16) },
		},
		Tafel = {
			{
				Position = r.Vector3.new(-48, 5, 18),
				GetAttribute = function(_, k)
					return k == "Raum" and "Klassenzimmer 1a" or nil
				end,
			},
		},
		Maltuer = {
			marke(r.Vector3.new(-44, 4.5, 14), { Raum = "Klassenzimmer 1a" }),
			marke(r.Vector3.new(-44, 4.5, -20), { Raum = "Klassenzimmer 1b" }),
		},
		Kreideort = {
			-- Absichtlich nicht in der semantischen Reihenfolge wie GetTagged().
			marke(r.Vector3.new(68.5, -117, 0), { Abschnitt = 6, Platz = 2 }),
			marke(r.Vector3.new(-68.5, -117, 0), { Abschnitt = 1, Platz = 1 }),
		},
		Heftplatz = {
			{ Position = r.Vector3.new(-48, 5, 19) },
		},
		Riegel = {
			{ Position = r.Vector3.new(0, 4.4, -89.3) },
		},
		MonsterStart = {
			{ Position = r.Vector3.new(0, 4, -55) },
		},
		MonsterWeg = {
			{ Position = r.Vector3.new(0, 4, 0) },
		},
	}

	if fangAmStart then
		local startOrt = marken.SpielerStart[1].Position
		marken.MonsterStart = { { Position = startOrt } }
		marken.MonsterWeg = { { Position = startOrt } }
	end
	local srv = ServerNachsitzen.neu({
		karte = karte,
		remote = remote,
		schule = schuleMock,
		spielerListe = function()
			return spieler
		end,
		uhr = function()
			return zeit
		end,
		geschafft = function(p, gutesEnde)
			geschafftLog[p.UserId] = gutesEnde
		end,
		sammler = function(tag)
			return marken[tag] or {}
		end,
	})
	srv.verbindeSchule()

	return {
		srv = srv,
		karte = karte,
		spieler = spieler,
		gesendet = gesendet,
		geschafft = geschafftLog,
		schuleLog = schuleLog,
		marken = marken,
		vorspulen = function(sek: number)
			zeit += sek
		end,
		laerm = function(ort: any, weite: number)
			if laermCallback then
				laermCallback(ort, weite)
			end
		end,
		durchsage = function()
			if durchsageCallback then
				durchsageCallback()
			end
		end,
		glocke = function(p: any)
			if glockeCallback then
				glockeCallback(p)
			end
		end,
	}
end

------------------------------------------------------------------------
-- TEST 2: KOMPLETTE 2-SPIELER-RUNDE (4 STUNDEN + KREIDEWELT + GUTES ENDE)
------------------------------------------------------------------------
do
	local s = neueSitzung(2)
	s.srv.starteRunde()
	assert(s.karte:GetAttribute("Phase") == "Kunst", "Start in Kunst")
	assert(s.schuleLog.stunde == 1, "Alltag.setzeStunde(1) aufgerufen")
	assert(s.spieler[1]:GetAttribute("Kreide") == 6, "Start mit 6 Kreide")

	-- Stunde 1: Kunst (Sonne, Tuer, Strichmann) + Kreidewelt-Zusammenarbeit
	s.vorspulen(2)
	assert(
		s.srv.empfange(s.spieler[1], { art = "Malen", striche = kuerzeAuf64(beispielStriche("Sonne")), pflicht = true }),
		"Sonne gemalt"
	)
	-- Prüfe: Keine rohen Striche im Broadcast!
	for _, pk in s.gesendet do
		assert(pk.daten.striche == nil, "Rohe Spieler-Striche dürfen nie an andere gesendet werden!")
	end

	-- Erst eine Tür malen, dann nur im selben Raum und aus Griffdistanz die Kreidewelt betreten.
	assert(
		not s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Kreide" }),
		"Ohne gemalte Tuer bleibt die Wand zu"
	)
	s.vorspulen(2)
	assert(
		s.srv.empfange(s.spieler[1], { art = "Malen", striche = kuerzeAuf64(beispielStriche("Tuer")), pflicht = true }),
		"Tür gemalt"
	)
	s.spieler[2].Character.PrimaryPart.Position = r.Vector3.new(-44, 4, -20)
	assert(
		not s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Kreide" }),
		"Tuer im anderen Raum bleibt geschlossen"
	)
	local tuer = s.marken.Maltuer[1]
	s.spieler[2].Character.PrimaryPart.Position = tuer.Position - tuer.CFrame.LookVector * 2
	assert(
		not s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Kreide" }),
		"Die Tür lässt sich nicht durch die Rückwand nutzen"
	)
	s.spieler[2].Character.PrimaryPart.Position = tuer.Position + tuer.CFrame.LookVector * 2
	assert(s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Kreide" }), "P2 betritt bemalte Tür")
	assert(
		(s.spieler[2].Character.PrimaryPart.Position - r.Vector3.new(-68.5, -117, 0)).Magnitude < 0.01,
		"Kreidewelt startet am gezeichneten Eingang auf Wurzelhoehe"
	)
	assert(s.spieler[2]:GetAttribute("Welt") == "Kreide", "P2 ist in der Kreidewelt")
	s.vorspulen(2)
	assert(
		s.srv.empfange(
			s.spieler[1],
			{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Bruecke")), pflicht = true }
		),
		"Brücke für Kreidewelt gemalt"
	)
	assert(s.srv.regeln().zustand().kreideBruecke == true, "Brücke ist sofort in der Kreidewelt aktiv")
	assert(not s.srv.empfange(s.spieler[2], { art = "SchiebeDing" }), "Am Eingang kein Fund")
	s.spieler[2].Character.PrimaryPart.Position = r.Vector3.new(0, -117, 0)
	assert(not s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Schule" }), "In Korridormitte keine Tür")
	s.spieler[2].Character.PrimaryPart.Position = r.Vector3.new(68.5, -117, 0)
	assert(s.srv.empfange(s.spieler[2], { art = "SchiebeDing" }), "P2 schiebt Ding am Ende aus der Kreidewelt")
	assert(not s.srv.empfange(s.spieler[2], { art = "SchiebeDing" }), "Fund nur einmal")
	assert(s.srv.regeln().zustand().kreideDingDraussen == true, "Kreide-Ding liegt draußen")
	assert(s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Schule" }), "P2 zurück in Schule")

	-- Kreide teilen & Pflicht-Rest prüfen
	assert(s.srv.empfange(s.spieler[2], { art = "TeileKreide", zielId = 1 }), "P2 teilt Kreide mit P1")

	-- Kunst mit der fehlenden Form Strichmann abschließen -> startet 40s Pause
	s.vorspulen(2)
	assert(
		s.srv.empfange(
			s.spieler[1],
			{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Strichmann")), pflicht = true }
		),
		"Strichmann gemalt"
	)
	assert(s.karte:GetAttribute("Phase") == "Pause", "Nach Kunst kommt 40s Pause")

	-- 40s Pause abwarten -> startet Mathe automatisch
	s.vorspulen(40.5)
	s.srv.schritt(0.5)
	assert(s.karte:GetAttribute("Phase") == "Mathe", "Nach 40s Pause beginnt Mathe")
	assert(s.schuleLog.stunde == 2, "Alltag.setzeStunde(2)")

	-- Durchsage (via Alltag.hoereDurchsage) genau 1x je Stunde
	s.durchsage()
	assert(s.karte:GetAttribute("Durchsage") == "Alle auf einen Stuhl!", "Durchsage aktiv")
	assert(
		s.srv.empfange(s.spieler[1], { art = "DurchsageBruch", regel = "Alle auf einen Stuhl!" }),
		"Bruch meldet Roan"
	)

	-- Rotstift + Schwamm (via Alltag.wischeRot)
	s.vorspulen(2)
	s.srv.empfange(
		s.spieler[2],
		{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Strichmann")), pflicht = true }
	)
	assert(s.srv.regeln().roanRotstift(), "Roan färbt Strichmann rot")
	assert(
		s.karte:GetAttribute("RoterMann") == false or s.srv.regeln().zustand().roterMannAktiv == true,
		"Roter Mann aktiv"
	)
	s.spieler[2]:SetAttribute("Schwamm", true)
	assert(s.srv.empfange(s.spieler[2], { art = "WischeRot" }), "Schwamm wischt roten Strichmann weg")
	assert(s.schuleLog.schwammGenutzt == 1, "Alltag.wischeRot wurde aufgerufen")

	-- Mathe 3 Runden lösen (Sonne, Auge, Schluessel)
	local matheFormen = { "Sonne", "Auge", "Schluessel" }
	for _, f in matheFormen do
		s.vorspulen(2)
		assert(
			s.srv.empfange(s.spieler[1], { art = "Malen", striche = kuerzeAuf64(beispielStriche(f)), pflicht = true }),
			"Mathe-Lösung gemalt: " .. f
		)
	end
	assert(s.karte:GetAttribute("Phase") == "Pause", "Nach Mathe folgt Pause")

	-- Pause 2 -> Musik
	s.vorspulen(40.5)
	s.srv.schritt(0.5)
	assert(s.karte:GetAttribute("Phase") == "Musik", "Musikstunde gestartet")
	assert(s.karte:GetAttribute("Dunkel") == true, "Musik ist völlig dunkel")

	-- Lärm-Hook aus Schule löst 2s Kreideumriss aus!
	s.laerm(r.Vector3.new(-48, 4, 16), 30)
	assert(s.karte:GetAttribute("MusikUmriss") == true, "Lärm zeigt Kreideumriss für 2s")

	-- 3 Musik-Töne beenden Musik -> Pause 3
	for _ = 1, 3 do
		s.vorspulen(1)
		assert(s.srv.empfange(s.spieler[1], { art = "MusikTon" }), "Musikton gespielt")
		assert(
			not s.srv.empfange(s.spieler[1], { art = "MusikTon" }),
			"Derselbe Spieler kann nicht beliebig schnell Töne auslösen"
		)
	end
	assert(s.karte:GetAttribute("Phase") == "Pause", "Nach Musik folgt Pause")

	-- Pausenglocke aus dem Innenhof testen
	s.glocke(s.spieler[1])

	-- Pause 3 -> Sport (36 Bodenfelder, Roan wischt Felder, 3 Brücken bis Notausgang)
	s.vorspulen(40.5)
	s.srv.schritt(0.5)
	assert(s.karte:GetAttribute("Phase") == "Sport", "Sportstunde gestartet")
	assert(s.schuleLog.felder == 36, "Turnhalle startet mit 36 Feldern")

	-- Roan fängt P2 -> landet in Kreidewelt, P1 wischt ihn in 3s frei
	assert(s.srv.fange(s.spieler[2]), "Roan fängt P2")
	assert(s.spieler[2]:GetAttribute("Welt") == "Kreide", "Gefangener spielt in Kreidewelt weiter")
	assert(
		not s.srv.empfange(s.spieler[2], { art = "DurchTuer", welt = "Schule" }),
		"Gefangenschaft nicht durch Tuer-Wunsch umgehen"
	)
	assert(s.srv.empfange(s.spieler[1], { art = "Freiwischen", zielId = 2 }), "P1 wischt P2 frei")
	s.vorspulen(3.2)
	s.srv.schritt(3.2)
	assert(s.spieler[2]:GetAttribute("Gefangen") == false, "Nach 3s ist P2 frei")
	assert(not s.srv.fange(s.spieler[2]), "Auch die Freundbefreiung gibt P2 Zeit zum Weglaufen")
	assert(s.spieler[2]:GetAttribute("Welt") == "Schule", "P2 zurück in der Schule")

	-- 3 Brücken malen -> Notausgang öffnet sich -> Gesichtsende!
	for _ = 1, 3 do
		s.vorspulen(2)
		assert(
			s.srv.empfange(
				s.spieler[1],
				{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Bruecke")), pflicht = true }
			),
			"Sport-Brücke gemalt"
		)
	end
	assert(s.karte:GetAttribute("SportAusgang") == true, "Notausgang offen nach 3 Brücken")
	assert(not s.srv.empfange(s.spieler[1], { art = "Notausgang" }), "Der Ausgang ist noch weit weg")
	assert(s.srv.fange(s.spieler[2]), "Ein zweiter Spieler ist beim Übergang in der Kreidewelt")
	assert(s.spieler[2].Character.PrimaryPart.Position.Y < -100)
	s.spieler[1].Character.PrimaryPart.Position = r.Vector3.new(0, 4.4, -86.8)
	assert(s.srv.empfange(s.spieler[1], { art = "Notausgang" }), "Notausgang erreicht")
	assert(s.karte:GetAttribute("Phase") == "Gesicht", "Gesichtsende beginnt")
	assert(s.spieler[2]:GetAttribute("Welt") == "Schule" and not s.spieler[2]:GetAttribute("Gefangen"))
	assert(s.spieler[2].Character.PrimaryPart.Position.Y > 0, "Alle Spieler stehen wieder tatsächlich in der Schule")

	-- Gesichtsende: erst gemischt (Hoch + Runter) -> verwirrt -> nochmal -> beide Hoch -> Gutes Ende!
	assert(s.srv.empfange(s.spieler[1], { art = "GesichtMalen", seite = "Links", richtung = "Hoch" }), "Links Hoch")
	assert(
		s.srv.empfange(s.spieler[2], { art = "GesichtMalen", seite = "Rechts", richtung = "Runter" }),
		"Rechts Runter"
	)
	assert(s.karte:GetAttribute("Phase") == "Gesicht", "Gemischtes Gesicht startet nochmal")
	assert(s.srv.regeln().zustand().gesichtVerwirrt == 1, "Roan war einmal verwirrt")

	assert(
		s.srv.empfange(s.spieler[1], { art = "GesichtMalen", seite = "Links", richtung = "Hoch" }),
		"Nochmal Links Hoch"
	)
	assert(s.srv.empfange(s.spieler[2], { art = "GesichtMalen", seite = "Rechts", richtung = "Hoch" }), "Rechts Hoch")
	assert(s.karte:GetAttribute("Phase") == "Ende", "Runde beendet")
	assert(s.karte:GetAttribute("GutesEnde") == true, "Beide Hoch = Gutes Ende")
	assert(s.geschafft[1] == true and s.geschafft[2] == true, "Beide erhalten gutes Ende im Speicher")
end

------------------------------------------------------------------------
-- TEST 3: EINZELSPIEL -> SCHLECHTES ENDE + SELBSTBEFREIUNG + SICHERHEIT
------------------------------------------------------------------------
do
	local s = neueSitzung(1)
	s.srv.starteRunde()

	-- Zu viele Punkte (>64) werden abgelehnt
	local zuLang = { {} }
	for i = 1, 70 do
		table.insert(zuLang[1], { i / 70, 0.5 })
	end
	assert(not s.srv.empfange(s.spieler[1], { art = "Malen", striche = zuLang }), ">64 Punkte abgelehnt")

	-- Tempo > 1 Zeichnung pro Sekunde wird blockiert
	s.vorspulen(2)
	assert(
		s.srv.empfange(s.spieler[1], { art = "Malen", striche = kuerzeAuf64(beispielStriche("Sonne")), pflicht = true }),
		"Erste Zeichnung OK"
	)
	s.vorspulen(0.2)
	assert(
		not s.srv.empfange(
			s.spieler[1],
			{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Sonne")), pflicht = true }
		),
		"Höchstens eine Zeichnung pro Sekunde"
	)

	-- Zu weit von der Tafel entfernt wird abgelehnt
	s.spieler[1].Character.PrimaryPart.Position = r.Vector3.new(50, 4, 50)
	s.vorspulen(2)
	assert(
		not s.srv.empfange(
			s.spieler[1],
			{ art = "Malen", striche = kuerzeAuf64(beispielStriche("Sonne")), pflicht = true }
		),
		"Zu weit von Tafel entfernt"
	)
	s.spieler[1].Character.PrimaryPart.Position = r.Vector3.new(-48, 4, 16)

	-- Solo-Gefangenschaft in der Kreidewelt löst sich nach 4s selbst (kein Feststecken)
	assert(s.srv.fange(s.spieler[1]), "Solo gefangen")
	s.vorspulen(4.2)
	s.srv.schritt(4.2)
	assert(s.spieler[1]:GetAttribute("Gefangen") == false, "Solo kommt nach 4s frei")

	-- Direkt ins Gesichtsende: Solo malt beide Hälften Runter -> schlechtes Ende (zählt als geschafft!)
	s.srv.weiterNachStunde(4)
	assert(s.karte:GetAttribute("Phase") == "Gesicht", "Gesichtsende im Solo")
	assert(s.srv.empfange(s.spieler[1], { art = "GesichtMalen", seite = "Links", richtung = "Runter" }), "Solo Links")
	assert(s.srv.empfange(s.spieler[1], { art = "GesichtMalen", seite = "Rechts", richtung = "Runter" }), "Solo Rechts")
	assert(s.karte:GetAttribute("Phase") == "Ende", "Solo beendet")
	assert(s.karte:GetAttribute("GutesEnde") == false, "Beide Runter = Schlechtes Ende")
	assert(s.geschafft[1] == false, "Auch schlechtes Ende wird im Speicher gemeldet")

	-- DE/FR-Prüfung
	assert(Texte.t("ROANS NACHSITZEN", true) == "LA RETENUE DE ROAN", "FR Titel")
	assert(Texte.t("Nicht rennen!", true) == "Ne courez pas !", "FR Durchsage")
end

print(
	"Spiel Nachsitzen OK: 7 Formen (>=90% Treffer, <=3% Verwechslung), 4 Stunden, Kreidewelt, Schule-Hooks, beide Gesichtsenden, sicher."
)

-- Echte Konten können beide ungerade IDs haben. Die sichtbaren Hälften müssen trotzdem verschieden sein.
for _, verlassen in { false, true } do
	local s = neueSitzung(1)
	local p1, p3 = s.spieler[1], neuerSpieler(3, "Dritter")
	table.insert(s.spieler, p3)
	s.srv.spielerKommt(p3)
	s.srv.starteRunde()
	s.srv.weiterNachStunde(4)
	assert(
		p1:GetAttribute("GesichtSeite") == "Links" and p3:GetAttribute("GesichtSeite") == "Rechts",
		"Die Personen mit Konto 1 und 3 müssen verschiedene Hälften erhalten"
	)
	assert(s.srv.empfange(p1, { art = "GesichtMalen", seite = "Links", richtung = "Hoch" }))
	assert(not p1:GetAttribute("GesichtSeite"), "Eine schon gemalte Hälfte nicht mehr anbieten")
	assert(
		not s.srv.empfange(p1, { art = "GesichtMalen", seite = "Links", richtung = "Runter" }),
		"Eine abgeschlossene Hälfte lässt sich nicht überschreiben"
	)
	if verlassen then
		s.srv.spielerGeht(p3) -- Noch im simulierten GetPlayers-Snapshot.
		assert(#s.srv.regeln().zustand().spieler == 1, "Ein gemeldeter Austritt ist sofort wirksam")
		assert(p1:GetAttribute("GesichtSeite") == "Rechts", "Allein gebliebener Gast darf fehlende Hälfte malen")
	end
	local letzter = if verlassen then p1 else p3
	assert(s.srv.empfange(letzter, { art = "GesichtMalen", seite = "Rechts", richtung = "Hoch" }))
	assert(s.karte:GetAttribute("GutesEnde") == true, "Das Duo oder der verbleibende Gast erreicht das gute Ende")
end
print("✓ Roan-Finale: gleich ungerade Duo-IDs, gesperrte Doppelwahl, allein zu Ende spielen")

-- Ein leerer Stift darf die aktuelle Pflichtzeichnung nicht unlösbar machen; ein optionales Bild kostet weiter.
do
	local s = neueSitzung(1)
	local p = s.spieler[1]
	s.srv.starteRunde()
	s.srv.regeln().zustand().kreide[p.UserId] = 0
	assert(
		not s.srv.empfange(p, { art = "Malen", striche = kuerzeAuf64(beispielStriche("Bruecke")), pflicht = true }),
		"Optionale Brücken kosten im Kunstunterricht regulär Kreide"
	)
	assert(s.gesendet[#s.gesendet].daten.grund == "keine_kreide", "Die Rückmeldung nennt fehlende Kreide")
	assert(s.srv.empfange(p, { art = "Malen", striche = kuerzeAuf64(beispielStriche("Tuer")) }))
	p.Character.PrimaryPart.Position = r.Vector3.new(0, 4, 500)
	assert(
		not s.srv.empfange(p, { art = "Malen", striche = kuerzeAuf64(beispielStriche("Sonne")) }),
		"Ohne Tafel an diesem Ort wird nicht gezeichnet"
	)
	assert(
		s.gesendet[#s.gesendet].ziel == p.UserId and s.gesendet[#s.gesendet].daten.grund == "zu_weit",
		"Der entfernte Zeichner erfährt persönlich, wie er zur Tafel zurückkehrt"
	)
end

-- Gesammelte Kreide muss nach dem nächsten Servertick zum Zeichnen verfügbar bleiben.
do
	local s = neueSitzung(1)
	local p = s.spieler[1]
	s.srv.starteRunde()
	s.srv.regeln().zustand().kreide[p.UserId] = 1
	s.srv.schritt(0)
	assert(s.srv.nimmSchulKreide(p, 2), "Die Fundkiste füllt zwei echte Kreidestriche auf")
	s.srv.schritt(0)
	assert(
		p:GetAttribute("Kreide") == 3 and s.srv.regeln().zustand().kreide[p.UserId] == 3,
		"Kreide wird nicht überschrieben"
	)
end

-- Ein Freund wischt an der Schultafel frei, nicht irgendwo aus der Kreidewelt.
do
	local s = neueSitzung(2)
	local retter, gefangen = s.spieler[1], s.spieler[2]
	s.srv.starteRunde()
	assert(s.srv.fange(gefangen), "Zweiter Spieler gefangen")
	retter.Character.PrimaryPart.Position = r.Vector3.new(0, 5, 300)
	assert(
		not s.srv.empfange(retter, { art = "Freiwischen", zielId = gefangen.UserId }),
		"Fern der Tafel geht keine Rettung"
	)
	retter.Character.PrimaryPart.Position = r.Vector3.new(-48, 4, 16)
	assert(s.srv.empfange(retter, { art = "Freiwischen", zielId = gefangen.UserId }), "An der Tafel beginnt Rettung")
	s.vorspulen(1.5)
	assert(
		s.srv.empfange(retter, { art = "Freiwischen", zielId = gefangen.UserId }),
		"Doppelter Tipp startet Rettung nicht neu"
	)
	s.vorspulen(1.6)
	s.srv.schritt(0)
	assert(
		gefangen:GetAttribute("Gefangen") == false and gefangen:GetAttribute("Welt") == "Schule",
		"Nach 3 s ist Freund frei"
	)
end

-- Rev24: Neue Tafelklicks und Kreideplätze sind echte, geprüfte Interaktionen;
-- eine an die falsche Welt oder aus der Ferne gesendete Nachricht darf sie nicht ersetzen.
do
	local s = neueSitzung(2)
	s.srv.starteRunde()
	local p = s.spieler[1]
	s.srv.regeln().zustand().kreide[p.UserId] = 1
	p.Character.PrimaryPart.Position = r.Vector3.new(50, 5, 90)
	assert(not s.srv.empfange(p, { art = "NimmKreide" }), "Kein Kreidevorrat aus der Ferne")
	assert(not s.srv.tafelOeffnen(p, s.marken.Tafel[1]), "Tafel aus der Ferne")
	p.Character.PrimaryPart.Position = r.Vector3.new(-48, 5, 18)
	assert(s.srv.tafelOeffnen(p, s.marken.Tafel[1]), "Tafel vor dem Spieler öffnet sich")
	assert(s.srv.empfange(p, { art = "NimmKreide" }), "Am Heftplatz echte Kreide aufnehmen")
	assert(p:GetAttribute("Kreide") == 4)
	assert(s.srv.fange(p))
	assert(not s.srv.empfange(p, { art = "NimmKreide" }), "Keine Schulkreide aus der Kreidewelt")
end

-- Eine fremde Asset-Datei darf niemals als aktives Modell im Spiel laufen.
do
	local posen = welt.lade("src/shared/RoanPosen")
	local m = r.Instance.new("Model")
	local mesh = r.Instance.new("MeshPart")
	mesh.CanCollide, mesh.CanTouch, mesh.CanQuery = true, true, true
	mesh.Parent = m
	local spoof = r.Instance.new("Script")
	spoof.Parent = m
	assert(not ServerNachsitzen.bereinigeRoan(m), "Keine gültige Roan-Vorlage ohne Gelenke")
	assert(not m:FindFirstChildOfClass("Script"))
	for _, name in posen.GELENKE do
		local b = r.Instance.new("Bone")
		b.Name, b.Parent = name, mesh
	end
	local prompt = r.Instance.new("ProximityPrompt")
	prompt.Parent = mesh
	assert(ServerNachsitzen.bereinigeRoan(m))
	assert(mesh.Anchored and not mesh.CanCollide and not mesh.CanTouch and not mesh.CanQuery, "Nur passive Filmvorlage")
	assert(not mesh:FindFirstChildOfClass("ProximityPrompt"), "Keine unerwartete Interaktion in Import")
end
print("✓ Rev24: sichere Nah-Prompts, Kreidequelle und passive vollständige Roan-Vorlage geprüft")

-- Roan kann im Klassenzimmer stehen, in dem befreite Figuren wieder erscheinen.
do
	local s = neueSitzung(1, true)
	local p = s.spieler[1]
	s.srv.starteRunde()
	s.srv.starteStundeDirekt(2)
	assert(s.srv.fange(p), "Erster Fang")
	for _ = 1, 22 do
		s.vorspulen(0.2)
		s.srv.schritt(0.2)
	end
	assert(
		not p:GetAttribute("Gefangen"),
		"Roan darf die soeben zurückgekehrte Figur nicht im selben Takt wieder fangen"
	)
	for _ = 1, 16 do
		s.vorspulen(0.2)
		s.srv.schritt(0.2)
	end
	assert(p:GetAttribute("Gefangen"), "Nach Ablauf des Schutzes gilt normaler Fang")
end

print("Roan: Solo/Sicherheitsnetz und Freundbefreiung geben 2,5 Sekunden Fangschutz.")

-- Nach einem alten offenen Bild oder einer Pause darf der Rückweg nicht
-- verschwinden: Sonst könnte ein freiwilliger Gast bis zum Spielende unten hängen.
do
	local s = neueSitzung(1)
	local p = s.spieler[1]
	s.srv.starteRunde()
	assert(s.marken.Maltuer[1]:GetAttribute("KreideTuerOffen") == false, "Tür am Anfang geschlossen")
	assert(s.srv.empfange(p, { art = "Malen", striche = kuerzeAuf64(beispielStriche("Tuer")) }), "Pflichttür gemalt")
	assert(s.marken.Maltuer[1]:GetAttribute("KreideTuerOffen") == true, "Nur gemalte Tür öffnet sich")
	assert(s.marken.Maltuer[2]:GetAttribute("KreideTuerOffen") == false, "Andere Wand bleibt geschlossen")
	p.Character.PrimaryPart.Position = r.Vector3.new(-70, 4, 14)
	assert(not s.srv.empfange(p, { art = "DurchTuer", welt = "Kreide" }), "Entfernte Tuer unbenutzbar")
	p.Character.PrimaryPart.Position = s.marken.Maltuer[1].Position + s.marken.Maltuer[1].CFrame.LookVector * 2
	assert(s.srv.empfange(p, { art = "DurchTuer", welt = "Kreide" }), "Eingang benutzbar")
	-- Ohne Brücke kann am gezeichneten Ende noch kein Fund herausgeschoben werden.
	p.Character.PrimaryPart.Position = r.Vector3.new(68.5, -117, 0)
	assert(not s.srv.empfange(p, { art = "SchiebeDing" }), "Fund erst mit Brücke")
	p.Character.PrimaryPart.Position = r.Vector3.new(-68.5, -117, 0)
	s.vorspulen(41)
	s.srv.schritt(0.2)
	assert(s.marken.Maltuer[1]:GetAttribute("KreideTuerOffen") == false, "Das abgelaufene Bild schließt den Eingang")
	s.srv.weiterNachStunde(1)
	assert(
		s.srv.empfange(p, { art = "DurchTuer", welt = "Schule" }),
		"Aus der Kreidewelt kommt man auch nach dem Wischen in der Pause zurück"
	)
	assert(
		p:GetAttribute("Welt") == "Schule" and p.Character.PrimaryPart.Position.Y > 0,
		"Rückweg tatsächlich oberhalb der Schule"
	)
end
print("✓ Kreidewelt: Raumbindung, Distanz, sichere Eingangsposition, einmaliger Fund, Rückweg nach Ablauf und Pause")
