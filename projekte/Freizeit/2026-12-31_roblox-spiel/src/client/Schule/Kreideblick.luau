-- Kreidefiguren in 1b: Wenn niemand hinsieht, drehen sie heimlich den Kopf Richtung Spieler.
-- Reiner Blick-Effekt auf dem eigenen Handy (wie Bilder.luau).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Regeln = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Schule"):WaitForChild("Regeln"))
local M = {}

function M.neu(dinge)
	local figuren = {}
	for _, ding in dinge.Kreidefigur or {} do
		local modell = ding:FindFirstChildOfClass("Model")
		if modell and modell.PrimaryPart then
			table.insert(figuren, {
				ding = ding,
				modell = modell,
				basis = modell:GetPivot(),
				zustand = {},
				gedreht = false,
			})
		end
	end

	local function runde()
		for _, f in figuren do
			f.zustand = {}
			f.gedreht = false
			f.modell:PivotTo(f.basis)
		end
	end

	local function schritt(auge, blick, dt)
		for _, f in figuren do
			local sichtbar = Regeln.imBlick(auge, blick, f.ding.Position)
			if Regeln.bildSchritt(f.zustand, sichtbar, dt) and not f.gedreht then
				f.gedreht = true
				local ziel = Vector3.new(auge.X, f.basis.Position.Y, auge.Z)
				if (ziel - f.basis.Position).Magnitude > 0.5 then
					f.modell:PivotTo(CFrame.lookAt(f.basis.Position, ziel))
				end
			end
		end
	end

	return { schritt = schritt, runde = runde }
end

return M
