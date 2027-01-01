-- Rundenbühne für den Client und die lokale 3D-Vorschau.
-- Jede Pose wird ausschließlich aus dem gemeinsamen Filmzeitpunkt berechnet.
local sin, cos, pi = math.sin, math.cos, math.pi
local atan2 = math.atan2 or math.atan
local function weich(x)
	x = math.max(0, math.min(1, x))
	return x * x * (3 - 2 * x)
end
return function(z, p)
	if z.dunkel then
		return
	end
	local t, n = z.t, z.nr
	local function w(a, b)
		return weich((t - a) / (b - a))
	end
	local function teil(k, m, x, y, d, l, h, b, a, r, c)
		p(k, m, x, y, d, l, h, b, a or 0, r or 0, c or 0)
	end
	local function g(x, y, d, a, r, c)
		teil("+", "", x, y, d, 1, 1, 1, a, r, c)
	end
	local function e()
		teil("-", "", 0, 0, 0, 1, 1, 1)
	end
	local function ei(m, x, y, d, l, h, b, c)
		teil("Kugel", m, x, y, d, l, h, b, 0, 0, c)
	end
	local function box(m, x, y, d, l, h, b, c)
		teil("Block", m, x, y, d, l, h, b, 0, 0, c)
	end
	local function walze(m, x, y, d, l, h, c)
		teil("Walze", m, x, y, d, l, h, l, 0, 0, c)
	end
	local function strebe(m, x, y, d, X, Y, D, b)
		local u, v, f = X - x, Y - y, D - d
		local len = math.sqrt(u * u + v * v + f * f)
		if len < 0.002 then
			return
		end
		g((x + X) / 2, (y + Y) / 2, (d + D) / 2, 0, atan2(u, f), 0)
		teil("Walze", m, 0, 0, 0, b, len, b, atan2(math.sqrt(u * u + f * f), v))
		e()
	end
	local function maske(x, y, d, s, r, a)
		teil("MaskeLacht", "Holz", x, y, d, s, s, s, a, r)
	end
	local function hut(x, y, d, c)
		g(x, y, d, 0, 0, c)
		walze("Filz", 0, 0, 0, 2, 0.105)
		walze("Filz", 0, 0.64, 0, 1.36, 1.24)
		walze("Filz", 0, 1.25, 0, 1.44, 0.085)
		walze("Samt", 0, 0.21, 0, 1.39, 0.32)
		walze("Gold", 0, 0.39, 0, 1.42, 0.04)
		e()
	end
	local function hand(x, y, d, s, c, m, griff)
		g(x, y, d, griff or 0, 0, c)
		ei(m, 0, 0, 0, 0.72 * s, 0.36 * s, 0.83 * s)
		for i = 1, 4 do
			local a = i - 2.5
			ei(m, a * 0.173 * s, (0.49 - 0.041 * math.abs(a)) * s, 0.03 * s, 0.182 * s, 0.62 * s, 0.21 * s, -a * 0.07)
		end
		ei(m, -0.34 * s, 0.12 * s, 0.05 * s, 0.27 * s, 0.62 * s, 0.28 * s, 0.59)
		e()
	end
	local function vorhang(d)
		box("Samt", 0, 7, d - 0.37, 50, 23, 0.3)
		for i = -29, 29 do
			walze("Samt", i * 0.83, 7, d + 0.08 * sin(i * 4), 0.94, 23)
		end
	end
	local function kette(x, y, d, breite, zahl)
		local function punkt(i)
			local a = i / zahl - 0.5
			return x + breite * a, y - 1.52 + 6.08 * a * a
		end
		for i = 1, zahl do
			local u, v = punkt(i - 1)
			local X, Y = punkt(i)
			strebe("Gold", u, v, d, X, Y, d, 0.039)
			ei("Licht", X, Y - 0.06, d, 0.18, 0.18, 0.18)
		end
	end
	local function rang()
		vorhang(-10)
		for i = -2, 2 do
			kette(8 * i, 9.21, -8, 8, 14)
		end
		for j = 0, 2 do
			local y, d = 2 + j * 1.8, -3 - j * 1.67
			box("Samt", 0, y - 1.46, d + 0.82, 42, 1.18, 0.18)
			walze("Gold", 0, y - 0.85, d + 0.95, 0.105, 42, pi / 2)
			for i = -10, 10 do
				local x = i * 1.74 + 0.6 * (j % 2)
				ei("Filz", x, y - 1.18, d, 1.52, 1.82, 0.76)
				ei("Filz", x, y, d, 0.85, 1.11, 0.72)
				if n == 19 and t > 12.6 then
					local a = w(12.6, 14)
					local b = 0.21 + 0.62 * (0.5 + 0.5 * cos(z.schlag + i * 0.52 + j))
					for h = -1, 1, 2 do
						ei("Hand", x + h * b, y - 1.38 + 0.9 * a, d + 0.56, 0.34, 0.56, 0.3, -h * 0.15)
					end
				end
			end
		end
	end
	-- Zweigliedrige Armkette. Die Gelenke bleiben auch während der Übergabe verbunden.
	local function arm(a, spreiz, x, y, d)
		local seite = a == 1 and "L" or "R"
		local sx, sy = 0.86 * a, 5.42
		local ex, ey, ed = 1.13 * a, 4.1, -0.18
		local u, v, f = x - sx, y - sy, d
		local dist = math.sqrt(u * u + v * v + f * f)
		u, v, f = u / dist, v / dist, f / dist
		local ober, unter = 1.35, 2.69
		local l = math.max(1.37, math.min(dist, ober + unter - 0.01))
		local entlang = (l * l + ober * ober - unter * unter) / (2 * l)
		local quer = math.sqrt(math.max(0, ober * ober - entlang * entlang))
		local bx, by, bz = a * (0.2 + spreiz), -0.88, -0.28
		local skalar = u * bx + v * by + f * bz
		bx, by, bz = bx - u * skalar, by - v * skalar, bz - f * skalar
		local norm = math.max(0.0001, math.sqrt(bx * bx + by * by + bz * bz))
		local X = sx + u * entlang + bx * quer / norm
		local Y = sy + v * entlang + by * quer / norm
		local D = f * entlang + bz * quer / norm
		local function richtung(dx, dy, dz)
			return atan2(dx, dz), -atan2(math.sqrt(dx * dx + dz * dz), -dy)
		end
		local yaw, pitch = richtung(X - sx, Y - sy, D)
		local alt, neig = richtung(ex - sx, ey - sy, ed)
		g(sx, sy, 0, 0, yaw, 0)
		g(0, 0, 0, pitch - neig, -alt, 0)
		teil("Arm" .. seite .. "1", "Hasan", -sx, -sy, 0, 1, 1, 1)
		e()
		e()
		yaw, pitch = richtung(x - X, y - Y, d - D)
		g(X, Y, D, 0, yaw, 0)
		g(0, 0, 0, pitch, 0, 0)
		for j = 2, a == 1 and 3 or 2 do
			teil("Arm" .. seite .. j, "Hasan", -ex, -ey, -ed, 1, 1, 1)
		end
		e()
		e()
	end
	local function figur(x, y, d, r, bogen)
		local hinten = n == 19 or n == 22
		g(x, y, d, 0, r, 0)
		for _, k in ipairs({ "BeinL1", "BeinL2", "BeinR1", "BeinR2", "FussL", "FussR" }) do
			teil(k, "Hasan", 0, 0, 0, 1, 1, 1)
		end
		g(0, 3.27, 0, bogen or 0, 0, 0)
		g(0, -3.27, 0)
		for _, k in ipairs({ "Rumpf", "Schoesse", "Trophaeen" }) do
			if not hinten or k ~= "Trophaeen" then
				teil(k, "Hasan", 0, 0, 0, 1, 1, 1)
			end
		end
		for a = -1, 1, 2 do
			if z.id == 1 then
				local f = w(4.53, 5.52)
				arm(a, 1.06 - 0.61 * f, a * (3.68 - 1.05 * f), 3.84 - 1.64 * f + 0.16 * sin(3 * t + a), 0.37)
			elseif n == 16 then
				local v = 1 - z.klatsch
				arm(a, 0.37 + 0.14 * v, a * (0.19 + 2.05 * v), 5.18 - 0.39 * v, 2.25)
			elseif n == 19 and a == -1 then
				arm(a, 0.15 + 0.68 * z.gabe, -1.33 - 1.56 * z.gabe, 1.6 + 3.53 * z.gabe, -0.21 - 1.58 * z.gabe)
			elseif n == 19 and a == 1 then
				local hoch = w(8.61, 10.08)
				arm(a, 0.13, 1.44, 1.68 + 3.87 * hoch - 3.06 * z.ab, 0.28 + 1.33 * hoch - 2.5 * z.ab)
			elseif z.id == 2 and a == 1 then
				arm(a, 0.32, 1.52, 2.2 + 2.53 * z.reichen, 2.61)
			else
				arm(a, 0.13 + 0.08 * sin(z.schlag / 3), a * 1.43, 1.46, 0.12)
			end
		end
		-- Niemals das echte Gesicht zeigen. In der Erlösung gibt es nur die Hinterkopfsilhouette.
		if hinten then
			ei("Haar", 0, 6.86, 0, 1.26, 1.58, 1.18)
			for i = 1, 18 do
				ei(
					"Filz",
					0.5 * sin(i * 0.349),
					6.8,
					0.51 * cos(i * 0.349),
					0.31,
					1.22 + 0.16 * cos(i),
					0.31,
					0.08 * sin(i)
				)
			end
			if n == 22 then
				hut(0.67 * z.fall, 7.34 + 0.57 * z.fall, 0, -0.6 * z.fall)
			end
		else
			local dreh = z.dreh or 0.11 * sin(t * 2.5)
			g(0, 6.19, 0, 0.04 * sin(t * 3), dreh, 0.085 * sin(t * 2))
			teil("Kopf", "Maske", 0, -6.19, 0, 1, 1, 1)
			teil("Kiefer", "Maske", 0, -6.19 - 0.06 * (1 + cos(z.schlag)), 0, 1, 1, 1)
			teil("Glut", "Rotlicht", 0, -6.19, 0, 1, 1, 1)
			e()
		end
		e()
		e()
		e()
	end
	local function gast(i, x, y, d, um)
		teil("Gast" .. i, "Spieler", x, y, d, 1, 1, 1, 0, um and pi or 0)
	end
	box("Boden", 0, -0.14, 0, 160, 0.26, 160)
	if z.id == 1 then
		vorhang(-18)
		for j = -3, 3 do
			kette(j * 9, 12.3, -7, 9, 13)
		end
		g(0, 0, 0, 0, z.rad, 0)
		teil("Karussell", "Karte", 0, 0, 0, 1, 1, 1)
		for i = 1, 48 do
			local a = i * pi / 24
			ei("Licht", 15.24 * sin(a), 11.63, 15.24 * cos(a), 0.32, 0.32, 0.32)
		end
		e()
		local h = z.hoehe
		if h < 4 then
			figur(0.25 * sin(3 * t) * (1 - w(4, 4.63)), h, 14.6, 0.14 * sin(t), z.bogen)
		end
		if t < 5.26 then
			for a = -1, 1, 2 do
				local v = math.min(12.9, 3.90 + h + 9 * w(4.61, 5.26))
				strebe("Licht", a * 3.52, v, 15, a * 3.84, 13, 15, 0.029)
				strebe("Gold", a * 1.72, math.min(12.7, v + 1.17), 14.53, a * 1.83, 13, 14.53, 0.038)
			end
		end
	elseif z.id == 2 then
		vorhang(-3.7)
		for j = 0, 8 do
			local y = 0.75 + 1.63 * j
			walze("Gold", 0, y + 0.71, -2.8, 0.075, 36, pi / 2)
			for i = -13, 13 do
				if not (j == 3 and (i == 0 or i == 1)) then
					maske(1.24 * i, y, -2.43, 1.12, 0.087 * sin(i * j + t))
				end
			end
		end
		for i = 0, 1 do
			local x = i * 1.34
			walze("Gold", x, 6.31, -1.91, 0.087, 1.06)
			for j = 0, 11 do
				local a = j * pi / 12
				strebe(
					"Gold",
					x + 0.21 * (1 - cos(a)),
					5.82 - 0.22 * sin(a),
					-1.91,
					x + 0.21 * (1 - cos(a + pi / 12)),
					5.82 - 0.22 * sin(a + pi / 12),
					-1.91,
					0.094
				)
			end
		end
		maske(0, 5.58, -1.44, 1.91, 0.05 * sin(t * 4))
		local f = w(1.37, 3.23)
		figur(-3.39 + 1.73 * f, 0, 0, 0.49 - 0.26 * f, 0.13 * f)
		for i = 0, 2 do
			local a = w(1.41 + i * 0.3, 2.28 + i * 0.3)
			if a > 0 and a < 1 then
				maske(0.12 - 2.27 * a, 4.4 + 1.27 * sin(pi * a), 2.54, 1.37, -2 * a)
			end
		end
		local h = z.reichen
		if h > 0 then
			g(0.31 + 0.3 * h, 2.21 + 3.57 * h, 2.55 + 1.09 * h, 0, 0.73 * (1 - h), -0.12 * sin(t * 3))
			teil("Angebot", "Papier", 0, 0, 0, 1.32, 1.62, 0.53)
			hand(0.48, -0.63, 0, 0.8, -0.42, "Filz")
			strebe("Filz", 0.52, -0.76, -0.12, -0.14, -1.21, -1.29, 0.28)
			e()
		end
	elseif z.id == 3 then
		rang()
		if n == 15 then
			gast(z.wahl, 0, 0, 0, true)
			maske(0, 4.49, 0.61, 1.52)
			local weg = {
				{ -0.05, 5.22 },
				{ 0.07, 4.98 },
				{ -0.1, 4.83 },
				{ 0.03, 4.65 },
				{ -0.03, 4.47 },
				{ 0.18, 4.33 },
				{ 0.05, 4.22 },
				{ 0.12, 4.03 },
				{ 0.07, 3.71 },
			}
			for i = 1, #weg - 1 do
				local a, b = weg[i], weg[i + 1]
				local u = math.max(0, math.min(1, 8 * z.riss - i + 1))
				strebe("Rotlicht", a[1], a[2], 1.16, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, 1.16, 0.034)
			end
		else
			local f = z.auf
			figur(0, 0, 0, 0, 0.99 * (1 - f))
			for a = -1, 1, 2 do
				for i = 1, 22 do
					local u = w(2.1, 3.65 + i * 0.12)
					local x = a * (0.22 + u * (2.33 + 2.06 * math.abs(sin(i * 2.06))))
					local y = 4.43 + cos(i * 3.4) * (0.52 + u * 3.76) + sin(u * pi) * 1.3 - 6 * u * u
					if y > 0.04 then
						teil(
							"Block",
							"Creme",
							x,
							y,
							2.06 + 1.43 * u * sin(i),
							0.12 + 0.117 * cos(i),
							0.38,
							0.047,
							u * i,
							a * u * 6,
							i * u
						)
					end
				end
			end
		end
	elseif z.id == 4 then
		rang()
		figur(0, 0, 0, 0, 0.08 * sin(t))
	elseif z.id == 5 then
		rang()
		if n == 22 then
			figur(-0.91 * z.fall, -0.2 * z.fall, 0, pi, 0.67 * z.fall)
		elseif n == 18 then
			local a = w(1.68, 3.76)
			hut(-1.27 + 3.33 * a, 1.01 + 1.78 * (1 - a) + 0.37 * math.abs(sin(t * 7)) * (1 - a), 0, 1.42 * a)
			local h = z.hilfe
			local x, y = -1.07 + 0.51 * h, 0.47 + 0.35 * h + 2.14 * z.hoch
			strebe("Samt", -5, 0.34, 0.14, x - 0.19, y, 0.14, 0.68)
			walze("Gold", x - 0.37, y, 0.14, 0.75, 0.15, pi / 2)
			hand(x, y, 0.14, 0.82, -1.15, "Filz", -0.12)
			local X, Y = 4.75 - 4.66 * h, 3.43 - 2.48 * h + 2.14 * z.hoch
			strebe("Blau", 3, 3.92, 2.62, X, Y, 0.34, 0.51)
			hand(X, Y, 0.34, 0.87, 2.08, "Creme", 0.17)
		else
			local h = z.hoch
			figur(-1.24, -1.13 * (1 - h), 0, pi, 0.59 * (1 - h))
			local a = z.ab
			if a > 0.05 then
				maske(-1.24 - 1.54 * a, 6.76 - 3.69 * a, -0.78 + 1.51 * a, 1.41, pi * (1 - a), 0.21 * sin(4 * a))
			end
			if z.gabe > 0 then
				g(-0.24 + 1.67 * z.gabe, 1.73 + 3.55 * z.gabe, 0.27 + 1.55 * z.gabe, 0.12, 0.17, 0)
				for i = -1, 1, 2 do
					for j = 0, 1 do
						box("Kakao", i * 0.249, 0.19 + j * 0.48, 0, 0.474, 0.455, 0.19)
						box("Kakao", i * 0.249, 0.19 + j * 0.48, 0.103, 0.38, 0.36, 0.052)
					end
				end
				box("Gold", 0, -0.025, 0, 1.02, 0.33, 0.27)
				e()
			end
		end
	else
		if n == 23 then
			for j = -3, 3 do
				kette(j * 9, 8, -19, 9, 13)
			end
			for j = -2, 2 do
				kette(j * 8, 7, -13, 8, 17)
			end
			for i = 1, z.spieler do
				local a = sin(t * 14 + i)
				local d = 15 - 18 * w(-0.43, 3.87) + 0.32 * i
				g(
					(i - (z.spieler + 1) / 2) * math.min(2.6, 7 / z.spieler),
					0.12 * math.abs(a),
					d,
					0.12,
					0.08 * a,
					0.047 * a
				)
				gast(i, 0, 0, 0, false)
				e()
			end
			for a = -1, 1, 2 do
				for i = 0, 5 do
					local d = 15 - i * 5
					walze("Samt", a * 4.8, 5, d, 0.75, 10)
					for j = 1, 10 do
						ei("Rotlicht", a * 4.8, j, d + 0.4, 0.16, 0.16, 0.16)
					end
				end
			end
			for i = 0, 23 do
				local a = pi * i / 23
				g(4.84 * cos(a), 5.2 + 3.42 * sin(a), 8, 0, 0, a)
				box("Samt", 0, 0, 0, 1.41, 1.1, 1)
				ei("Licht", 0, 0, 0.61, 0.29, 0.29, 0.29)
				ei("Creme", -0.71, 0, 0, 1.34, 0.48, 0.51)
				e()
			end
		elseif n == 20 then
			vorhang(-4)
			local rand = 3.67 + 0.49 * (z.spieler - 2)
			for a = -1, 1, 2 do
				box("Gold", a * rand, 4.1, 1, 0.24, 6, 0.32)
				for j = 1, 10 do
					ei("Rotlicht", a * rand, 1 + j * 0.58, 1.23, 0.21, 0.21, 0.21)
				end
				box("Gold", 0, 4.15 + 2.35 * a, 1, rand * 2, 0.16, 0.38)
				gast(a == 1 and z.spieler or 1, a * 3.52, 0, 3.55, false)
			end
			for i = 1, z.spieler do
				local x = (i - (z.spieler + 1) / 2) * math.min(2.64, 8 / z.spieler)
				gast(i, x, 0, 0, true)
				if z.maske > 0.5 then
					maske(x, 4.58, 0.56, 1.34, 0.07 * sin(i + t))
				end
			end
		else
			vorhang(-6)
			local function zuschauer(x, y, d, spieler)
				local f = 0.5 + 0.5 * cos(z.schlag)
				if spieler then
					gast(spieler, x, y - 4.58, d, true)
				else
					ei("Filz", x, y, d, 1.15, 1.21, 0.88)
					ei("Filz", x, y - 1.57, d, 1.84, 2.48, 1.12)
				end
				maske(x, y + 0.047 * f, d + 0.55, 1.32)
				for a = -1, 1, 2 do
					local X = x + a * (0.09 + 0.68 * (1 - f))
					strebe("Filz", x + 0.84 * a, y - 1.88, d + 0.51, X, y - 1.18, d + 1.03, 0.32)
					g(X, y - 1.04, d + 1.03, 0, -a * (0.42 + 0.78 * f), 0)
					hand(0, 0, 0, 0.59, -a * 0.16, "Creme", 0.07)
					e()
				end
			end
			for j = -1, 1 do
				local y, d = 4.65 + j * 2.42, -j * 2.58
				for i = -4, 4 do
					if j ~= 0 or math.abs(i) >= math.ceil(z.spieler / 2) + 1 then
						zuschauer(i * 2.55 + 0.6 * (j % 2), y, d)
					end
				end
				box("Samt", 0, y - 2.46, d + 1.35, 28, 1.19, 0.17)
				walze("Gold", 0, y - 1.86, d + 1.46, 0.1, 28, pi / 2)
			end
			for i = 1, z.spieler do
				zuschauer((i - (z.spieler + 1) / 2) * 2.47, 4.65, 0, i)
			end
		end
	end
end
