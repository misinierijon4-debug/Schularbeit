-- Testspieler für Geisterbahn und Spiegelkabinett. Sie wissen nur, was auf einem der Handys zu sehen ist (und was man sich zuruft),
-- und brauchen für jeden neuen Auftrag eine Reaktionszeit.
local V = require("@lune/roblox").Vector3.new
local flach = V(1, 0, 1)
local M = {}

-- h: gehe(x, z, dt) -> angekommen?, schau(punkt), zufall(a, b)
function M.neu(s, p, o, h)
	local Zahlen = s.welt.lade("src/shared/Kirmes/Zahlen")
	local S = s.welt.lade("src/shared/Kirmes/Spiegel")
	local G = Zahlen.GEIST
	local api = {}
	local was, ab
	-- Erst sehen, dann verstehen, dann loslaufen
	local function bereit(auftrag)
		if auftrag ~= was then
			was, ab = auftrag, s.welt.zeit + h.zufall(0.6, 1.8) * (o.langsam or 1)
		end
		return s.welt.zeit >= ab
	end
	local function zu(auftrag, ort, blick, dt)
		if bereit(auftrag) and h.gehe(ort.X, ort.Z, dt) then
			h.schau(s.ort(p) + blick * 5)
			return true
		end
		return false
	end

	function api.geisterbahn(dt)
		local a = s.a
		local nr, rolle = a("BahnNr"), p:GetAttribute("Bahndienst")
		if not nr or not rolle or a("BahnHalt") then
			return
		end
		local solo = #s.leute == 1
		local wache = rolle == 2 or solo
		-- Die Merkbilder ruft man sich zu
		local m = s.merkbilder
		local schluessel = `{s.a("Runde")}/{nr}/{a("BahnAbschnitt")}`
		if
			not m
			or m.nr ~= schluessel
			or a("BahnFehler") and a("BahnEingabe") == 0 and #m > 0 and a("BahnBild") == 0 and not m.neu
		then
			m = { nr = schluessel, letztes = 0, neu = true }
			s.merkbilder = m
		end
		local bild, eingabe = a("BahnBild"), a("BahnEingabe")
		if bild ~= m.letztes then
			if bild > 0 then
				table.insert(m, bild)
				m.neu = false
			end
			m.letztes = bild
		end
		if nr == 2 then
			bild = m[eingabe] or 0
		end
		local links = V(-1, 0, 0)
		if rolle >= 3 then
			zu("Licht" .. rolle, G.lichter[rolle - 2] + V(6, 0, 0), links, dt)
		elseif a("BahnStrom") then
			local weg = a("BahnWeg" .. rolle)
			if weg then
				zu("Strom" .. tostring(weg), weg, links, dt)
			end
		elseif a("BahnLaden") and wache then
			zu("Laden", a("BahnLaden") + V(4, 0, 0), links, dt)
		elseif a("BahnJagd") and wache then
			local jagd = a("BahnJagd")
			if bereit("Jagd" .. a("BahnAngriff")) and h.gehe(-54, jagd.Z + 5, dt) then
				h.schau(jagd)
			end
		elseif rolle == 1 and a("BahnSuche") then
			zu("Suche" .. tostring(a("BahnSuche")), a("BahnSuche") + V(4, 0, 0), links, dt)
		elseif wache and eingabe > 0 and bild > 0 then
			if a("BahnHebel") then
				zu(`Bild{eingabe}/{bild}`, G.felder[bild], links, dt)
			else
				zu("Hebel", G.hebel, links, dt)
			end
		elseif rolle == 2 then
			zu("Warten", G.hebel + V(1, 0, 0), links, dt)
		else
			local dir = nr % 2 == 1 and -1 or 1
			zu("Schieben", V(G.x, 0, a("BahnZ") - dir * 4), V(0, 0, dir), dt)
		end
	end

	-- Was alle sehen und einander zurufen: die letzte Post je Rolle, die Bilder und die gezeigten Schritte
	function api.post(d)
		api.d = d
		local r = s.zuruf or { seiten = {}, zeichen = {}, schritte = {} }
		s.zuruf = r
		r.seiten[d.rolle] = d
		if d.teil == 1 then
			if d.anzahl == 0 and d.modus == "Vergleich" and d.rolle == 1 then
				r.zeichen = {}
			end
			r.zeichen[d.rolle] = d.bilder
			if d.originale then
				r.zeichen[1] = d.originale
			end
		elseif d.teil == 2 then
			if d.modus == "Bereit" then
				r.schritte, r.letzter = {}, nil
			end
			if d.rolle == 1 and d.bewegung > 0 and d.bewegung ~= r.letzter then
				table.insert(r.schritte, d.bewegung)
				r.letzter = d.bewegung
			end
		end
	end
	function api.spiegel(dt)
		local d, r = api.d, s.zuruf
		if not d then
			return
		end
		local k, rechts = d.rolle, V(1, 0, 0)
		if d.verdreht > 0 then
			zu("Schief" .. d.verdreht, S.ort(2, d.verdreht), rechts, dt)
		elseif d.modus == "Vergleich" then
			local i = math.min(4, d.anzahl + 1 - (d.solo and k == 2 and 4 or 0))
			zu(`Laterne{d.runde}/{i}`, S.ort(k, i), V(k == 1 and -1 or 1, 0, 0), dt)
		elseif d.modus == "Siegel" then
			zu("Siegel", S.pult, rechts, dt)
		elseif d.modus == "Wahl" then
			local ziel = S.pult
			if k == 2 and r.zeichen[1] and r.zeichen[2] then
				for i = 1, 4 do
					if r.zeichen[1][i] ~= r.zeichen[2][i] then
						ziel = V(61, 3, S.z[i])
					end
				end
			end
			zu(`Wahl{d.runde}/{ziel.Z}`, ziel, rechts, dt)
		elseif d.teil == 2 then
			if k == 1 and (not d.solo or d.modus == "Bereit" or d.modus == "Vorbild") then
				zu("Vormachen", S.ort(2, 2), rechts, dt)
			elseif d.modus == "Tanz" and r.schritte[d.schritt] then
				zu(`Tanz{d.runde}/{d.schritt}`, S.matte + S.schritte[r.schritte[d.schritt]], rechts, dt)
			else
				zu("Matte", S.matte, rechts, dt)
			end
		elseif d.modus == "Gang" then
			local rat = r.seiten[d.solo and k or 3 - k]
			if
				rat
				and rat.teil == 3
				and rat.ziel == d.zeile
				and rat.spur ~= 0
				and d.zeile <= S.reihen
				and bereit(`Reihe{d.runde}/{d.zeile}`)
			then
				local ziel, ort = S.feld(k, d.zeile, rat.spur), s.ort(p)
				if math.abs(ort.X - ziel.X) > 0.6 then
					ziel = V(ziel.X, 3, ort.Z)
				end
				h.gehe(ziel.X, ziel.Z, dt)
			else
				h.schau(s.ort(p) + V(k == 1 and -1 or 1, 0, 0))
			end
		end
	end
	-- Ist diese Spur gerade zu erreichen? In den Gängen steht die Scheibe dazwischen
	function api.erreichbar(ort)
		local d = s.a("Station") == "Spiegelkabinett" and not s.a("Fertig") and api.d
		return not d or d.teil < 3 or (ort.X < 55) == (d.rolle == 1)
	end
	-- Hin zum Trick, wenn man selbst Hasan ist
	function api.stoere(dt)
		if s.a("Station") == "Geisterbahn" then
			h.gehe(G.hebel.X, G.hebel.Z, dt)
		else
			h.gehe(56, -14, dt)
		end
	end
	return api
end

-- Spielt blind: läuft in die Halle und drückt alles
function M.faul(s, p, h, dt)
	for _, wort in { "Trick", "Wurf", "Drehen", "Ruehren", "Weiche", "Spiegel", "Sicher", "Geschafft" } do
		s.sage(p, wort, true)
	end
	local ort = s.a("Station") == "Geisterbahn" and V(-58, 3, 5) or V(54, 3, -14)
	if h.gehe(ort.X, ort.Z, dt) then
		h.schau(s.ort(p) + flach * V(0, 0, -5))
	end
end
return M
