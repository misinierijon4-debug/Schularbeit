local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V, C, E = r.Vector3.new, r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local function new(kind, name, parent)
	local a = r.Instance.new(kind)
	a.Name = name
	a.Parent = parent
	return a
end
local map = new("Model", "Fabrik")
local rust, iron, cream, wood, brown, green, black =
	rgb(142, 67, 42),
	rgb(68, 78, 75),
	rgb(201, 177, 133),
	rgb(81, 50, 34),
	rgb(70, 32, 17),
	rgb(53, 93, 83),
	rgb(30, 29, 28)
local room
local function part(name, x, y, z, w, h, d, color, mat, decor)
	local p = new("Part", name, room)
	p.Size = V(w, h, d)
	p.CFrame = C.new(x, y, z)
	p.Anchored = true
	p.Material = E.Material[mat or "Metal"]
	p.Color = color
	p.TopSurface = E.SurfaceType.Smooth
	p.BottomSurface = E.SurfaceType.Smooth
	if decor then
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
	end
	return p
end
local function mark(tag, x, z, y)
	local p = part(tag, x, y or 3, z, 0.3, 0.3, 0.3, cream, nil, true)
	p.Transparency = 1
	p:AddTag(tag)
	return p
end
local function sign(p, txt, face, lit)
	local gui = new("SurfaceGui", "Aufschrift", p)
	gui.Face = E.NormalId[face or "Back"]
	gui.CanvasSize = r.Vector2.new(600, math.floor(600 * p.Size.Y / (p.Size.Z > p.Size.X and p.Size.Z or p.Size.X)))
	gui.LightInfluence = lit and 0 or 0.85
	local l = new("TextLabel", "Text", gui)
	l.Size = r.UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.TextColor3 = cream
	l.TextScaled = true
	l.Text = txt
end
local function light(p, on)
	local l = new("PointLight", "Licht", p)
	l.Color = on and rgb(153, 219, 182) or rgb(255, 192, 123)
	l.Range = on and 20 or 28
	l.Brightness = on and 0.72 or 1.6
	l.Enabled = on
	if not on then
		l:AddTag("Lampe")
	end
end
local function pipe(x, y, z, len, rad, axis, color)
	local p = part("Rohr", x, y, z, len, rad, rad, color or rust, "CorrodedMetal", true)
	p.Shape = E.PartType.Cylinder
	p.CFrame *= C.Angles(0, axis == "z" and math.pi / 2 or 0, axis == "y" and math.pi / 2 or 0)
	return p
end
local function hall(name, x, z, w, h)
	room = new("Model", name, map)
	part("Boden", x, -0.5, z, w, 1, 50, rgb(93, 86, 74), "Concrete")
	part("Decke", x, h + 0.5, z, w, 1, 50, iron, "Concrete")
	for i = -1, 1 do
		local a = x + i * 15
		part("Träger", a, h - 0.4, z, 0.6, 0.8, 49, iron)
		for _, b in { -16, 0, 16 } do
			part("Flansch", a, h - 0.8, z + b, 1.2, 0.2, 2, rust)
		end
		for _, b in { -12, 12 } do
			part("Schirm", a, h - 1, z + b, 3, 0.35, 1, black)
			light(part("Röhre", a, h - 1.25, z + b, 2.7, 0.2, 0.6, cream, nil, true), false)
		end
	end
	for _, a in { -1, 1 } do
		pipe(x + a * (w / 2 - 3), h - 1.4, z, 49, 0.72, "z")
		for b = -20, 20, 8 do
			pipe(x + a * (w / 2 - 3), h - 1.4, z + b, 0.35, 1, "z", iron)
		end
	end
