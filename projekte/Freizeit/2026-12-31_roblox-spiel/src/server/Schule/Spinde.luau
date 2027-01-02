-- Spinde im Flur: Kreide, ein Zettel, nichts, oder die Tür schlägt von selbst zu und es klopft von innen.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local Texte = require(game:GetService("ReplicatedStorage").Shared.Schule.Texte)
local Laerm = require(script.Parent.Laerm)
local Schreck = require(script.Parent.Schreck)
local Z = Regeln.Zahlen
local M = {}
local spinde, umgebung = {}, nil
local rundeNr = 0

local function setze(s, offen, knall)
	s.wechsel = workspace:GetServerTimeNow()
	s.ding:SetAttribute("Offen", offen)
	s.ding:SetAttribute("Knall", knall)
	s.ding:SetAttribute("Seit", s.wechsel)
	s.knopf.ActionText = offen and "Schließen" or "Öffnen"
	Laerm.laerm(s.ding.Position, knall and Z.Laerm.SpindKnall or Z.Laerm.Spind)
end
local function leere(s)
	s.inhalt = "Leer"
	if s.fund then
		s.fund:Destroy()
		s.fund = nil
	end
end
local function lege(s, name, groesse, farbe, tat, fn)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = groesse
	p.Color = farbe
	p.Material = Enum.Material.Concrete
	p.CFrame = CFrame.new(s.ding:GetAttribute("Fach"))
	p.Parent = s.ding.Parent
	s.fund = p
	umgebung.prompt(p, name, tat, function(spieler)
		-- Zwei tippen gleichzeitig: Nur der Erste bekommt es
		if s.fund == p and s.ding:GetAttribute("Offen") then
			fn(spieler)
		end
	end)
end
local function zeige(s, p)
	if s.fund then
		return
	end
	if s.inhalt == "Kreide" then
		lege(s, "Kreide", Vector3.new(0.5, 0.14, 0.14), Color3.fromRGB(226, 224, 212), "Nehmen", function(q)
			local hat = q:GetAttribute("Kreide") or 0
			if hat >= Z.Spind.KreideMax then
				umgebung.sage(q, "Du hast schon genug Kreide.")
				return
			end
			if umgebung.nimmKreide then
				if not umgebung.nimmKreide(q, 1) then
					return
				end
			else
				q:SetAttribute("Kreide", hat + 1)
			end
			leere(s)
		end)
	elseif s.inhalt == "Zettel" then
		lege(s, "Zettel", Vector3.new(0.7, 0.04, 0.95), Color3.fromRGB(196, 188, 164), "Lesen", function(q)
			umgebung.sage(q, Texte.Zettel[s.zettel], 6)
		end)
	elseif s.inhalt == "Schreck" and Schreck.darf() then
		leere(s)
		local nr = rundeNr
		task.delay(Z.Spind.SchreckNach, function()
			if nr == rundeNr and s.ding:GetAttribute("Offen") then
				s.ding:SetAttribute("Klopfen", workspace:GetServerTimeNow())
				setze(s, false, true)
			end
		end)
	else
		umgebung.sage(p, "Der Spind ist leer.")
	end
end
function M.start(d, dinge)
	umgebung, spinde = d, {}
	for _, ding in dinge.Spind or {} do
		local s = { ding = ding, wechsel = -100, inhalt = "Leer" }
		s.knopf = d.prompt(ding, "Spind", "Öffnen", function(p)
			if workspace:GetServerTimeNow() - s.wechsel < Z.Spind.Pause then
				return
			end
			setze(s, not ding:GetAttribute("Offen"), false)
			if ding:GetAttribute("Offen") then
				zeige(s, p)
			elseif s.fund then
				s.fund:Destroy() -- hinter der geschlossenen Tür greift niemand etwas heraus
				s.fund = nil
			end
		end)
		table.insert(spinde, s)
	end
end
function M.runde()
	rundeNr += 1
	local liste = Regeln.verteile(#spinde, function(n)
		return umgebung.zufall(n)
	end)
	local zettel = 0
	for i, s in spinde do
		leere(s)
		s.inhalt = liste[i]
		if s.inhalt == "Zettel" then
			zettel += 1
			s.zettel = zettel
		end
		if s.ding:GetAttribute("Offen") then
			setze(s, false, false)
		end
	end
end
-- Nur für Tests und Roans Steuerung
function M.liste()
	return spinde
end
return M
