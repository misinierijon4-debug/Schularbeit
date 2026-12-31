-- Baut die Horrorfigur Choco-Alan. Start: lune run modelle/choco-alan
-- Vorne ist -Z, der Boden liegt bei Y = 0. Erfundenes Monstergesicht, kein Foto als Vorlage.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Instance, CFrame, Vector3, Color3, Enum =
	roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum

local FARBEN = {
	Weissschoko = { 214, 188, 152 },
	Schatten = { 150, 112, 82 },
	Schoko = { 48, 23, 12 },
	Haar = { 62, 38, 25 },
	HaarHell = { 98, 62, 40 },
	Jacke = { 24, 28, 58 },
	Beige = { 178, 131, 88 },
	Weiss = { 214, 206, 198 },
	Zahn = { 226, 205, 150 },
	Schwarz = { 5, 3, 3 },
	Auge = { 255, 45, 10 },
	Metall = { 120, 120, 130 },
}

type Angaben = { block: boolean?, glanz: boolean?, neon: boolean?, unsichtbar: boolean?, name: string? }

local modell = Instance.new("Model")
modell.Name = "ChocoAlan"
local vorschau = {}
local koerperteil: any = nil -- daran werden neue Details geschweißt
local drehung = CFrame.new() -- dreht eine ganze Gruppe (z. B. den schiefen Kopf)

local function teil(x: number, y: number, z: number, ort: any, farbe: string, angaben: Angaben?)
	local a: Angaben = angaben or {}
	local p = Instance.new("Part")
	p.Name = a.name or "Detail"
	p.Size = Vector3.new(x, y, z)
	p.CFrame = drehung * ort
	local f = FARBEN[farbe]
	p.Color = Color3.fromRGB(f[1], f[2], f[3])
	p.Material = if a.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Reflectance = if a.glanz then 0.12 else 0
	p.Transparency = if a.unsichtbar then 1 else 0
	p.CanCollide = false
	p.Massless = true
	if not a.block then
		local netz = Instance.new("SpecialMesh")
		netz.MeshType = Enum.MeshType.Sphere
		netz.Parent = p
	end
	p.Parent = modell
	if a.name == nil and koerperteil then
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = koerperteil, p
		w.C0 = koerperteil.CFrame:Inverse() * p.CFrame
		w.Parent = p
	end
	if not a.unsichtbar then
		table.insert(vorschau, {
			groesse = { x, y, z },
			cf = { p.CFrame:GetComponents() },
			farbe = f,
			block = a.block or false,
			glanz = a.glanz or false,
			neon = a.neon or false,
		})
	end
	return p
end

local function bei(x: number, y: number, z: number, rx: number?, ry: number?, rz: number?)
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

-- Unsichtbarer Kern eines Körperteils mit beweglichem Gelenk
local function kern(name: string, groesse: { number }, ort: any, eltern: any, gelenkName: string?, gelenk: any)
	local p = teil(groesse[1], groesse[2], groesse[3], ort, "Schoko", { block = true, unsichtbar = true, name = name })
	if eltern then
		local m = Instance.new("Motor6D")
		m.Name = gelenkName or name
		m.Part0, m.Part1 = eltern, p
		m.C0 = eltern.CFrame:Inverse() * gelenk
		m.C1 = p.CFrame:Inverse() * gelenk
		m.Parent = eltern
	end
	return p
end

-- Weicher Schlauch: Kugeln entlang einer Linie. Punkte sind { x, y, z, Dicke }.
local function schlauch(punkte: { { number } }, schritte: number, farbe: string, angaben: Angaben?)
	for i = 1, #punkte - 1 do
		local a, b = punkte[i], punkte[i + 1]
		for s = 0, schritte do
			local t = s / schritte
			local d = a[4] + (b[4] - a[4]) * t
			teil(
				d,
				d,
				d,
				bei(a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t),
				farbe,
				angaben
			)
		end
	end
end

local wurzel = kern("HumanoidRootPart", { 1.6, 1.8, 1 }, bei(0, 2.5, 0), nil, nil, nil)
wurzel.Massless = false

---------------------------------------------------------------- Rumpf: Jacke
local rumpf = kern("Torso", { 1.4, 1.7, 0.9 }, bei(0, 2.5, 0), wurzel, "RootJoint", bei(0, 2.5, 0))
koerperteil = rumpf
teil(1.6, 1.15, 1.0, bei(0, 2.95, 0.05), "Jacke")
teil(1.55, 1.5, 1.05, bei(0, 2.4, 0), "Jacke")
teil(1.5, 0.95, 1.05, bei(0, 1.9, 0), "Jacke")
teil(1.42, 0.42, 1.02, bei(0, 1.62, 0), "Jacke")
teil(1.2, 0.6, 0.85, bei(0, 1.45, 0), "Beige")
-- Reißverschluss folgt der Rundung
for i = 0, 11 do
	local y = 1.62 + i * 0.13
	local z = -0.49 - 0.05 * math.sin((y - 1.5) / 1.7 * math.pi)
	teil(0.055, 0.1, 0.07, bei(0, y, z), "Metall", { block = true })
