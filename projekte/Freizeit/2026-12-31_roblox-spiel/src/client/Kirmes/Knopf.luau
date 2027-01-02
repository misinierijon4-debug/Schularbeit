-- Ein Finger hält die Aktion, der andere kann sich weiter umsehen.
local Eingabe = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local t = require(RS:WaitForChild("Shared"):WaitForChild("Sprache")).t
local Film = require(script.Parent.Parent:WaitForChild("FilmKirmes"))
local bau = require(script.Parent.Parent:WaitForChild("Anzeige")).bau
local neu = bau.neu
local M = {}
local gold = Color3.fromRGB(255, 193, 96)
local dunkel = Color3.fromRGB(26, 16, 14)
local creme = Color3.fromRGB(255, 239, 203)
local worte = {
	Holen = "Kurbel nehmen",
	Einsetzen = "Kurbel einsetzen",
	Kurbeln = "Halten · Kurbeln",
	Retten = "Halten · Retten",
	Licht = "Strahler",
	Glocke = "Glocke",
}

function M.neu(gui, me, remote)
	local hinter = neu(
		"ScreenGui",
		"Maskenblick",
		gui,
		{ ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 3, ScreenInsets = Enum.ScreenInsets.None }
	)
	local augen = Film.auge(hinter)
	local schwarz = neu(
		"Frame",
		"Schwarz",
		hinter,
		{ BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false }
	)
	local vorn = neu("ScreenGui", "Kirmes", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	})
	local function knopf(name, x, y, b, h)
		local o = neu("TextButton", name, vorn, {
			Size = UDim2.fromOffset(b, h),
			Position = x,
			AnchorPoint = y,
			BackgroundColor3 = dunkel,
			TextColor3 = creme,
			TextSize = 18,
			Text = "",
			Font = Enum.Font.GothamBold,
			Visible = false,
			BorderSizePixel = 0,
		})
		bau.rund(o)
		neu("UIStroke", "Rand", o, { Color = gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		return o
	end
	local aktion = knopf("Aktion", UDim2.new(0.5, 0, 1, -31), Vector2.new(0.5, 1), 202, 62)
	local lampe = knopf("Lampe", UDim2.new(1, -12, 0.56, 0), Vector2.new(1, 0.5), 58, 54)
	-- Kleine Taschenlampe aus Griff, Kopf und Lichtkegel
	for i, b in { { -8, 7, 17, 8 }, { 0, 0, 8, 15 }, { 10, -10, 10, 19 } } do
		local f = neu("Frame", "Form" .. i, lampe, {
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.new(0.5, b[1], 0.5, b[2]),
			Size = UDim2.fromOffset(b[3], b[4]),
			Rotation = -42,
			BackgroundColor3 = i == 3 and gold or creme,
			BorderSizePixel = 0,
		})
		bau.rund(f)
	end
	local nochmal = knopf("Nochmal", UDim2.new(0.5, 0, 1, -24), Vector2.new(0.5, 1), 230, 58)
	nochmal.Modal = true
	local satz = neu("TextLabel", "Satz", vorn, {
		Text = "",
		Font = Enum.Font.GothamBold,
		TextColor3 = creme,
		TextStrokeTransparency = 0.16,
		TextScaled = true,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 62),
		Size = UDim2.new(0.78, 0, 0, 32),
	})
	neu("UITextSizeConstraint", "Schrift", satz, { MaxTextSize = 23 })
	local balken = neu("Frame", "Fortschritt", aktion, {
		Size = UDim2.fromOffset(168, 4),
		Position = UDim2.new(0.5, -84, 1, -12),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(79, 55, 36),
	})
	local fuellung = neu("Frame", "Gold", balken, { BackgroundColor3 = gold, BorderSizePixel = 0 })
	for i = 1, 3 do
		neu("Frame", "Viertelmarkierung", balken, {
			BackgroundColor3 = dunkel,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(i / 4, 0),
			Size = UDim2.new(0, 3, 1, 0),
		})
	end
	local finger, was, erneuern
	local function los()
		if finger then
			remote:FireServer("Los")
		end
		finger = nil
	end
	local function halte(e)
		if not finger and aktion.Visible and worte[was] then
			if was == "Kurbeln" or was == "Retten" then
				finger = e
			end
			remote:FireServer("Halten", was)
			erneuern = os.clock() + 0.16
		end
	end
	aktion.InputBegan:Connect(function(e)
		if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
			halte(e)
		end
	end)
	lampe.Activated:Connect(function()
		remote:FireServer("Lampe")
	end)
	nochmal.Activated:Connect(function()
		remote:FireServer("Nochmal")
	end)
	Eingabe.InputBegan:Connect(function(e, benutzt)
		if benutzt then
			return
		end
		if e.KeyCode == Enum.KeyCode.E then
			halte(e)
		elseif e.KeyCode == Enum.KeyCode.F and lampe.Visible then
			remote:FireServer("Lampe")
		end
	end)
	Eingabe.InputEnded:Connect(function(e)
		if
			finger
			and (
				e == finger
				or (
					finger.UserInputType ~= Enum.UserInputType.Touch
					and e.UserInputType == finger.UserInputType
					and e.KeyCode == finger.KeyCode
				)
			)
		then
			los()
		end
	end)
	if Eingabe.WindowFocusReleased then
		Eingabe.WindowFocusReleased:Connect(los)
	end
	local spruch, bis, vorher = "", 0, nil
	local function bild(karte, phase, zeit, ende, dunkelheit)
		local fahrt = phase == "Fahrt" and karte:GetAttribute("Beginn") ~= nil
		local gefangen = fahrt and me:GetAttribute("Gefangen") == true
		local matt = me:GetAttribute("Flackert") == true
		schwarz.Visible = fahrt and (dunkelheit or matt)
		schwarz.BackgroundTransparency = dunkelheit and 0 or 0.17
		augen(gefangen and 0.95 or 0)
		local neuWas = fahrt and me:GetAttribute("Aktion") or ""
		if neuWas ~= was then
			los()
			was = neuWas
		end
		if finger and was == "Kurbeln" and not me:GetAttribute("AmPult") then
			los()
		end
		if finger and os.clock() >= erneuern then
			remote:FireServer("Halten", was)
			erneuern = os.clock() + 0.16
		end
		aktion.Visible = worte[was] ~= nil
		if aktion.Visible then
			aktion.Text =
				t(if was == "Kurbeln" and not me:GetAttribute("AmPult") then "Zum Pult schauen" else worte[was])
			balken.Visible = was == "Kurbeln" or was == "Retten"
			fuellung.Size =
				UDim2.fromScale((was == "Kurbeln" and karte:GetAttribute("Stand") or me:GetAttribute("Hilfe")) or 0, 1)
		end
		lampe.Visible = fahrt and not gefangen
		lampe.Form3.Visible = me:GetAttribute("Lampe") == true
		nochmal.Visible = phase == "Ende"
			and ende >= 3
			and (not me:GetAttribute("Reise") or me:GetAttribute("Reise") == "fehler")
		nochmal.Text = t("Noch einmal")
		local hinweis = ""
		if phase == "Ende" and ende >= 1.2 then
			hinweis = karte:GetAttribute("Gut") and "Diesmal lacht niemand." or "Die Vorstellung endet nie."
		elseif fahrt and not gefangen then
			local traeger = karte:GetAttribute("Traeger") or ""
			if karte:GetAttribute("Rettung") then
				hinweis = "Hol mich vom Pferd!"
			elseif karte:GetAttribute("Pause") then
				if karte:GetAttribute("Viertel") == 2 and not karte:GetAttribute("Allein") then
					hinweis = "Wechselt euch ab!"
				end
			elseif (karte:GetAttribute("Fund") or 0) > 0 then
				hinweis = if traeger == me.Name
					then "Zurück zum Pult!"
					elseif traeger == "" then "Die Kurbel!"
					else "Schau Hasan an!"
			elseif zeit >= 12 and not karte:GetAttribute("Begonnen") then
				hinweis = "Dreh das Karussell an."
			elseif karte:GetAttribute("Kurbelt") and karte:GetAttribute("Kurbler") ~= me.Name then
				hinweis = "Schau Hasan an!"
			end
		end
		if hinweis ~= vorher then
			spruch, bis, vorher = hinweis, os.clock() + 3.4, hinweis
		end
		satz.Text = os.clock() < bis and not schwarz.Visible and spruch ~= "" and t(spruch) or ""
	end
	return { bild = bild, vorn = vorn }
end
return M
