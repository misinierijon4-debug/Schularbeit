-- So fühlt sich Rennen an: Das Bild wippt im Takt der Schritte, das Sichtfeld geht auf, man hört Schritte und Atem.
-- Alles blendet weich ein und aus. Im Spind, als Statue, beim Schreck und im Film ist es aus.
local run = game:GetService("RunService")
local service = game:GetService("SoundService")
local Lauf = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Lauf"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	local api = {}
	local me, w = k.me, k.cfg.Wippen
	local staerke, phase, schritt, kippen = 0, 0, 0, 0
	local x, y = 0, 0
	local ausserAtem, naechsterAtem, ein = 0, 0, false
	-- Wenige feste Töne statt bei jedem Schritt einen neuen
	local tritte = {}
	for i = 1, 2 do
		tritte[i] = Geraeusch.fest("Aufprall", service)
		tritte[i].Name = "EigenerSchritt"
	end
	local atem = {}
	local function atme(name, laut, tempo)
		if not Geraeusch.hat(name) then
			return
		end
		atem[name] = atem[name] or Geraeusch.fest(name, service)
		atem[name].Volume, atem[name].PlaybackSpeed = laut, tempo
		atem[name]:Play()
	end
	local function frei(kamera)
		return not me:GetAttribute("Versteckt")
			and not me:GetAttribute("Statue")
			and not me:GetAttribute("Haelt")
			and not me:GetAttribute("Griff")
			and kamera.CameraType ~= Enum.CameraType.Scriptable
	end
	-- Kippen kann nur, wer nach der Roblox-Kamera an der Reihe ist. Sie rechnet jedes Bild neu, es bleibt nichts stehen
	run:BindToRenderStep("Laufgefuehl", Enum.RenderPriority.Camera.Value + 1, function()
		local kamera = workspace.CurrentCamera
		if kamera and math.abs(kippen) > 0.01 and kamera.CameraType ~= Enum.CameraType.Scriptable then
			kamera.CFrame *= CFrame.Angles(0, 0, math.rad(kippen))
		end
	end)
	function api.schritt(dt, kamera)
		local wurzel = me.Character and me.Character.PrimaryPart
		local darf = wurzel and frei(kamera)
		local v = wurzel and wurzel.AssemblyLinearVelocity or Vector3.zero
		local tempo = math.min(Vector3.new(v.X, 0, v.Z).Magnitude, k.cfg.Rennen * 1.2)
		local rennt = darf and me:GetAttribute("Tempo") == "Rennen" and tempo > k.cfg.Schritt
		-- Beim Schreck sofort aus, sonst weich
		staerke = darf and staerke + ((rennt and 1 or 0) - staerke) * (1 - math.exp(-(rennt and 5 or 8) * dt)) or 0
		if staerke < 0.01 and not rennt then
			staerke, phase, schritt = 0, 0, 0
		end
		phase += Lauf.phase(w, tempo * dt)
		x, y, kippen = Lauf.wippen(w, phase, staerke)
		k.sicht.wunsch("Rennen", staerke > 0 and w.Sichtfeld * staerke or 0)
		-- Ein Fuß setzt auf, wenn das Bild ganz unten ist
		local fuss = math.floor(phase / math.pi)
		if fuss ~= schritt then
			schritt = fuss
			if staerke > 0.25 then
				local s = tritte[fuss % 2 + 1]
				s.Volume = 0.26 * staerke
				s.PlaybackSpeed = 1.5 + 0.12 * (fuss % 2) + 0.1 * math.random()
				s:Play()
			end
		end
		-- Der Atem wird schneller und lauter, je länger man rennt, und beruhigt sich danach langsam
		ausserAtem = math.clamp(ausserAtem + (rennt and dt / k.cfg.Ausdauer or -dt / 5), 0, 1)
		local jetzt = os.clock()
		if darf and ausserAtem > 0.12 and jetzt > naechsterAtem then
			ein = not ein
			naechsterAtem = jetzt + 0.85 - 0.35 * ausserAtem
			atme(ein and "LuftEin" or "LuftAus", 0.12 + 0.38 * ausserAtem, 1.9 + 0.5 * ausserAtem)
		end
	end
	function api.versatz()
		return x, y
	end
	return api
end
return M
