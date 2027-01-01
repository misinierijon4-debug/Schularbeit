-- Was im Flur und in der Strafe gemalt ist: Striche erscheinen nacheinander, das Strichmännchen tanzt.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Bewegung = require(Shared.Kunststunde.Bewegung)
local Strich = require(Shared.Kunststunde.Kreidestrich)
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local M = {}

function M.neu(map)
	local api = {}
	local bekannt = setmetatable({}, { __mode = "k" })
	local function teile(m)
		local b = bekannt[m]
		if b then
			return b
		end
		local zahl = m:GetAttribute("Striche")
		if not zahl or not m.PrimaryPart then
			return nil
		end
		b = { liste = {}, kern = m.PrimaryPart.CFrame }
		for _, p in m:GetChildren() do
			local nr = tonumber(p.Name)
			if nr then
				b.liste[nr] = p
			end
		end
		for nr = 1, zahl do
			if not b.liste[nr] then
				return nil -- noch nicht ganz angekommen
			end
		end
		bekannt[m] = b
		return b
	end
	function api.schritt()
		local jetzt = workspace:GetServerTimeNow()
		for _, m in map.Mathebilder:GetChildren() do
			local b = teile(m)
			if not b then
				continue
			end
			local t = jetzt - (m:GetAttribute("Seit") or 0)
			local anteil = t / 0.9
			if m.Name == "Strichmann" then
				-- Immer zum Betrachter gedreht, wie ein Blatt Papier
				local auge = workspace.CurrentCamera.CFrame.Position
				local blick = (auge - b.kern.Position) * Vector3.new(1, 0, 1)
				local ebene = b.kern
				if blick.Magnitude > 0.5 then
					ebene = CFrame.lookAt(b.kern.Position, b.kern.Position - blick)
				end
				ebene *= CFrame.new(0, t > 1 and math.abs(math.sin(t * 5)) * 0.5 or 0, 0)
				local nr = 0
				for _, s in Bewegung.glieder(t, 0, t > 1 and "Tanzt" or "Steht") do
					for _, q in Strich.stuecke({ { s[1], s[2] }, { s[3], s[4] } }, 0.15 * 7, 0.15 * 0.22) do
						nr += 1
						if b.liste[nr] then
							b.liste[nr].CFrame, b.liste[nr].Size = Strich.teil(ebene, q, 0.15)
						end
					end
				end
				if t > Zahlen.Mathe.Strichmann - 1 then
					anteil = Zahlen.Mathe.Strichmann - t -- verblasst am Ende
				end
			elseif b.fertig then
				continue -- steht still, kostet nichts mehr
			end
			for nr, p in b.liste do
				p.LocalTransparencyModifier = nr <= anteil * #b.liste + 0.001 and 0 or 1
			end
			b.fertig = anteil >= 1 and m.Name ~= "Strichmann"
		end
		local hinweis = map.Kreidewelt:FindFirstChild("Strafhinweis")
		local fehlt = not map:GetAttribute("Strafbruecke")
		if hinweis and api.fehlt ~= fehlt then
			api.fehlt = fehlt
			for _, p in hinweis:GetChildren() do
				p.LocalTransparencyModifier = fehlt and 0 or 1
			end
		end
	end
	return api
end
return M
