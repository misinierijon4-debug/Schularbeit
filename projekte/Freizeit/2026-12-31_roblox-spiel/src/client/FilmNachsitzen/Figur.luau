-- Die Gelenke sind relativ zum importierten Skelett. Nur die lokale Filmkopie bewegen.
local spuren = require(script.Parent.Haltung)
local V, C = Vector3.new, CFrame.new
local function rotation(a)
	return C(0, 0, 0, a[3], a[4], a[5], a[2])
end
local function wert(spur, t)
	local lo, hi = 1, #spur
	if t <= spur[1][1] then
		return rotation(spur[1])
	end
	if t >= spur[hi][1] then
		return rotation(spur[hi])
	end
	while hi - lo > 1 do
		local k = math.floor((lo + hi) / 2)
		if spur[k][1] <= t then
			lo = k
		else
			hi = k
		end
	end
	local a, b = spur[lo], spur[hi]
	return rotation(a):Lerp(rotation(b), (t - a[1]) / (b[1] - a[1]))
end

return function(vorlage, ordner)
	local figur = vorlage:Clone()
	figur.Name = "RoanFilm"
	figur.Parent = ordner
	local bones = {}
	for _, o in ipairs(figur:GetDescendants()) do
		if o:IsA("Bone") then
			bones[o.Name] = o
			o.Transform = CFrame.identity
		elseif o:IsA("BasePart") then
			o.Anchored = true
			o.CanCollide = false
			o.CanTouch = false
			o.CanQuery = false
		elseif o:IsA("BaseScript") or o:IsA("Animator") then
			o:Destroy()
		end
	end
	local function punkt(n)
		return bones[n].WorldCFrame.Position
	end
	local scale = (punkt("Huefte") - punkt("Wurzel")).Magnitude / math.sqrt(1.9 ^ 2 + 0.02 ^ 2)
	figur:ScaleTo(figur:GetScale() * 2.14 / scale)
	-- Basis aus Gelenken rekonstruieren, unabhängig von der Importdrehung.
	local null = punkt("Wurzel")
	local x = (punkt("Oberschenkel.L") - punkt("Oberschenkel.R")).Unit
	local hoch = ((punkt("Huefte") - null) * 0.235 + (punkt("Kopf") - null) * 0.02).Unit
	local y = hoch:Cross(x).Unit
	local basis = CFrame.fromMatrix(null, x, y, x:Cross(y))
	local offset = basis:ToObjectSpace(figur:GetPivot())
	local ruhe = {}
	local gelenk = {}
	for n, b in pairs(bones) do
		local r = basis:ToObjectSpace(b.WorldCFrame)
		ruhe[n] = r.Rotation
		gelenk[n] = r.Position
	end
	local umrechnung = CFrame.fromMatrix(Vector3.zero, V(1, 0, 0), V(0, 0, -1), V(0, 1, 0))
	local kopf = V(0, -0.235, 2.905)
	local mitte = V(0, -0.300, 2.87) + V(0, -0.06, 1).Unit * 0.34 + V(0, -1, -0.06).Unit * 0.009
	local platte = CFrame.fromMatrix(Vector3.zero, V(1, 0, 0), V(0, -0.06, 1).Unit)
	return function(z)
		if z.raum == 0 then
			figur.Parent = nil
			return
		end
		figur.Parent = ordner
		local ort = z.n == 10 and V(-45.25, -0.56, 2.39) or V(-49.46, -0.65, 3.14)
		local dreh = z.n == 10 and math.pi or math.pi * (1 - z.dreh)
		local welt = C(ort) * CFrame.Angles(0, dreh, 0) * umrechnung
		figur:PivotTo(welt * offset)
		for n, spur in pairs(spuren) do
			local r = ruhe[n]
			bones[n].Transform = r:Inverse() * wert(spur, z.t) * r
		end
		return welt * C(kopf * 2.14) * wert(spuren.Kopf, z.t) * C((mitte - kopf) * 2.14) * platte
	end,
		figur,
		function(ort, tracks, t)
			-- ort: x, y, z, Drehung, hängt kopfüber. Ohne ort ist er nicht im Bild.
			if not ort then
				figur.Parent = nil
				return
			end
			figur.Parent = ordner
			local welt = C(ort[1], ort[2], ort[3]) * CFrame.Angles(0, ort[4], 0) * umrechnung
			if ort[5] then
				welt = welt * CFrame.Angles(0, math.pi, 0)
			end
			figur:PivotTo(welt * offset)
			for n, bone in pairs(bones) do
				local spur = tracks[n]
				bone.Transform = spur and ruhe[n]:Inverse() * wert(spur, t) * ruhe[n] or CFrame.identity
			end
			-- Die Kreide klebt am Kopf: alle Gelenke von der Wurzel bis zum Kopf nacheinander drehen
			local lage = C((mitte - kopf) * 2.14 + gelenk.Kopf) * platte
			local b = bones.Kopf
			while b and b:IsA("Bone") do
				local spur = tracks[b.Name]
				if spur then
					local g = gelenk[b.Name]
					lage = C(g) * wert(spur, t) * C(-g) * lage
				end
				b = b.Parent
			end
			return welt * lage
		end
end
