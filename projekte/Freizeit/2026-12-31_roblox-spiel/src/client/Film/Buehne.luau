-- Stellt die Kulisse so, wie es das Drehbuch für einen Augenblick verlangt: Tor, Schokolade, Lampen, Regen.
-- Rechnet nur mit dem übergebenen Zustand. Deshalb zeigen die Vorschaubilder (karte/film_ausgeben.luau) dasselbe.
local M = {}

local KAKAO_HELL = Color3.fromRGB(124, 70, 40) -- das saubere Maskottchen aus Milchschokolade
local KAKAO_DUNKEL = Color3.fromRGB(82, 52, 38) -- übergossen mit Rezept 13
local AUS = Color3.fromRGB(26, 22, 18)

local function weich(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function M.neu(kulisse, ursprung)
	local api = {}
	local rollen = {}
	local alt = {}
	for _, o in kulisse:GetDescendants() do
		if o:IsA("BasePart") then
			o.CFrame = ursprung * o.CFrame
		end
		local name = o:GetAttribute("Rolle")
		if name then
			rollen[name] = rollen[name] or {}
			local istTeil = o:IsA("BasePart")
			table.insert(rollen[name], {
				teil = o,
				lage = istTeil and o.CFrame or nil,
				groesse = istTeil and o.Size or nil,
				farbe = istTeil and o.Color or nil,
				licht = istTeil and (o:FindFirstChild("Licht")) or nil,
				nr = o:GetAttribute("Nr") or 0,
				start = o:GetAttribute("Start") or 0,
				lang = o:GetAttribute("Lang") or 0,
				oben = o:GetAttribute("Oben") or 0,
				saat = o:GetAttribute("Saat") or 0,
			})
		end
	end
	local damals, heute, spuren = kulisse.Damals, kulisse.Heute, kulisse.Spuren
	local helligkeit = {}
	for _, e in rollen.Lampe do
		helligkeit[e.nr] = e.licht.Brightness
	end

	-- Zwei Lichter, die mit der Kamera wandern
	local function lichtquelle(name, art)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = Vector3.new(0.1, 0.1, 0.1)
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		local l = Instance.new(art)
		l.Name = "Licht"
		l.Brightness = 0
		l.Shadows = true
		l.Parent = p
		p.Parent = kulisse
		return p, l
	end
	local lampe, strahl = lichtquelle("Taschenlampe", "SpotLight")
	strahl.Angle, strahl.Range, strahl.Color = 50, 48, Color3.fromRGB(255, 230, 194)
	local filmteil, filmlicht = lichtquelle("Filmlicht", "PointLight")

	-- Nur bei einer Änderung neu setzen, das spart auf dem Handy viel Rechenzeit
	local function neu(name, wert)
		if alt[name] == wert then
			return false
		end
		alt[name] = wert
		return true
	end
	local function zeige(gruppe, an)
		local ziel = an and kulisse or nil
		if gruppe.Parent ~= ziel then
			gruppe.Parent = ziel
		end
	end

	-- z: Zustand aus Drehbuch.bild, kamera: CFrame der Kamera in der Welt
	function api.stelle(z, kamera)
		local t = z.t
		zeige(damals, z.heute < 0.5)
		zeige(heute, z.heute >= 0.5)
		zeige(spuren, z.spuren >= 0.5)

		if neu("tor", z.tor) then
			for _, e in rollen.Tor do
				e.teil.CFrame = e.lage + Vector3.new(0, z.tor * 11, 0)
			end
		end
		local rasseln = (z.tor > 0 and z.tor < 1) and 1 or 0
		if neu("rasseln", rasseln * t) then
			for _, e in rollen.Kette do
				e.teil.CFrame = e.lage
					* CFrame.new(
						rasseln * 0.12 * e.nr * 0.3 * math.sin(t * 45 + e.nr),
						0,
						rasseln * 0.1 * math.sin(t * 39 + e.nr * 2)
					)
			end
		end
		if neu("band", z.band) then
			for _, e in rollen.Tafel do
				local p = e.lage.Position
				local ziel = ursprung.Position.Z - 33 + (z.band + e.start) % 44
				e.teil.CFrame = e.lage + Vector3.new(0, 0, ziel - p.Z)
			end
			for _, e in rollen.Presse do
				local hub = math.max(0, math.sin(z.band * math.pi / 4 + e.nr * 2)) ^ 3
				e.teil.CFrame = e.lage - Vector3.new(0, 1.3 * hub, 0)
			end
		end
		if z.brodeln > 0 or neu("brodeln", 0) then
			for _, e in rollen.Blase do
				local k = (t * (0.5 + 0.7 * e.saat) + e.saat * 9) % 1
				local s = z.brodeln * math.sin(k * math.pi) ^ 0.7
				e.teil.Size = e.groesse * math.max(0.05, s)
			end
			local zittern = 0.05 * z.brodeln * math.sin(t * 37)
			for _, e in rollen.Zeiger do
				local w = 1.1 - 1.5 * z.brodeln + zittern
				e.teil.CFrame = e.lage * CFrame.Angles(0, 0, w) * CFrame.new(0, 0.42, 0)
			end
		end
		if neu("ueberlauf", z.ueberlauf) then
			for _, e in rollen.Lauf do
				local k = weich((z.ueberlauf - e.start) / 0.62)
				e.teil.Transparency = k > 0 and 0 or 1
				if e.lang == 0 then
					e.teil.Size = e.groesse * math.max(0.1, k)
				else
					local h = 0.4 + e.lang * k
					e.teil.Size = Vector3.new(e.groesse.X, h, e.groesse.Z)
					local p = e.lage.Position
					e.teil.CFrame = e.lage + Vector3.new(0, ursprung.Position.Y + e.oben - h / 2 - p.Y, 0)
				end
			end
		end
		if neu("mantel", z.ueberlauf) then
			for _, e in rollen.Mantel do
				local k = weich((z.ueberlauf - e.start) / 0.8)
				local h = 0.2 + e.lang * k
				e.teil.Transparency = k > 0 and 0 or 1
				e.teil.Size = Vector3.new(h, e.groesse.Y, e.groesse.Z)
				e.teil.CFrame = e.lage + Vector3.new(0, ursprung.Position.Y + e.oben - h / 2 - e.lage.Position.Y, 0)
			end
		end
		if neu("fluss", z.fluss) then
			for _, e in rollen.Flut do
				local k = weich((z.fluss * 1.12 - e.start) / 0.12)
				e.teil.Transparency = k > 0 and 0 or 1
				e.teil.Size = e.groesse * math.max(0.1, k)
			end
		end
		if neu("klettern", z.klettern) then
			for _, e in rollen.Ranke do
				local k = weich((z.klettern - e.start) / 0.5)
				e.teil.Transparency = k > 0 and 0 or 1
				if e.lang == 0 then
					e.teil.Size = e.groesse * math.max(0.1, k)
				else
					local h = 0.3 + 2 * e.lang * k
					e.teil.Size = Vector3.new(e.groesse.X, h, e.groesse.Z)
					-- halb im Boden, sichtbar ist nur die Spitze, die nach oben wächst
				end
			end
		end
		if neu("lampen", z.lampen) then
			for _, e in rollen.Lampe do
				local an = e.nr > 8 - z.lampen + 0.001
				e.teil.Color = an and e.farbe or AUS
				e.licht.Enabled = an
				e.licht.Brightness = helligkeit[e.nr]
			end
		end
		if z.alarm > 0 or neu("alarm", 0) then
			for _, e in rollen.Alarm do
				e.licht.Enabled = z.alarm > 0
				e.licht.Brightness = 9 * z.alarm
				e.teil.Color = z.alarm > 0 and Color3.fromRGB(255, 40, 18) or e.farbe
				e.teil.CFrame = e.lage * CFrame.Angles(-0.35, 0, 0) * CFrame.Angles(0, t * 5 + e.nr * 2, 0)
			end
		end
		if neu("laternen", z.laternen) then
			for _, e in rollen.Laterne do
				e.teil.Color = AUS:Lerp(e.farbe, z.laternen)
				e.licht.Enabled = z.laternen > 0
				e.licht.Brightness = 1.2 * z.laternen
			end
		end
		-- Von „WERK 13“ leuchtet heute nur noch die flackernde 13
		local flackern = z.heute > 0.5 and (math.sin(t * 13) + math.sin(t * 31) > -0.9 and 1 or 0.15) or 1
		if neu("schild", z.schild * flackern + z.heute * 10) then
			for _, e in rollen.Leuchtschrift do
				local an = z.heute < 0.5 and z.schild or (e.nr == 2 and z.schild > 0 and flackern * 0.9 or 0.09)
				e.teil.Text.TextColor3 = (z.heute < 0.5 and Color3.fromRGB(255, 214, 150) or Color3.fromRGB(
					255,
					120,
					60
				)):Lerp(Color3.fromRGB(12, 10, 9), 1 - an)
			end
			for _, e in rollen.Schildlicht do
				e.licht.Enabled = z.schild > 0
				e.licht.Brightness = 1.1 * z.schild * flackern
				e.licht.Color = z.heute < 0.5 and Color3.fromRGB(255, 196, 120) or Color3.fromRGB(255, 96, 44)
			end
		end
		if neu("mond", z.mond) then
			for _, e in rollen.Mond do
				e.licht.Enabled = z.mond > 0
				e.licht.Brightness = 1.5 * z.mond
			end
		end
		if z.regen > 0 or neu("regen", 0) then
			local mitte = kamera.Position
			local rand = ursprung.Position.Z + 32.4 -- nur draußen, nicht in der Halle
			for _, e in rollen.Regen do
				local lokal = e.lage.Position - ursprung.Position
				local z_ = mitte.Z + lokal.Z
				if z_ < rand then
					z_ = rand + (rand - z_)
				end
				-- Tropfen dicht vor der Kamera wären nur dicke Striche
				if math.abs(lokal.X) + math.abs(lokal.Z) < 4 then
					z_ += 6
				end
				local y = 15 - (t * 36 + e.saat * 17) % 17
				e.teil.CFrame = z.regen > 0 and CFrame.new(mitte.X + lokal.X, ursprung.Position.Y + y, z_)
					or e.lage - Vector3.new(0, 60, 0)
			end
		end

		strahl.Enabled = z.taschenlampe > 0
		strahl.Brightness = 2.8 * z.taschenlampe
		if z.taschenlampe > 0 then
			lampe.CFrame = kamera
				* CFrame.new(0.7, -0.5, -0.3)
				* CFrame.Angles(0.02 * math.sin(t * 2.1), 0.03 * math.sin(t * 1.7), 0)
		end
		local f = z.licht
		filmlicht.Enabled = f ~= nil
		if f and neu("filmlicht", f) then
			filmteil.CFrame = ursprung * CFrame.new(f.ort[1], f.ort[2], f.ort[3])
			filmlicht.Color = Color3.fromRGB(f.farbe[1], f.farbe[2], f.farbe[3])
			filmlicht.Brightness, filmlicht.Range = f.hell, f.weite
		end
	end

	-- Auf dem Sockel ist die Figur glatt und ganz aus Milchschokolade, ohne Haut, Zähne und Blut.
	-- Unter Rezept 13 kommt dann das Gesicht zum Vorschein, das man aus dem Spiel kennt.
	-- Ergebnis: Farbe und ob die Figur glatt ist, oder nil für das normale Aussehen
	function api.figurfarbe(z)
		if not z.alan or (z.alan.zustand ~= "Sockel" and z.alan.zustand ~= "Erwachen") then
			return nil, false
		end
		return KAKAO_HELL:Lerp(KAKAO_DUNKEL, z.guss), z.guss < 0.5
	end
	return api
end

-- Kamera der Welt für einen Zustand. auge: Augen des Spielers, nur für Bilder in der echten Fabrik
function M.kamera(z, ursprung, auge)
	local k = z.kamera
	local basis = k.ich and auge or ursprung
	return basis * CFrame.lookAt(
		Vector3.new(k.ort[1], k.ort[2], k.ort[3]),
		Vector3.new(k.blick[1], k.blick[2], k.blick[3])
	),
		k.winkel
end

return M
