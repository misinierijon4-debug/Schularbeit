-- Zeichnet Striche auf den Bildschirm: dünne, gedrehte Rahmen. Keine Bilder, also auch kein Upload.
local Formen = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Kunststunde.Formen)
local M = {
	KREIDE = Color3.fromRGB(236, 233, 220),
	BERNSTEIN = Color3.fromRGB(240, 185, 90),
	DUNKEL = Color3.fromRGB(14, 20, 17),
}

function M.neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

function M.strich(eltern, x1, y1, x2, y2, dick, farbe, durch)
	local dx, dy = x2 - x1, y2 - y1
	local f = M.neu("Frame", "Strich", eltern, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
		Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + dick, dick),
		Rotation = math.deg(math.atan2(dy, dx)),
		BackgroundColor3 = farbe or M.KREIDE,
		BackgroundTransparency = durch or 0,
		BorderSizePixel = 0,
	})
	M.neu("UICorner", "Rund", f, { CornerRadius = UDim.new(1, 0) })
	return f
end

-- Saubere Form, eingepasst in den Kasten x, y, b, h. punkte = true malt sie gepunktet zum Nachfahren
function M.form(eltern, art, x, y, b, h, dick, farbe, durch, punkte)
	local x1, y1, x2, y2 = Formen.kasten(Formen.sauber[art])
	local k = math.min(b / (x2 - x1), h / (y2 - y1))
	local ox, oy = x + (b - (x2 - x1) * k) / 2 - x1 * k, y + (h - (y2 - y1) * k) / 2 - y1 * k
	for _, s in Formen.sauber[art] do
		for i = 2, #s do
			local ax, ay, bx, by = ox + s[i - 1][1] * k, oy + s[i - 1][2] * k, ox + s[i][1] * k, oy + s[i][2] * k
			if punkte then
				local n = math.max(1, math.round(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) / (dick * 2.4)))
				for j = 0, n - 1 do
					local u, v = j / n, (j + 0.5) / n
					M.strich(
						eltern,
						ax + (bx - ax) * u,
						ay + (by - ay) * u,
						ax + (bx - ax) * v,
						ay + (by - ay) * v,
						dick,
						farbe,
						durch
					)
				end
			else
				M.strich(eltern, ax, ay, bx, by, dick, farbe, durch)
			end
		end
	end
end

return M
