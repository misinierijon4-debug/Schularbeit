-- Testspieler für die Kirmes. Sie kennen nur, was auch ein Handy weiß: sichtbare Dinge, Attribute und die eigene Post.
-- „normal“ spielt in menschlichem Tempo mit Reaktionszeit und wackliger Hand. „faul“ läuft nur hin und drückt sofort alles.
local r = require("@lune/roblox")
local V = r.Vector3.new
local flach = V(1, 0, 1)
local Akte = require("./akte")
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
		elseif name == "Spiegel" then
			b.akte.post(daten)
		elseif name == "Ruf" then
			b.ruf = daten.bild
		elseif name == "Rad" then
			b.ruf, b.rief = nil, 0
		elseif name == "Auftrag" then
			b.auftrag, b.auftragBis = daten.ort, s.welt.zeit + daten.frist
		elseif name == "AuftragFertig" then
			b.auftrag = nil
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
	local hilfen = { gehe = gehe, schau = schau, zufall = zufall }
	b.akte = Akte.neu(s, p, o, hilfen)
	local function drinnen()
		return s.a("Ort") ~= "Budengasse"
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
	------------------------------------------------------------------ Zu mehreren: Einer macht, einer hilft, nach jedem Schritt getauscht
	-- Wer dran ist: der Erste, der nicht gerade pausiert und die Hände frei hat. Ergebnis: dran?, der Helfer?
	local function rollen()
		local macher, helfer
		for nr, x in s.leute do
			if s.a("Pause") ~= x.Name and not x:GetAttribute("Sack") and not macher then
				macher = nr
			end
		end
		for nr in s.leute do
			helfer = helfer or nr ~= macher and nr or nil
		end
		return macher and s.leute[macher] == p, helfer and s.leute[helfer] == p
	end
	local function auftrag(dt)
		if
			b.auftrag
			and s.welt.zeit < b.auftragBis
			and not p:GetAttribute("Sack")
			and (p:GetAttribute("Baelle") or 0) == 0
		then
			hin(b.auftrag, 1.5, dt)
			return true
		end
		return false
	end
	local function zusammen(dt)
		local jetzt, art = s.welt.zeit, s.a("Station")
		local dran, hilft = rollen()
		if not dran and (b.ausrede ~= false) and auftrag(dt) then
			return
		end
		if art == "Masken" then
			if (p:GetAttribute("Baelle") or 0) > 0 then
				return true -- werfen wie allein
			end
			local wirft = false
			for _, x in s.leute do
				wirft = wirft or (x:GetAttribute("Baelle") or 0) > 0
			end
			if dran and not wirft then
				return true -- Bälle holen wie allein
			end
			if hilft or dran then
				-- leuchtet eine Maske nach der anderen ab und bleibt auf der, die blinzelt
				local liste = s.masken()
				for _, m in liste do
					if m:GetAttribute("Blinzelt") then
						schau(m.Platz.Position)
						return
					end
				end
				if gehe(54 + (o.nr or 1), 38, dt) then
					local i = math.floor(jetzt / 0.9) % #liste + 1
					schau(liste[i].Platz.Position)
				end
			end
		elseif art == "Rad" then
			if dran then
				if gehe(radort.X, radort.Z, dt) then
					schau(V(R.ort[1], 0, R.ort[2]))
					b.drehe(b.ruf)
				end
			elseif hilft then
				local tafel = spielzeug("Bildtafel")[1]
				if b.tafel ~= tafel then
					b.tafel, b.tafelAb = tafel, jetzt + zufall(2, 6)
				end
				if tafel and jetzt < b.tafelAb then
					gehe(54 + 14 * math.sin(jetzt * 0.5), 40, dt)
				elseif tafel and hin(tafel:GetAttribute("Ort"), 5, dt) then
					local bild = string.match(tafel:GetAttribute("Bilder"), "%d:(%d)")
					b.liest = b.liest or jetzt + zufall(1, 2.5)
					if bild and jetzt > b.liest and jetzt > (b.rief or 0) then
						b.rief, b.liest = jetzt + 7, nil -- ruft noch einmal, wenn nichts passiert
						s.sage(p, "Ruf", tonumber(bild))
					end
				end
			end
		else
			if p:GetAttribute("Sack") then
				b.sucht = nil
				if gehe(zuckerort.X - 2, zuckerort.Z, dt) then
					schau(V(Z.ort[1], 0, Z.ort[2]))
				end
			elseif dran then
				if gehe(zuckerort.X, zuckerort.Z, dt) then
					schau(V(Z.ort[1], 0, Z.ort[2]))
					b.ruehre()
				end
			else
				b.sucht = b.sucht or zufall(3, 9)
				b.sucht -= s.a("Ruehrt") and dt or 0
				local saecke = spielzeug("Sack")
				local sack = saecke[((o.nr or 1) - 1) % math.max(#saecke, 1) + 1]
				if sack and b.sucht <= 0 then
					hin(sack:GetAttribute("Ort"), 2.6, dt)
				else
					gehe(54 + 14 * math.sin(jetzt * 0.5 + (o.nr or 1)), 40, dt)
				end
			end
		end
	end
	function b.drehe(soll)
		local jetzt = s.welt.zeit
		if b.dreht and jetzt > b.dreht + 1 and not s.a("RadDreht") then
			b.dreht = nil -- erwischt worden, der Griff ist weg: loslassen und noch einmal drücken
			s.sage(p, "Drehen", false)
		elseif b.dreht and soll then
			-- Loslassen, wenn das Bild nach dem Ausrollen oben steht, auf etwa eine Zehntelsekunde genau
			local w = (s.a("RadWinkel") + R.tempo ^ 2 / (2 * R.bremse) + b.daneben) % 360
			if jetzt > b.dreht + 1 and Bahn.abstand(w, -(soll - 1) * 60) < 6 then
				b.dreht = nil
				b.naechstes = jetzt + zufall(2, 3.5)
				s.sage(p, "Drehen", false)
			end
		elseif soll and jetzt > (b.naechstes or 0) and not s.a("RadDreht") then
			b.dreht, b.daneben = jetzt, (wuerfel() + wuerfel() - 1) * 48
			s.sage(p, "Drehen", true)
		end
	end
	function b.ruehre()
		local jetzt = s.welt.zeit
		if jetzt > (b.ruehrt or 0) then
			b.ruehrt = jetzt + 0.1
			-- Der Daumen hängt dem Licht ein Stück hinterher und zittert
			s.sage(p, "Ruehren", Bahn.licht(jetzt - s.a("LichtSeit") - 0.3) + (wuerfel() + wuerfel() - 1) * 30)
		end
	end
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
				b.drehe(s.gelesen[s.a("Treffer") + 1])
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
					b.ruehre()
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
			if drinnen() then
				local start = Zahlen.AKTE[s.a("Ort")].start
				gehe(start.X, start.Z, dt)
			else
				gehe(52, 35, dt)
			end
		elseif phase == "Fahrt" and drinnen() then
			Akte.faul(s, p, hilfen, dt)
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
		if phase == "Einlass" and drinnen() then
			local start = Zahlen.AKTE[s.a("Ort")].start
			gehe(start.X, start.Z + (o.nr or 1), dt)
			return
		elseif phase == "Einlass" then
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

		-- Festgehalten: rufen. Der andere läuft hin und leuchtet
		if p:GetAttribute("Gefangen") then
			if jetzt > (b.ruft or 0) then
				b.ruft = jetzt + 1
				s.sage(p, "Hilfe")
			end
			return
		end
		for _, x in s.leute do
			if x ~= p and x:GetAttribute("Gefangen") and not o.blind then
				b.eilt = b.eilt or jetzt + zufall(0.8, 2)
				if jetzt >= b.eilt then
					hin(s.ort(x), 4, dt)
					return
				end
			end
		end
		if b.eilt and jetzt > b.eilt + 14 then
			b.eilt = nil
		end

		-- Hasan: hören, umdrehen, anschauen
		local figur = s.welt.workspace.Hasan
		local wo = figur.PrimaryPart.Position
		if
			not drinnen()
			and figur:GetAttribute("Zustand") == "Streife"
			and (wo - ort).Magnitude < 17
			and not o.blind
		then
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
			b.schleicht = drinnen() and (b.schleicht or jetzt + zufall(12, 25)) or nil
			if b.schleicht and jetzt > b.schleicht and jetzt < b.schleicht + 8 then
				b.akte.stoere(dt)
				return
			end
		else
			b.schleicht = nil
		end
		-- Spuren: die ersten beiden Spieler suchen
		if (o.nr or 1) <= 2 then
			for _, x in s.welt.workspace.KirmesSpiel:GetChildren() do
				if
					x:GetAttribute("Spur")
					and x:GetAttribute("Anteil") < 1
					and b.akte.erreichbar(x:GetAttribute("Ort"))
				then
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
		if drinnen() then
			if s.a("Station") == "Geisterbahn" then
				b.akte.geisterbahn(dt)
			else
				b.akte.spiegel(dt)
			end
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
		if #s.leute > 1 then
			if not zusammen(dt) then
				return
			end
		elseif s.a("Station") ~= "Masken" then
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
