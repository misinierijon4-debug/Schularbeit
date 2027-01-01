-- Alles, was sich in der Karte bewegt, aus der Serverzeit gerechnet: die gemalten Dinge, Roan, der Schwamm,
-- der Türgriff, der kleine Streifen auf der Tafel und die Kreidefiguren.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared").Kunststunde
local Zahlen = require(Shared.Zahlen)
local Bewegung = require(Shared.Bewegung)
local Strich = require(Shared.Kreidestrich)
local Puppe = require(Shared.RoanPuppe)
local K = Zahlen.Kreidewelt
local M = {}

local function neu(art, name, eltern, werte)
	local o = Instance.new(art)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

-- o: nur in Nacht 3. Dort bewegt client/Nachsitzen den richtigen Roan, und die Türen gehören der Schule
function M.neu(map, o)
	local api = {}
	local eigenes = neu("Folder", "KunststundeBild", workspace, {})

	------------------------------------------------------------------ Gemaltes
	local bekannt = setmetatable({}, { __mode = "k" }) -- Modell -> Teile mit Nummer und Lage zur Mitte
	local function teile(m)
		local b = bekannt[m]
		if not b then
			b = { liste = {}, kern = m.PrimaryPart }
			if not b.kern or m:GetAttribute("Striche") == nil then
				return nil
			end
			b.start = b.kern.CFrame
			for _, p in m:GetChildren() do
				local nr = tonumber(p.Name)
				if nr then
					b.liste[nr] = { teil = p, lage = b.start:ToObjectSpace(p.CFrame), groesse = p.Size }
				end
			end
			for nr = 1, m:GetAttribute("Striche") do
				if not b.liste[nr] then
					return nil -- noch nicht ganz angekommen
				end
			end
			bekannt[m] = b
		end
		return b
	end
	-- Malt die Striche nacheinander. anteil 0 bis 1
	local function zeige(b, anteil, blass)
		local n = #b.liste
		for nr, v in b.liste do
			v.teil.LocalTransparencyModifier = nr <= anteil * n + 0.001 and (blass or 0) or 1
		end
	end
	local function strichmann(b, t)
		local ort, weg, art = Bewegung.strichmann(t)
		local glieder = Bewegung.glieder(t, weg, art)
		-- Flach wie Papier, immer zum Betrachter gedreht
		local auge = workspace.CurrentCamera.CFrame.Position
		local blick = (auge - ort) * Vector3.new(1, 0, 1)
		local ebene = CFrame.new(ort)
		if t > 1 and blick.Magnitude > 0.5 then
			ebene = CFrame.lookAt(ort, ort - blick)
		end
		local nr = 0
		for _, s in glieder do
			for _, q in Strich.stuecke({ { s[1], s[2] }, { s[3], s[4] } }, 0.15 * 7, 0.15 * 0.22) do
				nr += 1
				local v = b.liste[nr]
				if v then
					local cf, groesse = Strich.teil(ebene, q, 0.15)
					v.teil.CFrame, v.teil.Size = cf, groesse
				end
			end
		end
		zeige(b, t / 0.8, math.clamp((t - Zahlen.Dauer.Strichmann + 1) / 1, 0, 1))
	end
	local function gemaltes(jetzt, wischX)
		for _, m in map.Gemaltes:GetChildren() do
			local b = teile(m)
			if not b then
				continue
			end
			local t = jetzt - m:GetAttribute("Seit")
			if m.Name == "Sonne" then
				local ort, hell, gross = Bewegung.sonne(t)
				local auge = workspace.CurrentCamera.CFrame.Position
				local blick = (auge - ort) * Vector3.new(1, 0, 1)
				local ebene = CFrame.new(ort)
				if t > 1.2 and blick.Magnitude > 0.5 then
					ebene = CFrame.lookAt(ort, ort - blick):Lerp(CFrame.new(ort), 1 - math.clamp((t - 1.2) / 2, 0, 1))
				end
				ebene *= CFrame.Angles(0, 0, math.max(0, t - 1.2) * 0.25)
				b.kern.CFrame = ebene
				for _, v in b.liste do
					v.teil.CFrame = ebene * CFrame.new(v.lage.Position * gross) * v.lage.Rotation
					v.teil.Size = v.groesse * gross
				end
				zeige(b, t / 0.9, math.clamp((t - Zahlen.Dauer.Sonne + 1.2) / 1.2, 0, 1))
				if b.kern:FindFirstChild("Licht") then
					b.kern.Licht.Brightness = 2.1 * hell
				end
			elseif m.Name == "Strichmann" then
				strichmann(b, t)
			elseif m.Name == "Tuer" then
				zeige(b, t / (Zahlen.Dauer.TuerAuf - 0.5))
				if m:FindFirstChild("Dunkel") then
					m.Dunkel.LocalTransparencyModifier = 1 - math.clamp((t - 0.9) / 0.6, 0, 1)
				end
			elseif m.Name == "TuerBild" then
				zeige(b, t / 0.6, math.clamp((t - 1.6) / 0.7, 0, 1))
			else -- Brücke: Der Schwamm nimmt sie von rechts nach links weg
				for nr, v in b.liste do
					local x = v.teil.CFrame.X
					if m.Name == "BrueckeBild" then
						local s = Zahlen.Streifen
						x = K.X1 + (x - s.X1) / (s.X2 - s.X1) * (K.X2 - K.X1)
					end
					v.teil.LocalTransparencyModifier = (nr <= t / 0.7 * #b.liste and x < wischX) and 0 or 1
				end
			end
		end
	end

	------------------------------------------------------------------ Roan (Platzhalter)
	local roan = not o and map:WaitForChild("RoanPlatzhalter")
	local gesicht, roanda
	local stand = {} -- Teil -> Lage zur Wurzel, für weiche Übergänge
	local lautstaerke
	-- film: { ort, blick, haltung, ziel } übernimmt ihn ganz
	local function puppe(jetzt, dt, film)
		local ort, blick, weg, art, ziel
		if film then
			ort, blick, weg, art, ziel = film.ort, film.blick, 0, film.haltung, film.ziel
		else
			local von, nach = map:GetAttribute("RoanVon"), map:GetAttribute("RoanNach")
			local da
			ort, blick, weg, da = Bewegung.roan(von, nach, jetzt - (map:GetAttribute("RoanSeit") or jetzt))
			local wisch = map:GetAttribute("WischSeit")
			art = not da and "Geht" or nach == "Sitz" and "Sitzt" or nach == "Ecke" and "Schaut" or "Steht"
			if wisch and nach == "Tafel" then
				art, blick = "Wischt", Vector3.new(-0.35, 0, -1).Unit
				ort += Vector3.new(-0.8, 0.3, 0)
				ziel = math.clamp((jetzt - wisch - Zahlen.Roan.Warnung) / Zahlen.Roan.Wischen, 0, 1)
			end
			lautstaerke = not da and weg or nil
		end
		local lage, lang, neuesGesicht = Puppe.haltung(art, jetzt, weg, ziel)
		local wurzel = CFrame.lookAt(ort, ort + blick)
		if film then
			roan.Wurzel.CFrame = wurzel
		else
			roan.Wurzel.CFrame = wurzel.Rotation:Lerp(roan.Wurzel.CFrame.Rotation, math.exp(-10 * dt)) + ort
		end
		wurzel = roan.Wurzel.CFrame
		local zieh = film and 1 or 1 - math.exp(-16 * dt)
		for name, cf in lage do
			local p = roan[name]
			stand[name] = stand[name] and stand[name]:Lerp(cf, zieh) or cf
			p.CFrame = wurzel * stand[name]
			if lang[name] then
				p.Size = Vector3.new(p.Size.X, lang[name], p.Size.Z)
			end
		end
		roan.Schwamm.Transparency = art == "Wischt" and 0 or 1
		for name in Puppe.GESICHTER do
			if name == neuesGesicht or name == gesicht or gesicht == nil then
				for nr, p in roan[name]:GetChildren() do
					p.CFrame = wurzel * stand.Gesicht * api.strichlage[name][nr]
					p.Transparency = name == neuesGesicht and 0 or 1
				end
			end
		end
		gesicht = neuesGesicht
	end
	-- Lage der Gesichtsstriche zur Kopftafel, einmal aus der Karte gelesen
	api.strichlage = {}
	for name in o and {} or Puppe.GESICHTER do
		api.strichlage[name] = {}
		for nr, p in roan:WaitForChild(name):GetChildren() do
			api.strichlage[name][nr] = roan.Gesicht.CFrame:ToObjectSpace(p.CFrame)
		end
	end
	local function roanSichtbar(an)
		if roanda ~= an then
			roanda = an
			for _, p in roan:GetDescendants() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = an and 0 or 1
				end
			end
		end
	end

	------------------------------------------------------------------ Schwamm, Türgriff, Hinweis
	local schwamm, griff, hinweis = map:WaitForChild("Schwamm"), map:WaitForChild("Griff"), map.Kreidewelt.Hinweis
	local weit = CFrame.new(-50, K.Y - 60, 0)
	local hinweisda
	local function dinge(jetzt)
		local w = map:GetAttribute("WischSeit")
		local ort, wischX = nil, math.huge
		if w then
			ort, wischX = Bewegung.wisch(jetzt - w)
		end
		schwamm:PivotTo(ort and CFrame.new(ort + Vector3.new(0, 2, 3.6)) or weit)

		local wo, bei = map:GetAttribute("GriffOrt"), map:GetAttribute("GriffBei")
		local dreh = CFrame.Angles(0, math.sin(jetzt * 1.6) * 0.5, 0)
		local traeger = bei and Players:FindFirstChild(bei)
		local figur = traeger and traeger.Character
		if figur and figur.PrimaryPart then
			griff:PivotTo(CFrame.new(figur.PrimaryPart.Position + Vector3.new(0, 4.1, 0)) * dreh)
		elseif wo == "Zimmer" then
			local g = Zahlen.Griffplatz
			griff:PivotTo(CFrame.new(g[1], g[2] + 0.5 + math.sin(jetzt * 2) * 0.1, g[3]) * dreh)
		elseif wo == "Tuer" then
			griff:PivotTo(CFrame.new(-34.4, 4.9, Zahlen.Ausgang.Z + 3) * CFrame.Angles(0, -math.pi / 2, 0))
		else
			griff:PivotTo(CFrame.new(K.Griff, K.Y + 3 + math.sin(jetzt * 2) * 0.15, 0) * dreh)
		end
		local fehlt = not map:GetAttribute("Bruecke")
		if hinweisda ~= fehlt then
			hinweisda = fehlt
			for _, p in hinweis:GetChildren() do
				p.LocalTransparencyModifier = fehlt and 0 or 1
			end
		end
		return wischX
	end

	------------------------------------------------------------------ Der Streifen auf der Tafel: wer drin ist, läuft dort als kleine Figur
	local kleine = {}
	local function streifen(jetzt)
		for p, m in kleine do
			if p.Parent == nil or p:GetAttribute("Welt") ~= "Kreide" then
				m:Destroy()
				kleine[p] = nil
			end
		end
		for _, p in Players:GetPlayers() do
			local w = p.Character and p.Character.PrimaryPart
			if w and p:GetAttribute("Welt") == "Kreide" then
				local m = kleine[p]
				if not m then
					m = neu("Model", "Klein", eigenes, {})
					for i = 1, 13 do
						neu("Part", tostring(i), m, {
							Color = Strich.WEISS,
							Material = Enum.Material.Neon,
							Anchored = true,
							CanCollide = false,
							CanTouch = false,
							CanQuery = false,
							CastShadow = false,
						})
					end
					kleine[p] = m
				end
				local s = Zahlen.Streifen
				local x = s.X1 + math.clamp((w.Position.X - K.X1) / (K.X2 - K.X1), 0, 1) * (s.X2 - s.X1)
				local ebene = CFrame.new(x, s.Y + 0.04, Zahlen.Tafel.Z + 0.1)
				local tempo = w.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				for i, g in Bewegung.glieder(jetzt, x * 5, tempo.Magnitude > 1 and "Rennt" or "Steht") do
					local cf, groesse = Strich.teil(ebene, { g[1] * 0.3, g[2] * 0.3, g[3] * 0.3, g[4] * 0.3 }, 0.05)
					m[tostring(i)].CFrame, m[tostring(i)].Size = cf, groesse
				end
			end
		end
	end

	------------------------------------------------------------------ In der Kreidewelt ist jeder schwarz mit weißem Umriss
	local umrisse = {}
	local function umriss()
		for _, p in Players:GetPlayers() do
			local an = p:GetAttribute("Welt") == "Kreide" and p.Character or nil
			local u = umrisse[p]
			if an and not u then
				umrisse[p] = neu("Highlight", "Kreideumriss", eigenes, {
					Adornee = an,
					FillColor = Color3.fromRGB(16, 18, 18),
					FillTransparency = 0,
					OutlineColor = Strich.WEISS,
					OutlineTransparency = 0,
					DepthMode = Enum.HighlightDepthMode.Occluded,
				})
			elseif u and not an then
				u:Destroy()
				umrisse[p] = nil
			elseif u then
				u.Adornee = an
			end
		end
		for p, u in umrisse do
			if p.Parent == nil then
				u:Destroy()
				umrisse[p] = nil
			end
		end
	end

	------------------------------------------------------------------ Die hintere Tür schwingt am Ende auf
	local tuer = not o and map["Klassenzimmer 1a"]:WaitForChild("Ausgangstuer")
	local tuerlage = tuer and tuer.PrimaryPart.CFrame
	local offen = 0
	local function ausgang(dt)
		local ziel = map:GetAttribute("Phase") == "Ende" and 1 or 0
		if offen ~= ziel then
			offen = ziel > offen and math.min(1, offen + dt / 1.6) or 0
			tuer:PivotTo(tuerlage * CFrame.Angles(0, math.rad(80) * Bewegung.weich(offen), 0))
		end
	end

	function api.schritt(dt, film)
		local jetzt = workspace:GetServerTimeNow()
		local wischX = dinge(jetzt)
		gemaltes(jetzt, wischX)
		local phase = map:GetAttribute("Phase")
		if o then
			streifen(jetzt)
			umriss()
			return
		end
		roanSichtbar(film ~= nil or phase == "Stunde")
		if film or phase == "Stunde" then
			puppe(jetzt, dt, film)
		end
		streifen(jetzt)
		umriss()
		ausgang(dt)
	end
	-- Gegangene Strecke, solange Roan läuft, sonst nil. Für die Schritte
	function api.roanweg()
		return lautstaerke
	end
	api.eigenes = eigenes
	return api
end

return M
