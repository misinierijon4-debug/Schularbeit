local K = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Karussell)
local M = {}

-- Eine der vorhandenen Holzmasken. Kein neues Asset und keine Kollision am Kopf.
local function maske(karte, kopf)
	if not kopf then
		return
	end
	for _, g in karte.Karussell.KarussellScheibe:GetChildren() do
		if g:GetAttribute("Bauteil") == "MaskeLacht" then
			local platz = g:FindFirstChild("Platz")
			if not platz then
				continue
			end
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
end

function M.fange(karte, s, alle, k, t, solo)
	local belegt = {}
	for _, gast in alle do
		if gast.sitz then
			belegt[gast.sitz] = true
		end
	end
	local nah = math.huge
	for i = 1, 8 do
		local d = (K.sattel(i, k.winkel).Position - s.w.Position).Magnitude
		if not belegt[i] and d < nah then
			nah, s.sitz = d, i
		end
	end
	s.frei = t + (solo and 4 or 15)
	s.solo = solo
	s.aktion = nil
	s.maske = maske(karte, s.p.Character:FindFirstChild("Head"))
	s.w.AssemblyLinearVelocity = Vector3.zero
	s.w.Anchored = true
	s.p:SetAttribute("Gefangen", true)
	s.p:SetAttribute("Pferd", s.sitz)
	s.p.Character.Humanoid.Sit = true
	s.p.Character:PivotTo(K.sattel(s.sitz, k.winkel))
end

function M.frei(s, winkel)
	if s.maske then
		s.maske:Destroy()
	end
	if s.sitz and s.w and s.w.Parent and s.w.Parent == s.p.Character then
		local cf = K.sattel(s.sitz, winkel)
		local richtung = (cf.Position * Vector3.new(1, 0, 1)).Unit
		local ort = richtung * 19.8 + Vector3.new(0, 3.2, 0)
		s.p.Character:PivotTo(CFrame.lookAt(ort, ort - richtung))
		local hum = s.p.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Sit = false
		end
		s.w.AssemblyLinearVelocity = Vector3.zero
		s.w.Anchored = false
	end
	s.p:SetAttribute("Gefangen", false)
	s.p:SetAttribute("Pferd", nil)
	s.sitz, s.maske, s.glocke, s.aktion, s.maskeSeit = nil, nil, nil, nil, nil
end

function M.schritt(liste, k, t, dt, ton)
	for _, s in liste do
		if not s.sitz then
			continue
		end
		if #liste == 1 and not s.solo then
			s.solo = true
			s.frei = math.min(s.frei, t + 4)
		end
		s.p.Character:PivotTo(K.sattel(s.sitz, k.winkel))
		if t >= s.frei and (not s.solo or s.chancen > 0) then
			if s.solo then
				s.chancen -= 1
			end
			M.frei(s, k.winkel)
			ton("Befreit", s.w.Position)
		end
	end
	for _, s in liste do
		local q = s.rettet
		if s.aktion == "Retten" and q and q.sitz and (s.w.Position - q.w.Position).Magnitude <= 10 then
			s.hilfe += dt
			local dauer = q.glocke and 1.5 or 3
			s.p:SetAttribute("Hilfe", math.min(1, s.hilfe / dauer))
			if s.hilfe >= dauer then
				M.frei(q, k.winkel)
				ton("Befreit", q.w.Position)
				s.aktion = nil
			end
		else
			s.hilfe = 0
			s.p:SetAttribute("Hilfe", 0)
		end
	end
end
return M
