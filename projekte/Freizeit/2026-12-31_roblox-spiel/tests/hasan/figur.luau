-- Start: lune run tests/hasan/figur
-- Führt client/Monster/Hasan mit nachgebautem Modell aus: Gelenke werden gestellt, Übergänge springen nicht,
-- in der Ferne seltener, Wolke und Riss räumen auf. Roblox selbst ist das nicht.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local Posen = require("../../src/shared/HasanPosen")
local Bewegung = require("../../src/shared/Level/HasanBewegung")

local module = { HasanPosen = Posen, HasanBewegung = Bewegung }
local function ordner(name)
	return {
		name = name,
		WaitForChild = function(_, kind)
			return ordner(kind)
		end,
	}
end
local spaeter, partikel, neue = {}, 0, {}
local Hasan = luau.load(fs.readFile("src/client/Monster/Hasan.luau"), {
	debugName = "Hasan",
	environment = {
		game = {
			GetService = function(_, name)
				return ordner(name)
			end,
		},
		require = function(o)
			return module[o.name]
		end,
		Instance = {
			new = function(art)
				local o = { ClassName = art, weg = false }
				function o.Emit(_, zahl)
					partikel += zahl
				end
				function o.Destroy()
					o.weg = true
				end
				table.insert(neue, o)
				return o
			end,
		},
		task = {
			delay = function(_, f)
				table.insert(spaeter, f)
			end,
		},
		Vector3 = r.Vector3,
		Vector2 = r.Vector2,
		CFrame = r.CFrame,
		Color3 = r.Color3,
		ColorSequence = r.ColorSequence,
		NumberSequence = r.NumberSequence,
		NumberRange = r.NumberRange,
		Enum = r.Enum,
	},
})()

local motoren, gestellt = {}, 0
for name in Posen.gelenke(Posen.haltung("Streife", 0, 0, 7)) do
	motoren[name] = setmetatable({
		Parent = true,
		IsA = function(_, art)
			return art == "Motor6D"
		end,
	}, {
		__newindex = function(t, k, v)
			assert(k == "Transform")
			gestellt += 1
			rawset(t, "stand", v)
		end,
	})
end
local werte = { Zustand = "Streife", ZustandSeit = 0 }
local modell = {
	GetAttribute = function(_, k)
		return werte[k]
	end,
	FindFirstChild = function(_, name)
		return motoren[name]
	end,
}
local figur = Hasan.neu(modell)
local jetzt, letzter = 0, nil
local function lauf(dauer, zustand, tempo, entfernung)
	werte.Zustand, werte.ZustandSeit = zustand, jetzt
	for i = 0, math.round(dauer * 60) - 1 do
		figur:schritt(1 / 60, jetzt, r.Vector3.new(0, 0, -tempo), entfernung or 10)
		local rumpf = motoren.RootJoint.stand
		if i < 3 and letzter then
			assert((rumpf.Position - letzter.Position).Magnitude < 0.5, zustand .. ": der Übergang springt")
		end
		letzter = rumpf
		jetzt += 1 / 60
	end
end
lauf(3, "Streife", 7)
assert(gestellt == 180 * 15, "nicht alle 15 Gelenke in jedem Bild gestellt")
lauf(1.4, "Verbeugung", 0)
lauf(3, "Jagd", 15)
lauf(1, "GibtEsNicht", 7)
gestellt = 0
lauf(2, "Streife", 7, 120)
assert(gestellt <= 21 * 15 and gestellt >= 15 * 15, `in der Ferne {gestellt / 15} Haltungen in 2 Sekunden`)

Hasan.wolke(r.CFrame.new(0, 3, 0), {})
assert(partikel == Bewegung.KONFETTI + Bewegung.STAUB and partikel <= 40, `{partikel} Partikel`)
for _, f in spaeter do
	f()
end
assert(neue[1].weg, "die Wolke räumt sich nicht auf")
Hasan.riss({ Size = r.Vector3.new(1.2, 1.2, 1.2), CFrame = r.CFrame.new(0, 4.5, 0) })
print("Hasans Figur: 15 Gelenke, Übergänge, Ferne, Wolke und Riss geprüft.")
