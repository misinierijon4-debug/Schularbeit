-- Gefangen: Man sitzt mit Holzmaske im Zirkuszelt und schaut durch die Augen einer Pappfigur auf den Platz.
-- Klappern lockt Hasan zur Figur. Der Freund macht einen in drei Sekunden los, sonst kommt man nach einer Weile selbst frei.
local J = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Jagd)
local F = J.FANG
local V = Vector3.new
local flach = V(1, 0, 1)
local M = {}

-- Eine der Holzmasken vom Karussell, ohne neues 3D-Teil
local function maske(karte, kopf)
	local karussell = kopf and karte:FindFirstChild("Karussell")
	local scheibe = karussell and karussell:FindFirstChild("KarussellScheibe")
	for _, g in scheibe and scheibe:GetChildren() or {} do
		local platz = g:GetAttribute("Bauteil") == "MaskeLacht" and g:FindFirstChild("Platz")
		if platz then
			local gruppe = Instance.new("Model")
			gruppe.Name = "Holzmaske"
			for _, teil in g:GetChildren() do
				if teil:IsA("BasePart") and teil.Transparency < 1 then
					local p = teil:Clone()
					p.Massless, p.Anchored, p.CanCollide, p.CanQuery = true, false, false, false
					p.CFrame = kopf.CFrame
						* CFrame.new(0, 0, -0.62)
						* CFrame.Angles(0, math.pi, 0)
						* platz.CFrame:ToObjectSpace(teil.CFrame)
					local naht = Instance.new("WeldConstraint")
					naht.Part0, naht.Part1 = kopf, p
					naht.Parent = p
					p.Parent = gruppe
				end
			end
			gruppe.Parent = kopf.Parent
			return gruppe
		end
	end
	return nil
end

-- o: karte, jetzt(), ton, sende, figuren: { { nr, ort } }, netz, lockruf(ort)
function M.neu(o)
	local api = {}
	local function platz(s)
		local belegt = s.sitz or 1
		return CFrame.lookAt(
			V(F.buehne[1] + (belegt - 2.5) * 3.2, 3.1, F.buehne[2] - 1),
			V(F.buehne[1] + (belegt - 2.5) * 3.2, 3.1, F.buehne[2] + 20)
		)
	end
	-- Die Figur, von der aus man am meisten sieht: nah bei den anderen
	local function figurBei(ort)
		local beste, weit = 1, math.huge
		for i, f in o.figuren do
			local d = ort and math.abs(((f.ort - ort) * flach).Magnitude - 18) or i
			if d < weit then
				beste, weit = i, d
			end
		end
		return beste
	end
	function api.fange(s, leute, allein)
		local t = o.jetzt()
		local belegt = {}
		local freund
		for _, q in leute do
			if q.sitz then
				belegt[q.sitz] = true
			elseif q ~= s then
				freund = freund or q.ort
			end
		end
		for i = 1, 4 do
			if not belegt[i] then
				s.sitz = i
				break
			end
		end
		s.sitz = s.sitz or 4
		s.freiAb = t + (allein and F.allein or F.selbst)
		s.hilfe, s.geklappert, s.figur = 0, -9, figurBei(freund)
		s.maske = maske(o.karte, s.p.Character:FindFirstChild("Head"))
		s.w.AssemblyLinearVelocity = Vector3.zero
		s.w.Anchored = true
		s.p.Character:PivotTo(platz(s))
		s.p:SetAttribute("Gefangen", true)
		s.p:SetAttribute("FreiAb", s.freiAb)
		s.p:SetAttribute("Figur", o.figuren[s.figur] and o.figuren[s.figur].nr or 0)
	end
	function api.frei(s, still)
		if s.maske then
			s.maske:Destroy()
		end
		local war = s.sitz
		s.maske, s.sitz, s.hilfe = nil, nil, 0
		s.p:SetAttribute("Gefangen", false)
		s.p:SetAttribute("Hilfe", 0)
		if war and s.w and s.w.Parent and s.w.Parent == s.p.Character then
			s.w.Anchored = false
			s.schutz = o.jetzt() + F.schutz
			if not still then
				o.ton("Befreit", s.w.Position)
				o.sende("Befreit", { wer = s.p.Name, ort = s.w.Position })
			end
		end
	end
	function api.blaettere(s, n)
		if s.sitz and #o.figuren > 0 and (n == 1 or n == -1) then
			s.figur = (s.figur - 1 + n) % #o.figuren + 1
			s.p:SetAttribute("Figur", o.figuren[s.figur].nr)
		end
	end
	function api.klappere(s)
		local f = o.figuren[s.figur]
		if not s.sitz or not f or o.jetzt() - s.geklappert < F.klappern then
			return
		end
		s.geklappert = o.jetzt()
		o.sende("Klappern", { figur = f.nr, ort = f.ort })
		o.lockruf(f.ort)
	end
	-- Wen könnte s gerade losmachen?
	function api.nah(s, leute)
		local bester, weit = nil, F.nah
		for _, q in leute do
			if q.sitz and q ~= s then
				local d = ((q.w.Position - s.ort) * flach).Magnitude
				if d < weit then
					bester, weit = q, d
				end
			end
		end
		return bester
	end
	-- Liefert die, die von selbst freigekommen sind
	function api.schritt(leute, dt)
		local t, selbst = o.jetzt(), {}
		for _, s in leute do
			if s.sitz and t >= s.freiAb then
				api.frei(s)
				table.insert(selbst, s)
			end
		end
		for _, s in leute do
			local q = s.haelt == "Retten" and not s.sitz and api.nah(s, leute)
			if q then
				s.hilfe = (s.hilfe or 0) + dt
				if s.hilfe >= F.retten then
					s.hilfe, s.haelt = 0, nil
					api.frei(q)
				end
			else
				s.hilfe = 0
			end
			if not s.sitz then
				s.p:SetAttribute("Hilfe", math.min(1, s.hilfe / F.retten))
			end
		end
		return selbst
	end
	return api
end

return M
