-- Start: lune run tests/roan/skelett
-- Prüft Roan.luau ohne Roblox: Das Skelett wird gedreht, vergrößert und mit verdrehten Gelenken nachgebaut.
-- Die Figur muss trotzdem genau so stehen, wie RoanPosen es vorgibt.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local geladen = require("../../figuren/roan/bewegung/laden")
local Posen, Bewegung = geladen.Posen, geladen.Bewegung
local Vector3, CFrame = r.Vector3, r.CFrame

local function platzhalter(name: string): any
	return {
		Name = name,
		WaitForChild = function(_, n)
			return platzhalter(n)
		end,
	}
end
local Roan = luau.load(fs.readFile("src/client/Monster/Roan.luau"), {
	debugName = "Roan",
	environment = {
		Vector3 = Vector3,
		CFrame = CFrame,
		Color3 = r.Color3,
		game = {
			GetService = function(_, n)
				return platzhalter(n)
			end,
		},
		require = function(m)
			return if m.Name == "RoanPosen" then Posen else Bewegung
		end,
	},
})()

local function winkel(a: number, b: number, c: number): CFrame
	return CFrame.Angles(math.rad(a), math.rad(b), math.rad(c))
end
for fall, aussen in { CFrame.new(), winkel(0, 180, 0), winkel(90, 0, 0), winkel(-90, 35, 180) } do
	for _, mass in { 1, 0.4, 2.2 } do
		-- Ruhelage jedes Gelenks: richtiger Ort, beliebige Drehung
		local lage, knochen, liste = {}, {}, {}
		for i, name in Posen.GELENKE do
			lage[name] = aussen * CFrame.new(Posen.ORT[name] * mass) * winkel(i * 37, i * 71, i * 13)
			local e = lage[Posen.ELTERN[name]]
			knochen[name] = {
				Name = name,
				CFrame = if e then e:Inverse() * lage[name] else lage[name],
				IsA = function(_, art)
					return art == "Bone"
				end,
			}
			table.insert(liste, {
				Name = name,
				IsA = function() -- gleichnamiges Netz darf nicht stören
					return false
				end,
			})
			table.insert(liste, knochen[name])
		end
		local b, ruhe, gemessen, bezug = Roan.skelett({
			GetDescendants = function()
				return liste
			end,
		})
		assert(math.abs(gemessen - mass) < 1e-3, `Fall {fall}: Größe {gemessen} statt {mass}`)
		for _, art in
			{
				{ zustand = "Fehler", seit = 5, strecke = 0, ziel = Vector3.new(4, 4, 9) },
				{ zustand = "Jagd", seit = 2, strecke = 3, griff = 1 },
			}
		do
			local soll = Posen.loese(Posen.vorgabe(art))
			local ist = {}
			local d = Posen.gelenke(soll)
			for _, name in Posen.GELENKE do
				local m = ruhe[name]
				local t = m:Inverse() * (CFrame.new(d[name].Position * mass) * d[name].Rotation) * m
				local e = ist[Posen.ELTERN[name]]
				ist[name] = (if e then e else CFrame.new()) * b[name].CFrame * t
				-- Ort des Gelenks in Roans Achsen
				local ort = bezug:Inverse() * ist[name].Position / mass
				local ziel = soll[name] * Posen.ORT[name]
				assert(
					(ort - ziel).Magnitude < 0.02,
					`Fall {fall}, Größe {mass}, {art.zustand}: {name} steht bei {ort} statt {ziel}`
				)
			end
		end
	end
end
print("Roan: Skelett wird in jeder Lage und Größe richtig gelesen")
