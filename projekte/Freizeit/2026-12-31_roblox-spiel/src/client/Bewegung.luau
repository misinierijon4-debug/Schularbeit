-- Beide Rigs nutzen Motor6D. Das einfache Rig hat die Gelenke in der Mitte der Glieder.
local M = {}
local joints = {
	["Arm-1Joint"] = { "Arm", -1, 1.26 },
	Arm1Joint = { "Arm", 1, 1.26 },
	["Bein-1Joint"] = { "Bein", -1, 0.88 },
	Bein1Joint = { "Bein", 1, 0.88 },
	HeadJoint = { "Kopf", 1, 0.73 },
	["Left Shoulder"] = { "Arm", -1, 0 },
	["Right Shoulder"] = { "Arm", 1, 0 },
	["Left Hip"] = { "Bein", -1, 0 },
	["Right Hip"] = { "Bein", 1, 0 },
	Neck = { "Kopf", 1, 0 },
}
function M.start(name)
	local last
	local motors = {}
	local phase, pace, attack = 0, 0, 0
	game:GetService("RunService").PreSimulation:Connect(function(dt)
		local actor = workspace:FindFirstChild(name)
		if actor ~= last then
			last = actor
			table.clear(motors)
			phase, pace, attack = 0, 0, 0
		end
		if not actor or not actor.PrimaryPart then
			return
		end
		if not next(motors) then
			for _, v in actor:GetDescendants() do
				if v:IsA("Motor6D") and joints[v.Name] then
					motors[v] = joints[v.Name]
				end
			end
		end
		local speed = (actor.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		local chasing = actor:GetAttribute("Zustand") == "Jagd"
		local blend = 1 - math.exp(-10 * dt)
		attack += ((chasing and 1 or 0) - attack) * blend
		pace += (math.clamp(speed / 8, 0, 1) - pace) * blend
		phase += math.min(speed, 20) * dt * (1.12 - 0.37 * attack)
		for joint, info in motors do
			if not joint.Parent then
				motors[joint] = nil
				continue
			end
			local kind, side, h = table.unpack(info)
			local swing = math.sin(phase) * pace * side
			local angle
			if kind == "Kopf" then
				local scan = actor:GetAttribute("Zustand") == "Suche" and 0.65 or 0.07
				angle = CFrame.Angles(
					0.08 * attack + 0.04 * math.sin(phase * 2) * pace,
					math.sin(os.clock() * 2.4) * scan,
					0.07
				)
			elseif kind == "Bein" then
				angle = CFrame.Angles(swing * (0.48 + 0.25 * attack), 0, 0)
			else
				angle = CFrame.Angles(0.13 + attack * 1.03 - 0.42 * swing, 0, side * 0.12)
			end
			joint.Transform = CFrame.new(0, h, 0) * angle * CFrame.new(0, -h, 0)
		end
	end)
end
return M
