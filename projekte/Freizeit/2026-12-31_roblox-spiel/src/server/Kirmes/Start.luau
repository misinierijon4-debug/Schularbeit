-- Server-Steuerung für Nacht 2 „Hasans Kirmes“.
-- Der Server entscheidet alles. Wer Hasan ist, bleibt strikt privat in `regeln` und wird nie
-- über Attribute, Paketgrößen, Zeitpunkte oder Empfängerlisten an andere Spieler verraten.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Regeln = require(Shared:WaitForChild("Kirmes"):WaitForChild("Regeln"))

local M = {}

local function abstand(a: Vector3?, b: Vector3?): number
	if not a or not b then
		return 0
	end
	return (a - b).Magnitude
end

local function spielerPos(p: any): Vector3?
	local c = p and p.Character
	local r = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
	return r and r.Position or nil
end

local function versetze(p: any, pos: Vector3, blick: Vector3?)
	local c = p and p.Character
	if c and c.PivotTo then
		-- Sicher auf Boden + 3.2 Studs (nie doppelt addieren, wenn pos schon bei Y=3 liegt)
		local ziel = Vector3.new(pos.X, math.max(pos.Y, 3.2), pos.Z)
		if blick and (blick - ziel).Magnitude > 1 then
			c:PivotTo(CFrame.lookAt(ziel, Vector3.new(blick.X, ziel.Y, blick.Z)))
		else
			c:PivotTo(CFrame.new(ziel))
		end
	end
end

-- Einfache, unheimliche 3D-Figur für Hasan (Zylinder, Samtmantel, lachende Holzmaske, glühendes Auge)
local function baueHasanFigur(eltern: Instance, ort: Vector3): Model
	local m = Instance.new("Model")
	m.Name = "HasanFigur"
	local function teil(name: string, groesse: Vector3, versatz: Vector3, farbe: Color3, mat: Enum.Material)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = groesse
		p.CFrame = CFrame.new(ort + versatz)
		p.Anchored = true
		p.CanCollide = false
		p.Color = farbe
		p.Material = mat
		p.Parent = m
		return p
	end
	local kern = teil(
		"HumanoidRootPart",
		Vector3.new(2, 4, 1.4),
		Vector3.new(0, 3.2, 0),
		Color3.fromRGB(116, 16, 26),
		Enum.Material.Fabric
	)
	m.PrimaryPart = kern
	-- Beine & Schuhe
	for _, s in { -0.5, 0.5 } do
		teil(
			"Bein",
			Vector3.new(0.6, 2.8, 0.6),
			Vector3.new(s, 1.4, 0),
			Color3.fromRGB(24, 18, 22),
			Enum.Material.Fabric
		)
	end
	-- Goldknöpfe am Mantel
	for _, y in { 2.6, 3.4, 4.2 } do
		teil(
			"Knopf",
			Vector3.new(0.24, 0.24, 0.2),
			Vector3.new(0, y, -0.72),
			Color3.fromRGB(224, 178, 76),
			Enum.Material.Metal
		)
	end
	-- Holzmaske + Zylinder
	teil("Kopf", Vector3.new(1.5, 1.9, 1.4), Vector3.new(0, 6.2, 0), Color3.fromRGB(186, 162, 126), Enum.Material.Wood)
	teil(
		"AugeGlut",
		Vector3.new(0.28, 0.28, 0.2),
		Vector3.new(0.32, 6.35, -0.72),
		Color3.fromRGB(255, 86, 48),
		Enum.Material.Neon
	)
	teil("Krempe", Vector3.new(2.3, 0.2, 2.3), Vector3.new(0, 7.2, 0), Color3.fromRGB(20, 14, 22), Enum.Material.Fabric)
	teil(
		"Zylinder",
		Vector3.new(1.5, 1.5, 1.5),
		Vector3.new(0, 8.0, 0),
		Color3.fromRGB(20, 14, 22),
		Enum.Material.Fabric
	)
	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 110, 60)
	licht.Range = 16
	licht.Brightness = 1.4
	licht.Parent = kern
	m.Parent = eltern
	return m
end

