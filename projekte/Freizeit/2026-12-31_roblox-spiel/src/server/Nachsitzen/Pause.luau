-- Die Pause: Kreide liegt im Flur, und auf einem Spind steht eine Kiste, an die man nur zu zweit kommt.
-- Einer macht die Räuberleiter, der andere holt sie. Darin sind Kreide und für beide ein Schwamm, der einmal rettet.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zahlen = require(ReplicatedStorage.Shared.Nachsitzen.Zahlen)
local Kunst = require(ReplicatedStorage.Shared.Kunststunde.Zahlen)
local Requisiten = require(script.Parent.Requisiten)
local P = Zahlen.Pause
local M = {}

-- d: map, zufall(n), spieler(), wurzel(p), prompt, sage(p, text)
function M.neu(d)
	local api = {}
	local map = d.map
	local kiste, leiter
	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function weg()
		if kiste then
			kiste:Destroy()
			kiste = nil
		end
		leiter = nil
		map:SetAttribute("Leiter", nil)
	end
	local function schenke(p)
		p:SetAttribute("Kreide", Kunst.Kreide)
		p:SetAttribute("Schwamm", true)
		d.sage(p, "Ein Schwamm! Er rettet dich einmal vor Roan.")
	end
	local function nah(p)
		local w = d.wurzel(p)
		return w ~= nil
			and kiste ~= nil
			and ((w.Position - kiste:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude < 7
	end
	function api.start()
		weg()
		Requisiten.pausenkreide(map)
		local o = P.Kisten[d.zufall(#P.Kisten)]
		kiste = Requisiten.kiste(map, CFrame.new(o[1], P.KisteHoch, o[2]))
		d.prompt(kiste.PrimaryPart, "Kiste auf dem Spind", "Räuberleiter", function(p)
			if not nah(p) then
				return
			elseif leiter and leiter.p ~= p then
				-- Der Zweite steigt hinauf
				local q = leiter.p
				weg()
				schenke(p)
				schenke(q)
			elseif not leiter then
				leiter = { p = p, seit = jetzt() }
				map:SetAttribute("Leiter", p.Name)
				d.sage(
					p,
					#d.spieler() > 1 and "Bleib stehen. Dein Freund kann jetzt hochsteigen."
						or "Bleib stehen und rüttle am Spind."
				)
			end
		end)
	end
	function api.schritt()
		for _, p in d.spieler() do
			local w = d.wurzel(p)
			if w and (p:GetAttribute("Kreide") or 0) < Kunst.Kreide then
				for _, m in map.Pausenkreide:GetChildren() do
					if (m.PrimaryPart.Position - w.Position).Magnitude < P.Nah + 1.5 then
						m:Destroy()
						p:SetAttribute("Kreide", math.min(Kunst.Kreide, (p:GetAttribute("Kreide") or 0) + P.Stueck))
						break
					end
				end
			end
		end
		if leiter then
			if not leiter.p.Parent or not nah(leiter.p) or jetzt() - leiter.seit > P.Leiter then
				leiter = nil
				map:SetAttribute("Leiter", nil)
			elseif #d.spieler() == 1 and jetzt() - leiter.seit >= P.Ruetteln then
				local p = leiter.p
				weg()
				schenke(p)
			end
		end
	end
	function api.ende()
		weg()
		map.Pausenkreide:ClearAllChildren()
	end
	return api
end
return M
