-- Was man bei den Aufgaben im Flur sieht: Wagen, rote Fallen, klopfende Tafel, Augen an der Wand, fliegender Schwamm.
-- Gerechnet wird nur aus Attributen und Serverzeit. Dinge, die nur das „Auge“ sehen darf, baut nur dessen Handy.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Weg = require(Shared.Nachsitzen.Weg)
local Strich = require(Shared.Kunststunde.Kreidestrich)
local W, G, A = Zahlen.Wagen, Zahlen.Gang, Zahlen.Auge
local M = {}
local HOLZ, STAHL, PAPIER = Color3.fromRGB(96, 68, 42), Color3.fromRGB(70, 72, 76), Color3.fromRGB(196, 184, 156)
local GRUEN = Color3.fromRGB(226, 223, 208)

local function teil(eltern, name, cf, groesse, farbe, stoff, fest)
	local p = Instance.new("Part")
	p.Name, p.CFrame, p.Size, p.Color = name, cf, groesse, farbe
	p.Material = stoff or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = fest == true, false, false, fest == true
	p.Parent = eltern
	return p
end
M.teil = teil
local function linien(eltern, ebene, liste, dick, rot)
	for _, punkte in liste do
		for _, s in Strich.stuecke(punkte, dick * 7, dick * (rot and 0.6 or 0.22), rot) do
			local cf, groesse = Strich.teil(ebene, s, dick)
			teil(eltern, "Strich", cf, groesse, rot and Strich.ROT or Strich.WEISS, Enum.Material.Neon)
		end
	end
end
M.linien = linien
local function modell(name, eltern)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = eltern
	return m
end

-- PLATZHALTER: ein Schulwagen mit Heftstapeln aus einfachen Teilen. Vorn ist -Z
local function baueWagen(eltern)
	local m = modell("Schulwagen", eltern)
	local null = CFrame.new()
	m.PrimaryPart =
		teil(m, "Platte", null * CFrame.new(0, 1.1, 0), Vector3.new(3, 0.2, 4.6), HOLZ, Enum.Material.Wood, true)
	teil(m, "Platte", CFrame.new(0, 3.2, 0), Vector3.new(3, 0.16, 4.6), HOLZ, Enum.Material.Wood)
	for _, x in { -1.4, 1.4 } do
		for _, z in { -2.1, 2.1 } do
			teil(m, "Rohr", CFrame.new(x, 2.9, z), Vector3.new(0.14, 3.8, 0.14), STAHL, Enum.Material.Metal)
			local rad = teil(m, "Rad", CFrame.new(x, 0.5, z), Vector3.new(0.3, 1, 1), Color3.fromRGB(24, 24, 24))
			rad.Shape = Enum.PartType.Cylinder
		end
	end
	teil(m, "Griff", CFrame.new(0, 4.7, 2.1), Vector3.new(2.9, 0.16, 0.16), STAHL, Enum.Material.Metal)
	-- Unsichtbar, damit man dagegenläuft und nicht hindurch
	teil(m, "Koerper", CFrame.new(0, 2.6, 0), Vector3.new(3, 4, 4.6), HOLZ, nil, true).Transparency = 1
	for i = 1, 9 do
		local x, z = (i % 3 - 1) * 0.95, (math.floor((i - 1) / 3) - 1) * 1.4
		local hoch = 0.5 + (i * 7 % 5) * 0.24
		for lage, y in { 1.2, 3.28 } do
			teil(
				m,
				"Hefte",
				CFrame.new(x, y + hoch / 2, z) * CFrame.Angles(0, (i * 13 % 7 - 3) * 0.06 * lage, 0),
				Vector3.new(0.8, hoch, 1.1),
				PAPIER:Lerp(HOLZ, (i * 5 % 4) * 0.12),
				Enum.Material.SmoothPlastic
			)
		end
	end
	return m
end
local KREUZ = {
	{ { -1.7, -1.7 }, { 1.7, 1.7 } },
	{ { -1.7, 1.7 }, { 1.7, -1.7 } },
	{ { -2, 0 }, { 0, 2 }, { 2, 0 }, { 0, -2 }, { -2, 0 } },
}
local HAKEN = { { { -1, 0 }, { -0.3, -0.9 }, { 1.2, 1.1 } } }
-- Liegt auf dem Boden, oben zeigt nach vorn
local function boden(weit, map)
	local ort, richtung = Weg.ring(map:GetAttribute("WagenAb") + map:GetAttribute("WagenDreh") * weit)
	richtung *= map:GetAttribute("WagenDreh")
	return CFrame.lookAt(ort, ort + richtung), ort
