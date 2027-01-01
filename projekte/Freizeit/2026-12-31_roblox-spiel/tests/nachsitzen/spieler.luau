-- Künstliche Spieler für Nacht 3. Jeder ist ein eigener kleiner Plan, der jeden Takt einen Schritt macht.
-- „gut“: schaut sich um, flieht, lenkt ab. „faul“: läuft zum nächsten Ziel und drückt alles sofort.
-- „achtlos“: kennt das falsche Bild schon, geht stur hin und beachtet Roan nie.
local r = require("@lune/roblox")
local V = r.Vector3.new
local CFrameNew = r.CFrame.new
local M = {}

-- s: Welt, p: Spieler, art: Verhalten. Liefert schritt()
function M.neu(s, p, art)
	local Weg, Z = s.Weg, s.Zahlen
	local b = { art = art, fang = 0, gemalt = 0, fehler = 0, rettungen = 0, erwischt = false }
	local gesehen = {} -- Tafel -> in dieser Aufgabe schon angesehen
	local faden
	local function takt()
		coroutine.yield()
	end
	local function warte(dauer, bis)
		local ende = s.welt.zeit + dauer
		while s.welt.zeit < ende do
			if bis and bis() then
				return true
			end
			takt()
		end
		return false
	end
	local function geh(x, z, y, bis)
		while not s.schritt(p, x, z, y) do
			takt()
			if bis and bis() then
				return false
			end
		end
		return true
	end
	local function geheWeg(ziel, bis)
		local hier = s.ort(p)
		for _, q in Weg.nach(hier, ziel) do
			if not geh(q.X, q.Z, nil, bis) then
				return false
			end
		end
		return true
	end
	local function roanOrt()
		local von, nach = s.a("RVon"), s.a("RNach")
		return (Weg.ort(von, nach, s.a("RTempo"), s.welt.zeit - s.a("RSeit")))
	end
	local function straft()
		return p:GetAttribute("Straft") == true
	end
	local function phase(name)
		return s.a("Phase") == name
	end
	-- Roan kommt: Er sieht ihn im Licht der Lampe oder hört ihn nah
	local function gefahr(weit)
		local ort = roanOrt()
		local ich = s.ort(p)
		return ((ort - ich) * V(1, 0, 1)).Magnitude < weit and Weg.sicht(ort, ich)
	end
	local function gejagt()
		return s.a("Gejagt") == p.Name
	end
	local function unterbrochen()
		return straft() or not phase("Mathe") or p:GetAttribute("Gegriffen") == true
	end

	-- Öffnet die Tafel und malt. Ein Mensch braucht dafür ein paar Sekunden
	local function male(k, form, dauer, bis)
		s.druecke(s.tafel(k).ProximityPrompt, p)
		if warte(dauer, bis) then
			return nil
		end
		local e = s.sende(p, form)
		if e and e.ok then
			b.gemalt += 1
		end
		warte(art == "faul" and 0.1 or 0.9) -- zusehen, wie die saubere Zeichnung entsteht
		return e
	end
	local MALZEIT = art == "gut" and 4.2 or 1.35

	------------------------------------------------------------------ Kunst: wie die Hinweise es sagen
	local function kunst()
		local zug = (table.find(s.leute, p) - 1) * 1.6
		local erster = s.leute[1] == p
		local gelesen
		while phase("Stunde") do
			local z = s.Ablauf.lies(s.map, s.welt.zeit)
			local drin = p:GetAttribute("Welt") == "Kreide"
			local wunsch = s.Ablauf.wunsch(z)
			-- Wer normal spielt, liest den neuen Satz erst
			local satz =
				s.Ablauf.satz(z, { Kreide = p:GetAttribute("Welt") == "Kreide", Griff = s.a("GriffBei") == p.Name })
			if satz ~= gelesen then
				gelesen = satz
				if satz and art == "gut" then
					warte(2)
					continue
				end
			end
			local K = s.Kunst.Kreidewelt
			if drin then
				if s.a("GriffBei") == p.Name then
					geh(K.Fenster - 1.2, 0, nil, function()
						return p:GetAttribute("Welt") ~= "Kreide" or not s.a("Bruecke") and s.ort(p).X > K.Loch[1] - 0.5
					end)
					warte(0.2)
				elseif z.Bruecke and not z.GriffBei and z.GriffOrt == "Kreidewelt" then
					geh(K.Griff, 0, nil, function()
						return not s.a("Bruecke") or s.a("GriffBei") ~= nil or p:GetAttribute("Welt") ~= "Kreide"
					end)
					warte(0.2)
				elseif z.Allein or z.GriffOrt ~= "Kreidewelt" then
					geh(K.Fenster - 1.2, 0, nil, function()
						return p:GetAttribute("Welt") ~= "Kreide"
					end)
					warte(0.2)
				else
					warte(0.3)
				end
			elseif s.a("GriffBei") == p.Name and z.RoanFrei then
				if geh(-40, 12) and geh(-38.5, 28) then
					warte(0.3)
					s.druecke(s.map.Ausgang.ProximityPrompt, p)
				end
				warte(0.3)
			elseif z.GriffOrt == "Zimmer" and not z.GriffBei and erster then
				geh(-52.5, 9.5)
				s.druecke(s.map.Griffplatz.ProximityPrompt, p)
				warte(0.3)
			elseif
				wunsch
				and (
					erster and not (z.Drin and not z.Allein)
					or not erster and z.Drin and s.leute[2] == p
					or wunsch == "Strichmann" and s.leute[2] == p
				)
			then
				geh(-48 + zug, 9.4)
				male(nil, wunsch, MALZEIT)
			elseif
				erster
				and z.Tuer
				and z.GriffOrt == "Kreidewelt"
				and (not z.Allein or z.Bruecke or not z.Besucht)
			then
				if geh(-40, 9.5) and geh(-40, 17) then
					geh(-34, 17, nil, function()
						return p:GetAttribute("Welt") == "Kreide" or not s.a("Tuer")
					end)
				end
				warte(0.2)
			else
				warte(0.3)
			end
			takt()
		end
	end
	------------------------------------------------------------------ Pause
	local function pause()
		if not phase("Pause") then
			return
		end
		local function vorbei()
			return not phase("Pause")
		end
		geh(-38.5, 27, nil, vorbei)
		if geh(-27, 27, nil, vorbei) and art ~= "faul" then
			-- Zu zweit die Kiste vom Spind holen, auf dem Weg liegt Kreide
			local kiste = s.map:FindFirstChild("Kiste")
			if kiste and table.find(s.leute, p) <= 2 then
				local o = Weg.boden(kiste.PrimaryPart.Position)
				if geheWeg(o, vorbei) then
					warte(1.5, vorbei)
					if kiste.Parent and s.a("Leiter") ~= p.Name then
						s.druecke(kiste.PrimaryPart.ProximityPrompt, p)
					end
					warte(12, function()
						return vorbei() or kiste.Parent == nil
					end)
				end
			end
			geheWeg(V(-27, 0, 26), vorbei)
			geh(-27, 27, nil, vorbei)
		end
		for _, q in
			{
				{ -30.4, 41 },
				{ -30.4, 55.5, 9 },
				{ -30.4, 58.5 },
				{ -23.6, 58.5 },
				{ -23.6, 42, 18 },
				{ -27, 38 },
				{ -27, 26 },
			}
		do
			if not geh(q[1], q[2], q[3], vorbei) then
				return
			end
		end
		while phase("Pause") do
			takt()
		end
	end
	------------------------------------------------------------------ Strafe: Brücke malen, hinüber
	local function strafe()
		b.fang += 1
		local vor = s.welt.zeit
		geh(Z.Strafe.Tafel, 0, nil, function()
			return not straft()
		end)
		while straft() do
			if not s.a("Strafbruecke") then
				male(0, "Bruecke", MALZEIT, function()
					return not straft()
				end)
			end
			geh(Z.Strafe.Fenster + 2, 0, nil, function()
				return not straft()
			end)
			takt()
		end
		b.strafzeit = (b.strafzeit or 0) + s.welt.zeit - vor
	end
	------------------------------------------------------------------ Mathe
	local function fliehe()
		-- Zuerst ein Strichmännchen, wenn eine Tafel ganz nah ist und er noch weit weg
		local ich = s.ort(p)
		local nr, abstand = Weg.naechste(ich, 12)
		local d = ((roanOrt() - ich) * V(1, 0, 1)).Magnitude
		if nr and abstand < 8 and d > 24 and (p:GetAttribute("Kreide") or 0) >= 2 then
			local e = male(nr, "Strichmann", 1.8, unterbrochen)
			if e and e.ok then
				return
			end
		end
		-- Sonst um die Ecke, weg von ihm
		local beste, weit = 1, -math.huge
		for i, e in Weg.ECKEN do
			local meiner = Weg.laenge(s.ort(p), Weg.nach(s.ort(p), e))
			local seiner = Weg.laenge(roanOrt(), Weg.nach(roanOrt(), e))
			local wert = seiner - meiner - (meiner < 4 and 1000 or 0)
			if wert > weit then
				beste, weit = i, wert
			end
		end
		geheWeg(Weg.ECKEN[beste], unterbrochen)
	end
	local function befreie()
		for _, m in s.map.Mathebilder:GetChildren() do
			if m.Name == "Kreidefigur" and not gefahr(20) then
				local ziel = m.Griff.Position
				if
					geheWeg(ziel + V(2, 0, 0), function()
						return unterbrochen() or m.Parent == nil or gejagt()
					end)
				then
					local k = m.Griff.ProximityPrompt
					k.PromptButtonHoldBegan.feuere(p)
					if
						not warte(3.05, function()
							return unterbrochen() or m.Parent == nil or gejagt()
						end)
					then
						k.Triggered.feuere(p)
						b.rettungen += 1
					end
				end
				return true
			end
		end
		return false
	end
	------------------------------------------------------------------ Die vier Aufgaben
	local function rolle(was)
		local r = p:GetAttribute("Rolle")
		return r == was or r == "Beide"
	end
	local FLACH = V(1, 0, 1)
	-- Wird etwas wichtiger? Der Gute achtet auf Roan, die anderen nicht
	local aufgabe
	local function stopp()
		return unterbrochen()
			or s.a("Gong") ~= nil
			or s.a("Aufgabe") ~= aufgabe
			or art == "gut" and (gejagt() or gefahr(18))
	end
	local function schau(ziel)
		local ort = s.ort(p)
		local d = (ziel - ort) * FLACH
		if d.Magnitude > 0.1 and not s.fest(p) then
			s.setze(p, ort, d.Unit)
		end
	end
	local laufrichtung = table.find(s.leute, p) % 2 == 1 and 1 or -1
	local i = (table.find(s.leute, p) * 3) % 8
	local AUFGABE = {}
	function AUFGABE.Bild()
		if not rolle("Auge") then
			local nr = s.a("Markiert")
			if nr then
				if geheWeg(Weg.davor(nr), stopp) then
					local falsch, form = s.bildfalsch(nr)
					local e = male(nr, form, MALZEIT, stopp)
					if e and e.ok and not falsch then
						b.fehler += 1
					end
				end
				return
			end
			-- In der Nähe dessen bleiben, der die Bilder sieht
			for _, q in s.leute do
				if q ~= p and q.Parent and q:GetAttribute("Rolle") == "Auge" and q:GetAttribute("Straft") ~= true then
					local ziel = Weg.boden(s.ort(q))
					if art == "gut" and ((ziel - s.ort(p)) * FLACH).Magnitude > 9 then
						geheWeg(ziel, function()
							return stopp() or s.a("Markiert") ~= nil or ((s.ort(q) - s.ort(p)) * FLACH).Magnitude < 6
						end)
					end
					break
				end
			end
			warte(0.3)
			return
		end
		if s.a("Markiert") and not rolle("Hand") then
			warte(0.3, stopp)
			return
		end
		local ziel
		if art == "achtlos" then
			for nr = 1, 8 do
				if s.bildfalsch(nr) then
					ziel = nr
				end
			end
		else
			for _ = 1, 8 do
				i = (i + laufrichtung) % 8
				if not gesehen[i + 1] then
					ziel = i + 1
					break
				end
			end
			if not ziel then
				table.clear(gesehen)
			end
		end
		if not ziel then
			return
		end
		if not geheWeg(Weg.davor(ziel), stopp) then
			if art == "gut" then
				i -= laufrichtung
			end
			return
		end
		local falsch, form = s.bildfalsch(ziel)
		if art == "gut" and warte(0.8, stopp) then
			return
		end
		if art == "faul" or falsch then
			if rolle("Hand") then
				local e = male(ziel, form, MALZEIT, stopp)
				if e and e.ok and not falsch then
					b.fehler += 1
				end
			else
				s.druecke(s.tafel(ziel).ProximityPrompt, p)
				warte(20, function()
					return stopp() or s.a("Markiert") == nil
				end)
			end
		end
		gesehen[ziel] = true
	end
	function AUFGABE.Wagen()
		local W = Z.Wagen
		local ab, dreh = s.a("WagenAb"), s.a("WagenDreh")
		local function punkt(weit)
			local ort, richtung = Weg.ring(ab + dreh * weit)
			return ort, richtung * dreh
		end
		if rolle("Auge") then
			for _, m in s.map.Mathebilder:GetChildren() do
				if m.Name == "Falle" then
					local naechste, kurz = nil, math.huge
					for nr in W.Fallen do
						if s.a("Falle" .. nr) ~= "weg" and s.a("FalleS" .. nr) < kurz then
							naechste, kurz = nr, s.a("FalleS" .. nr)
						end
					end
					if (punkt(kurz) - m.Position + V(0, 1.5, 0)).Magnitude > 0.5 then
						continue
					end
					if geheWeg(m.Position, stopp) and naechste and m.Parent then
						local k = m.ProximityPrompt
						k.PromptButtonHoldBegan.feuere(p)
						if not warte(W.Wischen + 0.05, stopp) and m.Parent then
							k.Triggered.feuere(p)
						end
					end
					return
				end
			end
		end
		if rolle("Hand") then
			local function weiter()
				if art == "faul" then
					return true
				end
				-- Er schiebt nur bis zum letzten Haken, den er vor sich sieht
				local offen, letzter = false, 0
				for nr in W.Fallen do
					if s.a("Falle" .. nr) == "weg" then
						letzter = math.max(letzter, s.a("FalleS" .. nr))
					else
						offen = true
					end
				end
				return not offen or s.a("WagenS") < letzter
			end
			local function hinten()
				local ort, richtung = punkt(s.a("WagenS"))
				return ort - richtung * W.Hinten, richtung
			end
			if not geheWeg(hinten(), stopp) then
				return
			end
			warte(6, function()
				if stopp() or s.a("WagenDreh") ~= dreh or not weiter() then
					return true
				end
				local ziel, richtung = hinten()
				s.schritt(p, ziel.X, ziel.Z)
				if not s.fest(p) then
					s.setze(p, s.ort(p), richtung)
				end
				return false
			end)
		else
			warte(0.3, stopp)
		end
	end
	local gehoert
	function AUFGABE.Gang()
		local drin = false
		for _, q in s.leute do
			drin = drin or q:GetAttribute("Innen") == true
		end
		if not drin and s.a("MaltuerNr") and rolle("Auge") then
			if geheWeg(Weg.davor(s.a("MaltuerNr")), stopp) then
				s.druecke(s.tafel(s.a("MaltuerNr") or 1).ProximityPrompt, p)
				warte(0.3)
			end
		elseif not drin and not s.a("MaltuerNr") and rolle("Hand") then
			local nr = Weg.naechste(s.ort(p))
			if geheWeg(Weg.davor(nr), stopp) then
				male(nr, "Tuer", MALZEIT, stopp)
			end
		elseif drin and not s.a("Strafbruecke") and rolle("Hand") then
			if s.a("KlopfNr") and s.welt.zeit - s.a("KlopfSeit") < Z.Gang.Hoerbar then
				gehoert = s.a("KlopfNr")
			end
			local nr = gehoert
			if art == "faul" then
				i = (i + 1) % 8
				nr = i + 1
			end
			if nr and geheWeg(Weg.davor(nr), stopp) then
				male(nr, "Bruecke", MALZEIT, stopp)
			end
			warte(0.2)
		else
			if not drin then
				gehoert = nil
			end
			warte(0.3, stopp)
		end
	end
	local function innen()
		local K = s.Kunst.Kreidewelt
		assert(K)
		local function raus()
			return p:GetAttribute("Innen") ~= true or not phase("Mathe")
		end
		if s.a("Strafbruecke") then
			geh(Z.Strafe.Fenster + 2, 0, nil, function()
				return raus() or not s.a("Strafbruecke") and s.ort(p).X > Z.Strafe.Loch[1] - 0.5
			end)
		elseif p:GetAttribute("Rolle") == "Beide" then
			geh(Z.Strafe.Tafel, 0, nil, raus)
			male(0, "Bruecke", MALZEIT, raus)
		else
			geh(Z.Gang.Klopfen, 0, nil, raus)
			warte(art == "gut" and 1 or 0.1, raus)
			s.druecke(s.map.Kreidewelt.Klopfstelle.ProximityPrompt, p)
			warte(4.2, function()
				return raus() or s.a("Strafbruecke") ~= nil
			end)
		end
	end
	local wackel = 0
	function AUFGABE.Augen()
		local ich, nah, nr = s.ort(p), math.huge, nil
		for k, cf in Weg.AUGEN do
			local stand = s.a("Auge" .. k)
			if stand == "zu" or stand == "auf" then
				-- Beide gehen zum selben: dem mit der kleinsten Nummer
				local l = #s.leute == 1 and Weg.laenge(ich, Weg.nach(ich, Weg.boden(cf.Position))) or k
				if l < nah then
					nah, nr = l, k
				end
			end
		end
		if not nr then
			warte(0.2)
			return
		end
		local cf = Weg.AUGEN[nr]
		local seit = rolle("Auge") and -2 or 4
		local platz = (cf * CFrameNew(seit, 0, 8)).Position
		if not geheWeg(Weg.boden(platz), stopp) then
			return
		end
		schau(cf.Position)
		if rolle("Hand") then
			if
				art == "faul"
				or warte(8, function()
						return stopp() or s.a("Auge" .. nr) == "auf"
					end)
					and s.a("Auge" .. nr) == "auf"
			then
				if art ~= "faul" then
					warte(0.6)
				end
				-- Ein Mensch trifft nicht immer
				wackel += 1
				local daneben = art == "gut" and wackel % 3 == 0 and 2.2 or 0.6
				local von = s.ort(p) + V(0, 1.6, 0)
				s.remote.OnServerEvent.feuere(p, "Wurf", (cf.Position + V(0, daneben, 0) - von).Unit)
				b.wuerfe = (b.wuerfe or 0) + 1
				warte(1.2, stopp)
			end
		else
			warte(1, function()
				return stopp() or s.a("Auge" .. nr) == "aus"
			end)
		end
	end
	local function mathe()
		while phase("Mathe") do
			if straft() then
				strafe()
			elseif p:GetAttribute("Innen") then
				innen()
			elseif p:GetAttribute("Gegriffen") then
				takt()
			elseif s.a("Gong") then
				table.clear(gesehen)
				if art == "gut" and gejagt() then
					fliehe()
				end
				warte(0.2)
			elseif art == "gut" and (gejagt() or gefahr(18)) then
				fliehe()
			elseif art == "gut" and (s.a("Gefangen") or 0) > 0 and befreie() then
				takt()
			else
				if aufgabe ~= s.a("Aufgabe") then
					aufgabe = s.a("Aufgabe")
					table.clear(gesehen)
					gehoert = nil
					if art == "gut" then
						warte(2, stopp) -- liest den neuen Satz
					end
				end
				if AUFGABE[aufgabe] then
					AUFGABE[aufgabe]()
				end
				takt()
			end
		end
	end
	faden = coroutine.create(function()
		while true do
			if phase("Stunde") then
				kunst()
			elseif phase("Pause") then
				pause()
			elseif phase("Mathe") then
				mathe()
			end
			takt()
		end
	end)
	function b.schritt()
		if p.Parent and p.Character and p.Character.PrimaryPart then
			local ok, fehler = coroutine.resume(faden)
			assert(ok, `{p.Name}: {fehler}\n{debug.traceback(faden)}`)
		end
	end
	return b
end
return M
