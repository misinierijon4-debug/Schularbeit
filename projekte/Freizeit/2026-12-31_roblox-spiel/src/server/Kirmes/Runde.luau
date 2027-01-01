-- Hasans Kirmes, ein Akt: Ankunft, Budengasse mit Tausch und zwei Tricks, Anklage im Zelt, Ende. Der Server entscheidet alles.
-- GEHEIM ist nur die Variable „taeter“: Sie steht in keinem Attribut, und jeder bekommt zur selben Zeit gleich aussehende Post.
-- Läuft nicht von selbst los: Erst start() beginnt etwas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Zahlen, Bahn = require(Shared.Kirmes.Zahlen), require(Shared.Kirmes.Bahn)
local KirmesFilm = require(Shared.Level.KirmesFilm)
local Figur = require(script.Parent.Figur)
local HasanKI = require(script.Parent.Hasan)
local Besucher = require(script.Parent.Besucher)
local Tricks = require(script.Parent.Tricks)
local Anklage = require(script.Parent.Anklage)
local Spiegel = require(script.Parent.Spiegel)
local Geisterbahn = require(script.Parent.Geisterbahn)
local Stationen = require(script.Parent.Stationen)
local Funde = require(script.Parent.Funde)
local Grusel = require(script.Parent.Grusel)
local flach = Vector3.new(1, 0, 1)
local M = {}

