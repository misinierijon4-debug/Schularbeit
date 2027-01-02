-- Dritter Akt (Form: siehe Budengasse.luau): das Spiegelkabinett.
-- Nur der Server kennt Original und Abweichung, Bewegungsfolge und beide Wege.
-- Die Spieler handeln durch Gehen und Hinschauen. Das Handy erhält nur seine Ansicht.
local S = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Spiegel)
local V = Vector3.new
local flach = V(1, 0, 1)
local M = { BESUCHER = S, drin = S.drin }
local function nah(s, ort, r)
	return S.drin(s.ort) and ((s.ort - ort) * flach).Magnitude < r
end
local function versetze(p, ort, blick)
	local w = p.Character and p.Character.PrimaryPart
	if w then
		w.AssemblyLinearVelocity = Vector3.zero
		p.Character:PivotTo(CFrame.lookAt(ort, ort + blick))
	end
end
-- o: karte, eltern, zufall, setze, sende, hasan
function M.neu(o)
	local api, karte = { fertig = false }, o.karte
	local function los(n)
		return math.min(n, 1 + math.floor(o.zufall(0, n)))
	end
	local halle = karte.Spiegelkabinett
	local glas = {}
	for _, m in halle:GetChildren() do
		local art = m:GetAttribute("Bauteil")
		if art == "SpiegelHeil" or art == "SpiegelRiss" then
			local cf = m:GetPivot()
			if math.abs(cf.Position.X - 65.2) < 0.9 and cf.Position.Z > -26 and cf.Position.Z < -2 then
				table.insert(glas, { modell = m, ruhe = cf })
			end
		end
	end
	table.sort(glas, function(a, b)
		return a.ruhe.Position.Z < b.ruhe.Position.Z
	end)
	-- Zwischen Glas und Mauer entsteht Platz für die Puppe. Das Glas selbst ist Dekoration.
	local function drehe(i, winkel)
		local g = glas[i]
		if g then
			g.modell:PivotTo((g.ruhe - V(3, 0, 0)) * CFrame.Angles(0, winkel, 0))
		end
	end
	for i in glas do
		drehe(i, 0)
	end
	local team, rollen = {}, {}
	local aufgabe, runde, post = 1, 1, 0
	local modus, fehler = "", 0
	local korrekt, deckung, pruefzeit, anlauf
	local original, kopie, angesehen, wahl, freigabe
	local folge, bewegung, schritt, takt, spuk, erschreckt
	local variante = los(2)
	local verdreht, ausrichten = 0, 0
	local vorn = los(4) -- hier kommt Hasan selbst dazu
	local scheibe, wege, position, erreicht, hasan, patrouille, ruhe
	local function wechsel(name)
		modus, takt, pruefzeit, anlauf = name, 0, {}, {}
		post = 0
	end
	local function seite(p)
		return rollen[p] or 1
	end
	local function dauer(s, bedingung, dt, grenze)
		pruefzeit[s.p] = bedingung and (pruefzeit[s.p] or 0) + dt or 0
		return pruefzeit[s.p] >= grenze
	end
	local function alle(liste, passt)
		if #liste == 0 then
			return false
		end
		for _, s in liste do
			if not passt(s) then
				return false
			end
		end
		return true
	end
	local function spiegelbild()
		original, kopie, angesehen = {}, {}, {}
		local alt = korrekt
		korrekt = los(4)
		if korrekt == alt then
			korrekt = korrekt % 4 + 1
		end
		for i = 1, 4 do
			original[i] = los(6)
			kopie[i] = original[i]
		end
		kopie[korrekt] = (original[korrekt] + los(5) - 1) % 6 + 1
		wahl, freigabe = {}, false
		wechsel("Vergleich")
	end
	local function vorfuehren()
		folge = {}
		for i = 1, S.folgen[runde] do
			local n = los(4)
			if folge[i - 1] == n then
				n = n % 4 + 1
			end
			folge[i] = n
		end
		schritt, bewegung, spuk = 1, 0, 0
		wechsel("Bereit")
	end
	local function rueckweg(p)
		local zahl = seite(p)
		local feld = position[p] or 0
		local punkt = S.feld(zahl, feld, wege[zahl][feld] or 0)
		versetze(p, punkt, V(0, 0, 1))
	end
	local function trennen()
		if not scheibe then
			scheibe = Instance.new("Part")
			scheibe.Name = "Trennscheibe"
			scheibe.Size = V(0.24, 11.8, 39)
			scheibe.CFrame = CFrame.new(55, 6, -14)
			scheibe.Color = Color3.fromRGB(103, 165, 184)
			scheibe.Material = Enum.Material.Glass
			scheibe.Transparency = 0.55
			scheibe.Anchored, scheibe.CanCollide, scheibe.CanTouch = true, true, false
		end
		wege, position, erreicht = { {}, {} }, {}, {}
		for _, weg in wege do
			local start = los(2) == 1 and -1 or 1
			for i = 1, S.reihen do
				weg[i] = i == 1 and start or (los(3) == 1 and weg[i - 1] or -weg[i - 1])
			end
		end
		for _, p in team do
			rueckweg(p)
		end
		scheibe.Parent = o.eltern
		patrouille, ruhe = 0, 2
		wechsel("Gang")
	end
	local function verteile(liste)
		team, rollen = {}, {}
		for _, s in liste do
			table.insert(team, s.p)
		end
		table.sort(team, function(a, b)
			return a.Name < b.Name
		end)
		for i, p in team do
			rollen[p] = (i + aufgabe - 2) % 2 + 1
		end
		if #team == 1 then
			rollen[team[1]] = 1
		end
		if aufgabe == 1 then
			spiegelbild()
		elseif aufgabe == 2 then
			vorfuehren()
		else
			trennen()
		end
	end
	local function geschafft(liste)
		o.setze("Treffer", aufgabe)
		if aufgabe == 3 then
			wechsel("Ziel")
			scheibe:Destroy()
			scheibe = nil
			o.hasan.weg()
			return
		end
		aufgabe += 1
		runde = 1
		verteile(liste)
	end
	local function fehlschlag()
		fehler = 2.2
		if aufgabe == 1 then
			spiegelbild()
		else
			vorfuehren()
		end
	end
	local function vergleichen(dt, liste)
		local solo = #team == 1
		if modus == "Vergleich" then
			for _, s in liste do
				local gesehen = angesehen[s.p] or {}
				angesehen[s.p] = gesehen
				local rolle = seite(s.p)
				if solo and #gesehen >= 4 then
					rolle = 2
				end
				local i = #gesehen % 4 + 1
				local zeigt = s.blick.X * (rolle == 1 and -1 or 1) > 0.65
				if #gesehen < (solo and 8 or 4) and dauer(s, zeigt and nah(s, S.ort(rolle, i), 2.2), dt, 1.1) then
					table.insert(gesehen, true)
					pruefzeit[s.p] = 0
				end
			end
			if alle(liste, function(s)
				return #angesehen[s.p] == (solo and 8 or 4)
			end) then
				wechsel("Siegel")
			end
		elseif modus == "Siegel" then
			if alle(liste, function(s)
				return nah(s, S.pult, 3.5)
			end) then
				wechsel("Wahl")
			end
		else
			-- Am echten Tisch wird die Laterne festgehalten. Nur das andere Team kann ein Glas berühren.
			freigabe = solo or alle(liste, function(s)
				return seite(s.p) == 2 or nah(s, S.pult, 3.5)
			end)
			for _, s in liste do
				if (solo or seite(s.p) == 2) and not wahl[s.p] then
					local nr = 0
					for i, z in S.z do
						if nah(s, V(61, 3, z), 1.65) and s.blick.X > 0.65 then
							nr = i
						end
					end
					if anlauf[s.p] ~= nr then
						pruefzeit[s.p] = 0
						anlauf[s.p] = nr
					end
					if dauer(s, freigabe and nr > 0, dt, 1.35) then
						if nr ~= korrekt then
							fehlschlag()
							return
						end
						wahl[s.p] = true
					end
				end
			end
			if alle(liste, function(s)
				return not solo and seite(s.p) == 1 or wahl[s.p]
			end) then
				if runde == S.vergleiche then
					geschafft(liste)
				else
					runde += 1
					spiegelbild()
				end
			end
		end
	end
	local function nachmachen(dt, liste)
		local solo = #team == 1
		if modus == "Bereit" then
			local bereit = true
			for _, s in liste do
				local sieht = seite(s.p) == 1
				local ok = sieht and nah(s, S.ort(2, 2), 2.6) and s.blick.X > 0.55 or not sieht and nah(s, S.matte, 2)
				if not dauer(s, ok, dt, 0.65) then
					bereit = false
				end
			end
			if bereit then
				wechsel("Vorbild")
			end
		elseif modus == "Vorbild" then
			local i = 1 + math.floor(takt / 1.75)
			bewegung = folge[i] or 0
			if i > #folge then
				schritt = 1
				if runde == 2 and not erschreckt then
					erschreckt, spuk = true, variante
					wechsel("Blick")
					o.sende("Spiegelschreck", { nr = variante })
				else
					wechsel("Mitte")
				end
			end
		elseif modus == "Blick" then
			if takt > 2.8 then
				spuk = 0
				wechsel("Mitte")
			end
		elseif modus == "Mitte" then
			if alle(liste, function(s)
				return not solo and seite(s.p) == 1 or nah(s, S.matte, 1.4)
			end) then
				wechsel("Tanz")
				deckung = {}
			end
		elseif modus == "Tanz" then
			for _, s in liste do
				if (solo or seite(s.p) == 2) and not deckung[s.p] then
					local nr = 0
					for i, d in S.schritte do
						if nah(s, S.matte + d, 1.45) then
							nr = i
						end
					end
					if anlauf[s.p] ~= nr then
						pruefzeit[s.p] = 0
						anlauf[s.p] = nr
					end
					if dauer(s, nr > 0, dt, 0.65) then
						if nr ~= folge[schritt] then
							fehlschlag()
							return
						end
						deckung[s.p] = true
					end
				end
			end
			if alle(liste, function(s)
				return not solo and seite(s.p) == 1 or deckung[s.p]
			end) then
				schritt += 1
				if schritt <= #folge then
					wechsel("Mitte")
				elseif runde < #S.folgen then
					runde += 1
					vorfuehren()
				else
					geschafft(liste)
				end
			end
		end
	end
	-- Erst die nächste Reihe öffnen, wenn jede Person auf dieser Seite den Hinweis genutzt hat.
	local function wartet(p)
		for _, q in team do
			if seite(p) == seite(q) and (position[q] or 0) < (position[p] or 0) then
				return true
			end
		end
		return false
	end
	local function gang(dt, liste)
		ruhe = math.max(0, ruhe - dt)
		local spur = 1 + math.floor(patrouille / 50) % 2
		local z = math.abs(patrouille % 50 - 25) - 27
		hasan = V(spur == 1 and 45.8 or 63.7, 0, z)
		local blick = patrouille % 50 < 25 and -1 or 1
		local licht = false
		for _, s in liste do
			local d = (hasan - s.ort) * flach
			if seite(s.p) == spur and d.Magnitude < 8 and d.Magnitude > 0.5 and s.blick:Dot(d.Unit) > 0.89 then
				licht = true
			end
		end
		local tempo = licht and 0 or 5
		patrouille += tempo * dt
		o.hasan.stelle(CFrame.lookAt(hasan, hasan + V(0, 0, blick)), licht and "Ruhe" or "Streife", true)
		karte:SetAttribute("SpiegelTempo", V(0, 0, tempo * blick))
		for _, s in liste do
			local p = s.p
			local k = seite(p)
			local n = position[p] or 0
			local ziel = n + 1
			if erreicht[p] then
				if not S.drin(s.ort) then
					rueckweg(p)
				end
				continue
			end
			if not S.drin(s.ort) or (s.ort.X < 55 and 1 or 2) ~= k or s.ort.Z > -27 + 4 * ziel + 1.8 then
				rueckweg(p)
				pruefzeit[p] = 0
				continue
			end
			if not licht and ruhe == 0 and ((s.ort - hasan) * flach).Magnitude < 2.9 then
				ruhe = 3
				fehler = 1.3
				rueckweg(p)
				pruefzeit[p] = 0
				continue
			end
			if wartet(p) then
				continue
			end
			local falsch = S.feld(k, ziel, -wege[k][ziel])
			if nah(s, falsch, 1.55) then
				fehler = 1.5
				pruefzeit[p] = 0
				rueckweg(p)
			elseif dauer(s, nah(s, S.feld(k, ziel, wege[k][ziel]), 1.65), dt, 0.8) then
				position[p] = ziel
				pruefzeit[p] = 0
				erreicht[p] = ziel == S.reihen
				post = 0
			end
		end
		if alle(liste, function(s)
			return erreicht[s.p]
		end) then
			if runde == S.laeufe then
				geschafft(liste)
			else
				runde += 1
				trennen()
			end
		end
	end
	-- Ein Trick geht nur vor den Gängen und wieder, wenn alles geschafft ist. Dann hält der schiefe Spiegel niemanden mehr auf
	function api.bereit()
		return api.fertig or verdreht == 0 and aufgabe < 3 and modus ~= "" and modus ~= "Blick"
	end
	function api.trickziel(ort, weite)
		if not api.bereit() then
			return nil
		end
		local nr, weit = nil, nil
		for i = 1, 4 do
			local d = ort and ((S.ort(2, i) - ort) * flach).Magnitude or i == vorn and 0 or 99
			-- Beim Nachmachen zählt nur der Spiegel mit der Puppe
			if (api.fertig or aufgabe == 1 or i == 2) and (not ort or d <= weite) and (not weit or d < weit) then
				nr, weit = i, d
			end
		end
		return nr and { art = "Spiegel", ort = S.ort(2, nr) * flach, nr = nr } or nil
	end
	function api.stoere(was)
		drehe(was.nr, 0.83)
		vorn = los(4)
		if not api.fertig then
			verdreht, ausrichten, post = was.nr, 0, 0
		end
	end
	local function zustand(p)
		local k = seite(p)
		local solo = #team == 1
		local gesehen = angesehen[p] and #angesehen[p] or 0
		if aufgabe == 1 and solo and gesehen >= 4 then
			k = 2
		end
		local andere = solo and k or 3 - k
		local ziel = S.reihen + 1
		if aufgabe == 3 then
			for _, q in team do
				if seite(q) == andere then
					ziel = math.min(ziel, (position[q] or 0) + 1)
				end
			end
		end
		local bilder = { 0, 0, 0, 0 }
		if aufgabe == 1 then
			for i = 1, 4 do
				if gesehen >= (solo and k == 2 and i + 4 or i) then
					bilder[i] = k == 1 and original[i] or kopie[i]
				end
			end
		end
		return {
			teil = aufgabe,
			runde = runde,
			modus = modus,
			rolle = k,
			solo = solo,
			bilder = bilder,
			originale = solo and aufgabe == 1 and gesehen >= 4 and original or nil,
			anzahl = gesehen,
			bewegung = k == 1 and bewegung or 0,
			schritt = schritt or 0,
			spuk = spuk or 0,
			verdreht = verdreht,
			fehler = fehler > 0,
			freigabe = freigabe,
			warte = aufgabe == 3 and wartet(p),
			zeile = aufgabe == 3 and (position[p] or 0) + 1 or 0,
			andere = andere,
			ziel = ziel,
			spur = aufgabe == 3 and wege[andere][ziel] or 0,
		}
	end
	local function spiele(dt, liste)
		dt = math.min(0.2, dt)

		fehler = math.max(0, fehler - dt)
		local neu = #liste ~= #team
		for _, s in liste do
			if not rollen[s.p] then
				neu = true
			end
		end
		if neu and #liste > 0 then
			verteile(liste)
		end
		if #liste == 0 then
			return
		end
		if modus == "Ziel" then
			return true
		end
		if aufgabe < 3 then
			for _, s in liste do
				if not S.drin(s.ort) then
					versetze(s.p, S.pult, V(1, 0, 0))
				end
			end
		end
		if verdreht > 0 then
			local ok = false
			for _, s in liste do
				if nah(s, S.ort(2, verdreht), 2.6) and s.blick.X > 0.55 then
					ok = true
				end
			end
			ausrichten = ok and ausrichten + dt or 0
			if ausrichten >= 2.3 then
				drehe(verdreht, 0)
				verdreht = 0
				post = 0
			end
		else
			takt += dt
			if aufgabe == 1 then
				vergleichen(dt, liste)
			elseif aufgabe == 2 then
				nachmachen(dt, liste)
			else
				gang(dt, liste)
			end
		end
		post -= dt
		if post <= 0 then
			post = 0.22
			o.sende("Spiegel", nil, zustand)
		end
		return modus == "Ziel"
	end
	function api.anfang()
		o.setze("Ziel", 3)
		o.setze("Station", S.name)
	end
	function api.schritt(dt, liste)
		if not api.fertig and spiele(dt, liste) then
			api.fertig = true
			o.setze("Fertig", true)
		end
	end
	function api.rueck() end
	function api.verliere() end
	function api.verschiebe() end
	function api.post() end
	function api.ende()
		if scheibe then
			scheibe:Destroy()
		end
		for _, g in glas do
			g.modell:PivotTo(g.ruhe)
		end
		karte:SetAttribute("SpiegelTempo", nil)
		o.hasan.weg()
	end
	return api
end
return M