end
-- Wände werden an den Durchgängen geteilt. Die Zargen sitzen außerhalb der lichten Breite.
local function wall(x, z, w, h, side, door, label, closed, wide)
	local function block(n, a, y, l, t, d, c, m, offset, decor)
		return part(
			n,
			x + (side and (offset or 0) or a),
			y,
			z + (side and a or (offset or 0)),
			side and d or l,
			t,
			side and l or d,
			c,
			m,
			decor
		)
	end
	local function run(a, l)
		block("Mauer", a, h / 2, l, h, 1, rgb(108, 65, 50), "Brick")
		block("Sockel", a, 1.5, l, 3, 1.12, iron, "Concrete", 0, true)
		block("Bordüre", a, 3.15, l, 0.3, 1.16, cream, "Concrete", 0, true)
	end
	if not door then
		run(0, w)
		return
	end
	local width = wide and 14 or 8
	local len = (w - width) / 2
	for _, i in { -1, 1 } do
		run(i * (w - len) / 2, len)
		block("Zarge", i * (width / 2 + 0.25), 5, 0.5, 10, 1.4, rust)
	end
	block("Sturz", 0, (h + 10) / 2, width, h - 10, 1, iron)
	if closed then
		local gate = block("Verriegelt", 0, 5, width, 10, 0.8, wood, "WoodPlanks")
		if wide then
			gate:AddTag("Ausgang")
		end
		for _, y in { 2, 7 } do
			block("Riegel", 0, y, width, 0.55, 1, iron)
		end
	end
	for _, i in { -1, 1 } do
		local p = block(
			"Schild",
			0,
			closed and 5 or 10.95,
			7,
			1.4,
			0.2,
			closed and rust or green,
			closed and "Metal" or "Neon",
			i * 0.72,
			true
		)
		local destination = label
		if not closed then
			if side and z == 5 and i == 1 then
				destination = "00  /  EMPFANG"
			elseif side and z == -45 and i == -1 then
				destination = "03  /  UMKLEIDE"
			elseif not side and i == -1 then
				destination = x == 0 and "00  /  EMPFANG" or "02  /  STROM"
			end
		end
		sign(p, destination, side and (i == 1 and "Right" or "Left") or (i == 1 and "Back" or "Front"), not closed)
		if not closed then
			light(p, true)
		end
	end
end
local function locker(x, z)
	local p = part("Spind", x, 3.9, z, 4, 7.8, 3.6, green)
	p:AddTag("Versteck")
	part("Tür", x, 3.9, z + 1.84, 3.75, 7.45, 0.1, iron, nil, true)
	for j = 0, 3 do
		part("Lüftung", x, 6 + j * 0.25, z + 1.93, 2.4, 0.11, 0.1, black, nil, true)
	end
	part("Griff", x + 1.35, 3.8, z + 2, 0.22, 1, 0.26, cream, nil, true)
	sign(part("Nummer", x, 5, z + 1.94, 1.5, 0.7, 0.1, black, nil, true), tostring(math.abs(x + z * 3)))
end
local function leak(x, z)
	pipe(x, 5, z, 2, 1, "y")
	pipe(x, 2, z, 4, 0.35, "y", brown).Material = E.Material.SmoothPlastic
	for i = 0, 3 do
		pipe(x + i * 0.63, 0.035, z + math.sin(i), 0.06, 2.4 - i * 0.32, "y", brown).Material = E.Material.SmoothPlastic
	end
end
local function points(tag, pairs)
	for _, v in pairs do
		mark(tag, v[1], v[2], v[3])
	end
end
hall("Eingang", 0, 5, 60, 16)
wall(0, 30, 60, 16, false, true, "HAUPTTOR  •  ZU", true, true)
wall(-30, 5, 50, 16, true)
wall(0, -20, 60, 16, false, true, "01  /  PRODUKTION")
wall(30, 5, 50, 16, true, true, "02  /  STROM")
part("Empfang", -9, 1.65, 5, 18, 3.3, 3, wood, "WoodPlanks")
part("Tresen", -9, 3.5, 5, 19, 0.4, 3.5, cream, "Marble")
sign(part("Messing", -9, 2, 6.55, 12, 1.5, 0.1, black, nil, true), "KAKAO   /   WERK 13")
-- Alte Stechuhr und Kartenfächer
part("Brett", -28.95, 5, 0, 1, 7, 13, wood, "WoodPlanks")
for a = -2, 2 do
	for j = 1, 4 do
		if (a + j) % 4 ~= 0 then
			part("Stempelkarte", -28.35, 1.7 + j * 1.26, a * 2.25, 0.1, 1.15, 1.62, cream, "Fabric", true)
		end
		part("Fach", -28.25, 1.4 + j * 1.26, a * 2.25, 0.25, 0.57, 1.85, iron, nil, true)
	end
end
local dial = pipe(-28.84, 9.95, 0, 0.52, 3, "x", cream)
dial.Material = E.Material.Marble
for _, angle in { 0, 2.65 } do
	local hand = part("Zeiger", -28.54, 9.95, 0, 0.1, 1.2, 0.09, black, nil, true)
	hand.CFrame *= C.Angles(angle, 0, 0) * C.new(0, 0.6, 0)
end
sign(part("Wegweiser", -9, 9, 4.9, 13, 1.6, 0.35, green, "Neon", true), "NOTAUSGANG   ↘", "Back", true)
light(part("Notlicht", -9, 8, 5.2, 0.35, 0.35, 0.35, green, "Neon", true), true)
for _, x in { -15, -3 } do
	part("Kette", x, 12.9, 4.9, 0.11, 6.2, 0.11, iron, nil, true)