end
teil(0.09, 0.2, 0.05, bei(0.02, 2.98, -0.57, 8), "Metall", { block = true })
-- Kapuze: Kragen und spitzer Sack hinten
for i = 0, 14 do
	local w = math.rad(-65 + i * (310 / 14))
	teil(0.36, 0.34, 0.36, bei(math.cos(w) * 0.5, 3.42 + 0.06 * math.sin(w), 0.06 + math.sin(w) * 0.42), "Beige")
end
teil(1.3, 0.75, 0.5, bei(0, 3.2, 0.52, -12), "Beige")
teil(0.9, 0.75, 0.42, bei(0, 2.92, 0.56, -8), "Beige")
teil(0.42, 0.6, 0.32, bei(0, 2.66, 0.55), "Beige")
-- Kordeln
schlauch({ { -0.09, 1.6, -0.52, 0.07 }, { -0.15, 1.15, -0.5, 0.06 } }, 6, "Weiss")
schlauch({ { 0.09, 1.6, -0.52, 0.07 }, { 0.12, 1.25, -0.52, 0.06 } }, 6, "Weiss")
-- Dunkle Schokolade tropft auf die Jacke
for _, d in { { -0.42, 3.15, 0.75 }, { -0.27, 3.2, 0.45 }, { 0.2, 3.2, 0.55 }, { 0.36, 3.05, 1.0 }, { 0.5, 3.15, 0.5 } } do
	local y = d[2] - d[3] / 2
	teil(0.13, d[3], 0.12, bei(d[1], y, -0.5 + 0.18 * d[1] * d[1], -6), "Schoko", { glanz = true })
	teil(0.17, 0.2, 0.15, bei(d[1], y - d[3] / 2 + 0.07, -0.55 + 0.18 * d[1] * d[1]), "Schoko", { glanz = true })
end

---------------------------------------------------------------- Beine
for seite, name in { [-1] = "Left Leg", [1] = "Right Leg" } do
	local x = 0.36 * seite
	koerperteil = nil
	local gelenkName = if seite == -1 then "Left Hip" else "Right Hip"
	koerperteil = kern(name, { 0.6, 1.4, 0.6 }, bei(x, 0.8, 0), rumpf, gelenkName, bei(x, 1.5, 0))
	schlauch({ { x, 1.42, 0, 0.7 }, { x, 0.8, -0.04, 0.6 }, { x * 1.08, 0.34, 0, 0.46 } }, 5, "Beige")
	teil(0.44, 0.3, 0.86, bei(x * 1.1, 0.17, -0.16, 0, -8 * seite), "Weiss")
	teil(0.42, 0.1, 0.84, bei(x * 1.1, 0.05, -0.16, 0, -8 * seite), "Schatten")
	teil(0.2, 0.45, 0.1, bei(x + 0.06, 0.85, -0.33), "Schoko", { glanz = true })
end

---------------------------------------------------------------- Arme: zu lang, mit Krallen
for seite, name in { [-1] = "Left Arm", [1] = "Right Arm" } do
	local s = seite
	koerperteil = nil
	local gelenkName = if s == -1 then "Left Shoulder" else "Right Shoulder"
	koerperteil = kern(name, { 0.5, 2.2, 0.5 }, bei(1.0 * s, 2.2, 0), rumpf, gelenkName, bei(0.72 * s, 3.15, 0.05))
	local hoch = if s == 1 then 0.35 else 0 -- eine Hand greift schon nach dir
	local arm = {
		{ 0.7 * s, 3.12, 0.05, 0.56 },
		{ 1.1 * s, 2.2, 0.28, 0.46 },
		{ 1.12 * s, 1.35 + hoch, -0.42 - hoch, 0.4 },
	}
	schlauch(arm, 7, "Jacke")
	-- Streifen am Ärmel: erst beige, dann weiß
	for i = 1, 2 do
		local a, b = arm[i], arm[i + 1]
		for k = 0, 8 do
			local t = k / 8
			local d = a[4] + (b[4] - a[4]) * t
			teil(
				0.1,
				0.2,
				0.24,
				bei(
					a[1] + (b[1] - a[1]) * t + s * (d / 2 - 0.03),
					a[2] + (b[2] - a[2]) * t + 0.03,
					a[3] + (b[3] - a[3]) * t
				),
				if i == 1 then "Beige" else "Weiss"
			)
		end
	end
	local hy, hz = arm[3][2], arm[3][3]
	teil(0.44, 0.3, 0.44, bei(1.12 * s, hy, hz, 35), "Jacke")
	teil(0.36, 0.44, 0.3, bei(1.12 * s, hy - 0.24, hz - 0.16, 25), "Weissschoko")
	for i = -1.5, 1.5 do
		local fx = 1.12 * s + i * 0.1
		schlauch({
			{ fx, hy - 0.38, hz - 0.22, 0.12 },
			{ fx + i * 0.07, hy - 0.66, hz - 0.42, 0.095 },
			{ fx + i * 0.08, hy - 1.0, hz - 0.38, 0.03 },
		}, 5, "Schoko", { glanz = true })
	end
