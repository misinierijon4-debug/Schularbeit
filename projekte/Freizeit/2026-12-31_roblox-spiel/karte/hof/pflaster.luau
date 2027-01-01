-- Nasses Kopfsteinpflaster mit echten Löchern für die Pfützen. Unter dem Wasser liegt eine gespiegelte Kopie der
-- hellsten und größten Teile. So stimmt die Spiegelung aus jedem Blickwinkel, auch auf dem Handy und ohne Hochladen.
local r = require("@lune/roblox")
local C, rgb = r.CFrame, r.Color3.fromRGB
local sin, cos, pi = math.sin, math.cos, math.pi
local STEIN, WASSER = rgb(74, 74, 80), rgb(40, 47, 62)
local REIHE = 0.9 -- Tiefe einer Steinreihe neben der Pfütze
local BREITE = 1.3 -- so breit ist der Kranz aus Steinen um sie herum

return function(h)
	local part, zier, zufall, ton = h.part, h.zier, h.zufall, h.ton
	local api = {}
	local function platte(x1, x2, z1, z2)
		if x2 - x1 > 0.02 and z2 - z1 > 0.02 then
			local p = part("Pflaster", (x1 + x2) / 2, -0.15, (z1 + z2) / 2, x2 - x1, 0.3, z2 - z1, STEIN, "Cobblestone")
			p.Reflectance = 0.06
			p.CastShadow = false
		end
	end
	-- Ein einzelner Stein, der aus dem Pflaster ragt
	function api.stein(x, z, gross, hoch, richtung)
		local g = gross or zufall(0.7, 1.15)
		local p =
			zier("Stein", x, 0, z, g * zufall(1, 1.5), hoch or zufall(0.1, 0.24), g * 0.8, ton(STEIN, 0.3), "Slate")
		p.CFrame *= C.Angles(zufall(-0.09, 0.09), richtung or zufall(0, pi), zufall(-0.09, 0.09))
		p.CastShadow = false
		p.Reflectance = 0.05
		return p
	end
	-- Rand einer Pfütze: unregelmäßig, aber bei jedem Bau gleich
	local function rand(pf)
		local a, b = zufall(0, 6), zufall(0, 6)
		return function(w)
			return 1 + 0.16 * sin(2 * w + a) + 0.11 * sin(3 * w + b) + 0.05 * sin(5 * w + a)
		end,
			pf[3] / 2 / 1.2,
			pf[4] / 2 / 1.2
	end
	-- flaeche = { x1, x2, z1, z2 }, pfuetzen = Liste aus { x, z, breit, tief }
	function api.boden(flaeche, pfuetzen)
		local rechtecke = { flaeche }
		for _, pf in pfuetzen do
			local reihen = math.ceil(pf[4] / REIHE)
			local a1, a2 = pf[1] - pf[3] / 2, pf[1] + pf[3] / 2
			local b1, b2 = pf[2] - reihen * REIHE / 2, pf[2] + reihen * REIHE / 2
			local neu = {}
			for _, q in rechtecke do
				if q[1] >= a2 or q[2] <= a1 or q[3] >= b2 or q[4] <= b1 then
					table.insert(neu, q)
					continue
				end
				for _, t in
					{
						{ q[1], q[2], q[3], math.max(q[3], b1) },
						{ q[1], q[2], math.min(q[4], b2), q[4] },
						{ q[1], math.max(q[1], a1), math.max(q[3], b1), math.min(q[4], b2) },
						{ math.min(q[2], a2), q[2], math.max(q[3], b1), math.min(q[4], b2) },
					}
				do
					if t[2] - t[1] > 0.02 and t[4] - t[3] > 0.02 then
						table.insert(neu, t)
					end
				end
			end
			rechtecke = neu
			local form, hx, hz = rand(pf)
			for i = 1, reihen do
				local z = b1 + (i - 0.5) * REIHE
				local links, rechts = math.huge, -math.huge
				for k = 0, 71 do
					local w = k * pi / 36
					local d = form(w)
					if math.abs(pf[2] + sin(w) * (hz * d + 0.55) - z) < REIHE * 0.6 then
						local x = pf[1] + cos(w) * (hx * d + 0.55)
						links, rechts = math.min(links, x), math.max(rechts, x)
					end
				end
				if links > rechts then
					links, rechts = pf[1], pf[1]
				end
				platte(a1, math.max(a1, links), z - REIHE / 2, z + REIHE / 2)
				platte(math.min(a2, rechts), a2, z - REIHE / 2, z + REIHE / 2)
			end
			local wasser = part("Pfütze", pf[1], -0.1, pf[2], a2 - a1, 0.1, b2 - b1, WASSER, "Glass")
			wasser.Transparency = 0.55
			wasser.Reflectance = 0.1
			wasser.CastShadow = false
			-- Man steht auf Höhe der Steine, nicht im Wasser
			local halt = part("Halt", pf[1], -0.15, pf[2], a2 - a1, 0.3, b2 - b1, WASSER)
			halt.Transparency, halt.CastShadow = 1, false
			-- Kranz aus Steinreihen quer zum Rand: So wird die Kante rund statt gezackt
			local n = math.floor((pf[3] + pf[4]) * 1.6)
			for k = 1, n do
				local w1, w2 = (k - 1) * 2 * pi / n, k * 2 * pi / n
				local d1, d2 = form(w1), form(w2)
				local ax, az = pf[1] + cos(w1) * hx * d1, pf[2] + sin(w1) * hz * d1
				local bx, bz = pf[1] + cos(w2) * hx * d2, pf[2] + sin(w2) * hz * d2
				local laenge = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
				local stein = zier("Randstein", 0, 0, 0, laenge + 0.5, 0.3, BREITE, ton(STEIN, 0.08), "Cobblestone")
				stein.CFrame = C.new((ax + bx) / 2, -0.135 + k % 2 * 0.008, (az + bz) / 2)
					* C.Angles(0, -math.atan2(bz - az, bx - ax), 0)
					* C.new(0, 0, -BREITE / 2)
				stein.Reflectance, stein.CastShadow = 0.06, false
			end
			for _ = 1, 3 do -- einzelne Steine stehen vor
				local w = zufall(0, 2 * pi)
				api.stein(pf[1] + cos(w) * hx * 1.12, pf[2] + sin(w) * hz * 1.12)
			end
		end
		for _, q in rechtecke do
			platte(table.unpack(q))
		end
	end
	-- Gespiegelte Kopie unter dem Hof. Nur Blöcke, Zylinder und Eier, die sind in sich spiegelgleich
	-- mitRolle: Der Client verändert die Kopie dann genauso wie das Vorbild
	function api.spiegel(teile, mitRolle)
		for _, p in teile do
			local c = p:Clone()
			for _, kind in c:GetChildren() do
				if kind.ClassName ~= "SpecialMesh" then
					kind:Destroy()
				end
			end
			for name in c:GetAttributes() do
				if not mitRolle or name ~= "Rolle" then
					c:SetAttribute(name, nil)
				end
			end
			c.Name = "Spiegelbild"
			c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow = false, false, false, false
			local x, y, z, a, b, d, e, f, g, i, j, k = p.CFrame:GetComponents()
			c.CFrame = C.new(x, -y, z, a, -b, d, -e, f, -g, i, -j, k)
			c.Parent = h.raum()
		end
	end
	-- Nasses Laub, flach auf den Steinen
	function api.laub(x, z, weite, anzahl)
		for _ = 1, anzahl do
			local w, d = zufall(0, 2 * pi), weite * math.sqrt(zufall(0, 1))
			local farbe = zufall(0, 1) > 0.5 and rgb(112, 62, 24) or rgb(92, 76, 30)
			local p =
				zier("Blatt", x + cos(w) * d, 0.1, z + sin(w) * d * 0.7, 0.5, 0.03, 0.32, ton(farbe, 0.35), "Fabric")
			p.CFrame *= C.Angles(zufall(-0.2, 0.2), zufall(0, 6), zufall(-0.25, 0.25))
			p.CastShadow = false
		end
	end
	return api
end
