-- Mathe im Flur oben: Der Flur hört nie auf, und jedes Mal ist etwas anderes zu tun. Vier Aufgaben, nie zweimal dieselbe hintereinander.
-- Immer hat einer die Rolle „Auge“ und der andere die Rolle „Hand“, nach jeder Aufgabe wird getauscht. Allein darf man beides.
-- Hier: das falsche Bild. Nur das Auge sieht die Bilder und zeigt eins, nur die Hand kann malen. Die anderen drei: Uebungen.luau.
-- Wer ein gutes Bild übermalt, verliert eine Aufgabe und hat Roan am Hals.
-- Der Server prüft alles selbst: Wo steht man, wie lange hat man gemalt, ist es die richtige Form an der richtigen Tafel?
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Weg = require(Shared.Nachsitzen.Weg)
local Bilder = require(Shared.Nachsitzen.Bilder)
local Kunst = require(Shared.Kunststunde.Zahlen)
local Gang = require(Shared.Kunststunde.Bewegung)
local Bau = require(script.Parent.Parent.Kunststunde.Bau)
local Tafel = require(script.Parent.Parent.Kunststunde.Tafel)
local Roan = require(script.Parent.Roan)
local Uebungen = require(script.Parent.Uebungen)
local Z, S, R = Zahlen.Mathe, Zahlen.Strafe, Zahlen.Roan
local Y = Kunst.Kreidewelt.Y
local M = {}

