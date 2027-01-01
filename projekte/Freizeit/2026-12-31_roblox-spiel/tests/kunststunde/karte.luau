-- Prüft die Karte, Roans Wege, die Texte und die Szene am Ende.
-- Start: lune run tests/kunststunde/karte
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local laden = { welt = require("../attrappe").neu() }
function laden.lade(name)
	return laden.welt.lade("src/shared/Kunststunde/" .. name)
end
local V = r.Vector3.new

-- Karte
local map = r.deserializeModel(fs.readFile("karte/kunststunde/Kunststunde.rbxm"))[1]
local teile, tags, feste = 0, {}, {}
local Texte, Zahlen = laden.lade("Texte"), laden.lade("Zahlen")
for _, o in map:GetDescendants() do
	assert(not o:IsA("LuaSourceContainer"), "Kein Skript in der Karte")
	for _, tag in o:GetTags() do
		tags[tag] = (tags[tag] or 0) + 1
	end
	if o:IsA("BasePart") then
		teile += 1
		assert(o.Anchored, o:GetFullName() .. " fällt herunter")
		if o.CanCollide and o.CFrame.Y > -50 then
			table.insert(feste, o)
		end
	elseif o.ClassName == "TextLabel" then
		laden.welt.lade("src/shared/Sprache").aktuell = "fr"
		assert(type(Texte.schild(o.Text)) == "string")
	end
end
assert(teile < 1500, "Zu viele Teile für ein Handy")
assert(tags.Tafel == 1 and tags.Ausgang == 1 and tags.SpielerStart >= 2)
assert(map.RoanPlatzhalter:GetAttribute("Platzhalter"), "Roan muss als Platzhalter benannt sein")

-- Steht an einem Ort etwas Festes im Weg? breit: halbe Breite der Figur
local function frei(ort, breit, von, bis)
	for _, o in feste do
		local q = o.CFrame:PointToObjectSpace(V(ort.X, o.CFrame.Y, ort.Z))
		local g = o.Size / 2
		if
			o.CFrame.Y + g.Y > von
			and o.CFrame.Y - g.Y < bis
			and math.abs(q.X) < g.X + breit
			and math.abs(q.Z) < g.Z + breit
		then
			return false, o.Name
		end
	end
	return true
end
local Bewegung = laden.lade("Bewegung")
for _, weg in { { "Sitz", "Tafel" }, { "Tafel", "Tuer" }, { "Tuer", "Ecke" }, { "Ecke", "Tuer" } } do
	local da, t, letzter = false, 0, nil
	while not da do
		local ort
		ort, _, _, da = Bewegung.roan(weg[1], weg[2], t)
		if t > 1.5 then
			local geht, was = frei(ort, 0.7, 0.8, 8)
			assert(geht or da, `Roan läuft auf dem Weg {weg[1]}–{weg[2]} durch {was} bei {ort}`)
		end
		assert(not letzter or (ort - letzter).Magnitude < 1.5, "Roan springt")
		letzter = ort
		t += 0.1
		assert(t < 30, "Roan kommt nicht an")
	end
end
-- Die Laufwege der Spieler sind frei: Start, Tafel, Maltür, Griff und Ausgang
for _, s in Zahlen.Start do
	assert(frei(V(s[1], 0, s[2]), 1, 1, 5), "Start ist verstellt")
end
for x = -54, -37 do
	assert(frei(V(x, 0, 7.2), 1, 1, 5), `Gang vor der Tafel bei {x}`)
end
for z = 8, 27 do
	local geht, was = frei(V(-40.8, 0, z), 1, 1, 5)
	assert(geht, `Gang an der Ostwand bei {z}: {was}`)
end
-- Die Maltür liegt auf glatter Wand und niemand kann hindurch, solange sie nicht gemalt ist
assert(not frei(V(-34, 0, 17), 0.1, 1, 5), "Hinter der Maltür ist eine Wand")

-- Alle Sätze und Knöpfe gibt es auf Französisch
local gefunden = 0
laden.welt.lade("src/shared/Sprache").aktuell = "fr"
for _, datei in
	{
		"src/shared/Kunststunde/Ablauf",
		"src/shared/Kunststunde/Szene",
		"src/client/Kunststunde/Start",
		"src/client/Kunststunde/Film",
		"src/client/Kunststunde/Malen",
		"src/server/Kunststunde/Stunde",
	}
do
	for zeile in string.gmatch(fs.readFile(datei .. ".luau"), "[^\n]+") do
		if string.find(zeile, "warn%(") then
			continue
		end
		for satz in string.gmatch(zeile, '"([^"]*)"') do
			if string.find(satz, " ") and string.find(satz, "[%.!?]$") then
				gefunden += 1
				assert(Texte.sag(satz) ~= satz, "Nicht übersetzt: " .. satz)
			end
		end
	end
end
for _, wort in { "Türgriff", "Nehmen", "Tafel", "Malen", "Ausgang", "Türgriff einstecken", "Noch einmal" } do
	assert(Texte.sag(wort) ~= wort, wort)
end
assert(gefunden > 20)

-- Die Szene: für 1 bis 4 Leute, egal wo sie stehen
local Szene = laden.lade("Szene")
local zahl = 5
local function z()
	zahl = (zahl * 1103515245 + 12345) % 2147483648
	return zahl / 2147483648
end
for versuch = 1, 300 do
	local leute = {}
	for i = 1, versuch % 4 + 1 do
		local w = z() * 2 * math.pi
		leute[i] = { -60 + z() * 24, 5 + z() * 27, math.sin(w), math.cos(w) }
	end
	leute[1] = { -38.5 + z() * 2, 23 + z() * 8, 1, 0 }
	local euch, ihn = Szene.zeichnung(leute)
	assert(#euch == #leute * 3 and #ihn >= 4, "Alle sind auf dem Bild, und er auch")
	for _, liste in { euch, ihn } do
		for _, s in liste do
			for _, q in s do
				assert(math.abs(q[1]) < 5.6 and math.abs(q[2]) < 2.6, `Neben der Tafel: {q[1]} {q[2]}`)
			end
		end
	end
	for _, kurz in { true, false } do
		local dauer = kurz and Zahlen.Film.Kurz or Zahlen.Film.Lang
		for t = 0, dauer, 0.1 do
			local b = Szene.bild(t, kurz, leute)
			local roll = math.asin(b.kamera.RightVector.Y)
			assert(math.abs(math.deg(roll)) < 10, "Kamera kippt")
			local o = b.kamera.Position
			assert(
				o.X > -61.5 and o.X < -34.5 and o.Z > 1.5 and o.Z < 33.5 and o.Y > 1 and o.Y < 13,
				"Kamera in der Wand"
			)
			assert(b.roan and b.roan.ort.X > -61 and b.roan.ort.X < -35)
		end
	end
end
-- Am Ende ist es dunkel, damit der Sprung zurück nicht erschreckt
assert(Szene.bild(Zahlen.Film.Lang, false, { { -38, 26, 1, 0 } }).schwarz > 0.9)

-- Im fertigen Spiel läuft nichts von selbst los: Unter src/ liegen nur Module
for _, ort in { "src/server/Kunststunde", "src/client/Kunststunde", "src/shared/Kunststunde" } do
	for _, name in fs.readDir(ort) do
		assert(string.find(name, "^%u%l+%u?%l*%.luau$"), `{ort}/{name} könnte von selbst loslaufen`)
	end
end
print(`Karte: {teile} Teile, Wege frei, {gefunden} Sätze auf Französisch, Szene für 1 bis 4 Leute geprüft.`)
