-- Die Dinge in der Budengasse, mit denen man etwas tun kann, so wie dieses Handy sie sieht: Glücksrad, Bildtafeln,
-- Zuckerkessel, getragene Säcke, goldene Ente und Wahrsage-Automat. Der Server entscheidet, hier wird nur gezeigt.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zahlen = require(Shared:WaitForChild("Kirmes"):WaitForChild("Zahlen"))
local Bahn = require(Shared:WaitForChild("Kirmes"):WaitForChild("Bahn"))
local Client = script.Parent.Parent
local Anzeige = require(Client:WaitForChild("Anzeige"))
local Zeichen = require(Client:WaitForChild("Zeichen"))
local Geraeusch = require(Client:WaitForChild("Geraeusch"))
local bau = Anzeige.bau
local neu, rund, text = bau.neu, bau.rund, bau.text
local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local ROSA = Color3.fromRGB(255, 140, 180)
local mitte = Vector2.one / 2
local M = {}

-- Ein Bild auf seinem farbigen Kreis, überall gleich: am Rad, auf der Tafel und auf dem Bildschirm
function M.kreis(eltern, nr, ort, groesse)
	local f = Zahlen.FARBEN[nr]
	local k = neu("Frame", "Bildkreis", eltern, {
		AnchorPoint = mitte,
		Position = ort,
		Size = groesse,
		BackgroundColor3 = Color3.fromRGB(f[1] * 0.75, f[2] * 0.75, f[3] * 0.75),
		BorderSizePixel = 0,
	})
	rund(k)
	Zeichen.bild(bau, k, nr, 0.7)
	return k
end
-- „1:4,3:2“ -> { { nr = 1, bild = 4 }, { nr = 3, bild = 2 } }
function M.lies(worte)
	local liste = {}
	for nr, bild in string.gmatch(worte, "(%d+):(%d+)") do
		table.insert(liste, { nr = tonumber(nr), bild = tonumber(bild) })
	end
	return liste
end
local function flaeche(eltern, breit, hoch)
	return neu("SurfaceGui", "Bild", eltern, {
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(breit, hoch),
		LightInfluence = 0.35,
	})
end

