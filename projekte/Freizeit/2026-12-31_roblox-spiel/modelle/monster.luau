-- Baut die Horrorfigur. Start: lune run modelle/monster
-- Vorne ist -Z, der Boden liegt bei Y = 0.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Instance, CFrame, Vector3, Color3, Enum =
	roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum

local FARBEN = {
	Schoko = { 74, 40, 22 },
	SchokoDunkel = { 38, 19, 11 },
	Haar = { 52, 30, 18 },
	Jacke = { 22, 25, 52 },
	Beige = { 176, 128, 84 },
	Weiss = { 225, 218, 210 },
	Zahn = { 232, 214, 170 },
	Schwarz = { 6, 4, 4 },
	Auge = { 255, 70, 20 },
	Metall = { 95, 95, 105 },
}

local modell = Instance.new("Model")
modell.Name = "SchokoMonster"
local vorschau = {}

type Angaben = { form: string?, material: string?, dreh: { number }?, name: string? }

local function teil(groesse: { number }, ort: { number }, farbe: string, angaben: Angaben?)
	local a: Angaben = angaben or {}
	local form, material, dreh = a.form or "Block", a.material or "SmoothPlastic", a.dreh or { 0, 0, 0 }
	local p = Instance.new("Part")
	p.Name = a.name or "Detail"
	p.Size = Vector3.new(groesse[1], groesse[2], groesse[3])
	p.CFrame = CFrame.new(ort[1], ort[2], ort[3])
		* CFrame.Angles(math.rad(dreh[1]), math.rad(dreh[2]), math.rad(dreh[3]))
	local f = FARBEN[farbe]
	p.Color = Color3.fromRGB(f[1], f[2], f[3])
	p.Material = Enum.Material[material]
	p.CanCollide = false
	p.Massless = true
	p.Anchored = false
	if form == "Kugel" then
		local netz = Instance.new("SpecialMesh")
		netz.MeshType = Enum.MeshType.Sphere
		netz.Parent = p
	end
	p.Parent = modell
	table.insert(vorschau, {
		groesse = groesse,
		ort = ort,
		dreh = dreh,
		farbe = f,
		form = form,
		material = material,
	})
	return p
end

-- Schweißt ein Detail an sein Körperteil.
local function an(haupt, p)
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = haupt, p
	w.C0 = haupt.CFrame:Inverse() * p.CFrame
	w.C1 = CFrame.new()
	w.Parent = p
	return p
end

-- Bewegliches Gelenk, damit die Figur später laufen kann.
local function gelenk(name: string, a, b, x: number, y: number, z: number)
	local m = Instance.new("Motor6D")
	m.Name = name
	m.Part0, m.Part1 = a, b
	m.C0 = a.CFrame:Inverse() * CFrame.new(x, y, z)
	m.C1 = b.CFrame:Inverse() * CFrame.new(x, y, z)
	m.Parent = a
end

local KUGEL = "Kugel"

-- Rumpf: Kapuzenjacke
local wurzel = teil({ 1.6, 1.8, 1 }, { 0, 2.6, 0 }, "Jacke", { name = "HumanoidRootPart" })
wurzel.Transparency = 1
wurzel.Massless = false
table.remove(vorschau)
local rumpf = teil({ 1.6, 1.8, 0.95 }, { 0, 2.6, 0 }, "Jacke", { name = "Torso", material = "Fabric" })
gelenk("RootJoint", wurzel, rumpf, 0, 2.6, 0)
an(rumpf, teil({ 1.68, 0.22, 1.03 }, { 0, 1.78, 0 }, "Jacke", { material = "Fabric" }))
an(rumpf, teil({ 0.07, 1.7, 0.05 }, { 0, 2.58, -0.49 }, "Metall", { material = "Metal" }))
an(rumpf, teil({ 0.13, 0.22, 0.06 }, { 0, 3.2, -0.53 }, "Metall", { material = "Metal" }))
an(rumpf, teil({ 1.5, 0.45, 1.25 }, { 0, 3.5, 0.08 }, "Beige", { form = KUGEL, material = "Fabric" }))
an(rumpf, teil({ 1.35, 1.0, 0.55 }, { 0, 3.15, 0.55 }, "Beige", { form = KUGEL, material = "Fabric" }))
for _, x in { -0.12, 0.12 } do
	an(rumpf, teil({ 0.07, 0.42, 0.05 }, { x, 1.52, -0.52 }, "Weiss", { dreh = { 0, 0, x * 60 } }))
