-- Hasan auf der ganzen Kirmes: Er streift, horcht, jagt, sucht in den Verstecken und verschwindet wieder hinter dem Vorhang.
-- Anders als Alan ist er der Gastgeber: Er verbeugt sich vor der Jagd, schneidet den Weg ab, statt nur hinterherzulaufen,
-- und denkt sich etwas aus, wenn es zu lange still ist. Er geht über seine eigene Landkarte (Netz.luau), ohne Physik.
local J = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Jagd)
local H = J.HASAN
local V = Vector3.new
local flach = V(1, 0, 1)
local AUGEN, BRUST = V(0, 5.6, 0), V(0, 4.6, 0)
local LAGER = CFrame.new(0, -60, 0)
local M = { HOEHE = 2.65 } -- Wurzel über dem Boden

local function weite(a, b)
	return ((a - b) * flach).Magnitude
end

-- o: netz, zufall(a, b), jetzt(), ton(name, ort), sende(name, daten), ansage(satz), fang(s, art), spinde: { { teil, ort, vorn } }
function M.neu(figur, o)
	local netz, zufall = o.netz, o.zufall
	local h = { ort = V(0, 0, -50), blick = V(0, 0, 1), zuletzt = 0, da = false }
	local zustand
	local leute, lage = {}, { phase = "Nacht", anzahl = 1 }
	local sah, gefunden, spuren = {}, {}, {} -- wen er zuletzt gesehen hat, wessen Versteck er kennt, wer wo entlanglief
	local weg, wegziel, wegzeit, wegnr = nil, nil, -9, 1
	local modus, bis, jagd, suche, ziel = "Weg", 0, nil, nil, nil
	local darf, zaeh, naechsterSchnitt = 0, 0, 0
	local horcht, lauscher, buehne
	local gnade, letzteIdee, letzteAnsage, locknr = false, nil, -30, 0
	local licht = figur:FindFirstChild("Buehnenlicht", true)
	if not licht then
		licht = Instance.new("PointLight")
		licht.Name = "Buehnenlicht"
		licht.Color, licht.Range, licht.Brightness, licht.Shadows = Color3.fromRGB(255, 176, 96), 13, 2.2, false
		licht.Parent = figur.PrimaryPart
	end
	licht.Enabled = false

	local function zeige(name, neu)
		if zustand ~= name or neu then
			zustand = name
			figur:SetAttribute("Zustand", name)
			figur:SetAttribute("ZustandSeit", workspace:GetServerTimeNow())
		end
	end
	local function boden(p)
		local r = (p * flach).Magnitude
		return r < 12.9 and 0.88 or r < 15.6 and 0.44 or 0
	end
	local function stelle(cf)
		figur:PivotTo(cf)
		figur:SetAttribute("Lage", cf)
	end
	local function hinstellen()
		local p = h.ort + V(0, M.HOEHE + boden(h.ort), 0)
		stelle(CFrame.lookAt(p, p + h.blick))
	end
	local function da(an)
		if h.da ~= an then
			h.da = an
			figur:SetAttribute("Da", an)
			if not an then
				stelle(LAGER)
			end
		end
	end
	local function pause()
		return zufall(H.ruhe[1], H.ruhe[2]) * H.pausen[math.clamp(lage.anzahl, 1, 4)]
	end
	function h.merke()
		h.zuletzt = o.jetzt()
	end

	------------------------------------------------------------------ Sehen
	local function sieht(s)
		if o.jetzt() < (h.blind or 0) then
			return false
		end
		local hin = (s.ort - h.ort) * flach
		local d = hin.Magnitude
		if d > H.sicht or (d > H.spueren and h.blick:Dot(hin.Unit) < -0.1) then
			return false
		end
		return netz.sicht(h.ort + AUGEN, s.ort + V(0, 1, 0))
	end
	-- Schaut gerade jemand auf diese Stelle?
	local function beobachtet(ort, streng)
		for _, s in leute do
			if not s.sitz then
				local hin = (ort - s.ort) * flach
				local d = hin.Magnitude
				if
					d < 60
					and (streng or d < 12 or (s.blick * flach).Unit:Dot(hin.Unit) > 0.35)
					and netz.sicht(s.ort + V(0, 1.5, 0), ort + BRUST)
				then
					return true
				end
			end
		end
		return false
	end
	local function jagdbar(s)
		return not s.sitz and not s.draussen and not s.faehrt and o.jetzt() >= (s.schutz or 0)
	end

	------------------------------------------------------------------ Gehen
	local function halt()
		weg, wegziel = nil, nil
	end
	local function dreh(hin, dt)
		if hin.Magnitude > 0.05 then
			local r = h.blick:Lerp((hin * flach).Unit, math.min(1, dt * 9))
			h.blick = r.Magnitude > 0.05 and (r * flach).Unit or (hin * flach).Unit
		end
	end
	-- Ein Schritt auf das Ziel zu. Liefert true, wenn er dort ist oder nicht hinkommt
	local function geh(nach, tempo, dt)
		local t = o.jetzt()
		if weite(h.ort, nach) < 0.8 then
			return true
		end
		if
			not wegziel
			or (weite(wegziel, nach) > 2.5 and t - wegzeit > 0.35)
			or t - wegzeit > 2.5
			or not weg
			or not weg[wegnr]
		then
			weg, wegziel, wegzeit, wegnr = netz.weg(h.ort, nach), nach, t, 1
			if not weg then
				return true
			end
		end
		local rest = tempo * dt
		while rest > 0 and weg[wegnr] do
			local hin = (weg[wegnr] - h.ort) * flach
			local d = hin.Magnitude
			if d <= rest + 0.05 then
				h.ort = weg[wegnr] * flach
				rest -= d
				wegnr += 1
			else
				h.ort += hin.Unit * rest
				dreh(hin, dt)
				rest = 0
			end
		end
		hinstellen()
		return weg[wegnr] == nil and weite(h.ort, nach) < 4
	end
	-- Ein Platz, den gerade niemand sieht, zwischen von und bis Studs um „um“, am liebsten in Richtung „hin“
	local function dunkel(um, von, bisWeit, hin)
		local bester, wert
		for i = 1, 70 do
			local p = netz.zufall(zufall)
			local d = weite(p, um)
			local nah = math.huge
			for _, s in leute do
				if not s.sitz then
					nah = math.min(nah, weite(p, s.ort))
				end
			end
			if d >= von and d <= bisWeit and nah >= math.min(von, 22) and not beobachtet(p, i < 50) then
				local w = zufall(0, 1)
				if hin and hin.Magnitude > 0.1 then
					w += 2 * hin.Unit:Dot(((p - um) * flach).Unit)
				end
				if not wert or w > wert then
					bester, wert = p, w
				end
			end
		end
		return bester
	end

	------------------------------------------------------------------ Kommen und Verschwinden
	local function losgelassen()
		if lauscher then
			lauscher.p:SetAttribute("Lauscht", false)
			lauscher.luft = nil
			lauscher = nil
		end
	end
	local function verschwinde(dauer, leise)
		losgelassen()
		if h.da and not leise then
			o.sende("Vorhang", { ort = h.ort + V(0, 4, 0) })
		end
		da(false)
		licht.Enabled = false
		modus, bis, jagd, suche, ziel, horcht, buehne = "Weg", o.jetzt() + dauer, nil, nil, nil, nil, nil
		halt()
	end
	local function erscheine(ort, schauZu)
		h.ort = ort * flach
		local hin = (schauZu - ort) * flach
		h.blick = hin.Magnitude > 0.1 and hin.Unit or h.blick
		da(true)
		halt()
		hinstellen()
	end
	local function streife()
		losgelassen()
		modus, jagd, suche, ziel, horcht = "Streife", nil, nil, nil, nil
		halt()
	end

	------------------------------------------------------------------ Die Jagd
	local function jage(s, warte, still)
		local t = o.jetzt()
		losgelassen()
		modus, suche, horcht, ziel = "Jagd", nil, nil, nil
		licht.Enabled = false
		buehne = nil
		halt()
		jagd = { s = s, seit = t, los = t + warte, kreise = 0, kreisZeit = 0, ort = s.ort, gesehen = t }
		darf = t + warte + 0.5
		naechsterSchnitt = t + warte + H.abschneiden
		s.p:SetAttribute("Entdeckt", workspace:GetServerTimeNow())
		if not still then
			o.ton("Starren", h.ort + BRUST)
		end
		if warte > 0 then
			zeige("Verbeugung", true)
		end
		h.merke()
	end
	-- Plötzlich vorn: Er ist hinter einer Ecke, auf die der Gejagte zuläuft
	local function schneideAb(s)
		local p = dunkel(s.ort + s.lauf * 1.1, 20, 40, s.lauf)
		if p then
			erscheine(p, s.ort)
			darf = math.max(darf, o.jetzt() + 1.1)
			o.ton("Stimme", h.ort + AUGEN)
			h.merke()
			return true
		end
		return false
	end
	-- Läuft der Gejagte immer dieselbe Runde?
	local function kreist(s, t)
		local spur = spuren[s.p]
		if not spur then
			return false
		end
		for i = #spur, 1, -1 do
			local alter = t - spur[i].t
			if alter > 14 then
				break
			elseif alter > 4 and weite(spur[i].ort, s.ort) < H.kreis then
				for j = i, #spur do
					if weite(spur[j].ort, s.ort) > 16 then
						return true
					end
				end
			end
		end
		return false
	end
	local function suchePlatz(ort)
		local nahe = {}
		for _, sp in o.spinde do
			if weite(sp.ort, ort) < 34 then
				table.insert(nahe, sp)
			end
		end
		table.sort(nahe, function(a, b)
			return weite(a.ort, ort) < weite(b.ort, ort)
		end)
		modus, jagd = "Suche", nil
		suche = { ort = ort, spinde = { nahe[1], nahe[2] }, bis = o.jetzt() + H.gedaechtnis + 12 }
		halt()
	end
	local function greif(s, art)
		local t = o.jetzt()
		-- Höchstens einmal je Runde lässt er jemanden absichtlich laufen
		if not gnade and lage.phase == "Nacht" and not lage.karte and art ~= "Versteck" and zufall(0, 1) < 0.45 then
			gnade = true
			modus, jagd, bis = "Gnade", nil, t + 2.4
			s.schutz = t + 6
			zeige("Verbeugung", true)
			o.ansage("Laufen")
			h.merke()
			return
		end
		losgelassen()
		modus, jagd, suche, bis = "Fang", nil, nil, t + 1.6
		dreh(s.ort - h.ort, 1)
		hinstellen()
		zeige("Fang", true)
		licht.Enabled = true -- sein Gesicht von unten beleuchtet, sonst sieht man im Dunkeln nichts
		h.merke()
		o.fang(s, art)
	end

	------------------------------------------------------------------ Wünsche der Runde
	-- Jemand hat die schwarze Karte bekommen
	function h.karte(s, nr)
		local p = dunkel(s.ort, J.KARTE.vorsprung[1], J.KARTE.vorsprung[2])
		if not p and h.da and weite(h.ort, s.ort) > 24 then
			p = h.ort
		end
		if not p then
			verschwinde(1, true)
			return
		end
		erscheine(p, s.ort)
		jage(s, nr == 1 and 4 or 2, true)
		o.ton("Kichern", h.ort + AUGEN)
	end
	function h.umgelenkt(s)
		if modus == "Jagd" and jagd then
			jagd.s, jagd.ort, jagd.kreise = s, s.ort, 0
			jagd.seit = math.max(jagd.seit, o.jetzt() - H.jagdEnde[math.clamp(lage.anzahl, 1, 4)] + 12)
			darf = math.max(darf, o.jetzt() + 1.2)
			s.p:SetAttribute("Entdeckt", workspace:GetServerTimeNow())
		end
	end
	function h.laerm(ort, stark)
		if
			modus == "Streife"
			or modus == "Suche"
			or modus == "Horchen"
			or (stark and modus == "Jagd" and not lage.karte)
		then
			if modus == "Jagd" and jagd and o.jetzt() - jagd.gesehen < 0.6 then
				return
			end
			if stark or weite(ort, h.ort) < J.BALL.hoerweite then
				losgelassen()
				modus, suche, jagd = "Horchen", nil, nil
				horcht = { ort = ort, bis = nil }
				halt()
			end
		end
	end
	-- Die Karte steckt bei einer Pappfigur: Er fällt darauf herein. dort() läuft, wenn er sie erreicht
	function h.locke(ort, dort)
		losgelassen()
		if not h.da then
			verschwinde(zufall(4, 7), true)
			dort()
			return
		end
		h.blind = o.jetzt() + 5
		table.clear(sah)
		modus, suche, jagd = "Horchen", nil, nil
		horcht = { ort = ort, bis = nil, dort = dort }
		halt()
	end
	-- Ball im Gesicht. Wirkt nicht, wenn er gerade erst aufgewacht ist
	function h.getroffen()
		local t = o.jetzt()
		if not h.da or t < zaeh or modus == "Fang" or modus == "Buehne" and buehne.fest then
			return false
		end
		losgelassen()
		modus, bis, zaeh = "Benommen", t + H.benommen, t + H.benommen + H.zaeh
		licht.Enabled = false
		buehne = nil
		halt()
		if h.ort.Y ~= 0 then
			h.ort *= flach
		end
		zeige("Benommen", true)
		h.merke()
		return true
	end
	-- Einer seiner falschen Auftritte ist durchschaut: ein Ball trifft den echten
	function h.enttarnt()
		if buehne then
			buehne.fest = false
		end
		return h.getroffen()
	end
	function h.ruhe(dauer)
		if modus ~= "Fang" then
			verschwinde(dauer or pause())
		else
			h.nachher = dauer
		end
	end
	-- Steht irgendwo und tut etwas vor. fest: bis die Wurfbude ihn wieder gehen lässt
	function h.zeig(cf, name, dauer, fest, nah, still)
		local weiter = modus == "Buehne" and buehne.fest and zustand == name -- er wird nur weitergeschoben
		if not weiter then
			losgelassen()
			halt()
			h.merke()
		end
		modus, jagd, suche, bis = "Buehne", nil, nil, o.jetzt() + (dauer or 999)
		buehne = { fest = fest, nah = nah }
		h.ort = cf.Position
		h.blick = (cf.LookVector * flach).Unit
		da(true)
		stelle(cf + V(0, M.HOEHE, 0))
		zeige(name, not weiter)
		licht.Enabled = not still
	end
	-- Die Bühne gehört wieder ihm: Entweder jagt er gleich los, oder er verschwindet
	function h.freigabe(s)
		if modus ~= "Buehne" then
			return
		end
		h.ort = netz.nah(h.ort * flach) or h.ort * flach
		if s and jagdbar(s) and not s.versteckt then
			hinstellen()
			jage(s, 1.4)
		else
			verschwinde(pause())
		end
	end
	-- Er hat jemandem beim Gewinnen zugesehen und klatscht langsam
	function h.applaus(ort)
		local unten = netz.nah(ort * flach) or ort * flach
		for _ = 1, 60 do
			local p = netz.zufall(zufall)
			local d = weite(p, unten)
			if d > 13 and d < 34 and netz.sicht(unten + V(0, 4, 0), p + BRUST) then
				h.zeig(CFrame.lookAt(p, V(unten.X, p.Y, unten.Z)), "Beifall", 4.5)
				o.ton("Klatschen", p + BRUST)
				return
			end
		end
		verschwinde(pause())
	end
	function h.mitte()
		if not h.da then
			return nil
		end
		return figur:GetAttribute("Lage").Position + V(0, 1.9, 0)
	end
	function h.modus()
		return modus
	end
	-- Für die Prüfung: Er hat hier gerade jemanden verloren und sieht in den Verstecken nach
	function h.probe(ort)
		erscheine(netz.nah(ort), ort)
		suchePlatz(h.ort)
	end
	-- Nach der Runde: Er klatscht, am Tor oder vor der Bühne mit seinem neuen Publikum
	function h.abschied(ort, schauZu)
		h.zeig(CFrame.lookAt(ort, schauZu), "Beifall", nil, true)
	end
	function h.ende()
		verschwinde(999, true)
	end

	------------------------------------------------------------------ Wenn es zu lange still ist
	local ideen = {}
	function ideen.Ansage(t)
		if t - letzteAnsage < 38 then
			return false
		end
		letzteAnsage = t
		locknr = locknr % 5 + 1
		o.ansage("Locken" .. locknr)
		return true
	end
	function ideen.Nah(_, s)
		local p = dunkel(s.ort, 20, 32)
		if not p then
			return false
		end
		erscheine(p, s.ort)
		streife()
		ziel = netz.nah(s.ort)
		o.ton("Kichern", h.ort + AUGEN)
		return true
	end
	function ideen.Gondel(_, s)
		-- Er winkt aus dem Riesenrad, wer weit genug weg ist, sieht ihn über den Platz
		if s.ort.Z < -20 or math.abs(s.ort.X) > 60 then
			return false
		end
		h.zeig(CFrame.lookAt(V(0, 17.9, -35.6), V(s.ort.X, 17.9, s.ort.Z)), "Winken", 6)
		o.ton("Kichern", V(0, 22, -36))
		return true
	end
	function ideen.Verkaeufer(_, s)
		for _, b in { { V(42, 0.3, 27.5), 1 }, { V(74, 0.3, 52.5), -1 }, { V(58, 0.3, 52.5), -1 } } do
			local d = weite(b[1], s.ort)
			if d > 16 and d < 75 and not beobachtet(b[1]) then
				h.zeig(CFrame.lookAt(b[1], b[1] + V(0, 0, b[2])), "Winken", 12, false, V(b[1].X, 0, b[1].Z + 6 * b[2]))
				return true
			end
		end
		return false
	end
	function ideen.Koepfe(_, s)
		return o.koepfe(s)
	end
	local REIHE = { "Nah", "Ansage", "Koepfe", "Verkaeufer", "Gondel" }
	local function idee(t, offen)
		local s = offen[math.clamp(math.floor(zufall(1, #offen + 0.999)), 1, #offen)]
		if not s then
			return
		end
		local ab = math.floor(zufall(1, #REIHE + 0.999))
		for i = 0, #REIHE - 1 do
			local name = REIHE[(ab + i - 1) % #REIHE + 1]
			if name ~= letzteIdee and ideen[name](t, s) then
				letzteIdee = name
				h.merke()
				return
			end
		end
		h.zuletzt = t - H.stille + 4
	end

	------------------------------------------------------------------ Jeder Schritt
	-- neueLeute: { p, ort, blick, rennt, bewegt, versteckt, sitz, draussen, schutz }, neueLage: { phase, karte, anzahl, chip }
	function h.schritt(dt, neueLeute, neueLage)
		leute, lage = neueLeute, neueLage
		local t = o.jetzt()
		local n = math.clamp(lage.anzahl, 1, 4)
		local flucht = lage.phase == "Flucht"
		local offen, mitKarte = {}, nil
		for _, s in leute do
			local spur = spuren[s.p] or {}
			spuren[s.p] = spur
			local alt = spur[#spur]
			if not alt or t - alt.t >= 0.4 then
				table.insert(spur, { t = t, ort = s.ort })
				if #spur > 40 then
					table.remove(spur, 1)
				end
			end
			local vor = spur[math.max(1, #spur - 1)]
			s.lauf = t - vor.t > 0.1 and (s.ort - vor.ort) * flach / (t - vor.t) or Vector3.zero
			if s.lauf.Magnitude > 40 then
				s.lauf = Vector3.zero -- versetzt, nicht gelaufen
			end
			if jagdbar(s) then
				if not s.versteckt then
					table.insert(offen, s)
				end
				if lage.karte == s.p then
					mitKarte = s
				end
			end
			if not s.versteckt then
				gefunden[s.p] = nil
			end
		end

		if modus == "Benommen" then
			if t < bis then
				return
			end
			if mitKarte and not mitKarte.versteckt then
				jage(mitKarte, 0.4, true)
			else
				streife()
			end
		elseif modus == "Gnade" then
			if t >= bis then
				verschwinde(pause())
			end
			return
		elseif modus == "Fang" then
			if t >= bis then
				verschwinde(h.nachher or pause())
				h.nachher = nil
			end
			return
		elseif modus == "Buehne" then
			if buehne.fest then
				return
			end
			if buehne.nah then
				-- Er ruft von dort, damit man ihn auch bemerkt, wenn man nicht hinschaut
				if t >= (buehne.ruf or 0) then
					buehne.ruf = t + 6
					o.ton("Kichern", h.ort + AUGEN)
				end
				-- Der Verkäufer: Wer an seine Bude kommt, den bedient er persönlich
				for _, s in offen do
					if weite(s.ort, h.ort) < 13 and sieht(s) then
						h.ort = netz.nah(buehne.nah) or h.ort
						o.ton("Stimme", h.ort + AUGEN)
						hinstellen()
						jage(s, 1.5, true)
						return
					end
				end
			end
			if t >= bis or mitKarte then
				verschwinde(mitKarte and 0.5 or zufall(4, 7), buehne.nah ~= nil)
			end
			return
		elseif modus == "Weg" then
			if t - h.zuletzt > H.stille and t < bis and #offen > 0 and not flucht and not mitKarte then
				idee(t, offen)
				return
			end
			if t < bis or #offen == 0 then
				return
			end
			local s = mitKarte or offen[math.clamp(math.floor(zufall(1, #offen + 0.999)), 1, #offen)]
			local hunt = mitKarte or flucht
			local p =
				dunkel(s.ort + (hunt and s.lauf or Vector3.zero), hunt and 24 or 32, hunt and 46 or 62, hunt and s.lauf)
			if not p then
				bis = t + 0.5
				return
			end
			erscheine(p, s.ort)
			if hunt then
				jage(s, 1)
			else
				streife()
			end
			return
		end

		------------------------------------------ Wen sieht er?
		local nah, weit = nil, math.huge
		for _, s in offen do
			if sieht(s) then
				sah[s.p] = t
				local d = weite(s.ort, h.ort)
				if d < weit then
					nah, weit = s, d
				end
			end
		end
		-- Wer sich vor seinen Augen versteckt, wird herausgezogen
		for _, s in leute do
			if s.versteckt and not s.sitz then
				if not gefunden[s.p] and t - (sah[s.p] or -99) < H.gesehen + 0.1 then
					gefunden[s.p] = t + 12
				end
				if gefunden[s.p] and t < gefunden[s.p] then
					zeige("Jagd")
					modus = "Jagd"
					jagd = jagd or { s = s, seit = t, los = t, kreise = 0, kreisZeit = 0, ort = s.ort, gesehen = t }
					local fertig = geh(s.versteckt.vorn, H.jagd[n], dt)
					if weite(h.ort, s.versteckt.vorn) < 2.5 then
						gefunden[s.p], sah[s.p] = nil, nil
						greif(s, "Versteck")
					elseif fertig then
						gefunden[s.p] = nil
						streife()
					end
					return
				end
			end
		end

		if modus ~= "Jagd" then
			if mitKarte and not mitKarte.versteckt then
				jage(mitKarte, 0.8)
			elseif flucht and #offen > 0 then
				jage(nah or offen[1], 0.5)
			elseif nah then
				jage(nah, H.schreck)
			end
		end

		if modus == "Jagd" and jagd then
			-- Die Daten des Gejagten sind jeden Schritt neue
			local s
			for _, q in offen do
				if q.p == jagd.s.p then
					s = q
				end
			end
			if flucht then
				-- Auf der Flucht nimmt er den Nächsten, aber er springt nicht ständig hin und her
				for _, q in offen do
					if not s or weite(q.ort, h.ort) + 9 < weite(s.ort, h.ort) then
						s = q
					end
				end
			elseif mitKarte and not mitKarte.versteckt then
				s = mitKarte
			elseif nah and (not s or not (sah[s.p] and t - sah[s.p] < 1)) then
				s = nah
			end
			if not s then
				suchePlatz(jagd.ort)
			else
				jagd.s = s
				local d = weite(s.ort, h.ort)
				local sichtbar = sah[s.p] == t
				local weiss = s == mitKarte or flucht
				if sichtbar or weiss then
					jagd.ort, jagd.gesehen = s.ort, t
				end
				if t < jagd.los then
					dreh(s.ort - h.ort, dt)
					hinstellen()
					return
				end
				zeige("Jagd")
				if d < H.greifen and t >= darf and netz.sicht(h.ort + V(0, 3.5, 0), s.ort + V(0, 1, 0)) then
					greif(s, "Jagd")
					return
				end
				if t - jagd.seit > (flucht and 40 or H.jagdEnde[n]) then
					-- Genug. Wer noch die Karte hat, den findet er gleich wieder, aber von woanders
					verschwinde((mitKarte or flucht) and zufall(4, 6) or pause())
					h.merke()
					return
				end
				if t - jagd.gesehen > H.gedaechtnis then
					suchePlatz(jagd.ort)
					return
				end
				if t > jagd.kreisZeit and s.rennt and kreist(s, t) then
					jagd.kreisZeit = t + 4
					jagd.kreise += 1
				end
				if (t > naechsterSchnitt or jagd.kreise >= 2) and d > 15 then
					naechsterSchnitt = t + 3
					if (jagd.kreise >= 2 or not beobachtet(h.ort)) and s.lauf.Magnitude > 6 then
						local alt = h.ort
						if schneideAb(s) then
							if beobachtet(alt) then
								o.sende("Vorhang", { ort = alt + V(0, 4, 0) })
							end
							jagd.kreise = 0
							naechsterSchnitt = t + H.abschneiden + zufall(1, 5)
							return
						end
					end
				end
				-- Er läuft dorthin, wo ihr gleich seid
				local nach = jagd.ort
				if (sichtbar or weiss) and d > 9 then
					local vor = s.ort + s.lauf * math.min(d / 30, 1.4)
					if netz.gerade(s.ort, vor) then
						nach = vor
					end
				end
				local tempo = flucht and H.flucht[n] or H.jagd[n]
				if geh(nach, tempo, dt) and not sichtbar and not weiss then
					suchePlatz(jagd.ort)
				end
				return
			end
		end

		if modus == "Suche" and suche then
			zeige("Suche")
			local sp = suche.spinde[1]
			if (t > suche.bis and not lauscher) or (suche.war and t >= suche.warte and not sp) then
				streife()
			elseif not suche.war then
				if geh(suche.ort, H.streife[n] + 2, dt) then
					suche.war = true
					suche.warte = t + 1.3
				end
			elseif t < suche.warte then
				return
			elseif geh(sp.vorn, H.streife[n] + 1, dt) then
				dreh(sp.ort - h.ort, dt)
				hinstellen()
				zeige("Horchen")
				if not sp.seit then
					sp.seit = t
					o.ton("Kichern", h.ort + AUGEN)
					h.merke()
					for _, s in leute do
						if s.versteckt == sp then
							lauscher = s
							s.luft = { ab = t + 1.3, bis = t + zufall(2.8, 3.8) }
							s.p:SetAttribute("Lauscht", true)
						end
					end
				end
				local s = lauscher
				if s and s.luft and s.versteckt == sp then
					-- Auch ein kurzes Loslassen hört er, sobald er wirklich lauscht
					if t > s.luft.ab and s.haelt ~= "Luft" then
						sp.seit = nil
						greif(s, "Versteck")
						return
					elseif t < s.luft.bis then
						return
					end
				elseif t < sp.seit + 2 then
					return
				end
				losgelassen()
				sp.seit = nil
				table.remove(suche.spinde, 1)
				halt()
			end
			return
		end

		if modus == "Horchen" and horcht then
			if horcht.bis then
				zeige("Horchen")
				h.blick = (CFrame.Angles(0, math.sin(t * 1.7) * dt, 0) * h.blick).Unit
				hinstellen()
				if t > horcht.bis then
					-- Auf eine Pappfigur hereingefallen: Beleidigt zieht er ab, das hat man sich verdient
					if horcht.dort then
						verschwinde(pause())
					else
						streife()
					end
				end
			else
				zeige("Streife")
				if geh(netz.nah(horcht.ort) or h.ort, H.streife[n] + 2.5, dt) then
					horcht.bis = t + 2.6
					if horcht.dort then
						horcht.dort()
						o.ton("Kichern", h.ort + AUGEN)
					end
				end
			end
			return
		end

		------------------------------------------ Streife
		modus = "Streife"
		zeige("Streife")
		for _, s in offen do
			local d = weite(s.ort, h.ort)
			if s.bewegt and d < (s.rennt and H.hoeren or H.hoerenGehen) then
				h.laerm(s.ort)
				return
			end
		end
		if t - h.zuletzt > H.stille and #offen > 0 and not beobachtet(h.ort) then
			idee(t, offen)
			return
		end
		local abstand = math.huge
		for _, s in offen do
			abstand = math.min(abstand, weite(s.ort, h.ort))
		end
		if abstand > 62 and abstand < math.huge and not beobachtet(h.ort) then
			h.fern = h.fern or t
			if t - h.fern > 5 then
				h.fern = nil
				verschwinde(0.2, true)
				return
			end
		else
			h.fern = nil
		end
		if not ziel or geh(ziel, H.streife[n], dt) then
			local s = offen[math.clamp(math.floor(zufall(1, #offen + 0.999)), 1, math.max(1, #offen))]
			ziel = netz.zufall(zufall)
			for _ = 1, 12 do
				local p = netz.zufall(zufall)
				if s and weite(p, s.ort) > 8 and weite(p, s.ort) < 38 and zufall(0, 1) < 0.7 then
					ziel = p
					break
				end
			end
		end
	end

	-- Die Nacht beginnt: Erst hört und sieht man nur Zeichen von ihm
	function h.beginn()
		verschwinde(26, true)
		h.merke()
	end
	verschwinde(999, true)
	figur:SetAttribute("Da", false)
	stelle(LAGER)
	zeige("Ruhe")
	h.merke()
	return h
end

return M
