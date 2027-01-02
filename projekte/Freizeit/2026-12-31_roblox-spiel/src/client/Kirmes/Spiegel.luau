-- Nur die eigene Hälfte des Rätsels zeichnen. Keine Kameras oder Renderflächen pro Spiegel.
local Kirmes = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Kirmes")
local S, Zahlen = require(Kirmes:WaitForChild("Spiegel")), require(Kirmes:WaitForChild("Zahlen"))
local Client = script.Parent.Parent
local bau = require(Client:WaitForChild("Anzeige")).bau
local Zeichen = require(Client:WaitForChild("Zeichen"))
local Ton = require(Client:WaitForChild("Geraeusch"))
local V, C = Vector3.new, CFrame
local gold, blau, gruen = Color3.fromRGB(243, 179, 75), Color3.fromRGB(93, 159, 195), Color3.fromRGB(73, 255, 166)
local pfeile = { "←", "→", "↑", "↓" }
local M = {}

function M.neu(karte)
	local api = {}
	local d, ordner, stand
	local glas, puppen = {}, {}
	local seit, jetzt = 0, 0
	local function teil(name, ort, mass, farbe)
		return bau.neu("Part", name, ordner, {
			Anchored = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			CFrame = C.new(ort),
			Size = mass,
			Color = farbe,
			Material = Enum.Material.Neon,
		})
	end
	local function tafel(p, text, nr, alt)
		local b = bau.neu(
			"BillboardGui",
			"Zeichen",
			p,
			{ Size = UDim2.fromOffset(alt and 32 or 42, alt and 32 or 42), AlwaysOnTop = true, LightInfluence = 0 }
		)
		if nr and nr > 0 then
			Zeichen.bild(bau, b, nr, 0.92)
		end
		if text then
			local l = bau.text(b, "Nummer", 18, Enum.Font.GothamBold, gold)
			l.Size = UDim2.fromScale(1, 0.65)
			l.Position = UDim2.fromScale(0, nr and nr > 0 and -0.6 or 0.15)
			l.Text = text
		end
	end
	local function platte(ort, farbe, text)
		local p = teil("Feld", V(ort.X, 0.16, ort.Z), V(2.7, 0.09, 2.7), farbe)
		p.Transparency = 0.38
		if text then
			tafel(p, text)
		end
	end
	local function laternen()
		local x = d.rolle == 1 and 46 or 63.5
		for i, z in S.z do
			local ort = V(x, 4.4, z)
			local nr = d.bilder[i]
			local farbe = nr == 0 and blau or gold
			local kern = teil("Laterne", ort, V(0.65, 1.45, 1.2), farbe)
			kern.Transparency = 0.62
			for _, h in { -0.78, 0.78 } do
				teil("Fassung", ort + V(0, h, 0), V(0.9, 0.12, 1.55), farbe)
			end
			teil("Kette", ort + V(0, 3.7, 0), V(0.05, 6, 0.05), blau)
			tafel(kern, tostring(i), nr)
			if d.originale then
				local alt = teil("Original", ort - V(0, 2.1, 0), V(0.2, 0.2, 0.2), blau)
				tafel(alt, nil, d.originale[i], true)
			end
		end
		if d.modus ~= "Vergleich" or d.anzahl == (d.solo and 8 or 4) then
			platte(S.pult, gold, "◆")
		end
	end
	-- Körper und Maske derselben Mantelpuppe aus der Garderobe, getrennt beweglich.
	local function puppe(i)
		local figur = {}
		for _, m in karte.Spiegelkabinett:GetChildren() do
			local art = m:GetAttribute("Bauteil")
			if (art == "Mantelpuppe" or art == "MaskeWeintFern") and m:GetPivot().Position.X > 77 then
				local klon = m:Clone()
				for _, p in klon:GetDescendants() do
					if p:IsA("BasePart") then
						p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
					end
				end
				klon.Parent = ordner
				figur[art] = klon
			end
		end
		figur.augen = {}
		for j = 1, 2 do
			figur.augen[j] = teil("Auge", V(64, 6, S.z[i]), V(0.11, 0.06, 0.05), gold)
		end
		bau.neu("PointLight", "Nischenlicht", figur.augen[1], { Brightness = 1.6, Range = 6, Color = blau })
		puppen[i] = figur
	end
	local function bewege(ort)
		local t = jetzt - seit
		local blick = d.modus == "Blick"
		local schub = math.sin(math.pi * math.min(1, t / 1.55))
		-- Die Puppe steht uns gegenüber. Seitliche Schritte folgen dem Bild.
		local schritt = S.schritte[d.bewegung] or Vector3.zero
		for i, f in puppen do
			local nah = blick and d.spuk == 1 and math.clamp((t - 0.35) * 7, 0, 1) or 0
			local ziel = V(64 - nah * 1.45, 3.74 + schub * 0.16, S.z[i]) + schritt * V(0.22, 0, 0.29) * schub
			local rumpf = C.new(ziel)
				* C.Angles(0, -math.pi / 2, 0)
				* C.Angles(-schritt.X * schub * 0.058, 0, -schritt.Z * schub * 0.05)
			local kopf = rumpf * C.new(0, 2.18, 0.52)
			if blick then
				local drehen = math.clamp((t - math.abs(i - 2) * 0.23) * 5, 0, 1)
				kopf = kopf:Lerp(C.lookAt(kopf.Position, ort + V(0, 1.5, 0)) * C.Angles(0, math.pi, 0), drehen)
			end
			if f.Mantelpuppe then
				f.Mantelpuppe:PivotTo(rumpf)
			end
			if f.MaskeWeintFern then
				f.MaskeWeintFern:PivotTo(kopf)
			end
			for j, auge in f.augen do
				auge.CFrame = kopf * C.new((j - 1.5) * 0.32, 0.1, 0.37)
			end
		end
	end
	local function szene()
		if ordner then
			ordner:Destroy()
		end
		puppen = {}
		ordner = bau.neu("Folder", "Spiegelbild", workspace, {})
		if d.teil == 1 then
			laternen()
		elseif d.teil == 2 then
			if d.rolle == 1 or d.spuk > 0 then
				puppe(2)
				if d.spuk == 2 then
					puppe(1)
					puppe(3)
					puppe(4)
				end
			end
			if d.rolle == 2 or d.solo then
				platte(S.matte, gold, "◆")
				for i, v in S.schritte do
					platte(S.matte + v, blau, pfeile[i])
				end
			end
		elseif d.modus == "Gang" then
			if d.zeile <= S.reihen and not d.warte then
				for _, spur in { -1, 1 } do
					if not d.solo or spur ~= d.spur then
						platte(
							S.feld(d.rolle, d.zeile, spur),
							blau,
							spur == (d.rolle == 1 and 1 or -1) and "Ⅱ" or "▦"
						)
					end
				end
			end
			if d.spur ~= 0 then
				platte(S.feld(d.andere, d.ziel, d.spur), gruen, "✓")
			end
		end
	end
	function api.aus()
		if not d then
			return
		end
		if ordner then
			ordner:Destroy()
		end
		for p, alt in glas do
			if p.Parent then
				p.Transparency = alt
			end
		end
		glas, puppen = {}, {}
		d, stand, ordner = nil, nil, nil
	end
	function api.post(neu)
		if not d then
			for _, m in karte.Spiegelkabinett:GetChildren() do
				local art = m:GetAttribute("Bauteil")
				if art == "SpiegelHeil" or art == "SpiegelRiss" then
					local pos = m:GetPivot().Position
					if pos.X > 60 and pos.X < 66 and pos.Z > -26 and pos.Z < -2 then
						for _, p in m:GetDescendants() do
							if p:IsA("BasePart") and p.Transparency < 1 then
								glas[p] = p.Transparency
								p.Transparency = 0.58
							end
						end
					end
				end
			end
		end
		if not d or d.verdreht ~= neu.verdreht or d.bewegung ~= neu.bewegung or d.modus ~= neu.modus then
			seit = jetzt
		end
		d = neu
		local id = `{d.teil}/{d.runde}/{d.modus}/{d.rolle}/{d.solo}/{d.anzahl}/{d.zeile}/{d.ziel}/{d.spur}/{d.warte}`
		if id ~= stand then
			stand = id
			szene()
		end
	end
	function api.schreck(nr)
		Ton.spiele(nr == 1 and "Statue" or "Kichern2", V(62, 5, S.z[2]), 1, 0.72, 50)
	end
	function api.kann(ort)
		if not d or not S.drin(ort) or d.modus == "Blick" or d.verdreht > 0 or d.teil == 3 and d.modus ~= "Ziel" then
			return false
		end
		for i = 1, 4 do
			if (d.teil ~= 2 or i == 2) and ((S.ort(2, i) - ort) * V(1, 0, 1)).Magnitude <= Zahlen.TRICK.nah then
				return true
			end
		end
		return false
	end
	function api.zeige(ort, dt)
		jetzt += dt
		if not d then
			return "SPIEGELKABINETT"
		end
		if d.verdreht > 0 then
			return "SPIEGELKABINETT",
				"Schau den schiefen Spiegel aus der Nähe an.",
				"Sucht die Spur.",
				S.ort(2, d.verdreht)
		end
		local fehler = d.fehler and "Versucht es noch einmal." or nil
		if d.teil == 1 then
			local titel = d.rolle == 1 and `RAUM  {d.runde}/{S.vergleiche}` or `SPIEGEL  {d.runde}/{S.vergleiche}`
			local i = d.anzahl + 1 - (d.solo and d.rolle == 2 and 4 or 0)
			local hilfe = d.solo and "Unten siehst du das Original." or "Vergleicht Nummer und Bild."
			if d.modus == "Vergleich" and i <= 4 then
				return titel,
					`Schau Laterne {i} aus der Nähe an.`,
					fehler or (d.anzahl >= 4 and hilfe or nil),
					S.ort(d.rolle, i)
			elseif d.modus ~= "Wahl" or d.rolle == 1 then
				return titel,
					d.modus == "Wahl" and "Bleib auf Gold und beschreibe die Bilder." or "Trefft euch auf Gold.",
					hilfe,
					S.pult
			end
			return titel, "Geh dicht vor das falsche Bild.", hilfe
		elseif d.teil == 2 then
			bewege(ort)
			local titel = `NACHMACHEN  {d.runde}/{#S.folgen}`
			if d.spuk > 0 then
				return titel, "Es sieht dich an."
			end
			if d.rolle == 1 and (not d.solo or d.modus == "Bereit" or d.modus == "Vorbild") then
				if d.modus == "Bereit" then
					return titel, "Schau in Spiegel 2.", fehler, S.ort(2, 2)
				end
				if d.modus == "Vorbild" then
					return titel, "Merk dir die Schritte.", pfeile[d.bewegung]
				end
				return titel, `Sag Schritt {d.schritt} an.`
			end
			if d.modus == "Tanz" then
				return titel, `Geh auf Pfeil {d.schritt} der Folge.`, "Vorwärts geht zum Spiegel.", nil
			end
			return titel, "Zurück auf Gold.", "Vorwärts geht zum Spiegel.", S.matte
		else
			local titel = `GETRENNT  {d.runde}/{S.laeufe}`
			if d.modus == "Ziel" then
				return titel, "Geschafft! Sucht noch Spuren."
			end
			local innen = (d.andere == 1) == (d.spur == 1)
			local ruf = innen and `Ruf „Scheibe“ für Reihe {d.ziel}!` or `Ruf „Wand“ für Reihe {d.ziel}!`
			if d.solo then
				ruf = "Folge dem grünen Haken."
			elseif d.spur == 0 then
				ruf = "Hör auf dein Team."
			end
			return titel,
				ruf,
				fehler
					or (
						d.warte and "Hilf deinem Team."
						or d.zeile <= S.reihen and `Deine Reihe {d.zeile}. Schau Hasan an!`
						or "Schau Hasan an, um ihn zu stoppen."
					)
		end
	end
	return api
end
return M
