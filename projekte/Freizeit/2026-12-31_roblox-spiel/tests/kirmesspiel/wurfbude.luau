-- Spielt die Wurfbude in der nachgebauten Welt durch: allein, zu zweit, mit Weglaufen, Weggehen und Unsinn vom Handy.
-- Ohne Runde.luau, nur das Modul selbst mit der echten Karte. Ersetzt keinen Test in Roblox.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local attrappe = require("../attrappe")
local V = r.Vector3.new
local echt = r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
local M = {}

local function zufallVon(saat)
	local x = (saat * 7919 + 104729) % 2147483647
	return function(a, b)
		x = (x * 48271) % 2147483647
		return a + (b - a) * x / 2147483647
	end
end

-- o.modelle: Die 3D-Teile sind schon geladen. o.saat, o.namen
function M.welt(o)
	local welt = attrappe.neu()
	local s = { welt = welt, post = {}, werte = {}, toene = {}, laerm = 0, hasan = nil, fertig = nil }
	local art = getmetatable(welt.workspace)
	local alt = art.__index
	local function istA(x, name)
		local k = x.ClassName
		return k == name or name == "BasePart" and (k == "Part" or k == "MeshPart")
	end
	local function klone(x)
		local k = welt.neu(x.ClassName, table.clone(rawget(x, "werte")))
		for _, kind in x:GetChildren() do
			klone(kind).Parent = k
		end
		return k
	end
	local function vorfahre(x, name)
		return name == "IsA" and istA or name == "Clone" and klone or alt(x, name)
	end
	art.__index = vorfahre
	local function baue(e, eltern)
		local werte, klasse = { Name = e.Name }, e.ClassName
		if e:IsA("BasePart") then
			klasse = "Part"
			for _, n in { "CFrame", "Size", "Color", "Transparency", "CanCollide" } do
				werte[n] = e[n]
			end
		end
		local x = welt.neu(klasse, werte)
		for name, wert in e:GetAttributes() do
			x:SetAttribute(name, wert)
		end
		for _, kind in e:GetChildren() do
			baue(kind, x)
		end
		x.Parent = eltern
		return x
	end
	s.karte = welt.neu("Model", { Name = "Kirmes" })
	s.karte.Parent = welt.workspace
	baue(echt.Budengasse, s.karte)
	-- So tauscht Ausstattung.luau die Ersatzteile gegen die 3D-Modelle
	function s.modelle()
		for _, g in s.karte:GetDescendants() do
			local name, platz = g:GetAttribute("Bauteil"), g:FindFirstChild("Platz")
			if name and platz and (string.find(name, "^Maske") or name == "Mantelpuppe" or name == "Zielreihe") then
				for _, p in g:GetChildren() do
					if p ~= platz then
						p:Destroy()
					end
				end
				welt.neu("MeshPart", {
					Name = name,
					Size = platz.Size,
					CFrame = platz.CFrame * r.CFrame.Angles(0, math.pi, 0),
					Transparency = 0,
				}).Parent =
					g
			end
		end
	end
	if o.modelle then
		s.modelle()
	end
	s.eltern = welt.neu("Folder", { Name = "KirmesSpiel" })
	s.eltern.Parent = welt.workspace
	s.leute = {}
	for i, name in o.namen or { "Koray" } do
		local p = welt.spieler(name, 56 + i * 2, 33)
		p.UserId = i
		table.insert(s.leute, p)
	end
	function s.ort(p, x, z)
		p.Character.PrimaryPart.CFrame = r.CFrame.new(x, 3, z)
	end
	local Bude = welt.lade("src/server/Kirmes/Wurfbude")
	s.W = welt.lade("src/shared/Kirmes/Wurf")
	function s.neu(saat)
		s.post, s.fertig, s.hasan, s.laerm = {}, nil, nil, 0
		s.api = Bude.neu({
			karte = s.karte,
			eltern = s.eltern,
			zufall = zufallVon(saat or o.saat or 1),
			jetzt = function()
				return welt.zeit
			end,
			alle = function()
				return table.clone(s.leute)
			end,
			wurzel = function(p)
				return p.Character and p.Character.PrimaryPart
			end,
			sende = function(name, daten)
				table.insert(s.post, { name = name, daten = daten })
				if s.handy then
					s.handy.post(name, daten)
				end
			end,
			ton = function(name)
				s.toene[name] = (s.toene[name] or 0) + 1
			end,
			setze = function(name, wert)
				s.werte[name] = wert
				s.karte:SetAttribute(name, wert)
			end,
			laerm = function()
				s.laerm += 1
			end,
			hasanZeig = function(cf, zustand)
				s.hasan = { cf = cf, zustand = zustand }
			end,
			hasanWeg = function()
				s.hasan = nil
			end,
			fertig = function(ort)
				assert(not s.fertig, "zweimal fertig")
				s.fertig = ort
			end,
		})
		s.bude = s.eltern.Wurfbude
	end
	function s.akt()
		return s.bude:GetAttribute("Akt")
	end
	function s.laufe(dauer, jeder)
		return welt.laufe(dauer, function()
			s.api.schritt(0.03)
			if s.handy then
				s.handy.bild(0.03, "Nacht", welt.zeit)
			end
			return jeder and jeder()
		end)
	end
	function s.ziele()
		local liste = {}
		for _, m in s.bude:GetChildren() do
			if m.Name == "Ziel" then
				local z = {}
				for name, wert in rawget(m, "attribute") do
					z[name] = wert
				end
				table.insert(liste, z)
			end
		end
		return liste
	end
	function s.wirf(p, ort)
		s.api.wirf(p, (ort - p.Character.PrimaryPart.Position - V(0, s.W.KOPF, 0)).Unit)
	end
	-- Ein mittelmäßiger Werfer. quote: so oft zielt er richtig, takt: Sekunden je Wurf
	function s.werfer(p, quote, takt, saat)
		local zufall = zufallVon(saat)
		local ab = welt.zeit + 0.5
		return function()
			if welt.zeit < ab or not s.api.amStand(p, p.Character.PrimaryPart.Position) then
				return
			end
			local akt, ziel = s.akt(), nil
			if akt == "Gesicht" or akt == "Letzte" then
				ziel = s.W.LOCH
			elseif akt == "Welle" then
				-- Er sieht das Bild von eben und wirft auf die Maske, die schon ganz oben steht
				local t = welt.zeit - 0.12
				local masken = {}
				for _, z in s.ziele() do
					if (z.Art == "Gross" or z.Art == "Klein") and t > z.Auf + 0.4 and t < z.Ab and not z.Wucht then
						table.insert(masken, s.W.lage(z, t).Position)
					end
				end
				ziel = masken[math.floor(zufall(1, #masken + 0.999))]
			end
			if not ziel then
				return
			end
			ab = welt.zeit + takt * zufall(0.8, 1.2)
			if zufall(0, 1) > quote then
				ziel += V(0, 3.4, 0) -- viel zu hoch
			end
			s.wirf(p, ziel)
		end
	end
	function s.treffer(was)
		local n = 0
		for _, x in s.post do
			n += x.daten.was == was and 1 or 0
		end
		return n
	end
	-- Spielt bis zum Gewinn und gibt die Dauer zurück
	function s.spiele(werfer, grenze)
		local seit = welt.zeit
		s.api.oeffne()
		assert(s.werte.Bude == "Offen", "Bude ist nicht offen")
		local hasanSah = false
		local gut = s.laufe(grenze or 150, function()
			for _, w in werfer do
				w()
			end
			hasanSah = hasanSah or s.hasan ~= nil
			return s.fertig ~= nil
		end)
		assert(gut, `nicht gewonnen, Akt {s.akt()}, Stand {s.werte.BudeStand}`)
		assert(hasanSah and not s.hasan, "Hasan war nicht da oder steht noch im Loch")
		assert(s.werte.Bude == "Fertig" and s.werte.BudeStand == 1, "Ende nicht gemeldet")
		return welt.zeit - seit
	end
	return s
end

local function teileIn(x)
	local n, lichter = 0, 0
	for _, p in x:GetDescendants() do
		n += p:IsA("BasePart") and 1 or 0
		lichter += string.find(p.ClassName, "Light$") and 1 or 0
		if p:IsA("BasePart") then
			assert(p.Anchored and p.CanCollide == false, p.Name .. " versperrt den Weg")
		end
	end
	return n, lichter
end

function M.pruefe()
	------------------------------------------------------------------ Dauer: viele Runden mit mittelmäßigen Werfern
	for _, f in
		{ { "allein", { "Koray" } }, { "zu zweit", { "Koray", "Mira" } }, { "zu viert", { "A", "B", "C", "D" } } }
	do
		local kurz, lang, summe, runden = 999, 0, 0, 12
		local s = M.welt({ namen = f[2], modelle = true })
		for saat = 1, runden do
			s.neu(saat)
			local werfer = {}
			for i, p in s.leute do
				table.insert(werfer, s.werfer(p, 0.6, 1.1, saat * 31 + i))
			end
			local dauer = s.spiele(werfer)
			kurz, lang, summe = math.min(kurz, dauer), math.max(lang, dauer), summe + dauer
			s.api.ende()
			assert(#s.eltern:GetChildren() == 0, "nach ende() liegt noch etwas herum")
		end
		local mittel = summe / runden
		print(string.format("%s: im Mittel %.0f s, von %.0f bis %.0f s", f[1], mittel, kurz, lang))
		assert(mittel >= 45 and mittel <= 70, "Dauer passt nicht")
		assert(kurz >= 38 and lang <= 85, "zu große Ausreißer")
	end

	------------------------------------------------------------------ Aufbau, Puppen, alte Ziele, zweite Runde mit demselben Modul
	do
		local s = M.welt({ modelle = false }) -- die 3D-Teile fehlen noch
		s.neu(3)
		local function sichtbar()
			local n = 0
			for _, g in s.karte.Budengasse:GetChildren() do
				local name, platz = g:GetAttribute("Bauteil") or "", g:FindFirstChild("Platz")
				local da = platz and platz.Position.X > 53 and platz.Position.X < 63 and platz.Position.Z < 25
				if da and (name == "Zielreihe" or string.find(name, "^Maske")) then
					for _, p in g:GetChildren() do
						n += p.Transparency < 1 and 1 or 0
					end
				end
			end
			return n
		end
		assert(s.werte.Bude == "Zu" and s.werte.BudeStand == 0)
		assert(sichtbar() == 0, "alte Ziele sind noch zu sehen")
		assert(not s.api.amStand(s.leute[1], V(58, 3, 33)), "Stand vor dem Öffnen")
		s.wirf(s.leute[1], s.W.LOCH)
		assert(#s.post == 0, "geworfen, obwohl zu ist")
		s.modelle() -- jetzt kommen sie an
		assert(sichtbar() > 0)
		s.laufe(1.5)
		assert(sichtbar() == 0, "später geladene Ziele sind noch zu sehen")
		s.spiele({ s.werfer(s.leute[1], 0.6, 1.1, 5) })
		assert((s.fertig - s.W.TRESEN).Magnitude < 0.5, "Chip liegt nicht auf dem Tresen")
		local teile, lichter = teileIn(s.bude)
		print(`Teile: {teile}, Lichter: {lichter}`)
		assert(teile <= 155 and lichter <= 3, "zu viele Teile oder Lichter")
		local puppen = s.bude.Puppen:GetDescendants()
		assert(#puppen >= 8, "keine Puppen hinter den Spielern")
		for _, p in puppen do
			if p:IsA("BasePart") then
				assert(p.Position.Z > 38, "Puppe steht nicht hinter dem Stand")
			end
			if string.find(p.Name, "^Maske") then -- 3D-Teile sind um 180 Grad gedreht
				assert(p.CFrame.LookVector.Z < -0.6, "Puppe schaut weg")
			end
		end
		assert(not s.api.amStand(s.leute[1], V(58, 3, 33)), "nach dem Gewinn wirft man nicht mehr")
		s.api.ende()
		assert(#s.eltern:GetChildren() == 0 and sichtbar() > 0, "ende() räumt nicht auf")
		s.neu(4)
		s.spiele({ s.werfer(s.leute[1], 0.6, 1.1, 6) })
		s.api.ende()
		s.api.ende() -- zweimal schadet nicht
	end

	------------------------------------------------------------------ Gesichter, Weglaufen, Weggehen, Schluss ohne Werfer
	do
		local s = M.welt({ namen = { "Koray", "Mira" }, modelle = true })
		local a, b = s.leute[1], s.leute[2]
		s.neu(9)
		s.api.oeffne()
		local wa, wb = s.werfer(a, 0.8, 0.9, 1), s.werfer(b, 0.8, 0.9, 2)
		assert(
			s.laufe(60, function()
				wa()
				wb()
				return s.werte.BudeStand >= 0.7
			end),
			"Welle 3 kommt nicht"
		)
		-- Ein Gesicht treffen: Fortschritt sinkt, es lacht, Hasan hört es
		local vorher, gekichert = s.werte.BudeStand, s.toene.Kichern or 0
		assert(
			s.laufe(10, function()
				for _, z in s.ziele() do
					if z.Art == "Gesicht" and s.welt.zeit > z.Auf + 0.5 and s.welt.zeit < z.Ab - 0.3 then
						s.wirf(a, s.W.lage(z, s.welt.zeit).Position)
						return s.treffer("Gesicht") > 0
					end
				end
				return false
			end),
			"kein Gesicht zu treffen"
		)
		s.laufe(0.6)
		assert(s.werte.BudeStand < vorher and s.werte.BudeStand >= 0.6, "Gesicht kostet nichts oder zu viel")
		assert(s.laerm == 1 and s.toene.Kichern == gekichert + 1, "kein Lachen oder kein Lärm")
		-- Weglaufen: Stand bleibt, von weitem wirft niemand
		vorher = s.werte.BudeStand
		s.ort(a, 20, 40)
		s.ort(b, 30, 0)
		assert(not s.api.amStand(a, V(20, 3, 40)))
		local wuerfe = #s.post
		s.laufe(25, function()
			s.api.wirf(a, V(0, 0, -1))
		end)
		assert(s.werte.BudeStand == vorher and #s.post == wuerfe, "Fortschritt bleibt nicht")
		-- Mira geht ganz, Koray spielt allein weiter
		table.remove(s.leute, 2)
		s.welt.geht(b)
		s.api.wirf(b, V(0, 0, -1))
		s.ort(a, 57, 32)
		assert(
			s.laufe(60, function()
				wa()
				return s.akt() == "Gesicht"
			end),
			"Hasan kommt nicht"
		)
		assert(s.hasan and s.hasan.cf.LookVector.Z > 0.9, "Hasan schaut nicht zu den Spielern")
		-- Alle laufen weg: Hasan verschwindet, und der Schluss wartet auf sie
		s.ort(a, 20, 40)
		s.laufe(8)
		assert(not s.hasan and s.akt() == "Stille", "Hasan bleibt im Loch stehen")
		s.ort(a, 57, 32)
		-- Niemand wirft: Er kommt trotzdem und geht wieder
		assert(s.laufe(12, function()
			return s.akt() == "Gesicht"
		end))
		assert(s.laufe(20, function()
			return s.akt() == "Stille"
		end))
		assert(not s.hasan)
		assert(
			s.laufe(30, function()
				wa()
				return s.fertig
			end),
			"lässt sich danach nicht gewinnen"
		)
		s.api.ende()
	end

	------------------------------------------------------------------ Unsinn vom Handy und ende() in jedem Abschnitt
	do
		local s = M.welt({ modelle = true })
		local p = s.leute[1]
		s.neu(5)
		s.api.oeffne()
		s.api.oeffne()
		s.laufe(4)
		local nan = 0 / 0
		for _, x in
			{
				"hallo",
				7,
				true,
				{},
				V(0, 0, 0),
				V(0, 0, 1),
				V(1, 0, 0),
				V(0, 0, -50),
				V(nan, nan, nan),
				V(0, 0, -math.huge),
			} :: { any }
		do
			s.api.wirf(p, x)
			s.laufe(0.5)
		end
		s.api.wirf(p, nil)
		assert(#s.post == 0, "Unsinn wurde geworfen")
		for _ = 1, 10 do
			s.api.wirf(p, V(0, 0, -1))
		end
		assert(#s.post == 1, "Wurfpause fehlt")
		s.api.ende()
		s.api.wirf(p, V(0, 0, -1))
		s.api.schritt(0.03)
		s.api.oeffne()
		assert(#s.eltern:GetChildren() == 0)
		for _, akt in { "Oeffnen", "Welle", "Pause", "Dunkel", "Stille", "Letzte", "Hand", "Gesicht", "Treffer" } do
			s.neu(6)
			local w = s.werfer(p, 1, 0.5, 3)
			s.api.oeffne()
			assert(
				s.laufe(90, function()
					w()
					return s.akt() == akt
				end),
				akt .. " kommt nicht"
			)
			s.laufe(akt == "Hand" and 2 or 0.1)
			s.api.ende()
			s.welt.laufe(3)
			assert(#s.eltern:GetChildren() == 0 and not s.hasan and not s.fertig, "Reste nach ende() in " .. akt)
		end
	end

	------------------------------------------------------------------ Langsames Internet: Wer auf das Bild von vor 250 ms zielt, trifft
	do
		local s = M.welt({ modelle = true })
		local p = s.leute[1]
		s.neu(8)
		local w = s.werfer(p, 1, 0.5, 3)
		s.api.oeffne()
		s.laufe(60, function()
			w()
			return s.werte.BudeStand >= 0.65
		end)
		local da, gut = 0, 0
		s.laufe(12, function()
			for _, z in s.ziele() do
				local alt = s.welt.zeit - 0.25
				if
					(z.Art == "Gross" or z.Art == "Klein")
					and alt > z.Auf + 0.3
					and s.welt.zeit < z.Ab
					and not z.Wucht
				then
					local vorher, n = s.treffer("Maske"), #s.post
					s.wirf(p, s.W.lage(z, alt).Position)
					if #s.post > n then
						da += 1
						gut += s.treffer("Maske") - vorher
					end
					return s.akt() ~= "Welle"
				end
			end
			return s.akt() ~= "Welle"
		end)
		print(`Verzögerung 250 ms: {gut} von {da} Würfen treffen`)
		assert(da >= 5 and gut == da, "Verzögerung wird nicht ausgeglichen")
		s.api.ende()
	end

	------------------------------------------------------------------ Das Handy spielt mit: Ziele bewegen sich, Bälle verschwinden wieder
	do
		local s = M.welt({ namen = { "Koray", "Mira" }, modelle = true })
		M.handy(s)
		-- Der eigene Ball fliegt sofort los, und die Antwort des Servers macht keinen zweiten daraus
		do
			s.neu(7)
			s.api.oeffne()
			s.laufe(3)
			s.leute[1]:SetAttribute("AmStand", true)
			s.handy.wurf(V(0, 0, -1))
			s.laufe(0.1)
			s.api.wirf(s.leute[1], V(0, 0, -1))
			local zahl = 0
			for _, x in s.bude:GetChildren() do
				zahl += x.Name == "Wurfball" and 1 or 0
			end
			assert(zahl == 1, "eigener Ball doppelt oder gar nicht")
			s.api.ende()
			s.handy.bild(0.03, "Nacht", 0)
		end
		for runde = 1, 2 do
			s.neu(runde)
			s.laufe(1)
			local latte = s.bude.Rollladen.Latte
			local unten = latte.Position.Y
			s.spiele({ s.werfer(s.leute[1], 0.6, 1.1, 5), s.werfer(s.leute[2], 0.6, 1.1, 6) })
			assert(latte.Position.Y > unten + 4, "Rollladen geht nicht auf")
			s.laufe(1.5)
			for _, x in s.bude:GetChildren() do
				assert(x.Name ~= "Wurfball" and x.Name ~= "Splitter", x.Name .. " bleibt liegen")
				if x.Name == "Ziel" then
					assert(x.Stab.LocalTransparencyModifier == 1, "ein Ziel steht noch")
				end
			end
			for _, l in s.bude.Lampen:GetChildren() do
				assert(l.Material == r.Enum.Material.Neon, "nicht alle Lampen an")
			end
			s.api.ende()
			s.handy.bild(0.03, "Nacht", 0)
		end
		s.handy.bild(0.03, "Nacht", 0)
	end
	print("Wurfbude: alles in Ordnung")
end

-- Ein Handy dazu, das dem ersten Spieler gehört
function M.handy(s)
	local welt = s.welt
	local ordner = welt.neu("Folder", { Name = "Kamera" })
	welt.workspace.CurrentCamera = welt.neu("Camera", { CFrame = r.CFrame.new(58, 4.5, 33) })
	ordner.Parent = welt.workspace
	local function neu(klasse, name, eltern, werte)
		local x = welt.neu(klasse, werte)
		x.Name = name
		x.Parent = eltern
		return x
	end
	welt.ersetze("src/client/Anzeige", { bau = { neu = neu, rund = function() end } })
	local me = s.leute[1]
	s.handy = welt.lade("src/client/Kirmes/Wurfbude").neu({ karte = s.karte, me = me })
end

if not (...) then
	M.pruefe()
end
return M
