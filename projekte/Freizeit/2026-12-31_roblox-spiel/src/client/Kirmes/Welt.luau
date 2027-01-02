-- Was sich in Hasans Kirmes nur auf diesem Handy bewegt: Taschenlampe, Augen und Fall der Masken, fliegende Bälle,
-- hüpfende Besucher, Hasans Schritte und der Wegweiser. Der Server liefert Zustände, hier entstehen daraus Bilder und Töne.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zahlen = require(Shared:WaitForChild("Kirmes"):WaitForChild("Zahlen"))
local Bahn = require(Shared:WaitForChild("Kirmes"):WaitForChild("Bahn"))
local LAMPE = require(Shared:WaitForChild("Level"):WaitForChild("Kirmes")).Taschenlampe
local Client = script.Parent.Parent
local Anzeige = require(Client:WaitForChild("Anzeige"))
local Zeichen = require(Client:WaitForChild("Zeichen"))
local Geraeusch = require(Client:WaitForChild("Geraeusch"))
local Bewegung = require(Client:WaitForChild("Monster"):WaitForChild("Hasan"))
local Dinge = require(script.Parent:WaitForChild("Dinge"))
local Schreck = require(script.Parent:WaitForChild("Schreck"))
local neu, rund = Anzeige.bau.neu, Anzeige.bau.rund
local flach = Vector3.new(1, 0, 1)
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local M = {}

-- Ein Teil, das nur dieses Handy sieht und das niemandem im Weg steht
local function teil(eltern, name, groesse, farbe, stoff)
	return neu("Part", name, eltern, {
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Size = groesse,
		Color = farbe or BERNSTEIN,
		Material = stoff or Enum.Material.SmoothPlastic,
	})
end

