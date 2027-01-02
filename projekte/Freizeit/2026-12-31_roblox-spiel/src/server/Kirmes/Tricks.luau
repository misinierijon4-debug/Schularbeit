-- Hasans zwei Tricks „Licht aus“ und „Pappfigur“ und die Spuren, die sie hinterlassen.
-- Eine Spur verrät nur, wer bei dem Trick in der Nähe stand. Das konnte jeder sehen: Mehr weiß auch der Server nicht zu sagen.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local S = Zahlen.SPUR
local flach = Vector3.new(1, 0, 1)
local BUNT = {
	Color3.fromRGB(216, 52, 44),
	Color3.fromRGB(232, 185, 58),
	Color3.fromRGB(233, 226, 208),
	Color3.fromRGB(63, 127, 192),
}
local M = {}

-- o: wo = { lichter, pappfiguren } oder nil, wenn der Akt eigene Tricks hat (trickziel), karte, eltern, zufall(a, b), sende(name, daten) an alle, orte(): { [id] = Ort } aller, die man sehen kann
function M.neu(o)
	local api = { spuren = {} }
	local anzahl = 0
	-- Drei Pappfiguren stehen in der Gasse: die eigene und zwei geborgte
	local figuren, geborgt = {}, {}
	for i, nr in o.wo and { 14, 13, 16 } or {} do
		local modell = o.karte:FindFirstChild("Pappfigur_" .. nr, true)
		if modell then
			geborgt[modell] = modell:GetPivot()
			figuren[#figuren + 1] = { modell = modell, platz = i, ruhe = modell.Standfuss.CFrame }
		end
	end
	local function ort(platz)
		local p = o.wo.pappfiguren[platz]
		return Vector3.new(p[1], 0, p[2])
	end
	local function stelle(f, platz)
		f.platz = platz
		local z = ort(platz)
		-- schaut immer in die Mitte der Gasse
		local soll = CFrame.lookAt(z, z + Vector3.new(0, 0, z.Z > 40 and 1 or -1)) + Vector3.new(0, 0.06, 0)
		f.modell:PivotTo(soll * f.modell.Standfuss.CFrame:ToObjectSpace(f.modell:GetPivot()))
	end
	for _, f in figuren do
		stelle(f, f.platz)
	end

	-- Das nächste Ziel für einen Trick in dieser Reichweite oder nil
	function api.ziel(wo, weite)
		local bestes, nah
		local function pruefe(art, punkt, figur)
			local d = ((punkt - wo) * flach).Magnitude
			if d <= weite and (not nah or d < nah) then
				bestes, nah = { art = art, ort = punkt, figur = figur }, d
			end
		end
		for _, l in o.wo.lichter do
			pruefe("Licht", Vector3.new(l[1], 0, l[2]))
		end
		for _, f in figuren do
			pruefe("Pappfigur", ort(f.platz), f)
		end
		return bestes
	end

	local function fleck(modell, cf, groesse, farbe, stoff)
		local p = Instance.new("Part")
		p.Name = "Spur"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size, p.CFrame, p.Color, p.Material = groesse, cf, farbe, stoff
		p.Parent = modell
		return p
	end
	local function spur(art, wo, bis)
		anzahl += 1
		local modell = Instance.new("Model")
		modell.Name = "Spur" .. anzahl
		if art == "Licht" or art == "Weiche" or art == "Spiegel" then
			for i = 1, 36 do
				local a, r = o.zufall(0, 6.28), 2.6 * math.sqrt(o.zufall(0, 1))
				fleck(
					modell,
					CFrame.new(wo + Vector3.new(r * math.cos(a), 0.1 + i * 0.002, r * math.sin(a)))
						* CFrame.Angles(0, o.zufall(0, 3), 0),
					Vector3.new(0.34, 0.03, 0.2),
					BUNT[i % #BUNT + 1],
					Enum.Material.SmoothPlastic
				)
			end
		else
			local hin = (bis - wo) * flach
			local lang = math.min(hin.Magnitude, 7)
			for _, seite in { -0.7, 0.7 } do
				fleck(
					modell,
					CFrame.lookAt(wo, wo + hin) * CFrame.new(seite, 0.1, -lang / 2),
					Vector3.new(0.32, 0.03, lang),
					Color3.fromRGB(150, 118, 78),
					Enum.Material.Wood
				)
			end
		end
		modell:SetAttribute("Spur", anzahl)
		modell:SetAttribute("Ort", wo)
		modell:SetAttribute("Anteil", 0)
		modell.Parent = o.eltern
		local zeugen = {}
		for id, punkt in o.orte() do
			if ((punkt - wo) * flach).Magnitude <= S.zeugen then
				table.insert(zeugen, id)
			end
		end
		table.sort(zeugen)
		api.spuren[anzahl] = { modell = modell, ort = wo, zeugen = zeugen, rest = S.bleibt, zeit = {}, gesehen = false }
		return api.spuren[anzahl]
	end

	function api.mache(ziel)
		local nach
		if ziel.art == "Pappfigur" then
			local frei, weit = nil, -1
			for nr in o.wo.pappfiguren do
				local belegt = false
				for _, f in figuren do
					belegt = belegt or f.platz == nr
				end
				local d = (ort(nr) - ziel.ort).Magnitude
				if not belegt and d > weit then
					frei, weit = nr, d
				end
			end
			nach = ort(frei)
			stelle(ziel.figur, frei)
		end
		local neu = spur(ziel.art, ziel.ort, nach)
		o.sende("Trick", { art = ziel.art, ort = ziel.ort })
		return neu
	end

	-- spieler: Liste { p, ort, blick, tempo }. Wer nah genug steht, hinschaut und stehen bleibt, untersucht die Spur
	function api.schritt(dt, spieler)
		for nr, s in api.spuren do
			if s.rest <= 0 or s.gesehen then
				continue
			end
			s.rest -= dt
			local meister = 0
			for _, p in spieler do
				local hin = (s.ort - p.ort) * flach
				local nah = hin.Magnitude <= S.nah
					and p.tempo < 3
					and (hin.Magnitude < 1.5 or (p.blick * flach).Unit:Dot(hin.Unit) >= S.blick)
				s.zeit[p.p] = nah and (s.zeit[p.p] or 0) + dt or 0
				meister = math.max(meister, s.zeit[p.p])
			end
			s.modell:SetAttribute("Anteil", math.min(1, meister / S.dauer))
			if meister >= S.dauer then
				s.gesehen = true
				o.sende("Beweis", { nr = nr, zeugen = s.zeugen })
			elseif s.rest <= 0 then
				s.modell:Destroy()
				o.sende("Verweht", { nr = nr })
			end
		end
	end
	function api.gesehen()
		local n = 0
		for _, s in api.spuren do
			n += s.gesehen and 1 or 0
		end
		return n
	end
	function api.offen()
		for _, s in api.spuren do
			if not s.gesehen and s.rest > 0 then
				return true
			end
		end
		return false
	end
	-- Bei wie vielen untersuchten Spuren jemand stand
	function api.punkte(id)
		local n = 0
		for _, s in api.spuren do
			n += s.gesehen and table.find(s.zeugen, id) and 1 or 0
		end
		return n
	end
	function api.ende()
		for _, s in api.spuren do
			s.modell:Destroy()
		end
		for modell, lage in geborgt do
			modell:PivotTo(lage)
		end
	end
	return api
end

return M
