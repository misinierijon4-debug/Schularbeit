local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local zeichne = dofile("src/client/FilmNachsitzen/Kreide.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local ende = 0
for i, z in ipairs(film.Filme.lang.einstellungen) do
	assert(z.von == ende and z.stand >= ende and z.stand < z.bis)
	assert((i == 8 and not z.text) or (fr[z.text] and z.bis - z.von >= 2.5))
	ende = z.bis
	local count = 0
	for spieler = 1, 4 do
		local striche = zeichne(i, spieler)
		assert(#striche > 0 and #striche <= 500)
		if i == 9 then
			assert(#striche > count)
		end
		count = #striche
		for _, p in ipairs(striche) do
			assert(#p == 5 and p[5] ~= 0 and (p[5] > 0 or i == 1))
			for _, x in ipairs(p) do
				assert(math.abs(x) < 2000)
			end
		end
	end
end
assert(ende == 48 and film.schreck == 36.4)
print("10 Standbilder, 1–4 Plätze, Zeitgrenzen, Texte und Strichbudget OK")

-- Tafeladapter gegen ein minimales Part-Modell testen, einschließlich Rücksprung.
local pool = {}
local function mul()
	return setmetatable({}, { __mul = mul })
end
local env = setmetatable({
	script = { Parent = { Kreide = zeichne } },
	require = function(x)
		return x
	end,
	Vector3 = {
		new = function(...)
			return { ... }
		end,
	},
	CFrame = { new = mul, Angles = mul },
	Enum = { Material = { Neon = 1 } },
	Color3 = {
		fromRGB = function(...)
			return { ... }
		end,
	},
	Instance = {
		new = function()
			local p = {
				Destroy = function(self)
					self.weg = true
				end,
			}
			pool[#pool + 1] = p
			return p
		end,
	},
}, { __index = _G })
env.math = setmetatable({
	clamp = function(x, a, b)
		return math.max(a, math.min(b, x))
	end,
	atan2 = math.atan,
}, { __index = math })
env.table = setmetatable({
	clear = function(t)
		for k in pairs(t) do
			t[k] = nil
		end
	end,
}, { __index = table })
local tafel = assert(loadfile("src/client/FilmNachsitzen/Tafel.luau", "t", env))().neu({})
for _, i in ipairs({ 4, 6, 7, 8, 9, 10, 1 }) do
	for _, k in ipairs({ 0, 0.1, 0.5, 1, 0.25 }) do
		tafel.stelle(i, 2, mul(), 8.77, 4.93, k)
		local aktiv = 0
		for _, p in ipairs(pool) do
			assert(p.Anchored and not p.CanCollide and not p.CanQuery)
			if p.Transparency < 1 then
				aktiv = aktiv + 1
			end
		end
		assert(aktiv == math.floor(#zeichne(i, 2) * k) and #pool <= 500)
	end
end
tafel.weg()
for _, p in ipairs(pool) do
	assert(p.weg)
end
print("Striche aufbauen, wiederverwenden und entfernen OK (Simulation)")
