-- Nur die Geisterbahn, zuerst zu zweit: Fehlwahl, Ausstieg, Hasans Jagd, drehende Köpfe und das Geheimnis bis zum ersten Trick.
local Welt = require("./welt")
local V = require("@lune/roblox").Vector3.new
local namen = { "Anna", "Ben", "Cleo", "Dani" }
local function text(v)
	if type(v) ~= "table" then
		return tostring(v)
	end
	local felder = {}
	for k, x in v do
		table.insert(felder, tostring(k) .. "=" .. text(x))
	end
	table.sort(felder)
	return "{" .. table.concat(felder, ",") .. "}"
end
local varianten = {}
local function spiel(n, faul, fall)
	local post, urteil, gemerkt = {}, false, -1
	local ende, weg, falsch, manuell = false, false, false, false
	local wer = fall == "zweite" and 0.5 or 0
	local wache = fall == "wache"
	local handy = n == 2 and not faul and (not fall or fall == "niemand" or wache)
	local s = Welt.neu(wache and { "Ben", "Anna" } or { table.unpack(namen, 1, n) }, {
		handy = handy,
		saat = fall == "falsch" and 4 or n == 4 and 2 or 1,
		akte = { "Geisterbahn" },
		sprache = wache and "de" or "fr",
		tausch = function()
			return wache or fall == "niemand", wer
		end,
	})
	-- Wie Ausstattung: Nach dem Laden gibt es bei diesen Masken keinen „Platz“ mehr.
	local koepfe = {}
	local function tausche(m)
		local ersatz = m.Platz:Clone()
		ersatz.Name = "Maske"
		ersatz:SetAttribute("BauteilRuhe", ersatz.CFrame)
		ersatz.Parent = m
		m.Platz:Destroy()
		m.Ersatz:Destroy()
	end
	for _, m in s.karte.Geisterbahn:GetDescendants() do
		if
			string.match(m:GetAttribute("Bauteil") or "", "^Maske")
			and (
				m:IsDescendantOf(s.karte.Geisterbahn.Geisterbahnwagen)
				or m.Platz.CFrame.Position.Z > 7
				or m.Platz.CFrame.Position.Z < -28
			)
		then
			table.insert(koepfe, m)
		end
	end
	assert(#koepfe == 3)
	if fall == "ausstieg" then
		tausche(koepfe[2])
	end
	local anfang, gedreht = {}, {}
	for i, m in koepfe do
		anfang[i] = m:GetPivot().LookVector
	end
	local G = s.welt.lade("src/shared/Kirmes/Zahlen").GEIST
	local ordner = require("@lune/process").args[1]
	local bilder = {}
	local vorher, stopps, tricks, wechsel = false, 0, 0, 0
	local alt, start
	local folge, letztes, abschnitt = {}, 0, 0
	local angriffe, spuk, aktiv, blitze, vorherJagd = 0, 0, false, 0, false
	local zeiten = {}
	local blockiert = 0
	s.empfang = function(p, name, d)
		if name == "Trick" or name == "Urteil" then -- ab dem ersten Trick darf man etwas wissen
			urteil = true
		end
		if not urteil and p == s.leute[n] then
			table.insert(post, tostring(s.welt.zeit) .. name .. text(d))
		end
		if name == "Rolle" and d.tricks > 0 then
			assert(p.Name == (fall == "zweite" and "Ben" or "Anna") and fall ~= "niemand")
		end
		if name == "Anklage" and n == 2 then
			assert(#d.liste == 6)
		end
		if name == "Film" then
			if d.nr == 2 then
				s.sage(p, "Maske")
			else
				s.sage(p, "Weiter")
			end
		elseif name == "Trick" and p == s.leute[1] then
			assert(d.art == "Weiche")
			tricks += 1
		end
	end
	s.laufe(600, function()
		local a = s.a
		if not urteil and s.welt.zeit > gemerkt + 1 then
			gemerkt = s.welt.zeit
			table.insert(post, tostring(gemerkt) .. text(s.karte.attribute))
		end
		local phase = a("Phase")
		if phase == "Zelt" and not ende then
			ende = s.welt.zeit - start
		end
		if fall == "ausstieg" and not weg and a("BahnHalt") then
			s.geht(s.leute[2])
			weg = true
		end
		if handy then
			local me = s.leute[1]
			local cam = s.welt.workspace.CurrentCamera
			cam.CFrame = me.Character.PrimaryPart.CFrame * require("@lune/roblox").CFrame.new(0, 2, 0)
			if phase == "Fahrt" and a("BahnNr") then
				local typ = if a("BahnHalt")
					then "Halt"
					elseif a("BahnStrom") then "Laterne"
					elseif a("BahnJagd") and a("BahnGeblendet") > 0.25 then "Jagd"
					elseif a("BahnLaden") then "Laden"
					elseif a("BahnNr") == 2 and a("BahnBild") > 0 then "Merken"
					elseif a("BahnNr") == 2 and a("BahnEingabe") > 0 and a("BahnHebel") then "Erinnern"
					elseif a("BahnSuche") then "Suchen"
					elseif a("BahnKontakt") then "Kontakt"
					elseif a("BahnFehler") then "Fehler"
					elseif a("BahnBild") > 0 and a("BahnHebel") then "Bild"
					else "Wagen"
				local name = typ .. me:GetAttribute("Bahndienst")
				if ordner and fall ~= "niemand" and not bilder[name] then
					bilder[name] = true
					require("./bild").speichere(s, ordner .. "/" .. name .. ".json")
				end
			end
		end
		if phase == "Ende" then
			return true
		end
		for i, p in s.leute do
			if phase == "Einlass" then
				s.setze(p, V(-52, 3, i), V(0, 0, -1))
			elseif phase == "Zelt" or phase == "Anklage" then
				s.setze(p, V(58, 3, -62), V(1, 0, 0))
				if phase == "Anklage" then
					s.sage(p, "Stimme", n == 1 and "b:1" or "s:Anna")
				end
			elseif phase == "Fahrt" and a("BahnNr") then
				start = start or s.welt.zeit
				local nr = a("BahnNr")
				zeiten[nr] = zeiten[nr] or math.floor(s.welt.zeit - start)
				local jagd = a("BahnJagd")
				if jagd and not vorherJagd then
					assert(nr == 3)
					angriffe += 1
				end
				vorherJagd = jagd ~= nil
				if a("BahnSpuk") > 0 and not aktiv then
					assert(spuk == 0 and nr == 2)
					spuk = a("BahnSpuk")
					varianten[spuk] = true
				end
				aktiv = a("BahnSpuk") > 0
				if abschnitt ~= a("BahnAbschnitt") or a("BahnFehler") and a("BahnEingabe") == 0 then
					abschnitt = a("BahnAbschnitt")
					folge = {}
				end
				local halt = a("BahnHalt")
				if halt then
					for j, m in koepfe do
						if (anfang[j] - m:GetPivot().LookVector).Magnitude > 0.03 then
							gedreht[j] = true
						end
					end
				end
				if halt and not vorher then
					if fall == "ausstieg" then
						tausche(koepfe[1])
					end
					stopps += 1
				end
				vorher = halt
				local rolle = p:GetAttribute("Bahndienst")
				local bild = a("BahnBild")
				local eingabe = a("BahnEingabe")
				if nr == 2 then
					if bild > 0 and letztes == 0 then
						table.insert(folge, bild)
						blitze += 1
					end
					letztes = bild
					if eingabe > 0 then
						assert(bild == 0 and folge[eingabe], "Hinweis war nicht verdeckt oder wurde nie gezeigt")
					end
					bild = folge[eingabe] or folge[#folge] or 0
				end
				if fall == "falsch" and not falsch and a("BahnFehler") and bild == 0 then
					assert(a("Treffer") == 0 and a("BahnZ") == G.start)
					falsch = true
				end
				if
					fall == "falsch"
					and not manuell
					and a("BahnNr") == 2
					and bild > 0
					and a("BahnFrei")
					and a("BahnWahl") == bild
				then
					s.sage(s.leute[2], "Trick")
					assert(a("BahnWahl") == bild)
					s.sage(s.leute[1], "Trick")
					manuell = a("BahnWahl") ~= bild
				end
				local ziel, blick
				if faul then
					ziel = i == 1 and V(-58, 3, 5) or G.hebel + V(0, 3, 0)
					blick = V(0, 0, -1)
					for _, wort in { "Trick", "Wurf", "Drehen", "Ruehren", "Weiche", "Schieben" } do
						s.sage(p, wort, true)
					end
				elseif fall == "falsch" and not falsch and rolle == 2 and bild > 0 then
					ziel = (a("BahnHebel") and G.felder[bild % 3 + 1] or G.hebel) + V(0, 3, 0)
					blick = V(-1, 0, 0)
				elseif rolle >= 3 then
					ziel = G.lichter[rolle - 2] + V(6, -2, 0)
					blick = V(-1, 0, 0)
				elseif a("BahnStrom") then
					ziel = a("BahnWeg" .. rolle) or s.ort(p)
					blick = V(-1, 0, 0)
				elseif a("BahnLaden") and (rolle == 2 or #s.leute == 1) then
					ziel = a("BahnLaden") * V(1, 0, 1) + V(4, 3, 0)
					blick = V(-1, 0, 0)
				elseif jagd and (rolle == 2 or #s.leute == 1) then
					ziel = V(-54, 3, jagd.Z + 5)
					blick = (jagd * V(1, 0, 1) - ziel * V(1, 0, 1)).Unit
					if fall == "falsch" and angriffe == 1 and blockiert < 250 then
						blockiert += 1
						blick = V(1, 0, 0)
						assert(a("BahnGeblendet") == 0 and a("BahnZ") >= G.start - G.jagd[1] - 0.01)
					end
				elseif rolle == 1 and a("BahnSuche") then
					ziel = a("BahnSuche") * V(1, 0, 1) + V(4, 3, 0)
					blick = V(-1, 0, 0)
				elseif (rolle == 2 or #s.leute == 1) and eingabe > 0 then
					ziel = (a("BahnHebel") and G.felder[bild] or G.hebel) + V(0, 3, 0)
					blick = V(-1, 0, 0)
				elseif rolle == 2 or a("Fertig") then
					ziel = G.hebel + V(1, 3, 0)
					blick = V(-1, 0, 0)
				else
					if alt ~= p then
						wechsel += 1
						alt = p
					end
					local dir = a("BahnNr") % 2 == 1 and -1 or 1
					ziel = V(G.x, 3, a("BahnZ") - dir * 4)
					blick = V(0, 0, dir)
				end
				local delta = ziel - s.ort(p)
				if delta.Magnitude > 0.34 then
					s.setze(p, s.ort(p) + delta.Unit * 0.34, delta.Unit)
				else
					s.setze(p, ziel, blick)
				end
			end
		end
	end)
	print(
		n,
		fall or (faul and "Knöpfe" or "Team"),
		"Strecken",
		s.a("Treffer"),
		"Halt",
		stopps,
		"Tricks",
		tricks,
		"Fahrt (s)",
		math.floor(ende)
	)
	assert(s.a("Phase") == "Ende" and #s.geschafft == 1)
	if faul then
		assert(not s.a("Gut") and s.a("Treffer") == 0)
	else
		print("Beginn", zeiten, "Jagd", angriffe, "Spuk", spuk, "Blitze", blitze)
		assert(angriffe == #G.jagd and spuk > 0 and blitze >= 4 and G.fahrten == 3)
		for j, m in koepfe do
			assert(gedreht[j] and (anfang[j] - m:GetPivot().LookVector).Magnitude < 0.01, "Kopf " .. j)
		end
		assert(s.a("Fertig") and stopps == 1 and tricks >= 1 and (weg or n == 1 or wechsel == G.fahrten))
	end
	if fall == "falsch" then
		assert(falsch and manuell, "Fehlversuch und echter Trick")
	end
	if fall == "ausstieg" then
		assert(weg)
	end
	return post
end
local function gleich(a, b, wer)
	local n = math.min(#a, #b) -- der erste Trick darf früher oder später kommen
	assert(n > 80, "Zu wenig verglichen")
	for i = 1, n do
		assert(a[i] == b[i], `{wer}\n{a[i]}\n{b[i]}`)
	end
end
gleich(spiel(2, false), spiel(2, false, "niemand"), "Ben erkennt Annas Rolle an der Post")
spiel(2, false, "wache")
spiel(2, true)
spiel(2, false, "ausstieg")
spiel(2, false, "falsch")
spiel(1, false)
gleich(spiel(3, false), spiel(3, false, "zweite"), "Cleo erkennt den Täter an der Post")
spiel(4, false)
assert(varianten[1] and varianten[2], "Beide Varianten müssen vorkommen")
