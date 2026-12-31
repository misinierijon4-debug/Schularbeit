-- Eine Dose tragen und werfen: Knopf, Ton und der erste Hinweis. Flug und Lärm macht server/Dosen.luau.
local binding = game:GetService("ContextActionService")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	local api = {}
	local me, anzeige = k.me, k.anzeige
	local erklaert = 0
	local function wirf()
		local kamera = workspace.CurrentCamera
		if
			kamera
			and me:GetAttribute("Dose")
			and not me:GetAttribute("Versteckt")
			and not me:GetAttribute("Statue")
			and not me:GetAttribute("Griff")
		then
			k.remote:FireServer("Werfen", kamera.CFrame.LookVector)
		end
	end
	anzeige.wurfknopf(wirf)
	binding:BindAction("Werfen", function(_, zustand)
		if zustand == Enum.UserInputState.Begin then
			wirf()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.G)
	me:GetAttributeChangedSignal("Dose"):Connect(function()
		if me:GetAttribute("Dose") then
			Geraeusch.spiele("Schalter", nil, 0.5, 1.9)
			if erklaert < 2 then
				erklaert += 1
				anzeige.warne(
					k.t(k.touch and "Wirf sie weg, dann geht er dorthin." or "G: werfen. Er geht dorthin."),
					4
				)
			end
		end
	end)
	k.ereignis.OnClientEvent:Connect(function(name, d)
		-- Echo im Blech: derselbe Klang am selben Ort, etwas leiser und tiefer
		local echo = name == "Dosenecho"
		if name ~= "Dosenwurf" and not echo then
			return
		end
		task.wait(d.zeit or 0)
		if Geraeusch.hat("Dose") then
			Geraeusch.spiele("Dose", d.ort, echo and 0.9 or 1.1, (echo and 0.84 or 0.96) + 0.08 * math.random(), 130)
			return
		end
		-- Ersatz: ein harter Schlag und immer schnellere, leisere Hüpfer
		local pause, laut = 0.24, echo and 0.8 or 1
		for i = 1, 5 do
			Geraeusch.spiele("Aufprall", d.ort, laut, 1.7 + 0.14 * i, 120, 2)
			Geraeusch.spiele("Schalter", d.ort, laut * 0.6, 2.3 + 0.1 * i, 120, 2)
			task.wait(pause)
			pause *= 0.72
			laut *= 0.66
		end
	end)
	function api.schritt()
		anzeige.wurf(
			k.touch
				and me:GetAttribute("Dose") == true
				and not me:GetAttribute("Versteckt")
				and not me:GetAttribute("Statue")
		)
	end
	function api.erlaubt(tag)
		return tag ~= "Dose" or not me:GetAttribute("Dose")
	end
	return api
end
return M