end

-- k: map, ton(name, tempo, ort), rolle()
function M.neu(k)
	local api = {}
	local map = k.map
	local ordner = Instance.new("Folder")
	ordner.Name = "Aufgabenbilder"
	ordner.Parent = workspace
	local wagen, wagenS, rollt = nil, 0, 0
	local fallen, ziel = {}, nil
	local augen = {}
	local wuerfe = {}
	local krach, klopfer = nil, nil
	local wackelt

	local function raeume()
		ordner:ClearAllChildren()
		wagen, ziel, wagenS = nil, nil, 0
		table.clear(fallen)
		table.clear(augen)
		table.clear(wuerfe)
	end

	local function wagenSchritt(dt, jetzt)
		if not map:GetAttribute("WagenAb") or not map:GetAttribute("WagenDreh") then
			return
		end
		wagen = wagen or baueWagen(ordner)
		local soll = map:GetAttribute("WagenS") or 0
		wagenS += (soll - wagenS) * (1 - math.exp(-9 * dt))
		local cf = boden(wagenS, map)
		local seit = map:GetAttribute("KrachSeit")
		local ruck = seit and jetzt - seit < 0.5 and math.sin(jetzt * 60) * 0.06 or 0
		wagen:PivotTo(cf * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, ruck))
		if map:GetAttribute("WagenRollt") then
			rollt += dt
			if rollt > 0.34 then
				rollt = 0
				k.ton("Kreide", 0.35)
			end
		end
		if seit and seit ~= krach and jetzt - seit < 1 then
			k.ton("Wischen", 0.3)
			krach = seit
		end
		if not ziel then
			ziel = modell("Ziel", ordner)
			local flach = boden(W.Lang + 2.5, map) * CFrame.new(0, 0.08, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
			linien(ziel, flach, { { { -2.2, -3 }, { -2.2, 3 }, { 2.2, 3 }, { 2.2, -3 }, { -2.2, -3 } } }, 0.16)
		end
		for nr in W.Fallen do
			local stand = map:GetAttribute("Falle" .. nr)
			-- Die Hand sieht eine Falle erst, wenn der Wagen hineingefahren ist. Gewischte sehen alle als Haken
			local zeige = stand == "weg" and "Haken"
				or stand == "offen" and "Rot"
				or stand == "rot" and k.rolle() ~= "Hand" and "Rot"
				or nil
			local f = fallen[nr] or {}
			fallen[nr] = f
			if f.was ~= zeige then
				if f.m then
					f.m:Destroy()
				end
				f.was, f.m = zeige, nil
				if zeige then
					f.m = modell("Fallenbild", ordner)
					local flach = boden(map:GetAttribute("FalleS" .. nr), map)
						* CFrame.new(0, 0.09, 0)
						* CFrame.Angles(-math.pi / 2, 0, 0)
					linien(f.m, flach, zeige == "Rot" and KREUZ or HAKEN, 0.2, zeige == "Rot")
				end
			end
		end
	end

	-- Klopft jemand in der Tafel, zittert sie, und Kreidestaub leuchtet an ihrem Rand auf
	local function klopfSchritt(jetzt)
		local nr, seit = map:GetAttribute("KlopfNr"), map:GetAttribute("KlopfSeit")
		local t = nr and seit and jetzt - seit or 100
		if t < G.Hoerbar then
			if klopfer ~= seit then
				klopfer = seit
				if wackelt then
					wackelt.licht:Destroy()
				end
				local tafel = map.Rolltafeln:FindFirstChild(tostring(nr))
				local licht = Instance.new("PointLight")
				licht.Name, licht.Color, licht.Range = "Klopflicht", GRUEN, 14
				licht.Parent = tafel.Platte
				wackelt = { m = tafel, cf = Weg.TAFELN[nr], licht = licht, schlag = -1 }
			end
			-- Drei Schläge, Pause, drei Schläge
			local schlag = math.floor(t / 0.3)
			local an = schlag % 6 < 3
			if schlag ~= wackelt.schlag then
				wackelt.schlag = schlag
				if an then
					k.ton("Schritt", 1.5, wackelt.cf.Position)
				end
			end
			local u = an and 1 - (t % 0.3) / 0.3 or 0
			wackelt.licht.Brightness = u * 2.4
			wackelt.m:PivotTo(
				wackelt.cf * CFrame.new(0, 0, u * 0.14) * CFrame.Angles(0, 0, math.sin(t * 50) * 0.02 * u)
			)
		elseif wackelt then
			wackelt.m:PivotTo(wackelt.cf)
			wackelt.licht:Destroy()
			wackelt = nil
		end
	end

	-- Ein Auge aus roter Kreide. Zu: ein zackiger Strich. Auf: weiß, mit Pupille, die einem folgt
	local function auge(nr, stand)
		local m = modell("Auge", ordner)
		local cf = Weg.AUGEN[nr]
		if stand == "aus" then
			linien(m, cf, { { { -1.3, -0.5 }, { 1.2, 0.6 } }, { { -1.1, 0.5 }, { 1.3, -0.5 } } }, 0.12)
			return { m = m }
		end
		local offen = stand == "auf"
		local h = offen and 0.95 or 0.12
		linien(m, cf, {
			{ { -1.7, 0 }, { -0.9, h * 0.8 }, { 0, h }, { 0.9, h * 0.8 }, { 1.7, 0 } },
			{ { -1.7, 0 }, { -0.9, -h * 0.8 }, { 0, -h }, { 0.9, -h * 0.8 }, { 1.7, 0 } },
		}, 0.16, true)
		local e = { m = m }
		if offen then
			local weiss = teil(
				m,
				"Weiss",
				cf * CFrame.new(0, 0, -0.06),
				Vector3.new(0.05, 1.5, 1.5),
				Strich.WEISS,
				Enum.Material.Neon
			)
			weiss.Shape = Enum.PartType.Cylinder
			weiss.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
			e.pupille = teil(m, "Pupille", cf, Vector3.new(0.08, 0.7, 0.7), Color3.new(), Enum.Material.Neon)
			e.pupille.Shape = Enum.PartType.Cylinder
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = Strich.ROT, 18, 1.5
			l.Parent = weiss
		end
		return e
	end
	local function augenSchritt()
		for nr, cf in Weg.AUGEN do
			local stand = map:GetAttribute("Auge" .. nr)
			local a = augen[nr]
			if (a and a.stand) ~= stand then
				if a then
					a.m:Destroy()
				end
				a = stand and auge(nr, stand) or nil
				if a then
					a.stand = stand
				end
				augen[nr] = a
				if stand == "auf" then
					k.ton("Echt", 0.35, cf.Position)
				end
			end
			if a and a.pupille then
				local z = cf:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
				local d = Vector3.new(z.X, z.Y, 0) / math.max(8, z.Magnitude)
				a.pupille.CFrame = cf
					* CFrame.new(d.X * 0.5, math.clamp(d.Y * 0.4, -0.3, 0.3), 0.02)
					* CFrame.Angles(0, math.pi / 2, 0)
			end
		end
	end

	function api.wurf(w)
		local p = teil(
			ordner,
			"Wurfschwamm",
			CFrame.new(w.von),
			Vector3.new(0.9, 0.45, 0.6),
			Color3.fromRGB(206, 176, 74),
			Enum.Material.Fabric
		)
		table.insert(wuerfe, { p = p, w = w, seit = workspace:GetServerTimeNow() })
		k.ton("Wischen", 1.3)
	end
	local function wurfSchritt(jetzt)
		for i = #wuerfe, 1, -1 do
			local f = wuerfe[i]
			local lang = (f.w.nach - f.w.von).Magnitude
			local u = (jetzt - f.seit) * A.Flug / math.max(1, lang)
			if u >= 1 then
				f.p:Destroy()
				table.remove(wuerfe, i)
				k.ton(f.w.gut and "Echt" or "Schritt", f.w.gut and 0.6 or 1, f.w.nach)
			else
				f.p.CFrame = CFrame.new(
					f.w.von:Lerp(f.w.nach, u) + Vector3.new(0, math.sin(u * math.pi) * lang * 0.03, 0)
				) * CFrame.Angles(u * 9, u * 6, 0)
			end
		end
	end

	local aufgabe, lief
	function api.schritt(dt, phase)
		local jetzt = workspace:GetServerTimeNow()
		local neu = phase == "Mathe" and map:GetAttribute("Aufgabe") or nil
		-- Zwei gleiche nacheinander gibt es nicht, aber der Anfang kann wechseln
		if neu ~= aufgabe or map:GetAttribute("WagenAb") ~= lief then
			aufgabe, lief = neu, map:GetAttribute("WagenAb")
			raeume()
		end
		if aufgabe == "Wagen" then
			wagenSchritt(dt, jetzt)
		elseif aufgabe == "Augen" then
			augenSchritt()
		end
		klopfSchritt(jetzt)
		wurfSchritt(jetzt)
	end
	return api
end
return M
