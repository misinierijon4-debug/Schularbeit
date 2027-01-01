-- Die zwei Aufgaben neben den Masken. Der Server rechnet alles selbst, vom Handy kommt nur „Daumen drauf“ oder ein Winkel.
-- RAD: Auf Bildtafeln in der Gasse stehen Bilder mit Nummern. Einer dreht das Glücksrad, es rollt nach dem Loslassen aus
--   und muss der Reihe nach auf diesen Bildern stehen bleiben. Die anderen lesen die Tafeln vor.
-- ZUCKER: Säcke suchen und zur Maschine tragen, und einer rührt dabei dem wandernden Licht im Kessel nach.
local Shared = game:GetService("ReplicatedStorage").Shared.Kirmes
local Zahlen, Bahn = require(Shared.Zahlen), require(Shared.Bahn)
local R, Z = Zahlen.RAD, Zahlen.ZUCKER
local flach = Vector3.new(1, 0, 1)
local M = {}

local function platz(p)
	return Vector3.new(p[1], 0, p[2])
end
function M.mische(liste, zufall)
	local neu = table.clone(liste)
	for i = #neu, 2, -1 do
		local k = math.floor(zufall(1, i + 0.999))
		neu[i], neu[k] = neu[k], neu[i]
	end
	return neu
end
local function teil(eltern, name, cf, groesse, farbe, stoff)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff or Enum.Material.WoodPlanks
	p.Parent = eltern
	return p
end

