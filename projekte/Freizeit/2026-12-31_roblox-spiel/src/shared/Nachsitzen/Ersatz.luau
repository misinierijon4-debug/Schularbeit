-- ERSATZFIGUR für Roan, bis figuren/roan/Roan_Bewegt.glb bei Roblox liegt (Zahlen.Roan.Modell).
-- Sie hat dieselben Gelenke und dieselbe Größe wie das Original. Deshalb laufen damit schon alle seine Bewegungen
-- (client/Monster/Roan.luau) und die echten Filme. Nur die Haut ist schlicht: Jedes Teil klebt an einem Gelenk.
local Bewegung = require(script.Parent.Parent.Level.RoanBewegung)
local M = { TAG = "RoanErsatz" }
local V, C = Vector3.new, CFrame.new

local ANZUG, HEMD, KREIDE, HAUT, HOLZ, SCHIEFER, ROT, GLUT =
	Color3.fromRGB(30, 28, 32),
	Color3.fromRGB(150, 144, 130),
	Color3.fromRGB(238, 235, 224),
	Color3.fromRGB(196, 190, 176),
	Color3.fromRGB(74, 50, 32),
	Color3.fromRGB(22, 30, 27),
	Color3.fromRGB(206, 52, 40),
	Color3.fromRGB(255, 244, 214)
local STOFF, GLATT, NEON = Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.Material.Neon
local ORT = {}
for _, z in Bewegung.Skelett do
	ORT[z[1]] = V(z[3], z[4], z[5])
end
for name, p in Bewegung.Spitzen do
	ORT["Ende" .. name] = V(p[1], p[2], p[3])
end

-- Gesicht auf der Schiefertafel: x nach rechts, y nach oben, Länge, Dicke, Drehung in Grad. Mitte ist die Tafelmitte
local GESICHT = {
	laecheln = {
		AugeL = { -0.24, 0.14, 0.17, 0.09, 0 },
		AugeR = { 0.24, 0.14, 0.17, 0.09, 0 },
		BraueL = { -0.25, 0.36, 0.26, 0.04, 14 },
		BraueR = { 0.25, 0.36, 0.26, 0.04, -14 },
		Nase = { 0, -0.02, 0.14, 0.04, 80 },
		Mund1 = { -0.3, -0.24, 0.2, 0.05, -52 },
		Mund2 = { -0.12, -0.36, 0.24, 0.05, -14 },
		Mund3 = { 0.12, -0.36, 0.24, 0.05, 14 },
		Mund4 = { 0.3, -0.24, 0.2, 0.05, 52 },
	},
	strich = {
		AugeL = { -0.24, 0.14, 0.2, 0.05, 0 },
		AugeR = { 0.24, 0.14, 0.2, 0.05, 0 },
		BraueL = { -0.25, 0.34, 0.26, 0.04, -12 },
		BraueR = { 0.25, 0.34, 0.26, 0.04, 12 },
		Nase = { 0, -0.02, 0.14, 0.04, 90 },
		Mund1 = { -0.27, -0.3, 0.18, 0.05, 0 },
		Mund2 = { -0.09, -0.3, 0.18, 0.05, 0 },
		Mund3 = { 0.09, -0.3, 0.18, 0.05, 0 },
		Mund4 = { 0.27, -0.3, 0.18, 0.05, 0 },
	},
	runde_augen = {
		AugeL = { -0.24, 0.14, 0.24, 0.24, 0 },
		AugeR = { 0.24, 0.14, 0.24, 0.24, 0 },
		BraueL = { -0.25, 0.4, 0.26, 0.04, 20 },
		BraueR = { 0.25, 0.4, 0.26, 0.04, -20 },
	},
	wisch = {
		AugeL = { -0.24, 0.12, 0.34, 0.16, 24 },
		AugeR = { 0.24, 0.12, 0.34, 0.16, 20 },
		BraueL = { -0.25, 0.36, 0.3, 0.1, 18 },
		BraueR = { 0.25, 0.36, 0.3, 0.1, 22 },
		Nase = { 0, -0.02, 0.24, 0.12, 30 },
		Mund1 = { -0.27, -0.3, 0.24, 0.14, 20 },
		Mund2 = { -0.09, -0.3, 0.24, 0.14, 24 },
		Mund3 = { 0.09, -0.3, 0.24, 0.14, 18 },
		Mund4 = { 0.27, -0.3, 0.24, 0.14, 22 },
	},
}
M.GESICHT = GESICHT

