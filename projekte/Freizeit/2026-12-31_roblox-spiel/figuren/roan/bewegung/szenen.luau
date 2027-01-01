-- Kurze Szenen für die Vorschauvideos. Roan startet im Ursprung und schaut nach -Z.
-- ablauf: { ab Sekunde, Zustand, Tempo in Studs pro Sekunde, extra = weitere Eingaben }
-- kamera: lampe = Ich-Perspektive mit Taschenlampe, seite = hell von der Seite. folgt = fährt mit Roan mit.
local r = require("@lune/roblox")
local CFrame, Vector3 = r.CFrame, r.Vector3

local function wand(abstand: number, seite: number)
	return function()
		return { wand = { seite = seite, abstand = abstand } }
	end
end
local function ziel(x: number, z: number)
	return function(_, wurzel)
		return { ziel = wurzel:PointToObjectSpace(Vector3.new(x, 4.2, z)) }
	end
end

local szenen = {}

szenen.wandstrich = {
	dauer = 7,
	start = CFrame.new(0, 0, 14),
	ablauf = {
		{ 0, "Streife", 6 },
		{ 1.6, "Wandstrich", 6, extra = wand(3.4, 1) },
		{ 6.2, "Streife", 6 },
	},
	waende = { { 3.4, 0 } },
	kamera = {
		lampe = {
			ort = { -2.2, 4.4, -37 },
			blick = { 0.7, 4.3, 0 },
			schaut = true,
			fahrt = { { 0, 12, 4.3 }, { 6.6, 46, 4.7 } },
		},
		seite = { ort = { -11, 5.5, -9 }, blick = { 0.5, 4, 0 }, folgt = true },
	},
}

szenen.fehler = {
	dauer = 3.6,
	start = CFrame.new(0, 0, 4),
	ablauf = {
		{ 0, "Streife", 6 },
		{ 1.1, "Fehler", 0, extra = ziel(6, 12) },
	},
	puppen = { { 6, 12 }, { -5, 9 } },
	kamera = {
		lampe = { ort = { 6, 4.4, 12 }, blick = { 0.6, 5, -2.5 }, lupe = 31 },
		seite = { ort = { 15, 6.5, -9 }, blick = { 2, 4, 1.5 } },
	},
}

szenen.wende = {
	dauer = 3.45,
	start = CFrame.new(0, 0, 6),
	ablauf = {
		{ 0, "Streife", 6 },
		{ 1, "Wende", 0 },
		{
			1.9,
			"Jagd",
			14,
			extra = function(t)
				return { griff = math.clamp((t - 0.9) / 0.16, 0, 1) }
			end,
		},
	},
	kamera = {
		lampe = {
			ort = { 0.8, 4.4, -28 },
			blick = { 0, 5.6, 0 },
			schaut = true,
			fahrt = { { 0, 20, 5 }, { 0.9, 11, 6.4 }, { 2, 11, 6.4 }, { 3.2, 44, 6.3 } },
		},
		seite = { ort = { -14, 5, -2 }, blick = { 0, 4, 0 }, folgt = true },
	},
}

local G = { "laecheln", "strich", "runde_augen", "laecheln", "verwischt", "laecheln" }
local folge = {}
for i, g in G do
	table.insert(folge, { (i - 1) * 1.6, "Ruhe", 0, gesicht = g, vorher = G[i - 1] })
end
szenen.gesichter = {
	dauer = 1.6 * #G,
	ablauf = folge,
	kamera = {
		lampe = { ort = { 0, 5.6, -12 }, blick = { 0, 6.9, 0 }, lupe = 15 },
		seite = { ort = { -0.9, 7.0, -7 }, blick = { 0, 7.05, -0.7 }, lupe = 19 },
	},
}

return szenen