end
for i = 1, 4 do
	mark("SpielerStart", i * 5 - 12.5, 21)
	local x = i * 4 - 19
	local p = pipe(x, 4.1, 5, 2, 0.72, "z", black)
	p:AddTag("Taschenlampe")
end
for _, x in { 10, 19 } do
	local p = part("Plakat", x, 7, -19.4, 7, 9, 0.14, cream, "Fabric", true)
	sign(part("Druck", x, 8, -19.3, 6, 4, 0.1, wood, nil, true), "FEINSTE\nKAKAO 13")
	for i = 1, 5 do
		part("Riss", x + i - 3, 2.9, -19.28, 0.28, i * 0.23, 0.1, rust, nil, true)
	end
	p.CFrame *= C.Angles(0, 0, 0.055)
end
for _, x in { -20, 15 } do
	part("Stuhllehne", x, 0.18, 15, 3, 0.35, 3, wood, "Wood")
	part("Sitz", x, 1.5, 16.4, 3, 3, 0.3, wood, "Wood")
	for _, a in { -1, 1 } do
		for _, b in { 0.25, 2.7 } do
			part("Bein", x + a, b, 17.8, 0.25, 0.25, 2.6, iron)
		end
	end
end
points("SicherungPlatz", { { -21, -9, 1 }, { 21, 22, 1 } })
points("MonsterWeg", { { 0, -10 }, { 12, 5 }, { 0, 21 }, { -21, 5 } })
hall("Stromraum", 55, 5, 50, 12)
wall(55, 30, 50, 12, false)
wall(80, 5, 50, 12, true)
wall(55, -20, 50, 12, false, true, "03  /  UMKLEIDE")
for _, z in { -7, 17 } do
	part("Generator", 53, 2.7, z, 20, 5.4, 8, green)
	for i = 0, 8 do
		part("Kühlrippe", 45 + 2 * i, 3, z, 1, 5.5, 8.25, iron, nil, true)
	end
	pipe(53, 6.6, z, 19, 1.7, "x")
	for _, x in { 46, 60 } do
		pipe(x, 8.8, z, 4.8, 0.9, "y")
	end
end
local box = part("Schaltfeld", 78.5, 4.5, 5, 2, 8, 10, iron)
box:AddTag("Sicherungskasten")
sign(part("Warnung", 77.44, 7, 5, 0.1, 1.5, 9, black, nil, true), "⚡  HAUPTSTROM", "Left")
for i = 1, 3 do
	part("Sockel" .. i, 76.98, 4, 5 + (i - 2) * 2.5, 1, 3, 1.4, black, nil, true)
end
for _, x in { 35, 39 } do
	locker(x, 17)
end
-- Platz vor den Schränken frei halten
points("SicherungPlatz", { { 70, -12, 1 }, { 38, 12, 1 } })
points("MonsterWeg", { { 37, 5 }, { 69, 5 }, { 55, 5 }, { 55, -15 } })
hall("Umkleide", 55, -45, 50, 12)
wall(80, -45, 50, 12, true)
wall(55, -70, 50, 12, false, true, "LAGER  /  GESPERRT", true)
wall(30, -45, 50, 16, true, true, "01  /  BAND")
for _, z in { -65, -52, -36 } do
	for _, x in { 42, 46 } do
		locker(x, z)
	end
	part("Bank", 62, 1.65, z, 10, 0.45, 2, wood, "WoodPlanks")
	for _, x in { 58, 66 } do
		part("Fuß", x, 0.72, z, 0.6, 1.44, 1.5, iron)
	end
end
for i = 0, 4 do
	for j = 0, 5 do
		part("Fliese", 79.4, 1 + 2 * i, -67 + 2 * j, 0.15, 1.94, 1.94, cream, "Marble", true)
	end
end
pipe(77, 8, -61, 5, 0.4, "x")
pipe(74.7, 7.65, -61, 0.4, 1.4, "y", iron)
local drop = pipe(74.7, 7, -61, 0.35, 0.19, "y", rgb(162, 206, 201))
drop:AddTag("Tropfen")
for i = 0, 4 do
	local p = part("Sprung", 79.29, 2 + i * 0.62, -65 + i * 0.22, 0.05, 0.8, 0.08, black, nil, true)
	p.CFrame *= C.Angles(i % 2 == 0 and 0.75 or -0.22, 0, 0)
