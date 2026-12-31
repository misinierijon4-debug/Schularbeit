-- Rechnet Bilder des Films aus und schreibt sie für karte/film_rendern.py auf.
-- Benutzt dieselben Dateien wie das Spiel (Drehbuch, Buehne, MonsterPosen), damit die Vorschau stimmt.
-- Start: lune run karte/film_ausgeben <Ziel.json> <lang|kurz|schluss> <Sekunde> [Sekunde ...]   oder   von:bis:bilder
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local Drehbuch = require("../src/shared/Drehbuch")
local Posen = require("../src/shared/MonsterPosen")

local Buehne = luau.load(fs.readFile("src/client/Film/Buehne.luau"), {
	debugName = "Buehne",
	environment = { CFrame = r.CFrame, Vector3 = r.Vector3, Color3 = r.Color3, Instance = r.Instance },
})()
local ziel, art = process.args[1], process.args[2]
local zeiten = {}
for i = 3, #process.args do
	local von, bis, rate = string.match(process.args[i], "^([%d.]+):([%d.]+):([%d.]+)$")
	if von then
		for k = 0, math.floor((tonumber(bis) - tonumber(von)) * tonumber(rate) + 0.001) - 1 do
			table.insert(zeiten, tonumber(von) + k / tonumber(rate))
		end
	else
		table.insert(zeiten, tonumber(process.args[i]))
	end
end

local kulisse = r.deserializeModel(fs.readFile("karte/Intro.rbxm"))[1]
local fabrik = r.deserializeModel(fs.readFile("karte/Fabrik.rbxm"))[1]
local buehne = Buehne.neu(kulisse, r.CFrame.new())
local auge = r.CFrame.new(-2.5, 3 + Drehbuch.AUGENHOEHE, 21)
local FERN = { -0.63, 0, -12.95 } -- wie im Spiel: Richtung Schattenpunkt, höchstens Drehbuch.FERNE entfernt

local function rund(x)
	return math.round(x * 10000) / 10000
end
local function lage(cf)
	local aus = {}
	for i, v in { cf:GetComponents() } do
		aus[i] = rund(v)
	end
	return aus
end
local function farbe(c)
	return { rund(c.R), rund(c.G), rund(c.B) }
end
local function sichtbar(p, wurzel)
	local o = p
	while o do
		if o == wurzel then
			return true
		end
		o = o.Parent
	end
	return false
end
local function lies(p, wurzel)
	local v = {
		sicht = sichtbar(p, wurzel) and p.Transparency < 1,
		da = sichtbar(p, wurzel),
		groesse = { rund(p.Size.X), rund(p.Size.Y), rund(p.Size.Z) },
		lage = lage(p.CFrame),
		farbe = farbe(p.Color),
		lichter = {},
		schrift = {},
	}
	for _, c in p:GetChildren() do
		if c:IsA("Light") then
			local spot = c.ClassName == "SpotLight"
			table.insert(v.lichter, {
				an = c.Enabled and v.da,
				hell = rund(c.Brightness),
				weite = c.Range,
				farbe = farbe(c.Color),
				winkel = spot and c.Angle or nil,
				schatten = c.Shadows,
			})
		elseif c:IsA("SurfaceGui") then
			table.insert(v.schrift, farbe(c.Text.TextColor3))
		end
	end
	return v
end
local liste = {}
local function sammle(wurzel, raum)
	for _, p in wurzel:GetDescendants() do
		if p:IsA("BasePart") then
			local fest = {
				raum = raum,
				name = p.Name,
				form = if p:FindFirstChildOfClass("SpecialMesh")
					then "Ei"
					elseif p:IsA("WedgePart") then "Keil"
					elseif p:IsA("Part") then p.Shape.Name
					else "Block",
				material = p.Material.Name,
				durch = rund(p.Transparency),
				spiegel = rund(p.Reflectance),
				schatten = p.CastShadow,
				texte = {},
			}
			for _, c in p:GetChildren() do
				if c:IsA("SurfaceGui") then
					table.insert(fest.texte, {
						seite = c.Face.Name,
						text = c.Text.Text,
						einfluss = c.LightInfluence,
						schreibmaschine = p.Name == "Zettel",
					})
				end
			end
			table.insert(liste, { p = p, wurzel = wurzel, fest = fest })
		end
	end
end
-- Vor dem ersten Stellen hängen noch alle Abschnitte in der Kulisse
sammle(kulisse, "Kulisse")
sammle(fabrik, "Fabrik")

local teile, bilder, stand = {}, {}, {}
for i, e in liste do
	teile[i] = e.fest
end
for _, t in zeiten do
	local z = Drehbuch.bild(art, t)
	local kamera, winkel = Buehne.kamera(z, r.CFrame.new(), auge)
	buehne.stelle(z, kamera)
	local geaendert = {}
	for i, e in liste do
		if e.fest.raum == "Fabrik" and stand[i] then
			continue
		end
		local v = lies(e.p, e.wurzel)
		local kurz = serde.encode("json", v)
		if stand[i] ~= kurz then
			stand[i] = kurz
			table.insert(geaendert, { i - 1, v })
		end
	end
	local alan
	if z.alan then
		local a = z.alan
		local phase = Posen.schrittphase(a.zustand, a.weg)
		local tint, glatt = buehne.figurfarbe(z)
		local ort = a.fern and FERN or a.ort
		alan = {
			pose = Posen.berechne(a.zustand, a.t, phase, a.tempo),
			ort = ort,
			dreh = a.fern and 180 or a.dreh,
			farbe = tint and farbe(tint) or nil,
			glatt = glatt,
			augen = z.augen,
		}
	end
	table.insert(bilder, {
		t = t,
		teile = geaendert,
		kamera = lage(kamera),
		winkel = winkel,
		raum = z.kamera.ich and "Fabrik" or "Kulisse",
		schwarz = z.schwarz,
		grund = z.kamera.ich and { 0.018, 0.015, 0.016 } or z.grund,
		dunst = z.dunst,
		alan = alan,
		text = z.text and { z.text.text, z.text.unter or "", z.text.titel == true, z.textSicht } or nil,
	})
end
fs.writeFile(ziel, serde.encode("json", { teile = teile, bilder = bilder }))
print(#teile, "Teile,", #bilder, "Bilder ausgegeben.")
