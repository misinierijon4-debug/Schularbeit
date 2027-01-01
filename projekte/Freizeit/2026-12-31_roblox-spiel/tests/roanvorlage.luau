-- Prüft die Rig-Normalisierung am Client. Echte Roblox-Vektoren/CFrames,
-- Importmodell und Posenmodul nur nachgebaut (kein freigeschaltetes Asset nötig).
local r, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local V, C = r.Vector3.new, r.CFrame.new
local ordner
ordner = function(name)
	return {
		Name = name,
		WaitForChild = function(_, n)
			return ordner(n)
		end,
		Parent = setmetatable({}, {
			__index = function()
				return ordner("Nacht")
			end,
		}),
	}
end
local pose = {
	ORT = { Wurzel = V(0, 0, 0), Huefte = V(0, 4, 0), ["Fuss.R"] = V(0.2, 0.4, 0), ["Fuss.L"] = V(-0.2, 0.4, 0) },
	gedaechtnis = function()
		return {}
	end,
	schritt = function(_, _)
		return {}
	end,
	loese = function(v)
		return v
	end,
	gelenke = function(_)
		return {}
	end,
	gesicht = function()
		return {}
	end,
}
local roan = {
	skelett = function()
		return {}, {}, 1
	end,
	gesicht = function() end,
}
roan.__index = roan
local env = {
	game = {
		GetService = function(_, n)
			return ordner(n)
		end,
	},
	script = { Parent = { Parent = ordner("Client") } },
	require = function(m)
		return if m.Name == "Roan" then roan else pose
	end,
	Vector3 = r.Vector3,
	CFrame = r.CFrame,
}
local mod = luau.load(fs.readFile("src/client/Nacht/RoanVorlage.luau"), { environment = env })()
local function baue(kaputt)
	local teile = {
		{
			Name = "Rumpf",
			IsA = function(_, n)
				return n == "BasePart"
			end,
		},
	}
	for n, p in
		{
			Wurzel = V(0, 0, 0),
			Huefte = V(0, 4, 0),
			["Fuss.R"] = V(0.18, 0.42, 0),
			["Fuss.L"] = V(-0.18, 0.42, 0),
			["Oberschenkel.R"] = V(0.3, 3.9, 0),
			["Oberschenkel.L"] = V(if kaputt then 0.3 else -0.3, 3.9, 0),
		}
	do
		table.insert(teile, {
			Name = n,
			WorldCFrame = C(p),
			IsA = function(_, klasse)
				return klasse == "Bone"
			end,
		})
	end
	local m = {
		GetDescendants = function()
			return teile
		end,
		GetScale = function()
			return 1
		end,
		ScaleTo = function() end,
		GetPivot = function()
			return C(0, 4, 0)
		end,
		PivotTo = function(self, c)
			self.pivot = c
		end,
	}
	return m
end
local schlecht = baue(true)
assert(not pcall(mod.neu, schlecht), "Degenerierter Import erzeugt unbemerkt NaN-Drehung statt Ersatz")
local gut = baue(false)
local stelle = mod.neu(gut)
stelle(C(0, -120, 5), 0, 0.05)
for _, n in { gut.pivot:GetComponents() } do
	assert(math.abs(n) < math.huge, "Valider Import bekommt keine endliche Position")
end
print("RoanVorlage: zusammenfallende Rigachsen abgewiesen, gültige Vorlage in Kreidewelt gestellt.")
