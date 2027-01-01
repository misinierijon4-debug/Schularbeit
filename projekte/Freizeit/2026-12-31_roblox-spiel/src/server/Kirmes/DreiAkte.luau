-- Hasans Kirmes: Ankunft, drei Akte (je eine Fahrt mit Tausch und zwei Tricks, danach die Anklage im Zelt), Ende.
-- Ein Fahrchip je Akt: Aufgabe geschafft UND Hasan mit allen Spuren überführt. Der Server entscheidet alles.
-- GEHEIM ist nur die Variable „taeter“: Sie steht in keinem Attribut, und jeder bekommt zur selben Zeit gleich aussehende Post.
-- Läuft nicht von selbst los: Erst start() beginnt etwas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Zahlen = require(Shared.Kirmes.Zahlen)
local KirmesFilm = require(Shared.Level.KirmesFilm)
local Figur = require(script.Parent.Figur)
local HasanKI = require(script.Parent.Hasan)
local Besucher = require(script.Parent.Besucher)
local Tricks = require(script.Parent.Tricks)
local Anklage = require(script.Parent.Anklage)
local Budengasse = require(script.Parent.Budengasse)
local AKTE = {
	Budengasse = Budengasse,
	Geisterbahn = require(script.Parent.Geisterbahn),
	Spiegelkabinett = require(script.Parent.Spiegel),
}
local Auftraege = require(script.Parent.Auftraege)
local Funde = require(script.Parent.Funde)
local Grusel = require(script.Parent.Grusel)
local flach = Vector3.new(1, 0, 1)
local M = {}

