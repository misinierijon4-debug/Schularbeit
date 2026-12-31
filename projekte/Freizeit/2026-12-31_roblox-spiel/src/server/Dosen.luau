-- Blechdosen: eine tragen, werfen, und Alan geht dorthin, wo sie aufschlägt.
local shared = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local debris = game:GetService("Debris")
local alles = require(shared.Shared.Config)
local Regeln = require(shared.Shared.Fluchtregeln)
local Monster = require(script.Parent.Monster)
local Fundstuecke = require(script.Parent.Fundstuecke)
local Ereignisse = require(script.Parent.Ereignisse)
local Besonderheit = require(script.Parent.Besonderheit)
local Schichtzettel = require(script.Parent.Schichtzettel)
local cfg = alles.Dosen
local M = {}
local umgebung, lager, alan
local inHand = {}
local vorbei = false -- die Runde ist zu Ende

-- Beide Teile müssen schon richtig liegen, bevor die Naht entsteht
local function haenge(teil, an)
	teil.Anchored = false
	teil.CanCollide = false
	teil.Massless = true
	local naht = Instance.new("WeldConstraint")
	naht.Part0 = an
	naht.Part1 = teil
	naht.Parent = teil
	teil.Parent = an
end
-- Platzhalter aus Zylindern, bis es das 3D-Teil „Blechdose“ gibt (wunschliste-teile.md)
local function baue(lage)
	local dose = Instance.new("Part")
	dose.Name = "Blechdose"
	dose.Shape = Enum.PartType.Cylinder
	dose.Size = Vector3.new(1, 0.72, 0.72)
	dose.CFrame = lage * CFrame.Angles(0, 0, math.pi / 2)
	dose.Color = Color3.fromRGB(150, 146, 138)
	dose.Material = Enum.Material.Metal
	dose.Reflectance = 0.08
	dose:SetAttribute("Bauteil", "Blechdose")
	for _, v in
		{
			{ 0, 0.62, 0.735, { 96, 44, 26 } },
			{ 0.5, 0.05, 0.78, { 178, 172, 160 } },
			{ -0.5, 0.05, 0.78, { 178, 172, 160 } },
		}
	do
		local ring = Instance.new("Part")
		ring.Name = "Ring"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(v[2], v[3], v[3])
		ring.Color = Color3.fromRGB(table.unpack(v[4]))
		ring.Material = v[1] == 0 and Enum.Material.CorrodedMetal or Enum.Material.Metal
		ring.CFrame = dose.CFrame * CFrame.new(v[1], 0, 0)
		haenge(ring, dose)
	end
	return dose
end
local function glanz(teil)
	-- Ein schwacher Schein, damit man sie im Dunkeln findet
	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 205, 150)
	licht.Brightness = 0.35
	licht.Range = 5
	licht.Parent = teil
	return teil
end
local function lege_ab(p)
	if inHand[p] then
		inHand[p]:Destroy()
		inHand[p] = nil
	end
	p:SetAttribute("Dose", false)
end
local function nimm(p)
	if p:GetAttribute("Dose") then
		return false
	end
	p:SetAttribute("Dose", true)
	-- Die anderen sehen die Dose in der Hand
	local figur = p.Character
	local hand = figur:FindFirstChild("LeftHand") or figur:FindFirstChild("Left Arm")
	if hand then
		local dose = baue(hand.CFrame * CFrame.new(0, -0.35, -0.3))
		haenge(dose, hand)
		inHand[p] = dose
	end
	return true
end
-- Flugbahn: liefert Ort und Zeit des Aufpralls. strahl(von, weg) gibt Treffer oder nil
function M.bahn(von, tempo, schwere, strahl)
	local ort, zeit, dt = von, 0, 0.04
	while zeit < 3 do
		local neu = von
			+ Vector3.new(
				tempo.X * (zeit + dt),
				tempo.Y * (zeit + dt) - schwere / 2 * (zeit + dt) ^ 2,
				tempo.Z * (zeit + dt)
			)
		local treffer = strahl(ort, neu - ort)
		if treffer then
			return treffer.Position, zeit + dt * (treffer.Position - ort).Magnitude / (neu - ort).Magnitude
		end
		ort = neu
		zeit += dt
	end
	return ort, zeit
