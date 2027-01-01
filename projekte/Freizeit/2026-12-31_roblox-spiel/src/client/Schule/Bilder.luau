-- Kunstraum: Wer ein Bild ansieht, wegschaut und wieder hinsieht, findet Roan einen Schritt näher.
-- Auf dem letzten Bild ist er dann weg, und Schuhabdrücke führen zur Tür. Das sieht jeder nur auf seinem Handy.
local Regeln = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Schule.Regeln)
local M = {}

local function verschiebe(model, weg)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = p.CFrame + weg
		end
	end
end
function M.neu(dinge)
	local bilder, letztes = {}, nil
	for _, ding in dinge.Bild or {} do
		local gruppe = ding.Parent
		local b = {
			ort = ding.Position,
			jetzt = gruppe:FindFirstChild("Jetzt"),
			danach = gruppe:FindFirstChild("Danach"),
			nr = ding:GetAttribute("Nr"),
			z = {},
		}
		b.weg = b.jetzt:FindFirstChild("Platz").Position - b.danach:FindFirstChild("Platz").Position
		if not letztes or b.nr > letztes.nr then
			letztes = b
		end
		table.insert(bilder, b)
	end
	local spur = {}
	for _, ding in dinge.Spur or {} do
		for _, p in ding.Parent:GetDescendants() do
			if p:IsA("BasePart") and p ~= ding and p.Transparency < 1 then
				table.insert(spur, { p, p.Transparency })
				p.Transparency = 1
			end
		end
	end
	local function wechsle(b, hin)
		local r = hin and 1 or -1
		verschiebe(b.danach, b.weg * r)
		verschiebe(b.jetzt, b.weg * -r)
		if b == letztes then
			for _, v in spur do
				v[1].Transparency = hin and v[2] or 1
			end
		end
	end
	local o = { bilder = bilder }
	function o.schritt(auge, blick, dt)
		for _, b in bilder do
			if Regeln.bildSchritt(b.z, Regeln.imBlick(auge, blick, b.ort), dt) then
				wechsle(b, true)
			end
		end
	end
	function o.runde()
		for _, b in bilder do
			if b.z.fertig then
				wechsle(b, false)
			end
			b.z = {}
		end
	end
	return o
end
return M
