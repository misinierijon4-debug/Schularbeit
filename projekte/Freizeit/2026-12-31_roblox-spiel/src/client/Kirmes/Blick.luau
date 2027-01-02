-- Wohin die Kamera schaut, wenn man nicht einfach selbst läuft: Hasans Gesicht beim Fang, der Blick durch eine Pappfigur,
-- der Spalt im Versteck und die Drehung zu Hasan am Ende. Sonst bleibt die Kamera ganz die von Roblox.
local CollectionService = game:GetService("CollectionService")
local V = Vector3.new
local M = {}

function M.neu(k)
	local karte, figur, me = k.karte, k.figur, k.me
	local api = {}
	local fang = -10
	local war, nummer
	-- Hier sitzt das Auge, wenn es nicht im eigenen Kopf ist. Umsehen kann man sich trotzdem
	local auge = Instance.new("Part")
	auge.Name = "Fremdblick"
	auge.Size = V(0.2, 0.2, 0.2)
	auge.Anchored, auge.Transparency = true, 1
	auge.CanCollide, auge.CanTouch, auge.CanQuery = false, false, false
	auge.Parent = workspace

	local function selbst()
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		local kamera = workspace.CurrentCamera
		if hum then
			kamera.CameraSubject = hum
		end
	end
	local function dreh(richtung)
		local kamera = workspace.CurrentCamera
		kamera.CFrame = CFrame.lookAt(kamera.CFrame.Position, kamera.CFrame.Position + richtung)
	end
	local function pappfigur(nr)
		for _, p in CollectionService:GetTagged("Pappfigur") do
			if p:GetAttribute("Nr") == nr then
				return p
			end
		end
		return nil
	end
	local function versteck(ort)
		local bestes, weit = nil, 9
		for _, p in CollectionService:GetTagged("Versteck") do
			local d = (p.Position - ort).Magnitude
			if d < weit then
				bestes, weit = p, d
			end
		end
		return bestes
	end

	function api.post(name, d)
		if name == "Fang" and d and d.wer == me.Name then
			fang = os.clock()
		end
	end
	function api.bild()
		local kamera = workspace.CurrentCamera
		local phase = karte:GetAttribute("Phase")
		local spielt = phase == "Nacht" or phase == "Finale" or phase == "Flucht"
		local seit = os.clock() - fang
		local was = ""
		if phase == "Ende" then
			was = "Ende"
		elseif not spielt then
			was = ""
		elseif seit < 1.15 then
			was = "Fang"
		elseif me:GetAttribute("Gefangen") then
			was = "Figur"
		elseif me:GetAttribute("Versteckt") then
			was = "Versteck"
		end

		if was == "Fang" then
			-- Ganz nah vor seinem Gesicht, mit einem kurzen Ruck darauf zu
			local lage = figur:GetAttribute("Lage")
			if lage and figur:GetAttribute("Da") then
				local nah = 4.4 - 1.5 * math.min(1, seit / 0.25)
				local kopf = lage * CFrame.new(0, 4.2, 0)
				local wackel = 0.1 * math.exp(-seit * 3)
				kamera.CameraType = Enum.CameraType.Scriptable
				kamera.CFrame = CFrame.lookAt((kopf * CFrame.new(0, -0.5, -nah)).Position, kopf.Position)
					* CFrame.Angles(math.sin(seit * 41) * wackel, math.sin(seit * 33) * wackel, 0.06)
			end
		elseif war == "Fang" then
			kamera.CameraType = Enum.CameraType.Custom
		end

		if was == "Figur" then
			local nr = me:GetAttribute("Figur")
			local p = pappfigur(nr)
			if p then
				-- Die bemalte Seite zeigt nach +Z. Dreht sich die Figur, wandert das Auge mit
				local vorn = p.CFrame.Rotation * V(0, 0, 1)
				auge.CFrame = CFrame.new(p.Position * V(1, 0, 1) + V(0, 5.2, 0) + vorn * 1.1)
				if war ~= was or nummer ~= nr then
					nummer = nr
					kamera.CameraSubject = auge
					dreh(vorn)
				end
			end
		elseif was == "Versteck" then
			local w = me.Character and me.Character.PrimaryPart
			local p = war ~= was and w and versteck(w.Position)
			if p then
				auge.CFrame = p.CFrame * CFrame.new(0, 1.2, p.Size.Z / 2 + 0.15)
				kamera.CameraSubject = auge
				dreh(p.CFrame.Rotation * V(0, 0, 1))
			end
		elseif war == "Figur" or war == "Versteck" then
			nummer = nil
			selbst()
			local w = me.Character and me.Character.PrimaryPart
			if w then
				dreh(w.CFrame.LookVector)
			end
		end
		-- Zum Schluss steht er noch einmal da und klatscht
		if was == "Ende" and war ~= "Ende" then
			selbst()
		end
		if was == "Ende" and figur:GetAttribute("Da") and not api.gedreht then
			api.gedreht = true
			dreh(figur:GetAttribute("Lage").Position + V(0, 2, 0) - kamera.CFrame.Position)
		elseif was ~= "Ende" then
			api.gedreht = false
		end
		war = was
	end
	return api
end

return M