-- opt.zufall(): 0 bis 1, opt.tausch(): niemand?, wer (beide nur für Tests), opt.geschafft(gut): genau einmal je Runde, opt.beginn(): vor der ersten Runde
function M.start(karte, opt)
	opt = opt or {}
	local wuerfel = opt.zufall or math.random
	local function zufall(a, b)
		return a + (b - a) * wuerfel()
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Kirmes"
	remote.Parent = ReplicatedStorage
	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function setze(name, wert)
		karte:SetAttribute(name, wert)
	end

	local phase, phaseSeit, runde = "Start", jetzt(), 0
	local taeter -- "s:Name", "b:3" oder "niemand". Verlässt den Server erst nach dem Urteil
	local stand = {} -- Spieler -> eigene Werte
	local film -- { nr, stimmen = {}, ende }
	local angebot -- { p, bis, ja }
	local hasan, tricks, besucher, wahl, ordner
	local masken = {}
	local stationen, funde, grusel, bahn
	local bahngaeste, ausgestiegen = false, {}
	local reihe, station, muenze = {}, 0, false -- Reihenfolge der drei Aufgaben, die laufende, Glücksmünze
	local ente = { ort = Vector3.zero, da = false }
	local uhr, treffer, ziel, fertig, trickzahl, rolle = 0, 0, 0, false, 0, nil
	local verdaechtige = {}
	local urteil
	local nochmal = false
	local loesung -- erst am Ende der Runde gesetzt, dann darf es jeder wissen

	------------------------------------------------------------------ Spieler
	local function wurzel(p)
		local c = p.Character
		return c and c.PrimaryPart
	end
	local function id(p)
		return "s:" .. p.Name
	end
	local function alle()
		return Players:GetPlayers()
	end
	-- Jedem einzeln, immer allen im selben Augenblick
	local function sende(name, daten, eigenes)
		for _, p in alle() do
			remote:FireClient(p, name, eigenes and eigenes(p) or daten)
		end
	end
	local function werte(p)
		if not stand[p] then
			stand[p] = { baelle = 0, wurf = -9, korb = 0, dunkel = 0, stimme = -9 }
		end
		return stand[p]
	end
	local function baelle(p, n)
		werte(p).baelle = n
		p:SetAttribute("Baelle", n)
	end
	local function sicht()
		local liste = {}
		for _, p in alle() do
			local w = wurzel(p)
			if w then
				local v = w.AssemblyLinearVelocity
				table.insert(liste, {
					p = p,
					ort = w.Position,
					blick = w.CFrame.LookVector,
					tempo = (v * flach).Magnitude,
					dunkel = werte(p).dunkel > jetzt(),
				})
			end
		end
		return liste
	end
	local function inGasse(ort)
		local G = Zahlen.GASSE
		return ort.X >= G.x1 - 1 and ort.X <= G.x2 + 1 and ort.Z >= G.z1 - 1 and ort.Z <= G.z2 + 1
	end
	local function imZelt(ort)
		return ((ort - Vector3.new(Zahlen.ZELT.mitte[1], 0, Zahlen.ZELT.mitte[2])) * flach).Magnitude
			<= Zahlen.ZELT.radius
	end
	local function fest(an)
		for _, p in alle() do
			local w = wurzel(p)
			if w then
				w.Anchored = an
			end
		end
	end
	local function marken(tag)
		local liste = {}
		for _, o in karte:GetDescendants() do
			if o:HasTag(tag) then
				table.insert(liste, o)
			end
		end
		return liste
	end
	local plaetze = { Start = marken("SpielerStart"), Zelt = marken("Anklageplatz") }
	local function versetze(p, nr, art)
		local w, platz = wurzel(p), plaetze[art][(nr - 1) % #plaetze[art] + 1]
		if not w or not platz then
			return
		end
		local ort = platz.CFrame.Position * flach + Vector3.new(0, 3.1, 0)
		local blick = art == "Start" and Vector3.new(0, 3.1, 0) or Vector3.new(58, 3.1, -71)
		w.AssemblyLinearVelocity = Vector3.zero
		p.Character:PivotTo(CFrame.lookAt(ort, blick))
		local mensch = p.Character:FindFirstChildOfClass("Humanoid")
		if mensch then
			mensch.WalkSpeed = Zahlen.TEMPO
		end
	end

	local function wechsle(name, dauer)
		phase, phaseSeit = name, jetzt()
		setze("PhaseEnde", dauer and phaseSeit + dauer or 0)
		setze("Phase", name)
	end
	local function seit()
		return jetzt() - phaseSeit
	end

	------------------------------------------------------------------ Filme
	-- nr: 0 = Vorspann, sonst die Nummer aus KirmesFilm.runden. Der Server wartet auf kein Handy
	local function zeige(nr, o)
		o = o or {}
		local dauer = nr == 0 and (o.kurz and KirmesFilm.kurz or KirmesFilm.dauer) or KirmesFilm.runden[nr].dauer
		local gaeste = {}
		for _, p in alle() do
			if wurzel(p) and #gaeste < 4 then
				table.insert(gaeste, id(p))
			end
		end
		if o.gast then -- im Einzelspiel steht der enttarnte Besucher mit im Bild
			while #gaeste > 3 do
				table.remove(gaeste)
			end
			table.insert(gaeste, o.gast)
		end
		if #gaeste == 0 then
			return
		end
		fest(true)
		local beginn = jetzt() + 0.5
		film = { nr = nr, stimmen = {}, ende = beginn + dauer, aus = false }
		local los = math.floor(zufall(0, 999))
		sende("Film", nil, function(p)
			local darf = o.fuer == nil or o.fuer == id(p)
			return {
				nr = nr,
				start = beginn,
				kurz = o.kurz == true,
				los = los,
				gaeste = gaeste,
				wahl = darf and o.wahl and table.find(gaeste, o.wahl) or 0,
				sicht = nr ~= 2 or (o.fuer ~= nil and darf),
			}
		end)
		while not film.aus and jetzt() < film.ende do
			task.wait(0.1)
		end
		if film.aus then
			sende("FilmAus", {})
		end
		film = nil
		fest(false)
	end
	local function ueberspringen(p)
		if not film or film.nr == 2 then
			return
		end
		film.stimmen[p] = true
		for _, q in alle() do
			if not film.stimmen[q] then
				return
			end
		end
		film.aus = true
	end

	------------------------------------------------------------------ Masken und Bälle
	for _, o in karte.Budengasse:GetChildren() do
		local platz = string.find(o:GetAttribute("Bauteil") or "", "^Maske") and o:FindFirstChild("Platz")
		local ort = platz and platz.CFrame.Position
		if ort and ort.Z < 25 and ort.X < 64 then
			table.insert(masken, { modell = o, ort = ort, blinzelt = 0, liegt = 0 })
			o:SetAttribute("Ziel", true)
		end
	end
	table.sort(masken, function(a, b)
		return a.ort.X < b.ort.X
	end)
	local naechste
	local function dran(name)
		return not fertig and reihe[station] == name
	end
	local function zaehle(neu)
		treffer = math.clamp(neu, 0, ziel)
		setze("Treffer", treffer)
		if treffer >= ziel and not fertig then
			naechste()
		end
	end
	-- Ein Treffer ist verloren: Eine Maske steht wieder auf. Wer es geschafft hat, verliert nichts mehr
	local function rueckschlag(n)
		if fertig then
			return
		end
		if muenze then
			muenze = false
			setze("Muenze", false)
			sende("Muenze", {})
			return
		end
		if not dran("Masken") then
			stationen.rueck(n)
			return
		end
		zaehle(treffer - n)
		for _, m in masken do
			if n > 0 and m.liegt > 0 then
				m.liegt = 0
				m.modell:SetAttribute("Liegt", false)
				n -= 1
			end
		end
	end
	local function blinzle(dt)
		local B = Zahlen.BLINZELN
		local an = 0
		for _, m in masken do
			if m.liegt > 0 then
				m.liegt -= dt
				if m.liegt <= 0 then
					m.modell:SetAttribute("Liegt", false)
				end
			end
			if m.blinzelt > 0 then
				m.blinzelt -= dt
				if m.blinzelt <= 0 or not dran("Masken") then
					m.blinzelt = 0
					m.modell:SetAttribute("Blinzelt", false)
				else
					an += 1
				end
			end
		end
		if not dran("Masken") or an >= B.zugleich[math.clamp(#alle(), 1, 4)] then
			return
		end
		local frei = {}
		for _, m in masken do
			if m.blinzelt <= 0 and m.liegt <= 0 then
				table.insert(frei, m)
			end
		end
		if #frei > 0 then
			local m = frei[math.floor(zufall(1, #frei + 0.999))]
			m.blinzelt = zufall(B.dauer[1], B.dauer[2])
			m.modell:SetAttribute("Blinzelt", true)
		end
	end
	local function koerbe(dt, liste)
		local K = Zahlen.KORB
		for _, s in liste do
			local w, nah = werte(s.p), false
			for _, k in K.orte do
				nah = nah or ((s.ort - Vector3.new(k[1], 0, k[2])) * flach).Magnitude <= K.nah
			end
			w.korb = nah and dran("Masken") and w.baelle == 0 and w.korb + dt or 0
			if w.korb >= K.dauer then
				baelle(s.p, K.baelle)
			end
		end
	end
	local function wirf(p, richtung)
		local w, r = werte(p), wurzel(p)
		if
			phase ~= "Fahrt"
			or film
			or not r
			or not dran("Masken")
			or w.baelle <= 0
			or jetzt() - w.wurf < Zahlen.WURF.pause
		then
			return
		end
		if
			typeof(richtung) ~= "Vector3"
			or not (math.abs(richtung.Magnitude - 1) < 0.01)
			or not inGasse(r.Position)
		then
			return
		end
		-- Der Wurf geht dahin, wohin die Figur schaut. Nach hinten werfen kann niemand
		if
			(richtung * flach).Magnitude > 0.2
			and (richtung * flach).Unit:Dot((r.CFrame.LookVector * flach).Unit) < 0.5
		then
			return
		end
		w.wurf = jetzt()
		baelle(p, w.baelle - 1)
		local von = r.Position + Vector3.new(0, Zahlen.WURF.kopf, 0)
		local orte = {}
		for i, m in masken do
			orte[i] = m.liegt <= 0 and m.ort or false
		end
		orte[#masken + 1] = ente.da and ente.ort or false
		local nr, zeit = Bahn.treffer(von, richtung, orte)
		sende("Ball", { von = von, richtung = richtung, dauer = zeit, treffer = nr ~= nil })
		if not nr then
			return
		end
		local m, diese = masken[nr], runde
		task.delay(zeit, function()
			if runde ~= diese or phase ~= "Fahrt" or not dran("Masken") then
				return
			end
			if nr > #masken then -- die goldene Ente
				if ente.da then
					ente.da = false
					ente.teil:Destroy()
					sende("Fund", { art = "Ente", ort = ente.ort, nr = 1 })
					zaehle(treffer + Zahlen.ENTE.bringt)
				end
				return
			end
			if m.liegt > 0 then
				return
			end
			if m.blinzelt > 0 then
				m.blinzelt, m.liegt = 0, Zahlen.BLINZELN.liegt
				m.modell:SetAttribute("Blinzelt", false)
				m.modell:SetAttribute("Liegt", true)
				if not fertig then
					zaehle(treffer + 1)
				end
			else
				rueckschlag(1)
				sende("Falsch", { ort = m.ort })
			end
		end)
	end

	-- Die Reihenfolge ist jede Runde anders, zwei gleiche Aufgaben hintereinander gibt es nicht
	local function stelleEnte()
		local E = Zahlen.ENTE
		local ort = E.orte[math.floor(zufall(1, #E.orte + 0.999))]
		ente.ort, ente.da = Vector3.new(ort[1], E.hoehe, ort[2]), true
		local p = Instance.new("Part")
		p.Name, p.Shape, p.Size = "Ente", Enum.PartType.Ball, Vector3.one
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Color, p.Material = Color3.fromRGB(240, 190, 60), Enum.Material.Metal
		p.CFrame = CFrame.new(ente.ort)
		p.Parent = ordner
		ente.teil = p
	end
	function naechste()
		station += 1
		if ente.da then
			ente.da = false
			ente.teil:Destroy()
		end
		local name = reihe[station]
		if station > 1 then
			sende("Geschafft", { nr = station - 1 })
		end
		treffer = 0
		setze("Treffer", 0)
		if not name then
			fertig = true
			stationen.ende()
			setze("Station", "")
			setze("Fertig", true)
			return
		end
		ziel = stationen.start(name) or Zahlen.ZIEL[math.clamp(#alle(), 1, 4)]
		setze("Ziel", ziel)
		if name == "Masken" then
			stelleEnte()
		end
		setze("Station", name)
	end

	------------------------------------------------------------------ Hasan, Tausch und Tricks
	local figur
	local function orte()
		local liste = {}
		for _, s in sicht() do
			liste[id(s.p)] = s.ort
		end
		for nr in besucher and besucher.liste or {} do
			liste["b:" .. nr] = besucher.ort(nr)
		end
		liste.hasan = hasan.ort()
		return liste
	end
	local function spielerVon(wer)
		for _, p in alle() do
			if id(p) == wer then
				return p
			end
		end
		return nil
	end
	-- Jeder erfährt zur selben Zeit, wie viele Tricks er noch hat. Bei allen außer einem steht da 0
	local function rollen()
		sende("Rolle", nil, function(p)
			return { tricks = rolle and id(p) == taeter and Zahlen.TRICK.anzahl - trickzahl or 0 }
		end)
	end
	local letzterTrick, naechster, sucht = 0, math.huge, 0
	local function trick(was)
		trickzahl += 1
		letzterTrick = uhr
		naechster = uhr
			+ zufall(Zahlen.TRICK.zweiter[1], Zahlen.TRICK.zweiter[2])
			+ (rolle and Zahlen.TRICK.mensch or 0)
		sucht = 0
		tricks.mache(was)
		if was.art == "Licht" then
			for _, s in sicht() do
				if ((s.ort - was.ort) * flach).Magnitude <= Zahlen.TRICK.dunkelweite then
					werte(s.p).dunkel = jetzt() + Zahlen.TRICK.dunkel
				end
			end
		end
		if was.art ~= "Weiche" and was.art ~= "Spiegel" then
			rueckschlag(1)
		end
		rollen()
	end
	local function tausche()
		local leute, drin = alle(), {}
		for _, p in leute do
			if wurzel(p) then
				table.insert(drin, p)
			end
		end
		-- Beide Zahlen werden immer gezogen, damit danach alles gleich weitergeht
		local keiner, wer = wuerfel() < Zahlen.TAUSCH.niemand, wuerfel()
		if opt.tausch then
			keiner, wer = opt.tausch()
		end
		taeter = "niemand"
		if #drin == 0 then
			return
		end
		hasan.halte(true)
		local vorher = jetzt()
		-- Bei der Geisterbahn laufen zu zweit zwei Gäste mit. Auch sie können die Maske tragen.
		local duo = bahn and bahngaeste and #drin >= 2
		if besucher and (not duo or wer >= 0.75) then
			if duo then
				wer = (wer - 0.75) * 4
			end
			if not keiner then
				taeter = "b:" .. math.floor(1 + wer * #besucher.liste * 0.9999)
			end
			zeige(2)
		else
			if duo then
				wer = wer / 0.75
			end
			local p = drin[math.floor(1 + wer * #drin * 0.9999)]
			angebot = { p = not keiner and p or nil, bis = jetzt() + Zahlen.TAUSCH.antwort, ja = false }
			local fuer = not keiner and id(p) or ""
			zeige(2, { fuer = fuer, wahl = fuer })
			if angebot.ja and angebot.p.Parent then
				taeter, rolle = id(angebot.p), true
			end
			angebot = nil
		end
		if besucher then
			besucher.verschiebe(jetzt() - vorher)
		end
		stationen.verschiebe(jetzt() - vorher)
		hasan.halte(false)
		letzterTrick = uhr
		naechster = uhr + zufall(Zahlen.TRICK.erster[1], Zahlen.TRICK.erster[2]) + (rolle and Zahlen.TRICK.mensch or 0)
		rollen()
	end
	-- Der getauschte Spieler zieht selbst am Faden
	local function wunsch(p)
		local r = wurzel(p)
		if
			phase ~= "Fahrt"
			or film
			or not rolle
			or id(p) ~= taeter
			or not r
			or trickzahl >= Zahlen.TRICK.anzahl
			or uhr - letzterTrick < (trickzahl > 0 and Zahlen.TRICK.pause or Zahlen.TRICK.zuerst)
		then
			return
		end
		if bahn and bahn.verdrehe then
			if not fertig then
				bahn.verdrehe(r.Position)
			end
			return
		end
		if bahn then
			if
				not fertig
				and Geisterbahn.drin(r.Position)
				and ((r.Position - Zahlen.GEIST.hebel) * flach).Magnitude <= Zahlen.TRICK.nah
				and bahn.trick()
			then
				trick({ art = "Weiche", ort = Zahlen.GEIST.hebel })
			end
			return
		end
		local was = tricks.ziel(r.Position, Zahlen.TRICK.nah)
		if was then
			trick(was)
		end
	end
	-- Wer einen Trick zu spät oder gar nicht macht, dem nimmt Hasan es ab. Ergebnis: Besucher, die hinausgehen sollen
	local function faeden(dt)
		local hinaus = {}
		if not taeter or trickzahl >= Zahlen.TRICK.anzahl or uhr < naechster then
			return hinaus
		end
		sucht += dt
		if rolle then
			local p = spielerVon(taeter)
			local r = p and wurzel(p)
			local was = r
				and tricks.ziel(r.Position, sucht < Zahlen.TRICK.geduld and Zahlen.TRICK.nah or Zahlen.SPUR.zeugen)
			if was then
				trick(was)
			end
			return hinaus
		end
		local wer = taeter == "niemand" and "hasan" or taeter
		local da = orte()
		local hier = da[wer]
		local was = hier and (wer ~= "hasan" or hasan.da()) and tricks.ziel(hier, Zahlen.TRICK.nah)
		-- Im Einzelspiel sollen zwei Spuren genau einen übrig lassen. Wer schon bei der ersten stand, geht kurz hinaus
		local zweifel, erste = 0, tricks.spuren[1]
		if besucher then
			for anderer, ort in da do
				local nr = string.match(anderer, "^b:(%d+)$")
				if anderer ~= wer and (nr or anderer == "hasan") and erste and table.find(erste.zeugen, anderer) then
					if nr then
						hinaus[tonumber(nr)] = true
					end
					if was and ((ort - was.ort) * flach).Magnitude <= Zahlen.SPUR.zeugen then
						zweifel += 1
					end
				end
			end
		end
		if was and (zweifel == 0 or sucht > Zahlen.TRICK.geduld * 2) then
			trick(was)
		elseif wer ~= "hasan" and zweifel > 0 and sucht > Zahlen.TRICK.geduld and hasan.ort() then
			hasan.weg(8)
		end
		return hinaus
	end

	------------------------------------------------------------------ Ablauf
	local function einlass()
		wechsle("Einlass", Zahlen.EINLASS.hoechstens)
		while seit() < Zahlen.EINLASS.hoechstens do
			local links, drin, liste = 0, 0, sicht()
			local wahlort = Spiegel.einlass(liste)
			if wahlort and seit() > Zahlen.EINLASS.mindestens then
				return wahlort
			end
			for _, s in liste do
				links += Geisterbahn.drin(s.ort) and 1 or 0
				drin += inGasse(s.ort) and 1 or 0
			end
			if seit() > Zahlen.EINLASS.mindestens and links > 0 and links == #liste then
				return "Geisterbahn"
			end
			if seit() > Zahlen.EINLASS.mindestens and #liste > 0 and drin == #liste then
				break
			end
			task.wait(0.1)
		end
	end
	local function sonderfahrt(name)
		local spiegel = name == Spiegel.daten.name
		local G = Zahlen.GEIST
		station, reihe, ziel, uhr = 1, { name }, spiegel and 3 or G.fahrten, 0
		setze("Ziel", ziel)
		setze("Station", name)
		bahngaeste = #alle() == 2
		if #alle() <= 2 then
			besucher = Besucher.neu(
				karte,
				{
					zufall = zufall,
					eltern = ordner,
					orte = spiegel and Spiegel.daten or nil,
					bahn = true,
					anzahl = bahngaeste and 2 or nil,
				}
			)
		end
		bahn = (spiegel and Spiegel or Geisterbahn).neu(karte, {
			eltern = ordner,
			zufall = zufall,
			sende = sende,
			hasan = hasan,
			zaehle = function(n)
				treffer = n
				setze("Treffer", n)
			end,
			stoeren = function(n)
				-- Derselbe automatische Eingriff für jede Maske, einschließlich „Niemand“.
				return taeter ~= nil
					and trickzahl < Zahlen.TRICK.anzahl
					and n >= 2 + trickzahl
					and uhr - letzterTrick >= (trickzahl == 0 and Zahlen.TRICK.zuerst or Zahlen.TRICK.pause)
			end,
			spur = function(ort)
				trick({ art = spiegel and "Spiegel" or "Weiche", ort = ort or G.hebel })
			end,
		})
		wechsle("Fahrt")
		local schluss
		while uhr < Zahlen.FAHRT.hoechstens do
			local dt = task.wait(0.1)
			uhr += dt
			if not taeter and (treffer >= 1 or uhr >= Zahlen.TAUSCH.frueh) then
				tausche()
				continue
			end
			local liste = sicht()
			if besucher then
				local hinaus = {}
				if not bahngaeste and tricks.spuren[1] then
					for i in besucher.liste do
						local wer = "b:" .. i
						hinaus[i] = wer ~= taeter and table.find(tricks.spuren[1].zeugen, wer) ~= nil
					end
				end
				besucher.schritt(
					hinaus,
					not bahngaeste and taeter and tonumber(string.match(taeter, "^b:(%d+)$")) or nil
				)
			end
			tricks.schritt(dt, liste)
			if not fertig and bahn.schritt(dt, liste) then
				fertig = true
				setze("Fertig", true)
			end
			if fertig and not tricks.offen() then
				schluss = schluss or uhr
				setze("Alles", true)
				if uhr - schluss >= Zahlen.FAHRT.nachklang then
					break
				end
			end
		end
		bahn.ende()
		bahn = nil
		taeter = taeter or "niemand"
	end
	local function fahrt()
		station, reihe = 0, Stationen.mische({ "Masken", "Rad", "Zucker" }, zufall)
		naechste()
		funde = Funde.neu({
			eltern = ordner,
			zufall = zufall,
			sende = sende,
			gefunden = function(art)
				if art == "Automat" then
					muenze = true
					setze("Muenze", true)
				end
			end,
		})
		grusel = Grusel.neu({
			zufall = zufall,
			sende = sende,
			frei = function()
				return not film and hasan.ruht()
			end,
			-- Er steht an dem Ende der Gasse, das weiter von allen weg ist
			auftritt = function()
				local summe, n = 0, 0
				for _, s in sicht() do
					summe += s.ort.X
					n += 1
				end
				local x = summe / math.max(n, 1) > 54 and Zahlen.GASSE.x1 + 2 or Zahlen.GASSE.x2 - 2
				hasan.auftritt(CFrame.lookAt(Vector3.new(x, 0, 40), Vector3.new(54, 0, 40.01)), 3.2)
			end,
			ruhe = function(dauer)
				hasan.weg(dauer * 0.6)
			end,
		})
		local allein = #alle() <= 1
		besucher = allein and Besucher.neu(karte, { zufall = zufall, eltern = ordner }) or nil
		wechsle("Fahrt")
		hasan.weg(8)
		local tauschzeit = zufall(Zahlen.TAUSCH.frueh, Zahlen.TAUSCH.spaet)
		local hinaus, schluss = {}, nil
		uhr = 0
		while uhr < Zahlen.FAHRT.hoechstens do
			local dt = task.wait(0.1)
			uhr += dt
			if uhr >= tauschzeit and not taeter then
				tausche()
				continue
			end
			local liste = sicht()
			koerbe(dt, liste)
			blinzle(dt)
			hasan.schritt(dt)
			if besucher then
				besucher.schritt(hinaus, taeter and tonumber(string.match(taeter, "^b:(%d+)$")) or nil)
			end
			hinaus = faeden(dt)
			tricks.schritt(dt, liste)
			stationen.schritt(dt, liste)
			funde.schritt(dt, liste)
			grusel.schritt(dt)
			if fertig and trickzahl >= Zahlen.TRICK.anzahl and not tricks.offen() then
				schluss = schluss or uhr
				setze("Alles", true)
				if uhr - schluss >= Zahlen.FAHRT.nachklang then
					break
				end
			end
		end
		taeter = taeter or "niemand"
		stationen.ende()
		funde.ende()
		funde = nil
		if ente.da then
			ente.da = false
			ente.teil:Destroy()
		end
		for _, m in masken do
			m.blinzelt, m.liegt = 0, 0
			m.modell:SetAttribute("Blinzelt", false)
			m.modell:SetAttribute("Liegt", false)
		end
	end
	local function zumZelt()
		-- Das Licht in der Gasse geht aus. Hasan wartet schon im Zelt, hinten an der roten Wand
		hasan.stelle(CFrame.lookAt(Vector3.new(58, 0, -71), Vector3.new(58, 0, -62)), "Ruhe")
		wechsle("Zelt", Zahlen.WEG_ZUM_ZELT)
		while seit() < Zahlen.WEG_ZUM_ZELT do
			local drin, liste = 0, sicht()
			for _, s in liste do
				drin += imZelt(s.ort) and 1 or 0
			end
			if #liste > 0 and drin == #liste and seit() > 2 then
				break
			end
			task.wait(0.1)
		end
		for i, p in alle() do
			local w = wurzel(p)
			if w and not imZelt(w.Position) then
				versetze(p, i, "Zelt")
			end
		end
	end
	local function frage(nurDiese, dauer)
		local liste = {}
		for _, v in verdaechtige do
			if not nurDiese or table.find(nurDiese, v.id) then
				table.insert(liste, v)
			end
		end
		wahl = Anklage.neu(liste, rolle and taeter or nil)
		setze("Stimmen", 0)
		setze("Waehler", #alle())
		sende("Anklage", { liste = liste, stichwahl = nurDiese ~= nil })
		wechsle("Anklage", dauer)
		while seit() < dauer do
			task.wait(0.1)
			local fehlt, da = 0, alle()
			for _, p in da do
				fehlt += wahl.stimmen[id(p)] and 0 or 1
			end
			setze("Stimmen", #da - fehlt)
			setze("Waehler", #da)
			if #da > 0 and fehlt == 0 and seit() >= Zahlen.ANKLAGE.mindestens then
				break
			end
		end
		return wahl.zaehle()
	end
	local function anklage()
		verdaechtige = {}
		if besucher then
			for nr in besucher.liste do
				table.insert(verdaechtige, { id = "b:" .. nr, name = "", punkte = tricks.punkte("b:" .. nr) })
			end
		end
		if not besucher or bahngaeste then
			for _, p in alle() do
				table.insert(verdaechtige, {
					id = id(p),
					name = p.DisplayName or p.Name,
					nummer = p.UserId or 0,
					punkte = tricks.punkte(id(p)),
				})
			end
			-- Ist der Getauschte gegangen, bleibt sein Bild stehen
			if reihe[1] == "Geisterbahn" or reihe[1] == Spiegel.daten.name then
				-- Ausstieg darf die Maske nicht verraten. Alle früheren Teilnehmer gleich behandeln.
				for _, wer in ausgestiegen do
					if not spielerVon(wer) then
						table.insert(
							verdaechtige,
							{ id = wer, name = string.sub(wer, 3), nummer = 0, punkte = tricks.punkte(wer) }
						)
					end
				end
			elseif rolle and not spielerVon(taeter) then
				local name = string.sub(taeter, 3)
				table.insert(verdaechtige, { id = taeter, name = name, nummer = 0, punkte = tricks.punkte(taeter) })
			end
		end
		table.insert(verdaechtige, { id = "niemand", name = "", punkte = tricks.punkte("hasan") })
		local wer, gleich = frage(nil, Zahlen.ANKLAGE.hoechstens)
		if not wer and #gleich > 1 then
			wer = frage(gleich, Zahlen.ANKLAGE.stichwahl)
		end
		wahl = nil
		-- Bewiesen ist es erst, wenn jede Spur untersucht wurde
		local bewiesen = trickzahl > 0 and tricks.gesehen() >= trickzahl
		local richtig = wer == taeter
		urteil = richtig and (bewiesen and "richtig" or "geraten") or "falsch"
		return wer
	end
	local function schlussakt(chips, weiter)
		local weg = urteil == "falsch" and chips > 0
		if urteil == "richtig" then
			chips += 1
		elseif urteil == "falsch" then
			chips = math.max(0, chips - 1)
		end
		setze("Chips", chips)
		wechsle("Urteil", Zahlen.URTEIL)
		sende("Urteil", { art = urteil, niemand = taeter == "niemand", weg = weg })
		local gast = string.match(taeter, "^b:") and taeter or nil
		if urteil == "richtig" and taeter ~= "niemand" and (gast or spielerVon(taeter)) then
			zeige(3, { gast = gast, wahl = taeter })
		else
			hasan.zeige("Beifall")
			task.wait(Zahlen.URTEIL)
		end
		if weiter then
			return chips
		end
		local gut = chips >= Zahlen.CHIPS_GUT
		setze("Gut", gut)
		zeige(gut and 5 or 6)
		loesung = { id = taeter }
		sende("Auflösung", loesung)
		wechsle("Ende")
		if opt.geschafft then
			opt.geschafft(gut)
		end
	end

	local function raeume()
		bahngaeste, ausgestiegen = false, {}
		if tricks then
			tricks.ende()
		end
		if besucher then
			besucher.ende()
		end
		taeter, rolle, tricks, besucher, wahl, urteil, angebot = nil, nil, nil, nil, nil, nil, nil
		treffer, fertig, trickzahl, letzterTrick, naechster, sucht = 0, false, 0, 0, math.huge, 0
		muenze = false
		setze("Station", "")
		for _, name in { "Fertig", "Alles", "Gut", "Muenze" } do
			setze(name, false)
		end
		setze("Chips", 0)
		setze("Treffer", 0)
		for _, p in alle() do
			baelle(p, 0)
		end
	end
	local function vorbereiten()
		raeume()
		stationen = Stationen.neu({
			eltern = ordner,
			zufall = zufall,
			setze = setze,
			sende = sende,
			jetzt = jetzt,
			zaehle = zaehle,
			anzahl = function()
				return #alle()
			end,
		})
		tricks = Tricks.neu({ karte = karte, eltern = ordner, zufall = zufall, sende = sende, orte = orte })
		hasan.weg()
	end
	local function spiele()
		runde += 1
		nochmal, loesung = false, nil
		vorbereiten()
		setze("Runde", runde)
		setze("Akt", 0)
		for i, p in alle() do
			versetze(p, i, "Start")
		end
		wechsle("Ankunft")
		zeige(0, { kurz = runde > 1 })
		local ort = einlass() or "Budengasse"
		zeige(1)
		local akte = ort == "Show" and { "Budengasse", "Geisterbahn", Spiegel.daten.name } or { ort }
		local chips = 0
		for i, name in akte do
			if i > 1 then
				vorbereiten()
				setze("Chips", chips)
			end
			setze("Akt", name == Spiegel.daten.name and 3 or i)
			if ort == "Show" then
				Spiegel.ankunft(i, alle())
			end
			if name == "Budengasse" then
				fahrt()
			else
				sonderfahrt(name)
			end
			zumZelt()
			anklage()
			chips = schlussakt(chips + (fertig and 1 or 0), i < #akte)
		end
	end
	------------------------------------------------------------------
	-- Post vom Handy: alles nur Wünsche
	remote.OnServerEvent:Connect(function(p, name, wert)
		if p.Parent == nil then
			return
		end
		if name == "Wurf" then
			wirf(p, wert)
		elseif name == "Drehen" then
			if phase == "Fahrt" and not film then
				stationen.drehe(p, wert)
			end
		elseif name == "Ruehren" then
			if phase == "Fahrt" and not film then
				stationen.ruehre(p, wert)
			end
		elseif name == "Trick" then
			wunsch(p)
		elseif name == "Maske" then
			if angebot and angebot.p == p and jetzt() <= angebot.bis then
				angebot.ja = true
			end
		elseif name == "Weiter" then
			ueberspringen(p)
		elseif name == "Stimme" then
			local r, w = wurzel(p), werte(p)
			if wahl and phase == "Anklage" and r and imZelt(r.Position) and jetzt() - w.stimme > 0.3 then
				w.stimme = jetzt()
				if wahl.waehle(id(p), wert) then
					remote:FireClient(p, "Gewaehlt", { id = wert })
				end
			end
		elseif name == "Nochmal" then
			nochmal = nochmal or (phase == "Ende" and seit() > 3)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		if
			(reihe[1] == "Geisterbahn" or reihe[1] == Spiegel.daten.name)
			and (phase == "Fahrt" or phase == "Zelt")
			and not table.find(ausgestiegen, id(p))
		then
			table.insert(ausgestiegen, id(p))
		end
		stand[p] = nil
		if stationen then
			stationen.verliere(p)
		end
		if film then -- der Rest hat vielleicht schon zugestimmt
			film.stimmen[p] = nil
			local da, offen = 0, 0
			for _, q in alle() do
				if q ~= p then
					da += 1
					offen += film.stimmen[q] and 0 or 1
				end
			end
			film.aus = film.aus or (da > 0 and offen == 0 and film.nr ~= 2)
		end
	end)
	-- Wer dazukommt oder neu erscheint, steht dort, wo die anderen sind
	local function erscheint(p)
		local function stelle()
			task.defer(function()
				if p.Parent and wurzel(p) then
					versetze(p, 1, (phase == "Anklage" or phase == "Urteil" or phase == "Ende") and "Zelt" or "Start")
					wurzel(p).Anchored = film ~= nil
				end
			end)
		end
		if p.CharacterAdded then
			p.CharacterAdded:Connect(stelle)
		end
	end
	Players.PlayerAdded:Connect(function(p)
		erscheint(p)
		baelle(p, 0)
		if loesung then
			remote:FireClient(p, "Auflösung", loesung)
		end
	end)
	for _, p in alle() do
		erscheint(p)
	end

	task.spawn(function()
		ordner = Instance.new("Folder")
		ordner.Name = "KirmesSpiel"
		ordner.Parent = workspace
		figur = Figur.laden()
		figur.Parent = workspace
		hasan = HasanKI.neu(figur, {
			zufall = zufall,
			spieler = function()
				local liste = {}
				for _, s in sicht() do
					if inGasse(s.ort) then
						table.insert(liste, s)
					end
				end
				return liste
			end,
			zugriff = function(p)
				baelle(p, 0)
				stationen.verliere(p)
				rueckschlag(Zahlen.HASAN.klaut)
				sende("Zugriff", { ort = wurzel(p) and wurzel(p).Position or Vector3.zero })
			end,
		})
		while true do
			while #alle() == 0 do
				task.wait(0.5)
			end
			spiele()
			while not nochmal and #alle() > 0 do
				task.wait(0.2)
			end
		end
	end)
	-- Nur für Tests: Was geheim ist, darf kein Handy erfahren
	return {
		geheim = function()
			return taeter
		end,
	}
end

return M
