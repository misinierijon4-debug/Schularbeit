-- Künstliche Spieler für Nacht 3. Jeder ist ein eigener kleiner Plan, der jeden Takt einen Schritt macht.
-- „gut“: schaut sich um, flieht, lenkt ab. „faul“: läuft zum nächsten Ziel und drückt alles sofort.
-- „achtlos“: kennt das falsche Bild schon, geht stur hin und beachtet Roan nie.
local r = require("@lune/roblox")
local V = r.Vector3.new
local M = {}

-- s: Welt, p: Spieler, art: Verhalten. Liefert schritt()
function M.neu(s, p, art)
	local Weg, Z = s.Weg, s.Zahlen
	local b = { art = art, fang = 0, gemalt = 0, fehler = 0, rettungen = 0, erwischt = false }
	local gesehen = {} -- Tafel -> Runde, in der er sie für richtig befunden hat
	local runde, rundeBild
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
			-- Ein kurzer Umweg für Kreide, jeder in eine andere Richtung
			local nr = table.find(s.leute, p)
			local ziel = nr % 2 == 1 and { -27, 6 } or { -2, 27 }
			geh(ziel[1], ziel[2], nil, vorbei)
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
	local function mathe()
		local laufrichtung = table.find(s.leute, p) % 2 == 1 and 1 or -1
		local i = (table.find(s.leute, p) * 3) % 8
		while phase("Mathe") do
			if straft() then
				strafe()
				continue
			elseif p:GetAttribute("Gegriffen") then
				takt()
				continue
			end
			local bild = s.map.Mathebilder:FindFirstChild("1")
			if bild ~= rundeBild and s.a("Gong") == nil then
				rundeBild, runde = bild, (runde or 0) + 1
				table.clear(gesehen)
			end
			if s.a("Gong") then
				if art == "gut" and gejagt() then
					fliehe()
				end
				warte(0.2)
				continue
			end
			if art == "gut" then
				if gejagt() then
					fliehe()
					continue
				elseif gefahr(20) then
					fliehe()
					continue
				elseif (s.a("Gefangen") or 0) > 0 and befreie() then
					continue
				end
			end
			-- Nächste Tafel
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
				takt()
				continue
			end
			local da = geheWeg(Weg.davor(ziel), function()
				return unterbrochen() or s.a("Gong") or art == "gut" and (gejagt() or gefahr(18))
			end)
			if not da then
				if art == "gut" then
					i -= laufrichtung
				end
				takt()
				continue
			end
			local falsch, form = s.bildfalsch(ziel)
			if art == "gut" then
				if warte(0.8, function()
					return unterbrochen() or gejagt()
				end) then
					continue
				end
			end
			if art == "faul" or falsch then
				-- Der Faule malt einfach nach, was dasteht
				local e = male(ziel, form, MALZEIT, function()
					return unterbrochen() or s.a("Gong") or art == "gut" and gejagt()
				end)
				if e and e.ok and not falsch then
					b.fehler += 1
				end
			end
			gesehen[ziel] = true
			takt()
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
