-- Spielt die ganze Stunde durch: allein, zu zweit, mit Abbruch und mit zufälligem Unsinn. Geprüft wird vor allem:
-- Niemand stürzt, niemand hängt fest, Roan wischt genau einmal, und am Ende geht es immer weiter.
-- Start: lune run tests/kunststunde/stunde
local Welt = require("./welt")
local r = require("@lune/roblox")
local V = r.Vector3.new

local ZUR_TAFEL = { { -40.8, 25 }, { -40.8, 8 }, { -48, 7.2 } }
local function knopf(s, wo)
	return s.map[wo] and s.map[wo].ProximityPrompt or nil
end
local function ausgang(s)
	for _, o in s.map["Klassenzimmer 1a"]:GetChildren() do
		if o:HasTag("Ausgang") then
			return o.ProximityPrompt
		end
	end
	error("Kein Ausgang")
end
local function drin(p)
	return p:GetAttribute("Welt") == "Kreide"
end
local function hinein(s, p)
	return s.gehe(p, { { -48, 8 }, { -40.8, 8 }, { -40.8, 17 }, { -36, 17 }, { -35, 17 } }, function()
		return drin(p)
	end)
end
local function hinaus(s, p)
	return s.gehe(p, { { -77, 0 } }, function()
		return not drin(p)
	end)
end
local function ok(e, text)
	assert(e and e.ok, `{text}: {e and e.grund}`)
end
local function spiele_bis_film(s, maler, laeufer)
	local allein = maler == laeufer
	local a = s.attribut
	s.gehe(maler, { { -48, 7.2 } })
	ok(s.male(maler, "Sonne"), "Sonne")
	ok(s.male(maler, "Tuer"), "Tür")
	s.laufe(2)
	assert(hinein(s, laeufer), "Kommt nicht durch die Tür")
	assert(a("Besucht"))
	-- Ohne Brücke geht es nicht weiter, aber niemand fällt
	s.gehe(laeufer, { { -58.6, 0 } })
	s.laufe(1)
	assert(drin(laeufer) and s.ort(laeufer).X < -58 and s.ort(laeufer).Y > -118)
	if allein then
		hinaus(s, laeufer)
		assert(s.ort(maler).Z < 9 and a("Tuer"), "Allein bleibt die Tür offen")
	end
	ok(s.male(maler, "Bruecke"), "Brücke")
	s.laufe(9)
	assert(s.attribut("RoanNach") == "Tafel")
	if allein then
		assert(hinein(s, laeufer))
	end
	-- Auf der Brücke: Roan wischt. 2 Sekunden Warnung, dann sanft zurück
	assert(not a("WischSeit"))
	s.gehe(laeufer, { { -53, 0 } })
	local seit = a("WischSeit")
	assert(seit, "Roan wischt nicht")
	s.laufe(1.5)
	assert(a("Bruecke") and s.ort(laeufer).X > -54, "Zu früh gewischt")
	s.laufe(1.6)
	assert(
		not a("Bruecke") and s.ort(laeufer).X < -60 and s.ort(laeufer).Y > -118 and drin(laeufer),
		"Nicht sanft gelandet"
	)
	assert(s.map.Kreidewelt.Kante.CanCollide and not s.map.Kreidewelt.Fahrbahn.CanCollide)
	if allein then
		hinaus(s, laeufer)
	end
	ok(s.male(maler, "Bruecke"), "Zweite Brücke")
	if allein then
		assert(hinein(s, laeufer))
	end
	s.gehe(laeufer, { { -35, 0 } })
	assert(a("GriffBei") == laeufer.Name and not a("WischSeit"), "Er wischt nur einmal")
	hinaus(s, laeufer)
	assert(a("GriffOrt") == "Zimmer" and not a("GriffBei"))
	-- Der Ausgang ist versperrt, auch wenn man sofort losrennt
	s.druecke(knopf(s, "Griffplatz"), laeufer)
	assert(a("GriffBei") == laeufer.Name)
	for _ = 1, 100 do
		s.laufe(0.1)
		assert(not ausgang(s).Enabled, "Vorbei an Roan")
	end
	ok(s.male(maler, "Strichmann"), "Strichmännchen")
	s.laufe(6)
	assert(a("RoanFrei") and ausgang(s).Enabled, "Roan geht dem Strichmännchen nicht nach")
	s.gehe(laeufer, { { -40.8, 8 }, { -40.8, 26 }, { -37, 27 } })
	assert(ausgang(s).Enabled)