-- gesicht: false für die Filme, dort malt der Film selbst
function M.baue(gesicht)
	local modell = Instance.new("Model")
	modell.Name = gesicht and "RoanVorlage" or "RoanFilm"
	modell:SetAttribute("Platzhalter", "Ersatzfigur. Das Original ist figuren/roan/Roan_Bewegt.glb")
	modell:AddTag(M.TAG)
	local wurzel = Instance.new("Part")
	wurzel.Name = "HumanoidRootPart"
	wurzel.Size = V(1.4, 2, 1)
	wurzel.CFrame = C(0, 3, 0)
	wurzel.Transparency, wurzel.Anchored = 1, true
	wurzel.CanCollide, wurzel.CanTouch, wurzel.CanQuery = false, false, false
	wurzel.Parent = modell
	modell.PrimaryPart = wurzel
	modell:SetAttribute("Bodenabstand", 3)
	local knochen = {}
	for _, z in Bewegung.Skelett do
		local b = Instance.new("Bone")
		b.Name = z[1]
		b.CFrame = z[2] == "" and C(ORT[z[1]] - V(0, 3, 0)) or C(ORT[z[1]] - ORT[z[2]])
		b.Parent = z[2] == "" and wurzel or knochen[z[2]]
		knochen[z[1]] = b
	end

	local nr = 0
	local function haut(name, gelenk, cf, groesse, farbe, stoff, form)
		local p = Instance.new("Part")
		nr += 1
		p.Name = name
		p.Size, p.Color, p.Material = groesse, farbe, stoff
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.CastShadow = stoff ~= NEON
		if form then
			p.Shape = form
		end
		-- cf: Lage in der Ruhehaltung, gemessen vom Boden zwischen den Füßen
		local lage = C(-ORT[gelenk]) * cf
		p:SetAttribute("Gelenk", gelenk)
		p:SetAttribute("Lage", lage)
		p:SetAttribute("Gross", groesse)
		p.CFrame = cf
		p.Parent = modell
		return p
	end
	-- Ein Glied von Gelenk a nach b: Rolle, dazu eine Kugel am Gelenk, damit beim Beugen keine Lücke bleibt
	local ROLLE, KUGEL = Enum.PartType.Cylinder, Enum.PartType.Ball
	local function glied(a, b, dick, farbe, stoff)
		local von, nach = ORT[a], ORT[b]
		local hoch = math.abs((nach - von).Unit.Y) > 0.9 and Vector3.zAxis or Vector3.yAxis
		local cf = CFrame.lookAt((von + nach) / 2, nach, hoch) * CFrame.Angles(0, math.pi / 2, 0)
		haut("Glied", a, cf, V((nach - von).Magnitude, dick, dick), farbe, stoff, ROLLE)
		haut("Kugel", a, C(von), Vector3.one * dick * 1.02, farbe, stoff, KUGEL)
	end
	for _, s in { "L", "R" } do
		glied("Oberschenkel." .. s, "Unterschenkel." .. s, 0.46, ANZUG, STOFF)
		glied("Unterschenkel." .. s, "Fuss." .. s, 0.38, ANZUG, STOFF)
		glied("Oberarm." .. s, "Unterarm." .. s, 0.36, ANZUG, STOFF)
		glied("Unterarm." .. s, "Hand." .. s, 0.28, ANZUG, STOFF)
		glied("Schulter." .. s, "Oberarm." .. s, 0.5, ANZUG, STOFF)
		local f = ORT["Fuss." .. s]
		haut("Schuh", "Fuss." .. s, C(f.X, 0.16, f.Z - 0.32), V(0.44, 0.32, 1.15), Color3.fromRGB(14, 12, 12), GLATT)
		-- Lange, dünne Finger. Der rechte Zeigefinger ist Kreide
		for _, finger in { "Daumen", "Zeige", "Mittel", "Ring", "Klein" } do
			local kreide = finger == "Zeige" and s == "R"
			glied("Hand." .. s, `{finger}1.{s}`, 0.15, HAUT, GLATT)
			glied(`{finger}1.{s}`, `{finger}2.{s}`, 0.1, kreide and KREIDE or HAUT, GLATT)
			glied(`{finger}2.{s}`, `{finger}3.{s}`, 0.09, kreide and KREIDE or HAUT, GLATT)
			glied(`{finger}3.{s}`, `Ende{finger}3.{s}`, 0.08, kreide and KREIDE or HAUT, GLATT)
		end
		-- Rockschöße
		local x = s == "L" and -0.3 or 0.3
		haut("Schoss", "Schoss." .. s, C(x, 3.5, 0.3) * CFrame.Angles(0.08, 0, 0), V(0.62, 1.9, 0.12), ANZUG, STOFF)
	end
	haut("Becken", "Huefte", C(0, 4.25, 0.04), V(0.95, 0.6, 0.62), ANZUG, STOFF)
	haut("Bauch", "Wirbel1", C(0, 4.78, 0.08), V(0.95, 0.7, 0.6), ANZUG, STOFF)
	haut("Brustkorb", "Brust", C(0, 5.5, 0.08), V(1.2, 1, 0.72), ANZUG, STOFF)
	haut("Hemd", "Brust", C(0, 5.5, -0.285), V(0.42, 0.95, 0.03), HEMD, STOFF)
	haut("Krawatte", "Krawatte1", C(0, 5.6, -0.33) * CFrame.Angles(0.03, 0, 0), V(0.17, 0.85, 0.05), ROT, STOFF)
	glied("Hals", "Kopf", 0.24, HAUT, GLATT)
	-- Der Kopf ist eine Schiefertafel mit Holzrahmen, 1,15 breit und 1,5 hoch
	local tafel = C(0, 7.1, -0.62)
	haut("Schiefer", "Kopf", tafel, V(1.15, 1.45, 0.1), SCHIEFER, Enum.Material.Slate)
	for _, v in { { 0, 0.78, 1.42, 0.14 }, { 0, -0.78, 1.42, 0.14 }, { 0.64, 0, 0.14, 1.5 }, { -0.64, 0, 0.14, 1.5 } } do
		haut("Rahmen", "Kopf", tafel * C(v[1], v[2], 0), V(v[3], v[4], 0.18), HOLZ, Enum.Material.Wood)
	end
	if gesicht then
		local vorn = tafel * C(0, 0, -0.065) -- er schaut nach -Z
		for ausdruck, felder in GESICHT do
			for feld, g in felder do
				local cf = vorn * C(g[1], g[2], 0) * CFrame.Angles(0, 0, math.rad(g[5]))
				local p = haut(`{feld}_{ausdruck}`, "Kopf", cf, V(g[3], g[4], 0.02), KREIDE, NEON)
				p.Transparency = ausdruck == "laecheln" and 0 or 1
			end
		end
		-- Jagd: Die Tafel klappt um, das Grinsen war auf der Rückseite
		for i = 0, 7 do
			local x = (i - 3.5) * 0.13
			local cf = vorn
				* C(x, -0.26 + math.abs(i - 3.5) * 0.06, -0.01)
				* CFrame.Angles(0, 0, i % 2 == 0 and 0.9 or -0.9)
			haut("Jagdmund", "Kopf", cf, V(0.2, 0.05, 0.02), ROT, NEON).Transparency = 1
		end
		for s, x in { L = -0.25, R = 0.25 } do
			local cf = vorn * C(x, 0.16, -0.01) * CFrame.Angles(0, 0, x < 0 and -0.4 or 0.4)
			haut(`Glut{s}_jagd`, "Kopf", cf, V(0.3, 0.13, 0.02), GLUT, NEON).Transparency = 1
		end
	end
	return modell
