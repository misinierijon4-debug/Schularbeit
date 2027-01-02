local fs = require("@lune/fs")
local r = require("@lune/roblox")
local werkzeug = require("./werkzeug")
local raumwerk = require("./raumwerk")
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
	gui.SizingMode = E.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = r.Vector2.new(600, math.floor(600 * p.Size.Y / (p.Size.Z > p.Size.X and p.Size.Z or p.Size.X)))
	gui.LightInfluence = lit and 0 or 0.85
	local l = new("TextLabel", "Text", gui)
	l.Size = r.UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.TextColor3 = cream
	l.TextScaled = true
	l.TextWrapped = true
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
	-- Die Mauer endet kurz hinter der Zarge, sonst flimmern die beiden Flächen
	local len = (w - width) / 2 - 0.1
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
	local p = part("Spind", x, 3.9, z, 4, 7.8, 3.6, rgb(38, 50, 44), "Metal")
	p:AddTag("Versteck")
	local oldRoom = room
	room = new("Model", "Türblatt", p)
	local door = part("Tür", x, 3.9, z + 1.98, 3.75, 7.45, 0.4, rgb(48, 66, 58), "CorrodedMetal", true)
	door:SetAttribute("Bauteil", "Spindblatt")
	room.PrimaryPart = door
	room:AddTag("Spindtuer")
	-- Einfache Schlitze und Griff, falls das 3D-Teil fehlt
	for j = 0, 1 do
		part("Lüftung", x, 6 + j * 0.6, z + 2.19, 2.4, 0.11, 0.04, black, nil, true).Parent = door
	end
	part("Griff", x + 1.3, 3.8, z + 2.24, 0.16, 0.9, 0.16, cream, nil, true).Parent = door
	local nummer = part("Nummer", x, 5.35, z + 2.22, 1.1, 0.5, 0.05, rgb(118, 96, 58), nil, true)
	sign(nummer, tostring(math.abs(x + z * 3)))
	nummer.Aufschrift.Text.TextColor3 = black
	room = oldRoom
end
local function points(tag, pairs)
	for _, v in pairs do
		mark(tag, v[1], v[2], v[3])
	end
end
local bau = {
	part = part,
	pipe = pipe,
	neu = new,
	sign = sign,
	light = light,
	raum = function(ziel)
		room = ziel or room
		return room
	end,
}
local raeume = {
	eingang = require("./raeume/eingang"),
	strom = require("./raeume/strom"),
	umkleide = require("./raeume/umkleide"),
	band = require("./raeume/band"),
	formen = require("./raeume/formen"),
	kuehl = require("./raeume/kuehl"),
	lager = require("./raeume/lager"),
}
local function einrichten(name, samen)
	local w = werkzeug(bau, samen, true)
	raeume[name](bau, w, raumwerk(bau, w))
end
hall("Eingang", 0, 5, 60, 16)
wall(0, 30, 60, 16, false, true, "HAUPTTOR  •  ZU", true, true)
-- Westwand mit Tür zum Museum: karte/anbau.luau
wall(0, -20, 60, 16, false, true, "01  /  PRODUKTION")
wall(30, 5, 50, 16, true, true, "02  /  STROM")
mark("Flucht", 0, 36)
einrichten("eingang", 101)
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
points("SicherungPlatz", { { -21, -9, 1 }, { 21, 22, 1 } })
points("MonsterWeg", { { 0, -10 }, { 12, 5 }, { 0, 21 }, { -21, 5 } })
hall("Stromraum", 55, 5, 50, 12)
wall(55, 30, 50, 12, false)
wall(80, 5, 50, 12, true)
wall(55, -20, 50, 12, false, true, "03  /  UMKLEIDE")
einrichten("strom", 202)
for _, x in { 35, 39 } do
	locker(x, 17)
end
-- Platz vor den Schränken frei halten
points("SicherungPlatz", { { 70, -12, 1 }, { 38, 12, 1 } })
points("MonsterWeg", { { 37, 5 }, { 69, 5 }, { 55, 5 }, { 55, -15 } })
hall("Umkleide", 55, -45, 50, 12)
wall(80, -45, 50, 12, true)
wall(55, -70, 50, 20, false, true, "07  /  LAGER")
wall(30, -45, 50, 16, true, true, "01  /  BAND")
for _, z in { -65, -52, -36 } do
	for _, x in { 42, 46 } do
		locker(x, z)
	end
end
einrichten("umkleide", 303)
points("SicherungPlatz", { { 36, -60, 1 }, { 71, -56, 1 }, { 66, -26, 1 } })
points("MonsterWeg", { { 36, -45 }, { 54, -45 }, { 55, -26 }, { 71, -45 } })
hall("Fließband", 0, -45, 60, 16)
wall(0, -70, 60, 40, false, true, "06  /  KESSEL 13")
wall(-30, -45, 50, 16, true, true, "04  /  FORMEN")
einrichten("band", 404)
for _, z in { -65, -37 } do
	for _, x in { -26, 25 } do
		locker(x, z)
	end
end
points("SicherungPlatz", { { -24, -49, 1 }, { 20, -25, 1 } })
points("MonsterWeg", { { 0, -46 }, { 24, -46 }, { -23, -46 }, { 0, -26 }, { 0, -64 } })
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
			0.15 + j * 0.004,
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
-- Südwand und Westwand mit Lüftung: karte/anbau.luau
wall(-55, -70, 50, 12, false, true, "05  /  KÜHLRAUM")
einrichten("formen", 505)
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
-- Westwand mit Tür zum Labor: karte/anbau.luau
wall(-30, -105, 70, 40, true, true, "06  /  KESSEL 13")
einrichten("kuehl", 606)
supplies("Milch", { { -75, -105 }, { -53, -133 }, { -36, -87 } })
points("MonsterWeg", { { -56, -79 }, { -55, -105 }, { -55, -130 }, { -36, -105 } })
hall("Lager", 55, -105, 50, 20, 70)
wall(55, -140, 50, 20, false)
wall(80, -105, 70, 20, true)
wall(30, -105, 70, 40, true, true, "07  /  LAGER")
einrichten("lager", 707)
locker(34, -134)
supplies("Kakao", { { 48, -132 }, { 75, -113 }, { 62, -83 } })
points("MonsterWeg", { { 35, -105 }, { 48, -92 }, { 62, -121 }, { 55, -82 }, { 74, -112 } })
stain(48, -106)
hall("Kesselhalle", 0, -105, 60, 40, 70)
wall(0, -140, 60, 40, false)
require("./kesselhalle")(bau)
mark("MonsterStart", 0, -127)
points("MonsterWeg", { { 0, -83 }, { 0, -130 }, { -26, -105 }, { 26, -105 } })

-- Alter Flügel und Keller, samt den Wänden zur alten Fabrik
local anbau = {
	part = part,
	pipe = pipe,
	neu = new,
	sign = sign,
	mark = mark,
	map = map,
	raum = function(ziel)
		room = ziel or room
		return room
	end,
}
require("./anbau")(anbau)
-- Rolltor, Tresor und Kurbeln für mehrere Spieler
require("./duo")(anbau)
-- Fallgitter und Dampfventile gegen Alan
require("./flucht")(anbau)

-- Freie Sichtachsen für kurze Erscheinungen, keine echten Gegner.
for _, spot in
	{ { 0, -25 }, { -23, -45 }, { 36, 5 }, { 54, -43 }, { 0, -84 }, { -55, -118 }, { 36, -105 }, { -55, -54 } }
do
	mark("Schatten", spot[1], spot[2], 2.75)
end
require("./fundplaetze")(map, bau, mark)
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
