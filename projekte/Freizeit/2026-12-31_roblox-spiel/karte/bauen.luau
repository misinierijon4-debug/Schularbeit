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
	if room.Name == "Kühlraum" and not on then
		l.Color = rgb(115, 197, 255)
	end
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
local function hall(name, x, z, w, h, depth)
	depth = depth or 50
	room = new("Model", name, map)
	local floor = part("Boden", x, -0.5, z, w, 1, depth, rgb(93, 86, 74), "Concrete")
	floor:AddTag("Raum")
	floor:SetAttribute(
		"Klima",
		if name == "Kühlraum"
			then "Kalt"
			elseif name == "Kesselhalle" then "Warm"
			elseif name == "Fließband" then "Band"
			else "Normal"
	)
	part("Decke", x, h + 0.5, z, w, 1, depth, iron, "Concrete")
	for i = -1, 1 do
		local a = x + i * 15
		part("Träger", a, h - 0.4, z, 0.6, 0.8, depth - 1, iron)
		for _, b in { -16, 0, 16 } do
			part("Flansch", a, h - 0.8, z + b, 1.2, 0.2, 2, rust)
		end
		for _, b in { -12, 12 } do
			part("Schirm", a, h - 1, z + b, 3, 0.35, 1, black)
			light(part("Röhre", a, h - 1.25, z + b, 2.7, 0.2, 0.6, cream, nil, true), false)
		end
	end
	for _, a in { -1, 1 } do
		pipe(x + a * (w / 2 - 3), h - 1.4, z, depth - 1, 0.72, "z")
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
			block("Riegel", 0, y, width, 0.55, 1, iron):AddTag("TorTeil")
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
		if closed then
			p:AddTag("TorTeil")
		end
		local destination = label
		if not closed then
			if z == -105 then
				if x < 0 and i == 1 then
					destination = "05  /  KÜHLRAUM"
				elseif x > 0 and i == 1 then
					destination = "06  /  KESSEL 13"
				end
			elseif z == -70 then
				if i == -1 then
					destination = x == 0 and "01  /  BAND" or (x > 0 and "03  /  UMKLEIDE" or "04  /  FORMEN")
				end
			elseif x == -30 and z == -45 then
				if i == -1 then
					destination = "01  /  BAND"
				end
			elseif side and z == 5 and i == 1 then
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
			local alarm = new("PointLight", "Alarm", p)
			alarm.Enabled = false
			alarm.Color = rgb(255, 53, 17)
			alarm.Range = 18
			alarm.Brightness = 3
			alarm:AddTag("Alarm")
		end
	end
end
local function locker(x, z)
	local p = part("Spind", x, 3.9, z, 4, 7.8, 3.6, green)
	p:AddTag("Versteck")
	local oldRoom = room
	room = new("Model", "Türblatt", p)
	local door = part("Tür", x, 3.9, z + 1.84, 3.75, 7.45, 0.1, iron, nil, true)
	room.PrimaryPart = door
	room:AddTag("Spindtuer")
	for j = 0, 3 do
		part("Lüftung", x, 6 + j * 0.25, z + 1.93, 2.4, 0.11, 0.1, black, nil, true)
	end
	part("Griff", x + 1.35, 3.8, z + 2, 0.22, 1, 0.26, cream, nil, true)
	sign(part("Nummer", x, 5, z + 1.94, 1.5, 0.7, 0.1, black, nil, true), tostring(math.abs(x + z * 3)))
	room = oldRoom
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
part("Vorplatz", 0, -0.5, 39, 20, 1, 18, iron, "Cobblestone")
for _, x in { -10, 10 } do
	part("Zaun", x, 6, 39, 1, 12, 18, iron, "Brick")
end
part("Zaun", 0, 6, 48, 20, 12, 1, iron, "Brick")
mark("Flucht", 0, 36)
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
	-- Ohne echten Startpunkt setzt Roblox die Spieler hoch über der Fabrik ab
	local spawn = new("SpawnLocation", "Startpunkt", room)
	spawn.Size = r.Vector3.new(4, 0.2, 4)
	spawn.CFrame = C.new(i * 5 - 12.5, 0.1, 21)
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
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
wall(55, -70, 50, 12, false, true, "07  /  LAGER")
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
wall(0, -70, 60, 40, false, true, "06  /  KESSEL 13")
wall(-30, -45, 50, 16, true, true, "04  /  FORMEN")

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
local function supplies(name, locations)
	for _, v in locations do
		mark("ZutatPlatz", v[1], v[2], 1.2):SetAttribute("Zutat", name)
	end