end
local function wirf(p, richtung)
	if not p:GetAttribute("Dose") or not umgebung.bereit(p) or typeof(richtung) ~= "Vector3" then
		return
	end
	-- Schützt auch vor unsinnigen Zahlen: Bei „keine Zahl“ ist jeder Vergleich falsch
	local laenge = richtung.Magnitude
	if not (laenge > 0.5 and laenge < 1.5) then
		return
	end
	richtung = richtung.Unit
	lege_ab(p)
	Schichtzettel.zaehle("Wuerfe")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local figuren = {}
	for _, q in players:GetPlayers() do
		if q.Character then
			table.insert(figuren, q.Character)
		end
	end
	params.FilterDescendantsInstances = figuren
	local function strahl(von, weg)
		return workspace:Raycast(von, weg, params)
	end
	local auge = p.Character.PrimaryPart.Position + Vector3.new(0, 1.4, 0)
	local vorn = richtung * 2
	local von = strahl(auge, vorn * 1.3) and auge or auge + vorn
	local tempo = richtung * cfg.Wurf + Vector3.new(0, cfg.Bogen, 0)
	local ziel, zeit = M.bahn(von, tempo, cfg.Schwere, strahl)

	local dose = baue(CFrame.new(von))
	dose.CanCollide = true
	dose.CustomPhysicalProperties = PhysicalProperties.new(2, 0.5, 0.45)
	dose.Parent = umgebung.map
	-- Fliegt leichter als normal, sonst käme man unter den niedrigen Decken nicht weit
	local punkt = Instance.new("Attachment")
	punkt.Parent = dose
	local auftrieb = Instance.new("VectorForce")
	auftrieb.Attachment0 = punkt
	auftrieb.RelativeTo = Enum.ActuatorRelativeTo.World
	auftrieb.ApplyAtCenterOfMass = true
	auftrieb.Force = Vector3.new(0, dose:GetMass() * (workspace.Gravity - cfg.Schwere), 0)
	auftrieb.Parent = dose
	dose:SetNetworkOwner(nil)
	dose.AssemblyLinearVelocity = tempo
	dose.AssemblyAngularVelocity = Vector3.new(9, 3, 12)
	debris:AddItem(dose, 20)
	Ereignisse.sende("Dosenwurf", { ort = ziel, zeit = zeit })

	local runde = lager.runde
	-- Trifft sie Alan selbst? Er bewegt sich, deshalb wird im Flug immer wieder nachgesehen
	local getroffen = false
	task.spawn(function()
		local seit = os.clock()
		while true do
			local flug = math.min(os.clock() - seit, zeit)
			local wurzel = alan and alan.Parent and alan.PrimaryPart
			if runde ~= lager.runde or not wurzel then
				return
			end
			-- Auch der Weg seit dem letzten Mal zählt, damit sie nicht durch ihn hindurchfliegt
			for i = 0, 3 do
				local ort = Regeln.flug(von, tempo, cfg.Schwere, math.max(0, flug - i * 0.015))
				if Regeln.trifft(ort, wurzel.Position, cfg.Treffer) and Monster.benommen(cfg.Betaeubung) then
					getroffen = true
					Ereignisse.sende("Dosentreffer", { ort = ort, wer = p.Name })
					if dose.Parent then
						dose.AssemblyLinearVelocity = -tempo * 0.12
					end
					return
				end
			end
			if flug >= zeit then
				return
			end
			task.wait(0.05)
		end
	end)
	task.delay(zeit, function()
		auftrieb:Destroy()
		if getroffen then
			return
		end
		local wurzel = alan and alan.Parent and alan.PrimaryPart
		if runde == lager.runde and wurzel and (wurzel.Position - ziel).Magnitude < cfg.Hoerweite then
			Monster.laerm(ziel)
		end
		if runde ~= lager.runde or not Besonderheit.ist("Echo") then
			return
		end
		-- Echo im Blech: Drei Sekunden später klingt sie am selben Ort noch einmal
		task.wait(alles.Besonderheit.Echopause)
		if runde ~= lager.runde or vorbei then
			return
		end
		Ereignisse.sende("Dosenecho", { ort = ziel })
		wurzel = alan and alan.Parent and alan.PrimaryPart
		if wurzel and (wurzel.Position - ziel).Magnitude < cfg.Hoerweite then
			Monster.echo(ziel)
		end
	end)
end
function M.start(d)
	umgebung = d
	lager = Fundstuecke.neu({
		marke = "DosenPlatz",
		tag = "Dose",
		name = "Blechdose",
		tat = "Mitnehmen",
		zahlen = cfg,
		nimm = nimm,
		baue = function(lage)
			return glanz(baue(lage))
		end,
	}, d)
end
function M.runde()
	vorbei = false
	lager.neueRunde()
end
function M.schluss()
	vorbei = true
end
function M.schritt(_, beast)
	alan = beast
end
function M.befehl(p, name, richtung)
	if name ~= "Werfen" then
		return false
	end
	wirf(p, richtung)
	return true
end
M.zurueck, M.gefangen, M.weg = lege_ab, lege_ab, lege_ab
return M