end
points("SicherungPlatz", { { 36, -60, 1 }, { 71, -56, 1 }, { 66, -26, 1 } })
points("MonsterWeg", { { 36, -45 }, { 54, -45 }, { 55, -26 }, { 71, -45 } })
hall("Fließband", 0, -45, 60, 16)
wall(0, -70, 60, 16, false, true, "KESSEL 13  /  ZU", true)
wall(-30, -45, 50, 16, true, true, "FORMEN  /  ZU", true)
mark("MonsterStart", 0, -64)
for _, z in { -56, -34 } do
	for _, x in { -16, -6, 6, 16 } do
		part("Bock", x, 1.55, z, 1.4, 3.1, 5, iron)
		part("Hydraulik", x, 12, z, 1, 7, 1, rust)
		pipe(x, 8.4, z, 3, 0.8, "z", iron)
		for _, i in { -1, 1 } do
			local claw = part("Greifer", x, 7.2, z + i * 1.12, 0.48, 2.6, 0.45, cream)
			claw.CFrame *= C.Angles(-i * 0.27, 0, 0)
		end
	end
	local belt = part("Transport", 0, 3.5, z, 38, 0.8, 6, black, "DiamondPlate")
	belt:AddTag("Band")
	for i = -18, 18, 3 do
		pipe(i, 3.35, z, 6.45, 0.85, "z", iron)
	end
	for _, i in { -1, 1 } do
		part("Schiene", 0, 3.7, z + i * 3.3, 38, 0.4, 0.18, rust)
	end
	for x = -16, 16, 8 do
		local bar = part("Tafel", x, 4.14, z, 3.8, 0.45, 2.5, brown, "SmoothPlastic", true)
		bar:AddTag("Tafel")
	end
end
for _, z in { -65, -37 } do
	for _, x in { -26, 25 } do
		locker(x, z)
	end
end
-- Rohrleitungen speisen die beiden Lecks von oben.
for _, pos in { { -24, -29 }, { 15, -67 } } do
	pipe(pos[1], 10.9, pos[2], 9.8, 0.98, "y")
	for _, y in { 6, 11, 15 } do
		pipe(pos[1], y, pos[2], 0.2, 1.4, "y", iron)
	end
end
leak(-24, -29)
leak(15, -67)
for i = 0, 4 do
	part(
		"Finger",
		-29.44,
		4.5 + math.sin(i * 0.8) * 0.32,
		-49 + i * 0.25,
		0.04,
		0.75,
		0.17,
		brown,
		"SmoothPlastic",
		true
	)
end
part("Hand", -29.44, 3.85, -48.5, 0.04, 0.95, 1.15, brown, "SmoothPlastic", true)
points("SicherungPlatz", { { -24, -49, 1 }, { 20, -25, 1 } })
points("MonsterWeg", { { 0, -46 }, { 24, -46 }, { -23, -46 }, { 0, -26 }, { 0, -64 } })
for _, z in { -56, -34 } do
	for _, x in { -16, -6, 6, 16 } do
		part("Aufhängung", x, 13.75, z, 1.45, 4.5, 1.45, iron)
	end
end
fs.writeFile("karte/Fabrik.rbxm", r.serializeModel({ map }))

-- Provisorisches Rig, austauschbar über den Pfad in default.project.json.
room = new("Model", "ChocoAlan")
local root = part("HumanoidRootPart", 0, 2.75, 0, 2, 2, 1, brown)
root.Transparency = 1
root.Anchored = false
room.PrimaryPart = root
local hum = new("Humanoid", "Humanoid", room)
hum.RigType = E.HumanoidRigType.R15
hum.RequiresNeck = false
hum.HipHeight = 1.75
hum.DisplayDistanceType = E.HumanoidDisplayDistanceType.None
local function limb(n, x, y, z, w, h, d, c, parent)
	local p = part(n, x, y, z, w, h, d, c, "SmoothPlastic", true)
	p.Anchored = false
	p.Massless = true
	local joint = new("Motor6D", n .. "Joint", parent or root)
	joint.Part0 = parent or root
	joint.Part1 = p
	joint.C0 = joint.Part0.CFrame:ToObjectSpace(p.CFrame)
	return p
end
local torso = limb("Torso", 0, 2.85, 0, 1.7, 2.1, 1, rgb(27, 35, 49))
local head = limb("Head", 0, 4.7, 0, 1.6, 1.6, 1.5, brown, torso)
head.CanCollide = true
torso.CanCollide = true
for _, i in { -1, 1 } do
	limb("Auge" .. i, i * 0.35, 4.8, -0.76, 0.22, 0.22, 0.09, cream, head).Material = E.Material.Neon
	limb("Arm" .. i, i * 1.08, 2.25, 0, 0.45, 3, 0.6, brown, torso)
	limb("Bein" .. i, i * 0.46, 0.9, 0, 0.7, 1.8, 0.85, brown, torso)
end
fs.writeFile("karte/Platzhalter.rbxm", r.serializeModel({ room }))