end
local function stain(x, z)
	for j = 0, 4 do
		local trace = part(
			"Schleifspur",
			x + j * 0.2,
			0.025,
			z + j * 0.38,
			0.08,
			0.045,
			3 - j * 0.43,
			rgb(83, 24, 19),
			"SmoothPlastic",
			true
		)
		trace:AddTag("Blut")
	end
end
hall("Formenraum", -55, -45, 50, 12)
wall(-55, -20, 50, 12, false)
wall(-80, -45, 50, 12, true)
wall(-55, -70, 50, 12, false, true, "05  /  KÜHLRAUM")
for _, z in { -57, -33 } do
	for _, x in { -65, -45 } do
		part("Gusstisch", x, 3, z, 12, 0.55, 5, iron, "DiamondPlate")
		for _, i in { -5, 5 } do
			part("Stütze", x + i, 1.4, z, 0.6, 2.8, 4, rust)
		end
		for a = -4, 4, 4 do
			part("Form", x + a, 3.42, z, 3.6, 0.3, 4.3, cream, nil, true)
			for b = -1, 1 do
				part("Mulde", x + a, 3.59, z + b * 1.3, 3, 0.09, 1, brown, "SmoothPlastic", true)
			end
		end
	end
end
part("Presse", -75, 1.65, -45, 7, 3.3, 10, green)
part("Presskopf", -75, 9, -45, 7, 3, 10, green)
for _, z in { -49, -41 } do
	pipe(-76, 5.4, z, 4.4, 1, "y", iron)
end
pipe(-75, 6.6, -45, 2, 2.8, "y", iron)
sign(part("Schild", -71.42, 9, -45, 0.14, 1.8, 9, black, nil, true), "04  /  PRESSE", "Right")
local key = part("Schlüssel", -72.7, 4.1, -45, 0.45, 0.42, 4, cream, "Metal", true)
key:AddTag("Schluessel")
key.Color = rgb(255, 178, 19)
for _, v in { { -46.8, 1.5, 1.4 }, { -43.2, 1, 0.44 }, { -44, 0.87, 0.32 } } do
	part("Bart", -72.7, 4.1 + v[2] / 2 - 0.2, v[1], 0.45, v[2], v[3], rgb(255, 178, 19), nil, true):AddTag("Gold")
end
locker(-35, -65)
supplies("Zucker", { { -74, -62 }, { -55, -28 }, { -37, -39 } })
points("MonsterWeg", { { -39, -45 }, { -55, -45 }, { -65, -45 }, { -55, -62 } })
stain(-67, -42)
hall("Kühlraum", -55, -105, 50, 12, 70)
wall(-55, -140, 50, 12, false)
wall(-80, -105, 70, 12, true)
wall(-30, -105, 70, 40, true, true, "06  /  KESSEL 13")

for _, x in { -70, -43 } do
	for _, z in { -129, -114, -96, -81 } do
		part("Podest", x, 0.5, z, 5, 1, 5, iron, "Marble")
		part("Mantel", x, 4, z, 2.4, 2.6, 1.4, brown, "SmoothPlastic")
		for _, i in { -1, 1 } do
			part("Bein", x + i * 0.67, 1.9, z, 0.94, 1.8, 1.1, brown, "SmoothPlastic")
			local arm = part("Arm", x + i * 1.6, 4, z + 0.35, 0.8, 2.6, 0.9, brown, "SmoothPlastic", true)
			arm.CFrame *= C.Angles(-0.32, 0, 0)
		end
		local head = part("Kopf", x, 6.25, z, 1.9, 1.9, 1.9, brown, "SmoothPlastic")
		head:AddTag("Statue")
		for _, i in { -1, 1 } do
			part("Lid", x + i * 0.4, 6.49, z + 1, 0.46, 0.12, 0.12, black, nil, true).Parent = head
		end
	end
end
for _, x in { -68, -43 } do
	local mist = new("Smoke", "Kaltluft", part("Bodendüse", x, 0.25, -135, 6, 0.5, 1, iron))
	mist:AddTag("Kaltluft")
	mist.Color = rgb(164, 199, 228)
	mist.Opacity = 0.32
	mist.RiseVelocity = 1
	mist.Size = 12
	part("Verdampfer", x, 8, -138, 13, 5, 3, iron, "DiamondPlate")
	for i = -5, 5 do
		part("Lamelle", x + i, 8, -136.42, 0.28, 4, 0.22, black, nil, true)
	end