-- d.sage(p, text), d.alle(name, daten), d.map, d.spieler(), d.wurzel(p), d.versetze(p, ort, blick), d.zufall(n), d.prompt(teil, ding, tat, tue), d.geschafft()
function M.neu(d)
	local api = { an = false }
	local map, zufall = d.map, d.zufall
	local tafeln, rundeNr = {}, 0
	local offen = {} -- Spieler -> { nr, seit, runde }
	local straft = {} -- Spieler -> { figur }
	local innen = {} -- Spieler -> true: durch die gemalte Tür gegangen
	local plan, art0, letzteArt, markiert, uebungen = {}, nil, nil, nil, nil
	local schutz, halte = {}, {}
	local bruecke
	local richtig, soll, gongBis, lock, letzterVerlust, brueckeBis = 0, 1, nil, nil, -100, nil
	local welt = map.Kreidewelt
	local roan

	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function setze(name, wert)
		map:SetAttribute(name, wert)
	end
	local function oben(p)
		local w = d.wurzel(p)
		return w ~= nil and w.Position.Y > Zahlen.Oben - 2
	end
	local function zaehle()
		local n = 0
		for _ in straft do
			n += 1
		end
		setze("Gefangen", n)
	end

	------------------------------------------------------------------ Bilder
	local function zeichne(nr)
		local alt = map.Mathebilder:FindFirstChild(tostring(nr))
		if alt then
			alt:Destroy()
		end
		local t = tafeln[nr]
		local m = Bau.linien(
			map.Mathebilder,
			tostring(nr),
			Weg.TAFELN[nr] * CFrame.new(0, 0, 0.14),
			Bilder.linien(t.art, 2.9, 3.8, t.fehler, t.gespiegelt),
			0.11
		)
		m:SetAttribute("Art", t.art)
	end
	local function mische(liste)
		for i = #liste, 2, -1 do
			local j = zufall(i)
			liste[i], liste[j] = liste[j], liste[i]
		end
		return liste
	end
	------------------------------------------------------------------ Wer darf was?
	local function rolle(p)
		local nr = table.find(d.spieler(), p) or 1
		return (nr + rundeNr) % 2 == 0 and "Auge" or "Hand"
	end
	-- Fehlt der Partner, weil er gefangen oder weg ist, darf man beides. So bleibt nichts hängen
	local function allein(p)
		for _, q in d.spieler() do
			if q ~= p and not straft[q] and d.wurzel(q) and rolle(q) ~= rolle(p) then
				return false
			end
		end
		return true
	end
	local function kann(p, was)
		return rolle(p) == was or allein(p)
	end
	local function rollen()
		for _, p in d.spieler() do
			p:SetAttribute("Rolle", allein(p) and "Beide" or rolle(p))
		end
	end
	local function markiere(nr)
		markiert = nr
		setze("Markiert", nr)
	end
	-- Jede Aufgabe kommt vor, das falsche Bild zweimal, nie zwei gleiche hintereinander
	local function plane()
		local drei = mische({ "Wagen", "Gang", "Augen" })
		plan = { drei[1], "Bild", drei[2], drei[3], "Bild", drei[1] }
	end
	local function naechsteArt()
		if api.wunschart then
			return api.wunschart -- nur für Tests und Bilder
		end
		local art = plan[math.min(richtig, #plan - 1) + 1]
		if art == letzteArt then
			for _, a in mische({ "Wagen", "Gang", "Augen" }) do
				if a ~= letzteArt then
					return a
				end
			end
		end
		return art
	end
	local neueBilder
	local function neueRunde()
		rundeNr += 1
		gongBis = nil
		setze("Gong", nil)
		markiere(nil)
		if uebungen[art0] then
			uebungen[art0].ende()
		end
		table.clear(offen)
		map.Mathebilder:ClearAllChildren()
		for _, v in straft do
			v.figur = v.neu()
		end
		if brueckeBis then
			bruecke(true)
		end
		lock = nil
		table.clear(tafeln)
		art0 = naechsteArt()
		letzteArt = art0
		setze("Aufgabe", art0)
		rollen()
		if art0 == "Bild" then
			neueBilder()
		else
			uebungen[art0].start()
		end
	end
	function neueBilder()
		local arten, plaetze = {}, {}
		for nr = 1, #Weg.TAFELN do
			arten[nr] = Bilder.ARTEN[(nr - 1) % #Bilder.ARTEN + 1]
			plaetze[nr] = nr
		end
		mische(arten)
		mische(plaetze)
		-- Falsche Bilder nie direkt vor jemandem: Suchen gehört dazu
		local function weit(nr)
			local nah = math.huge
			for _, p in d.spieler() do
				if oben(p) then
					nah = math.min(nah, (d.wurzel(p).Position - Weg.TAFELN[nr].Position).Magnitude)
				end
			end
			return nah
		end
		local gut, rest = {}, {}
		for _, nr in plaetze do
			table.insert(weit(nr) > 20 and gut or rest, nr)
		end
		for _, nr in rest do
			table.insert(gut, nr)
		end
		local falsch = Z.Falsch[math.clamp(#d.spieler(), 1, 4)]
		for i, nr in gut do
			tafeln[nr] = {
				art = arten[nr],
				fehler = i <= falsch and zufall(Bilder.FEHLER) or nil,
				gespiegelt = zufall(2) == 1,
			}
			zeichne(nr)
		end
		setze("Falsch", falsch)
	end
	local function uebrig()
		local n = 0
		for _, t in tafeln do
			n += t.fehler and 1 or 0
		end
		return n
	end

	------------------------------------------------------------------ Strichmännchen lenkt ab
	local function lockAuf(nr)
		local cf = Weg.TAFELN[nr] * CFrame.new(3.4, Zahlen.Oben - Zahlen.Tafel.Mitte + 0.3, 1.6)
		local linien = {}
		for _, s in Gang.glieder(0, 0, "Steht") do
			table.insert(linien, { { s[1], s[2] }, { s[3], s[4] } })
		end
		local m = Bau.linien(map.Mathebilder, "Strichmann", cf, linien, 0.15)
		lock = { ort = cf.Position, bis = jetzt() + Z.Strichmann, modell = m }
	end
	local function lockZu()
		if lock then
			lock.modell:Destroy()
			lock = nil
		end
	end

	------------------------------------------------------------------ Kreidewelt: malen, hinüber, hinaus
	function bruecke(an)
		brueckeBis = an and jetzt() + S.Bruecke or nil
		setze("Strafbruecke", an or nil)
		welt.Strafbahn.CanCollide = an
		for _, o in welt:GetChildren() do
			if o.Name == "Strafkante" then
				o.CanCollide = not an
			end
		end
		local alt = map.Mathebilder:FindFirstChild("Strafbruecke")
		if alt then
			alt:Destroy()
		end
		if an then
			local mitte = (S.Loch[1] + S.Loch[2]) / 2
			Bau.form(map.Mathebilder, "Strafbruecke", "Bruecke", CFrame.new(mitte, Y - 1.95, 2.3), nil, 11, 0.2)
		end
	end
	local function platz(p)
		return table.find(d.spieler(), p) or 1
	end
	local function zumStart(p)
		d.versetze(p, Vector3.new(S.Start - platz(p) * 1.5, Y + 3, 0), Vector3.xAxis)
	end
	-- Kommt an der Tafel heraus, die am weitesten von Roan weg ist
	local function sichererOrt()
		local hier = roan.ort()
		local beste, weit = 1, -1
		for nr in Weg.TAFELN do
			local davor = Weg.davor(nr)
			local l = Weg.laenge(hier, Weg.nach(hier, davor))
			if l > weit then
				beste, weit = nr, l
			end
		end
		return beste
	end
	local function stelleOben(p)
		local nr = sichererOrt()
		local ort = Weg.davor(nr) + Weg.TAFELN[nr].RightVector * (platz(p) - 2.5) * 1.6
		d.versetze(p, ort + Vector3.new(0, 3.2, 0), Weg.TAFELN[nr].LookVector)
		schutz[p] = jetzt() + R.Schutz
	end
	api.stelleOben = stelleOben
	local function frei(p)
		local s = straft[p]
		if s then
			straft[p] = nil
			s.figur:Destroy()
			zaehle()
			p:SetAttribute("Straft", nil)
			p:SetAttribute("Welt", "Schule")
			stelleOben(p)
			if next(straft) == nil then
				bruecke(false)
			end
		end
	end
	local function hinein(p)
		innen[p] = true
		offen[p] = nil
		p:SetAttribute("Innen", true)
		p:SetAttribute("Welt", "Kreide")
		zumStart(p)
	end
	local function heraus(p)
		innen[p] = nil
		p:SetAttribute("Innen", nil)
		p:SetAttribute("Welt", "Schule")
		stelleOben(p)
		if next(straft) == nil and next(innen) == nil then
			bruecke(false)
		end
	end
	-- Ein Knopf, den man halten muss. Der Server misst die Zeit selbst
	local function halteknopf(teil, ding, tat, dauer, tue)
		local k = d.prompt(teil, ding, tat, function(q)
			local von = halte[q]
			halte[q] = nil
			if von and von.knopf == teil and jetzt() - von.seit >= dauer - 0.25 then
				tue(q)
			end
		end)
		k.HoldDuration = dauer
		k.PromptButtonHoldBegan:Connect(function(q)
			halte[q] = { knopf = teil, seit = jetzt() }
		end)
		k.PromptButtonHoldEnded:Connect(function(q)
			task.defer(function()
				halte[q] = nil
			end)
		end)
		return k
	end
	-- Wo jemand erwischt wurde, steht seine Kreidefigur. Freunde wischen sie weg
	local function kreidefigur(p, ort)
		local linien = {}
		for _, s in Gang.glieder(0, 0, "Springt") do
			table.insert(linien, { { s[1] * 1.5, s[2] * 1.5 }, { s[3] * 1.5, s[4] * 1.5 } })
		end
		local hof = Vector3.new(ort.X, 0, ort.Z)
		hof = math.abs(hof.X) > math.abs(hof.Z) and Vector3.new(hof.X, 0, 0) or Vector3.new(0, 0, hof.Z)
		local fuss = Weg.boden(ort) + Vector3.new(0, 0.2, 0)
		local m = Bau.linien(map.Mathebilder, "Kreidefigur", CFrame.lookAt(fuss, fuss - hof), linien, 0.14)
		local griff = Instance.new("Part")
		griff.Name = "Griff"
		griff.Size, griff.Transparency, griff.Anchored = Vector3.one, 1, true
		griff.CanCollide, griff.CanTouch, griff.CanQuery = false, false, false
		griff.CFrame = CFrame.new(fuss + Vector3.new(0, 3, 0))
		griff.Parent = m
		halteknopf(griff, "Kreidefigur", "Freiwischen", S.Befreien, function(q)
			if q ~= p and not straft[q] and straft[p] then
				frei(p)
			end
		end)
		return m
	end
	local function verliere()
		if richtig > 0 then
			richtig -= 1
			setze("Richtig", richtig)
			setze("VerdorbenBis", jetzt() + 5)
		end
	end
	local function gefangen(p)
		p:SetAttribute("Gegriffen", nil)
		local w = d.wurzel(p)
		if not w or not p.Parent then
			return
		end
		w.Anchored = false
		if p:GetAttribute("Schwamm") == true then
			-- Der Schwamm aus der Pause rettet genau einmal
			p:SetAttribute("Schwamm", false)
			stelleOben(p)
			d.sage(p, "Dein Schwamm hat dich gerettet!")
			return
		end
		local ort = w.Position
		local function figur()
			return kreidefigur(p, ort)
		end
		straft[p] = { figur = figur(), neu = figur }
		zaehle()
		p:SetAttribute("Straft", true)
		p:SetAttribute("Welt", "Kreide")
		zumStart(p)
		if jetzt() - letzterVerlust > Z.Verlust then
			letzterVerlust = jetzt()
			verliere()
		end
	end

	------------------------------------------------------------------ Malen
	local tafel = Tafel.neu({
		ort = function(p)
			if straft[p] or innen[p] then
				return Weg.STRAFTAFEL.Position
			end
			return offen[p] and Weg.TAFELN[offen[p].nr].Position
		end,
		darf = function(p)
			local o = offen[p]
			return api.an
				and o ~= nil
				and (o.nr == 0) == (straft[p] ~= nil or innen[p] ~= nil)
				and not p:GetAttribute("Gegriffen")
				and jetzt() - o.seit >= Z.Mindestens
		end,
		wunsch = function(p)
			-- Gleich bei guten und falschen Bildern: So verrät die Hilfe nie, welches falsch ist
			if straft[p] or innen[p] then
				return "Bruecke"
			elseif art0 == "Bild" then
				return offen[p] and tafeln[offen[p].nr].art
			end
			return art0 == "Gang" and uebungen.Gang.wunsch() or nil
		end,
		schon = function(art, p)
			if straft[p] or innen[p] then
				return brueckeBis ~= nil or art ~= "Bruecke"
			elseif art0 ~= "Bild" then
				if gongBis or offen[p].runde ~= rundeNr then
					return true
				elseif art == "Strichmann" then
					return lock ~= nil
				end
				return art0 ~= "Gang" and "Leer" or uebungen.Gang.schon(art)
			end
			local t = tafeln[offen[p].nr]
			if offen[p].runde ~= rundeNr or gongBis then
				return true
			elseif art == "Strichmann" and not (kann(p, "Hand") and (allein(p) or markiert == offen[p].nr)) then
				return lock ~= nil
			elseif not kann(p, "Hand") or not allein(p) and markiert ~= offen[p].nr then
				return "Zeigen"
			end
			if offen[p].runde ~= rundeNr or gongBis or t.richtig then
				return true
			end
			return art == "Strichmann" and lock ~= nil and not (t.fehler and t.art == art)
		end,
		gemalt = function(p, art)
			if straft[p] or innen[p] then
				bruecke(true)
				offen[p] = nil
				return
			end
			local nr = offen[p].nr
			local t = tafeln[nr]
			offen[p] = nil
			if art0 ~= "Bild" then
				if art == "Strichmann" then
					lockAuf(nr)
				else
					uebungen.Gang.gemalt(p, nr, art)
				end
				return
			elseif art == "Strichmann" and not allein(p) and markiert ~= nr then
				lockAuf(nr)
				return
			end
			markiere(nil)
			if t.fehler and art == t.art then
				t.fehler, t.richtig = nil, true
				zeichne(nr)
				if uebrig() == 0 then
					api.fertig()
				end
			elseif art == "Strichmann" then
				lockAuf(nr)
			else
				-- Ein gutes Bild verdorben: eine Runde zurück, alles hängt neu, und Roan hat es gesehen.
				-- Wer einfach überall malt, kommt so nie ans Ziel
				p:SetAttribute("FehlerBis", jetzt() + 2.5)
				verliere()
				neueRunde()
				roan.fehler(p)
			end
		end,
	})
	api.male, api.hilf = tafel.male, tafel.hilf
	local knoepfe = {}
	local function oeffne(nr)
		return function(p)
			if not api.an or p:GetAttribute("Gegriffen") or (nr == 0) ~= (straft[p] ~= nil or innen[p] ~= nil) then
				return
			elseif nr == 0 and innen[p] and not allein(p) then
				return -- Die Brücke malt der Freund draußen
			elseif nr ~= 0 and art0 == "Gang" and uebungen.Gang.tafel(p, nr) then
				return
			elseif nr ~= 0 and art0 == "Gang" and next(innen) == nil and not kann(p, "Hand") and not roan.jagt(p) then
				return -- Die Tür malt der andere
			elseif nr ~= 0 and art0 == "Bild" and not kann(p, "Hand") and not roan.jagt(p) then
				if not gongBis then
					markiere(nr)
				end
			else
				offen[p] = { nr = nr, seit = jetzt(), runde = rundeNr }
			end
		end
	end
	for nr in Weg.TAFELN do
		local k = d.prompt(map.Rolltafeln[tostring(nr)].Platte, "Rolltafel", "Malen", oeffne(nr))
		k.MaxActivationDistance = Zahlen.Tafel.Griff
		table.insert(knoepfe, k)
	end
	table.insert(knoepfe, d.prompt(welt.Straftafel, "Tafel", "Malen", oeffne(0)))
	table.insert(
		knoepfe,
		d.prompt(welt.Klopfstelle, "Wand", "Klopfen", function(p)
			if api.an and innen[p] and art0 == "Gang" then
				uebungen.Gang.klopfe()
			end
		end)
	)
	local function schalte(an)
		for _, k in knoepfe do
			k.Enabled = an
		end
	end
	schalte(false)

	roan = Roan.neu({
		map = map,
		zufall = zufall,
		spieler = function()
			local aus = {}
			for _, p in d.spieler() do
				if oben(p) and not straft[p] and not p:GetAttribute("Gegriffen") and jetzt() > (schutz[p] or 0) then
					table.insert(aus, p)
				end
			end
			return aus
		end,
		locker = function()
			return lock and lock.ort
		end,
		gegriffen = function(p)
			p:SetAttribute("Gegriffen", true)
			offen[p] = nil
			d.wurzel(p).Anchored = true
		end,
		gefangen = gefangen,
	})
	api.roan = roan
	function api.frei()
		local aus = {}
		for _, p in d.spieler() do
			if oben(p) and not straft[p] and not innen[p] and not p:GetAttribute("Gegriffen") then
				table.insert(aus, p)
			end
		end
		return aus
	end
	-- Eine Aufgabe ist geschafft
	function api.fertig()
		if gongBis then
			return
		end
		richtig += 1
		setze("Richtig", richtig)
		setze("Gong", true)
		gongBis = jetzt() + Z.Gong
		for _, q in d.spieler() do
			q:SetAttribute("Kreide", math.min(Kunst.Kreide, (q:GetAttribute("Kreide") or 0) + Z.Kreide))
		end
	end
	uebungen = Uebungen.neu({
		map = map,
		zufall = zufall,
		oben = api.frei,
		wurzel = d.wurzel,
		kann = kann,
		fertig = api.fertig,
		verliere = verliere,
		laerm = function(ort, staerke)
			roan.laerm(ort, staerke)
		end,
		roan = function()
			return (roan.ort())
		end,
		halteknopf = halteknopf,
		hinein = hinein,
		drin = function()
			local n = 0
			for _ in innen do
				n += 1
			end
			return n
		end,
		bruecke = bruecke,
		brueckeDa = function()
			return brueckeBis ~= nil
		end,
		alle = d.alle,
		sage = d.sage,
	})
	function api.wirf(p, richtung)
		if api.an and art0 == "Augen" and not gongBis then
			uebungen.Augen.wirf(p, richtung)
		end
	end
	api.neueRunde = neueRunde

	------------------------------------------------------------------ Ablauf
	function api.start()
		api.an = true
		richtig, letzterVerlust = 0, -100
		soll = Z.Runden[math.clamp(#d.spieler(), 1, 4)]
		setze("Soll", soll)
		setze("Richtig", 0)
		setze("VerdorbenBis", nil)
		table.clear(offen)
		zaehle()
		bruecke(false)
		letzteArt, art0 = nil, nil
		plane()
		-- Er fängt an der Ecke an, die am weitesten von allen weg ist
		local beste, weit = 1, -1
		for i, e in Weg.ECKEN do
			local nah = math.huge
			for _, p in d.spieler() do
				if oben(p) then
					nah = math.min(nah, (d.wurzel(p).Position - e).Magnitude)
				end
			end
			if nah > weit and nah < math.huge then
				beste, weit = i, nah
			end
		end
		neueRunde()
		roan.start(beste)
		schalte(true)
	end
	function api.ende(zustand)
		api.an = false
		schalte(false)
		lockZu()
		for p in table.clone(straft) do
			frei(p)
		end
		for p in table.clone(innen) do
			heraus(p)
		end
		if uebungen[art0] then
			uebungen[art0].ende()
		end
		art0 = nil
		setze("Aufgabe", nil)
		markiere(nil)
		for _, p in d.spieler() do
			if p:GetAttribute("Gegriffen") then
				p:SetAttribute("Gegriffen", nil)
				if d.wurzel(p) then
					d.wurzel(p).Anchored = false
				end
			end
			p:SetAttribute("FehlerBis", nil)
			p:SetAttribute("Rolle", nil)
		end
		bruecke(false)
		setze("Gong", nil)
		roan.stopp(zustand)
	end
	function api.raeume()
		map.Mathebilder:ClearAllChildren()
		table.clear(tafeln)
	end
	-- Geht oder erscheint neu: Nichts bleibt an ihm hängen
	function api.weg(p)
		local s = straft[p]
		if s then
			straft[p] = nil
			s.figur:Destroy()
			zaehle()
		end
		innen[p] = nil
		p:SetAttribute("Straft", nil)
		p:SetAttribute("Innen", nil)
		p:SetAttribute("Gegriffen", nil)
		uebungen.Augen.weg(p)
		offen[p], schutz[p], halte[p] = nil, nil, nil
		tafel.weg(p)
		roan.weg(p)
	end

	function api.schritt()
		if not api.an then
			return
		end
		if gongBis and jetzt() > gongBis then
			if richtig >= soll then
				api.ende("Feierabend")
				d.geschafft()
				return
			end
			for p in table.clone(innen) do
				heraus(p)
			end
			neueRunde()
		end
		rollen()
		if not gongBis and uebungen[art0] then
			uebungen[art0].schritt(0.1)
		end
		if lock and jetzt() > lock.bis then
			lockZu()
		end
		for p in table.clone(straft) do
			local w = d.wurzel(p)
			if w then
				local x = w.Position.X
				if x > S.Fenster then
					frei(p)
				elseif w.Position.Y < Y - 4 or not brueckeBis and x > S.Loch[1] + 0.5 and x < S.Loch[2] then
					zumStart(p) -- niemand stürzt
				end
			end
		end
		for p in table.clone(innen) do
			local w = d.wurzel(p)
			if w then
				local x = w.Position.X
				if x > S.Fenster then
					heraus(p)
					if art0 == "Gang" then
						api.fertig()
					end
				elseif w.Position.Y < Y - 4 or not brueckeBis and x > S.Loch[1] + 0.5 and x < S.Loch[2] then
					zumStart(p)
				end
			end
		end
		if brueckeBis and jetzt() > brueckeBis then
			bruecke(false)
		end
		roan.schritt()
	end
	return api
end
return M
