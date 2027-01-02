-- Hasans Landkarte: wo er gehen kann, wie er hinkommt und wer wen sieht. Gerechnet wird nur mit den festen Teilen der
-- Karte, ohne Physik und ohne die Wegsuche von Roblox. So bleibt er nirgends hängen, und die Tests laufen mit demselben Weg.
local V = Vector3.new
local flach = V(1, 0, 1)
local M = { SCHRITT = 1.5, BREIT = 1.35 }
local X0, X1, Z0, Z1 = -88, 88, -78, 78

-- Alles Feste, was höher ist als eine Stufe und tiefer hängt als Hasans Kopf
local function kaesten(karte)
	local liste = {}
	for _, p in karte:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			local c, g = p.CFrame, p.Size / 2
			local hoch = math.abs(c.UpVector.Y) * g.Y + math.abs(c.RightVector.Y) * g.X + math.abs(c.LookVector.Y) * g.Z
			if c.Position.Y + hoch > 1.3 and c.Position.Y - hoch < 6.5 then
				-- Zylinder liegen mit der Achse auf X
				table.insert(liste, {
					teil = p,
					mitte = c.Position,
					rechts = c.RightVector,
					oben = c.UpVector,
					hinten = -c.LookVector,
					x = g.X,
					y = g.Y,
					z = g.Z,
					weite = g.Magnitude,
				})
			end
		end
	end
	return liste
end

-- Abstand eines Punktes vom Kasten, 0 = darin
local function abstand(k, ort)
	local d = ort - k.mitte
	local x = math.max(0, math.abs(d:Dot(k.rechts)) - k.x)
	local y = math.max(0, math.abs(d:Dot(k.oben)) - k.y)
	local z = math.max(0, math.abs(d:Dot(k.hinten)) - k.z)
	return math.sqrt(x * x + y * y + z * z)
end

-- Schneidet die Strecke den Kasten?
local function trifft(k, von, hin)
	local d = von - k.mitte
	local t0, t1 = 0, 1
	for i = 1, 3 do
		local achse = i == 1 and k.rechts or i == 2 and k.oben or k.hinten
		local halb = i == 1 and k.x or i == 2 and k.y or k.z
		local a, b = d:Dot(achse), hin:Dot(achse)
		if math.abs(b) < 1e-6 then
			if math.abs(a) > halb then
				return false
			end
		else
			local u, v = (-halb - a) / b, (halb - a) / b
			if u > v then
				u, v = v, u
			end
			t0, t1 = math.max(t0, u), math.min(t1, v)
			if t0 > t1 then
				return false
			end
		end
	end
	return true, t0
end

