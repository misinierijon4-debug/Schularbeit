-- Ein Akt von Hasans Kirmes: die Budengasse mit Masken, Glücksrad und Zuckermaschine in jeder Runde anderer Reihenfolge.
-- JEDER AKT HAT DIESE FORM, damit Runde.luau ihn einstecken kann (auch Geisterbahn.luau und Spiegel.luau):
--   M.drin(ort): steht jemand im Akt?
--   M.ORTE: { lichter, pappfiguren } für Hasans Tricks und ihre Spuren. Nur die Budengasse hat das. Dort streift auch Hasan
--     umher, es gibt Funde, Schrecken und Geheimaufträge. Die anderen Akte haben stattdessen
--     api.trickziel(ort, weite) -> { art, ort } oder nil, api.stoere(was) und api.bereit(): Ist ein Trick gerade möglich?
--   M.BESUCHER: { innen, aussen }, wo die Besucher stehen (nil: Zahlen.BESUCHER)
--   M.neu(o) -> api mit anfang(), schritt(dt, liste), ende(), rueck(n), verliere(p), verschiebe(dauer), post(p, name, wert), fertig
-- ZU ZWEIT hat jede Aufgabe zwei Rollen, die einander brauchen, und nach jedem Schritt wird getauscht (Attribut „Pause“:
-- wer gerade nicht werfen, drehen oder rühren darf). Allein fällt das weg.
local Shared = game:GetService("ReplicatedStorage").Shared.Kirmes
local Zahlen, Bahn = require(Shared.Zahlen), require(Shared.Bahn)
local Stationen = require(script.Parent.Stationen)
local flach = Vector3.new(1, 0, 1)
local M = { ORTE = { lichter = Zahlen.LICHTER, pappfiguren = Zahlen.PAPPPLAETZE } }

function M.drin(ort)
	local G = Zahlen.GASSE
	return ort.X >= G.x1 - 1 and ort.X <= G.x2 + 1 and ort.Z >= G.z1 - 1 and ort.Z <= G.z2 + 1
end