end
supplies("Milch", { { -75, -105 }, { -53, -133 }, { -36, -87 } })
points("MonsterWeg", { { -56, -79 }, { -55, -105 }, { -55, -130 }, { -36, -105 } })
hall("Lager", 55, -105, 50, 20, 70)
wall(55, -140, 50, 20, false)
wall(80, -105, 70, 20, true)
wall(30, -105, 70, 40, true, true, "07  /  LAGER")
for i, v in { { 42, -123, 22 }, { 42, -88, 18 }, { 55, -109, 36 }, { 69, -126, 16 }, { 69, -92, 30 } } do
	local x, z, d = table.unpack(v)
	part("Regal", x, 7.5, z, 5, 15, d, black, "WoodPlanks")
	for _, a in { -1, 1 } do
		for _, k in { -1, 1 } do
			part("Holm", x + a * 2.54, 8, z + k * (d / 2 - 0.2), 0.36, 16, 0.4, rust, nil, true)
		end
	end
	for h = 1, 14, 4 do
		part("Traverse", x, h, z, 5.6, 0.35, d, iron, nil, true)
		for k = 1, math.floor(d / 5) do
			part(
				"Kiste",
				x,
				h + 1.85,
				z - d / 2 + k * 5 - 2.5,
				5.16,
				3.28,
				4.6,
				(k + h + i) % 3 == 0 and cream or wood,
				"WoodPlanks",
				true
			)
		end
	end
	sign(part("Fach", x, 8, z + d / 2 + 0.1, 4, 2, 0.16, green, nil, true), "K  /  0" .. i)
end
locker(34, -134)
supplies("Kakao", { { 48, -132 }, { 75, -113 }, { 62, -83 } })
points("MonsterWeg", { { 35, -105 }, { 48, -92 }, { 62, -121 }, { 55, -82 }, { 74, -112 } })
stain(48, -106)
hall("Kesselhalle", 0, -105, 60, 40, 70)
wall(0, -140, 60, 40, false)
local tank = pipe(0, 5.6, -105, 11.2, 23, "y", rust)
tank.CanCollide = true
tank.CanQuery = true
for _, y in { 0.6, 5, 10.7 } do
	pipe(0, y, -105, 0.7, 23.7, "y", iron)
end
local cocoa = pipe(0, 11.24, -105, 0.14, 22.6, "y", brown)
cocoa.Material = E.Material.SmoothPlastic
cocoa:AddTag("Schokolade")
sign(part("Typenschild", 0, 7.1, -93.04, 8, 5, 0.3, black, nil, true), "Nº 13")
for _, i in { -1, 1 } do
	local x = i * 19
	for j = 1, 28 do
		local step = part("Stufe", x, j * 0.5 - 0.25, -78.5 - j, 8, 0.5, 1, iron, "DiamondPlate")
		step:SetAttribute("Stufe", j)
		part("Kante", x, j * 0.5 - 0.08, -78.05 - j, 8, 0.14, 0.09, cream, nil, true)
	end
	for _, k in { -1, 1 } do
		for j = 0, 28, 4 do
			part("Pfosten", x + k * 3.9, j * 0.5 + 1.5, -79 - j, 0.18, 3, 0.18, rust)
		end
		local rail = part("Handlauf", x + k * 3.9, 10, -93, 0.24, 0.25, math.sqrt(980), rust)
		rail.CFrame *= C.Angles(math.atan(0.5), 0, 0)
	end
	pipe(i * 7, 26, -102, 28, 2, "y")
	for j = 14, 38, 6 do
		pipe(i * 7, j, -102, 0.44, 2.5, "y", iron)
	end
	for _, z in { -85, -124 } do
		pipe(x, 29, z, 22, 0.2, "y", iron)
		local shade = part("Hallenlicht", x, 18, z, 4, 0.45, 3, cream, nil, true)
		light(shade, false)
	end
end
part("Steg", 0, 13.65, -111, 46, 0.7, 8, iron, "DiamondPlate")
for _, z in { -115, -107 } do
	local w = z == -115 and 46 or 30
	for x = -w / 2, w / 2, 5 do
		part("Pfosten", x, 15.5, z, 0.2, 3, 0.2, rust)
	end
	part("Geländer", 0, 17, z, w, 0.25, 0.25, rust)
end
for _, x in { -23, 23 } do
	part("Geländer", x, 15.5, -111, 0.25, 3, 8, iron)
	part("Säule", x, 6.8, -114, 1, 13.6, 1, iron)
