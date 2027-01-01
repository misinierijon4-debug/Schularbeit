-- Sichtbare, lokale Bühnenfiguren für die bereits öffentlichen Gegnerpositionen.
-- Eine gültige importierte Vorlage hat Vorrang, die bewusst einfachen Ersatzfiguren
-- bleiben für fehlende/zu spät geladene Modelle ohne eigene Asset-ID spielbar. Keine KI, Treffer oder Rollen auf dem Client.
local M = {}
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local SCHWARZ, KREIDE = rgb(28, 23, 23), rgb(231, 224, 192)

-- Vor Hasans Enttarnung darf NICHTS über die versteckte Rolle angezeigt werden.
function M.ziel(karte, spieler, name)
	if spieler:GetAttribute("FilmLaeuft") then
		return nil
	end
	local phase = karte:GetAttribute("Phase")
	if name == "Hasan" then
		if phase ~= "Finale" then
			return nil
		end
	elseif name == "Roan" then
		if phase ~= "Mathe" and phase ~= "Musik" and phase ~= "Sport" then
			return nil
		end
		local welt = spieler:GetAttribute("Welt")
		if not welt or welt ~= karte:GetAttribute("RoanWelt") then
			return nil
		end
	else
		return nil
	end
	local pos = karte:GetAttribute(name .. "Ort")
	return if typeof(pos) == "Vector3" then pos else nil
end

-- Silhouetten der jeweiligen Nacht: Hasans Frack, Holzmaske und Zylinder;
-- Roans schiefer Tafelkopf, Kreideaugen, lange Ärmel und rote Krawatte.
local function bauen(name)
	local m = Instance.new("Model")
	m.Name = name .. "Spielbild"
	local teile = {}
	local function teil(n, groesse, ort, farbe, material, bein)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = n, groesse, farbe
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.CastShadow = n ~= "Auge"
		p.Parent = m
		table.insert(teile, { p, ort, bein })
	end
	local roan = name == "Roan"
	local jacke = if roan then rgb(87, 75, 58) else rgb(121, 34, 39)
	local holz = rgb(137, 99, 65)
	local beine = if roan then 3.25 else 2.85
	local mitte = beine + 1.1
	for _, seite in { -1, 1 } do
		local fuss = C(seite * 0.48, beine, 0)
		teil("Hose", V(0.68, beine, 0.8), fuss, SCHWARZ, Enum.Material.Fabric, { seite, -beine / 2, 0 })
		teil("Schuh", V(0.77, 0.42, 1.12), fuss, SCHWARZ, nil, { seite, 0.21 - beine, -0.14 })
		local arm = C(seite * 1.04, mitte + 0.72, 0)
		teil("Aermel", V(0.46, 2.15, 0.64), arm, jacke, Enum.Material.Fabric, { -seite, -1, 0 })
		teil("Hand", V(0.38, 0.77, 0.45), arm, if roan then KREIDE else holz, nil, { -seite, -2.21, 0 })
	end
	teil("Jacke", V(1.85, 2.34, 0.92), C(0, mitte, 0), jacke, Enum.Material.Fabric)
	teil("Krawatte", V(0.27, 1.28, 0.12), C(0.06, mitte + 0.2, -0.49) * CFrame.Angles(0, 0, 0.1), rgb(128, 38, 30))
	local kopf = C(0, mitte + 1.89, -0.22) * CFrame.Angles(0.1, 0, if roan then 0.09 else -0.04)
	if roan then
		teil("Tafelrahmen", V(1.7, 1.55, 0.69), kopf, holz, Enum.Material.Wood)
		teil("Tafel", V(1.46, 1.33, 0.12), kopf * C(0, 0, -0.35), rgb(39, 62, 55), Enum.Material.Slate)
		teil("Kreidestrich", V(0.68, 0.06, 0.09), kopf * C(0, -0.31, -0.42), KREIDE)
	else
		teil("Holzmaske", V(1.26, 1.44, 0.76), kopf, rgb(202, 168, 119), Enum.Material.Wood)
		teil("Krempe", V(1.79, 0.16, 1.26), kopf * C(0, 0.75, 0), SCHWARZ)
		teil("Zylinder", V(1.1, 1.06, 0.93), kopf * C(0, 1.33, 0), SCHWARZ)
		teil("Hutband", V(1.14, 0.21, 0.96), kopf * C(0, 0.98, 0), jacke)
	end
	for _, seite in { -1, 1 } do
		teil(
			"Auge",
			V(0.24, 0.11, 0.1),
			kopf * C(seite * 0.32, 0.15, -0.42),
			if roan then KREIDE else rgb(232, 151, 54),
			Enum.Material.Neon
		)
	end
	return m, teile
