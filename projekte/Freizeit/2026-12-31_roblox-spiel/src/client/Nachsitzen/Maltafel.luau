-- Eigene Striche auf dem Touchscreen oder mit der Maus. Die Formerkennung bleibt beim Server.
local input = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Stift = require(Shared:WaitForChild("Kunststunde"):WaitForChild("Stift"))
local Linien = require(script.Parent.Parent:WaitForChild("Kunststunde"):WaitForChild("Linien"))

local M = {}

function M.neu(tafel, titel, knopf, tr, sende)
	local feld = Instance.new("TextButton")
	feld.Name = "Zeichenfeld"
	feld.Text = ""
	feld.AutoButtonColor = false
	feld.Modal = true -- beim Malen im First-Person-Spiel die Maus freigeben
	feld.ClipsDescendants = true
	feld.BackgroundColor3 = Color3.fromRGB(38, 51, 40)
	feld.Position = UDim2.fromScale(0.04, 0.17)
	feld.Size = UDim2.fromScale(0.92, 0.61)
	feld.Parent = tafel

	local radieren = knopf(
		tafel,
		"Radieren",
		tr("Löschen"),
		UDim2.fromScale(0.04, 0.8),
		UDim2.fromScale(0.35, 0.19),
		Color3.fromRGB(65, 69, 59)
	)
	local fertig = knopf(
		tafel,
		"Abgeben",
		tr("Abgeben"),
		UDim2.fromScale(0.44, 0.8),
		UDim2.fromScale(0.52, 0.19),
		Color3.fromRGB(48, 112, 76)
	)
	local zu = knopf(
		tafel,
		"Schliessen",
		"×",
		UDim2.fromScale(0.86, 0),
		UDim2.fromScale(0.14, 0.17),
		Color3.fromRGB(65, 69, 59)
	)
	titel.Text = tr("An der Tafel zeichnen")
	titel.Size = UDim2.fromScale(0.8, 0.16)
	titel.Position = UDim2.fromScale(0.03, 0)
	local striche, finger, punkte = {}, nil, 0
	local function leeren()
		striche, finger, punkte = {}, nil, 0
		for _, linie in feld:GetChildren() do
			if linie.Name == "Strich" then
				linie:Destroy()
			end
		end
	end
	radieren.Activated:Connect(leeren)
	local function zeigen(an)
		leeren()
		tafel.Visible = an
	end
	zu.Activated:Connect(function()
		zeigen(false)
	end)
	local function punkt(eingabe)
		local lage, groesse = feld.AbsolutePosition, feld.AbsoluteSize
		return {
			math.clamp(eingabe.Position.X - lage.X, 0, groesse.X),
			math.clamp(eingabe.Position.Y - lage.Y, 0, groesse.Y),
		}
	end
	feld.InputBegan:Connect(function(e)
		if not tafel.Visible or finger or #striche >= 12 or punkte >= 480 then
			return
		end
		if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
			finger = e
			table.insert(striche, { punkt(e) })
			punkte += 1
		end
	end)
	local function weiter(e)
		if not finger or not tafel.Visible or punkte >= 480 then
			return
		end
		local maus = finger.UserInputType == Enum.UserInputType.MouseButton1
			and e.UserInputType == Enum.UserInputType.MouseMovement
		if e ~= finger and not maus then
			return
		end
		local linie, neu = striche[#striche], punkt(e)
		local alt = linie[#linie]
		if (neu[1] - alt[1]) ^ 2 + (neu[2] - alt[2]) ^ 2 >= 4 then
			Linien.strich(feld, alt[1], alt[2], neu[1], neu[2], 4)
			table.insert(linie, neu)
			punkte += 1
		end
	end
	local bewegen = input.InputChanged:Connect(weiter)
	local function strichEnde()
		if not finger then
			return
		end
		if #striche[#striche] == 1 then
			table.remove(striche)
			punkte -= 1
		end
		finger = nil
	end
	local loslassen = input.InputEnded:Connect(function(e)
		if e == finger then
			weiter(e)
			strichEnde()
		end
	end)
	-- Beim Wechsel der App kommt eventuell kein InputEnded mehr. Die Zeichnung
	-- selbst behalten; nur den alten, nicht mehr existierenden Finger loslassen.
	local fokus = input.WindowFocusReleased and input.WindowFocusReleased:Connect(strichEnde)
	fertig.Activated:Connect(function()
		if finger or not tafel.Visible or #striche == 0 then
			return
		end
		local g = feld.AbsoluteSize
		if g.X <= 0 or g.Y <= 0 then
			return
		end
		local paket = {}
		for _, flach in Stift.packe(striche, g.X, g.Y) do
			local linie = {}
			for i = 1, #flach, 2 do
				table.insert(linie, { flach[i] / 1000, flach[i + 1] / 1000 })
			end
			table.insert(paket, linie)
		end
		sende(paket)
		zeigen(false)
	end)
	return zeigen,
		function()
			bewegen:Disconnect()
			loslassen:Disconnect()
			if fokus then
				fokus:Disconnect()
			end
		end
end

return M