end
local hopper = part("Einfüllung", 0, 15.45, -108.1, 5, 2.9, 2, green, "DiamondPlate")
hopper:AddTag("Kessel")
sign(part("Schild", 0, 15.6, -109.15, 4.6, 1.4, 0.1, black, nil, true), "KESSEL 13", "Front")
-- Vernietete Ringe, Druckanzeige und Zulauf am Kessel.
for index = 0, 31 do
	local a = index * math.pi / 16
	for _, h in { 0.6, 5, 10.7 } do
		local stud =
			part("Niete", math.sin(a) * 11.88, h, -105 + math.cos(a) * 11.88, 0.32, 0.32, 0.18, cream, "Metal", true)
		stud.CFrame *= C.Angles(0, a, 0)
	end
end
for _, i in { -1, 1 } do
	local x = i * 5.8
	pipe(x, 7, -94.85, 1, 2.2, "z", iron)
	local dial = pipe(x, 7, -94.28, 0.15, 1.85, "z", cream)
	dial.Material = E.Material.SmoothPlastic
	local pointer = part("Zeiger", x, 7, -94.16, 0.1, 0.8, 0.06, black, nil, true)
	pointer.CFrame *= C.Angles(0, 0, i * 0.65) * C.new(0, 0.35, 0)
	pipe(i * 7, 11.63, -102, 0.82, 1.25, "y", brown).Material = E.Material.SmoothPlastic
	for j = 0, 3 do
		pipe(i * 7, 11.37 - j * 0.018, -102, 0.13, 1.6 + j * 0.72, "y", rgb(90 - j * 5, 43 - j * 3, 24)).Material =
			E.Material.SmoothPlastic
	end
end
for _, z in { -82, -105, -128 } do
	part("Dachbinder", 0, 31, z, 59, 0.6, 0.8, iron)
	for x = -24, 24, 8 do
		local brace = part("Strebe", x, 35, z, 0.45, 10, 0.45, rust, nil, true)
		brace.CFrame *= C.Angles(0, 0, math.rad(x % 16 == 0 and 38 or -38))
	end
end
for _, x in { -19, 19 } do
	local board = part("Aufstieg", x, 11, -85, 8, 1.5, 0.25, green, nil, true)
	sign(board, "↑  KESSEL 13")
	for _, a in { -3, 3 } do
		pipe(x + a, 14.5, -85, 6, 0.12, "y", iron)
	end
end

mark("MonsterStart", 0, -127)
points("MonsterWeg", { { 0, -83 }, { 0, -130 }, { -26, -105 }, { 26, -105 } })

-- Freie Sichtachsen für kurze Erscheinungen, keine echten Gegner.
for _, spot in
	{ { 0, -25 }, { -23, -45 }, { 36, 5 }, { 54, -43 }, { 0, -84 }, { -55, -118 }, { 36, -105 }, { -55, -54 } }
do
	mark("Schatten", spot[1], spot[2], 2.75)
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
local function limb(n, x, y, z, w, h, d, c, parent, motorName, pivot)
	local p = part(n, x, y, z, w, h, d, c, "SmoothPlastic", true)
	p.Anchored = false
	p.Massless = true
	local joint = new("Motor6D", motorName or n .. "Joint", parent or root)
	joint.Part0 = parent or root
	joint.Part1 = p
	local origin = pivot or p.CFrame
	joint.C0 = joint.Part0.CFrame:ToObjectSpace(origin)
	joint.C1 = p.CFrame:ToObjectSpace(origin)
	return p
end
local torso = limb("Torso", 0, 2.85, 0, 1.7, 2.1, 1, rgb(27, 35, 49), root, "RootJoint", C.new(0, 2, 0))
local head = limb("Head", 0, 4.7, 0, 1.6, 1.6, 1.5, brown, torso, "Neck", C.new(0, 3.9, 0))
head.CanCollide = true
torso.CanCollide = true
for _, i in { -1, 1 } do
	limb("Auge" .. i, i * 0.35, 4.8, -0.76, 0.22, 0.22, 0.09, cream, head).Material = E.Material.Neon
	limb(
		"Arm" .. i,
		i * 1.08,
		2.25,
		0,
		0.45,
		3,
		0.6,
		brown,
		torso,
		i < 0 and "Left Shoulder" or "Right Shoulder",
		C.new(i * 0.92, 3.65, 0)
	)
	limb(
		"Bein" .. i,
		i * 0.46,
		0.9,
		0,
		0.7,
		1.8,
		0.85,
		brown,
		torso,
		i < 0 and "Left Hip" or "Right Hip",
		C.new(i * 0.46, 1.8, 0)
	)
end
fs.writeFile("karte/Platzhalter.rbxm", r.serializeModel({ room }))
