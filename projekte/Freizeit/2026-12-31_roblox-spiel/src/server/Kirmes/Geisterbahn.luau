-- Zweiter Akt (Form: siehe Budengasse.luau). Pendelfahrt auf dem vorhandenen Gleis. Nur der Server bewegt Wagen, Weiche und Masken.
local G = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen).GEIST
local V = Vector3.new
local flach = V(1, 0, 1)
local M = { BESUCHER = G }

function M.drin(p)
	return p.X > -67 and p.X < -44 and p.Z > -33 and p.Z < 13 and p.Y > 0 and p.Y < 8
end

-- o: karte, eltern, zufall, setze, sende, hasan
function M.neu(o)
	local api, karte = { fertig = false }, o.karte
	local raum = karte.Geisterbahn
	local wagen, hebel = raum.Geisterbahnwagen, raum.Weiche
	local basis, null = wagen:GetPivot(), hebel:GetPivot()
	local koepfe, lampen, wand = {}, {}, {}
	for _, teil in raum:GetDescendants() do
		local name = teil:GetAttribute("Bauteil") or ""
		if string.match(name, "^Maske") then
			-- Ausstattung ersetzt „Platz“ samt Ersatz durch ein MeshPart, auch mitten in der Fahrt.
			local anker = teil:FindFirstChild("Platz")
			if not anker then
				for _, mesh in teil:GetChildren() do
					if mesh:IsA("BasePart") and mesh:GetAttribute("BauteilRuhe") then
						anker = mesh
						break
					end
				end
			end
			if not anker then
				continue
			end
			local platz = anker.CFrame
			local sitzt = teil:IsDescendantOf(wagen)
			if not sitzt and platz.Position.X < -66 then
				table.insert(wand, { modell = teil, basis = teil:GetPivot(), ort = platz.Position })
			end
			-- Die neun Wandmasken bleiben an der Wand. Die drei vorgeschnallten Gesichter drehen um den Hals.
			if sitzt or platz.Position.Z < -28 or platz.Position.Z > 7 then
				local schimmer = Instance.new("PointLight")
				schimmer.Color = Color3.fromRGB(138, 186, 219)
				schimmer.Enabled = false
				schimmer.Brightness, schimmer.Range = 0.7, 7
				local traeger = Instance.new("Part")
				traeger.Name = "Maskenschimmer"
				traeger.Anchored, traeger.CanCollide, traeger.CanQuery, traeger.CanTouch = true, false, false, false
				traeger.Transparency = 1
				traeger.CFrame = platz
				traeger.Parent = o.eltern
				schimmer.Parent = traeger
				local hals = platz * CFrame.new(0, 0, sitzt and -0.47 or -0.52)
				table.insert(koepfe, {
					licht = schimmer,
					modell = teil,
					hals = hals,
					lokal = hals:ToObjectSpace(teil:GetPivot()),
					sitzt = sitzt,
				})
			end
		elseif teil:IsA("PointLight") then
			lampen[teil] = teil.Enabled
		end
	end
	local function setze(k, v)
		karte:SetAttribute("Bahn" .. k, v)
	end
	local function teil(name, ort, groesse, eltern)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, groesse, CFrame.new(ort)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Material, p.Color = Enum.Material.Neon, Color3.fromRGB(238, 176, 76)
		p.Parent = eltern
		return p
	end
	local gruppe = Instance.new("Folder")
	gruppe.Name = "Bahnzeichen"
	gruppe.Parent = o.eltern
	local felder = {}
	for i, ort in G.felder do
		felder[i] = teil("Feld" .. i, ort + V(0, 0.11, 0), V(3, 0.07, 3), gruppe)
	end
	-- Unsichtbare Anschlagfläche, damit man am Griff vorwärtslaufen kann, ohne durch den Wagen zu gehen.
	local anschlag = teil("Griff", V(G.x, 2, -10), V(4, 3.8, 6), wagen)
	anschlag.Transparency, anschlag.CanCollide = 1, true
	local nr, z, richtung = 0, G.start, -1
	local team, rollen = {}, {}
	local kontakt = 0
	local bild, signal, gezogen, feld, zeit, gestoert
	local licht, laedt = {}, {}
	table.sort(wand, function(a, b)
		return a.ort.Z < b.ort.Z
	end)
	local variante = math.floor(o.zufall(1, 2.999))
	local spuk, schon = 0, false
	local abschnitt, folge, lesen, eingabe, blitz, suche, fokus, frei
	local ladung, ausweichen
	local angriff, verfolger, blendung, seite
	local function status(an)
		frei = an
		setze("Frei", an)
	end
	local halt, schreck, ort = 0, false, nil
	local function drehe(i)
		hebel:PivotTo(null * CFrame.Angles(0, i == 0 and 0 or (i - 2) * 0.88 + 0.25, 0))
		setze("Wahl", i)
		for j, p in felder do
			p.Color = j == i and Color3.fromRGB(105, 232, 205) or Color3.fromRGB(238, 176, 76)
		end
	end
	local function fahre(neu)
		z = neu
		wagen:PivotTo(basis + V(0, 0, z + 10))
		setze("Z", z)
	end
	local function verteile(liste)
		team, rollen = {}, {}
		for _, s in liste do
			table.insert(team, s.p)
		end
		table.sort(team, function(a, b)
			return a.Name < b.Name
		end)
		for i, p in team do
			local rolle = (i - nr) % #team + 1
			rollen[rolle] = p
			p:SetAttribute("Bahndienst", rolle)
		end
		setze("Solo", #team == 1)
		setze("Helfer", math.max(0, #team - 2))
		kontakt = 0
		setze("Kontakt", false)
		gezogen, feld, zeit = false, 0, 0
		setze("Hebel", false)
		licht, laedt = {}, {}
		for i = 1, 2 do
			setze("Licht" .. i, false)
		end
	end
	local function naechstesBild()
		local neu = math.floor(o.zufall(1, 2.999))
		bild = bild and (bild + neu - 1) % 3 + 1 or math.floor(o.zufall(1, 3.999))
		return bild
	end
	local function aufgabe(i)
		abschnitt = i
		setze("Abschnitt", i)
		folge, lesen, eingabe, blitz, suche, fokus = {}, 1, 1, 0, nil, 0
		local laenge = nr == 2 and (#team == 1 and 2 or G.merken[i]) or 1
		for j = 1, laenge do
			folge[j] = naechstesBild()
		end
		signal, kontakt, gezogen, zeit = false, 0, false, 0
		status(false)
		setze("Laenge", laenge)
		setze("Eingabe", 0)
		setze("Suche", nil)
		setze("Kontakt", false)
		setze("Hebel", false)
		setze("Bild", 0)
		setze("Fehler", false)
		drehe(0)
		for j = 1, 2 do
			licht[j], laedt[j] = false, 0
			setze("Licht" .. j, false)
		end
	end
	local function start(liste)
		nr += 1
		richtung = nr % 2 == 1 and -1 or 1
		gestoert = false
		angriff, verfolger, seite = 1, nil, 1
		setze("Nr", nr)
		setze("Halt", false)
		setze("Spuk", 0)
		setze("Jagd", nil)
		setze("Angriff", 0)
		setze("Geblendet", 0)
		verteile(liste)
		aufgabe(1)
	end
	local function sperre()
		return G.sperren[nr][abschnitt]
	end
	local function weg()
		return math.abs(z - (richtung < 0 and G.start or G.ende))
	end
	local function amGriff(p)
		local d = (z - p.Z) * richtung
		return M.drin(p) and math.abs(p.X - G.x) < 2.35 and d >= 2.8 and d < 5.7
	end
	-- Nach der letzten Fahrt geht ein Trick immer: Dann verstellt er nichts mehr, hinterlässt aber seine Spur
	function api.bereit()
		return api.fertig
			or frei and spuk <= 0 and halt <= 0 and not verfolger and not (nr == 3 and weg() > G.sperren[3][1] + 1)
	end
	function api.trickziel(wo, weite)
		if not api.bereit() or wo and ((wo - G.hebel) * flach).Magnitude > weite then
			return nil
		end
		return { art = "Weiche", ort = G.hebel }
	end
	function api.stoere()
		if api.fertig then
			return
		end
		gestoert = true
		status(false)
		eingabe = #folge
		setze("Eingabe", eingabe)
		drehe(bild % 3 + 1)
		for i = 1, 2 do
			licht[i], laedt[i] = false, 0
			setze("Licht" .. i, false)
		end
		gezogen, feld, zeit = false, 0, 0
		setze("Hebel", false)
		setze("Fehler", true)
	end
	local function stelle(s, dt)
		if frei or not M.drin(s.ort) then
			zeit = 0
			return
		end
		local p = s.ort * flach
		if (p - G.hebel).Magnitude < 2.7 then
			gezogen = true
			setze("Hebel", true)
		end
		local hier = 0
		for i, v in G.felder do
			if (p - v).Magnitude < 1.7 then
				hier = i
			end
		end
		if not signal or not gezogen or hier == 0 or feld ~= hier then
			feld, zeit = hier, 0
			return
		end
		zeit += dt
		if zeit < G.halten then
			return
		end
		drehe(hier)
		gezogen, zeit = false, 0
		setze("Hebel", false)
		if hier ~= folge[eingabe] then
			-- Nur die aktuelle Sperre zurücksetzen. Das gelöste Stück bleibt erhalten.
			local rueck = G.sperren[nr][abschnitt - 1] or 0
			fahre((richtung < 0 and G.start or G.ende) + richtung * rueck)
			aufgabe(abschnitt)
			setze("Fehler", true)
		elseif eingabe < #folge then
			eingabe += 1
			setze("Eingabe", eingabe)
		else
			status(true)
			setze("Fehler", false)
			setze("Eingabe", 0)
		end
	end
	local function maske()
		-- Abwechselnde Enden der echten Maskenwand. Jede Runde beginnt an einer anderen Maske.
		local seiteA = (lesen + abschnitt) % 2 == 0
		local index = math.floor(o.zufall(1, 3.999))
		suche = wand[seiteA and index or #wand - index + 1].ort
		setze("Suche", suche)
	end
	local function merke(s, dt)
		if blitz > 0 then
			blitz = math.max(0, blitz - dt)
			if blitz > 0 then
				return
			end
			setze("Bild", 0)
			if lesen == #folge then
				signal = true
				setze("Eingabe", 1)
				return
			end
			lesen += 1
			maske()
		end
		if not suche or not s then
			return
		end
		local hin = (suche - s.ort) * flach
		if M.drin(s.ort) and hin.Magnitude < 6 and hin.Magnitude > 0.5 and s.blick:Dot(hin.Unit) > 0.87 then
			fokus += dt
			if fokus >= G.halten then
				setze("Bild", folge[lesen])
				setze("Suche", nil)
				suche, blitz, fokus = nil, G.blitz, 0
			end
		else
			fokus = 0
		end
	end
	local function leuchte(s, i, dt)
		local hin = (G.lichter[i] - s.ort) * flach
		if M.drin(s.ort) and hin.Magnitude < 12 and hin.Magnitude > 1 and s.blick:Dot(hin.Unit) > 0.88 then
			laedt[i] = (laedt[i] or 0) + dt
			if laedt[i] >= G.halten and not licht[i] then
				licht[i] = true
				setze("Licht" .. i, true)
				if gestoert and not frei then
					o.sende("Bahnwarnung", { nr = i })
				end
			end
		else
			laedt[i] = 0
		end
	end
	local function dunkel(an)
		setze("Halt", an)
		for _, k in koepfe do
			if an then
				k.licht.Parent.CFrame = k.hals + (k.sitzt and V(0, 0, z + 10) or Vector3.zero)
			end
			k.licht.Enabled = an
		end
		for l, aktiv in lampen do
			l.Enabled = aktiv and not an
		end
	end
	local function blicke(t)
		for _, k in koepfe do
			local hals = k.hals + (k.sitzt and V(0, 0, z + 10) or Vector3.zero)
			local cf = hals
			if t > 0 then
				local pos = hals.Position
				cf = hals:Lerp(CFrame.lookAt(pos, pos + (pos - ort) * flach), t)
			end
			k.modell:PivotTo(cf * k.lokal)
		end
	end
	-- Genau eine zusätzliche Szene. Die Masken schlagen wie Dominosteine um
	-- oder Hasan steht plötzlich dort, wo eben noch die letzte Wandmaske hing.
	local function szene(dt)
		if spuk <= 0 then
			return
		end
		spuk = math.max(0, spuk - dt)
		if variante == 1 then
			for i, k in wand do
				local t = math.clamp((3 - spuk - (i - 1) * 0.17) / 1.2, 0, 1)
				local winkel = t == 1 and 0 or math.sin(t * math.pi)
				k.modell:PivotTo(k.basis * CFrame.Angles(0, 0, winkel * math.pi) + V(winkel * 2, 0, 0))
			end
		elseif spuk == 0 then
			o.hasan.weg()
		end
		if spuk == 0 then
			setze("Spuk", 0)
		end
	end
	local strom
	-- Zwei Laternen treffen sich hinter der Trennwand und werden zur jeweils anderen Seite getragen.
	local function leitung(an)
		if strom then
			for _, l in strom do
				l.kugel:Destroy()
				setze("Weg" .. l.nr, nil)
				setze("Ziellicht" .. l.nr, nil)
			end
			strom = nil
		end
		setze("Strom", an)
		if not an then
			return
		end
		strom = {}
		for i = 1, math.min(#team, 2) do
			local a = i == 1 and 10 or -30
			local b = i == 1 and -30 or 10
			local anschluss = i == 1 and G.hebel + V(0, 3, 0) or V(G.x, 3, z + 4)
			local route = { V(-61, 3, a), V(-73, 3, a), V(-73, 3, -10), V(-73, 3, b), V(-61, 3, b), anschluss }
			local kugel = teil("Laterne", route[1], Vector3.one * 1.1, gruppe)
			kugel.Shape = Enum.PartType.Ball
			if i == 2 then
				kugel.Color = Color3.fromRGB(94, 210, 247)
			end
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Parent = kugel.Color, 9, 1.6, kugel
			strom[i] = { nr = i, route = route, kugel = kugel, schritt = 1 }
			setze("Weg" .. i, route[1])
		end
	end
	local function relais(liste, dt)
		local fertig = true
		for i, l in strom do
			local ziel = l.route[l.schritt]
			if not ziel then
				continue
			end
			fertig = false
			-- Beide Laternen müssen am selben Ort sein. Wer allein ist, schließt den Kreis selbst.
			if l.schritt == 4 and #strom == 2 and strom[3 - i].schritt < 4 then
				continue
			end
			for _, s in liste do
				if s.p ~= rollen[i] then
					continue
				end
				local dist = (ziel - s.ort).Magnitude
				-- Die beiden Lampen an den Ecken werden mit dem eigenen Licht gezündet.
				if l.schritt == 2 or l.schritt == 4 then
					local punkt = ziel + V(-4, 1, 0)
					setze("Ziellicht" .. i, punkt)
					local hin = (punkt - s.ort) * flach
					if dist < 4 and hin.Magnitude > 0.5 and s.blick:Dot(hin.Unit) > 0.86 then
						l.fokus = (l.fokus or 0) + dt
					else
						l.fokus = 0
					end
					if l.fokus < G.halten then
						continue
					end
					l.fokus = 0
					setze("Ziellicht" .. i, nil)
					dist = 0
				end
				if dist < 3 and (l.schritt < 3 or l.schritt > 4 or s.ort.X < -69) then
					l.schritt += 1
					setze("Weg" .. i, l.route[l.schritt])
					if not l.route[l.schritt] then
						l.kugel.CFrame = CFrame.new(ziel)
					end
				end
			end
		end
		if fertig then
			leitung(false)
			return
		end
		for i, l in strom do
			local warten = l.schritt == 4 and #strom == 2 and strom[3 - i].schritt < 4
			local zielpunkt = warten and l.route[3] or l.route[l.schritt]
			if zielpunkt then
				setze("Weg" .. i, zielpunkt)
				l.kugel.CFrame = CFrame.new(karte:GetAttribute("BahnZiellicht" .. i) or zielpunkt)
			end
		end
	end
	local function jagd(dt, wache)
		-- Beim Schieben nähert er sich von wechselnden Seiten. Bleibt er am Griff,
		-- klemmt der Wagen, bis die Wache ihn mit dem Licht zurückdrängt.
		if not verfolger then
			if not G.jagd[angriff] or weg() < G.jagd[angriff] - 2.8 then
				return
			end
			seite = angriff % 2 == 1 and -1 or 1
			verfolger = V(G.x + seite * 5, 0, math.min(10, z + 15))
			blendung = 0
			ausweichen = false
		end

		if angriff > 1 and not ausweichen and blendung >= G.blenden * (angriff % 2 == 1 and 0.45 or 0.65) then
			ausweichen = true
			seite = -seite
		end
		local seitlich = ausweichen and (angriff >= 4 and 6 or 4.5) or 1.5
		local abstand = ausweichen and (angriff == 4 and 10 or 8) or 6.3
		local ziel = V(G.x + seite * seitlich, 0, math.min(10, z + abstand))
		local hin = ziel - verfolger
		local v = hin.Magnitude > 0.1 and hin.Unit * math.min(3.6, hin.Magnitude / dt) or Vector3.zero
		verfolger += v * dt
		o.hasan.stelle(CFrame.lookAt(verfolger, V(G.x, 0, z)), "Jagd", true)
		setze("Jagd", verfolger)
		setze("Angriff", angriff)
		setze("Tempo", v)
		local lichtstrahl = wache and (verfolger - wache.ort) * flach
		if
			wache
			and M.drin(wache.ort)
			and not wache.dunkel
			and lichtstrahl.Magnitude < 13
			and lichtstrahl.Magnitude > 1
			and wache.blick:Dot(lichtstrahl.Unit) > 0.91
		then
			blendung += dt
		else
			blendung = math.max(0, blendung - dt * 0.55)
		end
		setze("Geblendet", math.min(blendung / G.blenden, 1))
		if blendung >= G.blenden and hin.Magnitude < 1.5 then
			angriff += 1
			if G.jagd[angriff] and #team > 1 then
				for i = 1, 2 do
					licht[i], laedt[i] = false, 0
					setze("Licht" .. i, false)
				end
				-- Die Lampe bekommt ihre nächste Ladung an einer der beleuchteten Wandmasken.
				ladung = wand[angriff % 2 == 0 and 1 or #wand].ort
				setze("Laden", ladung)
			end
			verfolger = nil
			setze("Jagd", nil)
			setze("Tempo", nil)
			o.hasan.weg()
		end
	end
	local function fahrt(dt, liste)
		dt = math.min(dt, 0.2)
		if nr == 0 then
			setze("Strom", false)
			setze("Laden", nil)
			start(liste)
		end
		if halt > 0 then
			halt = math.max(0, halt - dt)
			blicke(math.clamp(math.min(G.stopp - halt - 0.45, halt) * 1.6, 0, 1))
			if halt == 0 then
				dunkel(false)
				leitung(true)
				o.hasan.weg()
			end
			return
		end
		local neu = #team ~= #liste
		for _, s in liste do
			neu = neu or not table.find(team, s.p)
		end
		if neu then
			verteile(liste)
			if strom then
				leitung(true)
			end
		end
		if strom then
			relais(liste, dt)
			return
		end
		szene(dt)
		local schieber, wache
		for _, s in liste do
			if s.p == rollen[1] then
				schieber = s
			end
			if s.p == (rollen[2] or rollen[1]) then
				wache = s
				stelle(s, dt)
			end
			for i = 1, 2 do
				if s.p == rollen[i + 2] then
					leuchte(s, i, dt)
				end
			end
		end
		if nr == 2 and not signal then
			merke(schieber, dt)
		end
		if nr == 3 and frei then
			if ladung and wache then
				local d = (ladung - wache.ort) * flach
				if d.Magnitude < 6 and d.Magnitude > 0.1 and M.drin(wache.ort) and wache.blick:Dot(d.Unit) > 0.86 then
					ladung = nil
					setze("Laden", nil)
				end
			else
				if ladung then
					ladung = nil
					setze("Laden", nil)
				end
				jagd(dt, wache)
			end
		end
		if not schieber or not amGriff(schieber.ort) or schieber.blick.Z * richtung < 0.68 then
			if kontakt > 0 then
				kontakt = 0
				setze("Kontakt", false)
			end
			return
		end
		if not signal and weg() >= sperre() - 0.01 then
			if nr == 2 then
				if not suche and blitz == 0 then
					maske()
					setze("Fehler", false)
				end
				return
			end
			if kontakt == 0 then
				-- Nur am Griff erscheint das Bild zuerst. Beim Halten wird es zur Weiche übertragen.
				o.sende("Wagenbild", nil, function(p)
					return { bild = p == schieber.p and bild or 0 }
				end)
				setze("Kontakt", true)
			end
			kontakt += dt
			if kontakt >= G.senden or #team == 1 then
				signal = true
				setze("Eingabe", 1)
				setze("Kontakt", false)
				setze("Fehler", false)
				setze("Bild", bild)
			end
			return
		end
		local bereit = frei and (not rollen[3] or licht[1]) and (not rollen[4] or licht[2])
		local grenze = bereit and (G.sperren[nr][abschnitt + 1] or G.start - G.ende) or sperre()
		if nr == 3 and bereit then
			grenze = ladung and G.jagd[angriff - 1] or G.jagd[angriff] or grenze
		end
		local rest = grenze - weg()
		if bereit and G.sperren[nr][abschnitt + 1] and rest < 0.01 then
			aufgabe(abschnitt + 1)
			return
		end
		-- Der Griff bleibt stehen, sobald der Spieler nicht mehr nachrückt.
		local schub = math.min(rest, G.tempo * dt, 4.85 - (z - schieber.ort.Z) * richtung)
		if schub <= 0 then
			return
		end
		fahre(z + richtung * schub)

		if not schon and nr == 2 and weg() >= 8 then
			schon, spuk = true, 3
			setze("Spuk", variante)
			o.sende("Bahnspuk", { art = variante, ort = V(-64, 3, z + 3) })
			if variante == 2 then
				o.hasan.stelle(CFrame.lookAt(V(-64, 0, z + 3), V(G.x, 0, z)), "Beifall")
			end
		elseif not schreck and nr == 1 and weg() >= 13 then
			schreck, halt = true, G.stopp
			ort = V(G.x, 0, math.clamp(schieber.ort.Z - richtung * 8, -30, 10))
			dunkel(true)
			o.hasan.stelle(CFrame.lookAt(ort, V(G.x, 0, z)), "Ruhe")
		elseif weg() >= G.start - G.ende - 0.01 then
			o.setze("Treffer", nr)
			if nr < G.fahrten then
				start(liste)
			else
				return true
			end
		end
		return false
	end
	function api.anfang()
		o.setze("Ziel", G.fahrten)
		o.setze("Station", "Geisterbahn")
	end
	function api.schritt(dt, liste)
		if not api.fertig and #liste > 0 and fahrt(dt, liste) then
			api.fertig = true
			setze("Jagd", nil)
			setze("Tempo", nil)
			o.hasan.weg()
			o.setze("Fertig", true)
		end
	end
	function api.rueck() end
	function api.verliere() end
	function api.verschiebe() end
	function api.post() end
	function api.ende()
		leitung(false)
		szene(5)
		setze("Tempo", nil)
		setze("Laden", nil)
		setze("Jagd", nil)
		o.hasan.weg()
		dunkel(false)
		blicke(0)
		for _, k in koepfe do
			k.licht.Parent:Destroy()
		end
		anschlag:Destroy()
		wagen:PivotTo(basis)
		hebel:PivotTo(null)
		gruppe:Destroy()
		for _, p in team do
			if p.Parent then
				p:SetAttribute("Bahndienst", nil)
			end
		end
	end
	fahre(z)
	return api
end
return M
