-- Malen an der Tafel: Die Kamera fährt heran, der Finger malt. Nach kurzem Warten geht das Bild an den Server.
-- Der eigene Strich ist nur auf diesem Bildschirm zu sehen und verschwindet, sobald die saubere Zeichnung da ist.
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zahlen = require(Shared.Kunststunde.Zahlen)
local Stift = require(Shared.Kunststunde.Stift)
local Texte = require(Shared.Kunststunde.Texte)
local Linien = require(script.Parent.Linien)
local neu, sag = Linien.neu, Texte.sag
local M = { PUNKTE = 600 } -- so viele Bildpunkte merkt sich das Handy höchstens

local GRUND = {
	Unklar = "Fast! Noch einmal.",
	Klein = "Mal mit dem Finger.",
	Kaputt = "Fast! Noch einmal.",
	Kreide = "Dafür reicht deine Kreide nicht.",
	Schon = "Das gibt es schon.",
	Tempo = "Kurz warten.",
	Zeigen = "Warte, bis dein Freund dir ein Bild zeigt.",
	Leer = "Das hilft hier nicht.",
	Fern = "Geh näher an die Tafel.",
}

-- k: me, sende(name, wert), steuerung(an), zurueck() gibt die Kamera wieder her, wunsch()
-- k.tafel(): nur wenn es mehrere Tafeln gibt. Lage der Kamera vor der Tafel, die gerade gemeint ist
function M.neu(k)
	local api = {}
	local offen, von, seit = false, nil, 0
	local striche, jetzt, finger, los, punkte = {}, nil, nil, nil, 0
	local gesendet
	local leinwand = neu("ScreenGui", "Leinwand", k.gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 10,
		Enabled = false,
	})
	local flaeche = neu("TextButton", "Flaeche", leinwand, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Modal = true, -- gibt am PC die Maus frei
	})
	local function schicht(name, eltern)
		return neu("Frame", name, eltern, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	end
	local hilfe = schicht("Hilfe", flaeche)
	local farbe = schicht("Kreide", flaeche)
	local rand = neu("ScreenGui", "Malknoepfe", k.gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 11,
		Enabled = false,
	})
	local worte = neu("TextLabel", "Worte", rand, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.new(0.6, 0, 0, 28),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = Linien.KREIDE,
		TextStrokeTransparency = 0.5,
		Text = "",
	})

	-- Nicht ganz am Rand: Dort liegen Daumen, Kameraloch und bei einem Mitspieler ein kaputtes Stück Bildschirm
	local function knopf(name, x, y)
		local b = neu("TextButton", name, rand, {
			AnchorPoint = Vector2.new(1, y),
			Position = UDim2.new(x, 0, y, y == 0 and 14 or -14),
			Size = UDim2.fromOffset(60, 60),
			BackgroundColor3 = Linien.DUNKEL,
			BackgroundTransparency = 0.2,
			Text = "",
			AutoButtonColor = true,
		})
		neu("UICorner", "Ecke", b, { CornerRadius = UDim.new(1, 0) })
		return b
	end
	local zu = knopf("Zurueck", 0.86, 0)
	Linien.strich(zu, 20, 20, 40, 40, 4)
	Linien.strich(zu, 40, 20, 20, 40, 4)
	local schwamm = knopf("Wischen", 0.86, 1)
	local block = neu("Frame", "Schwamm", schwamm, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 18),
		Rotation = -18,
		BackgroundColor3 = Color3.fromRGB(226, 190, 92),
		BorderSizePixel = 0,
	})
	neu("UICorner", "Ecke", block, { CornerRadius = UDim.new(0, 5) })

	-- Die Formen als kleine Bilder. Antippen zeigt sie blass zum Nachfahren
	local felder = {}
	-- Die Leiste beginnt unter den Knöpfen von Roblox und schrumpft, bis alle Bilder auf ein flaches Handy passen
	local leiste = neu("Frame", "Leiste", rand, {
		Position = UDim2.fromOffset(14, 62),
		Size = UDim2.new(0, 68, 1, -72),
		BackgroundTransparency = 1,
	})
	local leistenhoehe = #Zahlen.Reihenfolge * 78 - 10
	local mass = neu("UIScale", "Mass", leiste, { Scale = 1 })
	local function passend()
		mass.Scale = math.clamp((rand.AbsoluteSize.Y - 72) / leistenhoehe, 0.4, 1)
	end
	local function zeigeHilfe(art)
		hilfe:ClearAllChildren()
		if art then
			local g = flaeche.AbsoluteSize
			local h = g.Y * 0.62
			Linien.form(hilfe, art, g.X / 2 - h, g.Y * 0.2, h * 2, h, 8, Linien.KREIDE, 0.72, true)
		end
	end
	local function leeren()
		farbe:ClearAllChildren()
		striche, jetzt, finger, los, punkte = {}, nil, nil, nil, 0
		schwamm.Visible = false
	end
	for i, art in Zahlen.Reihenfolge do
		local f = neu("TextButton", art, leiste, {
			Position = UDim2.fromOffset(0, (i - 1) * 78),
			Size = UDim2.fromOffset(68, 68),
			BackgroundColor3 = Linien.DUNKEL,
			BackgroundTransparency = 0.25,
			Text = "",
		})
		neu("UICorner", "Ecke", f, { CornerRadius = UDim.new(0, 14) })
		local bild = schicht("Bild", f)
		Linien.form(bild, art, 14, 8, 40, 38, 3)
		for j = 1, Zahlen.Kosten[art] do -- kostet so viele Stücke Kreide
			local x = 34 + (j - (Zahlen.Kosten[art] + 1) / 2) * 13
			Linien.strich(bild, x - 2, 57, x + 2, 57, 5, Color3.fromRGB(190, 188, 176))
		end
		felder[art] = neu("UIStroke", "Rand", f, {
			Color = Linien.BERNSTEIN,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
		})
		f.Activated:Connect(function()
			if offen and not gesendet then
				leeren()
				zeigeHilfe(art)
				k.sende("Hilfe", art)
				worte.Text = sag("Fahr die blasse Linie nach.")
			end
		end)
	end

	function api.zu()
		if not offen then
			return
		end
		offen, gesendet = false, nil
		leinwand.Enabled, rand.Enabled = false, false
		ProximityPromptService.Enabled = true
		leeren()
		zeigeHilfe(nil)
		k.zurueck()
		k.steuerung(true)
	end
	function api.auf()
		if offen then
			return
		end
		offen, gesendet = true, nil
		von, seit = workspace.CurrentCamera.CFrame, os.clock()
		k.steuerung(false)
		leeren()
		zeigeHilfe(nil)
		local wunsch = k.wunsch()
		for art, r in felder do
			r.Enabled = art == wunsch
		end
		worte.Text = sag("Mal mit dem Finger.")
		leinwand.Enabled, rand.Enabled = true, true
		ProximityPromptService.Enabled = false -- sonst klebt „Tafel · Malen“ mitten auf dem Bild und fängt den Finger ab
	end
	function api.offen()
		return offen
	end
	zu.Activated:Connect(api.zu)
	schwamm.Activated:Connect(leeren)

	local function ort(eingabe)
		local p, a = eingabe.Position, flaeche.AbsolutePosition
		return { p.X - a.X, p.Y - a.Y }
	end
	local function weiter(eingabe)
		local p = ort(eingabe)
		local letzter = jetzt[#jetzt]
		local weg = math.sqrt((p[1] - letzter[1]) ^ 2 + (p[2] - letzter[2]) ^ 2)
		if weg < 5 or punkte >= M.PUNKTE then
			return
		end
		punkte += 1
		Linien.strich(farbe, letzter[1], letzter[2], p[1], p[2], 7)
		table.insert(jetzt, p)
	end
	flaeche.InputBegan:Connect(function(eingabe)
		local art = eingabe.UserInputType
		if not offen or gesendet or finger or punkte >= M.PUNKTE then
			return
		end
		if art == Enum.UserInputType.Touch or art == Enum.UserInputType.MouseButton1 then
			finger, los = eingabe, nil
			jetzt = { ort(eingabe) }
			punkte += 1
			table.insert(striche, jetzt)
			schwamm.Visible = true
		end
	end)
	UserInputService.InputChanged:Connect(function(eingabe)
		-- Beim Finger ist es dasselbe Objekt wie am Anfang, bei der Maus ein eigenes
		local maus = finger
			and finger.UserInputType == Enum.UserInputType.MouseButton1
			and eingabe.UserInputType == Enum.UserInputType.MouseMovement
		if finger and (eingabe == finger or maus) then
			weiter(eingabe)
		end
	end)
	UserInputService.InputEnded:Connect(function(eingabe)
		if finger and eingabe == finger then
			weiter(eingabe)
			finger, los = nil, os.clock()
		end
	end)

	-- Antwort vom Server
	function api.ergebnis(e)
		if not offen then
			return
		end
		gesendet = nil
		leeren()
		if e.ok then
			zeigeHilfe(nil)
			worte.Text = ""
			rand.Enabled = false
			local diese = seit
			task.delay(0.9, function() -- kurz zusehen, wie die saubere Zeichnung entsteht
				if seit == diese then
					api.zu()
				end
			end)
			gesendet = os.clock()
			return
		end
		worte.Text = sag(e.hilfe and "Fahr die blasse Linie nach." or GRUND[e.grund] or GRUND.Unklar)
		if e.hilfe then
			zeigeHilfe(e.hilfe)
		end
	end

	-- Jedes Bild: Kamera an die Tafel, und nach der Wartezeit ab zum Server
	function api.schritt()
		if not offen then
			return
		end
		passend()
		local kamera = workspace.CurrentCamera
		local t, u = Zahlen.Tafel, math.clamp((os.clock() - seit) / 0.45, 0, 1)
		u = u * u * (3 - 2 * u)
		local ziel = k.tafel and k.tafel() or CFrame.new(t.X, t.Y, t.Z + 5.6)
		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.CFrame = von:Lerp(ziel, u)
		kamera.FieldOfView = 70 + (52 - 70) * u
		if gesendet then
			if os.clock() - gesendet > 4 then -- keine Antwort: nicht hängen bleiben
				gesendet = nil
				leeren()
				worte.Text = sag("Fast! Noch einmal.")
			end
		elseif los and not finger and os.clock() - los > Zahlen.Malen.Warten then
			local g = flaeche.AbsoluteSize
			gesendet = os.clock()
			k.sende("Malen", Stift.packe(striche, g.X, g.Y))
		end
	end
	return api
end

return M
