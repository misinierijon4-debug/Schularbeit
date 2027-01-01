-- Das Handy sendet nur eine Richtung. Ursprung, Licht, Hindernisse und Zeit bestimmt der Server.
local M = {}
local flach = Vector3.new(1, 0, 1)

function M.melde(s, v, zeit)
	if typeof(v) ~= "Vector3" or not (math.abs(v.Magnitude - 1) < 0.02) then
		return
	end
	if s.seit and zeit - s.seit < 0.035 then
		return
	end
	s.seit, s.blick = zeit, v.Unit
end

function M.sieht(s, wurzel, ziel, zeit, frei)
	if not s.blick or zeit - s.seit > 0.4 then
		return false
	end
	local r = s.blick * flach
	-- Die Kamera darf der Körperdrehung etwas voraus sein. Im Sattel dreht sich nur der Kopf.
	if not s.sitz and r.Magnitude > 0.12 and r.Unit:Dot(wurzel.CFrame.LookVector) < 0.25 then
		return false
	end
	local auge = wurzel.Position + Vector3.new(0, 1.5, 0)
	local hin = ziel - auge
	local d = hin.Magnitude
	if d < 0.05 or d > (s.lampe and 45 or 20) then
		return false
	end
	if s.blick:Dot(hin.Unit) < math.cos(math.rad(57)) then
		return false
	end
	return frei(auge, hin)
end

function M.strahl(karte, nurFest)
	local filter = RaycastParams.new()
	filter.RespectCanCollide = nurFest == true
	filter.FilterType = Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances = { karte }
	return function(von, hin)
		return workspace:Raycast(von, hin, filter) == nil
	end
end

return M
