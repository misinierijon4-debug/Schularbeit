-- Testspieler für die Kirmes. Sie kennen nur, was auch ein Handy weiß: sichtbare Dinge, Attribute und die eigene Post.
-- „normal“ spielt in menschlichem Tempo mit Reaktionszeit und wackliger Hand. „faul“ läuft nur hin und drückt sofort alles.
local r = require("@lune/roblox")
local V = r.Vector3.new
local flach = V(1, 0, 1)
local M = {}

-- Richtung, in die man werfen muss, um ziel zu treffen
function M.zielen(von, ziel, W)
	local t = (ziel - von).Magnitude / W.tempo
	for _ = 1, 12 do
		t = (ziel + V(0, W.schwerkraft * t * t / 2, 0) - von).Magnitude / W.tempo
	end
	return (ziel + V(0, W.schwerkraft * t * t / 2, 0) - von).Unit
end

-- o: zufall, faul (1 = wirft gerade, 2 = zielt genau, 3 = zielt genau und läuft durch die Spuren), stoert
function M.neu(s, p, o)
	local Zahlen = s.welt.lade("src/shared/Kirmes/Zahlen")
	local W = Zahlen.WURF
	local wuerfel = o.zufall
	local function zufall(a, b)
		return a + (b - a) * wuerfel()
	end
	local b = { p = p, tricks = 0, sieht = {}, wahl = nil, ueberspringt = o.ueberspringt }
	local warte, ziel, blick = 0, nil, nil
	local spurAb, anklage, offen = {}, nil, nil
	local erschrocken = 0

	function b.post(name, daten)
		if name == "Rolle" then
			b.tricks = daten.tricks
		elseif name == "Film" then
			if daten.nr == 2 then
				b.angebot = daten.sicht
				if daten.sicht and not o.lehntAb then
					s.welt.task.delay(zufall(2, 4.5), function()
						s.sage(p, "Maske")
					end)
				end
			elseif b.ueberspringt then
				s.welt.task.delay(zufall(0.3, 1.5), function()
					s.sage(p, "Weiter")
				end)
			end
		elseif name == "Anklage" then
			anklage = daten.liste
			offen = s.welt.zeit + (o.faul and 0 or zufall(4, 12))
		end
	end

	local function gehe(x, z, dt)
		local ort = s.ort(p)
		local hin = V(x, ort.Y, z) - ort
		if hin.Magnitude < 0.5 then
			return true
		end
		if p.Character.PrimaryPart.Anchored then
			return false
		end
		s.setze(p, ort + hin.Unit * math.min(hin.Magnitude, Zahlen.TEMPO * dt), hin.Unit)
		p.Character.PrimaryPart.AssemblyLinearVelocity = hin.Unit * Zahlen.TEMPO
		return false
	end
	local function schau(wohin)
		local ort = s.ort(p)
		local hin = (wohin - ort) * flach
		if hin.Magnitude > 0.1 and not p.Character.PrimaryPart.Anchored then
			s.setze(p, ort, hin.Unit)
		end
	end
	local function naechste(liste, wo)
		local beste, nah
		for _, x in liste do
			local d = (x.ort - wo).Magnitude
			if not nah or d < nah then
				beste, nah = x, d
			end
		end
		return beste
	end
	local function masken(nurBlinzeln)
		local liste = {}
		for _, m in s.masken() do
			if m:GetAttribute("Blinzelt") then
				b.sieht[m] = b.sieht[m] or s.welt.zeit + zufall(1, 2.5)
			else
				b.sieht[m] = nil
			end
			local da = not m:GetAttribute("Liegt")
			if da and (not nurBlinzeln or (b.sieht[m] and s.welt.zeit >= b.sieht[m])) then
				table.insert(liste, { m = m, ort = m.Platz.Position })
			end
		end
		return liste
	end
	local function korb(dt)
		local K = Zahlen.KORB.orte
		local x = s.ort(p).X
		local k = math.abs(K[1][1] - x) < math.abs(K[2][1] - x) and K[1] or K[2]
		if gehe(k[1], k[2] + 1.5, dt) then
			p.Character.PrimaryPart.AssemblyLinearVelocity = V(0, 0, 0)
		end
	end

	local Bahn = s.welt.lade("src/shared/Kirmes/Bahn")
	local function spielzeug(art)
		local liste = {}
		for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
			if x:GetAttribute(art) then
				table.insert(liste, x)
			end
		end
		return liste
	end
	local function hin(ort, weit, dt)
		if ((ort - s.ort(p)) * flach).Magnitude > weit then
			gehe(ort.X, ort.Z, dt)
			return false
		end
		schau(ort)
		return true
	end
	local R, Z = Zahlen.RAD, Zahlen.ZUCKER
	local radort, zuckerort = V(R.ort[1], 0, R.ort[2] - 5), V(Z.ort[1], 0, Z.ort[2] + 3.9)
	-- s.gelesen: Was die Gruppe sich schon zugerufen hat (Nummer -> Bild)
	local function station(dt)
		local jetzt = s.welt.zeit
		if s.a("Station") == "Rad" then
			s.gelesen = s.gelesen and s.gelesen.runde == s.a("Runde") and s.gelesen or { runde = s.a("Runde") }
			local tafeln, fehlt = spielzeug("Bildtafel"), nil
			for nr, x in tafeln do
				local offen = false
				for stueck in string.gmatch(x:GetAttribute("Bilder"), "%d:%d") do
					offen = offen or not s.gelesen[tonumber(string.sub(stueck, 1, 1))]
				end
				if offen and (#s.leute == 1 or (o.nr or 1) == nr + 1 or (nr % #s.leute + 1) == (o.nr or 1)) then
					fehlt = x
				end
			end
			if fehlt then
				if hin(fehlt:GetAttribute("Ort"), 5, dt) then
					b.liest = b.liest or jetzt + zufall(1.5, 3.5)
					if jetzt > b.liest then
						b.liest = nil
						for nr, bild in string.gmatch(fehlt:GetAttribute("Bilder"), "(%d):(%d)") do
							s.gelesen[tonumber(nr)] = tonumber(bild)
						end
					end
				end
				return
			end
			if (o.nr or 1) ~= 1 then
				return -- steht Wache
			end
			if gehe(radort.X, radort.Z, dt) then
				schau(V(R.ort[1], 0, R.ort[2]))
				local soll = s.gelesen[s.a("Treffer") + 1]
				if not soll then
					return
				end
				if b.dreht and jetzt > b.dreht + 1 and not s.a("RadDreht") then
					b.dreht = nil -- erwischt worden, der Griff ist weg: noch einmal drücken
				elseif b.dreht then
					-- Loslassen, wenn das Bild nach dem Ausrollen oben steht, auf etwa eine Zehntelsekunde genau
					local w = (s.a("RadWinkel") + R.tempo ^ 2 / (2 * R.bremse) + b.daneben) % 360
					if jetzt > b.dreht + 1 and Bahn.abstand(w, -(soll - 1) * 60) < 6 then
						b.dreht = nil
						b.naechstes = jetzt + zufall(2, 3.5)
						s.sage(p, "Drehen", false)
					end
				elseif jetzt > (b.naechstes or 0) and not s.a("RadDreht") then
					b.dreht, b.daneben = jetzt, (wuerfel() + wuerfel() - 1) * 48
					s.sage(p, "Drehen", true)
				end
			end
		elseif s.a("Station") == "Zucker" then
			local saecke = spielzeug("Sack")
			if p:GetAttribute("Sack") then
				b.sucht = nil
				if gehe(zuckerort.X, zuckerort.Z, dt) then
					schau(V(Z.ort[1], 0, Z.ort[2]))
				end
				return
			end
			-- Einer rührt, sobald Zucker da ist. Allein sucht man erst alles zusammen
			local genug = s.a("Saecke") > 0 and (#s.leute > 1 or #saecke == 0)
			if (o.nr or 1) == 1 and genug or #saecke == 0 then
				if (o.nr or 1) == 1 and gehe(zuckerort.X, zuckerort.Z, dt) then
					schau(V(Z.ort[1], 0, Z.ort[2]))
					b.hand = b.hand or 0
					if jetzt > (b.ruehrt or 0) then
						b.ruehrt = jetzt + 0.1
						-- Der Daumen hängt dem Licht ein Stück hinterher und zittert
						local t = jetzt - s.a("LichtSeit") - 0.3
						s.sage(p, "Ruehren", Bahn.licht(t) + (wuerfel() + wuerfel() - 1) * 30)
					end
				end
				return
			end
			b.sucht = b.sucht or jetzt + zufall(3, 9) -- so lange schaut man in falsche Ecken
			if jetzt < b.sucht then
				gehe(54 + 14 * math.sin(jetzt * 0.5 + (o.nr or 1)), 40, dt)
				return
			end
			local x = saecke[((o.nr or 1) - 1) % #saecke + 1]
			hin(x:GetAttribute("Ort"), 2.6, dt)
		end
	end

	local function faul(dt)
		s.sage(p, "Trick")
		s.sage(p, "Maske")
		s.sage(p, "Weiter")
		if anklage and s.a("Phase") == "Anklage" then
			local nr = math.floor(zufall(1, #anklage + 0.999))
			s.sage(p, "Stimme", o.glueck and s.runde.geheim() or anklage[nr].id)
			anklage = nil
		end
		local phase = s.a("Phase")
		if phase == "Einlass" then
			gehe(52, 35, dt)
		elseif phase == "Fahrt" and s.a("Station") ~= "Masken" then
			-- Läuft zum Gerät und drückt alles: dreht immer wieder kurz, rührt irgendwo, nimmt Säcke im Vorbeigehen mit
			if s.a("Station") == "Rad" then
				if gehe(radort.X, radort.Z, dt) then
					schau(V(R.ort[1], 0, R.ort[2]))
				end
				s.sage(p, "Drehen", s.welt.zeit % 4 < 1.5)
			elseif s.a("Station") == "Zucker" then
				local sack = spielzeug("Sack")[1]
				if p:GetAttribute("Sack") or not sack then
					if gehe(zuckerort.X, zuckerort.Z, dt) then
						schau(V(Z.ort[1], 0, Z.ort[2]))
					end
					s.sage(p, "Ruehren", o.kreist and s.welt.zeit * 90 or 0)
				else
					hin(sack:GetAttribute("Ort"), 2.6, dt)
				end
			end
		elseif phase == "Fahrt" then
			if o.faul == 3 then
				for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
					if x:GetAttribute("Spur") and x:GetAttribute("Anteil") < 1 then
						local z = x:GetAttribute("Ort")
						if gehe(z.X, z.Z, dt) then
							p.Character.PrimaryPart.AssemblyLinearVelocity = V(0, 0, 0)
						end
						return
					end
				end
			end
			if (p:GetAttribute("Baelle") or 0) == 0 then
				korb(dt)
			else
				local m = naechste(masken(false), s.ort(p))
				if m then
					schau(m.ort)
					local von = s.ort(p) + V(0, W.kopf, 0)
					s.sage(p, "Wurf", o.faul == 1 and ((m.ort - von) * flach).Unit or M.zielen(von, m.ort, W))
				end
			end
		elseif phase == "Zelt" then
			gehe(58, -58, dt)
		end
	end

	function b.schritt(dt)
		if p.Parent == nil then
			return
		end
		p.Character.PrimaryPart.AssemblyLinearVelocity = V(0, 0, 0)
		if o.faul then
			faul(dt)
			return
		end
		local jetzt, phase = s.welt.zeit, s.a("Phase")
		local ort = s.ort(p)
		if phase == "Einlass" then
			gehe(48 + (o.nr or 1) * 3, 36 + (o.nr or 1), dt)
			return
		elseif phase == "Zelt" then
			gehe(54 + (o.nr or 1) * 2, -58, dt)
			return
		elseif phase == "Anklage" then
			if anklage and jetzt >= offen then
				local meiste, gut = -1, {}
				for _, v in anklage do
					if v.id ~= "s:" .. p.Name then
						if v.punkte > meiste then
							meiste, gut = v.punkte, {}
						end
						if v.punkte == meiste then
							table.insert(gut, v.id)
						end
					end
				end
				b.wahl = gut[math.floor(zufall(1, #gut + 0.999))]
				s.sage(p, "Stimme", b.wahl)
				anklage = nil
			end
			return
		elseif phase ~= "Fahrt" then
			return
		end

		-- Hasan: hören, umdrehen, anschauen
		local figur = s.welt.workspace.Hasan
		local wo = figur.PrimaryPart.Position
		if figur:GetAttribute("Zustand") == "Streife" and (wo - ort).Magnitude < 17 and not o.blind then
			erschrocken = erschrocken == 0 and jetzt + zufall(0.5, 1.4) or erschrocken
			if jetzt >= erschrocken then
				schau(wo)
				warte = jetzt + 0.5
				return
			end
		else
			erschrocken = 0
		end
		if jetzt < warte then
			return
		end
		-- Wer Hasan ist, stört, sobald er an etwas vorbeikommt
		if b.tricks > 0 and o.stoert ~= false then
			s.sage(p, "Trick")
		end
		-- Spuren: die ersten beiden Spieler suchen
		if (o.nr or 1) <= 2 then
			for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
				if x:GetAttribute("Spur") and x:GetAttribute("Anteil") < 1 then
					spurAb[x] = spurAb[x] or jetzt + zufall(3, 7)
					if jetzt >= spurAb[x] then
						local z = x:GetAttribute("Ort")
						local hin = (z - ort) * flach
						if hin.Magnitude > 5 then
							gehe(z.X, z.Z, dt)
						else
							schau(z)
						end
						return
					end
				end
			end
		end
		if s.a("Fertig") then
			return
		end
		-- Wer neugierig ist, schaut sich unterwegs Automat und Zettel an
		if o.neugierig and not p:GetAttribute("Sack") and not b.dreht then
			for _, x in spielzeug("Fund") do
				if x:GetAttribute("Anteil") < 1 then
					hin(x:GetAttribute("Ort"), 3.5, dt)
					return
				end
			end
		end
		if s.a("Station") ~= "Masken" then
			station(dt)
			return
		end
		if (p:GetAttribute("Baelle") or 0) == 0 then
			ziel = nil
			korb(dt)
			return
		end
		if ziel and not ziel.m:GetAttribute("Blinzelt") then
			ziel, blick = nil, nil
		end
		if not ziel then
			ziel = naechste(masken(true), ort)
			blick = nil
			if not ziel then
				gehe(50 + (o.nr or 1) * 2, 36, dt)
				return
			end
		end
		if math.abs(ziel.ort.X - ort.X) > 3 or ort.Z > 36 then
			gehe(ziel.ort.X + (o.nr or 1) * 0.5, 34, dt)
			return
		end
		schau(ziel.ort)
		blick = blick or jetzt + zufall(1, 2.2)
		if jetzt < blick then
			return
		end
		local von = ort + V(0, W.kopf, 0)
		local genau = M.zielen(von, ziel.ort, W)
		local wackel = o.wackel or 0.06
		local function gauss()
			return (wuerfel() + wuerfel() + wuerfel() - 1.5) * 2 * wackel
		end
		local dx, dy = gauss(), gauss()
		s.sage(p, "Wurf", (genau + V(dx, dy, 0)).Unit, ziel.ort + V(dx, dy, 0) * (ziel.ort - von).Magnitude)
		blick = nil
		warte = jetzt + 1
	end
	return b
end

-- Spielt, bis die Runde zu Ende ist. Ergebnis: Dauer je Abschnitt
function M.spiele(s, bots, grenze, jeder)
	local dauer, phase, seit = {}, nil, s.welt.zeit
	s.empfang = function(p, name, daten)
		for _, b in bots do
			if b.p == p then
				b.post(name, daten)
			end
		end
	end
	local beginn = s.welt.zeit
	local da = s.laufe(grenze or 900, function()
		if s.a("Phase") ~= phase then
			if phase then
				dauer[phase] = (dauer[phase] or 0) + s.welt.zeit - seit
			end
			phase, seit = s.a("Phase"), s.welt.zeit
		end
		for _, b in bots do
			b.schritt(0.03)
		end
		if jeder then
			jeder(phase)
		end
		return phase == "Ende"
	end)
	dauer.alles = s.welt.zeit - beginn
	assert(da, `Die Runde hängt in {phase}`)
	return dauer
end

return M
