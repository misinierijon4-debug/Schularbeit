-- Zeigt die Szene aus shared/Kunststunde/Szene.luau. Die Zeichnung ist rot und zackig, also von Roan.
-- Spätestens nach 10 Sekunden ist die Kamera wieder frei, auch wenn etwas schiefgeht.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared").Kunststunde
local Zahlen = require(Shared.Zahlen)
local Szene = require(Shared.Szene)
local Strich = require(Shared.Kreidestrich)
local Texte = require(Shared.Texte)
local neu = require(script.Parent.Linien).neu
local M = {}

-- k: gui, sende(name), steuerung(an), zurueck(), map, eltern
function M.neu(k)
	local api = {}
	local lauf
	local flaeche = neu("ScreenGui", "Szene", k.gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 30,
		Enabled = false,
	})
	local schwarz = neu("TextButton", "Schwarz", flaeche, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Modal = true,
	})
	local function zeile(name, y, groesse)
		return neu("TextLabel", name, flaeche, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, y),
			Size = UDim2.new(0.8, 0, 0, groesse + 8),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = groesse,
			TextColor3 = Color3.fromRGB(243, 227, 200),
			TextStrokeTransparency = 0.4,
			Text = "",
		})
	end
	local lampe = neu("Part", "Filmlampe", k.eltern, {
		Size = Vector3.one * 0.1,
		Transparency = 1,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	})
	local licht = neu("SpotLight", "Strahl", lampe, {
		Angle = 75,
		Range = 55,
		Brightness = 2.4,
		Color = Color3.fromRGB(255, 226, 190),
		Shadows = true,
		Enabled = false,
	})
	-- Damit man sich selbst von hinten erkennt
	local schein = neu("PointLight", "Schein", lampe, {
		Range = 12,
		Brightness = 0.5,
		Color = licht.Color,
		Shadows = false,
		Enabled = false,
	})
	local worte, tipp = zeile("Worte", -44, 22), zeile("Tipp", -16, 13)

	function api.laeuft()
		return lauf ~= nil
	end
	function api.ende()
		if not lauf then
			return
		end
		lauf = nil
		licht.Enabled, schein.Enabled = false, false
		flaeche.Enabled = false
		k.zurueck()
		k.steuerung(true)
	end
	-- Alte Zeichnung weg, vor der nächsten Stunde
	function api.putzen()
		if api.zeichnung then
			api.zeichnung:Destroy()
			api.zeichnung = nil
		end
	end
	function api.start(daten)
		api.putzen()
		lauf = daten
		daten.beginn = os.clock()
		k.steuerung(false)
		local euch, ihn = Szene.zeichnung(daten.leute)
		api.zeichnung = neu("Model", "Rotstift", k.eltern, {})
		daten.striche = { {}, {} }
		local T = Zahlen.Tafel
		local ebene = CFrame.new(T.X, T.Y, T.Z + 0.1)
		for i, liste in { euch, ihn } do
			for _, punkte in liste do
				for _, s in Strich.stuecke(punkte, 0.3, 0.014, true) do
					local cf, groesse = Strich.teil(ebene, s, i == 1 and 0.07 or 0.085)
					table.insert(
						daten.striche[i],
						neu("Part", "Strich", api.zeichnung, {
							CFrame = cf,
							Size = groesse,
							Color = Strich.ROT,
							Material = Enum.Material.Neon,
							Transparency = 1,
							Anchored = true,
							CanCollide = false,
							CanTouch = false,
							CanQuery = false,
							CastShadow = false,
						})
					)
				end
			end
		end
		tipp.Text = Texte.sag("Tippen zum Überspringen")
		worte.Text = ""
		flaeche.Enabled = true
	end
	schwarz.Activated:Connect(function()
		if lauf then
			tipp.Text = ""
			k.sende("Weiter")
		end
	end)

	-- Stellt die Kamera und liefert, wie Roan steht. nil, wenn kein Film läuft
	function api.schritt()
		local l = lauf
		if not l then
			return nil
		end
		local t = math.max(0, workspace:GetServerTimeNow() - l.seit)
		if k.map:GetAttribute("Phase") ~= "Film" and t > 0.5 or os.clock() - l.beginn > Zahlen.Film.Grenze then
			api.ende()
			return nil
		end
		local z = Szene.bild(t, l.kurz, l.leute)
		local kamera = workspace.CurrentCamera
		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.CFrame, kamera.FieldOfView = z.kamera, z.winkel
		schwarz.BackgroundTransparency = 1 - z.schwarz
		lampe.CFrame = CFrame.lookAt(z.licht[1], z.licht[2])
		licht.Enabled, schein.Enabled = true, true
		worte.Text = z.text and Texte.sag(z.text) or ""
		-- Die Spitze des letzten Strichs ist dort, wo seine Hand malt
		local spitze
		for i, anteil in { z.euch, z.ihn } do
			local liste = l.striche[i]
			for nr, p in liste do
				local da = nr <= anteil * #liste
				p.Transparency = da and 0 or 1
				if da and anteil < 1 then
					spitze = p.Position
				end
			end
		end
		if z.roan.haltung == "Malt" then
			local wurzel = CFrame.lookAt(z.roan.ort, z.roan.ort + z.roan.blick)
			local ziel = wurzel:PointToObjectSpace(spitze or Vector3.new(-46.5, 6.4, 1))
			-- So weit der Arm reicht, der Rest ist ein sehr langer Zeigestock aus Kreide
			local schulter = Vector3.new(1.1, 6.9, 0)
			local weg = ziel - schulter
			z.roan.ziel = schulter + weg.Unit * math.min(weg.Magnitude, 3.6)
		end
		return z.roan
	end
	return api
end

return M