end

---------------------------------------------------------------- Kopf
local KY, RX, RY, RZ = 4.32, 0.8, 0.88, 0.78
local hals = bei(0, 3.5, 0)
drehung = hals * CFrame.Angles(math.rad(-4), 0, math.rad(13)) * hals:Inverse()
koerperteil = nil
local kopf = kern("Head", { 1.5, 1.7, 1.5 }, bei(0, KY, 0), rumpf, "Neck", hals)
koerperteil = kopf
teil(0.5, 0.6, 0.5, bei(0, 3.55, 0.02), "Weissschoko")
teil(RX * 2, RY * 2, RZ * 2, bei(0, KY, 0), "Weissschoko")
teil(1.25, 0.95, 1.2, bei(0, KY - 0.42, -0.04), "Weissschoko")

-- Punkt auf dem Gesicht, nach außen gerichtet. `raus` schiebt ihn vor die Haut.
local function gesicht(x: number, y: number, raus: number, roll: number?)
	local v = y - KY
	local z = -RZ * math.sqrt(math.max(0.02, 1 - (x / RX) ^ 2 - (v / RY) ^ 2))
	local n = Vector3.new(x / RX ^ 2, v / RY ^ 2, z / RZ ^ 2).Unit
	local p = Vector3.new(x, y, z) + n * raus
	return CFrame.new(p, p + n) * CFrame.Angles(0, 0, math.rad(roll or 0))
end

for s, gross in { [-1] = 1.18, [1] = 1 } do
	local x, y = 0.3 * s, KY + 0.06
	teil(0.46 * gross, 0.5 * gross, 0.12, gesicht(x, y, -0.01), "Schatten")
	teil(0.35 * gross, 0.4 * gross, 0.14, gesicht(x, y, 0.01), "Schwarz")
	local pupille = teil(0.1, 0.1, 0.06, gesicht(x, y, 0.085), "Auge", { neon = true })
	local licht = Instance.new("PointLight")
	licht.Color = Color3.fromRGB(255, 60, 15)
	licht.Range = 6
	licht.Brightness = 1.2
	licht.Parent = pupille
	-- schwarze Tränen
	for i = 0, 6 do
		teil(
			0.075 - i * 0.006,
			0.13,
			0.04,
			gesicht(x + 0.015 * s * i, y - 0.2 - i * 0.075, 0),
			"Schoko",
			{ glanz = true }
		)
	end
	-- Augenbraue, innen hochgezogen
	for i = 0, 4 do
		teil(0.11, 0.05, 0.05, gesicht(s * (0.17 + i * 0.075), KY + 0.41 - i * 0.022, 0.01), "Haar")
	end
	-- Ohr
	teil(0.16, 0.42, 0.3, bei(0.8 * s, KY - 0.02, 0.06, 0, 0, -6 * s), "Weissschoko")
	teil(0.1, 0.26, 0.16, bei(0.85 * s, KY, 0.03, 0, 0, -6 * s), "Schatten")
end
teil(0.17, 0.15, 0.16, gesicht(0, KY - 0.15, 0.03), "Weissschoko")
teil(0.13, 0.2, 0.12, gesicht(0, KY - 0.06, 0.02), "Weissschoko")

-- Aufgerissenes Grinsen
local function mund(x: number): number
	return KY - 0.52 + 0.62 * x * x
end
for i = -14, 14 do
	local x = i * 0.038
	local hoehe = 0.28 * math.sqrt(1 - (i / 15) ^ 2) + 0.03
	teil(0.1, hoehe, 0.1, gesicht(x, mund(x), 0.035), "Schwarz")
