local luft = require(script.Parent.Luft)
local M = {}
local slots = {}
function M.exit(p)
	local slot = slots[p]
	if not slot then
		return
	end
	slots[p] = nil
	luft.ende(p)
	slot:SetAttribute("Besetzt", false)
	p:SetAttribute("Versteckt", false)
	local char = p.Character
	if char and char.PrimaryPart then
		char:PivotTo(CFrame.new(slot.Position + Vector3.new(0, -0.8, 4.5)) * CFrame.Angles(0, math.pi, 0))
		char.PrimaryPart.Anchored = false
	end
end
function M.enter(p, slot)
	if slots[p] or slot:GetAttribute("Besetzt") then
		return
	end
	local char = p.Character
	slot:SetAttribute("Besetzt", true)
	slots[p] = slot
	p:SetAttribute("Versteckt", true)
	char.PrimaryPart.Anchored = true
	char:PivotTo(CFrame.new(slot.Position) * CFrame.Angles(0, math.pi, 0))
end
return M
