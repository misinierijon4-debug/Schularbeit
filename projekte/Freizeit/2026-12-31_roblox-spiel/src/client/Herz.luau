-- Das Herz klopft, wenn Alan in der Nähe ist: je näher, desto schneller und lauter, dazu pulsiert der Bildrand rot.
-- Der Ton liegt fast ganz unter 150 Hertz, das kann ein Handylautsprecher kaum wiedergeben. Leicht verzerrt
-- bekommt er Obertöne und ist auch dort und neben der Musik zu hören.
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Naehe = require(shared:WaitForChild("Naehe"))
local M = {}
function M.neu(k)
	local me, cfg = k.me, k.cfg.Warnung
	local herz = Geraeusch.fest("Herzschlag", game:GetService("SoundService"))
	local verzerrt = Instance.new("DistortionSoundEffect")
	verzerrt.Level = cfg.Verzerrt
	verzerrt.Priority = 2
	verzerrt.Parent = herz
	local klang = Instance.new("EqualizerSoundEffect")
	klang.LowGain, klang.MidGain, klang.HighGain = 0, 4, -12
	klang.Priority = 1
	klang.Parent = herz
	local naechster, seit, kraft = 0, -10, 0
	local api = {}
	function api.schritt()
		local jetzt = os.clock()
		local alan = workspace:FindFirstChild(k.cfg.Monster)
		local wurzel, ich = alan and alan.PrimaryPart, me.Character and me.Character.PrimaryPart
		local phase = k.map:GetAttribute("Phase")
		local naehe = 0
		if wurzel and ich and phase ~= "Sieg" and phase ~= "Verloren" and not me:GetAttribute("Statue") then
			naehe = me:GetAttribute("Griff") and 1 or Naehe.herz(cfg, ich.Position, wurzel.Position)
		end
		-- Beim Luftanhalten klopft es schon in client/Luft.luau
		if naehe > 0 and not me:GetAttribute("Lauscht") and jetzt >= naechster then
			local pause, laut, tempo = Naehe.schlag(cfg, naehe)
			naechster = jetzt + pause
			herz.Volume, herz.PlaybackSpeed = laut, tempo
			herz:Play()
			seit, kraft = jetzt, naehe
		end
		-- Der Rand leuchtet mit jedem Schlag weich auf und klingt wieder ab
		local t = jetzt - seit
		local welle = t < 0.08 and t / 0.08 or math.exp(-(t - 0.08) * 5)
		k.anzeige.puls(naehe > 0 and cfg.Rand * kraft * welle or 0)
	end
	return api
end
return M