end
for i = -6, 6 do
	local x = i * 0.074
	local h = 0.28 * math.sqrt(1 - (i * 2 / 15) ^ 2)
	local lang = h * (if i % 2 == 0 then 0.62 else 0.46)
	teil(0.062, lang, 0.05, gesicht(x, mund(x) + h * 0.5 - lang * 0.42, 0.085), "Zahn")
	if i < 6 then
		local x2 = x + 0.037
		teil(0.055, lang * 0.8, 0.05, gesicht(x2, mund(x2) - h * 0.5 + lang * 0.34, 0.085), "Zahn")
	end
end

-- Risse in der weißen Schokolade
local RISSE = {
	{ { 0.62, 0.32 }, { 0.52, 0.24 }, { 0.55, 0.12 }, { 0.46, 0.02 } },
	{ { 0.05, 0.62 }, { 0.12, 0.5 }, { 0.06, 0.4 }, { 0.1, 0.28 } },
	{ { -0.6, -0.1 }, { -0.5, -0.2 }, { -0.56, -0.3 } },
	{ { 0.52, 0.24 }, { 0.4, 0.3 } },
}
for _, riss in RISSE do
	for i = 1, #riss - 1 do
		local a, b = riss[i], riss[i + 1]
		for t = 0, 1, 0.2 do
			teil(0.032, 0.045, 0.03, gesicht(a[1] + (b[1] - a[1]) * t, KY + a[2] + (b[2] - a[2]) * t, 0.0), "Schwarz")
		end
	end
end

---------------------------------------------------------------- Haare
teil(1.66, 1.3, 1.5, bei(0, KY + 0.2, 0.17), "Haar") -- kurze Seiten
teil(1.56, 1.1, 1.5, bei(0, KY + 0.45, 0.08), "Haar") -- nach hinten gekämmt
for i = -9, 9 do -- kurzer, gerader Pony
	local x = i * 0.058
	local y = KY + 0.62 - 0.16 * x * x
	teil(0.085, 0.24 + 0.03 * (i % 3), 0.07, gesicht(x, y, 0.015, i * 1.2), if i % 4 == 0 then "HaarHell" else "Haar")
end
-- geschmolzene Schokolade läuft aus dem Haar
for _, d in { { -0.5, 0.42 }, { -0.42, 0.22 }, { 0.47, 0.3 }, { 0.2, 0.2 } } do
	for i = 0, 5 do
		local y = KY + 0.56 - i * d[2] / 5
		local dick = if i == 5 then 0.11 else 0.075
		teil(dick, 0.13, 0.06, gesicht(d[1], y, 0.02), "Schoko", { glanz = true })
	end
end

-- Hoher Zopf aus Korkenzieherlocken, fällt über seine linke Schulter
teil(0.34, 0.3, 0.34, bei(-0.12, KY + 0.86, 0.5, -30), "Schwarz")
teil(0.62, 0.5, 0.6, bei(-0.18, KY + 1.0, 0.68), "Haar")
teil(0.75, 1.1, 0.6, bei(-0.38, KY + 0.5, 0.92, 0, 0, -8), "Haar")
for k = 1, 13 do
	local w = k / 13 * 2 * math.pi
	local rx, rz = math.cos(w), math.sin(w)
	local laenge = 1.45 + 0.35 * math.sin(k * 2.3)
	for i = 0, 15 do
		local t = i / 15
		local weit = 0.18 + 0.3 * math.sin(math.min(t * 1.6, 1) * math.pi / 2)
		local dreh = i * 1.05 + k
		local locke = 0.035 + 0.06 * t
		local d = 0.17 - 0.07 * t
		teil(
			d,
			d,
			d,
			bei(
				-0.2 - 0.38 * t + rx * weit + math.cos(dreh) * locke,
				KY + 1.12 - laenge * t ^ 1.25,
				0.7 + 0.28 * math.sin(t * math.pi) + rz * weit * 0.75 + math.sin(dreh) * locke
			),
			if k % 3 == 0 then "HaarHell" else "Haar"
		)
	end
end

local mensch = Instance.new("Humanoid")
mensch.RigType = Enum.HumanoidRigType.R15
mensch.HipHeight = 1.6 -- Unterkante der Wurzel bis zum Boden
mensch.WalkSpeed = 12
mensch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
mensch.Parent = modell
modell.PrimaryPart = wurzel

fs.writeFile("modelle/ChocoAlan.rbxm", roblox.serializeModel({ modell }))
if not fs.isDir("vorschau") then
	fs.writeDir("vorschau")
end
fs.writeFile("vorschau/choco-alan.json", serde.encode("json", vorschau))
print(`Choco-Alan gebaut: {#modell:GetChildren() - 1} Teile`)
