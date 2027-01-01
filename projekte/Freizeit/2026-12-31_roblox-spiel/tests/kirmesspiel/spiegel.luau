-- Nur das Spiegelkabinett: Nur aus den beiden Handyansichten spielen. Kein Zugriff auf Lösungen des Servers.
local Welt = require("./welt")
local V = require("@lune/roblox").Vector3.new
local namen = { "Anna", "Ben", "Cleo", "Dani" }
local function text(wert)
	if type(wert) == "table" then
		local namen = {}
		for name in wert do
			table.insert(namen, name)
		end
		table.sort(namen, function(a, b)
			return tostring(a) < tostring(b)
		end)
		local teile = {}
		for _, name in namen do
			table.insert(teile, `{name}={text(wert[name])}`)
		end
		return "{" .. table.concat(teile, ",") .. "}"
	end
	return `{typeof(wert)}:{tostring(wert)}`
end
local vergleich = {}
local function spiel(n, fall, saat)
	local s = Welt.neu({ table.unpack(namen, 1, n) }, {
		handy = n == 2 and fall ~= "blind",
		akte = { "Spiegelkabinett" },
		sprache = fall == "niemand" and "fr" or "de",
		saat = saat or 1,
		tausch = function()
			return fall == "niemand", 0
		end,
	})
	local S = s.welt.lade("src/shared/Kirmes/Spiegel")
	local nachricht, seiten, zeichen, schritte = {}, {}, {}, {}
	local start, ende, spuk, tricks, akt = nil, nil, 0, 0, 0
	local zeiten = {}
	local zuletzt = nil
	local index = 0
	local offen = false
	s.empfang = function(p, name, d)
		offen = offen or name == "Trick" -- ab dem ersten Trick darf man etwas wissen
		if
			not saat
			and not offen
			and n == 2
			and p == s.leute[2]
			and s.a("Phase") == "Fahrt"
			and (fall == "team" or fall == "niemand")
		then
			index += 1
			local paket = `{s.welt.zeit} {name} {text(d)}`
			if fall == "team" then
				vergleich[index] = paket
			elseif vergleich[index] then
				assert(vergleich[index] == paket, `Fremdes Handy unterscheidet sich bei {name}`)
			end
		end
		if name == "Film" then
			s.sage(p, d.nr == 2 and "Maske" or "Weiter")
		elseif name == "Rolle" and d.tricks > 0 then
			assert(p.Name == "Anna" and fall ~= "niemand")
		elseif name == "Spiegelschreck" and p == s.leute[1] then
			assert(spuk == 0)
			spuk = d.nr
		elseif name == "Trick" and p == s.leute[1] then
			assert(d.art == "Spiegel")
			tricks += 1
		elseif name == "Spiegel" then
			if n == 2 then
				local erste = d.teil == 2 and 2 or 1
				assert(d.rolle == (p == s.leute[1] and erste or 3 - erste))
			end
			nachricht[p] = d
			seiten[d.rolle] = d
			if d.teil == 1 then
				if d.anzahl == 0 and d.modus == "Vergleich" and d.rolle == 1 then
					zeichen = {}
				end
				zeichen[d.rolle] = d.bilder
				if d.originale then
					assert(d.solo)
					zeichen[1] = d.originale
				end
			elseif d.teil == 2 then
				if d.rolle == 2 then
					assert(d.bewegung == 0)
				end
				if d.modus == "Bereit" then
					schritte = {}
					zuletzt = nil
				end
				if d.rolle == 1 and d.bewegung > 0 and d.bewegung ~= zuletzt then
					table.insert(schritte, d.bewegung)
					zuletzt = d.bewegung
				end
			elseif d.teil == 3 and not d.solo then
				assert(d.rolle ~= d.andere)
			end
		end
	end
	local function lauf(p, ziel, blick)
		local d = ziel - s.ort(p)
		if d.Magnitude > 0.32 then
			s.setze(p, s.ort(p) + d.Unit * 0.32, d.Unit)
		else
			s.setze(p, ziel, blick or V(1, 0, 0))
		end
	end
	local akte = {}
	s.laufe(1100, function()
		local phase = s.a("Phase")
		if phase == "Ende" then
			return true
		end
		if phase == "Fahrt" then
			akte[s.a("Akt")] = true
		end
		if phase == "Fahrt" and not start then
			start = s.welt.zeit
			akt = s.a("Akt")
		end
		if phase == "Zelt" and start and not ende then
			ende = s.welt.zeit - start
		end
		for _, p in s.leute do
			if phase == "Einlass" then
				s.setze(p, V(52, 3, -6), V(1, 0, 0))
			elseif phase == "Zelt" or phase == "Anklage" then
				s.setze(p, V(58, 3, -62), V(1, 0, 0))
				s.sage(p, "Stimme", p.Name == "Anna" and "niemand" or "s:Anna")
			elseif phase == "Fahrt" and nachricht[p] then
				local d = nachricht[p]
				zeiten[d.teil] = zeiten[d.teil] or math.floor(s.welt.zeit - start)
				local k = d.rolle
				if fall == "blind" then
					for _, wort in { "Trick", "Wurf", "Spiegel", "Sicher", "Weiter", "Geschafft" } do
						s.sage(p, wort, 1)
					end
					lauf(p, S.pult)
				elseif d.verdreht > 0 then
					lauf(p, S.ort(2, d.verdreht))
				elseif d.modus == "Vergleich" then
					lauf(
						p,
						S.ort(k, math.min(4, d.anzahl + 1 - (d.solo and k == 2 and 4 or 0))),
						V(k == 1 and -1 or 1, 0, 0)
					)
				elseif d.modus == "Siegel" then
					lauf(p, S.pult)
				elseif d.modus == "Wahl" then
					local ziel = S.pult
					if k == 2 then
						for i = 1, 4 do
							if zeichen[1][i] ~= zeichen[2][i] then
								ziel = V(61, 3, S.z[i])
							end
						end
					end
					lauf(p, ziel)
				elseif d.teil == 2 then
					if k == 1 and (not d.solo or d.modus == "Bereit" or d.modus == "Vorbild") then
						lauf(p, S.ort(2, 2))
					elseif d.modus == "Tanz" then
						assert(schritte[d.schritt], "Keine Bewegung gezeigt")
						lauf(p, S.matte + S.schritte[schritte[d.schritt]])
					else
						lauf(p, S.matte)
					end
				elseif d.modus == "Gang" then
					local hint = seiten[d.solo and k or 3 - k]
					if hint and hint.teil == 3 and hint.ziel == d.zeile and hint.spur ~= 0 and d.zeile <= S.reihen then
						local ziel = S.feld(k, d.zeile, hint.spur)
						local pos = s.ort(p)
						if math.abs(pos.X - ziel.X) > 0.4 then
							ziel = V(ziel.X, 3, pos.Z)
						end
						lauf(p, ziel, V(k == 1 and -1 or 1, 0, 0))
					end
				end
			end
		end
	end)
	print(n, fall, akt, s.a("Station"), s.a("Treffer"), spuk, tricks, ende, zeiten)
	assert(akte[1] and s.a("Phase") == "Ende" and #s.geschafft == 1)
	if fall == "blind" then
		assert(not s.a("Gut") and s.a("Treffer") == 0)
	else
		assert(s.a("Fertig") and spuk > 0 and tricks > 0)
	end
	if fall == "niemand" then
		assert(math.min(index, #vergleich) > 100, `{index} {#vergleich}`)
	end
	return spuk
end
local erste = spiel(2, "team")
assert(spiel(2, "team", 2) ~= erste or spiel(2, "team", 7) ~= erste, "Beide Schrecken müssen vorkommen")
spiel(2, "blind")
spiel(2, "niemand")
spiel(1, "team", 3)
spiel(3, "team", 4)
spiel(4, "team", 6)
