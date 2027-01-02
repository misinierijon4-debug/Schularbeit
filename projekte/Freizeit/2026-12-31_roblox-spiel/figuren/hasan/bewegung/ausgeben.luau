-- Spielt Hasans Bewegungen ab wie im Spiel und schreibt je Bild die Lage aller Körperteile als JSON.
-- Start in diesem Ordner: lune run ausgeben <Zielordner> [<Szene> ...]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Hasan = require("../../../src/shared/HasanPosen")
local Bewegung = require("../../../src/shared/Level/HasanBewegung")

local V = vector.create
local FPS = 30
-- Kern, Gelenk, Eltern, Drehpunkt in Roblox-Achsen (gelenke.py mit x und z umgedreht)
local KERNE = {
	{ "Torso", "RootJoint", "Wurzel", V(0, 3.55, 0) },
	{ "Head", "Neck", "Torso", V(0, 6.12, -0.12) },
	{ "LeftArm", "Left Shoulder", "Torso", V(-0.78, 5.62, 0.06) },
	{ "RightArm", "Right Shoulder", "Torso", V(0.78, 5.62, 0.06) },
	{ "LeftLeg", "Left Hip", "Torso", V(-0.28, 3.6, 0) },
	{ "RightLeg", "Right Hip", "Torso", V(0.28, 3.6, 0) },
	{ "Jaw", "Jaw", "Head", V(0.02662, 6.78694, -0.18926) },
	{ "LeftForearm", "Left Elbow", "LeftArm", V(-1.14, 4.2, 0.36) },
	{ "LeftHand", "Left Elbow 2", "LeftForearm", V(-1.12, 2.98, -0.04) },
	{ "RightForearm", "Right Elbow", "RightArm", V(1.14, 3.9, 0.32) },
	{ "LeftShin", "Left Knee", "LeftLeg", V(-0.42, 1.98, -0.3) },
	{ "RightShin", "Right Knee", "RightLeg", V(0.42, 1.92, 0.34) },
	{ "LeftFoot", "Left Ankle", "LeftShin", V(-0.42, 0.42, 0.06) },
	{ "RightFoot", "Right Ankle", "RightShin", V(0.42, 0.42, -0.02) },
	{ "Coat", "Coat", "Torso", V(0, 4.2, 0.2) },
}

local function wende(a, v)
	local u = V(a.x, a.y, a.z)
	local t = vector.cross(u, v) * 2
	return v + t * a.w + vector.cross(u, t)
end
local function mal(a, b)
	return {
		x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
		y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
		z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
		w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
	}
end
local function rund(x)
	assert(x == x and math.abs(x) < 1e4, "ungültige Zahl")
	return math.round(x * 1e5) / 1e5
end

-- Je Kern: Ort des Nullpunkts und Drehung als Quaternion, ab der Wurzel am Boden, Roblox-Achsen
local function lage(gelenke)
	local m = { Wurzel = { ort = V(0, 0, 0), dreh = { x = 0, y = 0, z = 0, w = 1 } } }
	local aus = {}
	for _, k in KERNE do
		local g, e, p = gelenke[k[2]], m[k[3]], k[4]
		local ort = p + g.ort - wende(g.dreh, p)
		local neu = { ort = e.ort + wende(e.dreh, ort), dreh = mal(e.dreh, g.dreh) }
		m[k[1]] = neu
		local o, d = neu.ort, neu.dreh
		aus[k[1]] = { rund(o.x), rund(o.y), rund(o.z), rund(d.x), rund(d.y), rund(d.z), rund(d.w) }
	end
	return aus
end

-- Ablauf: { Zustand, Dauer, Tempo, Kurve }. Macht dasselbe wie client/Monster/Hasan: Takt zählen und Übergänge mischen.
local function spiele(ablauf, start)
	local bilder = {}
	local x, z, blick = start[1], start[2], math.rad(start[3])
	local phase, alt, letzte = 0, nil, nil
	for nr, teil in ablauf do
		local zustand, dauer, tempo, kurve = teil[1], teil[2], teil[3] or 0, teil[4] or 0
		alt = letzte
		phase = Bewegung.EINSATZ[zustand] or 0
		for i = 0, math.round(dauer * FPS) - 1 do
			local t = i / FPS
			if i > 0 or nr > 1 then
				local ds = tempo / FPS
				phase += Hasan.schlaege(zustand, ds, tempo)
				blick += kurve * ds / 2
				x -= math.sin(blick) * ds
				z -= math.cos(blick) * ds
				blick += kurve * ds / 2
			end
			local h = Hasan.haltung(zustand, t, phase, tempo, kurve)
			local weich = Bewegung.UEBERGANG[zustand]
			if alt and weich > 0 and t < weich then
				h = Hasan.uebergang(alt, h, t / weich)
			end
			letzte = h
			table.insert(bilder, {
				zustand = zustand,
				t = rund(t),
				phase = rund(phase),
				wurzel = { rund(x), rund(z), rund(math.deg(blick)) },
				teile = lage(Hasan.gelenke(h)),
			})
		end
	end
	return bilder
end

local SCHLAG = Bewegung.SCHLAG
local RUNDE = 12 * SCHLAG -- vier Takte
local SZENEN = {
	-- Name = Ablauf, Startpunkt (x, z, Blick in Grad; 180 schaut zur Kamera), Kamera
	streife_spiel = { { { "Streife", 5.3, 7 } }, { -3.8, -41, 180 }, "auge" },
	streife_seite = { { { "Streife", RUNDE, 7 } }, { 0, 0, 180 }, "seite" },
	streife_kurve = { { { "Streife", RUNDE, 7, 0.1 } }, { 0, 0, 180 }, "test" },
	jagd_spiel = {
		{ { "Streife", 3 * SCHLAG, 7 }, { "Verbeugung", 1.4 }, { "Jagd", 1.7, 15 } },
		{ 0, -38.5, 180 },
		"auge",
	},
	jagd_seite = { { { "Streife", 3 * SCHLAG, 7 }, { "Verbeugung", 1.4 }, { "Jagd", 3, 15 } }, { 0, 0, 180 }, "seite" },
	enttarnt_spiel = { { { "Enttarnt", 1.1 } }, { 0, -11, 180 }, "auge", vor = 1.2, nach = 1.2 },
	enttarnt_seite = { { { "Enttarnt", 1.1 } }, { 0, 0, 180 }, "seite", vor = 0.6, nach = 1 },
}

local ziel = process.args[1]
for name, s in SZENEN do
	if #process.args > 1 and not table.find(process.args, name, 2) then
		continue
	end
	local bilder = spiele(s[1], s[2])
	local anfang, ende = bilder[1], bilder[#bilder]
	for _ = 1, math.round((s.vor or 0) * FPS) do
		table.insert(bilder, 1, anfang)
	end
	for _ = 1, math.round((s.nach or 0) * FPS) do
		table.insert(bilder, ende)
	end
	fs.writeFile(
		ziel .. "/" .. name .. ".json",
		serde.encode("json", { name = name, kamera = s[3], fps = FPS, vor = s.vor or 0, bilder = bilder })
	)
end
