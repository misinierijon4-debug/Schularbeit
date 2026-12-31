-- Das schwere Rolltor im Treppenhaus: Einer hält es an der Kette hoch, ein anderer schlüpft durch
-- und legt innen den Hebel um. Dann bleibt es offen.
-- Allein: Nach ein paar Sekunden rastet die Kette ein und das Tor bleibt kurz von selbst oben.
-- Wer drinnen steckt, kommt immer hinaus: Der Hebel geht auch bei geschlossenem Tor.
local tags = game:GetService("CollectionService")
local tween = game:GetService("TweenService")
local players = game:GetService("Players")
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Duo.Tor
local Halten = require(script.Parent.Halten)
local Monster = require(script.Parent.Monster)
local M = {}
local tor, kette, hebel, kammer
local teile, zu = {}, {}
local zustand, seit, drinSeit, quietschte, alan

local function setze(neu)
	zustand, seit = neu, os.clock()
	tor:SetAttribute("Zustand", neu)
	local hoch = neu == "zu" and 0 or neu == "offen" and tor.Size.Y - 0.2 or cfg.Hoehe
	for _, p in teile do
		tween
			:Create(
				p,
				TweenInfo.new(
					neu == "zu" and 0.45 or 0.9,
					Enum.EasingStyle.Quad,
					neu == "zu" and Enum.EasingDirection.In or Enum.EasingDirection.Out
				),
				{ CFrame = zu[p] + Vector3.new(0, hoch, 0) }
			)
			:Play()
	end
end
-- Lärm, wenn Alan nah genug ist
local function laerm()
	local ohr = alan and alan.Parent and alan.PrimaryPart
	if ohr and (ohr.Position - kette.Position).Magnitude < cfg.Hoerweite then
		Monster.laerm(kette.Position)
	end
end
-- Wo steht jemand? "tuer": genau darunter, "drin": in der Kammer, sonst nil
function M.wo(ort)
	local d, k = ort - zu[tor].Position, ort - kammer.Position
	if k.Y < 0 or k.Y > 11 then
		return nil
	elseif math.abs(d.X) < tor.Size.X / 2 + 1 and math.abs(d.Z) < 2.4 then
		return "tuer"
	elseif math.abs(k.X) < kammer.Size.X / 2 and math.abs(k.Z) < kammer.Size.Z / 2 then
		return "drin"
	end
	return nil
end
local function besetzt(stelle)
	for _, p in players:GetPlayers() do
		local wurzel = p.Character and p.Character.PrimaryPart
		if wurzel and M.wo(wurzel.Position) == stelle then
			return true
		end
	end
	return false
end
function M.start(d)
	tor, kette, hebel = tags:GetTagged("Hebetor")[1], tags:GetTagged("Kettenzug")[1], tags:GetTagged("Torhebel")[1]
	kammer = tags:GetTagged("Kammer")[1]
	if not tor or not kette or not hebel or not kammer then
		tor = nil
		return
	end
	teile = tags:GetTagged("HebetorTeil")
	table.insert(teile, tor)
	for _, p in teile do
		zu[p] = p.CFrame
	end
	setze("zu")
	d.prompt(kette, "Rolltor", "Hochhalten", function(p)
		if Halten.was(p) == kette then
			Halten.lass(p)
			return
		end
		-- Nur von außen, und nicht, wenn es schon oben ist
		if zustand ~= "zu" or p.Character.PrimaryPart.Position.Z < zu[tor].Position.Z then
			return
		end
		local platz = kette.Position + Vector3.new(0, 3 - kette.Position.Y, 2.2)
		local gefasst = Halten.fasse(p, "Tor", kette, CFrame.lookAt(platz, platz - Vector3.zAxis), function()
			if zustand == "gehalten" then
				setze("faellt")
			end
		end)
		if gefasst then
			quietschte = false
			setze("gehalten")
		end
	end)
	d.prompt(hebel, "Hebel", "Umlegen", function(p)
		if zustand == "offen" or p.Character.PrimaryPart.Position.Z > zu[tor].Position.Z then
			return
		end
		setze("offen")
		laerm()
		Halten.frei(kette)
	end)
end
function M.runde()
	if tor then
		setze("zu")
		drinSeit = nil
	end
end
function M.schritt(_, beast)
	alan = beast
	if not tor or zustand == "offen" then
		return
	end
	local jetzt = os.clock()
	if zustand == "gehalten" then
		if not quietschte and jetzt - seit > cfg.Quietschen then
			quietschte = true
			laerm()
		end
		if jetzt - seit > cfg.Einrasten then
			setze("eingerastet")
			Halten.frei(kette)
		end
	elseif zustand == "eingerastet" and jetzt - seit > cfg.Offenzeit then
		setze("faellt")
	end
	-- „faellt“ hängt noch oben, solange jemand darunter steht: Es zerquetscht niemanden
	if zustand == "faellt" and not besetzt("tuer") then
		setze("zu")
		laerm()
	end
	-- Kein Versteck für immer: Nach einer Weile springt das Tor von selbst auf
	if zustand == "zu" and besetzt("drin") then
		drinSeit = drinSeit or jetzt
		if jetzt - drinSeit > cfg.Zuflucht then
			setze("offen")
			laerm()
		end
	else
		drinSeit = nil
	end
end
return M
