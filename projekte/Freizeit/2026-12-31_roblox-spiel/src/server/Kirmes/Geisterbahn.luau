-- Pendelfahrt auf dem vorhandenen Gleis. Nur der Server bewegt Wagen, Weiche und Masken.
local G = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen).GEIST
local V = Vector3.new
local flach = V(1, 0, 1)
local M = {}

function M.drin(p)
	return p.X > -67 and p.X < -44 and p.Z > -33 and p.Z < 13 and p.Y > 0 and p.Y < 8
end

function M.neu(karte, o)
	local api = {}
	local raum = karte.Geisterbahn
	local wagen, hebel = raum.Geisterbahnwagen, raum.Weiche
	local basis, null = wagen:GetPivot(), hebel:GetPivot()
	local koepfe, lampen = {}, {}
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
	local bild, wahl, signal, gezogen, feld, zeit, gestoert
	local licht, laedt = {}, {}
	local schreckfahrt = math.floor(o.zufall(3, 4.999))
	local halt, schreck, ort = 0, false, nil
	local function drehe(i)
		wahl = i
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
	local function start(liste)
		nr += 1
		richtung = nr % 2 == 1 and -1 or 1
		local neu = math.floor(o.zufall(1, 2.999))
		bild = bild and (bild + neu - 1) % 3 + 1 or math.floor(o.zufall(1, 3.999))
		signal, gestoert = false, false
		setze("Nr", nr)
		setze("Bild", 0)
		setze("Fehler", false)
		setze("Halt", false)
		drehe(0)
		verteile(liste)
	end
	local function weg()
		return math.abs(z - (richtung < 0 and G.start or G.ende))
	end
	local function amGriff(p)
		local d = (z - p.Z) * richtung
		return M.drin(p) and math.abs(p.X - G.x) < 2.35 and d >= 2.8 and d < 5.7
	end
	function api.trick()
		if not signal or halt > 0 or wahl ~= bild or gestoert then
			return false
		end
		gestoert = true
		drehe(bild % 3 + 1)
		for i = 1, 2 do
			licht[i], laedt[i] = false, 0
			setze("Licht" .. i, false)
		end
		gezogen, feld, zeit = false, 0, 0
		setze("Hebel", false)
		setze("Fehler", true)
		return true
	end
	local function stelle(s, dt)
		if wahl == bild or not M.drin(s.ort) then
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
		setze("Fehler", hier ~= bild)
		if hier ~= bild then
			-- Falsche Stellung: Wagen rollt zum Ausgangspunkt, neues Bild gegen Durchprobieren.
			fahre(richtung < 0 and G.start or G.ende)
			signal = false
			kontakt = 0
			bild = (bild + math.floor(o.zufall(1, 2.999)) - 1) % 3 + 1
			setze("Bild", 0)
			drehe(0)
		end
	end
	local function leuchte(s, i, dt)
		local hin = (G.lichter[i] - s.ort) * flach
		if M.drin(s.ort) and hin.Magnitude < 12 and hin.Magnitude > 1 and s.blick:Dot(hin.Unit) > 0.88 then
			laedt[i] = (laedt[i] or 0) + dt
			if laedt[i] >= G.halten and not licht[i] then
				licht[i] = true
				setze("Licht" .. i, true)
				if gestoert then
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
	function api.schritt(dt, liste)
		dt = math.min(dt, 0.2)
		if nr == 0 then
			start(liste)
		end
		if halt > 0 then
			halt = math.max(0, halt - dt)
			blicke(math.clamp(math.min(G.stopp - halt - 0.45, halt) * 1.6, 0, 1))
			if halt == 0 then
				dunkel(false)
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
		end
		local schieber
		for _, s in liste do
			if s.p == rollen[1] then
				schieber = s
			end
			if s.p == (rollen[2] or rollen[1]) then
				stelle(s, dt)
			end
			for i = 1, 2 do
				if s.p == rollen[i + 2] then
					leuchte(s, i, dt)
				end
			end
		end
		if wahl == bild and not gestoert and o.stoeren(nr) and api.trick() then
			o.spur()
		end
		if not schieber or not amGriff(schieber.ort) or schieber.blick.Z * richtung < 0.68 then
			if kontakt > 0 then
				kontakt = 0
				setze("Kontakt", false)
			end
			return
		end
		if not signal and weg() >= G.bremse - 0.01 then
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
				setze("Kontakt", false)
				setze("Fehler", false)
				setze("Bild", bild)
			end
			return
		end
		local frei = wahl == bild and (not rollen[3] or licht[1]) and (not rollen[4] or licht[2])
		local rest = (frei and G.start - G.ende or G.bremse) - weg()
		-- Der Griff bleibt stehen, sobald der Spieler nicht mehr nachrückt.
		local schub = math.min(rest, G.tempo * dt, 4.85 - (z - schieber.ort.Z) * richtung)
		if schub <= 0 then
			return
		end
		fahre(z + richtung * schub)

		if not schreck and nr == schreckfahrt and weg() >= 11 then
			schreck, halt = true, G.stopp
			ort = V(G.x, 0, math.clamp(schieber.ort.Z - richtung * 8, -30, 10))
			dunkel(true)
			o.hasan.stelle(CFrame.lookAt(ort, V(G.x, 0, z)), "Ruhe")
		elseif weg() >= G.start - G.ende - 0.01 then
			o.zaehle(nr)
			if nr < G.fahrten then
				start(liste)
			else
				return true
			end
		end
		return false
	end
	function api.ende()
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