end

-- Nur zwischen Serverpositionen glätten; niemals einen Fang oder eine Rolle vorhersagen.
function M.binde(karte, spieler, name, takt, quelle, aufbauen)
	local m, teile, pos, schritt, stelle, zuletztVersucht, letzterQuelle
	local richtung = V(0, 0, -1)
	local zeit, pruefZeit = 0, 0.5
	local letzteAnzahl, zuletztKlonbar
	local verbindung
	local function weg()
		if m then
			m:Destroy()
		end
		m, teile, pos, stelle = nil, nil, nil, nil
	end
	local function fertig()
		weg()
		if verbindung then
			verbindung:Disconnect()
			verbindung = nil
		end
	end
	verbindung = takt:Connect(function(dt)
		if not karte:IsDescendantOf(workspace) then
			fertig()
			return
		end
		local vorlage = quelle and quelle()
		if vorlage ~= letzterQuelle then
			weg()
			letzterQuelle, zuletztVersucht = vorlage, nil
			letzteAnzahl, zuletztKlonbar, pruefZeit = nil, nil, 0.5
		end
		local ziel = M.ziel(karte, spieler, name)
		if not ziel then
			weg()
			return
		end
		-- Roblox repliziert das Model und seine Kinder nicht garantiert gemeinsam.
		-- Falls der Rig zuerst unvollständig ankam, bei neu eingetroffenen
		-- Teilen einmal neu versuchen. Unverändert kaputte Modelle bleiben Ersatz.
		pruefZeit += dt
		if vorlage and vorlage:IsA("Model") and aufbauen and pruefZeit >= 0.5 then
			pruefZeit = 0
			local anzahl, klonbar = #vorlage:GetDescendants(), vorlage.Archivable ~= false
			if anzahl ~= letzteAnzahl or klonbar ~= zuletztKlonbar then
				weg()
				zuletztVersucht = nil
				letzteAnzahl, zuletztKlonbar = anzahl, klonbar
			end
		end
		zeit += dt
		if pos and zeit < 1 / 30 then
			return
		end
		dt, zeit = zeit, 0
		if not m then
			if vorlage and vorlage:IsA("Model") and aufbauen and zuletztVersucht ~= vorlage then
				local kopie
				local ok, bewegen = pcall(function()
					if vorlage.Archivable == false then
						return nil
					end
					kopie = vorlage:Clone()
					if not kopie then
						return nil
					end
					return aufbauen(kopie)
				end)
				if kopie and ok and type(bewegen) == "function" then
					m, stelle = kopie, bewegen
					m.Name = name .. "Spielbild"
				else
					zuletztVersucht = vorlage
					if kopie then
						kopie:Destroy()
					end
					warn(name .. ": Importdarstellung fehlgeschlagen; Ersatz bleibt sichtbar")
				end
			end
			if not m then
				m, teile = bauen(name)
			end
			pos, schritt = ziel, 0
		end
		local alt = pos
		if (ziel - alt).Magnitude > 10 then
			pos = ziel
			alt = ziel
		else
			pos = alt:Lerp(ziel, 1 - math.exp(-25 * dt))
		end
		local v = V(pos.X - alt.X, 0, pos.Z - alt.Z)
		if v.Magnitude > 0.005 then
			richtung = v.Unit
			schritt += v.Magnitude * 1.55
		end
		local g = math.min(1, v.Magnitude / math.max(0.01, 3 * dt))
		local wurzel = CFrame.lookAt(pos, pos + richtung) * C(0, -3 + 0.055 * math.abs(math.sin(schritt)) * g, 0)
		if stelle then
			-- Der Renderpfad darf bei einem defekten Rig nicht dauerhaft ausfallen.
			local ok = pcall(stelle, CFrame.lookAt(pos, pos + richtung) * C(0, -3, 0), v.Magnitude, dt)
			if ok then
				m.Parent = karte
				return
			end
			zuletztVersucht = vorlage
			m:Destroy()
			m, teile = bauen(name)
			stelle = nil
		end
		for _, t in teile do
			local lage, arm = t[2], t[3]
			if arm then
				lage *= CFrame.Angles(arm[1] * 0.4 * math.sin(schritt) * g, 0, 0) * C(0, arm[2], arm[3])
			end
			t[1].CFrame = wurzel * lage
		end
		m.Parent = karte
	end)
	return fertig
end

return M