-- teil(eltern, name, groesse, farbe, stoff): ein Teil, das nur dieses Handy sieht
function M.neu(karte, ordner, teil)
	local api = {}
	------------------------------------------------------------------ Glücksrad
	local R = Zahlen.RAD
	local radort = Vector3.new(R.ort[1], 3.9, R.ort[2] - 0.8)
	local brett = teil(ordner, "Radscheibe", Vector3.new(2.6, 2.6, 0.1))
	brett.Transparency = 1
	brett.CFrame = CFrame.lookAt(radort, radort - Vector3.zAxis)
	local vorn = flaeche(brett, 440, 440)
	local rad = neu("Frame", "Rad", vorn, {
		AnchorPoint = mitte,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.94),
		BackgroundColor3 = Color3.fromRGB(64, 30, 26),
		BorderSizePixel = 0,
	})
	rund(rad)
	neu("UIStroke", "Rand", rad, { Color = Color3.fromRGB(150, 108, 52), Thickness = 8 })
	for nr = 1, 6 do
		local w = math.rad((nr - 1) * 60)
		M.kreis(
			rad,
			nr,
			UDim2.fromScale(0.5 + 0.33 * math.sin(w), 0.5 - 0.33 * math.cos(w)),
			UDim2.fromScale(0.27, 0.27)
		)
	end
	local zeiger = neu("Frame", "Zeiger", vorn, {
		AnchorPoint = mitte,
		Position = UDim2.fromScale(0.5, 0.035),
		Size = UDim2.fromScale(0.07, 0.07),
		Rotation = 45,
		BackgroundColor3 = BERNSTEIN,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	local schein =
		neu("PointLight", "Schein", brett, { Range = 9, Brightness = 0.9, Color = BERNSTEIN, Enabled = false })
	local winkel, bild = 0, 1
	local function drehen(dt)
		schein.Enabled = karte:GetAttribute("Station") == "Rad"
		zeiger.BackgroundTransparency = schein.Enabled and 0 or 0.5
		local soll = karte:GetAttribute("RadWinkel") or 0
		local weg = (soll - winkel + 180) % 360 - 180
		winkel = (winkel + weg * math.min(1, dt * 14)) % 360
		rad.Rotation = winkel
		local neues = Bahn.radbild(winkel)
		if neues ~= bild then
			bild = neues
			Geraeusch.spiele("Schalter", radort, 0.25, 1.8, 50, 0.5)
		end
	end

	------------------------------------------------------------------ Kessel: Das Licht wandert im Kreis, oben ist 0 Grad
	local K = Zahlen.ZUCKER
	local kessel = Vector3.new(K.ort[1], 5.6, K.ort[2] + 1.7)
	local perle = teil(ordner, "Kessellicht", Vector3.one * 0.35, ROSA, Enum.Material.Neon)
	perle.Shape = Enum.PartType.Ball
	local perlenschein =
		neu("PointLight", "Schein", perle, { Range = 9, Brightness = 1.2, Color = ROSA, Enabled = false })
	local function licht(jetzt)
		local an = karte:GetAttribute("Station") == "Zucker"
		perle.Transparency = an and 0 or 1
		perlenschein.Enabled = an
		if an then
			api.licht = Bahn.licht(jetzt - (karte:GetAttribute("LichtSeit") or jetzt))
			local w = math.rad(api.licht)
			perle.CFrame = CFrame.new(kessel + Vector3.new(math.sin(w), math.cos(w), 0) * 1.1)
		end
	end

	------------------------------------------------------------------ Säcke auf dem Arm
	local saecke = {}
	local function tragen()
		for _, p in Players:GetPlayers() do
			local w = p.Character and p.Character.PrimaryPart
			if w and p:GetAttribute("Sack") then
				saecke[p] = saecke[p]
					or teil(
						ordner,
						"Tragsack",
						Vector3.new(1.2, 1.3, 0.9),
						Color3.fromRGB(232, 150, 176),
						Enum.Material.Fabric
					)
				saecke[p].CFrame = p == Players.LocalPlayer
						and workspace.CurrentCamera.CFrame * CFrame.new(0, -1.35, -2.1)
					or w.CFrame * CFrame.new(0, 0.2, -1.2)
			elseif saecke[p] then
				saecke[p]:Destroy()
				saecke[p] = nil
			end
		end
		for p, sack in saecke do
			if p.Parent == nil then
				sack:Destroy()
				saecke[p] = nil
			end
		end
	end

	------------------------------------------------------------------ Was der Server in die Gasse stellt
	local fertig = setmetatable({}, { __mode = "k" })
	local function tafel(o, holz)
		local worte = o:GetAttribute("Bilder")
		local liste = M.lies(worte)
		local alt = holz:FindFirstChild("Bild")
		if alt then
			alt:Destroy()
		end
		local f = flaeche(holz, 340, 250)
		for i, x in liste do
			local wo = (i - (#liste + 1) / 2) * 0.235 + 0.5
			local zahl = text(f, "Nummer", 54, Enum.Font.GothamBold, CREME)
			zahl.AnchorPoint = mitte
			zahl.Position = UDim2.fromScale(wo, 0.25)
			zahl.Size = UDim2.fromOffset(70, 60)
			zahl.Text = #liste > 1 and tostring(x.nr) or ""
			local gross = #liste > 1 and 74 or 130
			M.kreis(f, x.bild, UDim2.fromScale(wo, #liste > 1 and 0.64 or 0.5), UDim2.fromOffset(gross, gross))
		end
		if #liste == 0 then -- noch verdeckt: Erst wer davorsteht, sieht das Bild
			local frage = text(f, "Nummer", 120, Enum.Font.GothamBold, BERNSTEIN)
			frage.Size = UDim2.fromScale(1, 1)
			frage.Text = "?"
		end
		if not holz:FindFirstChild("Schein") then
			neu("PointLight", "Schein", holz, { Range = 7, Brightness = 0.7, Color = BERNSTEIN })
		end
	end
	local function ente(o)
		local gold = o.Color
		local kopf = teil(o, "Kopf", Vector3.one * 0.62, gold, Enum.Material.Metal)
		kopf.Shape = Enum.PartType.Ball
		kopf.CFrame = o.CFrame * CFrame.new(0.42, 0.62, 0)
		local schnabel = teil(o, "Schnabel", Vector3.new(0.34, 0.1, 0.24), Color3.fromRGB(216, 96, 40))
		schnabel.CFrame = o.CFrame * CFrame.new(0.82, 0.58, 0)
		local auge = teil(o, "Auge", Vector3.one * 0.12, Color3.fromRGB(20, 12, 8))
		auge.Shape = Enum.PartType.Ball
		auge.CFrame = o.CFrame * CFrame.new(0.5, 0.72, 0.28)
		neu("PointLight", "Schein", o, { Range = 4, Brightness = 0.6, Color = gold })
	end
	-- Der Kopf im Automaten schaut jedem nach, der vorbeigeht
	local function automat(o, auge)
		local kopf = o:FindFirstChild("Kopf")
		if not kopf then
			return
		end
		local zu = Vector3.new(auge.X, kopf.Position.Y, auge.Z)
		if (zu - kopf.Position).Magnitude < 1 or (zu - kopf.Position).Magnitude > 30 then
			return
		end
		local cf = CFrame.lookAt(kopf.Position, zu)
		kopf.CFrame = cf
		local seite = -0.2
		for _, x in o:GetChildren() do
			if x.Name == "Auge" then
				x.CFrame = cf * CFrame.new(seite, 0.15, -0.36)
				seite = 0.2
			end
		end
	end

	-- Ergebnis: das nächste Ding mit diesem Attribut, seine Entfernung
	function api.nah(art, ort)
		local spiel = workspace:FindFirstChild("KirmesSpiel")
		local beste, weit
		for _, o in spiel and spiel:GetChildren() or {} do
			if o:GetAttribute(art) and o:GetAttribute("Ort") then
				local d = ((o:GetAttribute("Ort") - ort) * Vector3.new(1, 0, 1)).Magnitude
				if not weit or d < weit then
					beste, weit = o, d
				end
			end
		end
		return beste, weit or math.huge
	end
	function api.schritt(dt, jetzt)
		drehen(dt)
		licht(jetzt)
		tragen()
		local spiel = workspace:FindFirstChild("KirmesSpiel")
		local auge = workspace.CurrentCamera.CFrame.Position
		for _, o in spiel and spiel:GetChildren() or {} do
			if o:GetAttribute("Sack") and karte:GetAttribute("SaeckeUnsichtbar") then
				-- Zu mehreren leuchten die Säcke nur, solange jemand richtig rührt
				local an = karte:GetAttribute("Ruehrt") == true
				local sack = o:FindFirstChild("Sack")
				if sack then
					sack.LocalTransparencyModifier = an and 0 or 1
					local glimmen = sack:FindFirstChild("Schein")
						or neu("PointLight", "Schein", sack, { Range = 10, Brightness = 1.4, Color = ROSA })
					glimmen.Enabled = an
				end
			end
			if o:GetAttribute("Fund") == "Automat" then
				automat(o, auge)
			elseif fertig[o] ~= (o:GetAttribute("Bilder") or true) then
				local holz = o:GetAttribute("Bildtafel") and o:FindFirstChild("Brett")
				if holz then
					tafel(o, holz)
				elseif o.Name == "Ente" then
					ente(o)
				end
				-- Kommen die Teile später an als das Modell, wird es im nächsten Bild noch einmal versucht
				if holz or not o:GetAttribute("Bildtafel") then
					fertig[o] = o:GetAttribute("Bilder") or true
				end
			end
		end
	end
	return api
end

return M