function M.neu(karte)
	local api = { offen = {} } -- offen: Türen, durch die man gerade sehen kann (Teil -> true)
	local liste = kaesten(karte)
	local S = M.SCHRITT
	local breit, tief = math.floor((X1 - X0) / S) + 1, math.floor((Z1 - Z0) / S) + 1
	local zu = table.create(breit * tief, false)
	local function ort(nr)
		local ix, iz = (nr - 1) % breit, (nr - 1) // breit
		return V(X0 + ix * S, 0, Z0 + iz * S)
	end
	local function zelle(p)
		local ix, iz = math.round((p.X - X0) / S), math.round((p.Z - Z0) / S)
		if ix < 0 or iz < 0 or ix >= breit or iz >= tief then
			return nil
		end
		return iz * breit + ix + 1
	end
	for _, k in liste do
		local w = k.weite + M.BREIT
		for iz = math.max(0, math.ceil((k.mitte.Z - w - Z0) / S)), math.min(tief - 1, math.floor((k.mitte.Z + w - Z0) / S)) do
			for ix = math.max(0, math.ceil((k.mitte.X - w - X0) / S)), math.min(breit - 1, math.floor((k.mitte.X + w - X0) / S)) do
				local nr = iz * breit + ix + 1
				if not zu[nr] then
					local x, z = X0 + ix * S, Z0 + iz * S
					for _, y in { 1.8, 3.6, 5.4 } do
						if abstand(k, V(x, y, z)) < M.BREIT then
							zu[nr] = true
							break
						end
					end
				end
			end
		end
	end
	-- Nur was vom Startplatz aus erreichbar ist, zählt. Sonst schickt man ihn in eine eingemauerte Ecke
	local da = table.create(breit * tief, false)
	local reihe, vorn = { zelle(V(0, 0, 50)) :: number }, 1
	da[reihe[1]] = true
	while vorn <= #reihe do
		local nr = reihe[vorn]
		vorn += 1
		local ix, iz = (nr - 1) % breit, (nr - 1) // breit
		for _, n in
			{
				ix > 0 and nr - 1 or 0,
				ix < breit - 1 and nr + 1 or 0,
				iz > 0 and nr - breit or 0,
				iz < tief - 1 and nr + breit or 0,
			}
		do
			if n > 0 and not zu[n] and not da[n] then
				da[n] = true
				table.insert(reihe, n)
			end
		end
	end
	api.plaetze = #reihe

	function api.frei(p)
		local nr = zelle(p)
		return nr ~= nil and da[nr]
	end
	-- Der nächste Platz, an dem Hasan stehen kann
	function api.nah(p)
		local nr = zelle(V(math.clamp(p.X, X0, X1), 0, math.clamp(p.Z, Z0, Z1)))
		if da[nr] then
			return p * flach, nr
		end
		local ix, iz = (nr - 1) % breit, (nr - 1) // breit
		for r = 1, 12 do
			local bester, weit
			for dz = -r, r do
				for dx = -r, r do
					if math.max(math.abs(dx), math.abs(dz)) == r then
						local x, z = ix + dx, iz + dz
						local n = z * breit + x + 1
						if x >= 0 and z >= 0 and x < breit and z < tief and da[n] then
							local d = (ort(n) - p * flach).Magnitude
							if not weit or d < weit then
								bester, weit = n, d
							end
						end
					end
				end
			end
			if bester then
				return ort(bester), bester
			end
		end
		return nil
	end
	function api.zufall(zufall)
		return ort(reihe[math.clamp(math.floor(zufall(1, #reihe + 0.999)), 1, #reihe)])
	end
	-- Kann er geradeaus gehen?
	function api.gerade(a, b)
		local hin = (b - a) * flach
		local n = math.ceil(hin.Magnitude / 0.6)
		for i = 0, n do
			local nr = zelle(a + hin * (i / math.max(n, 1)))
			if not nr or not da[nr] then
				return false
			end
		end
		return true
	end
	-- Sieht man von a nach b? Übersprungen wird, was gerade offen steht
	function api.sicht(a, b)
		local hin = b - a
		for _, k in liste do
			if not api.offen[k.teil] and trifft(k, a, hin) then
				return false
			end
		end
		return true
	end
	-- Wie weit fliegt etwas von a in Richtung hin, bevor es anstößt? 1 = ganz
	function api.strahl(a, hin)
		local nah = 1
		for _, k in liste do
			if not api.offen[k.teil] then
				local da2, t = trifft(k, a, hin)
				if da2 then
					nah = math.min(nah, t)
				end
			end
		end
		return nah
	end

	-- Wegsuche (A*) über die Plätze, danach werden unnötige Ecken begradigt
	function api.weg(a, b)
		local pa, start = api.nah(a)
		local pb, ziel = api.nah(b)
		if not pa or not pb then
			return nil
		end
		if api.gerade(pa, pb) then
			return { pb }
		end
		local zx, zz = (ziel - 1) % breit, (ziel - 1) // breit
		local function rest(nr)
			local dx, dz = math.abs((nr - 1) % breit - zx), math.abs((nr - 1) // breit - zz)
			return math.max(dx, dz) + 0.414 * math.min(dx, dz)
		end
		local kosten, von, fertig = { [start] = 0 }, {}, {}
		local halde, wert = { start }, { rest(start) }
		local function rein(nr, w)
			local i = #halde + 1
			halde[i], wert[i] = nr, w
			while i > 1 do
				local e = i // 2
				if wert[e] <= w then
					break
				end
				halde[i], wert[i] = halde[e], wert[e]
				i = e
			end
			halde[i], wert[i] = nr, w
		end
		local function raus()
			local oben, n = halde[1], #halde
			local nr, w = halde[n], wert[n]
			halde[n], wert[n] = nil, nil
			n -= 1
			if n > 0 then
				local i = 1
				while true do
					local k = i * 2
					if k > n then
						break
					end
					if k < n and wert[k + 1] < wert[k] then
						k += 1
					end
					if wert[k] >= w then
						break
					end
					halde[i], wert[i] = halde[k], wert[k]
					i = k
				end
				halde[i], wert[i] = nr, w
			end
			return oben
		end
		while #halde > 0 do
			local nr = raus()
			if nr == ziel then
				break
			end
			if not fertig[nr] then
				fertig[nr] = true
				local ix, iz = (nr - 1) % breit, (nr - 1) // breit
				for dz = -1, 1 do
					for dx = -1, 1 do
						local x, z = ix + dx, iz + dz
						local n = z * breit + x + 1
						if
							(dx ~= 0 or dz ~= 0)
							and x >= 0
							and z >= 0
							and x < breit
							and z < tief
							and da[n]
							and not fertig[n]
							and da[iz * breit + x + 1]
							and da[z * breit + ix + 1]
						then
							local neu = kosten[nr] + (dx ~= 0 and dz ~= 0 and 1.414 or 1)
							if not kosten[n] or neu < kosten[n] then
								kosten[n], von[n] = neu, nr
								rein(n, neu + rest(n))
							end
						end
					end
				end
			end
		end
		if not von[ziel] then
			return nil
		end
		local punkte, nr = { pb }, von[ziel]
		while nr do
			table.insert(punkte, 1, ort(nr))
			nr = von[nr]
		end
		punkte[1] = pa
		local weg, i = {}, 1
		while i < #punkte do
			local j = math.min(#punkte, i + 40)
			while j > i + 1 and not api.gerade(punkte[i], punkte[j]) do
				j -= 1
			end
			table.insert(weg, punkte[j])
			i = j
		end
		return weg, kosten[ziel] * S
	end

	-- Nur für die Ansicht: Zeilen von Nord nach Süd
	function api.bild()
		local zeilen = {}
		for iz = 0, tief - 1 do
			local z = {}
			for ix = 0, breit - 1 do
				local nr = iz * breit + ix + 1
				table.insert(z, da[nr] and "." or zu[nr] and "#" or "~")
			end
			table.insert(zeilen, string.format("%4d ", Z0 + iz * S) .. table.concat(z))
		end
		return table.concat(zeilen, "\n")
	end
	return api
end

return M
