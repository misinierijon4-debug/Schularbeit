-- Durch die echte Runde mit der nachgebauten Karte, zuerst zu zweit.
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
local function spiel(n, faul, fall)
	local post, urteil = {}, false
	local ende, weg, falsch, manuell = false, false, false, false
	local wer = fall == "zweite" and 0.5 or 0
	local handy = n == 2 and not faul and (not fall or fall == "niemand")
	local s = Welt.neu({ table.unpack(namen, 1, n) }, {
		handy = handy,
		sprache = "fr",
		tausch = function()
			return fall == "niemand", wer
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
	s.empfang = function(p, name, d)
		if name == "Urteil" then
			urteil = true
		end
		if not urteil and p == s.leute[n] then
			table.insert(post, tostring(s.welt.zeit) .. name .. text(d))
		end
		if name == "Rolle" and d.tricks > 0 then
			assert(p.Name == (fall == "zweite" and "Ben" or "Anna") and fall ~= "niemand")
		end
		if name == "Anklage" and n == 2 then
			assert(#d.liste == 5)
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
	s.laufe(410, function()
		local a = s.a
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
					elseif a("BahnKontakt") then "Kontakt"
					elseif a("BahnFehler") then "Fehler"
					elseif a("BahnBild") > 0 and a("BahnHebel") then "Bild"
					else "Wagen"
				local name = typ .. me:GetAttribute("Bahndienst")
				if ordner and not bilder[name] then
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
				if fall == "falsch" and not falsch and a("BahnFehler") and bild == 0 then
					assert(a("Treffer") == 0 and a("BahnZ") == G.start)
					falsch = true
				end
				if fall == "falsch" and not manuell and a("BahnNr") == 2 and bild > 0 and a("BahnWahl") == bild then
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
				elseif (rolle == 2 or #s.leute == 1) and bild > 0 and a("BahnWahl") ~= bild then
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
	return table.concat(post, "\n")
end
local duo = spiel(2, false)
assert(duo == spiel(2, false, "niemand"), "Ben erkennt Annas Rolle an der Post")
spiel(2, true)
spiel(2, false, "ausstieg")
spiel(2, false, "falsch")
spiel(1, false)
assert(spiel(3, false) == spiel(3, false, "zweite"), "Cleo erkennt den Täter an der Post")
spiel(4, false)
