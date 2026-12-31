-- Fenster nach der Runde: „Nochmal“ oder „Zur Lobby“. Erst nach dem Schlussbild, jeder wählt für sich.
-- Wer nichts antippt, spielt nochmal (server/Nachrunde.luau).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local t = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprache")).t
local BERNSTEIN, CREME = Color3.fromRGB(240, 185, 90), Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)
local M = {}

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

-- schicht: die eine Zeile über diese Runde (server/Schichtzettel.luau)
local function fenster(me, schicht, gewaehlt)
	local gui = neu("ScreenGui", "Nachrunde", me:WaitForChild("PlayerGui"), {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 40,
	})
	local flaeche = neu("Frame", "Flaeche", gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 5, 3),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Active = true,
	})
	local function zeile(name, text, y, groesse, farbe)
		local l = neu("TextLabel", name, flaeche, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, y),
			Size = UDim2.new(0.9, 0, 0, groesse + 8),
			BackgroundTransparency = 1,
			Text = t(text),
			Font = Enum.Font.GothamBold,
			TextSize = groesse,
			TextColor3 = farbe,
			TextScaled = true, -- auf schmalen Handys lieber kleiner als abgeschnitten
		})
		neu("UITextSizeConstraint", "Schrift", l, { MaxTextSize = groesse, MinTextSize = 9 })
	end
	zeile("Titel", "Noch eine Nacht?", schicht and -98 or -72, 22, CREME)
	if schicht then
		zeile("Schicht", schicht, -62, 16, BERNSTEIN)
	end
	zeile("Unter", "Ohne Wahl geht es gleich weiter", 72, 13, BERNSTEIN)
	for i, w in { { "Nochmal", "Nochmal" }, { "Lobby", "Zur Lobby" } } do
		local k = neu("TextButton", w[1], flaeche, {
			AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0.5),
			Position = UDim2.new(0.5, i == 1 and -9 or 9, 0.5, 0),
			Size = UDim2.fromOffset(190, 74),
			BackgroundColor3 = DUNKEL,
			Text = t(w[2]),
			Font = Enum.Font.GothamBold,
			TextSize = 20,
			TextColor3 = CREME,
			Modal = true, -- gibt am PC die Maus frei
		})
		neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 18) })
		neu("UIStroke", "Rand", k, {
			Color = BERNSTEIN,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		k.Activated:Once(function()
			gewaehlt(w[1])
		end)
	end
	return gui
end

function M.neu(map, me, film)
	local offen
	local nr = 0
	local function schliessen()
		if offen then
			offen:Destroy()
			offen = nil
		end
	end
	map:GetAttributeChangedSignal("Phase"):Connect(function()
		nr += 1
		local jetzt = nr
		schliessen()
		local phase = map:GetAttribute("Phase")
		if phase ~= "Sieg" and phase ~= "Verloren" then
			return
		end
		task.wait(phase == "Sieg" and 0.5 or 3.5) -- erst Schlussbild oder Fang zeigen
		while nr == jetzt and film.laeuft() do
			task.wait(0.1)
		end
		local remote = ReplicatedStorage:WaitForChild("Rundenwahl", 5)
		-- Hat die nächste Runde (samt kurzem Film) schon begonnen, kommt kein Fenster mehr
		if nr ~= jetzt or not remote then
			return
		end
		offen = fenster(me, map:GetAttribute("Schichtzettel"), function(wahl)
			schliessen()
			remote:FireServer(wahl)
		end)
	end)
	-- Der kurze Vorspann beginnt, während die alte Phase noch gilt
	me:GetAttributeChangedSignal("Film"):Connect(function()
		if me:GetAttribute("Film") ~= "aus" then
			nr += 1
			schliessen()
		end
	end)
end

return M
