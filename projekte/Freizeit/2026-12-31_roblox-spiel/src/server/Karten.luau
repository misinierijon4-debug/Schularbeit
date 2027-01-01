-- Holt genau die Karte der gewählten Nacht nach Workspace. Die Karten der anderen Nächte liegen in ServerStorage.Karten
-- (das Handy lädt sie nie) und werden hier gelöscht, damit ihre Marken die laufende Nacht nicht stören.
-- Die Fabrik steht von Anfang an in Workspace.
local M = {}

local BLICK = {
	Kirmes = Vector3.new(0, 3.2, 0), -- Blick vom Kassenhaus direkt aufs Karussell
	Nachsitzen = Vector3.new(-48, 3.5, 4), -- Blick in Klasse 1a zur Tafel
}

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
	local starts = {}
	for _, o in karte:GetDescendants() do
		if o:IsA("SpawnLocation") then
			table.insert(starts, o)
		end
	end
	if umstellen and #starts > 0 then
		local blick = BLICK[nacht.karte]
		local function zielCFrame(sp)
			local pos = sp.CFrame.Position + Vector3.new(0, 3.2, 0)
			if blick and (blick - pos).Magnitude > 1 then
				return CFrame.lookAt(pos, Vector3.new(blick.X, pos.Y, blick.Z))
			end
			return sp.CFrame + Vector3.new(0, 3.2, 0)
		end
		local function stelle(c, sp)
			if not c then
				return
			end
			local wurzel = c.PrimaryPart or c:FindFirstChild("HumanoidRootPart")
			if not wurzel then
				return
			end
			wurzel.AssemblyLinearVelocity = Vector3.zero
			c:PivotTo(zielCFrame(sp))
		end
		local zaehler = 0
		local function binde(p)
			zaehler += 1
			local sp = starts[(zaehler - 1) % #starts + 1]
			pcall(function()
				p.RespawnLocation = sp
			end)
			if p.Character then
				stelle(p.Character, sp)
			end
			-- Falls die Figur erst nach Karten.hole erscheint (häufig auf privaten Servern), einmal sauber umstellen
			if p.CharacterAdded then
				local einmal = false
				p.CharacterAdded:Connect(function(c)
					if einmal then
						return
					end
					einmal = true
					task.defer(function()
						stelle(c, sp)
					end)
				end)
			end
		end
		local players = game:GetService("Players")
		for _, p in players:GetPlayers() do
			binde(p)
		end
		if players.PlayerAdded then
			players.PlayerAdded:Connect(binde)
		end
	end
	return karte
end

return M
