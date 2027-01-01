-- Baut die komplette Karte „Roans Nachsitzen“ (alle 15 Schulräume + Kreidewelt + 3D-Bauteile)
-- und speichert sie als karte/Nachsitzen.rbxm.
-- Start: lune run karte/nachsitzen/bauen
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local schulwerk = require("./schulwerk")
local rohbau = require("./rohbau")
local klasse1a = require("./klasse1a")
local flur_unten = require("./flur_unten")
local erdgeschoss = require("./erdgeschoss")
local obergeschoss = require("./obergeschoss")
local kreidewelt = require("./kreidewelt")
local details_rest = require("./details_rest")

local map = r.Instance.new("Model")
map.Name = "Nachsitzen"

local S = schulwerk(map)
rohbau(S, {
	klasse1a = klasse1a,
	flur_unten = flur_unten,
	eg = erdgeschoss,
	og = obergeschoss,
	kreidewelt = kreidewelt,
})
details_rest(S)

fs.writeFile("karte/Nachsitzen.rbxm", r.serializeModel({ map }))
local teile = 0
for _, p in map:GetDescendants() do
	if p:IsA("BasePart") then
		teile += 1
	end
end
print(`Nachsitzen.rbxm gebaut ({teile} Teile, {#map:GetChildren()} Bereiche).`)
