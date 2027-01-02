-- Die Spieluhr am Kessel: Nach dem Guss kann man sie einmal pro Runde aufziehen, am selben Griff wie zum Einfüllen.
-- Fünf Sekunden später klappert das Werk dort. Hat Alan gerade nichts vor, geht er nachsehen. Jagt er oder ist er
-- benommen, verpufft es. Monster.echo sorgt dafür: Es gilt nur für seinen nächsten Gedanken und wird nie nachgeholt.
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Spieluhr
local Ereignisse = require(script.Parent.Ereignisse)
local Monster = require(script.Parent.Monster)
local M = {}
local kessel, alan
local runde, frei = 0, false
local PHASEN = { Kuehlen = true, Schluessel = true } -- auf der Flucht jagt er ohnehin
local EINFUELLEN, AUFZIEHEN = "Zutaten einfüllen", "Spieluhr aufziehen"

local function setze(an)
	frei = an
	kessel:SetAttribute("Spieluhr", an)
end
local function griff(text)
	local use = kessel:FindFirstChildOfClass("ProximityPrompt")
	if use then
		use.ActionText = text
	end
end
function M.start(d)
	kessel = d.kessel
	setze(false)
end
function M.runde()
	runde += 1
	setze(false)
	griff(EINFUELLEN)
end
function M.schluss()
	runde += 1
	setze(false)
end
function M.schritt(_, beast)
	alan = beast
end
-- Der Kessel ist voll. Kurz bleibt der Griff weg, sonst zieht man die Uhr aus Versehen gleich mit auf
function M.gegossen()
	local id = runde
	griff(AUFZIEHEN)
	task.delay(cfg.Nach, function()
		if id == runde then
			setze(true)
		end
	end)
end
-- Jemand steht oben am Kessel und zieht sie auf
function M.ziehe(p, phase)
	if not frei or not PHASEN[phase] then
		return
	end
	setze(false)
	local id, ort = runde, kessel.Position
	Ereignisse.sende("Spieluhr", { ort = ort, zeit = cfg.Zeit, wer = p })
	task.delay(cfg.Zeit, function()
		if id ~= runde then
			return
		end
		Ereignisse.sende("Spieluhrwerk", { ort = ort })
		local wurzel = alan and alan.Parent and alan.PrimaryPart
		if wurzel and (wurzel.Position - ort).Magnitude < cfg.Hoerweite then
			Monster.echo(ort)
		end
	end)
end
return M
