-- Was auf dem Platz passiert, nach jedem Chip höchstens eines und nie mitten in einer Jagd:
-- Strom (nur die offenen Fahrgeschäfte leuchten noch), Leer (alle Pappfiguren sind weg und stehen dann vor euch),
-- Puppen (fünf Hasans, einer ist echt).
local V = Vector3.new
local flach = V(1, 0, 1)
local M = { STROM = 16, LEER = 9, REIHE = 26, PUPPEN = 15, NAH = 9 }

local function weite(a, b)
	return ((a - b) * flach).Magnitude
end

-- o: netz, zufall, jetzt, ton, sende, setze, ansage, hasan, figur, eltern, figuren
function M.neu(o)
	local api = {}
	local offen = { "Strom", "Leer", "Puppen" }
	local faellig, laeuft
	local puppen = {}
	-- Vier Doppelgänger. Sie entstehen einmal und warten unter der Karte
	local function baue()
		for i = #puppen + 1, 4 do
			local m = o.figur:Clone()
			m.Name = "Hasanpuppe"
			for _, p in m:GetDescendants() do
				if p:IsA("PointLight") and p.Name == "Buehnenlicht" then
					p.Enabled = false
				end
			end
			m.Parent = o.eltern
			puppen[i] = { modell = m }
		end
	end
	local function stelle(x, ort, zu)
		local cf = CFrame.new(0, -60, 0)
		if ort then
			local p = ort + V(0, 2.65, 0)
			cf = CFrame.lookAt(p, V(zu.X, p.Y, zu.Z))
		end
		x.ort = ort
		x.modell:PivotTo(cf)
		x.modell:SetAttribute("Lage", cf)
		x.modell:SetAttribute("Da", ort ~= nil)
		x.modell:SetAttribute("Zustand", "Ruhe")
		x.modell:SetAttribute("ZustandSeit", o.jetzt() - o.zufall(0, 4))
	end

	-- Plätze rund um einen Spieler, möglichst sichtbar und mit Abstand zueinander
	local function ringum(ort, zahl, von, bis)
		local liste = {}
		for _ = 1, 160 do
			if #liste >= zahl then
				break
			end
			local w, d = o.zufall(0, 2 * math.pi), o.zufall(von, bis)
			local p = o.netz.nah(ort + V(math.sin(w) * d, 0, math.cos(w) * d))
			local gut = p
				and weite(p, ort) >= von - 2
				and math.abs(p.X) < 84
				and math.abs(p.Z) < 72
				and (p * flach).Magnitude > 17
				and o.netz.sicht(ort + V(0, 1.5, 0), p + V(0, 4.6, 0))
			for _, q in liste do
				gut = gut and weite(p, q) > 7
			end
			if gut then
				table.insert(liste, p)
			end
		end
		return liste
	end

	local arten = {}
	function arten.Strom(_, t)
		o.setze("Strom", t + M.STROM)
		o.ton("Umfallen", V(0, 10, -40))
		o.ansage("Strom")
		return { bis = t + M.STROM }
	end
	function arten.Leer(_, t)
		for _, f in o.figuren do
			f.teil.Parent:PivotTo(f.ruhe - V(0, 70, 0))
		end
		o.ton("Kichern", V(0, 6, 0))
		return { bis = t + M.LEER + M.REIHE, reihe = t + M.LEER }
	end
	function arten.Puppen(leute, t)
		local s = leute[math.clamp(math.floor(o.zufall(1, #leute + 0.999)), 1, #leute)]
		local plaetze = ringum(s.ort, 5, 17, 32)
		if #plaetze < 4 then
			return nil
		end
		baue()
		for i = 2, #plaetze do
			stelle(puppen[i - 1], plaetze[i], s.ort)
		end
		local p = plaetze[1]
		o.hasan.zeig(CFrame.lookAt(p, V(s.ort.X, p.Y, s.ort.Z)), "Ruhe", nil, true, nil, true)
		o.ton("Starren", s.ort)
		o.ansage("Puppen")
		return { bis = t + M.PUPPEN, echt = p }
	end

	local function beende(jagdAuf, getroffen)
		if not laeuft then
			return
		end
		if laeuft.art == "Strom" then
			o.setze("Strom", 0)
		elseif laeuft.art == "Leer" then
			for _, f in o.figuren do
				if not f.liegt then
					f.teil.Parent:PivotTo(f.ruhe)
					f.ort = f.teil.Position * flach
				end
			end
		elseif laeuft.art == "Puppen" then
			for _, x in puppen do
				if x.ort then
					o.sende("Vorhang", { ort = x.ort + V(0, 4, 0) })
					stelle(x, nil)
				end
			end
			if not getroffen then
				o.hasan.freigabe(jagdAuf)
			end
		end
		laeuft = nil
	end

	-- Ein Chip ist gewonnen: Bald passiert etwas
	function api.chip()
		faellig = o.jetzt() + o.zufall(13, 20)
	end
	-- ruhig: gerade keine Jagd, keine Karte, kein Fahrgeschäft mit Hasan
	function api.schritt(leute, ruhig)
		local t = o.jetzt()
		if laeuft then
			if laeuft.reihe and t >= laeuft.reihe then
				-- Sie stehen im Halbkreis und schauen alle auf denselben Spieler
				laeuft.reihe = nil
				local s = leute[1]
				local plaetze = s and ringum(s.ort, #o.figuren, 9, 26) or {}
				for i, f in o.figuren do
					local p = plaetze[i]
					if p and not f.liegt then
						local m = f.teil.Parent
						m:PivotTo(f.ruhe)
						local soll = CFrame.lookAt(
							V(p.X, f.teil.Position.Y, p.Z),
							V(2 * p.X - s.ort.X, f.teil.Position.Y, 2 * p.Z - s.ort.Z)
						)
						m:PivotTo(soll * f.teil.CFrame:Inverse() * m:GetPivot())
						f.ort = p
					end
				end
				if s then
					o.ton("Umfallen", s.ort)
					o.ton("Kichern", s.ort + V(0, 4, 0))
				end
			elseif laeuft.echt then
				for _, s in leute do
					if weite(s.ort, laeuft.echt) < M.NAH then
						beende(s)
						return
					end
				end
			end
			if laeuft and t >= laeuft.bis then
				beende(leute[1])
			end
			return
		end
		if faellig and t >= faellig and ruhig and #leute > 0 and #offen > 0 then
			local i = math.clamp(math.floor(o.zufall(1, #offen + 0.999)), 1, #offen)
			local art = offen[i]
			local neu = arten[art](leute, t)
			if neu then
				laeuft = neu
				laeuft.art = art
				table.remove(offen, i)
				faellig = nil
			else
				faellig = t + 3
			end
		end
	end
	-- Ein Ball trifft: Eine Puppe fällt zusammen, der echte Hasan ist enttarnt
	function api.treffer(ort)
		if not laeuft or not laeuft.echt then
			return false
		end
		for _, x in puppen do
			if x.ort and weite(x.ort, ort) < 2.7 and ort.Y < 8.5 then
				o.ton("Umfallen", x.ort)
				o.sende("Vorhang", { ort = x.ort + V(0, 4, 0) })
				stelle(x, nil)
				return true
			end
		end
		if weite(laeuft.echt, ort) < 2.7 and ort.Y < 8.5 then
			beende(nil, true)
			return o.hasan.enttarnt()
		end
		return false
	end
	function api.art()
		return laeuft and laeuft.art
	end
	-- Für die Prüfung: Dieses Ereignis kommt als Nächstes
	function api.erzwinge(art)
		offen, faellig = { art }, o.jetzt()
	end
	function api.abbruch()
		beende()
		faellig = nil
	end
	function api.ende()
		api.abbruch()
		for _, x in puppen do
			x.modell:Destroy()
		end
		puppen = {}
	end
	o.setze("Strom", 0)
	return api
end

return M
