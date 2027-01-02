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

local function aktuell(s, wurzel, zeit)
	if not s.blick or zeit - s.seit > 0.4 then
		return false
	end
	local r = s.blick * flach
	-- Die Kamera darf der Körperdrehung etwas voraus sein. Im Sattel dreht sich nur der Kopf.
	if not s.sitz and r.Magnitude > 0.12 and r.Unit:Dot(wurzel.CFrame.LookVector) < 0.25 then
		return false
	end
	return true
end

-- Nah am Pult reicht ein Blick zum oberen Beschlag. Wer Hasan direkt anvisiert,
-- arbeitet auch dann nicht weiter, wenn er gerade hinter dem Pult steht.
function M.amPult(s, pult, hasan, zeit)
	if not aktuell(s, s.w, zeit) or s.sitz then
		return false
	end
	local auge = s.w.Position + Vector3.new(0, 1.5, 0)
	local hin = pult - auge
	local r = s.blick * flach
	if
		hin.Magnitude < 0.1
		or r.Magnitude < 0.05
		or r.Unit:Dot((hin * flach).Unit) < 0.87
		or s.blick:Dot(hin.Unit) < 0.78
	then
		return false
	end
	for _, hoehe in { 1.9, 4.4 } do
		local ziel = hasan + Vector3.new(0, hoehe, 0) - auge
		if ziel.Magnitude > 0.05 and s.blick:Dot(ziel.Unit) > 0.975 then
			return false
		end
	end
	return true
end

function M.sieht(s, wurzel, ziel, zeit, frei)
	if not aktuell(s, wurzel, zeit) then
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
	local offen = frei(auge, hin)
	if not offen then
		return false, "Deckung"
	end
	-- Im Restlicht bleibt ein nahes Gesicht erkennbar.
	if zeit < (s.flackertBis or 0) and d > 4 then
		return false, "Lampe"
	end
	return true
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
