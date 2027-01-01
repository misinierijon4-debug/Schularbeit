-- Holt genau die Karte der gewählten Nacht nach Workspace. Die Karten der anderen Nächte liegen in ServerStorage.Karten
-- (das Handy lädt sie nie) und werden hier gelöscht, damit ihre Marken die laufende Nacht nicht stören.
-- Die Fabrik steht von Anfang an in Workspace.
local M = {}

-- nacht: Eintrag aus Naechte.luau. umstellen: Wer schon eine Figur hat, steht danach auf einem Startpunkt der Karte
function M.hole(nacht, umstellen)
	local lager = game:GetService("ServerStorage"):FindFirstChild("Karten")
	local karte = workspace:FindFirstChild(nacht.karte)
	if not karte then
		karte = assert(lager and lager:FindFirstChild(nacht.karte), `Karte {nacht.karte} fehlt`)
		-- Erst die neue Karte, dann die Fabrik weg: So steht niemand im Leeren
		karte.Parent = workspace
		local fabrik = workspace:FindFirstChild("Fabrik")
		if fabrik then
			fabrik:Destroy()
		end
		umstellen = true
	end
	if lager then
		lager:Destroy()
	end
	if umstellen then
		local starts = {}
		for _, o in karte:GetDescendants() do
			if o:IsA("SpawnLocation") then
				table.insert(starts, o)
			end
		end
		for i, p in game:GetService("Players"):GetPlayers() do
			local c = p.Character
			if c and c.PrimaryPart and #starts > 0 then
				c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
				c:PivotTo(starts[(i - 1) % #starts + 1].CFrame + Vector3.new(0, 3.2, 0))
			end
		end
	end
	return karte
end

return M