-- o: karte, eltern, hasan, zufall(a, b), setze(name, wert), sende(name, daten), jetzt(), alle(), wurzel(p),
--    rueckschlag(n): meldet einen Fehler, reihe: feste Reihenfolge (nur für Tests)
function M.neu(o)
	local api = { fertig = false }
	local setze, zufall, jetzt = o.setze, o.zufall, o.jetzt
	local lebt = true
	local treffer, ziel, nr, reihe = 0, 0, 0, {}
	local stand = {} -- Spieler -> { baelle, wurf, korb }
	local masken, stationen = {}, nil
	local ente = { ort = Vector3.zero, da = false }
	local naechste

	local function werte(p)
		stand[p] = stand[p] or { baelle = 0, wurf = -9, korb = 0 }
		return stand[p]
	end
	local function baelle(p, n)
		werte(p).baelle = n
		p:SetAttribute("Baelle", n)
	end
	local function allein()
		return #o.alle() <= 1
	end
	-- Wer pausiert, hat zuletzt geworfen, gedreht oder gerührt. Jetzt ist ein anderer dran
	local pause
	local function pausiere(p)
		pause = p
		setze("Pause", p and p.Name or "")
	end
	local function darf(p)
		return allein() or p ~= pause
	end
	local function dran(name)
		return not api.fertig and reihe[nr] == name
	end
	local function zaehle(neu)
		treffer = math.clamp(neu, 0, ziel)
		setze("Treffer", treffer)
		if treffer >= ziel and not api.fertig then
			naechste()
		end
	end

	------------------------------------------------------------------ Masken: Einer leuchtet sie ab und sieht die Augen glühen, der andere wirft
	for _, m in o.karte.Budengasse:GetChildren() do
		local platz = string.find(m:GetAttribute("Bauteil") or "", "^Maske") and m:FindFirstChild("Platz")
		local ort = platz and platz.CFrame.Position
		if ort and ort.Z < 25 and ort.X < 64 then
			table.insert(masken, { modell = m, ort = ort, blinzelt = 0, liegt = 0, hell = -9 })
			m:SetAttribute("Ziel", true)
		end
	end
	table.sort(masken, function(a, b)
		return a.ort.X < b.ort.X
	end)
	local function gezeigt(m)
		return allein() or jetzt() - m.hell < Zahlen.BLINZELN.nach
	end
	local function blinzle(dt, liste)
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
				else
					an += 1
				end
			end
			-- Glühen sieht man nur, was jemand ohne Bälle anleuchtet
			for _, s in m.blinzelt > 0 and liste or {} do
				local hin = (m.ort - s.ort) * flach
				if
					werte(s.p).baelle == 0
					and not s.dunkel
					and hin.Magnitude <= B.leuchtweite
					and (s.blick * flach).Unit:Dot(hin.Unit) >= B.kegel
				then
					m.hell = jetzt()
				end
			end
			m.modell:SetAttribute("Blinzelt", m.blinzelt > 0 and gezeigt(m))
		end
		if not dran("Masken") or an >= B.zugleich[math.clamp(#o.alle(), 1, 4)] then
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
			m.blinzelt, m.hell = zufall(B.dauer[1], B.dauer[2]) * (allein() and 1 or B.laenger), -9
		end
	end
	local function koerbe(dt, liste)
		local K = Zahlen.KORB
		local werfer = 0
		for _, s in liste do
			werfer += werte(s.p).baelle > 0 and 1 or 0
		end
		for _, s in liste do
			local w, nah = werte(s.p), false
			for _, k in K.orte do
				nah = nah or ((s.ort - Vector3.new(k[1], 0, k[2])) * flach).Magnitude <= K.nah
			end
			local frei = werfer < math.max(1, #o.alle() // 2) and darf(s.p)
			w.korb = nah and frei and dran("Masken") and w.baelle == 0 and w.korb + dt or 0
			if w.korb >= K.dauer then
				w.korb = 0
				werfer += 1
				baelle(s.p, K.baelle)
			end
		end
	end
	local function wirf(p, richtung)
		local w, r = werte(p), o.wurzel(p)
		if not r or not dran("Masken") or w.baelle <= 0 or jetzt() - w.wurf < Zahlen.WURF.pause then
			return
		end
		if typeof(richtung) ~= "Vector3" or not (math.abs(richtung.Magnitude - 1) < 0.01) or not M.drin(r.Position) then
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
		if w.baelle == 0 then
			pausiere(p) -- die nächsten Bälle holt der andere
		end
		local von = r.Position + Vector3.new(0, Zahlen.WURF.kopf, 0)
		local orte = {}
		for i, m in masken do
			orte[i] = m.liegt <= 0 and m.ort or false
		end
		orte[#masken + 1] = ente.da and ente.ort or false
		local wo, zeit = Bahn.treffer(von, richtung, orte)
		o.sende("Ball", { von = von, richtung = richtung, dauer = zeit, treffer = wo ~= nil })
		if not wo then
			return
		end
		local m = masken[wo]
		local sichtbar = m and gezeigt(m)
		task.delay(zeit, function()
			if not lebt or not dran("Masken") then
				return
			end
			if wo > #masken then -- die goldene Ente
				if ente.da then
					ente.da = false
					ente.teil:Destroy()
					o.sende("Fund", { art = "Ente", ort = ente.ort, nr = 1 })
					zaehle(treffer + Zahlen.ENTE.bringt)
				end
				return
			end
			if m.liegt > 0 then
				return
			end
			if m.blinzelt <= 0 then
				o.rueckschlag(1)
				o.sende("Falsch", { ort = m.ort })
			elseif sichtbar or gezeigt(m) then -- die richtige, aber niemand leuchtet: zählt nicht, schadet nicht
				m.blinzelt, m.liegt = 0, Zahlen.BLINZELN.liegt
				m.modell:SetAttribute("Blinzelt", false)
				m.modell:SetAttribute("Liegt", true)
				zaehle(treffer + 1)
			end
		end)
	end
	local function stelleEnte()
		local E = Zahlen.ENTE
		local ort = E.orte[math.floor(zufall(1, #E.orte + 0.999))]
		ente.ort, ente.da = Vector3.new(ort[1], E.hoehe, ort[2]), true
		local p = Instance.new("Part")
		p.Name, p.Shape, p.Size = "Ente", Enum.PartType.Ball, Vector3.one
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Color, p.Material = Color3.fromRGB(240, 190, 60), Enum.Material.Metal
		p.CFrame = CFrame.new(ente.ort)
		p.Parent = o.eltern
		ente.teil = p
	end
	local function enteWeg()
		if ente.da then
			ente.da = false
			ente.teil:Destroy()
		end
	end

	------------------------------------------------------------------ Eine Aufgabe nach der anderen, zwei gleiche hintereinander gibt es nicht
	stationen = Stationen.neu({
		eltern = o.eltern,
		zufall = zufall,
		setze = setze,
		sende = o.sende,
		jetzt = jetzt,
		zaehle = zaehle,
		alle = o.alle,
		darf = darf,
		pausiere = pausiere,
	})
	function naechste()
		nr += 1
		enteWeg()
		pausiere(nil)
		for _, p in o.alle() do
			baelle(p, 0)
		end
		local name = reihe[nr]
		if nr > 1 then
			o.sende("Geschafft", { nr = nr - 1 })
		end
		treffer = 0
		setze("Treffer", 0)
		if not name then
			api.fertig = true
			stationen.ende()
			setze("Station", "")
			setze("Fertig", true)
			return
		end
		ziel = stationen.start(name) or Zahlen.ZIEL[math.clamp(#o.alle(), 1, 4)]
		setze("Ziel", ziel)
		if name == "Masken" then
			stelleEnte()
		end
		setze("Station", name)
	end

	function api.anfang()
		reihe = o.reihe or Stationen.mische({ "Masken", "Rad", "Zucker" }, zufall)
		naechste()
	end
	-- liste: { p, ort, blick, tempo, dunkel } je Spieler
	function api.schritt(dt, liste)
		koerbe(dt, liste)
		blinzle(dt, liste)
		stationen.schritt(dt, liste)
	end
	-- Hasan hat gestört: n Schritte zurück
	function api.rueck(n)
		if api.fertig then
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
	-- Wer erwischt wird oder geht, verliert, was er in der Hand hat
	function api.verliere(p)
		baelle(p, 0)
		stationen.verliere(p)
	end
	function api.verschiebe(dauer)
		stationen.verschiebe(dauer)
	end
	function api.post(p, name, wert)
		if name == "Wurf" then
			wirf(p, wert)
		elseif name == "Drehen" then
			stationen.drehe(p, wert)
		elseif name == "Ruehren" then
			stationen.ruehre(p, wert)
		elseif name == "Ruf" then
			stationen.rufe(p, wert)
		end
	end
	function api.ende()
		lebt = false
		stationen.ende()
		enteWeg()
		setze("Station", "")
		for _, p in o.alle() do
			baelle(p, 0)
		end
		for _, m in masken do
			m.modell:SetAttribute("Blinzelt", false)
			m.modell:SetAttribute("Liegt", false)
		end
	end
	return api
end

return M