-- o: eltern, zufall(a, b), setze(name, wert), sende(name, daten), jetzt(), zaehle(treffer), anzahl()
function M.neu(o)
	local api = {}
	local art, sachen
	local function nah(s, ort, weit)
		local hin = (ort - s.ort) * flach
		return hin.Magnitude <= weit and (hin.Magnitude < 1 or (s.blick * flach).Unit:Dot(hin.Unit) > 0.3)
	end
	local function ding(name, attribute)
		local m = Instance.new("Model")
		m.Name = name
		for k, v in attribute do
			m:SetAttribute(k, v)
		end
		m.Parent = o.eltern
		table.insert(sachen, m)
		return m
	end

	------------------------------------------------------------------ Glücksrad
	local rad
	local function startRad()
		local soll = {}
		for i = 1, R.bilder do
			repeat
				soll[i] = math.floor(o.zufall(1, 6.999))
			until soll[i] ~= soll[i - 1]
		end
		rad = { soll = soll, winkel = math.floor(o.zufall(0, 5.999)) * 60, tempo = 0, halten = {}, schritt = 0 }
		-- Zu viert liest jeder eine andere Tafel, allein stehen alle Bilder auf einer
		local tafeln = math.clamp(o.anzahl() - 1, 1, R.bilder)
		local orte = M.mische(R.tafeln, o.zufall)
		for nr = 1, tafeln do
			local ort = platz(orte[nr])
			local m = ding("Bildtafel" .. nr, { Bildtafel = nr, Ort = ort })
			local liste = {}
			for i = 1, R.bilder do
				if (i - 1) % tafeln + 1 == nr then
					table.insert(liste, `{i}:{soll[i]}`)
				end
			end
			m:SetAttribute("Bilder", table.concat(liste, ","))
			local zur = ort.Z < 40 and 1 or -1
			local cf = CFrame.lookAt(ort, ort + Vector3.new(0, 0, zur)) * CFrame.Angles(0.16, 0, 0)
			teil(m, "Brett", cf + Vector3.new(0, 3.3, 0), Vector3.new(3.4, 2.5, 0.2), Color3.fromRGB(46, 32, 26))
			teil(m, "Fuss", cf + Vector3.new(0, 1.05, 0), Vector3.new(0.3, 2.3, 0.3), Color3.fromRGB(70, 48, 34))
		end
		o.setze("RadWinkel", rad.winkel)
		o.setze("RadDreht", false)
	end
	local function schrittRad(dt, liste)
		local haelt = false
		for _, s in liste do
			if rad.halten[s.p] then
				if nah(s, platz(R.ort), R.nah) then
					haelt = true
				else
					rad.halten[s.p] = nil
				end
			end
		end
		local vorher = rad.tempo
		rad.tempo = haelt and math.min(R.tempo, rad.tempo + R.anlauf * dt) or math.max(0, rad.tempo - R.bremse * dt)
		rad.winkel = (rad.winkel + (vorher + rad.tempo) / 2 * dt) % 360
		o.setze("RadWinkel", rad.winkel)
		o.setze("RadDreht", rad.tempo > 0)
		if vorher > 0 and rad.tempo == 0 then
			local bild = Bahn.radbild(rad.winkel)
			if bild == rad.soll[rad.schritt + 1] then
				rad.schritt += 1
				o.sende("Rad", { bild = bild, richtig = true })
				o.zaehle(rad.schritt)
			else
				o.sende("Rad", { bild = bild, richtig = false })
			end
		end
	end

	------------------------------------------------------------------ Zuckermaschine
	local zucker
	local function neuerSack(nr)
		local belegt = {}
		for _, s in zucker.saecke do
			belegt[s.platz] = true
		end
		local frei = {}
		for i in Z.verstecke do
			if not belegt[i] then
				table.insert(frei, i)
			end
		end
		local wo = frei[math.floor(o.zufall(1, #frei + 0.999))]
		local ort = platz(Z.verstecke[wo])
		local m = ding("Zuckersack" .. nr, { Sack = nr, Ort = ort })
		local sack = teil(
			m,
			"Sack",
			CFrame.new(ort + Vector3.new(0, 0.75, 0)) * CFrame.Angles(0, o.zufall(0, 6), 0.12),
			Vector3.new(1.3, 1.5, 1),
			Color3.fromRGB(232, 150, 176),
			Enum.Material.Fabric
		)
		sack.CastShadow = true
		zucker.saecke[nr] = { platz = wo, ort = ort, modell = m, zeit = {} }
	end
	local function startZucker()
		zucker = { saecke = {}, traegt = {}, da = 0, fertig = 0, winkel = {} }
		zucker.ziel = Z.saecke[math.clamp(o.anzahl(), 1, 4)]
		for nr = 1, zucker.ziel do
			neuerSack(nr)
		end
		o.setze("Saecke", 0)
		o.setze("SaeckeZiel", zucker.ziel)
		o.setze("LichtSeit", o.jetzt())
	end
	local function trage(p, nr)
		zucker.traegt[p] = nr
		p:SetAttribute("Sack", nr ~= nil)
	end
	local function schrittZucker(dt, liste)
		local ruehrt = false
		local licht = Bahn.licht(o.jetzt() - zucker.seit)
		for _, s in liste do
			local nr = zucker.traegt[s.p]
			if nr and nah(s, platz(Z.ort), Z.nah) then
				trage(s.p, nil)
				zucker.da += 1
				o.setze("Saecke", zucker.da)
				o.sende("Sack", { ort = platz(Z.ort), da = true })
			elseif not nr then
				for i, sack in zucker.saecke do
					local hier = sack.modell and nah(s, sack.ort, Z.greifen)
					sack.zeit[s.p] = hier and (sack.zeit[s.p] or 0) + dt or 0
					if hier and sack.zeit[s.p] >= Z.dauer then
						sack.modell:Destroy()
						sack.modell = nil
						trage(s.p, i)
						o.sende("Sack", { ort = sack.ort, da = false })
						break
					end
				end
			end
			local w = zucker.winkel[s.p]
			if w and o.jetzt() - w.zeit < 0.6 and nah(s, platz(Z.ort), Z.nah) and not zucker.traegt[s.p] then
				ruehrt = ruehrt or Bahn.abstand(w.wert, licht) <= Z.toleranz
			end
		end
		-- Mehr als Zucker da ist, kann niemand kochen. Wer danebenrührt, lässt es anbrennen
		local grenze = 100 * zucker.da / zucker.ziel
		zucker.fertig = math.clamp(
			zucker.fertig + (ruehrt and dt or -dt * Z.anbrennen) * 100 / (Z.ruehren * zucker.ziel),
			0,
			grenze
		)
		o.setze("Ruehrt", ruehrt and zucker.fertig < grenze)
		o.zaehle(zucker.fertig >= 99.9 and 100 or math.floor(zucker.fertig))
	end

	------------------------------------------------------------------ Gemeinsam
	local function raeume()
		for _, m in sachen or {} do
			if m.Parent then
				m:Destroy()
			end
		end
		for p in zucker and zucker.traegt or {} do
			p:SetAttribute("Sack", false)
		end
		sachen, rad, zucker, art = {}, nil, nil, nil
	end
	-- was: "Masken" räumt nur auf, "Rad" oder "Zucker" beginnt. Ergebnis: Ziel
	function api.start(was)
		raeume()
		art = was
		if was == "Rad" then
			startRad()
			return R.bilder
		elseif was == "Zucker" then
			startZucker()
			zucker.seit = o.jetzt()
			return 100
		end
		return nil
	end
	function api.schritt(dt, liste)
		if art == "Rad" then
			schrittRad(dt, liste)
		elseif art == "Zucker" then
			schrittZucker(dt, liste)
		end
	end
	-- Ein Film hält das wandernde Licht an
	function api.verschiebe(dauer)
		if zucker then
			zucker.seit += dauer
			o.setze("LichtSeit", zucker.seit)
		end
	end
	function api.drehe(p, an)
		if rad then
			rad.halten[p] = an == true or nil
		end
	end
	function api.ruehre(p, winkel)
		if zucker and type(winkel) == "number" and winkel == winkel and math.abs(winkel) < 1e4 then
			zucker.winkel[p] = { wert = winkel, zeit = o.jetzt() }
		end
	end
	-- Hasan war da: zwei Bilder zurück oder ein Teil des Zuckers verbrannt
	function api.rueck(n)
		if rad and rad.schritt > 0 then
			rad.schritt = math.max(0, rad.schritt - n)
			o.zaehle(rad.schritt)
		elseif zucker then
			zucker.fertig = math.max(0, zucker.fertig - n * Z.verlust)
			o.zaehle(math.floor(zucker.fertig))
		end
	end
	-- Wer erwischt wird oder geht, verliert seinen Sack. Er liegt danach in einem neuen Versteck
	function api.verliere(p)
		if rad then
			rad.halten[p] = nil
		end
		local nr = zucker and zucker.traegt[p]
		if nr then
			trage(p, nil)
			neuerSack(nr)
		end
	end
	api.ende = raeume
	return api
end

return M
