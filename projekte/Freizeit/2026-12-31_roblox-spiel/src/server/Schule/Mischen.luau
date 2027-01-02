-- Naturwissenschaften: ein Glas nehmen, in den Kolben gießen, ein zweites dazu.
-- Blau und Gelb leuchten als Lampe, Gelb und Rot werden Nebel zum Verstecken, Rot und Blau knallen.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local Laerm = require(script.Parent.Laerm)
local Z = Regeln.Zahlen
local M = {}
local FARBEN = {
	Rot = Color3.fromRGB(178, 34, 26),
	Blau = Color3.fromRGB(36, 82, 186),
	Gelb = Color3.fromRGB(214, 160, 30),
}
local NAMEN = { Rot = "Rotes Glas", Blau = "Blaues Glas", Gelb = "Gelbes Glas" }
local umgebung, kessel = nil, nil
local glaeser, traegt, lampen = {}, {}, {}
local nebel = nil

local function jetzt()
	return workspace:GetServerTimeNow()
end
local function hand(p)
	local figur = p.Character
	return figur:FindFirstChild("RightHand") or figur:FindFirstChild("Right Arm") or figur.PrimaryPart
end
local function becher(farbe, leuchtet)
	local g = Instance.new("Part")
	g.Name = "Glas"
	g.Shape = Enum.PartType.Cylinder
	g.Size = Vector3.new(0.75, 0.5, 0.5)
	g.Color = farbe
	g.Material = leuchtet and Enum.Material.Neon or Enum.Material.Glass
	g.Transparency = leuchtet and 0.1 or 0.25
	g.CanCollide = false
	g.CanTouch = false
	g.CanQuery = false
	g.Massless = true
	return g
end
local function indieHand(p, g)
	local an = hand(p)
	g.CFrame = an.CFrame * CFrame.new(0, -0.5, -0.5) * CFrame.Angles(0, 0, math.pi / 2)
	local naht = Instance.new("WeldConstraint")
	naht.Part0 = an
	naht.Part1 = g
	naht.Parent = g
	g.Parent = an
end
local function sichtbar(g, da)
	g.da = da
	g.knopf.Enabled = da
	for _, v in g.teile do
		v.teil.Transparency = da and v.durch or 1
	end
end
-- Nimmt ein Glas aus der Hand. Es steht nach kurzer Zeit wieder an seinem Platz
local function legeAb(p, nach)
	local t = traegt[p]
	if t then
		traegt[p] = nil
		t.ding:Destroy()
		p:SetAttribute("Glas", nil)
		t.glas.zurueck = jetzt() + nach
	end
end
local function lampeAus(p)
	if lampen[p] then
		lampen[p].ding:Destroy()
		lampen[p] = nil
		p:SetAttribute("Leuchtglas", nil)
	end
end
local function nebelAus()
	if nebel then
		nebel.ding:Destroy()
		nebel = nil
		umgebung.map:FindFirstChild(kessel.ding:GetAttribute("Raum")):SetAttribute("Nebel", nil)
		for _, p in umgebung.spieler() do
			p:SetAttribute("ImNebel", nil)
		end
	end
end
local function fuelle(farbe)
	kessel.inhalt = farbe
	kessel.leerUm = farbe and jetzt() + Z.Mischen.Rest or nil
	kessel.brei.Transparency = farbe and 0.15 or 1
	if farbe then
		kessel.brei.Color = FARBEN[farbe]
	end