-- opt.zufall(): 0 bis 1, opt.tausch(nr): niemand?, wer, opt.reihe: Aufgaben, opt.akte: Akte (alle vier nur für Tests), opt.geschafft(gut): genau einmal je Runde, opt.beginn(): vor der ersten Runde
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
	local akt, funde, grusel, auftraege -- akt: siehe Budengasse.luau, dort steht, was jeder Akt können muss
	local stueck, zahlen = Budengasse, Zahlen.AKTE.Budengasse -- der Akt, um den es gerade geht
	local aktnr, chips = 0, 0
	local dabei = {} -- wer in diesem Akt mitgespielt hat, auch wenn er schon gegangen ist
	local muenze = false
	local paar = false -- mit genau zwei Spielern begonnen
	local uhr, trickzahl, rolle = 0, 0, nil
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
			stand[p] = { dunkel = 0, stimme = -9 }
		end
		return stand[p]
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
	-- Wer nicht rechtzeitig am nächsten Akt ist oder dort neu erscheint
	local function bringe(p, nr)
		local w = wurzel(p)
		if w then
			local ort = zahlen.start + Vector3.new(0, 0, (nr - 1) * 1.5)
			w.AssemblyLinearVelocity = Vector3.zero
			p.Character:PivotTo(CFrame.lookAt(ort, ort + Vector3.new(ort.X < 0 and -1 or 1, 0, 0)))
		end
	end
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

	-- Ein Schritt ist verloren. Wer den Akt geschafft hat, verliert nichts mehr, und die Glücksmünze fängt einen Rückschlag ab
	local function rueckschlag(n)
		if not akt or akt.fertig then
			return
		end
		if muenze then
			muenze = false
			setze("Muenze", false)
			sende("Muenze", {})
			return
		end
		akt.rueck(n)
	end
	local function schenke()
		muenze = true
		setze("Muenze", true)
	end

	------------------------------------------------------------------ Hasan, Tausch und Tricks
	local figur
	-- Zu zweit hält Hasan fest, wen er erwischt. Der andere hat ein paar Sekunden, ihn zu befreien, sonst ist Arbeit verloren
	local gefangen -- { p, bis, licht }
	local function befreie()
		if gefangen then
			local w = wurzel(gefangen.p)
			gefangen.p:SetAttribute("Gefangen", false)
			gefangen = nil
			if w and not film then
				w.Anchored = false
			end
		end
	end
	local function haltefest(dt, liste)
		if not gefangen then
			return
		end
		local w, hilft = wurzel(gefangen.p), false
		for _, s in liste do
			local hin = w and (w.Position - s.ort) * flach
			hilft = hilft
				or s.p ~= gefangen.p
					and hin ~= nil
					and hin.Magnitude <= Zahlen.FANG.nah
					and hin.Magnitude > 0.1
					and (s.blick * flach).Unit:Dot(hin.Unit) >= Zahlen.FANG.blick
		end
		gefangen.licht = hilft and gefangen.licht + dt or 0
		if not w or #liste < 2 or gefangen.p.Parent == nil then
			befreie()
		elseif gefangen.licht >= Zahlen.FANG.dauer then
			befreie()
			sende("Befreit", { gut = true })
		elseif jetzt() >= gefangen.bis then
			befreie()
			sende("Befreit", { gut = false })
			rueckschlag(Zahlen.HASAN.klaut)
		end
	end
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
	-- Ein Mensch darf bis zum Schluss überlegen. Früh oder spät verrät so nicht, ob ein Spieler am Faden zieht
	local function spaetestens(spanne)
		local wann = zufall(spanne[1], spanne[2])
		return rolle and spanne[2] or wann
	end
	local function trick(was)
		trickzahl += 1
		letzterTrick = uhr
		naechster = uhr + spaetestens(Zahlen.TRICK.zweiter)
		sucht = 0
		tricks.mache(was)
		if was.art == "Licht" then
			for _, s in sicht() do
				if ((s.ort - was.ort) * flach).Magnitude <= Zahlen.TRICK.dunkelweite then
					werte(s.p).dunkel = jetzt() + Zahlen.TRICK.dunkel
				end
			end
		end
		if akt.stoere then
			akt.stoere(was)
		else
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
			keiner, wer = opt.tausch(aktnr)
		end
		taeter = "niemand"
		if #drin == 0 then
			return
		end
		hasan.halte(true)
		local vorher = jetzt()
		-- Zu zweit: meistens wird einer der beiden gefragt, sonst ist es ein Besucher. Beide Handys sehen dasselbe Dunkel
		local gast = besucher and (not paar or wer >= Zahlen.TAUSCH.mensch)
		if gast and not keiner then
			wer = paar and (wer - Zahlen.TAUSCH.mensch) / (1 - Zahlen.TAUSCH.mensch) or wer
			taeter = "b:" .. math.floor(1 + wer * #besucher.liste * 0.9999)
		end
		if paar then
			wer = math.min(wer / Zahlen.TAUSCH.mensch, 1)
		end
		if besucher and not paar then
			zeige(2)
		else
			local p = drin[math.floor(1 + wer * #drin * 0.9999)]
			angebot = { p = not (keiner or gast) and p or nil, bis = jetzt() + Zahlen.TAUSCH.antwort, ja = false }
			local fuer = not (keiner or gast) and id(p) or ""
			zeige(2, { fuer = fuer, wahl = fuer })
			if angebot.ja and angebot.p.Parent then
				taeter, rolle = id(angebot.p), true
			end
			angebot = nil
		end
		if besucher then
			besucher.verschiebe(jetzt() - vorher)
		end
		akt.verschiebe(jetzt() - vorher)
		hasan.halte(false)
		letzterTrick = uhr
		naechster = uhr + spaetestens(Zahlen.TRICK.erster)
		rollen()
	end
	local function trickziel(ort, weite)
		if akt.trickziel then
			return akt.trickziel(ort, weite)
		end
		return tricks.ziel(ort, weite)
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
		local was = trickziel(r.Position, Zahlen.TRICK.nah)
		if was then
			trick(was)
		end
	end
	-- Dasselbe für Akte mit eigenen Tricks. Die Spur liegt immer da, wo der Gesuchte wirklich war. Gewartet wird
	-- auf einen Augenblick, in dem sie ihn von den anderen unterscheidet, aber nie ewig
	local auftrittBis
	local function eigeneFaeden(dt)
		if not akt.bereit() then
			return
		end
		sucht += dt
		local wer = taeter == "niemand" and "hasan" or taeter
		local da, geduld = orte(), Zahlen.TRICK.geduld
		local hier = da[wer]
		local was
		if wer == "hasan" then
			was = akt.trickziel(nil, 0) -- er kommt selbst und steht im selben Augenblick dort
		elseif not hier then
			-- Der Getauschte ist gegangen. Ab jetzt ist es Hasan selbst, und niemand merkt es
			was = sucht > geduld * 2 and akt.trickziel(nil, 0) or nil
		else
			was = akt.trickziel(hier, sucht < geduld and Zahlen.TRICK.nah or Zahlen.SPUR.zeugen)
			if not was and sucht > geduld * 2 and stueck.drin(hier) then
				was = akt.trickziel(nil, 0)
				was.ort = hier * flach -- er geht dem Trick aus dem Weg: Dann liegt die Spur bei ihm
			end
		end
		if not was then
			return
		end
		local erste, zweifel = tricks.spuren[1], 0
		for anderer, ort in da do
			if anderer ~= wer and ((ort - was.ort) * flach).Magnitude <= Zahlen.SPUR.zeugen then
				zweifel += (not erste or table.find(erste.zeugen, anderer)) and 1 or 0
			end
		end
		-- Bei der ersten Spur darf noch einer danebenstehen
		if (rolle and sucht >= geduld) or zweifel <= (erste and 0 or 1) or sucht > geduld * 2 then
			if wer == "hasan" or not hier then
				hasan.stelle(CFrame.lookAt(was.ort + Vector3.new(1.5, 0, 0), was.ort), "Verbeugung")
				auftrittBis = uhr + 1.6
			end
			trick(was)
		end
	end
	-- Wer einen Trick zu spät oder gar nicht macht, dem nimmt Hasan es ab. Ergebnis: Besucher, die hinausgehen sollen
	local function faeden(dt)
		local hinaus = {}
		if not taeter or trickzahl >= Zahlen.TRICK.anzahl or uhr < naechster then
			return hinaus
		end
		if not stueck.ORTE then
			eigeneFaeden(dt)
			return hinaus
		end
		sucht += dt
		if rolle and spielerVon(taeter) then
			local r = wurzel(spielerVon(taeter))
			local was = r
				and tricks.ziel(r.Position, sucht < Zahlen.TRICK.geduld and Zahlen.TRICK.nah or Zahlen.SPUR.zeugen)
			if was then
				trick(was)
			end
			return hinaus
		end
		-- Ist der Getauschte gegangen, zieht Hasan selbst weiter, sonst wartet der Akt auf einen Trick, der nie kommt
		local wer = (rolle or taeter == "niemand") and "hasan" or taeter
		local da = orte()
		local hier = da[wer]
		local was = hier and (wer ~= "hasan" or hasan.da()) and tricks.ziel(hier, Zahlen.TRICK.nah)
		-- Im Einzelspiel sollen zwei Spuren genau einen übrig lassen. Wer schon bei der ersten stand, geht kurz hinaus
		local zweifel, erste = 0, tricks.spuren[1]
		if besucher then -- zu zweit geht niemand hinaus, sonst wüsste man, dass es ein Besucher ist
			for anderer, ort in da do
				local nr = string.match(anderer, "^b:(%d+)$")
				if anderer ~= wer and (nr or anderer == "hasan") and erste and table.find(erste.zeugen, anderer) then
					if nr and not paar then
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
		-- Gleich nach dem Vorspann steht er auf dem Weg, kichert, verbeugt sich und ist weg
		local gruss = aktnr == 1 and #alle() > 0
		if gruss then
			local E = Zahlen.EINLASS
			hasan.auftritt(CFrame.lookAt(Vector3.new(E.hasan[1], 0, E.hasan[2]), Vector3.new(-10, 0, 58)), E.gruss)
		end
		while seit() < Zahlen.EINLASS.hoechstens do
			local drin, liste = 0, sicht()
			for _, s in liste do
				drin += stueck.drin(s.ort) and 1 or 0
			end
			if seit() > Zahlen.EINLASS.mindestens and #liste > 0 and drin == #liste then
				break
			end
			local dt = task.wait(0.1)
			if gruss then
				hasan.schritt(dt)
				gruss = not hasan.ruht()
			end
		end
		if gruss then
			hasan.weg()
		end
		for i, p in alle() do
			local w = wurzel(p)
			if w and not stueck.drin(w.Position) then
				bringe(p, i)
			end
		end
	end
	local function merke()
		for _, p in alle() do
			dabei[id(p)] = { name = p.DisplayName or p.Name, nummer = p.UserId or 0 }
		end
	end
	local function fahrt()
		paar = #alle() == 2
		dabei = {}
		merke()
		akt = stueck.neu({
			karte = karte,
			eltern = ordner,
			zufall = zufall,
			hasan = hasan,
			setze = setze,
			sende = sende,
			jetzt = jetzt,
			alle = alle,
			wurzel = wurzel,
			rueckschlag = rueckschlag,
			reihe = opt.reihe,
		})
		tricks = Tricks.neu({
			karte = karte,
			eltern = ordner,
			zufall = zufall,
			sende = sende,
			orte = orte,
			wo = stueck.ORTE,
		})
		akt.anfang()
		local gasse = stueck.ORTE ~= nil
		auftraege = gasse
				and paar
				and Auftraege.neu({
					zufall = zufall,
					sende = sende,
					alle = alle,
					geschafft = schenke,
					nur = function(p, name, daten)
						remote:FireClient(p, name, daten)
					end,
				})
			or nil
		funde = gasse
				and Funde.neu({
					eltern = ordner,
					zufall = zufall,
					sende = sende,
					gefunden = function(art)
						if art == "Automat" then
							schenke()
						end
					end,
				})
			or nil
		grusel = gasse
				and Grusel.neu({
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
					-- Zu zweit hört oder sieht es nur einer, der andere muss ihm glauben
					eigenes = paar and function(art)
						local wer = math.floor(zufall(1, 2.999))
						local leute = alle()
						return function(p)
							return { stufe = 1, art = p == leute[wer] and art or "Stille" }
						end
					end or nil,
				})
			or nil
		-- Allein und zu zweit mischen sich Besucher unter die Spieler
		local B = Zahlen.BESUCHER
		besucher = #alle() <= 2
				and Besucher.neu(karte, {
					zufall = zufall,
					eltern = ordner,
					orte = stueck.BESUCHER,
					anzahl = paar and B.paar or B.anzahl,
				})
			or nil
		wechsle("Fahrt")
		hasan.weg(8)
		local tauschzeit = zufall(zahlen.tausch[1], zahlen.tausch[2])
		local hinaus, schluss = {}, nil
		uhr = 0
		while uhr < zahlen.hoechstens do
			local dt = task.wait(0.1)
			uhr += dt
			if uhr >= tauschzeit and not taeter and not gefangen then
				tausche()
				continue
			end
			local liste = sicht()
			if gasse then
				hasan.schritt(dt)
			elseif auftrittBis and uhr >= auftrittBis then
				auftrittBis = nil
				hasan.weg()
			end
			if besucher then
				besucher.schritt(hinaus, not paar and taeter and tonumber(string.match(taeter, "^b:(%d+)$")) or nil)
			end
			hinaus = faeden(dt)
			tricks.schritt(dt, liste)
			haltefest(dt, liste)
			akt.schritt(dt, liste)
			if auftraege then
				auftraege.schritt(dt, liste)
			end
			if gasse then
				funde.schritt(dt, liste)
				grusel.schritt(dt)
			end
			if akt.fertig and trickzahl >= Zahlen.TRICK.anzahl and not tricks.offen() then
				schluss = schluss or uhr
				setze("Alles", true)
				if uhr - schluss >= Zahlen.FAHRT.nachklang then
					break
				end
			end
		end
		taeter = taeter or "niemand"
		befreie()
		merke()
		auftrittBis = nil
		local geschafft = akt.fertig
		akt.ende()
		if funde then
			funde.ende()
		end
		akt, funde, auftraege, grusel = nil, nil, nil, nil
		return geschafft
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
		if not besucher or paar then
			for _, p in alle() do
				table.insert(verdaechtige, {
					id = id(p),
					name = p.DisplayName or p.Name,
					nummer = p.UserId or 0,
					punkte = tricks.punkte(id(p)),
				})
			end
			-- Wer gegangen ist, bleibt auf den Bildern. Bei jedem, sonst wüsste man, dass es der Getauschte war
			local weg = {}
			for wer in dabei do
				if not spielerVon(wer) then
					table.insert(weg, wer)
				end
			end
			table.sort(weg)
			for _, wer in weg do
				local v = dabei[wer]
				table.insert(verdaechtige, { id = wer, name = v.name, nummer = v.nummer, punkte = tricks.punkte(wer) })
			end
		end
		table.insert(verdaechtige, { id = "niemand", name = "", punkte = tricks.punkte("hasan") })
		local A = Zahlen.ANKLAGE
		local wer, gleich = frage(nil, aktnr > 1 and A.kurz or A.hoechstens)
		if not wer and #gleich > 1 then
			wer = frage(gleich, aktnr > 1 and A.kurzstich or A.stichwahl)
		end
		wahl = nil
		-- Bewiesen ist es erst, wenn jede Spur untersucht wurde
		local bewiesen = trickzahl > 0 and tricks.gesehen() >= trickzahl
		local richtig = wer == taeter
		urteil = richtig and (bewiesen and "richtig" or "geraten") or "falsch"
		return wer
	end
	local function urteile(geschafft)
		local weg = urteil == "falsch" and geschafft
		local gast = string.sub(taeter, 1, 2) == "b:"
		chips += urteil == "richtig" and geschafft and 1 or 0
		setze("Chips", chips)
		wechsle("Urteil", Zahlen.URTEIL)
		sende("Urteil", { art = urteil, niemand = taeter == "niemand", weg = weg, geschafft = geschafft })
		if urteil == "richtig" and taeter ~= "niemand" and (gast or spielerVon(taeter)) then
			zeige(3, { gast = gast and taeter or nil, wahl = taeter })
		else
			hasan.zeige("Beifall")
			task.wait(Zahlen.URTEIL)
		end
	end
	local function schlussakt(anzahl)
		local gut = chips >= math.min(Zahlen.CHIPS_GUT, anzahl)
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
		if tricks then
			tricks.ende()
		end
		if besucher then
			besucher.ende()
		end
		taeter, rolle, tricks, besucher, wahl, urteil, angebot = nil, nil, nil, nil, nil, nil, nil
		trickzahl, letzterTrick, naechster, sucht = 0, 0, math.huge, 0
		muenze = false
		setze("Station", "")
		for _, name in { "Fertig", "Alles", "Gut", "Muenze" } do
			setze(name, false)
		end
		setze("Treffer", 0)
	end
	local function spiele()
		runde += 1
		nochmal, loesung = false, nil
		local akte = opt.akte or Zahlen.AKTE.reihe
		raeume()
		chips, aktnr = 0, 1
		stueck, zahlen = AKTE[akte[1]], Zahlen.AKTE[akte[1]]
		setze("Chips", 0)
		setze("Akte", #akte)
		setze("Akt", 1)
		setze("Ort", akte[1])
		setze("Runde", runde)
		hasan.weg()
		for i, p in alle() do
			versetze(p, i, "Start")
		end
		wechsle("Ankunft")
		zeige(0, { kurz = runde > 1 })
		for nr, name in akte do
			if nr > 1 then
				if #alle() == 0 then
					wechsle("Ende") -- niemand mehr da: Der Nächste beginnt von vorn
					return
				end
				raeume()
				hasan.weg()
				aktnr, stueck, zahlen = nr, AKTE[name], Zahlen.AKTE[name]
				setze("Ort", name)
				setze("Akt", nr)
			end
			einlass()
			if nr == 1 then
				zeige(1)
			end
			local geschafft = fahrt()
			zumZelt()
			anklage()
			urteile(geschafft)
		end
		schlussakt(#akte)
	end

	------------------------------------------------------------------ Post vom Handy: alles nur Wünsche
	remote.OnServerEvent:Connect(function(p, name, wert)
		if p.Parent == nil then
			return
		end
		if akt and phase == "Fahrt" and not film then
			if not p:GetAttribute("Gefangen") then
				akt.post(p, name, wert)
			elseif name == "Hilfe" then
				p:SetAttribute("Ruft", jetzt())
			end
		end
		if name == "Bereit" then
			p:SetAttribute("KirmesBereit", true)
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
		stand[p] = nil
		if akt then
			akt.verliere(p)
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
					if aktnr > 1 and (phase == "Fahrt" or phase == "Einlass") then
						bringe(p, 1)
					else
						versetze(
							p,
							1,
							(phase == "Anklage" or phase == "Urteil" or phase == "Ende") and "Zelt" or "Start"
						)
					end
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
					if Budengasse.drin(s.ort) and not (gefangen and gefangen.p == s.p) then
						table.insert(liste, s)
					end
				end
				return liste
			end,
			zugriff = function(p)
				if akt then
					akt.verliere(p)
				end
				local w = wurzel(p)
				if paar and #alle() == 2 and w and not gefangen then
					gefangen = { p = p, bis = jetzt() + Zahlen.FANG.frist, licht = 0 }
					w.AssemblyLinearVelocity = Vector3.zero
					w.Anchored = true
					p:SetAttribute("Gefangen", true)
				else
					rueckschlag(Zahlen.HASAN.klaut)
				end
				sende("Zugriff", { ort = w and w.Position or Vector3.zero, haelt = gefangen ~= nil })
			end,
		})
		-- Der Vorspann wartet, bis jedes Handy die Karte geladen hat, sonst verpasst es einer (opt.warten: höchstens so lange)
		local function bereit()
			for _, p in alle() do
				if not p:GetAttribute("KirmesBereit") then
					return false
				end
			end
			return #alle() > 0
		end
		local frist = os.clock() + (opt.warten or 0)
		while os.clock() < frist and not bereit() do
			task.wait(0.2)
		end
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
