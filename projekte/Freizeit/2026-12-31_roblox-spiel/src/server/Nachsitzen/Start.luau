-- Server-Steuerung für Nacht 3 „Roans Nachsitzen“.
-- Verbindet die Spielregeln mit src/server/Schule/Start (Lärm, Türen, Alltag/Schwamm/Durchsage/Glocke),
-- der Formerkennung (Kunststunde + Nachsitzen/Erkennen) und Speicher.geschafft(p, "Nachsitzen", gutesEnde).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Regeln = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Regeln"))
local Erkennen = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Erkennen"))

local Nachtpfad = require(script.Parent.Parent.Nachtpfad)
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

local function versetze(p: any, pos: Vector3)
	local c = p and p.Character
	if c and c.PivotTo then
		local ziel = Vector3.new(pos.X, math.abs(pos.Y) < 1 and pos.Y + 3.2 or pos.Y, pos.Z)
		c:PivotTo(CFrame.new(ziel))
	end
end

-- Kern-Controller: läuft im echten Roblox-Server UND in Lune-Tests (mit Mock-Umgebung).
function M.neu(env: {
	weg: any?,
	karte: any,
	remote: any,
	spielerListe: () -> { any },
	uhr: () -> number,
	geschafft: (p: any, gutesEnde: boolean) -> (),
	schule: any?,
	stufe: string?,
	sammler: ((tag: string) -> { any })?,
})
	local weg = env.weg or Nachtpfad.freiesFeld
	local karte = env.karte
	local remote = env.remote
	local uhr = env.uhr
	local schule = env.schule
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

	local regeln = Regeln.neu({ stufe = env.stufe or "Leicht" })
	local stufeWerte = Regeln.stufe(env.stufe)

	local marken = {
		start = sammler("SpielerStart"),
		tafel = sammler("Tafel"),
		hefte = sammler("Heftplatz"),
		maltuer = sammler("Maltuer"),
		kreideort = sammler("Kreideort"),
		bodenfeld = sammler("Bodenfeld"),
		riegel = sammler("Riegel"),
		monsterStart = sammler("MonsterStart"),
		monsterWeg = sammler("MonsterWeg"),
	}

	local spielerNachId: { [number]: any } = {}
	-- Zeit zum Weglaufen: Der Server darf Befreit nicht im nächsten Augenblick
	-- mit Gefangen überschreiben, wenn der Gegner noch am Rückkehrort steht.
	local fangschutzBis: { [number]: number } = {}
	local roanOrt = Vector3.new(0, 4, -55)
	local roanWegIndex = 1
	local roanFangAb = 0
	local roanHoertOrt: Vector3? = nil
	local roanHoertBis = 0
	local roanWischSeit = uhr()
	local roanSeiteSeit = uhr()
	local beendetGemeldet = false
	local letzterTon: { [number]: number } = {}

	-- PlayerRemoving läuft vor dem Entfernen aus GetPlayers(). Empfänger aus der
	-- expliziten Teilnehmerliste lesen; ein Versand darf niemanden erneut anmelden.
	for _, p in env.spielerListe() do
		if p and type(p.UserId) == "number" then
			spielerNachId[p.UserId] = p
			regeln.spielerDazu(p.UserId)
		end
	end
	local function sortierteSpieler(): { any }
		local liste = {}
		for _, p in spielerNachId do
			table.insert(liste, p)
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

	-- Jede Tafelzeichnung öffnet nur die Wände ihres eigenen Raums.
	local function offeneMaltueren(z, jetzt)
		local raeume = {}
		for _, g in z.gemalt do
			if g.form == "Tuer" and (not g.ablauf or g.ablauf > jetzt) then
				raeume[g.raum] = true
			end
		end
		return raeume
	end

	-- GetTagged gibt keine garantierte Reihenfolge. Die beiden Kreidetüren
	-- liegen physisch an den Enden der Karte: Abschnitt 1 Platz 1 / 6 Platz 2.
	local function kreideMarke(abschnitt: number, platz: number)
		for _, m in marken.kreideort do
			if m.GetAttribute and m:GetAttribute("Abschnitt") == abschnitt and m:GetAttribute("Platz") == platz then
				return m
			end
		end
		return nil
	end

	local function nahAn(p: any, marke: any): boolean
		local pos = spielerPos(p)
		return pos ~= nil and marke ~= nil and marke.Position ~= nil and abstand(pos, marke.Position) <= 12
	end

	local function aktualisiereOeffentlich()
		local z = regeln.zustand()
		setzeKarte("Phase", z.phase)
		setzeKarte("Stunde", z.stundeNr)
		setzeKarte("Dunkel", z.dunkel)
		setzeKarte("RoanWelt", z.roanWelt)
		setzeKarte("RoanOrt", roanOrt)
		setzeKarte("Durchsage", z.durchsageAktiv or "")
		setzeKarte("SportFelder", z.sportFelder)
		setzeKarte("SportAusgang", z.sportAusgangOffen)
		setzeKarte("RoterMann", z.roterMannAktiv)
		setzeKarte("MatheRunde", z.matheRunde)
		setzeKarte("MusikToene", z.musikToene)
		setzeKarte("MusikUmriss", uhr() < z.musikUmrissBis)
		setzeKarte("AugeAktiv", uhr() < z.augeBis)
		setzeKarte("KreideBruecke", z.kreideBruecke)
		setzeKarte("KreideDingDraussen", z.kreideDingDraussen)
		local offen = offeneMaltueren(z, uhr())
		for _, m in marken.maltuer do
			if m.SetAttribute and m.GetAttribute then
				local an = offen[m:GetAttribute("Raum")] == true
				if m:GetAttribute("KreideTuerOffen") ~= an then
					m:SetAttribute("KreideTuerOffen", an)
				end
			end
		end
		if z.gutesEnde ~= nil then
			setzeKarte("GutesEnde", z.gutesEnde)
		end
		for _, p in sortierteSpieler() do
			local id = p.UserId
			setzeSpieler(p, "GesichtSeite", regeln.gesichtSeite(id))
			setzeSpieler(p, "Kreide", z.kreide[id] or 0)
			setzeSpieler(p, "Welt", z.welt[id] or "Schule")
			setzeSpieler(p, "Gefangen", z.gefangene[id] ~= nil)
		end
		if schule and schule.alltag then
			if schule.alltag.setzeFelder then
				schule.alltag.setzeFelder(z.sportFelder)
			end
		end
	end

	local function naechsteTafelAbstand(pos: Vector3?): (number, string)
		if not pos or #marken.tafel == 0 then
			return math.huge, ""
		end
		local beste, raum = math.huge, "Klassenzimmer 1a"
		for _, t in marken.tafel do
			if t.Position then
				local d = abstand(pos, t.Position)
				if d < beste then
					beste = d
					local r = t.GetAttribute and t:GetAttribute("Raum")
					if type(r) == "string" then
						raum = r
					end
				end
			end
		end
		return beste, raum
	end

	local function versetzeInWelt(p: any, zielWelt: string)
		if zielWelt == "Kreide" then
			local marke = kreideMarke(1, 1) or marken.kreideort[1]
			local ort = marke and marke.Position or Vector3.new(-30, -117, 0)
			versetze(p, ort)
		else
			local ort = marken.start[1] and marken.start[1].Position or Vector3.new(-48, 3, 16)
			versetze(p, ort)
		end
	end

	local api = {}

	-- Dieselbe serverseitige Autorität wie die anderen Aktionen. Prompt-Signale
	-- öffnen nur in einer passenden Stunde und bei wirklich nahen, aktiven Spielern.
	function api.tafelOeffnen(p: any, tafel: any): boolean
		if not p or spielerNachId[p.UserId] ~= p or not table.find(marken.tafel, tafel) then
			return false
		end
		local z = regeln.zustand()
		local pos = spielerPos(p)
		if
			z.gefangene[p.UserId]
			or (z.phase ~= "Kunst" and z.phase ~= "Mathe" and z.phase ~= "Sport")
			or not pos
			or not tafel.Position
			or abstand(pos, tafel.Position) > 12
		then
			return false
		end
		remote:FireClient(p, { art = "TafelOeffnen" })
		return true
	end

	function api.regeln()
		return regeln
	end

	function api.spielerKommt(p: any)
		if not p or type(p.UserId) ~= "number" then
			return
		end
		spielerNachId[p.UserId] = p
		regeln.spielerDazu(p.UserId)
		if marken.start[1] and marken.start[1].Position then
			versetze(p, marken.start[1].Position)
		end
		aktualisiereOeffentlich()
	end

	function api.spielerGeht(p: any)
		if not p or type(p.UserId) ~= "number" then
			return
		end
		spielerNachId[p.UserId] = nil
		fangschutzBis[p.UserId] = nil
		letzterTon[p.UserId] = nil
		regeln.spielerWeg(p.UserId)
		if schule and schule.weg then
			schule.weg(p)
		end
		aktualisiereOeffentlich()
	end

	function api.starteRunde()
		if weg.leeren then
			weg.leeren()
		end
		beendetGemeldet = false
		table.clear(fangschutzBis)
		table.clear(letzterTon)
		local info = regeln.starteStunde(1)
		local liste = sortierteSpieler()
		for i, p in liste do
			local startTeil = marken.start[((i - 1) % math.max(1, #marken.start)) + 1]
			if startTeil and startTeil.Position then
				versetze(p, startTeil.Position)
			end
		end
		if marken.monsterStart[1] and marken.monsterStart[1].Position then
			roanOrt = marken.monsterStart[1].Position
		end
		if schule and schule.alltag and schule.alltag.setzeStunde then
			schule.alltag.setzeStunde(1)
		end
		aktualisiereOeffentlich()
		sendeAlle({
			art = "StundeStart",
			nr = 1,
			id = info.id,
			aufgabe = info.aufgabe,
		})
	end

	-- Die Regeln ändern Welt/Gefangen logisch. Auch die echten Figuren müssen beim
	-- Gesichtsende wieder oberhalb des Bodens stehen, selbst wenn jemand gerade gefangen war.
	local function gesichtAnzeigen()
		for i, p in sortierteSpieler() do
			if p:GetAttribute("Welt") == "Kreide" or p:GetAttribute("Gefangen") then
				local startTeil = marken.start[((i - 1) % math.max(1, #marken.start)) + 1]
				versetze(p, startTeil and startTeil.Position or Vector3.new(-48, 3, 16))
			end
		end
		aktualisiereOeffentlich()
		sendeAlle({ art = "GesichtStart" })
	end

	function api.weiterNachStunde(stundeNr: number)
		local jetzt = uhr()
		if stundeNr == 1 then
			sendeAlle({ art = "Film", film = "Kunst", dauer = 8, start = uhr() })
			regeln.startePause(jetzt, 2)
		elseif stundeNr == 2 then
			regeln.startePause(jetzt, 3)
		elseif stundeNr == 3 then
			regeln.startePause(jetzt, 4)
		elseif stundeNr == 4 then
			regeln.starteGesicht()
			gesichtAnzeigen()
			return
		end
		aktualisiereOeffentlich()
		sendeAlle({
			art = "PauseStart",
			dauer = Regeln.DAUER.Pause,
			naechste = stundeNr + 1,
		})
	end

	function api.starteStundeDirekt(nr: number)
		local info = regeln.starteStunde(nr)
		if schule and schule.alltag and schule.alltag.setzeStunde then
			schule.alltag.setzeStunde(nr)
		end
		if nr == 4 then
			sendeAlle({ art = "Film", film = "Sport", dauer = 8, start = uhr() })
		end
		aktualisiereOeffentlich()
		sendeAlle({
			art = "StundeStart",
			nr = nr,
			id = info.id,
			aufgabe = info.aufgabe,
		})
	end

	function api.abschliessen(gutesEnde: boolean)
		if beendetGemeldet then
			return
		end
		beendetGemeldet = true
		aktualisiereOeffentlich()
		sendeAlle({
			art = "Film",
			film = gutesEnde and "Gut" or "Schlecht",
			start = uhr(),
			dauer = gutesEnde and 22 or 15,
		})
		for _, p in sortierteSpieler() do
			env.geschafft(p, gutesEnde)
		end
		sendeAlle({
			art = "Ende",
			gutesEnde = gutesEnde,
		})
	end

	-- Schul-Ereignisse aus src/server/Schule anschließen (Lärm, Türen, Durchsage, Pausenglocke)
	function api.verbindeSchule()
		if not schule then
			return
		end
		if schule.laerm and schule.laerm.hoere then
			schule.laerm.hoere(function(ort: Vector3, weite: number)
				-- Lärm lockt Roan an und löst in der Musikstunde 2s Kreideumrisse aus
				roanHoertOrt = ort
				roanHoertBis = uhr() + 6
				local z = regeln.zustand()
				if z.phase == "Musik" and weite > 0 then
					z.musikUmrissBis = uhr() + Regeln.DAUER.MusikUmriss
					sendeAlle({ art = "MusikUmriss", ort = ort, dauer = Regeln.DAUER.MusikUmriss })
					aktualisiereOeffentlich()
				end
			end)
		end
		if schule.tueren and schule.tueren.durch then
			-- Wird von der Verfolgung genutzt, um Türen beim Durchgehen anzustoßen
			setzeKarte("TuerenVerbunden", true)
		end
		if schule.alltag then
			if schule.alltag.hoereDurchsage then
				schule.alltag.hoereDurchsage(function()
					local text = regeln.starteDurchsage(uhr())
					if text then
						aktualisiereOeffentlich()
						sendeAlle({ art = "Durchsage", text = text })
					end
				end)
			end
			if schule.alltag.hoereGlocke then
				schule.alltag.hoereGlocke(function(p: any)
					-- Pausenglocke aus dem Hüpfspiel bringt Roan kurz weg und füllt etwas Kreide auf
					if p and type(p.UserId) == "number" then
						regeln.nimmKreide(p.UserId, 2)
					end
					roanHoertOrt = Vector3.new(0, 4, 0) -- Innenhof
					roanHoertBis = uhr() + 8
					aktualisiereOeffentlich()
				end)
			end
		end
	end

	-- Verarbeitet alle Wünsche vom Handy (streng geprüft: Punktzahl <= 64, 1/Sek, Abstand, Phase).
	-- WICHTIG: Rohe Striche der Spieler werden NIE an andere Spieler weitergeleitet!
	function api.empfange(p: any, daten: any): boolean
		if not p or type(p.UserId) ~= "number" or type(daten) ~= "table" then
			return false
		end
		local id = p.UserId
		if spielerNachId[id] ~= p then
			return false
		end
		local art = daten.art
		if type(art) ~= "string" then
			return false
		end
		local jetzt = uhr()
		local z = regeln.zustand()

		if art == "Malen" then
			if z.phase == "Pause" or z.phase == "Gesicht" or z.phase == "Ende" then
				return false
			end
			local pos = spielerPos(p)
			local dist, raum = naechsteTafelAbstand(pos)
			if dist > 18 then
				remote:FireClient(p, { art = "MalenErgebnis", erkannt = false, grund = "zu_weit" })
				return false
			end
			local okPunkte = Erkennen.pruefeStriche(daten.striche)
			if not okPunkte then
				return false
			end
			local hilfe = regeln.brauchtHilfe(id) and type(daten.hilfe) == "string" and daten.hilfe or nil
			local form = Erkennen.erkenne(daten.striche, hilfe)
			if not form then
				regeln.maleForm(id, "", raum, jetzt)
				remote:FireClient(p, {
					art = "MalenErgebnis",
					erkannt = false,
					brauchtHilfe = regeln.brauchtHilfe(id),
				})
				return false
			end
			local ok, eintrag, stundeFertig = regeln.maleForm(id, form, raum, jetzt)
			if not ok then
				remote:FireClient(p, { art = "MalenErgebnis", erkannt = false, grund = eintrag })
				return false
			end
			-- Nur die SAUBERE Vorlagenform wird an alle gesendet, niemals die rohen Spieler-Striche!
			sendeAlle({
				art = "FormGemalt",
				id = eintrag.id,
				form = form,
				raum = raum,
			})
			aktualisiereOeffentlich()
			if stundeFertig then
				api.weiterNachStunde(z.stundeNr)
			end
			return true
		elseif art == "MusikTon" then
			if z.phase ~= "Musik" or z.gefangene[id] or jetzt - (letzterTon[id] or -math.huge) < 1 then
				return false
			end
			local ok, fertig = regeln.musikTon(id, jetzt)
			if not ok then
				return false
			end
			letzterTon[id] = jetzt
			sendeAlle({ art = "MusikUmriss", dauer = Regeln.DAUER.MusikUmriss })
			aktualisiereOeffentlich()
			if fertig then
				api.weiterNachStunde(3)
			end
			return true
		elseif art == "DurchTuer" then
			if z.gefangene[id] or z.phase == "Gesicht" or z.phase == "Ende" then
				return false
			end
			local ziel = daten.welt
			if ziel == "Kreide" and z.welt[id] == "Schule" and z.phase ~= "Pause" then
				local offen, nah = offeneMaltueren(z, jetzt), false
				local pos = spielerPos(p)
				for _, m in marken.maltuer do
					if
						m.GetAttribute
						and offen[m:GetAttribute("Raum")]
						and nahAn(p, m)
						and pos
						and m.CFrame
						and (pos - m.CFrame.Position):Dot(m.CFrame.LookVector) > 0.3
					then
						nah = true
						break
					end
				end
				if not nah or not kreideMarke(1, 1) then
					return false
				end
			elseif ziel == "Schule" and z.welt[id] == "Kreide" then
				-- Der Rückweg bleibt offen, auch wenn Roan das ursprüngliche Bild
				-- gewischt hat oder inzwischen die Pause begann.
				if not nahAn(p, kreideMarke(1, 1)) and not nahAn(p, kreideMarke(6, 2)) then
					return false
				end
			else
				return false
			end
			if not regeln.wechsleWelt(id, ziel) then
				return false
			end
			local neueWelt = regeln.zustand().welt[id]
			versetzeInWelt(p, neueWelt)
			if neueWelt == "Kreide" then
				remote:FireClient(p, { art = "Film", film = "Kreidewelt", dauer = 6, start = uhr() })
			end
			aktualisiereOeffentlich()
			return true
		elseif art == "SchiebeDing" then
			if not nahAn(p, kreideMarke(6, 2)) or not regeln.schiebeDingHinaus(id) then
				return false
			end
			sendeAlle({ art = "KreideDingDraussen" })
			aktualisiereOeffentlich()
			return true
		elseif art == "TeileKreide" then
			if type(daten.zielId) ~= "number" then
				return false
			end
			local ok = regeln.teileKreide(id, daten.zielId)
			if ok then
				aktualisiereOeffentlich()
			end
			return ok
		elseif art == "NimmKreide" then
			local pos = spielerPos(p)
			if not pos or z.gefangene[id] or z.welt[id] ~= "Schule" or z.phase == "Ende" or z.phase == "Gesicht" then
				return false
			end
			for _, heft in marken.hefte do
				if heft.Position and abstand(pos, heft.Position) <= 10 then
					local ok = regeln.nimmKreide(id, 3)
					if ok then
						aktualisiereOeffentlich()
					end
					return ok
				end
			end
			return false
		elseif art == "WischeRot" then
			-- Prüft Schwamm über Alltag.wischeRot(p) (oder Spieler-Attribut Schwamm)
			local hatSchwamm = false
			if schule and schule.alltag and schule.alltag.wischeRot then
				hatSchwamm = schule.alltag.wischeRot(p)
			elseif p.GetAttribute and p:GetAttribute("Schwamm") == true then
				setzeSpieler(p, "Schwamm", false)
				hatSchwamm = true
			end
			if not hatSchwamm then
				return false
			end
			local ok = regeln.wischeRotenMann(id)
			if ok then
				sendeAlle({ art = "RotGewischt" })
				aktualisiereOeffentlich()
			end
			return ok
		elseif art == "Freiwischen" then
			local dist = naechsteTafelAbstand(spielerPos(p))
			if type(daten.zielId) ~= "number" or z.welt[id] ~= "Schule" or dist > 18 then
				return false
			end
			return regeln.starteFreiwischen(id, daten.zielId, jetzt)
		elseif art == "DurchsageBruch" then
			if type(daten.regel) ~= "string" then
				return false
			end
			local ok = regeln.durchsageGebrochen(id, daten.regel)
			if ok then
				roanHoertOrt = spielerPos(p)
				roanHoertBis = jetzt + 10
				aktualisiereOeffentlich()
			end
			return ok
		elseif art == "Notausgang" then
			if z.phase ~= "Sport" or not z.sportAusgangOffen or z.gefangene[id] then
				return false
			end
			local pos, nah = spielerPos(p), false
			for _, riegel in marken.riegel do
				if pos and riegel.Position and abstand(pos, riegel.Position) <= 12 then
					nah = true
					break
				end
			end
			if not nah then
				remote:FireClient(p, { art = "Hinweis", text = "Geh zum Notausgang.", dauer = 3 })
				return false
			end
			if not regeln.erreicheNotausgang(id) then
				return false
			end
			gesichtAnzeigen()
			return true
		elseif art == "GesichtMalen" then
			if z.phase ~= "Gesicht" or type(daten.seite) ~= "string" then
				return false
			end
			local richtung = nil
			if type(daten.striche) == "table" then
				richtung = Erkennen.erkenneMund(daten.striche)
			elseif daten.richtung == "Hoch" or daten.richtung == "Runter" then
				richtung = daten.richtung
			end
			if not richtung then
				return false
			end
			local ok, ergebnis = regeln.maleGesichtHaelfte(id, daten.seite, richtung)
			if not ok then
				return false
			end
			sendeAlle({ art = "GesichtStand", seite = daten.seite, ergebnis = ergebnis })
			if ergebnis == "GutesEnde" then
				api.abschliessen(true)
			elseif ergebnis == "SchlechtesEnde" then
				api.abschliessen(false)
			end
			aktualisiereOeffentlich()
			return true
		end
		return false
	end

	function api.fange(p: any): boolean
		if not p or type(p.UserId) ~= "number" then
			return false
		end
		local jetzt = uhr()
		if jetzt < (fangschutzBis[p.UserId] or 0) or not regeln.fangeSpieler(p.UserId, jetzt) then
			return false
		end
		versetzeInWelt(p, "Kreide")
		sendeAlle({ art = "GefangenKreide", spielerId = p.UserId })
		aktualisiereOeffentlich()
		return true
	end

	-- Spind und Fundkiste nutzen ab jetzt dieselbe Kreide wie der Zeichen-Controller.
	function api.nimmSchulKreide(p: any, menge: number): boolean
		if not p or p:GetAttribute("Gefangen") or not regeln.nimmKreide(p.UserId, menge) then
			return false
		end
		aktualisiereOeffentlich()
		return true
	end

	function api.schritt(dt: number)
		local jetzt = uhr()
		local zustand = regeln.zustand()
		for _, g in zustand.gefangene do
			if g.retter then
				local dist = naechsteTafelAbstand(spielerPos(spielerNachId[g.retter]))
				if dist > 18 or zustand.welt[g.retter] ~= "Schule" or zustand.gefangene[g.retter] then
					g.retter, g.rettungSeit = nil, nil
				end
			end
		end
		local ereignisse = regeln.tick(jetzt)
		local z = regeln.zustand()

		for _, malId in ereignisse.gewischt do
			sendeAlle({ art = "FormGewischt", id = malId })
		end
		for _, pid in ereignisse.befreit do
			fangschutzBis[pid] = jetzt + 2.5
			local sp = spielerNachId[pid]
			if sp then
				versetzeInWelt(sp, "Schule")
			end
			sendeAlle({ art = "Befreit", spielerId = pid })
		end
		if ereignisse.pauseVorbei then
			roanWischSeit = jetzt
			roanSeiteSeit = jetzt
			local info = Regeln.STUNDEN[z.stundeNr]
			if schule and schule.alltag and schule.alltag.setzeStunde then
				schule.alltag.setzeStunde(z.stundeNr)
			end
			if z.stundeNr == 4 then
				sendeAlle({ art = "Film", film = "Sport", dauer = 8, start = uhr() })
			end
			sendeAlle({ art = "StundeStart", nr = z.stundeNr, id = info.id, aufgabe = info.aufgabe })
		end

		-- Roan: Wegwischen (2s Warnung), Bodenfelder im Sport, Seitenwechsel und Verfolgung
		if z.phase == "Mathe" or z.phase == "Musik" or z.phase == "Sport" then
			if jetzt - roanWischSeit >= stufeWerte.wischPause then
				roanWischSeit = jetzt
				if z.phase == "Sport" then
					local rest = regeln.roanWischeBodenfeld()
					sendeAlle({ art = "WischWarnung", bereich = "Boden", rest = rest })
				elseif #z.gemalt > 0 then
					local ziel = z.gemalt[1]
					if regeln.roanStarteWischen(ziel.id, jetzt) then
						sendeAlle({ art = "WischWarnung", id = ziel.id, form = ziel.form })
					end
				end
			end

			if jetzt - roanSeiteSeit >= 35 then
				roanSeiteSeit = jetzt
				local neueWelt = regeln.roanSeitenwechsel()
				-- Die Kreidewelt liegt physisch unter der Schule. Über eine Decke führt
				-- kein gangbarer Weg; beim Wechsel an einer Marke derselben Welt eintreten.
				local punkte = if neueWelt == "Kreide" then marken.kreideort else marken.monsterStart
				local einstieg = punkte[#punkte]
				if einstieg then
					roanOrt = einstieg.Position
				end
				roanFangAb = jetzt + 1.25 -- Zeit, die neue Silhouette zu sehen
				roanHoertOrt, roanHoertBis, roanWegIndex = nil, 0, 1
				if weg.leeren then
					weg.leeren()
				end
				sendeAlle({ art = "RoanWelt", welt = neueWelt })
			end

			-- Einfache Bewegung auf Lärmort oder nächsten Spieler in derselben Welt (wenn nicht abgelenkt)
			if jetzt >= z.roanAblenkBis then
				local zielPos: Vector3? = nil
				local zielSpieler: any = nil
				if roanHoertOrt and jetzt < roanHoertBis then
					zielPos = roanHoertOrt
				else
					local beste = math.huge
					for _, p in sortierteSpieler() do
						if
							z.welt[p.UserId] == z.roanWelt
							and not z.gefangene[p.UserId]
							and jetzt >= (fangschutzBis[p.UserId] or 0)
						then
							local pos = spielerPos(p)
							if pos then
								local d = abstand(roanOrt, pos)
								if d < beste then
									beste = d
									zielPos = pos
									zielSpieler = p
								end
							end
						end
					end
				end
				local wege = if z.roanWelt == "Kreide" then marken.kreideort else marken.monsterWeg
				if not zielPos and #wege > 0 then
					local w = wege[roanWegIndex]
					if w and w.Position then
						zielPos = w.Position
						if abstand(roanOrt, zielPos) < 2 then
							roanWegIndex = (roanWegIndex % #wege) + 1
						end
					end
				end
				if zielPos then
					local diff = zielPos - roanOrt
					if diff.Magnitude > 0.1 then
						roanOrt = weg.laufen(roanOrt, zielPos, stufeWerte.roanTempo * dt)
					end
					if schule and schule.tueren and schule.tueren.durch then
						schule.tueren.durch(roanOrt)
					end
					if
						zielSpieler
						and jetzt >= roanFangAb
						and abstand(roanOrt, zielPos) <= stufeWerte.fangWeite
						and weg.sicht(roanOrt, zielPos)
					then
						api.fange(zielSpieler)
					end
				end
			end
		end

		aktualisiereOeffentlich()
	end

	return api
end

local ROAN_ASSET = 132523602320311 -- figuren/roan/Roan_Bewegt.glb

-- Nur ein geprüftes, passives Vorlagemodell wird freigegeben, kein sichtbarer
-- Server-Roan: Sichtbarkeit nach Welt/Stunde und Animation bleiben beim Client.
function M.bereinigeRoan(m: Model): boolean
	local knochen = {}
	local teile = 0
	for _, d in m:GetDescendants() do
		if not d:IsDescendantOf(m) then
			continue
		end
		if
			d:IsA("LuaSourceContainer")
			or d:IsA("Humanoid")
			or d:IsA("Animator")
			or d:IsA("AnimationController")
			or d:IsA("ProximityPrompt")
			or d:IsA("ClickDetector")
			or d:IsA("RemoteEvent")
			or d:IsA("RemoteFunction")
			or d:IsA("BindableEvent")
			or d:IsA("BindableFunction")
			or d:IsA("Sound")
		then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			teile += 1
		elseif d:IsA("Bone") then
			knochen[d.Name] = true
		end
	end
	if teile == 0 then
		return false
	end
	local Posen = require(Shared:WaitForChild("RoanPosen"))
	for _, name in Posen.GELENKE do
		if not knochen[name] then
			return false
		end
	end
	return true
end

local function ladeRoanFigur(karte: Instance)
	-- Das Asset gehört genau zu Revision24. Die Ladeanfrage blockiert keine Runde.
	local ok, paket = pcall(function()
		return game:GetService("InsertService"):LoadAsset(ROAN_ASSET)
	end)
	if not ok or not paket then
		return -- Die Clients verwenden bereits die lokale Ersatzfigur.
	end
	if not karte.Parent or not paket:IsA("Model") or not M.bereinigeRoan(paket) then
		paket:Destroy()
		return
	end
	paket.Name = "Roan"
	paket.Parent = ReplicatedStorage
end

-- Roblox-Einstieg für Nacht/Nachsitzen.luau
function M.start(karte, stufe: string?)
	local Speicher = require(script.Parent.Parent.Speicher)
	local Schule = require(script.Parent.Parent.Schule.Start)
	local HandyStart = require(Shared:WaitForChild("HandyStart"))
	local startTor = HandyStart.neu(function()
		return Players:GetPlayers()
	end, function()
		return workspace:GetServerTimeNow()
	end, task.wait)
	local spielBegonnen = false
	karte:SetAttribute("WarteAufHandy", true)
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Nachsitzen"
	remote.Parent = ReplicatedStorage

	local steuerung = M.neu({
		weg = Nachtpfad.fuer(karte),
		karte = karte,
		remote = remote,
		schule = Schule,
		stufe = stufe,
		spielerListe = function()
			return Players:GetPlayers()
		end,
		uhr = function()
			return workspace:GetServerTimeNow()
		end,
		geschafft = function(p, gutesEnde)
			Speicher.geschafft(p, "Nachsitzen", gutesEnde)
		end,
	})

	-- Schul-Dinge (Türen, Spinde, Licht, Brunnen, Alltag) mit der Karte starten
	Schule.start({
		map = karte,
		prompt = function(teil, name, tat, fn)
			local griff = Instance.new("ProximityPrompt")
			griff.ObjectText = name
			griff.ActionText = tat
			griff.MaxActivationDistance = 10
			griff.RequiresLineOfSight = false
			griff.Parent = teil
			griff.Triggered:Connect(fn)
			return griff
		end,
		bereit = function(p)
			return spielBegonnen and p and p:GetAttribute("Gefangen") ~= true
		end,
		nimmKreide = steuerung.nimmSchulKreide,
		spieler = function()
			return Players:GetPlayers()
		end,
		sage = function(p, text, dauer)
			remote:FireClient(p, { art = "Hinweis", text = text, dauer = dauer or 4 })
		end,
		zufall = function(n)
			return math.random(1, math.max(1, n))
		end,
	})
	steuerung.verbindeSchule()

	-- 3D-Prompts an Tafeln (Malen öffnen) und Kreide-Plätzen (Heftplatz)
	for _, tafel in CollectionService:GetTagged("Tafel") do
		if tafel:IsDescendantOf(karte) and tafel:IsA("BasePart") then
			local pr = Instance.new("ProximityPrompt")
			pr.ObjectText = "Tafel"
			pr.ActionText = "Malen"
			pr.MaxActivationDistance = 12
			pr.RequiresLineOfSight = false
			pr.Parent = tafel
			pr.Triggered:Connect(function(p)
				if spielBegonnen then
					steuerung.tafelOeffnen(p, tafel)
				end
			end)
		end
	end
	for _, kreideOrt in CollectionService:GetTagged("Heftplatz") do
		if kreideOrt:IsDescendantOf(karte) and kreideOrt:IsA("BasePart") then
			local pr = Instance.new("ProximityPrompt")
			pr.ObjectText = "Kreide"
			pr.ActionText = "Nehmen"
			pr.MaxActivationDistance = 10
			pr.RequiresLineOfSight = false
			pr.Parent = kreideOrt
			pr.Triggered:Connect(function(p)
				if spielBegonnen then
					steuerung.empfange(p, { art = "NimmKreide" })
				end
			end)
		end
	end

	-- 3D-Roan-Figur nebenher laden
	task.spawn(ladeRoanFigur, karte)

	remote.OnServerEvent:Connect(function(p, daten)
		if type(daten) == "table" and daten.art == "HandyBereit" then
			startTor.melden(p)
		elseif spielBegonnen then
			steuerung.empfange(p, daten)
		end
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

	-- Eine langsame Handy-Oberfläche darf nicht das ganze Intro verpassen.
	startTor.warte()
	karte:SetAttribute("WarteAufHandy", false)
	spielBegonnen = true
	-- Intro-Szene über Attribute auslösen, damit jedes Handy sie sicher sieht
	karte:SetAttribute("FilmName", "Intro")
	karte:SetAttribute("FilmDauer", 8)
	-- Startzeit zuletzt: sie signalisiert dem Client, dass alle Filmdaten vorliegen.
	karte:SetAttribute("FilmStart", workspace:GetServerTimeNow())
	steuerung.starteRunde()

	task.spawn(function()
		local letzte = workspace:GetServerTimeNow()
		while karte.Parent do
			task.wait(0.2)
			local jetzt = workspace:GetServerTimeNow()
			steuerung.schritt(math.clamp(jetzt - letzte, 0.05, 1))
			letzte = jetzt
		end
	end)

	return steuerung
end

return M