end
local WIRKUNG = {
	Licht = function(p)
		lampeAus(p)
		local g = becher(Color3.fromRGB(150, 235, 110), true)
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(160, 240, 130)
		l.Range = 20
		l.Brightness = 0.9
		l.Parent = g
		indieHand(p, g)
		lampen[p] = { ding = g, bis = jetzt() + Z.Mischen.Lampe }
		p:SetAttribute("Leuchtglas", lampen[p].bis)
		umgebung.sage(p, "Das Glas leuchtet. Nicht lange.")
	end,
	Nebel = function(p)
		nebelAus()
		local o = Instance.new("Part")
		o.Name = "Nebel"
		o.Anchored = true
		o.CanCollide = false
		o.CanTouch = false
		o.CanQuery = false
		o.Transparency = 1
		o.Size = Vector3.new(Z.Mischen.NebelWeite * 1.6, 6, Z.Mischen.NebelWeite * 1.6)
		o.CFrame = CFrame.new(kessel.ding.Position)
		local rauch = Instance.new("ParticleEmitter")
		rauch.Texture = "rbxasset://textures/particles/smoke_main.dds"
		rauch.Color = ColorSequence.new(Color3.fromRGB(70, 120, 66))
		rauch.Size = NumberSequence.new(7)
		rauch.Transparency = NumberSequence.new(0.55)
		rauch.Lifetime = NumberRange.new(3, 4)
		rauch.Rate = 22
		rauch.Speed = NumberRange.new(0.3, 1)
		rauch.Parent = o
		o.Parent = umgebung.map
		nebel = { ding = o, bis = jetzt() + Z.Mischen.Nebel }
		umgebung.map:FindFirstChild(kessel.ding:GetAttribute("Raum")):SetAttribute("Nebel", nebel.bis)
		umgebung.sage(p, "Im Nebel sieht er dich schlecht.")
	end,
	Knall = function(p)
		kessel.ding:SetAttribute("Knall", jetzt())
		Laerm.laerm(kessel.ding.Position, Z.Laerm.Knall)
		umgebung.sage(p, "Das hat er gehört!")
	end,
}
function M.start(d, dinge)
	umgebung, glaeser, traegt, lampen, nebel = d, {}, {}, {}, nil
	local k = (dinge.Mischkessel or {})[1]
	if not k then
		return
	end
	kessel = { ding = k, brei = k.Parent:FindFirstChild("Fuellung") }
	for _, ding in dinge.Glas or {} do
		local farbe = ding:GetAttribute("Farbe")
		local g = { farbe = farbe, teile = {}, da = true }
		for _, teil in ding.Parent:GetChildren() do
			if teil ~= ding then
				table.insert(g.teile, { teil = teil, durch = teil.Transparency })
			end
		end
		g.knopf = d.prompt(ding, NAMEN[farbe], "Nehmen", function(p)
			if not g.da then
				return
			end
			if traegt[p] then
				umgebung.sage(p, "Du trägst schon ein Glas.")
				return
			end
			sichtbar(g, false)
			local b = becher(FARBEN[farbe])
			indieHand(p, b)
			traegt[p] = { glas = g, ding = b, bis = jetzt() + Z.Mischen.Tragen }
			p:SetAttribute("Glas", farbe)
		end)
		table.insert(glaeser, g)
	end
	d.prompt(k, "Mischkolben", "Eingießen", function(p)
		local t = traegt[p]
		if not t then
			umgebung.sage(p, "Hol zuerst ein Glas mit Farbe.")
			return
		end
		local neu, alt = t.glas.farbe, kessel.inhalt
		legeAb(p, Z.Mischen.Zurueck)
		local was = Regeln.mische(alt, neu)
		if was then
			fuelle(nil)
			WIRKUNG[was](p)
		else
			fuelle(neu)
		end
	end)
end
function M.schritt(spieler)
	if not kessel then
		return
	end
	local zeit = jetzt()
	for p, t in traegt do
		if zeit >= t.bis or not umgebung.bereit(p) then
			legeAb(p, 1)
		end
	end
	for p, l in lampen do
		if zeit >= l.bis then
			lampeAus(p)
		end
	end
	for _, g in glaeser do
		if g.zurueck and zeit >= g.zurueck then
			g.zurueck = nil
			sichtbar(g, true)
		end
	end
	if kessel.leerUm and zeit >= kessel.leerUm then
		fuelle(nil)
	end
	if nebel and zeit >= nebel.bis then
		nebelAus()
	end
	if nebel then
		for _, p in spieler do
			local drin = umgebung.bereit(p)
				and (p.Character.PrimaryPart.Position - kessel.ding.Position).Magnitude < Z.Mischen.NebelWeite
			p:SetAttribute("ImNebel", drin or nil)
		end
	end
end
-- Jemand verlässt das Spiel oder wird gefangen: Glas und Lampe sind weg, das Glas kommt zurück
function M.weg(p)
	legeAb(p, 1)
	lampeAus(p)
end
function M.runde()
	if not kessel then
		return
	end
	for p in traegt do
		legeAb(p, 0)
	end
	for p in lampen do
		lampeAus(p)
	end
	nebelAus()
	fuelle(nil)
end
return M