end
-- Schokolade läuft über die Jacke
for _, d in { { -0.55, 3.1, 0.9 }, { -0.3, 3.25, 0.6 }, { 0.35, 3.15, 0.8 }, { 0.6, 3.25, 0.5 } } do
	an(rumpf, teil({ 0.17, d[3], 0.12 }, { d[1], d[2], -0.48 }, "SchokoDunkel", { form = KUGEL, material = "Glass" }))
end

-- Beine
for seite, name in { [-1] = "Left Leg", [1] = "Right Leg" } do
	local x = 0.42 * seite
	local bein = teil({ 0.66, 1.45, 0.72 }, { x, 1.0, 0 }, "Beige", { name = name, material = "Fabric" })
	gelenk(if seite == -1 then "Left Hip" else "Right Hip", rumpf, bein, x, 1.7, 0)
	an(bein, teil({ 0.72, 0.18, 0.78 }, { x, 0.36, 0 }, "Beige", { material = "Fabric" }))
	an(bein, teil({ 0.66, 0.36, 1.05 }, { x, 0.18, -0.15 }, "Weiss"))
	an(
		bein,
		teil({ 0.3, 0.5, 0.12 }, { x + 0.1 * seite, 0.95, -0.36 }, "SchokoDunkel", { form = KUGEL, material = "Glass" })
	)
end

-- Zu lange Arme mit Krallen
for seite, name in { [-1] = "Left Arm", [1] = "Right Arm" } do
	local x = 1.08 * seite
	local arm = teil({ 0.52, 2.0, 0.56 }, { x, 2.4, 0 }, "Jacke", { name = name, material = "Fabric" })
	gelenk(if seite == -1 then "Left Shoulder" else "Right Shoulder", rumpf, arm, x, 3.25, 0)
	an(arm, teil({ 0.05, 1.2, 0.24 }, { x + 0.27 * seite, 2.8, 0 }, "Beige", { material = "Fabric" }))
	an(arm, teil({ 0.05, 0.65, 0.24 }, { x + 0.27 * seite, 1.85, 0 }, "Weiss", { material = "Fabric" }))
	an(arm, teil({ 0.6, 0.2, 0.64 }, { x, 1.42, 0 }, "Jacke", { material = "Fabric" }))
	an(arm, teil({ 0.55, 0.6, 0.6 }, { x, 1.12, 0 }, "Schoko", { form = KUGEL, material = "Glass" }))
	for i = -1, 1 do
		an(
			arm,
			teil(
				{ 0.14, 0.85, 0.14 },
				{ x + i * 0.17, 0.68, -0.1 },
				"SchokoDunkel",
				{ form = KUGEL, material = "Glass", dreh = { 14, 0, i * 9 } }
			)
		)
	end
end

-- Kopf aus Schokolade: ein erfundenes Monstergesicht
local KY = 4.5
local kopf = teil({ 1.9, 1.95, 1.8 }, { 0, KY, 0 }, "Schoko", { name = "Head", form = KUGEL })
gelenk("Neck", rumpf, kopf, 0, 3.55, 0)

-- Tiefe der Kopfoberfläche an der Stelle (x, y)
local function vorne(x: number, y: number): number
	local rest = 1 - (x / 0.95) ^ 2 - ((y - KY) / 0.975) ^ 2
	return -0.9 * math.sqrt(math.max(rest, 0))
end

