local film = dofile("src/shared/Level/NachsitzenFilm.luau")
local fr = dofile("src/shared/Level/NachsitzenFilmTexte.luau")
local root = "src/client/FilmNachsitzen/"
local zeichne = dofile(root .. "Kreide.luau")
local env = setmetatable({
	script = { Parent = { Kreide = zeichne } },
	require = function(x)
		return x
	end,
}, { __index = _G })
local spuren = assert(loadfile(root .. "Spuren.luau", "t", env))()
for _, name in ipairs({ "init", "Figur", "Tafel" }) do
	assert(loadfile(root .. name .. ".luau"))
end
local function endlich(x)
	assert(math.abs(x) < 100000)
end
for _, spur in pairs(dofile(root .. "Haltung.luau")) do
	local zeit = -1
	for _, p in ipairs(spur) do
		assert(p[1] > zeit)
		zeit = p[1]
		assert(math.abs(p[2] ^ 2 + p[3] ^ 2 + p[4] ^ 2 + p[5] ^ 2 - 1) < 0.0001)
	end
end
local function nah(a, b)
	assert(math.abs(a - b) < 0.00001)
end
local rueck = film.bild("lang", 26).kamera
nah(2 * math.tan(math.rad(rueck.winkel / 2)) * (rueck.ort[3] - 0.908), 4.93 * 0.27)
nah(rueck.ort[1] + 48, 1.42)
nah(rueck.ort[2] - 6.2, 0.36)
local maxzahl = 0
for art, f in pairs(film.Filme) do
	local ende = 0
	for _, s in ipairs(f.einstellungen) do
		assert(s.von == ende and s.bis > s.von)
		if s.text then
			assert(fr[s.text] and s.bis - s.von >= 2.5)
		end
		ende = s.bis
	end
	assert(ende == f.dauer)
	local last = 0
	for i = 0, 24 * f.dauer - 1 do
		local t = i / 24
		local z = film.bild(art, t)
		local c = z.kamera
		local x, y, d = table.unpack(c.ort)
		for _, p in ipairs({ c.ort, c.blick }) do
			for _, v in ipairs(p) do
				endlich(v)
			end
		end
		assert(c.winkel >= 35 and c.winkel <= 50 and d > c.blick[3])
		-- Freie Kamerakorridore im Ausschnitt von 1a. Die Nahaufnahme
		-- von Roan zielt absichtlich auf seine Tafel.
		assert(x > -61 and x < -35 and y < 13 and y > 3 and d > 1.4 and d < 33)
		if z.n == 6 then
			assert(d >= last and x > -47 and y > 5 and c.blick[2] > 5.5)
			last = d
		elseif z.n == 7 then
			assert(x > -46 and d >= 6.8)
		elseif z.n == 8 then
			assert(d > 6.9 and y > 5.6)
		elseif z.n == 10 then
			assert(d > 13.4 and y > 3.1)
		end
		for spieler = 1, (z.n == 9 and 4 or 1) do
			local a, b = spuren(z, spieler)
			maxzahl = math.max(maxzahl, #a + #b)
			for _, liste in ipairs({ a, b }) do
				for _, linie in ipairs(liste) do
					for _, v in ipairs(linie) do
						endlich(v)
					end
				end
			end
			if z.n == 8 and t < 37.18 then
				assert(#b == 0)
			end
			if z.n == 10 and z.t >= 47.6 then
				assert(#a == 0)
			end
		end
	end
end
assert(film.toene[9][1] == 36.4 and film.bild("lang", 36.4).dreh == 0)
local erste = math.ceil(film.schreck * 24) / 24
assert(erste - 36.4 < 0.05 and film.bild("lang", erste).dreh > 0)
assert(film.bild("lang", 36.8).dreh == 1)
assert(film.bild("lang", 38.5).mund == 1)
assert(maxzahl <= 500)
print("Beide Intros, 1296 Zeitpunkte, Spuren, Kamerakorridore und Schreck OK. Maximum", maxzahl)