function M.neu(karte)
	local me = Players.LocalPlayer
	local api = {}
	local ordner = Instance.new("Folder")
	ordner.Name = "KirmesHandy"
	ordner.Parent = workspace

	------------------------------------------------------------------ Taschenlampen: die eigene an der Kamera, die der Freunde an ihrer Figur
	local dunkelBis = {} -- Spieler -> Zeit
	local function kegel(eltern)
		local lichter = {}
		for name, v in LAMPE do
			table.insert(
				lichter,
				neu("SpotLight", name, eltern, {
					Angle = v.Winkel,
					Range = v.Weite,
					Brightness = v.Hell,
					Color = Color3.fromRGB(255, 226, 184),
					Face = Enum.NormalId.Front,
					Shadows = name == "Kegel",
				})
			)
		end
		return lichter
	end
	local halter = teil(ordner, "Taschenlampe", Vector3.one * 0.1)
	halter.Transparency = 1
	local lampen = { [me] = { teil = halter, lichter = kegel(halter) } }
	local function leuchten(jetzt)
		local wurzel = me.Character and me.Character.PrimaryPart
		-- An der Bahn folgt auch die eigene Lampe der Blickrichtung der Figur, die der Server prüft.
		if wurzel and karte:GetAttribute("Station") == "Geisterbahn" and karte:GetAttribute("Phase") == "Fahrt" then
			halter.CFrame = wurzel.CFrame * CFrame.new(0.4, 1, -0.7)
		else
			halter.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0.5, -0.5, 0)
		end
		for _, p in Players:GetPlayers() do
			local w = p.Character and p.Character.PrimaryPart
			if p ~= me and w and not (lampen[p] and lampen[p].teil == w) then
				lampen[p] = { teil = w, lichter = kegel(w) }
			end
		end
		for p, l in lampen do
			if p.Parent == nil then
				lampen[p], dunkelBis[p] = nil, nil
				continue
			end
			for _, licht in l.lichter do
				licht.Enabled = not karte:GetAttribute("BahnHalt") and jetzt >= (dunkelBis[p] or 0)
			end
		end
	end

	------------------------------------------------------------------ Masken: Wer blinzelt, hat glühende Augen. Wer getroffen ist, kippt nach hinten
	local masken = {}
	local function maske(o)
		local platz = o:FindFirstChild("Platz")
		if not platz then
			return nil
		end
		local m = { modell = o, ort = platz.CFrame.Position, kipp = 0, augen = {} }
		for _, seite in { -1, 1 } do
			local auge = teil(ordner, "Maskenauge", Vector3.new(0.17, 0.22, 0.12), BERNSTEIN, Enum.Material.Neon)
			auge.Shape = Enum.PartType.Ball
			auge.Size = Vector3.one * 0.19
			auge.CFrame = CFrame.new(m.ort + Vector3.new(seite * 0.17, 0.16, platz.Size.Z / 2 + 0.03))
			auge.Transparency = 1
			m.augen[#m.augen + 1] = auge
		end
		m.licht = neu("PointLight", "Schein", m.augen[1], {
			Range = 6,
			Brightness = 1.4,
			Color = BERNSTEIN,
			Enabled = false,
		})
		return m
	end
	-- Welche Masken mitspielen, sagt der Server erst, wenn der Akt beginnt
	local gasse = karte:WaitForChild("Budengasse")
	local function sammle()
		for _, o in gasse:GetChildren() do
			local m = o:GetAttribute("Ziel") and maske(o)
			if m then
				table.insert(masken, m)
			end
		end
	end
	local function blinzeln(dt, jetzt)
		if #masken == 0 and (karte:GetAttribute("Station") or "") ~= "" then
			sammle()
		end
		for nr, m in masken do
			local an = m.modell:GetAttribute("Blinzelt") == true
			-- Auf, auf, zu: Die Augen gehen kurz zu, jede Maske in ihrem eigenen Takt
			local offen = m.spuk or an and (jetzt + nr * 0.37) % Zahlen.BLINZELN.takt > 0.3
			if m.offen ~= offen then
				m.offen = offen
				for _, a in m.augen do
					a.Transparency = offen and 0 or 1
				end
				m.licht.Enabled = offen
			end
			local soll = m.modell:GetAttribute("Liegt") and 1 or 0
			if m.kipp ~= soll then
				local alt = m.kipp
				m.kipp = math.clamp(alt + (soll > alt and dt / 0.25 or -dt / 0.5), 0, 1)
				-- kippt um die Unterkante, weg von der Gasse
				local um = CFrame.new(m.ort - Vector3.new(0, 0.7, 0))
				local weg = um * CFrame.Angles(-1.45 * m.kipp, 0, 0) * CFrame.Angles(1.45 * alt, 0, 0) * um:Inverse()
				m.modell:PivotTo(weg * m.modell:GetPivot())
			end
		end
	end
	-- Entfernung der Maske, die am nächsten am Fadenkreuz liegt
	local function weite(kamera)
		local beste, weit = 0.9, 18
		for _, m in masken do
			local hin = m.ort - kamera.Position
			local d = hin.Unit:Dot(kamera.LookVector)
			if d > beste then
				beste, weit = d, hin.Magnitude
			end
		end
		return weit
	end
	-- Wurfrichtung, mit der der Ball dort ankommt, wohin das Fadenkreuz zeigt
	function api.zielen()
		local w = me.Character and me.Character.PrimaryPart
		if not w then
			return nil
		end
		local kamera = workspace.CurrentCamera.CFrame
		local von = w.Position + Vector3.new(0, Zahlen.WURF.kopf, 0)
		return Bahn.zielen(von, kamera.Position + kamera.LookVector * weite(kamera))
	end

	------------------------------------------------------------------ Fliegende Bälle
	local baelle = {}
	function api.ball(d, jetzt)
		local b = teil(ordner, "Ball", Vector3.one * 0.6, Color3.fromRGB(205, 60, 48), Enum.Material.Fabric)
		b.Shape = Enum.PartType.Ball
		b.CFrame = CFrame.new(d.von)
		table.insert(baelle, { teil = b, d = d, seit = jetzt })
		Geraeusch.spiele("Luft", d.von, 0.3, 2.2, 40, 1)
	end
	local function fliegen(jetzt)
		for i = #baelle, 1, -1 do
			local b = baelle[i]
			local t = jetzt - b.seit
			if t >= b.d.dauer then
				Geraeusch.spiele(
					"Aufprall",
					b.teil.Position,
					b.d.treffer and 0.9 or 0.35,
					b.d.treffer and 1.3 or 0.8,
					60,
					2
				)
				b.teil:Destroy()
				table.remove(baelle, i)
			else
				b.teil.CFrame = CFrame.new(Bahn.ball(b.d.von, b.d.richtung, t))
			end
		end
	end

	------------------------------------------------------------------ Besucher (nur im Einzelspiel): Pappfiguren hüpfen mit ihrem Ballon durch die Gasse
	local gaeste = {}
	local function gast(modell, nr)
		local f = Zahlen.FARBEN[nr]
		local b = { hoehe = modell:GetPivot().Position.Y, blick = Vector3.new(0, 0, -1) }
		b.ballon = teil(ordner, "Ballon", Vector3.one * 1.7, Color3.fromRGB(f[1], f[2], f[3]))
		b.ballon.Shape = Enum.PartType.Ball
		b.schnur = teil(ordner, "Schnur", Vector3.new(0.05, 2.6, 0.05), Color3.fromRGB(220, 210, 190))
		local tafel = neu("BillboardGui", "Bild", b.ballon, {
			Size = UDim2.fromScale(1.25, 1.25),
			StudsOffset = Vector3.new(0, 0, 0.95),
			LightInfluence = 0.6,
		})
		Zeichen.bild(Anzeige.bau, tafel, nr, 1)
		return b
	end
	local function huepfen(jetzt)
		local spiel = workspace:FindFirstChild("KirmesSpiel")
		local da = {}
		for _, modell in spiel and spiel:GetChildren() or {} do
			local nr = modell:GetAttribute("Besucher")
			if not nr or not modell.PrimaryPart then
				continue
			end
			da[modell] = true
			local b = gaeste[modell] or gast(modell, nr)
			gaeste[modell] = b
			local von, nach = modell:GetAttribute("Von"), modell:GetAttribute("Nach")
			local weg =
				{ von = von, nach = nach, seit = modell:GetAttribute("Seit"), tempo = modell:GetAttribute("Tempo") }
			local ort, geht = Bahn.gang(weg, jetzt)
			if geht then
				b.blick = ((nach - von) * flach).Unit
			end
			local hoch = geht and 0.45 * math.abs(math.sin(jetzt * 6 + nr)) or 0
			local wiegen = geht and 0.09 * math.sin(jetzt * 6 + nr) or 0
			local fuss = ort + Vector3.new(0, b.hoehe + hoch, 0)
			modell:PivotTo(CFrame.lookAt(fuss, fuss + b.blick) * CFrame.Angles(0, 0, wiegen))
			local oben = fuss
				+ b.blick:Cross(Vector3.yAxis) * 1.1
				+ Vector3.new(0, 4.3 + 0.12 * math.sin(jetzt * 1.7 + nr), 0)
			b.ballon.CFrame = CFrame.new(oben)
			b.schnur.CFrame = CFrame.new(oben - Vector3.new(0, 2.1, 0))
		end
		for modell, b in gaeste do
			if not da[modell] then
				b.ballon:Destroy()
				b.schnur:Destroy()
				gaeste[modell] = nil
			end
		end
	end

	------------------------------------------------------------------ Hasan: seine Bewegungen kommen aus Monster/Hasan.luau
	local figur, laeufer, strecke, letzter, zustand
	task.spawn(function()
		figur = workspace:WaitForChild("Hasan")
		laeufer = Bewegung.neu(figur)
	end)
	-- Ort am Boden oder nil, solange er nicht da ist. Dazu, ob er gerade schleicht
	function api.hasan()
		local w = figur and figur.PrimaryPart
		if not w or w.Position.Y < -20 then
			return nil, false
		end
		return w.Position, figur:GetAttribute("Zustand") == "Streife"
	end
	function api.figur()
		return figur
	end
	-- Vor der Physik, damit die Gelenke im selben Bild stimmen
	function api.physik(dt, jetzt, film)
		-- Im Stand reicht ein Schwenk mit dem Daumen zum Zielen. Beim Laufen bleibt die normale Steuerung aktiv.
		if not film and karte:GetAttribute("Phase") == "Fahrt" and karte:GetAttribute("Station") == "Geisterbahn" then
			local rolle = me:GetAttribute("Bahndienst") or 1
			local zielen = rolle >= 3
				or karte:GetAttribute("BahnZiellicht" .. rolle)
				or rolle == 1 and karte:GetAttribute("BahnSuche")
				or (rolle == 2 or karte:GetAttribute("BahnSolo"))
					and (karte:GetAttribute("BahnJagd") or karte:GetAttribute("BahnLaden"))
			local root = me.Character and me.Character.PrimaryPart
			if zielen and root and not root.Anchored and (root.AssemblyLinearVelocity * flach).Magnitude < 0.5 then
				local blick = workspace.CurrentCamera.CFrame.LookVector * flach
				if blick.Magnitude > 0.1 then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + blick)
				end
			end
		end
		local w = laeufer and figur.PrimaryPart
		if not w then
			return
		end
		-- Die Bahn führt die verankerte Figur auf dem Gleis. Für echte Schritte gilt ihre Bahngeschwindigkeit.
		local v = karte:GetAttribute("SpiegelTempo")
			or karte:GetAttribute("BahnTempo")
			or (not w.Anchored and w.AssemblyLinearVelocity or Vector3.zero)
		laeufer:schritt(dt, jetzt, v, (w.Position - workspace.CurrentCamera.CFrame.Position).Magnitude)
		local ort = w.Position
		if w.Position.Y > -20 then
			strecke = (strecke or 0) + (letzter and math.min(((ort - letzter) * flach).Magnitude, 1) or 0)
			if strecke > 2.6 then -- Holzschuhe auf Brettern: Man hört ihn, bevor man ihn sieht
				strecke = 0
				Geraeusch.spiele("Schritt" .. math.random(1, 4), ort, 0.9, 1.15, 55)
			end
		end
		letzter = ort
		local neuer = figur:GetAttribute("Zustand")
		if neuer ~= zustand then
			zustand = neuer
			if neuer == "Verbeugung" then
				Geraeusch.spiele("Kichern2", ort, 0.8, 0.8, 70)
			elseif neuer == "Verschwinden" then
				Bewegung.wolke(w.CFrame, ordner)
				Geraeusch.spiele("LuftAus", ort, 0.6, 1, 50)
			end
		end
	end

	------------------------------------------------------------------ Tricks
	local lichter = {}
	for _, o in karte:GetDescendants() do
		if o:IsA("Light") and o.Parent:IsA("BasePart") and o.Enabled then
			table.insert(lichter, { licht = o, ort = o.Parent.Position, bis = 0 })
		end
	end
	function api.trick(d, jetzt)
		Geraeusch.spiele("Kichern1", d.ort, 0.9, 1, 90)
		Geraeusch.spiele(d.art == "Licht" and "Schalter" or "Statue", d.ort, 0.9, 0.8, 70)
		if d.art ~= "Licht" then
			return
		end
		local T = Zahlen.TRICK
		for _, l in lichter do
			if ((l.ort - d.ort) * flach).Magnitude <= T.dunkelweite then
				l.bis = jetzt + T.dunkel
				l.licht.Enabled = false
				l.aus = true
			end
		end
		for _, p in Players:GetPlayers() do
			local w = p.Character and p.Character.PrimaryPart
			if w and ((w.Position - d.ort) * flach).Magnitude <= T.dunkelweite then
				dunkelBis[p] = jetzt + T.dunkel
			end
		end
	end
	local function strom(jetzt)
		for _, l in lichter do
			if l.aus and jetzt >= l.bis then
				l.aus = false
				l.licht.Enabled = not l.spuk
			end
		end
	end
	-- Was der getauschte Spieler gerade erreichen kann: „Licht“, „Pappfigur“ oder nil
	function api.trickziel(ort)
		local art, nah
		local function pruefe(was, x, z)
			local d = ((Vector3.new(x, 0, z) - ort) * flach).Magnitude
			if d <= Zahlen.TRICK.nah and (not nah or d < nah) then
				art, nah = was, d
			end
		end
		for _, l in Zahlen.LICHTER do
			pruefe("Licht", l[1], l[2])
		end
		for _, nr in { 14, 13, 16 } do
			local f = karte:FindFirstChild("Pappfigur_" .. nr, true)
			local fuss = f and f:FindFirstChild("Standfuss")
			if fuss then
				pruefe("Pappfigur", fuss.Position.X, fuss.Position.Z)
			end
		end
		return art
	end
	-- Die nächste Spur, die noch niemand untersucht hat: Ort und wie weit sie untersucht ist
	function api.spur(ort)
		local spiel = workspace:FindFirstChild("KirmesSpiel")
		local beste, nah, anteil
		for _, o in spiel and spiel:GetChildren() or {} do
			local wo = o:GetAttribute("Spur") and o:GetAttribute("Ort")
			if wo and o:GetAttribute("Anteil") < 1 then
				local d = ((wo - ort) * flach).Magnitude
				if not nah or d < nah then
					beste, nah, anteil = wo, d, o:GetAttribute("Anteil")
				end
			end
		end
		return beste, nah, anteil
	end

	------------------------------------------------------------------ Wegweiser: ein kleiner Punkt dort, wo es weitergeht
	local tafeln = {}
	function api.bahn(an)
		if not an then
			for _, p in tafeln do
				p:Destroy()
			end
			table.clear(tafeln)
		elseif #tafeln == 0 then
			for i, ort in Zahlen.GEIST.felder do
				local p = teil(ordner, "Weichenbild", Vector3.one * 0.1)
				p.CFrame = CFrame.new(ort + Vector3.new(0, 1.45, 0))
				p.Transparency = 1
				local gui = neu(
					"BillboardGui",
					"Bild",
					p,
					{ Size = UDim2.fromScale(2.6, 2.6), LightInfluence = 0, AlwaysOnTop = true, MaxDistance = 26 }
				)
				local rahmen = neu(
					"Frame",
					"Tafel",
					gui,
					{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(32, 21, 17) }
				)
				rund(rahmen)
				Zeichen.bild(Anzeige.bau, rahmen, i, 0.8)
				tafeln[i] = p
			end
		end
	end
	local pfahl = teil(ordner, "Wegweiser", Vector3.one * 0.1)
	pfahl.Transparency = 1
	local schild = neu("BillboardGui", "Punkt", pfahl, {
		Size = UDim2.fromOffset(16, 16),
		AlwaysOnTop = true,
		LightInfluence = 0,
		Enabled = false,
	})
	rund(
		neu(
			"Frame",
			"Punkt",
			schild,
			{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = BERNSTEIN, BackgroundTransparency = 0.15 }
		)
	)
	function api.weise(ort)
		schild.Enabled = ort ~= nil
		if ort then
			pfahl.CFrame = CFrame.new(ort)
		end
	end

	api.dinge = Dinge.neu(karte, ordner, teil)
	local schreck = Schreck.neu({ karte = karte, ordner = ordner, teil = teil, masken = masken, lichter = lichter })
	api.grusel = schreck.zeige

	-- Solange ein Film läuft, leuchtet nichts von hier hinein
	function api.schritt(dt, jetzt, film)
		leuchten(jetzt)
		if film then
			for _, licht in lampen[me].lichter do
				licht.Enabled = false
			end
		end
		blinzeln(dt, jetzt)
		fliegen(jetzt)
		huepfen(jetzt)
		strom(jetzt)
		api.dinge.schritt(dt, jetzt)
		schreck.schritt(dt)
	end
	return api
end

return M
