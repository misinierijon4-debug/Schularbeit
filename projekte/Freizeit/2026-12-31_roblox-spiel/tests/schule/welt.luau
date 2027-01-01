-- Baut für die Schultests eine nachgemachte Roblox-Welt mit den echten Dingen aus karte/Nachsitzen.rbxm.
-- `tippe` ist die Nachricht, die ein Handy schickt. Den Abstand prüft wie im Spiel der Server.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local attrappe = require("../attrappe")
local karte = r.deserializeModel(fs.readFile("karte/Nachsitzen.rbxm"))[1]
local M = {}

local function kopiere(welt, o, eltern)
	local n
	if o:IsA("BasePart") then
		n = welt.neu("Part", {
			Name = o.Name,
			CFrame = o.CFrame,
			Size = o.Size,
			Transparency = o.Transparency,
			Material = o.Material,
			Color = o.Color,
		})
	elseif o:IsA("Light") then
		n = welt.neu(o.ClassName, { Name = o.Name, Enabled = o.Enabled })
	else
		n = welt.neu(o.ClassName, { Name = o.Name })
	end
	n.Parent = eltern
	for name, wert in o:GetAttributes() do
		n:SetAttribute(name, wert)
	end
	for _, tag in o:GetTags() do
		n:AddTag(tag)
	end
	return n
end
local function ganz(welt, o, eltern)
	local n = kopiere(welt, o, eltern)
	for _, k in o:GetChildren() do
		local neu = ganz(welt, k, n)
		if o:IsA("Model") and o.PrimaryPart == k then
			n.PrimaryPart = neu
		end
	end
	return n
end
function M.neu(saat)
	local welt = attrappe.neu()
	local map = welt.neu("Model", { Name = "Nachsitzen" })
	map.Parent = welt.workspace
	for _, raum in karte:GetChildren() do
		local neu = kopiere(welt, raum, map)
		local fertig = {}
		for _, o in raum:GetDescendants() do
			if o:HasTag("Ding") and not fertig[o.Parent] then
				fertig[o.Parent] = true
				ganz(welt, o.Parent, neu)
			elseif o:HasTag("Lampe") then
				ganz(welt, o.Parent, neu)
			end
		end
	end
	local z = { welt = welt, map = map, saetze = {}, saat = saat or 1, gesperrt = {} }
	local function bereit(p)
		return p.Character ~= nil and p.Character.Parent ~= nil and not z.gesperrt[p]
	end
	z.umgebung = {
		map = map,
		bereit = bereit,
		spieler = function()
			return welt.dienste.Players.GetPlayers()
		end,
		zufall = function(n)
			z.saat = (z.saat * 1103515245 + 12345) % 2147483648
			return math.floor(z.saat / 65536) % n + 1
		end,
		sage = function(p, text)
			assert(type(text) == "string", "Satz fehlt")
			table.insert(z.saetze, { p = p, text = text })
		end,
		prompt = function(teil, name, tat, fn)
			local k = welt.neu("ProximityPrompt", { ObjectText = name, ActionText = tat })
			k.Parent = teil
			k.Triggered:Connect(function(p)
				if bereit(p) and (p.Character.PrimaryPart.Position - teil.Position).Magnitude <= 8.5 then
					fn(p)
				end
			end)
			return k
		end,
	}
	z.start = welt.lade("src/server/Schule/Start")
	z.laerm = {}
	z.start.laerm.hoere(function(ort, staerke)
		assert(typeof(ort) == "Vector3" and staerke > 0 and staerke <= 1, "Lärm ohne Ort oder Stärke")
		table.insert(z.laerm, { ort = ort, staerke = staerke, zeit = welt.zeit })
	end)
	z.start.start(z.umgebung)
	function z.dinge(art, raum)
		local liste = {}
		for _, o in map:GetDescendants() do
			if o:HasTag("Ding") and o:GetAttribute("Art") == art and (not raum or o:GetAttribute("Raum") == raum) then
				table.insert(liste, o)
			end
		end
		return liste
	end
	function z.hin(p, teil, tempo, weg)
		local v = teil.Position
		p.Character.PrimaryPart.CFrame = r.CFrame.new(v + (weg or r.Vector3.new(2.5, 0, 0)))
		p.Character.PrimaryPart.AssemblyLinearVelocity = r.Vector3.new(tempo or 0, 0, 0)
	end
	function z.knopf(teil)
		return teil:FindFirstChildOfClass("ProximityPrompt")
	end
	function z.tippe(p, teil)
		z.knopf(teil).Triggered.feuere(p)
	end
	function z.satz(p)
		for i = #z.saetze, 1, -1 do
			if z.saetze[i].p == p then
				return z.saetze[i].text
			end
		end
		return nil
	end
	return z
end
return M