end

local function film(s, kurz)
	local vorher = {}
	for _, p in s.leute do
		vorher[p] = s.ort(p)
	end
	s.druecke(ausgang(s), s.leute[#s.leute])
	assert(s.attribut("Phase") == "Film")
	local post
	for _, g in s.welt.gesendet do
		if g.name == "Film" then
			post = g.daten
		end
	end
	assert(post.kurz == kurz and #post.leute == #s.leute)
	for _, p in s.leute do
		assert(p.Character.PrimaryPart.Anchored, "Im Film ist jeder sicher")
	end
	s.laufe(kurz and 2.5 or 7.5)
	assert(s.attribut("Phase") == "Film")
	s.laufe(1)
	assert(s.attribut("Phase") == "Ende")
	for _, p in s.leute do
		assert(
			not p.Character.PrimaryPart.Anchored and (s.ort(p) - vorher[p]).Magnitude < 0.01,
			"Jeder steht, wo er stand"
		)
	end
end

-- Allein, zwei Runden hintereinander
do
	local s = Welt.neu({ "Eins" })
	local p = s.leute[1]
	s.laufe(0.3)
	spiele_bis_film(s, p, p)
	local dauer = s.welt.zeit
	film(s, false)
	s.laufe(26)
	assert(s.attribut("Phase") == "Stunde" and not s.attribut("Sonne") and p:GetAttribute("Kreide") == 6)
	assert((s.ort(p) - V(-50.6, 3.2, 9.2)).Magnitude < 1)
	s.gehe(p, ZUR_TAFEL)
	spiele_bis_film(s, p, p)
	film(s, true)
	print(`Allein geschafft in {math.round(dauer)} Sekunden ohne Umwege, zweite Runde mit kurzer Szene.`)
end

-- Zu zweit: einer malt, der andere läuft. Die Tür geht nach 40 Sekunden zu, heraus kommt man immer
do
	local s = Welt.neu({ "Maler", "Laeufer" })
	s.laufe(0.3)
	spiele_bis_film(s, s.leute[1], s.leute[2])
	local dauer = s.welt.zeit
	-- Überspringen nur, wenn alle tippen
	s.druecke(ausgang(s), s.leute[2])
	local remote = s.welt.shared.Kunststunde.OnServerEvent
	remote.feuere(s.leute[1], "Weiter")
	s.laufe(0.5)
	assert(s.attribut("Phase") == "Film")
	remote.feuere(s.leute[2], "Weiter")
	s.laufe(0.5)
	assert(s.attribut("Phase") == "Ende")
	remote.feuere(s.leute[1], "Nochmal")
	assert(s.attribut("Phase") == "Ende", "Erst 4 Sekunden Ruhe")
	s.laufe(4.5)
	remote.feuere(s.leute[1], "Nochmal")
	assert(s.attribut("Phase") == "Stunde")
	print(`Zu zweit geschafft in {math.round(dauer)} Sekunden ohne Umwege.`)
end
do
	local s = Welt.neu({ "Maler", "Laeufer" })
	local maler, laeufer = s.leute[1], s.leute[2]
	s.laufe(0.3)
	ok(s.male(maler, "Sonne"), "Sonne")
	ok(s.male(maler, "Tuer"), "Tür")
	s.laufe(38)
	assert(s.attribut("Tuer") and s.map.Gemaltes:FindFirstChild("Tuer"))
	hinein(s, laeufer)
	s.laufe(4)
	assert(not s.attribut("Tuer") and not s.map.Gemaltes:FindFirstChild("Tuer"), "Nach 40 Sekunden ist sie zu")
	assert(s.attribut("Sonne") and not s.map.Gemaltes:FindFirstChild("Sonne"), "Die Sonne ist nach 30 Sekunden aus")
	-- Der Maler geht: Der andere kommt allein zurecht, mit 0 Kreide
	s.welt.geht(maler)
	table.remove(s.leute, 1)
	laeufer:SetAttribute("Kreide", 0)
	s.laufe(0.5)
	assert(hinaus(s, laeufer))
	ok(s.male(laeufer, "Bruecke"), "Brücke ohne Kreide")
	ok(s.male(laeufer, "Tuer"), "Tür ohne Kreide")
	s.laufe(10)
	assert(hinein(s, laeufer))
	-- Mit dem Griff in der Hand verschwindet die Figur: Der Griff liegt wieder an seinem Platz
	s.gehe(laeufer, { { -53, 0 } })
	s.laufe(3.5)
	s.map:SetAttribute("GriffBei", "Laeufer")
	s.welt.geht(laeufer)
	s.laufe(0.5)
	assert(s.attribut("GriffBei") == nil and s.attribut("GriffOrt") == "Kreidewelt")
end

-- Unsinn: zufällig laufen, malen und drücken. Danach muss die Stunde immer noch zu schaffen sein
local Ablauf
for samen = 1, 12 do
	local zahl = samen * 7907
	local function z(n)
		zahl = (zahl * 1103515245 + 12345) % 2147483648
		return math.floor(zahl / 2147483648 * n) + 1
	end
	local namen = samen % 2 == 0 and { "A", "B" } or { "A" }
	local s = Welt.neu(namen)
	Ablauf = s.welt.lade("src/shared/Kunststunde/Ablauf")
	s.laufe(0.3)
	local formen = { "Sonne", "Tuer", "Bruecke", "Strichmann" }
	for _ = 1, 45 do
		local p = s.leute[z(#s.leute)]
		local was = z(6)
		if was <= 2 then
			s.male(p, formen[z(4)])
		elseif was == 3 and not drin(p) then
			hinein(s, p)
		elseif was == 3 then
			s.gehe(p, { { -80 + z(48), 0 } }, function()
				return not drin(p)
			end)
		elseif was == 4 and not drin(p) then
			s.gehe(p, { { -61 + z(25), 3 + z(28) } }, function()
				return drin(p)
			end)
		elseif was == 5 then
			s.druecke(knopf(s, "Griffplatz"), p)
			s.druecke(ausgang(s), p)
		else
			s.laufe(z(8))
		end
		for _, q in s.leute do
			local o = s.ort(q)
			assert(drin(q) == (o.Y < -50), "Falsche Welt")
			assert(o.Y > -124, "Gestürzt")
			assert(q:GetAttribute("Kreide") >= 0 and q:GetAttribute("Kreide") <= 6, "Kreide")
		end
	end
	-- Aufräumen und gewinnen, nur nach dem, was das Spiel als Nächstes will
	local function steht(p)
		return Ablauf.wunsch(Ablauf.lies(s.map, s.welt.zeit)), p
	end
	local p = s.leute[1]
	local schritte = 0
	local function wer()
		local t = {}
		for name, wert in s.map.attribute do
			table.insert(t, `{name}={wert}`)
		end
		for _, q in s.leute do
			table.insert(t, `{q.Name} {q:GetAttribute("Welt")} {s.ort(q)}`)
		end
		return table.concat(t, ", ")
	end
	while s.attribut("Phase") == "Stunde" do
		schritte += 1
		s.laufe(0.3)
		assert(schritte < 60, `Hängt fest (Samen {samen}): {wer()}`)
		local wunsch = steht(p)
		if s.attribut("GriffOrt") == "Zimmer" then
			for _, q in s.leute do
				if drin(q) then
					hinaus(s, q)
				end
			end
			s.druecke(knopf(s, "Griffplatz"), p)
			if wunsch then
				s.gehe(p, { { -48, 7.2 } })
				s.male(p, wunsch)
			end
			local wer = s.attribut("GriffBei") == "B" and s.leute[2] or p
			s.laufe(4)
			s.druecke(ausgang(s), wer)
		elseif s.attribut("GriffBei") == "B" then
			hinaus(s, s.leute[2])
		elseif drin(p) then
			if s.attribut("Bruecke") then
				s.gehe(p, { { -35, 0 } }, function()
					return not s.attribut("Bruecke")
				end)
			end
			hinaus(s, p)
		elseif wunsch then
			s.gehe(p, { { -48, 7.2 } }, function()
				return drin(p)
			end)
			s.male(p, wunsch)
			s.laufe(2)
		elseif s.attribut("Tuer") then
			hinein(s, p)
		else
			for _, q in s.leute do
				if drin(q) then
					hinaus(s, q)
				end
			end
		end
	end
	s.laufe(9)
	assert(s.attribut("Phase") == "Ende")
end
print("12 Runden mit Unsinn: niemand stürzt, niemand hängt fest, jede ist noch zu schaffen.")