-- Kern-Controller: funktioniert sowohl im echten Roblox-Server als auch in Lune-Tests (mit Mock-Umgebung).
function M.neu(env: {
	karte: any,
	remote: any,
	spielerListe: () -> { any },
	uhr: () -> number,
	geschafft: (p: any, gutesEnde: boolean) -> (),
	stufe: string?,
	saat: number?,
	erstFahrt: string?,
	keinTauschRunde: boolean?,
	einlassDauer: number?,
	sammler: ((tag: string) -> { any })?,
})
	local karte = env.karte
	local remote = env.remote
	local uhr = env.uhr
	local einlassDauer = env.einlassDauer or Regeln.DAUER.Einlass
	local sammler = env.sammler
		or function(tag: string)
			local liste = {}
			for _, inst in CollectionService:GetTagged(tag) do
				if inst:IsDescendantOf(karte) then
					table.insert(liste, inst)
				end
			end
			return liste
		end

	local regeln = Regeln.neu({
		saat = env.saat or math.floor(uhr() * 1000) % 1000000 + 17,
		stufe = env.stufe or "Leicht",
		erstFahrt = env.erstFahrt,
		keinTauschRunde = env.keinTauschRunde,
	})
	local stufeWerte = Regeln.stufe(env.stufe)

	-- Kartenmarken sammeln
	local marken = {
		start = sammler("SpielerStart"),
		chipplatz = sammler("Chipplatz"),
		umzieh = sammler("Umziehplatz"),
		pappfigur = sammler("Pappfigur"),
		masken = sammler("Maskenplatz"),
		anklage = sammler("Anklageplatz"),
		besucherweg = sammler("Besucherweg"),
		pfeile = sammler("Fluchtpfeil"),
		monsterStart = sammler("MonsterStart"),
		monsterWeg = sammler("MonsterWeg"),
	}

	local chipNachFahrt: { [string]: any } = {}
	for _, teil in marken.chipplatz do
		local attr = teil.GetAttribute and teil:GetAttribute("Attraktion")
		if type(attr) == "string" then
			chipNachFahrt[attr] = teil
		end
	end

	local spielerNachId: { [number]: any } = {}
	local aktionsSperre: { [number]: number } = {}
	local wahrsagerinBekommen: { [number]: boolean } = {}
	local wahrsagerinAkt: { [number]: any } = {}
	local nochmalStimmen: { [number]: boolean } = {}

	local phaseSeit = uhr()
	local tauschSeit = 0
	local dunkelBis = 0
	local klatschBis = 0
	local tauschAusgeloest = false
	local hasanOrt = Vector3.new(-60, 0, -60)
	local hasanWegIndex = 1
	local filmPauseBis = 0
	local beendetGemeldet = false

	local function sortierteSpieler(): { any }
		local liste = {}
		for _, p in env.spielerListe() do
			if p and type(p.UserId) == "number" then
				spielerNachId[p.UserId] = p
				regeln.spielerDazu(p.UserId)
				table.insert(liste, p)
			end
		end
		table.sort(liste, function(a, b)
			return a.UserId < b.UserId
		end)
		return liste
	end

	local function setzeKarte(name: string, wert: any)
		if karte and karte.SetAttribute then
			karte:SetAttribute(name, wert)
		end
	end

	local function setzeSpieler(p: any, name: string, wert: any)
		if p and p.SetAttribute then
			p:SetAttribute(name, wert)
		end
	end

	local function sendeAlle(paket: any)
		for _, p in sortierteSpieler() do
			remote:FireClient(p, paket)
		end
	end

	local function aktualisiereOeffentlich()
		local z = regeln.zustand()
		setzeKarte("Phase", z.phase)
		setzeKarte("Akt", z.akt)
		setzeKarte("Fahrt", z.fahrtId or "")
		setzeKarte("FahrtStand", z.fahrtStand)
		setzeKarte("FahrtZiel", z.fahrtZiel)
		setzeKarte("Chips", z.chips)
		setzeKarte("TorOffen", z.torOffen)
		setzeKarte("Riesenrad", z.riesenradErreicht)
		setzeKarte("Dunkel", uhr() < dunkelBis)
		setzeKarte("Klatsch", uhr() < klatschBis)
		if z.gutesEnde ~= nil then
			setzeKarte("GutesEnde", z.gutesEnde)
		end
	end

	local function fluchtpfeileAn(an: boolean)
		for _, pfeil in marken.pfeile do
			if pfeil.SetAttribute then
				pfeil:SetAttribute("Aktiv", an)
			end
			if pfeil.IsA and pfeil:IsA("BasePart") then
				pfeil.Transparency = an and 0.05 or 1
				pfeil.Material = an and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
	end

	local function fahrtPosition(fahrtId: string?): Vector3?
		if not fahrtId then
			return nil
		end
		local teil = chipNachFahrt[fahrtId]
		if teil and teil.Position then
			return teil.Position
		end
		local info = Regeln.FAHRT_NACH_ID[fahrtId]
		if info then
			return Vector3.new(info.ort[1], info.ort[2], info.ort[3])
		end
		return nil
	end

	local function starteFilm(rundeNr: number, dauer: number, wahlIndex: number?)
		local t0 = uhr()
		filmPauseBis = t0 + dauer
		-- Als Attribut speichern, damit auch etwas später verbundene Handys das Intro sicher sehen!
		setzeKarte("FilmRunde", rundeNr)
		setzeKarte("FilmStart", t0)
		setzeKarte("FilmDauer", dauer)
		sendeAlle({
			art = "Film",
			runde = rundeNr,
			start = t0,
			dauer = dauer,
			wahl = wahlIndex or 0,
		})
	end

	local api = {}

	function api.regeln()
		return regeln
	end

	function api.spielerKommt(p: any)
		if not p or type(p.UserId) ~= "number" then
			return
		end
		spielerNachId[p.UserId] = p
		regeln.spielerDazu(p.UserId)
		local startTeile = marken.start
		if #startTeile > 0 then
			local idx = ((p.UserId - 1) % #startTeile) + 1
			if startTeile[idx] and startTeile[idx].Position then
				versetze(p, startTeile[idx].Position, Vector3.new(0, 3.2, 0))
			end
		end
		aktualisiereOeffentlich()
	end

	function api.spielerGeht(p: any)
		if not p or type(p.UserId) ~= "number" then
			return
		end
		local id = p.UserId
		spielerNachId[id] = nil
		aktionsSperre[id] = nil
		nochmalStimmen[id] = nil
		regeln.spielerWeg(id)
		local z = regeln.zustand()
		if z.phase == "Anklage" and #z.spieler > 0 then
			local alle = true
			for _, pid in z.spieler do
				if z.stimmen[pid] == nil then
					alle = false
					break
				end
			end
			if alle then
				api.beendeAnklage()
			end
		elseif z.phase == "Finale" and z.torOffen and #z.spieler > 0 then
			local alleDurch = true
			for _, pid in z.spieler do
				if not z.entkommen[pid] then
					alleDurch = false
					break
				end
			end
			if alleDurch then
				api.abschliessen()
			end
		end
		aktualisiereOeffentlich()
	end

	function api.starteEinlass()
		local liste = sortierteSpieler()
		beendetGemeldet = false
		table.clear(nochmalStimmen)
		fluchtpfeileAn(false)
		for i, p in liste do
			setzeSpieler(p, "Gefangen", false)
			setzeSpieler(p, "Entkommen", false)
			local startTeil = marken.start[((i - 1) % math.max(1, #marken.start)) + 1]
			if startTeil and startTeil.Position then
				versetze(p, startTeil.Position, Vector3.new(0, 3.2, 0))
			end
		end
		if marken.monsterStart[1] and marken.monsterStart[1].Position then
			hasanOrt = marken.monsterStart[1].Position
		end
		phaseSeit = uhr()
		aktualisiereOeffentlich()
		starteFilm(1, 8, 0)
	end

	function api.starteAkt(aktNr: number)
		local liste = sortierteSpieler()
		local fahrt = regeln.starteAkt(aktNr)
		phaseSeit = uhr()
		tauschAusgeloest = false
		table.clear(wahrsagerinBekommen)

		local ids = {}
		for _, p in liste do
			table.insert(ids, p.UserId)
		end
		wahrsagerinAkt = Regeln.wahrsagerinHinweise(ids, fahrt.id, regeln.zustand().saat + aktNr * 31)

		aktualisiereOeffentlich()
		sendeAlle({
			art = "AktStart",
			akt = aktNr,
			fahrt = fahrt.id,
			ziel = fahrt.ziel,
			aufgabe = fahrt.aufgabe,
			solo = regeln.istSolo(),
		})

		-- Zu zweit bekommt jeder einen geheimen Bildauftrag (exakt gleichzeitig und gleich groß)
		if #liste == 2 then
			local jetzt = uhr()
			for i, p in liste do
				local aIdx = ((aktNr + i) % #Regeln.AUFTRAEGE_DUO) + 1
				local paket = Regeln.auftragPaket(jetzt, aktNr, aIdx, i == 1)
				remote:FireClient(p, paket)
			end
		end
	end

	-- Startet den Tausch im laufenden Akt.
	-- DATENSCHUTZ-GARANTIE: Alle Spieler erhalten zur selben Serverzeit ein Paket mit identischen Feldern & Größe.
	function api.loeseTauschAus(wahlSpielerId: number?)
		local z = regeln.zustand()
		if z.phase ~= "Akt" or tauschAusgeloest then
			return false
		end
		tauschAusgeloest = true
		local liste = sortierteSpieler()
		local jetzt = uhr()
		tauschSeit = jetzt
		dunkelBis = jetzt + Regeln.DAUER.TauschDunkel
		local pakete = regeln.starteTausch(jetzt, wahlSpielerId)
		aktualisiereOeffentlich()
		for _, p in liste do
			local paket = pakete[p.UserId]
			if paket then
				remote:FireClient(p, paket)
			end
		end
		return true
	end

	function api.beendeTausch()
		local z = regeln.zustand()
		if z.phase ~= "Tausch" then
			return false
		end
		local liste = sortierteSpieler()
		local jetzt = uhr()
		local pakete = regeln.beendeTausch(jetzt)
		aktualisiereOeffentlich()
		for _, p in liste do
			local paket = pakete[p.UserId]
			if paket then
				remote:FireClient(p, paket)
			end
		end
		return true
	end

	function api.starteAnklage()
		local liste = sortierteSpieler()
		local ziele = regeln.starteAnklage()
		phaseSeit = uhr()
		for i, p in liste do
			local pl = marken.anklage[((i - 1) % math.max(1, #marken.anklage)) + 1]
			if pl and pl.Position then
				versetze(p, pl.Position, Vector3.new(58, 3.2, -62))
			end
		end
		aktualisiereOeffentlich()
		local namen: { [string]: string } = { Niemand = "Niemand" }
		if regeln.istSolo() then
			for _, b in regeln.zustand().besucher do
				namen[b.id] = b.name
			end
		else
			for _, p in liste do
				namen[regeln.spielerSchluessel(p.UserId)] = p.DisplayName
					or p.Name
					or ("Spieler " .. tostring(p.UserId))
			end
		end
		sendeAlle({
			art = "AnklageStart",
			akt = regeln.zustand().akt,
			ziele = ziele,
			namen = namen,
			dauer = Regeln.DAUER.Anklage,
		})
	end

	function api.beendeAnklage()
		local z = regeln.zustand()
		if z.phase ~= "Anklage" then
			return nil
		end
		local erg = regeln.werteAnklageAus()
		aktualisiereOeffentlich()
		sendeAlle({
			art = "AnklageErgebnis",
			gewaehlt = erg.gewaehlt,
			richtig = erg.richtig,
			warHasan = erg.warHasan,
			chips = erg.chips,
			chipAenderung = erg.chipAenderung,
		})
		if erg.richtig and erg.warHasan ~= "Niemand" then
			starteFilm(3, 6, 1)
		end
		if z.akt < Regeln.AKTE then
			api.starteAkt(z.akt + 1)
		else
			api.starteFinale()
		end
		return erg
	end

	function api.starteFinale()
		regeln.starteFinale()
		phaseSeit = uhr()
		fluchtpfeileAn(false)
		aktualisiereOeffentlich()
		starteFilm(4, 7, 0)
		sendeAlle({
			art = "FinaleStart",
			chips = regeln.zustand().chips,
		})
	end

	function api.abschliessen()
		if beendetGemeldet then
			return regeln.zustand().gutesEnde
		end
		beendetGemeldet = true
		local gutesEnde = regeln.beendeRunde()
		aktualisiereOeffentlich()
		starteFilm(gutesEnde and 5 or 6, gutesEnde and 12 or 10, 0)
		for _, p in sortierteSpieler() do
			env.geschafft(p, gutesEnde)
		end
		sendeAlle({
			art = "Ende",
			gutesEnde = gutesEnde,
			chips = regeln.zustand().chips,
		})
		return gutesEnde
	end

	function api.empfange(p: any, daten: any): boolean
		if not p or type(p.UserId) ~= "number" or type(daten) ~= "table" then
			return false
		end
		local id = p.UserId
		local art = daten.art
		if type(art) ~= "string" then
			return false
		end
		local jetzt = uhr()
		local z = regeln.zustand()

		if art == "TauschWahl" then
			if type(daten.annehmen) ~= "boolean" then
				return false
			end
			return regeln.beantworteTausch(id, daten.annehmen)
		end

		if art ~= "Stimme" and art ~= "Nochmal" then
			if aktionsSperre[id] and jetzt - aktionsSperre[id] < 0.3 then
				return false
			end
			aktionsSperre[id] = jetzt
		end

		if art == "FahrtAktion" then
			if z.phase ~= "Akt" or z.gefangene[id] then
				return false
			end
			local zielOrt = fahrtPosition(z.fahrtId)
			local pos = spielerPos(p)
			if pos and zielOrt and abstand(pos, zielOrt) > 48 then
				return false
			end
			local schritt = daten.stoeren == true and -1 or 1
			local ok, fertig = regeln.fahrtAktion(id, schritt)
			if not ok then
				return false
			end
			aktualisiereOeffentlich()
			if fertig then
				api.starteAnklage()
			end
			return true
		elseif art == "Trick" then
			if z.phase ~= "Akt" or type(daten.trick) ~= "string" then
				return false
			end
			local zielId = type(daten.zielId) == "number" and daten.zielId or nil
			local ok, effekt = regeln.nutzeTrick(id, daten.trick, jetzt, zielId)
			if not ok or not effekt then
				return false
			end
			if daten.trick == "LichtAus" then
				dunkelBis = jetzt + Regeln.DAUER.LichtAus
			elseif daten.trick == "Abkuerzung" and #marken.umzieh >= 2 then
				local zielTeil = marken.umzieh[(math.floor(jetzt) % #marken.umzieh) + 1]
				if zielTeil and zielTeil.Position then
					versetze(p, zielTeil.Position)
				end
			end
			klatschBis = jetzt + 3
			aktualisiereOeffentlich()
			sendeAlle(effekt)
			return true
		elseif art == "Wahrsagerin" then
			if z.phase ~= "Akt" or wahrsagerinBekommen[id] then
				return false
			end
			local hinweis = wahrsagerinAkt[id]
			if not hinweis then
				return false
			end
			wahrsagerinBekommen[id] = true
			remote:FireClient(p, {
				art = "Hinweis",
				fahrt = hinweis.fahrt,
				text = hinweis.text,
			})
			return true
		elseif art == "Stimme" then
			if z.phase ~= "Anklage" or type(daten.ziel) ~= "string" then
				return false
			end
			local ok, alle = regeln.stimmeAb(id, daten.ziel)
			if not ok then
				return false
			end
			if alle then
				api.beendeAnklage()
			end
			return true
		elseif art == "Riesenrad" then
			if z.phase ~= "Finale" or z.gefangene[id] then
				return false
			end
			local pos = spielerPos(p)
			local radOrt = Vector3.new(0, 4, -56)
			if pos and abstand(pos, radOrt) > 40 then
				return false
			end
			if not regeln.riesenradFahren(id) then
				return false
			end
			fluchtpfeileAn(true)
			aktualisiereOeffentlich()
			sendeAlle({ art = "TorOffen" })
			return true
		elseif art == "Haupttor" then
			if z.phase ~= "Finale" or not z.torOffen or z.gefangene[id] then
				return false
			end
			local pos = spielerPos(p)
			local torOrt = Vector3.new(0, 4, 74)
			if pos and abstand(pos, torOrt) > 26 then
				return false
			end
			local ok, alleDurch = regeln.erreicheHaupttor(id)
			if not ok then
				return false
			end
			setzeSpieler(p, "Entkommen", true)
			aktualisiereOeffentlich()
			if alleDurch then
				api.abschliessen()
			end
			return true
		elseif art == "KarussellLicht" then
			if type(daten.richtung) ~= "number" then
				return false
			end
			local ok, winkel = regeln.dreheKarussellLicht(id, daten.richtung)
			if not ok then
				return false
			end
			setzeKarte("LichtWinkel", winkel)
			sendeAlle({ art = "KarussellLicht", winkel = winkel })
			return true
		elseif art == "Befreien" then
			if type(daten.zielId) ~= "number" then
				return false
			end
			local zielSpieler = spielerNachId[daten.zielId]
			if not zielSpieler then
				return false
			end
			local posA, posB = spielerPos(p), spielerPos(zielSpieler)
			if posA and posB and abstand(posA, posB) > 14 then
				return false
			end
			return regeln.starteBefreien(id, daten.zielId, jetzt)
		elseif art == "Nochmal" then
			if z.phase ~= "Ende" then
				return false
			end
			nochmalStimmen[id] = true
			return true
		end
		return false
	end

	function api.fange(p: any): boolean
		if not p or type(p.UserId) ~= "number" then
			return false
		end
		local jetzt = uhr()
		if not regeln.fangeSpieler(p.UserId, jetzt) then
			return false
		end
		local g = regeln.zustand().gefangene[p.UserId]
		setzeSpieler(p, "Gefangen", true)
		if g and marken.masken[g.platz] and marken.masken[g.platz].Position then
			versetze(p, marken.masken[g.platz].Position, Vector3.new(0, 3.2, 0))
		end
		sendeAlle({
			art = "Gefangen",
			spielerId = p.UserId,
			platz = g and g.platz or 1,
		})
		return true
	end

	function api.schritt(dt: number)
		local jetzt = uhr()
		local z = regeln.zustand()

		local befreit = regeln.pruefeBefreien(jetzt)
		for _, pid in befreit do
			local sp = spielerNachId[pid]
			if sp then
				setzeSpieler(sp, "Gefangen", false)
			end
			sendeAlle({ art = "Befreit", spielerId = pid })
		end

		if z.phase == "Einlass" then
			if jetzt - phaseSeit >= einlassDauer then
				api.starteAkt(1)
			end
		elseif z.phase == "Tausch" then
			if jetzt - tauschSeit >= Regeln.DAUER.TauschWahl then
				api.beendeTausch()
			end
		elseif z.phase == "Akt" then
			if not tauschAusgeloest and jetzt - phaseSeit >= 20 then
				api.loeseTauschAus(nil)
			elseif regeln.istSolo() and tauschAusgeloest and z.hasan ~= nil and z.tricksUebrig > 0 then
				if jetzt - z.letzterTrick >= Regeln.DAUER.TrickSperre * 2 then
					local trickId = Regeln.TRICK_REIHE[((z.akt + z.tricksUebrig) % #Regeln.TRICK_REIHE) + 1]
					local ok, effekt = regeln.nutzeTrick(nil, trickId, jetzt, nil)
					if ok and effekt then
						klatschBis = jetzt + 3
						sendeAlle(effekt)
					end
				end
			end
			if jetzt - phaseSeit >= Regeln.DAUER.Akt then
				api.starteAnklage()
			end
		elseif z.phase == "Anklage" then
			if jetzt - phaseSeit >= Regeln.DAUER.Anklage then
				api.beendeAnklage()
			end
		elseif z.phase == "Finale" then
			if jetzt >= filmPauseBis then
				local zielSpieler, besteWeite = nil, math.huge
				for _, p in sortierteSpieler() do
					if not z.gefangene[p.UserId] and not z.entkommen[p.UserId] then
						local pos = spielerPos(p)
						if pos then
							local d = abstand(hasanOrt, pos)
							if d < besteWeite then
								besteWeite = d
								zielSpieler = p
							end
						end
					end
				end
				if zielSpieler then
					local pos = spielerPos(zielSpieler)
					if pos then
						local richtung = pos - hasanOrt
						local weite = richtung.Magnitude
						if weite > 0.1 then
							local schrittWeite = math.min(weite, stufeWerte.hasanTempo * dt)
							hasanOrt = hasanOrt + richtung.Unit * schrittWeite
						end
						if abstand(hasanOrt, pos) <= stufeWerte.fangWeite then
							api.fange(zielSpieler)
						end
					end
				elseif #marken.monsterWeg > 0 then
					local punkt = marken.monsterWeg[hasanWegIndex]
					if punkt and punkt.Position then
						local diff = punkt.Position - hasanOrt
						if diff.Magnitude < 2 then
							hasanWegIndex = (hasanWegIndex % #marken.monsterWeg) + 1
						else
							hasanOrt = hasanOrt + diff.Unit * math.min(diff.Magnitude, stufeWerte.hasanTempo * dt)
						end
					end
				end
				setzeKarte("HasanOrt", hasanOrt)
			end
			if jetzt - phaseSeit >= Regeln.DAUER.FinaleMax then
				api.abschliessen()
			end
		end

		aktualisiereOeffentlich()
	end

	return api
end

-- Roblox-Einstieg für Nacht/Kirmes.luau: fügt echte 3D-Knöpfe (ProximityPrompts),
-- leuchtende Zielmarkierungen und die sichtbare 3D-Hasan-Figur hinzu.
function M.start(karte, stufe: string?)
	local Speicher = require(script.Parent.Parent.Speicher)
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Kirmes"
	remote.Parent = ReplicatedStorage

	local steuerung = M.neu({
		karte = karte,
		remote = remote,
		stufe = stufe,
		einlassDauer = 9, -- direkt nach dem 8s-Intro startet Akt 1 ohne 60s Leerlauf
		spielerListe = function()
			return Players:GetPlayers()
		end,
		uhr = function()
			return workspace:GetServerTimeNow()
		end,
		geschafft = function(p, gutesEnde)
			Speicher.geschafft(p, "Kirmes", gutesEnde)
		end,
	})

	-- Leuchtender Gold-Strahl für das aktive Ziel (damit man sich auf der großen Kirmes sofort zurechtfindet)
	local zielSaeule = Instance.new("Part")
	zielSaeule.Name = "KirmesZielLicht"
	zielSaeule.Shape = Enum.PartType.Cylinder
	zielSaeule.Size = Vector3.new(26, 2.2, 2.2)
	zielSaeule.Anchored = true
	zielSaeule.CanCollide = false
	zielSaeule.CanTouch = false
	zielSaeule.CanQuery = false
	zielSaeule.Material = Enum.Material.Neon
	zielSaeule.Color = Color3.fromRGB(255, 204, 88)
	zielSaeule.Transparency = 0.72
	zielSaeule.Parent = karte

	-- 3D-ProximityPrompts an allen 5 Attraktionen, Wahrsagerin, Riesenrad und Haupttor
	local fahrtPrompts: { [string]: ProximityPrompt } = {}
	for _, fInfo in Regeln.FAHRTEN do
		local anker = Instance.new("Part")
		anker.Name = "Aufgabe_" .. fInfo.id
		anker.Size = Vector3.new(3, 3, 3)
		anker.Position = Vector3.new(fInfo.ort[1], 3.5, fInfo.ort[3])
		anker.Anchored = true
		anker.CanCollide = false
		anker.Transparency = 1
		anker.Parent = karte
		local pr = Instance.new("ProximityPrompt")
		pr.ObjectText = fInfo.id
		pr.ActionText = fInfo.aufgabe
		pr.MaxActivationDistance = 16
		pr.RequiresLineOfSight = false
		pr.Enabled = false
		pr.Parent = anker
		pr.Triggered:Connect(function(p)
			steuerung.empfange(p, { art = "FahrtAktion", stoeren = false })
		end)
		fahrtPrompts[fInfo.id] = pr
	end

	-- Wahrsagerin in der Wagenburg
	local wahrAnker = Instance.new("Part")
	wahrAnker.Name = "WahrsagerinPlatz"
	wahrAnker.Size = Vector3.new(3, 3, 3)
	wahrAnker.Position = Vector3.new(-58, 3.5, -56)
	wahrAnker.Anchored = true
	wahrAnker.CanCollide = false
	wahrAnker.Transparency = 1
	wahrAnker.Parent = karte
	local wahrPrompt = Instance.new("ProximityPrompt")
	wahrPrompt.ObjectText = "Wahrsagerin"
	wahrPrompt.ActionText = "Hinweis"
	wahrPrompt.MaxActivationDistance = 14
	wahrPrompt.RequiresLineOfSight = false
	wahrPrompt.Parent = wahrAnker
	wahrPrompt.Triggered:Connect(function(p)
		steuerung.empfange(p, { art = "Wahrsagerin" })
	end)

	-- Finale-Prompts am Riesenrad und am Haupttor
	local radAnker = Instance.new("Part")
	radAnker.Name = "FinaleRiesenrad"
	radAnker.Size = Vector3.new(4, 4, 4)
	radAnker.Position = Vector3.new(0, 3.5, -54)
	radAnker.Anchored = true
	radAnker.CanCollide = false
	radAnker.Transparency = 1
	radAnker.Parent = karte
	local radPrompt = Instance.new("ProximityPrompt")
	radPrompt.ObjectText = "Riesenrad"
	radPrompt.ActionText = "Über den Zaun!"
	radPrompt.MaxActivationDistance = 18
	radPrompt.RequiresLineOfSight = false
	radPrompt.Enabled = false
	radPrompt.Parent = radAnker
	radPrompt.Triggered:Connect(function(p)
		steuerung.empfange(p, { art = "Riesenrad" })
	end)

	local torAnker = Instance.new("Part")
	torAnker.Name = "FinaleHaupttor"
	torAnker.Size = Vector3.new(5, 4, 4)
	torAnker.Position = Vector3.new(0, 3.5, 73)
	torAnker.Anchored = true
	torAnker.CanCollide = false
	torAnker.Transparency = 1
	torAnker.Parent = karte
	local torPrompt = Instance.new("ProximityPrompt")
	torPrompt.ObjectText = "Haupttor"
	torPrompt.ActionText = "Entkommen!"
	torPrompt.MaxActivationDistance = 18
	torPrompt.RequiresLineOfSight = false
	torPrompt.Enabled = false
	torPrompt.Parent = torAnker
	torPrompt.Triggered:Connect(function(p)
		steuerung.empfange(p, { art = "Haupttor" })
	end)

	-- Sichtbare 3D-Hasan-Figur (im Finale aktiv auf der Jagd)
	local hasanModell = baueHasanFigur(karte, Vector3.new(-60, -40, -60))

	remote.OnServerEvent:Connect(function(p, daten)
		steuerung.empfange(p, daten)
	end)
	for _, p in Players:GetPlayers() do
		steuerung.spielerKommt(p)
	end
	Players.PlayerAdded:Connect(function(p)
		steuerung.spielerKommt(p)
	end)
	Players.PlayerRemoving:Connect(function(p)
		steuerung.spielerGeht(p)
	end)

	-- Kurz warten, damit Handys RemoteEvent verbunden haben, dann Intro starten!
	task.wait(0.6)
	steuerung.starteEinlass()

	task.spawn(function()
		local letzte = workspace:GetServerTimeNow()
		while karte.Parent do
			task.wait(0.2)
			local jetzt = workspace:GetServerTimeNow()
			steuerung.schritt(math.clamp(jetzt - letzte, 0.05, 1))
			letzte = jetzt

			-- Prompts, Ziel-Lichtstrahl und 3D-Hasan-Figur aktualisieren
			local phase = karte:GetAttribute("Phase")
			local aktiveFahrt = karte:GetAttribute("Fahrt")
			local torOffen = karte:GetAttribute("TorOffen") == true
			for fId, pr in fahrtPrompts do
				pr.Enabled = (phase == "Akt" and aktiveFahrt == fId)
			end
			radPrompt.Enabled = (phase == "Finale" and not torOffen)
			torPrompt.Enabled = (phase == "Finale" and torOffen)

			if phase == "Akt" and type(aktiveFahrt) == "string" and Regeln.FAHRT_NACH_ID[aktiveFahrt] then
				local o = Regeln.FAHRT_NACH_ID[aktiveFahrt].ort
				zielSaeule.Transparency = 0.72
				zielSaeule.CFrame = CFrame.new(o[1], 13, o[3]) * CFrame.Angles(0, 0, math.pi / 2)
			elseif phase == "Finale" then
				local tx, tz = if torOffen then 0 else 0, if torOffen then 73 else -54
				zielSaeule.Transparency = 0.65
				zielSaeule.Color = torOffen and Color3.fromRGB(110, 240, 140) or Color3.fromRGB(255, 204, 88)
				zielSaeule.CFrame = CFrame.new(tx, 13, tz) * CFrame.Angles(0, 0, math.pi / 2)
			else
				zielSaeule.Transparency = 1
			end

			local hOrt = karte:GetAttribute("HasanOrt")
			if phase == "Finale" and typeof(hOrt) == "Vector3" then
				hasanModell:PivotTo(CFrame.new(hOrt.X, 3.2, hOrt.Z))
			else
				hasanModell:PivotTo(CFrame.new(-60, -40, -60))
			end
		end
	end)

	return steuerung
end

return M
