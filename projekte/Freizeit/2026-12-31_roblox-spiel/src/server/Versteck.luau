local luft = require(script.Parent.Luft)
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config).Gefahren
local regeln = require(shared.Gefahren)
local M = {}
local slots = {}
function M.exit(p)
	local entry = slots[p]
	if not entry then
		return
	end
	local slot = entry.slot
	slots[p] = nil
	luft.ende(p)
	slot:SetAttribute("Besetzt", false)
	p:SetAttribute("Versteckt", false)
	p:SetAttribute("Schmilzt", nil)
	local char = p.Character
	if char and char.PrimaryPart then
		char:PivotTo(CFrame.new(slot.Position + Vector3.new(0, -0.8, 4.5)) * CFrame.Angles(0, math.pi, 0))
		char.PrimaryPart.Anchored = false
	end
end
function M.enter(p, slot)
	if
		slots[p]
		or slot:GetAttribute("Besetzt")
		or (slot:GetAttribute("GesperrtBis") or 0) > workspace:GetServerTimeNow()
	then
		return
	end
	local char = p.Character
	slot:SetAttribute("Besetzt", true)
	slots[p] = { slot = slot, alter = 0 }
	p:SetAttribute("Versteckt", true)
	char.PrimaryPart.Anchored = true
	char:PivotTo(CFrame.new(slot.Position) * CFrame.Angles(0, math.pi, 0))
end
function M.tick(p, dt, pause)
	local entry = slots[p]
	if not entry then
		return
	end
	local alter, warn, raus = regeln.spind(cfg, entry.alter, dt, pause)
	entry.alter = alter
	if raus then
		entry.slot:SetAttribute("GesperrtBis", workspace:GetServerTimeNow() + cfg.SpindSperre)
		M.exit(p)
	elseif warn then
		p:SetAttribute("Schmilzt", math.ceil(cfg.SpindEnde - alter))
	end
end
return M