end

-- Stellt alle Hautteile dorthin, wo ihre Gelenke gerade sind. Jedes Bild einmal, auch für die Kopien im Film.
local merk = setmetatable({}, { __mode = "k" })
function M.folge(modell)
	local m = merk[modell]
	if not m then
		m = { knochen = {}, haut = {}, mund = {} }
		for _, o in modell:GetDescendants() do
			if o:IsA("Bone") then
				m.knochen[o.Name] = o
			elseif o:IsA("BasePart") then
				local gelenk = o:GetAttribute("Gelenk")
				if gelenk then
					table.insert(m.haut, { o, gelenk, o:GetAttribute("Lage"), o:GetAttribute("Gross") })
				end
				if o.Name == "Jagdmund" then
					table.insert(m.mund, o)
				elseif o.Name == "GlutL_jagd" then
					m.glut = o
				end
			end
		end
		merk[modell] = m
	end
	local wurzel = modell.PrimaryPart
	if not wurzel then
		return
	end
	local mass = modell:GetScale()
	local welt = {}
	for _, z in Bewegung.Skelett do -- Eltern stehen immer vor ihren Kindern
		local b = m.knochen[z[1]]
		welt[z[1]] = (welt[z[2]] or wurzel.CFrame) * b.CFrame * b.Transform
	end
	for _, h in m.haut do
		local lage = h[3]
		h[1].CFrame = welt[h[2]] * C(lage.Position * mass) * lage.Rotation
		if mass ~= m.mass then
			h[1].Size = h[4] * mass
		end
	end
	m.mass = mass
	for _, o in m.mund do
		o.Transparency = m.glut.Transparency -- das Grinsen kommt mit den glühenden Augen
	end
end
return M
