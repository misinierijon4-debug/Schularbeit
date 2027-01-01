-- Server-Steuerung für Nacht 3 „Roans Nachsitzen“.
-- Verbindet die Spielregeln mit src/server/Schule/Start (Lärm, Türen, Alltag/Schwamm/Durchsage/Glocke),
-- der Formerkennung (Kunststunde + Nachsitzen/Erkennen) und Speicher.geschafft(p, "Nachsitzen", gutesEnde).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Regeln = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Regeln"))
local Erkennen = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Erkennen"))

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
		local ziel = Vector3.new(pos.X, pos.Y < 1 and pos.Y + 3.2 or pos.Y, pos.Z)
		c:PivotTo(CFrame.new(ziel))
	end
end

-- Kern-Controller: läuft im echten Roblox-Server UND in Lune-Tests (mit Mock-Umgebung).
function M.neu(env: {
	karte: any,
	remote: any,
	spielerListe: () -> { any },
	uhr: () -> number,
	geschafft: (p: any, gutesEnde: boolean) -> (),
	schule: any?,
	stufe: string?,
	sammler: ((tag: string) -> { any })?,
})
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
		maltuer = sammler("Maltuer"),
		kreideort = sammler("Kreideort"),
		bodenfeld = sammler("Bodenfeld"),
		riegel = sammler("Riegel"),
		monsterStart = sammler("MonsterStart"),
		monsterWeg = sammler("MonsterWeg"),
	}

	local spielerNachId: { [number]: any } = {}
	local roanOrt = Vector3.new(0, 4, -55)
	local roanWegIndex = 1
	local roanHoertOrt: Vector3? = nil
	local roanHoertBis = 0
	local roanWischSeit = uhr()
	local roanSeiteSeit = uhr()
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
		if z.gutesEnde ~= nil then
			setzeKarte("GutesEnde", z.gutesEnde)
		end
		for _, p in sortierteSpieler() do
			local id = p.UserId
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
			return 0, "Klassenzimmer 1a"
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
			local ort = marken.kreideort[1] and marken.kreideort[1].Position or Vector3.new(-30, -118, 0)
			versetze(p, ort)
		else
			local ort = marken.start[1] and marken.start[1].Position or Vector3.new(-48, 3, 16)
			versetze(p, ort)
		end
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
		regeln.spielerWeg(p.UserId)
		if schule and schule.weg then
			schule.weg(p)
		end
		aktualisiereOeffentlich()
	end

	function api.starteRunde()
		beendetGemeldet = false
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

	function api.weiterNachStunde(stundeNr: number)
		local jetzt = uhr()
		if stundeNr == 1 then
			sendeAlle({ art = "Film", film = "Kunst", dauer = 8 })
			regeln.startePause(jetzt, 2)
		elseif stundeNr == 2 then
			regeln.startePause(jetzt, 3)
		elseif stundeNr == 3 then
			regeln.startePause(jetzt, 4)
		elseif stundeNr == 4 then
			regeln.starteGesicht()
			sendeAlle({ art = "GesichtStart" })
			aktualisiereOeffentlich()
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
			sendeAlle({ art = "Film", film = "Sport", dauer = 8 })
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
			if pos and #marken.tafel > 0 and dist > 18 then
				return false
			end
			local okPunkte = Erkennen.pruefeStriche(daten.striche)
			if not okPunkte then
				return false
			end
			local hilfe = regeln.brauchtHilfe(id) and type(daten.hilfe) == "string" and daten.hilfe or nil
			local form = Erkennen.erkenne(daten.striche, hilfe)
			if not form then
				regeln.maleForm(id, "", raum, jetzt, false)
				remote:FireClient(p, {
					art = "MalenErgebnis",
					erkannt = false,
					brauchtHilfe = regeln.brauchtHilfe(id),
				})
				return false
			end
			local istPflicht = daten.pflicht == true
			local ok, eintrag, stundeFertig = regeln.maleForm(id, form, raum, jetzt, istPflicht)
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
			if z.phase ~= "Musik" then
				return false
			end
			local ok, fertig = regeln.musikTon(id, jetzt)
			if not ok then
				return false
			end
			sendeAlle({ art = "MusikUmriss", dauer = Regeln.DAUER.MusikUmriss })
			aktualisiereOeffentlich()
			if fertig then
				api.weiterNachStunde(3)
			end
			return true
		elseif art == "DurchTuer" then
			local ziel = daten.welt == "Kreide" and "Kreide" or (daten.welt == "Schule" and "Schule" or nil)
			if not regeln.wechsleWelt(id, ziel) then
				return false
			end
			local neueWelt = regeln.zustand().welt[id]
			versetzeInWelt(p, neueWelt)
			if neueWelt == "Kreide" then
				remote:FireClient(p, { art = "Film", film = "Kreidewelt", dauer = 6 })
			end
			aktualisiereOeffentlich()
			return true
		elseif art == "SchiebeDing" then
			if not regeln.schiebeDingHinaus(id) then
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
			local ok = regeln.nimmKreide(id, 3)
			if ok then
				aktualisiereOeffentlich()
			end
			return ok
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
			if type(daten.zielId) ~= "number" then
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
			if not regeln.erreicheNotausgang(id) then
				return false
			end
			aktualisiereOeffentlich()
			sendeAlle({ art = "GesichtStart" })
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
		if not regeln.fangeSpieler(p.UserId, uhr()) then
			return false
		end
		versetzeInWelt(p, "Kreide")
		sendeAlle({ art = "GefangenKreide", spielerId = p.UserId })
		aktualisiereOeffentlich()
		return true
	end

	function api.schritt(dt: number)
		local jetzt = uhr()
		local ereignisse = regeln.tick(jetzt)
		local z = regeln.zustand()

		for _, malId in ereignisse.gewischt do
			sendeAlle({ art = "FormGewischt", id = malId })
		end
		for _, pid in ereignisse.befreit do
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
				sendeAlle({ art = "Film", film = "Sport", dauer = 8 })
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
						if z.welt[p.UserId] == z.roanWelt and not z.gefangene[p.UserId] then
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
				if not zielPos and #marken.monsterWeg > 0 then
					local w = marken.monsterWeg[roanWegIndex]
					if w and w.Position then
						zielPos = w.Position
						if abstand(roanOrt, zielPos) < 2 then
							roanWegIndex = (roanWegIndex % #marken.monsterWeg) + 1
						end
					end
				end
				if zielPos then
					local diff = zielPos - roanOrt
					if diff.Magnitude > 0.1 then
						roanOrt = roanOrt + diff.Unit * math.min(diff.Magnitude, stufeWerte.roanTempo * dt)
					end
					if schule and schule.tueren and schule.tueren.durch then
						schule.tueren.durch(roanOrt)
					end
					if zielSpieler and abstand(roanOrt, zielPos) <= stufeWerte.fangWeite then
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

local function ladeRoanFigur(karte: Instance): Model
	local ok, paket = pcall(function()
		return game:GetService("InsertService"):LoadAsset(ROAN_ASSET)
	end)
	if ok and paket then
		local m = paket:FindFirstChildOfClass("Model") or paket
		m.Name = "RoanFigur"
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		m.Parent = karte
		if paket ~= m then
			paket:Destroy()
		end
		return m
	end
	-- Einfacher Ersatz, falls LoadAsset fehlschlägt
	local m = Instance.new("Model")
	m.Name = "RoanFigur"
	local p = Instance.new("Part")
	p.Name = "Torso"
	p.Size = Vector3.new(2, 7.5, 1.4)
	p.Anchored = true
	p.CanCollide = false
	p.Color = Color3.fromRGB(36, 40, 42)
	p.Material = Enum.Material.Slate
	p.Parent = m
	m.PrimaryPart = p
	m.Parent = karte
	return m
end

-- Roblox-Einstieg für Nacht/Nachsitzen.luau
function M.start(karte, stufe: string?)
	local Speicher = require(script.Parent.Parent.Speicher)
	local Schule = require(script.Parent.Parent.Schule.Start)
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Nachsitzen"
	remote.Parent = ReplicatedStorage

	local steuerung = M.neu({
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
			return p and p:GetAttribute("Gefangen") ~= true
		end,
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
				remote:FireClient(p, { art = "TafelOeffnen" })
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
				steuerung.empfange(p, { art = "NimmKreide" })
			end)
		end
	end

	-- 3D-Roan-Figur nebenher laden
	local roanModell: Model? = nil
	task.spawn(function()
		roanModell = ladeRoanFigur(karte)
	end)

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

	task.wait(0.6)
	-- Intro-Szene über Attribute auslösen, damit jedes Handy sie sicher sieht
	karte:SetAttribute("FilmName", "Intro")
	karte:SetAttribute("FilmStart", workspace:GetServerTimeNow())
	karte:SetAttribute("FilmDauer", 8)
	steuerung.starteRunde()

	task.spawn(function()
		local letzte = workspace:GetServerTimeNow()
		while karte.Parent do
			task.wait(0.2)
			local jetzt = workspace:GetServerTimeNow()
			steuerung.schritt(math.clamp(jetzt - letzte, 0.05, 1))
			letzte = jetzt
			local rOrt = karte:GetAttribute("RoanOrt")
			if roanModell and typeof(rOrt) == "Vector3" then
				roanModell:PivotTo(CFrame.new(rOrt.X, 4, rOrt.Z))
			end
		end
	end)

	return steuerung
end

return M