for seite, groesse in { [-1] = 0.6, [1] = 0.48 } do
	local x, y = 0.39 * seite, KY + 0.12
	local z = vorne(x, y)
	an(kopf, teil({ groesse, groesse * 1.15, 0.3 }, { x, y, z + 0.03 }, "Schwarz", { form = KUGEL }))
	local pupille = an(
		kopf,
		teil(
			{ groesse * 0.36, groesse * 0.36, 0.12 },
			{ x, y, z - 0.12 },
			"Auge",
			{ form = KUGEL, material = "Neon", name = "Auge" }
		)
	)
	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 70, 20)
	licht.Range = 7
	licht.Brightness = 1.5
	licht.Parent = pupille
	-- Schokolade tropft aus den Augen
	an(
		kopf,
		teil({ 0.13, 0.55, 0.1 }, { x, y - 0.42, vorne(x, y - 0.42) - 0.01 }, "SchokoDunkel", {
			form = KUGEL,
			material = "Glass",
		})
	)
	an(kopf, teil({ 0.22, 0.5, 0.36 }, { 0.95 * seite, KY, 0.05 }, "Schoko", { form = KUGEL }))
end

-- Breites Grinsen mit spitzen Zähnen
for i = -5, 5 do
	local x = i * 0.115
	local y = KY - 0.5 + 0.007 * i * i
	local z = vorne(x, y)
	an(kopf, teil({ 0.2, 0.4 - 0.022 * math.abs(i), 0.16 }, { x, y, z + 0.02 }, "Schwarz", { form = KUGEL }))
	local lang = if i % 2 == 0 then 0.26 else 0.18
	an(kopf, teil({ 0.085, lang, 0.08 }, { x, y + 0.09, z - 0.07 }, "Zahn", { form = KUGEL }))
	an(kopf, teil({ 0.085, lang * 0.8, 0.08 }, { x + 0.04, y - 0.11, z - 0.06 }, "Zahn", { form = KUGEL }))
end

-- Haare: glatt nach hinten, dann ein hoher Lockenzopf
an(kopf, teil({ 1.98, 1.35, 1.75 }, { 0, KY + 0.42, 0.2 }, "Haar", { form = KUGEL }))
for i = -3, 3 do
	an(
		kopf,
		teil(
			{ 0.3, 0.42 + 0.12 * (i % 2), 0.2 },
			{ i * 0.22, KY + 0.62 - 0.02 * i * i, vorne(i * 0.22, KY + 0.6) - 0.01 },
			"Haar",
			{ form = KUGEL }
		)
	)
end
an(kopf, teil({ 0.5, 0.5, 0.3 }, { 0, KY + 0.85, 0.85 }, "Schwarz", { form = KUGEL }))
for straehne = 1, 7 do
	local w = (straehne - 4) / 3
	for i = 0, 8 do
		local dicke = 0.42 - i * 0.022
		an(
			kopf,
			teil({ dicke, dicke, dicke }, {
				w * (0.2 + i * 0.045) + 0.1 * math.sin(i * 1.9 + straehne),
				KY + 0.95 - i * 0.24 + 0.12 * (1 - math.abs(w)),
				1.0 + 0.32 * math.sin(math.min(i, 5) / 5 * math.pi * 0.6) + 0.1 * math.cos(i * 1.9 + straehne),
			}, if (i + straehne) % 3 == 0 then "Schoko" else "Haar", { form = KUGEL })
		)
	end
end

local mensch = Instance.new("Humanoid")
mensch.RigType = Enum.HumanoidRigType.R15
mensch.HipHeight = 1.7 -- Unterkante der Wurzel bis zum Boden
mensch.WalkSpeed = 12
mensch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
mensch.Parent = modell
modell.PrimaryPart = wurzel

fs.writeFile("modelle/SchokoMonster.rbxmx", roblox.serializeModel({ modell }, true))
if not fs.isDir("vorschau") then
	fs.writeDir("vorschau")
end
fs.writeFile("vorschau/monster.json", serde.encode("json", vorschau))
print(`Monster gebaut: {#vorschau + 1} Teile`)
